# Memasang Countryball World 3.3

## Nintendo Switch (CFW)

1. Taruh `prod.keys` dari konsol Anda sendiri di folder ini (sekali saja).
2. Klik dua kali `KEMAS NSP.bat`. Hasilnya: `Countryball World [01004342574E0000][3.4.0].nsp`.
3. Pasang berkas itu lewat DBI. Kode aplikasinya sama dengan 2.0. Kalau DBI menolak menimpa, hapus dulu versi 2.0 dari konsol.
4. **Jangan hapus folder `switch/godot` di kartu SD.** Di situ simpanan dunia. Dunia dari 2.0 dan 3.0 dibuka langsung oleh versi ini. Kalau ingin aman, salin dulu folder itu ke komputer.

## Komputer (untuk mencoba atau mengubah)

1. Buka folder ini dengan editor Godot **3.5.1** (bukan Godot 4). Editornya ada di `E:\CountryBall Build\tools\godot35_switch\editor`.
2. Tekan F5.

Permainan memakai penggambar GLES2 dan hanya GDScript. Tidak ada tambahan yang perlu dipasang.

## Main dengan dua Switch

1. Pasang versi yang sama di kedua Switch dan sambungkan ke Wi-Fi atau hotspot ponsel yang sama. Gamenya tidak memakai internet, tetapi Switch bisa menolak jaringan yang tidak punya internet.
2. Tuan rumah membuka satu negara, lalu Menu > **Ajak Switch lain**.
3. Tamu memilih **Kunjungi teman** di menu utama. Tuan rumah mengizinkan.
4. Kalau tidak saling menemukan: lihat alamat di layar **Ajak Switch lain** milik tuan rumah, lalu di Switch tamu pilih **Tulis alamat Switch teman**.

Baris kecil di bawah kedua layar itu menunjukkan jumlah panggilan yang terkirim dan terdengar. Foto baris itu kalau tetap gagal. Jaringan tamu (guest) dan "AP isolation" di router memutus perangkat satu sama lain.

Dunia tersimpan di Switch tuan rumah. Sambungan langsung tanpa Wi-Fi (ad hoc) belum bisa, karena mesin Godot untuk Switch yang dipakai tidak membawa layanan `ldn`.

## Mencoba dan menguji

Tiap adegan di `tests/` dijalankan sendiri, misalnya `godot --no-window --fixed-fps 60 --path . res://tests/pair.tscn -- JP`. Hasil akhirnya jumlah yang gagal. Dengan `AS_CONSOLE=1` permainan membuka negara bertahap seperti di Switch.

| Adegan | Yang diuji |
|---|---|
| `shelves` | tiap rak bangunan dan tas dengan tiap saringan |
| `rescue` | polisi, ambulans, pemadam, sawit, kembali ke kota, dan slot dunia |
| `dense` | membangun serapat mungkin: `buildings`, `roads`, `rails`, `mixed`, `squeeze`, `blocks`, `buttons` |
| `push` | mendorong Countryball lain saat menggelinding |
| `story` | kisah landmark |
| `cook` | buah, sayur, dan masak bebas |
| `academy` | semua pelajaran dimainkan sampai selesai dan semua misi: `a`, `b`, `c` untuk sepertiga bagian, `en` untuk bahasa Inggris |
| `rooms` | sepuluh gedung yang bisa dimasuki: `a`, `b`, `c` |
| `table`, `company` | menaruh, mengambil, dan membuang makanan; mengajak teman makan |
| `games` | lawan dan angka di tiap lapangan, `only <benda>` untuk satu saja |
| `gentle` | simpan otomatis yang dicicil, juga saat disela |
| `lot` | lahan kosong dan jembatannya |
| `pad` | semua layar hanya dengan controller |
| `link` | tiap cara menemukan dan menyambung ke Switch lain, dengan `AS_CONSOLE=1` |
| `visit`, `journey`, `travel` | semua negara terbuka, animasi perjalanan |
| `lively`, `friends` | warga hidup setelah pindah negara, mengajak warga, bola, foto bersama |
| `outings`, `helm`, `riding` | kegiatan, terbang, kabin kereta dan kapal, naik hewan |
| `edge`, `map`, `craft`, `roadwork` | tepi dunia, peta, panel bangun dan rel, barang di jalan |
| `pair`, `together`, `profile` | dua pemain di satu layar, dua Switch, nama pemain |
| `avatars` | semua penampilan saat berdiri, menyetir, naik hewan, dan setelah disimpan |

## Membuat ulang isi

Semua dijalankan dari folder proyek. Hanya perlu kalau ada data atau model yang diubah.

| Yang diubah | Perintah |
|---|---|
| Kota, negara, benda | `python tools/make_catalog.py`, `tools/make_towns.py`, `tools/world/make.py`, `tools/make_harbours.py`, `tools/make_lots.py` (urutannya harus begitu) |
| Benda umum, makanan | `python tools/make_blocks.py`, `python tools/world/food.py` |
| Academy | `python tools/make_learn_models.py`, `python tools/make_academy.py`, lalu adegan `tests/icons.tscn -- learn` |
| Ruangan | `python tools/make_rooms.py` |
| Kata bahasa Inggris | ubah `tools/lang_en.txt`, lalu `python tools/make_lang.py` |
| Ikon benda | adegan `tests/icons.tscn -- <kode negara>`, lalu `python tools/pack_icons.py` |
| Model yang sudah dipanggang | adegan `tests/bake.tscn` (selalu setelah model atau tanah berubah) |

## Kalau terasa berat

Menu > Pengaturan > Grafik > **Ringan** mematikan bayangan, ombak rumput, dan hiasan kecil. Tampilan yang tidak didukung perangkat akan diganti otomatis dengan yang sederhana.
