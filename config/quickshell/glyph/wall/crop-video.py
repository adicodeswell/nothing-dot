#!/usr/bin/env python3
import sys
import os
import subprocess
from PIL import Image

def process_video(filepath):
    if not os.path.exists(filepath):
        return
    ext = os.path.splitext(filepath)[1].lower()
    if ext not in ['.mp4', '.webm', '.mkv', '.mov']:
        return

    # Check a test frame 1 second in (or first frame if < 1s)
    tmp_frame = f"/tmp/_crop_check_{os.getpid()}.png"
    subprocess.run([
        'ffmpeg', '-y', '-ss', '00:00:01', '-i', filepath,
        '-vframes', '1', tmp_frame
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    if not os.path.exists(tmp_frame):
        subprocess.run([
            'ffmpeg', '-y', '-i', filepath,
            '-vframes', '1', tmp_frame
        ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    if not os.path.exists(tmp_frame):
        return

    try:
        im = Image.open(tmp_frame)
        bbox = im.getbbox()
        orig_w, orig_h = im.size
    except Exception:
        bbox = None
        orig_w, orig_h = 0, 0
    finally:
        if os.path.exists(tmp_frame):
            os.remove(tmp_frame)

    if not bbox or orig_w == 0:
        return

    x1, y1, x2, y2 = bbox

    # Only crop if there are noticeable black borders (more than 12 pixels on any side)
    if x1 <= 12 and y1 <= 12 and (orig_w - x2) <= 12 and (orig_h - y2) <= 12:
        return

    # Ensure even dimensions for h264 encoder
    w = (x2 - x1) - ((x2 - x1) % 2)
    h = (y2 - y1) - ((y2 - y1) % 2)
    x1 = x1 + (x1 % 2)
    y1 = y1 + (y1 % 2)

    tmp_out = f"{filepath}.cropped.mp4"
    vf = f"crop={w}:{h}:{x1}:{y1},scale=1920:1080"

    res = subprocess.run([
        'ffmpeg', '-y', '-i', filepath,
        '-vf', vf,
        '-c:v', 'libx264', '-preset', 'fast', '-pix_fmt', 'yuv420p',
        '-c:a', 'copy',
        tmp_out
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    if res.returncode == 0 and os.path.exists(tmp_out) and os.path.getsize(tmp_out) > 1000:
        os.replace(tmp_out, filepath)
    else:
        if os.path.exists(tmp_out):
            os.remove(tmp_out)

if __name__ == '__main__':
    for arg in sys.argv[1:]:
        process_video(arg)
