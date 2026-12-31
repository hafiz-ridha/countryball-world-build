"""Writes data/academy/academy.json: the subjects, lessons and texts of the
Countryball Academy, for children of 6 to 9. Every text is [Indonesian, English].
Pictures are written as "sheet:id" (see scripts/academy/picture.gd).
Run: python tools/make_academy.py"""
import json, re

def T(a, b): return [a, b]
S = []
def subject(id, name, icon, color, about, lessons): S.append({"id": id, "name": name, "icon": icon, "color": color, "about": about, "lessons": lessons})
def L(id, kind, name, icon, **more): return dict({"id": id, "kind": kind, "name": name, "icon": icon}, **more)
def Q(level, ask, right, *wrong, show="", why=None):
    """A question; answers are [id, en] or [id, en, picture]; the right one is first."""
    return {"level": level, "ask": ask, "show": show, "answers": [list(right)] + [list(w) for w in wrong], "why": why or ["", ""]}

# --- 1 Geography
subject("geo", T("Geografi", "Geography"), "menu:globe", "#8fc7e0", T("Negara, bendera, benua, dan peta", "Countries, flags, continents and maps"), [
 L("flags", "quiz", T("Tebak Bendera", "Guess the Flag"), "flag:JP", make="flag"),
 L("capitals", "quiz", T("Ibu Kota", "Capital Cities"), "menu:city", make="capital"),
 L("continents", "sort", T("Benua Mana?", "Which Continent?"), "menu:globe", make="continent"),
 L("landmarks", "quiz", T("Landmark Dunia", "World Landmarks"), "mark:FR", make="landmark"),
 L("map", "quiz", T("Peta Dunia", "World Map"), "menu:world", make="map"),
 L("oceans", "quiz", T("Laut dan Daratan", "Sea and Land"), "learn:show_globe", bank=[
  Q(1, T("Apa warna laut di peta dan globe?", "What colour is the sea on maps and globes?"), T("Biru", "Blue"), T("Hijau", "Green"), T("Kuning", "Yellow"), show="learn:show_globe"),
  Q(1, T("Bumi berbentuk apa?", "What shape is the Earth?"), T("Bulat seperti bola", "Round like a ball"), T("Kotak", "A box"), T("Segitiga", "A triangle"), show="learn:show_globe"),
  Q(1, T("Daratan yang dikelilingi laut disebut apa?", "What do we call land with sea all around it?"), T("Pulau", "An island"), T("Danau", "A lake"), T("Sungai", "A river")),
  Q(1, T("Mana yang lebih luas di Bumi?", "Which covers more of the Earth?"), T("Laut", "Sea"), T("Daratan", "Land"), show="learn:show_globe"),
  Q(2, T("Matahari terbit dari arah mana?", "Where does the sun come up?"), T("Timur", "In the east"), T("Barat", "In the west"), T("Utara", "In the north"), show="menu:morning"),
  Q(2, T("Gunung yang bisa mengeluarkan lava disebut apa?", "What do we call a mountain that can pour out lava?"), T("Gunung berapi", "A volcano"), T("Bukit pasir", "A sand dune"), T("Lembah", "A valley")),
  Q(2, T("Samudra terbesar di dunia adalah...", "The largest ocean in the world is..."), T("Samudra Pasifik", "The Pacific Ocean"), T("Samudra Hindia", "The Indian Ocean"), T("Samudra Atlantik", "The Atlantic Ocean")),
  Q(2, T("Jarum kompas menunjuk ke arah mana?", "Which way does a compass needle point?"), T("Utara", "North"), T("Atas", "Up"), T("Ke rumah kita", "To our home")),
  Q(3, T("Garis khayal yang membagi Bumi jadi utara dan selatan disebut...", "The imaginary line that splits the Earth into north and south is called..."), T("Khatulistiwa", "The equator"), T("Pantai", "The coast"), T("Cakrawala", "The horizon")),
  Q(3, T("Benua yang paling dingin adalah...", "The coldest continent is..."), T("Antarktika", "Antarctica"), T("Afrika", "Africa"), T("Asia", "Asia"), show="menu:snow"),
  Q(3, T("Benua terbesar di dunia adalah...", "The largest continent in the world is..."), T("Asia", "Asia"), T("Eropa", "Europe"), T("Australia", "Australia"))]),
 L("m_landmark", "mission", T("Misi: Kunjungi Landmark", "Mission: Visit the Landmark"), "menu:star", need={"near": "landmark", "count": 1}, text=T("Pergilah ke landmark negara ini. Kalau belum berdiri, ambil dulu dari rak Istimewa di Tas dan letakkan!", "Go to the landmark of this country. If it is not there yet, take it from the Special shelf in the Bag and place it first!")),
])

# --- 2 Mathematics
subject("math", T("Matematika", "Maths"), "learn:show_abacus", "#ffd98a", T("Berhitung, bentuk, dan mengukur", "Counting, shapes and measuring"), [
 L("count", "quiz", T("Ayo Berhitung", "Let's Count"), "draw:dots:5", make="count"),
 L("plusminus", "quiz", T("Tambah dan Kurang", "Plus and Minus"), "draw:big:+", make="plusminus"),
 L("times", "quiz", T("Perkalian", "Times Tables"), "draw:big:×", make="times"),
 L("shapes", "quiz", T("Bentuk Geometri", "Shapes"), "draw:shape:triangle", make="shapes"),
 L("measure", "quiz", T("Mengukur", "Measuring"), "draw:ruler:6", make="measure"),
 L("clock", "quiz", T("Membaca Jam", "Telling the Time"), "draw:clock:3:0", make="clock"),
 L("market", "quiz", T("Belanja di Pasar", "At the Market"), "food:need_apple", make="market"),
 L("m_ten", "mission", T("Misi: Bangun 10 Balok", "Mission: Build 10 Blocks"), "menu:grid", need={"category": "blocks", "count": 10}, text=T("Pasang 10 balok bangunan. Hitung sambil membangun: satu, dua, tiga...", "Place 10 building blocks. Count while you build: one, two, three...")),
])

