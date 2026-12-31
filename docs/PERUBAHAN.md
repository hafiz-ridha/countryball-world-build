# Perubahan 3.0 → 3.0.1

- Pelabuhan dan kapal pesiar sekarang terlihat di Switch. Di 3.0 keduanya bisa dinaiki tetapi tidak tampak.

# Perubahan 2.0 → 3.0

Dunia dari 2.0 tetap terbuka di 3.0. Permainan tetap santai: tidak ada lapar, uang, misi wajib, atau hukuman.

## Isi baru

- **22 negara baru**, jadi 25: Palestina, Jepang, Korea Selatan, Singapura, Thailand, Tiongkok, Turki, Uni Emirat Arab, Mesir, Maroko, Afrika Selatan, Inggris, Prancis, Italia, Swiss, Amerika Serikat, Kanada, Meksiko, Brasil, Argentina, Australia, Selandia Baru. Masing-masing punya kota awal, satu landmark, warga, hewan, kendaraan, musik suasana, musim perayaan, dan makanan sendiri.
- **Kendaraan umum**: kereta dari stasiun ke stasiun dengan palang otomatis di jalan, perahu kecil di pantai, pesawat dari bandara, dan kapal pesiar dari pelabuhan ke negara lain.
- **Makanan**: 313 makanan dan minuman dari 25 negara. Bisa dimakan, dibagi ke warga atau pemain kedua, dan dimasak sendiri di dapur.
- **Tas dan hotbar** 9 kotak, dengan pencarian, saringan, dan favorit. Pemain kedua punya hotbar sendiri.
- **Belajar bermain**: pelajaran sembilan langkah saat pertama kali masuk dunia. Bisa dihentikan kapan saja, dan bisa diulang dari menu.
- **Bangunan kota**: jalan, rel layang, stasiun, layanan umum, dan tempat makan baru.
- **Bahasa Inggris** untuk menu, petunjuk, nama benda, dan nama makanan (pengaturan Bahasa). Cerita warga dan penjelasan panjang masih bahasa Indonesia.

## Grafik

- Rumput, tanah, laut, langit, cahaya, dan bayangan baru. Tiga tingkat: Ringan, Sedang, Bagus.
- Repositori yang diperiksa dan alasannya ada di [CREDITS.md](CREDITS.md).
- Ikon di semua menu, splash screen, dan ikon aplikasi baru.

## Kontrol

- Globe dengan D-pad: kiri/kanan negara, atas/bawah dunia tersimpan, L/R benua, X hapus, Y kelola.
- L/R memilih kotak hotbar, − membuka tas, B memakai atau memakan yang dipegang.
- Tombol bisa diatur sendiri di Pengaturan. Layar sentuh juga bisa dipakai.

## Berkas

| Bagian | Berkas baru atau berubah |
|---|---|
| Grafik | `scripts/environment/`: `finish.gd`, `meadow.gd`, `world_terrain.gd`, `ground.shader`, `sea.shader`, `meadow.shader`, `world.shader`, `sky.shader`, `daylight.gd` |
| Makanan, tas | `scripts/food/`, `scripts/building/inventory.gd`, `scripts/ui/bag_screen.gd`, `hotbar.gd` |
| Kendaraan umum | `scripts/character/transit.gd`, `scripts/transportation/harbour.gd`, `level_crossing.gd`, `train.gd`, `rail_network.gd` |
| Globe dan menu | `scripts/globe/`, `scripts/ui/country_picker.gd`, `world_manager.gd`, `passport_screen.gd`, `start_screen.gd`, `title_menu.gd` |
| Kontrol, pelajaran | `scripts/core/game_input.gd`, `scripts/ui/touch_pad.gd`, `tutorial.gd`, `settings_page.gd` |
| Negara | `data/countries/`, `data/architecture/`, `data/landmarks/`, `data/characters/`, `data/living/`, `data/transportation/`, `data/models/`, `data/food/` |
| Pembuat data | `tools/world/`, `tools/make_*.py` |

Versi 2.0 yang utuh disimpan di `CountryballWorld_Switch_v2.0`.
