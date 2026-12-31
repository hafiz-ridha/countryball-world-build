"""The new countries of the Americas and Oceania. Read by make.py."""
C = {}
C["us"] = dict(key="united_states", name="Amerika Serikat", en="United States", lon=-98, lat=39.5, region="Amerika",
 about="Kota pencakar langit, bus sekolah kuning, lumbung merah, dan Patung Liberty.",
 trees="maple_tree oak tulips", yard="kebun_labu maple_tree", wild="oak pine maple_tree rock",
 grass="#7fae55", high="#a8945a", rock="#b5633f", sand="#e4d3a4", rolling=2.4, hills=[("mesa",-66,-128,26,22),("mesa",60,-132,32,27),("mesa",14,-138,22,18),("dome",-122,-70,28,10)],
 city=("E","towers","#9fb4c0 #b8604a #d8c8a8 #7f98a8","#5f6d7a",12,28), woods="maple_tree oak pine", river="E",
 road="taxi:black_cab:#f2c230:Taksi_Kuning school_bus::#f2b632 pickup::#2f5fa8 food_truck::#c8402f car::#c8322a",
 rail="train:#8a959c:Kereta_Bawah_Tanah locomotive:#2f4f7a:Kereta_Amerika", water="ferry::#e8742f motorboat:#f4f1ea:Perahu_Motor",
 animals="squirrel turkey horse cat goose", music="banjo", parade="Parade Balon", festival="Konser Musim Panas", market="Pasar Tani", night="Pasar Malam",
 pennants="#c8322a #f4f1ea #2f4f8a #f2c230", seasons=[("Hari Kemerdekaan",7,2,7,5,"parade festival"),("Thanksgiving",11,22,11,29,"parade"),("Festival Labu",10,20,10,31,"festival")],
 landmark=dict(id="statue_of_liberty", name="Patung Liberty", title="Patung Liberty", place="New York", foot=(16,16), about="Patung tembaga setinggi 93 m bersama alasnya, hadiah dari rakyat Prancis tahun 1886."),
 drives="car pickup bicycle bus",
 npcs="""jake|Jake|cowboy:#8a5a36,shirt:#c8322a|chat:3|Howdy! Aku Jake./Di peternakan, matahari bangun duluan./Negeri ini luas sekali.
maya|Maya|curls:#2a1f1a,hoodie:#7a4fa0|play:4|Aku Maya! Ayo main basket!/Bus sekolah kuning sudah datang./Pancake untuk sarapan!
grandma_sue|Nenek Sue|bun:#c9c5be,apron:#e36a8a|shop:2,feed:3|Pai apelku baru matang./Tupai itu mencuri kacangku lagi./Duduk di beranda, yuk.
marcus_j|Miles|headphones:#26282e,jacket:#c8322a,guitar:#8a5a36|visit:3|Aku Miles, pemain jazz./Musik jazz lahir di New Orleans./Dengar terompetnya!
rosa|Rosa|chef:#f4f1ea,apron:#c8402f|shop:4|Hot dog atau hamburger?/Truk makananku keliling kota./Mustarnya banyak? Siap!
aiyana|Aiyana|headband:#2f7f8a,poncho:#c98f5a|admire:4|Aku Aiyana dari bangsa Navajo./Ngarai merah menyimpan cerita leluhur./Tenun ini buatan nenekku.
tyler|Tyler|cap:#2f4f8a,jersey:#f4f1ea|sport:5|Aku Tyler. Bisbol, siap?/Pukul, lalu lari ke base pertama!/Topimu keren.
ms_lee|Bu Lee|glasses:#22242a,lab_coat:#f4f1ea|visit:3|Selamat pagi, saya Bu Lee, ilmuwan./Roket kami terbang ke bulan pada 1969./Lima puluh bintang, lima puluh negara bagian.""",
 avatars="Koboi|cowboy:#8a5a36,bandana:#c8322a,vest:#6b4226;Astronaut|helmet:#f4f1ea,jacket:#f4f1ea,stars:#f2c230;Pemain Basket|headband:#c8322a,jersey:#2f4f8a;Pemusik Jazz|top_hat:#26282e,suit:#26282e,sunglasses:#26282e;Bintang Film|sunglasses:#26282e,dress:#c8322a,star_crown:#d9a441;Peselancar California|surfboard:#46b3a5,shirt:#f2c230;Penjaga Taman Nasional|safari:#8a7a4a,bucket_hat:#6b5a3a;Pemandu Sorak|pigtails:#d9a441,jersey:#c8322a,flower:#f4f1ea;Petani Jagung|straw_hat:#e2c27a,overalls:#2f4f7a;Pahlawan Super|cape:#c8322a,star_glasses:#2f4f8a",
 facts="""Alam: Grand Canyon dipahat oleh Sungai Colorado selama jutaan tahun.
Alam: Yellowstone, didirikan pada 1872, adalah taman nasional pertama di dunia.
Alam: Pohon sequoia raksasa di California termasuk makhluk hidup terbesar.
Budaya: Musik jazz lahir di New Orleans.
Budaya: Pada tahun 1969, Neil Armstrong menjadi manusia pertama yang berjalan di Bulan.
Budaya: Ratusan bangsa penduduk asli Amerika memiliki bahasa dan budayanya sendiri.
Budaya: Bola basket diciptakan di Massachusetts pada tahun 1891.
Bangunan: Patung Liberty adalah hadiah dari Prancis dan diresmikan pada tahun 1886.
Bangunan: Jembatan Golden Gate di San Francisco berwarna jingga kemerahan.
Makanan: Pai labu dan kalkun sering disajikan saat Thanksgiving.
Makanan: Pancake dengan sirup maple adalah sarapan yang disukai banyak orang.
Bahasa: Bahasa yang paling banyak dipakai adalah Inggris, diikuti Spanyol.
Lambang: Elang botak adalah burung nasional Amerika Serikat.
Lambang: Lima puluh bintang di bendera mewakili lima puluh negara bagian.""")

