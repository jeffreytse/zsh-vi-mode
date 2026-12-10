#!/usr/bin/env python3
"""Record docs/demo/demo.tape and add its captions and key labels.

usage (from the repository root):
    python3 docs/demo/render.py [--no-record]

Needs vhs, ffmpeg and Pillow. In the tape, `#= text` sets the caption
shown at the top from that point of the scene on, and `#> keys` shows a key
label at the bottom right. Their times come from the tape's Type/Sleep/key
commands, scaled to the length each scene really has in the recording.
Writes docs/public/media/demo.{mp4,webm,gif} and demo-poster.jpg.
"""
import os
import re
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
TAPE = ROOT / 'docs/demo/demo.tape'
BUILD = ROOT / 'docs/demo/build'
RAW = BUILD / 'raw.mp4'
MEDIA = ROOT / 'docs/public/media'
FONT = os.environ.get('DEMO_FONT', '/System/Library/Fonts/Menlo.ttc')

KEY_HOLD = 1.3       # longest time a key label stays up, in seconds
SPEED = re.compile(r'@(\d+(?:\.\d+)?)(ms|s)')


def seconds(value, unit):
    return float(value) / 1000 if unit == 'ms' else float(value)


def parse_tape():
    """Split the tape into visible scenes: [(duration, [(t, kind, text)])]."""
    speed = 0.05
    scenes, events, t, hidden = [], [], 0.0, True
    for line in TAPE.read_text().splitlines():
        line = line.strip()
        if line.startswith('#='):
            events.append((t, 'caption', line[2:].strip()))
            continue
        if line.startswith('#>'):
            events.append((t, 'key', line[2:].strip()))
            continue
        if not line or line.startswith('#'):
            continue
        word, _, rest = line.partition(' ')
        if word == 'Set' and rest.startswith('TypingSpeed'):
            m = re.search(r'(\d+(?:\.\d+)?)(ms|s)', rest)
            speed = seconds(*m.groups())
        elif word == 'Hide':
            if not hidden:
                scenes.append((t, events))
            hidden = True
        elif word == 'Show':
            hidden, events, t = False, [], 0.0
        elif hidden:
            continue
        elif word == 'Sleep':
            t += seconds(*re.fullmatch(r'(\d+(?:\.\d+)?)(ms|s)', rest).groups())
        elif word.startswith('Type'):
            m = SPEED.search(word)
            step = seconds(*m.groups()) if m else speed
            text = re.fullmatch(r'(["`])(.*)\1', rest).group(2)
            t += step * len(text)
        else:  # a key such as Escape, Enter or Ctrl+V, maybe with a count
            m = SPEED.search(word)
            step = seconds(*m.groups()) if m else speed
            t += step * (int(rest) if rest.isdigit() else 1)
    if not hidden:
        scenes.append((t, events))
    return scenes


def frame_diffs():
    """Changed pixels between consecutive frames (small grey frames)."""
    w, h = 140, 50
    raw = subprocess.run(
        ['ffmpeg', '-v', 'error', '-i', str(RAW), '-vf', f'scale={w}:{h},format=gray',
         '-f', 'rawvideo', '-'], check=True, capture_output=True).stdout
    n = w * h
    frames = [raw[i:i + n] for i in range(0, len(raw), n)]
    diffs = [0] + [sum(abs(a - b) > 40 for a, b in zip(p, q))
                   for p, q in zip(frames, frames[1:])]
    return diffs


def probe(field):
    out = subprocess.run(
        ['ffprobe', '-v', 'error', '-select_streams', 'v', '-show_entries',
         f'stream={field}', '-of', 'csv=p=0', str(RAW)],
        check=True, capture_output=True, text=True).stdout.strip()
    return out


def scene_starts(scenes, duration, fps):
    """Find each scene cut: the biggest change near where the tape puts it."""
    diffs = frame_diffs()
    total = sum(d for d, _ in scenes)
    starts, expected = [0.0], 0.0
    for d, _ in scenes[:-1]:
        expected += d * duration / total
        lo, hi = int((expected - 1.5) * fps), int((expected + 1.5) * fps)
        best = max(range(max(lo, 1), min(hi, len(diffs))), key=lambda i: diffs[i])
        starts.append(best / fps)
    return starts


