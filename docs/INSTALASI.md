# Memasang Countryball World 3.0

## Nintendo Switch (CFW)

1. Taruh `prod.keys` dari konsol Anda sendiri di folder ini (sekali saja).
2. Klik dua kali `KEMAS NSP.bat`. Hasilnya: `Countryball World [01004342574E0000][3.0.1].nsp`.
3. Pasang berkas itu lewat DBI. Kode aplikasinya sama dengan 2.0. Kalau DBI menolak menimpa, hapus dulu versi 2.0 dari konsol.
4. **Jangan hapus folder `switch/godot` di kartu SD.** Di situ simpanan dunia. Dunia dari 2.0 dibuka langsung oleh 3.0. Kalau ingin aman, salin dulu folder itu ke komputer.

## Komputer (untuk mencoba atau mengubah)

1. Buka folder ini dengan editor Godot **3.5.1** (bukan Godot 4). Editornya ada di `E:\CountryBall Build\tools\godot35_switch\editor`.
2. Tekan F5.

Permainan memakai penggambar GLES2 dan hanya GDScript. Tidak ada tambahan yang perlu dipasang.

## Membuat ulang isi

Semua dijalankan dari folder proyek. Hanya perlu kalau ada data atau model yang diubah.

| Yang diubah | Perintah |
|---|---|
| Kota, negara, benda | `python tools/make_catalog.py`, `tools/make_towns.py`, `tools/world/make.py`, `tools/make_harbours.py`, `tools/make_lots.py` (urutannya harus begitu) |
| Benda umum, makanan | `python tools/make_blocks.py`, `python tools/world/food.py` |
| Kata bahasa Inggris | ubah `tools/lang_en.txt`, lalu `python tools/make_lang.py` |
| Ikon benda | adegan `tests/icons.tscn -- <kode negara>`, lalu `python tools/pack_icons.py` |
| Model yang sudah dipanggang | adegan `tests/bake.tscn` (selalu setelah model atau tanah berubah) |

## Kalau terasa berat

Menu > Pengaturan > Grafik > **Ringan** mematikan bayangan, ombak rumput, dan hiasan kecil. Tampilan yang tidak didukung perangkat akan diganti otomatis dengan yang sederhana.
