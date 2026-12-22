"""Gaya bersama gambar slide pitch deck (Pillow, sama dengan gambar Bab 2 di proposal).

Ukuran logis 680 x 412 (rasio 5:3), digambar 7x lalu diperkecil setengah,
sehingga PNG berukuran 2380 x 1442 piksel pada 300 dpi.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

S = 7
W, H = 680, 412

INK, INK2, MUTED = "#0b0b0b", "#52514e", "#898781"
GRID, AXIS = "#d6d5cc", "#c3c2b7"
BLUE, BLUE_D, BLUE_L, BLUE_XL = "#2a78d6", "#1b4f8f", "#DCE8F5", "#EEF4FB"
GREEN, GREEN_L, GREEN_D = "#4c9a3a", "#E2F0D9", "#2f5a22"
CORAL, CORAL_L, CORAL_D = "#D8653C", "#F8E1D8", "#993C1D"
AMBER, AMBER_L, AMBER_D = "#C9A43A", "#FFF6DD", "#7A5B00"
PANEL = "#F7F7F4"

_LIB = "/usr/share/fonts/truetype/liberation/LiberationSans-"
_WIN = "C:/Windows/Fonts/"
_FONT = {
    "r": [_LIB + "Regular.ttf", _WIN + "arial.ttf"],
    "b": [_LIB + "Bold.ttf", _WIN + "arialbd.ttf"],
    "i": [_LIB + "Italic.ttf", _WIN + "ariali.ttf"],
    "bi": [_LIB + "BoldItalic.ttf", _WIN + "arialbi.ttf"],
}
_cache = {}


def _font(style, size):
    key = (style, round(size * S))
    if key not in _cache:
        path = next(p for p in _FONT[style] if os.path.exists(p))
        _cache[key] = ImageFont.truetype(path, key[1])
    return _cache[key]


class Kanvas:
    def __init__(self, w=W, h=H):
        self.w, self.h = w, h
        self.img = Image.new("RGB", (w * S, h * S), "white")
        self.d = ImageDraw.Draw(self.img)

    # ---------- teks ----------
    def _items(self, spec, size):
        if isinstance(spec, str):
            spec = [(spec, "r")]
        out = []
        for t, st in spec:
            mode = st[0] if st[0] in "_^" else None
            st = st[1:] if mode else st
            f = _font(st, size * 0.72 if mode else size)
            out.append((t, mode, f, self.d.textlength(t, font=f)))
        return out

    def lebar(self, spec, size=11):
        return sum(it[3] for it in self._items(spec, size)) / S

    def pas(self, spec, size, maks):
        while self.lebar(spec, size) > maks and size > 5:
            size -= 0.25
        return size

    def teks(self, x, y, spec, size=11, color=INK, anchor="l", maks=None):
        if maks:
            size = self.pas(spec, size, maks)
        items = self._items(spec, size)
        total = sum(it[3] for it in items)
        px = x * S - {"l": 0, "m": total / 2, "r": total}[anchor]
        for t, mode, f, w in items:
            dy = 0.30 * size * S if mode == "_" else (-0.36 * size * S if mode == "^" else 0)
            self.d.text((px, y * S + dy), t, font=f, fill=color, anchor="lm")
            px += w
        return x + total / S if anchor == "l" else None

    def bungkus(self, kalimat, size, maks, style="r"):
        baris, kini = [], ""
        for kata in kalimat.split():
            coba = (kini + " " + kata).strip()
            if self.lebar([(coba, style)], size) <= maks:
                kini = coba
            else:
                baris.append(kini)
                kini = kata
        if kini:
            baris.append(kini)
        return baris

    def paragraf(self, x, y, kalimat, size=10, maks=200, color=INK2, lh=1.35, style="r"):
        baris = self.bungkus(kalimat, size, maks, style)
        for k, b in enumerate(baris):
            self.teks(x, y + k * size * lh, [(b, style)], size=size, color=color)
        return y + len(baris) * size * lh

    # ---------- bentuk ----------
    def kotak(self, x0, y0, x1, y1, r=4, fill=None, outline=None, w=1.0):
        self.d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], radius=r * S, fill=fill,
                                 outline=outline, width=max(1, round(w * S)) if outline else 0)

    def garis(self, pts, col=GRID, w=0.8, putus=False):
        pts = [(x * S, y * S) for x, y in pts]
        if not putus:
            self.d.line(pts, fill=col, width=max(1, round(w * S)), joint="curve")
            return
        for (xa, ya), (xb, yb) in zip(pts, pts[1:]):
            n = max(1, int(math.hypot(xb - xa, yb - ya) / (4 * S)))
            for k in range(0, n, 2):
                t0, t1 = k / n, min(1, (k + 1) / n)
                self.d.line([(xa + (xb - xa) * t0, ya + (yb - ya) * t0),
                             (xa + (xb - xa) * t1, ya + (yb - ya) * t1)],
                            fill=col, width=max(1, round(w * S)))

    def bulat(self, cx, cy, r, fill=None, outline=None, w=1.0):
        self.d.ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], fill=fill,
                       outline=outline, width=max(1, round(w * S)) if outline else 0)

    def panah(self, pts, col=INK2, w=1.0, kepala=4.5):
        (xa, ya), (xb, yb) = pts[-2], pts[-1]
        ang = math.atan2(yb - ya, xb - xa)
        ujung = (xb - math.cos(ang) * kepala * 0.7, yb - math.sin(ang) * kepala * 0.7)
        self.garis(pts[:-1] + [ujung], col=col, w=w)
        lebar_k = kepala * 0.62
        p1 = (xb - math.cos(ang) * kepala + math.sin(ang) * lebar_k,
              yb - math.sin(ang) * kepala - math.cos(ang) * lebar_k)
        p2 = (xb - math.cos(ang) * kepala - math.sin(ang) * lebar_k,
              yb - math.sin(ang) * kepala + math.cos(ang) * lebar_k)
        self.d.polygon([(xb * S, yb * S), (p1[0] * S, p1[1] * S), (p2[0] * S, p2[1] * S)], fill=col)

    # ---------- komponen ----------
    def lencana(self, cx, cy, angka, fill=BLUE, r=8):
        self.bulat(cx, cy, r, fill=fill)
        self.teks(cx, cy, [(angka, "b")], size=10.5 * r / 8, color="white", anchor="m")

    def judul(self, y, angka, spec, x=16, size=12, maks=None):
        self.lencana(x + 8, y, angka)
        self.teks(x + 22, y, spec, size=size, maks=maks)

    def chip(self, x, y, spec, size=10, fill=BLUE_L, color=BLUE_D, h=17, pad=7, anchor="l"):
        wd = self.lebar(spec, size) + 2 * pad
        if anchor == "m":
            x -= wd / 2
        self.kotak(x, y - h / 2, x + wd, y + h / 2, r=h / 2, fill=fill)
        self.teks(x + pad, y, spec, size=size, color=color)
        return x + wd

    def sel(self, x0, y0, x1, y1, spec, size=10, fill="white", color=INK2, outline=GRID, r=3,
            anchor="m", w=1.0):
        self.kotak(x0, y0, x1, y1, r=r, fill=fill, outline=outline, w=w)
        cx = (x0 + x1) / 2 if anchor == "m" else x0 + 6
        self.teks(cx, (y0 + y1) / 2, spec, size=size, color=color, anchor=anchor,
                  maks=(x1 - x0 - 8))

    def titik3(self, x, y, horizontal=False):
        for k in (-4, 0, 4):
            cx, cy = (x + k, y) if horizontal else (x, y + k)
            self.bulat(cx, cy, 1.1, fill=MUTED)

    def gembok(self, cx, cy, col=AMBER_D, s=1.0):
        self.d.arc([(cx - 3.2 * s) * S, (cy - 7 * s) * S, (cx + 3.2 * s) * S, (cy + 0.5 * s) * S],
                   180, 360, fill=col, width=round(1.3 * s * S))
        self.kotak(cx - 4.6 * s, cy - 2.5 * s, cx + 4.6 * s, cy + 4.5 * s, r=1.2 * s, fill=col)

    def simpan(self, path):
        hasil = self.img.resize((self.w * S // 2, self.h * S // 2), Image.LANCZOS)
        hasil.save(path, dpi=(300, 300))
        return hasil.size
