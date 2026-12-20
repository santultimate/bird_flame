"""Original Bird Flame world art: pillars, ground strips, clouds, default background,
"Get ready" / "Game over" screens and the menu backdrop.

Usage: python3 -I gen_world.py <assets/images dir> <font.ttf> <bird frame dir> <preview.png>
"""
import math
import random
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT, FONT, BIRDS, PREVIEW = sys.argv[1:5]
rnd = random.Random(7)


def font(sz):
    return ImageFont.truetype(FONT, sz)


# ---------------------------------------------------------------- pillars
PILLARS = {
    # name: (body, light, dark, cap, cap_light, accent)
    'pipe':        ((70, 58, 72), (110, 92, 110), (40, 32, 44), (90, 74, 92), (140, 118, 140), (255, 120, 30)),   # basalt + embers
    'pipe_forest': ((120, 80, 44), (160, 112, 64), (80, 50, 26), (60, 140, 60), (110, 190, 90), (70, 160, 70)),  # log + moss
    'pipe_ocean':  ((236, 110, 120), (255, 160, 160), (180, 70, 90), (250, 140, 150), (255, 200, 200), (255, 240, 200)),  # coral
    'pipe_space':  ((90, 100, 130), (150, 160, 190), (50, 56, 80), (110, 120, 150), (180, 190, 220), (80, 230, 255)),  # tech column
}


