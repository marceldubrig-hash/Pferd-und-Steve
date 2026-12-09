#!/usr/bin/env python3
"""Regenerate the short original non-verbal care sounds, with fixed seeds."""
from pathlib import Path
import math
import random
import struct
import wave

dest = Path(__file__).resolve().parents[1] / 'assets/farm_new/audio'
dest.mkdir(parents=True, exist_ok=True)
rate = 22050
for index, (name, seconds, pulses, color) in enumerate((
    ('feed', .84, (0, .13, .26, .44, .54), .61),
    ('clean', 1.00, (0, .22, .45, .68), .18),
    ('drink', .79, (0, .12, .23, .42, .56), .29),
    ('rest', .64, (0, .20), .09),
)):
    rng = random.Random(8012 + index)
    data = bytearray()
    low = 0.
    for i in range(round(rate * seconds)):
        t = i / rate
        noise = rng.uniform(-1, 1)
        low += color * (noise - low)
        env = sum(min((t - a) * 70, 1) * math.exp(-(t-a) * (22 - index * 3)) for a in pulses if t >= a)
        ripple = math.sin(2 * math.pi * (110 + index * 85 + 18 * math.sin(t * 40)) * t)
        end = min(1., (seconds - t) * 25)
        value = (low * .45 + ripple * .035 * index) * env * end
        data.extend(struct.pack('<h', int(max(-1., min(1., value)) * 32767)))
    with wave.open(str(dest / f'{name}_v01.wav'), 'wb') as f:
        f.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
        f.writeframes(data)
