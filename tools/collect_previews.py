"""Takes the pictures of tests/previews.tscn into assets/previews as webp.
Run: python tools/collect_previews.py <folder with the png files>"""
import glob, os, sys
from PIL import Image

for f in glob.glob(sys.argv[1] + "/*.png"):
    Image.open(f).convert("RGB").save("assets/previews/" + os.path.basename(f)[:-4] + ".webp", quality=86, method=6)
