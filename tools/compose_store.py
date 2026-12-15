#!/usr/bin/env python3
"""Composite gameplay frames onto the store banners. RGB, no alpha."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT = ROOT / "assets" / "fonts" / "Nunito-Bold.ttf"
FRAMES = Path("/tmp/tidy_frames")
OUT = ROOT / "store" / "screenshots"

HEADLINES = [
    ("Tidy Up", "Every Room"),
    ("Find & Sort", "Hidden Items"),
    ("Relaxing", "Satisfying Puzzles"),
    ("110 Cozy Rooms", "+ Daily"),
]
FRAMES_IN = ["kids.png", "kitchen.png", "garage.png", "bedroom.png"]


def stroke_text(draw: ImageDraw.ImageDraw, xy, text, font, fill, stroke, width):
    x, y = xy
    for dx in range(-width, width + 1):
        for dy in range(-width, width + 1):
            if dx * dx + dy * dy > width * width:
                continue
            draw.text((x + dx, y + dy), text, font=font, fill=stroke)
    draw.text((x, y), text, font=font, fill=fill)


def compose(index: int) -> Image.Image:
    banner = Image.open(ROOT / "assets" / "art" / "ui" / f"store_banner{index + 1}.png").convert("RGB")
    frame = Image.open(FRAMES / FRAMES_IN[index]).convert("RGB")
    # Phone-shaped window in the empty middle.
    top = 860
    max_h = banner.height - top - 28
    target_w = min(900, int(max_h * frame.width / frame.height))
    target_h = int(target_w * frame.height / frame.width)
    frame = frame.resize((target_w, target_h), Image.Resampling.LANCZOS)
    mask = Image.new("L", frame.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, target_w - 1, target_h - 1), radius=48, fill=255)
    shadow = Image.new("RGBA", banner.size, (0, 0, 0, 0))
    left = (banner.width - target_w) // 2
    ImageDraw.Draw(shadow).rounded_rectangle((left + 8, top + 16, left + target_w + 8, top + target_h + 16), radius=48, fill=(40, 24, 16, 70))
    shadow = shadow.filter(ImageFilter.GaussianBlur(12))
    base = banner.convert("RGBA")
    base = Image.alpha_composite(base, shadow)
    base.paste(frame, (left, top), mask)
    canvas = base.convert("RGB")
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype(FONT, 92)
    line1, line2 = HEADLINES[index]
    gap = 8
    b1 = draw.textbbox((0, 0), line1, font=font)
    b2 = draw.textbbox((0, 0), line2, font=font)
    h1 = b1[3] - b1[1]
    y = 250
    x1 = (canvas.width - (b1[2] - b1[0])) // 2
    x2 = (canvas.width - (b2[2] - b2[0])) // 2
    stroke_text(draw, (x1, y), line1, font, (255, 255, 255), (60, 36, 28), 6)
    stroke_text(draw, (x2, y + h1 + gap), line2, font, (255, 255, 255), (60, 36, 28), 6)
    return canvas


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for i in range(4):
        image = compose(i)
        path = OUT / f"0{i + 1}.png"
        image.save(path, "PNG")
        check = Image.open(path)
        assert check.mode == "RGB" and check.size == (1290, 2796), (check.mode, check.size)
        print(path, check.mode, check.size)


if __name__ == "__main__":
    main()
