#!/usr/bin/env python3
"""Memotong aset game dari lembar konsep (assets/reference/lia_concept_sheet.png).

Lembar konsep berukuran 1672x941, jadi hasil potongan kecil (karakter ~95 px, ikon ~50 px) dan
di-upscale 2x. Ini sudah jauh lebih baik dari bentuk primitif, tapi untuk kualitas rilis ekspor
tiap elemen dari sumber aslinya dalam resolusi tinggi dengan nama file yang sama (docs/ASSET_GUIDE.md).

Pakai:  python3 tools/extract_art_from_sheet.py     (butuh pillow, numpy, scipy, opencv-python)
"""
import colorsys
import os
import sys

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SHEET = Image.open(os.path.join(ROOT, "assets", "reference", "lia_concept_sheet.png")).convert("RGB")
OUT = os.path.join(ROOT, "assets", "art")
UP = 2  # faktor upscale


def save(img, sub, name, up=UP):
    d = os.path.join(OUT, sub)
    os.makedirs(d, exist_ok=True)
    if up != 1:
        img = img.resize((img.width * up, img.height * up), Image.LANCZOS)
    img.save(os.path.join(d, name + ".png"))


def border_bg_mask(a, thr):
    border = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    bg = np.median(border, axis=0)
    d = np.sqrt(((a - bg) ** 2).sum(axis=2))
    lab, _ = ndi.label(d <= thr)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    return ~np.isin(lab, list(edge))


