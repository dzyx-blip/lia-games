#!/usr/bin/env python3
"""Validasi data level tanpa membuka Godot.

Memeriksa: kunci wajib, ID unik, dialog/misi ada, dan keterjangkauan (spawn -> semua koleksi
-> pintu keluar) memakai angka fisika dari scripts/player/player.gd dengan margin aman.
Jalankan:  python3 tools/check_levels.py     (exit code 1 jika ada masalah)
"""
import glob
import json
import math
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def read_consts():
    src = open(os.path.join(ROOT, "scripts", "player", "player.gd"), encoding="utf-8").read()
    c = {}
    for name in ("SPEED", "GRAVITY", "JUMP_VELOCITY"):
        c[name] = float(re.search(r"const %s := (-?[\d.]+)" % name, src).group(1))
    return c


C = read_consts()
V = -C["JUMP_VELOCITY"]
G = C["GRAVITY"]
JUMP_H = V * V / (2 * G)
SAFE_RISE = JUMP_H - 20      # margin lompat naik
SAFE_X = 0.8                 # faktor margin jarak horizontal


def reach(dy):
    """Jarak horizontal aman untuk mendarat di permukaan dy piksel lebih tinggi (negatif = lebih rendah)."""
    t_up = V / G
    drop = JUMP_H - dy
    if drop < 0:
        return 0.0
    return C["SPEED"] * (t_up + math.sqrt(2 * drop / G)) * SAFE_X


def load_all():
    levels = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "data", "levels", "*.json"))):
        if f.endswith("catalog.json"):
            continue
        d = json.load(open(f, encoding="utf-8"))
        levels[d["id"]] = d
    return levels


def surfaces(level):
    out = []
    for p in level["platforms"]:
        x0, x1 = p["x"], p["x"] + p["w"]
        if p.get("kind") == "moving":
            x1 += p.get("dx", 0)
        out.append({"x0": x0, "x1": x1, "y": p["y"], "kind": p.get("kind", "ground")})
    return out


def can_go(a, b):
    hg = max(0, b["x0"] - a["x1"], a["x0"] - b["x1"])
    dy = a["y"] - b["y"]  # positif = b lebih tinggi
    if dy > SAFE_RISE:
        return False
    return hg <= reach(dy)


def standing_on(surfs, x, y_feet, tol=6):
    for i, s in enumerate(surfs):
        if s["x0"] - 4 <= x <= s["x1"] + 4 and abs(s["y"] - y_feet) <= tol:
            return i
    return -1


def supported(surfs, x, y_center, reachable):
    """Koleksi terjangkau jika ada permukaan terjangkau tepat di bawahnya (30..100 px), atau
    koleksi melayang di atas jurang dekat tepi permukaan (diambil saat lompat, maks tinggi lompat)."""
    for i in reachable:
        s = surfs[i]
        dy = s["y"] - y_center
        if s["x0"] - 20 <= x <= s["x1"] + 20 and 20 <= dy <= 140:
            return True
        if s["x0"] - 110 <= x <= s["x1"] + 110 and 20 <= dy <= JUMP_H + 20:
            return True
    return False


def main():
    levels = load_all()
    catalog = json.load(open(os.path.join(ROOT, "data", "levels", "catalog.json"), encoding="utf-8"))
    quests = json.load(open(os.path.join(ROOT, "data", "quests.json"), encoding="utf-8"))
    dialogue = {}
    for f in glob.glob(os.path.join(ROOT, "data", "dialogue", "*.json")):
        dialogue.update(json.load(open(f, encoding="utf-8")))
    items = json.load(open(os.path.join(ROOT, "data", "items.json"), encoding="utf-8"))
    problems = []
    uids = {}
    expected = [lid for w in catalog["worlds"] for lid in w["levels"]]
    for lid in expected:
        if lid not in levels:
            problems.append("%s: file level tidak ada" % lid)
    for lid, lv in levels.items():
        def bad(msg):
            problems.append("%s: %s" % (lid, msg))

        for key in ("id", "name", "bounds", "spawn", "platforms", "exit"):
            if key not in lv:
                bad("kunci '%s' hilang" % key)
        if "platforms" not in lv or "spawn" not in lv:
            continue
        if lv.get("intro_dialogue") and lv["intro_dialogue"] not in dialogue:
            bad("dialog intro '%s' tidak ada" % lv["intro_dialogue"])
        for q in lv.get("quests", []):
            if q not in quests:
                bad("misi '%s' tidak ada" % q)
        for n in lv.get("npcs", []):
            for r in n.get("rules", []):
                if r["dialogue"] not in dialogue:
                    bad("dialog NPC '%s' tidak ada" % r["dialogue"])
        for c in lv.get("collectibles", []):
            if c["item"] not in items:
                bad("item '%s' tidak dikenal" % c["item"])
            if c["uid"] in uids:
                bad("uid '%s' duplikat dengan %s" % (c["uid"], uids[c["uid"]]))
            uids[c["uid"]] = lid
            od = c.get("on_collect", {}).get("dialogue")
            if od and od not in dialogue:
                bad("dialog koleksi '%s' tidak ada" % od)
        ex = lv["exit"]
        if ex["next"] != "ending" and ex["next"] not in expected:
            bad("next '%s' tidak ada di katalog" % ex["next"])
        if ex.get("locked_dialogue") and ex["locked_dialogue"] not in dialogue:
            bad("locked_dialogue '%s' tidak ada" % ex["locked_dialogue"])
        pz = lv.get("puzzle")
        if pz:
            if pz.get("hint_dialogue") and pz["hint_dialogue"] not in dialogue:
                bad("hint puzzle tidak ada")
            if sorted(s["color"] for s in pz["switches"]) != sorted(pz["order"]):
                bad("warna switch tidak cocok dengan urutan puzzle")
            for g in lv.get("gates", []):
                if g["x"] > ex["x"]:
                    bad("gerbang berada setelah pintu keluar")

        surfs = surfaces(lv)
        start = standing_on(surfs, lv["spawn"][0], lv["spawn"][1])
        if start < 0:
            bad("spawn tidak berdiri di atas platform")
            continue
        reachable = {start}
        frontier = [start]
        while frontier:
            a = frontier.pop()
            for j, b in enumerate(surfs):
                if j not in reachable and can_go(surfs[a], b):
                    reachable.add(j)
                    frontier.append(j)
        end = standing_on(surfs, ex["x"], ex["y"])
        if end < 0:
            bad("pintu keluar tidak berada di atas platform")
        elif end not in reachable:
            bad("pintu keluar TIDAK terjangkau dari spawn")
        for c in lv.get("collectibles", []):
            if not supported(surfs, c["x"], c["y"], reachable):
                bad("koleksi %s tidak terjangkau" % c["uid"])
        for cp in lv.get("checkpoints", []):
            if standing_on(surfs, cp["x"], cp["y"]) < 0:
                bad("checkpoint %s melayang" % cp["id"])
    print("Level diperiksa: %d | tinggi lompat maks %.0f px | masalah: %d" % (len(levels), JUMP_H, len(problems)))
    for p in problems:
        print(" -", p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
