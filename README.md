# Android APK decompile workflow

This workflow statically decompiles an APK/XAPK with JADX and uploads the output as a 30-day GitHub Actions artifact. It does not run or install the app, reconstruct the original project exactly, or download an APK from Google Play.

## Run a decompile

- Commit a file under `incoming/` ending in `.apk` or `.xapk`; or
- Run **Android APK decompile and version watch** manually and supply an HTTPS URL to the APK/XAPK.

The manual download is limited to 500 MB. XAPK input is unpacked only enough to pass its base APK to JADX; the original XAPK is included in the artifact so split resources remain available.

## Version watch

Every Monday, the workflow reads the public Google Play listing version for the package in `tracked-version/package.txt` and compares it with `tracked-version/version.txt`. A changed version opens or comments on a GitHub issue, then records the newly observed version. The issue explains how to provide that version's APK for decompilation. Google Play listing metadata does not give this workflow a public APK download URL.

The workflow needs the repository's default `GITHUB_TOKEN` with **Issues: write** and **Contents: write** permissions. It tries to apply the `release-watch` label; if that label does not exist, it creates the issue without it.

JADX output is approximate and can contain errors, especially for obfuscated code and Kotlin coroutine methods. It is useful for code recovery and review, but not a substitute for the original source, build files, signing key, or repository history.