C["ca"] = dict(key="canada", name="Kanada", en="Canada", lon=-100, lat=56, region="Amerika",
 about="Kabin kayu di tepi danau, hutan maple merah, rink hoki, dan CN Tower.",
 trees="maple_tree snow_pine birch", yard="maple_tree pine", wild="pine maple_tree snow_pine rock",
 grass="#7fa85c", high="#6f8a55", rock="#8f949a", sand="#d8cca4", rolling=3.0, snow=19, deep=20, hills=[("peak",-52,-136,40,34),("peak",4,-140,46,42),("peak",60,-134,40,33),("dome",126,-90,28,11),("dome",-122,-70,28,12)],
 city=("E","slabs","#c9d6dc #b8604a #e6ddca #8fa8b5","#4a5560",7,16), woods="pine maple_tree snow_pine birch", river="E",
 road="pickup::#c8322a car::#2f6fae bus::#c8322a school_bus::#f2b632 truck::#3f7f52",
 rail="tram:#c8322a:Trem_Kota train:#f2c230:Kereta_Lintas", water="canoe:#c8322a:Kano fishing_boat:#2f6fae:Perahu_Nelayan",
 animals="moose beaver goose squirrel st_bernard", animal_names={"st_bernard":"Anjing Newfoundland Belang"}, music="fiddle", parade="Parade Musim Dingin", festival="Malam Api Unggun", market="Pasar Tani", night="Pasar Musim Dingin", snowy=4,
 pennants="#c8322a #f4f1ea #c8322a #2f6fae", seasons=[("Hari Kanada",6,29,7,3,"parade festival"),("Karnaval Musim Dingin",2,1,2,16,"parade festival"),("Panen Maple",3,10,4,5,"market festival")],
 landmark=dict(id="cn_tower", name="CN Tower", title="CN Tower", place="Toronto", foot=(16,16), about="Menara setinggi 553 m dengan lantai kaca, pernah menjadi bangunan tertinggi di dunia."),
 drives="car pickup bicycle bus",
 npcs="""liam|Liam|beanie:#c8322a,puffer:#c8322a|chat:3|Hai! Aku Liam, eh?/Maaf! Eh, terima kasih!/Danau membeku, hoki dimulai.
emma|Emma|earflaps:#8a5a36,sweater:#f4f1ea|admire:4|Halo, aku Emma./Daun maple merah untuk buku harianku./Aurora menari di utara.
grandpa_joe|Kakek Joe|flat_cap:#6a3a2a,shirt:#c8322a|feed:4,rest:2|Sirup maple butuh banyak getah./Berang membangun bendungan lagi./Cerita beruang? Duduk dulu.
zoe|Zoé|pigtails:#8a5a36,raincoat:#2f6fae|play:4|Bonjour, aku Zoé dari Québec!/Perang bola salju, siap?/Kanoku kuberi nama Bintang.
noah|Noah|chef:#f4f1ea,apron:#c8322a|shop:4|Poutine: kentang, keju, saus!/BeaverTails manis dan hangat./Cokelat panas dengan marshmallow.
kiviaq|Kiviaq|earflaps:#f4f1ea,puffer:#46b3a5|visit:3|Aku Kiviaq dari Nunavut./Inuksuk menunjukkan jalan./Di utara, malam musim panas terang.
ethan|Ethan|helmet:#f4f1ea,jersey:#c8322a,hockey:#8a5a36|sport:5|Aku Ethan. Ambil tongkat hokimu!/Oper, tembak, gol!/Lakros juga olahraga nasional kami.
ms_singh|Bu Singh|glasses:#22242a,turban:#e8742f,suit:#4a5a6a|visit:3|Selamat pagi, saya Bu Singh./Kami belajar bahasa Inggris dan Prancis./Kanada punya danau yang sangat banyak.""",
 avatars="Pemain Hoki|helmet:#f4f1ea,jersey:#c8322a,hockey:#8a5a36;Penebang Kayu|beanie:#c8322a,shirt:#c8322a,overalls:#2f4f7a;Pembuat Sirup Maple|flat_cap:#6a3a2a,apron:#c98f5a,maple:#c8322a;Penunggang Kuda Merah|cowboy:#8a6a4a,jacket:#c8322a;Pendayung Kano|bucket_hat:#5f7f52,vest:#e8742f;Penjelajah Kutub|earflaps:#f4f1ea,puffer:#2f6fae,snowflakes:#f4f1ea;Pengamat Aurora|beanie:#7a4fa0,scarf:#46b3a5,stars:#9fe0c0;Pemain Biola|flat_cap:#26282e,vest:#7a4a2a,guitar:#a8683a;Pesky Berang|earflaps:#7a4f32,overalls:#c8322a;Peselancar Salju|goggles:#f2c230,puffer:#e36a8a,beanie:#26282e",
 facts="""Alam: Kanada adalah negara terluas kedua di dunia.
Alam: Kanada memiliki danau yang lebih banyak daripada negara lain mana pun.
Alam: Air Terjun Niagara berada di perbatasan Kanada dan Amerika Serikat.
Alam: Aurora borealis sering terlihat di langit utara.
Budaya: Hoki es adalah olahraga musim dingin nasional, lakros olahraga musim panasnya.
Budaya: Orang Inuit, First Nations, dan Métis adalah penduduk asli Kanada.
Bangunan: CN Tower di Toronto tingginya 553 meter.
Bangunan: Kota Tua Québec memiliki tembok kota yang dilindungi UNESCO.
Makanan: Kanada menghasilkan sebagian besar sirup maple dunia.
Makanan: Poutine adalah kentang goreng dengan keju dan saus daging.
Bahasa: Bahasa resminya adalah Inggris dan Prancis.
Bahasa: Nama Kanada berasal dari kata Iroquois "kanata" yang berarti desa.
Lambang: Daun maple merah berada di tengah bendera Kanada.
Lambang: Berang adalah hewan nasional Kanada.""")
C["ca"]["animal_names"] = {}

