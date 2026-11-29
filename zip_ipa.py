#!/usr/bin/env python3
"""Create an IPA zip from a staging directory while preserving Unix modes."""
import os
import stat
import sys
import time
import zipfile


def zip_date(mtime):
    date = list(time.localtime(mtime)[:6])
    if date[0] < 1980:
        date[0] = 1980
    return tuple(date)


MACHO_MAGICS = {
    b"\xcf\xfa\xed\xfe",  # MH_MAGIC_64, little endian
    b"\xfe\xed\xfa\xcf",  # MH_CIGAM_64, big endian
    b"\xce\xfa\xed\xfe",  # MH_MAGIC, little endian
    b"\xfe\xed\xfa\xce",  # MH_CIGAM, big endian
    b"\xca\xfe\xba\xbe",  # FAT_MAGIC
    b"\xbe\xba\xfe\xca",  # FAT_CIGAM
}


def is_macho(path):
    with open(path, "rb") as handle:
        return handle.read(4) in MACHO_MAGICS


def mode_for(path, is_dir=False):
    st = os.lstat(path)
    if is_dir:
        return 0o040755
    if stat.S_ISLNK(st.st_mode):
        return 0o120777
    if (st.st_mode & 0o111) or is_macho(path):
        return 0o100755
    return 0o100644


def add_entry(zf, path, arcname, is_dir=False):
    st = os.lstat(path)
    info = zipfile.ZipInfo(arcname, zip_date(st.st_mtime))
    info.create_system = 3
    info.external_attr = (mode_for(path, is_dir) << 16)
    if is_dir:
        info.external_attr |= 0x10
    info.compress_type = zipfile.ZIP_DEFLATED
    if stat.S_ISLNK(st.st_mode):
        zf.writestr(info, os.readlink(path).encode("utf-8"))
    elif is_dir:
        zf.writestr(info, b"")
    else:
        with open(path, "rb") as handle:
            zf.writestr(info, handle.read())


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: zip_ipa.py OUTPUT.ipa PAYLOAD_DIR")
    output, payload_dir = sys.argv[1], sys.argv[2]
    os.makedirs(os.path.dirname(os.path.abspath(output)), exist_ok=True)
    if os.path.exists(output):
        os.remove(output)

    with zipfile.ZipFile(output, "w", allowZip64=True) as zf:
        for root, dirs, files in os.walk(payload_dir):
            dirs.sort()
            files.sort()
            for name in dirs:
                full = os.path.join(root, name)
                rel = os.path.relpath(full, payload_dir).replace(os.sep, "/")
                add_entry(zf, full, "Payload/" + rel + "/", is_dir=True)
            for name in files:
                full = os.path.join(root, name)
                rel = os.path.relpath(full, payload_dir).replace(os.sep, "/")
                add_entry(zf, full, "Payload/" + rel)


if __name__ == "__main__":
    main()
