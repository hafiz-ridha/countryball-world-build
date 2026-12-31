"""Joins the English words into data/lang/en.json.   python tools/make_lang.py
What is not listed is shown in Indonesian: the stories of residents, longer descriptions and most proper names."""
import json, re
R = lambda f: json.load(open(f, encoding="utf8"))
out = {**R("tools/world/names_en.json"), **R("tools/world/food_en.json"), **R("tools/world/rescue_en.json")}
marks = lambda s: (sorted(re.findall(r"%[sd]", s)), [m for m in re.findall(r"%[sd]", s)], sorted(re.findall(r"\{\w+\}", s)))
for n, line in enumerate(open("tools/lang_en.txt", encoding="utf8")):
    line = line.rstrip("\n").replace("\\n", "\n")
    if not line: continue
    a, b = line.split("=", 1); assert marks(a) == marks(b), (n + 1, a, b); out[a] = b
json.dump(out, open("data/lang/en.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=0); print(len(out), "words")