C["mx"] = dict(key="mexico", name="Meksiko", en="Mexico", lon=-102, lat=23.5, region="Amerika",
 about="Rumah warna-warni Guanajuato, papel picado, kaktus raksasa, dan Chichén Itzá.",
 trees="jacaranda saguaro agave", yard="kebun_kaktus agave", wild="saguaro agave desert_shrub rock",
 grass="#b5ae60", high="#a8935a", rock="#a87a55", sand="#ecd6a2", rolling=2.6, snow=33, hills=[("cone",-54,-134,44,30),("cone",30,-138,46,40),("dome",-122,-76,28,11),("mesa",128,-92,24,13)],
 city=("E","flats","#e8a04a #e8889a #7fb8b0 #f2cf7a #c8604a","#d8622f",3,8), woods="saguaro agave acacia_tree", river="E",
 road="vocho:bubble:#3f8f5b:Taksi_Vocho pickup::#c8322a minibus::#f4f1ea:Pesero car::#2f7f8a truck::#e8742f",
 rail="tram:#e8742f:Kereta_Kota", water="trajinera:#c8322a:Trajinera fishing_boat:#2f7f8a:Perahu_Nelayan",
 animals="donkey xolo chicken flamingo goat", music="mariachi", parade="Pawai Catrina", festival="Fiesta Mariachi", market="Tianguis Pagi", night="Mercado Malam",
 pennants="#3f8f5b #f4f1ea #c8322a #e36a8a", seasons=[("Hari Kemerdekaan",9,14,9,17,"parade festival"),("Día de Muertos",10,30,11,3,"parade festival"),("Las Posadas",12,16,12,24,"festival")],
 landmark=dict(id="chichen_itza", name="Chichén Itzá", title="El Castillo di Chichén Itzá", place="Yucatán", foot=(18,18), about="Piramida bangsa Maya setinggi sekitar 30 m. Jumlah anak tangganya 365, seperti hari dalam setahun."),
 drives="car pickup bicycle bus",
 npcs="""diego|Diego|sombrero:#d9a441,poncho:#c8322a|chat:3|¡Hola! Aku Diego./Rumahku yang merah muda, di atas bukit./Hari ini pesta, setiap hari pesta!
lupita|Lupita|pigtails:#1d1d22,dress:#e36a8a,flower:#f2c230|play:4|Aku Lupita! Ayo pukul piñata!/Permennya untuk semua./Putar, putar, jangan mengintip!
abuela_carmen|Abuela Carmen|bun:#c9c5be,apron:#2f7f8a|shop:2,feed:3|Tamales dibungkus daun jagung./Cokelat hangat dikocok dengan molinillo./Bunga cempasúchil menunjukkan jalan.
mateo|Mateo|sombrero:#1d1d22,suit:#1d1d22,guitar:#c98a4a|visit:3|Aku Mateo, pemain mariachi./Satu lagu untukmu? Ay ay ay!/Gitar, terompet, biola, bersama!
paco|Paco|chef:#f4f1ea,apron:#3f8f5b|shop:4|Taco dengan jeruk nipis!/Pedas sedikit, sedang, atau tidak?/Guacamole dibuat saat itu juga.
itzel|Itzel|headband:#2f7f8a,garland:#3f8f5b|admire:4|Aku Itzel, keturunan Maya./Bintang adalah kalender kami./Bayangan ular turun di tangga piramida.
santiago|Santiago|headband:#3f8f5b,jersey:#f4f1ea|sport:5|Aku Santiago. Main bola di plaza!/Tendangan salto? Lihat ini!/Wasitnya kucing saja.
maestra_ana|Bu Ana|glasses:#22242a,dress:#7a4fa0|visit:3|Selamat pagi, saya Bu Ana./Frida Kahlo melukis dirinya sendiri./Kota ini dibangun di atas danau.""",
 avatars="Mariachi|sombrero:#1d1d22,suit:#1d1d22,guitar:#c98a4a;Penari Folklorico|pigtails:#1d1d22,dress:#c8322a,flower:#f2c230;Pelukis Bunga|bun:#1d1d22,dress:#2f7f8a,garland:#e36a8a;Prajurit Elang|star_crown:#3f8f5b,cape:#d9a441;Pegulat Bertopeng|goggles:#c8322a,cape:#2f6fae;Penjual Taco|cap:#c8322a,apron:#3f8f5b;Petani Agave|sombrero:#d9b86a,shirt:#f4f1ea;Penjaga Kupu-kupu Raja|bucket_hat:#8a6a42,butterflies:#e8742f;Penabuh Marakas|sombrero:#c8322a,poncho:#2f7f8a,maracas:#f2c230;Astronom Maya|headband:#d9a441,cape:#2f5f4a,stars:#f2c230",
 facts="""Alam: Jutaan kupu-kupu raja bermigrasi ke hutan Meksiko setiap musim dingin.
Alam: Aksolotl, salamander berwajah tersenyum, berasal dari danau di Kota Meksiko.
Alam: Di Yucatán ada ribuan cenote, sumur alam berair jernih.
Budaya: Día de Muertos adalah hari untuk mengenang keluarga dengan bunga dan makanan.
Budaya: Musik mariachi diakui UNESCO sebagai warisan budaya takbenda.
Budaya: Bangsa Maya membuat kalender yang sangat teliti.
Bangunan: El Castillo di Chichén Itzá memiliki 365 anak tangga jika semua sisinya dihitung.
Bangunan: Kota Meksiko dibangun di atas ibu kota Aztek, Tenochtitlan.
Makanan: Cokelat berasal dari biji kakao yang sudah lama diminum bangsa kuno Meksiko.
Makanan: Tortilla jagung adalah dasar banyak makanan, seperti taco.
Bahasa: Bahasa Spanyol paling banyak dipakai, bersama puluhan bahasa asli seperti Nahuatl dan Maya.
Bahasa: Kata tomat, cokelat, dan alpukat berasal dari bahasa Nahuatl.
Lambang: Bendera Meksiko bergambar elang di atas kaktus.
Lambang: Dahlia adalah bunga nasional Meksiko.""")

