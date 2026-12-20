"""Original Bird Flame sprites: a round chick with a flame crest and flame wings.

Drawn on a 35x25 pixel grid, scaled x4 into the 142x100 frame the game expects.
Usage: python3 -I gen_birds.py <assets/images dir> <preview.png>
"""
import sys
from PIL import Image, ImageDraw

OUT = sys.argv[1]
PREVIEW = sys.argv[2]
GW, GH, S = 35, 25, 4
OUTLINE = (40, 22, 30, 255)


def rgba(c):
    return tuple(c) + (255,) if len(c) == 3 else tuple(c)


PALETTES = {
    'bird':           dict(main=(214, 52, 44), shade=(160, 32, 36), belly=(252, 238, 220), beak=(255, 160, 30), flame=(255, 120, 20), flame2=(255, 220, 60), wing=(255, 110, 30), wing2=(255, 200, 70)),
    'blue_bird':      dict(main=(44, 112, 220), shade=(28, 72, 160), belly=(214, 236, 255), beak=(255, 170, 40), flame=(60, 200, 255), flame2=(220, 250, 255), wing=(40, 170, 240), wing2=(180, 235, 255)),
    'red-mouth_bird': dict(main=(246, 244, 240), shade=(200, 196, 200), belly=(255, 255, 255), beak=(225, 30, 40), flame=(230, 40, 50), flame2=(255, 140, 120), wing=(235, 60, 60), wing2=(255, 170, 150)),
    'golden_bird':    dict(main=(242, 188, 36), shade=(196, 138, 20), belly=(255, 244, 184), beak=(255, 120, 30), flame=(255, 250, 210), flame2=(255, 255, 255), wing=(255, 214, 80), wing2=(255, 250, 200)),
    'rainbow_bird':   dict(main=None, shade=(120, 60, 160), belly=(255, 250, 240), beak=(255, 160, 30), flame=(255, 80, 160), flame2=(120, 230, 255), wing=(140, 90, 255), wing2=(120, 240, 160)),
    'ninja_bird':     dict(main=(46, 46, 58), shade=(24, 24, 32), belly=(120, 120, 136), beak=(255, 160, 30), flame=(150, 70, 220), flame2=(220, 170, 255), wing=(70, 70, 90), wing2=(140, 140, 170), band=(220, 30, 40)),
    'fire_bird':      dict(main=(255, 110, 20), shade=(200, 60, 10), belly=(255, 226, 150), beak=(255, 240, 80), flame=(255, 40, 20), flame2=(255, 240, 80), wing=(255, 60, 20), wing2=(255, 230, 60)),
    'ice_bird':       dict(main=(168, 226, 246), shade=(110, 180, 220), belly=(250, 254, 255), beak=(120, 190, 255), flame=(255, 255, 255), flame2=(190, 240, 255), wing=(140, 210, 255), wing2=(240, 252, 255)),
    'electric_bird':  dict(main=(250, 222, 40), shade=(200, 170, 20), belly=(255, 250, 200), beak=(60, 60, 80), flame=(60, 160, 255), flame2=(200, 240, 255), wing=(40, 120, 255), wing2=(160, 220, 255)),
    'cosmic_bird':    dict(main=(92, 40, 160), shade=(54, 20, 110), belly=(190, 160, 240), beak=(255, 200, 60), flame=(255, 70, 200), flame2=(255, 200, 250), wing=(160, 60, 230), wing2=(255, 150, 240), stars=True),
}
RAINBOW = [(230, 50, 50), (250, 150, 30), (250, 220, 40), (60, 200, 90), (50, 140, 230), (140, 80, 220)]

CX, CY, RX, RY = 17, 14, 11, 9


def in_body(x, y):
    return ((x - CX) / RX) ** 2 + ((y - CY) / RY) ** 2 <= 1.0


def wing_cells(pose):
    # Flame-shaped wing anchored at the body's left-centre.
    if pose == 'up':
        rows = {6: (8, 10), 7: (7, 11), 8: (7, 12), 9: (8, 13), 10: (9, 14), 11: (10, 15), 12: (11, 15)}
        tips = [(6, 5), (9, 4), (7, 6)]
    elif pose == 'mid':
        rows = {12: (6, 15), 13: (4, 16), 14: (5, 16), 15: (7, 15), 16: (9, 14)}
        tips = [(3, 13), (4, 15), (2, 14)]
    else:
        rows = {15: (10, 16), 16: (9, 16), 17: (8, 15), 18: (8, 14), 19: (8, 13), 20: (9, 12), 21: (10, 11)}
        tips = [(7, 21), (9, 22), (8, 23)]
    cells = {(x, y) for y, (a, b) in rows.items() for x in range(a, b + 1)}
    cells.update(tips)
    return cells