# --- 3 Science
subject("science", T("Sains", "Science"), "learn:show_microscope", "#b7e0a0", T("Hewan, tumbuhan, cuaca, dan antariksa", "Animals, plants, weather and space"), [
 L("animals", "sort", T("Rumah Hewan", "Animal Homes"), "learn:camel", ask=T("Di mana hewan ini hidup?", "Where does this animal live?"), baskets=[["Hutan", "Forest", "#8fc98a"], ["Peternakan", "Farm", "#ffd98a"], ["Dekat air", "Near water", "#8fc7e0"]], items=[
  ["learn:tiger_cub", "Harimau", "Tiger", 0], ["learn:monkey", "Monyet", "Monkey", 0], ["learn:panda", "Panda", "Panda", 0], ["learn:toucan", "Tukan", "Toucan", 0], ["learn:tapir", "Tapir", "Tapir", 0], ["learn:squirrel", "Tupai", "Squirrel", 0],
  ["learn:cow", "Sapi", "Cow", 1], ["learn:chicken", "Ayam", "Chicken", 1], ["learn:goat", "Kambing", "Goat", 1], ["learn:sheep", "Domba", "Sheep", 1], ["learn:donkey", "Keledai", "Donkey", 1], ["learn:horse", "Kuda", "Horse", 1],
  ["learn:penguin", "Penguin", "Penguin", 2], ["learn:swan", "Angsa putih", "Swan", 2], ["learn:seagull", "Camar", "Seagull", 2], ["learn:flamingo", "Flamingo", "Flamingo", 2], ["learn:otter", "Berang-berang", "Otter", 2]]),
 L("bodies", "quiz", T("Kenali Hewan", "Know the Animals"), "learn:elephant", bank=[
  Q(1, T("Hewan mana yang punya belalai?", "Which animal has a trunk?"), T("Gajah", "Elephant") + ["learn:elephant"], T("Unta", "Camel") + ["learn:camel"], T("Sapi", "Cow") + ["learn:cow"]),
  Q(1, T("Hewan mana yang bertelur?", "Which animal lays eggs?"), T("Ayam", "Chicken") + ["learn:chicken"], T("Kucing", "Cat") + ["learn:cat"], T("Kambing", "Goat") + ["learn:goat"]),
  Q(1, T("Hewan mana yang memberi kita susu?", "Which animal gives us milk?"), T("Sapi", "Cow") + ["learn:cow"], T("Merpati", "Pigeon") + ["learn:pigeon"], T("Rubah", "Fox") + ["learn:fox"]),
  Q(1, T("Hewan mana yang membawa anaknya di kantong?", "Which animal carries its baby in a pouch?"), T("Kanguru", "Kangaroo") + ["learn:kangaroo"], T("Kuda", "Horse") + ["learn:horse"], T("Bebek", "Duck") + ["learn:duck"]),
  Q(2, T("Burung mana yang tidak bisa terbang?", "Which bird cannot fly?"), T("Burung unta", "Ostrich") + ["learn:ostrich"], T("Camar", "Seagull") + ["learn:seagull"], T("Merpati", "Pigeon") + ["learn:pigeon"]),
  Q(2, T("Hewan mana yang tahan lama tanpa minum di gurun?", "Which animal can go long without water in the desert?"), T("Unta", "Camel") + ["learn:camel"], T("Bebek", "Duck") + ["learn:duck"], T("Penguin", "Penguin") + ["learn:penguin"]),
  Q(2, T("Panda paling suka makan apa?", "What does a panda like to eat most?"), T("Bambu", "Bamboo"), T("Ikan", "Fish"), T("Roti", "Bread"), show="learn:panda"),
  Q(2, T("Koala makan daun apa?", "Which leaves does a koala eat?"), T("Daun ekaliptus", "Eucalyptus leaves"), T("Daun pisang", "Banana leaves"), T("Daun teh", "Tea leaves"), show="learn:koala"),
  Q(3, T("Hewan yang makan tumbuhan saja disebut...", "Animals that eat only plants are called..."), T("Herbivora", "Herbivores"), T("Karnivora", "Carnivores"), T("Omnivora", "Omnivores"), show="learn:sheep"),
  Q(3, T("Penguin termasuk kelompok hewan apa?", "What kind of animal is a penguin?"), T("Burung", "A bird"), T("Ikan", "A fish"), T("Mamalia", "A mammal"), show="learn:penguin", why=T("Penguin punya bulu, sayap, dan bertelur.", "Penguins have feathers and wings, and they lay eggs.")),
  Q(3, T("Landak kecil menggulung badannya untuk apa?", "Why does a hedgehog roll itself up?"), T("Melindungi diri", "To protect itself"), T("Bermain bola", "To play ball"), T("Mencari makan", "To find food"), show="learn:hedgehog")]),
 L("plant", "order", T("Tumbuhnya Tanaman", "How a Plant Grows"), "learn:show_seeds", ask=T("Urutkan dari yang pertama!", "Put them in order, first things first!"), sets=[
  [T("Tanam biji", "Plant the seed"), T("Siram air", "Give it water"), T("Tunas muncul", "A sprout comes up"), T("Daun tumbuh", "Leaves grow"), T("Bunga mekar", "The flower opens")],
  [T("Telur", "Egg"), T("Ulat", "Caterpillar"), T("Kepompong", "Cocoon"), T("Kupu-kupu", "Butterfly")],
  [T("Telur ayam", "Hen's egg"), T("Menetas", "It hatches"), T("Anak ayam", "Chick"), T("Ayam besar", "Grown chicken")]]),
 L("weather", "quiz", T("Cuaca", "Weather"), "menu:rain", bank=[
  Q(1, T("Langit seperti ini, apa yang kita pakai?", "When the sky looks like this, what do we use?"), T("Payung", "An umbrella"), T("Kacamata hitam", "Sunglasses"), T("Kipas", "A fan"), show="menu:rain"),
  Q(1, T("Cuaca apakah ini?", "What weather is this?"), T("Bersalju", "Snowy"), T("Cerah", "Sunny"), T("Berdebu", "Dusty"), show="menu:snow"),
  Q(1, T("Cuaca apakah ini?", "What weather is this?"), T("Cerah", "Sunny"), T("Hujan", "Rainy"), T("Berkabut", "Foggy"), show="menu:day"),
  Q(1, T("Saat ada petir, kita sebaiknya...", "When there is lightning, we should..."), T("Masuk ke dalam rumah", "Go inside a house"), T("Berteduh di bawah pohon", "Stand under a tree"), T("Berenang", "Go swimming"), show="menu:storm"),
  Q(2, T("Dari mana datangnya hujan?", "Where does rain come from?"), T("Dari awan", "From clouds"), T("Dari bulan", "From the moon"), T("Dari pohon", "From trees"), show="menu:rain"),
  Q(2, T("Pelangi muncul saat ada...", "A rainbow appears when there is..."), T("Matahari dan hujan", "Sun and rain"), T("Salju dan malam", "Snow and night"), T("Angin saja", "Only wind")),
  Q(2, T("Air laut yang dipanaskan matahari berubah menjadi...", "Sea water warmed by the sun turns into..."), T("Uap air", "Water vapour"), T("Pasir", "Sand"), T("Batu", "Stone"), show="menu:day"),
  Q(3, T("Alat untuk mengukur suhu adalah...", "The tool that measures temperature is a..."), T("Termometer", "Thermometer"), T("Penggaris", "Ruler"), T("Timbangan", "Scale")),
  Q(3, T("Kabut sebenarnya adalah...", "Fog is really..."), T("Awan di dekat tanah", "A cloud near the ground"), T("Asap mobil", "Car smoke"), T("Debu bulan", "Moon dust"), show="menu:fog")]),
 L("planets", "order", T("Urutan Planet", "Planets in Order"), "draw:planet:saturn", ask=T("Urutkan dari yang paling dekat dengan Matahari!", "Start with the one closest to the Sun!"), sets=[
  [T("Merkurius", "Mercury") + ["draw:planet:mercury"], T("Venus", "Venus") + ["draw:planet:venus"], T("Bumi", "Earth") + ["draw:planet:earth"], T("Mars", "Mars") + ["draw:planet:mars"]],
  [T("Bumi", "Earth") + ["draw:planet:earth"], T("Mars", "Mars") + ["draw:planet:mars"], T("Jupiter", "Jupiter") + ["draw:planet:jupiter"], T("Saturnus", "Saturn") + ["draw:planet:saturn"]],
  [T("Jupiter", "Jupiter") + ["draw:planet:jupiter"], T("Saturnus", "Saturn") + ["draw:planet:saturn"], T("Uranus", "Uranus") + ["draw:planet:uranus"], T("Neptunus", "Neptune") + ["draw:planet:neptune"]]]),
 L("space", "quiz", T("Tata Surya", "The Solar System"), "learn:show_planets", bank=[
  Q(1, T("Planet mana tempat kita tinggal?", "Which planet do we live on?"), T("Bumi", "Earth") + ["draw:planet:earth"], T("Mars", "Mars") + ["draw:planet:mars"], T("Saturnus", "Saturn") + ["draw:planet:saturn"]),
  Q(1, T("Matahari sebenarnya adalah...", "The Sun is really..."), T("Sebuah bintang", "A star"), T("Sebuah planet", "A planet"), T("Sebuah lampu", "A lamp"), show="draw:planet:sun"),
  Q(1, T("Apa yang mengelilingi Bumi dan terang di malam hari?", "What goes round the Earth and shines at night?"), T("Bulan", "The Moon") + ["draw:planet:moon"], T("Matahari", "The Sun") + ["draw:planet:sun"], T("Mars", "Mars") + ["draw:planet:mars"]),
  Q(2, T("Planet mana yang punya cincin besar?", "Which planet has large rings?"), T("Saturnus", "Saturn") + ["draw:planet:saturn"], T("Venus", "Venus") + ["draw:planet:venus"], T("Bumi", "Earth") + ["draw:planet:earth"]),
  Q(2, T("Planet mana yang disebut planet merah?", "Which one is called the red planet?"), T("Mars", "Mars") + ["draw:planet:mars"], T("Neptunus", "Neptune") + ["draw:planet:neptune"], T("Uranus", "Uranus") + ["draw:planet:uranus"]),
  Q(2, T("Mengapa ada siang dan malam?", "Why do we have day and night?"), T("Bumi berputar", "The Earth turns"), T("Matahari tidur", "The Sun sleeps"), T("Awan menutup langit", "Clouds cover the sky"), show="draw:planet:earth"),
  Q(3, T("Berapa planet di tata surya kita?", "How many planets are in our solar system?"), T("8", "8"), T("5", "5"), T("12", "12"), show="learn:show_planets"),
  Q(3, T("Planet terbesar di tata surya adalah...", "The largest planet in the solar system is..."), T("Jupiter", "Jupiter") + ["draw:planet:jupiter"], T("Merkurius", "Mercury") + ["draw:planet:mercury"], T("Bumi", "Earth") + ["draw:planet:earth"]),
  Q(3, T("Bumi mengelilingi Matahari satu putaran dalam...", "The Earth goes round the Sun once in..."), T("Satu tahun", "One year"), T("Satu hari", "One day"), T("Satu minggu", "One week"), show="draw:planet:sun")]),
 L("waste", "sort", T("Pilah Sampah", "Sort the Rubbish"), "learn:trash_bins", ask=T("Masuk tempat sampah yang mana?", "Which bin does it go in?"), baskets=[["Sisa makhluk hidup", "From living things", "#8fc98a"], ["Bisa didaur ulang", "Can be recycled", "#ffd98a"]], items=[
  ["food:need_banana", "Kulit pisang", "Banana peel", 0], ["food:need_apple", "Sisa apel", "Apple core", 0], ["food:need_egg", "Kulit telur", "Eggshell", 0], ["draw:shape:leaf", "Daun kering", "Dry leaf", 0], ["food:need_orange", "Kulit jeruk", "Orange peel", 0], ["food:need_carrot", "Sisa wortel", "Bit of carrot", 0],
  ["draw:thing:bottle", "Botol plastik", "Plastic bottle", 1], ["draw:thing:paper", "Kertas bekas", "Used paper", 1], ["draw:thing:can", "Kaleng", "Tin can", 1], ["draw:thing:box", "Kardus", "Cardboard box", 1], ["draw:thing:jar", "Stoples kaca", "Glass jar", 1]]),
 L("energy", "sort", T("Hemat Energi", "Save Energy"), "learn:wind_turbine", ask=T("Hemat atau boros?", "Saving or wasting?"), baskets=[["Hemat energi", "Saves energy", "#8fc98a"], ["Boros energi", "Wastes energy", "#f4b0a0"]], items=[
  ["learn:drive_bicycle", "Naik sepeda ke sekolah", "Cycling to school", 0], ["menu:day", "Buka jendela saat siang", "Opening the curtains by day", 0], ["learn:solar_field", "Pakai panel surya", "Using solar panels", 0], ["learn:drive_bus", "Naik bus bersama", "Taking the bus together", 0], ["draw:thing:lamp_off", "Matikan lampu saat pergi", "Lights off when leaving", 0],
  ["draw:thing:lamp", "Lampu menyala saat siang", "Lights on by day", 1], ["draw:thing:tap", "Keran dibiarkan terbuka", "Leaving the tap open", 1], ["draw:thing:tv", "TV menyala tanpa ditonton", "TV on with nobody watching", 1], ["draw:thing:fridge", "Kulkas dibiarkan terbuka", "Leaving the fridge open", 1]]),
 L("m_trees", "mission", T("Misi: Tanam 5 Tanaman", "Mission: Plant 5 Plants"), "draw:shape:leaf", need={"category": "nature", "count": 5}, text=T("Tanam 5 pohon atau tanaman dari rak Alam. Pohon membuat udara segar!", "Plant 5 trees or plants from the Nature shelf. Trees make fresh air!")),
 L("m_energy", "mission", T("Misi: Energi Bersih", "Mission: Clean Energy"), "learn:solar_field", need={"items": ["solar_field", "wind_turbine", "solar_lamp"], "count": 2}, text=T("Bangun 2 panel surya, lampu surya, atau kincir angin.", "Build 2 solar panels, solar lamps or wind turbines.")),
])

