"""The new countries of Africa and Europe. Read by make.py."""
C = {}
C["eg"] = dict(key="egypt", name="Mesir", en="Egypt", lon=30.5, lat=27, region="Afrika",
 about="Piramida di tepi gurun, rumah Nubia berwarna, dan felucca di Sungai Nil.",
 trees="date_palm acacia papirus", yard="papirus date_palm", wild="date_palm desert_shrub rock",
 grass="#c9b56e", high="#d8b478", rock="#c49a62", sand="#efd9a4", rolling=2.0, hills=[("dune",-40,-126,52,9),("dune",60,-130,54,10),("dune",128,-60,26,8),("ridge",10,-140,44,14)],
 city=("E","flats","#e6d3ac #dcc490 #f0e2c0 #cfae72","#d9a441 #6f9a86",3,9), woods="date_palm acacia", river="E",
 road="tuktuk::#f2c230 minibus::#f4f1ea:Mikrobus taxi:black_cab:#f4f1ea:Taksi car::#3f7fbf truck::#c98f5a",
 rail="train:#3f7f5a:Kereta_Sungai_Nil", water="felucca:#f4f1ea:Felucca rowboat:#2f7f8a:Perahu_Dayung",
 animals="camel donkey ibis cat goat", music="ardah", parade="Pawai Tanoura", festival="Malam Tabla", market="Pasar Pagi", night="Khan Malam",
 pennants="#c8322a #f4f1ea #1d1d22 #d9a441", seasons=[("Sham el-Nessim",4,10,5,8,"parade festival"),("Hari Revolusi",7,21,7,24,"parade festival")],
 landmark=dict(id="pyramids_of_giza", name="Piramida Giza", title="Piramida Giza dan Sphinx", place="Giza", model="pyramids", about="Makam raja yang berumur lebih dari 4.500 tahun. Piramida Agung dulu setinggi sekitar 146 m.", fixed=(-110,-10,0)),
 drives="car tuktuk bicycle bus",
 npcs="""omar|Omar|taqiyah:#f4f1ea,kaftan:#2f6fae|chat:3|Ahlan! Aku Omar./Sungai Nil mengalir ke utara, lho./Angin sore bagus untuk felucca.
salma|Salma|kerudung:#e8742f,dress:#2f7f8a|admire:4|Halo, aku Salma./Rumah Nubia dicat warna-warni./Lihat, burung ibis di tepi air!
geddo|Kakek Mahmoud|taqiyah:#d8c49a,thobe:#cfe0ea|rest:3,feed:3|Teh mint untuk semua tamu./Untaku bernama Moza./Aku menjaga kebun kurma ini.
youssef|Youssef|nemes:#d9a441|play:4|Aku raja kecil dari Giza!/Siapa bisa memecahkan teka-teki Sphinx?/Ayo gali harta karun!
habiba|Habiba|chef:#f4f1ea,apron:#c8322a|shop:4|Koshari hangat, saus tomatnya banyak!/Taameya renyah dari kacang fava./Karkade dingin menyegarkan.
dr_nadia|Dr. Nadia|explorer:#a89a6a,satchel:#6b4226|visit:4|Saya Dr. Nadia, arkeolog./Hieroglif dibaca dari arah wajah gambarnya./Setiap batu punya cerita.
karim|Karim|headband:#c8322a,jersey:#1d1d22|sport:5|Aku Karim. Ayo sepak bola!/Lapangan pasir bikin kuat./Gol! Semua ikut senang.
bu_mona|Bu Mona|glasses:#22242a,scarf:#3f7f5a|visit:3|Selamat pagi, saya Bu Mona./Papirus dibuat dari tanaman air./Hari ini kita menggambar peta Nil.""",
 avatars="Firaun Cilik|nemes:#d9a441,sash:#2f6fae;Ratu Nil|bob:#1d1d22,garland:#2f8f9a,star_crown:#d9a441;Penari Tanoura|fez:#c8322a,dress:#f2c230;Arkeolog Giza|explorer:#a89a6a,satchel:#6b4226;Pelaut Felucca|taqiyah:#f4f1ea,kaftan:#cfe0ea;Penabuh Tabla|vest:#8a1f2f,fez:#8a1f2f;Koki Koshari|chef:#f4f1ea,apron:#c8322a;Gadis Nubia|bandana:#e8742f,dress:#46b3a5,flower:#f2c230;Penulis Hieroglif|nemes:#2f6fae,shirt:#f4f1ea;Pemandu Unta|kufiya:#c8322a,kaftan:#d8c49a",
 facts="""Alam: Sungai Nil termasuk sungai terpanjang di dunia dan mengalir ke utara.
Alam: Sebagian besar wilayah Mesir berupa gurun. Banyak penduduk tinggal di dekat Sungai Nil.
Alam: Laut Merah terkenal dengan terumbu karangnya.
Budaya: Orang Mesir kuno menulis dengan hieroglif yang berupa gambar.
Budaya: Fanous, lentera berwarna, dipasang saat Ramadan.
Budaya: Kucing sangat dihormati di Mesir kuno.
Bangunan: Piramida Agung Giza dibangun untuk Raja Khufu lebih dari 4.500 tahun lalu.
Bangunan: Sphinx Agung bertubuh singa dan berkepala manusia.
Bangunan: Rumah Nubia di selatan Mesir dicat dengan warna cerah.
Makanan: Koshari adalah campuran nasi, lentil, pasta, dan saus tomat.
Makanan: Karkade adalah minuman merah dari kelopak rosela.
Bahasa: "Shukran" berarti terima kasih.
Lambang: Elang emas berada di tengah bendera Mesir.
Lambang: Teratai dan papirus sering muncul dalam seni Mesir kuno.""")

