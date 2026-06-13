#!/usr/bin/env python3
"""Generate phone mockup screenshots for README.md from Summit demo assets."""

from __future__ import annotations

import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "screenshots"
ASSETS = ROOT / "assets"
BRAND = (0xE2, 0x37, 0x44)
BG = (0x0D, 0x0D, 0x0F)
SURFACE = (0x16, 0x16, 0x18)
TEXT = (0xF2, 0xF2, 0xF4)
MUTED = (0x8A, 0x8A, 0x9A)

W, H = 390, 844  # iPhone-style frame content area
FRAME_PAD = 14
CORNER = 36


def _font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    paths = [
        "/System/Library/Fonts/SFNS.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/Library/Fonts/Arial.ttf",
    ]
    for p in paths:
        if os.path.isfile(p):
            try:
                return ImageFont.truetype(p, size)
            except OSError:
                continue
    return ImageFont.load_default()


def phone_frame(content: Image.Image, label: str) -> Image.Image:
    """Wrap content in a device bezel for README gallery."""
    fw = content.width + FRAME_PAD * 2 + 8
    fh = content.height + FRAME_PAD * 2 + 48
    frame = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    draw = ImageDraw.Draw(frame)
    draw.rounded_rectangle(
        (0, 0, fw - 1, fh - 41),
        radius=28,
        fill=(24, 24, 28, 255),
        outline=(60, 60, 68, 255),
        width=2,
    )
    inner = content.copy()
    inner = inner.convert("RGBA")
    mask = Image.new("L", inner.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, inner.width - 1, inner.height - 1),
        radius=CORNER,
        fill=255,
    )
    frame.paste(inner, (FRAME_PAD + 4, FRAME_PAD + 4), mask)
    # Dynamic island
    draw.rounded_rectangle(
        (fw // 2 - 52, FRAME_PAD + 8, fw // 2 + 52, FRAME_PAD + 28),
        radius=12,
        fill=(8, 8, 10, 255),
    )
    draw.text((fw // 2, fh - 22), label, fill=(180, 180, 190, 255), font=_font(13), anchor="mm")
    return frame


def _load(path: Path, size: tuple[int, int] | None = None) -> Image.Image:
    img = Image.open(path).convert("RGB")
    if size:
        img = img.resize(size, Image.Resampling.LANCZOS)
    return img


def _status_bar(draw: ImageDraw.ImageDraw, title: str = "") -> None:
    draw.text((20, 14), "9:41", fill=TEXT, font=_font(13, bold=True))
    if title:
        draw.text((W // 2, 52), title, fill=TEXT, font=_font(15, bold=True), anchor="mm")


def _bottom_nav(draw: ImageDraw.ImageDraw, active: int) -> None:
    y = H - 64
    draw.rectangle((0, y, W, H), fill=SURFACE)
    draw.line((0, y, W, y), fill=(42, 42, 48), width=1)
    tabs = ["Discover", "Map", "Passes", "Profile"]
    for i, tab in enumerate(tabs):
        cx = W * (i + 0.5) / 4
        color = BRAND if i == active else MUTED
        draw.ellipse((cx - 12, y + 12, cx + 12, y + 36), fill=color if i == active else (50, 50, 56))
        draw.text((cx, y + 46), tab, fill=color, font=_font(9), anchor="mm")


def screen_discover() -> Image.Image:
    img = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(img)
    _status_bar(draw)

    # Logo row
    icon = _load(ASSETS / "icons/app_icon.png", (28, 28))
    img.paste(icon, (20, 72))
    draw.text((56, 78), "Summit", fill=TEXT, font=_font(20, bold=True))
    draw.text((20, 108), "Delhi NCR", fill=MUTED, font=_font(12))

    # Search
    draw.rounded_rectangle((20, 132, W - 20, 172), radius=12, fill=SURFACE, outline=(42, 42, 48))
    draw.text((36, 152), "Search programs, venues, speakers…", fill=MUTED, font=_font(12), anchor="lm")

    # Hero
    hero = _load(ASSETS / "images/events/demo-1.jpg", (W - 40, 200))
    img.paste(hero, (20, 188))
    draw.rounded_rectangle((20, 188, W - 20, 388), radius=16, outline=BRAND, width=0)
    overlay = Image.new("RGBA", (W - 40, 200), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    od.rectangle((0, 120, W - 40, 200), fill=(0, 0, 0, 160))
    img.paste(overlay, (20, 188), overlay)
    draw.text((32, 348), "India SaaS Leadership Summit", fill=TEXT, font=_font(13, bold=True))
    draw.text((32, 368), "Register · ₹4,999", fill=BRAND, font=_font(11))

    # Categories
    draw.text((20, 404), "Browse by type", fill=TEXT, font=_font(14, bold=True))
    cats = ["all", "conference", "workshop", "networking"]
    x = 20
    for c in cats:
        tile = _load(ASSETS / f"discover/icons/{c}.png", (52, 52))
        img.paste(tile, (x, 430))
        x += 68

    # Row cards
    draw.text((20, 502), "Conferences & summits", fill=TEXT, font=_font(13, bold=True))
    for i, demo in enumerate(["demo-2", "demo-3"]):
        card = _load(ASSETS / f"images/events/{demo}.jpg", (140, 190))
        img.paste(card, (20 + i * 154, 524))

    _bottom_nav(draw, 0)
    return img


def screen_map() -> Image.Image:
    img = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(img)
    _status_bar(draw, "Venue map")

    # Map placeholder (OSM-style grid)
    map_h = H - 200
    draw.rectangle((0, 70, W, map_h), fill=(30, 38, 48))
    for gx in range(0, W, 40):
        draw.line((gx, 70, gx, map_h), fill=(45, 55, 68), width=1)
    for gy in range(70, map_h, 40):
        draw.line((0, gy, W, gy), fill=(45, 55, 68), width=1)

    # Pins
    for px, py, color in [(80, 200, BRAND), (200, 320, (37, 99, 235)), (280, 180, (139, 92, 246))]:
        draw.ellipse((px - 14, py - 14, px + 14, py + 14), fill=color)
        draw.ellipse((px - 6, py - 6, px + 6, py + 6), fill=TEXT)

    promo = _load(ASSETS / "images/discover/map_promo.jpg", (W - 40, 88))
    img.paste(promo, (20, map_h - 100))
    draw.rounded_rectangle((20, map_h - 100, W - 20, map_h - 12), radius=14, outline=(42, 42, 48))

    # Venue carousel
    draw.text((20, map_h + 8), "Venues nearby", fill=TEXT, font=_font(12, bold=True))
    card = _load(ASSETS / "images/events/demo-6.jpg", (200, 100))
    img.paste(card, (20, map_h + 28))

    _bottom_nav(draw, 1)
    return img


def screen_detail() -> Image.Image:
    img = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(img)
    hero = _load(ASSETS / "images/events/demo-5.jpg", (W, 280))
    img.paste(hero, (0, 0))
    draw.rectangle((0, 220, W, 280), fill=(0, 0, 0, 120))

    draw.text((20, 48), "←", fill=TEXT, font=_font(22))
    draw.text((20, 300), "WORKSHOP", fill=BRAND, font=_font(10, bold=True))
    draw.text((20, 318), "FinTech Compliance\n& Risk Workshop", fill=TEXT, font=_font(20, bold=True))
    draw.text((20, 378), "Worldmark Aerocity · New Delhi", fill=MUTED, font=_font(12))
    draw.text((20, 400), "Sat, 7 Jun · 9:00 AM", fill=MUTED, font=_font(12))

    draw.rounded_rectangle((20, 430, W - 20, 520), radius=14, fill=SURFACE, outline=(42, 42, 48))
    draw.text((36, 452), "About", fill=TEXT, font=_font(13, bold=True))
    draw.text(
        (36, 474),
        "Deep-dive sessions on RBI compliance,\nenterprise risk frameworks, and audit readiness.",
        fill=MUTED,
        font=_font(11),
    )

    draw.rounded_rectangle((20, H - 88, W - 20, H - 28), radius=14, fill=BRAND)
    draw.text((W // 2, H - 58), "Register · ₹8,999", fill=TEXT, font=_font(15, bold=True), anchor="mm")
    return img


def screen_passes() -> Image.Image:
    img = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(img)
    _status_bar(draw)

    draw.text((20, 80), "My registrations", fill=TEXT, font=_font(26, bold=True))
    draw.text((20, 118), "Delegate passes & RSVPs", fill=MUTED, font=_font(12))

    draw.text((20, 150), "Upcoming", fill=TEXT, font=_font(14, bold=True))

    poster = _load(ASSETS / "images/events/demo-1.jpg", (96, 128))
    draw.rounded_rectangle((20, 172, W - 20, 300), radius=16, fill=SURFACE, outline=(42, 42, 48))
    img.paste(poster, (20, 172))
    draw.text((128, 200), "India SaaS Leadership Summit", fill=TEXT, font=_font(13, bold=True))
    draw.text((128, 228), "India Habitat Centre", fill=MUTED, font=_font(11))
    draw.text((128, 252), "Confirmed", fill=(52, 211, 153), font=_font(11, bold=True))
    draw.rounded_rectangle((128, 268, 220, 292), radius=8, fill=(226, 55, 68, 40))
    draw.rectangle((128, 268, 220, 292), outline=BRAND)
    draw.text((174, 280), "View pass", fill=BRAND, font=_font(10, bold=True), anchor="mm")

    # Pass sheet preview
    draw.rounded_rectangle((40, 330, W - 40, 620), radius=20, fill=(22, 22, 26), outline=BRAND, width=2)
    draw.text((W // 2, 360), "DELEGATE PASS", fill=BRAND, font=_font(11, bold=True), anchor="mm")
    draw.text((W // 2, 390), "India SaaS Leadership Summit", fill=TEXT, font=_font(13, bold=True), anchor="mm")
    draw.rectangle((W // 2 - 70, 420, W // 2 + 70, 590), fill=TEXT)
    draw.text((W // 2, 608), "Show QR at check-in", fill=MUTED, font=_font(10), anchor="mm")

    _bottom_nav(draw, 2)
    return img


def screen_welcome() -> Image.Image:
    img = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(img)
    grad = Image.new("RGB", (W, H), BG)
    gd = ImageDraw.Draw(grad)
    for y in range(H):
        t = y / H
        r = int(BG[0] + (BRAND[0] - BG[0]) * t * 0.35)
        g = int(BG[1] + (BRAND[1] - BG[1]) * t * 0.35)
        b = int(BG[2] + (BRAND[2] - BG[2]) * t * 0.35)
        gd.line((0, y, W, y), fill=(r, g, b))
    img = grad

    draw = ImageDraw.Draw(img)
    logo = _load(ASSETS / "icons/app_icon.png", (88, 88))
    img.paste(logo, (W // 2 - 44, 180))
    draw.text((W // 2, 290), "Summit", fill=TEXT, font=_font(36, bold=True), anchor="mm")
    draw.text(
        (W // 2, 330),
        "Corporate programs.\nDelegate passes. One app.",
        fill=MUTED,
        font=_font(14),
        anchor="mm",
        align="center",
    )

    draw.rounded_rectangle((40, 480, W - 40, 536), radius=14, fill=BRAND)
    draw.text((W // 2, 508), "Try Demo", fill=TEXT, font=_font(16, bold=True), anchor="mm")
    draw.rounded_rectangle((40, 552, W - 40, 608), radius=14, outline=BRAND, width=2)
    draw.text((W // 2, 580), "Sign in", fill=BRAND, font=_font(16, bold=True), anchor="mm")
    draw.text((W // 2, 660), "Browse programs without an account", fill=MUTED, font=_font(11), anchor="mm")
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    screens = [
        ("welcome", "Welcome", screen_welcome),
        ("discover", "Discover", screen_discover),
        ("map", "Map", screen_map),
        ("detail", "Event detail", screen_detail),
        ("passes", "Passes", screen_passes),
    ]
    for name, label, fn in screens:
        content = fn()
        framed = phone_frame(content, label)
        path = OUT / f"{name}.png"
        framed.save(path, "PNG", optimize=True)
        print("wrote", path)

    # Wide banner for README header
    banner_w, banner_h = 1200, 400
    banner = Image.new("RGB", (banner_w, banner_h), BG)
    bd = ImageDraw.Draw(banner)
    for x in range(banner_w):
        t = x / banner_w
        r = int(BG[0] + (BRAND[0] - BG[0]) * t * 0.5)
        g = int(BG[1] + (BRAND[1] - BG[1]) * t * 0.5)
        b = int(BG[2] + (BRAND[2] - BG[2]) * t * 0.5)
        bd.line((x, 0, x, banner_h), fill=(r, g, b))
    logo = _load(ASSETS / "icons/app_icon.png", (72, 72))
    banner.paste(logo, (60, banner_h // 2 - 36))
    bd.text((150, banner_h // 2 - 28), "Summit", fill=TEXT, font=_font(48, bold=True))
    bd.text(
        (150, banner_h // 2 + 22),
        "Discover corporate programs · Register delegates · Manage passes",
        fill=MUTED,
        font=_font(18),
    )
    banner.save(OUT / "banner.png", "PNG", optimize=True)
    print("wrote", OUT / "banner.png")


if __name__ == "__main__":
    main()
