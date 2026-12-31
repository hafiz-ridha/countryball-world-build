"""The new countries of Asia. Read by make.py; see there for the short forms."""
C = {}
C["ps"] = dict(key="palestine", name="Palestina", en="Palestine", lon=35.2, lat=31.9, region="Asia",
 about="Kota batu berwarna madu di antara bukit zaitun, souq beratap lengkung, dan pesisir laut.",
 trees="olive_tree cypress lavender_row", yard="olive_tree pot_lemon", wild="olive_tree cypress rock",
 grass="#a9ad63", high="#b8ac72", rock="#cbb78c", sand="#e6d3a2", rolling=3.4, hills=[("dome",-30,-128,60,15),("dome",50,-126,56,13),("dome",128,-60,30,11),("dome",-118,-86,34,12)],
 city=("N","flats","#e8dcc0 #dcc9a0 #f0e8d4 #d3bf95","#6f9a86 #d9b45a",3,8), woods="olive_tree cypress", river=True,
 road="service_taxi:black_cab:#f2c230:Taksi Bersama car::#f4f1ea bus::#2f7f5a truck::#c98f5a compact:bubble:#a8232f",
 rail="train:#2f7f5a:Kereta Pesisir", water="fishing_boat:#2f6fae:Perahu Nelayan rowboat:#c8402f:Sampan",
 animals="gazelle donkey goat cat pigeon", music="ardah", parade="Pawai Dabke", festival="Malam Dabke", market="Souq Pagi", night="Souq Malam",
 pennants="#1f1f1f #f4f1ea #2f7f4a #c8322a", seasons=[("Panen Zaitun",10,10,11,10,"market"),("Hari Kebudayaan",3,10,3,16,"parade festival")],
 landmark=dict(id="dome_of_the_rock", name="Kubah Shakhrah", title="Kubah Shakhrah (Dome of the Rock)", place="Yerusalem", about="Bangunan suci segi delapan dengan kubah emas dan ubin biru, berdiri di pelatarannya sendiri. Dibangun pada abad ke-7.", fixed=(-108,-6,90), quiet="Pelataran Kubah Shakhrah. Suasana di sini tenang."),
 drives="car motorcycle bicycle bus",
 npcs="""yusuf|Yusuf|kufiya:#f4f1ea|chat:3|Ahlan! Aku Yusuf./Roti taboon paling enak saat masih hangat./Pohon zaitun ini lebih tua dari kakekku.
layla|Layla|kerudung:#8a1f2f,tatreez:#1f1f1f|shop:3|Marhaba, aku Layla./Setiap desa punya motif tatreez sendiri./Sulaman ini kubuat berbulan-bulan.
abu_sami|Abu Sami|taqiyah:#f4f1ea,vest:#5a3a2a|nap:3,feed:2|Silakan duduk, tehnya masih panas./Aku membuat sabun dari minyak zaitun./Keledaiku hafal jalan pulang.
nour|Nour|bob:#2a1f1a,striped_shirt:#2f7f4a|play:4,sport:2|Aku Nour. Ayo main bola!/Siapa cepat sampai air mancur?/Falafel dulu, baru main lagi!
tariq|Tariq|flat_cap:#5a5f66,basket:#c99f5c|admire:3|Musim panen zaitun sebentar lagi./Tangga ini untuk memetik zaitun./Satu pohon bisa mengisi dua keranjang.
amal|Amal|straw_hat:#e2c27a,dress:#2f6fae|admire:3,rest:2|Halo, aku Amal./Taman ini wangi lavender./Aku melukis kubah dan bukit.
samir|Samir|headband:#c8322a,jersey:#f4f1ea|sport:5|Aku Samir, kiper paling sigap!/Lapangannya luas sekali./Jangan lupa pemanasan.
sitt_huda|Bu Huda|glasses:#22242a,scarf:#c8322a|visit:3|Selamat pagi, saya Bu Huda, guru./Perpustakaan menyimpan peta lama./Ayo belajar menulis kaligrafi.""",
 avatars="Penari Dabke|kufiya:#f4f1ea,vest:#1f1f1f;Penyulam Tatreez|kerudung:#f4f1ea,tatreez:#8a1f2f;Petani Zaitun|straw_hat:#e2c27a,basket:#c99f5c,shirt:#7f9a62;Pembuat Sabun|flat_cap:#5a5f66,apron:#f4f1ea;Pemain Bola|headband:#c8322a,jersey:#2f7f4a;Penjual Kopi|taqiyah:#f4f1ea,vest:#8a1f2f,sash:#d9a441;Pelukis Keramik|bandana:#2f6fae,overalls:#2f4f7a;Penjelajah Bukit|bucket_hat:#a89a6a,backpack:#7f9a62,camera:#1d1d22;Putri Pesisir|kerudung:#2f8fa8,dress:#cfe6e2,flower:#e36a8a;Pemusik Oud|kufiya:#c8322a,suit:#3a3a42,guitar:#a86a3f",
 facts="""Alam: Pohon zaitun dapat hidup dan berbuah selama ratusan, bahkan ribuan tahun.
Alam: Laut Mati sangat asin sehingga orang dapat mengapung dengan mudah di airnya.
Alam: Gazel Palestina hidup di perbukitan dan padang rumput.
Budaya: Tatreez, seni sulam Palestina, diakui UNESCO sebagai warisan budaya takbenda.
Budaya: Dabke adalah tarian berbaris sambil menghentakkan kaki, sering ditarikan di pernikahan.
Budaya: Kufiyah adalah kain penutup kepala bermotif jala yang dikenal di seluruh dunia.
Bangunan: Kubah Shakhrah selesai dibangun sekitar tahun 691 dan berbentuk segi delapan.
Bangunan: Banyak rumah tua dibangun dari batu kapur berwarna krem keemasan.
Bangunan: Betlehem memiliki Gereja Kelahiran, salah satu gereja tertua yang masih dipakai.
Makanan: Musakhan adalah roti taboon dengan ayam, bawang, minyak zaitun, dan sumak.
Makanan: Knafeh Nablus dibuat dari keju lembut, adonan renyah, dan sirup manis.
Bahasa: Bahasa Arab ditulis dari kanan ke kiri. "Marhaba" berarti halo.
Lambang: Bendera Palestina berwarna hitam, putih, hijau, dan merah.
Lambang: Kota Hebron terkenal dengan kaca tiup dan keramiknya.""")

