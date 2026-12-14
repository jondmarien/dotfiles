import os, random, sys, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 2560, 1440
FONT = os.path.expanduser("~/.local/share/fonts/JetBrainsMono-Regular.ttf")
BOLD = os.path.expanduser("~/.local/share/fonts/JetBrainsMono-Bold.ttf")
GREEN = np.array([0, 255, 65], "float32")
PURPLE = np.array([177, 75, 255], "float32")
out = sys.argv[1]
GLYPHS = "0123456789ABCDEF<>/\\{}[]#$%&*+=:;|~"


def arr(img):
    return np.asarray(img, "float32")


def img(a):
    return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))


def blur(a, r):
    return arr(img(a).filter(ImageFilter.GaussianBlur(r)))


def bloom(a, r1=6, r2=24, k=(0.9, 0.6)):
    bright = np.clip(a - 60, 0, 255)
    return a + k[0] * blur(bright, r1) + k[1] * blur(bright, r2)


def base_gradient(seed):
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:H, 0:W].astype("float32")
    a = np.zeros((H, W, 3), "float32") + [4, 3, 8]
    # purple haze blobs
    for cx, cy, rad, col, s in [
        (0.75 * W, 0.85 * H, 0.75 * W, PURPLE, 0.30),
        (0.15 * W, 0.10 * H, 0.55 * W, PURPLE * 0.6, 0.18),
        (0.45 * W, 0.55 * H, 0.45 * W, GREEN * 0.35, 0.10),
    ]:
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / rad
        a += (np.exp(-d * d * 2.2) * s)[..., None] * col
    a += rng.normal(0, 2.2, (H, W, 1))  # film grain
    return a


def finish(a, path):
    yy, xx = np.mgrid[0:H, 0:W].astype("float32")
    r = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2)
    a = a * np.clip(1.2 - 0.6 * r, 0.2, 1)[..., None]
    a[::3] *= 0.85  # scanlines
    # subtle chromatic aberration
    a[..., 0] = np.roll(a[..., 0], 2, axis=1)
    a[..., 2] = np.roll(a[..., 2], -2, axis=1)
    img(a).save(path, quality=93)


def rain_layer(rng, size, density, color, head_col, blur_r, alpha):
    layer = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(layer)
    f = ImageFont.truetype(FONT, size)
    cw, ch = int(size * 0.9), int(size * 1.2)
    for col in range(W // cw + 1):
        if rng.random() > density:
            continue
        for _ in range(rng.integers(1, 3)):
            head = int(rng.integers(-5, H // ch + 15))
            length = int(rng.integers(6, 45))
            for i in range(length):
                row = head - i
                if not 0 <= row * ch <= H:
                    continue
                t = (1 - i / length) ** 1.6
                c = head_col if i == 0 else tuple(int(v * (0.12 + 0.88 * t)) for v in color)
                d.text((col * cw, row * ch), GLYPHS[rng.integers(len(GLYPHS))], font=f, fill=c)
    a = arr(layer)
    if blur_r:
        a = blur(a, blur_r)
    return a * alpha


def wall_rain(path):
    rng = np.random.default_rng(7)
    a = base_gradient(1)
    a += rain_layer(rng, 14, 0.55, (140, 60, 230), (220, 180, 255), 1.6, 0.55)   # far, purple
    a += rain_layer(rng, 22, 0.40, (0, 230, 70), (210, 255, 220), 0, 0.95)       # mid, green
    a += rain_layer(rng, 46, 0.08, (190, 90, 255), (240, 210, 255), 7, 0.9)       # near bokeh, purple
    a += rain_layer(rng, 64, 0.04, (0, 255, 90), (220, 255, 230), 12, 0.8)        # nearest, green blur
    finish(bloom(a), path)


def wall_grid(path):
    rng = np.random.default_rng(42)
    a = base_gradient(2)
    hz = int(H * 0.58)
    layer = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(layer)
    # horizon glow
    yy = np.arange(H, dtype="float32")
    a += (np.exp(-((yy - hz) / 40) ** 2) * 0.55)[:, None, None] * PURPLE
    a += (np.exp(-((yy - hz) / 10) ** 2) * 0.5)[:, None, None] * GREEN
    # perspective floor grid
    vx = W / 2
    for i in range(-40, 41):
        x_bottom = vx + i * 140
        d.line([(vx + i * 6, hz), (x_bottom, H)], fill=(120, 50, 200), width=2)
    for k in range(1, 30):
        y = hz + (H - hz) * (k / 30) ** 2.2
        shade = int(60 + 140 * (k / 30))
        d.line([(0, y), (W, y)], fill=(shade // 2, shade // 5, shade), width=2)
    # network nodes in the sky
    nodes = [(rng.uniform(80, W - 80), rng.uniform(60, hz - 120)) for _ in range(46)]
    for i, (x, y) in enumerate(nodes):
        near = sorted(nodes, key=lambda p: (p[0] - x) ** 2 + (p[1] - y) ** 2)[1:3]
        for nx, ny in near:
            d.line([(x, y), (nx, ny)], fill=(70, 30, 120), width=1)
    small = ImageFont.truetype(FONT, 15)
    for i, (x, y) in enumerate(nodes):
        hot = rng.random() < 0.18
        col = (0, 255, 65) if hot else (180, 90, 255)
        r = 6 if hot else 4
        d.ellipse([x - r, y - r, x + r, y + r], fill=col)
        if rng.random() < 0.45:
            label = f"10.13.{rng.integers(0, 255)}.{rng.integers(1, 254)}" if not hot else "PWNED"
            d.text((x + 12, y - 9), label, font=small, fill=(0, 200, 60) if hot else (130, 90, 190))
    # terminal prompt
    big = ImageFont.truetype(BOLD, 72)
    msg = "root@darknet:~# _"
    tw = d.textlength(msg, font=big)
    d.text(((W - tw) / 2, hz - 170), msg, font=big, fill=(200, 255, 215))
    a += arr(layer)
    # floor reflection fade
    fade = np.clip((np.arange(H) - hz) / (H - hz), 0, 1)
    a[hz:] *= (0.55 + 0.45 * fade[hz:])[:, None, None]
    finish(bloom(a, 5, 30, (1.0, 0.8)), path)


wall_rain(f"{out}/1-deep-rain.jpg")
wall_grid(f"{out}/2-netscape.jpg")
print("ok")