# --- 4 Language
subject("lang", T("Bahasa", "Language"), "menu:letters", "#f4c0b0", T("Membaca, menulis, dan kosakata", "Reading, writing and words"), [
 L("words", "quiz", T("Kosakata Inggris", "Indonesian Words"), "food:need_banana", make="words"),
 L("spell", "order", T("Susun Huruf", "Spell the Word"), "draw:big:ABC", make="spell"),
 L("missing", "quiz", T("Huruf yang Hilang", "The Missing Letter"), "draw:big:?", make="missing"),
 L("sentence", "order", T("Susun Kalimat", "Build a Sentence"), "menu:pencil", ask=T("Susun jadi kalimat yang benar!", "Build a good sentence!"), words=True, sets=[
  ["Ayah memasak nasi goreng", "Father cooks fried rice"], ["Kucing tidur di kursi", "The cat sleeps on a chair"], ["Kami bermain bola bersama", "We play ball together"], ["Ibu membaca buku cerita", "Mother reads a story book"],
  ["Burung itu terbang tinggi sekali", "That bird flies very high"], ["Aku mencuci tangan sebelum makan", "I wash my hands before eating"], ["Kereta berhenti di stasiun kota", "The train stops at the station"], ["Adik menyiram bunga setiap pagi", "My sister waters flowers every morning"]]),
 L("read", "quiz", T("Membaca Cerita", "Read a Story"), "menu:book", bank=[
  Q(1, T("\"Rani punya kucing. Namanya Oyen. Oyen suka ikan.\"\nApa yang disukai Oyen?", "\"Rani has a cat. His name is Oyen. Oyen likes fish.\"\nWhat does Oyen like?"), T("Ikan", "Fish"), T("Apel", "Apples"), T("Roti", "Bread"), show="learn:cat"),
  Q(1, T("\"Hari hujan. Budi memakai payung kuning.\"\nApa warna payung Budi?", "\"It is raining. Budi has a yellow umbrella.\"\nWhat colour is the umbrella?"), T("Kuning", "Yellow"), T("Merah", "Red"), T("Biru", "Blue"), show="menu:rain"),
  Q(1, T("\"Sari bangun pagi. Ia mandi, lalu sarapan.\"\nApa yang dilakukan Sari setelah mandi?", "\"Sari gets up early. She washes, then has breakfast.\"\nWhat does Sari do after washing?"), T("Sarapan", "Has breakfast"), T("Tidur lagi", "Sleeps again"), T("Bermain bola", "Plays ball"), show="menu:morning"),
  Q(2, T("\"Kakek menanam mangga. Setelah lima tahun, pohonnya berbuah. Kakek membaginya dengan tetangga.\"\nDengan siapa Kakek berbagi?", "\"Grandpa planted a mango tree. After five years it bore fruit. Grandpa shared it with the neighbours.\"\nWho did Grandpa share with?"), T("Tetangga", "The neighbours"), T("Burung", "The birds"), T("Tidak ada", "Nobody"), show="food:need_mango"),
  Q(2, T("\"Kura-kura berjalan pelan tetapi tidak berhenti. Kelinci cepat tetapi tertidur. Kura-kura sampai lebih dulu.\"\nMengapa kura-kura menang?", "\"The tortoise walked slowly but never stopped. The rabbit was fast but fell asleep. The tortoise got there first.\"\nWhy did the tortoise win?"), T("Ia terus berusaha", "It kept trying"), T("Ia paling cepat", "It was the fastest"), T("Ia naik mobil", "It took a car"), show="learn:rabbit"),
  Q(2, T("\"Dua sahabat menemukan satu kue. Mereka memotongnya menjadi dua sama besar.\"\nApa sifat dua sahabat itu?", "\"Two friends found one cake. They cut it into two equal pieces.\"\nWhat are the two friends like?"), T("Adil", "Fair"), T("Pemarah", "Angry"), T("Malas", "Lazy")),
  Q(3, T("\"Lebah pergi dari bunga ke bunga. Serbuk sari menempel di kakinya dan terbawa. Karena itu buah bisa tumbuh.\"\nApa yang dibawa lebah?", "\"The bee goes from flower to flower. Pollen sticks to its legs and travels along. That is why fruit can grow.\"\nWhat does the bee carry?"), T("Serbuk sari", "Pollen"), T("Air laut", "Sea water"), T("Biji jagung", "Corn"), show="learn:show_bee"),
  Q(3, T("\"Kota itu dulu penuh sampah. Warga membersihkannya setiap Minggu. Sekarang sungainya jernih dan ikannya kembali.\"\nMengapa ikan kembali?", "\"The town was once full of rubbish. People cleaned it every Sunday. Now the river is clear and the fish are back.\"\nWhy did the fish come back?"), T("Sungainya bersih", "The river is clean"), T("Hari Minggu libur", "Sunday is a holiday"), T("Warga memancing", "People went fishing"))]),
 L("polite", "quiz", T("Kata yang Sopan", "Polite Words"), "menu:wave", bank=[
  Q(1, T("Saat diberi hadiah, kita berkata...", "When we get a present, we say..."), T("Terima kasih", "Thank you"), T("Maaf", "Sorry"), T("Selamat malam", "Good night")),
  Q(1, T("Saat tidak sengaja menabrak teman, kita berkata...", "When we bump into a friend by accident, we say..."), T("Maaf", "Sorry"), T("Selamat pagi", "Good morning"), T("Hore", "Hooray")),
  Q(1, T("Saat meminta bantuan, kita berkata...", "When we ask for help, we say..."), T("Tolong", "Please"), T("Cepat!", "Hurry up!"), T("Tidak mau", "I don't want to")),
  Q(2, T("\"Good morning\" artinya...", "\"Selamat pagi\" means..."), T("Selamat pagi", "Good morning"), T("Selamat tidur", "Good night"), T("Sampai jumpa", "See you"), show="menu:morning"),
  Q(2, T("\"Thank you\" artinya...", "\"Terima kasih\" means..."), T("Terima kasih", "Thank you"), T("Permisi", "Excuse me"), T("Halo", "Hello")),
  Q(2, T("\"See you tomorrow\" artinya...", "\"Sampai jumpa besok\" means..."), T("Sampai jumpa besok", "See you tomorrow"), T("Selamat makan", "Enjoy your meal"), T("Apa kabar?", "How are you?")),
  Q(3, T("\"How are you?\" artinya...", "\"Apa kabar?\" means..."), T("Apa kabar?", "How are you?"), T("Siapa namamu?", "What is your name?"), T("Di mana kamu?", "Where are you?")),
  Q(3, T("\"What is your name?\" artinya...", "\"Siapa namamu?\" means..."), T("Siapa namamu?", "What is your name?"), T("Berapa umurmu?", "How old are you?"), T("Apa kabar?", "How are you?"))]),
])

