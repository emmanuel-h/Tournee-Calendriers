#!/usr/bin/env python3
"""Make the launcher icon's bitmap layers from the Firefly helmet picture.

docs/mockups/icon/helmet_source.png is the helmet the user drew with Adobe Firefly: a helmet
and a ✓ badge on a street map. The map stays a vector (ic_launcher_background.xml); this
script cuts the helmet out, takes off the badge and the two red straps on its side (the user
wanted neither, 2026-11-29), and writes, in drawable-xxxhdpi/ (4 px per dp; Android scales
down for the lower densities):

- ic_launcher_foreground.png  108 dp: the helmet inside the 66 dp safe circle every
                              launcher mask keeps
- ic_launcher_monochrome.png  108 dp: the same shape, alpha only, its ink lines cut out
                              (Android 13+ themed icons)
- ic_launch_helmet.png        240 dp: the foreground at the launch screen's size, so the
                              splash is not a blurred 108 dp bitmap

    tool/make_launcher_helmet.py

Needs Pillow.
"""
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "docs", "mockups", "icon", "helmet_source.png")
OUT = os.path.join(ROOT, "android", "app", "src", "main", "res", "drawable-xxxhdpi")

INK = (27, 31, 36)
SILVER = (182, 188, 195)
# Where the source's badge sits, and the outlines that run into it (measured on the source):
# the shell's bottom edge, its back edge and the ridge between them.
BADGE_CENTRE, BADGE_RADIUS = (680.5, 658.5), 72
BOTTOM_IN, BACK_IN = (611, 647), (702, 591)
MAP = (235, 226, 209)
# The shell's back corner drawn where the badge was: a quadratic curve from the bottom edge
# to the back edge, its control point where their directions cross.
CORNER_CONTROL = (702, 650)
# The ridge and the back edge, broken where the upper strap crossed them, drawn again.
RIDGE_ACROSS = [(640, 452), (650, 470), (662, 492), (674, 516), (684, 538)]
BACK_ACROSS = [(707, 440), (709, 470), (708, 500), (704, 550), (699, 578)]
# Radius the helmet may reach from the centre, as a share of the layer: 33 of 108 dp.
SAFE = 33 / 108


def pixels(img):
    # getdata() is deprecated from Pillow 12; get_flattened_data() is its replacement.
    return img.get_flattened_data() if hasattr(img, "get_flattened_data") else img.getdata()


def is_ink(r, g, b):
    # The outlines are a dark neutral; the roads are dark too but saturated.
    return r + g + b < 330 and max(r, g, b) - min(r, g, b) < 45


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


def corner_curve(steps=40):
    (x0, y0), (cx, cy), (x2, y2) = BOTTOM_IN, CORNER_CONTROL, BACK_IN
    return [((1 - t) ** 2 * x0 + 2 * (1 - t) * t * cx + t * t * x2,
             (1 - t) ** 2 * y0 + 2 * (1 - t) * t * cy + t * t * y2)
            for t in (i / steps for i in range(steps + 1))]


def smooth_lines(size, lines, scale=4):
    """The alpha of [lines] drawn 11 px wide (the source's own outlines), smooth: drawn at
    [scale] times the size and scaled down, as Pillow draws lines without anti-aliasing."""
    big = Image.new("L", (size[0] * scale, size[1] * scale))
    draw = ImageDraw.Draw(big)
    r = 5.5 * scale
    for points in lines:
        pts = [(x * scale, y * scale) for x, y in points]
        draw.line(pts, fill=255, width=round(2 * r), joint="curve")
        for x, y in (pts[0], pts[-1]):
            draw.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return big.resize(size, Image.LANCZOS)


