#!/usr/bin/env python3
"""Generate Summit discover icons and download poster images for demo events."""

from __future__ import annotations

import json
import math
import os
import urllib.request

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    raise SystemExit("Install Pillow: pip3 install Pillow")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ICON_DIR = os.path.join(ROOT, "assets", "discover", "icons")
EVENT_DIR = os.path.join(ROOT, "assets", "images", "events")
DISCOVER_IMG = os.path.join(ROOT, "assets", "images", "discover")

# Genre / quick-action tiles: (filename, gradient top, gradient bottom, glyph label)
ICON_SPECS = [
    ("all", (0xE2, 0x37, 0x44), (0xB9, 0x1C, 0x1C), "All"),
    ("conference", (0x25, 0x63, 0xEB), (0x1D, 0x4E, 0xD8), "Conf"),
    ("summit", (0x7C, 0x3A, 0xED), (0x5B, 0x21, 0xB6), "Summit"),
    ("workshop", (0x0E, 0xA5, 0xE9), (0x03, 0x7C, 0x91), "Learn"),
    ("networking", (0x8B, 0x5C, 0xF6), (0x6D, 0x28, 0xD9), "Net"),
    ("offsite", (0x05, 0x96, 0x69), (0x04, 0x78, 0x57), "Trip"),
    ("product_launch", (0xF5, 0x9E, 0x0B), (0xD9, 0x77, 0x06), "Launch"),
    ("town_hall", (0xEC, 0x48, 0x99), (0xBE, 0x18, 0x5D), "Town"),
    ("training", (0x14, 0xB8, 0xA6), (0x0F, 0x76, 0x6E), "Train"),
    ("qa_map", (0x25, 0x63, 0xEB), (0x1E, 0x40, 0xAF), "Map"),
    ("qa_conferences", (0x7C, 0x3A, 0xED), (0x5B, 0x21, 0xB6), "Events"),
    ("qa_workshops", (0x0E, 0xA5, 0xE9), (0x03, 0x7C, 0x91), "Work"),
    ("qa_calendar", (0x05, 0x96, 0x69), (0x04, 0x78, 0x57), "Week"),
    ("qa_saved", (0xE2, 0x37, 0x44), (0xB9, 0x1C, 0x1C), "Saved"),
    ("qa_networking", (0x8B, 0x5C, 0xF6), (0x6D, 0x28, 0xD9), "Meet"),
]

NAV_SPECS = [
    ("nav_discover", "◎"),
    ("nav_discover_filled", "◎"),
    ("nav_map", "⌖"),
    ("nav_map_filled", "⌖"),
    ("nav_tickets", "▭"),
    ("nav_tickets_filled", "▭"),
    ("nav_profile", "◉"),
    ("nav_profile_filled", "◉"),
]

EVENT_DOWNLOADS = {
    "demo-1": "https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=600&h=900&fit=crop&q=85",
    "demo-2": "https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=600&h=900&fit=crop&q=85",
    "demo-3": "https://images.unsplash.com/photo-1556761175-b413da4baf72?w=600&h=900&fit=crop&q=85",
    "demo-4": "https://images.unsplash.com/photo-1511578314322-379afb476865?w=600&h=900&fit=crop&q=85",
    "demo-5": "https://images.unsplash.com/photo-1515187029135-18ee286d815b?w=600&h=900&fit=crop&q=85",
    "demo-6": "https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=600&h=900&fit=crop&q=85",
    "demo-7": "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=600&h=900&fit=crop&q=85",
    "demo-8": "https://images.unsplash.com/photo-1552664730-d307ca884978?w=600&h=900&fit=crop&q=85",
}

MAP_PROMO = "https://images.unsplash.com/photo-1524661135-423995f22d0b?w=1200&h=400&fit=crop&q=85"


def _lerp(a: int, b: int, t: float) -> int:
    return int(a + (b - a) * t)


def _rounded_rect_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle((0, 0, size - 1, size - 1), radius=radius, fill=255)
    return mask


def make_icon(name: str, c1: tuple[int, int, int], c2: tuple[int, int, int], label: str) -> None:
    size = 128
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = img.load()
    for y in range(size):
        t = y / (size - 1)
        r = _lerp(c1[0], c2[0], t)
        g = _lerp(c1[1], c2[1], t)
        b = _lerp(c1[2], c2[2], t)
        for x in range(size):
            px[x, y] = (r, g, b, 255)

    draw = ImageDraw.Draw(img)
    # Gloss highlight (Summit tile)
    draw.ellipse((12, 8, size - 28, size // 2), fill=(255, 255, 255, 38))
    # Inner white plate
    pad = 22
    draw.rounded_rectangle(
        (pad, pad + 6, size - pad, size - pad - 4),
        radius=18,
        fill=(255, 255, 255, 235),
    )

    try:
        font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 22)
        font_sm = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 14)
    except OSError:
        font = ImageFont.load_default()
        font_sm = font

    text = label[:6]
    bbox = draw.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    draw.text(((size - tw) / 2, size / 2 - th / 2 - 2), text, fill=c2, font=font)

    mask = _rounded_rect_mask(size, 28)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)

    path = os.path.join(ICON_DIR, f"{name}.png")
    out.save(path, "PNG")
    print("icon", path)


def make_nav_icon(name: str, glyph: str) -> None:
    size = 96
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    filled = name.endswith("_filled")
    color = (226, 55, 68, 255) if filled else (120, 120, 128, 255)
    try:
        font = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", 44)
    except OSError:
        font = ImageFont.load_default()
    bbox = draw.textbbox((0, 0), glyph, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    draw.text(((size - tw) / 2, (size - th) / 2 - 4), glyph, fill=color, font=font)
    path = os.path.join(ICON_DIR, f"{name}.png")
    img.save(path, "PNG")
    print("nav", path)


def download(url: str, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "SummitAssetGen/1.0"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = resp.read()
    with open(path, "wb") as f:
        f.write(data)
    print("image", path, len(data))


def main() -> None:
    os.makedirs(ICON_DIR, exist_ok=True)
    os.makedirs(EVENT_DIR, exist_ok=True)
    os.makedirs(DISCOVER_IMG, exist_ok=True)

    for name, c1, c2, label in ICON_SPECS:
        make_icon(name, c1, c2, label)

    for name, glyph in NAV_SPECS:
        make_nav_icon(name, glyph)

    for eid, url in EVENT_DOWNLOADS.items():
        dest = os.path.join(EVENT_DIR, f"{eid}.jpg")
        if os.path.isfile(dest) and os.path.getsize(dest) > 10_000:
            print("skip", dest)
            continue
        try:
            download(url, dest)
        except Exception as exc:
            print("warn", eid, exc)

    promo = os.path.join(DISCOVER_IMG, "map_promo.jpg")
    if not os.path.isfile(promo):
        try:
            download(MAP_PROMO, promo)
        except Exception as exc:
            print("warn map_promo", exc)

    manifest = {
        "icons": len(ICON_SPECS) + len(NAV_SPECS),
        "events": list(EVENT_DOWNLOADS.keys()),
    }
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
