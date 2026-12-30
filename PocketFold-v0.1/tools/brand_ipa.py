#!/usr/bin/env python3
"""Change the home-screen display name of an unsigned iOS package.

No emulator executable, game content, bundle ID or entitlement is modified.
The resulting archive must be signed by the device owner before installation.
"""
import argparse
from pathlib import Path, PurePosixPath
import plistlib
import zipfile
import os
import tempfile


def brand(source: Path, destination: Path, name: str) -> str:
    if source.resolve() == destination.resolve():
        raise ValueError("Input and output must be different files")
    if not name.strip() or len(name) > 40 or any(ord(c) < 32 for c in name):
        raise ValueError("Invalid app display name")
    destination.parent.mkdir(parents=True, exist_ok=True)
    fd, temp = tempfile.mkstemp(suffix=".ipa", dir=destination.parent)
    os.close(fd)
    try:
        with zipfile.ZipFile(source) as src:
            members = src.infolist()
            if len({m.filename for m in members}) != len(members):
                raise ValueError("Duplicate archive members")
            candidates = []
            for item in members:
                parts = PurePosixPath(item.filename).parts
                if len(parts) == 3 and parts[0] == "Payload" and parts[1].endswith(".app") and parts[2] == "Info.plist":
                    candidates.append(item.filename)
            if len(candidates) != 1:
                raise ValueError("Expected exactly one top-level application Info.plist")
            plist_path = candidates[0]
            raw = src.read(plist_path)
            plist = plistlib.loads(raw)
            bundle_id = plist.get("CFBundleIdentifier")
            executable = plist.get("CFBundleExecutable")
            if not isinstance(bundle_id, str) or not bundle_id or not isinstance(executable, str) or not executable or "/" in executable:
                raise ValueError("Not a valid built application manifest")
            prefix = plist_path.rsplit("/", 1)[0]
            if prefix + "/" + executable not in src.namelist():
                raise ValueError("Application executable is missing")
            plist["CFBundleDisplayName"] = name
            formatted = plistlib.dumps(plist, fmt=plistlib.FMT_BINARY if raw.startswith(b"bplist") else plistlib.FMT_XML, sort_keys=False)
            with zipfile.ZipFile(temp, "w", allowZip64=True) as dst:
                dst.comment = src.comment
                for item in members:
                    if item.filename == plist_path:
                        dst.writestr(item, formatted)
                    elif item.is_dir():
                        dst.writestr(item, b"")
                    else:
                        # Stream large IPA members instead of holding them in RAM.
                        with src.open(item) as a, dst.open(item, "w", force_zip64=item.file_size >= 2**31) as b:
                            while chunk := a.read(1024 * 1024):
                                b.write(chunk)
        with zipfile.ZipFile(temp) as checked:
            bad = checked.testzip()
            if bad is not None:
                raise ValueError("Output CRC failure: " + bad)
            if plistlib.loads(checked.read(plist_path))["CFBundleIdentifier"] != bundle_id:
                raise ValueError("Bundle identifier unexpectedly changed")
        os.replace(temp, destination)
        return bundle_id
    finally:
        if os.path.exists(temp):
            os.unlink(temp)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--name", default="PocketFold")
    args = parser.parse_args()
    print("Verified archive; original bundle identifier:", brand(args.source, args.destination, args.name))
    print("Unsigned: install only after signing with your own Apple account.")


if __name__ == "__main__":
    main()
