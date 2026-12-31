# Perubahan 3.1.0 → 3.1.1

- **Dua Switch lebih mudah saling menemukan.** Dulu hanya tamu yang memanggil, dengan satu cara. Sekarang tuan rumah juga memanggil, tamu bertanya ke tiap alamat di jaringan, alamat terakhir diingat, dan alamat bisa ditulis sendiri.
- Sambungan dicoba sampai tiga kali.
- Kedua layar menampilkan alamat Switch dan jumlah panggilan, supaya terlihat di mana macetnya.
- Pintu tuan rumah lebih cepat terbuka lagi kalau tamu menghilang sebelum masuk.

Kedua Switch harus memakai 3.1.1.

# Perubahan 3.0.1 → 3.1.0

Dunia dari 2.0, 3.0, dan 3.0.1 tetap terbuka.

## Yang diperbaiki

- Globe berputar tepat ke negara yang dipilih.
- Warga tidak lagi diam atau hilang setelah pindah negara. Penyebabnya: setelah game sekali tertutup sendiri, pengaman mematikan gerak warga untuk seterusnya.
- Semua 25 negara bisa dibuka. Kalau pembukaan gagal, sekarang muncul pesan dan game kembali ke globe.
- Avatar dan pakaian tampil benar di pratinjau dan di kendaraan.
- Catatan di atas globe bisa ditutup.
- Rel bisa dihapus dan diubah, dengan tikungan dan penghapus.
- Kerucut, palang, dan barang perbaikan jalan bisa ditaruh di atas jalan.
- Bahasa Inggris sekarang lengkap, termasuk cerita warga dan penjelasan panjang.

## Yang baru

- **Peta** di pojok layar seperti kertas peta tua: kecil, besar, atau dilipat.
- **Animasi perjalanan** saat pindah negara: pesawat kecil terbang dari bendera ke bendera.
- **Dua Switch** bermain di satu dunia lewat Wi-Fi atau hotspot yang sama, dan **nama pemain**.
- **Panel bangun** bisa dilipat, dan barang bisa diseret ke hotbar.
- **Helikopter dan pesawat kecil** yang diterbangkan sendiri, **kabin masinis**, dan **kemudi kapal kecil**.
- **Naik hewan**: unta dan kuda, dengan jalan, lari, dan memberi makan.
- **Kegiatan**: bola melawan warga, trampolin, layang-layang, balap sepeda, berkebun, berkemah, bersih-bersih, kembang api, lapangan festival, pasar malam, toko pakaian, dan beribadah dengan tenang.
- **Warga** bisa diajak ikut, diajak main bola, dan diajak foto bersama.
- **Cuaca**: badai kecil dan genangan setelah hujan.
- **Tepi dunia**: yang jatuh kembali ke kota.
- **Mode foto**: pose tertawa dan kaget, foto bersama, dan latar landmark.
- **Makanan Indonesia**: mi ayam, teh tarik, pecel lele, rawon, gudeg.

## Berkas baru

| Bagian | Berkas |
|---|---|
| Peta, perjalanan | `scripts/ui/minimap.gd`, `scripts/ui/travel_picture.gd` |
| Dua Switch | `scripts/net/link.gd`, `scripts/net/shared_world.gd`, `scripts/ui/together_screen.gd`, `scripts/ui/profile_screen.gd` |
| Kegiatan | `scripts/character/outings.gd`, `flight.gd`, `saddle.gd`, `kickabout.gd` |
| Cuaca | `scripts/environment/puddles.gd` |
| Catatan | `scripts/ui/report_note.gd` |
| Kegiatan festival | `data/living/programs.json` |

Daftar lengkap berkas ada di [BERKAS_3.1.md](BERKAS_3.1.md).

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
