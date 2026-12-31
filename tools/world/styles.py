"""How each country builds; written to data/architecture/styles.json."""
import json
W = "#f6f2e8"
def s(family, roof, wall, trim, tile, second, arch=False, **more): return dict(id=family, roof=roof, wall=wall, trim=trim, tile=tile, second=second, arch=arch, **more)
STYLES = {
 "ps": s("sa", "flat", "#e8dcc0", "#6f8a5a", "#cdb98f", "#f2ead6", True, top="rim", tree="cypress", hall="sa"),
 "jp": s("my", "hip", "#f1ead9", "#5a4030", "#4f5a63", "#dccfb4", top="temple", lattice="#5a4030", tree="cherry", hall="temple"),
 "kr": s("my", "hip", "#f3eee2", "#3f7f6b", "#4a5056", "#d8c3a0", top="temple", lattice="#6b4a32", tree="pine", hall="temple"),
 "sg": s("my", "hip", "#f6f2e8", "#3f8f9a", "#c4633f", "#cfe6e2", shutter="#3f8f9a", tree="palm", hall="my"),
 "th": s("my", "gable", "#f7f1e0", "#8a3f2a", "#c8642f", "#f0dfb4", top="thai", tree="palm", hall="temple"),
 "cn": s("my", "hip", "#efe6d4", "#b8322a", "#5f6468", "#d8c3a0", top="temple", lattice="#b8322a", tree="pine", hall="temple"),
 "tr": s("id", "hip", "#f3ead6", "#8a5a36", "#c4633f", "#e8c9a0", timber="#7a4f30", tree="cypress", hall="sa"),
 "ae": s("sa", "flat", "#f0e6d0", "#b8925a", "#d8c49a", "#dfe8e6", True, top="rim", tree="palm", hall="sa"),
 "eg": s("sa", "flat", "#e6d3ac", "#a8743a", "#cfae72", "#f0e2c0", True, top="rim", shutter="#4f7f6a", tree="palm", hall="sa"),
 "ma": s("sa", "flat", "#d98f6a", "#2f7f6a", "#c97a52", "#f0dcc0", True, top="merlon", tree="palm", hall="sa"),
 "za": s("my", "gable", "#faf6ec", "#3f6f4a", "#6a5a4a", "#f0d9a8", shutter="#3f6f4a", tree="jacaranda", hall="my"),
 "gb": s("my", "gable", "#a85a42", "#f6f2e8", "#5a5f66", "#d8c8a8", chimney=True, pitch=1.25, hall="spire"),
 "fr": s("my", "hip", "#efe4cc", "#6f8a9a", "#5f6d7a", "#e0cfa8", top="mansard", shutter="#7f9aa8", chimney=True, hall="spire"),
 "it": s("id", "hip", "#e8b27a", "#5f7f4a", "#c4633f", "#f2d9ae", True, shutter="#4f7f52", tree="cypress", hall="my"),
 "ch": s("my", "gable", "#f3ead8", "#7a4a2a", "#6a4a38", "#d8b88a", timber="#7a4a2a", shutter="#b8322a", pitch=1.1, tree="pine", hall="spire"),
 "us": s("my", "gable", "#f4f1ea", "#2f4f7a", "#6a6f76", "#b8604a", shutter="#2f4f7a", chimney=True, tree="maple", hall="sa"),
 "ca": s("my", "gable", "#b8604a", "#f4f1ea", "#4a5560", "#d8cdb4", chimney=True, pitch=1.3, tree="maple", hall="my"),
 "mx": s("sa", "flat", "#e8a04a", "#2f7f8a", "#d8622f", "#e8889a", True, top="rim", tree="jacaranda", hall="my"),
 "br": s("id", "hip", "#f6efd8", "#2f7f9a", "#c9683f", "#f2cf7a", shutter="#2f7f9a", tree="palm", hall="my"),
 "ar": s("my", "hip", "#f0e4cc", "#4f7fa8", "#b8683f", "#e8b08a", top="mansard", shutter="#5f7f6a", tree="jacaranda", hall="my"),
 "au": s("my", "gable", "#f2ead8", "#6f9a8a", "#8a4f3f", "#e0c49a", pitch=.8, hall="my"),
 "nz": s("my", "gable", "#eef0ea", "#4f6f5a", "#4f6a6f", "#cfd8cc", chimney=True, pitch=1.1, tree="pine", hall="spire"),
}
# Three roof (or wall) colours for the town of each country.
ROOFS = {"ps": ["#e8dcc0", "#dcc9a0", "#f0e8d4"], "jp": ["#4f5a63", "#6a4a3a", "#3f5f6a"], "kr": ["#4a5056", "#3f6f6a", "#6a5040"], "sg": ["#c4633f", "#3f7f7a", "#7a5a6a"],
 "th": ["#c8642f", "#3f7f52", "#8a3f2a"], "cn": ["#5f6468", "#d9a441", "#3f7f6b"], "tr": ["#c4633f", "#a8503a", "#8a5a48"], "ae": ["#d8c49a", "#c9b48f", "#e6dcc4"],
 "eg": ["#cfae72", "#c49a62", "#dcc490"], "ma": ["#c97a52", "#b8623f", "#e0c4a0"], "za": ["#6a5a4a", "#3f6f5a", "#a8503a"], "gb": ["#5a5f66", "#7a4a3a", "#4a5a52"],
 "fr": ["#5f6d7a", "#4f5a66", "#8a5a4a"], "it": ["#c4633f", "#b0523a", "#a8703f"], "ch": ["#6a4a38", "#8a4a3a", "#55504c"], "us": ["#6a6f76", "#7a4a3a", "#4a6a5a"],
 "ca": ["#4a5560", "#3f6a5a", "#7a4030"], "mx": ["#d8622f", "#2f8f8a", "#e0b040"], "br": ["#c9683f", "#a8583a", "#3f7f6a"], "ar": ["#b8683f", "#5f6d7a", "#8a5a4a"],
 "au": ["#8a4f3f", "#5f7f7a", "#7a7f84"], "nz": ["#4f6a6f", "#8a3f3a", "#5f7a52"]}
def write():
    json.dump(STYLES, open("data/architecture/styles.json", "w", newline="\n"), indent=1)
if __name__ == "__main__": write()
