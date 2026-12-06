#!/usr/bin/env python3
"""Compare the public Play Store listing version with a tracked baseline."""
import argparse
from pathlib import Path

from google_play_scraper import app


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--package", required=True)
    parser.add_argument("--tracked-file", required=True, type=Path)
    parser.add_argument("--github-output", type=Path)
    args = parser.parse_args()

    previous = args.tracked_file.read_text(encoding="utf-8").strip()
    current = str(app(args.package, lang="en", country="us")["version"]).strip()
    if not current:
        raise SystemExit("Play Store returned an empty version")
    changed = current != previous
    print(f"Package: {args.package}")
    print(f"Tracked: {previous}")
    print(f"Listing: {current}")
    print("Version changed" if changed else "No version change")

    if args.github_output:
        with args.github_output.open("a", encoding="utf-8") as output:
            output.write(f"changed={'true' if changed else 'false'}\n")
            output.write(f"current={current}\n")
            output.write(f"previous={previous}\n")


if __name__ == "__main__":
    main()
