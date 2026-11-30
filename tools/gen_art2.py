"""Second art pass: backgrounds, generators, restoration stages, currency icons."""
import json, os

os.makedirs("assets/backgrounds", exist_ok=True)
os.makedirs("assets/generators", exist_ok=True)
os.makedirs("assets/ui", exist_ok=True)

def sky(id_, c1, c2, stars=40, moon=True, hills=(" #2c1b4d", "#3d2663")):
    import random
    random.seed(hash(id_) & 0xffff)
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="720" height="1280" viewBox="0 0 720 1280" preserveAspectRatio="xMidYMid slice">']
    s.append(f'<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c1}"/><stop offset="1" stop-color="{c2}"/></linearGradient></defs>')
    s.append('<rect width="720" height="1280" fill="url(#g)"/>')
    for _ in range(stars):
        x, y = random.randint(0, 720), random.randint(0, 700)
        r = random.uniform(1, 3)
        s.append(f'<circle cx="{x}" cy="{y}" r="{r:.1f}" fill="white" opacity="{random.uniform(0.3, 0.9):.2f}"/>')
    if moon:
        s.append('<circle cx="600" cy="180" r="70" fill="#fff3c4" opacity="0.9"/><circle cx="575" cy="165" r="60" fill="' + c1 + '" opacity="0.35"/>')
    s.append(f'<ellipse cx="180" cy="1250" rx="420" ry="260" fill="{hills[0]}"/><ellipse cx="620" cy="1280" rx="420" ry="300" fill="{hills[1]}"/>')
    s.append('</svg>')
    open(f"assets/backgrounds/{id_}.svg", "w").write("".join(s))

sky("menu", "#2a1a4e", "#4b2a7a", stars=60)
sky("gameplay", "#241543", "#5a2f7e", stars=36)

GEN = {
 "garden_pot": ("#3fae6a", "🪴", "pot"),
 "kitchen_table": ("#e09a4c", "🍰", "table"),
 "workshop_bench": ("#b07a45", "🪚", "bench"),
 "crystal_shrine": ("#6aa8ff", "🔮", "shrine"),
 "fairy_tree": ("#c07bff", "🌳", "tree"),
}
for gid, (col, _e, _k) in GEN.items():
    open(f"assets/generators/{gid}.svg", "w").write(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">'
        f'<rect width="128" height="128" rx="26" fill="{col}" opacity="0.28"/>'
        f'<rect x="14" y="14" width="100" height="100" rx="22" fill="{col}" opacity="0.85" stroke="white" stroke-width="5"/>'
        f'<circle cx="64" cy="58" r="24" fill="white" opacity="0.9"/>'
        f'<rect x="34" y="88" width="60" height="12" rx="6" fill="white" opacity="0.7"/></svg>')

# restoration: per area-stage, gloom lifts and magic rises with stage
AREAS = json.load(open("data/restoration/restoration.json"))["areas"]
PAL = {"garden": "#3fae6a", "kitchen": "#e09a4c", "workshop": "#b07a45", "crystal": "#6aa8ff", "sanctuary": "#c07bff"}
for a in AREAS:
    aid = a["id"]
    maxs = max(s["stage"] for s in a["stages"])
    for s in range(0, maxs + 1):
        gloom = max(0.0, 0.75 - 0.22 * s)
        blooms = 4 + 8 * s
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="720" height="480" viewBox="0 0 720 480">'
               f'<rect width="720" height="480" fill="#241543"/>'
               f'<ellipse cx="360" cy="470" rx="420" ry="180" fill="{PAL[aid]}" opacity="{0.25 + 0.15 * s:.2f}"/>')
        import random
        random.seed(hash(aid + str(s)) & 0xffff)
        for _ in range(blooms):
            svg += (f'<circle cx="{random.randint(40, 680)}" cy="{random.randint(220, 440)}" r="{random.randint(6, 14)}" '
                    f'fill="{PAL[aid]}" opacity="{0.35 + 0.15 * s:.2f}"/>')
        svg += f'<rect width="720" height="480" fill="#101020" opacity="{gloom:.2f}"/></svg>'
        open(f"assets/backgrounds/restoration_{aid}_s{s}.svg", "w").write(svg)

CUR = {"coin": ("#ffd34d", "circle"), "gem": ("#6ad7ff", "gem"), "energy": ("#ff9a5c", "bolt"), "chest": ("#b07a45", "chest")}
for cid, (col, kind) in CUR.items():
    if kind == "circle":
        inner = f'<circle cx="64" cy="64" r="34" fill="{col}" stroke="white" stroke-width="6"/>'
    elif kind == "gem":
        inner = f'<polygon cx="0" points="64,20 100,52 82,106 46,106 28,52" fill="{col}" stroke="white" stroke-width="5"/>'
    elif kind == "bolt":
        inner = f'<polygon points="70,14 40,72 60,72 54,114 88,54 66,54" fill="{col}" stroke="white" stroke-width="4"/>'
    else:
        inner = (f'<rect x="28" y="52" width="72" height="48" rx="8" fill="{col}" stroke="white" stroke-width="5"/>'
                 f'<rect x="28" y="52" width="72" height="18" rx="8" fill="#ffd34d" opacity="0.85"/>')
    open(f"assets/ui/{cid}.svg", "w").write(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">{inner}</svg>')
print("art2 ok")
