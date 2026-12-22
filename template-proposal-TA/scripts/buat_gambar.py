"""Gambar proposal: contoh data mentah dan lift bulanan tag pada Online Retail II.

Diagram alir Bab 3 dibuat oleh scripts/gambar_alur_penelitian.py.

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
from matplotlib.patches import Patch, Rectangle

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
