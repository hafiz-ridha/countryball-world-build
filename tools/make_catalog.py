"""Writes data/architecture/<country>.json: the items of version 1 (kept in
tools/source, same ids, so that old worlds still open) sorted into the new
categories, and the town collection. Run from the project folder."""
import json

CATEGORIES = [("homes", "Rumah"), ("shops", "Toko"), ("hotels", "Hotel"), ("offices", "Kantor"), ("public", "Layanan Umum"),
    ("schools", "Sekolah"), ("health", "Kesehatan"), ("sports", "Olahraga & Bermain"), ("tourism", "Wisata"), ("industry", "Industri & Tani"),
    ("transport", "Transportasi"), ("utility", "Utilitas"), ("road", "Jalan"), ("nature", "Alam"), ("decor", "Dekorasi")]
OLD = {"ruko": "shops", "warung": "shops", "market_stall": "shops", "gedung_modern": "offices", "street_lamp": "utility",
    "bench": "decor", "bamboo_fence": "decor", "fountain": "decor", "stage": "tourism", "shophouse": "shops", "mamak": "shops",
    "colonial": "tourism", "office_tower": "offices", "wakaf": "decor", "pentas": "tourism", "wau": "decor",
    "qasr": "tourism", "mud_tower": "tourism", "masjid_najdi": "public", "office_sa": "offices", "dukkan": "shops",
    "bait_shaar": "tourism", "majlis": "decor", "arena": "tourism", "well": "decor", "palm_fence": "decor"}
OLD_BY = {"house": "homes", "infra": "utility", "furniture": "decor"}
OLD_FUN = {"bench": "sit", "stage": "stage", "pentas": "stage", "arena": "stage", "majlis": "sit", "wakaf": "sit"}
ROOFS = {"id": ["#b5532f", "#8c3f2a", "#5b4636", "#3f6f8c"], "my": ["#8c3b34", "#3f6f6a", "#5a5f66", "#a8683a"], "sa": ["#c49a62", "#b07a48", "#e0cfa8", "#8f9a8a"]}
BRIGHT = ["#c8402f", "#2f6fae", "#3f8f5b", "#d9a441"]
METAL = ["#33363b", "#3f6f6a", "#7a4a2a", "#c8402f"]
R, B, M, G = "roof", BRIGHT, METAL, ["#4f9a45", "#3f7f3a", "#7fae4a"]

