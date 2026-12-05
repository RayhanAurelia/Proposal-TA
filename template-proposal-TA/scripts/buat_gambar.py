"""Gambar proposal: diagram alir Bab 3, contoh data mentah, dan lift bulanan tag pada Online Retail II.

Jalankan dari folder proposal:
    python scripts/buat_gambar.py
    python scripts/buat_gambar.py --dataset C:/TugasAkhir/online_retail_II.xlsx      # ambil ulang data mentah
    python scripts/buat_gambar.py --implementasi C:/TugasAkhir/implementasi-v2   # hitung ulang data lift

Keluaran: assets/figures/*.png (300 dpi). Lima baris data mentah disimpan di
assets/data/data-mentah-5-baris.csv dan data lift di assets/data/lift-tag-kata-kunci.csv
agar gambar dapat dibuat ulang tanpa dataset.
"""
import argparse
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from matplotlib.lines import Line2D
from matplotlib.patches import FancyBboxPatch, Patch, Polygon, Rectangle
from matplotlib.transforms import Bbox

AKAR = Path(__file__).resolve().parents[1]
OUT = AKAR / "assets" / "figures"
DATA_LIFT = AKAR / "assets" / "data" / "lift-tag-kata-kunci.csv"
DATA_MENTAH = AKAR / "assets" / "data" / "data-mentah-5-baris.csv"

plt.rcParams.update({
    "font.family": "Arial",
    "mathtext.fontset": "custom",
    "mathtext.rm": "Arial",
    "mathtext.it": "Arial:italic",
    "mathtext.bf": "Arial:bold",
})

# Tinta dan permukaan grafik (palet acuan skill dataviz, permukaan putih halaman cetak)
INK, INK2, MUTED = "#0b0b0b", "#52514e", "#898781"
GRID, AXIS = "#e1e0d9", "#c3c2b7"
SERI = "#2a78d6"
PITA = "#ebeae4"
FILL = {"term": "#DCE8F5", "proc": "#FFFFFF", "dec": "#FFF2CC", "io": "#E2F0D9"}
FS = 8.6


# ------------------------------------------------------------------ diagram alir
class Node:
    def __init__(self, kind, x, y, w, h, text):
        self.kind, self.x, self.y, self.w, self.h, self.text = kind, x, y, w, h, text

    top = property(lambda s: s.y + s.h / 2)
    bottom = property(lambda s: s.y - s.h / 2)
    left = property(lambda s: s.x - s.w / 2)
    right = property(lambda s: s.x + s.w / 2)


class Diagram:
    def __init__(self, width, height):
        self.fig = plt.figure(figsize=(width, height))
        self.ax = self.fig.add_axes([0, 0, 1, 1])
        self.ax.set_xlim(0, width)
        self.ax.set_ylim(0, height)
        self.ax.axis("off")

    def node(self, kind, x, y, w, h, text):
        n = Node(kind, x, y, w, h, text)
        if kind == "proc":
            patch = Rectangle((n.left, n.bottom), w, h)
        elif kind == "term":
            patch = FancyBboxPatch((n.left, n.bottom), w, h, boxstyle=f"round,pad=0,rounding_size={h / 2}")
        elif kind == "dec":
            patch = Polygon([(x, n.top), (n.right, y), (x, n.bottom), (n.left, y)])
        else:  # io
            s = 0.16
            patch = Polygon([(n.left + s, n.top), (n.right + s / 2, n.top), (n.right - s, n.bottom),
                             (n.left - s / 2, n.bottom)])
        patch.set(facecolor=FILL[kind], edgecolor=INK, linewidth=1.0, zorder=3)
        self.ax.add_patch(patch)
        self.ax.text(x, y, text, ha="center", va="center", fontsize=FS, color=INK, zorder=4, linespacing=1.3,
                     fontweight="bold" if kind == "term" else "normal")
        return n

    def stack(self, x, y_top, specs, gap=0.14):
        nodes, y = [], y_top
        for kind, text, w, h in specs:
            y -= h / 2
            nodes.append(self.node(kind, x, y, w, h, text))
            y -= h / 2 + gap
        return nodes

    def line(self, pts, arrow=True):
        xs, ys = zip(*pts)
        self.ax.plot(xs, ys, color=INK, linewidth=0.95, zorder=2, solid_capstyle="butt")
        if arrow:
            (x0, y0), (x1, y1) = pts[-2], pts[-1]
            self.ax.annotate("", xy=(x1, y1), xytext=(x0, y0),
                             arrowprops=dict(arrowstyle="-|>", color=INK, lw=0.95, mutation_scale=10,
                                             shrinkA=0, shrinkB=0), zorder=5)

    def chain(self, nodes):
        for a, b in zip(nodes, nodes[1:]):
            self.line([(a.x, a.bottom), (b.x, b.top)])

    def label(self, x, y, text, ha="left", va="bottom"):
        self.ax.text(x, y, text, ha=ha, va=va, fontsize=FS - 0.6, color=INK, zorder=6, fontweight="bold")

    def save(self, name):
        # Potong kanvas tepat di sekitar isi diagram.
        self.fig.canvas.draw()
        r = self.fig.canvas.get_renderer()
        kotak = [a.get_window_extent(r) for a in self.ax.patches + self.ax.texts + self.ax.lines]
        bb = Bbox.union(kotak).transformed(self.ax.transData.inverted())
        x0, y0, x1, y1 = bb.x0 - 0.05, bb.y0 - 0.05, bb.x1 + 0.05, bb.y1 + 0.05
        self.ax.set_xlim(x0, x1)
        self.ax.set_ylim(y0, y1)
        self.fig.set_size_inches(x1 - x0, y1 - y0)
        self.fig.savefig(OUT / name, dpi=300, facecolor="white")
        plt.close(self.fig)
        print(f"tersimpan: {OUT / name} ({x1 - x0:.2f} x {y1 - y0:.2f} in)")


