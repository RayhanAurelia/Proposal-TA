"""Gambar Bab 2: pola pembelian berulang TIFU-KNN pada satu pelanggan contoh.

Jalankan dari folder proposal:
    python scripts/gambar_pola_berulang.py

Keluaran: assets/figures/gambar-2-tifu-pola-berulang.png (300 dpi).
Bobot keranjang dihitung dengan rumus kode resmi Hu dkk. (2020), sama dengan fungsi
``bobot_dasar_tifu`` pada notebook implementasi. Data pelanggan adalah contoh ilustrasi.
"""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from matplotlib.transforms import Bbox

AKAR = Path(__file__).resolve().parents[1]
OUT = AKAR / "assets" / "figures"
NAMA_BERKAS = "gambar-2-tifu-pola-berulang.png"

plt.rcParams.update({
    "font.family": "Arial",
    "mathtext.fontset": "custom",
    "mathtext.rm": "Arial",
    "mathtext.it": "Arial:italic",
    "mathtext.bf": "Arial:bold",
})

# Palet sama dengan scripts/buat_gambar.py
INK, INK2, MUTED = "#0b0b0b", "#52514e", "#898781"
GRID, AXIS = "#e1e0d9", "#c3c2b7"
SERI = "#2a78d6"

# Contoh: satu pelanggan, enam keranjang (1 = paling lama), tiga kelompok
M, R_B, R_G = 3, 0.9, 0.7
WAKTU = ["Okt 2010", "Nov 2010", "Feb 2011", "Apr 2011", "Jul 2011", "Sep 2011"]
TARGET = "Nov 2011"
PRODUK = {  # produk: nomor keranjang yang memuatnya
    "Lilin": [1, 3, 4, 5, 6],
    "Gelas": [2, 5, 6],
    "Tas belanja": [1, 2, 3],
    "Hiasan Natal": [1, 2],
}


def bobot_dasar_tifu(n: int, m: int, r_b: float, r_g: float) -> list[float]:
    """d_b = r_b^(n-1-b) r_g^(m-1-j) / (|G_j| g); sisa pembagian masuk ke kelompok yang lebih baru."""
    if n < m:
        ukuran = [1] * n
    else:
        q, s = divmod(n, m)
        ukuran = [q] * (m - s) + [q + 1] * s
    g, d, awal = len(ukuran), [], 0
    for j, uk in enumerate(ukuran):
        d += [r_b ** (n - 1 - b) * r_g ** (m - 1 - j) / (uk * g) for b in range(awal, awal + uk)]
        awal += uk
    return d


def koma(x: float, d: int = 3) -> str:
    """Bulatkan setengah ke atas (0,0945 -> 0,095) dan pakai koma desimal."""
    return f"{x + 1e-9:.{d}f}".replace(".", ",")


