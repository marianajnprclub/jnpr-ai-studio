#!/usr/bin/env python3
"""Alinea un texto correcto con las palabras reconocidas (palabras.app) para tener el tiempo de cada palabra · Link
Uso como módulo: palabras(texto, reconocidas, tin, tout) -> [[palabra, a, b], ...]
reconocidas: [{'w','t','d'}] en tiempo del clip. Las palabras sin pareja se interpolan entre las vecinas."""
import difflib, unicodedata
norm = lambda w: ''.join(c for c in unicodedata.normalize('NFD', w.lower()) if c.isalnum() and not unicodedata.combining(c))

def palabras(texto, rec, tin, tout):
    tw = texto.split(); rw = [r for r in rec if tin - 0.2 <= r['t'] <= tout]
    rt = []
    for r in rw:  # palabras.app a veces junta varias en un token («se nos ha»): se reparten
        ps = r['w'].split(); d = r['d'] / len(ps)
        rt += [(p, r['t'] + i * d, r['t'] + (i + 1) * d) for i, p in enumerate(ps)]
    sm = difflib.SequenceMatcher(None, [norm(w) for w in tw], [norm(p[0]) for p in rt], autojunk=False)
    t = [None] * len(tw)
    for bl in sm.get_matching_blocks():
        for k in range(bl.size): t[bl.a + k] = rt[bl.b + k][1:]
    known = [i for i, x in enumerate(t) if x]
    for i in range(len(tw)):
        if t[i]: continue
        p = max([k for k in known if k < i], default=None); n = min([k for k in known if k > i], default=None)
        a = t[p][1] if p is not None else (rt[0][1] if rt else tin); b = t[n][0] if n is not None else min(tout, a + 0.6)
        gap = [k for k in range(i, len(tw)) if not t[k] and (n is None or k < n)]; j = gap.index(i); step = max(0.05, (b - a) / len(gap))
        t[i] = (a + j * step, a + (j + 1) * step)
    # reparto: ninguna palabra puede durar casi 0 (si no, el karaoke se la «come»). Las palabras amontonadas se reparten
    # por número de letras entre el inicio del grupo y el inicio de la siguiente palabra bien situada.
    st = [a for a, b in t]; en = [b for a, b in t]; n = len(tw); i = 0
    for k in range(1, n): st[k] = max(st[k], st[k - 1])
    while i < n:
        j = i
        while j + 1 < n and st[j + 1] - st[i] < 0.14 * (j + 1 - i): j += 1
        if j > i:
            fin = st[j + 1] if j + 1 < n else max(en[j], st[i] + 0.25 * (j - i + 1))
            L = [len(w) + 2 for w in tw[i:j + 1]]; tot = sum(L); c = st[i]
            for k in range(i, j + 1): st[k] = c; c += (fin - st[i]) * L[k - i] / tot
        i = j + 1
    out = []
    for k in range(n):
        b = st[k + 1] if k + 1 < n else max(en[k], st[k] + 0.25)
        out.append([tw[k], round(st[k], 2), round(max(b, st[k] + 0.08), 2)])
    return out
