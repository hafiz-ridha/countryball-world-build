"""Draws the little menu pictures (assets/icons/menu). Run: python tools/make_icons.py"""
import json, re

ICONS = {
 "academy": "<path d=\"M2 10 13 5l11 5-11 5Z\" fill=\"#4f9fd0\"/><path d=\"M7 12.500v6c3.500 3 8.500 3 12 0v-6\" fill=\"#ffc94d\"/><path d=\"M22.500 11v7\"/><circle cx=\"22.500\" cy=\"19.500\" r=\"1.500\" fill=\"#e8674f\"/>",
 "medal": "<path d=\"M8 3l3 8M18 3l-3 8\" stroke=\"#e8674f\" stroke-width=\"3.500\"/><circle cx=\"13\" cy=\"16\" r=\"7.500\" fill=\"#ffc94d\"/><path d=\"M13 11.500l1.400 3 3.200.400-2.400 2.200.700 3.200-2.900-1.600-2.900 1.600.700-3.200-2.400-2.200 3.200-.400Z\" fill=\"#fff8ea\" stroke-width=\"1\"/>",
 "trash": "<path d=\"M6 8h14l-1.300 14H7.300Z\" fill=\"#e8674f\"/><path d=\"M4 8h18M10 8V4.500h6V8M10.500 12v6M15.500 12v6\"/>",
 "no": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#e8674f\"/><path d=\"M9 9l8 8M17 9l-8 8\" stroke=\"#fff\"/>",
 "yes": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#7cc36a\"/><path d=\"M8 13.500l3.500 3.500 6.500-7.500\" stroke=\"#fff\"/>",
 "pencil": "<path d=\"M4 22l1.500-6L17 4.500l4.500 4.500L10 20.500Z\" fill=\"#ffc94d\"/><path d=\"M14.500 7l4.500 4.500\"/>",
 "heart": "<path d=\"M13 22S3 16 3 9.5C3 5 9.500 3.500 13 8c3.500-4.500 10-3 10 1.500C23 16 13 22 13 22Z\" fill=\"#e8674f\"/>",
 "prev": "<path d=\"M17 4 7 13l10 9Z\" fill=\"#f39a3e\"/>",
 "next": "<path d=\"M9 4l10 9-10 9Z\" fill=\"#f39a3e\"/>",
 "worlds": "<path d=\"M3 12 13 4l10 8v10H3Z\" fill=\"#ffc94d\"/><path d=\"M10 22v-7h6v7\" fill=\"#b9804f\"/>",
 "home": "<path d=\"M3 13 13 4l10 9M6 11v11h14V11\" fill=\"#6fb7e6\"/>",
 "backup": "<path d=\"M4 15v7h18v-7\" fill=\"#c9cfd4\"/><path d=\"M13 3v13M8.500 11.500 13 16l4.500-4.500\" stroke=\"#3b2f2a\"/>",
 "restore": "<path d=\"M4 15v7h18v-7\" fill=\"#c9cfd4\"/><path d=\"M13 17V4M8.500 8.500 13 4l4.500 4.500\"/>",
 "copy": "<rect x=\"9\" y=\"8\" width=\"13\" height=\"14\" rx=\"2\" fill=\"#6fb7e6\"/><rect x=\"4\" y=\"4\" width=\"13\" height=\"14\" rx=\"2\" fill=\"#fff8ea\"/>",
 "again": "<path d=\"M21 13a8 8 0 1 1-2.500-5.800\"/><path d=\"M21 3v6h-6\" />",
 "build": "<path d=\"M14 10 5 20.500 7.500 23l9.500-10\" fill=\"#b9804f\"/><path d=\"M10 7l5-4 8 7-3.500 4Z\" fill=\"#c9cfd4\"/>",
 "menu": "<path d=\"M4 7h18M4 13h18M4 19h18\" stroke-width=\"3.400\"/>",
 "rotate": "<circle cx=\"13\" cy=\"13\" r=\"3\" fill=\"#f39a3e\"/><path d=\"M21.500 13A8.500 8.500 0 1 1 18 6.200\"/><path d=\"M19 2v5h-5\"/>",
 "paint": "<path d=\"M13 3c6 0 10 4 10 8.500 0 4-3 4.500-5.500 4-2-.4-3 1-2 3 .8 2-.5 4-2.500 4C7 22.500 3 18.500 3 13S7 3 13 3Z\" fill=\"#fff8ea\"/><circle cx=\"9\" cy=\"9\" r=\"1.800\" fill=\"#e8674f\"/><circle cx=\"15.500\" cy=\"7.500\" r=\"1.800\" fill=\"#6fb7e6\"/><circle cx=\"7.500\" cy=\"14.500\" r=\"1.800\" fill=\"#7cc36a\"/>",
 "move": "<path d=\"M13 3v20M3 13h20M10 6l3-3 3 3M10 20l3 3 3-3M6 10l-3 3 3 3M20 10l3 3-3 3\"/>",
 "undo": "<path d=\"M5 10h11a5.500 5.500 0 0 1 0 11H9\"/><path d=\"M10 4.500 4.500 10 10 15.500\" fill=\"#f39a3e\"/>",
 "redo": "<path d=\"M21 10H10a5.500 5.500 0 0 0 0 11h7\"/><path d=\"M16 4.500 21.500 10 16 15.500\" fill=\"#f39a3e\"/>",
 "grid": "<rect x=\"3\" y=\"3\" width=\"20\" height=\"20\" rx=\"2\" fill=\"#7cc36a\"/><path d=\"M3 9.700h20M3 16.300h20M9.700 3v20M16.300 3v20\"/>",
 "area": "<rect x=\"4\" y=\"4\" width=\"18\" height=\"18\" rx=\"2\" fill=\"#ffc94d\" stroke-dasharray=\"3.500 3.500\"/>",
 "morning": "<path d=\"M5 18a8 8 0 0 1 16 0Z\" fill=\"#ffc94d\"/><path d=\"M2 21.500h22M13 3v4M4 9l2 2M22 9l-2 2\"/>",
 "day": "<circle cx=\"13\" cy=\"13\" r=\"5\" fill=\"#ffc94d\"/><path d=\"M13 2v2.500M13 21.500V24M2 13h2.500M21.500 13H24M5.200 5.200 7 7M19 19l1.800 1.800M5.200 20.800 7 19M19 7l1.800-1.800\"/>",
 "afternoon": "<path d=\"M5 18a8 8 0 0 1 16 0Z\" fill=\"#f39a3e\"/><path d=\"M2 21.500h22M13 8V3M10.500 5.500 13 8l2.500-2.500\"/>",
 "night": "<path d=\"M20.500 16.500A9.500 9.500 0 1 1 11 3.500a7.500 7.500 0 0 0 9.500 13Z\" fill=\"#ffc94d\"/><path d=\"M19 4v4M17 6h4\"/>",
 "pause": "<rect x=\"5\" y=\"4\" width=\"5.500\" height=\"18\" rx=\"1.500\" fill=\"#6fb7e6\"/><rect x=\"15.500\" y=\"4\" width=\"5.500\" height=\"18\" rx=\"1.500\" fill=\"#6fb7e6\"/>",
 "dice": "<rect x=\"4\" y=\"4\" width=\"18\" height=\"18\" rx=\"4\" fill=\"#fff8ea\"/><circle cx=\"9\" cy=\"9\" r=\"1.500\" fill=\"#e8674f\"/><circle cx=\"17\" cy=\"17\" r=\"1.500\" fill=\"#e8674f\"/><circle cx=\"17\" cy=\"9\" r=\"1.500\" fill=\"#e8674f\"/><circle cx=\"9\" cy=\"17\" r=\"1.500\" fill=\"#e8674f\"/>",
 "cloudy": "<path d=\"M7 19a4 4 0 0 1 0-8 6 6 0 0 1 11.500-1A4.500 4.500 0 0 1 19 19Z\" fill=\"#fff8ea\"/>",
 "rain": "<path d=\"M7 15a4 4 0 0 1 0-8 6 6 0 0 1 11.500-1A4.500 4.500 0 0 1 19 15Z\" fill=\"#c9cfd4\"/><path d=\"M8 18l-1.500 4M13.500 18 12 22M19 18l-1.500 4\" stroke=\"#2f7fc0\"/>",
 "fog": "<path d=\"M7 14a4 4 0 0 1 0-8 6 6 0 0 1 11.500-1A4.500 4.500 0 0 1 19 14Z\" fill=\"#c9cfd4\"/><path d=\"M4 18h18M7 22h12\"/>",
 "dust": "<path d=\"M3 9h12a3 3 0 1 0-3-3M3 14h17a3 3 0 1 1-3 3M3 19h9\" stroke=\"#b07a35\"/>",
 "snow": "<path d=\"M13 3v20M4.300 8l17.400 10M21.700 8 4.300 18\" stroke=\"#3f8fd0\"/><circle cx=\"13\" cy=\"13\" r=\"2.500\" fill=\"#fff\"/>",
 "mute": "<path d=\"M3 10v6h4l5 4V6L7 10Z\" fill=\"#ffc94d\"/><path d=\"M16 10l6 6M22 10l-6 6\"/>",
 "quiet": "<path d=\"M3 10v6h4l5 4V6L7 10Z\" fill=\"#ffc94d\"/><path d=\"M15.500 10.500a4 4 0 0 1 0 5\"/>",
 "mid": "<path d=\"M3 10v6h4l5 4V6L7 10Z\" fill=\"#ffc94d\"/><path d=\"M15.500 10.500a4 4 0 0 1 0 5M18.500 8a8 8 0 0 1 0 10\"/>",
 "loud": "<path d=\"M3 10v6h4l5 4V6L7 10Z\" fill=\"#ffc94d\"/><path d=\"M15.500 10.500a4 4 0 0 1 0 5M18.500 8a8 8 0 0 1 0 10M21.500 5.500a12 12 0 0 1 0 15\"/>",
 "screen": "<rect x=\"3\" y=\"5\" width=\"20\" height=\"13\" rx=\"2\" fill=\"#6fb7e6\"/><path d=\"M13 18v4M8 22h10\"/>",
 "letters": "<path d=\"M3 21 9 5l6 16M5.500 15.500h7M17 21l3-9 3 9\"/>",
 "camera": "<rect x=\"3\" y=\"8\" width=\"20\" height=\"13\" rx=\"3\" fill=\"#c9cfd4\"/><path d=\"M9 8l1.500-3.500h5L17 8\"/><circle cx=\"13\" cy=\"14.500\" r=\"4\" fill=\"#6fb7e6\"/>",
 "slow": "<path d=\"M5 18a8 8 0 0 1 16 0Z\" fill=\"#7cc36a\"/><path d=\"M21 16c3 0 3-4 1-4.500M7 18v3M18 18v3\"/>",
 "fast": "<path d=\"M14 2 5 15h7l-1.500 9L21 10h-7.500Z\" fill=\"#ffc94d\"/>",
 "wave": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#e8674f\"/><circle cx=\"9.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><circle cx=\"16.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><path d=\"M9 16.500c2 2.500 6 2.500 8 0\"/><path d=\"M22 4l2-2M20 2.500V1\"/>",
 "dance": "<path d=\"M9 20V6l12-3v14\" /><circle cx=\"6.500\" cy=\"20\" r=\"3\" fill=\"#b48be0\"/><circle cx=\"18.500\" cy=\"17\" r=\"3\" fill=\"#b48be0\"/>",
 "sleep": "<path d=\"M4 6h8l-8 9h8M15 13h7l-7 8h7\" stroke-width=\"2.600\"/>",
 "laugh": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#ffc94d\"/><path d=\"M7 9l3.500 2L7 13M19 9l-3.500 2L19 13\"/><path d=\"M7.500 15.500c2 6 9 6 11 0Z\" fill=\"#e8674f\"/>",
 "wow": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#ffc94d\"/><circle cx=\"9.500\" cy=\"10.500\" r=\"2.200\" fill=\"#fff\"/><circle cx=\"16.500\" cy=\"10.500\" r=\"2.200\" fill=\"#fff\"/><circle cx=\"13\" cy=\"17.500\" r=\"2.400\" fill=\"#e8674f\"/>",
 "storm": "<path d=\"M7 16a4.500 4.500 0 0 1 .500-9 6 6 0 0 1 11.500 1.500A4 4 0 0 1 19 16Z\" fill=\"#8fa3b5\"/><path d=\"M13.500 13l-3.500 5h4l-2.500 5 6-6.500h-4l2-3.500Z\" fill=\"#ffc94d\"/>",
 "happy": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#ffc94d\"/><circle cx=\"9.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><circle cx=\"16.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><path d=\"M8.500 15.500c2 4.500 7 4.500 9 0Z\" fill=\"#e8674f\"/>",
 "sad": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#6fb7e6\"/><circle cx=\"9.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><circle cx=\"16.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><path d=\"M9 18.500c2-3 6-3 8 0\"/>",
 "face": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#ffc94d\"/><circle cx=\"9.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><circle cx=\"16.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><path d=\"M10 17h6\"/>",
 "city": "<path d=\"M3 22V10h7v12M10 22V4h7v18M17 22V12h6v10Z\" fill=\"#6fb7e6\"/><path d=\"M13 8h1.500M13 12h1.500M6 14h1.500M19.500 16h1\"/>",
 "village": "<path d=\"M3 21v-7l6-5 6 5v7Z\" fill=\"#ffc94d\"/><path d=\"M20 21v-6\"/><circle cx=\"20\" cy=\"11\" r=\"4\" fill=\"#7cc36a\"/>",
 "land": "<path d=\"M2 18c5-5 8-5 11-2s7 2 11-1v7H2Z\" fill=\"#7cc36a\"/><path d=\"M8 13V6l5 2-5 2\"/>",
 "ribbon": "<circle cx=\"13\" cy=\"10\" r=\"6.500\" fill=\"#ffc94d\"/><path d=\"M9 15.500 7 23l6-3 6 3-2-7.500\" fill=\"#e8674f\"/>",
 "stop": "<rect x=\"5\" y=\"5\" width=\"16\" height=\"16\" rx=\"3\" fill=\"#e8674f\"/>",
 "plane": "<path d=\"M13 2c1.500 0 2 2 2 4v4l9 5v2.500l-9-2.500v4l3 2v2l-5-1-5 1v-2l3-2v-4L2 17.500V15l9-5V6c0-2 .5-4 2-4Z\" fill=\"#6fb7e6\"/>",
 "train": "<rect x=\"5\" y=\"3\" width=\"16\" height=\"16\" rx=\"4\" fill=\"#e8674f\"/><path d=\"M5 12h16M8 23l2-4M18 23l-2-4\"/><rect x=\"8\" y=\"6\" width=\"10\" height=\"4\" fill=\"#fff8ea\"/>",
 "ship": "<path d=\"M3 15h20l-3 6H6Z\" fill=\"#e8674f\"/><path d=\"M6 15v-4h14v4M10 11V6h6v5\" fill=\"#fff8ea\"/><path d=\"M2 24c2-1.500 4-1.500 6 0 2-1.500 4-1.500 6 0 2-1.500 4-1.500 6 0\"/>",
 "food": "<path d=\"M3 13h20a10 9 0 0 1-20 0Z\" fill=\"#f39a3e\"/><path d=\"M9 9c-1-2 1-3 0-5M14 9c-1-2 1-3 0-5M19 9c-1-2 1-3 0-5\"/>",
 "bag": "<path d=\"M5 9h16l1 13H4Z\" fill=\"#b9804f\"/><path d=\"M9 11V7a4 4 0 0 1 8 0v4\"/>",
 "search": "<circle cx=\"11\" cy=\"11\" r=\"7\" fill=\"#6fb7e6\"/><path d=\"M16.500 16.500 23 23\" stroke-width=\"3.200\"/>",
 "star": "<path d=\"M13 2.500l3.200 6.700 7.300 1-5.300 5.100 1.300 7.300L13 19.100 6.500 22.600l1.300-7.300L2.500 10.200l7.300-1Z\" fill=\"#ffc94d\"/>",
 "brush": "<path d=\"M12 14 20 3l3 3-8 11\" fill=\"#ffc94d\"/><path d=\"M12 13c-5-1-5 4-9 8 6 2 12 0 12-5Z\" fill=\"#b48be0\"/>",
 "people": "<circle cx=\"8\" cy=\"14\" r=\"6\" fill=\"#e8674f\"/><circle cx=\"18.500\" cy=\"15.500\" r=\"5\" fill=\"#6fb7e6\"/><circle cx=\"6.500\" cy=\"13\" r=\".8\" fill=\"#3b2f2a\"/><circle cx=\"10\" cy=\"13\" r=\".8\" fill=\"#3b2f2a\"/><circle cx=\"17\" cy=\"14.500\" r=\".8\" fill=\"#3b2f2a\"/><circle cx=\"20\" cy=\"14.500\" r=\".8\" fill=\"#3b2f2a\"/>",
 "one": "<circle cx=\"13\" cy=\"13\" r=\"10\" fill=\"#e8674f\"/><circle cx=\"9.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><circle cx=\"16.500\" cy=\"11\" r=\"1.300\" fill=\"#3b2f2a\"/><path d=\"M9 16.500c2 2.500 6 2.500 8 0\"/>",
 "apple": "<path d=\"M13 8c-3-2.500-9-1-9 5.500S9 23 13 21.500c4 1.500 9-1.500 9-8S16 5.500 13 8Z\" fill=\"#e8674f\"/><path d=\"M13 8c0-2 .5-3.500 2-5\"/><path d=\"M15 5.500c2-2 4.500-2 5.500-1.500-1 2-3 2.800-5.500 1.500Z\" fill=\"#7cc36a\"/>",
 "pan": "<path d=\"M2 11h16c0 5-2.500 8-8 8s-8-3-8-8Z\" fill=\"#5b626b\"/><path d=\"M18 12l7-2.500\" stroke-width=\"3.200\"/><path d=\"M7 8c-1-2 1-2.500 0-4.500M12 8c-1-2 1-2.500 0-4.500\"/>",
 "grill": "<path d=\"M4 10h18c0 5-3.500 7.500-9 7.500S4 15 4 10Z\" fill=\"#e8674f\"/><path d=\"M3 10h20M9 17l-3 7M17 17l3 7M13 17.500V22\"/><path d=\"M8 7.500c-1.500-2 1-2.500 0-4.500M13 7.500c-1.500-2 1-2.500 0-4.500M18 7.500c-1.500-2 1-2.500 0-4.500\" stroke=\"#f39a3e\"/>",
 "oven": "<rect x=\"3\" y=\"3\" width=\"20\" height=\"20\" rx=\"3\" fill=\"#e8674f\"/><rect x=\"6.500\" y=\"11\" width=\"13\" height=\"8.500\" rx=\"1.500\" fill=\"#ffc94d\"/><path d=\"M3 8h20\"/><path d=\"M10 17.500c-1.500-2 1-2.500 0-4.500M15.500 17.500c-1.500-2 1-2.500 0-4.500\" stroke=\"#e8674f\"/><circle cx=\"7.500\" cy=\"5.500\" r=\".6\" fill=\"#fff8ea\"/><circle cx=\"18.500\" cy=\"5.500\" r=\".6\" fill=\"#fff8ea\"/>",
 "bowl": "<path d=\"M3 12h20c0 6-3.500 9.500-10 9.500S3 18 3 12Z\" fill=\"#6fb7e6\"/><path d=\"M6 12c0-3 3-4 4.500-2.500C11 6.500 15 6.500 15.500 9.500 17.500 8 20 9.500 20 12\" fill=\"#7cc36a\"/>",
 "blender": "<path d=\"M7 4h12l-2 12H9Z\" fill=\"#ff9fb0\"/><path d=\"M8 16h10l2 7H6Z\" fill=\"#c9cfd4\"/><path d=\"M9 4V2h8v2M19 6h3v6h-3.500\"/><circle cx=\"13\" cy=\"20\" r=\"1.200\" fill=\"#e8674f\"/>",
 "pot": "<path d=\"M4 11h18v7a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4Z\" fill=\"#e8674f\"/><path d=\"M2 13h2M22 13h2M4 11h18\" /><path d=\"M9 8c-1-2 1-2.500 0-4.500M13 8c-1-2 1-2.500 0-4.500M17 8c-1-2 1-2.500 0-4.500\"/>",
 "recipes": "<path d=\"M13 6c-3-2.500-7-2.500-10-1v16c3-1.500 7-1.500 10 1 3-2.500 7-2.500 10-1V5c-3-1.500-7-1.500-10 1Z\" fill=\"#fff8ea\"/><path d=\"M13 6v16\"/><path d=\"M5 11h5.500c0 3-1 4.500-2.750 4.500S5 14 5 11Z\" fill=\"#e8674f\"/><path d=\"M16 9.500h4M16 13h4M16 16.500h3\" stroke=\"#f39a3e\"/>",
 "cup": "<path d=\"M6 7h14l-2 16H8Z\" fill=\"#6fb7e6\"/><path d=\"M14 7l2-5h4M7 12h12\"/>",
 "hand": "<path d=\"M8 13V6.500a1.700 1.700 0 0 1 3.400 0V4.500a1.700 1.700 0 0 1 3.400 0v2a1.700 1.700 0 0 1 3.400 0v3a1.700 1.700 0 0 1 3 0V16c0 4-3 7-7 7s-5.500-2-7.500-5.500L4 13.500c-.5-2 2-2.500 4-.5Z\" fill=\"#ffc94d\"/>",
 "spoon": "<path d=\"M12 12 4.500 21.500\" stroke-width=\"3.200\"/><ellipse cx=\"16.500\" cy=\"8\" rx=\"4\" ry=\"5.500\" transform=\"rotate(40 16.500 8)\" fill=\"#c9cfd4\"/>",
 "slots": "<rect x=\"2\" y=\"8\" width=\"7\" height=\"10\" rx=\"2\" fill=\"#ffc94d\"/><rect x=\"9.500\" y=\"8\" width=\"7\" height=\"10\" rx=\"2\" fill=\"#7cc36a\"/><rect x=\"17\" y=\"8\" width=\"7\" height=\"10\" rx=\"2\" fill=\"#6fb7e6\"/>"
}

