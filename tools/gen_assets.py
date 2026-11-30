"""Generate procedural WAV audio (no copyrighted material) + SVG item icons."""
import math, os, struct, wave

os.makedirs("assets/audio", exist_ok=True)
os.makedirs("assets/items", exist_ok=True)
SR = 22050

def tone(path, freqs, dur=0.35, vol=0.5, slide=0.0):
    n = int(SR * dur)
    frames = bytearray()
    for i in range(n):
        t = i / SR
        f = freqs if isinstance(freqs, (int, float)) else freqs[min(i * len(freqs) // n, len(freqs) - 1)]
        if slide:
            f = f * (1.0 + slide * t / dur)
        v = math.sin(2 * math.pi * f * t) * math.exp(-3.0 * t / dur)
        # add soft harmonic
        v += 0.3 * math.sin(2 * math.pi * f * 2 * t) * math.exp(-4.0 * t / dur)
        s = int(max(-1.0, min(1.0, v * vol)) * 32767)
        frames += struct.pack("<h", s)
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(bytes(frames))

tone("assets/audio/merge.wav", [523, 659, 784], 0.4)
tone("assets/audio/generate.wav", [392, 523], 0.25)
tone("assets/audio/reward.wav", [523, 659, 784, 1047], 0.6)
tone("assets/audio/button.wav", [660], 0.12, 0.35)
tone("assets/audio/select.wav", [880], 0.1, 0.3)
tone("assets/audio/move.wav", [440], 0.12, 0.3)
tone("assets/audio/error.wav", [220], 0.2, 0.4)
tone("assets/audio/complete.wav", [523, 659, 784, 1047, 1319], 0.9)
# gentle looping music: 8s pad arpeggio
dur = 8.0
n = int(SR * dur)
chords = [261.6, 329.6, 392.0, 523.3, 392.0, 329.6]
frames = bytearray()
for i in range(n):
    t = i / SR
    f = chords[int(t / dur * len(chords)) % len(chords)]
    v = (math.sin(2*math.pi*f*t) + 0.4*math.sin(2*math.pi*f*1.5*t) + 0.25*math.sin(2*math.pi*f*2*t)) / 1.65
    v *= 0.35 * (0.7 + 0.3*math.sin(2*math.pi*0.25*t))
    frames += struct.pack("<h", int(v * 32767))
with wave.open("assets/audio/music_theme.wav", "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes(bytes(frames))

# 40 SVG item icons: distinct hue per chain, complexity grows with tier
hues = {"garden": 140, "kitchen": 35, "workshop": 20, "crystal": 210, "sanctuary": 285}
shapes = ["circle", "circle", "rect", "rect", "star", "star", "gem", "gem"]
import json
items = json.load(open("data/items/items.json"))["items"]
for it in items:
    cid = it["chain_id"]; t = it["tier"]
    h = hues[cid]
    sat = 55 + t * 4
    light = 72 - t * 3
    shape = shapes[t - 1]
    extra = ""
    if shape in ("star", "gem"):
        extra = '<circle cx="64" cy="52" r="10" fill="white" opacity="0.85"/>'
    svg = (
        '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">'
        '<rect width="128" height="128" rx="26" fill="hsl(%d,%d%%,%d%%)"/>' % (h, sat, light + 12)
    )
    if shape == "circle":
        svg += '<circle cx="64" cy="64" r="%d" fill="hsl(%d,80%%,60%%)" stroke="white" stroke-width="5"/>' % (26 + t * 2, h)
    elif shape == "rect":
        s = 40 + t * 3
        svg += '<rect x="%d" y="%d" width="%d" height="%d" rx="12" fill="hsl(%d,80%%,60%%)" stroke="white" stroke-width="5"/>' % (64 - s/2, 64 - s/2, s, s, h)
    elif shape == "star":
        svg += '<polygon points="64,18 76,50 110,50 82,70 92,104 64,84 36,104 46,70 18,50 52,50" fill="hsl(%d,85%%,62%%)" stroke="white" stroke-width="4"/>' % h
    else:
        svg += '<polygon points="64,14 104,48 84,112 44,112 24,48" fill="hsl(%d,85%%,65%%)" stroke="white" stroke-width="5"/>' % h
    svg += extra + '<text x="64" y="122" font-size="16" text-anchor="middle" fill="white" font-family="sans-serif">T%d</text></svg>' % t
    open("assets/items/%s.svg" % it["item_id"], "w").write(svg)
print("audio+icons ok")
