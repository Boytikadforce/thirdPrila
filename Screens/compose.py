#!/usr/bin/env python3
"""Compose App Store 6.5" (1242x2688) marketing screenshots for Soccer Predictor.
Brand: "The Bracket Times" — warm newsprint, ink serif headlines, pitch-green accent."""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

RAW = os.path.join(os.path.dirname(__file__), "raw")
OUT = os.path.join(os.path.dirname(__file__), "appstore")
os.makedirs(OUT, exist_ok=True)

W, H = 1242, 2688

# Brand palette
INK       = (26, 23, 18)
INK_MUTED = (110, 100, 83)
GREEN     = (27, 107, 58)
PAPER_TOP = (243, 234, 214)
PAPER_BOT = (226, 211, 178)

# Fonts (macOS)
F_GEO_BOLD = "/System/Library/Fonts/Supplemental/Georgia Bold.ttf"
F_GEO_REG  = "/System/Library/Fonts/Supplemental/Georgia.ttf"
F_GEO_IT   = "/System/Library/Fonts/Supplemental/Georgia Italic.ttf"

def font(path, size): return ImageFont.truetype(path, size)

def gradient_bg():
    base = Image.new("RGB", (W, H), PAPER_TOP)
    top = Image.new("RGB", (1, H))
    for y in range(H):
        t = y / (H - 1)
        # ease toward bottom
        t = t * t * (3 - 2 * t)
        c = tuple(int(PAPER_TOP[i] + (PAPER_BOT[i] - PAPER_TOP[i]) * t) for i in range(3))
        top.putpixel((0, y), c)
    base = top.resize((W, H))
    # soft vignette
    vig = Image.new("L", (W, H), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-W*0.35, -H*0.18, W*1.35, H*1.18], fill=40)
    vig = vig.filter(ImageFilter.GaussianBlur(220))
    dark = Image.new("RGB", (W, H), (120, 105, 78))
    base = Image.composite(base, Image.blend(base, dark, 0.10), vig)
    return base.convert("RGB")

def text_w(d, s, f, tracking=0):
    if tracking == 0:
        return d.textlength(s, font=f)
    return sum(d.textlength(ch, font=f) + tracking for ch in s) - tracking

def draw_tracked(d, xy, s, f, fill, tracking):
    x, y = xy
    for ch in s:
        d.text((x, y), ch, font=f, fill=fill)
        x += d.textlength(ch, font=f) + tracking

def rounded(img, rad):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, img.size[0], img.size[1]], rad, fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out

def make(slide):
    name = slide["raw"]
    bg = gradient_bg()
    d = ImageDraw.Draw(bg)

    cx = W // 2
    # --- masthead kicker with hairline rules ---
    fk = font(F_GEO_BOLD, 30)
    kick = "THE BRACKET TIMES"
    kw = text_w(d, kick, fk, tracking=9)
    ky = 150
    draw_tracked(d, (cx - kw/2, ky), kick, fk, INK_MUTED, 9)
    rule_y = ky + 50
    gap = kw/2 + 40
    d.line([(cx - 360, rule_y), (cx - gap, rule_y)], fill=INK, width=3)
    d.line([(cx + gap, rule_y), (cx + 360, rule_y)], fill=INK, width=3)

    # --- headline (serif, one green accent word) ---
    fh = font(F_GEO_BOLD, slide.get("size", 96))
    lines = slide["headline"]
    ascent, descent = fh.getmetrics()
    lh = int((ascent + descent) * 1.04)
    hy = 250
    for line in lines:
        # line is list of (text, color)
        total = sum(d.textlength(seg, font=fh) for seg, _ in line)
        x = cx - total/2
        for seg, col in line:
            d.text((x, hy), seg, font=fh, fill=col)
            x += d.textlength(seg, font=fh)
        hy += lh

    # --- subtitle ---
    fs = font(F_GEO_IT, 38)
    sub_lines = slide["sub"]
    sy = hy + 18
    for ln in sub_lines:
        sw = d.textlength(ln, font=fs)
        d.text((cx - sw/2, sy), ln, font=fs, fill=INK_MUTED)
        sy += 50

    # --- phone (screenshot in dark ink bezel) ---
    shot = Image.open(os.path.join(RAW, name)).convert("RGB")
    pw = 858
    scale = pw / shot.width
    ph = int(shot.height * scale)
    shot = shot.resize((pw, ph), Image.LANCZOS)

    pad = 20
    bez_rad = 92
    scr_rad = 74
    bw, bh = pw + pad*2, ph + pad*2
    bezel = Image.new("RGBA", (bw, bh), (0, 0, 0, 0))
    ImageDraw.Draw(bezel).rounded_rectangle([0, 0, bw, bh], bez_rad, fill=(28, 25, 20, 255))
    bezel.alpha_composite(rounded(shot, scr_rad), (pad, pad))

    px = cx - bw//2
    py = sy + 64
    if py + bh > H - 70:
        py = H - 70 - bh

    # shadow
    sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([px, py+26, px+bw, py+bh+26], bez_rad, fill=(40, 30, 15, 130))
    sh = sh.filter(ImageFilter.GaussianBlur(40))
    bg = bg.convert("RGBA")
    bg.alpha_composite(sh)
    bg.alpha_composite(bezel, (px, py))

    out = bg.convert("RGB")
    outpath = os.path.join(OUT, slide["out"])
    out.save(outpath, "PNG")
    print("wrote", outpath, out.size)

G = GREEN; I = INK
SLIDES = [
    dict(raw="home.png", out="01_home.png", size=98,
         headline=[[("Predict the whole", I)], [("World Cup ", I), ("bracket", G)]],
         sub=["From the group stage to the final —", "one daily tournament for everyone."]),
    dict(raw="groups.png", out="02_groups.png", size=98,
         headline=[[("Call who ", I), ("escapes", G)], [("the groups", I)]],
         sub=["Tap your top two in all eight groups.", "The order shapes the knockout draw."]),
    dict(raw="bracket.png", out="03_bracket.png", size=98,
         headline=[[("Back your ", I), ("boldest", G)], [("calls", I)]],
         sub=["Spend ×2 and ×3 confidence tokens", "on the picks you believe in most."]),
    dict(raw="reveal.png", out="04_reveal.png", size=98,
         headline=[[("Watch it play", I)], [("out ", I), ("live", G)]],
         sub=["Goals, shootouts and a witty AI pundit", "reacting to every upset."]),
    dict(raw="result.png", out="05_result.png", size=98,
         headline=[[("Score your ", I), ("reads", G)]],
         sub=["Earn points, call the champion,", "and chase the perfect bracket."]),
    dict(raw="stats.png", out="06_stats.png", size=98,
         headline=[[("Keep the ", I), ("streak", G)], [("going", I)]],
         sub=["Track every run, fill the trophy cabinet,", "and beat your best score."]),
]

for s in SLIDES:
    make(s)
print("done")
