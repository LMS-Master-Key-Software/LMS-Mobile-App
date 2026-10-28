"""Create a printable catalog from the verified simulator PNGs."""

from __future__ import annotations

import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs/backend_handoff"
CATALOG = (ROOT / "docs/COMPLETE_SCREEN_CATALOG.md").read_text(encoding="utf-8")
TABLE = []
for line in CATALOG.splitlines():
    if not line.startswith("| [S"):
        continue
    cells = [item.strip() for item in line.strip("|").split("|")]
    match = re.search(r"S\d{3}", cells[0])
    if match and len(cells) >= 7 and cells[6] == "production":
        TABLE.append((match.group(), cells[1], cells[2].strip("`"),
                      cells[3].strip("`"), cells[4], cells[5].strip("`")))
FONT_PATH = "/System/Library/Fonts/Supplemental/Arial.ttf"
FONT_BOLD_PATH = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
font = ImageFont.truetype(FONT_PATH, 29)
small = ImageFont.truetype(FONT_PATH, 23)
bold = ImageFont.truetype(FONT_BOLD_PATH, 46)
blue = (55, 135, 255)
ink = (26, 43, 68)


def wrap(draw: ImageDraw.ImageDraw, text: str, x: int, y: int, width: int,
         chosen: ImageFont.FreeTypeFont, fill=ink, leading=9) -> int:
    words = text.split()
    line = ""
    for word in words:
        proposed = f"{line} {word}".strip()
        if draw.textbbox((0, 0), proposed, font=chosen)[2] > width and line:
            draw.text((x, y), line, font=chosen, fill=fill)
            y += chosen.size + leading
            line = ""
        while draw.textbbox((0, 0), word, font=chosen)[2] > width:
            split = max(1, len(word) // 2)
            while split < len(word) and draw.textbbox((0, 0), word[:split + 1], font=chosen)[2] <= width:
                split += 1
            draw.text((x, y), word[:split], font=chosen, fill=fill)
            y += chosen.size + leading
            word = word[split:]
        line = f"{line} {word}".strip()
    if line:
        draw.text((x, y), line, font=chosen, fill=fill)
        y += chosen.size + leading
    return y


pages = []
for index, (sid, bilingual, route, file, feature, status) in enumerate(TABLE[:50], 1):
    english = bilingual.split(" / ")[-1].strip()
    canvas = Image.new("RGB", (1400, 1900), (245, 250, 254))
    draw = ImageDraw.Draw(canvas)
    draw.rectangle((0, 0, 1400, 152), fill=(255, 255, 255))
    draw.text((56, 37), "MASTER KEY ACADEMY", font=bold, fill=blue)
    draw.text((56, 103), "Backend handoff - actual iPhone simulator UI", font=small, fill=ink)
    shot_paths = sorted((OUT / "screenshots").glob(f"{sid}_*.png"))
    default = next((p for p in shot_paths if "_default" in p.name), None)
    shot = default or (shot_paths[0] if shot_paths else None)
    if shot:
        image = Image.open(shot).convert("RGB")
        image.thumbnail((735, 1590), Image.Resampling.LANCZOS)
        canvas.paste(image, (55, 208))
        draw.rectangle((54, 207, 56 + image.width, 210 + image.height), outline=(189, 208, 225), width=2)
    else:
        draw.rounded_rectangle((55, 208, 790, 1798), radius=22, fill=(228, 241, 248))
        wrap(draw, "No verified screenshot. Splash redirected before capture.", 100, 700, 630, font)
    x, y = 840, 218
    y = wrap(draw, f"{sid}  {english}", x, y, 505, bold, blue, 12) + 25
    for label, value in [
        ("Route", route),
        ("Module", feature.strip()),
        ("Implementation", status),
        ("Flutter source", file),
        ("Capture", shot.name if shot else "Not captured"),
    ]:
        draw.text((x, y), label.upper(), font=small, fill=blue)
        y = wrap(draw, value, x, y + 35, 500, font) + 24
    y = max(y, 1180)
    draw.line((x, y, 1330, y), fill=(189, 208, 225), width=2)
    y += 25
    y = wrap(draw, "All visible candidate data is a local test fixture. No production user account or Laravel API was used for this capture.", x, y, 490, small)
    y += 25
    wrap(draw, "See SCREEN_API_MAPPING.md for endpoint proposals, request and response fields, access rules, and blockers.", x, y, 490, small)
    draw.line((55, 1830, 1340, 1830), fill=(189, 208, 225), width=2)
    draw.text((55, 1850), f"Page {index} of 50  |  Screenshot: {'fixture' if shot else 'unavailable'}", font=small, fill=ink)
    pages.append(canvas)

if len(pages) != 50:
    raise RuntimeError(f"Expected 50 production catalog entries; found {len(pages)}")
target = OUT / "SCREEN_CATALOG.pdf"
pages[0].save(target, "PDF", save_all=True, append_images=pages[1:], resolution=150.0, quality=82)
print(f"PDF={target} pages={len(pages)} bytes={target.stat().st_size}")
