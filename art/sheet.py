"""Contact sheet of masters for review: python art/sheet.py out.png name..."""

import sys
from pathlib import Path

from PIL import Image

MASTERS = Path(__file__).parent / "masters"


def main(out, names, width=400, columns=5):
    files = [f for n in names for f in sorted(MASTERS.glob(f"{n}*.png"))]
    images = [Image.open(f).convert("RGB") for f in files]
    images = [i.resize((width, i.height * width // i.width)) for i in images]
    height = max(i.height for i in images)
    rows = -(-len(images) // columns)
    sheet = Image.new("RGB", (width * min(columns, len(images)), height * rows))
    for k, image in enumerate(images):
        sheet.paste(image, (k % columns * width, k // columns * height))
    sheet.save(out)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
