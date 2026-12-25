#!/usr/bin/env python3
"""Draw the Play phone frames from this repo's own captures.

Input: test/goldens/<screen>_<lang>.png, written by test/screenshots_test.dart
through the Generate store screenshots workflow.
Output: fastlane/metadata/android/<locale>/images/phoneScreenshots/N.png.
Copy: store/frames_copy.json, one block per locale, so the copy gates can read it
and a translator can edit it without touching a renderer.

Run: python3 tools/store_frames.py
"""
import json
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAPTURES = os.path.join(ROOT, "test", "goldens")
# The copy is read from store/sheet_config.py, the same file the copy gates read.
CONFIG_PATH = os.path.join(ROOT, "store", "sheet_config.py")
FONT_HEAVY = os.path.join(ROOT, "assets", "fonts", "inter", "Inter-ExtraBold.ttf")
FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "inter", "Inter-Bold.ttf")
FONT_AR_HEAVY = os.path.join(ROOT, "assets", "fonts", "almarai", "Almarai-ExtraBold.ttf")
FONT_AR_BOLD = os.path.join(ROOT, "assets", "fonts", "almarai", "Almarai-Bold.ttf")

W, H = 1080, 1920
GROUND = (36, 38, 50)
GROUND_2 = (30, 32, 43)
YELLOW = (245, 200, 66)
NAVY = (26, 28, 38)
WHITE = (250, 250, 247)
MUTED = (198, 202, 214)
RTL = dict(direction="rtl", language="ar")


def ground():
    im = Image.new("RGB", (W, H), GROUND)
    d = ImageDraw.Draw(im)
    # the soft wedge the shipped set has behind the copy
    d.polygon([(W, 0), (W, int(H * 0.34)), (int(W * 0.18), 0)], fill=GROUND_2)
    return im


def text_w(d, s, font, rtl):
    return d.textlength(s, font=font, **(RTL if rtl else {}))


def pill(d, label, y, font, rtl):
    tw = text_w(d, label, font, rtl)
    pad_x, h = 52, 96
    x0 = (W - (tw + 2 * pad_x)) / 2
    d.rounded_rectangle([x0, y, x0 + tw + 2 * pad_x, y + h], h / 2, fill=YELLOW)
    d.text((x0 + pad_x, y + (h - font.size) / 2 - 6), label, font=font, fill=NAVY,
           **(RTL if rtl else {}))
    return y + h


def wrap(d, text, font, max_w, rtl):
    lines, cur = [], ""
    for word in text.split():
        t = (cur + " " + word).strip()
        if text_w(d, t, font, rtl) <= max_w or not cur:
            cur = t
        else:
            lines.append(cur)
            cur = word
    if cur:
        lines.append(cur)
    return lines


def frame(capture, block, out_path, rtl=False):
    im = ground()
    d = ImageDraw.Draw(im)
    f_pill = ImageFont.truetype(FONT_AR_BOLD if rtl else FONT_BOLD, 38)
    f_head = ImageFont.truetype(FONT_AR_HEAVY if rtl else FONT_HEAVY, 92)
    f_sub = ImageFont.truetype(FONT_AR_BOLD if rtl else FONT_BOLD, 44)

    y = pill(d, block["pill"], 70, f_pill, rtl) + 30
    for ln in wrap(d, block["headline"], f_head, W - 130, rtl):
        tw = text_w(d, ln, f_head, rtl)
        d.text(((W - tw) / 2, y), ln, font=f_head, fill=WHITE, **(RTL if rtl else {}))
        y += 112
    if block.get("sub"):
        tw = text_w(d, block["sub"], f_sub, rtl)
        d.text(((W - tw) / 2, y + 6), block["sub"], font=f_sub, fill=MUTED, **(RTL if rtl else {}))
        y += 60

    shot = Image.open(capture).convert("RGB")
    top = max(y + 40, 430)
    avail = H - top
    # the shipped set shows the phone running off the bottom of the frame, so
    # scale to the card width and let the capture bleed past the edge
    scale = (W - 190) / shot.width
    sw, sh = int(shot.width * scale), int(shot.height * scale)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    if sh > avail:
        shot = shot.crop((0, 0, sw, avail))
        sh = avail
    x = (W - sw) // 2
    r = 40
    d.rounded_rectangle([x - 14, top - 14, x + sw + 14, H], r + 12, fill=NAVY)
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, sh + r], r, fill=255)
    im.paste(shot, (x, top), mask)
    im.save(out_path, optimize=True)


def load_config():
    """CONFIG from store/sheet_config.py, loaded by path so no package is needed."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("sheet_config", CONFIG_PATH)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.CONFIG


def as_block(f):
    """A config frame in the shape frame() draws: one headline string."""
    lines = f["lines"]
    assert len(lines) == 1 and len(lines[0]) == 1, "frame() draws one plain headline line; %r does not" % (f["capture"],)
    return {"capture": f["capture"], "pill": f["pill"], "headline": lines[0][0][0], "sub": f["sub"]}


def main():
    blocks = {loc: [as_block(f) for f in frames] for loc, frames in load_config()["frames"].items()}
    made = 0
    for locale, frames in blocks.items():
        out_dir = os.path.join(ROOT, "fastlane", "metadata", "android", locale, "images", "phoneScreenshots")
        os.makedirs(out_dir, exist_ok=True)
        for i, block in enumerate(frames, 1):
            cap = os.path.join(CAPTURES, "%s_%s.png" % (block["capture"], locale.split("-")[0]))
            if not os.path.exists(cap):
                raise SystemExit("no capture %s" % cap)
            frame(cap, block, os.path.join(out_dir, "%d.png" % i), rtl=(locale == "ar"))
            made += 1
    print("store frames: %d" % made)


if __name__ == "__main__":
    main()