C["jp"] = dict(key="japan", name="Jepang", en="Japan", lon=138, lat=36.5, region="Asia",
 about="Kota kayu dan torii di kaki Gunung Fuji, bunga sakura, dan kereta peluru.",
 trees="cherry_tree pine maple_tree", yard="bamboo cherry_tree", wild="pine bamboo cherry_tree rock",
 grass="#7fae5a", high="#6f8f52", rock="#7d7468", sand="#d9cfae", rolling=2.6, snow=26, hills=[("cone",0,-138,56,47),("dome",-112,-70,34,13),("dome",122,-92,30,12)], deep=30,
 city=("E","towers","#dfe6e8 #b9c6cc #e8dcc8 #8fa3ad","#4f5a63",7,17), woods="pine cherry_tree bamboo", river="W",
 road="kei_truck::#f4f1ea taxi:black_cab:#2f7f52:Taksi car::#c8402f bus::#3f7fbf bicycle::#e8b83a",
 rail="bullet:#2f6fae:Kereta Peluru train:#3f9f5a:Kereta Kota", water="fishing_boat:#f4f1ea:Perahu Nelayan steamer:#c8402f:Kapal Danau",
 animals="shiba sika_deer crane cat duck", music="taiko", parade="Arak-arakan Mikoshi", festival="Matsuri", market="Pasar Pagi", night="Yatai Malam",
 pennants="#c8322a #f4f1ea #f2a9c0 #2f4f7a", seasons=[("Hanami",3,20,4,15,"festival"),("Tanabata",7,1,7,7,"festival"),("Festival Musim Panas",8,10,8,20,"parade festival")],
 landmark=dict(id="mount_fuji", name="Gunung Fuji", title="Gunung Fuji", place="Honshu", model="fuji_view", foot=(16,12), about="Gunung tertinggi di Jepang, 3.776 m, berdiri di utara. Teras pandang ini tempat terbaik untuk menikmatinya."),
 drives="car kei_truck bicycle bus",
 npcs="""haruto|Haruto|kimono:#2f4f7a|chat:3|Konnichiwa! Aku Haruto./Fuji paling jelas saat pagi hari./Kereta peluru datang tepat waktu.
sakura|Sakura|kimono:#e36a8a,fan:#f4f1ea|admire:4|Halo, aku Sakura./Seperti namaku, bunganya mekar di musim semi./Ayo hanami di bawah pohon!
ojii_san|Kakek Kenji|earflaps:#5a4030,cape:#7a6a52|nap:3,feed:3|Duduklah, minum teh hijau dulu./Ikan koi di kolam mengenali langkahku./Bonsai ini umurnya enam puluh tahun.
yuki|Yuki|pigtails:#1d1d22,sailor:#2f4f7a|play:4|Aku Yuki. Ayo lompat tali!/Origami bangau ini untukmu./Onigiri isi apa kesukaanmu?
koki_ren|Ren|bandana:#f4f1ea,apron:#2f4f7a|shop:4|Irasshaimase! Aku Ren./Kuah ramen direbus sejak pagi./Mi panjang, umur panjang!
aoi|Aoi|headphones:#7a4fa0,hoodie:#46b3a5|visit:3|Aku Aoi, suka gim dan robot./Lampu kota malam hari seru sekali./Mau foto bersama?
sota|Sota|headband:#c8322a,jersey:#f4f1ea|sport:5|Aku Sota! Latihan bisbol, yuk./Satu, dua, ayun!/Setelah main, kita rapikan lapangan.
sensei|Bu Tanaka|glasses:#22242a,suit:#5a6472|visit:3|Selamat pagi, saya Bu Tanaka./Hari ini kita menulis huruf kanji gunung./Lepas sepatu sebelum masuk rumah, ya.""",
 avatars="Penari Matsuri|kimono:#2f6fae,headband:#f4f1ea;Putri Sakura|kimono:#e36a8a,flower:#f7c9d6,fan:#f4f1ea;Koki Ramen|bandana:#c8322a,apron:#1d1d22;Pelajar|sailor:#2f4f7a,backpack:#c8322a;Pemain Taiko|headband:#c8322a,sash:#1d1d22;Ahli Teh|kimono:#5f7f52,bun:#1d1d22;Masinis Kereta Peluru|cap:#2f4f7a,suit:#2f4f7a;Pendaki Fuji|bucket_hat:#e8742f,puffer:#2f6fae,backpack:#3f7f52;Pencipta Gim|headphones:#7a4fa0,hoodie:#1d1d22,star_glasses:#46b3a5;Penjaga Taman Zen|straw_hat:#d9b86a,shirt:#8a8f7a,leaves:#d9562f",
 facts="""Alam: Gunung Fuji tingginya 3.776 meter dan merupakan gunung tertinggi di Jepang.
Alam: Jepang terdiri atas ribuan pulau. Empat pulau terbesarnya Honshu, Hokkaido, Kyushu, dan Shikoku.
Alam: Bunga sakura mekar pada musim semi, hanya sekitar satu sampai dua minggu.
Alam: Rusa sika di Nara dapat mengangguk seperti membungkuk saat meminta makanan.
Budaya: Origami adalah seni melipat kertas. Bangau kertas melambangkan harapan.
Budaya: Orang Jepang membungkuk untuk memberi salam dan berterima kasih.
Budaya: Koinobori, layang-layang ikan, dikibarkan menjelang Hari Anak pada 5 Mei.
Bangunan: Torii adalah gerbang menuju kuil Shinto.
Bangunan: Horyu-ji di Nara termasuk bangunan kayu tertua di dunia.
Bangunan: Shinkansen, kereta peluru, mulai beroperasi pada tahun 1964.
Makanan: Sushi dibuat dari nasi yang dibumbui cuka, sering dengan ikan.
Makanan: Matcha adalah bubuk teh hijau yang dikocok sampai berbusa.
Bahasa: Tulisan Jepang memakai tiga jenis aksara: hiragana, katakana, dan kanji.
Lambang: Lingkaran merah pada bendera Jepang melambangkan matahari.""")

