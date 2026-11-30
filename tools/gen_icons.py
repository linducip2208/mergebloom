"""Render launcher icons with PIL (plum + bloom motif)."""
from PIL import Image, ImageDraw
import os

os.makedirs("assets/ui", exist_ok=True)

def bloom(draw, cx, cy, r):
    for i in range(8):
        import math
        a = math.pi * 2 * i / 8
        x, y = cx + math.cos(a) * r * 0.62, cy + math.sin(a) * r * 0.62
        draw.ellipse([x - r * 0.42, y - r * 0.42, x + r * 0.42, y + r * 0.42],
                     fill=(255, 158, 210))
    draw.ellipse([cx - r * 0.42, cy - r * 0.42, cx + r * 0.42, cy + r * 0.42],
                 fill=(255, 247, 201))
    draw.ellipse([cx - r * 0.2, cy - r * 0.2, cx + r * 0.2, cy + r * 0.2],
                 fill=(255, 184, 77))

def bg(size):
    top = (107, 79, 216)
    bot = (33, 22, 64)
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        t = y / size
        c = tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3))
        for x in range(size):
            px[x, y] = c
    return img

icon = bg(192)
d = ImageDraw.Draw(icon)
bloom(d, 96, 92, 52)
d.ellipse([36, 128, 84, 148], fill=(124, 245, 200))
d.ellipse([108, 128, 156, 148], fill=(124, 245, 200))
icon.save("assets/ui/icon_192.png")

fg = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
d = ImageDraw.Draw(fg)
bloom(d, 216, 216, 130)
fg.save("assets/ui/icon_fg_432.png")

icon_bg = bg(432)
icon_bg.save("assets/ui/icon_bg_432.png")
print("icons ok")