C["ma"] = dict(key="morocco", name="Maroko", en="Morocco", lon=-6.5, lat=32, region="Afrika",
 about="Medina berdinding merah, kota biru, souk rempah, dan Pegunungan Atlas.",
 trees="date_palm olive_tree cypress", yard="pot_lemon olive_tree", wild="olive_tree date_palm rock",
 grass="#b9ad66", high="#b88a5a", rock="#a8623f", sand="#e8cf9c", rolling=2.8, snow=24, hills=[("ridge",-20,-134,46,33),("ridge",56,-132,42,29),("dome",126,-84,30,12),("dune",-124,-80,26,8)],
 city=("E","flats","#d98f6a #c97a52 #e0a884 #cfe0ea","#3f8f7a",3,8), woods="date_palm olive_tree cypress", river="E",
 road="taxi:bubble:#c8402f:Taksi_Kecil car::#f4f1ea motorcycle::#2f7f8a bus::#3f8f5b truck::#2f6fae",
 rail="tram:#c8402f:Trem", water="fishing_boat:#2f6fae:Perahu_Biru rowboat:#2f7f8a:Sampan",
 animals="monkey goat donkey camel cat", music="samri", parade="Pawai Gnawa", festival="Malam Gnawa", market="Souk Pagi", night="Souk Malam",
 pennants="#c8322a #2f7f4a #d9a441 #2f7f8a", seasons=[("Festival Mawar",5,5,5,15,"parade festival"),("Hari Takhta",7,28,7,31,"parade festival")],
 landmark=dict(id="hassan_ii_mosque", name="Masjid Hassan II", title="Masjid Hassan II", place="Casablanca", about="Masjid di tepi Samudra Atlantik dengan menara persegi setinggi sekitar 200 m.", fixed=(-108,-6,90), quiet="Pelataran Masjid Hassan II. Suasana di sini tenang."),
 drives="car motorcycle bicycle bus",
 npcs="""amine|Amine|fez:#c8322a,kaftan:#2f7f6a|chat:3|Salam! Aku Amine./Tersesat di medina itu menyenangkan./Teh mint dituang dari ketinggian.
fatima|Fatima|kerudung:#2f7f8a,kaftan:#d9a441|admire:4|Halo, aku Fatima./Zellige disusun satu per satu./Riad kami punya taman di tengah.
ba_driss|Kakek Driss|taqiyah:#f4f1ea,poncho:#8a6a4a|nap:2,feed:3|Di Atlas, malamnya dingin./Kambing kami pandai memanjat pohon argan./Duduk, dengarkan cerita.
zineb|Zineb|pigtails:#1d1d22,dress:#c8322a|play:4|Aku Zineb. Petak umpet di kasbah?/Kota biru seperti langit!/Kejar aku di antara lentera.
hicham|Hicham|chef:#f4f1ea,apron:#d9a441|shop:4|Tagine dimasak pelan-pelan./Kunyit, jintan, kayu manis, semua ada!/Msemen hangat dengan madu.
rachid|Rachid|bandana:#2f6fae,guitar:#8a5a36|visit:3|Aku Rachid, pemain guembri./Irama gnawa bikin bergoyang./Dengar, qraqebnya berbunyi.
samira|Samira|headband:#2f7f4a,medal:#d9a441|sport:5|Aku Samira, pelari jarak jauh./Pemanasan dulu, lalu lari ke gerbang./Pelan di awal, cepat di akhir.
bu_khadija|Bu Khadija|glasses:#22242a,kerudung:#8a3f2a|visit:3|Selamat datang, saya Bu Khadija./Universitas al-Qarawiyyin sudah sangat tua./Ayo hitung bintang di ubin ini.""",
 avatars="Pemusik Gnawa|fez:#2f6fae,kaftan:#c8322a;Penyaji Teh|fez:#c8322a,vest:#d9a441,kaftan:#f4f1ea;Pengrajin Zellige|bandana:#2f7f8a,apron:#8a5a36;Pengembara Sahara|kufiya:#2f5fa8,kaftan:#2f5fa8;Putri Riad|kerudung:#d9a441,kaftan:#2f7f6a;Penjual Rempah|taqiyah:#d9a441,apron:#c8402f,basket:#c99f5c;Gembala Atlas|beanie:#8a5a36,poncho:#c98f5a;Pelari Maraton|headband:#2f7f4a,jersey:#c8322a;Pemetik Mawar|straw_hat:#e2c27a,basket:#c99f5c,flower:#e36a8a;Pelukis Kota Biru|beret:#2f6fae,overalls:#7fb0d0",
 facts="""Alam: Pegunungan Atlas membentang melintasi Maroko dan puncaknya bersalju pada musim dingin.
Alam: Maroko berbatasan dengan Samudra Atlantik dan Laut Mediterania.
Alam: Kambing di barat daya Maroko memanjat pohon argan untuk makan buahnya.
Budaya: Zellige adalah seni mozaik dari kepingan ubin berglasir.
Budaya: Musik Gnawa diakui UNESCO sebagai warisan budaya takbenda.
Budaya: Teh mint adalah tanda sambutan bagi tamu.
Bangunan: Chefchaouen terkenal dengan rumah-rumahnya yang dicat biru.
Bangunan: Menara Masjid Hassan II tingginya sekitar 200 meter.
Bangunan: Aït Benhaddou adalah kampung tanah berbenteng yang dilindungi UNESCO.
Makanan: Tagine adalah nama masakan sekaligus panci tanah liat bertutup kerucut.
Makanan: Kuskus sering disantap bersama keluarga pada hari Jumat.
Bahasa: Bahasa resmi Maroko adalah Arab dan Amazigh.
Lambang: Bendera Maroko berwarna merah dengan bintang hijau bersudut lima.
Lambang: Singa Atlas adalah lambang nasional Maroko.""")

