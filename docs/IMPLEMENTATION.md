# Rancangan Implementasi Godot 4

## Struktur proyek

```
project.godot            renderer Compatibility, 1280x720, stretch canvas_items + expand, landscape
export_presets.cfg       preset "Android Debug" (arm64)
scenes/                  main, game, ui/main_menu, cutscenes/ending (semua dibangun dari kode)
scripts/systems/         autoload + helper data (GameState, SaveManager, AudioManager, DialogueManager,
                         QuestManager, SceneManager, LevelCatalog, Rules)
scripts/player/          player.gd (Lia), companion.gd
scripts/world/           game.gd, level.gd, background.gd, platform_visual.gd, moving_platform.gd,
                         interactable.gd, npc.gd, collectible.gd, checkpoint.gd, gate.gd,
                         puzzle_switch.gd, puzzle_controller.gd, exit_door.gd, art.gd
scripts/ui/              HUD, tombol sentuh, jeda, pengaturan, jurnal, koleksi, peta, menu utama
scripts/cutscenes/       ending.gd
data/                    config, items, costumes, quests, dialogue/*.json, levels/*.json + catalog.json
assets/art, audio, fonts tempat aset final (lihat ASSET_GUIDE.md)
tools/                   generator art/level, validator, uji asap
```

## Autoload

| Nama | Tugas |
|---|---|
| GameState | progres sesi: level, checkpoint, inventori, flag, uid koleksi, kostum, pendamping; peta input keyboard |
| SaveManager | save JSON atomik (`user://lia_save.json`, versi 1) dan pengaturan (`user://lia_settings.cfg`) |
| AudioManager | bus Music/SFX, musik `assets/audio/music/<id>.ogg`, SFX `assets/audio/sfx/<id>.ogg` atau bunyi sintetis |
| DialogueManager | `await DialogueManager.play("id")`; efek ketik; `{partner}` dan `{player}` diganti dari config |
| QuestManager | misi data (talk, collect, flag); progres tersimpan di save |
| SceneManager | transisi fade; `start_level(id)` (id `ending` membuka ending) |

`LevelCatalog` dan `Rules` adalah helper statis (bukan autoload).

## Alur permainan

Menu -> `SceneManager.start_level(id)` -> `game.tscn`:
`game.gd` memuat JSON level, membangun `Level` (platform, objek), `Player` + kamera, `Companion`, `Background`, `HUD`,
memulai misi level, autosave, lalu dialog pembuka sekali saja (flag `seen_<dialog>`).
Jatuh melewati `death_y` -> fade -> kembali ke checkpoint/spawn. Interaksi pintu keluar -> level selesai ->
kostum dunia terbuka bila level penutup -> simpan -> level berikutnya atau ending.

## Fisika dan kontrol (player.gd)

Kecepatan 340 px/s, gravitasi 1700, lompat -650 (tinggi maks sekitar 124 px, lompat variabel), coyote 0.10 s,
jump buffer 0.12 s. Layer fisika: 1 world, 2 player, 3 interactable, 4 collectible, 5 hazard.
Platform "float" dan "moving" bersifat one-way. Kontrol layar sentuh: `TouchButton` multi-touch, mengirim aksi
`move_left`, `move_right`, `jump`, `interact`.

## Format data level (`data/levels/<id>.json`)

Kunci: `id, name, world, music, background, bounds{width,height,death_y}, spawn[x,y], intro_dialogue, quests[],
platforms[], collectibles[], npcs[], checkpoints[], gates[], puzzle{}, exit{}`.

- platform: `{x, y(permukaan atas), w, h, kind: ground|float|moving, dx, dy, speed}`
- collectible: `{uid (unik global, jangan diubah setelah rilis), item, x, y, on_collect{dialogue, flags[]}}`
- npc: `{id, type: sign|rabbit|fairy|bird|villager|keeper|you|cat|bear, name, x, y, rules[]}`;
  rule: `{dialogue, if{flags[], items{}}, set_flags[]}`, aturan pertama yang cocok dipakai
- puzzle: `{order[], switches[{color,x,y}], solved_flag, hint_dialogue, hint_after_fails}`
- gate: `{id, x(tengah), y(atas), w, h, opens_on_flag}`
- exit: `{x, y, next, requires_flags[], requires_items{}, locked_dialogue}`

Item: `pink_flower, star_fragment, love_letter, memory_piece, golden_heart`. Warna switch: pink, lavender, yellow, mint, sky.

## Menambah level

1. Tambah id di `catalog.json` (urutan dunia = urutan main).
2. Salin level yang mirip, ubah `id`, platform, koleksi, dialog.
3. `python3 tools/check_levels.py` harus 0 masalah. Level hasil generator: `tools/gen_levels.py`
   (tidak menimpa `blossom_01` dan `blossom_02`).

## Aturan progres dunia

- Level penutup tiap dunia: puzzle besar + gerbang; pintu keluar butuh 80% pecahan bintang kumulatif.
- Kostum: Blossom -> Flower Girl, Whimsy -> Lavender Dream, Seaside -> Summer Lia, Starlight -> Starry Night,
  tamat -> Eternal Love. Setelah tamat flag `game_complete` membuka seluruh peta (Jelajah Bebas).
