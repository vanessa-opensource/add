"""Установить закреплённые инструменты покрытия в отдельный каталог Windows."""
import argparse
import hashlib
import io
import shutil
import urllib.request
import zipfile
from pathlib import Path

PACKAGES = {
    "onescript": ("https://github.com/EvilBeaver/OneScript/releases/download/v1.9.4/OneScript-1.9.4-x64.zip",
                  "af93f6bee24bf85dc18bb0ad95aa3396dbcb11f5aac27f83f46f79e296e9b8f4"),
    "coveragebsl": ("https://github.com/yukon39/CoverageBSL/releases/download/v0.5.0/coveragebsl-0.5.0.ospx",
                    "4f6c4351db601e6dd526d5abeb515cd66ac3556d04bb23425cc7e4f514ef1a40"),
    "static": ("https://github.com/Segate-ekb/Lines_to_cover_1c/releases/download/v0.1.0/lines-to-cover-windows.zip",
               "88e3fec1889c3c8678118d08abdeb7d00eca38aec68ecf3ec3b2c9c5fb72243a"),
}


def install(root):
    root.mkdir(parents=True, exist_ok=False)
    for name, (url, digest) in PACKAGES.items():
        dest = root / (name + ".zip")
        with urllib.request.urlopen(url, timeout=90) as response, dest.open("wb") as stream:
            shutil.copyfileobj(response, stream)
        checksum = hashlib.sha256()
        with dest.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                checksum.update(chunk)
        if checksum.hexdigest() != digest:
            raise ValueError(f"Контрольная сумма {name} не совпала")
        with zipfile.ZipFile(dest) as outer:
            if name == "coveragebsl":
                with zipfile.ZipFile(io.BytesIO(outer.read("content.zip"))) as inner:
                    inner.extractall(root / "onescript/lib/coveragebsl")
            else:
                outer.extractall(root / name)
        dest.unlink()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    install(parser.parse_args().directory)
