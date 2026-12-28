# Rebuild Nth-Nota

This Android debug build procedure uses the [December 28, 2026 snapshot](https://github.com/bdredenbach/Nth-Nota/tree/73974c3db541576660e69e860a103886c61af5ab) of `codex/nota-chat-gateway`. The original source commit is `73974c3db541576660e69e860a103886c61af5ab`. The recovery branch keeps that commit as its parent. The script checks the committed tree and required files, then exports that exact revision when requested. It ignores local source edits.

## Recover on a new machine

Use a full Git clone, Bash and tar on Linux or WSL. Use a new path for each build. Install the matching tools in the same environment as the shell.

Node 22 with npm, Python 3 with the sqlite3 module, JDK 17, installed Gradle 8.13, Android platform 36 and Build Tools 36.0.0. Set ANDROID_HOME and put the SDK command-line tools and Build Tools on PATH. Install the matching platform packages and accept their licenses. Gradle needs access to the configured repositories or a complete dependency cache.

```bash
git clone --branch recovery/rebuild-20261228 https://github.com/bdredenbach/Nth-Nota.git
cd Nth-Nota
bash rebuild.sh check
bash rebuild.sh build ../Nth-Nota-restored
```

The check is read-only. The build creates a new source export and leaves it for inspection, including after a failure. It never replaces an existing directory. A passing source check only establishes Git object integrity and required file presence. Check the actual result of a new build before treating the snapshot as tested.

## Verify the result

Find the test package at `android/app/build/outputs/apk/debug/app-debug.apk` inside the export. A debug key may differ between machines. Preserve the original signing or upload key and its unlock information in separate protected backups. Compare certificates before installing over an existing app. Never commit credentials or user data.

This 0.15.0 snapshot includes gateway changes beyond main. Run `python3 -c 'import sqlite3'` before the npm tests. The prepare step supplies the vendor files missing from a clean checkout and checks their hashes against tools/vendor-manifest.json. Keep a tested npm cache because the repository has no lockfile. The preview uses a separate application ID. The web app lives in dist/. Restore service configuration independently for connected features. See the v0.15.0 release for an earlier packaged copy and checksum.

## Keep an independent copy

From the full clone, create a new bundle outside the repository and verify it. Store it on an independent protected drive. Git bundles omit untracked files, service data, LFS object content and release attachments. Keep those separately if needed.

```bash
git bundle create ../Nth-Nota-20261228.bundle --branches --tags --remotes
git bundle verify ../Nth-Nota-20261228.bundle
```

The recovery revision is fixed. After new work, back up the updated branches and repeat the clean build against a newly reviewed revision.