for name, body in ICONS.items():
    open("assets/icons/menu/%s.svg" % name, "w", newline="\n").write('<svg xmlns="http://www.w3.org/2000/svg" width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="#3b2f2a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">%s</svg>' % body)

# The same pot, large, for cooking, and the signs of the Academy.
LEARN = sorted(set(re.findall(r'menu[:/]([a-z_]+)', open("tools/make_academy.py", encoding="utf-8").read() + open("scripts/academy/academy_screen.gd", encoding="utf-8").read())))
for name in ["pot", "pan", "grill", "oven", "bowl", "blender", "recipes"] + LEARN:
    open("assets/icons/menu/%s_big.svg" % name, "w", newline="\n").write(open("assets/icons/menu/%s.svg" % name).read().replace('width="26" height="26"', 'width="260" height="260"'))

# Large signs for the buttons on a touch screen.
SVG = '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 26 26" fill="none" stroke="#3b2f2a" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">%s</svg>'
for name, body in {"up": '<path d="M13 22V5M6 12l7-7 7 7"/>', "hand": ICONS["hand"], "spin": '<path d="M21 13a8 8 0 1 1-2.500-5.800M21 3v5h-5"/>', "plus": '<path d="M13 5v16M5 13h16"/>', "minus": '<path d="M5 13h16"/>'}.items():
    open("assets/icons/menu/t_%s.svg" % name, "w", newline="\n").write(SVG % body)