# kind, category, footprint, colours, more
TOWN = [
    ("small_house", "homes", 6, 6, R, "Rumah Kecil", {"activity": "visit", "shelter": True, "light": [-1.2, 2.2, 1.6]}),
    ("family_house", "homes", 8, 8, R, "Rumah Keluarga", {"activity": "visit", "shelter": True, "light": [-2.6, 2.4, 2.4]}),
    ("terrace_row", "homes", 12, 8, R, "Rumah Deret", {"activity": "visit", "shelter": True, "light": [0, 2.6, 3.0]}),
    ("modern_villa", "homes", 10, 10, R, "Vila Modern", {"activity": "visit"}),
    ("walkup", "homes", 10, 8, R, "Rumah Susun", {"activity": "visit"}),
    ("tower_flats", "homes", 10, 12, R, "Menara Apartemen", {"activity": "visit"}),
    ("farmhouse", "homes", 10, 8, R, "Rumah Petani", {"activity": "visit", "shelter": True}),
    ("minimarket", "shops", 8, 6, B, "Minimarket", {"activity": "shop", "light": [0, 2.6, 2.8]}),
    ("restaurant", "shops", 8, 8, R, "Restoran", {"activity": "shop", "shelter": True, "light": [0, 2.8, 2.4]}),
    ("cafe", "shops", 6, 6, R, "Kafe", {"activity": "shop", "light": [0, 2.6, 2.6]}),
    ("bakery", "shops", 6, 6, R, "Toko Roti", {"activity": "shop", "light": [0, 2.4, 2.6]}),
    ("bookshop", "shops", 6, 6, B, "Toko Buku", {"activity": "shop"}),
    ("toyshop", "shops", 6, 6, B, "Toko Mainan", {"activity": "shop", "light": [0, 2.6, 2.4]}),
    ("ice_cream", "shops", 4, 4, B, "Kedai Es Krim", {"activity": "shop", "fun": "treat"}),
    ("market_hall", "shops", 14, 10, R, "Pasar", {"activity": "market", "shelter": True, "light": [0, 3.2, 3.6]}),
    ("mall", "shops", 18, 14, R, "Mal", {"activity": "shop", "light": [0, 3.0, 6.0]}),
    ("hotel", "hotels", 12, 10, R, "Hotel", {"activity": "visit", "light": [0, 3.0, 4.8]}),
    ("inn", "hotels", 10, 10, R, "Penginapan", {"activity": "visit", "shelter": True}),
    ("office_mid", "offices", 10, 10, R, "Kantor", {}),
    ("office_glass", "offices", 10, 12, ["#3f6f8c", "#6d6a66", "#3f7f6b"], "Menara Kaca", {}),
    ("clothing_shop", "shops", 8, 6, B, "Toko Baju", {"activity": "shop", "fun": "dress", "light": [0, 2.6, 2.6]}),
    ("mosque", "public", 14, 14, ["#3f8fa8", "#3f8f5b", "#d9a441", "#8a8f94"], "Masjid", {"fun": "pray"}),
    ("bank", "offices", 8, 8, R, "Bank", {"activity": "visit"}),
    ("city_hall", "public", 14, 10, R, "Balai Kota", {"activity": "visit", "light": [0, 3.0, 4.6]}),
    ("community_hall", "public", 14, 12, R, "Balai Warga", {"activity": "rest", "shelter": True}),
    ("post_office", "public", 8, 6, R, "Kantor Pos", {"activity": "visit"}),
    ("fire_station", "public", 12, 8, B, "Pemadam Kebakaran", {}),
    ("police_post", "public", 8, 6, R, "Pos Polisi", {"light": [0, 2.8, 2.8]}),
    ("library", "public", 10, 8, R, "Perpustakaan", {"activity": "visit"}),
    ("school", "schools", 16, 12, R, "Sekolah", {"activity": "visit"}),
    ("kindergarten", "schools", 10, 8, B, "Taman Kanak-kanak", {"activity": "visit"}),
    ("university", "schools", 20, 14, R, "Universitas", {"activity": "visit"}),
    ("clinic", "health", 8, 8, R, "Klinik", {"activity": "visit", "light": [0, 2.6, 3.2]}),
    ("hospital", "health", 16, 12, R, "Rumah Sakit", {"activity": "visit", "light": [0, 3.0, 5.4]}),
    ("stadium", "sports", 20, 16, R, "Stadion Mini", {}),
    ("sports_hall", "sports", 14, 10, R, "Gelanggang Olahraga", {"activity": "visit"}),
    ("pool", "sports", 12, 10, B, "Kolam Renang", {"fun": "swim"}),
    ("football_pitch", "sports", 16, 10, G, "Lapangan Bola", {"activity": "sport", "fun": "ball"}),
    ("basket_court", "sports", 12, 8, B, "Lapangan Basket", {"activity": "sport", "fun": "ball"}),
    ("badminton_court", "sports", 8, 6, ["#3f8f5b", "#2f6fae", "#c8402f"], "Lapangan Bulu Tangkis", {"activity": "sport", "fun": "ball"}),
    ("playground", "sports", 8, 6, B, "Taman Bermain", {"activity": "sport", "fun": "slide"}),
    ("museum", "tourism", 14, 12, R, "Museum", {"activity": "visit"}),
    ("cinema", "tourism", 10, 10, B, "Bioskop", {"activity": "visit", "light": [0, 3.4, 4.6]}),
    ("ferris_wheel", "tourism", 12, 4, B, "Bianglala", {"activity": "admire"}),
    ("observatory", "tourism", 6, 8, R, "Observatorium", {"activity": "admire", "fun": "look"}),
    ("lighthouse", "tourism", 4, 6, B, "Mercusuar", {"activity": "admire", "light": [0, 10.5, 0]}),
    ("fishing_pond", "tourism", 8, 8, ["#6b5a45"], "Kolam Pancing", {"activity": "admire", "fun": "fish"}),
    ("picnic_garden", "tourism", 8, 8, B, "Taman Piknik", {"activity": "rest", "fun": "picnic"}),
    ("factory", "industry", 14, 10, R, "Pabrik", {}),
    ("warehouse", "industry", 12, 8, B, "Gudang", {}),
    ("workshop", "industry", 8, 8, R, "Bengkel", {}),
    ("recycling", "industry", 12, 8, ["#3f8f5b"], "Daur Ulang", {}),
    ("bus_terminal", "transport", 14, 10, R, "Terminal Bus", {"activity": "wait", "shelter": True, "spot": [2, 3]}),
    ("taxi_stand", "transport", 6, 4, B, "Pangkalan Taksi", {"activity": "wait", "shelter": True, "spot": [0, 0.8]}),
    ("ferry_terminal", "transport", 10, 8, R, "Terminal Feri", {"activity": "visit"}),
    ("charging", "transport", 8, 6, B, "Pengisian Listrik", {}),
    ("solar_field", "utility", 8, 6, ["#2b3f66"], "Panel Surya", {}),
    ("wind_turbine", "utility", 4, 4, ["#f4f1ea"], "Kincir Angin", {"activity": "admire"}),
    ("water_tower", "utility", 4, 4, B, "Menara Air", {}),
]
TOWN += [
    ("mixed_use", "homes", 12, 10, R, "Rumah Toko Bertingkat", {"activity": "visit", "light": [0, 2.8, 4.4]}),
    ("courtyard_flats", "homes", 14, 12, R, "Apartemen Taman", {"activity": "visit"}),
    ("supermarket", "shops", 16, 12, B, "Supermarket", {"activity": "shop", "light": [0, 3.0, 4.4]}),
    ("pharmacy", "shops", 6, 6, R, "Apotek", {"activity": "shop", "light": [0, 2.6, 2.4]}),
    ("florist", "shops", 6, 6, R, "Toko Bunga", {"activity": "shop"}),
    ("hostel", "hotels", 10, 8, R, "Hostel", {"activity": "visit"}),
    ("resort", "hotels", 18, 14, R, "Resor", {"activity": "rest", "fun": "swim"}),
    ("theatre", "tourism", 14, 12, R, "Teater", {"activity": "visit", "light": [0, 3.2, 5.0]}),
    ("aquarium", "tourism", 14, 10, B, "Akuarium", {"activity": "visit", "light": [0, 3.0, 3.6]}),
    ("zoo_gate", "tourism", 12, 4, R, "Gerbang Kebun Binatang", {"activity": "admire"}),
    ("carousel", "sports", 8, 8, B, "Komidi Putar", {"activity": "admire", "light": [0, 3.0, 3.4]}),
    ("coaster", "sports", 18, 12, B, "Kereta Luncur", {"activity": "admire"}),
    ("tennis_court", "sports", 12, 8, ["#c96f45", "#3f7fbf", "#5f9f6a"], "Lapangan Tenis", {"activity": "sport", "fun": "ball"}),
    ("skate_park", "sports", 12, 8, ["#8fa3ad", "#c98f6a", "#7a8f9a"], "Taman Skate", {"activity": "sport"}),
    ("greenhouse", "industry", 10, 8, ["#f4f1ea", "#3f6f5a"], "Rumah Kaca", {"activity": "visit"}),
    ("farm_field", "industry", 12, 10, ["#d9b84a", "#5fa044", "#c9a45a"], "Ladang", {"activity": "admire"}),
    ("power_station", "utility", 14, 10, R, "Gardu Induk", {}),
    ("petrol", "transport", 12, 10, B, "Pom Bensin", {"light": [0, 3.6, 1.6]}),
    ("train_depot", "transport", 12, 14, R, "Depo Kereta", {}),
    ("airport_terminal", "transport", 20, 12, ["#dfe6e8", "#3f6f8c", "#c98f6a"], "Terminal Bandara", {"airport": True, "activity": "visit", "light": [0, 3.4, 4.6]}),
]
TILE = {"placement": "grid", "grid": 4, "grid_offset": [0, 2]}
STONES = ["#b5afa2", "#c9a07a", "#8f8a80"]
RING = [[x, z] for x in (-1, 0, 1) for z in (-1, 0, 1) if x or z]
INFRA = [
    ("rail_curve", "transport", 6, 6, ["#ffffff"], "Rel Belok", {"placement": "grid", "layer": "road", "rail": True, "bend": True}),
    ("camping", "tourism", 12, 10, B, "Area Berkemah", {"placement": "grid", "layer": "structure", "activity": "rest", "fun": "camp", "light": [0, 1.4, 1.2]}),
    ("night_market", "shops", 14, 10, B, "Pasar Malam", {"placement": "grid", "layer": "structure", "activity": "market", "fun": "treat", "light": [0, 3.0, 0.6]}),
    ("festival_ground", "tourism", 16, 12, B, "Lapangan Festival", {"placement": "grid", "layer": "structure", "activity": "market", "fun": "festival", "light": [0, 3.6, -1.6]}),
    ("roundabout", "road", 12, 12, ["#55585d", "#6b6259"], "Bundaran", dict(TILE, layer="road", tile="ring", tiles=RING)),
    ("road_bridge", "road", 4, 28, ["#3f6f8c", "#c8402f", "#8a8f94", "#3f7f6a"], "Jembatan Jalan", dict(TILE, layer="bridge", tile="avenue", tiles=[[0, z] for z in range(-3, 4)],
        rise=[3.4, 4, 14], clear=8, closed=[[0, -9, 4, 10], [0, 9, 4, 10]], ramps=[[0, 1.51, 9.0, 4, 0.4, 10.56, 18.78], [0, 1.51, -9.0, 4, 0.4, 10.56, -18.78]])),
    ("road_tunnel", "road", 8, 12, STONES, "Terowongan", dict(TILE, layer="structure", tile="avenue", tiles=[[0, -1], [0, 0], [0, 1]])),
    ("canal", "nature", 4, 4, STONES, "Kanal", dict(TILE, layer="water", canal=True, paint=True, closed=[[0, 0, 4, 4]])),
    ("footbridge", "road", 2, 8, ["#c8402f", "#8a5a36", "#5f7f6a"], "Jembatan Kecil", {"placement": "grid", "layer": "overhead"}),
    ("runway", "transport", 8, 16, ["#5a5e63"], "Landasan Pacu", dict(TILE, grid_offset=[0, 0], layer="road", runway=True, closed=[[0, 0, 8, 16]])),
    ("helipad", "transport", 6, 6, ["#d9a441", "#c8402f"], "Landasan Helikopter", {"fun": "fly", "placement": "grid", "layer": "structure"}),
    ("control_tower", "transport", 4, 4, ["#3f6f8c", "#c8402f", "#3f7f6a"], "Menara Pengawas", {"placement": "grid", "layer": "structure"}),
    ("hangar", "transport", 12, 10, ["#8a9aa3", "#c98f6a", "#5f8f7a"], "Hanggar", {"placement": "grid", "layer": "structure"}),
    ("parked_plane", "transport", 10, 12, ["#2f6fae", "#c8402f"], "Pesawat Parkir", {"fun": "pilot", "placement": "grid", "layer": "structure", "activity": "admire"}),
    ("windsock", "transport", 2, 1, ["#e8742f"], "Kantong Angin", {"layer": "prop"}),
    ("zebra_lights", "road", 0.6, 0.6, ["#f4f1ea"], "Lampu Penyeberangan", {"layer": "prop", "on_road": True}),
    ("toll_gate", "road", 8, 4, B, "Gerbang Tol", dict(TILE, layer="overhead", grid_offset=[0, 2])),
    ("subway_entrance", "transport", 4, 6, ["#2f6fae", "#3f8f5b", "#c8402f"], "Pintu Kereta Bawah Tanah", {"placement": "grid", "layer": "structure", "activity": "wait"}),
    ("jetty", "transport", 3, 8, ["#2f6fae", "#c8402f"], "Dermaga Kayu", {"placement": "grid", "layer": "structure"}),
]
PROPS = [
    ("trampoline", "sports", 3, 3, B, "Trampolin", {"fun": "bounce"}),
    ("kite_stand", "sports", 2, 1.2, B, "Pondok Layang-layang", {"fun": "kite"}),
    ("race_gate", "sports", 5.4, 1, B, "Gerbang Balap Sepeda", {"fun": "race"}),
    ("garden_plot", "industry", 4, 4, ["#7a5236"], "Petak Kebun", {"fun": "garden", "placement": "grid"}),
    ("clean_kit", "nature", 2.2, 1.2, ["#3f8f5b", "#2f6fae"], "Pos Bersih Pantai", {"fun": "clean"}),
    ("firework_box", "decor", 1.5, 1, ["#c8402f", "#2f6fae"], "Kotak Kembang Api", {"fun": "fireworks"}),
    ("plaza", "road", 4, 4, ["#cfc4ad", "#b8b2a6", "#c98f6a"], "Pelataran", {"layer": "pavement", "paint": True, "placement": "grid"}),
    ("walk_long", "road", 4, 2, ["#cfc4ad", "#b8b2a6", "#c98f6a"], "Trotoar Panjang", {"layer": "pavement", "paint": True, "placement": "grid"}),
    ("twin_lamp", "utility", 1.9, 0.5, M, "Lampu Ganda", {}),
    ("solar_lamp", "utility", 1, 1.8, M, "Lampu Surya", {}),
    ("power_pole", "utility", 1.8, 0.5, ["#7a5a3a"], "Tiang Listrik", {}),
    ("transformer", "utility", 1.6, 1.2, ["#5f7f6a", "#6d6a66"], "Gardu Listrik", {}),
    ("water_tank", "utility", 1.2, 1.2, ["#2f6fae", "#d98a2f"], "Tangki Air", {}),
    ("hydrant", "utility", 0.6, 0.6, ["#c8402f", "#d9a441"], "Hidran", {}),
    ("trash_bins", "utility", 1.6, 0.6, ["#5a9e58"], "Tempat Sampah", {"bin": True}),
    ("traffic_cone", "road", 0.6, 0.6, ["#e8742f"], "Kerucut Jalan", {"on_road": True}),
    ("barrier", "road", 2.2, 0.6, ["#c8402f", "#d9a441"], "Pembatas", {"on_road": True}),
    ("bollards", "road", 1.9, 0.3, M, "Tiang Pembatas", {"on_road": True}),
    ("signpost", "road", 2.2, 0.3, B, "Papan Arah", {"on_road": True}),
    ("roadwork_barrier", "road", 3, 0.7, ["#e8742f", "#c8402f"], "Palang Perbaikan Jalan", {"on_road": True, "light": [0, 1.3, 0]}),
    ("roadwork_sign", "road", 1.1, 0.7, ["#f0b429"], "Rambu Perbaikan Jalan", {"on_road": True}),
    ("roadwork_arrow", "road", 1.9, 0.9, ["#f0b429"], "Papan Panah Jalan", {"on_road": True}),
    ("roadwork_hole", "road", 2.4, 2.4, ["#e8742f"], "Galian Jalan", {"on_road": True}),
    ("bike_rack", "transport", 2, 1.6, ["#8a8f94"], "Parkir Sepeda", {}),
    ("mailbox", "decor", 0.8, 0.8, ["#c8402f", "#2f6fae", "#3f8f5b"], "Kotak Pos", {}),
    ("billboard", "decor", 3.6, 0.4, B, "Papan Iklan", {}),
    ("post_clock", "decor", 0.9, 0.5, M, "Jam Taman", {"activity": "admire"}),
    ("phone_booth", "decor", 1.2, 1.2, ["#c8402f", "#2f6fae"], "Telepon Umum", {}),
    ("vending", "decor", 1, 0.9, B, "Mesin Minuman", {"fun": "treat"}),
    ("food_cart", "shops", 2.2, 1.6, B, "Gerobak Jajanan", {"activity": "shop", "fun": "treat"}),
    ("planter", "nature", 1.8, 0.8, ["#a9654a", "#8a8f94", "#f4f1ea"], "Pot Panjang", {"activity": "admire"}),
    ("hedge", "nature", 2.1, 0.7, G, "Pagar Tanaman", {}),
    ("topiary", "nature", 1.1, 1.1, G, "Pohon Hias", {}),
    ("flower_pots", "nature", 1.6, 0.7, ["#a9654a", "#2f6fae", "#f4f1ea"], "Pot Bunga", {"activity": "admire"}),
    ("flower_arch", "nature", 2.6, 0.8, ["#e36a8a", "#f4f1ea", "#d9a441"], "Gerbang Bunga", {"activity": "admire"}),
    ("picnic_table", "decor", 1.9, 1.9, B, "Meja Piknik", {"activity": "rest", "fun": "picnic"}),
    ("parasol_table", "decor", 2.1, 2.1, B, "Meja Payung", {"activity": "rest", "fun": "picnic"}),
    ("swing", "sports", 2.4, 1.4, B, "Ayunan", {"fun": "swing"}),
    ("slide", "sports", 1, 2.8, B, "Perosotan", {"fun": "slide"}),
    ("see_saw", "sports", 2.9, 0.8, B, "Jungkat-jungkit", {"fun": "seesaw"}),
    ("sand_pit", "sports", 2.6, 2.6, B, "Bak Pasir", {"activity": "admire"}),
    ("globe_statue", "decor", 1.9, 1.5, ["#2f6fae", "#d9a441"], "Patung Globe", {"activity": "admire", "fun": "look"}),
    ("white_fence", "decor", 2, 0.24, ["#f4f1ea", "#8a5a36", "#3f6f6a"], "Pagar Kayu", {}),
    ("map_board", "tourism", 2.1, 0.8, B, "Papan Informasi", {"activity": "admire", "fun": "board"}),
    ("bird_bath", "decor", 1.2, 1.2, ["#d9a441", "#2f6fae"], "Tempat Mandi Burung", {"activity": "admire"}),
    ("balloons", "decor", 1.7, 1.5, ["#c8402f"], "Balon", {"activity": "admire"}),
]
LOCAL = {
    "indonesia": [("rumah_panggung", "homes", 10, 10, ["#8c3f2a", "#5b4636", "#3f6f6a"], "Panggung Bugis", {"activity": "visit", "shelter": True}),
        ("honai", "homes", 10, 8, ["#b8935a", "#9a7a48"], "Honai", {"activity": "visit"}),
        ("rumah_betawi", "homes", 10, 8, ["#b5532f", "#3f7f5b", "#8c3f2a"], "Rumah Betawi", {"activity": "visit", "shelter": True}),
        ("masjid_tumpang", "public", 12, 14, ["#8c3f2a", "#3f6f5a", "#5b4636"], "Masjid Atap Tumpang", {"fun": "pray"}),
        ("rumah_makan", "shops", 10, 10, ["#8c3f2a", "#3f3a36"], "Rumah Padang", {"activity": "shop", "shelter": True, "light": [0, 2.8, 3.0]}),
        ("gapura", "tourism", 6, 2, ["#b5653f", "#8f8a80"], "Gapura", {"activity": "admire", "layer": "structure"}),
        ("penjor", "decor", 0.8, 0.8, ["#e6cf6a", "#c8d06a"], "Penjor", {"activity": "admire"}),
        ("bedug", "decor", 1.8, 1.4, ["#8a5a36", "#c8402f"], "Bedug", {"activity": "admire", "fun": "drum"}),
        ("gong", "decor", 2.2, 0.9, ["#7a4a2a", "#c8402f"], "Gong", {"activity": "admire", "fun": "drum"}),
        ("kain_batik", "decor", 2.2, 0.3, ["#8a4f2a", "#2f4f7a", "#7a2f3a"], "Kain Batik", {"activity": "admire"})],
    "malaysia": [("rumah_panjang", "homes", 18, 10, ["#8a5a36", "#6b5a45"], "Rumah Panjang", {"activity": "visit", "shelter": True}),
        ("rumah_melaka", "homes", 10, 10, ["#8c3b34", "#3f6f6a", "#a8683a"], "Rumah Melaka", {"activity": "visit", "shelter": True}),
        ("banglo", "homes", 10, 8, ["#5a5f66", "#8c3b34"], "Banglo Tanah Tinggi", {"activity": "visit"}),
        ("masjid_kubah", "public", 12, 14, ["#3f8fa8", "#d9a441", "#3f8f5b"], "Masjid Kubah", {"fun": "pray"}),
        ("hawker", "shops", 14, 12, ["#c8402f", "#3f8f5b", "#d9a441"], "Pusat Penjaja", {"activity": "market", "shelter": True, "light": [0, 3.0, 3.6]}),
        ("gasing", "decor", 1.9, 1.9, ["#7a4a2a", "#c8402f", "#2f6fae"], "Gasing Raksasa", {"activity": "admire"}),
        ("pelita", "decor", 2.1, 0.4, ["#c8402f", "#d9a441"], "Pelita Buluh", {"activity": "admire"}),
        ("bunga_manggar", "decor", 1.8, 1.8, ["#d9a441", "#e36a8a"], "Bunga Manggar", {"activity": "admire"}),
        ("kain_batik", "decor", 2.2, 0.3, ["#3f8f9a", "#7a4fa0", "#e36a8a"], "Kain Batik", {"activity": "admire"}),
        ("gong", "decor", 2.2, 0.9, ["#7a1f2b", "#7a4a2a"], "Gong", {"activity": "admire", "fun": "drum"})],
    "saudi_arabia": [("rumah_asir", "homes", 8, 8, ["#2f6fae", "#c8402f", "#3f8f5b"], "Rumah Asir", {"activity": "visit"}),
        ("rumah_halaman", "homes", 12, 12, ["#8a6238", "#2f7d8f"], "Rumah Berhalaman", {"activity": "visit"}),
        ("rumah_taif", "homes", 10, 8, ["#7a5a3a", "#3f6f6a", "#2f6fae"], "Rumah Taif", {"activity": "visit"}),
        ("souq_beratap", "shops", 14, 8, ["#c8402f", "#2f6fae", "#d9a441"], "Souq Beratap", {"activity": "market", "shelter": True, "light": [0, 3.0, 2.0]}),
        ("toko_parfum", "shops", 6, 6, ["#7a4fa0", "#c8402f"], "Toko Parfum", {"activity": "shop"}),
        ("unta", "decor", 3.2, 1.4, ["#c9a26a", "#e0cfa8"], "Patung Unta", {"activity": "admire"}),
        ("gerbang_najdi", "tourism", 6, 2, ["#c49a62", "#b07a48"], "Gerbang Najdi", {"activity": "admire", "layer": "structure"}),
        ("fanous", "decor", 1, 1, ["#7a4fa0", "#2f6fae", "#3f8f5b"], "Fanous Besar", {"activity": "admire"}),
        ("permadani", "decor", 2.4, 1.6, ["#a83232", "#2f4f7a"], "Permadani", {"activity": "rest"}),
        ("tempat_elang", "decor", 0.8, 0.9, ["#3f7f5b", "#7a4a2a"], "Tenggeran Elang", {"activity": "admire"})],
}
NAMES = {"malaysia": {"restaurant": "Restoran", "bus_terminal": "Hentian Bas", "taxi_stand": "Hentian Teksi", "community_hall": "Dewan Orang Ramai",
        "kindergarten": "Tadika", "clinic": "Klinik", "police_post": "Balai Polis", "fire_station": "Balai Bomba", "post_office": "Pejabat Pos"},
    "saudi_arabia": {"restaurant": "Restoran Kabsa", "cafe": "Kedai Qahwa", "farmhouse": "Rumah Kebun Kurma"}}
