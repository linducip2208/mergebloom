"""Verified install: retries until adb reports Success."""
import subprocess, time, sys, os
SDK = os.environ.get("ANDROID_HOME", "")
ADB = os.path.join(SDK, "platform-tools", "adb.exe" if os.name == "nt" else "adb")
SERIAL = os.environ.get("ANDROID_SERIAL", "")
P = [ADB] + (["-s", SERIAL] if SERIAL else [])
APK = sys.argv[1] if len(sys.argv) > 1 else "export/merge_bloom.apk"
for i in range(12):
    r = subprocess.run(P + ["install", "-r", APK], capture_output=True, text=True, timeout=180)
    out = (r.stdout + r.stderr)
    print("attempt", i, "rc=", r.returncode, out.strip().splitlines()[-1] if out.strip() else "")
    if r.returncode == 0 and "Success" in out:
        print("INSTALLED OK")
        sys.exit(0)
    time.sleep(10)
print("INSTALL FAILED")
sys.exit(1)
