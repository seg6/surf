#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
if [[ $# -gt 1 || ( $# -eq 1 && ! "$1" =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ ) ]]; then
  echo "Usage: bash build-ios5.sh [iPad IPv4 address or hostname]" >&2
  exit 2
fi
ios="$root/client/ios"
sdk="$root/native/buildenv/sdk/iPhoneOS8.0.sdk"
if [[ ! -d "$sdk" ]]; then bash native/buildenv/fetch-sdk.sh; fi
export VERSION="$(cat VERSION)" COMPATIBILITY_VERSION="$(cat COMPATIBILITY_VERSION)"
bash "$ios/render-versioned-files.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
app="$work/SurfIOS511.app"
mkdir "$app"
cp "$ios/Resources/Info.plist" "$app/"
cp "$ios/Resources/Lucide.ttf" "$ios/Resources/brand-mark.png" "$app/"
cp "$ios/Resources/icon-72.png" "$app/Icon-72.png"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIdentifier space.seg6.surf.ios511' \
  -c 'Set :CFBundleExecutable SurfIOS511' -c 'Set :CFBundleDisplayName Surf iOS 5.1.1' \
  -c 'Set :MinimumOSVersion 5.1.1' -c 'Delete :CFBundleURLTypes' "$app/Info.plist"
objects=()
for source in "$ios"/Classes/*.m "$ios"/Classes/*.c "$ios"/Classes/quirc/*.c \
  "$root"/client/core/src/{core,diagnostics,frame,h264,input,media,protocol,session}.c; do
  [[ -f "$source" && "${source##*/}" != RBActionActivity.m ]] || continue
  flags=()
  [[ "$source" != *.m ]] || flags+=(-fobjc-arc)
  object="$work/${#objects[@]}.o"
  clang -target armv7-apple-ios5.1.1 -marm -O2 -isysroot "$sdk" \
    -I"$root/client/core/include" -DSURF_IOS5_STARTUP=1 \
    "-DRBAppVersion=@\"$VERSION\"" "-DRBCompatibilityVersion=@\"$COMPATIBILITY_VERSION\"" \
    ${flags[@]+"${flags[@]}"} -c "$source" -o "$object"
  objects+=("$object")
done
frameworks=()
for framework in UIKit Foundation CoreFoundation CoreGraphics QuartzCore ImageIO Security CFNetwork AudioToolbox CoreMedia CoreVideo OpenGLES MessageUI AVFoundation; do
  frameworks+=(-framework "$framework")
done
xcrun ld -arch armv7 -ios_version_min 5.1.1 -syslibroot "$sdk" -e _surf_start \
  -o "$app/SurfIOS511" "${objects[@]}" "${frameworks[@]}" -lSystem -lobjc
commands="$(xcrun otool -l "$app/SurfIOS511")"
if ! grep -q 'LC_UNIXTHREAD' <<<"$commands" || grep -q 'LC_MAIN' <<<"$commands"; then
  echo 'Der Linker hat keinen iOS-5-kompatiblen Einstiegspunkt erzeugt.' >&2
  exit 1
fi
sed 's/space\.seg6\.surf/space.seg6.surf.ios511/g' \
  "$ios/Resources/Surf.entitlements" > "$work/SurfIOS511.entitlements"
codesign --force --sign - --digest-algorithm=sha1,sha256 \
  --entitlements "$work/SurfIOS511.entitlements" "$app"
codesign --verify "$app"
mkdir -p "$root/build-ios5"
ditto "$app" "$root/build-ios5/SurfIOS511.app"
echo "Built: $root/build-ios5/SurfIOS511.app"
if [[ $# -eq 1 ]]; then
  tar -C "$work" -cf - SurfIOS511.app | ssh -o HostKeyAlgorithms=+ssh-rsa "root@$1" \
    'cd /Applications && tar -xf - && chmod 755 SurfIOS511.app/SurfIOS511'
  echo 'Installed Surf iOS 5.1.1. Restart the iPad if the icon is missing.'
fi