# --- 5 Coding
subject("code", T("Coding", "Coding"), "draw:big:</>", "#c9b8f0", T("Logika, urutan, dan blok program", "Logic, steps and code blocks"), [
 L("robot", "robot", T("Countryball Robot", "Robot Countryball"), "draw:arrow:right"),
 L("steps", "order", T("Algoritma Sehari-hari", "Everyday Algorithms"), "menu:slots", ask=T("Algoritma adalah urutan langkah. Susun dari langkah pertama!", "An algorithm is a list of steps. Start with the first one!"), sets=[
  [T("Ambil sikat gigi", "Take the toothbrush"), T("Beri pasta gigi", "Put on toothpaste"), T("Sikat gigi", "Brush your teeth"), T("Berkumur", "Rinse")],
  [T("Didihkan air", "Boil the water"), T("Masukkan mie", "Put in the noodles"), T("Tunggu matang", "Wait until done"), T("Tuang ke mangkuk", "Pour into a bowl"), T("Makan", "Eat")],
  [T("Berhenti di tepi jalan", "Stop at the kerb"), T("Lihat kanan dan kiri", "Look both ways"), T("Jalan sepi", "The road is clear"), T("Menyeberang", "Cross over")],
  [T("Pakai kaus kaki", "Put on socks"), T("Pakai sepatu", "Put on shoes"), T("Ikat tali sepatu", "Tie the laces"), T("Pergi ke sekolah", "Go to school")],
  [T("Ambil kertas", "Take some paper"), T("Tulis surat", "Write a letter"), T("Masukkan amplop", "Put it in an envelope"), T("Tempel prangko", "Stick on a stamp"), T("Kirim di kotak pos", "Post it")]]),
 L("pattern", "quiz", T("Teka-teki Pola", "Pattern Puzzle"), "draw:seq:cr,sb,cr", make="pattern"),
 L("logic", "quiz", T("Jika ... Maka ...", "If ... Then ..."), "menu:dice", bank=[
  Q(1, T("JIKA hujan, MAKA pakai payung.\nSekarang hujan. Apa yang dilakukan robot?", "IF it rains, THEN use an umbrella.\nIt is raining now. What does the robot do?"), T("Pakai payung", "Uses an umbrella"), T("Melepas payung", "Puts it away"), T("Tidur", "Sleeps"), show="menu:rain"),
  Q(1, T("JIKA lampu merah, MAKA berhenti.\nLampunya merah. Mobil...", "IF the light is red, THEN stop.\nThe light is red. The car..."), T("Berhenti", "Stops"), T("Jalan terus", "Goes on"), T("Terbang", "Flies"), show="learn:show_trafficlight"),
  Q(1, T("JIKA lapar, MAKA makan. JIKA tidak, MAKA main.\nRobot tidak lapar. Ia...", "IF hungry, THEN eat. IF NOT, THEN play.\nThe robot is not hungry. It..."), T("Main", "Plays"), T("Makan", "Eats"), T("Menangis", "Cries")),
  Q(2, T("ULANGI 3 kali: lompat.\nBerapa kali robot melompat?", "REPEAT 3 times: jump.\nHow often does the robot jump?"), T("3", "3"), T("1", "1"), T("6", "6")),
  Q(2, T("ULANGI 2 kali: tepuk, lompat.\nApa yang terjadi?", "REPEAT 2 times: clap, jump.\nWhat happens?"), T("Tepuk, lompat, tepuk, lompat", "Clap, jump, clap, jump"), T("Tepuk, tepuk, lompat", "Clap, clap, jump"), T("Tepuk, lompat", "Clap, jump")),
  Q(2, T("Semua kucing punya ekor. Oyen adalah kucing. Jadi...", "All cats have tails. Oyen is a cat. So..."), T("Oyen punya ekor", "Oyen has a tail"), T("Oyen bisa terbang", "Oyen can fly"), T("Oyen adalah ikan", "Oyen is a fish"), show="learn:cat"),
  Q(3, T("JIKA cerah DAN libur, MAKA ke pantai.\nHari ini cerah, tetapi sekolah. Kita ke pantai?", "IF sunny AND a holiday, THEN go to the beach.\nIt is sunny, but a school day. Do we go?"), T("Tidak", "No"), T("Ya", "Yes"), show="menu:day", why=T("DAN berarti keduanya harus benar.", "AND means both must be true.")),
  Q(3, T("JIKA ada apel ATAU pisang, MAKA buat jus.\nAda pisang saja. Robot membuat jus?", "IF there is an apple OR a banana, THEN make juice.\nThere is only a banana. Does the robot make juice?"), T("Ya", "Yes"), T("Tidak", "No"), show="food:need_banana", why=T("ATAU berarti satu saja sudah cukup.", "OR means one is enough.")),
  Q(3, T("x = 2. Lalu x = x + 3.\nBerapa x sekarang?", "x = 2. Then x = x + 3.\nWhat is x now?"), T("5", "5"), T("2", "2"), T("23", "23")),
  Q(3, T("Kesalahan di dalam program disebut...", "A mistake in a program is called a..."), T("Bug", "Bug"), T("Bola", "Ball"), T("Baut", "Bolt"), why=T("Mencari dan memperbaiki bug disebut debugging.", "Finding and fixing bugs is called debugging."))]),
])