def timeline(scenes, starts, duration):
    """Absolute (start, end, caption, key) intervals for the overlays."""
    items = []
    ends = starts[1:] + [duration]
    for (length, events), start, end in zip(scenes, starts, ends):
        scale = (end - start) / length
        at = lambda t: start + t * scale
        captions = [(at(t), x) for t, k, x in events if k == 'caption']
        keys = [(at(t), x) for t, k, x in events if k == 'key']
        for i, (t, text) in enumerate(captions):
            stop = captions[i + 1][0] if i + 1 < len(captions) else end
            items.append(('caption', t, stop, text))
        for i, (t, text) in enumerate(keys):
            stop = min(t + KEY_HOLD, keys[i + 1][0] if i + 1 < len(keys) else end)
            items.append(('key', t, stop, text))
    return items


def draw(kind, text, size, path):
    w, h = size
    img = Image.new('RGBA', size, (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind == 'caption':
        font = ImageFont.truetype(FONT, 21, index=1)
        tw = d.textlength(text, font=font)
        d.text(((w - tw) / 2, 7), text, font=font, fill=(245, 224, 220, 255))
    else:
        font = ImageFont.truetype(FONT, 32, index=1)
        tw = d.textlength(text, font=font)
        pw, ph = tw + 40, 58
        x0, y0 = w - pw - 28, h - ph - 24
        d.rounded_rectangle((x0, y0, x0 + pw, y0 + ph), radius=12,
                            fill=(49, 50, 68, 240), outline=(207, 23, 23, 255), width=3)
        d.text((x0 + 20, y0 + 9), text, font=font, fill=(245, 245, 245, 255))
    img.save(path)


def main():
    BUILD.mkdir(parents=True, exist_ok=True)
    if '--no-record' not in sys.argv:
        subprocess.run(['vhs', str(TAPE)], cwd=ROOT, check=True)
    scenes = parse_tape()
    duration = float(subprocess.run(
        ['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0',
         str(RAW)], check=True, capture_output=True, text=True).stdout)
    num, den = probe('r_frame_rate').split('/')
    fps = int(num) / int(den)
    size = tuple(int(v) for v in probe('width,height').split(','))
    starts = scene_starts(scenes, duration, fps)
    print('scenes start at', ', '.join(f'{s:.2f}s' for s in starts))

    items = timeline(scenes, starts, duration)
    inputs, chain, last = [], [], '0:v'
    for i, (kind, t0, t1, text) in enumerate(items):
        png = BUILD / f'overlay-{i}.png'
        draw(kind, text, size, png)
        inputs += ['-i', str(png)]
        out = f'v{i}'
        chain.append(f"[{last}][{i + 1}:v]overlay=enable='between(t,{t0:.3f},{t1:.3f})'[{out}]")
        last = out
        print(f'  {t0:6.2f}-{t1:6.2f}s  {kind:7} {text}')
    composed = BUILD / 'composed.mp4'
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', str(RAW), *inputs,
                    '-filter_complex', ';'.join(chain), '-map', f'[{last}]',
                    '-c:v', 'libx264', '-crf', '12', '-pix_fmt', 'yuv420p', str(composed)],
                   check=True)

    MEDIA.mkdir(parents=True, exist_ok=True)
    run = lambda *a: subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', str(composed), *a],
                                    check=True)
    run('-c:v', 'libx264', '-crf', '26', '-preset', 'slow', '-pix_fmt', 'yuv420p',
        '-movflags', '+faststart', '-an', str(MEDIA / 'demo.mp4'))
    run('-c:v', 'libvpx-vp9', '-crf', '40', '-b:v', '0', '-an', str(MEDIA / 'demo.webm'))
    run('-vf', 'fps=15,split[a][b];[a]palettegen=max_colors=64[p];[b][p]paletteuse=dither=none',
        str(MEDIA / 'demo.gif'))
    # Poster: the visual block change, the most telling moment.
    poster_at = next(t1 - 0.2 for k, t0, t1, x in items if k == 'caption'
                     and x.startswith('Change three'))
    run('-ss', f'{poster_at:.2f}', '-frames:v', '1', '-q:v', '3', str(MEDIA / 'demo-poster.jpg'))
    for f in ('demo.mp4', 'demo.webm', 'demo.gif', 'demo-poster.jpg'):
        print(f'{f}: {(MEDIA / f).stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
