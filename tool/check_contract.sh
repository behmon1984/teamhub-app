#!/usr/bin/env bash
# Verifies the vendored API contract.
#
#   bash tool/check_contract.sh                 # sha256 in contract/SOURCE must
#                                               # match contract/openapi.yaml
#   bash tool/check_contract.sh <teamhub-repo>  # additionally diff against
#                                               # <teamhub-repo>/docs/openapi.yaml
#
# Exit 0: ok. Exit 1: checksum mismatch, drift, or missing file.
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
spec="$root/contract/openapi.yaml"
source_file="$root/contract/SOURCE"

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

for f in "$spec" "$source_file"; do
  if [ ! -f "$f" ]; then
    echo "check_contract: missing $f" >&2
    exit 1
  fi
done

expected="$(sed -n 's/^sha256:[[:space:]]*//p' "$source_file" | head -n1 | tr -d '[:space:]')"
if [ -z "$expected" ]; then
  echo "check_contract: no 'sha256:' line in contract/SOURCE" >&2
  exit 1
fi

actual="$(sha256_of "$spec")"
if [ "$expected" != "$actual" ]; then
  echo "check_contract: contract/openapi.yaml does not match contract/SOURCE" >&2
  echo "  expected sha256: $expected" >&2
  echo "  actual   sha256: $actual" >&2
  echo "  Do not edit the contract by hand; re-vendor it from the teamhub repo." >&2
  exit 1
fi
echo "check_contract: sha256 ok ($actual)"

if [ $# -ge 1 ]; then
  upstream="$1/docs/openapi.yaml"
  if [ ! -f "$upstream" ]; then
    echo "check_contract: $upstream not found" >&2
    exit 1
  fi
  if diff -u "$spec" "$upstream" >/dev/null 2>&1; then
    echo "check_contract: no drift against $upstream"
  else
    echo "check_contract: DRIFT between contract/openapi.yaml and $upstream" >&2
    diff -u "$spec" "$upstream" | head -n 60 >&2
    exit 1
  fi
fi
exit 0
