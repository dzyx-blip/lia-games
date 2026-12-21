#!/usr/bin/env python3
"""Membuat kerangka level yang bisa dimainkan untuk level 03-30 beserta dialog dan misinya.

Level 01-02 (blossom_01, blossom_02) dibuat manual dan TIDAK pernah ditimpa.
Hasil generator adalah kerangka yang adil dan bisa diselesaikan; rapikan desain tiap level
secara manual setelah vertical slice terasa enak. Jalankan:  python3 tools/gen_levels.py
Lalu periksa:  python3 tools/check_levels.py
"""
import json
import math
import os
import random

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DATA = os.path.join(ROOT, "data")
HAND_MADE = {"blossom_01", "blossom_02"}
GROUND = 620

CATALOG = json.load(open(os.path.join(DATA, "levels", "catalog.json"), encoding="utf-8"))

NPC_BY_WORLD = {
    "blossom": ("rabbit", "Kelinci Kecil"), "whimsy": ("fairy", "Peri Kecil"),
    "seaside": ("villager", "Penduduk Desa"), "cloudy": ("bird", "Burung Surat"),
    "starlight": ("keeper", "Penjaga Menara"), "dream": ("keeper", "Penjaga Kastil"),
}
COLOR_NAMES = {"pink": "Pink", "lavender": "Lavender", "yellow": "Kuning", "mint": "Mint"}

INTRO = {
    "blossom_03": "Jalan setapak ini penuh bunga. Wanginya manis sekali.",
    "blossom_04": "Kok banyak kelinci lalu-lalang? Semuanya kelihatan sibuk.",
    "blossom_05": "Gerbang taman yang besar. Pasti ini jalan ke wilayah berikutnya.",
    "whimsy_01": "Hutannya bercahaya! Jamurnya seperti lampu tidur raksasa.",
    "whimsy_02": "Jamur-jamur ini empuk. Boleh dilompati, tidak ya?",
    "whimsy_03": "Kristal kecil berkilau di mana-mana.",
    "whimsy_04": "Ada yang mengintip dari balik pohon. Pemalu sekali.",
    "whimsy_05": "Pohon besar penuh lentera. Seperti pohon yang sedang ulang tahun.",
    "seaside_01": "Ombaknya tenang dan pasirnya hangat. Aku suka tempat ini.",
    "seaside_02": "Dermaganya goyang-goyang. Pegangan, Lia!",
    "seaside_03": "Katanya ada kerang spesial di sekitar sini.",
    "seaside_04": "Botol-botol pesan hanyut sampai ke tepi. Isinya apa ya?",
    "seaside_05": "Mercusuarnya belum menyala. Waktunya turun tangan.",
    "cloudy_01": "Aku berjalan di atas awan! Jangan lihat ke bawah, jangan lihat ke bawah.",
    "cloudy_02": "Anginnya berputar-putar. Rambutku jadi seperti semak.",
    "cloudy_03": "Jembatan awan ini kuat, tidak ya?",
    "cloudy_04": "Ruangan di balik awan ini kok terasa familiar.",
    "cloudy_05": "Jalur bintang membentang sampai ke taman malam.",
    "starlight_01": "Taman di malam hari. Bunganya menyala sendiri!",
    "starlight_02": "Bunga bercahaya ini mengikutiku. Lucu sekali.",
    "starlight_03": "Tujuh pecahan bintang tersebar di sini. Ayo kita kumpulkan.",
    "starlight_04": "Ada jalan tersembunyi di balik semak bercahaya.",
    "starlight_05": "Menara bintang menjulang tinggi. Saatnya menyalakannya.",
    "dream_01": "Kastilnya megah sekali. Pintunya besar dan berwarna pink.",
    "dream_02": "Setiap lorong terasa seperti kenangan.",
    "dream_03": "Lorong ini penuh bingkai kecil. Aku mengenali beberapa isinya.",
    "dream_04": "Sedikit lagi. Jantungku berdebar kencang.",
    "dream_05": "Pintu terakhir. Apa pun di baliknya, aku siap.",
}
NPC_LINES = {
    "blossom": ["Selamat datang! Bunga di sini suka kabur kalau tidak diawasi.", "Kamu lihat bunga yang pakai topi? Itu tetanggaku.", "Hati-hati di jurang, tapi tenang, di sini jatuh tidak sakit."],
    "whimsy": ["Cahaya jamur ini cuma menyala kalau ada yang tersenyum.", "Aku peri, tapi sayapku sering lupa cara terbang.", "Rahasia kecil: pohon lentera suka dipuji."],
    "seaside": ["Ombak hari ini sedang kalem. Biasanya dia cerewet.", "Kerang di sini bisa mendengarkan curhat, lho.", "Mercusuar sudah lama tidur. Semoga kamu bisa membangunkannya."],
    "cloudy": ["Aku membawa surat ke mana-mana, tapi sering salah awan.", "Awan yang itu kelihatan empuk, tapi jangan dicoba.", "Kalau pusing, lihat ke atas saja. Bintang tidak ikut goyang."],
    "starlight": ["Bintang-bintang di sini pemalu, jadi kamu harus sabar.", "Menara itu butuh pecahan dari seluruh dunia.", "Kamu sudah sejauh ini. Orang yang menunggumu pasti bangga."],
    "dream": ["Kastil ini lebih besar dari kelihatannya. Dan lebih berisik di dalam.", "Ssst. Ada yang sedang sibuk bersembunyi.", "Kalau kamu dengar langkah kaki tersandung, pura-pura tidak tahu ya."],
}
SIGN_LINES = {
    "blossom": ["Tahan tombol Lompat lebih lama untuk lompatan yang lebih tinggi.", "Lentera pink adalah checkpoint. Jatuh pun tidak apa-apa."],
    "whimsy": ["Platform kecil sering menyimpan bunga atau bintang.", "Kalau buntu, coba lihat ke atas."],
    "seaside": ["Dermaga licin! Eh, tidak juga. Cuma goyang.", "Pecahan bintang biasanya ada di tempat yang tinggi."],
    "cloudy": ["Awan yang bergerak membawa kamu ikut serta.", "Tunggu sampai awan dekat, baru lompat."],
    "starlight": ["Bunga bercahaya menunjuk arah yang benar.", "Teka-teki besar menunggu di ujung taman."],
    "dream": ["Hampir sampai. Nikmati setiap lorong.", "Semua kenangan di sini dibuat dengan sepenuh hati."],
}
LETTERS = {
    "whimsy": ("letter_02", "Untuk Lia. Hutan ini kubuat dari tempat-tempat yang bikin tenang. Semoga kamu merasa pulang."),
    "seaside": ("letter_03", "Untuk Lia. Kalau menemukan kerang spesial, simpan satu. Aku masih bersembunyi di balik semua kejutan ini."),
    "cloudy": ("letter_04", "Untuk Lia. Tinggi sekali ya di sini? Tenang, aku sudah memasang pagar tak terlihat. Mungkin."),
    "starlight": ("letter_05", "Untuk Lia. Orang yang membuat dunia ini suka bikin level tapi lupa menghitung loncatan. Kalau ada lompatan mustahil, itu salahku."),
    "dream": ("letter_06", "Untuk Lia. Sedikit lagi. Di ujung kastil ada ruangan kecil. Jangan kaget kalau ada semak yang bergoyang."),
}


