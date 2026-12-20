#!/bin/zsh
# Creates Bird Flame's Play upload key and android/key.properties.
# The password is typed here and never printed. Keep a backup of the
# .jks file and its password: losing them means asking Google to reset
# the upload key.
set -e

KEYSTORE="$HOME/birdflame-upload.jks"
PROPS="$(cd "$(dirname "$0")/.." && pwd)/android/key.properties"

if [[ -e "$KEYSTORE" ]]; then
  echo "A key already exists at $KEYSTORE; nothing done."
  exit 1
fi

read -s "PASS?Choose a password for the upload key (6+ characters): "; echo
read -s "PASS2?Type it again: "; echo
if [[ "$PASS" != "$PASS2" || ${#PASS} -lt 6 ]]; then
  echo "Passwords differ or are too short; nothing done."
  exit 1
fi

keytool -genkeypair -v \
  -keystore "$KEYSTORE" -storetype JKS \
  -alias upload -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$PASS" -keypass "$PASS" \
  -dname "CN=Bird Flame, O=Yacouba SANTARA, C=ML" >/dev/null

umask 077
cat > "$PROPS" <<EOF
storePassword=$PASS
keyPassword=$PASS
keyAlias=upload
storeFile=$KEYSTORE
EOF

unset PASS PASS2
echo "Done: key at $KEYSTORE, settings in $PROPS"