# --- 6 Culture
subject("culture", T("Budaya", "Culture"), "food:satay", "#f7d08a", T("Sejarah, makanan, pakaian, dan tradisi", "History, food, clothes and traditions"), [
 L("history", "quiz", T("Sejarah Landmark", "Landmark History"), "mark:EG", make="history"),
 L("dishes", "quiz", T("Makanan Dunia", "Food of the World"), "food:sushi", make="dishes"),
 L("houses", "quiz", T("Rumah Dunia", "Houses of the World"), "learn:house_ID_rumah_gadang", make="houses"),
 L("clothes", "quiz", T("Pakaian Dunia", "Clothes of the World"), "menu:ball", bank=[
  Q(1, T("Kimono adalah pakaian tradisional dari...", "The kimono is traditional dress from..."), ["Jepang", "Japan", "flag:JP"], ["Brasil", "Brazil", "flag:BR"], ["Mesir", "Egypt", "flag:EG"]),
  Q(1, T("Batik adalah kain indah dari...", "Batik is a beautiful cloth from..."), ["Indonesia", "Indonesia", "flag:ID"], ["Kanada", "Canada", "flag:CA"], ["Italia", "Italy", "flag:IT"]),
  Q(1, T("Topi lebar sombrero berasal dari...", "The wide sombrero hat comes from..."), ["Meksiko", "Mexico", "flag:MX"], ["Korea Selatan", "South Korea", "flag:KR"], ["Swiss", "Switzerland", "flag:CH"]),
  Q(2, T("Hanbok adalah pakaian tradisional dari...", "The hanbok is traditional dress from..."), ["Korea Selatan", "South Korea", "flag:KR"], ["Prancis", "France", "flag:FR"], ["Australia", "Australia", "flag:AU"]),
  Q(2, T("Kilt, rok kotak-kotak, dikenal dari Skotlandia di...", "The kilt is known from Scotland, in the..."), ["Inggris Raya", "United Kingdom", "flag:GB"], ["Thailand", "Thailand", "flag:TH"], ["Maroko", "Morocco", "flag:MA"]),
  Q(2, T("Selendang keffiyeh bermotif jaring dikenal dari...", "The keffiyeh scarf with its net pattern is known from..."), ["Palestina", "Palestine", "flag:PS"], ["Selandia Baru", "New Zealand", "flag:NZ"], ["Tiongkok", "China", "flag:CN"]),
  Q(3, T("Poncho hangat dipakai para gaucho di...", "Warm ponchos are worn by the gauchos of..."), ["Argentina", "Argentina", "flag:AR"], ["Singapura", "Singapore", "flag:SG"], ["Jepang", "Japan", "flag:JP"]),
  Q(3, T("Topi fez merah pernah banyak dipakai di...", "The red fez hat was once common in..."), ["Turki", "Turkey", "flag:TR"], ["Kanada", "Canada", "flag:CA"], ["Brasil", "Brazil", "flag:BR"]),
  Q(3, T("Djellaba, jubah bertudung, dipakai di...", "The djellaba, a robe with a hood, is worn in..."), ["Maroko", "Morocco", "flag:MA"], ["Italia", "Italy", "flag:IT"], ["Korea Selatan", "South Korea", "flag:KR"])]),
 L("traditions", "quiz", T("Tradisi Dunia", "Traditions of the World"), "menu:dance", bank=[
  Q(1, T("Di mana orang mengadakan karnaval samba yang meriah?", "Where is the lively samba carnival?"), ["Brasil", "Brazil", "flag:BR"], ["Jepang", "Japan", "flag:JP"], ["Mesir", "Egypt", "flag:EG"]),
  Q(1, T("Saat bunga sakura mekar, orang piknik di bawahnya. Di negara mana?", "When the cherry trees bloom, people picnic under them. In which country?"), ["Jepang", "Japan", "flag:JP"], ["Arab Saudi", "Saudi Arabia", "flag:SA"], ["Argentina", "Argentina", "flag:AR"]),
  Q(1, T("Setelah bulan Ramadan, umat Islam merayakan...", "After the month of Ramadan, Muslims celebrate..."), T("Idulfitri", "Eid al-Fitr"), T("Karnaval", "Carnival"), T("Halloween", "Halloween")),
  Q(2, T("Tahun Baru Imlek dirayakan dengan barongsai. Dari mana asalnya?", "Lunar New Year is celebrated with lion dances. Where do they come from?"), ["Tiongkok", "China", "flag:CN"], ["Meksiko", "Mexico", "flag:MX"], ["Prancis", "France", "flag:FR"]),
  Q(2, T("Songkran, tahun baru dengan bermain air, ada di...", "Songkran, the new year with water splashing, is in..."), ["Thailand", "Thailand", "flag:TH"], ["Swiss", "Switzerland", "flag:CH"], ["Turki", "Turkey", "flag:TR"]),
  Q(2, T("Angklung, alat musik bambu, berasal dari...", "The angklung, a bamboo instrument, comes from..."), ["Indonesia", "Indonesia", "flag:ID"], ["Inggris Raya", "United Kingdom", "flag:GB"], ["Mesir", "Egypt", "flag:EG"]),
  Q(3, T("Haka adalah tarian tradisional orang Maori di...", "The haka is a traditional dance of the Maori in..."), ["Selandia Baru", "New Zealand", "flag:NZ"], ["Italia", "Italy", "flag:IT"], ["Uni Emirat Arab", "United Arab Emirates", "flag:AE"]),
  Q(3, T("Tarian tango lahir di Buenos Aires, ibu kota...", "The tango was born around Buenos Aires, the capital of..."), ["Argentina", "Argentina", "flag:AR"], ["Korea Selatan", "South Korea", "flag:KR"], ["Maroko", "Morocco", "flag:MA"]),
  Q(3, T("Alphorn, terompet kayu yang sangat panjang, dimainkan di...", "The alphorn, a very long wooden horn, is played in..."), ["Swiss", "Switzerland", "flag:CH"], ["Singapura", "Singapore", "flag:SG"], ["Brasil", "Brazil", "flag:BR"])]),
 L("m_cook", "mission", T("Misi: Masak Hidangan", "Mission: Cook a Dish"), "menu:pot_big", need={"note": "cook", "count": 1}, text=T("Masak satu hidangan negara ini. Buka Tas, lalu pilih masak!", "Cook one dish of this country. Open the Bag and choose cooking!")),
])

# --- 7 Everyday life
subject("life", T("Kehidupan Sehari-hari", "Everyday Life"), "learn:show_firstaid", "#a8dcd6", T("Sehat, bersih, aman, dan profesi", "Healthy, clean, safe, and jobs"), [
 L("healthy", "sort", T("Makanan Sehat", "Healthy Food"), "food:need_broccoli", ask=T("Dimakan sering atau sesekali saja?", "Eat it often, or only now and then?"), baskets=[["Sering", "Often", "#8fc98a"], ["Sesekali", "Now and then", "#ffd98a"]], items=[
  ["food:need_apple", "Apel", "Apple", 0], ["food:need_carrot", "Wortel", "Carrot", 0], ["food:need_broccoli", "Brokoli", "Broccoli", 0], ["food:need_fish", "Ikan", "Fish", 0], ["food:need_egg", "Telur", "Egg", 0], ["food:need_banana", "Pisang", "Banana", 0], ["food:need_water", "Air putih", "Water", 0],
  ["food:donuts", "Donat", "Donut", 1], ["food:need_chocolate", "Cokelat", "Chocolate", 1], ["food:churros", "Churros", "Churros", 1], ["food:need_sugar", "Gula", "Sugar", 1], ["food:hokey_pokey", "Es krim", "Ice cream", 1]]),
 L("hygiene", "order", T("Cuci Tangan", "Wash Your Hands"), "learn:show_sink", ask=T("Urutkan supaya tangan bersih!", "Put the steps in order for clean hands!"), sets=[
  [T("Basahi tangan", "Wet your hands"), T("Beri sabun", "Take soap"), T("Gosok 20 detik", "Rub for 20 seconds"), T("Bilas air", "Rinse"), T("Keringkan", "Dry them")],
  [T("Tutup mulut saat bersin", "Cover your sneeze"), T("Buang tisu", "Throw the tissue away"), T("Cuci tangan", "Wash your hands")],
  [T("Main di luar", "Play outside"), T("Mandi", "Take a bath"), T("Pakai baju bersih", "Put on clean clothes"), T("Makan malam", "Have dinner"), T("Sikat gigi", "Brush your teeth"), T("Tidur", "Sleep")]]),
 L("traffic", "quiz", T("Aman di Jalan", "Safe on the Road"), "learn:show_trafficlight", bank=[
  Q(1, T("Lampu merah artinya...", "A red light means..."), T("Berhenti", "Stop"), T("Jalan", "Go"), T("Lari", "Run"), show="learn:show_trafficlight"),
  Q(1, T("Di mana tempat menyeberang yang aman?", "Where is it safe to cross?"), T("Zebra cross", "The zebra crossing") + ["learn:show_crossing"], T("Tikungan jalan", "On a bend"), T("Di antara mobil", "Between cars")),
  Q(1, T("Saat naik sepeda, kita memakai...", "When we ride a bicycle, we wear..."), T("Helm", "A helmet"), T("Topi pesta", "A party hat"), T("Sandal", "Slippers"), show="learn:drive_bicycle"),
  Q(1, T("Di dalam mobil, kita harus memakai...", "In a car we must wear a..."), T("Sabuk pengaman", "Seat belt"), T("Payung", "Umbrella"), T("Sepatu roda", "Pair of skates")),
  Q(2, T("Lampu kuning artinya...", "A yellow light means..."), T("Hati-hati, bersiap berhenti", "Careful, get ready to stop"), T("Cepat-cepat", "Hurry"), T("Bermain", "Play"), show="learn:show_trafficlight"),
  Q(2, T("Bola menggelinding ke jalan. Apa yang kamu lakukan?", "Your ball rolls onto the road. What do you do?"), T("Berhenti dan minta tolong orang dewasa", "Stop and ask a grown-up"), T("Langsung lari mengambil", "Run after it"), T("Menutup mata", "Close your eyes")),
  Q(2, T("Saat palang kereta turun, kita...", "When the railway gate comes down, we..."), T("Menunggu di belakang palang", "Wait behind the gate"), T("Lewat di bawahnya", "Go under it"), T("Memanjat", "Climb it")),
  Q(3, T("Mobil ambulans membunyikan sirene. Mobil lain sebaiknya...", "An ambulance sounds its siren. Other cars should..."), T("Memberi jalan", "Make way"), T("Berlomba", "Race it"), T("Ikut membunyikan klakson", "Honk too"), show="learn:drive_ambulance"),
  Q(3, T("Berjalan di jalan gelap, baju apa yang paling mudah terlihat?", "Walking in the dark, which clothes are easiest to see?"), T("Baju terang", "Bright clothes"), T("Baju hitam", "Black clothes"), T("Baju cokelat", "Brown clothes"), show="menu:night")]),
 L("jobs", "quiz", T("Kenali Profesi", "Who Does What?"), "learn:show_suit", bank=[
  Q(1, T("Siapa yang mengendarai mobil ini?", "Who drives this one?"), T("Pemadam kebakaran", "Firefighter"), T("Guru", "Teacher"), T("Koki", "Cook"), show="learn:drive_fire_truck"),
  Q(1, T("Siapa yang memakai alat ini?", "Who uses this?"), T("Dokter", "Doctor"), T("Petani", "Farmer"), T("Pilot", "Pilot"), show="learn:show_stethoscope"),
  Q(1, T("Siapa yang mengajar di sekolah?", "Who teaches at school?"), T("Guru", "Teacher"), T("Polisi", "Police officer"), T("Nelayan", "Fisher"), show="learn:show_board"),
  Q(1, T("Siapa yang menanam padi dan sayur?", "Who grows rice and vegetables?"), T("Petani", "Farmer"), T("Dokter gigi", "Dentist"), T("Penyanyi", "Singer"), show="food:need_carrot"),
  Q(2, T("Siapa yang membantu kita mencari buku?", "Who helps us find books?"), T("Pustakawan", "Librarian"), T("Montir", "Mechanic"), T("Masinis", "Train driver"), show="learn:show_tales"),
  Q(2, T("Siapa yang memperbaiki mobil?", "Who repairs cars?"), T("Montir", "Mechanic"), T("Koki", "Cook"), T("Pelukis", "Painter"), show="learn:drive_car"),
  Q(2, T("Siapa yang mengatur lalu lintas dan menjaga keamanan?", "Who directs traffic and keeps us safe?"), T("Polisi", "Police officer"), T("Tukang roti", "Baker"), T("Penari", "Dancer"), show="learn:drive_police_car"),
  Q(3, T("Siapa yang merancang gedung dan jembatan?", "Who designs buildings and bridges?"), T("Arsitek dan insinyur", "Architects and engineers"), T("Dokter hewan", "Vets"), T("Penyiar radio", "Radio hosts")),
  Q(3, T("Siapa yang mempelajari bintang dan planet?", "Who studies stars and planets?"), T("Astronom", "Astronomer"), T("Apoteker", "Pharmacist"), T("Penjahit", "Tailor"), show="learn:show_planets")]),
 L("m_safe", "mission", T("Misi: Kota Aman", "Mission: A Safe Town"), "learn:show_crossing", need={"items": ["road_cross", "zebra_lights", "avenue_cross", "street_lamp", "hydrant", "police_station", "fire_station", "hospital", "clinic", "police_post"], "count": 3}, text=T("Bangun 3 hal yang membuat kota aman: zebra cross, lampu jalan, hidran, atau rumah sakit.", "Build 3 things that keep a town safe: a zebra crossing, street lamp, hydrant or hospital.")),
])

