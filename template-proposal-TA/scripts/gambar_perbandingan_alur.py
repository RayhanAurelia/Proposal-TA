"""Gambar perbandingan alur: Sujono (2026) dan penelitian ini, dengan latar transparan.

Jalankan dari folder proposal:
    python scripts/gambar_perbandingan_alur.py

Keluaran: assets/figures/gambar-perbandingan-alur-sujono.png (300 dpi, latar transparan).
"""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
from matplotlib.transforms import Bbox

AKAR = Path(__file__).resolve().parents[1]
OUT = AKAR / "assets" / "figures"
NAMA_BERKAS = "gambar-perbandingan-alur-sujono.png"

plt.rcParams.update({"font.family": "Arial"})

# Palet sama dengan scripts/buat_gambar.py
INK, INK2 = "#0b0b0b", "#52514e"
BIASA = dict(facecolor="#FFFFFF", edgecolor="#898781")       # langkah TIFU-KNN biasa
MUSIM = dict(facecolor="#DCE8F5", edgecolor="#2a78d6")       # langkah yang memakai info musim atau LLM

KIRI = ("Sujono (2026)", "Musim diterapkan setelah skor terbentuk", [
    (BIASA, "Profil TIFU-KNN", "Bobot menurut urutan keranjang"),
    (BIASA, "Pencarian tetangga dan skor", "Tanpa informasi musim"),
    (MUSIM, "Gemini untuk setiap pelanggan", "Memilih dari 15 kandidat musiman"),
    (MUSIM, "Soft scaling", "Skor dikali 1,05–1,25"),
    (BIASA, "Top-K", "Hanya dari 17 produk musiman"),
])
KANAN = ("Penelitian ini", "Musim diterapkan sebelum pencarian tetangga", [
    (MUSIM, "Pelabelan produk dengan LLM", "Satu kali per produk, lalu disimpan"),
    (MUSIM, "Waktu aktif musim", "Dipelajari dari riwayat transaksi"),
    (MUSIM, "Profil TIFU-KNN + musim", "Kernel tahunan dan faktor produk"),
    (BIASA, "Pencarian tetangga dan skor", "Dari profil yang memuat musim"),
    (BIASA, "Top-K", "Dari seluruh katalog produk"),
])

LEBAR, TINGGI, JARAK = 2.55, 0.46, 0.17


def kolom(ax, x, y_atas, judul, sub, langkah):
    ax.text(x, y_atas, judul, ha="center", va="center", fontsize=9.2, color=INK, fontweight="bold")
    ax.text(x, y_atas - 0.2, sub, ha="center", va="center", fontsize=7.4, color=INK2, style="italic")
    y = y_atas - 0.42
    pusat = []
    for gaya, teks, ket in langkah:
        yc = y - TINGGI / 2
        ax.add_patch(FancyBboxPatch((x - LEBAR / 2, yc - TINGGI / 2), LEBAR, TINGGI,
                                    boxstyle="round,pad=0,rounding_size=0.07", lw=0.9, zorder=2, **gaya))
        ax.text(x, yc + 0.085, teks, ha="center", va="center", fontsize=8.2, color=INK, fontweight="bold", zorder=3)
        ax.text(x, yc - 0.105, ket, ha="center", va="center", fontsize=7.2, color=INK2, zorder=3)
        pusat.append(yc)
        y -= TINGGI + JARAK
    for a, b in zip(pusat, pusat[1:]):
        ax.annotate("", xy=(x, b + TINGGI / 2 + 0.01), xytext=(x, a - TINGGI / 2 - 0.01),
                    arrowprops=dict(arrowstyle="-|>", color=INK2, lw=0.8, mutation_scale=8, shrinkA=0, shrinkB=0),
                    zorder=1)
    return pusat[-1] - TINGGI / 2


def gambar():
    fig = plt.figure(figsize=(6.4, 4.2))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, 6.4)
    ax.set_ylim(0, 4.2)
    ax.axis("off")

    xk, xn = 1.6, 4.8
    bawah = min(kolom(ax, xk, 4.05, *KIRI), kolom(ax, xn, 4.05, *KANAN))
    ax.plot([3.2, 3.2], [bawah, 3.95], color="#e1e0d9", lw=0.8, zorder=0)

    # legenda
    yl = bawah - 0.3
    for x, gaya, teks in [(0.95, MUSIM, "Langkah yang memakai informasi musim atau LLM"),
                          (4.15, BIASA, "Langkah TIFU-KNN biasa")]:
        ax.add_patch(FancyBboxPatch((x, yl - 0.07), 0.22, 0.14, boxstyle="round,pad=0,rounding_size=0.03",
                                    lw=0.9, **gaya))
        ax.text(x + 0.3, yl, teks, ha="left", va="center", fontsize=7.4, color=INK)

    # potong kanvas tepat di sekitar isi
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    kotak = [a.get_window_extent(r) for a in ax.patches + ax.texts + ax.lines]
    bb = Bbox.union(kotak).transformed(ax.transData.inverted())
    x0, y0, x1, y1 = bb.x0 - 0.04, bb.y0 - 0.04, bb.x1 + 0.04, bb.y1 + 0.04
    ax.set_xlim(x0, x1)
    ax.set_ylim(y0, y1)
    fig.set_size_inches(x1 - x0, y1 - y0)
    OUT.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT / NAMA_BERKAS, dpi=300, transparent=True)
    plt.close(fig)
    print(f"tersimpan: {OUT / NAMA_BERKAS} ({x1 - x0:.2f} x {y1 - y0:.2f} in)")


if __name__ == "__main__":
    gambar()