def draw_bird(p, pose):
    g = {}
    # tail flame (behind body)
    for (x, y) in [(4, 12), (3, 13), (4, 13), (2, 14), (3, 14), (4, 14), (3, 15), (4, 15), (4, 16), (5, 13), (5, 14), (5, 15)]:
        g[(x, y)] = p['flame'] if x < 4 else p['flame2']
    # body
    for y in range(GH):
        for x in range(GW):
            if in_body(x, y):
                if p['main'] is None:
                    band = min(len(RAINBOW) - 1, max(0, (y - (CY - RY)) * len(RAINBOW) // (2 * RY + 1)))
                    col = RAINBOW[band]
                else:
                    col = p['main']
                belly = (y >= CY + 1 and x >= CX - 6) or (x >= CX + 3 and y >= CY - 1)
                if belly and ((x - CX - 2) / 9) ** 2 + ((y - CY - 3) / 6) ** 2 <= 1.0:
                    col = p['belly']
                elif y >= CY + RY - 2 and p['main'] is not None:
                    col = p['shade']
                g[(x, y)] = col
    if p.get('stars'):
        for (x, y) in [(12, 9), (16, 7), (10, 13), (14, 11)]:
            g[(x, y)] = (255, 255, 255)
    # flame crest on the head
    crest = {
        (15, 5): 'flame', (16, 4): 'flame', (16, 5): 'flame2', (17, 3): 'flame', (17, 4): 'flame2', (17, 5): 'flame2',
        (18, 2): 'flame', (18, 3): 'flame', (18, 4): 'flame2', (18, 5): 'flame2', (19, 3): 'flame', (19, 4): 'flame2',
        (19, 5): 'flame2', (20, 4): 'flame', (20, 5): 'flame', (21, 3): 'flame', (21, 4): 'flame', (14, 4): 'flame',
    }
    for k, v in crest.items():
        g[k] = p[v]
    # ninja headband
    if 'band' in p:
        for x in range(9, 29):
            for y in (10, 11):
                if in_body(x, y):
                    g[(x, y)] = p['band']
        for (x, y) in [(8, 10), (7, 11), (6, 11), (5, 12), (7, 12)]:
            g[(x, y)] = p['band']
    # eye
    for x in range(22, 26):
        for y in range(9, 13):
            g[(x, y)] = (255, 255, 255)
    for (x, y) in [(24, 10), (25, 10), (24, 11), (25, 11)]:
        g[(x, y)] = (20, 20, 30)
    g[(24, 10)] = (255, 255, 255) if False else (20, 20, 30)
    g[(25, 10)] = (90, 90, 110)
    # blush
    for (x, y) in [(22, 15), (23, 15)]:
        if 'band' not in p:
            g[(x, y)] = (255, 140, 150)
    # beak (triangle pointing right)
    beak = {(28, 12), (29, 12), (28, 13), (29, 13), (30, 13), (31, 13), (28, 14), (29, 14), (30, 14), (31, 14), (32, 14), (28, 15), (29, 15), (30, 15), (31, 15), (28, 16), (29, 16)}
    for c in beak:
        g[c] = p['beak']
    # wing
    w = wing_cells(pose)
    for (x, y) in w:
        inner = (x + y) % 3 == 0 or (x, y) in {(9, 9), (10, 10), (8, 14), (10, 14), (11, 18), (10, 19)}
        g[(x, y)] = p['wing2'] if inner else p['wing']

    # outline: any empty cell touching a filled cell
    filled = set(g)
    for (x, y) in list(filled):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n not in filled and 0 <= n[0] < GW and 0 <= n[1] < GH:
                g[n] = OUTLINE[:3]

    im = Image.new('RGBA', (GW, GH), (0, 0, 0, 0))
    for (x, y), c in g.items():
        if 0 <= x < GW and 0 <= y < GH:
            im.putpixel((x, y), rgba(c))
    big = im.resize((GW * S, GH * S), Image.NEAREST)
    frame = Image.new('RGBA', (142, 100), (0, 0, 0, 0))
    frame.paste(big, (1, 0), big)
    return frame


preview = Image.new('RGBA', (142 * 3 + 20, 104 * len(PALETTES)), (90, 140, 200, 255))
for i, (name, pal) in enumerate(PALETTES.items()):
    for j, pose in enumerate(('up', 'mid', 'down')):
        fr = draw_bird(pal, pose)
        fr.save(f'{OUT}/{name}_{pose}flap.png')
        preview.paste(fr, (j * 148, i * 104), fr)
preview.save(PREVIEW)
print('ok', len(PALETTES) * 3, 'frames')
