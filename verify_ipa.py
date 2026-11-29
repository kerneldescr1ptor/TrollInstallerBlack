#!/usr/bin/env python3
import os
import plistlib
import sys
import zipfile

path = sys.argv[1]
with zipfile.ZipFile(path) as zf:
    for info in zf.infolist():
        print("%10s  %s" % (oct(info.external_attr >> 16), info.filename))
    names = {info.filename for info in zf.infolist()}
required = {
    "Payload/TrollInstallerDark.app/Info.plist",
    "Payload/TrollInstallerDark.app/TrollInstallerDark",
    "Payload/TrollInstallerDark.app/TrollStore.tar",
    "Payload/TrollInstallerDark.app/Frameworks/libxpf.dylib",
    "Payload/TrollInstallerDark.app/Frameworks/libgrabkernel2.dylib",
}
missing = sorted(required - names)
if missing:
    raise SystemExit("missing: " + ", ".join(missing))
with zipfile.ZipFile(path) as zf:
    info = plistlib.loads(zf.read("Payload/TrollInstallerDark.app/Info.plist"))
print("bundle id: %s" % info["CFBundleIdentifier"])
print("executable: %s" % info["CFBundleExecutable"])
print("min iOS: %s" % info["MinimumOSVersion"])
print("launch screen: %s" % ("UILaunchScreen" in info))
print("requires full screen: %s" % info.get("UIRequiresFullScreen"))
print("OK: %s (%d bytes)" % (os.path.basename(path), os.path.getsize(path)))