def level_ids():
    out = []
    for w in CATALOG["worlds"]:
        out += w["levels"]
    return out


def stars_in(lid):
    return 3 if lid == "starlight_03" else 1


def star_requirement(world_index):
    total = 0
    for w in CATALOG["worlds"][: world_index + 1]:
        for lid in w["levels"]:
            total += stars_in(lid)
    return max(1, int(total * 0.8))


def build(lid, wi, li, ids):
    world = CATALOG["worlds"][wi]
    d = wi * 5 + li
    t = (d - 1) / 29.0
    rng = random.Random(4242 + d)
    plats, coll, cps = [], [], []
    counter = {"f": 0}

    def flower(x, y):
        counter["f"] += 1
        coll.append({"uid": "%s_f%02d" % (lid, counter["f"]), "item": "pink_flower", "x": int(x), "y": int(y)})

    def ground(x0, x1):
        plats.append({"x": int(x0), "y": GROUND, "w": int(x1 - x0), "h": 160, "kind": "ground"})

    def flowers_on_ground(x0, x1):
        x = x0 + 180
        while x < x1 - 120:
            if rng.random() < 0.7:
                flower(x, GROUND - 45)
            x += 240

    def ladder(x0, platforms, stars, letter=False, heart=False):
        ys = [550, 480, 410, 340]
        n = 4 if heart else 3
        for i in range(n):
            px = x0 + i * 180
            plats.append({"x": int(px), "y": ys[i], "w": 150, "h": 24, "kind": "float"})
            cx = px + 75
            if i < n - 1 and not (stars == 3):
                flower(cx, ys[i] - 45)
            if stars == 3 and i < 3:
                coll.append({"uid": "%s_star%d" % (lid, i + 1), "item": "star_fragment", "x": int(cx), "y": ys[i] - 55})
            if letter and i == 1:
                key = LETTERS[world["id"]][0]
                coll.append({"uid": "%s_letter" % lid, "item": "love_letter", "x": int(cx), "y": ys[i] - 55,
                             "on_collect": {"dialogue": key, "flags": [key + "_found"]}})
            if heart and i == 3:
                coll.append({"uid": "%s_heart" % lid, "item": "golden_heart", "x": int(cx), "y": ys[i] - 55})
            if stars == 1 and i == n - 1 - (1 if heart else 0):
                coll.append({"uid": "%s_star" % lid, "item": "star_fragment", "x": int(cx), "y": ys[i] - 55})

    first_end = 760
    ground(0, first_end)
    flowers_on_ground(0, first_end)
    cursor = first_end
    n_events = 4 + wi // 2 + (1 if li >= 4 else 0)
    kinds = ["gap", "stones", "gap", "steps"]
    star_event = max(1, n_events // 2)
    seq = []
    for i in range(n_events):
        if i == star_event:
            seq.append("steps_star")
        else:
            pool = ["gap", "stones", "gap", "steps"]
            if wi >= 3:
                pool += ["moving", "moving"]
            seq.append(rng.choice(pool))
    for i, ev in enumerate(seq):
        needs_ladder = ev in ("steps", "steps_star")
        if ev in ("gap", "steps", "steps_star"):
            g = rng.randint(110, 150 + int(40 * t))
            length = rng.randint(950, 1150) if needs_ladder else rng.randint(520, 800)
            gx0 = cursor + g
        elif ev == "stones":
            span = rng.randint(300, 460)
            n = max(1, round(span / 300))
            gap_s = (span - n * 170) / (n + 1)
            if gap_s > 160:
                n += 1
                gap_s = (span - n * 170) / (n + 1)
            while gap_s < 40 and n > 1:
                n -= 1
                gap_s = (span - n * 170) / (n + 1)
            for k in range(n):
                sx = cursor + gap_s * (k + 1) + 170 * k
                sy = 560 if k % 2 == 0 else 530
                plats.append({"x": int(sx), "y": sy, "w": 170, "h": 24, "kind": "float"})
                flower(sx + 85, sy - 45)
            length = rng.randint(520, 800)
            gx0 = cursor + span
        else:  # moving
            span = rng.randint(380, 520)
            plats.append({"x": int(cursor + 30), "y": 560, "w": 180, "h": 24, "kind": "moving",
                          "dx": int(span - 240), "dy": 0, "speed": 90})
            length = rng.randint(520, 800)
            gx0 = cursor + span
        gx1 = gx0 + length
        ground(gx0, gx1)
        if needs_ladder:
            stars = 3 if (ev == "steps_star" and stars_in(lid) == 3) else (1 if ev == "steps_star" else 0)
            ladder(gx0 + 220, plats, stars,
                   letter=(ev == "steps_star" and li == 3 and wi >= 1),
                   heart=(ev == "steps_star" and li == 4))
            flowers_on_ground(gx0, gx0 + 200)
            flowers_on_ground(gx0 + 900, gx1)
        else:
            flowers_on_ground(gx0, gx1)
        if i % 2 == 1:
            cps.append({"id": "cp_%s_%d" % (lid, len(cps) + 1), "x": int(gx0 + 110), "y": GROUND})
        cursor = gx1

    final = li == 5
    fx = cursor + rng.randint(110, 150)
    flen = 1350 if final else 1000
    ground(fx, fx + flen)
    flowers_on_ground(fx, fx + 700)
    width = fx + flen
    cps.append({"id": "cp_%s_%d" % (lid, len(cps) + 1), "x": int(fx + 100), "y": GROUND})
    if li == 2:
        coll.append({"uid": "%s_memory" % lid, "item": "memory_piece", "x": int(fx + 320), "y": GROUND - 45})

    npc_type, npc_name = NPC_BY_WORLD[world["id"]]
    npcs = [
        {"id": "npc_" + lid, "type": npc_type, "name": npc_name, "x": 440, "y": GROUND,
         "rules": [{"dialogue": "npc_" + lid}]},
        {"id": "sign_" + lid, "type": "sign", "name": "Papan", "x": 270, "y": GROUND,
         "rules": [{"dialogue": "sign_" + lid}]},
    ]
    dialogue = {
        "intro_" + lid: {"lines": [{"speaker": "Lia", "text": INTRO[lid]}]},
        "npc_" + lid: {"lines": [{"speaker": npc_name, "text": rng.choice(NPC_LINES[world["id"]])}]},
        "sign_" + lid: {"lines": [{"speaker": "Papan", "text": rng.choice(SIGN_LINES[world["id"]])}]},
    }
    quests = {}
    level = {
        "id": lid, "name": CATALOG["levels"][lid]["name"], "world": world["id"],
        "music": world["music"], "background": world["background"],
        "bounds": {"width": int(width), "height": 720, "death_y": 900},
        "spawn": [120, GROUND], "intro_dialogue": "intro_" + lid,
        "quests": ["q_%s_star" % lid], "platforms": plats, "collectibles": coll,
        "npcs": npcs, "checkpoints": cps,
    }
    quests["q_%s_star" % lid] = {"title": "Pecahan Bintang", "objectives": [
        {"type": "collect", "target": "star_fragment", "count": stars_in(lid), "text": "Ambil pecahan bintang"}]}
    nxt = ids[ids.index(lid) + 1] if ids.index(lid) + 1 < len(ids) else "ending"
    exit_data = {"x": int(width - 140), "y": GROUND, "next": nxt}
    if final:
        colors = list(COLOR_NAMES)
        rng.shuffle(colors)
        order = colors[:]
        rng.shuffle(colors)
        sw = [{"color": c, "x": int(fx + 300 + 130 * i), "y": GROUND} for i, c in enumerate(colors)]
        solved = "solved_" + lid
        level["puzzle"] = {"id": "puzzle_" + lid, "order": order, "solved_flag": solved,
                           "hint_dialogue": "hint_" + lid, "hint_after_fails": 3, "switches": sw}
        level["gates"] = [{"id": "gate_" + lid, "x": int(fx + 300 + 130 * 4 + 40), "y": 420, "w": 36, "h": 200,
                           "opens_on_flag": solved}]
        level["quests"].append("q_%s_puzzle" % lid)
        quests["q_%s_puzzle" % lid] = {"title": "Teka-teki Besar", "objectives": [
            {"type": "flag", "target": solved, "count": 1, "text": "Selesaikan teka-teki besar"}]}
        names = ", ".join(COLOR_NAMES[c] for c in order)
        level["npcs"].append({"id": "sign_puz_" + lid, "type": "sign", "name": "Papan", "x": int(fx + 140), "y": GROUND,
                              "rules": [{"dialogue": "signpuz_" + lid}]})
        dialogue["signpuz_" + lid] = {"lines": [
            {"speaker": "Papan", "text": "Tekan bunga ajaib berurutan: %s." % names},
            {"speaker": "Papan", "text": "Salah urutan, bunganya mulai dari awal."}]}
        dialogue["hint_" + lid] = {"lines": [
            {"speaker": "", "text": "Seekor burung kecil hinggap dan berkicau pelan..."},
            {"speaker": "Burung", "text": "%s!" % ", ".join(COLOR_NAMES[c] for c in order)}]}
        exit_data["requires_flags"] = [solved]
        exit_data["locked_dialogue"] = "gate_locked"
        exit_data["requires_items"] = {"star_fragment": star_requirement(wi)}
    level["exit"] = exit_data
    if li == 3 and wi >= 1:
        key, text = LETTERS[world["id"]]
        dialogue[key] = {"lines": [
            {"speaker": "", "text": "Sebuah surat pink tergeletak di sana. Lia membukanya pelan-pelan."},
            {"speaker": "Surat", "text": text}]}
    return level, dialogue, quests


def main():
    ids = level_ids()
    all_dialogue, all_quests = {}, {}
    wrote = 0
    for wi, w in enumerate(CATALOG["worlds"]):
        for li, lid in enumerate(w["levels"], start=1):
            if lid in HAND_MADE:
                continue
            level, dlg, qs = build(lid, wi, li, ids)
            path = os.path.join(DATA, "levels", lid + ".json")
            with open(path, "w", encoding="utf-8") as f:
                json.dump(level, f, indent=1, ensure_ascii=False)
            all_dialogue.update(dlg)
            all_quests.update(qs)
            wrote += 1
    with open(os.path.join(DATA, "dialogue", "generated.json"), "w", encoding="utf-8") as f:
        json.dump(all_dialogue, f, indent=1, ensure_ascii=False)
    qpath = os.path.join(DATA, "quests.json")
    quests = json.load(open(qpath, encoding="utf-8"))
    quests.update(all_quests)
    with open(qpath, "w", encoding="utf-8") as f:
        json.dump(quests, f, indent=1, ensure_ascii=False)
    print("Level ditulis:", wrote)


if __name__ == "__main__":
    main()