C["kr"] = dict(key="south_korea", name="Korea Selatan", en="South Korea", lon=127.6, lat=36.4, region="Asia",
 about="Hanok beratap genting, pasar tenda, dan menara di bukit kota Seoul.",
 trees="ginkgo pine maple_tree", yard="pine maple_tree", wild="pine ginkgo rock",
 grass="#86ad5f", high="#6f9355", rock="#a59d90", sand="#dccfa8", rolling=3.0, hills=[("peak",-70,-128,40,28),("peak",40,-134,46,31),("dome",120,-110,36,16),("ridge",-116,-60,28,14)],
 city=("E","slabs","#eceae2 #d9dfe0 #e6d9c6 #c9d3d6","#4a5056",8,16), woods="pine ginkgo maple_tree", river="W",
 road="taxi:black_cab:#e8742f:Taksi scooter::#3f9f7a:Skuter_Antar bus::#2f6fae car::#f4f1ea truck::#4f7f5a",
 rail="train:#2f6fae:Kereta_Metro bullet:#5a6f9a:KTX", water="motorboat:#f4f1ea:Kapal_Sungai rowboat:#c8a05a:Sampan",
 animals="magpie tiger_cub jindo rabbit duck", music="janggu", parade="Parade Hanbok", festival="Malam Samulnori", market="Pasar Pagi", night="Pasar Pojangmacha",
 pennants="#c8322a #2f5fa8 #f4f1ea #1d1d22", seasons=[("Seollal",1,25,2,5,"festival"),("Chuseok",9,15,9,30,"parade festival"),("Hari Hangeul",10,8,10,10,"festival")],
 landmark=dict(id="n_seoul_tower", name="N Seoul Tower", title="N Seoul Tower di Namsan", place="Seoul", foot=(18,18), about="Menara di puncak Gunung Namsan. Banyak pengunjung memasang gembok persahabatan di pagarnya."),
 drives="car scooter bicycle bus",
 npcs="""minjun|Minjun|gat:#1d1d22,hanbok:#cfe0ea|chat:3|Annyeong! Aku Minjun./Atap hanok melengkung seperti sayap./Topi ini namanya gat.
seoyeon|Seo-yeon|hanbok:#e36a8a,pigtails:#1d1d22|admire:4|Halo, aku Seo-yeon./Hanbokku berkibar saat berputar!/Daun ginkgo menguning indah sekali.
halmoni|Nenek Sun|bun:#c9c5be,hanbok:#8f6fc4|feed:3,rest:3|Sudah makan? Ayo duduk dulu./Kimchi disimpan di guci besar itu./Cucuku suka hotteok hangat.
jiho|Ji-ho|cap:#1d1d22,hoodie:#f2c230|play:4|Aku Ji-ho! Mau main layang-layang?/Lompat, putar, mendarat!/Tteokbokki-nya agak pedas, lho.
hana|Hana|bob:#5a3a2a,jacket:#c8322a,headphones:#f4f1ea|shop:3|Aku Hana, suka musik./Dengar lagu baruku, ya?/Kafe hanok itu tempat favoritku.
dohyun|Do-hyun|glasses:#22242a,puffer:#2f6fae|visit:3|Aku Do-hyun, membuat robot./Kereta metro di sini cepat dan bersih./Menara itu terlihat dari mana saja.
taeyang|Tae-yang|headband:#2f5fa8,medal:#d9a441|sport:5|Aku Tae-yang. Ayo berlatih!/Tendangan taekwondo perlu keseimbangan./Hormat dulu, baru mulai.
bu_kim|Bu Kim|glasses:#7a1f2b,suit:#6b7a8a|visit:3|Halo, saya Bu Kim./Hangeul mudah dipelajari, coba, yuk./Raja Sejong menciptakan huruf kami.""",
 avatars="Bangsawan Joseon|gat:#1d1d22,hanbok:#cfe0ea;Penari Kipas|hanbok:#e36a8a,fan:#f2c230;Pemain Janggu|hanbok:#2f5fa8,sash:#c8322a;Bintang Musik|headphones:#f4f1ea,jacket:#7a4fa0,star_glasses:#e36a8a;Koki Kimchi|bandana:#c8322a,apron:#f4f1ea;Atlet Taekwondo|headband:#1d1d22,sash:#1d1d22,shirt:#f4f1ea;Pendaki Namsan|bucket_hat:#5f7f52,puffer:#e8742f,backpack:#2f6fae;Pelajar Seoul|bob:#2a1f1a,sweater:#d9c8a0,satchel:#8a5a36;Raja Kecil|star_crown:#d9a441,hanbok:#c8322a;Musim Dingin|earflaps:#8a5a36,puffer:#f4f1ea,scarf:#c8322a",
 facts="""Alam: Pulau Jeju terbentuk dari gunung berapi dan memiliki gua lava yang panjang.
Alam: Sekitar dua pertiga wilayah Korea Selatan berupa pegunungan.
Alam: Magpie dianggap pembawa kabar baik di Korea.
Budaya: Hanbok adalah pakaian tradisional Korea dengan rok atau celana longgar.
Budaya: Chuseok adalah hari raya panen ketika keluarga berkumpul.
Budaya: Taekwondo berasal dari Korea dan dipertandingkan di Olimpiade.
Bangunan: Hanok memakai ondol, pemanas di bawah lantai.
Bangunan: N Seoul Tower berdiri di Gunung Namsan dan tingginya sekitar 236 meter.
Makanan: Kimchi adalah sayur yang difermentasi, biasanya sawi putih dengan cabai.
Makanan: Bibimbap berarti nasi campur, dengan sayur berwarna-warni.
Bahasa: Raja Sejong memperkenalkan huruf Hangeul pada abad ke-15.
Bahasa: "Annyeong" adalah salam santai yang berarti halo.
Lambang: Bunga nasional Korea Selatan adalah mugunghwa, sejenis kembang sepatu.
Lambang: Lingkaran merah biru di bendera disebut taegeuk, lambang keseimbangan.""")