C["br"] = dict(key="brazil", name="Brasil", en="Brazil", lon=-52, lat=-11, region="Amerika",
 about="Pantai dan bukit granit, rumah kolonial, hutan hujan, dan Kristus Penebus.",
 trees="yellow_ipe coconut_palm rain_tree", yard="hibiscus vitoria_regia", wild="jungle_tree coconut_palm banana",
 grass="#74b04a", high="#4f8f42", rock="#8f8a86", sand="#f2e0b0", rolling=2.0, hills=[("karst",36,-132,22,32),("karst",66,-126,16,21),("dome",-20,-132,46,17),("karst",124,-78,15,20),("dome",-112,-52,34,13)],
 city=("E","slabs","#f6efd8 #cfe0e2 #f2cf7a #e8b08a","#c9683f",6,15), woods="jungle_tree coconut_palm rain_tree banana", river="E", ramp_to=14,
 road="kombi:minibus:#f2c230:Kombi taxi:black_cab:#f2c230:Taksi car::#2f6fae bus::#3f8f5b motorcycle::#c8322a",
 rail="tram:#f2c230:Trem_Santa_Teresa", water="sailboat:#f2c230:Jangada motorboat:#3f8f5b:Perahu_Amazon",
 animals="capybara toucan monkey chicken flamingo", animal_names={"monkey":"Monyet Kapusin","flamingo":"Guará"}, music="samba", parade="Karnaval", festival="Malam Samba", market="Feira Pagi", night="Feira Malam",
 pennants="#3f9f5a #f2c230 #2f5fa8 #f4f1ea", seasons=[("Karnaval",2,5,2,20,"parade festival"),("Festa Junina",6,10,6,30,"festival"),("Hari Kemerdekaan",9,6,9,8,"parade")],
 landmark=dict(id="christ_the_redeemer", name="Kristus Penebus", title="Patung Kristus Penebus", place="Rio de Janeiro", about="Patung setinggi 30 m di puncak Gunung Corcovado, dengan lengan terbuka ke arah kota.", fixed=(-112,-46,90), quiet="Puncak Corcovado. Suasana di sini tenang."),
 drives="car motorcycle bicycle bus",
 npcs="""joao|João|cap:#3f9f5a,shirt:#f2c230|chat:3|Oi! Aku João./Pantai, matahari, dan air kelapa./Tudo bem? Semua baik!
beatriz|Beatriz|curls:#2a1f1a,garland:#f2c230,dress:#e36a8a|admire:4|Aku Beatriz, penari samba./Kostumku penuh bulu warna-warni./Dengar surdonya, tum tum!
vovo_lia|Vovó Lia|bun:#c9c5be,apron:#f4f1ea|shop:2,feed:3|Pão de queijo hangat, ambil dua./Kapibara itu tamu tetap kami./Kopi dulu, baru cerita.
tainara|Tainara|headband:#c8322a,leaves:#3f8f5b|visit:3|Aku Tainara dari tepi Amazon./Teratai raksasa bisa menahan anak kecil./Hutan itu rumah, bukan gudang.
rafa|Rafa|chef:#f4f1ea,apron:#3f9f5a|shop:4|Feijoada setiap hari Sabtu!/Brigadeiro bulat dan manis./Açaí dingin, siapa mau?
pedro|Pedro|sunglasses:#26282e,surfboard:#f2c230|play:4|Aku Pedro! Ombaknya bagus!/Layanganku paling tinggi./Balapan sampai dermaga!
marta_s|Júlia|headband:#2f5fa8,jersey:#f2c230|sport:5|Aku Júlia. Bola itu temanku./Dribel, tipu, gol!/Bola pantai atau futsal?
prof_ana|Bu Helena|glasses:#22242a,dress:#3f7f6a|visit:3|Selamat pagi, saya Bu Helena./Kami berbahasa Portugis di sini./Ayo hitung bintang di bendera.""",
 avatars="Penari Samba|star_crown:#f2c230,garland:#e36a8a,wings:#46b3a5;Pesepak Bola|headband:#2f5fa8,jersey:#f2c230;Penabuh Surdo|straw_hat:#f4f1ea,shirt:#3f9f5a;Peselancar Ipanema|surfboard:#46b3a5,lei:#f2c230;Penjaga Amazon|bucket_hat:#5f7f52,vest:#8a7a4a,leaves:#3f8f5b;Pemain Capoeira|headband:#f4f1ea,trousers:#f4f1ea,sash:#3f9f5a;Penjual Kelapa|straw_hat:#e2c27a,apron:#3f9f5a;Gadis Festa Junina|pigtails:#8a5a36,dress:#c8322a,straw_hat:#e2c27a;Pilot Amazon|goggles:#c8a05a,jacket:#8a5a36;Pengamat Tukan|camera:#26282e,safari:#8f9a62",
 facts="""Alam: Hutan Amazon adalah hutan hujan terbesar di dunia. Sebagian besarnya berada di Brasil.
Alam: Air Terjun Iguaçu terdiri atas sekitar 275 air terjun.
Alam: Kapibara adalah hewan pengerat terbesar di dunia.
Budaya: Karnaval Rio terkenal dengan parade sekolah samba.
Budaya: Capoeira memadukan gerak bela diri, tari, dan musik.
Budaya: Brasil adalah negara pertama yang lima kali menjuarai Piala Dunia pria.
Bangunan: Patung Kristus Penebus berdiri di Gunung Corcovado, setinggi 30 meter tanpa alasnya.
Bangunan: Brasília, ibu kota Brasil, dirancang seperti bentuk pesawat jika dilihat dari atas.
Makanan: Feijoada adalah masakan kacang hitam yang dimakan dengan nasi.
Makanan: Pão de queijo adalah roti keju kecil dari tepung tapioka.
Bahasa: Bahasa resmi Brasil adalah Portugis.
Bahasa: "Obrigado" atau "obrigada" berarti terima kasih.
Lambang: Bendera Brasil bergambar langit berbintang dan tulisan Ordem e Progresso.
Lambang: Pohon ipê berbunga kuning sangat dicintai di Brasil.""")

