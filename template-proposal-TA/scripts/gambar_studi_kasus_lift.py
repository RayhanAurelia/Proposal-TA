"""Gambar studi kasus: label produk tetap, lift label berubah mengikuti waktu rekomendasi t.

Jalankan dari folder proposal:
    python scripts/gambar_studi_kasus_lift.py

Keluaran: assets/figures/gambar-studi-kasus-lift.png (300 dpi).
Rumus lift, relevansi, dan faktor produk sama dengan fungsi ``lift_tag``, ``relevansi_data``, dan
``terapkan_faktor_produk`` pada notebook implementasi. Data toko dan pelanggan adalah contoh ilustrasi.
"""
import math
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyBboxPatch, Rectangle
from matplotlib.transforms import Bbox

AKAR = Path(__file__).resolve().parents[1]
OUT = AKAR / "assets" / "figures"
NAMA_BERKAS = "gambar-studi-kasus-lift.png"

plt.rcParams.update({
    "font.family": "Arial",
    "mathtext.fontset": "custom",
    "mathtext.rm": "Arial",
    "mathtext.it": "Arial:italic",
    "mathtext.bf": "Arial:bold",
})

# Palet sama dengan scripts/buat_gambar.py; oranye = slot kategori kedua (lolos validasi CVD)
INK, INK2, MUTED = "#0b0b0b", "#52514e", "#898781"
GRID, AXIS, PANEL = "#e1e0d9", "#c3c2b7", "#f4f3ee"
WARNA = {"natal": "#2a78d6", "paskah": "#f47230", None: "#a9a8a2"}
MUDA = {"natal": "#dce8f5", "paskah": "#fde3d5", None: "#eeede8"}

# ---------------- data contoh
BULAN = ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September",
         "Oktober", "November", "Desember"]
SINGKAT = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
INISIAL = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
ITEM_PER_BULAN = 1000                   # N_q satu bulan; pola 2011 sama dengan 2010
JUMLAH = {                              # item berlabel per bulan kalender (Jan..Des)
    "natal": [10, 10, 10, 10, 10, 10, 20, 40, 80, 120, 100, 60],
    "paskah": [30, 60, 50, 20, 10, 10, 10, 10, 10, 10, 10, 10],
}
PRODUK = [("Hiasan Natal", "natal", 0.20), ("Telur Paskah", "paskah", 0.20), ("Lilin", None, 0.30)]
WAKTU = [(2011, 3), (2011, 10)]         # waktu rekomendasi t = awal bulan
AWAL = (2010, 1)                        # riwayat dimulai Januari 2010
BETA, GAMMA = 100.0, 0.9


def koma(x: float, d: int = 2, tanda: bool = False) -> str:
    """Bulatkan setengah ke atas, koma desimal, tanda minus tipografis."""
    s = f"{abs(x) + 1e-9:.{d}f}".replace(".", ",")
    if float(s.replace(",", ".")) == 0:
        return s
    return ("−" if x < 0 else ("+" if tanda else "")) + s


def ribu(n: float) -> str:
    return f"{int(round(n)):,}".replace(",", ".")


def hitung(t):
    """Semua angka studi kasus untuk satu waktu rekomendasi t = (tahun, bulan)."""
    riwayat = [(y, m) for y in range(AWAL[0], t[0] + 1) for m in range(1, 13) if (y, m) < t and (y, m) >= AWAL]
    N = [0] * 12
    n = {l: [0] * 12 for l in JUMLAH}
    for _, m in riwayat:
        N[m - 1] += ITEM_PER_BULAN
        for l in JUMLAH:
            n[l][m - 1] += JUMLAH[l][m - 1]
    q = t[1] - 1
    label = {}
    for l in JUMLAH:
        pi = sum(n[l]) / sum(N)
        L = (n[l][q] + BETA * pi) / ((N[q] + BETA) * pi)
        label[l] = dict(total=sum(n[l]), pi=pi, n=n[l][q], L=L, r=math.tanh(math.log(L)),
                        porsi=[100 * a / b for a, b in zip(n[l], N)])
    produk = []
    for nama, l, p in PRODUK:
        r = label[l]["r"] if l else 0.0
        produk.append(dict(nama=nama, label=l, p=p, r=r, kali=1 + GAMMA * r))
    M = sum(x["p"] for x in produk)
    M_baru = sum(x["p"] * x["kali"] for x in produk)
    for x in produk:
        x["p_baru"] = x["p"] * x["kali"] * M / M_baru
    return dict(t=t, riwayat=riwayat, N_total=sum(N), N_q=N[q], q=q, label=label, produk=produk,
                M=M, M_baru=M_baru, skala=M / M_baru)