C["za"] = dict(key="south_africa", name="Afrika Selatan", en="South Africa", lon=24, lat=-30, region="Afrika",
 about="Table Mountain yang datar, rumah Bo-Kaap warna-warni, savana, dan penguin di pantai.",
 trees="jacaranda acacia_tree protea", yard="protea jacaranda", wild="acacia_tree baobab protea rock",
 grass="#a3b35a", high="#8f9a55", rock="#8f8478", sand="#eadcb4", rolling=2.0, hills=[("mesa",-10,-136,58,32),("peak",66,-128,28,22),("dome",124,-80,30,11),("mesa",-124,-90,26,14)],
 city=("E","slabs","#f4f1ea #e8d8b8 #cfd8d8 #e6b89a","#6a5a4a",5,14), woods="acacia_tree jacaranda", river="E",
 road="minibus::#f4f1ea:Taksi_Minibus pickup::#c8322a:Bakkie car::#3f7fbf bus::#3f8f5b truck::#e8b83a",
 rail="train:#2f5fa8:Kereta_Biru", water="sailboat:#c8322a:Perahu_Layar motorboat:#2f6fae:Kapal_Pengamat_Paus",
 animals="penguin springbok ostrich cat goat", music="marimba", parade="Kaapse Klopse", festival="Malam Ubuntu", market="Pasar Pagi", night="Pasar Braai",
 pennants="#3f8f5b #f2c230 #c8322a #2f5fa8", seasons=[("Hari Kebebasan",4,25,4,28,"parade festival"),("Hari Warisan Budaya",9,22,9,25,"parade festival")],
 landmark=dict(id="table_mountain", name="Table Mountain", title="Table Mountain", place="Cape Town", model="table_view", foot=(14,10), about="Gunung berpuncak datar setinggi 1.085 m yang berdiri di utara. Dari stasiun ini kereta gantung naik ke atasnya."),
 drives="car pickup bicycle bus",
 npcs="""thabo|Thabo|dashiki:#e8742f|chat:3|Sawubona! Aku Thabo./Awan di gunung itu seperti taplak meja./Ubuntu artinya aku ada karena kita ada.
lerato|Lerato|headband:#f2c230,dashiki:#2f6fae|admire:4|Halo, aku Lerato./Protea ini sebesar piring!/Aku merangkai manik-manik.
oupa_jan|Oupa Jan|safari:#d8c49a,bucket_hat:#a89a6a|feed:4,rest:2|Aku penjaga taman di sini./Springbok bisa melompat tinggi sekali./Diam sebentar, dengar suara savana.
naledi|Naledi|pigtails:#1d1d22,dress:#c8322a|play:4|Aku Naledi, artinya bintang!/Penguinnya berjalan lucu./Ayo lompat seperti springbok!
sipho|Sipho|chef:#f4f1ea,apron:#3f8f5b|shop:4|Braai malam ini, semua diundang!/Bunny chow itu kari dalam roti./Koeksister manis untukmu.
zanele|Zanele|beret:#c8322a,suit:#2f7f6a|visit:3|Aku Zanele, dosen dan penulis./Negeri kami punya dua belas bahasa resmi./Cerita terbaik lahir di sekitar api.
kagiso|Kagiso|headband:#2f7f4a,jersey:#f2c230|sport:5|Aku Kagiso. Rugby atau bola?/Oper ke samping, lari ke depan!/Tim kita hebat hari ini.
bu_anita|Bu Anita|glasses:#22242a,sweater:#46b3a5|visit:3|Selamat pagi, saya Bu Anita./Hari ini kita belajar dua belas kata halo./Ayo dengarkan sesama teman.""",
 avatars="Penari Gumboot|helmet:#f2c230,overalls:#2f5fa8;Penjaga Savana|safari:#d8c49a,bucket_hat:#a89a6a;Seniman Ndebele|garland:#f2c230,dress:#c8322a,headband:#2f6fae;Penyanyi Kaapse Klopse|bowler:#d9a441,suit:#2f7f8a;Pemain Rugby|jersey:#2f7f4a,headband:#f2c230;Pemain Marimba|dashiki:#e8742f,tuft:#1d1d22;Peselancar Cape|surfboard:#f2c230,shirt:#46b3a5;Pemanjat Table Mountain|helmet:#c8322a,backpack:#2f6fae;Koki Braai|chef:#f4f1ea,apron:#8a3f2a;Putri Protea|star_crown:#e36a8a,dress:#3f8f5b,flower:#e36a8a",
 facts="""Alam: Table Mountain di Cape Town berpuncak datar dan tingginya 1.085 meter.
Alam: Penguin Afrika hidup di pantai Boulders dekat Cape Town.
Alam: Taman Nasional Kruger melindungi singa, gajah, badak, macan tutul, dan kerbau.
Alam: Dua samudra, Atlantik dan Hindia, bertemu di selatan negeri ini.
Budaya: Ubuntu berarti kita menjadi manusia melalui sesama.
Budaya: Nelson Mandela menjadi presiden pertama yang dipilih secara demokratis pada tahun 1994.
Budaya: Rumah suku Ndebele dilukis dengan pola geometris yang cerah.
Bangunan: Bo-Kaap di Cape Town terkenal dengan rumah berwarna cerah.
Bangunan: Rumah Cape Dutch memiliki dinding putih dan puncak melengkung.
Makanan: Bobotie adalah daging cincang berbumbu dengan lapisan telur panggang.
Makanan: Rooibos, teh merah, tumbuh di pegunungan Cederberg.
Bahasa: Afrika Selatan memiliki dua belas bahasa resmi, termasuk bahasa isyarat.
Lambang: Bunga nasionalnya adalah protea raja.
Lambang: Springbok adalah hewan nasional Afrika Selatan.""")