C["ar"] = dict(key="argentina", name="Argentina", en="Argentina", lon=-65, lat=-35, region="Amerika",
 about="Rumah warna-warni La Boca, tango, padang pampas, dan puncak Andes.",
 trees="jacaranda plane_tree lavender_row", yard="jacaranda tulips", wild="acacia_tree plane_tree wheat rock",
 grass="#9db55c", high="#a39a62", rock="#8f8a90", sand="#e4d4a6", rolling=1.8, snow=20, deep=20, hills=[("peak",-58,-136,38,32),("peak",-6,-142,46,46),("peak",50,-136,40,34),("dome",126,-90,26,9)],
 city=("E","mansard","#f0e4cc #e8b08a #dfd3bb #c9d6dc","#5f6d7a #b8683f",6,12), woods="plane_tree acacia_tree jacaranda", river="E",
 road="taxi:black_cab:#2a2c32:Taksi colectivo:bus:#c8322a:Colectivo car::#75aadb pickup::#f4f1ea truck::#3f7f52",
 rail="tram:#c8a05a:Subte_Tua train:#75aadb:Kereta_Pampas", water="ferry::#75aadb rowboat:#8a5a36:Perahu_Tigre",
 animals="llama horse penguin cow cat", animal_names={"penguin":"Penguin Magellan"}, music="bandoneon", parade="Parade Gaucho", festival="Malam Tango", market="Feria Pagi", night="Feria Malam",
 pennants="#75aadb #f4f1ea #75aadb #f2c230", seasons=[("Hari Kemerdekaan",7,7,7,10,"parade festival"),("Pekan Tango",8,14,8,28,"festival")],
 landmark=dict(id="obelisk_of_buenos_aires", name="Obelisk Buenos Aires", title="Obelisk Buenos Aires", place="Buenos Aires", model="obelisk", foot=(14,14), about="Tugu setinggi 67,5 m di Avenida 9 de Julio, didirikan tahun 1936."),
 drives="car pickup bicycle bus",
 npcs="""martin|Martín|gaucho:#8a3f2a,cowboy:#26282e|chat:3|¡Buen día! Aku Martín./Pampas luas, langitnya lebih luas./Mate ini kita minum bergantian.
sofia|Sofía|bun:#26282e,dress:#c8322a|admire:4|Aku Sofía, penari tango./Dua langkah, lalu berhenti./Musiknya sedih dan indah.
abuelo_raul|Abuelo Raúl|beret:#26282e,vest:#6b4226|rest:3,feed:3|Kudaku bernama Luna./Api asado harus sabar./Duduk, bagi rotinya.
tomas|Tomás|cap:#75aadb,striped_shirt:#75aadb|play:4|Aku Tomás! Main bola di gang!/Alfajor-ku hilang, siapa makan?/Llama itu bisa meludah!
valentina|Valentina|chef:#f4f1ea,apron:#75aadb|shop:4|Empanada, dua belas isinya!/Dulce de leche di atas segalanya./Medialuna untuk pagi hari.
bruno|Bruno|beret:#26282e,suit:#3a3a42|visit:3|Aku Bruno, pemain bandoneon./La Boca dicat dengan sisa cat kapal./Dengar, malam mulai bernyanyi.
lautaro|Lautaro|headband:#75aadb,jersey:#f4f1ea|sport:5|Aku Lautaro. Siap mencetak gol?/Polo juga olahraga kami./Pelukan setelah gol itu wajib!
bu_ines|Bu Inés|glasses:#22242a,suit:#4f7fa8|visit:3|Selamat pagi, saya Bu Inés./Kota kami suka sekali toko buku./Di selatan ada gletser biru.""",
 avatars="Gaucho|cowboy:#26282e,gaucho:#8a3f2a;Penari Tango|bun:#26282e,dress:#c8322a,flower:#c8322a;Pemain Bandoneon|top_hat:#26282e,suit:#26282e;Kapten Tim|headband:#f4f1ea,jersey:#75aadb,medal:#d9a441;Pemain Polo|helmet:#f4f1ea,jersey:#3f7f52;Pendaki Aconcagua|earflaps:#c8322a,puffer:#75aadb,backpack:#e8742f;Koki Asado|beret:#8a1f2f,apron:#6b4226;Pembuat Alfajor|chef:#f4f1ea,apron:#c98f5a;Pencari Dinosaurus|explorer:#a89a6a,goggles:#c8a05a,satchel:#6b4226;Penjaga Penguin|beanie:#26282e,puffer:#f2c230",
 facts="""Alam: Aconcagua, 6.961 meter, adalah gunung tertinggi di luar Asia.
Alam: Gletser Perito Moreno di Patagonia termasuk gletser yang paling mudah dikunjungi.
Alam: Fosil dinosaurus raksasa ditemukan di Patagonia.
Budaya: Tango lahir di tepi Río de la Plata, di Buenos Aires dan Montevideo.
Budaya: Gaucho adalah penunggang kuda yang hidup di padang pampas.
Budaya: Argentina menjuarai Piala Dunia pria pada tahun 1978, 1986, dan 2022.
Bangunan: Obelisk Buenos Aires tingginya 67,5 meter dan didirikan tahun 1936.
Bangunan: Rumah di Caminito, La Boca, dicat dengan warna-warna cerah.
Makanan: Asado adalah daging yang dipanggang perlahan bersama keluarga dan teman.
Makanan: Mate diminum dari labu kecil dengan sedotan logam dan dibagi bergantian.
Bahasa: Bahasa resminya adalah Spanyol. Orang sering menyapa dengan "che".
Bahasa: Nama Argentina berasal dari kata Latin untuk perak.
Lambang: Matahari Mei berada di tengah bendera Argentina.
Lambang: Burung hornero adalah burung nasional Argentina.""")

