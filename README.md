# LIA: A Little World Made for You

Game petualangan 2D cozy-romantis untuk Android (Godot 4.3, GDScript, landscape, offline, Bahasa Indonesia).
Gaya: 2D hand-drawn cartoon. Pasangan Lia adalah karakter laki-laki yang mewakili pembuat game ("You").
Ending lucu dan menggemaskan.

## Status build ini (jujur)

| Sudah ada dan lulus uji | Masih terbatas / belum ada |
|---|---|
| Sistem inti: gerak, lompat variabel, koleksi, dialog, misi, puzzle, checkpoint, save/load, pengaturan | Gambar dipotong dari lembar konsep beresolusi kecil (1672 px), jadi agak lembut; ganti dengan ekspor resolusi tinggi (docs/ASSET_GUIDE.md) |
| Grafis: animasi jalan/lari/lompat Lia dari frame lembar konsep, platform bergambar, dekorasi bergoyang, 6 latar lukisan dengan parallax, kupu-kupu/kelopak/kilau | Musik belum ada; efek suara memakai bunyi sintetis |
| 30 level dapat dimuat (2 manual, 28 kerangka generator); menu, peta, koleksi, jeda, ending lucu | Ekspresi wajah, potret dialog, animasi You, Photo Mode, Daily Gift, Achievement |
| Validasi data/keterjangkauan dan uji asap headless | Belum diuji di HP sungguhan; build APK lewat CI sudah berhasil sekali |

## Menjalankan

1. Pasang Godot 4.3 (atau 4.x terbaru), buka folder ini sebagai proyek, tekan F5.
2. Di desktop: panah/A-D = gerak, Spasbar = lompat, E atau Enter = Aksi, Esc = jeda. Tombol layar sentuh juga bisa diklik mouse.
3. Pratinjau level: `LIA_LEVEL=whimsy_01 godot --path . res://tools/preview.tscn`.
4. Uji otomatis:
   ```
   python3 tools/check_levels.py
   godot --headless --path . --import
   godot --headless --path . res://tools/smoke_test.tscn
   ```

## Dokumen

- `docs/IMPLEMENTATION.md`: arsitektur, format data, cara menambah level.
- `docs/ASSET_GUIDE.md`: nama file dan ukuran aset yang harus diganti.
- `docs/ANDROID_BUILD.md`: ekspor APK lokal dan lewat GitHub Actions.
- `docs/ROADMAP.md`: milestone dan daftar kerja berikutnya.

## Personalisasi

Edit `data/config.json` (nama panggilan, dedikasi, nama karakter pasangan) dan teks di `data/dialogue/*.json`.
Teks surat dan ending adalah naskah awal; ganti dengan kenangan nyata hanya jika memang mau.
Data tersimpan lokal (`user://`), game tidak meminta izin Android apa pun.