TRADITIONAL = {"joglo", "limasan", "rumah_gadang", "tongkonan", "rumah_bali", "rumah_kampung", "rumah_negeri", "rumah_najdi", "rumah_tani", "qasr",
    "rumah_hijazi", "masjid_najdi", "mud_tower"}

PAINT = ["#e9e5da", "#c8402f", "#2f6fae", "#f2c230", "#3f8f5b", "#7a4fa0", "#e36a8a", "#2a2c32"]
CAR = [1.7, 3.2]
DRIVE = {
    "indonesia": [("drive_taxi", "Taksi", CAR, 11, [-0.02, 0.95, 0.1], [0, 0, 0.85]), ("drive_car", "Mobil", CAR, 11, [-0.02, 0.95, 0.1], [0, 0, 0.85]), ("drive_motorcycle", "Sepeda Motor", [0.9, 2.1], 12, [0, 0.72, 0.1], [0, 0.05, 0.6]),
        ("drive_bajaj", "Bajaj", [1.4, 2.5], 8, [0, 0.62, -0.1], [0, 0, 0.7]), ("drive_truck", "Truk Kecil", [1.8, 3.3], 9, [0, 1.3, -0.8], [0, -0.3, 1.5])],
    "malaysia": [("drive_car", "Kereta", CAR, 11, [-0.02, 0.95, 0.1], [0, 0, 0.85]), ("drive_motorcycle", "Motosikal", [0.9, 2.1], 12, [0, 0.72, 0.1], [0, 0.05, 0.6]),
        ("drive_teksi", "Teksi", CAR, 10, [0, 1.0, 0.4], [0, 0, 0.7]), ("drive_truck", "Lori Kecil", [1.8, 3.3], 9, [0, 1.3, -0.8], [0, -0.3, 1.5])],
    "saudi_arabia": [("drive_taxi", "Taksi", CAR, 11, [-0.02, 0.95, 0.1], [0, 0, 0.85]), ("drive_car", "Mobil", CAR, 11, [-0.02, 0.95, 0.1], [0, 0, 0.85]), ("drive_suv", "Mobil Gurun", [1.7, 3.2], 12, [0, 1.35, 0.1], [0, 0, 0.8]),
        ("drive_pickup", "Pikap", [1.7, 3.2], 10, [0, 1.3, -0.3], [0, -0.4, 1.3]), ("drive_motorcycle", "Sepeda Motor", [0.9, 2.1], 12, [0, 0.72, 0.1], [0, 0.05, 0.6])],
}

