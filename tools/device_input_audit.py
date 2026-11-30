"""On-device input audit: verified tap delivery on every gameplay control,
plus timestamped screenshots for visual review.
Usage: ANDROID_SERIAL=emulator-5558 ANDROID_HOME=<sdk> python tools/device_input_audit.py
Assumes: app installed, on gameplay screen L1."""
import subprocess, time, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap, P, run

OUT = os.path.join("export", "audit")
os.makedirs(OUT, exist_ok=True)
fails = []
def check(name, ok):
    print(("PASS " if ok else "FAIL ") + name)
    if not ok:
        fails.append(name)

def shot(name):
    run(*(P + ["shell", "screencap", "-p", "/sdcard/%s.png" % name]))
    run(P + ["pull", "/sdcard/%s.png" % name, os.path.join(OUT, name + ".png")])

steps = [
    ("cell0", 977, 247), ("cell1", 1051, 247), ("cell2", 1126, 247),
    ("hint", 1000, 985), ("generate", 1200, 1030),
    ("pause", 225, 20), ("pauseclose", 200, 495),
]
ok_all = True
for name, x, y in steps:
    ok = tap(x, y, wait=2)
    ok_all = ok_all and ok
    shot("audit_" + name)
check("all taps delivered", ok_all)
shot("audit_final")
print("shots in export/audit/ — review merge result + panels visually")
print("FAILURES:", fails if fails else "none")
sys.exit(1 if fails else 0)
