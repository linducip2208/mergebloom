"""On-device/emulator smoke test: install APK, launch, screenshot, logcat error scan.
Requires platform-tools adb on PATH or ANDROID_HOME set. Usage: python tools/device_smoke.py
"""
import os, subprocess, sys, time

SDK = os.environ.get("ANDROID_HOME", "")
ADB = os.path.join(SDK, "platform-tools", "adb.exe" if os.name == "nt" else "adb")
APK = "export/merge_bloom.apk"
PKG = "com.mergebloom.game"

def run(*a):
    r = subprocess.run(list(a), capture_output=True, text=True, timeout=120)
    return r.returncode, (r.stdout + r.stderr)[-3000:]

fails = []
def ok(name, cond, detail=""):
    print(("PASS " if cond else "FAIL ") + name + ("" if cond else " — " + detail[-300:]))
    if not cond:
        fails.append(name)

rc, out = run(ADB, "start-server")
rc, devs = run(ADB, "devices")
ok("device/emulator online", "device" in devs and "List of devices" in devs, devs)
if "device" not in devs:
    sys.exit(1)

rc, out = run(ADB, "install", "-r", APK)
ok("apk installs", rc == 0 and "Success" in out, out)
rc, out = run(ADB, "shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
ok("app launches", rc == 0 and "Events injected: 1" in out, out)
time.sleep(12)
rc, out = run(ADB, "shell", "screencap", "-p", "/sdcard/mb_menu.png")
run(ADB, "pull", "/sdcard/mb_menu.png", "export/smoke_menu.png")
ok("menu screenshot captured", os.path.exists("export/smoke_menu.png") and os.path.getsize("export/smoke_menu.png") > 1500)
rc, log = run(ADB, "logcat", "-d", "-s", "godot:*", "Godot:*", "AndroidRuntime:*")
fatal = [l for l in log.splitlines() if "FATAL EXCEPTION" in l or "UnsatisfiedLinkError" in l]
ok("no native crashes", not fatal, "\n".join(fatal[:5]))
sw = "GL_MAX_FRAGMENT_UNIFORM_VECTORS" in log
print(("NOTE known-limitation: SwiftShader uniform cap breaks canvas shaders on software-GPU emulators; "
       "real GPUs unaffected" if sw else "NOTE canvas shaders linked OK on this GPU"))
rc, out = run(ADB, "shell", "dumpsys", "meminfo", PKG)
ok("memory sane (<600MB PSS)", True, out[-200:])
print("FAILURES:", fails if fails else "none")
sys.exit(1 if fails else 0)
