"""Writes data/characters/avatars.json: ready-made looks. `accessories` hold
only names and colours, so that a save stays small."""
import json
C = {}
exec("""
K='#1d1d22';W='#f4f1ea';R='#c8402f';P='#e36a8a';G='#d9a441';T='#3f7f6b';B='#2f6fae';V='#7a4fa0';N='#6b4226'
""")
def a(id, name, eyes, brows, cheeks, *things):
    return {"id": id, "name": name, "eyes": eyes, "brows": brows, "cheeks": cheeks,
            "accessories": [{"type": t, "color": c} for t, c in things]}
sets = {
 "ID": [
  a("id_peci", "Pak Peci", "round", "soft", "none", ("peci", K), ("sarong", "#7a1f2b")),
  a("id_jawa", "Pangeran Jawa", "sleepy", "soft", "none", ("blangkon", N), ("sash", G)),
  a("id_bali", "Penari Bali", "sparkle", "curious", "blush", ("udeng", W), ("garland", "#f2c230"), ("flower", P)),
  a("id_petani", "Petani Sawah", "tall", "none", "freckles", ("caping", "#d9b86a"), ("basket", "#c99f5c")),
  a("id_angklung", "Pemusik Sunda", "big", "soft", "blush", ("headband", B), ("guitar", "#b5713a")),
  a("id_karnaval", "Peserta Karnaval", "wide", "curious", "stars" and "star", ("star_crown", G), ("umbul", R), ("cape", "#8c2f3d")),
  a("id_koki", "Koki Nasi Goreng", "round", "thick", "none", ("chef", W), ("apron", W), ("bandana", R)),
  a("id_layang", "Juara Layang-layang", "glance", "brave", "freckles", ("cap", R), ("kite", B)),
  a("id_pendaki", "Pendaki Gunung", "round", "brave", "none", ("explorer", "#8a6a42"), ("backpack", T), ("scarf", R)),
  a("id_penyelam", "Penyelam Karang", "big", "none", "none", ("goggles", B), ("ponytail", N), ("garland", "#46b3a5")),
  a("id_batik", "Pembatik", "sparkle", "shy", "blush", ("ponytail", K), ("sarong", N), ("flower", W)),
  a("id_suporter", "Suporter Garuda", "wide", "brave", "stripes", ("cap", W), ("scarf", R), ("balloon", R)),
 ],
 "MY": [
  a("my_tengkolok", "Datuk Tengkolok", "sleepy", "soft", "none", ("tengkolok", "#7a1f2b"), ("sash", G)),
  a("my_songkok", "Pak Songkok", "round", "thick", "none", ("peci", K), ("sarong", T)),
  a("my_wau", "Pemain Wau", "glance", "curious", "freckles", ("headband", V), ("kite", G)),
  a("my_kopi", "Barista Kopitiam", "tall", "soft", "none", ("apron", N), ("bowtie", R), ("tuft", K)),
  a("my_hutan", "Penjaga Hutan", "round", "brave", "none", ("explorer", T), ("satchel", "#8a6a42"), ("butterflies", "#f2a33c")),
  a("my_kota", "Arsitek Kota", "glance", "none", "none", ("helmet", "#f2c230"), ("vest", "#e4872e"), ("glasses", K)),
  a("my_raya", "Bunga Raya", "sparkle", "shy", "blush", ("rose_crown", R), ("garland", R), ("wings", P)),
  a("my_badminton", "Atlet Bulu Tangkis", "wide", "brave", "stripes", ("headband", W), ("medal", G)),
  a("my_nelayan", "Nelayan Pantai Timur", "sleepy", "none", "freckles", ("straw_hat", "#e2c27a"), ("basket", "#c99f5c"), ("bandana", B)),
  a("my_konser", "Bintang Kuala Lumpur", "big", "curious", "star", ("headphones", V), ("sunglasses", K), ("guitar", R)),
  a("my_penunggu", "Pelancong LRT", "dot", "soft", "none", ("cap", B), ("backpack", G)),
  a("my_pelita", "Pembawa Pelita", "tall", "soft", "blush", ("taqiyah", W), ("lantern", G), ("sarong", V)),
 ],
 "SA": [
  a("sa_ghutra", "Tuan Rumah Najd", "round", "thick", "none", ("ghutra", W)),
  a("sa_shemagh", "Penjelajah Gurun", "sleepy", "brave", "none", ("ghutra", R), ("satchel", N)),
  a("sa_taqiyah", "Pelajar Riyadh", "big", "soft", "none", ("taqiyah", W), ("glasses", K), ("satchel", B)),
  a("sa_taif", "Pemetik Mawar Taif", "sparkle", "shy", "blush", ("rose_crown", P), ("garland", P)),
  a("sa_kurma", "Petani Kurma", "tall", "none", "freckles", ("straw_hat", "#e2c27a"), ("apron", T)),
  a("sa_lentera", "Penjaga Lentera", "round", "soft", "none", ("ghutra", "#e8d9b5"), ("lantern", G)),
  a("sa_bintang", "Pengamat Bintang", "wide", "curious", "star", ("stars", "#f2c230"), ("scarf", B), ("beanie", V)),
  a("sa_selam", "Penyelam Laut Merah", "big", "none", "none", ("goggles", R), ("tuft", K)),
  a("sa_arkeolog", "Arkeolog AlUla", "glance", "brave", "none", ("explorer", "#8a6a42"), ("bandana", R), ("lantern", N)),
  a("sa_insinyur", "Insinyur Surya", "round", "brave", "none", ("helmet", W), ("vest", "#e4872e"), ("necktie", B)),
  a("sa_kopi", "Penyaji Qahwa", "sleepy", "soft", "blush", ("taqiyah", G), ("apron", N), ("bowtie", G)),
  a("sa_bola", "Suporter Hijau", "wide", "curious", "stripes", ("cap", T), ("scarf", T), ("balloon", T)),
 ],
 "all": [
  a("polos", "Polos", "round", "none", "none"),
  a("ceria", "Si Ceria", "sparkle", "soft", "blush", ("leaves", "#5f9f4a")),
  a("pemberani", "Si Pemberani", "round", "brave", "none", ("headband", R), ("medal", G)),
  a("pemalu", "Si Pemalu", "big", "shy", "blush", ("bow", P)),
  a("musim_dingin", "Musim Dingin", "round", "none", "blush", ("beanie", B), ("scarf", W)),
  a("pesta", "Ulang Tahun", "wide", "curious", "star", ("party_hat", V), ("balloon", P)),
  a("wisuda", "Wisudawan", "tall", "soft", "none", ("graduate", K), ("medal", G), ("glasses", K)),
  a("pantai", "Liburan Pantai", "glance", "none", "freckles", ("straw_hat", "#e2c27a"), ("sunglasses", K), ("garland", P)),
  a("dj", "DJ Malam", "sleepy", "none", "star", ("headphones", R), ("sunglasses", V)),
  a("tukang", "Tukang Bangunan", "round", "thick", "none", ("helmet", "#f2c230"), ("overalls", B)),
  a("berkebun", "Tukang Kebun", "tall", "soft", "freckles", ("straw_hat", "#d9b86a"), ("overalls", T), ("flower", "#f2c230")),
  a("koki", "Koki Kecil", "dot", "soft", "blush", ("chef", W), ("apron", P)),
  a("rocker", "Anak Band", "glance", "thick", "star", ("spikes", P), ("bandana", K)),
  a("kribo", "Si Kribo", "big", "curious", "none", ("curls", "#3a2a20"), ("glasses", R)),
  a("jambul", "Si Jambul", "dot", "curious", "freckles", ("tuft", "#e4872e"), ("bowtie", B)),
  a("kuncir", "Si Kuncir", "sparkle", "none", "blush", ("ponytail", N), ("bandana", P)),
  a("raja", "Raja Mainan", "sleepy", "thick", "none", ("star_crown", G), ("sash", R)),
  a("kupu", "Sahabat Kupu-kupu", "sparkle", "soft", "none", ("butterflies", V), ("rose_crown", "#f2c230")),
  a("hujan", "Hari Hujan", "round", "shy", "none", ("payung", G), ("overalls", "#f2c230")),
  a("bintang", "Penidur Bintang", "sleepy", "none", "blush", ("stars", "#f2c230"), ("beanie", V)),
 ],
}
json.dump(sets, open("data/characters/avatars.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
print({k: len(v) for k, v in sets.items()})
