"""Drain energy via garden-pot generator taps across charge refills.
Usage: ANDROID_SERIAL=emulator-5584 python tools/drain.py
Garden Pot: 12 charges, 45s full refill, 1 energy each.
"""
import sys
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap


def main():
    print("play:", tap(450, 991, wait=8), flush=True)
    print("tclose:", tap(350, 975, wait=4), flush=True)
    for cycle in range(3):
        for _ in range(12):
            tap(450, 2310, wait=1.0)
        print("cycle", cycle, "done", flush=True)
        if cycle < 2:
            time.sleep(50)
    print("drain done", flush=True)


if __name__ == "__main__":
    main()
