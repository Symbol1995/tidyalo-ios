#!/usr/bin/env python3
"""1024 app icon and launch mark. RGB, no alpha."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
CREAM = (251, 243, 234)
BLUSH = (243, 217, 204)
SAGE = (110, 154, 120)
SAGE_DEEP = (78, 122, 88)
WOOD = (201, 137, 90)
WOOD_DEEP = (166, 106, 62)
INK = (90, 67, 56)
BUTTER = (242, 193, 78)
CLOTH = (232, 180, 196)
LEAF = (143, 191, 138)


def icon(size: int) -> Image.Image:
    img = Image.new("RGB", (size, size), CREAM)
    wash = ImageDraw.Draw(img)
    wash.ellipse((-size * 0.2, -size * 0.3, size * 0.9, size * 0.7), fill=(255, 248, 240))
    wash.ellipse((size * 0.2, size * 0.45, size * 1.15, size * 1.2), fill=BLUSH)
    overlay = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    s = size / 1024

    def sc(v):
        return int(round(v * s))

    # soft sage disc
    d.ellipse((sc(150), sc(150), sc(874), sc(874)), fill=(*SAGE, 255))
    d.ellipse((sc(190), sc(190), sc(834), sc(760)), fill=(232, 244, 230, 255))
    # window
    d.rounded_rectangle((sc(560), sc(230), sc(760), sc(430)), radius=sc(28), fill=(183, 216, 234, 255), outline=WOOD + (255,), width=sc(10))
    d.line((sc(660), sc(240), sc(660), sc(420)), fill=WOOD + (255,), width=sc(8))
    d.line((sc(570), sc(330), sc(750), sc(330)), fill=WOOD + (255,), width=sc(8))
    # basket
    d.polygon([(sc(250), sc(470)), (sc(760), sc(470)), (sc(700), sc(820)), (sc(310), sc(820))], fill=WOOD + (255,))
    d.polygon([(sc(280), sc(500)), (sc(730), sc(500)), (sc(680), sc(790)), (sc(330), sc(790))], fill=(232, 184, 132, 255))
    for y in (sc(580), sc(670)):
        d.line((sc(320), y, sc(700), y), fill=WOOD_DEEP + (255,), width=sc(10))
    d.arc((sc(360), sc(390), sc(650), sc(520)), 200, 340, fill=WOOD_DEEP + (255,), width=sc(16))
    # cloth
    d.rounded_rectangle((sc(360), sc(540), sc(640), sc(700)), radius=sc(24), fill=CLOTH + (255,))
    d.polygon([(sc(400), sc(540)), (sc(500), sc(620)), (sc(600), sc(540))], fill=(214, 150, 170, 255))
    # book
    d.rounded_rectangle((sc(300), sc(560), sc(430), sc(720)), radius=sc(12), fill=(231, 211, 176, 255), outline=INK + (255,), width=sc(6))
    d.rectangle((sc(300), sc(560), sc(328), sc(720)), fill=(196, 162, 122, 255))
    # plant
    d.ellipse((sc(620), sc(500), sc(760), sc(660)), fill=LEAF + (255,))
    d.ellipse((sc(680), sc(460), sc(820), sc(620)), fill=SAGE + (255,))
    d.rounded_rectangle((sc(700), sc(600), sc(760), sc(700)), radius=sc(10), fill=WOOD_DEEP + (255,))
    # star
    d.ellipse((sc(210), sc(250), sc(310), sc(350)), fill=BUTTER + (255,))
    img = Image.alpha_composite(img.convert("RGBA"), overlay.filter(ImageFilter.SMOOTH)).convert("RGB")
    return img


def main() -> None:
    master = icon(1024)
    brand = ROOT / "assets" / "brand"
    brand.mkdir(parents=True, exist_ok=True)
    master.save(brand / "icon.png", "PNG")
    iconset = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    names = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for name, edge in names.items():
        master.resize((edge, edge), Image.Resampling.LANCZOS).save(iconset / name, "PNG")
    launch = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    mark = master.resize((180, 180), Image.Resampling.LANCZOS)
    for name, edge in (("LaunchImage.png", 180), ("LaunchImage@2x.png", 360), ("LaunchImage@3x.png", 540)):
        canvas = Image.new("RGB", (edge, edge), CREAM)
        scaled = master.resize((edge, edge), Image.Resampling.LANCZOS)
        canvas.paste(scaled, (0, 0))
        canvas.save(launch / name, "PNG")
    # android mipmaps
    android = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    base = ROOT / "android" / "app" / "src" / "main" / "res"
    for folder, edge in android.items():
        master.resize((edge, edge), Image.Resampling.LANCZOS).save(base / folder / "ic_launcher.png", "PNG")
    print("icon", master.mode, master.size)


if __name__ == "__main__":
    main()