C["gb"] = dict(key="united_kingdom", name="Inggris Raya", en="United Kingdom", lon=-1.8, lat=52.8, region="Eropa",
 about="Bus tingkat merah, pondok jerami, taman mawar, dan jam besar di tepi sungai.",
 trees="oak plane_tree tulips", yard="taman_mawar oak", wild="oak birch rock",
 grass="#74ab52", high="#8a9a5a", rock="#8a8a84", sand="#dccfa6", rolling=3.6, hills=[("dome",-60,-126,50,13),("dome",10,-132,54,16),("dome",76,-126,42,12),("dome",-122,-70,28,11),("dome",126,-100,28,10)],
 city=("E","gables","#a85a42 #c98f6a #d8c8a8 #8f6a5a","#5a5f66 #7a4a3a",5,10), woods="oak birch pine", river="E",
 road="double_bus::#c8322a taxi:black_cab:#26282e:Taksi_Hitam mini:bubble:#2f6fae:Mobil_Mini car::#f4f1ea truck:truck:#c8322a:Truk_Pos",
 rail="train:#c8322a:Kereta_Bawah_Tanah locomotive:#2f5f4a:Kereta_Uap", water="sailboat:#2f5fa8:Perahu_Layar canoe:#2f6f5a:Perahu_Kanal",
 animals="corgi fox sheep highland swan", music="pipes", parade="Parade Karnaval", festival="Malam Musik", market="Pasar Pagi", night="Pasar Malam",
 pennants="#c8322a #f4f1ea #2f4f8a #c8322a", seasons=[("Malam Api Unggun",11,3,11,7,"festival"),("Pekan Taman Musim Panas",6,1,6,14,"parade festival")],
 landmark=dict(id="elizabeth_tower", name="Elizabeth Tower", title="Elizabeth Tower (Big Ben)", place="London", foot=(12,12), about="Menara jam setinggi 96 m. Big Ben sebenarnya nama lonceng besar di dalamnya."),
 drives="car bubble bicycle bus",
 npcs="""oliver|Oliver|bowler:#26282e,suit:#4a5560|chat:3|Hello! Aku Oliver./Payung selalu siap, siapa tahu hujan./Setelah kamu, silakan.
poppy|Poppy|bob:#b5713a,raincoat:#f2c230|play:4|Aku Poppy! Suka genangan air!/Bus tingkat, duduk paling depan atas!/Hompimpa dulu, ya.
grandad_alf|Kakek Alf|flat_cap:#6a5a4a,sweater:#5f7f52|feed:3,rest:3|Mawarku menang lomba kebun./Corgi itu suka digaruk telinganya./Teh sore jam empat tepat.
fiona|Fiona|beret:#2f4f7a,kilt:#c8322a|admire:3|Aku Fiona dari Skotlandia./Danau kami dalam dan misterius./Mau belajar menari ceilidh?
george|George|chef:#f4f1ea,apron:#2f4f8a|shop:4|Fish and chips, hangat dari dapur!/Scone: krim dulu atau selai dulu?/Pai gembala untuk hari dingin.
rhys|Rhys|earflaps:#c8322a,guitar:#8a5a36|visit:3|Aku Rhys dari Wales, negeri lagu./Naga merah ada di bendera kami./Ayo bernyanyi bersama.
amara|Amara|headband:#f4f1ea,jersey:#c8322a|sport:5|Aku Amara. Sepak bola, yuk!/Pertandingan adil itu paling seru./Kriket juga boleh.
bu_clarke|Bu Clarke|glasses:#22242a,suit:#7a4a5a|visit:3|Selamat pagi, saya Bu Clarke./Perpustakaan buka, cerita detektif ada./Jam besar berdentang setiap lima belas menit.""",
 avatars="Detektif Cilik|flat_cap:#8a6a4a,monocle:#d9a441,cape:#8a6a4a;Pemain Bagpipe|beret:#2f4f7a,kilt:#c8322a;Tuan Payung|bowler:#26282e,suit:#4a5560,payung:#26282e;Ratu Teh|star_crown:#d9a441,dress:#7a4fa0;Penyihir Buku|top_hat:#26282e,cape:#5a3a7a,glasses:#d9a441;Bintang Rock|spikes:#c8322a,jacket:#26282e,guitar:#c8322a;Penjaga Kebun|straw_hat:#e2c27a,overalls:#3f7f52,flower:#e36a8a;Pemain Kriket|cap:#2f4f7a,sweater:#f4f1ea;Anak Hujan|raincoat:#f2c230,bucket_hat:#f2c230;Kesatria Meja Bundar|helmet:#aab2b8,cape:#c8322a,sash:#d9a441",
 facts="""Alam: Britania Raya terdiri atas Inggris, Skotlandia, dan Wales. Bersama Irlandia Utara, namanya United Kingdom.
Alam: Ben Nevis di Skotlandia, 1.345 meter, adalah gunung tertingginya.
Alam: Stonehenge disusun dari batu-batu besar ribuan tahun lalu.
Budaya: Aturan sepak bola modern disusun di London pada tahun 1863.
Budaya: Minum teh sore dengan scone adalah kebiasaan yang disukai banyak orang.
Budaya: William Shakespeare menulis Romeo and Juliet dan Hamlet.
Bangunan: Big Ben adalah nama lonceng di dalam Elizabeth Tower.
Bangunan: London Underground, dibuka pada 1863, adalah kereta bawah tanah pertama di dunia.
Bangunan: Rumah beratap jerami masih banyak ditemui di pedesaan Inggris.
Makanan: Fish and chips adalah ikan goreng tepung dengan kentang goreng.
Makanan: Yorkshire pudding dimakan bersama daging panggang pada hari Minggu.
Bahasa: Selain bahasa Inggris, ada bahasa Welsh, Gaelik Skotlandia, dan Irlandia.
Lambang: Union Jack menggabungkan salib Santo George, Santo Andreas, dan Santo Patrick.
Lambang: Mawar melambangkan Inggris, thistle Skotlandia, dan daun bawang Wales.""")

