#!/usr/bin/env python3
"""Make the reminders' status-bar icon from the Firefly helmet silhouette.

docs/mockups/icon/notification_source.png is a black helmet on white the user drew with Adobe
Firefly. Android draws a notification's small icon from its alpha only, so this writes
drawable-xxxhdpi/ic_notification.png: white, the black of the source as alpha, 24 dp
(96 px at 4 px per dp) with a 1 dp margin. Android scales it down for the lower densities.

    tool/make_notification_icon.py

Needs Pillow.
"""
import os

from PIL import Image, ImageFilter, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "docs", "mockups", "icon", "notification_source.png")
OUT = os.path.join(ROOT, "android", "app", "src", "main", "res", "drawable-xxxhdpi", "ic_notification.png")
SIZE, MARGIN = 96, 4


def main():
    ink = ImageOps.invert(Image.open(SOURCE).convert("L"))
    # Opening (min then max) drops the specks of a generated picture, not its lines.
    solid = ink.point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))
    ink = ink.crop(solid.getbbox())
    inner = SIZE - 2 * MARGIN
    scale = inner / max(ink.size)
    ink = ink.resize((round(ink.width * scale), round(ink.height * scale)), Image.LANCZOS)
    alpha = Image.new("L", (SIZE, SIZE))
    alpha.paste(ink, ((SIZE - ink.width) // 2, (SIZE - ink.height) // 2))
    icon = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
    icon.putalpha(alpha)
    icon.save(OUT, optimize=True)


if __name__ == "__main__":
    main()
