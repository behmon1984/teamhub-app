#!/usr/bin/env bash
# One-time release key setup for your GitHub repository. Run ONCE:
#
#   REPO=owner/name bash tool/make_release_key.sh          # refuses if secrets exist
#   REPO=owner/name FORCE=1 bash tool/make_release_key.sh  # replaces secrets AND key
#
# Generates a random keystore + passwords, sets the four GitHub Actions
# secrets (read from files on stdin, never argv), keeps a backup under
# $BACKUP_DIR (default ~/.secrets/teamhub-app) and prints only the SHA-256
# fingerprint. Nothing secret is ever printed.
set -euo pipefail

REPO="${REPO:?set REPO=owner/name (the GitHub repository that builds releases)}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/.secrets/teamhub-app}"
ALIAS="teamhub"
SECRETS=(ANDROID_KEYSTORE_BASE64 ANDROID_STORE_PASSWORD ANDROID_KEY_PASSWORD ANDROID_KEY_ALIAS)

for tool in gh keytool openssl base64; do
  command -v "$tool" >/dev/null || { echo "missing tool: $tool" >&2; exit 1; }
done
gh auth status >/dev/null 2>&1 || { echo "gh is not authenticated" >&2; exit 1; }

# Refuse to overwrite existing secrets (and the local backup) unless FORCE=1.
if [ "${FORCE:-0}" != "1" ]; then
  existing=$(gh secret list --repo "$REPO" | awk '{print $1}')
  for name in "${SECRETS[@]}"; do
    if grep -qx "$name" <<<"$existing"; then
      echo "secret $name already exists on $REPO; set FORCE=1 to replace it" >&2
      exit 1
    fi
  done
  if [ -e "$BACKUP_DIR/upload-keystore.jks" ]; then
    echo "backup already exists in $BACKUP_DIR; set FORCE=1 to replace it" >&2
    exit 1
  fi
fi

umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

openssl rand -hex 24 | tr -d '\n' > "$work/store_password"
# PKCS12 keystores ignore a separate key password (keytool warns and uses the store
# password), so the key password MUST equal the store password or release signing fails.
cp "$work/store_password" "$work/key_password"
printf '%s' "$ALIAS" > "$work/key_alias"

rm -f "$work/upload-keystore.jks"
keytool -genkeypair -v \
  -keystore "$work/upload-keystore.jks" \
  -storetype PKCS12 \
  -alias "$ALIAS" \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "${DNAME:-CN=TeamHub}" \
  -storepass:file "$work/store_password" \
  -keypass:file "$work/key_password" >/dev/null 2>&1

base64 -w0 "$work/upload-keystore.jks" > "$work/keystore_b64"

# Back up BEFORE touching GitHub, so a failure below never loses the key.
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
cp "$work/upload-keystore.jks" "$BACKUP_DIR/upload-keystore.jks"
{
  echo "storePassword=$(cat "$work/store_password")"
  echo "keyPassword=$(cat "$work/key_password")"
  echo "keyAlias=$ALIAS"
} > "$BACKUP_DIR/key.properties.txt"
chmod 600 "$BACKUP_DIR/upload-keystore.jks" "$BACKUP_DIR/key.properties.txt"

# Secrets go in through stdin (a file), never through argv.
gh secret set ANDROID_KEYSTORE_BASE64 --repo "$REPO" < "$work/keystore_b64"
gh secret set ANDROID_STORE_PASSWORD  --repo "$REPO" < "$work/store_password"
gh secret set ANDROID_KEY_PASSWORD    --repo "$REPO" < "$work/key_password"
gh secret set ANDROID_KEY_ALIAS       --repo "$REPO" < "$work/key_alias"

# The certificate fingerprint is public information.
keytool -list -v -keystore "$work/upload-keystore.jks" \
  -storepass:file "$work/store_password" -alias "$ALIAS" 2>/dev/null \
  | grep -i "SHA256:" | sed 's/^[[:space:]]*//'

echo "done"
