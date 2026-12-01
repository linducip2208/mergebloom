"""Full watch-ad flow with measured coordinates (1080x2400 space).
Menu -> Settings -> Watch ad for +30. Leaves the end card on screen.
Usage: ANDROID_SERIAL=emulator-5584 python tools/watch_flow.py
"""
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap


def main():
    print("menu:", tap(625, 2200, wait=5), flush=True)
    print("settings:", tap(450, 1607, wait=5), flush=True)
    print("watch:", tap(375, 315, wait=30), flush=True)
    print("watch flow taps done", flush=True)


if __name__ == "__main__":
    main()