def split_region(box, thr=30, join=(7, 7), min_area=150, pad=2, soft=0.8):
    a = np.asarray(SHEET.crop(box)).astype(np.float32)
    h, w, _ = a.shape
    fg = ndi.binary_opening(border_bg_mask(a, thr), iterations=1)
    joined = cv2.dilate(fg.astype(np.uint8), np.ones((join[1], join[0]), np.uint8)) > 0
    lab, _ = ndi.label(joined)
    res = []
    for i, sl in enumerate(ndi.find_objects(lab)):
        if (fg[sl] & (lab[sl] == i + 1)).sum() < min_area:
            continue
        ys, xs = sl
        y0, y1, x0, x1 = max(ys.start - pad, 0), min(ys.stop + pad, h), max(xs.start - pad, 0), min(xs.stop + pad, w)
        part = fg[y0:y1, x0:x1] & (lab[y0:y1, x0:x1] == i + 1)
        alpha = cv2.GaussianBlur(part.astype(np.float32), (0, 0), soft)
        res.append(((x0 + box[0], y0 + box[1]), Image.fromarray(np.dstack([a[y0:y1, x0:x1], alpha * 255]).astype(np.uint8), "RGBA")))
    res.sort(key=lambda t: (t[0][1] // 40, t[0][0]))
    return [r for _, r in res]


def recolor(img, hue_shift=None, hue_to=None, sat_mul=1.0, only_light=False, tint=None):
    """Ubah warna ikon. only_light: hanya piksel putih/krem (kelopak bunga) yang diwarnai `tint`."""
    a = np.asarray(img).astype(np.float32) / 255.0
    rgb, al = a[..., :3], a[..., 3]
    out = rgb.copy()
    hsv = np.array([colorsys.rgb_to_hsv(*p) for p in rgb.reshape(-1, 3)]).reshape(rgb.shape)
    if only_light and tint is not None:
        m = (hsv[..., 1] < 0.22) & (hsv[..., 2] > 0.78)
        t = np.array(tint, np.float32) / 255.0
        out[m] = out[m] * 0.35 + t * 0.65
    elif hue_to is not None:
        m = hsv[..., 1] > 0.12
        h = hsv.copy()
        h[..., 0] = np.where(m, hue_to, h[..., 0])
        h[..., 1] = np.where(m, np.clip(h[..., 1] * sat_mul, 0, 1), h[..., 1])
        out = np.array([colorsys.hsv_to_rgb(*p) for p in h.reshape(-1, 3)]).reshape(rgb.shape)
    return Image.fromarray(np.dstack([out, al[..., None]]).__mul__(255).astype(np.uint8), "RGBA")


def align_frames(frames):
    """Samakan kanvas semua frame; kaki rata di tepi bawah, pusat horizontal."""
    w = max(f.width for f in frames)
    h = max(f.height for f in frames)
    out = []
    for f in frames:
        c = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        c.alpha_composite(f, ((w - f.width) // 2, h - f.height))
        out.append(c)
    return out


def main():
    # ----------------------------------------------------------- karakter: animasi jalan
    for name, box in {"lia": (56, 470, 840, 590), "you": (56, 583, 840, 698)}.items():
        frames = [f for f in split_region(box, thr=34, join=(9, 5), min_area=900) if f.width / f.height < 2]
        frames = align_frames(frames[:11])
        for i, f in enumerate(frames):
            save(f, "characters", "%s_walk_%02d" % (name, i))
        print(name, "frame:", len(frames), frames[0].size)
    # pose besar (menu, ending, dialog)
    lia_poses = split_region((990, 255, 1400, 445), thr=30, join=(5, 5), min_area=2500)
    you_poses = split_region((1405, 255, 1668, 445), thr=30, join=(5, 5), min_area=2500)
    for nm, lst in (("lia", lia_poses), ("you", you_poses)):
        for k, label in enumerate(("front", "side", "back")):
            if k < len(lst):
                save(lst[k], "characters", "%s_%s" % (nm, label))
    # ----------------------------------------------------------- NPC / hewan
    npc = split_region((1138, 480, 1348, 692), thr=34)
    names = ["mochi", "miu", "chick", "bubu", "fox", "blackcat", "mushroom", "ghost", "fairy"]
    for n, im in zip(names, npc):
        save(im, "characters", n)
    # ----------------------------------------------------------- objek
    obj = split_region((858, 480, 1118, 692), thr=34)
    onames = ["heart", "heart2", "star", "daisy", "key", "coin", "potion", "gem", "gift", "letter", "camera", "book", "lollipop", "strawberry", "bow", "crown"]
    items = dict(zip(onames, obj))
    for n, im in items.items():
        save(im, "objects", n)
    save(recolor(items["daisy"], only_light=True, tint=(255, 170, 205)), "objects", "flower")
    save(recolor(items["heart2"], hue_to=0.12, sat_mul=1.1), "objects", "golden_heart")
    save(items["gem"], "objects", "memory")
    for cname, tint in {"pink": (255, 170, 205), "lavender": (200, 175, 245), "yellow": (255, 226, 130), "mint": (170, 226, 190), "sky": (160, 210, 245)}.items():
        save(recolor(items["daisy"], only_light=True, tint=tint), "objects", "switch_" + cname)
    # ----------------------------------------------------------- tileset
    tiles = split_region((10, 730, 882, 930), thr=34, min_area=60)
    tnames = {0: "ground", 1: "float_big", 2: "stone_wall", 3: "grass_a", 4: "grass_b", 5: "bush_small", 6: "scene_tree", 7: "bush_big",
              8: "float_s1", 9: "float", 11: "float_s3", 12: "sign", 13: "moving", 14: "fence", 15: "flowers_row", 16: "rock", 17: "flowers_bush", 18: "stump", 19: "tulip"}
    for i, n in tnames.items():
        if i < len(tiles):
            save(tiles[i], "tiles", n)
    scene = tiles[6]
    w, h = scene.size
    save(scene.crop((0, int(h * 0.32), int(w * 0.14), h)), "tiles", "lamp")
    # ----------------------------------------------------------- efek
    fx = split_region((1350, 745, 1668, 928), thr=22, min_area=40)
    fnames = {0: "heart_a", 1: "hearts", 2: "sparkle_a", 5: "petal_a", 6: "sparkle_b", 7: "sparkle_c", 9: "exclaim", 10: "sparkle_d", 11: "sparkle_e", 12: "heart_glow", 13: "portal", 14: "butterfly_lilac", 16: "butterfly_cream"}
    for i, n in fnames.items():
        if i < len(fx):
            save(fx[i], "fx", n)
    # ----------------------------------------------------------- latar dunia (panel referensi)
    panels = {"meadow": (299, 12, 565, 230), "sakura": (570, 12, 817, 230), "town": (820, 12, 1057, 230),
              "cloud": (14, 236, 293, 441), "magic": (299, 236, 565, 441), "night": (570, 236, 984, 441)}
    for n, (x0, y0, x1, y1) in panels.items():
        p = SHEET.crop((x0 + 3, y0 + 54, x1 - 3, y1 - 3))  # buang pita judul di atas
        save(p.convert("RGBA"), "backgrounds", n, up=3)
    print("selesai ->", os.path.normpath(OUT))


if __name__ == "__main__":
    sys.exit(main())
