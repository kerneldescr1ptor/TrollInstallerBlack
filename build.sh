#!/usr/bin/env bash
# Build TrollInstallerBlack (Objective-C port) with TheosWin on Windows.
# Run from MSYS2 bash: bash build.sh
set -e

cd "$(dirname "$0")" || exit 1

export THEOS="${THEOS:-/c/dev/theos/theos}"
export MSYS2_ARG_CONV_EXCL="-install_name;-dylib_install_name;/Library;/var;/usr"
export PATH="$THEOS/toolchain/windows/iphone/bin:$THEOS/bin:/c/dev/theos/tools-bin:/usr/bin:/bin"
LDID=/c/dev/theos/tools-bin/ldid

make clean >/dev/null 2>&1 || true
make THEOS="$THEOS"

APP=".theos/obj/debug/TrollInstallerBlack.app"
mkdir -p "$APP/Frameworks"
cp Libs/*.dylib "$APP/Frameworks/"
chmod +x "$APP/TrollInstallerBlack" "$APP/Frameworks/"*.dylib

# Defaults key used by the original project for the fake team ID signature.
cp ent.plist "$APP/ent.plist"
"$LDID" -S"ent.plist" "$APP/TrollInstallerBlack"
for dylib in "$APP/Frameworks/"*.dylib; do
	"$LDID" -S "$dylib"
done
chmod +x "$APP/TrollInstallerBlack" "$APP/Frameworks/"*.dylib

rm -rf Payload packages/TrollInstallerBlack.ipa
mkdir -p Payload
cp -r "$APP" Payload/
chmod +x Payload/TrollInstallerBlack.app/TrollInstallerBlack Payload/TrollInstallerBlack.app/Frameworks/*.dylib
python zip_ipa.py packages/TrollInstallerBlack.ipa Payload
echo "IPA: $(pwd)/packages/TrollInstallerBlack.ipa"
