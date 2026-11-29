#!/usr/bin/env python3
"""Make the launcher icon's bitmap layers from the Firefly helmet picture.

docs/mockups/icon/helmet_source.png is the helmet the user drew with Adobe Firefly: a helmet
and a ✓ badge on a street map. The map stays a vector (ic_launcher_background.xml); this
script cuts the helmet out and writes, in drawable-xxxhdpi/ (4 px per dp; Android scales
down for the lower densities):

- ic_launcher_foreground.png  108 dp: the helmet and the badge inside the 66 dp safe circle
                              every launcher mask keeps
- ic_launcher_monochrome.png  108 dp: the same shape, alpha only, its ink lines and the ✓
                              cut out (Android 13+ themed icons)
- ic_launch_helmet.png        240 dp: the foreground at the launch screen's size, so the
                              splash is not a blurred 108 dp bitmap

    tool/make_launcher_helmet.py

Needs Pillow.
"""
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "docs", "mockups", "icon", "helmet_source.png")
OUT = os.path.join(ROOT, "android", "app", "src", "main", "res", "drawable-xxxhdpi")

# The app's Done green (docs/mockups/README.md) in place of Firefly's brighter one.
DONE = (0x1E, 0x6B, 0x47)
FIREFLY_GREEN = (76, 175, 80)
# Radius the helmet may reach from the centre, as a share of the layer: 33 of 108 dp.
SAFE = 33 / 108


def pixels(img):
    # getdata() is deprecated from Pillow 12; get_flattened_data() is its replacement.
    return img.get_flattened_data() if hasattr(img, "get_flattened_data") else img.getdata()


def is_ink(r, g, b):
    # The outlines are a dark neutral; the roads are dark too but saturated.
    return r + g + b < 330 and max(r, g, b) - min(r, g, b) < 45


def greenness(r, g, b):
    return max(0.0, min(1.0, (g - max(r, b)) / (FIREFLY_GREEN[1] - FIREFLY_GREEN[2])))


def cut_out(src):
    """The helmet's mask: everything the outline encloses, reached from the middle."""
    w, h = src.size
    walls = Image.new("L", (w, h))
    walls.putdata([0 if is_ink(*p) else 255 for p in pixels(src)])
    ImageDraw.floodfill(walls, (0, 0), 128)
    mask = walls.point(lambda v: 0 if v == 128 else 255)
    # Only the piece holding the middle: drops specks left along the road edges.
    ImageDraw.floodfill(mask, (w // 2, h // 2), 200)
    mask = mask.point(lambda v: 255 if v == 200 else 0)
    # Grow by 2 px so the outer half of the outline stays, then soften the edge.
    return mask.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(0.8))


def recolour_badge(src):
    shift = [d - f for d, f in zip(DONE, FIREFLY_GREEN)]
    out = []
    for r, g, b in pixels(src):
        t = greenness(r, g, b)
        out.append(tuple(max(0, min(255, round(c + t * s))) for c, s in zip((r, g, b), shift)))
    img = Image.new("RGB", src.size)
    img.putdata(out)
    return img


def monochrome_alpha(src, mask):
    """The mask minus the ink lines and the white ✓ inside the green badge."""
    green = Image.new("L", src.size)
    green.putdata([255 if greenness(*p) > 0.5 else 0 for p in pixels(src)])
    badge = green.filter(ImageFilter.MaxFilter(9)).getbbox()
    # Lines are cut only well inside the shape: the outer outline stays part of the silhouette,
    # so its rim does not fray into specks.
    inner = mask.point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.MinFilter(11))
    cut = []
    for i, (p, n) in enumerate(zip(pixels(src), pixels(inner))):
        x, y = i % src.width, i // src.width
        in_badge = badge and badge[0] <= x < badge[2] and badge[1] <= y < badge[3]
        tick = in_badge and min(p) > 200
        cut.append(255 if n and (is_ink(*p) or tick) else 0)
    holes = Image.new("L", src.size)
    holes.putdata(cut)
    # Opening (min then max) drops specks and hairlines; the thick lines keep their width.
    holes = holes.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))
    alpha = Image.eval(mask, lambda v: v).point(lambda v: v)
    alpha.paste(0, mask=holes)
    return alpha.filter(ImageFilter.GaussianBlur(0.6))


def fit(layer, mask, size):
    """Centre the helmet on a size x size canvas, its far edge on the safe circle."""
    box = mask.getbbox()
    cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
    far = max(((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
              for y in range(box[1], box[3], 2) for x in range(box[0], box[2], 2)
              if mask.getpixel((x, y)) > 128)
    scale = SAFE * size / far
    piece = layer.crop(box)
    piece = piece.resize((round(piece.width * scale), round(piece.height * scale)), Image.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    # Offset of the crop's own centre, so the helmet's centre lands on the canvas centre.
    ox = size / 2 - (cx - box[0]) * scale
    oy = size / 2 - (cy - box[1]) * scale
    canvas.alpha_composite(piece, (round(ox), round(oy)))
    return canvas


def main():
    src = Image.open(SOURCE).convert("RGB")
    mask = cut_out(src)
    colour = recolour_badge(src).convert("RGBA")
    colour.putalpha(mask)
    white = Image.new("RGBA", src.size, (255, 255, 255, 0))
    white.putalpha(monochrome_alpha(src, mask))
    os.makedirs(OUT, exist_ok=True)
    fit(colour, mask, 432).save(os.path.join(OUT, "ic_launcher_foreground.png"), optimize=True)
    fit(white, mask, 432).save(os.path.join(OUT, "ic_launcher_monochrome.png"), optimize=True)
    fit(colour, mask, 960).save(os.path.join(OUT, "ic_launch_helmet.png"), optimize=True)


if __name__ == "__main__":
    main()
