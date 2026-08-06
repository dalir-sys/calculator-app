#!/usr/bin/env bash
# Generates a release signing keystore and the matching key.properties file.
# Both outputs are git-ignored (see android/.gitignore) — never commit them.
#
# Usage:
#   ./android/generate-keystore.sh [store_password] [key_password] [alias]
#
# After running, `flutter build apk --release` (with the Android SDK installed)
# will produce an APK signed with this keystore. Store the passwords securely.
set -euo pipefail

STORE_PASS="${1:-changeit}"
KEY_PASS="${2:-$STORE_PASS}"
ALIAS="${3:-upload}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEYSTORE="$SCRIPT_DIR/app/upload-keystore.jks"

if [ -f "$KEYSTORE" ]; then
  echo "Keystore already exists at $KEYSTORE — delete it first to regenerate."
  exit 0
fi

keytool -genkeypair -v \
  -keystore "$KEYSTORE" \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias "$ALIAS" \
  -storepass "$STORE_PASS" -keypass "$KEY_PASS" \
  -dname "CN=Calculator Suite, OU=Dev, O=CalcSuite, L=NA, ST=NA, C=US"

cat > "$SCRIPT_DIR/key.properties" <<EOF
storePassword=$STORE_PASS
keyPassword=$KEY_PASS
keyAlias=$ALIAS
storeFile=upload-keystore.jks
EOF

echo "Created $KEYSTORE and $SCRIPT_DIR/key.properties"
