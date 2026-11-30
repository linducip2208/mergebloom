import re, sys
s = open(r"C:\Users\lindu cipta\AppData\Local\Temp\ui.xml", encoding="utf-8").read()
want = sys.argv[1:] or ["Close"]
for m in re.finditer(r'text="([^"]+)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', s):
    if any(w.lower() in m.group(1).lower() for w in want):
        print(m.group(1), (int(m.group(2)) + int(m.group(4))) // 2, (int(m.group(3)) + int(m.group(5))) // 2)
