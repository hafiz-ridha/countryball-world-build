"""Gives every country its harbour, its jetty on the beach and the courses of
its boats. Run after tools/world/make.py, from the project folder."""
import json

PAINT = ["#2f6fae", "#c8402f", "#1f7a6d", "#3a3f6e", "#e98a3a"]
# Unmirrored: the old pier at x = 16, the harbour in the west, the jetty in the east.
FAR = [[16, 58.6], [-12, 72], [-56, 84], [-78, 86], [-70, 97], [0, 104], [72, 94], [70, 84], [36, 70]]
NEAR = [[48, 51.8], [62, 53.5], [75, 59], [70, 67], [54, 68], [38, 62], [36, 54.5]]

for number, country in enumerate(json.load(open("data/countries/index.json", encoding="utf-8"))["countries"]):
    path = country["config"][6:]
    config = json.load(open(path, encoding="utf-8"))
    moves = config["transportation"][6:]
    traffic = json.load(open(moves, encoding="utf-8"))
    if config["id"] == "SA":
        # A bay of the Red Sea in the south-west; the quay looks west.
        config["harbour"] = {"at": [-92, 52], "yaw": -90, "outer": 1, "jetty": [-94, 76]}
        course = [[-114.6, 73.2], [-118, 71], [-126, 72], [-131, 80], [-129, 92], [-121, 95], [-114.6, 86]]
        boat = dict(id="dhow", name="Perahu Dhow", model="dhow", color="#8a5a34", speed=1.8, dwell=18, size=[2.4, 2.4, 6.2], riders=[[0, 1.0, 0.3, 0.38], [0.4, 1.0, -1.4, 0.38]], points=course, stops=[0], board=[-112.2, 0.1, 76])
        traffic["water"] = [boat]
    else:
        m = -1 if config["id"] == "ID" else 1
        config["harbour"] = {"at": [-56 * m, 29], "yaw": 0, "outer": -m, "jetty": [48 * m, 30.5]}
        for n, boat in enumerate(traffic["water"][:2]):
            boat["points"] = [[x * m, z] for x, z in (FAR, NEAR)[n]]
            boat["stops"] = [0]
            boat["board"] = [16 * m, 0.1, 55.2] if n == 0 else [48 * m, 0.1, 48.8]
    config["harbour"]["terminal"] = config["id"].lower() + "_ferry_terminal"
    config["harbour"]["ship"] = PAINT[number % len(PAINT)]
    for file, data in ((path, config), (moves, traffic)):
        open(file, "w", encoding="utf-8", newline="\n").write(json.dumps(data, ensure_ascii=False, indent="\t") + "\n")
print("harbours", number + 1)
