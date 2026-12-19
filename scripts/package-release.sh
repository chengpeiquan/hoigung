#!/bin/zsh

set -euo pipefail

root_dir=${0:A:h:h}
release_dir="$root_dir/build/release"
working_dir=$(mktemp -d -t hoigung-package)
read_write_image="$working_dir/Hoigung-rw.dmg"
mounted_volume=""

cleanup() {
    if [[ -n "$mounted_volume" ]]; then
        hdiutil detach "$mounted_volume" >/dev/null 2>&1 || true
    fi
    rm -rf "$working_dir"
}
trap cleanup EXIT

mkdir -p "$release_dir"
xcodebuild -project "$root_dir/Hoigung.xcodeproj" -scheme Hoigung -configuration Release \
    -destination 'generic/platform=macOS' -derivedDataPath "$working_dir/DerivedData" \
    -archivePath "$working_dir/Hoigung.xcarchive" archive

app_path="$working_dir/Hoigung.xcarchive/Products/Applications/Hoigung.app"
staging_dir="$working_dir/staging"
mkdir -p "$staging_dir/.background"
ditto "$app_path" "$staging_dir/Hoigung.app"
ln -s /Applications "$staging_dir/Applications"

background_svg="$working_dir/Hoigung-install.svg"
cat > "$background_svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1360" height="724" viewBox="0 0 680 362">
  <rect width="680" height="362" fill="#f4f3ef"/>
  <text x="340" y="78" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, sans-serif" font-size="30" font-weight="600" fill="#171717">Install Hoigung</text>
  <text x="340" y="108" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, sans-serif" font-size="17" fill="#6d6d6d">Drag to Applications</text>
  <path d="M 245 225 H 435" fill="none" stroke="#8f8f8f" stroke-width="2.5" stroke-linecap="round"/>
  <path d="M 410 200 L 435 225 L 410 250" fill="none" stroke="#8f8f8f" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
SVG
background_png_2x="$working_dir/Hoigung-install@2x.png"
rsvg-convert -w 1360 -h 724 "$background_svg" -o "$background_png_2x"
sips -s dpiWidth 144 -s dpiHeight 144 "$background_png_2x" \
    --out "$staging_dir/.background/Hoigung-install.png" >/dev/null
chflags hidden "$staging_dir/.background" "$staging_dir/.background/Hoigung-install.png"

hdiutil create -size 24m -fs HFS+ -volname Hoigung "$read_write_image" >/dev/null
attach_output=$(hdiutil attach -nobrowse -readwrite "$read_write_image")
mounted_volume=$(printf '%s\n' "$attach_output" | awk -F '\t' '/\/Volumes\// { print $NF; exit }')
[[ -n "$mounted_volume" ]]
mounted_volume_name=${mounted_volume##*/}
ditto "$staging_dir/Hoigung.app" "$mounted_volume/Hoigung.app"
ln -s /Applications "$mounted_volume/Applications"
mkdir -p "$mounted_volume/.background"
cp "$staging_dir/.background/Hoigung-install.png" "$mounted_volume/.background/Hoigung-install.png"

if [[ "${CI:-}" != "true" ]]; then
    osascript <<APPLESCRIPT || echo "Warning: Finder layout skipped"
tell application "Finder"
    tell disk "$mounted_volume_name"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set bounds of container window to {240, 150, 920, 580}
        set viewOptions to the icon view options of container window
        set icon size of viewOptions to 96
        set arrangement of viewOptions to not arranged
        set background picture of viewOptions to POSIX file "$mounted_volume/.background/Hoigung-install.png"
        set position of item "Hoigung.app" to {170, 225}
        set position of item "Applications" to {510, 225}
        update without registering applications
        delay 2
        close
        delay 2
    end tell
end tell
APPLESCRIPT
fi

chflags hidden "$mounted_volume/.background" "$mounted_volume/.background/Hoigung-install.png"
sync
hdiutil detach "$mounted_volume" >/dev/null
mounted_volume=""
hdiutil convert "$read_write_image" -format UDZO -ov -o "$release_dir/Hoigung.dmg" >/dev/null
ditto -c -k --sequesterRsrc --keepParent "$app_path" "$release_dir/Hoigung.zip"
codesign --verify --deep --strict "$app_path"
unzip -tq "$release_dir/Hoigung.zip"
hdiutil verify "$release_dir/Hoigung.dmg" >/dev/null
echo "Created $release_dir/Hoigung.dmg and Hoigung.zip"
