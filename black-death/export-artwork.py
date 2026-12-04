"""Extract Black Death artwork and icons for Wiki."""
from pathlib import Path
import json
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "wiki"), str(ROOT / "work/test-python")]
from PIL import Image
from klei_texture import decode

SRC = ROOT / "server_mods/black_death_continued"
OUT = ROOT / "wiki/assets/black-death"
OUT.mkdir(parents=True, exist_ok=True)

artwork = {}


def save_img(img, key, source, size=128):
    if img.width > size or img.height > size:
        img = img.copy()
        img.thumbnail((size, size), Image.LANCZOS)
    target = OUT / f"{key}.png"
    img.save(target, format="PNG", optimize=True)
    artwork[key] = {
        "path": f"assets/black-death/{key}.png",
        "width": img.width,
        "height": img.height,
        "source": source,
    }


# 1. Cover from workshop preview.jpg or modicon.tex
cover_src = ROOT / "workshop/black_death_continued/preview.jpg"
if cover_src.is_file():
    im = Image.open(cover_src).convert("RGBA")
    im.thumbnail((256, 256), Image.LANCZOS)
    target = OUT / "cover.png"
    im.save(target, format="PNG", optimize=True)
    artwork["cover"] = {
        "path": "assets/black-death/cover.png",
        "width": im.width,
        "height": im.height,
        "source": "workshop/black_death_continued/preview.jpg",
    }

save_img(decode((SRC / "modicon.tex").read_bytes()), "cover-icon", "server_mods/black_death_continued/modicon.tex", 96)
save_img(decode((SRC / "images/avatars/avatar_tiddlewade.tex").read_bytes()), "tiddlewade", "server_mods/black_death_continued/images/avatars/avatar_tiddlewade.tex", 128)
save_img(decode((SRC / "images/crafting_menu_avatars/tiddlevirus.tex").read_bytes()), "tiddlevirus", "server_mods/black_death_continued/images/crafting_menu_avatars/tiddlevirus.tex", 96)
save_img(decode((SRC / "images/inventoryimages/tiddle_medicine.tex").read_bytes()), "tiddle_medicine", "server_mods/black_death_continued/images/inventoryimages/tiddle_medicine.tex", 96)

# 2. Extract all sprites from tiddlevirus_inventoryimages.xml/tex
xml_path = SRC / "images/inventoryimages/tiddlevirus_inventoryimages.xml"
tex_path = SRC / "images/inventoryimages/tiddlevirus_inventoryimages.tex"
atlas = decode(tex_path.read_bytes())
w, h = atlas.size
tree = ET.fromstring(xml_path.read_text(encoding="utf-8-sig"))
for elem in tree.findall("./Elements/Element"):
    name = elem.get("name").removesuffix(".tex")
    u1, u2, v1, v2 = (float(elem.get(k)) for k in ("u1", "u2", "v1", "v2"))
    crop = atlas.crop((round(u1 * w), round((1 - v2) * h), round(u2 * w), round((1 - v1) * h)))
    save_img(crop, name, "server_mods/black_death_continued/images/inventoryimages/tiddlevirus_inventoryimages.tex", 96)

# 3. Map icons
for name in ["tiddlepighouse", "tiddletree", "tiddleward"]:
    f = SRC / f"images/map_icons/{name}.tex"
    if f.is_file() and name not in artwork:
        save_img(decode(f.read_bytes()), name, f"server_mods/black_death_continued/images/map_icons/{name}.tex", 96)

(ROOT / "wiki/black-death/artwork.json").write_text(
    json.dumps(artwork, ensure_ascii=False, indent=2) + "\n",
    encoding="utf-8",
)
print(f"Exported {len(artwork)} Black Death icons:", sorted(artwork.keys()))