# --- 8 Creativity
subject("create", T("Kreativitas", "Creativity"), "menu:paint", "#f7b8d0", T("Menggambar, musik, dan merancang kota", "Drawing, music and city design"), [
 L("paint", "paint", T("Menggambar", "Drawing"), "menu:brush"),
 L("tune", "tune", T("Bermain Nada", "Play a Tune"), "draw:thing:note"),
 L("colours", "quiz", T("Mencampur Warna", "Mixing Colours"), "learn:show_paint", make="colours"),
 L("m_house", "mission", T("Misi: Rancang Halaman", "Mission: Design a Garden"), "menu:home", need={"kinds": [["homes"], ["nature"], ["decor"]], "count": 3}, text=T("Bangun satu rumah, satu tanaman, dan satu hiasan. Lahan kosong cocok untuk ini!", "Build one house, one plant and one decoration. The empty land is just right!")),
 L("m_city", "mission", T("Misi: Rancang Kota", "Mission: Design a City"), "menu:city", need={"kinds": [["homes"], ["shops"], ["schools"], ["road"], ["nature"], ["sports"]], "count": 6}, text=T("Bangun rumah, toko, sekolah, jalan, tanaman, dan tempat bermain. Semua orang butuh itu!", "Build a home, a shop, a school, a road, a plant and a place to play. Everyone needs those!")),
])

# --- 9 Character
subject("heart", T("Karakter", "Character"), "menu:heart", "#f4a8a0", T("Berbagi, bekerja sama, dan menghargai", "Sharing, teamwork and respect"), [
 L("kind", "quiz", T("Apa yang Kamu Lakukan?", "What Would You Do?"), "menu:happy", bank=[
  Q(1, T("Temanmu tidak membawa bekal. Kamu...", "Your friend has no lunch. You..."), T("Berbagi bekal", "Share your lunch"), T("Makan sembunyi-sembunyi", "Eat in secret"), T("Menertawakannya", "Laugh at them"), why=T("Berbagi membuat semua senang.", "Sharing makes everyone happy.")),
  Q(1, T("Temanmu jatuh saat bermain. Kamu...", "Your friend falls while playing. You..."), T("Membantunya berdiri", "Help them up"), T("Terus bermain", "Keep playing"), T("Pergi", "Walk away")),
  Q(1, T("Kamu memecahkan gelas. Kamu...", "You break a glass. You..."), T("Berkata jujur dan meminta maaf", "Tell the truth and say sorry"), T("Menyembunyikannya", "Hide it"), T("Menyalahkan adik", "Blame your brother"), why=T("Jujur itu berani!", "Telling the truth is brave!")),
  Q(2, T("Ada anak baru di kelas yang duduk sendiri. Kamu...", "A new child sits alone in class. You..."), T("Mengajaknya bermain", "Ask them to play"), T("Berbisik tentangnya", "Whisper about them"), T("Tidak peduli", "Do nothing"), why=T("Satu sapaan bisa jadi awal persahabatan.", "One hello can start a friendship.")),
  Q(2, T("Kamu kalah dalam permainan. Kamu...", "You lose a game. You..."), T("Memberi selamat kepada pemenang", "Congratulate the winner"), T("Membuang mainannya", "Throw the toy"), T("Curang lain kali", "Cheat next time")),
  Q(2, T("Dua teman ingin mainan yang sama. Sebaiknya...", "Two friends want the same toy. Better..."), T("Bergantian", "Take turns"), T("Berebut", "Fight over it"), T("Dirusak saja", "Break it")),
  Q(3, T("Temanmu diejek. Kamu...", "Your friend is being teased. You..."), T("Menemaninya dan memberi tahu guru", "Stay with them and tell the teacher"), T("Ikut mengejek", "Join in"), T("Merekam videonya", "Film it")),
  Q(3, T("Temanmu punya pendapat berbeda. Kamu...", "Your friend has a different opinion. You..."), T("Mendengarkan dulu", "Listen first"), T("Berteriak", "Shout"), T("Tidak mau berteman lagi", "Stop being friends"))]),
 L("respect", "quiz", T("Berbeda Itu Indah", "Different Is Beautiful"), "menu:people", bank=[
  Q(1, T("Temanmu berbicara bahasa lain di rumah. Itu...", "Your friend speaks another language at home. That is..."), T("Menarik, kita bisa belajar kata baru", "Interesting, we can learn new words"), T("Aneh", "Strange"), T("Salah", "Wrong")),
  Q(1, T("Setiap Countryball punya bendera berbeda. Artinya...", "Every Countryball has a different flag. That means..."), T("Kita bisa berteman dengan semua", "We can be friends with all of them"), T("Hanya satu yang hebat", "Only one is great"), T("Harus sama semua", "All must be the same"), show="flag:ID"),
  Q(2, T("Temanmu berdoa dengan cara berbeda. Kamu...", "Your friend prays in a different way. You..."), T("Menghormatinya dan tenang", "Respect it and stay quiet"), T("Mengganggunya", "Disturb them"), T("Menirukan sambil tertawa", "Copy them and laugh")),
  Q(2, T("Temanmu memakai kursi roda. Saat bermain, kita...", "Your friend uses a wheelchair. When we play, we..."), T("Memilih permainan yang bisa diikuti semua", "Pick a game everyone can join"), T("Meninggalkannya", "Leave them out"), T("Menatapnya terus", "Stare")),
  Q(2, T("Temanmu dari negara lain belum lancar berbicara. Kita sebaiknya...", "Your friend from abroad does not speak fluently yet. We should..."), T("Berbicara pelan dan membantu", "Speak slowly and help"), T("Menertawakannya", "Laugh at them"), T("Pura-pura tidak dengar", "Pretend not to hear"), show="menu:letters"),
  Q(3, T("Makanan dari negara lain baunya berbeda. Kita sebaiknya berkata...", "Food from another country smells different. We might say..."), T("Boleh aku mencicipi?", "May I try some?"), T("Ih, jangan dekat-dekat!", "Yuck, keep away!"), T("Buang saja", "Throw it away"), show="food:kimchi"),
  Q(3, T("Kerja kelompok paling baik jika...", "Group work goes best when..."), T("Setiap orang mendapat tugas", "Everyone has a task"), T("Satu orang mengerjakan semua", "One person does it all"), T("Semua diam", "Nobody does anything"))]),
 L("duty", "sort", T("Tanggung Jawabku", "My Responsibilities"), "menu:yes", ask=T("Anak yang bertanggung jawab melakukannya?", "Would a responsible child do this?"), baskets=[["Ya, bagus!", "Yes, great!", "#8fc98a"], ["Jangan, ya", "Better not", "#f4b0a0"]], items=[
  ["learn:trash_bins", "Buang sampah di tempatnya", "Put rubbish in the bin", 0], ["menu:book", "Mengerjakan PR", "Do homework", 0], ["learn:cat", "Memberi makan kucing", "Feed the cat", 0], ["menu:sleep", "Tidur tepat waktu", "Go to bed on time", 0], ["learn:show_can", "Menyiram tanaman", "Water the plants", 0], ["menu:heart", "Menepati janji", "Keep a promise", 0],
  ["menu:slow", "Menunda sampai lupa", "Put it off and forget", 1], ["menu:sad", "Mengejek teman", "Tease a friend", 1], ["menu:pencil", "Mencoret dinding", "Draw on walls", 1], ["draw:thing:tv", "Menonton TV sampai larut", "Watch TV until late", 1]]),
 L("m_share", "mission", T("Misi: Berbagi Makanan", "Mission: Share Some Food"), "menu:food", need={"note": "share", "count": 2}, text=T("Bagikan makanan kepada 2 warga. Pegang makanan, lalu dekati warga.", "Share food with 2 residents. Hold some food and go up to them.")),
 L("m_clean", "mission", T("Misi: Bersih-bersih Bersama", "Mission: Clean Up Together"), "learn:trash_bins", need={"note": "clean_done", "count": 1}, text=T("Bangun Pos Bersih Pantai dari rak Alam, lalu kumpulkan sampahnya bersama warga.", "Build a Beach Cleaning Post from the Nature shelf, then collect the litter with the residents.")),
])

