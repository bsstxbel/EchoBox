"""Wrap a locally built, pinned EchoBox ZIP in a drag-to-install macOS image."""
import argparse
import hashlib
import os
import plistlib
import re
import shutil
import stat
import subprocess
import tempfile
import zipfile
from contextlib import contextmanager
from pathlib import Path, PurePosixPath

from ds_store import DSStore
from mac_alias import Alias

HERE = Path(__file__).resolve().parent
APP = "回声盒.app"
BUNDLE_ID = "local.xiaomi.bluetoothremote"


def run(*args):
    result = subprocess.run(args, stdout=subprocess.PIPE)
    if result.returncode:
        raise SystemExit(f"{Path(args[0]).name} failed with status {result.returncode}")
    return result.stdout


def signing_identity():
    fingerprint = (HERE.parents[1] / "config/rc003-signing.sha1").read_text().strip()
    if not re.fullmatch(r"[0-9A-F]{40}", fingerprint):
        raise SystemExit("Invalid signing fingerprint")
    identities = run("/usr/bin/security", "find-identity", "-p", "codesigning",
                     Path.home() / "Library/Keychains/login.keychain-db").decode()
    if not re.search(r'\b' + fingerprint + r'\s+"EchoBox RC003 Local Signing"', identities):
        raise SystemExit("The pinned EchoBox signing identity is unavailable")
    return fingerprint


def verify(path, identity, identifier):
    requirement = f'identifier "{identifier}" and certificate leaf = H"{identity}"'
    run("/usr/bin/codesign", "--verify", "--strict", "--deep", "-R=" + requirement, path)


def extract(archive, directory):
    # ditto can write UTF-8 names without setting the ZIP language flag.
    with zipfile.ZipFile(archive, metadata_encoding="utf-8") as files:
        for item in files.infolist():
            name = PurePosixPath(item.filename)
            mode = item.external_attr >> 16
            if not name.parts or name.parts[0] != APP or ".." in name.parts:
                raise SystemExit("Unexpected archive entry")
            if item.is_dir():
                continue
            if len(name.parts) < 2 or not stat.S_ISREG(mode):
                raise SystemExit("Expected only regular files in EchoBox")
            dest = directory / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            with files.open(item) as source, dest.open("xb") as target:
                shutil.copyfileobj(source, target)
            dest.chmod(0o755 if mode & 0o111 else 0o644)
    return directory / APP


@contextmanager
def mounted(image, readonly=False):
    flags = ["-readonly"] if readonly else []
    info = run("/usr/bin/hdiutil", "attach", "-plist", "-noautoopen", "-nobrowse", *flags, image)
    entities = plistlib.loads(info)["system-entities"]
    try:
        volume, = [Path(item["mount-point"]) for item in entities if "mount-point" in item]
        if volume != Path("/Volumes/EchoBox"):
            raise SystemExit("Eject the other EchoBox image before building")
        yield volume
    finally:
        run("/usr/bin/hdiutil", "detach", entities[0]["dev-entry"])


def layout(volume, work):
    folder = volume / ".background"
    folder.mkdir()
    canvas = folder / "EchoBox.tiff"
    run("/usr/bin/tiffutil", "-cathidpicheck", work / "canvas-1x.tiff",
        work / "canvas-2x.tiff", "-out", canvas)
    with DSStore.open(str(volume / ".DS_Store"), "w+") as store:
        store["."]["bwsp"] = {
            "ShowStatusBar": False, "ShowPathbar": False, "ShowSidebar": False,
            "ShowToolbar": False, "ContainerShowSidebar": False, "ShowTabView": False,
            "SidebarWidth": 0, "WindowBounds": "{{240, 170}, {760, 472}}",
            "PreviewPaneVisibility": False,
        }
        store["."]["icvp"] = {
            "viewOptionsVersion": 1, "backgroundType": 2, "backgroundColorRed": 1.0,
            "backgroundColorGreen": 1.0, "backgroundColorBlue": 1.0,
            "backgroundImageAlias": Alias.for_file(str(canvas)).to_bytes(),
            "gridOffsetX": 0.0, "gridOffsetY": 0.0, "gridSpacing": 100.0,
            "arrangeBy": "none", "showIconPreview": False, "showItemInfo": False,
            "labelOnBottom": True, "textSize": 14.0, "iconSize": 112.0,
            "scrollPositionX": 0.0, "scrollPositionY": 0.0,
        }
        store["."]["vSrn"] = ("long", 1)
        store["."]["vstl"] = ("type", b"icnv")
        store[APP]["Iloc"] = (177, 207)
        store["Applications"]["Iloc"] = (583, 207)


def build(archive, output):
    if output.suffix.lower() != ".dmg" or os.path.lexists(output):
        raise SystemExit("Specify an unused .dmg output path")
    identity = signing_identity()
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".echobox-", dir=output.parent) as tmp:
        work = Path(tmp)
        app = extract(archive, work)
        verify(app, identity, BUNDLE_ID)
        run("/usr/bin/xcrun", "swift", HERE / "Artwork.swift", work)
        raw, final = work / "stage.dmg", work / "signed.dmg"
        run("/usr/bin/hdiutil", "create", "-size", "96m", "-fs", "HFS+", "-layout",
            "SPUD", "-volname", "EchoBox", raw)
        with mounted(raw) as volume:
            (volume / ".metadata_never_index").touch()
            run("/usr/bin/ditto", "--norsrc", "--noextattr", "--noacl", app, volume / APP)
            (volume / "Applications").symlink_to("/Applications")
            shutil.copyfile(app / "Contents/Resources/XiaomiRemote.icns", volume / ".VolumeIcon.icns")
            run("/usr/bin/SetFile", "-a", "C", volume)
            layout(volume, work)

        run("/usr/bin/hdiutil", "convert", raw, "-format", "UDZO", "-imagekey",
            "zlib-level=9", "-o", final)
        run("/usr/bin/codesign", "--sign", identity, "--identifier", BUNDLE_ID + ".dmg",
            "--timestamp=none", final)
        verify(final, identity, BUNDLE_ID + ".dmg")
        run("/usr/bin/hdiutil", "verify", final)
        with mounted(final, readonly=True) as volume:
            verify(volume / APP, identity, BUNDLE_ID)
            run("/usr/bin/diff", "-qr", app, volume / APP)
            if os.readlink(volume / "Applications") != "/Applications":
                raise SystemExit("Incorrect Applications link")
        os.link(final, output)  # Atomic, no overwrites.
    print(hashlib.sha256(output.read_bytes()).hexdigest(), output.name, sep="  ")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path)
    parser.add_argument("dmg", type=Path)
    args = parser.parse_args()
    build(args.zip.absolute(), args.dmg.absolute())