C["fr"] = dict(key="france", name="Prancis", en="France", lon=2.4, lat=46.6, region="Eropa",
 about="Bulevar Haussmann, bistro, ladang lavender, dan Menara Eiffel.",
 trees="plane_tree lavender_row tulips", yard="lavender_row topiary", wild="plane_tree cypress lavender_row",
 grass="#86b25a", high="#93a862", rock="#b5a890", sand="#e8d8ae", rolling=3.0, hills=[("dome",-70,-126,46,12),("dome",-10,-132,50,14),("peak",56,-134,44,34),("dome",126,-86,28,10)], snow=22,
 city=("E","mansard","#efe4cc #e6d6b4 #f0e8d8 #dcc9a0","#5f6d7a #4f5a66",6,10), woods="plane_tree cypress birch", river="E",
 road="deuche:bubble:#8fb8c4:Mobil_Mungil car::#f4f1ea bus::#3f7f6a van:kei_truck:#f2c230:Mobil_Pengantar bicycle::#c8322a:Sepeda",
 rail="bullet:#2f5fa8:TGV tram:#3f7f6a:Trem", water="steamer:#2f4f7a:Kapal_Sungai sailboat:#c8322a:Perahu_Layar",
 animals="chicken holstein hedgehog cat pigeon", music="accordion", parade="Parade Bulevar", festival="Pesta Musik", market="Pasar Pagi", night="Pasar Lampu",
 pennants="#2f4f8a #f4f1ea #c8322a #d9a441", seasons=[("Hari Bastille",7,12,7,15,"parade festival"),("Fête de la Musique",6,20,6,22,"festival"),("Pekan Lavender",7,1,7,10,"festival")],
 landmark=dict(id="eiffel_tower", name="Menara Eiffel", title="Menara Eiffel", place="Paris", foot=(18,18), about="Menara besi setinggi 330 m yang dibangun untuk Pameran Dunia 1889."),
 drives="bubble scooter bicycle bus",
 npcs="""louis|Louis|beret:#26282e,striped_shirt:#2f4f7a|chat:3|Bonjour! Aku Louis./Baguette hangat, ujungnya untukku./Menara itu berkelap-kelip setiap malam.
camille|Camille|bob:#3a2a1f,dress:#c8322a|admire:4|Halo, aku Camille./Aku melukis cahaya di sungai./Lavender mekar di musim panas.
papi_jean|Kakek Jean|flat_cap:#5a5f66,sweater:#5f7f8a|rest:3,sport:2|Main pétanque, yuk./Lempar pelan, dekati bola kecil./Keju ini umurnya dua tahun.
chloe|Chloé|pigtails:#d9a441,raincoat:#2f6fae|play:4|Aku Chloé! Komidi putar lagi!/Makaron merah muda, tolong!/Balon udaranya besar sekali.
antoine|Antoine|chef:#f4f1ea,apron:#2f4f8a|shop:4|Croissant berlapis-lapis mentega!/Crêpe manis atau asin?/Pelan-pelan, nikmati makanannya.
manon|Manon|headphones:#e36a8a,jacket:#26282e|visit:3|Aku Manon, pemain akordeon./Lagu ini tentang jalan tua di Paris./Museum itu dulu istana.
hugo|Hugo|helmet:#f4f1ea,jersey:#f2c230|sport:5|Aku Hugo, pembalap sepeda!/Kaus kuning untuk yang terdepan./Tanjakan? Napas, kayuh!
bu_moreau|Bu Moreau|glasses:#22242a,suit:#6a5a7a|visit:3|Selamat pagi, saya Bu Moreau./Kebebasan, persamaan, persaudaraan./Mari baca Pangeran Kecil.""",
 avatars="Pelukis Montmartre|beret:#c8322a,striped_shirt:#26282e;Koki Bistro|chef:#f4f1ea,apron:#2f4f8a,baguette:#d9a45a;Pembalap Sepeda|helmet:#c8322a,jersey:#f2c230;Pemain Akordeon|beret:#26282e,vest:#7a1f2b;Penari Kabaret|bun:#c98f5a,dress:#c8322a,fan:#f4f1ea;Perancang Busana|top_hat:#7a4fa0,suit:#e36a8a,scarf:#f4f1ea;Musketir|cowboy:#2f4f7a,cape:#2f4f7a,sash:#d9a441;Gadis Lavender|straw_hat:#e2c27a,dress:#8f6fc4,basket:#c99f5c;Pantomim|beret:#26282e,striped_shirt:#26282e,sash:#c8322a;Pendaki Alpen|earflaps:#c8322a,puffer:#2f6fae,goggles:#f2c230",
 facts="""Alam: Mont Blanc di Pegunungan Alpen adalah gunung tertinggi di Eropa Barat.
Alam: Ladang lavender di Provence mekar pada bulan Juni sampai Agustus.
Budaya: Tour de France adalah balap sepeda terkenal yang pertama kali diadakan pada tahun 1903.
Budaya: Museum Louvre menyimpan lukisan Mona Lisa.
Budaya: Pada 21 Juni, Fête de la Musique mengisi jalan-jalan dengan musik.
Bangunan: Menara Eiffel dibangun untuk Pameran Dunia 1889 dan kini setinggi 330 meter.
Bangunan: Banyak bulevar Paris dirancang ulang pada abad ke-19 oleh Haussmann.
Bangunan: Lembah Loire memiliki ratusan puri.
Makanan: Baguette Prancis diakui UNESCO sebagai warisan budaya takbenda pada tahun 2022.
Makanan: Prancis membuat ratusan jenis keju.
Bahasa: "Bonjour" berarti selamat pagi atau halo, "merci" berarti terima kasih.
Bahasa: Bahasa Prancis digunakan di lima benua.
Lambang: Ayam jantan Galia adalah lambang tidak resmi Prancis.
Lambang: Semboyan Prancis adalah kebebasan, persamaan, persaudaraan.""")

