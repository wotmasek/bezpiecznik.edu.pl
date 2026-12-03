#!/usr/bin/env python3
"""Joins demo_*.mp4 and burns the scene captions from steps.txt into
demo_quality.mp4 (1.5x speed; the first caption says so)."""
import subprocess, textwrap, pathlib
D = pathlib.Path(__file__).parent
parts = sorted(D.glob('demo_[0-9]*.mp4'), key=lambda p: int(p.stem.split('_')[1]))
(D / 'list.txt').write_text(''.join(f"file '{p.name}'\n" for p in parts))
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', 'list.txt', '-c', 'copy', 'raw.mp4'], cwd=D, check=True)
steps = [l.split(' ', 1) for l in (D / 'steps.txt').read_text().splitlines() if l.strip()]
steps = [(float(t), c) for t, c in steps]
def ts(t):
    h, r = divmod(t, 3600); m, sec = divmod(r, 60)
    return f"{int(h)}:{int(m):02d}:{sec:05.2f}"
# ffmpeg here has no drawtext; libass renders the captions (top, boxed).
ass = ["[Script Info]", "ScriptType: v4.00+", "PlayResX: 1080", "PlayResY: 2700", "WrapStyle: 0", "",
       "[V4+ Styles]",
       "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding",
       "Style: Cap,DejaVu Sans,48,&H00FFFFFF,&H00FFFFFF,&H00000000,&H00000000,-1,0,0,0,100,100,0,0,1,0,0,8,60,60,50,1",
       "", "[Events]", "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"]
for i, (t, c) in enumerate(steps):
    if c == 'Koniec':
        continue
    end = steps[i + 1][0] if i + 1 < len(steps) else t + 30
    if i == 0:
        c += ' · film przyspieszony 1,5×'
    ass.append(f"Dialogue: 0,{ts(t)},{ts(end)},Cap,,0,0,0,,{c}")
(D / 'captions.ass').write_text('\n'.join(ass) + '\n', encoding='utf-8')
# A caption band above the phone screen: nothing in the app is covered.
vf = 'pad=1080:2700:0:360:color=0x171a1a,subtitles=captions.ass,setpts=PTS/1.5,scale=720:-2'
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', 'raw.mp4', '-vf', vf, '-an', '-c:v', 'libx264', '-crf', '24', '-preset', 'medium',
                '-pix_fmt', 'yuv420p', '-movflags', '+faststart', 'demo_quality.mp4'], cwd=D, check=True)
print('demo_quality.mp4')