C["sg"] = dict(key="singapore", name="Singapura", en="Singapore", lon=103.8, lat=1.3, region="Asia",
 about="Kota taman di tepi laut dengan pohon super, ruko warna-warni, dan MRT.",
 trees="rain_tree coconut_palm hibiscus", yard="petak_anggrek hibiscus", wild="rain_tree coconut_palm banana",
 grass="#76b255", high="#5f9f4a", rock="#8f8a80", sand="#ead9ac", rolling=1.2, hills=[("dome",-118,-60,30,9),("dome",110,-112,30,8)],
 city=("N","towers","#cfe0e6 #9fb8c4 #e6ded0 #7f98a8","#5f6d7a",12,26), woods="rain_tree coconut_palm jungle_tree", river="E",
 road="double_bus::#3f8f5b taxi:black_cab:#2f6fae:Taksi car::#f4f1ea motorcycle::#c8402f truck::#e8b83a",
 rail="mrt:#c8322a:MRT", raised=True, water="ferry::#f4f1ea sampan:#c8402f:Tongkang",
 animals="otter monkey cat chicken pigeon", animal_names={"monkey":"Monyet Ekor Panjang"}, music="drums", parade="Parade Chingay", festival="Malam Budaya", market="Pasar Pagi", night="Pasar Malam",
 pennants="#c8322a #f4f1ea #f2c230 #3f8f9a", seasons=[("Hari Nasional",8,5,8,11,"parade festival"),("Tahun Baru Imlek",1,25,2,8,"festival")],
 landmark=dict(id="merlion", name="Merlion", title="Patung Merlion", place="Marina Bay", foot=(16,16), about="Patung berkepala singa dan bertubuh ikan yang memancarkan air, setinggi 8,6 m."),
 drives="car motorcycle bicycle bus",
 npcs="""wei|Wei|glasses:#22242a,shirt:#c8322a|chat:3|Halo, aku Wei!/MRT datang beberapa menit sekali./Jalannya bersih, ayo kita jaga.
aisyah|Aisyah|kerudung:#3f8f9a,baju_melayu:#cfe6e2|admire:3|Hai, aku Aisyah./Anggrek ini bunga nasional kami./Pohon super menyala saat malam.
uncle_lim|Paman Lim|flat_cap:#d8c49a,shirt:#f4f1ea|shop:3,rest:3|Kopi satu? Duduk, duduk./Kaya toast paling cocok dengan kopi./Dulu aku mendayung tongkang di sungai ini.
ravi|Ravi|headband:#e8742f,jersey:#f4f1ea|sport:4,play:3|Aku Ravi! Lomba lari ke taman?/Naga mosaik itu bisa dipanjat./Es potong dulu, panas!
priya|Priya|bun:#1d1d22,garland:#f2c230|visit:3|Vanakkam, aku Priya./Lampu di jalan ini cantik saat Deepavali./Aku suka menari Bharatanatyam.
marcus|Marcus|cap:#2f6fae,camera:#1d1d22|admire:3|Aku Marcus, suka memotret./Kota ini cantik dari tepi laut./Senyum! Satu, dua, tiga!
mei|Mei|pigtails:#2a1f1a,dress:#e36a8a,balloon:#c8322a|play:4|Aku Mei, umurku sebentar lagi bertambah!/Berang-berangnya lucu sekali!/Ayo main perosotan.
cikgu_tan|Bu Tan|glasses:#7a1f2b,suit:#3f6f7a|visit:3|Selamat pagi, saya Bu Tan./Kami belajar dalam empat bahasa resmi./Merlion berarti singa laut.""",
 avatars="Penjaga Taman|bucket_hat:#5f9f4a,overalls:#3f7f52,butterflies:#f2a33c;Penjual Kopi|flat_cap:#d8c49a,apron:#5a3a2a;Penari Chingay|star_crown:#d9a441,cape:#c8322a,fan:#f2c230;Gadis Peranakan|bun:#1d1d22,dress:#46b3a5,flower:#e36a8a;Insinyur MRT|helmet:#f4f1ea,vest:#e8742f;Koki Hawker|bandana:#c8322a,apron:#f4f1ea;Pelancong|sunglasses:#1d1d22,shirt:#f2c230,camera:#1d1d22;Penari Bharatanatyam|bun:#1d1d22,garland:#f2c230,thai_silk:#c8322a;Pembalap Malam|helmet:#c8322a,jacket:#1d1d22;Ilmuwan Muda|goggles:#46b3a5,lab_coat:#f4f1ea",
 facts="""Alam: Singapura terdiri atas satu pulau utama dan puluhan pulau kecil.
Alam: Berang-berang liar kini hidup di sungai dan taman kota Singapura.
Alam: Cagar Alam Bukit Timah melindungi hutan hujan di tengah kota.
Budaya: Penduduk Singapura merayakan Imlek, Idulfitri, Deepavali, dan Natal.
Budaya: Parade Chingay menampilkan kostum dan kendaraan hias.
Bangunan: Patung Merlion berkepala singa dan bertubuh ikan, tingginya 8,6 meter.
Bangunan: Pohon super di Gardens by the Bay mengumpulkan tenaga surya dan ditumbuhi tanaman.
Bangunan: Rumah Peranakan dihiasi ubin berwarna dan jendela kayu.
Makanan: Nasi ayam Hainan adalah salah satu hidangan paling terkenal di Singapura.
Makanan: Pusat jajanan hawker diakui UNESCO sebagai warisan budaya takbenda pada tahun 2020.
Bahasa: Singapura memiliki empat bahasa resmi: Inggris, Melayu, Mandarin, dan Tamil.
Bahasa: Nama Singapura berasal dari bahasa Sanskerta yang berarti Kota Singa.
Lambang: Bunga nasional Singapura adalah anggrek Vanda Miss Joaquim.
Lambang: Lima bintang di bendera melambangkan demokrasi, perdamaian, kemajuan, keadilan, dan persamaan.""")