def diagram_alur_penelitian():
    W = 4.1
    d = Diagram(6.3, 12)
    X = 2.8
    n = d.stack(X, 11.9, [
        ("term", "Mulai", 1.2, 0.32),
        ("io", "Dataset Online Retail II (dua lembar Excel)", 3.3, 0.36),
        ("proc", "Pembersihan transaksi United Kingdom dan pembentukan keranjang", W, 0.36),
        ("proc", "Pelabelan musim dan acara pada produk (LLM dan kata kunci)\n"
                 "serta pemeriksaan kualitas label tanpa koreksi manual", W, 0.5),
        ("proc", "Implementasi TIFU-KNN dasar dan berbasis pola musiman\n"
                 "beserta pengujian unit", W, 0.5),
        ("proc", "Validasi parameter pada Desember 2010 – Februari 2011,\nlalu parameter dibekukan", W, 0.5),
        ("proc", "Tetapkan $t$ = awal bulan uji (Maret – November 2011);\n"
                 "riwayat dan katalog hanya dari data sebelum $t$", W, 0.5),
        ("proc", "Jalankan pembanding, metode usulan, ablasi, dan kontrol;\n"
                 "hitung Recall@$K$ dan NDCG@$K$", W, 0.5),
        ("dec", "Masih ada\nbulan uji?", 1.9, 0.7),
        ("proc", "Rata-rata antarbulan, uji signifikansi,\ndan analisis hasil", W, 0.5),
        ("proc", "Dashboard demonstrasi: LLM mengurutkan 30 kandidat teratas\n"
                 "metode usulan dengan teknik prompting yang terdokumentasi;\n"
                 "evaluasi pada sampel 30 pelanggan per bulan uji", W, 0.64),
        ("term", "Selesai", 1.2, 0.32),
    ])
    d.chain(n)
    dec, target = n[8], n[6]
    xl = X + W / 2 + 0.35
    d.line([(dec.right, dec.y), (xl, dec.y), (xl, target.y), (target.right, target.y)])
    d.label(dec.right + 0.06, dec.y + 0.03, "Ya")
    d.label(dec.x + 0.07, dec.bottom - 0.02, "Tidak", va="top")
    d.save("gambar-3-1-alur-penelitian.png")


# ------------------------------------------------------------------ data mentah
KOLOM_MENTAH = ["Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"]
KOLOM_ANGKA = {"Quantity", "Price", "Customer ID"}  # rata kanan seperti pada lembar kerja


def ambil_data_mentah(berkas_excel: Path) -> pd.DataFrame:
    """Lima baris pertama lembar Year 2009-2010, disimpan apa adanya sebagai teks."""
    df = pd.read_excel(berkas_excel, sheet_name="Year 2009-2010", nrows=5, dtype=object)[KOLOM_MENTAH]
    df["InvoiceDate"] = pd.to_datetime(df["InvoiceDate"]).dt.strftime("%Y-%m-%d %H:%M")  # Excel: tanpa detik
    df = df.astype(str)
    DATA_MENTAH.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(DATA_MENTAH, index=False)
    print("tersimpan:", DATA_MENTAH)
    return df


