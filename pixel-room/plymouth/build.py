#!/usr/bin/env python3
"""Builds the "bunny" Plymouth theme images (same mochi bunny as the desktop/lock screen pet)."""
import os
from PIL import Image, ImageDraw, ImageFont
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "bunny")
PAL = dict(o="#6b3a4c", b="#ffd3e6", s="#f4a3c4", h="#fff6fa", i="#ff9fc0", m="#c4566f", c="#ff8fb1", e="#4a2233", w="#ffffff")
BODY = """....oo....oo....
...obio..oibo...
...obio..oibo...
...obio..oibo...
...obiooooibo...
...oobbbbbboo...
..obbhbbbbbbbo..
.obhbbbbbbbbbbo.
.obbbbbbbbbbbbo.
obbbbbbbbbbbbbbo
obbbbbbbbbbbbbbo
obccbbbmmbbbccbo
obbbbbbbbbbbbbso
.obbbbbbbbbbbso.
..ossbbbbbbsso..
...oooooooooo...""".split("\n")
EYES = {"open": [".ee", ".ee"], "blink": ["...", "eee"]}
HEART = [".cc.cc.", "chccccc", "ccccccc", ".ccccc.", "..ccc..", "...c..."]
def paint(rows, pal, px):
    im = Image.new("RGBA", (len(rows[0]) * px, len(rows) * px)); d = ImageDraw.Draw(im)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch != ".": d.rectangle((x*px, y*px, x*px+px-1, y*px+px-1), fill=pal[ch])
    return im
os.makedirs(OUT, exist_ok=True)
for tag, px in (("s", 10), ("l", 16)):          # s = 1080p-ish screens, l = 2880x1800
    for name, st in EYES.items():
        g = [list(r) for r in BODY]
        for k in range(2):
            for c in range(3):
                if st[k][c] != ".": g[9+k][3+c] = g[9+k][12-c] = st[k][c]
        paint(g, PAL, px).save(f"{OUT}/bunny-{name}-{tag}.png")
    hp = px // 2
    paint(HEART, dict(c="#ff8fb1", h="#fff2f6"), hp).save(f"{OUT}/heart-on-{tag}.png")
    paint(HEART, dict(c="#5c3647", h="#5c3647"), hp).save(f"{OUT}/heart-off-{tag}.png")
    sh = Image.new("RGBA", (12*px, px)); d = ImageDraw.Draw(sh)
    d.rectangle((px, 0, 11*px-1, px-1), fill="#2a1820"); sh.save(f"{OUT}/shadow-{tag}.png")
    f = ImageFont.truetype("/usr/share/fonts/pixelon.regular.ttf", px*3)
    for t, name in (("waking up...", "text"), ("good night...", "text-night"), ("brb...", "text-brb")):     # boot / shutdown / reboot
        b = f.getbbox(t)
        im = Image.new("RGBA", (b[2]-b[0]+4, b[3]-b[1]+4)); ImageDraw.Draw(im).text((2-b[0], 2-b[1]), t, font=f, fill="#f2c6d3"); im.save(f"{OUT}/{name}-{tag}.png")