C["th"] = dict(key="thailand", name="Thailand", en="Thailand", lon=101, lat=15.5, region="Asia",
 about="Rumah panggung beratap lancip, pasar apung, gajah, dan bukit karst di laut.",
 trees="coconut_palm rain_tree yellow_ipe", yard="banana hibiscus", wild="jungle_tree coconut_palm banana",
 grass="#7ab552", high="#5a9a4a", rock="#b0a896", sand="#eedcab", rolling=1.6, hills=[("karst",-60,-126,17,26),("karst",-22,-132,14,31),("karst",24,-126,16,24),("karst",66,-130,18,29),("karst",126,-60,14,22),("karst",122,96,12,18),("karst",-126,92,12,20)],
 city=("E","flats","#f0dfb4 #f7f1e0 #e8c9a0","#d9a441",5,12), woods="jungle_tree coconut_palm banana", river="E",
 road="tuktuk::#2f6fae songthaew::#c8402f taxi:black_cab:#e36a8a:Taksi scooter::#3f8f5b:Skuter bus::#e8742f",
 rail="metro:#2f5fa8:Kereta_Layang", raised=True, water="longtail:#c98f5a:Perahu_Ekor_Panjang longtail:#3f8f7a:Perahu_Wisata",
 animals="elephant chicken cat peacock monkey", animal_names={"monkey":"Monyet Ekor Panjang"}, music="ranat", parade="Parade Songkran", festival="Loy Krathong", market="Pasar Pagi", night="Pasar Malam",
 pennants="#c8322a #f4f1ea #2f3f8a #d9a441", seasons=[("Songkran",4,11,4,17,"parade festival"),("Loy Krathong",11,1,11,20,"festival")],
 landmark=dict(id="wat_arun", name="Wat Arun", title="Wat Arun, Kuil Fajar", place="Bangkok", about="Kuil di tepi Sungai Chao Phraya. Prang tengahnya dihiasi pecahan porselen yang berkilau saat fajar.", fixed=(-108,-6,90), quiet="Halaman Wat Arun. Suasana di sini tenang."),
 drives="tuktuk scooter bicycle bus",
 npcs="""somchai|Somchai|headband:#f2c230,shirt:#2f6fae|chat:3|Sawasdee! Aku Somchai./Mau naik tuktuk keliling kota?/Pasar apung ramai sejak pagi.
malee|Malee|thai_silk:#7a4fa0,flower:#f4f1ea|admire:4|Halo, aku Malee./Sutra ini ditenun ibuku./Bunga melati wangi, ya?
lung_chai|Paman Chai|caping:#d9b86a,sarong:#8a3f2a|feed:4,nap:2|Gajah ini suka pisang dan tebu./Pelan-pelan saja, tidak perlu buru-buru./Sawah hijau membuat hati tenang.
nok|Nok|pigtails:#1d1d22,garland:#f2c230|play:4|Aku Nok, artinya burung!/Ciprat-cipratan air saat Songkran seru!/Kejar aku sampai air mancur!
prasert|Prasert|chef:#f4f1ea,apron:#c8322a|shop:4|Tom yum segar, asam, dan hangat!/Sedikit cabai saja untukmu./Aku menumbuk som tam setiap hari.
dao|Dao|bun:#1d1d22,lei:#e36a8a|visit:3|Aku Dao, artinya bintang./Aku belajar menari khon./Ukiran kuil itu indah sekali.
krit|Krit|headband:#c8322a,medal:#d9a441|sport:5|Aku Krit. Ayo main sepak takraw!/Bola rotannya jangan sampai jatuh./Hormat kepada guru dulu.
kru_ploy|Bu Ploy|glasses:#22242a,dress:#3f8f9a|visit:3|Selamat datang, saya Bu Ploy./Kalau menyapa, satukan telapak tangan./Nama lengkap Bangkok panjang sekali!""",
 avatars="Penari Khon|star_crown:#d9a441,thai_silk:#2f7f52;Penari Kipas Lanna|thai_silk:#e36a8a,flower:#f4f1ea,umbul:#f2c230;Pengemudi Tuktuk|cap:#c8322a,vest:#2f6fae;Penjual Pasar Apung|caping:#d9b86a,sarong:#7a4fa0,basket:#c99f5c;Koki Tom Yum|chef:#f4f1ea,apron:#c8322a;Atlet Takraw|headband:#2f5fa8,jersey:#f4f1ea;Penjaga Gajah|bandana:#8a3f2a,shirt:#5f7f52;Penyelam Andaman|goggles:#46b3a5,tuft:#1d1d22,surfboard:#f2c230;Pembuat Payung|straw_hat:#e2c27a,payung:#c8322a,apron:#f4f1ea;Putri Teratai|bun:#1d1d22,garland:#e36a8a,wings:#f2a9c0",
 facts="""Alam: Gajah Asia adalah hewan nasional Thailand.
Alam: Teluk Phang Nga terkenal dengan bukit kapur yang menjulang dari laut.
Budaya: Songkran, tahun baru Thailand, dirayakan dengan saling menyiram air.
Budaya: Saat Loy Krathong, perahu kecil berisi bunga dan lilin dihanyutkan di air.
Budaya: Orang Thailand menyapa dengan wai, menyatukan telapak tangan dan menunduk.
Budaya: Khon adalah drama tari bertopeng dan diakui UNESCO.
Bangunan: Wat Arun berarti Kuil Fajar dan berdiri di tepi Sungai Chao Phraya.
Bangunan: Menara kuil Wat Arun dihiasi kepingan porselen.
Makanan: Tom yum adalah sup asam pedas dengan serai dan daun jeruk.
Makanan: Ketan mangga adalah hidangan penutup dengan santan.
Bahasa: Bahasa Thai memiliki lima nada. Nada yang berbeda mengubah arti kata.
Bahasa: "Sawasdee" berarti halo.
Lambang: Bunga nasional Thailand adalah ratchaphruek yang berwarna kuning.
Lambang: Bendera Thailand bergaris merah, putih, biru, putih, dan merah.""")