def retouch(src, mask):
    """The helmet without the badge and the red straps: their room is filled with the silver
    around it (blurred in, step by step), and the lines they broke are drawn again."""
    cx, cy = BADGE_CENTRE
    badge = Image.new("L", src.size)
    ImageDraw.Draw(badge).ellipse(
        (cx - BADGE_RADIUS, cy - BADGE_RADIUS, cx + BADGE_RADIUS, cy + BADGE_RADIUS), fill=255)
    # The shape is cut out again from the source with the badge painted over as map and the
    # new corner drawn: the strip of map the badge boxed in against the back edge is then
    # reached from outside, and the corner closes the outline.
    closed = src.copy()
    closed.paste(MAP, mask=badge)
    closed.paste(INK, mask=smooth_lines(src.size, [corner_curve()]))
    solid = cut_out(closed).point(lambda v: 255 if v > 128 else 0)

    red = Image.new("L", src.size)
    red.putdata([255 if r - g > 60 and r - b > 50 and g < 90 else 0 for r, g, b in pixels(src)])
    ink = Image.new("L", src.size)
    ink.putdata([255 if is_ink(*p) else 0 for p in pixels(src)])
    # The lines along the shell's edge stay, but not the straps' own outlines, which lie
    # within 12 px of their red.
    edge = ImageChops.subtract(solid, solid.filter(ImageFilter.MinFilter(45)))
    keep = ImageChops.subtract(ImageChops.multiply(ink, edge), red.filter(ImageFilter.MaxFilter(25)))
    straps = ImageChops.subtract(red.filter(ImageFilter.MaxFilter(27)), keep)
    hole = ImageChops.multiply(ImageChops.lighter(straps, badge), solid)
    # Nothing outside the redrawn back line: the strap reached past the old one.
    beyond = Image.new("L", src.size)
    ImageDraw.Draw(beyond).polygon(
        [(x + 5, y) for x, y in BACK_ACROSS] + [(src.width, BACK_ACROSS[-1][1]),
                                                (src.width, BACK_ACROSS[0][1])], fill=255)
    solid = ImageChops.subtract(solid, beyond)

    img = src.copy()
    # Silver over the whole badge too: the map around the corner must not blur into it.
    img.paste(SILVER, mask=ImageChops.lighter(hole, badge))
    for _ in range(300):
        img.paste(img.filter(ImageFilter.GaussianBlur(6)), mask=hole)

    # The fill's borders show as seams against the source's shading: blurred across, away
    # from the outlines, which stay sharp.
    seam = ImageChops.subtract(hole.filter(ImageFilter.MaxFilter(13)), ink.filter(ImageFilter.MaxFilter(7)))
    img.paste(img.filter(ImageFilter.GaussianBlur(5)), mask=seam.filter(ImageFilter.GaussianBlur(4)))
    lines = smooth_lines(src.size, [corner_curve(), RIDGE_ACROSS, BACK_ACROSS])
    img.paste(INK, mask=lines)
    # Along the redrawn edges the smooth line is the edge: the cut-out, stair-stepped there, is
    # pulled 4 px inside it.
    edges = smooth_lines(src.size, [corner_curve(), BACK_ACROSS]).filter(ImageFilter.MaxFilter(21))
    solid = ImageChops.composite(solid.filter(ImageFilter.MinFilter(9)), solid, edges)
    shape = ImageChops.lighter(solid.filter(ImageFilter.GaussianBlur(0.8)), lines)
    return img, shape


def monochrome_alpha(src, mask):
    """The mask minus the ink lines."""
    # Lines are cut only well inside the shape: the outer outline stays part of the silhouette,
    # so its rim does not fray into specks.
    inner = mask.point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.MinFilter(11))
    cut = [255 if n and is_ink(*p) else 0 for p, n in zip(pixels(src), pixels(inner))]
    holes = Image.new("L", src.size)
    holes.putdata(cut)
    # Opening (min then max) drops specks and hairlines; the thick lines keep their width.
    holes = holes.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))
    alpha = mask.copy()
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
    img, mask = retouch(src, cut_out(src))
    colour = img.convert("RGBA")
    colour.putalpha(mask)
    white = Image.new("RGBA", src.size, (255, 255, 255, 0))
    white.putalpha(monochrome_alpha(img, mask))
    os.makedirs(OUT, exist_ok=True)
    fit(colour, mask, 432).save(os.path.join(OUT, "ic_launcher_foreground.png"), optimize=True)
    fit(white, mask, 432).save(os.path.join(OUT, "ic_launcher_monochrome.png"), optimize=True)
    fit(colour, mask, 960).save(os.path.join(OUT, "ic_launch_helmet.png"), optimize=True)


if __name__ == "__main__":
    main()
