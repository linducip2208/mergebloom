"""Vision-based on-device merge proof: find green items, tap 3, verify change."""
import subprocess, time, sys, os
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap, P, run

def shot(name):
    run(*(P + ["shell", "screencap", "-p", "/sdcard/%s.png" % name]))
    run(*(P + ["pull", "/sdcard/%s.png" % name, os.path.join("export", name + ".png")]))

def blobs(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(int)
    h, w, _ = im.shape
    g, r, b = im[:, :, 1], im[:, :, 0], im[:, :, 2]
    mask = (g > 200) & (r < 130) & (b > 80) & (b < 170)
    colcount = mask.sum(axis=0)
    # smooth + threshold
    sm = np.convolve(colcount.astype(float), np.ones(9) / 9.0, mode="same")
    thresh = sm.max() * 0.25
    runs = []
    start = None
    for x in range(w):
        if sm[x] >= thresh and start is None:
            start = x
        elif sm[x] < thresh and start is not None:
            runs.append((start, x))
            start = None
    if start is not None:
        runs.append((start, w))
    out = []
    for x0, x1 in runs:
        if x1 - x0 < 15:
            continue
        sub = mask[:, x0:x1]
        ys, xs = np.where(sub)
        if len(xs) < 100:
            continue
        out.append((x0 + int(xs.mean()), int(ys.mean())))
    out.sort()
    return out

def main():
    run(*(P + ["shell", "am", "force-stop", "com.mergebloom.game"]))
    run(*(P + ["shell", "monkey", "-p", "com.mergebloom.game", "-c", "android.intent.category.LAUNCHER", "1"]))
    time.sleep(35)
    cells = []
    for attempt in range(4):
        print("play tap, attempt", attempt)
        tap(1300, 735, wait=10)
        shot("proof_before")
        cells = blobs(os.path.join("export", "proof_before.png"))
        print("items:", cells)
        if len(cells) >= 3:
            break
    if len(cells) < 3:
        print("FAIL no board/items visible (not on gameplay?)")
        return 1
    for i in range(3):
        tap(cells[i][0], cells[i][1], wait=2)
    time.sleep(4)
    shot("proof_after")
    a = np.asarray(Image.open("export/proof_after.png").convert("L"), dtype=float)
    b = np.asarray(Image.open("export/proof_before.png").convert("L"), dtype=float)
    if a.shape != b.shape:
        h, w = min(a.shape[0], b.shape[0]), min(a.shape[1], b.shape[1])
        a, b = a[:h, :w], b[:h, :w]
    diff = float((abs(a - b) > 12).mean() * 100)
    print("changed: %.2f%%" % diff)
    print("PASS merge visibly changed the board" if diff > 1.0 else "FAIL no visible change")
    return 0 if diff > 1.0 else 1

if __name__ == "__main__":
    sys.exit(main())