C["cn"] = dict(key="china", name="Tiongkok", en="China", lon=108, lat=34, region="Asia",
 about="Rumah berhalaman, tulou bundar, panda di hutan bambu, dan Tembok Besar di punggung bukit.",
 trees="pine cherry_tree bamboo", yard="bamboo cherry_tree", wild="bamboo pine rock",
 grass="#8bae60", high="#7f9455", rock="#a89a80", sand="#dccb9c", rolling=2.6, hills=[("karst",20,-132,18,30),("karst",56,-126,15,24),("karst",-30,-134,16,26),("dome",126,-70,30,12)], ramp=True,
 city=("E","towers","#dfe0dc #c9b8a0 #b9c6cc #e6d6bc","#5f6468",9,20), woods="pine bamboo", river="E",
 road="ape::#c8402f:Becak_Motor car::#c8322a taxi:black_cab:#d9b43a:Taksi bus::#3f8f5b bicycle::#2f6fae",
 rail="bullet:#c8322a:Kereta_Cepat train:#3f7f5a:Kereta_Kota", water="junk:#8a5a36:Jung canoe:#8a7a4a:Rakit_Sungai",
 animals="panda crane duck cat rabbit", music="erhu", parade="Tari Naga", festival="Festival Lentera", market="Pasar Pagi", night="Pasar Lentera",
 pennants="#c8322a #f2c230 #c8322a #d9a441", seasons=[("Festival Musim Semi",1,25,2,12,"parade festival"),("Festival Pertengahan Musim Gugur",9,15,9,30,"festival"),("Hari Nasional",10,1,10,7,"parade festival")],
 landmark=dict(id="great_wall", name="Tembok Besar", title="Tembok Besar Tiongkok", place="Badaling", about="Sepenggal Tembok Besar dengan menara jaganya, naik mengikuti punggung bukit di barat. Seluruh temboknya ribuan kilometer.", fixed=(-110,0,0)),
 drives="car ape bicycle bus",
 npcs="""li_wei|Li Wei|tangzhuang:#c8322a|chat:3|Ni hao! Aku Li Wei./Tembok Besar terasa panjang tanpa ujung./Ayo minum teh dulu.
xiao_mei|Xiao Mei|pigtails:#1d1d22,tangzhuang:#e36a8a|play:4|Aku Xiao Mei!/Lentera kelinciku menyala, lihat!/Panda itu tidur lagi.
kakek_zhang|Kakek Zhang|cap:#3a3a42,tangzhuang:#5a6a7a|nap:2,sport:2|Tai chi setiap pagi membuat sehat./Pelan, tarik napas, dorong./Catur ini belum selesai sejak kemarin.
chen|Chen|chef:#f4f1ea,apron:#c8322a|shop:4|Baozi hangat baru matang!/Pangsit dilipat seperti uang kuno./Mau saus cuka atau kecap?
fang|Fang|bun:#1d1d22,fan:#c8322a|admire:4|Aku Fang, suka kaligrafi./Tinta, kuas, kertas, lalu tenang./Bunga plum mekar saat dingin.
hao|Hao|headphones:#c8322a,jacket:#2f6fae|visit:3|Aku Hao. Keretanya cepat sekali!/Layang-layangku berbentuk naga./Kota dan bukit terlihat dari menara jaga.
jing|Jing|headband:#f2c230,jersey:#c8322a|sport:5|Aku Jing. Main tenis meja, yuk!/Pukulanku cepat, siap?/Bagus! Sekali lagi!
bu_wang|Bu Wang|glasses:#22242a,suit:#7a3a3a|visit:3|Selamat datang, saya Bu Wang./Kertas ditemukan di Tiongkok, lho./Hari ini kita belajar huruf 'gunung'.""",
 avatars="Penari Naga|headband:#f2c230,tangzhuang:#c8322a,sash:#d9a441;Putri Lentera|bun:#1d1d22,tangzhuang:#e36a8a,lantern:#c8322a;Guru Tai Chi|cap:#3a3a42,tangzhuang:#f4f1ea;Koki Pangsit|chef:#f4f1ea,apron:#c8322a;Penjaga Panda|bucket_hat:#5f7f52,overalls:#3f6f4a,leaves:#5f9f4a;Ahli Kaligrafi|glasses:#22242a,tangzhuang:#2f3f5a;Penjelajah Tembok|explorer:#a89a6a,backpack:#c8322a,camera:#1d1d22;Pemain Tenis Meja|headband:#c8322a,jersey:#f2c230,medal:#d9a441;Astronaut Cilik|helmet:#f4f1ea,jacket:#dfe6e8,stars:#f2c230;Penari Kipas|pigtails:#1d1d22,fan:#f2c230,dress:#46b3a5",
 facts="""Alam: Panda raksasa hidup liar hanya di Tiongkok dan terutama makan bambu.
Alam: Sungai Yangtze adalah sungai terpanjang di Asia.
Alam: Gunung Everest berada di perbatasan Tiongkok dan Nepal.
Budaya: Pada Festival Musim Semi, keluarga berkumpul dan memasang hiasan merah.
Budaya: Tari naga dimainkan bersama oleh banyak orang yang menggerakkan tongkat.
Budaya: Kertas, kompas, dan percetakan termasuk penemuan penting dari Tiongkok kuno.
Bangunan: Tembok Besar dibangun selama berabad-abad dan panjang seluruhnya lebih dari 20.000 kilometer.
Bangunan: Tulou di Fujian adalah rumah tanah bundar yang dihuni banyak keluarga.
Bangunan: Siheyuan adalah rumah yang mengelilingi halaman tengah.
Makanan: Pangsit sering dibuat bersama keluarga menjelang tahun baru.
Makanan: Teh telah diminum di Tiongkok selama ribuan tahun.
Bahasa: "Ni hao" berarti halo dalam bahasa Mandarin.
Lambang: Panda dikenal sebagai lambang persahabatan dan pelestarian alam.
Lambang: Bendera Tiongkok berwarna merah dengan lima bintang kuning.""")

