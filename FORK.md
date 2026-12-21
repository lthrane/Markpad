# This fork of Markpad

[Markpad](https://github.com/sftwrdotdev/Markpad) with two changes, kept until
upstream has its own answer to both. Each is offered upstream on its own.

| Change | Branch | Upstream |
|---|---|---|
| A bare `[[Note]]` (and `[[Note\|alias]]`) is a link when `Note.md` is beside the document; otherwise it stays text, so `[[1]]` citations are untouched | `feature/wikilinks-to-existing-notes` | proposed in [#1168](https://github.com/sftwrdotdev/Markpad/issues/1168) |
| `onepassword://` links open the 1Password app | `feature/onepassword-links` | proposed as a narrower case in [#1056](https://github.com/sftwrdotdev/Markpad/issues/1056#issuecomment-7922527258), which asked for user-chosen schemes and was declined |

Both branches start from upstream `master`, so each can become an upstream
pull request as it is. This repository's `master` is upstream plus these
branches, plus the files below.

## What else differs from upstream

- `.github/workflows/fork-release.yml`: Windows x64 releases, versioned
  `<upstream version>-leon-thrane.<n>`, signed for the built-in updater with
  this fork's own key and Authenticode-signed with Leon Thrane's own
  code-signing certificate. The keys are read from 1Password inside the
  protected `release` environment by a job that compiles nothing: it packages
  the installer from the app the build job compiled, signing as it goes
  (`fork/sign-pe.sh`), and checks every signature (`fork/verify-pe.sh`).
- `.github/workflows/fork-sync.yml`: every Monday, opens a pull request when
  upstream has published a release that `master` does not contain.
- `fork/tauri.fork.json`: points the updater at this fork's releases, with
  this fork's public key. Applied at build time, so upstream's
  `src-tauri/tauri.conf.json` is unchanged.
- `.github/workflows/test_build.yml`: the macOS entry is removed from the
  platform matrix (the fork ships Windows only, and macOS runners often never
  picked the job up). Linux and Windows still build on every push.
- Upstream's `build.yml` and `publish-packages.yml` are switched off in this
  repository's Actions settings, not edited.

## Installing

Download `Markpad_<version>_x64-setup.exe` from the
[latest release](https://github.com/lthrane/Markpad/releases/latest) and run
it. It installs over upstream Markpad. The installer and the app are signed with a
self-signed certificate (`CN=Leon Thrane (Markpad)`) that only Leon's own
Windows App Control policy trusts, so Windows SmartScreen still calls the
installer an unrecognized app.

Once installed, the app offers this fork's later releases itself.

## Shutting the fork down

When upstream has both changes: install upstream's release, then archive or
delete this repository. Upstream's updater key differs from this fork's, so
an install of this fork never updates itself to upstream's builds.
