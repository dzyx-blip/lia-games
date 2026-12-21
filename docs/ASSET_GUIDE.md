# Panduan Aset

Semua gambar di `assets/art/` dipotong otomatis dari lembar konsep `assets/reference/lia_concept_sheet.png`
oleh `tools/extract_art_from_sheet.py` (latar dihapus, di-upscale 2x). Jalankan ulang skrip itu jika lembar konsep berubah.

**Batasan jujur:** lembar konsep hanya 1672x941 piksel, jadi karakter ~100 px, ikon ~50 px, dan latar dunia
~270 px lalu diperbesar. Hasilnya tampak lembut (khususnya latar), cukup untuk uji main dan demo, tetapi belum
setajam aset rilis. Untuk kualitas final, ekspor setiap elemen dari sumber aslinya dalam resolusi tinggi
(karakter minimal 400 px tinggi, ikon 256 px, latar 2560x1440) dengan nama file yang sama lalu timpa file di bawah.
Kode memakai ukuran tinggi target (bukan skala tetap), jadi gambar lebih besar langsung dipakai tanpa ubah kode.

## Daftar file (assets/art/)

| Folder / file | Dipakai untuk |
|---|---|
| `characters/lia_walk_00..10.png` | animasi Lia: 0 diam, 2-5 jalan, 6-8 lari, 7 lompat, 9 jatuh, 1 senang |
| `characters/you_walk_00..10.png` | animasi You (belum dipakai bermain; tersedia untuk cutscene) |
| `characters/lia_front, lia_side, lia_back, you_front, you_side, you_back.png` | pose besar untuk menu dan ending |
| `characters/mochi, miu, bubu (domba), chick, fox, blackcat, mushroom, ghost, fairy.png` | NPC dan pendamping (alias di `art.gd`: bird=chick, villager=fox, keeper=ghost, you=you_front) |
| `objects/flower, star, letter, memory, golden_heart, heart, ...png` | item koleksi dan ikon HUD |
| `objects/switch_pink, lavender, yellow, mint, sky.png` | bunga puzzle (warna dari bunga daisy) |
| `tiles/ground, float, moving.png` | platform tanah, melayang, bergerak (tutup kiri/kanan + tengah diulang) |
| `tiles/scene_tree, lamp, bush_*, grass_*, flowers_*, tulip, rock, stump, fence, sign.png` | dekorasi dan checkpoint (lentera) |
| `fx/portal, heart_glow, sparkle_*, butterfly_*, petal_*, ...png` | pintu keluar dan efek ambient |
| `backgrounds/meadow, magic, town, cloud, night, sakura.png` | lukisan latar 6 dunia (palet di `background.gd`) |
| `ui/icon.png` | ikon aplikasi (masih sisa placeholder; ganti dengan ikon final) |

Pemetaan dunia ke latar: Blossom=meadow, Whimsy=magic, Seaside=town, Cloudy=cloud, Starlight=night, Dream=sakura.

## Animasi lingkungan (kode)

Awan/kupu-kupu/kelopak/kilau digambar `AmbientLayer`; rumput, bunga, dan pohon bergoyang di `decor.gd`;
parallax lewat `background.gd`. Pose Lia ganti per keadaan di `player.gd` (`WALK_SEQ`, `RUN_SEQ`, `FRAME_*`).

## Belum ada di sheet / belum dipakai

Ekspresi wajah Lia (5 kepala) dan You belum dipakai sebagai potret dialog; efek hati/seru sudah diekstrak tapi
belum dipicu di game; animasi You berjalan belum dipakai di level.

## Audio dan font

- Musik: `assets/audio/music/<id>.ogg` (`menu, blossom, whimsy, seaside, cloudy, starlight, dream, ending`).
- SFX: `assets/audio/sfx/<id>.ogg` (`jump, land, collect, star, letter, talk, checkpoint, button, wrong, right, gate`).
- Font: `assets/fonts/main.ttf` dipakai UI otomatis bila ada.
