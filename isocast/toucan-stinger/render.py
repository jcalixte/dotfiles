"""Toucan stinger: renders a transparent flock transition from the site's toucan.svg.

usage: python3 render.py [--preview]     needs: pycairo, numpy, rsvg-convert, ffmpeg
"""
import math, os, random, re, subprocess, sys, tempfile
from multiprocessing import get_context
import cairo, numpy as np

SVG = os.path.expanduser("~/jclab/apoena/src/assets/icons/toucan.svg")
OUT = os.path.dirname(os.path.abspath(__file__))
W, H, FPS, DUR = 1920, 1080, 60, 3.0
MID, N = DUR / 2, round(FPS * DUR)
HOLD = 0.2            # screen stays covered for at least MID +/- HOLD seconds
SHUTTER, SUB = 0.4, 8 # motion blur: fraction of the frame interval, samples
SEED = 11
SPRITE = 1100

# (body, belly, beak) fills; the pink outline comes from the original file
PALETTES = [("#574b90", "#fff0f8", "#fff8e6"),
            ("#3b3270", "#ffd9ef", "#fff8e6"),
            ("#786fc4", "#fff0f8", "#fff8e6"),
            ("#c2448f", "#ffe6f4", "#fff8e6")]
DEPTH = [0.42, 0.2, 0.0]  # how far each layer (back to front) sinks into the shade colour
SHADE = (0.40, 0.17, 0.52)

BODY = ("M1235,391.5 C1000,391.5 566,400 566,882 L566,2148 L377,2400 "
        "C1409.3,2400.1 1234.8,987.4 1235.4,391.5Z")
BELLY = ("M1235,391.5 L1576,937 L1564,1270 C1564,2482.4 811.6,2296 811.6,2296 "
         "C1409,2100 1234.8,987.4 1235.4,391.5Z")
BEAK = ("M1235.4,391.5 C1235.4,549.6 1175.6,937.6 1577,937.6 L2414.6,937.6 "
        "C2414.6,632 2181,391.8 1877,391.8Z")

def sprites(tmp):
    src = open(SVG).read()
    out = []
    for d, depth in enumerate(DEPTH):
        for p, (body, belly, beak) in enumerate(PALETTES):
            fills = (f'<path d="{BELLY}" fill="{belly}"/><path d="{BODY}" fill="{body}"/>'
                     f'<path d="{BEAK}" fill="{beak}"/>')
            svg = re.sub(r'(<rect\b.*?/>)', lambda m: m[1] + fills, src, count=1, flags=re.S)
            f = f"{tmp}/{d}{p}"
            open(f + ".svg", "w").write(svg)
            subprocess.run(["rsvg-convert", "-w", str(SPRITE), "-h", str(SPRITE),
                            f + ".svg", "-o", f + ".png"], check=True)
            s = cairo.ImageSurface.create_from_png(f + ".png")
            c = cairo.Context(s)
            c.set_operator(cairo.OPERATOR_ATOP)
            c.set_source_rgba(*SHADE, depth); c.paint()
            s.flush(); out.append(s)
    return out

class Bird:
    def __init__(s, r, x, y, layer):
        s.x, s.y, s.layer = x, y, layer
        s.size = r.uniform(*[(560, 680), (640, 800), (760, 960)][layer])
        s.v = r.uniform(*[(2350, 2500), (2550, 2750), (2850, 3100)][layer])
        s.pal = r.randrange(len(PALETTES))
        s.tilt = r.uniform(-10, 8)
        s.amp, s.freq, s.ph = r.uniform(7, 13), r.uniform(.75, 1.25), r.uniform(0, math.tau)
        s.amp2, s.freq2, s.ph2 = r.uniform(2, 4), r.uniform(1.9, 2.7), r.uniform(0, math.tau)
        s.bob = r.uniform(25, 55)

    def pose(s, t):
        u = (t - MID) / MID
        glide = MID * (0.8 * u + 0.2 * u ** 3)     # the flock eases a little while it fills the screen
        a = math.tau * s.freq * t + s.ph
        x = s.x + s.v * glide + 14 * math.sin(a * .7)
        y = s.y + s.bob * math.sin(a)
        # the nose follows the climb/dive, slightly late, plus a faster body wobble
        rot = s.tilt + s.amp * math.cos(a - .5) + s.amp2 * math.sin(math.tau * s.freq2 * t + s.ph2)
        return x, y, math.radians(rot), 1 + .025 * math.sin(2 * a)

def draw(birds, t, spr, scale=1.0):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(W * scale), int(H * scale))
    c = cairo.Context(s); c.scale(scale, scale)
    for b in birds:
        x, y, rot, pulse = b.pose(t)
        if not -b.size < x < W + b.size: continue
        c.save()
        c.translate(x, y); c.rotate(rot)
        k = b.size / SPRITE
        c.scale(k / pulse, k * pulse)
        c.translate(-SPRITE * .46, -SPRITE * .42)
        c.set_source_surface(spr[b.layer * len(PALETTES) + b.pal])
        c.get_source().set_filter(cairo.FILTER_GOOD)
        c.paint(); c.restore()
    s.flush()
    return np.ndarray((s.get_height(), s.get_width(), 4), np.uint8, s.get_data()).copy()

