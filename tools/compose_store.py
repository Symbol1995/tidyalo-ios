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
FRAMES_IN = ["kids.png", "kitchen.png", "living.png", "bedroom.png"]
INK = (62, 36, 24)
WHITE = (255, 255, 255)


def fit_size(line: str, target: int) -> int:
    lo, hi = 90, 220
    best = lo
    while lo <= hi:
        mid = (lo + hi) // 2
        font = ImageFont.truetype(FONT, mid)
        box = font.getbbox(line)
        if box[2] - box[0] <= target:
            best = mid
            lo = mid + 1
        else:
            hi = mid - 1
    return best


def shrink_cloud(banner: Image.Image) -> Image.Image:
    """Squash the cloud header so the gameplay window can start higher."""
    width, height = banner.size
    cloud_h = 1040
    short = 560
    cloud = banner.crop((0, 0, width, cloud_h)).resize((width, short), Image.Resampling.LANCZOS)
    body = banner.crop((0, cloud_h, width, height)).resize((width, height - short), Image.Resampling.LANCZOS)
    out = Image.new("RGB", (width, height))
    out.paste(cloud, (0, 0))
    out.paste(body, (0, short))
    return out


def draw_headline(base: Image.Image, line1: str, line2: str) -> Image.Image:
    canvas = base.convert("RGBA")
    width = canvas.width
    longest = line1 if len(line1) >= len(line2) else line2
    # Longest line fills the cloud; both lines share that size so they stay a pair.
    size = fit_size(longest, int(width * 0.90))
    font = ImageFont.truetype(FONT, size)
    stroke = max(12, size // 11)
    gap = max(6, size // 18)
    b1 = font.getbbox(line1)
    b2 = font.getbbox(line2)
    h1 = b1[3] - b1[1]
    h2 = b2[3] - b2[1]
    block = h1 + gap + h2
    y = max(36, (500 - block) // 2)
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    for text, box, yy in ((line1, b1, y), (line2, b2, y + h1 + gap)):
        x = (width - (box[2] - box[0])) // 2
        sd.text((x + 8, yy + 12), text, font=font, fill=(*INK, 170))
    shadow = shadow.filter(ImageFilter.GaussianBlur(10))
    canvas = Image.alpha_composite(canvas, shadow)
    draw = ImageDraw.Draw(canvas)
    for text, box, yy in ((line1, b1, y), (line2, b2, y + h1 + gap)):
        x = (width - (box[2] - box[0])) // 2
        draw.text((x, yy), text, font=font, fill=WHITE, stroke_width=stroke, stroke_fill=INK)
    return canvas


def compose(index: int) -> Image.Image:
    banner = shrink_cloud(Image.open(ROOT / "assets" / "art" / "ui" / f"store_banner{index + 1}.png").convert("RGB"))
    frame = Image.open(FRAMES / FRAMES_IN[index]).convert("RGB")
    # Drop the status-bar strip and the home-indicator strip so the play UI fills the card.
    crop_top = int(frame.height * 0.045)
    crop_bottom = int(frame.height * 0.025)
    frame = frame.crop((0, crop_top, frame.width, frame.height - crop_bottom))
    top = 548
    side = int(banner.width * 0.055)
    target_w = banner.width - side * 2
    max_h = banner.height - top - 28
    target_h = int(target_w * frame.height / frame.width)
    if target_h > max_h:
        target_h = max_h
        target_w = int(target_h * frame.width / frame.height)
    frame = frame.resize((target_w, target_h), Image.Resampling.LANCZOS)
    left = (banner.width - target_w) // 2
    radius = 64
    outline = 22
    mask = Image.new("L", frame.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, target_w - 1, target_h - 1), radius=radius, fill=255)
    shadow = Image.new("RGBA", banner.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (left + 10, top + 18, left + target_w + 10, top + target_h + 18),
        radius=radius,
        fill=(40, 24, 16, 90),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(16))
    base = Image.alpha_composite(banner.convert("RGBA"), shadow)
    base.paste(frame, (left, top), mask)
    plate = Image.new("RGBA", banner.size, (0, 0, 0, 0))
    ImageDraw.Draw(plate).rounded_rectangle(
        (left - outline // 2, top - outline // 2, left + target_w + outline // 2, top + target_h + outline // 2),
        radius=radius + 8,
        outline=(*INK, 255),
        width=outline,
    )
    base = Image.alpha_composite(base, plate)
    line1, line2 = HEADLINES[index]
    return draw_headline(base.convert("RGB"), line1, line2).convert("RGB")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for i in range(4):
        image = compose(i)
        path = OUT / f"0{i + 1}.png"
        image.save(path, "PNG")
        check = Image.open(path)
        assert check.mode == "RGB" and check.size == (1290, 2796), (check.mode, check.size)
        print(path, check.mode, check.size, "frame", FRAMES_IN[i])


if __name__ == "__main__":
    main()
