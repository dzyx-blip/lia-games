# Build APK

Belum pernah diuji di perangkat. Lakukan pengujian di HP sungguhan sebelum membagikan.

## Lokal

1. Pasang Godot 4.3, Export Templates 4.3, JDK 17, dan Android SDK (platform-tools, build-tools 34, platform 34, cmdline-tools).
2. Editor > Editor Settings > Export > Android: isi path SDK, JDK, dan debug keystore.
   Buat keystore debug: `keytool -genkeypair -v -keystore debug.keystore -alias androiddebugkey -storepass android -keypass android -keyalg RSA -keysize 2048 -validity 10000`
3. Project > Export > "Android Debug" > Export Project, atau:
   `godot --headless --path . --export-debug "Android Debug" build/lia-debug.apk`

Orientasi landscape dikunci dari `project.godot`. Game tidak meminta izin (offline).
Untuk rilis: buat preset Release, keystore sendiri (jangan di-commit), dan ubah `package/unique_name` sesuai kebutuhan.

## GitHub Actions

`.github/workflows/build-apk.yml` menjalankan validasi, uji asap, lalu ekspor APK debug sebagai artefak.
Workflow ditulis dari dokumentasi image `barichello/godot-ci:4.3` dan belum pernah dijalankan; perbaiki path SDK/JDK bila log menunjukkan
perbedaan.

## Daftar uji di HP

Sentuh multi-tombol (jalan + lompat bersamaan), rotasi dikunci, notch/safe area, jeda lalu lanjut, tutup paksa lalu Lanjutkan,
performa di HP kelas bawah, teks terbaca, volume dan mute.
