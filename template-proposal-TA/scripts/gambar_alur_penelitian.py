"""Diagram alir penelitian Bab 3 (Gambar 3.1).

Alur utama digambar tegak dari atas ke bawah, dengan cabang di kiri (pembanding,
ablasi, dan kontrol) dan di kanan (pelabelan produk serta urutan tampilan LLM).
Setiap kotak hanya berisi nama tahap. Warna kotak dijelaskan oleh legenda di
bagian bawah gambar.

Jalankan dari folder proposal:
    python scripts/gambar_alur_penelitian.py

Keluaran: assets/figures/gambar-3-1-alur-penelitian.png (sekitar 300 dpi pada lebar 16 cm).
Hanya memerlukan Pillow. Huruf: Liberation Serif, atau Times New Roman jika dijalankan di Windows.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

AKAR = Path(__file__).resolve().parents[1]
OUT = AKAR / "assets" / "figures" / "gambar-3-1-alur-penelitian.png"

S = 9  # faktor gambar besar sebelum diperkecil agar garis halus
W, H = 700, 420

INK, INK2 = "#111111", "#444444"
JENIS = {  # (isi, garis)
    "biasa": ("#FFFFFF", INK),
    "usulan": ("#FCE4CC", "#C0782F"),
    "llm": ("#E3F0DA", "#5E8F45"),
    "evaluasi": ("#DFE7F3", "#5574A0"),
    "pembanding": ("#FFFFFF", "#7A7A7A"),
}

CALON = {
    "r": ["/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf", "C:/Windows/Fonts/times.ttf"],
    "b": ["/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf", "C:/Windows/Fonts/timesbd.ttf"],
    "i": ["/usr/share/fonts/truetype/liberation/LiberationSerif-Italic.ttf", "C:/Windows/Fonts/timesi.ttf"],
}
_huruf = {}

UK_JUDUL, UK_RINCI = 13.5, 11  # ukuran huruf dalam satuan gambar (1 satuan = 16 cm / W)


def font(gaya, ukuran):
    kunci = (gaya, ukuran)
    if kunci not in _huruf:
        path = next(p for p in CALON[gaya] if Path(p).is_file())
        _huruf[kunci] = ImageFont.truetype(path, round(ukuran * S))
    return _huruf[kunci]


img = Image.new("RGB", (W * S, H * S), "white")
d = ImageDraw.Draw(img)


def P(v):
    return v * S


def _bagian(spec, ukuran):
    """spec berupa teks biasa atau daftar (teks, gaya) dengan gaya r, b, atau i."""
    if isinstance(spec, str):
        spec = [(spec, "r")]
    return [(t, font(g, ukuran), d.textlength(t, font=font(g, ukuran))) for t, g in spec]


def lebar(spec, ukuran):
    return sum(b[2] for b in _bagian(spec, ukuran)) / S


def teks(x, y, spec, ukuran, warna=INK, rata="m"):
    bagian = _bagian(spec, ukuran)
    total = sum(b[2] for b in bagian)
    px = P(x) - {"l": 0, "m": total / 2, "r": total}[rata]
    for t, f, w in bagian:
        d.text((px, P(y)), t, font=f, fill=warna, anchor="lm")
        px += w


def garis_putus(x0, y0, x1, y1, warna, tebal, isi=5, jeda=3.5):
    panjang = ((x1 - x0) ** 2 + (y1 - y0) ** 2) ** 0.5
    ux, uy = (x1 - x0) / panjang, (y1 - y0) / panjang
    s = 0
    while s < panjang:
        e = min(s + isi, panjang)
        d.line([(P(x0 + ux * s), P(y0 + uy * s)), (P(x0 + ux * e), P(y0 + uy * e))], fill=warna,
               width=round(P(tebal)))
        s = e + jeda


class Kotak:
    """Kotak proses dengan judul (satu atau dua baris) dan baris rincian opsional."""

    def __init__(self, cx, cy, w, judul, rinci=None, jenis="biasa", h=28):
        self.cx, self.cy, self.w, self.h = cx, cy, w, h
        self.kiri, self.kanan = cx - w / 2, cx + w / 2
        self.atas, self.bawah = cy - h / 2, cy + h / 2
        isi, warna = JENIS[jenis]
        kotak = [P(self.kiri), P(self.atas), P(self.kanan), P(self.bawah)]
        if jenis == "pembanding":
            d.rounded_rectangle(kotak, radius=P(5), fill=isi)
            for a, b in [((self.kiri + 5, self.atas), (self.kanan - 5, self.atas)),
                         ((self.kiri + 5, self.bawah), (self.kanan - 5, self.bawah)),
                         ((self.kiri, self.atas + 5), (self.kiri, self.bawah - 5)),
                         ((self.kanan, self.atas + 5), (self.kanan, self.bawah - 5))]:
                garis_putus(*a, *b, warna, 1.1)
            for x, y, mulai in [(self.kiri, self.atas, 180), (self.kanan - 10, self.atas, 270),
                                (self.kanan - 10, self.bawah - 10, 0), (self.kiri, self.bawah - 10, 90)]:
                d.arc([P(x), P(y), P(x + 10), P(y + 10)], mulai, mulai + 90, fill=warna, width=round(P(1.1)))
        else:
            d.rounded_rectangle(kotak, radius=P(5), fill=isi, outline=warna, width=round(P(1.1)))

        # Judul dua baris ditulis sebagai tuple, misalnya ("Baris satu", "Baris dua").
        baris = [(b, UK_JUDUL, INK) for b in (judul if isinstance(judul, tuple) else [judul])]
        if rinci:
            baris.append((rinci, UK_RINCI, INK2))
        for spec, uk, _ in baris:
            assert lebar(spec, uk) <= w - 10, f"teks terlalu panjang untuk kotak: {spec}"
        jarak = [uk * 1.22 for _, uk, _ in baris]
        total = sum(jarak)
        y = cy - total / 2
        for (spec, uk, warna_teks), j in zip(baris, jarak):
            teks(cx, y + j / 2, spec, uk, warna_teks)
            y += j


def panah(titik, label=None, posisi_label=None):
    titik = [(P(x), P(y)) for x, y in titik]
    (x0, y0), (x1, y1) = titik[-2], titik[-1]
    L = ((x1 - x0) ** 2 + (y1 - y0) ** 2) ** 0.5
    ux, uy = (x1 - x0) / L, (y1 - y0) / L
    ujung = P(7)
    titik[-1] = (x1 - ux * ujung * 0.8, y1 - uy * ujung * 0.8)
    d.line(titik, fill=INK, width=round(P(1.1)), joint="curve")
    bx, by = x1 - ux * ujung, y1 - uy * ujung
    d.polygon([(x1, y1), (bx - uy * P(3.4), by + ux * P(3.4)), (bx + uy * P(3.4), by - ux * P(3.4))], fill=INK)
    if label:
        x, y, rata = posisi_label
        teks(x, y, label, UK_RINCI, INK2, rata)


def turun(a, b, label=None):
    """Panah tegak dari bawah kotak a ke atas kotak b."""
    panah([(a.cx, a.bawah), (b.cx, b.atas)], label, (a.cx + 7, (a.bawah + b.atas) / 2, "l") if label else None)


# Posisi kolom dan baris
KIRI, TENGAH, KANAN = 104, 350, 604
LB_KIRI, LB_TENGAH, LB_KANAN = 200, 240, 182
LANGKAH, Y0 = 44, 18
y = [Y0 + LANGKAH * k for k in range(9)]

# Alur utama
dataset = Kotak(TENGAH, y[0], LB_TENGAH, "Dataset Online Retail II")
bersih = Kotak(TENGAH, y[1], LB_TENGAH, "Pembersihan data")
keranjang = Kotak(TENGAH, y[2], LB_TENGAH, "Pembentukan keranjang")
periode = Kotak(TENGAH, y[3], LB_TENGAH, "Pembagian periode validasi dan uji")
usulan = Kotak(TENGAH, y[4], LB_TENGAH, "TIFU-KNN berbasis pola musiman", jenis="usulan")
validasi = Kotak(TENGAH, y[5], LB_TENGAH, "Tahap validasi", jenis="evaluasi")
uji = Kotak(TENGAH, y[6], LB_TENGAH, "Tahap uji", jenis="evaluasi")
analisis = Kotak(TENGAH, y[7], LB_TENGAH, "Analisis hasil", jenis="evaluasi")
dashboard = Kotak(TENGAH, y[8], LB_TENGAH, [("Pembuatan ", "r"), ("dashboard", "i")])

for a, b in zip([dataset, bersih, keranjang, periode, usulan, validasi, uji, analisis],
                [bersih, keranjang, periode, usulan, validasi, uji, analisis, dashboard]):
    turun(a, b)

# Cabang kanan: pelabelan produk masuk ke metode usulan
label = Kotak(KANAN, y[2], LB_KANAN, "Pelabelan musim dan acara", jenis="llm")
kualitas = Kotak(KANAN, y[3], LB_KANAN, "Pemeriksaan kualitas label")
aktivitas = Kotak(KANAN, y[4], LB_KANAN, "Perhitungan aktivitas label")
panah([(keranjang.kanan, y[2]), (label.kiri, y[2])])
turun(label, kualitas)
turun(kualitas, aktivitas)
panah([(aktivitas.kiri, y[4]), (usulan.kanan, y[4])])

# Cabang kiri: pembanding, ablasi, dan kontrol masuk ke tahap validasi
pembanding = Kotak(KIRI, y[4], LB_KIRI, "Pembanding, ablasi, dan kontrol", jenis="pembanding")
panah([(periode.kiri, y[3]), (KIRI, y[3]), (KIRI, pembanding.atas)])
panah([(KIRI, pembanding.bawah), (KIRI, y[5]), (validasi.kiri, y[5])])

# Cabang kanan bawah: urutan tampilan dengan LLM pada dashboard
tampilan = Kotak(KANAN, y[8], LB_KANAN, "Urutan tampilan dengan LLM", jenis="llm")
panah([(dashboard.kanan, y[8]), (tampilan.kiri, y[8])])

# Legenda
YL = y[8] + 36
butir = [("usulan", "metode usulan"), ("llm", "melibatkan LLM"), ("evaluasi", "validasi dan uji"),
         ("pembanding", "pembanding dan varian")]
UK_L = UK_RINCI
lebar_butir = [14 + 6 + lebar(t, UK_L) for _, t in butir]
jeda = 26
x = W / 2 - (sum(lebar_butir) + jeda * (len(butir) - 1)) / 2
for (jenis, t), lb in zip(butir, lebar_butir):
    isi, warna = JENIS[jenis]
    kotak = [P(x), P(YL - 6), P(x + 14), P(YL + 6)]
    if jenis == "pembanding":
        d.rounded_rectangle(kotak, radius=P(2), fill=isi)
        for a, b in [((x, YL - 6), (x + 14, YL - 6)), ((x, YL + 6), (x + 14, YL + 6)),
                     ((x, YL - 6), (x, YL + 6)), ((x + 14, YL - 6), (x + 14, YL + 6))]:
            garis_putus(*a, *b, warna, 1, isi=3, jeda=2)
    else:
        d.rounded_rectangle(kotak, radius=P(2), fill=isi, outline=warna, width=round(P(1)))
    teks(x + 20, YL, t, UK_L, INK, "l")
    x += lb + jeda

assert YL + 14 <= H, "tinggi kanvas kurang"
hasil = img.resize((W * S // 3, H * S // 3), Image.LANCZOS)
OUT.parent.mkdir(parents=True, exist_ok=True)
hasil.save(OUT, dpi=(300, 300))
print("tersimpan:", OUT, hasil.size)
