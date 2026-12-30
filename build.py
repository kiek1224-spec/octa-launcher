"""Build the installable widget and its bilingual distribution archive."""
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root = Path(__file__).resolve().parent
package = root / "package"
out = root / "dist"
out.mkdir(exist_ok=True)
metadata = json.loads((package / "metadata.json").read_text(encoding="utf-8"))
base = "Octa-Launcher-" + metadata["KPlugin"]["Version"]


def pack(path, files):
    with ZipFile(path, "w") as archive:
        for source, name in files:
            if source.is_symlink() or not source.is_file():
                raise ValueError(f"Unexpected file: {source}")
            member = ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            member.external_attr = 0o100644 << 16
            archive.writestr(member, source.read_bytes(), compress_type=ZIP_DEFLATED, compresslevel=9)
    with ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise ValueError(f"Invalid archive: {path}")
    print(path.name)


assets = [(package / name, name) for name in ("metadata.json", "LICENSE")]
for file in sorted((package / "contents").rglob("*")):
    if file.suffix in {".qml", ".xml", ".svg"}:
        assets.append((file, file.relative_to(package).as_posix()))
widget = out / (base + ".plasmoid")
pack(widget, assets)
pack(out / (base + ".zip"), [
    (widget, widget.name),
    (root / "README.txt", "README.txt"),
    (root / "LICENSE", "LICENSE.txt"),
    (root / "images/empty.png", "Preview.png"),
])
