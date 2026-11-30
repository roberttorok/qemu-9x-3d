#!/usr/bin/env python3
"""mkzip.py OUT.zip DIR: zip DIR (as the ZIP's top folder, named like DIR) into OUT.zip.

Used by prebuild.sh. Files are sorted and get a fixed date, so the same input gives the same ZIP;
Unix permissions (executable bits) are kept for the Linux ZIP.
"""
import os
import sys
import zipfile

FIXED_DATE = (2020, 1, 1, 0, 0, 0)


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: mkzip.py OUT.zip DIR")
    out, src = sys.argv[1], os.path.normpath(sys.argv[2])
    top = os.path.basename(src)
    entries = []
    for root, dirs, files in os.walk(src):
        dirs.sort()
        for name in sorted(files):
            path = os.path.join(root, name)
            entries.append((path, top + "/" + os.path.relpath(path, src).replace(os.sep, "/")))
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for path, arc in entries:
            info = zipfile.ZipInfo(arc, FIXED_DATE)
            info.compress_type = zipfile.ZIP_DEFLATED
            mode = os.stat(path).st_mode & 0o777
            info.external_attr = ((0o100000 | (mode or 0o644)) << 16)
            info.create_system = 3  # Unix, so unzip on Linux applies the permissions
            with open(path, "rb") as f:
                z.writestr(info, f.read(), compresslevel=9)
    print(f"{out}: {len(entries)} files")


if __name__ == "__main__":
    main()
