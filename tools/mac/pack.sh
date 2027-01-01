#!/bin/bash
# tools/mac/pack.sh RAW.zip OUT.zip     Only on a Mac (release.yml does it).
# Takes what Godot exported on Linux and makes the download: the sharp icon, the papers, a signature without a name, a zip that keeps all of it.
# There is no paid Apple account, so nobody vouches for the game: the first start is Ctrl-click, Open (docs/README-MAC.txt).
set -euo pipefail
raw=$1; out=$2; w=$(mktemp -d); here=$(cd "$(dirname "$0")/../.." && pwd)
mkdir "$w/Do Not Open"; ditto -x -k "$raw" "$w/raw"; app=$(find "$w/raw" -maxdepth 2 -name "*.app" | head -1); mv "$app" "$w/Do Not Open/Do Not Open.app"; app="$w/Do Not Open/Do Not Open.app"
bin="$app/Contents/MacOS/$(/usr/libexec/PlistBuddy -c 'Print CFBundleExecutable' "$app/Contents/Info.plist")"
[ "$(plutil -extract LSEnvironment.MVK_CONFIG_VK_SEMAPHORE_SUPPORT_STYLE raw "$app/Contents/Info.plist")" = 0 ] # why: tools/mac/try.sh
chmod 755 "$bin"; lipo "$bin" -verify_arch x86_64 arm64; lipo -info "$bin"
mkdir "$w/i.iconset"; for s in 16 32 128 256 512; do sips -z $s $s "$here/art/icon_mac.png" --out "$w/i.iconset/icon_${s}x$s.png" >/dev/null; d=$((s*2)); sips -z $d $d "$here/art/icon_mac.png" --out "$w/i.iconset/icon_${s}x$s@2x.png" >/dev/null; done
iconutil -c icns "$w/i.iconset" -o "$app/Contents/Resources/icon.icns"
plutil -lint "$app/Contents/Info.plist"; xattr -cr "$app"
codesign --force --deep --sign - "$app"; codesign --verify --deep --strict --verbose=2 "$app"
cp "$here/docs/README-MAC.txt" "$w/Do Not Open/READ ME.txt"; l="$w/Do Not Open/Licences"; mkdir -p "$l/Fonts"
cp "$here/CREDITS.md" "$l/CREDITS.txt"; cp "$here/LICENSE" "$l/DO-NOT-OPEN.txt"; cp "$here/docs/licences/GODOT.txt" "$l/"; cp "$here"/art/fonts/licences/* "$l/Fonts/"; cp "$here/game/assets/fonts/OFL.txt" "$l/Fonts/ALL FONTS.txt"
rm -f "$out"; ditto -c -k --norsrc --keepParent "$w/Do Not Open" "$out"; ls -l "$out"; du -sh "$app"; rm -rf "$w"
