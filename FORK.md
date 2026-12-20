# This fork of Markpad

[Markpad](https://github.com/sftwrdotdev/Markpad) with two changes, kept until
upstream has its own answer to both. Each is offered upstream on its own.

| Change | Branch | Upstream |
|---|---|---|
| A bare `[[Note]]` (and `[[Note\|alias]]`) is a link when `Note.md` is beside the document; otherwise it stays text, so `[[1]]` citations are untouched | `feature/wikilinks-to-existing-notes` | not proposed yet |
| `onepassword://` links open the 1Password app | `feature/onepassword-links` | not proposed yet ([#1056](https://github.com/sftwrdotdev/Markpad/issues/1056) asked for other schemes and was declined) |

Both branches start from upstream `master`, so each can become an upstream
pull request as it is. This repository's `master` is upstream plus these
branches, plus the files below.

## What else differs from upstream

- `.github/workflows/fork-release.yml`: Windows x64 releases, versioned
  `<upstream version>-leon-thrane.<n>`, signed for the built-in updater with
  this fork's own key. The key is read from 1Password inside the protected
  `release` environment by a job that builds nothing.
- `.github/workflows/fork-sync.yml`: every Monday, opens a pull request when
  upstream has published a release that `master` does not contain.
- `fork/tauri.fork.json`: points the updater at this fork's releases, with
  this fork's public key. Applied at build time, so upstream's
  `src-tauri/tauri.conf.json` is unchanged.
- Upstream's `build.yml` and `publish-packages.yml` are switched off in this
  repository's Actions settings, not edited.

## Installing

Download `Markpad_<version>_x64-setup.exe` from the
[latest release](https://github.com/lthrane/Markpad/releases/latest) and run
it. It installs over upstream Markpad. The installer is not
Authenticode-signed, so Windows SmartScreen calls it an unrecognized app.

Once installed, the app offers this fork's later releases itself.

## Shutting the fork down

When upstream has both changes: install upstream's release, then archive or
delete this repository. Upstream's updater key differs from this fork's, so
an install of this fork never updates itself to upstream's builds.
