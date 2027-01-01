<p align="center"><img src="docs/gambar/logo.png" width="420" alt="Countryball World Build"></p>

# Countryball World Build

Game santai membangun kota dan berjalan-jalan sebagai Countryball di 25 negara. Dibuat dengan Godot 3.5.1 untuk Nintendo Switch (CFW). Proyek pribadi dan tidak dijual.

Tidak ada pertarungan, uang, misi wajib, atau hukuman.

![Layar mulai](docs/gambar/mulai.jpg)

## Isi game

- **25 negara**, masing-masing dengan kota, warga, hewan, musim, festival, dan satu landmark khas.
- **Membangun** rumah, toko, jalan, rel, taman, dan balok. Bisa urungkan, ulangi, dan salin satu area.
- **Kendaraan umum**: kereta dengan palang otomatis, perahu, pesawat, dan kapal pesiar ke negara lain.
- **Mengemudi dan terbang** sendiri: mobil, kereta dari kabin, kapal kecil, pesawat, helikopter, serta naik unta dan kuda.
- **Kegiatan** seperti bola melawan warga, berkemah, berkebun, layang-layang, balap sepeda, dan festival.
- **316 makanan dan minuman** yang bisa dimakan, dibagi, dan dimasak.
- **Main berdua** di satu layar, atau dengan dua Switch di Wi-Fi yang sama. Ada juga mode foto, dan lemari pakaian.
- **Polisi, ambulans, dan pemadam kebakaran** di tiap negara, dengan kantor, kendaraan bersirene, dan petugas yang ramah.
- **Masak bebas** dengan panci, wajan, alat bakar, mangkuk, dan blender, lengkap dengan buku resep.
- **Countryball Academy**: 56 pelajaran interaktif dalam 9 bidang untuk usia 6 sampai 9 tahun, dalam bahasa Indonesia dan Inggris.
- **Sepuluh gedung yang bisa dimasuki**, dari sekolah sampai planetarium.
- **Lahan kosong** di tiap negara untuk membangun dari nol.
- **Makan bersama**: taruh makanan dan minuman di meja, ajak warga ikut makan, dan buang sisanya; yang terbuang hilang sendiri.
- **Pertandingan olahraga** melawan warga: sepak bola, basket, tenis, bulu tangkis, hoki es, dan petanque.
- **Kisah landmark** di 25 negara: sejarah singkat untuk anak, dengan satu pertanyaan ringan.
- **Sholat berjamaah** di dalam masjid.
- **Enam slot dunia** untuk tiap negara, dengan cadangan.

| | |
|---|---|
| ![Globe](docs/gambar/globe.jpg) | ![Indonesia](docs/gambar/indonesia.jpg) |
| ![Arab Saudi](docs/gambar/arab-saudi.jpg) | ![Mesir](docs/gambar/mesir.jpg) |
| ![Membangun](docs/gambar/membangun.jpg) | ![Kereta](docs/gambar/kereta.jpg) |
| ![Perahu](docs/gambar/perahu.jpg) | ![Kapal pesiar](docs/gambar/kapal-pesiar.jpg) |
| ![Pindah negara](docs/gambar/pindah-negara.jpg) | ![Makanan](docs/gambar/makanan.jpg) |
| ![Main berdua](docs/gambar/main-berdua.jpg) | ![Countryball Academy](docs/gambar/academy.jpg) |
| ![Planetarium](docs/gambar/planetarium.jpg) | |

Gambar diambil di PC dengan mode yang meniru konsol.

## Mengambil proyek

Berkas besar (`.nsp` dan `.pck`) disimpan dengan [Git LFS](https://git-lfs.com). Pasang dulu, lalu:

```
git lfs install
git clone https://github.com/hafiz-ridha/countryball-world-build.git
```

## Memasang di Switch

1. Taruh `prod.keys` dari konsol Anda sendiri di folder ini. Berkas itu tidak ada di repo dan tidak boleh diunggah.
2. Jalankan `KEMAS NSP.bat`.
3. Pasang NSP yang dihasilkan lewat DBI.

NSP 3.4.0 yang sudah dikemas ada di repo ini, begitu juga bahannya di `bahan NSP`.

Jangan hapus folder `switch/godot` di kartu SD, karena simpanan dunia ada di situ. Petunjuk lengkap ada di [docs/INSTALASI.md](docs/INSTALASI.md), daftar tombol di [BACA DULU.txt](BACA%20DULU.txt).

## Dokumen

| Dokumen | Terbaru | Sebelumnya |
|---|---|---|
| PRD | [v2.6](docs/desain/Countryball_World_PRD_CONSOLIDATED_v2.6.md) | [v2.5](docs/desain/Countryball_World_PRD_CONSOLIDATED_v2.5.md), [v2.3](docs/desain/Countryball_World_PRD_CONSOLIDATED_v2.3.md) |
| GDD | [v1.6](docs/desain/Countryball_World_GDD_CONSOLIDATED_v1.6.md) | [v1.5](docs/desain/Countryball_World_GDD_CONSOLIDATED_v1.5.md) |
| TDD | [v1.7](docs/desain/Countryball_World_TDD_CONSOLIDATED_v1.7.md) | [v1.6](docs/desain/Countryball_World_TDD_CONSOLIDATED_v1.6.md) |

[Daftar perubahan](docs/PERUBAHAN.md) · [Sumber dan lisensi](docs/CREDITS.md)

## Yang belum

- Sambungan dua Switch (sejak 3.1.1) dan fitur 3.2.0, 3.3.0, dan 3.4.0 belum dicoba di Switch sungguhan.
- Dua Switch belum bisa tersambung langsung tanpa Wi-Fi (ad hoc).
- Warga, hewan, dan lalu lintas berjalan sendiri-sendiri di tiap Switch.
- Isi budaya belum diperiksa oleh orang dari tiap negara.