C["au"] = dict(key="australia", name="Australia", en="Australia", lon=134, lat=-25, region="Oseania",
 about="Batu merah di pedalaman, rumah Queenslander, pantai selancar, dan Opera House.",
 trees="eucalyptus acacia_tree tree_fern", yard="eucalyptus hibiscus", wild="eucalyptus acacia_tree batu_merah desert_shrub",
 grass="#a8b25c", high="#c07a48", rock="#b8552f", sand="#f2dca8", rolling=1.6, hills=[("mesa",-8,-134,58,24),("dome",70,-132,28,15),("dome",50,-138,24,18),("dune",-120,-80,28,7),("dome",126,-96,26,8)],
 city=("E","slabs","#cfdde2 #e6d6b8 #b8ccd4 #e8c9a0","#8a4f3f",7,17), woods="eucalyptus acacia_tree", river="E",
 road="ute:pickup:#c8a05a:Ute car::#3f8f8a camper::#2f8f9a:Mobil_Kemah bus::#2f6fae suv::#c8402f",
 rail="tram:#2f7f52:Trem_Melbourne train:#c8322a:Kereta_Pedalaman", water="sailboat:#2f6fae:Perahu_Layar ferry::#3f7f52",
 animals="kangaroo koala emu quokka seagull", music="didgeridoo", parade="Parade Pantai", festival="Malam Bintang Selatan", market="Pasar Pagi", night="Pasar Malam",
 pennants="#3f7f52 #f2c230 #3f7f52 #f4f1ea", seasons=[("Pekan NAIDOC",7,5,7,12,"parade festival"),("Pesta Cahaya",5,24,6,14,"festival"),("Musim Pantai",12,20,1,10,"parade festival")],
 landmark=dict(id="sydney_opera_house", name="Gedung Opera Sydney", title="Sydney Opera House", place="Sydney", foot=(20,14), about="Gedung pertunjukan beratap layar putih di tepi pelabuhan, dibuka tahun 1973."),
 drives="car camper bicycle bus",
 npcs="""jack|Jack|cowboy:#8a6a42,shirt:#c8a05a|chat:3|G'day! Aku Jack./Pedalaman itu sunyi dan merah./Topi dan air minum, jangan lupa.
matilda|Matilda|bob:#d9a441,sunglasses:#26282e,dress:#46b3a5|admire:4|Aku Matilda, pelukis pantai./Karang di utara penuh warna./Koala tidur hampir sepanjang hari.
uncle_jarrah|Paman Jarrah|headband:#c8322a,bandana:#f2c230|visit:3,rest:2|Aku Paman Jarrah, penutur cerita./Leluhur kami tinggal di sini puluhan ribu tahun./Didgeridoo bernapas seperti bumi.
ruby|Ruby|pigtails:#b5713a,overalls:#2f6fae|play:4|Aku Ruby! Lompat seperti kanguru!/Quokka itu tersenyum padaku./Lamington, cokelat dan kelapa!
cooper|Cooper|chef:#f4f1ea,apron:#3f7f52|shop:4|Sosis di pemanggang, siapa mau?/Pavlova renyah di luar, lembut di dalam./Pai daging hangat!
tahlia|Tahlia|surfboard:#f2c230,shirt:#e36a8a|admire:2,play:2|Aku Tahlia, penjaga pantai./Berenanglah di antara dua bendera./Ombak besar datang sore nanti.
lachlan|Lachlan|cap:#3f7f52,jersey:#f2c230|sport:5|Aku Lachlan. Kriket atau footy?/Tangkap tinggi-tinggi!/Permainan bagus, kawan.
bu_nguyen|Bu Nguyen|glasses:#22242a,sweater:#7a4fa0|visit:3|Selamat pagi, saya Bu Nguyen./Australia adalah negara sekaligus benua./Desember di sini musim panas.""",
 avatars="Peselancar|surfboard:#f2c230,shirt:#46b3a5;Penjelajah Pedalaman|cowboy:#8a6a42,safari:#c8a05a;Penjaga Pantai|cap:#f2c230,jersey:#c8322a;Penyelam Karang|goggles:#46b3a5,tuft:#d9a441;Pemain Kriket|bucket_hat:#f4f1ea,sweater:#f4f1ea;Sahabat Koala|bucket_hat:#5f7f52,teddy:#a89f98,vest:#8a7a4a;Penyanyi Opera|bun:#8a5a36,dress:#7a4fa0,medal:#d9a441;Pilot Pedalaman|goggles:#c8a05a,jacket:#8a5a36;Pencukur Domba|flat_cap:#5a5f66,overalls:#2f4f7a;Penari Cahaya|star_glasses:#e36a8a,jacket:#7a4fa0,balloon:#46b3a5",
 facts="""Alam: Karang Penghalang Besar adalah sistem terumbu karang terbesar di dunia.
Alam: Uluru adalah batu pasir raksasa berwarna merah yang suci bagi orang Anangu.
Alam: Kanguru dan koala menggendong anaknya di kantong.
Alam: Banyak hewan Australia, seperti platipus, tidak hidup liar di tempat lain.
Budaya: Penduduk asli Australia memiliki salah satu budaya tertua yang masih berlanjut di dunia.
Budaya: Didgeridoo adalah alat musik tiup dari batang kayu berongga.
Bangunan: Sydney Opera House dirancang oleh Jørn Utzon dan dibuka pada tahun 1973.
Bangunan: Rumah Queenslander berdiri di atas tiang agar sejuk.
Makanan: Lamington adalah kue bolu berlapis cokelat dan kelapa.
Makanan: Biskuit Anzac dibuat dari gandum utuh dan sirup.
Bahasa: "G'day" adalah salam santai yang berarti halo.
Lambang: Kanguru dan emu berada di lambang negara Australia.
Lambang: Bunga akasia emas adalah bunga nasional Australia.
Lambang: Rasi Salib Selatan tergambar di bendera Australia.""")

