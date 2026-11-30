"""Full on-device proof on a PINNED emulator serial.
Usage: ANDROID_SERIAL=emulator-5580 python tools/device_proof2.py"""
import subprocess, time, sys, os
from PIL import Image
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap, P, run

OUT = os.path.join("export", "proof_final.png")

def shot(path):
    run(*(P + ["shell", "screencap", "-p", "/sdcard/f.png"]))
    run(*(P + ["pull", "/sdcard/f.png", path]))

def blobs(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(int)
    h, w, _ = im.shape
    g, r, b = im[:, :, 1], im[:, :, 0], im[:, :, 2]
    mask = (g > 200) & (r < 130) & (b > 80) & (b < 170)
    colcount = mask.sum(axis=0)
    sm = np.convolve(colcount.astype(float), np.ones(9) / 9.0, mode="same")
    thresh = sm.max() * 0.25
    runs, start = [], None
    for x in range(w):
        if sm[x] >= thresh and start is None:
            start = x
        elif sm[x] < thresh and start is not None:
            runs.append((start, x)); start = None
    if start is not None:
        runs.append((start, w))
    out = []
    for x0, x1 in runs:
        if x1 - x0 < 15:
            continue
        sub = mask[:, x0:x1]
        ys, xs = np.where(sub)
        if len(xs) < 200:
            continue
        out.append((x0 + int(xs.mean()), int(ys.mean())))
    return sorted(out)

run(*(P + ["shell", "am", "force-stop", "com.mergebloom.game"]))
run(*(P + ["shell", "monkey", "-p", "com.mergebloom.game", "-c", "android.intent.category.LAUNCHER", "1"]))
time.sleep(30)
cells = []
for attempt in range(4):
    print("play attempt", attempt)
    tap(1300, 735, wait=12)
    shot(os.path.join("export", "final_before.png"))
    cells = blobs(os.path.join("export", "final_before.png"))
    print("items:", cells)
    if len(cells) >= 3:
        break
if len(cells) < 3:
    print("FAIL: no board after 4 tries")
    sys.exit(1)
for i in range(3):
    tap(cells[i][0], cells[i][1], wait=2)
time.sleep(4)
shot(os.path.join("export", "final_after.png"))
a = np.asarray(Image.open("export/final_after.png").convert("L"), dtype=float)
b = np.asarray(Image.open("export/final_before.png").convert("L"), dtype=float)
h = min(a.shape[0], b.shape[0]); w = min(a.shape[1], b.shape[1])
diff = float((abs(a[:h, :w] - b[:h, :w]) > 12).mean() * 100)
print("changed: %.2f%%" % diff)
print("PASS merge visibly changed the board" if diff > 1.0 else "FAIL no visible change")
sys.exit(0 if diff > 1.0 else 1)
