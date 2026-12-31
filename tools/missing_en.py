"""Lists every text of the game data that has no English yet, for tools/lang_en.txt.
python tools/missing_en.py [out.txt]   Ends with an error when something is missing."""
import collections, glob, json, re, sys
R = lambda f: json.load(open(f, encoding="utf8"))
en = R("data/lang/en.json"); miss = collections.OrderedDict()
# Words that are the same in both languages.
SAME = set(open("tools/lang_same.txt", encoding="utf8").read().split("\n")) if glob.glob("tools/lang_same.txt") else set()
def add(kind, t):
    if isinstance(t, str) and re.search(r"[A-Za-z]{2}", t) and t not in en and t not in SAME: miss.setdefault(t, kind)
def deep(kind, x):
    for y in ([x] if isinstance(x, str) else x if isinstance(x, list) else x.values() if isinstance(x, dict) else []):
        add(kind, y) if isinstance(y, str) else deep(kind, y)
for c in R("data/countries/index.json")["countries"]: add("name", c["name"]); add("about", c["about"]); add("region", c["region"])
for f in sorted(glob.glob("data/guide/*.json")):
    for x in R(f)["facts"]: add("name", x["topic"]); add("fact", x["text"])
for f in sorted(glob.glob("data/landmarks/*.json")):
    for k, v in R(f).items():
        if k in ("title", "place", "about", "quiet_text", "name"): deep("landmark", v)
        if k == "item": add("name", v.get("name", ""))
for f in sorted(glob.glob("data/characters/*_npcs.json")):
    d = R(f)
    for n in d["npcs"]: deep("npc", n["lines"])
    for k in d:
        if k not in ("npcs", "pennant"): deep("say", d[k])
for f in sorted(glob.glob("data/characters/*_animals.json")):
    for a in R(f)["animals"]: add("name", a["name"]); add("say", a.get("call", ""))
for f in sorted(glob.glob("data/living/*.json")):
    d = R(f)
    for e in d.get("events", []) + d.get("seasons", []): add("name", e["name"])
    if f.endswith("programs.json"):
        for v in d.values(): [add("name", x["name"]) for x in v]
for c in R("data/countries/index.json")["countries"]:
    for i in R(R(c["config"][6:])["catalog"][6:])["items"]: add("name", i["name"])
for f in sorted(glob.glob("data/transportation/*.json")):
    for k in ("road", "rail", "water", "air"): [add("name", x["name"]) for x in R(f)[k]]
# Sentences in the scripts.
for f in glob.glob("scripts/**/*.gd", recursive=True):
    for s in re.findall(r'(?:U\.t|_say|toast|hint|label|button|tip|_entry)\((?:"[a-z_]+", )?"((?:[^"\\]|\\.)*)"', open(f, encoding="utf8").read()): add("code", s.replace('\\n', '\n').replace('\\"', '"'))
n = collections.Counter(miss.values()); print(sum(n.values()), "without English", dict(n), sum(map(len, miss)), "letters")
if len(sys.argv) > 1: open(sys.argv[1], "w", encoding="utf8", newline="\n").write("".join("%s\t%s\n" % (k, t.replace("\n", "\\n")) for t, k in miss.items()))
sys.exit(bool(miss))