def gambar_data_mentah(df: pd.DataFrame, lebar_total: float = 6.3):
    fs, pad, tinggi, tepi = 7.6, 0.05, 0.23, 0.01  # ukuran huruf (pt); jarak, tinggi baris, tepi (inci)
    isi = [[str(v) for v in baris] for baris in df[KOLOM_MENTAH].itertuples(index=False)]
    H = tinggi * (len(isi) + 1)
    fig = plt.figure(figsize=(lebar_total + 2 * tepi, H + 2 * tepi))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.axis("off")
    r = fig.canvas.get_renderer()

    def ukur(teks, tebal):
        t = ax.text(0, 0, teks, fontsize=fs, fontweight="bold" if tebal else "normal")
        w = t.get_window_extent(r).width / fig.dpi
        t.remove()
        return w

    teks_kolom = [max([ukur(k, True)] + [ukur(b[j], False) for b in isi]) for j, k in enumerate(KOLOM_MENTAH)]
    # Lebar teks sebanding dengan ukuran huruf: kecilkan huruf secukupnya agar tabel muat selebar halaman.
    skala = min(1.0, (lebar_total - 2 * pad * len(teks_kolom)) / sum(teks_kolom))
    fs = round(fs * skala - 0.05, 1)
    if fs < 6.5:
        sys.exit(f"Tabel data mentah terlalu lebar: huruf harus {fs} pt agar muat.")
    lebar = [w * fs / 7.6 + 2 * pad for w in teks_kolom]
    sisa = lebar_total - sum(lebar)
    lebar = [w + sisa / len(lebar) for w in lebar]  # sisa ruang dibagi rata agar selebar halaman
    ax.set_xlim(-tepi, lebar_total + tepi)
    ax.set_ylim(-tepi, H + tepi)

    ax.add_patch(Rectangle((0, H - tinggi), lebar_total, tinggi, facecolor="#E8E8E8", edgecolor="none", zorder=1))
    x = 0.0
    for j, (kolom, w) in enumerate(zip(KOLOM_MENTAH, lebar)):
        tx, ha = (x + w - pad, "right") if kolom in KOLOM_ANGKA else (x + pad, "left")
        for i, teks in enumerate([kolom] + [b[j] for b in isi]):
            ax.text(tx, H - (i + 0.5) * tinggi, teks, ha=ha, va="center_baseline", fontsize=fs, color=INK,
                    fontweight="bold" if i == 0 else "normal", zorder=3)
        x += w
    garis = dict(color=AXIS, lw=0.6, zorder=2, solid_capstyle="butt")
    for i in range(1, len(isi) + 1):
        ax.plot([0, lebar_total], [i * tinggi] * 2, **garis)
    for xg in pd.Series(lebar).cumsum().iloc[:-1]:
        ax.plot([xg] * 2, [0, H], **garis)
    ax.add_patch(Rectangle((0, 0), lebar_total, H, facecolor="none", edgecolor=MUTED, lw=0.8, zorder=4))
    fig.savefig(OUT / "gambar-3-2-data-mentah.png", dpi=300, facecolor="white")
    plt.close(fig)
    print("tersimpan:", OUT / "gambar-3-2-data-mentah.png")


# ------------------------------------------------------------------ lift bulanan
TAG_GAMBAR = {  # tag: (judul, bulan aktif menurut aturan kalender)
    "natal": ("Natal", [12]),
    "paskah": ("Paskah", [4]),
    "musim_dingin": ("Musim dingin", [12, 1, 2]),
    "musim_panas": ("Musim panas", [6, 7, 8]),
}
NAMA_BULAN = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]


def hitung_lift(folder_implementasi: Path) -> pd.DataFrame:
    """Lift bulanan tag kata kunci dari riwayat sebelum 1 November 2011."""
    sys.path.insert(0, str(folder_implementasi))
    import numpy as np
    import tifu_musiman as tm

    keranjang = pd.read_pickle(folder_implementasi / "cache" / "keranjang.pkl")
    observasi = pd.read_pickle(folder_implementasi / "cache" / "observasi.pkl")
    kb = tm.KonteksBulan(keranjang, observasi, "2011-11", penyedia_label={"kata_kunci": tm.penyedia_kata_kunci()})
    W, L = kb.matriks_label("kata_kunci"), kb.lift("kata_kunci")
    n_produk = np.asarray((W > 0).sum(axis=0)).ravel()
    baris = [{"tag": tag, "bulan": b + 1, "lift": float(L[b, tm.INDEKS_TAG[tag]]),
              "n_produk": int(n_produk[tm.INDEKS_TAG[tag]])} for tag in TAG_GAMBAR for b in range(12)]
    df = pd.DataFrame(baris)
    DATA_LIFT.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(DATA_LIFT, index=False)
    print("tersimpan:", DATA_LIFT)
    return df