def flock(spr):
    r = random.Random(SEED)
    birds = []
    # stragglers, as (seconds after the start / before the end, height, layer)
    for side, group in [(1, [(.04, .40, 2), (.24, .78, 1), (.34, .16, 1), (.44, .60, 2), (.52, .95, 1), (.56, .30, 0)]),
                        (-1, [(.04, .58, 2), (.22, .20, 1), (.33, .86, 1), (.45, .36, 2), (.53, .04, 1), (.56, .70, 0)])]:
        for edge, y, l in group:
            b = Bird(r, 0, H * y, l)
            x = b.pose(edge if side == 1 else DUR - edge)[0]
            b.x = (-.64 * b.size if side == 1 else W + .58 * b.size) - x
            birds.append(b)
    for layer, (dx, dy) in enumerate([(300, 250), (380, 330), (560, 480)]):
        half = W / 2 + 560 - 60 * layer
        x, col = -half, 0
        while x <= half:
            y = -60 + (col % 2) * dy / 2
            while y < H + 120:
                # ragged front and rear: edge birds spill outwards by a random amount
                spill = math.copysign(r.uniform(0, 520), x) if abs(x) > half - 450 else 0
                birds.append(Bird(r, W / 2 + x + spill + r.uniform(-.22, .22) * dx, y + r.uniform(-.2, .2) * dy, layer))
                y += dy
            x += dx; col += 1
    # plug what is still see-through during the hold with extra birds at the back
    times = np.linspace(MID - HOLD, MID + HOLD, 13)
    for _ in range(60):
        birds.sort(key=lambda b: b.layer)
        holes = [(int((draw(birds, t, spr, .25)[..., 3] < 255).sum()), t) for t in times]
        n, t = max(holes)
        if not n: break
        ys, xs = np.nonzero(draw(birds, t, spr, .25)[..., 3] < 255)
        i = r.randrange(len(xs))
        b = Bird(r, 0, 0, 0)
        px, py, *_ = b.pose(t)
        b.x, b.y = xs[i] * 4 - px + 60, ys[i] * 4 - py
        birds.insert(0, b)
    print("birds:", len(birds), "holes left:", n)
    return birds

def frame(i):
    acc = np.zeros((H, W, 4), np.float32)
    for k in range(SUB):
        acc += draw(BIRDS, (i + SHUTTER * ((k + .5) / SUB - .5)) / FPS, SPR)
    acc /= SUB                                   # premultiplied BGRA average
    a = acc[..., 3:4]
    rgb = np.where(a > 0, acc[..., :3] * 255 / np.maximum(a, 1e-3), 0)
    px = np.concatenate([rgb, a], 2).round().clip(0, 255).astype(np.uint8)
    return px.tobytes(), float((px[..., 3] == 255).mean()), float((px[..., 3] > 0).mean())

def encoder(args, name):
    return subprocess.Popen(["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "bgra",
        "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", *args, f"{OUT}/{name}"], stdin=subprocess.PIPE)

CS = "scale=out_color_matrix=bt709:out_range=tv"
TAGS = ["-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv"]
with tempfile.TemporaryDirectory() as tmp:
    SPR = sprites(tmp)
BIRDS = flock(SPR)
if __name__ == "__main__":
    step = 9 if "--preview" in sys.argv else 1
    encs = [] if step > 1 else [
        encoder(["-vf", CS + ",format=yuva420p", "-c:v", "libvpx-vp9", "-crf", "18", "-b:v", "0",
                 "-row-mt", "1", "-auto-alt-ref", "0", *TAGS], "toucan-stinger.webm"),
        encoder(["-vf", CS + ",format=yuva444p10le", "-c:v", "prores_ks", "-profile:v", "4444",
                 "-alpha_bits", "16", "-vendor", "apl0", *TAGS], "toucan-stinger.mov")]
    idx = range(0, N, step); full = []
    with get_context("fork").Pool() as pool:
        for i, (raw, solid, seen) in zip(idx, pool.imap(frame, idx)):
            if step > 1:
                os.makedirs(f"{OUT}/preview", exist_ok=True)
                subprocess.run(["magick", "-size", f"{W}x{H}", "-depth", "8", "bgra:-", "-resize", "640x",
                    "-background", "#5aa27c", "-flatten", f"{OUT}/preview/{i:03}.png"], input=raw, check=True)
            for e in encs: e.stdin.write(raw)
            if solid == 1: full.append(i)
            if step > 1 or i % 10 == 0 or i == N - 1: print(f"frame {i:3} opaque {solid:7.2%} touched {seen:7.2%}")
    for e in encs: e.stdin.close(); assert e.wait() == 0
    print("fully covered frames:", full[0] if full else None, "to", full[-1] if full else None, "count", len(full))
