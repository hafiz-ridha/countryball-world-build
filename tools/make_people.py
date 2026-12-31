"""Faces for the residents, sport for all, and three more of them in the new districts."""
import json
F = {"indonesia": [("round","thick","none"),("sparkle","soft","blush"),("sleepy","none","freckles"),("big","curious","none"),("tall","soft","none")],
     "malaysia": [("round","soft","none"),("sparkle","none","blush"),("sleepy","thick","none"),("big","curious","blush"),("dot","curious","freckles")],
     "saudi_arabia": [("round","thick","none"),("sparkle","soft","blush"),("sleepy","thick","none"),("big","curious","blush"),("tall","soft","none")]}
def p(id, name, spawn, speed, look, things, likes, *lines):
    base = {"rest": 1, "chat": 2, "shop": 1, "visit": 1, "wander": 2, "nap": .5, "play": 1, "admire": 1, "wait": 1, "feed": 1, "sport": 1}
    base.update(likes)
    return {"id": id, "name": name, "spawn": spawn, "speed": speed, "eyes": look[0], "brows": look[1], "cheeks": look[2],
            "accessories": [{"type": t, "color": c} for t, c in things], "likes": base, "lines": list(lines)}
NEW = {
 "indonesia": [
  p("made", "Made", [-60, 0, -4.2], .6, ("wide","soft","none"), [("udeng","#f4f1ea"),("sash","#d9a441")], {"admire": 3}, "Om swastiastu! Aku Made.", "Taman di barat ini enak untuk sore-sore.", "Coba naik ayunan, aku yang jaga antrean."),
  p("rini", "Rini", [60, 0, -4.2], .75, ("glance","brave","freckles"), [("headband","#c8402f"),("medal","#d9a441")], {"sport": 5, "play": 2}, "Hai, aku Rini. Mau main bola?", "Gawang sebelah timur sering kemasukan!", "Setelah olahraga, minum air dulu."),
  p("pak_guru", "Pak Tono", [14, 0, -36.5], .5, ("dot","thick","none"), [("glasses","#22242a"),("necktie","#2f6fae")], {"visit": 3}, "Selamat datang. Saya Pak Tono, guru di sini.", "Papan peta bercerita tentang negeri kita.", "Indonesia punya lebih dari tujuh belas ribu pulau.")],
 "malaysia": [
  p("siti_m", "Kak Ros", [60, 0, -4.2], .6, ("wide","soft","blush"), [("rose_crown","#c8402f"),("sarong","#7a4fa0")], {"admire": 3}, "Hai! Saya Kak Ros.", "Bunga raya di halaman saya sedang mekar.", "Jom singgah, minum teh tarik."),
  p("wei_jie", "Wei Jie", [-60, 0, -4.2], .75, ("glance","brave","none"), [("headband","#f4f1ea"),("backpack","#2f6fae")], {"sport": 5, "play": 2}, "Saya Wei Jie. Jom main badminton!", "Smash saya masih perlu latihan.", "Badminton paling seru kalau ramai-ramai."),
  p("cikgu", "Cikgu Devi", [-14, 0, -36.5], .5, ("tall","soft","none"), [("glasses","#7a1f2b"),("scarf","#d9a441")], {"visit": 3}, "Selamat pagi, saya Cikgu Devi.", "Perpustakaan buka setiap hari.", "Tiang bendera di sekolah itu paling tinggi di sini.")],
 "saudi_arabia": [
  p("sara", "Sara", [-60, 0, -4.2], .6, ("wide","soft","freckles"), [("straw_hat","#e2c27a"),("garland","#e36a8a")], {"admire": 3}, "Ahlan! Aku Sara.", "Unta di taman itu ramah sekali.", "Mawar Taif wanginya sampai ke sini."),
  p("khalid", "Khalid", [60, 0, -4.2], .75, ("glance","brave","stripes"), [("cap","#3f7f6b"),("medal","#d9a441")], {"sport": 5, "play": 2}, "Aku Khalid. Ayo main bola!", "Lapangan ini baru, rumputnya empuk.", "Kalau capek, ada kedai jus di depan."),
  p("ustadh", "Pak Hamad", [16, 0, -36.5], .5, ("dot","thick","none"), [("ghutra","#e8d9b5"),("satchel","#6b4226")], {"visit": 3}, "Marhaban. Saya Hamad, dosen di kampus ini.", "Museum menyimpan cerita jalur kafilah.", "Di gurun, bintang terlihat sangat jelas.")]}
for c in NEW:
    path = "data/characters/%s_npcs.json" % c
    d = json.load(open(path, encoding="utf-8"))
    old = [n for n in d["npcs"] if n["id"] not in {x["id"] for x in NEW[c]}]
    for n, f in zip(old, F[c]):
        n["eyes"], n["brows"], n["cheeks"] = f
        n["likes"]["sport"] = 2 if n["likes"]["play"] >= 4 else .6
    d["npcs"] = old + NEW[c]
    json.dump(d, open(path, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
    path = "data/living/%s.json" % c
    d = json.load(open(path, encoding="utf-8"))
    for k, v in {"morning": 1.4, "afternoon": 1.8, "night": 0}.items():
        d["schedule"][k]["sport"] = v
    json.dump(d, open(path, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent="\t")