C["nz"] = dict(key="new_zealand", name="Selandia Baru", en="New Zealand", lon=172.5, lat=-41.5, region="Oseania",
 about="Bukit hijau penuh domba, pakis pohon, bach di pantai, dan Sky Tower.",
 trees="tree_fern pine petak_pakis", yard="petak_pakis kebun_kiwi", wild="tree_fern pine rock",
 grass="#6fb04c", high="#7fa04f", rock="#8a8d90", sand="#cfc6a0", rolling=5.0, snow=22, deep=16, hills=[("peak",-56,-136,42,33),("cone",6,-138,42,37),("dome",62,-130,40,15),("dome",-122,-72,30,14),("dome",126,-92,32,14)],
 city=("E","gables","#eef0ea #cfdde2 #e0d2b4 #c9d8c0","#4f6a6f #8a3f3a",5,13), woods="tree_fern pine", river="E",
 road="camper::#3f8f5b:Mobil_Kemah car::#f4f1ea ute:pickup:#c8322a:Ute bus::#2f6fae truck::#4f6f5a",
 rail="train:#2f5fa8:Kereta_Pesisir", water="sailboat:#f4f1ea:Perahu_Layar canoe:#7a3a2a:Waka",
 animals="kiwi sheep kea penguin cow", animal_names={"penguin":"Penguin Biru"}, music="guitar", parade="Parade Matariki", festival="Malam Matariki", market="Pasar Pagi", night="Pasar Malam",
 pennants="#2f3f7a #c8322a #f4f1ea #1d1d22", seasons=[("Matariki",6,20,7,14,"festival"),("Hari Waitangi",2,5,2,7,"parade festival")],
 landmark=dict(id="sky_tower_auckland", name="Sky Tower Auckland", title="Sky Tower", place="Auckland", model="sky_tower", foot=(14,14), about="Menara setinggi 328 m di tengah kota Auckland, tempat orang berani melompat dengan tali."),
 drives="car camper bicycle bus",
 npcs="""wiremu|Wiremu|headband:#c8322a,cape:#6b4a32|chat:3|Kia ora! Aku Wiremu./Ukiran ini bercerita tentang leluhur./Hongi: dahi dan hidung bersentuhan.
aroha|Aroha|bob:#26282e,garland:#3f8f5b|admire:4|Aku Aroha, artinya kasih sayang./Pakis perak menunjukkan jalan di malam hari./Poi berputar mengikuti lagu.
old_bill|Kakek Bill|bucket_hat:#8a7a5a,sweater:#5f7f52|feed:4,rest:2|Dombaku lebih banyak dari tetanggaku./Anjingku pintar menggiring./Hujan sebentar, lalu pelangi.
kahu|Kahu|cap:#26282e,hoodie:#46b3a5|play:4|Aku Kahu! Bungee? Berani?/Kiwi keluar malam-malam./Lari turun bukit, wuuush!
olivia|Olivia|chef:#f4f1ea,apron:#2f5f4a|shop:4|Es krim hokey pokey, renyah!/Pai hangat dari toko dairy./Feijoa sedang musim.
mei_nz|Mia|camera:#26282e,puffer:#c8322a|visit:3|Aku Mia, pembuat film./Bukit ini seperti negeri dongeng./Danau itu hijau kebiruan.
tama|Tama|headband:#f4f1ea,jersey:#26282e|sport:5|Aku Tama. Main rugby, yuk!/Haka dulu, lalu bermain./Oper cepat ke sayap!
bu_harper|Bu Harper|glasses:#22242a,raincoat:#2f6fae|visit:3|Selamat pagi, saya Bu Harper./Aotearoa: negeri awan putih panjang./Di sini perempuan memilih sejak 1893.""",
 avatars="Penari Poi|headband:#c8322a,dress:#26282e,garland:#3f8f5b;Pemain Rugby|headband:#f4f1ea,jersey:#26282e;Peternak Domba|bucket_hat:#8a7a5a,overalls:#5f7f52;Pelompat Bungee|helmet:#e8742f,vest:#f2c230;Pelaut Teluk|sailor:#2f5fa8,striped_shirt:#2f4f7a;Pendaki Alpen Selatan|beanie:#c8322a,puffer:#2f6fae,backpack:#f2c230;Pembuat Film|cap:#26282e,camera:#26282e,vest:#8a7a4a;Penjaga Kiwi|bucket_hat:#4f6f5a,lantern:#d9a441,shirt:#8a7a5a;Peri Pakis|leaves:#5fa85a,wings:#9fd6b8;Pemetik Buah Kiwi|straw_hat:#e2c27a,basket:#c99f5c,shirt:#7fae4a",
 facts="""Alam: Kiwi adalah burung yang tidak bisa terbang dan aktif pada malam hari.
Alam: Selandia Baru terdiri atas Pulau Utara, Pulau Selatan, dan banyak pulau kecil.
Alam: Aoraki atau Mount Cook adalah gunung tertingginya.
Alam: Di Rotorua ada geiser dan kolam lumpur panas.
Budaya: Haka adalah tarian Māori yang penuh tenaga.
Budaya: Matariki, tahun baru Māori, ditandai munculnya gugus bintang Pleiades.
Budaya: Pada tahun 1893, Selandia Baru menjadi negara pertama yang memberi perempuan hak pilih nasional.
Bangunan: Sky Tower di Auckland tingginya 328 meter.
Bangunan: Wharenui, rumah pertemuan Māori, dihiasi ukiran yang bercerita.
Makanan: Hāngī dimasak dengan batu panas di dalam tanah.
Makanan: Hokey pokey adalah es krim vanila dengan butiran karamel renyah.
Bahasa: "Kia ora" adalah salam dalam bahasa Māori.
Bahasa: Nama Māori untuk negeri ini adalah Aotearoa.
Lambang: Daun pakis perak dikenal sebagai lambang Selandia Baru.""")