# --- Pictures ---------------------------------------------------------------------
# Every question, step and basket has one, so that who cannot read well can follow.
L_ = "learn:pic_"
SHOW = {"Daratan yang dikelilingi": L_ + "island", "Gunung yang bisa": "learn:show_volcano", "Samudra terbesar": "draw:map:-160:0", "Jarum kompas": L_ + "compass", "Garis khayal": "draw:equator", "Benua terbesar": "draw:map:90:45",
 "Pelangi muncul": L_ + "rainbow", "Alat untuk mengukur suhu": L_ + "thermometer", "\"Dua sahabat": L_ + "cake", "\"Kota itu dulu": L_ + "river",
 "Saat diberi hadiah": "draw:scene:FR,happy:JP,happy:learn/pic_gift", "Saat tidak sengaja": "draw:scene:ID,sad:TH,surprised:", "Saat meminta bantuan": "draw:scene:KR,sad:IT,happy:learn/pic_blocks_tower",
 "\"Thank you\"": "draw:scene:FR,happy:JP,happy:learn/pic_gift", "\"See you": "draw:scene:GB,happy:ID,happy:menu/wave", "\"How are": "draw:scene:US,happy:ID,happy:learn/pic_speech", "\"What is your": "draw:scene:AU,happy:ID,happy:learn/pic_speech",
 "JIKA lapar": "learn:show_robot", "ULANGI 3": "learn:show_robot", "ULANGI 2": "learn:show_robot", "x = 2": "draw:seq:2,?", "Kesalahan di dalam": L_ + "beetle", "Setelah bulan Ramadan": L_ + "ketupat",
 "Di dalam mobil": L_ + "car_seat", "Bola menggelinding": L_ + "road_ball", "Saat palang kereta": "learn:rail_crossing", "Siapa yang merancang": L_ + "blueprint",
 "Temanmu tidak membawa": "draw:scene:ID,happy:JP,sad:learn/pic_lunchbox", "Temanmu jatuh": "draw:scene:TH,surprised:FR,sad:", "Kamu memecahkan": L_ + "broken_glass", "Ada anak baru": "draw:scene:KR,happy:MA,sad:learn/show_board", "Kamu kalah": "draw:scene:ID,happy:IT,happy:learn/pic_trophy",
 "Dua teman ingin": "draw:scene:FR,surprised:TH,surprised:learn/pic_toy", "Temanmu diejek": "draw:scene:ID,happy:CH,sad:menu/heart", "Temanmu punya pendapat": "draw:scene:JP,happy:FR,surprised:learn/pic_speech",
 "Temanmu berbicara bahasa lain": "draw:scene:ID,happy:KR,happy:learn/pic_speech", "Temanmu berdoa": L_ + "prayer_rug", "Temanmu memakai kursi": L_ + "wheelchair", "Kerja kelompok": "draw:scene:JP,happy:MA,happy:learn/pic_blocks_tower"}
ANSWER = {"Payung": "umbrella", "Kacamata hitam": "sunglasses", "Kipas": "hand_fan", "Pulau": "island", "Danau": "lake", "Sungai": "river", "Helm": "helmet", "Topi pesta": "party_hat", "Sandal": "slippers", "Sabuk pengaman": "car_seat", "Sepatu roda": "skates"}
STEP = {"Tanam biji": "seed", "Siram air": "learn:show_can", "Tunas muncul": "sprout", "Daun tumbuh": "leaves", "Bunga mekar": "flower", "Telur": "bug_eggs", "Ulat": "caterpillar", "Kepompong": "cocoon", "Kupu-kupu": "butterfly", "Telur ayam": "nest_egg", "Menetas": "hatching", "Anak ayam": "chick", "Ayam besar": "learn:chicken",
 "Ambil sikat gigi": "toothbrush", "Beri pasta gigi": "toothpaste_on", "Sikat gigi": "brushing", "Berkumur": "glass", "Didihkan air": "boil", "Masukkan mie": "noodles_in", "Tunggu matang": "clock_wait", "Tuang ke mangkuk": "noodle_bowl", "Makan": "noodle_eat",
 "Berhenti di tepi jalan": "draw:thing:stop", "Lihat kanan dan kiri": "draw:thing:look", "Jalan sepi": "learn:road", "Menyeberang": "learn:show_crossing", "Pakai kaus kaki": "socks", "Pakai sepatu": "shoes", "Ikat tali sepatu": "laces", "Pergi ke sekolah": "learn:school",
 "Ambil kertas": "blank_paper", "Tulis surat": "letter", "Masukkan amplop": "envelope", "Tempel prangko": "stamp", "Kirim di kotak pos": "learn:mailbox", "Basahi tangan": "tap", "Beri sabun": "soap", "Gosok 20 detik": "lather", "Bilas air": "rinse", "Keringkan": "towel",
 "Tutup mulut saat bersin": "tissue", "Buang tisu": "bin_green", "Cuci tangan": "tap", "Main di luar": "learn:football_pitch", "Mandi": "bath", "Pakai baju bersih": "shirt", "Makan malam": "food:satay", "Tidur": "menu:sleep"}
BASKET = {"Hutan": "forest", "Peternakan": "farm", "Dekat air": "pond", "Sisa makhluk hidup": "bin_green", "Bisa didaur ulang": "bin_yellow", "Hemat energi": "learn:solar_field", "Boros energi": "lamp_day", "Sering": "food:salad_sayur", "Sesekali": "food:donuts", "Ya, bagus!": "menu:yes", "Jangan, ya": "menu:no"}
ITEM = {"Kulit pisang": "banana_peel", "Sisa apel": "apple_core", "Kulit telur": "eggshell", "Daun kering": "dry_leaf", "Kulit jeruk": "orange_peel", "Sisa wortel": "carrot_top", "Botol plastik": "bottle", "Kertas bekas": "paper", "Kaleng": "can", "Kardus": "cardboard", "Stoples kaca": "jar",
 "Buka jendela saat siang": "window_open", "Matikan lampu saat pergi": "lamp_off", "Lampu menyala saat siang": "lamp_day", "Keran dibiarkan terbuka": "tap_running", "TV menyala tanpa ditonton": "tv_on", "Kulkas dibiarkan terbuka": "fridge_open", "Menonton TV sampai larut": "tv_on", "Mencoret dinding": "wall_crayon", "Mengerjakan PR": "letter"}