C["it"] = dict(key="italy", name="Italia", en="Italy", lon=12.4, lat=42.8, region="Eropa",
 about="Vila Toscana, trullo berkerucut, kanal Venesia, dan Colosseum.",
 trees="cypress olive_tree tulips", yard="pot_lemon olive_tree", wild="cypress olive_tree rock",
 grass="#a2b05a", high="#b3a560", rock="#b8a588", sand="#ead6a6", rolling=4.0, hills=[("dome",-60,-124,44,13),("dome",6,-130,46,15),("cone",74,-132,38,28),("dome",-122,-74,28,11),("dome",126,-94,28,10)],
 city=("E","hips","#e8b27a #f0dcb4 #d98f5a #f2d9ae","#c4633f #b0523a",4,9), woods="cypress olive_tree", river="E",
 road="cinquecento:bubble:#c8322a:Mobil_Mungil ape::#7fb8a8:Bemo_Italia scooter::#8fd0c0:Skuter car::#2f4f7a bus::#e8742f",
 rail="bullet:#c8322a:Kereta_Cepat tram:#3f7f52:Trem", water="gondola:#c8322a:Gondola motorboat:#8a5a36:Vaporetto",
 animals="cat pigeon goat donkey chicken", music="mandolin", parade="Karnaval Venesia", festival="Sagra Malam", market="Pasar Pagi", night="Pasar Malam",
 pennants="#3f8f5b #f4f1ea #c8322a #d9a441", seasons=[("Karnaval",2,5,2,25,"parade festival"),("Hari Republik",6,1,6,3,"parade festival")],
 landmark=dict(id="colosseum", name="Colosseum", title="Colosseum", place="Roma", foot=(20,16), about="Amfiteater terbesar yang pernah dibangun bangsa Romawi, dibuka sekitar tahun 80."),
 drives="bubble scooter bicycle bus",
 npcs="""marco|Marco|cap:#c8322a,shirt:#f4f1ea|chat:3|Ciao! Aku Marco./Tangan ikut bicara, begitulah kami./Gelato rasa apa hari ini?
giulia|Giulia|bob:#3a2a1f,sunglasses:#26282e,dress:#c8322a|admire:4|Halo, aku Giulia./Colosseum berwarna emas saat sore./Aku merancang sepatu.
nonna_rosa|Nonna Rosa|bun:#c9c5be,apron:#f4f1ea|shop:2,feed:3|Makan dulu, kamu kurus!/Saus tomat dimasak sejak pagi./Pasta segar digulung dengan tangan.
luca|Luca|striped_shirt:#c8322a,cap:#26282e|play:4|Aku Luca! Balap skuter mainan?/Air mancur itu tempat melempar koin./Tangkap bolanya!
matteo|Matteo|chef:#f4f1ea,apron:#3f8f5b|shop:4|Pizza dari tungku kayu!/Mozzarella, tomat, basil: warna bendera./Sebentar saja, matangnya cepat.
chiara|Chiara|beret:#7a4fa0,overalls:#5a6a7a|visit:3|Aku Chiara, pemahat marmer./Leonardo suka mengamati burung./Lihat langit-langitnya, penuh lukisan.
dario|Dario|headband:#f4f1ea,jersey:#2f5fa8|sport:5|Aku Dario. Forza!/Operan pendek, lalu tembak./Bertahan juga seni.
prof_conti|Pak Conti|glasses:#22242a,suit:#6a5040|visit:3|Selamat datang, saya Pak Conti./Semua jalan menuju Roma./Bahasa Latin adalah ibu banyak bahasa.""",
 avatars="Gondolier|straw_hat:#e2c27a,striped_shirt:#c8322a;Koki Pizza|chef:#f4f1ea,apron:#3f8f5b;Topeng Venesia|top_hat:#7a4fa0,star_glasses:#d9a441,cape:#7a4fa0;Kaisar Romawi|laurel:#d9a441,sash:#c8322a;Pembalap Merah|helmet:#c8322a,jacket:#c8322a;Seniman Renaisans|beret:#8a3f2a,overalls:#5a6a7a;Penyanyi Opera|bun:#3a2a1f,dress:#8a1f2f,medal:#d9a441;Pemetik Lemon|bandana:#f2c230,basket:#c99f5c,shirt:#f4f1ea;Pengendara Skuter|helmet:#8fd0c0,sunglasses:#26282e,scarf:#c8322a;Gladiator Ramah|helmet:#d9a441,cape:#c8322a,sash:#8a5a36",
 facts="""Alam: Italia berbentuk seperti sepatu bot di Laut Mediterania.
Alam: Etna di Sisilia adalah gunung berapi aktif tertinggi di Eropa.
Budaya: Karnaval Venesia terkenal dengan topeng dan kostumnya.
Budaya: Leonardo da Vinci adalah pelukis, penemu, dan ilmuwan.
Budaya: Banyak istilah musik, seperti piano dan forte, berasal dari bahasa Italia.
Bangunan: Colosseum dapat menampung puluhan ribu penonton.
Bangunan: Menara Pisa miring karena tanah di bawahnya lunak.
Bangunan: Venesia dibangun di atas lebih dari seratus pulau kecil.
Bangunan: Trullo adalah rumah batu beratap kerucut di Puglia.
Makanan: Seni pembuat pizza Napoli diakui UNESCO.
Makanan: Ada ratusan bentuk pasta, dari spaghetti sampai farfalle.
Bahasa: "Ciao" berarti hai, tetapi juga sampai jumpa.
Lambang: Warna bendera Italia adalah hijau, putih, dan merah.
Lambang: Serigala betina adalah lambang kota Roma.""")

