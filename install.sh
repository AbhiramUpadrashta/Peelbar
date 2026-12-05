#!/bin/bash
# Peelbar installer — downloads the latest Peelbar and puts it in Applications.
# Usage:  curl -fsSL https://zestaro.foo.ng/Peelbar/install.sh | bash
# Copyright © 2026 Abhiram Upadrashta — MIT License
set -e
URL="https://github.com/AbhiramUpadrashta/Peelbar/releases/latest/download/Peelbar.zip"
DEST="/Applications"
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }

echo "▸ Downloading Peelbar…"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --proto '=https' -o "$TMP/Peelbar.zip" "$URL"
curl -fsSL --proto '=https' -o "$TMP/Peelbar.zip.sha256" "$URL.sha256"

echo "▸ Checking the download…"
WANT="$(awk '{print $1}' "$TMP/Peelbar.zip.sha256")"
HAVE="$(shasum -a 256 "$TMP/Peelbar.zip" | awk '{print $1}')"
[ -n "$WANT" ] && [ "$WANT" = "$HAVE" ] || { echo "✖ The download doesn't match its checksum — nothing was installed."; exit 1; }
mkdir "$TMP/x"; ditto -x -k "$TMP/Peelbar.zip" "$TMP/x"
[ -d "$TMP/x/Peelbar.app" ] && [ ! -L "$TMP/x/Peelbar.app" ] || { echo "✖ Unexpected download contents — nothing was installed."; exit 1; }
ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$TMP/x/Peelbar.app/Contents/Info.plist" 2>/dev/null || true)"
[ "$ID" = "com.abhiramupadrashta.Barveil" ] || { echo "✖ Unexpected app in the download — nothing was installed."; exit 1; }
codesign --verify --deep --strict "$TMP/x/Peelbar.app" 2>/dev/null || { echo "✖ The app's signature is broken — nothing was installed."; exit 1; }

echo "▸ Installing to $DEST"
pkill -x Barveil 2>/dev/null || true; pkill -x Peelbar 2>/dev/null || true
rm -rf "$DEST/Barveil.app" "$DEST/Peelbar.app"
ditto "$TMP/x/Peelbar.app" "$DEST/Peelbar.app"
xattr -dr com.apple.quarantine "$DEST/Peelbar.app" 2>/dev/null || true

open "$DEST/Peelbar.app"
echo "✅ Peelbar is installed in $DEST and running — look for | and › in your menu bar."