C["tr"] = dict(key="turkey", name="Turki", en="Turkey", lon=34, lat=39, region="Asia",
 about="Cerobong peri dan balon udara, rumah Safranbolu, bazar berkubah, dan selat yang ramai.",
 trees="cypress plane_tree tulips", yard="tulips pot_lemon", wild="cypress olive_tree rock",
 grass="#9fb066", high="#b3a570", rock="#dcc4a0", sand="#e6d4a8", rolling=2.6, hills=[("karst",-50,-126,9,17),("karst",-34,-130,8,20),("karst",-18,-124,8,15),("karst",2,-130,9,19),("mesa",48,-130,36,13),("dome",122,-90,34,14)],
 city=("E","hips","#f3ead6 #e8c9a0 #dfae8a #f0dcc0","#c4633f #a8503a",4,9), woods="cypress plane_tree", river="E",
 road="minibus::#f2c230:Dolmuş taxi:black_cab:#f2b632:Taksi car::#c8402f bus::#2f6fae truck::#5f7f8a",
 rail="tram:#a8232f:Trem_Nostalgia", water="ferry::#f4f1ea fishing_boat:#c8402f:Perahu_Nelayan",
 animals="kangal cat sheep seagull goat", music="saz", parade="Parade Mehter", festival="Malam Halay", market="Pasar Pagi", night="Bazar Malam",
 pennants="#c8322a #f4f1ea #2f7f8a #c8322a", seasons=[("Hari Anak Nasional",4,21,4,25,"parade festival"),("Hari Republik",10,27,10,30,"parade festival"),("Musim Tulip",4,1,4,20,"festival")],
 landmark=dict(id="hagia_sophia", name="Hagia Sophia", title="Hagia Sophia", place="Istanbul", about="Bangunan suci dengan kubah besar yang selesai pada tahun 537. Kini menjadi masjid dan terbuka bagi pengunjung.", fixed=(-108,-6,90), quiet="Halaman Hagia Sophia. Suasana di sini tenang."),
 drives="car minibus bicycle bus",
 npcs="""emre|Emre|fez:#a8232f,vest:#1d1d22|chat:3|Merhaba! Aku Emre./Balon udara naik saat matahari terbit./Tehnya disajikan dalam gelas tulip.
elif|Elif|kerudung:#2f8fa8,dress:#f0dcc0|admire:4|Halo, aku Elif./Tulip ini kutanam sendiri./Aku melukis ubin Iznik.
dede|Kakek Hasan|flat_cap:#5a5f66,sweater:#8a5a36|rest:3,feed:3|Duduklah, main tavla dengan kakek./Kucing di sini milik semua orang./Dulu trem itu ditarik kuda.
deniz|Deniz|striped_shirt:#2f6fae,sailor:#2f4f7a|play:4|Aku Deniz, artinya laut!/Camar suka mencuri simit./Ayo balapan ke dermaga!
aylin|Aylin|chef:#f4f1ea,apron:#c8322a|shop:4|Simit hangat, taburan wijen!/Baklava ini berlapis-lapis./Mau ayran dingin?
baris|Barış|beret:#2f4f7a,guitar:#b5713a|visit:3|Aku Barış, pemain saz./Lagu ini dari kampungku./Bazar ini labirin yang menyenangkan.
kaan|Kaan|headband:#c8322a,jersey:#f4f1ea|sport:5|Aku Kaan. Siap tanding?/Tendang ke pojok gawang!/Kerja sama itu kuncinya.
bu_zeynep|Bu Zeynep|glasses:#22242a,suit:#7a3a4a|visit:3|Selamat pagi, saya Bu Zeynep./Istanbul berada di dua benua./Ayo baca peta bersama.""",
 avatars="Pemusik Mehter|fez:#a8232f,vest:#d9a441,sash:#c8322a;Pelukis Ubin|kerudung:#2f8fa8,apron:#f4f1ea;Penjual Es Krim|fez:#a8232f,apron:#f4f1ea,vest:#8a1f2f;Pilot Balon|goggles:#c8a05a,jacket:#8a5a36,balloon:#c8322a;Penari Halay|kerudung:#c8322a,kaftan:#d9a441;Nelayan Bosporus|beanie:#2f4f7a,puffer:#e8742f;Penenun Kilim|bandana:#8a1f2f,dress:#c98f5a;Pencinta Kucing|bob:#5a3a2a,sweater:#46b3a5,hearts:#e36a8a;Arkeolog Muda|explorer:#a89a6a,satchel:#6b4226,shirt:#d8c49a;Putri Tulip|star_crown:#d9a441,kaftan:#c8322a,flower:#f2c230",
 facts="""Alam: Cerobong peri di Kapadokia terbentuk dari batu vulkanik yang terkikis angin dan air.
Alam: Istanbul terletak di dua benua, Asia dan Eropa.
Alam: Teras putih Pamukkale terbentuk dari endapan mineral air panas.
Budaya: Turki merayakan Hari Anak setiap 23 April.
Budaya: Manik mata biru, nazar boncuğu, dianggap pembawa perlindungan.
Budaya: Karagöz adalah wayang bayangan tradisional Turki.
Bangunan: Hagia Sophia selesai dibangun pada tahun 537 dan terkenal dengan kubahnya yang besar.
Bangunan: Grand Bazaar di Istanbul termasuk pasar beratap tertua dan terbesar di dunia.
Bangunan: Rumah kayu Safranbolu dilindungi sebagai Warisan Dunia UNESCO.
Makanan: Baklava dibuat dari lapisan adonan tipis, kacang, dan sirup.
Makanan: Teh Turki disajikan dalam gelas kecil berbentuk tulip.
Bahasa: "Merhaba" berarti halo dan "teşekkürler" berarti terima kasih.
Lambang: Tulip adalah bunga yang lekat dengan Turki dan seni ubinnya.
Lambang: Bendera Turki bergambar bulan sabit dan bintang putih di atas merah.""")

