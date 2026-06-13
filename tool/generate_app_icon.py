#!/usr/bin/env python3
"""Generate Summit app icon PNGs (brand red + sparkle mark)."""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

BRAND = (0xE2, 0x37, 0x44)
WHITE = (255, 255, 255)
ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets" / "icons"


def draw_sparkle(draw: ImageDraw.ImageDraw, cx: float, cy: float, outer: float, inner: float, fill) -> None:
    pts: list[tuple[float, float]] = []
    for i in range(16):
        r = outer if i % 2 == 0 else inner
        a = math.pi / 2 + i * math.pi / 8
        pts.append((cx + r * math.cos(a), cy - r * math.sin(a)))
    draw.polygon(pts, fill=fill)


def make_full_icon(size: int = 1024) -> Image.Image:
    img = Image.new("RGB", (size, size), BRAND)
    draw = ImageDraw.Draw(img)
    draw_sparkle(draw, size / 2, size / 2, size * 0.28, size * 0.11, WHITE)
    return img


def make_foreground(size: int = 1024) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw_sparkle(draw, size / 2, size / 2, size * 0.22, size * 0.085, (*WHITE, 255))
    return img


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    full = make_full_icon()
    fg = make_foreground()
    full.save(OUT_DIR / "app_icon.png", "PNG")
    fg.save(OUT_DIR / "app_icon_foreground.png", "PNG")
    print(f"Wrote {OUT_DIR / 'app_icon.png'}")
    print(f"Wrote {OUT_DIR / 'app_icon_foreground.png'}")


if __name__ == "__main__":
    main()
