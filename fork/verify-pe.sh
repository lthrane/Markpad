#!/usr/bin/env bash
# Checks that each Windows executable given carries a valid Authenticode
# signature from this fork's certificate: chaining to AUTHENTICODE_ROOT (PEM),
# with AUTHENTICODE_SUBJECT in the signer's subject, and timestamped. The
# Windows App Control policy trusts exactly that root and subject.
set -euo pipefail
: "${AUTHENTICODE_ROOT:?}" "${AUTHENTICODE_SUBJECT:?}"
tsa_roots=${AUTHENTICODE_TSA_ROOTS:-/etc/ssl/certs/ca-certificates.crt}

# osslsigncode prints a subject as `CN=a,O=b` or, built against older
# OpenSSL, `/CN=a/O=b`: compare its parts, not the line.
has_signer() {
	sed -n 's/^[[:space:]]*Subject: //p' <<<"$1" | sed 's|^/||; s|[/,]|\n|g' | grep -qxF "$AUTHENTICODE_SUBJECT"
}

for file in "$@"; do
	out=$(osslsigncode verify -CAfile "$AUTHENTICODE_ROOT" -TSA-CAfile "$tsa_roots" -in "$file" 2>&1) || {
		printf '%s\n' "$out" >&2; echo "::error::Not validly signed: $file" >&2; exit 1; }
	grep -q '^Signature verification: ok' <<<"$out" &&
		grep -q 'Timestamp Server Signature verification: ok' <<<"$out" &&
		has_signer "$out" || {
		printf '%s\n' "$out" >&2; echo "::error::Signature, timestamp or signer wrong: $file" >&2; exit 1; }
	echo "Verified $file" >&2
done
