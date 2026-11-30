"""Adaptive merge test: find green items in a live screenshot, tap them, verify merge."""
import subprocess, time, sys, os
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap, P, run

def shot(name):
    run(*(P + ["shell", "screencap", "-p", "/sdcard/%s.png" % name]))
    run(*(P + ["pull", "/sdcard/%s.png" % name, os.path.join("export", name + ".png")]))

def green_centroids(path, min_size=200):
    im = np.asarray(Image.open(path).convert("RGB")).astype(int)
    mask = (im[:, :, 1] > 150) & (im[:, :, 0] < 170) & (im[:, :, 1] - im[:, :, 0] > 40)
    h, w = mask.shape
    seen = np.zeros_like(mask, bool)
    out = []
    for y in range(0, h, 4):
        for x in range(0, w, 4):
            if mask[y, x] and not seen[y, x]:
                # flood fill (coarse)
                stack, pts = [(x, y)], []
                seen[y, x] = True
                while stack and len(pts) < 20000:
                    cx, cy = stack.pop()
                    pts.append((cx, cy))
                    for nx in (cx - 4, cx + 4):
                        for ny in (cy - 4, cy + 4):
                            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not seen[ny, nx]:
                                seen[ny, nx] = True
                                stack.append((nx, ny))
                if len(pts) >= min_size:
                    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
                    out.append((sum(xs) // len(xs), sum(ys) // len(ys), len(pts)))
    out.sort()
    return out

shot("calib")
cells = green_centroids("export/calib.png")
print("found blobs:", [(c[0], c[1]) for c in cells])
if len(cells) < 3:
    print("FAIL not enough items visible");
    sys.exit(1)
for i in range(3):
    tap(cells[i][0], cells[i][1], wait=2)
time.sleep(4)
shot("calib_after")
a = np.asarray(Image.open("export/calib.png").convert("L"), dtype=float)
b = np.asarray(Image.open("export/calib_after.png").convert("L"), dtype=float)
diff = float((abs(a - b) > 12).mean() * 100)
print("changed: %.2f%%" % diff)
print("PASS merge changed the board" if diff > 1.0 else "FAIL no visible change")
sys.exit(0 if diff > 1.0 else 1)