C["ch"] = dict(key="switzerland", name="Swiss", en="Switzerland", lon=8.2, lat=46.8, region="Eropa",
 about="Chalet kayu di padang rumput Alpen, danau biru, kereta merah, dan Matterhorn.",
 trees="snow_pine pine birch", yard="edelweiss_rock pine", wild="snow_pine pine edelweiss_rock",
 grass="#78b556", high="#7f9a5a", rock="#8d9298", sand="#c9c2a8", rolling=4.0, snow=20, deep=34, hills=[("peak",0,-142,44,60),("peak",-66,-138,42,40),("peak",70,-138,44,42),("dome",-122,-74,30,15),("dome",126,-90,30,14)],
 city=("E","gables","#f3ead8 #e6d6b4 #d8b88a #f0e4cc","#6a4a38 #8a4a3a",4,8), woods="snow_pine pine birch", river="E",
 road="bus::#f2c230:Bus_Pos car::#c8322a suv::#5f7f8a truck::#3f7f52 bicycle::#2f6fae",
 rail="train:#c8322a:Kereta_Merah", water="steamer:#c8322a:Kapal_Uap_Danau rowboat:#8a5a36:Perahu_Dayung",
 animals="holstein marmot st_bernard goat duck", music="alphorn", parade="Alpabzug", festival="Malam Yodel", market="Pasar Pagi", night="Pasar Musim Dingin", snowy=3,
 pennants="#c8322a #f4f1ea #c8322a #f2c230", seasons=[("Hari Nasional Swiss",7,31,8,2,"parade festival"),("Pulang dari Padang Alpen",9,15,9,30,"parade"),("Pasar Natal",12,10,12,26,"festival")],
 landmark=dict(id="matterhorn", name="Matterhorn", title="Matterhorn", place="Zermatt", model="matterhorn_view", foot=(16,12), about="Puncak berbentuk piramida setinggi 4.478 m yang berdiri di utara, dilihat dari teras kereta gunung."),
 drives="car suv bicycle bus",
 npcs="""urs|Urs|edelweiss:#c8322a,flat_cap:#5a4a3a|chat:3|Grüezi! Aku Urs./Matterhorn cerah, cuaca bagus!/Keretanya tepat waktu, seperti biasa.
heidi|Heidi|pigtails:#d9a441,edelweiss:#c8322a|play:4|Aku Heidi! Berguling di rumput, yuk!/Marmotnya bersiul, dengar!/Kambingku bernama Schneeli.
grossvater|Kakek Toni|bucket_hat:#5f7f52,sweater:#8a5a36|feed:4,rest:2|Lonceng ini untuk sapi terbaik./Kejunya matang dua belas bulan./Alphorn terdengar sampai lembah.
sophie|Sophie|bob:#8a5a36,jacket:#c8322a,camera:#26282e|admire:4|Aku Sophie, suka memotret gunung./Edelweis jangan dipetik, ya./Danaunya sebening kaca.
reto|Reto|chef:#f4f1ea,apron:#c8322a|shop:4|Fondue! Siapkan rotinya./Kalau roti jatuh, kamu bernyanyi!/Cokelat hangat untuk hari dingin.
luca_ti|Luca|glasses:#22242a,vest:#3a3a42|visit:3|Aku Luca, pembuat jam./Roda gigi ini sekecil biji wijen./Tik, tak, tepat!
nina|Nina|helmet:#f4f1ea,puffer:#2f6fae|sport:5|Aku Nina, pemain ski./Tekuk lutut, lihat ke depan./Musim panas aku mendaki.
bu_keller|Bu Keller|glasses:#7a1f2b,sweater:#c8322a|visit:3|Selamat datang, saya Bu Keller./Kami punya empat bahasa nasional./Hitung kantonnya: dua puluh enam!""",
 avatars="Pemain Alphorn|edelweiss:#2f4f7a,bucket_hat:#26282e;Gembala Alpen|edelweiss:#c8322a,flat_cap:#5a4a3a;Pembuat Jam|monocle:#d9a441,vest:#3a3a42;Pemain Ski|helmet:#f4f1ea,goggles:#f2c230,puffer:#c8322a;Pembuat Cokelat|chef:#f4f1ea,apron:#6b3f2a;Pendaki Matterhorn|helmet:#e8742f,backpack:#2f6fae,puffer:#e8742f;Penyanyi Yodel|bun:#d9a441,edelweiss:#3f7f52;Pembuat Keju|cap:#f4f1ea,overalls:#cfe0ea;Penjaga Kereta|cap:#c8322a,suit:#3a3a42;Putri Salju Alpen|earflaps:#f4f1ea,cape:#7fb0d0,snowflakes:#f4f1ea",
 facts="""Alam: Matterhorn berbentuk piramida dan tingginya 4.478 meter.
Alam: Sungai Rhein dan Rhône bermula di Pegunungan Alpen Swiss.
Alam: Gletser Aletsch adalah gletser terbesar di Alpen.
Budaya: Alphorn dahulu dipakai gembala untuk memanggil dari gunung ke gunung.
Budaya: Saat Alpabzug, sapi berhias bunga turun dari padang gunung ke lembah.
Budaya: Swiss terkenal dengan jam tangan buatannya yang teliti.
Bangunan: Terowongan Dasar Gotthard, 57 kilometer, adalah terowongan kereta terpanjang di dunia.
Bangunan: Chalet dibangun dari kayu dengan atap lebar agar kuat menahan salju.
Makanan: Fondue adalah keju leleh yang disantap bersama dengan potongan roti.
Makanan: Cokelat susu padat dikembangkan di Swiss pada abad ke-19.
Bahasa: Swiss memiliki empat bahasa nasional: Jerman, Prancis, Italia, dan Romansh.
Lambang: Bendera Swiss berbentuk persegi dengan salib putih.
Lambang: Edelweis adalah bunga gunung yang lekat dengan Swiss.
Lambang: Palang Merah didirikan di Jenewa pada tahun 1863.""")