# ---------------- gambar
W = 6.8
H0 = 12.0


def gambar():
    data = [hitung(t) for t in WAKTU]
    fig = plt.figure(figsize=(W, H0))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, W)
    ax.set_ylim(-H0, 0)
    ax.axis("off")
    rend = fig.canvas.get_renderer()

    def teks(x, y, s, fs=7.4, warna=INK, **kw):
        kw.setdefault("va", "center")
        return ax.text(x, y, s, fontsize=fs, color=warna, **kw)

    def lebar(t):
        return t.get_window_extent(rend).width / fig.dpi

    def kotak(x, y, w, h, fc, ec="none", lw=0.8, r=0.05, z=1, **kw):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle=f"round,pad=0,rounding_size={r}",
                                    fc=fc, ec=ec, lw=lw, zorder=z, **kw))

    def kepala(y, nomor, judul, sub=None):
        ax.add_patch(Circle((0.13, y), 0.085, fc=INK, ec="none", zorder=3))
        teks(0.13, y, str(nomor), fs=7.6, warna="white", ha="center", fontweight="bold", zorder=4)
        t = teks(0.29, y, judul, fs=8.8, fontweight="bold")
        if sub:
            teks(0.29 + lebar(t) + 0.1, y, sub, fs=7.2, warna=INK2)

    def kotak_rumus(y_atas, tinggi, rumus, ket, x_ket=2.72, fs_rumus=10.5):
        kotak(0.05, y_atas - tinggi, W - 0.1, tinggi, PANEL, r=0.06, z=0)
        teks(0.22, y_atas - tinggi / 2, rumus, fs=fs_rumus)
        langkah = 0.135
        y0 = y_atas - tinggi / 2 + langkah * (len(ket) - 1) / 2
        for i, s in enumerate(ket):
            teks(x_ket, y0 - i * langkah, s, fs=6.8, warna=INK2)

    def legenda(x_kanan, y, isi):
        """isi: daftar (warna, teks, gaya); disusun dari kanan ke kiri, rata kanan di x_kanan."""
        x = x_kanan
        for warna, s, gaya in reversed(isi):
            t = teks(x, y, s, fs=6.8, warna=INK2, ha="right")
            x -= lebar(t) + 0.05
            if gaya == "isi":
                ax.add_patch(Rectangle((x - 0.13, y - 0.045), 0.13, 0.09, fc=warna, ec="none"))
            elif gaya == "garis":
                ax.plot([x - 0.16, x], [y, y], color=warna, lw=1.0, ls=(0, (3, 2)))
            elif gaya == "bingkai":
                ax.add_patch(Rectangle((x - 0.13, y - 0.045), 0.13, 0.09, fc="white", ec=warna, lw=1.0))
            x -= 0.22

    KOL = [(0.12, W / 2 - 0.14), (W / 2 + 0.14, W - 0.12)]     # batas kiri-kanan dua kolom
    CW = KOL[0][1] - KOL[0][0]

    def pemisah(y_atas, y_bawah):
        ax.plot([W / 2, W / 2], [y_bawah, y_atas], color=GRID, lw=0.8, zorder=0)

    y = -0.15
    # ======== 1. Label
    kepala(y, 1, "Label produk dari LLM", "ditetapkan sekali sebelum sistem berjalan, sama untuk setiap waktu rekomendasi")
    y -= 0.2
    lk, jarak_k, tk = (W - 0.1 - 2 * 0.12) / 3, 0.12, 0.44
    for i, (nama, l, p) in enumerate(PRODUK):
        x = 0.05 + i * (lk + jarak_k)
        kotak(x, y - tk, lk, tk, "white", ec=AXIS, lw=0.8, r=0.06)
        teks(x + 0.12, y - 0.16, nama, fs=8.2, fontweight="bold")
        teks(x + 0.12, y - 0.32, f"nilai profil awal $p_{{u,i}}$ = {koma(p)}", fs=7.0, warna=INK2)
        isi = l if l else "tanpa label"
        t = teks(0, 0, isi, fs=7.2)
        wc = lebar(t) + 0.2
        t.remove()
        xc = x + lk - 0.12 - wc
        kotak(xc, y - 0.23, wc, 0.17, MUDA[l], ec=WARNA[l], lw=0.9, r=0.09)
        teks(xc + wc / 2, y - 0.145, isi, fs=7.2, ha="center")
        teks(xc + wc / 2, y - 0.33, f"$W_{{i\\ell}}$ = {1 if l else 0}", fs=6.8, warna=INK2, ha="center")
    y -= tk + 0.22

    # ======== kepala kolom
    for (x0, x1), d in zip(KOL, data):
        th, bl = d["t"]
        kotak(x0, y - 0.38, x1 - x0, 0.38, "white", ec=INK, lw=1.0, r=0.06)
        teks((x0 + x1) / 2, y - 0.125, f"Rekomendasi {BULAN[bl - 1]} {th}", fs=8.8, fontweight="bold", ha="center")
        teks((x0 + x1) / 2, y - 0.27, f"$t$ = 1 {BULAN[bl - 1]} {th}, bulan target $q_t$ = {BULAN[bl - 1]}",
             fs=7.0, warna=INK2, ha="center")
    y -= 0.38 + 0.26

    # ======== 2. Riwayat
    kepala(y, 2, "Ambil riwayat transaksi sebelum $t$")
    legenda(W - 0.08, y, [(WARNA["natal"], "dipakai", "isi"), (INK, "bulan target", "bingkai"),
                          (GRID, "sesudah $t$, tidak dipakai", "bingkai")])
    y -= 0.32
    y_awal = y
    for (x0, x1), d in zip(KOL, data):
        sel = (x1 - x0) / 24
        for i in range(24):
            ym = (2010 + i // 12, i % 12 + 1)
            xs = x0 + i * sel
            if ym < d["t"]:
                ax.add_patch(Rectangle((xs + 0.008, y - 0.17), sel - 0.016, 0.17, fc=WARNA["natal"], alpha=0.55,
                                       ec="none"))
            elif ym == d["t"]:
                ax.add_patch(Rectangle((xs + 0.008, y - 0.17), sel - 0.016, 0.17, fc="white", ec=INK, lw=1.1))
                teks(xs + sel / 2, y + 0.09, "$t$", fs=7.4, ha="center")
            else:
                ax.add_patch(Rectangle((xs + 0.008, y - 0.17), sel - 0.016, 0.17, fc="white", ec=GRID, lw=0.7))
        for k, th in enumerate((2010, 2011)):
            xa, xb = x0 + k * 12 * sel + 0.01, x0 + (k + 1) * 12 * sel - 0.01
            ax.plot([xa, xa, xb, xb], [y - 0.21, y - 0.24, y - 0.24, y - 0.21], color=MUTED, lw=0.6)
            teks((xa + xb) / 2, y - 0.33, str(th), fs=6.8, warna=INK2, ha="center")
        akhir = d["riwayat"][-1]
        teks(x0, y - 0.52, f"Dipakai: Januari 2010 – {BULAN[akhir[1] - 1]} {akhir[0]}  ·  {len(d['riwayat'])} bulan  ·  "
                           f"{ribu(d['N_total'])} item", fs=7.0)
    pemisah(y_awal + 0.12, y - 0.58)
    y -= 0.58 + 0.24

    # ======== 3. Lift
    kepala(y, 3, "Hitung lift setiap label pada bulan target $q_t$")
    legenda(W - 0.08, y, [(WARNA["natal"], "label natal", "isi"), (WARNA["paskah"], "label paskah", "isi"),
                          (INK2, "porsi rata-rata $\\pi_\\ell$", "garis")])
    y -= 0.2
    kotak_rumus(y, 0.62,
                r"$L_\ell(q) = \dfrac{n_{q,\ell} + \beta\,\pi_\ell}{(N_q + \beta)\,\pi_\ell}$",
                [r"$n_{q,\ell}$: jumlah item berlabel $\ell$ pada bulan kalender $q$ (semua tahun sebelum $t$)",
                 r"$N_q$: jumlah seluruh item pada bulan kalender $q$",
                 r"$\pi_\ell$: porsi label $\ell$ pada seluruh riwayat sebelum $t$",
                 r"$\beta$ = 100: penghalus agar bulan dengan sedikit data tidak menghasilkan lift ekstrem"])
    y -= 0.62 + 0.18
    y_awal = y
    hc, ymaks = 0.82, 13.0
    for (x0, x1), d in zip(KOL, data):
        teks(x0, y, r"Porsi label per bulan kalender, $n_{q,\ell}\,/\,N_q$ (%)", fs=7.0, warna=INK2)
        cx0, cx1 = x0 + 0.22, x1 - 0.86
        base = y - 0.17 - hc
        slot = (cx1 - cx0) / 12
        Y = lambda v: base + hc * v / ymaks
        for v in (5, 10):
            ax.plot([cx0, cx1], [Y(v)] * 2, color=GRID, lw=0.5, zorder=0)
        for v in (0, 5, 10):
            teks(cx0 - 0.05, Y(v), str(v), fs=6.2, warna=INK2, ha="right")
        q = d["q"]
        ax.add_patch(Rectangle((cx0 + q * slot, base), slot, hc + 0.04, fc="#ecebe5", ec="none", zorder=0))
        lb = (slot - 0.05) / 2
        for m in range(12):
            for k, l in enumerate(("natal", "paskah")):
                v = d["label"][l]["porsi"][m]
                xb = cx0 + m * slot + 0.025 + k * lb
                ax.add_patch(Rectangle((xb + 0.006, base), lb - 0.012, Y(v) - base, fc=WARNA[l],
                                       alpha=1.0 if m == q else 0.32, ec="none", zorder=2))
                if m == q:
                    teks(xb + lb / 2, Y(v) + 0.075, f"{koma(v, 0)}%", fs=6.4, ha="center", zorder=5,
                         bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none"))
            teks(cx0 + (m + 0.5) * slot, base - 0.08, INISIAL[m], fs=6.4, ha="center",
                 warna=INK if m == q else MUTED, fontweight="bold" if m == q else "normal")
        ax.plot([cx0, cx1], [base, base], color=AXIS, lw=0.8, zorder=3)
        # garis porsi rata-rata dan labelnya (dijauhkan bila terlalu dekat)
        yl = {l: Y(100 * d["label"][l]["pi"]) for l in ("natal", "paskah")}
        posisi = dict(yl)
        if posisi["natal"] - posisi["paskah"] < 0.12:
            tengah = (posisi["natal"] + posisi["paskah"]) / 2
            posisi["natal"], posisi["paskah"] = tengah + 0.06, tengah - 0.06
        for l in ("natal", "paskah"):
            ax.plot([cx0, cx1 + 0.04], [yl[l]] * 2, color=WARNA[l], lw=1.0, ls=(0, (3, 2)), zorder=3)
            ax.plot([cx1 + 0.04, cx1 + 0.08], [yl[l], posisi[l]], color=WARNA[l], lw=0.6, zorder=3)
            teks(cx1 + 0.1, posisi[l], f"$\\pi$ {l} = {koma(100 * d['label'][l]['pi'])}%", fs=6.4, warna=INK2)
        # perhitungan
        yt = base - 0.27
        nb = BULAN[q]
        teks(x0, yt, f"Bulan {nb} sebelum $t$ hanya ada pada {nb} 2010, jadi $N_q$ = {ribu(d['N_q'])}", fs=6.8)
        a, b = d["label"]["natal"], d["label"]["paskah"]
        teks(x0, yt - 0.15, f"$\\pi$ natal = {ribu(a['total'])} / {ribu(d['N_total'])} = {koma(a['pi'], 4)};   "
                            f"$\\pi$ paskah = {ribu(b['total'])} / {ribu(d['N_total'])} = {koma(b['pi'], 4)}", fs=6.8)
        for k, l in enumerate(("natal", "paskah")):
            e = d["label"][l]
            teks(x0, yt - 0.30 - 0.15 * k,
                 f"$L$ {l} = ({e['n']} + 100 × {koma(e['pi'], 4)}) / (({ribu(d['N_q'])} + 100) × {koma(e['pi'], 4)})"
                 f" = ", fs=6.8)
        for k, l in enumerate(("natal", "paskah")):
            e = d["label"][l]
            t = teks(x1, yt - 0.30 - 0.15 * k, koma(e["L"]), fs=7.0, fontweight="bold", ha="right")
    y_bawah = base - 0.27 - 0.30 - 0.15 - 0.08
    pemisah(y_awal + 0.08, y_bawah)
    y = y_bawah - 0.24

    # ======== 4. Relevansi
    kepala(y, 4, "Ubah lift menjadi relevansi produk $r_i$")
    y -= 0.2
    kotak_rumus(y, 0.64,
                r"$r_i = \dfrac{\sum_\ell\, W_{i\ell}\,\tanh(\ln L_\ell(q_t))}{\max(\nu,\ \sum_\ell\, W_{i\ell})}$",
                [r"$W_{i\ell}$: kekuatan label $\ell$ pada produk $i$; satu label dengan $W$ = 1 memberi $r$ = tanh(ln $L$)",
                 r"$L$ > 1 (lebih laku dari biasanya) memberi $r$ positif; $L$ < 1 memberi $r$ negatif",
                 r"$r$ selalu di antara −1 dan 1; produk tanpa label mendapat $r$ = 0",
                 r"$\nu$ (nu) = 0 atau 1, dipilih pada validasi; untuk satu label dengan $W$ = 1 hasilnya sama"])
    y -= 0.64 + 0.2
    y_awal = y
    for (x0, x1), d in zip(KOL, data):
        xs = dict(nama=x0, label=x0 + 0.86, L=x0 + 1.62, track=x0 + 1.78, rteks=x0 + 2.74)
        tw = 0.9
        teks(xs["nama"], y, "Produk", fs=6.8, warna=INK2)
        teks(xs["label"], y, "Label", fs=6.8, warna=INK2)
        teks(xs["L"], y, "$L$", fs=6.8, warna=INK2, ha="right")
        teks(xs["track"] + tw / 2, y, "$r$ = tanh(ln $L$)", fs=6.8, warna=INK2, ha="center")
        ax.plot([x0, x1], [y - 0.1, y - 0.1], color=AXIS, lw=0.6)
        for k, pr in enumerate(d["produk"]):
            yr = y - 0.23 - 0.18 * k
            l = pr["label"]
            teks(xs["nama"], yr, pr["nama"], fs=7.2)
            teks(xs["label"], yr, l or "tanpa label", fs=7.2, warna=INK if l else INK2)
            teks(xs["L"], yr, koma(d["label"][l]["L"]) if l else "–", fs=7.2, ha="right")
            xc = xs["track"] + tw / 2
            ax.plot([xs["track"], xs["track"] + tw], [yr, yr], color=GRID, lw=0.8, zorder=1)
            ax.plot([xc, xc], [yr - 0.07, yr + 0.07], color=AXIS, lw=0.8, zorder=1)
            if pr["r"]:
                ax.add_patch(Rectangle((min(xc, xc + pr["r"] * tw / 2), yr - 0.045), abs(pr["r"]) * tw / 2, 0.09,
                                       fc=WARNA[l], ec="none", zorder=2))
            teks(xs["rteks"], yr, koma(pr["r"], 2, tanda=True) if pr["r"] else "0", fs=7.2,
                 fontweight="bold" if pr["r"] else "normal")
        yr = y - 0.23 - 0.18 * 3 + 0.06
        teks(xs["track"], yr, "−1", fs=6.0, warna=MUTED, ha="center")
        teks(xs["track"] + tw / 2, yr, "0", fs=6.0, warna=MUTED, ha="center")
        teks(xs["track"] + tw, yr, "+1", fs=6.0, warna=MUTED, ha="center")
    y_bawah = y - 0.23 - 0.18 * 3
    pemisah(y_awal + 0.1, y_bawah)
    y = y_bawah - 0.26

    # ======== 5. Faktor produk
    kepala(y, 5, "Kalikan nilai profil, lalu samakan totalnya")
    legenda(W - 0.08, y, [(MUTED, "sebelum, $p_{u,i}$", "bingkai"), (WARNA["natal"], "sesudah (warna sesuai label), $\\tilde{p}_{u,i}$", "isi")])
    y -= 0.2
    kotak_rumus(y, 0.6,
                r"$\tilde{p}_{u,i} = p_{u,i}\,(1 + \gamma\, r_i)\cdot\dfrac{M_u}{\tilde{M}_u}$",
                [r"$\gamma$ = 0,9: kekuatan faktor produk (nilai terpilih pada periode validasi)",
                 r"$M_u$: total nilai profil sebelum dikali; $\tilde{M}_u$: total sesudah dikali $(1 + \gamma\, r_i)$",
                 r"$M_u / \tilde{M}_u$ menjaga total profil tetap, sehingga Lilin pun ikut sedikit bergeser"])
    y -= 0.6 + 0.2
    y_awal = y
    skala = 0.9 / 0.35
    for (x0, x1), d in zip(KOL, data):
        xb = x0 + 0.86
        teks(x0, y, "Produk", fs=6.8, warna=INK2)
        teks(xb, y, "Nilai profil", fs=6.8, warna=INK2)
        teks(x1, y, "$p$ × $(1 + \\gamma r)$ × $M_u / \\tilde{M}_u$ = $\\tilde{p}$", fs=6.8, warna=INK2, ha="right")
        ax.plot([x0, x1], [y - 0.1, y - 0.1], color=AXIS, lw=0.6)
        for k, pr in enumerate(d["produk"]):
            yr = y - 0.24 - 0.2 * k
            teks(x0, yr, pr["nama"], fs=7.2)
            ax.add_patch(Rectangle((xb, yr + 0.012), pr["p"] * skala, 0.055, fc="white", ec=MUTED, lw=0.6))
            ax.add_patch(Rectangle((xb, yr - 0.067), pr["p_baru"] * skala, 0.055, fc=WARNA[pr["label"]], ec="none"))
            t = teks(x1, yr, koma(pr["p_baru"], 3), fs=7.2, fontweight="bold", ha="right")
            teks(x1 - lebar(t) - 0.02, yr,
                 f"{koma(pr['p'])} × {koma(pr['kali'], 3)} × {koma(d['skala'], 3)} = ", fs=6.8, ha="right")
        yr = y - 0.24 - 0.2 * 3 + 0.02
        teks(x0, yr, f"$M_u$ = {koma(d['M'])};  $\\tilde{{M}}_u$ = {koma(d['M_baru'], 3)};  "
                     f"$M_u / \\tilde{{M}}_u$ = {koma(d['skala'], 3)}", fs=6.8, warna=INK2)
        urut = sorted(d["produk"], key=lambda x: -x["p_baru"])
        teks(x0, yr - 0.18, "Urutan: " + "  >  ".join(x["nama"] for x in urut), fs=7.2, fontweight="bold")
    y_bawah = y - 0.24 - 0.2 * 3 - 0.2
    pemisah(y_awal + 0.1, y_bawah)
    y = y_bawah - 0.2

    # ======== kesimpulan
    tinggi = 0.46
    kotak(0.05, y - tinggi, W - 0.1, tinggi, MUDA["natal"], ec=WARNA["natal"], lw=0.9, r=0.06)
    teks(0.2, y - 0.145, "Label pada langkah 1 sama di kedua waktu rekomendasi. Yang mengikuti $t$ adalah riwayat yang "
                        "dipakai (2), bulan target", fs=7.6)
    teks(0.2, y - 0.315, "yang dibaca sehingga lift berubah (3), relevansi $r$ (4), dan akhirnya nilai produk serta "
                        "urutannya di profil (5).", fs=7.6)
    y -= tinggi + 0.14
    teks(0.05, y, "Angka contoh: setiap bulan ada 1.000 item di keranjang (item = kemunculan produk dalam keranjang), "
                  "pola 2011 sama dengan 2010,", fs=6.6, warna=INK2)
    teks(0.05, y - 0.14, "dan profil pelanggan hanya berisi tiga produk. Tanpa faktor produk, urutannya Lilin  >  "
                         "Hiasan Natal  =  Telur Paskah.", fs=6.6, warna=INK2)

    # potong kanvas tepat di sekitar isi
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    kotak_isi = [a.get_window_extent(r) for a in ax.patches + ax.texts + ax.lines]
    bb = Bbox.union(kotak_isi).transformed(ax.transData.inverted())
    x0c, y0c, x1c, y1c = bb.x0 - 0.05, bb.y0 - 0.05, bb.x1 + 0.05, bb.y1 + 0.05
    ax.set_xlim(x0c, x1c)
    ax.set_ylim(y0c, y1c)
    fig.set_size_inches(x1c - x0c, y1c - y0c)
    OUT.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT / NAMA_BERKAS, dpi=300, facecolor="white")
    plt.close(fig)
    print(f"tersimpan: {OUT / NAMA_BERKAS} ({x1c - x0c:.2f} x {y1c - y0c:.2f} in)")
    for d in data:
        print(d["t"], {l: (round(e["pi"], 5), round(e["L"], 4), round(e["r"], 4)) for l, e in d["label"].items()},
              [(x["nama"], round(x["kali"], 4), round(x["p_baru"], 4)) for x in d["produk"]], round(d["skala"], 4))


if __name__ == "__main__":
    gambar()