def gambar():
    d = bobot_dasar_tifu(len(WAKTU), M, R_B, R_G)
    dmax = max(d)
    profil = {p: sum(d[k - 1] for k in ks) for p, ks in PRODUK.items()}

    fig = plt.figure(figsize=(6.6, 3.8))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, 6.6)
    ax.set_ylim(-0.4, 3.4)
    ax.axis("off")

    def teks(x, y, s, fs=7.6, warna=INK, **kw):
        ax.text(x, y, s, fontsize=fs, color=warna, **kw)

    xL, x0, lebar, jarak = 0.98, 1.08, 0.44, 0.50     # tepi label, kolom pertama, lebar sel, jarak kolom
    x_target = x0 + 6 * jarak + 0.08
    kolom = [x0 + c * jarak for c in range(6)]
    tinggi = 0.30
    y_baris = [2.30, 1.94, 1.58, 1.22]

    # ---------- (a) riwayat keranjang
    teks(0.0, 3.28, "(a) Riwayat keranjang satu pelanggan", fs=8.4, va="center")
    for j, nama in enumerate(["Kelompok 1", "Kelompok 2", "Kelompok 3"]):
        xa, xb = kolom[2 * j] + 0.02, kolom[2 * j + 1] + lebar - 0.02
        ax.plot([xa, xa, xb, xb], [2.83, 2.87, 2.87, 2.83], color=INK2, lw=0.7, solid_capstyle="butt")
        teks((xa + xb) / 2, 2.95, nama, fs=7.0, warna=INK2, ha="center", va="center")
    teks(x_target + lebar / 2, 2.95, "Ditebak", fs=7.0, warna=INK2, ha="center", va="center")

    teks(xL, 2.70, "Keranjang ke-", fs=7.0, warna=INK2, ha="right", va="center")
    teks(xL, 2.56, "Waktu", fs=7.0, warna=INK2, ha="right", va="center")
    for c, x in enumerate(kolom):
        teks(x + lebar / 2, 2.70, str(c + 1), fs=7.8, ha="center", va="center", fontweight="bold")
        teks(x + lebar / 2, 2.56, WAKTU[c], fs=6.8, warna=INK2, ha="center", va="center")
    teks(x_target + lebar / 2, 2.70, "7", fs=7.8, warna=MUTED, ha="center", va="center", fontweight="bold")
    teks(x_target + lebar / 2, 2.56, TARGET, fs=6.8, warna=MUTED, ha="center", va="center")

    for i, (nama, ks) in enumerate(PRODUK.items()):
        y = y_baris[i]
        teks(xL, y, nama, fs=7.8, ha="right", va="center")
        for c, x in enumerate(kolom):
            ada = (c + 1) in ks
            ax.add_patch(Rectangle((x, y - tinggi / 2), lebar, tinggi,
                                   facecolor=SERI if ada else "white",
                                   alpha=(0.30 + 0.70 * d[c] / dmax) if ada else 1.0,
                                   edgecolor="none" if ada else GRID, lw=0.7, zorder=2))
        ax.add_patch(Rectangle((x_target, y - tinggi / 2), lebar, tinggi, facecolor="white",
                               edgecolor=MUTED, lw=0.7, ls=(0, (2, 1.5)), zorder=2))
        teks(x_target + lebar / 2, y, "?", fs=8, warna=MUTED, ha="center", va="center")

    # bobot keranjang d_b
    y0b, hmax = 0.66, 0.34
    teks(xL, y0b + 0.20, "Bobot keranjang", fs=7.4, ha="right", va="center")
    teks(xL, y0b + 0.06, "$d_b$", fs=7.8, ha="right", va="center")
    ax.plot([kolom[0], kolom[-1] + lebar], [y0b, y0b], color=AXIS, lw=0.7, solid_capstyle="butt")
    for c, x in enumerate(kolom):
        h = hmax * d[c] / dmax
        ax.add_patch(Rectangle((x + 0.08, y0b), lebar - 0.16, h, facecolor=SERI,
                               alpha=0.30 + 0.70 * d[c] / dmax, edgecolor="none", zorder=2))
        teks(x + lebar / 2, y0b - 0.09, koma(d[c]), fs=7.0, ha="center", va="center")

    ya = 0.33
    teks(kolom[0], ya, "lebih lama", fs=7.0, warna=INK2, ha="left", va="center")
    teks(kolom[-1] + lebar, ya, "lebih baru", fs=7.0, warna=INK2, ha="right", va="center")
    ax.annotate("", xy=(kolom[-1] + lebar - 0.62, ya), xytext=(kolom[0] + 0.62, ya),
                arrowprops=dict(arrowstyle="-|>", color=INK2, lw=0.8, mutation_scale=8, shrinkA=0, shrinkB=0))

    # ---------- (b) profil pelanggan
    xb0 = 4.85
    ax.plot([xb0 - 0.12] * 2, [0.95, 3.05], color=GRID, lw=0.7)
    teks(xb0, 3.28, "(b) Profil pelanggan", fs=8.4, va="center")
    xj, xbar, skala = xb0 + 0.30, xb0 + 0.62, 0.66 / max(profil.values())
    teks(xj, 2.70, "Jumlah", fs=7.0, warna=INK2, ha="center", va="center")
    teks(xj, 2.56, "keranjang", fs=7.0, warna=INK2, ha="center", va="center")
    teks(xbar, 2.70, "Nilai profil", fs=7.0, warna=INK2, ha="left", va="center")
    teks(xbar, 2.56, "$p_{u,i}$ (berbobot)", fs=7.0, warna=INK2, ha="left", va="center")
    for i, (nama, ks) in enumerate(PRODUK.items()):
        y, v = y_baris[i], profil[nama]
        teks(xj, y, str(len(ks)), fs=7.8, ha="center", va="center")
        ax.add_patch(Rectangle((xbar, y - 0.10), v * skala, 0.20, facecolor=SERI, edgecolor="none", zorder=2))
        teks(xbar + v * skala + 0.05, y, koma(v), fs=7.4, ha="left", va="center")

    # ---------- keterangan
    teks(0.0, 0.08, "Kotak biru: produk ada di keranjang. Warna makin pekat: bobot keranjang makin besar "
                    f"(contoh $m$ = {M}, $r_b$ = {koma(R_B, 1)}, $r_g$ = {koma(R_G, 1)}).",
         fs=7.0, warna=INK2, va="center")
    tas = PRODUK["Tas belanja"]
    rincian = " + ".join(koma(d[k - 1]) for k in tas)
    teks(0.0, -0.12, f"Contoh: $p_{{u,\\mathrm{{Tas\\ belanja}}}}$ = $d_{tas[0]}$ + $d_{tas[1]}$ + $d_{tas[2]}$"
                     f" = {rincian} = {koma(profil['Tas belanja'])}", fs=7.0, warna=INK2, va="center")

    # potong kanvas tepat di sekitar isi
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    kotak = [a.get_window_extent(r) for a in ax.patches + ax.texts + ax.lines]
    bb = Bbox.union(kotak).transformed(ax.transData.inverted())
    x0c, y0c, x1c, y1c = bb.x0 - 0.05, bb.y0 - 0.05, bb.x1 + 0.05, bb.y1 + 0.05
    ax.set_xlim(x0c, x1c)
    ax.set_ylim(y0c, y1c)
    fig.set_size_inches(x1c - x0c, y1c - y0c)
    OUT.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT / NAMA_BERKAS, dpi=300, facecolor="white")
    plt.close(fig)
    print(f"tersimpan: {OUT / NAMA_BERKAS} ({x1c - x0c:.2f} x {y1c - y0c:.2f} in)")
    print("d_b:", [koma(x, 5) for x in d])
    print("profil:", {k: koma(v, 5) for k, v in profil.items()})


if __name__ == "__main__":
    gambar()
