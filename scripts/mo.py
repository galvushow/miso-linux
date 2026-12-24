#!/usr/bin/env python3
"""mo.py ENTRADA.po SALIDA.mo: compila una traduccion sencilla sin depender de gettext"""
import ast, struct, sys
t, k = {}, None
for l in open(sys.argv[1], encoding="utf-8"):
    c, _, v = l.strip().partition(" ")
    if c == "msgid": k = ast.literal_eval(v)
    elif c == "msgstr": t[k] = ast.literal_eval(v)
p = [(a.encode(), b.encode()) for a, b in t.items()]; p.sort(); n = len(p); o = 28 + 16 * n; ids = strs = datos = b""
for lado in (0, 1):
    for x in p: s = struct.pack("<II", len(x[lado]), o + len(datos)); datos += x[lado] + b"\0"; ids, strs = (ids + s, strs) if lado == 0 else (ids, strs + s)
open(sys.argv[2], "wb").write(struct.pack("<7I", 0x950412de, 0, n, 28, 28 + 8 * n, 0, 28 + 16 * n) + ids + strs + datos)
