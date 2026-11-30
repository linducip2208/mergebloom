"""Check ELF LOAD-segment alignment of libgodot_android.so inside template APKs."""
import struct, sys, zipfile

def max_load_align(apk_path, member_suffix="libgodot_android.so"):
    z = zipfile.ZipFile(apk_path)
    names = [n for n in z.namelist() if n.endswith(member_suffix)]
    if not names:
        return None
    data = z.read(names[0])
    # ELF64: e_phoff at 0x20 (8B), e_phentsize 0x36 (2B), e_phnum 0x38 (2B)
    e_phoff = struct.unpack_from("<Q", data, 0x20)[0]
    e_phentsize = struct.unpack_from("<H", data, 0x36)[0]
    e_phnum = struct.unpack_from("<H", data, 0x38)[0]
    mx = 0
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        p_type, p_flags, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_align = struct.unpack_from("<IIQQQQQQ", data, off)
        if p_type == 1:  # PT_LOAD
            mx = max(mx, p_align)
    return mx

for label, tpz, inner in [
    ("4.4", r"C:\Users\lindu cipta\AppData\Roaming\Godot\export_templates\4.4.stable\android_release.apk", None),
    ("4.7.2", r"C:\Users\lindu cipta\AppData\Local\Temp\godot472_templates.zip", "templates/android_release.apk"),
]:
    try:
        if tpz.endswith(".zip"):
            z = zipfile.ZipFile(tpz)
            raw = z.read(inner)
            open(r"C:\Users\lindu cipta\AppData\Local\Temp\_rel.apk", "wb").write(raw)
            path = r"C:\Users\lindu cipta\AppData\Local\Temp\_rel.apk"
        else:
            path = tpz
        print(label, "max PT_LOAD align =", max_load_align(path))
    except Exception as e:
        print(label, "ERROR", e)