def koma(x: float) -> str:
    return f"{x:g}".replace(".", ",")


def gambar_lift(df: pd.DataFrame):
    fig, axes = plt.subplots(2, 2, figsize=(6.3, 4.1), sharex=True, sharey=True)
    ticks = [1 / 16, 1 / 8, 1 / 4, 1 / 2, 1, 2, 4, 8]
    label_tick = ["1/16", "1/8", "1/4", "1/2", "1", "2", "4", "8"]
    for ax, (tag, (judul, aktif)) in zip(axes.ravel(), TAG_GAMBAR.items()):
        d = df[df["tag"] == tag].sort_values("bulan")
        for b in aktif:
            ax.axvspan(b - 0.5, b + 0.5, color=PITA, lw=0, zorder=0)
        ax.axhline(1, color=MUTED, lw=0.8, ls=(0, (3, 2)), zorder=1)
        ax.plot(d["bulan"], d["lift"], color=SERI, lw=1.6, marker="o", ms=3.8, mfc=SERI, mec="white",
                mew=0.8, zorder=3, solid_capstyle="round")
        puncak = d.loc[d["lift"].idxmax()]
        ax.annotate(f"{koma(round(puncak['lift'], 2))} ({NAMA_BULAN[int(puncak['bulan']) - 1]})",
                    (puncak["bulan"], puncak["lift"]), xytext=(0, 6), textcoords="offset points",
                    ha="center", va="bottom", fontsize=7.2, color=INK)
        ax.set_title(f"{judul} ({int(d['n_produk'].iloc[0])} produk)", loc="left", fontsize=8.6, color=INK, pad=4)
        ax.set_yscale("log", base=2)
        ax.set_ylim(0.045, 11)
        ax.set_yticks(ticks)
        ax.set_yticklabels(label_tick)
        ax.minorticks_off()
        ax.set_xlim(0.5, 12.5)
        ax.set_xticks(range(1, 13))
        ax.set_xticklabels(NAMA_BULAN)
        ax.grid(axis="y", color=GRID, lw=0.5, zorder=0)
        ax.tick_params(labelsize=7, colors=INK2, length=0, pad=2)
        for sisi in ("top", "right"):
            ax.spines[sisi].set_visible(False)
        for sisi in ("left", "bottom"):
            ax.spines[sisi].set_color(AXIS)
            ax.spines[sisi].set_linewidth(0.7)
    for ax in axes[:, 0]:
        ax.set_ylabel("Lift (skala log)", fontsize=7.6, color=INK2)
    legenda = [Line2D([0], [0], color=SERI, lw=1.6, marker="o", ms=3.8, mfc=SERI, mec="white", mew=0.8,
                      label="Lift bulanan dari riwayat sebelum 1 November 2011"),
               Patch(facecolor=PITA, edgecolor="none", label="Bulan aktif menurut aturan kalender"),
               Line2D([0], [0], color=MUTED, lw=0.8, ls=(0, (3, 2)), label="Lift = 1 (rata-rata)")]
    fig.legend(handles=legenda, loc="lower center", ncol=3, frameon=False, fontsize=7.2,
               handlelength=2.2, columnspacing=1.4, bbox_to_anchor=(0.5, 0.0))
    fig.tight_layout(rect=(0, 0.06, 1, 1), h_pad=1.2, w_pad=1.0)
    fig.savefig(OUT / "gambar-3-3-lift-tag.png", dpi=300, facecolor="white")
    plt.close(fig)
    print("tersimpan:", OUT / "gambar-3-3-lift-tag.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dataset", type=Path, help="berkas online_retail_II.xlsx untuk mengambil ulang data mentah")
    parser.add_argument("--implementasi", type=Path, help="folder implementasi-v2 untuk menghitung ulang data lift")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    diagram_alur_penelitian()
    if args.dataset:
        mentah = ambil_data_mentah(args.dataset.resolve())
    elif DATA_MENTAH.is_file():
        mentah = pd.read_csv(DATA_MENTAH, dtype=str, keep_default_na=False)
    else:
        sys.exit("Data mentah belum ada. Jalankan dengan --dataset <online_retail_II.xlsx>.")
    gambar_data_mentah(mentah)
    if args.implementasi:
        df = hitung_lift(args.implementasi.resolve())
    elif DATA_LIFT.is_file():
        df = pd.read_csv(DATA_LIFT)
    else:
        sys.exit("Data lift belum ada. Jalankan dengan --implementasi <folder implementasi-v2>.")
    gambar_lift(df)


if __name__ == "__main__":
    main()
