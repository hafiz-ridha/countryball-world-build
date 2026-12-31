"""Programmes of the festival ground: python tools/make_programs.py
Each country has folk games and customs of its own. Kinds: hop (a jumping race),
dance, parade (all walk in a ring), beat (drums), serve (hand round food)."""
import json, os

P = {
 "ID": [("Lomba balap karung", "hop"), ("Pawai kemerdekaan", "parade"), ("Berbagi jajanan pasar", "serve")],
 "MY": [("Lumba lari dalam guni", "hop"), ("Pukul kompang", "beat"), ("Rumah terbuka: jamu tetamu", "serve")],
 "SA": [("Menjamu tamu dengan kopi Arab", "serve"), ("Tari Ardah bersama", "dance"), ("Pawai Hari Nasional", "parade")],
 "PS": [("Dabke bersama", "dance"), ("Berbagi hasil panen zaitun", "serve"), ("Lomba lompat karung", "hop")],
 "JP": [("Undokai: lomba lompat", "hop"), ("Bon Odori", "parade"), ("Tabuh taiko", "beat")],
 "KR": [("Ganggangsullae", "parade"), ("Berbagi hidangan Chuseok", "serve"), ("Tabuh janggu", "beat")],
 "SG": [("Zero Point: lompat karet", "hop"), ("Parade Hari Nasional", "parade"), ("Berbagi makanan hawker", "serve")],
 "TH": [("Ramwong bersama", "parade"), ("Lomba lompat karung", "hop"), ("Berbagi hidangan Songkran", "serve")],
 "CN": [("Tabuh genderang Imlek", "beat"), ("Pawai lampion", "parade"), ("Berbagi hidangan reuni", "serve")],
 "TR": [("Halay bersama", "dance"), ("Menyuguhkan hidangan Bayram", "serve"), ("Lomba lompat karung", "hop")],
 "AE": [("Al-Ayyala bersama", "dance"), ("Menjamu tamu di majlis", "serve"), ("Pawai Hari Nasional", "parade")],
 "EG": [("Pawai fanous", "parade"), ("Tabuh tabla", "beat"), ("Berbagi hidangan Idulfitri", "serve")],
 "MA": [("Menjamu tamu", "serve"), ("Tabuh bendir", "beat"), ("Ahidous bersama", "dance")],
 "ZA": [("Hentak gumboot", "beat"), ("Braai Hari Warisan", "serve"), ("Lomba lompat karung", "hop")],
 "GB": [("Sack race di pesta desa", "hop"), ("Menari mengitari maypole", "parade"), ("Jamuan teh sore", "serve")],
 "FR": [("Bal populaire", "dance"), ("Course en sac", "hop"), ("Berbagi hidangan kermesse", "serve")],
 "IT": [("Corsa nei sacchi", "hop"), ("Tarantella bersama", "dance"), ("Sagra: berbagi hidangan", "serve")],
 "CH": [("Pawai Alpabzug", "parade"), ("Sackhüpfen", "hop"), ("Makan bersama di alpen", "serve")],
 "US": [("Sack race di county fair", "hop"), ("Square dance", "dance"), ("Parade 4 Juli", "parade")],
 "CA": [("Parade Canada Day", "parade"), ("Sarapan bersama", "serve"), ("Square dance", "dance")],
 "MX": [("Carrera de costales", "hop"), ("Pesta mariachi", "dance"), ("Berbagi hidangan posada", "serve")],
 "BR": [("Corrida de saco", "hop"), ("Quadrilha Festa Junina", "dance"), ("Tabuh batucada", "beat")],
 "AR": [("Carrera de embolsados", "hop"), ("Chacarera bersama", "dance"), ("Berbagi hidangan peña", "serve")],
 "AU": [("Sack race", "hop"), ("Bush dance", "dance"), ("Sausage sizzle", "serve")],
 "NZ": [("Sack race", "hop"), ("Drum Pasifika", "beat"), ("Makan bersama", "serve")],
}
EN = {"Lomba balap karung": "Sack race", "Pawai kemerdekaan": "Independence parade", "Berbagi jajanan pasar": "Sharing market snacks", "Lumba lari dalam guni": "Gunny sack race",
 "Pukul kompang": "Kompang drumming", "Rumah terbuka: jamu tetamu": "Open house: serve the guests", "Menjamu tamu dengan kopi Arab": "Serving guests Arabic coffee", "Tari Ardah bersama": "Ardah together",
 "Pawai Hari Nasional": "National Day parade", "Dabke bersama": "Dabke together", "Berbagi hasil panen zaitun": "Sharing the olive harvest", "Lomba lompat karung": "Sack jumping race",
 "Undokai: lomba lompat": "Undokai: jumping race", "Bon Odori": "Bon Odori", "Tabuh taiko": "Taiko drumming", "Ganggangsullae": "Ganggangsullae", "Berbagi hidangan Chuseok": "Sharing Chuseok food",
 "Tabuh janggu": "Janggu drumming", "Zero Point: lompat karet": "Zero Point: rubber band jump", "Parade Hari Nasional": "National Day parade", "Berbagi makanan hawker": "Sharing hawker food",
 "Ramwong bersama": "Ramwong together", "Berbagi hidangan Songkran": "Sharing Songkran food", "Tabuh genderang Imlek": "New Year drums", "Pawai lampion": "Lantern parade", "Berbagi hidangan reuni": "Sharing the reunion dinner",
 "Halay bersama": "Halay together", "Menyuguhkan hidangan Bayram": "Serving Bayram treats", "Al-Ayyala bersama": "Al-Ayyala together", "Menjamu tamu di majlis": "Serving guests in the majlis",
 "Pawai fanous": "Fanous parade", "Tabuh tabla": "Tabla drumming", "Berbagi hidangan Idulfitri": "Sharing Eid treats", "Menjamu tamu": "Serving guests", "Tabuh bendir": "Bendir drumming", "Ahidous bersama": "Ahidous together",
 "Hentak gumboot": "Gumboot stomp", "Braai Hari Warisan": "Heritage Day braai", "Sack race di pesta desa": "Village fete sack race", "Menari mengitari maypole": "Dancing round the maypole", "Jamuan teh sore": "Afternoon tea",
 "Berbagi hidangan kermesse": "Sharing kermesse food", "Tarantella bersama": "Tarantella together", "Sagra: berbagi hidangan": "Sagra: sharing food", "Pawai Alpabzug": "Alpabzug parade", "Makan bersama di alpen": "Eating together in the Alps",
 "Sack race di county fair": "County fair sack race", "Parade 4 Juli": "Fourth of July parade", "Parade Canada Day": "Canada Day parade", "Sarapan bersama": "Community breakfast", "Pesta mariachi": "Mariachi party",
 "Berbagi hidangan posada": "Sharing posada food", "Quadrilha Festa Junina": "Festa Junina quadrilha", "Tabuh batucada": "Batucada drumming", "Chacarera bersama": "Chacarera together", "Berbagi hidangan peña": "Sharing peña food",
 "Drum Pasifika": "Pasifika drums", "Makan bersama": "Eating together"}

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
json.dump({k: [{"name": n, "how": h} for n, h in v] for k, v in P.items()},
          open(os.path.join(root, "data/living/programs.json"), "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)
path = os.path.join(root, "tools/lang_en.txt")
have = {line.split("=")[0] for line in open(path, encoding="utf8")}
with open(path, "a", encoding="utf8", newline="\n") as f:
    for k, v in EN.items():
        if k != v and k not in have:
            f.write(f"{k}={v}\n")
print(len(P), "countries")
