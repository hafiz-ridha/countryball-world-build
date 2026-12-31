"""Makes the icon sheets about four times smaller. Run after tests/icons.tscn: python tools/pack_icons.py"""
import glob
from PIL import Image
for p in glob.glob("assets/icons/sheets/*.png"):
    im = Image.open(p)
    if im.mode == "RGBA": im.quantize(256, method=Image.Quantize.FASTOCTREE, dither=0).save(p, optimize=True)