def pillar(name, w=52, h=320, cap_h=26):
    body, light, dark, cap, capl, acc = PILLARS[name]
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    inset = 4
    # shaft
    d.rectangle([inset, cap_h, w - inset - 1, h - 1], fill=body)
    d.rectangle([inset, cap_h, inset + 5, h - 1], fill=light)
    d.rectangle([w - inset - 7, cap_h, w - inset - 1, h - 1], fill=dark)
    if name == 'pipe':          # stone blocks with glowing cracks
        for y in range(cap_h + 18, h, 22):
            d.line([inset, y, w - inset - 1, y], fill=dark, width=2)
        for y in range(cap_h + 6, h, 44):
            d.line([w // 2, y, w // 2 - 4, y + 8, w // 2 + 2, y + 14], fill=acc, width=2)
    elif name == 'pipe_forest':  # bark rings
        for y in range(cap_h + 10, h, 16):
            d.arc([inset + 6, y, w - inset - 8, y + 8], 0, 180, fill=dark, width=2)
    elif name == 'pipe_ocean':   # coral bumps
        for y in range(cap_h + 8, h, 18):
            for x in (inset + 8, w - inset - 14):
                d.ellipse([x, y, x + 7, y + 7], fill=light)
    else:                        # tech panels + light strip
        for y in range(cap_h + 12, h, 30):
            d.rectangle([inset + 8, y, w - inset - 10, y + 16], outline=dark, width=2)
        d.line([w // 2, cap_h, w // 2, h], fill=acc, width=2)
    # outline
    d.rectangle([inset, cap_h, w - inset - 1, h - 1], outline=(30, 22, 30), width=2)
    # capital (wider block on top)
    d.rectangle([0, 0, w - 1, cap_h - 1], fill=cap, outline=(30, 22, 30), width=2)
    d.rectangle([3, 3, w - 4, 8], fill=capl)
    if name == 'pipe':
        for x in range(6, w - 6, 10):
            d.polygon([(x, 0), (x + 4, -8 + 8), (x + 8, 0)], fill=acc)
        d.rectangle([2, cap_h - 6, w - 3, cap_h - 3], fill=acc)
    elif name == 'pipe_forest':
        for x in range(2, w - 2, 8):
            d.ellipse([x, cap_h - 8, x + 9, cap_h + 1], fill=capl)
    elif name == 'pipe_space':
        for x in range(8, w - 8, 12):
            d.rectangle([x, cap_h - 9, x + 5, cap_h - 5], fill=acc)
    return im


# ---------------------------------------------------------------- ground
GROUNDS = {
    'ground':        ((58, 40, 50), (90, 64, 72), (255, 110, 30), (255, 200, 60)),   # volcanic rock + lava rim
    'ground_forest': ((110, 72, 40), (140, 96, 56), (70, 150, 60), (120, 200, 90)),
    'ground_ocean':  ((236, 208, 150), (250, 228, 180), (90, 190, 220), (200, 240, 255)),
    'ground_space':  ((96, 96, 110), (130, 130, 146), (150, 120, 220), (220, 200, 255)),
}


def ground(name, w=336, h=112):
    base, spot, rim, riml = GROUNDS[name]
    im = Image.new('RGBA', (w, h), base + (255,))
    d = ImageDraw.Draw(im)
    r = random.Random(name)
    for _ in range(60):
        x, y = r.randrange(0, w), r.randrange(18, h)
        s = r.randrange(3, 9)
        for ox in (0, -w, w):  # wrap so the strip tiles seamlessly
            d.ellipse([x + ox, y, x + ox + s, y + s * 0.7], fill=spot)
    d.rectangle([0, 0, w, 12], fill=rim)
    for x in range(0, w, 12):
        d.polygon([(x, 12), (x + 6, 18), (x + 12, 12)], fill=rim)
        d.rectangle([x + 2, 3, x + 6, 6], fill=riml)
    d.line([0, 0, w, 0], fill=(30, 22, 30), width=2)
    return im


# ---------------------------------------------------------------- clouds
CLOUDS = {
    'clouds':        (255, 236, 220, 200),
    'clouds_forest': (220, 245, 220, 190),
    'clouds_ocean':  (245, 252, 255, 210),
    'clouds_space':  (190, 140, 255, 120),
}


def clouds(name, w=1600, h=156):
    col = CLOUDS[name]
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    r = random.Random(name)
    x = 0
    while x < w:
        cw = r.randrange(120, 260)
        cy = r.randrange(40, 90)
        for k in range(6):
            bx = x + r.randrange(0, cw - 40)
            br = r.randrange(26, 52)
            for ox in (0, -w):
                d.ellipse([bx + ox - br, cy - br * 0.7, bx + ox + br, cy + br * 0.7], fill=col)
        x += cw + r.randrange(20, 120)
    return im.filter(ImageFilter.GaussianBlur(1.2))


# ---------------------------------------------------------------- default background
def background(w=288, h=512):
    im = Image.new('RGBA', (w, h))
    d = ImageDraw.Draw(im)
    top, bot = (40, 30, 80), (255, 140, 70)
    for y in range(h):
        t = y / h
        d.line([0, y, w, y], fill=tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3)))
    r = random.Random(3)
    for _ in range(40):
        x, y = r.randrange(w), r.randrange(0, h // 2)
        d.point((x, y), fill=(255, 240, 220))
    d.ellipse([190, 250, 250, 310], fill=(255, 210, 120))
    # far mountains / volcano
    d.polygon([(0, 400), (60, 330), (110, 380), (170, 300), (200, 320), (230, 290), (288, 360), (288, 512), (0, 512)], fill=(120, 60, 90))
    d.polygon([(150, 512), (210, 330), (226, 330), (288, 450), (288, 512)], fill=(80, 40, 70))
    d.rectangle([210, 326, 226, 334], fill=(255, 120, 40))
    d.polygon([(0, 512), (0, 430), (50, 410), (120, 440), (180, 420), (288, 445), (288, 512)], fill=(60, 30, 60))
    return im


# ---------------------------------------------------------------- text helpers
def fire_text(text, size, pad=6):
    f = font(size)
    l, t, r_, b = f.getbbox(text)
    w, h = r_ - l + pad * 2 + 6, b - t + pad * 2 + 6
    mask = Image.new('L', (w, h), 0)
    ImageDraw.Draw(mask).text((pad - l + 3, pad - t + 3), text, font=f, fill=255)
    grad = Image.new('RGBA', (w, h))
    gd = ImageDraw.Draw(grad)
    for y in range(h):
        k = y / h
        gd.line([0, y, w, y], fill=(255, int(230 - 150 * k), int(80 - 60 * k), 255))
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    outline = mask.filter(ImageFilter.MaxFilter(7))
    out.paste((40, 18, 30, 255), (0, 0), outline)
    out.paste(grad, (0, 0), mask)
    return out


def white_text(text, size):
    f = font(size)
    l, t, r_, b = f.getbbox(text)
    w, h = r_ - l + 14, b - t + 14
    mask = Image.new('L', (w, h), 0)
    ImageDraw.Draw(mask).text((7 - l, 7 - t), text, font=f, fill=255)
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    out.paste((40, 18, 30, 255), (0, 0), mask.filter(ImageFilter.MaxFilter(5)))
    out.paste((255, 255, 255, 255), (0, 0), mask)
    return out


def fit(im, maxw):
    if im.width <= maxw:
        return im
    return im.resize((maxw, int(im.height * maxw / im.width)), Image.LANCZOS)


def tap_icon(size):
    # a glowing ring + finger dot: our own "tap" hint
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = size // 2
    for k, a in ((0.48, 90), (0.36, 160)):
        rr = int(size * k)
        d.ellipse([c - rr, c - rr, c + rr, c + rr], outline=(255, 200, 80, a), width=max(2, size // 18))
    rr = int(size * 0.16)
    d.ellipse([c - rr, c - rr, c + rr, c + rr], fill=(255, 255, 255, 255), outline=(40, 18, 30, 255), width=max(2, size // 30))
    return im


def bird(scale):
    b = Image.open(f'{BIRDS}/bird_midflap.png')
    return b.resize((int(142 * scale), int(100 * scale)), Image.NEAREST)


def get_ready(w, h, bg=None):
    im = bg.copy() if bg is not None else Image.new('RGBA', (w, h), (0, 0, 0, 0))
    title = fit(fire_text('BIRD FLAME', int(h * 0.11)), int(w * 0.92))
    im.alpha_composite(title, ((w - title.width) // 2, int(h * 0.06)))
    ready = fit(white_text('PRÊT ?', int(h * 0.09)), int(w * 0.6))
    im.alpha_composite(ready, ((w - ready.width) // 2, int(h * 0.30)))
    b = bird(w / 360)
    im.alpha_composite(b, ((w - b.width) // 2, int(h * 0.48)))
    t = tap_icon(int(w * 0.28))
    im.alpha_composite(t, ((w - t.width) // 2, int(h * 0.66)))
    hint = fit(white_text('TOUCHE POUR VOLER', int(h * 0.045)), int(w * 0.9))
    im.alpha_composite(hint, ((w - hint.width) // 2, int(h * 0.88)))
    return im


def game_over(w=192, h=42):
    t = fire_text('GAME OVER', 60)
    t = t.resize((w, int(t.height * w / t.width)), Image.LANCZOS)
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    if t.height > h:
        t = t.resize((int(t.width * h / t.height), h), Image.LANCZOS)
    out.alpha_composite(t, ((w - t.width) // 2, (h - t.height) // 2))
    return out


def menu(w=900, h=1600):
    bg = background().resize((w, h), Image.NEAREST)
    g = ground('ground').resize((336 * 3, 112 * 3), Image.NEAREST)
    for x in range(0, w, g.width):
        bg.alpha_composite(g, (x, h - g.height))
    p = pillar('pipe').resize((52 * 3, 320 * 3), Image.NEAREST)
    bg.alpha_composite(p, (60, h - g.height - 700))
    bg.alpha_composite(p.transpose(Image.FLIP_TOP_BOTTOM), (60, -560))
    bg.alpha_composite(p, (w - 220, h - g.height - 520))
    bg.alpha_composite(p.transpose(Image.FLIP_TOP_BOTTOM), (w - 220, -760))
    # no bird here: the menu overlays the "get ready" art (message2.png) in the centre
    return bg.convert('RGB')


outs = {}
for n in PILLARS:
    p = pillar(n)
    outs[f'{n}.png'] = p
    if n == 'pipe':
        outs['pipe_rotated.png'] = p.transpose(Image.FLIP_TOP_BOTTOM)
for n in GROUNDS:
    outs[f'{n}.png'] = ground(n)
for n in CLOUDS:
    outs[f'{n}.png'] = clouds(n)
outs['background.png'] = background()
outs['gameover.png'] = game_over()
outs['message.png'] = get_ready(184, 267)
outs['message2.png'] = get_ready(1024, 1536, bg=Image.new('RGBA', (1024, 1536), (0, 0, 0, 0)))
outs['menu.jpg'] = menu()

for name, im in outs.items():
    im.save(f'{OUT}/{name}', quality=90) if name.endswith('.jpg') else im.save(f'{OUT}/{name}')

# preview sheet
sheet = Image.new('RGBA', (1500, 900), (70, 70, 80, 255))
x = 10
for n in ('pipe.png', 'pipe_forest.png', 'pipe_ocean.png', 'pipe_space.png', 'pipe_rotated.png'):
    sheet.alpha_composite(outs[n], (x, 10)); x += 62
y = 340
for n in ('ground.png', 'ground_forest.png', 'ground_ocean.png', 'ground_space.png'):
    sheet.alpha_composite(outs[n], (10 + (('ground.png', 'ground_forest.png', 'ground_ocean.png', 'ground_space.png').index(n) % 2) * 346, y + (('ground.png', 'ground_forest.png', 'ground_ocean.png', 'ground_space.png').index(n) // 2) * 120))
sheet.alpha_composite(outs['background.png'], (330, 10))
sheet.alpha_composite(outs['message.png'], (630, 10))
sheet.alpha_composite(outs['gameover.png'], (630, 290))
m2 = outs['message2.png'].copy(); m2.thumbnail((240, 360))
bgm = Image.new('RGBA', m2.size, (40, 40, 60, 255)); bgm.alpha_composite(m2)
sheet.alpha_composite(bgm, (830, 10))
mm = outs['menu.jpg'].convert('RGBA'); mm.thumbnail((240, 430))
sheet.alpha_composite(mm, (1090, 10))
for i, n in enumerate(('clouds.png', 'clouds_forest.png', 'clouds_ocean.png', 'clouds_space.png')):
    c = outs[n].copy(); c.thumbnail((700, 80))
    sheet.alpha_composite(c, (10 + (i % 2) * 720, 600 + (i // 2) * 90))
sheet.save(PREVIEW)
print('ok', len(outs), 'files')
