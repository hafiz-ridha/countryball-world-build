"""Turns a Switch .nro into the NSO ("exefs/main") of an installed application.

    python tools/make_nso.py in.nro out/main [--godot]

An installed application gets no arguments, and Godot only looks for its data
when it knows its own path. --godot makes the program take "romfs:/game.pck"
as its path. The text goes where the NRO header was, which an NSO never reads.
"""
import hashlib, struct, sys

def convert(nro, godot):
    assert nro[0x10:0x14] == b"NRO0"
    parts = struct.unpack_from("<6I", nro, 0x20)
    bss = struct.unpack_from("<I", nro, 0x38)[0]
    segments = [(parts[i], bytearray(nro[parts[i]:parts[i] + parts[i + 1]])) for i in (0, 2, 4)]
    text = segments[0][1]
    text[0x10:0x80] = bytes(0x70)
    if godot:
        path = b"romfs:/game.pck\0"
        text[0x10:0x10 + len(path)] = path
        def adr(at, register):
            d = (0x10 - at) & 0x1FFFFF
            return 0x10000000 | (d & 3) << 29 | (d >> 2) << 5 | register
        for at, old, new in [
            (0x326C, 0xF9400281, adr(0x326C, 1)),  # set_executable_path(argv[0])
            (0x328C, 0xF9400280, adr(0x328C, 0)),  # Main::setup(argv[0], ...)
            (0x3290, 0x510006A1, 0x52800001),      # argc - 1 -> 0
        ]:
            assert struct.unpack_from("<I", text, at)[0] == old, "other template: %x" % at
            struct.pack_into("<I", text, at, new)
    header = bytearray(0x100)
    struct.pack_into("<4sIII", header, 0, b"NSO0", 0, 0, 0x38)  # stored plain, hashes checked
    body, offset = b"", 0x101
    for i, (at, data) in enumerate(segments):
        struct.pack_into("<III", header, 0x10 + i * 0x10, offset + len(body), at, len(data))
        struct.pack_into("<I", header, 0x60 + i * 4, len(data))
        header[0xA0 + i * 0x20:0xC0 + i * 0x20] = hashlib.sha256(data).digest()
        body += data
    struct.pack_into("<I", header, 0x1C, 0x100)
    struct.pack_into("<I", header, 0x2C, 1)
    struct.pack_into("<I", header, 0x3C, bss)
    header[0x40:0x60] = hashlib.sha256(body).digest()[:20] + bytes(12)
    return bytes(header) + b"\0" + body

if __name__ == "__main__":
    data = convert(open(sys.argv[1], "rb").read(), "--godot" in sys.argv)
    open(sys.argv[2], "wb").write(data)
    print("main: %d bytes" % len(data))
