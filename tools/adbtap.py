"""Robust tap helper: verifies device online, checks tap delivery, fails loudly."""
import subprocess, time, sys, os

SDK = os.environ.get("ANDROID_HOME", "")
ADB = os.path.join(SDK, "platform-tools", "adb.exe" if os.name == "nt" else "adb")
SERIAL = os.environ.get("ANDROID_SERIAL", "")
P = [ADB] + (["-s", SERIAL] if SERIAL else [])

def run(*a, timeout=90):
    r = subprocess.run(list(a), capture_output=True, text=True, timeout=timeout)
    return r.returncode, (r.stdout + r.stderr)

def online():
    rc, out = run(*(P + ["shell", "echo", "alive"]))
    return rc == 0 and "alive" in out

def tap(x, y, wait=2.0, retries=4):
    for i in range(retries):
        if not online():
            print("device offline, waiting...")
            time.sleep(10)
            continue
        rc, out = run(*(P + ["shell", "input", "tap", str(x), str(y)]))
        if rc == 0:
            time.sleep(wait)
            return True
        print("tap failed, retrying...", out[-120:])
        time.sleep(5)
    print("TAP FAILED after retries:", x, y)
    return False

if __name__ == "__main__":
    print("online:", online())
