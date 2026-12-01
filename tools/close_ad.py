"""Close the ad (top-right X) and report state. Assumes end card visible.
Usage: ANDROID_SERIAL=emulator-5584 python tools/close_ad.py
"""
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from adbtap import tap


def main():
    print("close:", tap(985, 50, wait=8), flush=True)
    print("close done", flush=True)


if __name__ == "__main__":
    main()
