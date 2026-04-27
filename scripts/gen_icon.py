#!/usr/bin/env python3
"""KODA app icons: K with cursor-like tapered diagonals.

KODA's signature behavior is pointing at UI elements on the user's screen.
The K's natural chevron `<` is reinterpreted as two cursor-pointers radiating
from a vertical shaft. The diagonals taper from full thickness at the
junction to a sharp tip — they don't cap off, they POINT.
"""

import logging
import math
import os
from dataclasses import dataclass

from PIL import Image, ImageDraw

logging.basicConfig(level=logging.INFO, format="%(message)s")
log = logging.getLogger(__name__)

ICON_DIR = os.path.join(os.path.dirname(__file__), "../leanring-buddy/Assets.xcassets/AppIcon.appiconset")

BG          = (16, 18, 17, 255)
AMBER       = (217, 119, 6, 255)
AMBER_DEEP  = (180, 83, 9, 255)
CLEAR       = (0, 0, 0, 0)
SIZES       = [16, 32, 64, 128, 256, 512, 1024]


@dataclass
class Pt:
    x: float
    y: float

    def t(self) -> tuple:
        return (self.x, self.y)


@dataclass
class TaperedBar:
    base: Pt
    tip: Pt
    base_width: float


@dataclass
class Shaft:
    top: Pt
    bot: Pt
    thickness: float


def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=255)
    return mask


def tapered_polygon(bar: TaperedBar) -> list:
    dx, dy = bar.tip.x - bar.base.x, bar.tip.y - bar.base.y
    length = math.sqrt(dx * dx + dy * dy)
    if length == 0:
        return []
    nx, ny = -dy / length, dx / length
    half = bar.base_width / 2
    return [
        (bar.base.x + nx * half, bar.base.y + ny * half),
        (bar.base.x - nx * half, bar.base.y - ny * half),
        (bar.tip.x, bar.tip.y),
        (bar.tip.x, bar.tip.y),
    ]


def paint_tapered(img: Image.Image, bar: TaperedBar, color: tuple) -> None:
    layer = Image.new("RGBA", img.size, CLEAR)
    poly  = tapered_polygon(bar)
    if poly:
        ImageDraw.Draw(layer).polygon(poly, fill=color)
    img.alpha_composite(layer)


def paint_shaft(img: Image.Image, shaft: Shaft, color: tuple) -> None:
    layer = Image.new("RGBA", img.size, CLEAR)
    draw  = ImageDraw.Draw(layer)
    draw.line([shaft.top.t(), shaft.bot.t()], fill=color, width=max(1, int(shaft.thickness)))
    r = shaft.thickness / 2
    for end in (shaft.top, shaft.bot):
        draw.ellipse([end.x - r, end.y - r, end.x + r, end.y + r], fill=color)
    img.alpha_composite(layer)


def paint_node(img: Image.Image, center: Pt, radius: float) -> None:
    layer = Image.new("RGBA", img.size, CLEAR)
    ImageDraw.Draw(layer).ellipse(
        [center.x - radius, center.y - radius, center.x + radius, center.y + radius], fill=BG
    )
    img.alpha_composite(layer)


def paint_k(img: Image.Image, size: int) -> None:
    cx = cy = size / 2
    width, height, thick = size * 0.48, size * 0.64, size * 0.135
    half_w, half_h, half_t = width / 2, height / 2, thick / 2

    shaft_x = cx - half_w + half_t
    shaft = Shaft(Pt(shaft_x, cy - half_h), Pt(shaft_x, cy + half_h), thick)
    junction = Pt(shaft_x + half_t * 0.3, cy)
    tip_up   = Pt(cx + half_w + half_t * 0.5, cy - half_h - half_t * 0.4)
    tip_down = Pt(cx + half_w + half_t * 0.5, cy + half_h + half_t * 0.4)

    paint_tapered(img, TaperedBar(junction, tip_up,   thick), AMBER_DEEP)
    paint_tapered(img, TaperedBar(junction, tip_down, thick), AMBER_DEEP)
    paint_shaft(img, shaft, AMBER)

    if size >= 64:
        paint_node(img, junction, thick * 0.18)


def make_icon(size: int) -> Image.Image:
    img = Image.new("RGBA", (size, size), CLEAR)
    bg  = Image.new("RGBA", (size, size), BG)
    out = Image.new("RGBA", (size, size), CLEAR)
    out.paste(bg, mask=rounded_mask(size, int(size * 0.2237)))
    img.alpha_composite(out)
    paint_k(img, size)
    return img


def main() -> None:
    os.makedirs(ICON_DIR, exist_ok=True)
    for size in SIZES:
        path = os.path.join(ICON_DIR, f"{size}-mac.png")
        make_icon(size).save(path, "PNG")
        log.info("  %dx%d → %s", size, size, path)
    log.info("Done.")


if __name__ == "__main__":
    main()
