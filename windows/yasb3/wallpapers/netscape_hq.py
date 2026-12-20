"""The darknet "netscape" wallpaper from omarchy/wallpapers/make-wallpapers.py (wall_grid), rendered at S x the size
and scaled down to 2560x1440, with Tailscale-style 100.64.0.0/10 addresses. Usage: netscape_hq.py <out.png> [S]"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

OUT = sys.argv[1]
S = int(sys.argv[2]) if len(sys.argv) > 2 else 2
W0, H0 = 2560, 1440
W, H = W0 * S, H0 * S
FONTS = os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\Windows\Fonts")
FONT = os.path.join(FONTS, "JetBrainsMonoNerdFont-Regular.ttf")
BOLD = os.path.join(FONTS, "JetBrainsMonoNerdFont-Bold.ttf")
GREEN = np.array([0, 255, 65], "float32")
PURPLE = np.array([177, 75, 255], "float32")


def arr(i):
    return np.asarray(i, "float32")


def img(a):
    return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))


def blur(a, r):
    return arr(img(a).filter(ImageFilter.GaussianBlur(r)))


def bloom(a, r1, r2, k):
    bright = np.clip(a - 60, 0, 255)
    return a + k[0] * blur(bright, r1 * S) + k[1] * blur(bright, r2 * S)


def base_gradient(seed):
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:H, 0:W].astype("float32")
    a = np.zeros((H, W, 3), "float32") + [4, 3, 8]
    for cx, cy, rad, col, s in [
        (0.75 * W, 0.85 * H, 0.75 * W, PURPLE, 0.30),
        (0.15 * W, 0.10 * H, 0.55 * W, PURPLE * 0.6, 0.18),
        (0.45 * W, 0.55 * H, 0.45 * W, GREEN * 0.35, 0.10),
    ]:
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / rad
        a += (np.exp(-d * d * 2.2) * s)[..., None] * col
    return a


def finish(a):
    # At the final size, so the scanlines and colour fringe stay one pixel sharp
    h, w = a.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype("float32")
    a += np.random.default_rng(1).normal(0, 2.2, (h, w, 1))  # film grain
    r = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2)
    a = a * np.clip(1.2 - 0.6 * r, 0.2, 1)[..., None]
    a[::3] *= 0.85  # scanlines
    a[..., 0] = np.roll(a[..., 0], 2, axis=1)
    a[..., 2] = np.roll(a[..., 2], -2, axis=1)
    return a


def wall_grid():
    rng = np.random.default_rng(42)          # same seed and draws as make-wallpapers.py: same layout
    ip = np.random.default_rng(100)          # the extra octet, from its own stream so the layout doesn't move
    a = base_gradient(2)
    hz = int(H0 * 0.58) * S
    layer = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(layer)
    yy = np.arange(H, dtype="float32")
    a += (np.exp(-((yy - hz) / (40 * S)) ** 2) * 0.55)[:, None, None] * PURPLE
    a += (np.exp(-((yy - hz) / (10 * S)) ** 2) * 0.5)[:, None, None] * GREEN
    vx = W / 2
    for i in range(-40, 41):
        d.line([(vx + i * 6 * S, hz), (vx + i * 140 * S, H)], fill=(120, 50, 200), width=2 * S)
    for k in range(1, 30):
        y = hz + (H - hz) * (k / 30) ** 2.2
        shade = int(60 + 140 * (k / 30))
        d.line([(0, y), (W, y)], fill=(shade // 2, shade // 5, shade), width=2 * S)
    nodes = [(rng.uniform(80, W0 - 80) * S, rng.uniform(60, hz / S - 120) * S) for _ in range(46)]
    for x, y in nodes:
        near = sorted(nodes, key=lambda p: (p[0] - x) ** 2 + (p[1] - y) ** 2)[1:3]
        for nx, ny in near:
            d.line([(x, y), (nx, ny)], fill=(70, 30, 120), width=S)
    small = ImageFont.truetype(FONT, 15 * S)
    for x, y in nodes:
        hot = rng.random() < 0.18
        col = (0, 255, 65) if hot else (180, 90, 255)
        r = (6 if hot else 4) * S
        d.ellipse([x - r, y - r, x + r, y + r], fill=col)
        if rng.random() < 0.45:
            # The original draws its two numbers only for an address, never for PWNED
            label = "PWNED" if hot else f"100.{ip.integers(64, 128)}.{rng.integers(0, 255)}.{rng.integers(1, 254)}"
            tw = d.textlength(label, font=small)
            tx = x + 12 * S
            # 100.x addresses are longer than the old 10.13.x ones: one that would run into another node goes left
            if any(tx - 8 * S <= nx <= tx + tw + 8 * S and abs(ny - y) <= 14 * S for nx, ny in nodes if (nx, ny) != (x, y)):
                tx = x - 12 * S - tw
            d.text((tx, y - 9 * S), label, font=small, fill=(0, 200, 60) if hot else (130, 90, 190))
    big = ImageFont.truetype(BOLD, 72 * S)
    msg = "root@darknet:~# _"
    tw = d.textlength(msg, font=big)
    d.text(((W - tw) / 2, hz - 170 * S), msg, font=big, fill=(200, 255, 215))
    a += arr(layer)
    fade = np.clip((np.arange(H) - hz) / (H - hz), 0, 1)
    a[hz:] *= (0.55 + 0.45 * fade[hz:])[:, None, None]
    a = bloom(a, 5, 30, (1.0, 0.8))
    if S > 1:
        a = arr(img(a).resize((W0, H0), Image.LANCZOS))
    return finish(a)


img(wall_grid()).save(OUT, optimize=True)
print(OUT, Image.open(OUT).size)
