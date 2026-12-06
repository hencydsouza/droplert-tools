#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <input.apk|input.xapk> <new-output-directory>" >&2
  exit 2
fi

input="$1"
output="$2"
[[ -f "$input" ]] || { echo "Input file not found: $input" >&2; exit 1; }
command -v jadx >/dev/null || { echo "jadx is required on PATH" >&2; exit 1; }
[[ ! -e "$output" ]] || { echo "Output path already exists: $output" >&2; exit 1; }

input_abs="$(realpath "$input")"
mkdir -p "$(dirname "$output")"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
base_apk="$input_abs"

case "${input,,}" in
  *.xapk)
    base_apk="$tmp/base.apk"
    python - "$input_abs" "$base_apk" <<'PY'
import json, pathlib, sys, zipfile

archive, target = sys.argv[1:]
with zipfile.ZipFile(archive) as z:
    names = set(z.namelist())
    manifest = json.loads(z.read("manifest.json")) if "manifest.json" in names else {}
    base = next((item.get("file") for item in manifest.get("split_apks", []) if item.get("id") == "base"), None)
    if not base:
        candidates = [name for name in names if name.lower().endswith(".apk")]
        if not candidates:
            raise SystemExit("XAPK has no APK entries")
        base = sorted(candidates)[0]
    if base not in names or not base.lower().endswith(".apk"):
        raise SystemExit("XAPK base APK entry is invalid")
    info = z.getinfo(base)
    if info.file_size > 500_000_000:
        raise SystemExit("XAPK base APK exceeds the 500 MB extraction limit")
    pathlib.Path(target).write_bytes(z.read(base))
PY
    ;;
  *.apk) ;;
  *) echo "Input must be an .apk or .xapk file" >&2; exit 2 ;;
esac

mkdir "$output"
jadx --show-bad-code -d "$output" "$base_apk"
cp "$input_abs" "$output/original$( [[ "${input,,}" == *.xapk ]] && echo .xapk || echo .apk )"
cat > "$output/DECOMPILE-INFO.txt" <<EOF
Static JADX decompile. This is approximate output, not the original project source.
Input: $(basename "$input_abs")
Tool: $(jadx --version 2>&1 | head -1)
For XAPK input, JADX processed the base APK. Configuration splits are preserved
inside original.xapk and may contain additional resources or native libraries.
No APK code was executed.
EOF
echo "Decompile written to $output"
