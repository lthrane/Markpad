#!/usr/bin/env bash
# Authenticode-signs one Windows executable in place with this fork's
# code-signing certificate, for Tauri's bundle.windows.signCommand (the app,
# the NSIS uninstaller and the installer each come through here).
#
# AUTHENTICODE_KEY: path of the PKCS#8 PEM private key (kept in RAM)
# AUTHENTICODE_CHAIN: path of the PEM certificate chain, leaf first
# AUTHENTICODE_LOG: optional; each signed file's path is appended to it, so the
#   workflow can tell the NSIS uninstaller (signed in a temporary file) was
#   signed. With AUTHENTICODE_ROOT and AUTHENTICODE_SUBJECT set, each file is
#   checked with verify-pe.sh straight after signing.
# AUTHENTICODE_TIMESTAMP_URL: an RFC 3161 server, so Windows still calls the
#   signature valid after the certificate expires
set -euo pipefail

file=$1
: "${AUTHENTICODE_KEY:?}" "${AUTHENTICODE_CHAIN:?}"
url=${AUTHENTICODE_TIMESTAMP_URL:-http://timestamp.digicert.com}

# osslsigncode writes a new file and won't overwrite one.
work=$(mktemp -d "$(dirname "$file")/.signing.XXXXXX")
trap 'rm -rf "$work"' EXIT
signed=$work/$(basename "$file")
osslsigncode sign -h sha256 \
	-certs "$AUTHENTICODE_CHAIN" -key "$AUTHENTICODE_KEY" \
	-n Markpad -i "https://github.com/${GITHUB_REPOSITORY:-lthrane/Markpad}" \
	-ts "$url" \
	-in "$file" -out "$signed" >&2
if [ -n "${AUTHENTICODE_ROOT:-}" ]; then
	"$(dirname "$0")/verify-pe.sh" "$signed"
fi
mv -f "$signed" "$file"
if [ -n "${AUTHENTICODE_LOG:-}" ]; then
	printf '%s\n' "$file" >> "$AUTHENTICODE_LOG"
fi
echo "Signed $file" >&2
