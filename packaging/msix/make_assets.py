#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Make the tile and logo images of the MSIX package from the Zshot icon.

usage: make_assets.py <icon-1024.png> <out-dir>

Writes scale-100/200 variants of every logo and the targetsize variants of
Square44x44Logo (plated and unplated) that makepri indexes into resources.pri.
Needs Pillow.
"""
import sys
from pathlib import Path

from PIL import Image

# name -> (width, height) at scale-100; the icon covers this share of the
# shorter side, the rest is transparent padding as the Windows guidelines ask
LOGOS = {
    "StoreLogo": ((50, 50), 1.0),
    "Square44x44Logo": ((44, 44), 1.0),
    "Square150x150Logo": ((150, 150), 0.66),
    "Wide310x150Logo": ((310, 150), 0.66),
    "SmallTile": ((71, 71), 0.66),
    "LargeTile": ((310, 310), 0.5),
}
SCALES = (100, 200)
TARGET_SIZES = (16, 20, 24, 30, 32, 36, 40, 48, 60, 64, 72, 80, 96, 256)


def render(icon, size, share):
    w, h = size
    side = max(1, round(min(w, h) * share))
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    logo = icon.resize((side, side), Image.LANCZOS)
    canvas.paste(logo, ((w - side) // 2, (h - side) // 2), logo)
    return canvas


def main():
    icon = Image.open(sys.argv[1]).convert("RGBA")
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    for name, ((w, h), share) in LOGOS.items():
        for scale in SCALES:
            size = (w * scale // 100, h * scale // 100)
            render(icon, size, share).save(out / f"{name}.scale-{scale}.png")
    for t in TARGET_SIZES:
        img = render(icon, (t, t), 1.0)
        img.save(out / f"Square44x44Logo.targetsize-{t}.png")
        img.save(out / f"Square44x44Logo.targetsize-{t}_altform-unplated.png")
        img.save(
            out / f"Square44x44Logo.targetsize-{t}_altform-lightunplated.png"
        )


if __name__ == "__main__":
    main()
