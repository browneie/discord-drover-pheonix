#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")"

UPSTREAM=https://github.com/aymanHS-code/discord-drover-mac.git
UPSTREAM_REF=6a5c322
DST="${DST:-$HOME/Applications/Discord-Drover-Phoenix.app}"

SRC=$(ls -d "$HOME/Library/Application Support/discord"/phoenix-*/Discord.app 2>/dev/null | sort -V | tail -1 || true)
[[ -n "$SRC" ]] || { echo "Phoenix not found. Turn it on in Discord: Settings > Phoenix."; exit 1; }

ID="${CODESIGN_ID:-$(security find-identity -v -p codesigning | awk '/Apple Development|Developer ID Application/ {print $2; exit}')}"
[[ -n "$ID" ]] || { echo "No Apple Development signing identity found. See README."; exit 1; }

sign() {
  for _ in 1 2 3; do
    codesign --force --sign "$ID" --options runtime --timestamp=none "$@" && return 0
    sleep 2
  done
  return 1
}

echo "Phoenix: $SRC"

[[ -d upstream ]] || git clone -q "$UPSTREAM" upstream
git -C upstream fetch -q origin
git -C upstream checkout -q "$UPSTREAM_REF"
make -C upstream dylib

mkdir -p build
clang -O2 -arch arm64 -o build/launcher phoenix_launcher.c
clang -O2 -arch arm64 -dynamiclib -o build/phoenix_shim.dylib phoenix_shim.c

pkill -f "$DST/Contents/MacOS/" || true
rm -rf "$DST"
mkdir -p "$(dirname "$DST")"
ditto "$SRC" "$DST"
xattr -cr "$DST"

cp upstream/drover_direct.dylib build/phoenix_shim.dylib "$DST/Contents/Frameworks/"
cp upstream/drover-packet.bin "$DST/Contents/Resources/"
mv "$DST/Contents/MacOS/Discord" "$DST/Contents/MacOS/Discord-real"
cp build/launcher "$DST/Contents/MacOS/Discord"
rm -f "$DST/Contents/embedded.provisionprofile"
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName Discord Drover Phoenix" "$DST/Contents/Info.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string Discord Drover Phoenix" "$DST/Contents/Info.plist"

sign "$DST/Contents/Frameworks/drover_direct.dylib"
sign "$DST/Contents/Frameworks/phoenix_shim.dylib"
sign --entitlements entitlements.plist "$DST/Contents/MacOS/Discord-real"
sign --entitlements entitlements.plist "$DST/Contents/MacOS/Discord"
sign --entitlements entitlements.plist "$DST"

: > /tmp/discord-drover.log
echo "Installed: $DST"
open -n "$DST"
