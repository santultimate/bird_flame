"""Synthesised Bird Flame sound effects (16-bit mono 44.1 kHz WAV).

fly.wav: short airy whoosh; point.wav: two-note chime; collision.wav: low thud + crackle.
Usage: python3 -I gen_sfx.py <assets/audio dir>
"""
import math
import random
import struct
import sys
import wave

OUT = sys.argv[1]
SR = 44100
rnd = random.Random(11)


def write(name, samples):
    peak = max(1e-9, max(abs(s) for s in samples))
    data = b''.join(struct.pack('<h', int(max(-1, min(1, s / peak * 0.8)) * 32767)) for s in samples)
    with wave.open(f'{OUT}/{name}', 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)


def fly():
    n = int(SR * 0.22)
    out, lp = [], 0.0
    for i in range(n):
        t = i / n
        cutoff = 0.05 + 0.35 * math.sin(math.pi * t)          # opening/closing filter
        lp += cutoff * (rnd.uniform(-1, 1) - lp)
        env = math.sin(math.pi * t) ** 1.5
        tone = 0.25 * math.sin(2 * math.pi * (300 + 500 * t) * i / SR)
        out.append((lp + tone) * env)
    return out


def point():
    out = []
    for f, dur in ((880, 0.09), (1320, 0.22)):
        n = int(SR * dur)
        for i in range(n):
            t = i / SR
            env = math.exp(-t * 14) * min(1, i / 200)
            out.append(env * (math.sin(2 * math.pi * f * t) + 0.3 * math.sin(4 * math.pi * f * t)))
    return out


def collision():
    n = int(SR * 0.35)
    out = []
    for i in range(n):
        t = i / SR
        f = 140 * math.exp(-t * 6) + 50
        body = math.sin(2 * math.pi * f * t) * math.exp(-t * 9)
        crackle = rnd.uniform(-1, 1) * math.exp(-t * 25) * 0.6
        out.append(body + crackle)
    return out


write('fly.wav', fly())
write('point.wav', point())
write('collision.wav', collision())
print('ok')
