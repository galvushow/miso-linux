#!/usr/bin/env python3
"""Dibuja el fondo de pantalla (PNG) sin depender de ningun programa externo."""
import struct, sys, zlib

W, H = 1920, 1080
A, B, LUZ = (13, 17, 28), (24, 40, 66), (52, 120, 190)


def fila(y):
    out = bytearray([0])
    for x in range(W):
        t = (x / W + y / H) / 2
        d = ((x - W * .78) / W) ** 2 + ((y - H * .2) / H) ** 2
        g = max(0.0, 1 - d * 3.2) ** 3 * .55
        ruido = ((x * 73856093 ^ y * 19349663) & 255) / 255 - .5  # evita bandas de color
        for a, b, l in zip(A, B, LUZ):
            v = a + (b - a) * t
            out.append(max(0, min(255, round(v + (l - v) * g + ruido))))
    return bytes(out)


def trozo(tipo, datos):
    return struct.pack(">I", len(datos)) + tipo + datos + struct.pack(">I", zlib.crc32(tipo + datos))


with open(sys.argv[1], "wb") as f:
    f.write(b"\x89PNG\r\n\x1a\n" + trozo(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)))
    f.write(trozo(b"IDAT", zlib.compress(b"".join(map(fila, range(H))), 9)) + trozo(b"IEND", b""))