def pic(v): return v if ":" in v else L_ + v
used = set()
for s in S:
    for l in s["lessons"]:
        for q in l.get("bank", []):
            for k, v in SHOW.items():
                if q["ask"][0].startswith(k): q["show"] = v; used.add(k)
            if all(a[0] in ANSWER for a in q["answers"]): q["answers"] = [a[:2] + [pic(ANSWER[a[0]])] for a in q["answers"]]
        if l["kind"] == "order" and not l.get("words"):
            for one in l.get("sets", []):
                for i, a in enumerate(one):
                    if len(a) < 3: one[i] = a + [pic(STEP[a[0]])]
        for b in l.get("baskets", []): b.append(pic(BASKET[b[0]]))
        for i in l.get("items", []):
            if i[1] in ITEM: i[0] = pic(ITEM[i[1]])
        assert all(q["show"] or any(len(a) > 2 for a in q["answers"]) for q in l.get("bank", [])), l["id"]
assert used == set(SHOW), set(SHOW) - used

CAPITALS = {"ID": "Jakarta", "MY": "Kuala Lumpur", "SA": "Riyadh", "JP": "Tokyo", "KR": "Seoul", "SG": T("Singapura", "Singapore"), "TH": "Bangkok", "CN": "Beijing", "TR": "Ankara", "AE": "Abu Dhabi", "EG": T("Kairo", "Cairo"), "MA": "Rabat",
 "GB": "London", "FR": "Paris", "IT": T("Roma", "Rome"), "CH": "Bern", "US": "Washington, D.C.", "CA": "Ottawa", "MX": T("Kota Meksiko", "Mexico City"), "BR": "Brasília", "AR": "Buenos Aires", "AU": "Canberra", "NZ": "Wellington"}
CONT = [["Asia", "Asia", "#ffd98a"], ["Afrika", "Africa", "#f4b98a"], ["Eropa", "Europe", "#a8c8f0"], ["Amerika", "America", "#b7e0a0"], ["Oseania", "Oceania", "#c9b8f0"]]
CONTINENT = {0: "ID MY SA PS JP KR SG TH CN AE", 1: "EG MA ZA", 2: "GB FR IT CH", 3: "US CA MX BR AR", 4: "AU NZ"}
HOUSES = [["ID", "rumah_gadang"], ["ID", "honai"], ["JP", "minka"], ["MA", "rumah_biru"], ["CH", "chalet"]]
WORDS = [ # picture, Indonesian, English, level
 ["food:need_apple", "apel", "apple", 1], ["food:need_banana", "pisang", "banana", 1], ["food:need_egg", "telur", "egg", 1], ["food:need_fish", "ikan", "fish", 1], ["food:need_milk", "susu", "milk", 1], ["learn:cat", "kucing", "cat", 1], ["learn:cow", "sapi", "cow", 1], ["learn:duck", "bebek", "duck", 1], ["learn:drive_car", "mobil", "car", 1], ["menu:star", "bintang", "star", 1], ["menu:home", "rumah", "house", 1], ["menu:ball", "bola", "ball", 1],
 ["food:need_bread", "roti", "bread", 2], ["food:need_carrot", "wortel", "carrot", 2], ["food:need_rice", "nasi", "rice", 2], ["learn:horse", "kuda", "horse", 2], ["learn:goat", "kambing", "goat", 2], ["learn:rabbit", "kelinci", "rabbit", 2], ["learn:monkey", "monyet", "monkey", 2], ["learn:drive_bus", "bus", "bus", 2], ["menu:rain", "hujan", "rain", 2], ["menu:book", "buku", "book", 2], ["menu:hand", "tangan", "hand", 2], ["draw:shape:leaf", "daun", "leaf", 2],
 ["food:need_orange", "jeruk", "orange", 3], ["food:need_cheese", "keju", "cheese", 3], ["learn:elephant", "gajah", "elephant", 3], ["learn:drive_bicycle", "sepeda", "bicycle", 3], ["learn:chicken", "ayam", "chicken", 3], ["learn:sheep", "domba", "sheep", 3], ["learn:drive_fire_truck", "pemadam", "firefighter", 3], ["menu:cloudy", "awan", "cloud", 3], ["menu:night", "bulan", "moon", 3], ["menu:pencil", "pensil", "pencil", 3], ["menu:plane", "pesawat", "plane", 3], ["menu:train", "kereta", "train", 3]]
# Robot boards: S start (facing right), G goal, # water, * star to collect on the way.
ROBOT = [[["S..G"], 1], [["S...", "...G"], 1], [["S.#.", "...G", "...."], 1], [["S.*..", "....G"], 1], [["S#...", ".#.#.", "...#G"], 2], [["S...*", "###..", "G...."], 2], [["....G", "...#.", "..#..", ".#...", "S...."], 2], [["S*...", ".##.*", ".#G..", "....."], 2],
 [["S.*#..", "##.#.G", "...*..", ".####.", "......"], 3], [["*....*", ".####.", "S#G...", ".####.", "*....."], 3], [["S.#...", "#.#.#.", "#...#G"], 3], [["S.#####", "#..####", "##..###", "###..##", "####.G#"], 3]]
ROBOT = [{"rows": r, "level": l} for r, l in ROBOT]
PLACES = {"school": [s["id"] for s in S], "library": ["lang", "culture"], "museum": ["geo", "culture"], "university": ["science", "code"], "observatory": ["science", "geo"], "market_hall": ["math", "life"], "hospital": ["life"], "fire_station": ["life", "heart"], "police_station": ["life", "heart"], "greenhouse": ["science"]}

catalog = {}
def items_of(cc):
    if cc not in catalog:
        cfg = [c for c in json.load(open("data/countries/index.json", encoding="utf-8"))["countries"] if c["id"] == cc][0]
        catalog[cc] = {i["id"] for i in json.load(open(json.load(open(cfg["config"].replace("res://", ""), encoding="utf-8"))["catalog"].replace("res://", ""), encoding="utf-8"))["items"]}
    return catalog[cc]
# The first two houses of a country are its own, by the way the shelves are ordered.
HOUSES = []
common = set.intersection(*[items_of(c) for c in CAPITALS])
for c in json.load(open("data/countries/index.json", encoding="utf-8"))["countries"]:
    cat = json.load(open(json.load(open(c["config"].replace("res://", ""), encoding="utf-8"))["catalog"].replace("res://", ""), encoding="utf-8"))
    own = [i["id"] for i in cat["items"] if i["category"] == "homes" and i["id"] not in common and i["id"] != "apartment"]
    if own: HOUSES.append([c["id"], own[:3], [i["name"] for i in cat["items"] if i["id"] in own[:3]]])

out = {"subjects": S, "capitals": {k: v if isinstance(v, list) else [v, v] for k, v in CAPITALS.items()}, "continents": CONT, "continent_of": {c: int(k) for k, v in CONTINENT.items() for c in v.split()}, "houses": HOUSES, "words": WORDS, "robot": ROBOT, "places": PLACES}
text = json.dumps(out, ensure_ascii=False)
foods = json.load(open("data/food/menus.json", encoding="utf-8"))
learn = set(re.findall(r"learn/([a-z_]+)", text))
made = json.load(open("data/models/learn.json", encoding="utf-8"))
for sheet, id in re.findall(r'"(food|learn|menu|item|mark|flag):([^"]+)"', text):
    if sheet == "food": assert (id[5:] in foods["needs"]) if id.startswith("need_") else id in foods["foods"], id
    if sheet == "learn" and not id.startswith("house_"): learn.add(id)
    if sheet == "menu": open("assets/icons/menu/%s.svg" % id).close()
    if sheet == "item": assert id.split(":")[1] in items_of(id.split(":")[0]), id
out["learn"] = sorted(learn) + ["house_%s_%s" % (h[0], i) for h in HOUSES for i in h[1]]
for id in re.findall(r"menu/([a-z_]+)", text): open("assets/icons/menu/%s.svg" % id).close()
for id in learn: assert not id.startswith("pic_") or id in made, id
for w in WORDS: assert w[1].isalpha() and w[2].isalpha(), w
ids = [l["id"] for s in S for l in s["lessons"]]; assert len(ids) == len(set(ids))
for s in S:
    for l in s["lessons"]:
        if "bank" in l:
            for lv in (1, 2, 3): assert sum(q["level"] == lv for q in l["bank"]) >= 2, (l["id"], lv)
json.dump(out, open("data/academy/academy.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
print(len(S), "subjects,", len(ids), "lessons,", sum(len(l.get("bank", [])) for s in S for l in s["lessons"]), "questions,", len(learn), "pictures to draw;", [h[:2] for h in HOUSES][:30])
