"""Turns art/masters/ into the files the app bundles, and lists them in the
asset manifest. Needs Pillow.

    python art/export.py
"""

import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

from prompts import MEDALS, PLACES, PORTRAITS, SCENES

ROOT = Path(__file__).parent.parent
MASTERS = Path(__file__).parent / "masters"
RESOURCES = ROOT / "android/app/src/main/res"
SOURCE = "Generated with Krea 2 Turbo from art/prompts.py"


def load(name):
    return Image.open(MASTERS / f"{name}.png").convert("RGB")


def save(image, path, quality=82):
    # A new image, so nothing from the generator's metadata is copied.
    clean = Image.frombytes(image.mode, image.size, image.tobytes())
    (ROOT / path).parent.mkdir(parents=True, exist_ok=True)
    clean.save(ROOT / path, "WEBP", quality=quality, method=6)


def round_cutout(image, size):
    """Cuts a round object from a plain, light background."""
    background = Image.new("RGB", image.size, image.getpixel((8, 8)))
    difference = ImageChops.difference(image, background).convert("L")
    differs = difference.point(lambda value: 255 if value > 60 else 0)

    # Averages per row and column, so stray pixels and soft shadow do not count.
    def extent(size):
        line = list(differs.resize(size, Image.BOX).getdata())
        hits = [i for i, value in enumerate(line) if value > 10]
        return hits[0], hits[-1]

    left, right = extent((image.width, 1))
    top, _ = extent((1, image.height))
    radius = (right - left) / 2 - 2
    centre_x, centre_y = (left + right) / 2, top + radius + 2
    cut = image.crop([round(v) for v in (
        centre_x - radius, centre_y - radius, centre_x + radius, centre_y + radius
    )]).resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size * 4, size * 4))
    ImageDraw.Draw(mask).ellipse((2, 2, size * 4 - 3, size * 4 - 3), fill=255)
    cut.putalpha(mask.resize((size, size), Image.LANCZOS))
    return cut


def export_icon():
    def zoomed(share):
        margin = round(art.width * (1 - share) / 2)
        return art.crop((margin, margin, art.width - margin, art.height - margin))

    art = load("app_icon")
    for density, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3,
                           "xxxhdpi": 4}.items():
        folder = RESOURCES / f"mipmap-{density}"
        folder.mkdir(exist_ok=True)
        legacy = round(48 * scale)
        zoomed(0.62).resize((legacy, legacy), Image.LANCZOS).save(folder / "ic_launcher.png")
        # Launchers crop an adaptive icon to its middle two thirds.
        full = round(108 * scale)
        zoomed(0.98).resize((full, full), Image.LANCZOS).save(
            folder / "ic_launcher_foreground.png")


def main():
    assets = {}

    def add(key, path):
        assets[key] = {"path": path, "status": "draft", "source": SOURCE}

    for case, (_, _, actions) in SCENES.items():
        for index in range(1, len(actions) + 1):
            name = f"{case}_b{index}"
            add(name, f"assets/scenes/{name}.webp")
            save(load(name), assets[name]["path"])
    for name in [*PORTRAITS, *PLACES]:
        add(name, f"assets/art/{name}.webp")
        image = load(name)
        if name == "hero_avatar":
            image = image.resize((384, 384), Image.LANCZOS)
        save(image, assets[name]["path"])
    for name in MEDALS:
        add(name, f"assets/art/{name}.webp")
        save(round_cutout(load(name), 512), assets[name]["path"], quality=88)
    for master in sorted(MASTERS.glob("sheet_*.png")):
        save(load(master.stem), f"art/characters/{master.stem[6:]}.webp")
    export_icon()

    (ROOT / "assets/manifest.json").write_text(
        json.dumps({"manifestVersion": 1, "assets": assets}, indent=2) + "\n",
        encoding="utf8", newline="\n",
    )
    size = sum(f.stat().st_size for d in ("scenes", "art")
               for f in (ROOT / "assets" / d).iterdir())
    print(f"{len(assets)} assets, {size / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
