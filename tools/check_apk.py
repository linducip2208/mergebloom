"""Inspect the exported APK: size, arch libs, assets, signature, manifest bits."""
import os, sys, zipfile

APK = "export/merge_bloom.apk"
fails = []
def ok(name, cond, detail=""):
    print(("PASS " if cond else "FAIL ") + name + ("" if cond else " — " + str(detail)))
    if not cond:
        fails.append(name)

if not os.path.exists(APK):
    print("FAIL apk exists — file missing")
    sys.exit(1)
size = os.path.getsize(APK)
ok("apk exists", True)
print("INFO size = %.1f MB" % (size / 1048576))
names = zipfile.ZipFile(APK).namelist()
ok("arm64 lib present", any("lib/arm64-v8a/libgodot_android.so" in n for n in names))
ok("assets packed", any(n.startswith("assets/") and "levels.json" in n for n in names), [n for n in names if "levels" in n][:2])
# v2+ signatures live in the APK Signing Block (invisible to zipfile): verify with apksigner when available.
import shutil, subprocess
sdk = os.environ.get("ANDROID_HOME", "") or os.environ.get("ANDROID_SDK_ROOT", "")
apksigner = os.path.join(sdk, "build-tools", "34.0.0", "apksigner.bat") if sdk else ""
signed = any(n.startswith("META-INF/") and n.rsplit(".", 1)[-1] in ("RSA", "DSA", "EC", "SF") for n in names)
if not signed and apksigner and os.path.exists(apksigner):
    r = subprocess.run([apksigner, "verify", "--print-certs", APK], capture_output=True, text=True)
    signed = r.returncode == 0 and "Signer #1" in (r.stdout + r.stderr)
ok("signed", signed)
ok("manifest present", "AndroidManifest.xml" in names)
ok("adaptive icons", any("mipmap" in n and "icon" in n for n in names), [n for n in names if "mipmap" in n and "icon" in n][:3])
ok("no build template leaked", not any(n.startswith("assets/android/build/") for n in names))
ok("no dev files packed", not any("/tools/" in n or "/tests/" in n or n.endswith(".py") for n in names))
ok("size sane (<150MB)", size < 150 * 1048576, size)
print("files:", len(names))
sys.exit(1 if fails else 0)
