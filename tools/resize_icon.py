#!/usr/bin/env python3
"""Resize assets/brand/icon.png into the iOS and Android icon sets. RGB, no alpha."""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
master = Image.open(ROOT / "assets" / "brand" / "icon.png").convert("RGB")
assert master.size == (1024, 1024)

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
iconset = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
for name, edge in names.items():
    out = master.resize((edge, edge), Image.Resampling.LANCZOS)
    out.save(iconset / name, "PNG")
    assert Image.open(iconset / name).mode == "RGB"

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
print("icons resized")
