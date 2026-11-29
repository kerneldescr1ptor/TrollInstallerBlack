#!/usr/bin/env bash
# Build TrollInstallerDark (Objective-C port) with TheosWin on Windows.
# Run from MSYS2 bash: bash build.sh
set -e

cd "$(dirname "$0")" || exit 1

export THEOS="${THEOS:-/c/dev/theos/theos}"
export MSYS2_ARG_CONV_EXCL="-install_name;-dylib_install_name;/Library;/var;/usr"
export PATH="$THEOS/toolchain/windows/iphone/bin:$THEOS/bin:/c/dev/theos/tools-bin:/usr/bin:/bin"
LDID=/c/dev/theos/tools-bin/ldid

make clean >/dev/null 2>&1 || true
make THEOS="$THEOS"

APP=".theos/obj/debug/TrollInstallerDark.app"
mkdir -p "$APP/Frameworks"
cp Libs/*.dylib "$APP/Frameworks/"
chmod +x "$APP/TrollInstallerDark" "$APP/Frameworks/"*.dylib

# Defaults key used by the original project for the fake team ID signature.
cp ent.plist "$APP/ent.plist"
"$LDID" -S"ent.plist" "$APP/TrollInstallerDark"
for dylib in "$APP/Frameworks/"*.dylib; do
	"$LDID" -S "$dylib"
done
chmod +x "$APP/TrollInstallerDark" "$APP/Frameworks/"*.dylib

rm -rf Payload packages/TrollInstallerDark.ipa
mkdir -p Payload
cp -r "$APP" Payload/
chmod +x Payload/TrollInstallerDark.app/TrollInstallerDark Payload/TrollInstallerDark.app/Frameworks/*.dylib
python zip_ipa.py packages/TrollInstallerDark.ipa Payload
echo "IPA: $(pwd)/packages/TrollInstallerDark.ipa"