EVERYWHERE = [("drive_bicycle", "Sepeda", [0.7, 1.9], 8, [0, 0.88, 0.24], [0, 0.1, 0.55]), ("drive_bus", "Bus", [1.9, 5.6], 9, [0, 2.2, -1.5], [0, 0, 1.3])]
CROSSING = {"id": "rail_crossing", "name": "Perlintasan Kereta", "category": "road", "placement": "grid", "layer": "road", "model": "rail_crossing", "footprint": [4, 4],
    "colors": ["#55585d", "#6b6259"], "grid": 4, "grid_offset": [0, 2], "tile": "railway", "rail": True, "style": "umum"}

for country, short in (("indonesia", "id"), ("malaysia", "my"), ("saudi_arabia", "sa")):
    items = json.load(open("tools/source/%s.json" % country, encoding="utf-8"))["items"]
    for item in items:
        item["category"] = OLD.get(item["id"], OLD_BY.get(item["category"], item["category"]))
        if item["id"] in OLD_FUN:
            item["fun"] = OLD_FUN[item["id"]]
        if item["id"] == "masjid_najdi":
            item["fun"] = "pray"
        item["style"] = "tradisional" if item["id"] in TRADITIONAL else "umum"
    have = {i["id"] for i in items}
    def add(kind, category, w, d, colors, name, more, model, layer, style):
        assert kind not in have, kind
        have.add(kind)
        item = {"id": kind, "name": NAMES.get(country, {}).get(kind, name), "category": category, "placement": "grid" if layer == "structure" else "free",
                "layer": layer, "model": model, "footprint": [w, d], "colors": ROOFS[short] if colors == R else colors, "style": style}
        item.update(more)
        items.append(item)
    local = {i[0] for i in LOCAL[country]}
    for kind, category, w, d, colors, name, more in LOCAL[country]:
        add(kind, category, w, d, colors, name, more, kind, "structure" if w >= 6 else "prop", "tradisional")
    for kind, category, w, d, colors, name, more in TOWN:
        if short == "sa" and kind in ("lighthouse", "ferry_terminal"):
            continue  # its world lies inland
        if kind == "mosque":
            continue  # these three have one of their own
        add(kind, category, w, d, colors, name, more, "%s_%s" % (short, kind), "structure", "modern")
    for kind, category, w, d, colors, name, more in PROPS:
        add(kind, category, w, d, colors, name, more, kind, "prop", "umum")
    for kind, category, w, d, colors, name, more in INFRA:
        more = dict(more)
        add(kind, category, w, d, colors, name, more, kind, more.pop("layer"), "umum")
    # Track on the ground with its station and gates, for every country.
    base = {i["id"]: i for i in json.load(open("tools/source/indonesia.json", encoding="utf-8"))["items"]}
    for item in [base["station"], base["rail"], CROSSING]:
        if item["id"] not in have:
            item = dict(item, style="umum", category="road" if item is CROSSING else "transport"); have.add(item["id"]); items.append(item)
    for kind, name, size, speed, seat, second in DRIVE[country] + EVERYWHERE:
        add(kind, "transport", size[0], size[1], PAINT, name, {"drive": {"speed": speed, "width": round(size[0] - 0.2, 2), "length": round(size[1] - 0.2, 2),
                "seat": seat, "second": second, **({"bell": True} if kind == "drive_bicycle" else {})}}, kind, "prop", "umum")
    for item in items:
        area = item["footprint"][0] * item["footprint"][1]
        item["size"] = "kecil" if area <= 24 else "sedang" if area <= 90 else "besar"
    order = {c[0]: i for i, c in enumerate(CATEGORIES)}
    items.sort(key=lambda i: order[i["category"]])
    out = {"categories": [{"id": a, "name": b} for a, b in CATEGORIES], "items": items}
    text = json.dumps(out, ensure_ascii=False, indent="\t")
    open("data/architecture/%s.json" % country, "w", encoding="utf-8", newline="\n").write(text + "\n")
    count = {}
    for i in items:
        count[i["category"]] = count.get(i["category"], 0) + 1
    print(country, len(items), count, "props", len([i for i in items if i["layer"] == "prop"]))