C["ae"] = dict(key="uae", name="Uni Emirat Arab", en="United Arab Emirates", lon=54.4, lat=24.2, region="Asia",
 about="Menara tertinggi di dunia di antara bukit pasir, menara angin, dan pelabuhan dhow.",
 trees="date_palm acacia desert_shrub", yard="date_palm lavender", wild="date_palm desert_shrub acacia rock",
 grass="#d9bd84", high="#d8a768", rock="#c08a5a", sand="#f0dcae", rolling=2.6, hills=[("dune",-60,-122,46,9),("dune",30,-128,56,11),("dune",-118,-60,32,8),("dune",120,-96,36,10),("ridge",100,-136,44,20)],
 city=("E","towers","#cfe0e6 #9fc0cc #e6dcc4 #7fa3b5","#8a9aa3",13,30), woods="date_palm acacia", river=None,
 road="suv::#f4f1ea taxi::#e8dcc0 car::#c8322a bus::#c8322a pickup::#8a9aa3",
 rail="metro:#2f8fa8:Metro_Dubai", raised=True, water="dhow:#a8743f:Dhow motorboat:#f4f1ea:Abra",
 animals="oryx camel gazelle flamingo cat", music="samri", parade="Al-Ayyala", festival="Malam Festival", market="Souk Pagi", night="Souk Malam", rolls=True,
 pennants="#c8322a #2f7f4a #f4f1ea #1d1d22", seasons=[("Eid Al Etihad",12,1,12,4,"parade festival"),("Hari Bendera",11,2,11,4,"parade")],
 landmark=dict(id="burj_khalifa", name="Burj Khalifa", title="Burj Khalifa", place="Dubai", foot=(20,18), about="Bangunan tertinggi di dunia, 828 m, dengan bentuk yang terinspirasi bunga gurun."),
 drives="car suv bicycle bus",
 npcs="""rashid|Rashid|ghutra:#f4f1ea,thobe:#f4f1ea|chat:3|Marhaba! Aku Rashid./Menara itu terlihat dari gurun./Kopi Arab dan kurma, silakan.
maryam|Maryam|kerudung:#1d1d22,dress:#7a4fa0|admire:4|Halo, aku Maryam./Air mancurnya menari mengikuti musik./Aku menghias tangan dengan henna.
jaddi|Kakek Saif|ghutra:#c8322a,thobe:#e8dcc0|rest:3,feed:3|Dulu aku menyelam mencari mutiara./Dhow ini dibuat tanpa gambar./Unta itu bernama Layla.
hamdan|Hamdan|cap:#2f7f4a,hoodie:#f4f1ea|play:4|Aku Hamdan! Balapan pasir?/Elangku terbang cepat sekali./Ayo cari kerang di pantai.
noura|Noura|kerudung:#46b3a5,apron:#f4f1ea|shop:4|Luqaimat manis baru matang!/Karak hangat dengan kapulaga./Ambil kurma, jangan malu.
arjun|Arjun|helmet:#f2c230,vest:#e8742f|visit:3|Aku Arjun, insinyur menara./Lift menaranya cepat sekali./Kami bekerja sebelum panas.
sultan|Sultan|headband:#c8322a,jersey:#2f7f4a|sport:5|Aku Sultan. Ayo bermain!/Panas? Main sore saja./Operan bagus!
bu_hessa|Bu Hessa|glasses:#22242a,kerudung:#7a3a4a|visit:3|Selamat datang, saya Bu Hessa./Negeri ini terdiri atas tujuh emirat./Perpustakaan sejuk, ayo masuk.""",
 avatars="Tuan Rumah|ghutra:#f4f1ea,thobe:#f4f1ea;Penari Ayyala|ghutra:#c8322a,thobe:#e8dcc0,sash:#8a5a36;Penyelam Mutiara|goggles:#46b3a5,sarong:#f4f1ea;Pelatih Elang|ghutra:#e8d9b5,satchel:#6b4226;Astronaut Emirat|helmet:#f4f1ea,jacket:#2f5fa8,stars:#f2c230;Arsitek Menara|helmet:#f2c230,suit:#5a6a7a;Putri Henna|kerudung:#8a1f2f,kaftan:#d9a441;Peselancar Pasir|sunglasses:#1d1d22,bandana:#e8742f,surfboard:#f2c230;Penyaji Karak|taqiyah:#f4f1ea,apron:#8a5a36;Penjaga Oriks|bucket_hat:#d8c49a,vest:#7f8a5a",
 facts="""Alam: Oriks Arab diselamatkan dari kepunahan dan kini hidup lagi di gurun.
Alam: Rub al-Khali, sebagian di antaranya di Emirat, adalah gurun pasir yang sangat luas.
Alam: Hutan bakau tumbuh di pesisir Abu Dhabi dan menjadi rumah flamingo.
Budaya: Memelihara elang adalah tradisi lama yang diakui UNESCO.
Budaya: Sebelum minyak ditemukan, banyak orang menyelam mencari mutiara.
Budaya: Al-Ayyala adalah pertunjukan dengan barisan penari, genderang, dan puisi.
Bangunan: Burj Khalifa tingginya 828 meter, bangunan tertinggi di dunia.
Bangunan: Barjeel, menara angin, menyejukkan rumah sebelum ada pendingin ruangan.
Bangunan: Uni Emirat Arab terdiri atas tujuh emirat dan berdiri pada tahun 1971.
Makanan: Luqaimat adalah bola adonan goreng yang disiram sirup kurma.
Makanan: Kopi Arab dituang dari dallah dan disajikan dengan kurma.
Bahasa: "Shukran" berarti terima kasih dalam bahasa Arab.
Lambang: Pohon ghaf adalah pohon nasional Uni Emirat Arab.
Lambang: Bendera Emirat berwarna merah, hijau, putih, dan hitam.""")
