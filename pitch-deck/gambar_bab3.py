"""Gambar slide Bab 3: cara kerja setiap tahap metodologi.

Pemakaian: python3 gambar_bab3.py <folder-keluaran> [nama ...]
"""
import math
import sys
from datetime import date

from gaya import *  # noqa: F401,F403

OUT = sys.argv[1] if len(sys.argv) > 1 else "gambar"


def koma(v, n=2):
    return f"{v:.{n}f}".replace(".", ",").replace("-", "−")


# ======================================================================
def alur_ringkas():
    k = Kanvas()
    fase = [
        ("1", "Persiapan Data", None, ["Pembersihan data", "Pembentukan keranjang", "Pembagian periode"], "umum"),
        ("2", "Pelabelan Produk", None, ["Pelabelan LLM dan kata kunci", "Pemeriksaan kualitas label"], "umum"),
        ("3", "Pemodelan", None, ["Perhitungan aktivitas label", "TIFU-KNN berbasis pola musiman",
                                  "Pembanding, ablasi, kontrol"], "umum"),
        ("4", "Tahap Validasi", "Des 2010 – Feb 2011", ["Evaluasi kombinasi parameter", "Pilih parameter terbaik",
                                                        "Bekukan parameter"], "val"),
        ("5", "Tahap Uji", "Mar – Nov 2011", ["Rekomendasi setiap bulan", "Hitung Recall@K dan NDCG@K",
                                              "Uji signifikansi dan analisis"], "uji"),
        ("6", "Demonstrasi", None, ["Pembuatan dashboard", "Urutan tampilan oleh LLM", "Evaluasi tampilan LLM"],
         "umum"),
    ]
    warna = {"umum": (PANEL, GRID, INK, BLUE), "val": (AMBER_L, AMBER, AMBER_D, AMBER),
             "uji": (BLUE_XL, BLUE, BLUE_D, BLUE)}
    pos = [(16, 14), (238, 14), (460, 14), (16, 218), (238, 218), (460, 218)]
    for (no, nama, per, langkah, jenis), (x0, y0) in zip(fase, pos):
        bg, garis, tinta, lenc = warna[jenis]
        x1, y1 = x0 + 204, y0 + 180
        k.kotak(x0, y0, x1, y1, r=8, fill=bg, outline=garis if jenis != "umum" else None, w=1.3)
        k.lencana(x0 + 18, y0 + 20, no, fill=lenc, r=9)
        k.teks(x0 + 34, y0 + 20, [(nama, "b")], size=12.5, color=tinta)
        if per:
            k.teks(x0 + 34, y0 + 37, per, size=9.5, color=tinta)
        ya = y0 + (56 if per else 46)
        for j, isi in enumerate(langkah):
            yb = ya + j * 40
            k.sel(x0 + 12, yb, x1 - 12, yb + 28, isi, size=10, fill="white", color=INK2,
                  outline=garis if jenis != "umum" else GRID)
            if j < len(langkah) - 1:
                k.panah([((x0 + x1) / 2, yb + 29), ((x0 + x1) / 2, yb + 39)], col=MUTED, w=0.9, kepala=3.5)
        if no == "4":
            k.gembok(x1 - 26, ya + 2 * 40 + 14.5, s=0.9)
    # panah antarfase
    k.panah([(221, 104), (237, 104)])
    k.panah([(443, 104), (459, 104)])
    k.panah([(562, 195), (562, 206), (118, 206), (118, 217)])
    k.panah([(221, 308), (237, 308)], col=AMBER_D, w=1.3)
    k.panah([(443, 308), (459, 308)])
    return k


# ======================================================================
def pembersihan():
    k = Kanvas()
    langkah = [
        ("Pilih transaksi United Kingdom", "musim dan acara mengikuti satu kalender", "negara lain"),
        ("Hapus duplikat", "8 atribut sama, termasuk tumpang tindih 1–9 Des 2010", "baris ganda"),
        ("Seragamkan nilai", "huruf besar, tipe waktu dan angka, lalu cek duplikat lagi", "beda penulisan"),
        ("Hapus baris tidak lengkap", "Customer ID kosong atau tidak sah; faktur, kode, tanggal kosong",
         "tanpa pelanggan"),
        ("Hapus transaksi bukan pembelian", "faktur berawalan C, Quantity atau Price tidak positif", "pembatalan"),
        ("Hapus kode bukan produk", "POST, DOT, D, M, BANK CHARGES, voucer hadiah", "ongkir, diskon"),
    ]
    k.teks(16, 16, [("Enam aturan dijalankan berurutan", "b")], size=12)
    for j, (judul, ket, buang) in enumerate(langkah):
        y0 = 32 + j * 58
        k.kotak(16, y0, 446, y0 + 50, r=6, fill=PANEL)
        k.lencana(36, y0 + 25, str(j + 1), r=10)
        k.teks(56, y0 + 17, [(judul, "b")], size=11, maks=270)
        k.teks(56, y0 + 35, ket, size=9.5, color=INK2, maks=284)
        k.chip(390, y0 + 25, [("− " + buang, "r")], size=9, fill=CORAL_L, color=CORAL_D, h=16, anchor="m")
        if j < 5:
            k.panah([(36, y0 + 51), (36, y0 + 57)], col=MUTED, w=0.9, kepala=3)
    # kanan
    x0 = 462
    k.kotak(x0, 32, 664, 252, r=6, fill=BLUE_XL)
    k.teks(x0 + 12, 50, [("Kondisi data mentah", "b")], size=11, color=BLUE_D)
    stat = [(91.94, "baris berasal dari United Kingdom"), (22.77, "baris tanpa Customer ID"),
            (3.22, "baris duplikat")]
    for j, (v, lab) in enumerate(stat):
        y = 76 + j * 52
        k.teks(x0 + 12, y, [(koma(v) + "%", "b")], size=14, color=BLUE_D)
        k.teks(x0 + 12, y + 17, lab, size=9.5, color=INK2)
        k.kotak(x0 + 12, y + 27, 652, y + 33, r=3, fill="white")
        k.kotak(x0 + 12, y + 27, x0 + 12 + (652 - x0 - 12) * v / 100, y + 33, r=3, fill=BLUE)
    k.kotak(x0, 264, 664, 380, r=6, fill=GREEN_L)
    k.teks(x0 + 12, 282, [("Hasil", "b")], size=11, color=GREEN_D)
    k.paragraf(x0 + 12, 302, "Transaksi pembelian pelanggan UK yang lengkap, siap dibentuk menjadi keranjang.",
               size=10, maks=178, color=GREEN_D)
    k.paragraf(x0 + 12, 348, "Jumlah baris, pelanggan, faktur, dan produk dicatat setiap tahap.", size=9,
               maks=178, color=GREEN_D)
    return k


# ======================================================================
def keranjang():
    k = Kanvas()
    k.judul(18, "1", [("Baris transaksi", "b")])
    k.teks(16, 36, "pelanggan 13085 (ilustrasi)", size=9.5, color=MUTED)
    warna = {"A": (BLUE_L, BLUE_D), "B": (GREEN_L, GREEN_D), "C": (AMBER_L, AMBER_D)}
    baris = [("A", "489434", "85048", "01/12/09 07:45"), ("A", "489434", "79323P", "01/12/09 07:45"),
             ("A", "489434", "85048", "01/12/09 07:45"), ("B", "496007", "22041", "02/03/10 10:12"),
             ("B", "496011", "22350", "02/03/10 10:12"), ("C", "520113", "23084", "24/11/10 14:30"),
             ("C", "520113", "21232", "24/11/10 14:31")]
    k.kotak(16, 46, 236, 62, r=3, fill=BLUE_D)
    for x, nm in ((24, "Faktur"), (88, "Kode"), (148, "Waktu")):
        k.teks(x, 54, [(nm, "b")], size=9, color="white")
    for j, (g, fak, kode, wkt) in enumerate(baris):
        y = 74 + j * 20
        bg, fg = warna[g]
        k.kotak(16, y - 9, 236, y + 9, r=3, fill=bg)
        k.teks(24, y, fak, size=9.5, color=fg)
        k.teks(88, y, kode, size=9.5, color=fg)
        k.teks(148, y, wkt, size=9.5, color=fg)
    k.panah([(240, 140), (258, 140)])

    k.judul(18, "2", [("Keranjang", "b")], x=262)
    aturan = ["kelompokkan per pelanggan dan faktur", "faktur dengan waktu sama digabung",
              "waktu keranjang = waktu paling akhir", "isi = kode produk unik"]
    for j, a in enumerate(aturan):
        k.teks(264, 38 + j * 13, "• " + a, size=8.5, color=INK2)
    ker = [("A", "01/12/09", ["85048", "79323P"]), ("B", "02/03/10", ["22041", "22350"]),
           ("C", "24/11/10", ["23084", "21232"])]
    for j, (g, tgl, isi) in enumerate(ker):
        y0 = 96 + j * 46
        bg, fg = warna[g]
        k.kotak(262, y0, 436, y0 + 38, r=5, fill=bg)
        k.teks(272, y0 + 12, [(f"Keranjang {j + 1}", "b"), (f"   {tgl}", "r")], size=9.5, color=fg)
        x = 272
        for kode in isi:
            x = k.chip(x, y0 + 27, kode, size=9, fill="white", color=fg, h=14, pad=5) + 4
    k.teks(262, 240, "496007 dan 496011 (waktu sama) digabung", size=8.5, color=MUTED, maks=174)
    k.teks(262, 252, "85048 yang tercatat dua kali dihitung sekali", size=8.5, color=MUTED, maks=174)
    k.panah([(440, 140), (458, 140)])

    k.judul(18, "3", [("Riwayat keranjang", "b")], x=462)
    k.teks(464, 36, "diurutkan dari paling lama ke paling baru", size=9.5, color=MUTED)
    xs = 476
    k.garis([(xs, 56), (xs, 250)], col=AXIS, w=1.4)
    item = [("01/12/09", "Keranjang 1", BLUE), ("02/03/10", "Keranjang 2", GREEN), ("24/11/10", "Keranjang 3", AMBER),
            ("...", "...", MUTED), ("t − 1", "keranjang terbaru", BLUE_D)]
    for j, (tgl, nm, col) in enumerate(item):
        y = 70 + j * 42
        if tgl == "...":
            k.titik3(xs, y)
            continue
        k.bulat(xs, y, 5, fill=col)
        k.teks(xs + 12, y - 7, [(nm, "b")], size=10)
        k.teks(xs + 12, y + 7, tgl, size=9, color=INK2)
    k.panah([(640, 64), (640, 244)], col=MUTED, w=1)
    k.teks(632, 154, "waktu", size=9, color=MUTED, anchor="r")

    k.garis([(16, 276), (664, 276)])
    k.judul(294, "4", [("Nama produk dirapikan dan disimpan bersama waktunya", "b")])
    k.sel(16, 314, 220, 340, '"  pink cherry  lights "', size=10, fill=PANEL, color=INK2)
    k.panah([(224, 327), (246, 327)])
    k.sel(250, 314, 454, 340, [("PINK CHERRY LIGHTS", "b")], size=10, fill=BLUE_XL, color=BLUE_D, outline=BLUE)
    k.paragraf(470, 320, "Satu kode dapat memiliki beberapa nama. Nama yang dipakai adalah nama paling sering "
               "sebelum t.", size=9.5, maks=192)
    k.teks(16, 368, [("huruf besar dan tanpa spasi berlebih", "r")], size=9.5, color=MUTED)
    k.teks(250, 368, [("disimpan bersama tanggal kemunculannya", "r")], size=9.5, color=MUTED)
    return k


# ======================================================================
def periode():
    k = Kanvas()
    k.judul(18, "1", [("Pembagian menurut waktu (data 1 Des 2009 – 9 Des 2011)", "b")])
    x0, x1 = 24, 656
    nb = 25
    lw = (x1 - x0) / nb
    y0, y1 = 64, 96
    blok = [(0, 12, PANEL, MUTED, "riwayat awal"), (12, 15, AMBER_L, AMBER_D, "validasi"),
            (15, 24, BLUE_XL, BLUE_D, "uji (bergulir)"), (24, 25, "#EEEEEA", MUTED, "")]
    for a, b, bg, fg, lab in blok:
        k.kotak(x0 + a * lw, y0, x0 + b * lw - 1, y1, r=3, fill=bg,
                outline=AMBER if fg == AMBER_D else (BLUE if fg == BLUE_D else None), w=1)
        if lab:
            k.teks(x0 + (a + b) / 2 * lw, (y0 + y1) / 2, [(lab, "b")], size=10, color=fg, anchor="m")
    bulan = "DJFMAMJJASON"
    for j in range(nb):
        k.teks(x0 + (j + 0.5) * lw, 106, bulan[j % 12], size=8.5, color=MUTED, anchor="m")
    for th, j in (("2010", 1), ("2011", 13)):
        k.garis([(x0 + j * lw, 100), (x0 + j * lw, 124)], col=AXIS, w=0.8)
        k.teks(x0 + j * lw + 3, 120, th, size=9, color=INK2)
    k.teks(x0 + 24.5 * lw, 52, "tidak dipakai", size=8.5, color=MUTED, anchor="m")
    k.teks(x0, 52, "Des 2009", size=8.5, color=MUTED)
    # panah tahun sebelumnya
    xa, xb = x0 + 0.5 * lw, x0 + 12.5 * lw
    k.garis([(xa, 132), (xa, 140), (xb, 140), (xb, 132)], col=AMBER_D, w=1)
    k.teks((xa + xb) / 2, 152, "Des 2010 sudah memiliki Des 2009 sebagai bulan yang sama tahun sebelumnya",
           size=9.5, color=AMBER_D, anchor="m")
    k.kotak(16, 166, 330, 192, r=4, fill=AMBER_L)
    k.teks(24, 179, [("Validasi: ", "b"), ("hanya untuk memilih parameter", "r")], size=10, color=AMBER_D)
    k.kotak(346, 166, 664, 192, r=4, fill=BLUE_XL)
    k.teks(354, 179, [("Uji: ", "b"), ("hanya untuk menilai kinerja akhir", "r")], size=10, color=BLUE_D)

    k.garis([(16, 206), (664, 206)])
    k.judul(222, "2", [("Satu bulan evaluasi, misalnya Maret 2011", "b")])
    xt = 360
    k.garis([(40, 290), (640, 290)], col=AXIS, w=1.4)
    k.kotak(40, 252, xt - 4, 280, r=4, fill=PANEL)
    k.teks((40 + xt) / 2, 266, "semua keranjang sebelum t boleh dipakai", size=10, color=INK2, anchor="m")
    for x in (70, 120, 190, 250, 320):
        k.bulat(x, 290, 4, fill=MUTED)
    k.garis([(xt, 244), (xt, 300)], col=BLUE_D, w=1.6)
    k.teks(xt - 6, 312, [("t", "bi"), (" = 1 Maret 2011", "b")], size=10, color=BLUE_D, anchor="r")
    k.kotak(xt + 6, 252, 640, 280, r=4, fill=BLUE_XL)
    k.teks((xt + 640) / 2, 266, "bulan Maret", size=10, color=BLUE_D, anchor="m")
    k.bulat(410, 290, 6, fill=GREEN)
    k.teks(410, 312, [("target", "b")], size=10, color=GREEN_D, anchor="m")
    for x in (480, 560):
        k.bulat(x, 290, 4, outline=MUTED, w=1)
    k.teks(520, 312, "keranjang berikutnya tidak dinilai", size=9, color=MUTED, anchor="m")
    syarat = [("Pelanggan dievaluasi", "bertransaksi pada bulan itu dan punya ≥ 2 keranjang sebelum t"),
              ("Target", "keranjang pertama pelanggan pada bulan tersebut"),
              ("Tanpa kebocoran", "tetangga, katalog, nama produk, dan aktivitas label dari data sebelum t")]
    for j, (a, b) in enumerate(syarat):
        xa = 16 + j * 218
        k.kotak(xa, 328, xa + 206, 398, r=6, fill=GREEN_L if j == 1 else PANEL)
        k.teks(xa + 10, 344, [(a, "b")], size=10, color=GREEN_D if j == 1 else INK)
        k.paragraf(xa + 10, 362, b, size=9.5, maks=186, color=GREEN_D if j == 1 else INK2)
    return k


# ======================================================================
def pelabelan():
    k = Kanvas()
    k.judul(18, "1", [("Dua sumber label", "b")])
    k.kotak(16, 34, 250, 166, r=6, fill=BLUE_XL, outline=BLUE, w=1.2)
    k.teks(28, 50, [("LLM (sumber utama)", "b")], size=11, color=BLUE_D)
    for j, b in enumerate(["instruksi sistem zero-shot, tanpa contoh", "≤ 40 produk per permintaan, format JSON",
                           "keluaran dibatasi skema JSON", "setiap produk dilabeli sekali, lalu disimpan",
                           "tidak menerima data transaksi"]):
        k.teks(28, 70 + j * 19, "• " + b, size=9.5, color=INK2, maks=214)
    k.kotak(16, 176, 250, 270, r=6, fill=PANEL)
    k.teks(28, 192, [("Aturan kata kunci (pembanding)", "b")], size=11)
    for j, b in enumerate(["11 pola, misalnya CHRISTMAS, SANTA → Natal", "HOT WATER BOTTLE → musim dingin",
                           "semua label berkekuatan 1"]):
        k.teks(28, 212 + j * 19, "• " + b, size=9.5, color=INK2, maks=214)
    k.panah([(254, 150), (272, 150)])

    k.judul(18, "2", [("Matriks label ", "b"), ("W", "bi"), (" (contoh ilustrasi)", "b")], x=276)
    k.kotak(276, 34, 664, 54, r=3, fill=BLUE_D)
    for x, nm in ((284, "Nama produk"), (500, "LLM"), (590, "Kata kunci")):
        k.teks(x, 44, [(nm, "b")], size=9.5, color="white")
    data = [("PAPER CHAIN KIT 50'S CHRISTMAS", ("Natal", "1"), ("Natal", "1")),
            ("HOT WATER BOTTLE TEA AND SYMPATHY", ("M. dingin", "1"), ("M. dingin", "1")),
            ("RED WOOLLY HOTTIE WHITE HEART", ("M. dingin", "0,75"), None),
            ("SET OF 3 HEART COOKIE CUTTERS", ("Valentine", "0,5"), None),
            ("JUMBO BAG PINK POLKADOT", None, None)]
    for j, (nm, llm, kk) in enumerate(data):
        y = 70 + j * 32
        if j:
            k.garis([(276, y - 16), (664, y - 16)], w=0.6)
        k.teks(284, y, nm, size=9, color=INK, maks=206)
        for x, isi, col in ((500, llm, BLUE), (590, kk, MUTED)):
            if isi:
                k.chip(x, y, [(isi[0] + " ", "r"), (isi[1], "b")], size=8.5, fill=BLUE_L if col == BLUE else PANEL,
                       color=BLUE_D if col == BLUE else INK2, h=15, pad=5)
            else:
                k.teks(x + 4, y, "sepanjang tahun" if x == 500 else "–", size=8.5, color=MUTED)
    k.kotak(276, 226, 664, 270, r=5, fill=GREEN_L)
    k.paragraf(286, 242, "Baris 3 dan 4: LLM menangkap produk musiman yang tidak memuat kata kunci, sehingga "
               "terlewat oleh aturan.", size=9.5, maks=368, color=GREEN_D)

    k.garis([(16, 284), (664, 284)])
    k.judul(302, "3", [("Skala kekuatan label LLM dan satu aturan penting", "b")])
    skala = [("1", "disebut eksplisit", "CHRISTMAS TREE"), ("0,75", "berkaitan kuat", "HOT WATER BOTTLE"),
             ("0,5", "masih masuk akal", "HEART COOKIE CUTTER")]
    for j, (v, a, c) in enumerate(skala):
        x0 = 16 + j * 136
        k.kotak(x0, 320, x0 + 128, 396, r=6, fill=BLUE_XL)
        k.teks(x0 + 64, 340, [(v, "b")], size=15, color=BLUE_D, anchor="m")
        k.teks(x0 + 64, 362, a, size=9.5, color=INK2, anchor="m")
        k.teks(x0 + 64, 380, c, size=8, color=MUTED, anchor="m", maks=118)
    k.kotak(428, 320, 664, 396, r=6, fill=AMBER_L)
    k.teks(440, 338, [("Acara mengalahkan musim", "b")], size=10.5, color=AMBER_D)
    k.paragraf(440, 358, "Jika produk punya label acara, label musimnya tidak dipakai. Produk Natal tidak "
               "dianggap cocok untuk seluruh musim dingin.", size=9.5, maks=214, color=AMBER_D)
    return k


# ======================================================================
def kualitas_label():
    k = Kanvas()
    k.kotak(16, 12, 664, 40, r=6, fill=AMBER_L)
    k.teks(28, 26, [("Label LLM dipakai apa adanya, tanpa koreksi manual. ", "b"),
                    ("Pemeriksaan hanya menilai, tidak mengubah label.", "r")], size=10.5, color=AMBER_D, maks=624)
    kartu = [(16, "1", "Kesepakatan sumber"), (238, "2", "Kesesuaian dengan pembelian"),
             (460, "3", "Manfaat bagi rekomendasi")]
    for x0, no, judul in kartu:
        k.kotak(x0, 52, x0 + 204, 398, r=8, fill=PANEL)
        k.lencana(x0 + 18, 72, no, r=9)
        k.teks(x0 + 34, 72, [(judul, "b")], size=11, maks=164)
    # kartu 1
    x0 = 16
    k.teks(x0 + 102, 98, "LLM vs kata kunci, seluruh katalog", size=9, color=MUTED, anchor="m")
    sel = [["sepakat", "beda"], ["beda", "sepakat"]]
    for r in range(2):
        for c in range(2):
            sama = r == c
            k.sel(x0 + 52 + c * 64, 112 + r * 44, x0 + 112 + c * 64, 152 + r * 44, sel[r][c], size=9.5,
                  fill=GREEN_L if sama else CORAL_L, color=GREEN_D if sama else CORAL_D, outline=None, r=4)
    k.teks(x0 + 46, 132, "musiman", size=8.5, color=INK2, anchor="r")
    k.teks(x0 + 46, 176, "tidak", size=8.5, color=INK2, anchor="r")
    k.teks(x0 + 114, 108 - 2, "", size=8)
    k.kotak(x0 + 12, 214, x0 + 192, 246, r=5, fill="white", outline=GRID)
    k.teks(x0 + 102, 230, [("tabel silang + Cohen's ", "r"), ("κ", "bi")], size=10.5, color=BLUE_D, anchor="m")
    k.paragraf(x0 + 12, 268, "Menunjukkan seberapa sering kedua sumber memberi keputusan musiman yang sama, "
               "setelah memperhitungkan kebetulan.", size=10.5, maks=180)
    # kartu 2
    x0 = 238
    k.teks(x0 + 102, 98, [("puncak lift produk ", "r"), ("L", "i"), ("i", "_i"), ("*", "^r"), (" = max", "r"),
                          ("q", "_i"), (" ", "r"), ("L", "i"), ("i", "_i"), ("(q)", "r")], size=9.5, color=INK2,
           anchor="m")
    grup = [("LLM saja", 3.1, BLUE), ("keduanya", 3.6, BLUE), ("kata kunci saja", 2.2, MUTED),
            ("tidak keduanya", 1.3, MUTED)]
    bx0, by1 = x0 + 20, 220
    k.garis([(bx0, by1), (x0 + 192, by1)], col=AXIS, w=1)
    y2 = by1 - 2 * 26
    k.garis([(bx0, y2), (x0 + 192, y2)], col=CORAL, w=0.9, putus=True)
    k.teks(x0 + 192, y2 - 7, "L* = 2", size=8.5, color=CORAL_D, anchor="r")
    for j, (nm, v, col) in enumerate(grup):
        xa = bx0 + 6 + j * 42
        k.kotak(xa, by1 - v * 26, xa + 28, by1, r=2, fill=col)
        for b_, baris in enumerate(nm.split(" ", 1)):
            k.teks(xa + 14, by1 + 10 + b_ * 10, baris, size=7.5, color=INK2, anchor="m")
    k.teks(x0 + 102, 254, "median L* per kelompok (ilustrasi)", size=8.5, color=MUTED, anchor="m")
    k.paragraf(x0 + 12, 276, "Riwayat sebelum 1 Nov 2011, produk dengan rentang jual ≥ 12 bulan. Jika produk "
               "yang hanya diberi tag oleh LLM tetap berpuncak tinggi, LLM menemukan produk musiman yang terlewat.",
               size=10, maks=180)
    # kartu 3
    x0 = 460
    k.sel(x0 + 30, 100, x0 + 174, 128, [("Musiman (label LLM)", "b")], size=10, fill=BLUE_XL, color=BLUE_D,
          outline=BLUE)
    for j in range(3):
        k.panah([(x0 + 102, 129), (x0 + 38 + j * 64, 149)], col=MUTED, w=0.8, kepala=3.5)
    for j, nm in enumerate(["Kata kunci", "Tanpa label", "Label acak"]):
        xa = x0 + 8 + j * 64
        k.sel(xa, 150, xa + 60, 172, nm, size=8.5, fill="white", color=INK2)
    k.teks(x0 + 102, 196, "lebih baik daripada ketiganya?", size=9.5, color=BLUE_D, anchor="m")
    k.kotak(x0 + 12, 214, x0 + 192, 246, r=5, fill="white", outline=GRID)
    k.teks(x0 + 102, 230, "dinilai pada tahap uji", size=10, color=INK2, anchor="m")
    k.paragraf(x0 + 12, 268, "Jika metode berlabel LLM lebih baik daripada ketiga varian, label LLM memberi "
               "manfaat nyata. Hasilnya tidak memengaruhi pemilihan parameter.", size=10.5, maks=180)
    return k


# ======================================================================
def aktivitas_label():
    k = Kanvas()
    k.judul(18, "1", [("Lift bulanan tag Natal dari riwayat (ilustrasi)", "b")], maks=310)
    lift = [0.30, 0.25, 0.30, 0.35, 0.45, 0.60, 0.90, 1.40, 2.10, 2.67, 2.40, 1.10]
    bx0, bx1, by1, sk = 30, 330, 160, 42
    k.garis([(bx0, by1), (bx1, by1)], col=AXIS, w=1)
    y1 = by1 - 1 * sk
    k.garis([(bx0, y1), (bx1, y1)], col=MUTED, w=0.8, putus=True)
    k.teks(bx0 - 4, y1, "1", size=8.5, color=MUTED, anchor="r")
    bw = (bx1 - bx0) / 12
    for j, v in enumerate(lift):
        xa = bx0 + j * bw + 3
        k.kotak(xa, by1 - v * sk, xa + bw - 6, by1, r=1.5, fill=BLUE if v > 1 else BLUE_L)
        k.teks(xa + (bw - 6) / 2, by1 + 9, "JFMAMJJASOND"[j], size=8.5, color=MUTED, anchor="m")
    k.teks(bx0 + 9.5 * bw, by1 - 2.67 * sk - 8, "2,67", size=9, color=BLUE_D, anchor="m")
    k.kotak(16, 180, 330, 236, r=5, fill=PANEL)
    k.teks(26, 196, [("L", "i"), ("ℓ", "_i"), ("(q) = (n", "r"), ("q,ℓ", "_i"), (" + βπ", "r"), ("ℓ", "_i"),
                     (") / ((N", "r"), ("q", "_i"), (" + β) π", "r"), ("ℓ", "_i"), (")", "r")], size=10.5)
    k.teks(26, 214, "β = 100 menyusutkan bulan berdata sedikit ke arah 1", size=9, color=INK2)
    k.teks(26, 228, "tag dengan bukti < 20 kemunculan diberi lift 1", size=9, color=INK2)

    k.garis([(344, 12), (344, 236)])
    k.judul(18, "2", [("Ubah ke rentang −1 sampai 1: ", "b"), ("tanh(ln ", "bi"), ("L", "bi"), (")", "bi")], x=356)
    cx0, cx1, cy0, cy1 = 384, 650, 44, 208
    k.garis([(cx0, (cy0 + cy1) / 2), (cx1, (cy0 + cy1) / 2)], col=AXIS, w=1)
    k.garis([(cx0, cy0), (cx0, cy1)], col=AXIS, w=1)

    def px(L):
        return cx0 + (math.log(L) - math.log(0.25)) / (math.log(4) - math.log(0.25)) * (cx1 - cx0)

    def py(v):
        return (cy0 + cy1) / 2 - v * (cy1 - cy0) / 2 * 0.9
    pts = []
    for s in range(81):
        L = 0.25 * (16 ** (s / 80))
        pts.append((px(L), py(math.tanh(math.log(L)))))
    k.garis(pts, col=BLUE, w=1.6)
    for L, lab, dx, dy in ((0.5, "L = 0,5 → −0,6", 6, 11), (1, "L = 1 → 0", 8, 10), (2, "L = 2 → 0,6", -6, -12)):
        x, y = px(L), py(math.tanh(math.log(L)))
        k.bulat(x, y, 3.5, fill=BLUE_D)
        k.teks(x + dx, y + dy, lab, size=8.5, color=BLUE_D, anchor="r" if dx < 0 else "l")
    for v, lab in ((1, "1"), (-1, "−1")):
        k.teks(cx0 - 4, py(v), lab, size=8.5, color=MUTED, anchor="r")
    k.teks(cx1, (cy0 + cy1) / 2 + 12, "L (skala log)", size=8.5, color=MUTED, anchor="r")
    k.teks(cx0 + 6, cy0 + 4, "sedang musim → positif", size=8.5, color=GREEN_D)
    k.teks(cx1, cy1 - 2, "di luar musim → negatif", size=8.5, color=CORAL_D, anchor="r")

    k.garis([(16, 250), (664, 250)])
    k.judul(266, "3", [("Relevansi produk ", "b"), ("r", "bi"), ("i", "_bi"), ("(t)", "b"), (" dan peran ", "b"),
                       ("ν", "bi")])
    k.kotak(16, 282, 330, 398, r=6, fill=BLUE_XL)
    k.teks(28, 300, [("r", "i"), ("i", "_i"), ("(t) = Σ W", "r"), ("i,ℓ", "_i"), (" tanh(ln L", "r"), ("ℓ", "_i"),
                     ("(q", "r"), ("t", "_i"), (")) / max(ν, Σ W", "r"), ("i,ℓ", "_i"), (")", "r")], size=10,
           color=BLUE_D, maks=294)
    contoh = [("PAPER CHAIN KIT, Oktober", "+0,75"), ("PAPER CHAIN KIT, Juni (L = 0,6)", "−0,47"),
              ("produk tanpa tag", "0")]
    for j, (a, b) in enumerate(contoh):
        y = 326 + j * 22
        k.teks(28, y, a, size=9.5, color=INK2)
        k.teks(318, y, [(b, "b")], size=10, color=GREEN_D if b.startswith("+") else (CORAL_D if b.startswith("−")
                                                                                       else INK2), anchor="r")
    k.kotak(346, 282, 664, 398, r=6, fill=PANEL)
    k.teks(358, 300, [("Tag tunggal berkekuatan 0,5 pada bulan puncak", "b")], size=10, maks=294)
    for j, (a, b, c) in enumerate([("ν = 0", "rata-rata berbobot", "+0,75 (sama dengan tag 1)"),
                                   ("ν = 1", "sebanding kekuatan", "+0,38 (setengah efek)")]):
        y = 326 + j * 26
        k.chip(358, y, [(a, "bi")], size=9.5, fill=BLUE_L, color=BLUE_D, h=17)
        k.teks(410, y, b, size=9.5, color=INK2)
        k.teks(652, y, [(c, "b")], size=9.5, color=BLUE_D, anchor="r")
    k.teks(358, 382, "nilai ν untuk label LLM dipilih pada validasi", size=9, color=MUTED)
    return k


# ======================================================================
def kernel_tahunan():
    k = Kanvas()
    t = date(2011, 11, 1)
    ref = date(2011, 11, 16)
    anchors = [date(2010, 11, 16), date(2009, 11, 16)]
    tgl = [date(2009, 12, 3), date(2010, 3, 10), date(2010, 6, 15), date(2010, 10, 28), date(2010, 11, 20),
           date(2011, 2, 8), date(2011, 5, 12), date(2011, 8, 19), date(2011, 10, 5)]
    n, m, rb, rg, sig, lam = len(tgl), 3, 0.9, 0.7, 30.0, 0.5
    ukuran = [3, 3, 3]
    grup = [0, 0, 0, 1, 1, 1, 2, 2, 2]
    d = [rb ** (n - 1 - b) * rg ** (m - 1 - grup[b]) / (ukuran[grup[b]] * m) for b in range(n)]
    c = [max(math.exp(-((x - a).days) ** 2 / (2 * sig ** 2)) for a in anchors + [date(2008, 11, 16)]) for x in tgl]
    D, Su = sum(d), sum(c)
    lu = lam * min(1, Su)
    w = [(1 - lu) * db + lu * D * cb / Su for db, cb in zip(d, c)]

    k.judul(16, "", [("Contoh satu pelanggan: rekomendasi November 2011 (", "b"), ("t", "bi"), (" + ", "b"),
                     ("h", "bi"), (" = 16 Nov 2011)", "b")])
    k.bulat(24, 16, 8, fill="white")
    x0, x1 = 40, 650
    awal, akhir = date(2009, 8, 1), date(2011, 11, 25)
    span = (akhir - awal).days

    def X(dt):
        return x0 + (dt - awal).days / span * (x1 - x0)
    by1 = 196
    # kernel
    for a in anchors:
        pts = []
        for s in range(-90, 91, 3):
            xx = X(a) + s / span * (x1 - x0)
            pts.append((xx, 70 - math.exp(-s * s / (2 * sig * sig)) * 34))
        k.garis(pts, col=BLUE, w=1.2)
        k.garis([(X(a), 34), (X(a), by1)], col=BLUE, w=0.7, putus=True)
    k.teks(X(anchors[0]), 30, [("a", "bi"), ("1", "_i"), (" = 16 Nov 2010", "r")], size=8.5, color=BLUE_D, anchor="m")
    k.teks(X(anchors[1]) + 4, 30, [("a", "bi"), ("2", "_i"), (" = 16 Nov 2009", "r")], size=8.5, color=BLUE_D)
    k.teks(X(t) - 8, 50, [("kernel ", "r"), ("c", "i"), ("b", "_i"), (", σ = 30 hari", "r")], size=8.5, color=BLUE, anchor="r")
    # kelompok
    for g in range(3):
        xa = X(tgl[3 * g]) - 10
        xb = X(tgl[3 * g + 2]) + 10
        k.kotak(xa, 82, xb, 96, r=3, fill=PANEL)
        k.teks((xa + xb) / 2, 89, f"kelompok {g + 1}", size=8, color=MUTED, anchor="m")
    # batang
    sk = 520
    k.garis([(x0, by1), (x1, by1)], col=AXIS, w=1)
    for b in range(n):
        x = X(tgl[b])
        k.kotak(x - 9, by1 - d[b] * sk, x - 1, by1, r=1, fill="#BDBCB5")
        k.kotak(x + 1, by1 - w[b] * sk, x + 9, by1, r=1, fill=BLUE_D)
        if c[b] > 0.05:
            kiri = b == 3
            k.teks(x + (-4 if kiri else 4), by1 - max(d[b], w[b]) * sk - 8, f"c = {koma(c[b])}", size=8,
                   color=BLUE, anchor="r" if kiri else "l")
    k.garis([(X(t), 26), (X(t), by1 + 4)], col=CORAL, w=1.2)
    k.teks(X(t) - 3, 210, [("t", "bi")], size=9, color=CORAL_D, anchor="r")
    for th in (2010, 2011):
        xx = X(date(th, 1, 1))
        k.garis([(xx, by1), (xx, by1 + 5)], col=AXIS, w=0.8)
        k.teks(xx + 3, by1 + 10, str(th), size=8.5, color=MUTED)
    k.kotak(40, 220, 52, 230, r=1, fill="#BDBCB5")
    k.teks(56, 225, [("bobot dasar ", "r"), ("d", "i"), ("b", "_i")], size=9, color=INK2)
    k.kotak(150, 220, 162, 230, r=1, fill=BLUE_D)
    k.teks(166, 225, [("bobot akhir ", "r"), ("w", "i"), ("b", "_i"), (f" (λ = 0,5)", "r")], size=9, color=INK2)
    k.teks(650, 225, [(f"Σd = Σw = {koma(D, 3)}", "b")], size=9, color=BLUE_D, anchor="r")

    k.garis([(16, 244), (664, 244)])
    kartu = [
        ("a. Bobot dasar", [("d", "bi"), ("b", "_i"), (" = r", "r"), ("b", "_i"), ("n−1−b", "^r"), (" r", "r"),
                            ("g", "_i"), ("m−1−j", "^r"), (" / (|G", "r"), ("j", "_i"), ("| g)", "r")],
         "Keranjang dan kelompok yang lebih baru mendapat bobot lebih besar. Dipakai semua varian."),
        ("b. Kernel tahunan", [("c", "bi"), ("b", "_i"), (" = max", "r"), ("y", "_i"), (" exp(−(τ", "r"), ("b", "_i"),
                               (" − a", "r"), ("y", "_i"), (")²/2σ²)", "r")],
         "Keranjang di sekitar tanggal yang sama 1–3 tahun lalu bernilai mendekati 1, bulan lalu hampir 0."),
        ("Bobot akhir", [("w", "bi"), ("b", "_i"), (" = (1−λ", "r"), ("u", "_i"), (")d", "r"), ("b", "_i"),
                         (" + λ", "r"), ("u", "_i"), (" D", "r"), ("u", "_i"), (" c", "r"), ("b", "_i"), (" / S", "r"),
                         ("u", "_i")],
         "Jumlah bobot tetap, hanya pembagiannya berubah. λ = 0 berarti TIFU-KNN dasar."),
    ]
    for j, (judul, rumus, ket) in enumerate(kartu):
        xa = 16 + j * 218
        k.kotak(xa, 256, xa + 206, 400, r=6, fill=AMBER_L if j == 2 else PANEL)
        k.teks(xa + 10, 272, [(judul, "b")], size=10.5, color=AMBER_D if j == 2 else INK)
        k.kotak(xa + 10, 284, xa + 196, 310, r=4, fill="white", outline=GRID)
        k.teks(xa + 103, 297, rumus, size=10, color=BLUE_D, anchor="m", maks=180)
        k.paragraf(xa + 10, 328, ket, size=10.5, maks=184, color=AMBER_D if j == 2 else INK2)
    return k


# ======================================================================
def faktor_tetangga():
    k = Kanvas()
    k.judul(18, "c", [("Faktor musiman produk (γ = 0,5)", "b")])
    prod = [("Lilin", 0.30, 0.0), ("Hiasan Natal", 0.10, 0.6), ("Kipas tangan", 0.20, -0.9), ("Gelas", 0.25, 0.0)]
    M = sum(p for _, p, _ in prod)
    raw = [p * (1 + 0.5 * r) for _, p, r in prod]
    Mt = sum(raw)
    baru = [v * M / Mt for v in raw]
    sk = 340
    for j, ((nm, p, r), pb) in enumerate(zip(prod, baru)):
        y = 50 + j * 36
        k.teks(16, y + 2, nm, size=10, color=INK2)
        col = GREEN_D if r > 0 else (CORAL_D if r < 0 else MUTED)
        k.teks(16, y + 15, [("r = ", "r"), (koma(r, 1) if r else "0", "b")], size=8.5, color=col)
        k.kotak(96, y - 6, 96 + p * sk, y + 2, r=1.5, fill="#BDBCB5")
        k.kotak(96, y + 4, 96 + pb * sk, y + 12, r=1.5, fill=BLUE_D)
        k.teks(96 + max(p, pb) * sk + 5, y + 3, f"{koma(p)} → {koma(pb, 3)}", size=8.5, color=INK2)
    k.kotak(96, 196, 106, 204, r=1, fill="#BDBCB5")
    k.teks(110, 200, [("p", "i"), ("u,i", "_i")], size=9, color=INK2)
    k.kotak(150, 196, 160, 204, r=1, fill=BLUE_D)
    k.teks(164, 200, [("p̃", "i"), ("u,i", "_i")], size=9, color=INK2)
    k.teks(320, 200, [(f"jumlah tetap {koma(M)}", "b")], size=9, color=BLUE_D, anchor="r")
    k.teks(16, 220, "dikali (1 + γr), lalu diskalakan ulang agar jumlah profil sama", size=9, color=MUTED)

    k.garis([(338, 12), (338, 230)])
    k.judul(18, "d", [("Tetangga dicari dari profil musiman", "b")], x=350)
    cx, cy = 470, 122
    k.bulat(cx, cy, 58, fill=BLUE_XL, outline=BLUE, w=1)
    titik = [(430, 90), (500, 84), (512, 140), (446, 158), (482, 172), (395, 60), (560, 70), (575, 180),
             (395, 190), (540, 110), (590, 130)]
    for j, (x, y) in enumerate(titik):
        dalam = math.hypot(x - cx, y - cy) < 58
        k.bulat(x, y, 5, fill=BLUE if dalam else "#C9C8C0")
    k.bulat(cx, cy, 7, fill=CORAL)
    k.teks(cx, cy + 15, [("u", "bi")], size=10, color=CORAL_D, anchor="m")
    k.teks(612, 96, [("k", "bi"), (" tetangga", "r")], size=9.5, color=BLUE_D)
    k.teks(612, 110, "terdekat", size=9.5, color=BLUE_D)
    k.teks(352, 214, "Euclidean atau cosine (peka bobot); Jaccard hanya pembanding", size=8.5, color=MUTED,
           maks=310)

    k.garis([(16, 236), (664, 236)])
    k.teks(16, 254, [("Penggabungan skor: ", "b"), ("R", "bi"), ("u", "_bi"), (" = α ", "r"), ("p", "bi"),
                     ("u", "_i"), ("skor", "^r"), (" + (1 − α)/|N", "r"), ("u", "_i"), ("| Σ ", "r"), ("p", "bi"),
                     ("v", "_i"), ("skor", "^r"), (",   N", "r"), ("u", "_i"), (" = kNN(", "r"), ("p", "bi"),
                     ("u", "_i"), ("cari", "^r"), (")", "r")], size=10.5, maks=640)
    kol = [(16, 160, "Varian"), (160, 290, "profil cari"), (290, 420, "profil skor"), (420, 664, "informasi musim")]
    k.kotak(16, 268, 664, 286, r=3, fill=BLUE_D)
    for a, b, nm in kol:
        k.teks(a + 8, 277, [(nm, "b")], size=9.5, color="white")
    rows = [("Metode utama", "musiman", "musiman", "profil dan tetangga"),
            ("Profil saja", "dasar", "musiman", "hanya profil skor"),
            ("Tetangga saja", "musiman", "dasar", "hanya pencarian tetangga"),
            ("Pengurutan ulang", "dasar", "dasar", "skor akhir: R' = R(1 + γr)")]
    for j, isi in enumerate(rows):
        y = 298 + j * 25
        if j == 0:
            k.kotak(16, y - 11, 664, y + 11, r=3, fill=BLUE_XL)
        for (a, b, _), v in zip(kol, isi):
            if v in ("musiman", "dasar"):
                k.chip(a + 8, y, v, size=9, fill=BLUE_L if v == "musiman" else PANEL,
                       color=BLUE_D if v == "musiman" else INK2, h=15, pad=5)
            else:
                k.teks(a + 8, y, [(v, "b" if a == 16 else "r")], size=9.5, color=INK if a == 16 else INK2)
    return k


# ======================================================================
def skenario():
    k = Kanvas()
    k.kotak(170, 10, 510, 52, r=8, fill=BLUE_D)
    k.teks(340, 24, [("Metode usulan: Musiman (label LLM)", "b")], size=12, color="white", anchor="m")
    k.teks(340, 41, "kernel tahunan + faktor produk pada profil dan tetangga", size=9.5, color="white", anchor="m")
    grup = [
        ("Pembanding", "Apakah usulan mengalahkan metode lain?", BLUE,
         ["Populer", "Populer tahunan", "Frekuensi pribadi", "TIFU-KNN dasar", "TIFU-KNN metode tetangga lain"]),
        ("Ablasi komponen", "Komponen mana yang memberi manfaat?", GREEN,
         ["Tahunan saja (γ = 0)", "Faktor produk saja (λ = 0)", "Musiman (kata kunci)", "Musiman (tanpa label)",
          "Kalender bulanan"]),
        ("Ablasi tahap", "Di tahap mana informasi musim paling berguna?", AMBER,
         ["Profil saja", "Tetangga saja", "Pengurutan ulang"]),
        ("Kontrol", "Apakah peningkatan benar dari kecocokan musim?", CORAL,
         ["Plasebo: kernel dan aktivitas digeser 6 bulan", "Label acak: label ditukar antarproduk"]),
    ]
    pos = [(16, 70), (346, 70), (16, 238), (346, 238)]
    pucat = {BLUE: BLUE_XL, GREEN: GREEN_L, AMBER: AMBER_L, CORAL: CORAL_L}
    tua = {BLUE: BLUE_D, GREEN: GREEN_D, AMBER: AMBER_D, CORAL: CORAL_D}
    for (nm, tanya, col, isi), (x0, y0) in zip(grup, pos):
        y1 = y0 + (156 if y0 == 70 else 104)
        k.kotak(x0, y0, x0 + 318, y1, r=8, fill=pucat[col])
        k.teks(x0 + 12, y0 + 16, [(nm, "b"), (f"  ({len(isi)} varian)", "r")], size=11.5, color=tua[col])
        k.teks(x0 + 12, y0 + 33, tanya, size=9.5, color=tua[col], maks=294)
        for j, v in enumerate(isi):
            y = y0 + 54 + j * 21
            k.bulat(x0 + 18, y, 3, fill=col)
            k.teks(x0 + 28, y, v, size=10, color=INK2, maks=280)
    for x in (175, 505):
        k.panah([(340 if x == 175 else 340, 53), (x, 69)], col=MUTED, w=0.9)
    k.kotak(16, 352, 664, 400, r=6, fill=PANEL)
    k.teks(28, 367, [("Semua varian ", "b"), ("dijalankan pada pelanggan, katalog, dan target yang sama.", "r")],
           size=10, color=INK2, maks=624)
    k.teks(28, 386, [("Varian kontrol ", "b"), ("memakai parameter metode usulan tanpa penyetelan ulang.", "r")],
           size=10, color=INK2, maks=624)
    return k


# ======================================================================
def validasi():
    k = Kanvas()
    tahap = [
        ("Tahap 1a", "bobot riwayat TIFU-KNN dasar (Euclidean)", "756 kombinasi",
         ["m: 3; 7", "r_b: 0,7; 0,9; 1", "r_g: 0,5; 0,7; 0,9", "k: 5 … 200 (7 nilai)", "α: 0,1 … 0,9 (6 nilai)"]),
        ("Tahap 1b", "metode pencarian tetangga", "126 kombinasi",
         ["Euclidean; cosine; Jaccard", "k dan α dipilih ulang", "dasar = terbaik Euclidean/cosine",
          "dua lainnya = pembanding"]),
        ("Tahap 2", "parameter musiman setiap varian", "per varian",
         ["λ: 0; 0,1; 0,25; 0,5", "σ: 15; 30; 45 hari", "γ: 0 … 0,9", "ν: 0; 1 (label LLM)"]),
    ]
    for j, (nm, ket, jml, isi) in enumerate(tahap):
        x0 = 16 + j * 222
        k.kotak(x0, 12, x0 + 204, 214, r=8, fill=AMBER_L if j == 2 else PANEL,
                outline=AMBER if j == 2 else None, w=1.2)
        k.teks(x0 + 12, 30, [(nm, "b")], size=12, color=AMBER_D if j == 2 else INK)
        k.chip(x0 + 192 - k.lebar([(jml, "b")], 9) - 14, 30, [(jml, "b")], size=9, fill=BLUE_L, color=BLUE_D, h=16)
        k.teks(x0 + 12, 50, ket, size=9.5, color=INK2, maks=180)
        for i, v in enumerate(isi):
            y = 76 + i * 26
            if v.startswith("r_"):
                v = [("r", "i"), (v[2], "_i"), (v[3:], "r")]
            k.sel(x0 + 12, y - 10, x0 + 192, y + 10, v, size=9.5, fill="white", color=INK2, anchor="l")
        if j < 2:
            k.panah([(x0 + 206, 112), (x0 + 220, 112)])
    k.garis([(16, 228), (664, 228)])
    k.teks(16, 246, [("Evaluasi pada tiga bulan validasi", "b")], size=11, maks=236)
    for j, b in enumerate(["Des 2010", "Jan 2011", "Feb 2011"]):
        k.chip(16 + j * 74, 270, [(b, "b")], size=9.5, fill=AMBER_L, color=AMBER_D, h=20, pad=8)
    k.panah([(240, 270), (258, 270)])
    kriteria = ["1. rata-rata NDCG@20 antarbulan", "2. jika sama: Recall@20", "3. jika masih sama: tambahan musim "
                                                                               "lebih kecil"]
    k.kotak(262, 244, 500, 300, r=6, fill=PANEL)
    for j, b in enumerate(kriteria):
        k.teks(272, 256 + j * 16, b, size=9.5, color=INK2, maks=222)
    k.panah([(504, 270), (522, 270)], col=AMBER_D, w=1.3)
    k.kotak(526, 244, 664, 300, r=6, fill=AMBER_D)
    k.gembok(546, 272, col="white", s=1.1)
    k.teks(560, 264, [("Parameter", "b")], size=10.5, color="white")
    k.teks(560, 280, [("dibekukan", "b")], size=10.5, color="white")
    k.kotak(16, 318, 330, 396, r=6, fill=GREEN_L)
    k.teks(28, 336, [("Nilai 0 selalu tersedia", "b")], size=10.5, color=GREEN_D)
    k.paragraf(28, 356, "Validasi boleh memilih tidak memakai informasi musim jika ternyata tidak membantu.",
               size=9.5, maks=290, color=GREEN_D)
    k.kotak(346, 318, 664, 396, r=6, fill=BLUE_XL)
    k.teks(358, 336, [("Lalu ke tahap uji", "b")], size=10.5, color=BLUE_D)
    k.paragraf(358, 356, "Parameter beku dipakai pada Maret–November 2011 dan tidak diubah lagi, sehingga data uji "
               "tidak memengaruhi pemilihan parameter.", size=9.5, maks=294, color=BLUE_D)
    return k


# ======================================================================
def uji():
    k = Kanvas()
    k.judul(18, "1", [("Uji bergulir per bulan dengan parameter beku", "b")])
    bln = ["Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov"]
    for j, b in enumerate(bln):
        x0 = 16 + j * 72.5
        k.kotak(x0, 34, x0 + 66, 62, r=5, fill=BLUE_XL, outline=BLUE, w=1)
        k.teks(x0 + 33, 48, [(b + " 2011", "b")], size=9.5, color=BLUE_D, anchor="m")
        k.kotak(x0, 68, x0 + 6 + j * 6.7, 74, r=2, fill="#BDBCB5")
    k.teks(16, 86, "riwayat bertambah setiap bulan, parameter tetap sama", size=9, color=MUTED)
    k.gembok(652, 82, s=0.9)

    k.garis([(16, 100), (664, 100)])
    k.judul(118, "2", [("Perhitungan metrik", "b")])
    langkah = [("per pelanggan", "Recall@K, NDCG@K"), ("rata-rata per bulan", "K = 5, 10, 20"),
               ("rata-rata antarbulan", "setiap bulan berbobot sama")]
    for j, (a, b) in enumerate(langkah):
        y0 = 134 + j * 44
        k.kotak(16, y0, 230, y0 + 34, r=5, fill=PANEL)
        k.teks(26, y0 + 12, [(a, "b")], size=10)
        k.teks(26, y0 + 25, b, size=9, color=INK2)
        if j < 2:
            k.panah([(123, y0 + 35), (123, y0 + 43)], col=MUTED, w=0.9, kepala=3)
    k.kotak(16, 270, 230, 300, r=5, fill=GREEN_L)
    k.paragraf(24, 282, "analisis tambahan: produk ulang dan baru, per bulan, subset musiman", size=8.5, maks=200,
               color=GREEN_D)

    k.garis([(244, 110), (244, 300)])
    k.judul(118, "3", [("Signifikan, setara, atau belum dapat disimpulkan?", "b")], x=256, maks=390)
    x0, x1 = 268, 660
    xz = (x0 + x1) / 2
    dl = 70
    k.kotak(xz - dl, 138, xz + dl, 270, r=0, fill=GREEN_L)
    k.garis([(xz, 136), (xz, 272)], col=INK2, w=1)
    for x, lab in ((xz - dl, "−Δ"), (xz + dl, "+Δ")):
        k.garis([(x, 136), (x, 272)], col=GREEN, w=0.8, putus=True)
        k.teks(x, 280, lab, size=9, color=GREEN_D, anchor="m")
    k.teks(xz, 280, "0", size=9, color=INK2, anchor="m")
    kasus = [(xz + 90, xz + 170, "selang tidak memuat 0", "berbeda (signifikan)", BLUE_D),
             (xz - 40, xz + 50, "selang di dalam ±Δ", "setara", GREEN_D),
             (xz - 55, xz + 120, "memuat 0, melewati Δ", "belum dapat disimpulkan", CORAL_D)]
    for j, (a, b, ket, hasil, col) in enumerate(kasus):
        y = 160 + j * 38
        k.garis([(a, y), (b, y)], col=col, w=1.6)
        for x in (a, b):
            k.garis([(x, y - 5), (x, y + 5)], col=col, w=1.6)
        k.bulat((a + b) / 2, y, 3, fill=col)
        k.teks(x0, y - 11, ket, size=8.5, color=MUTED)
        k.teks(x1, y - 11, [(hasil, "b")], size=9, color=col, anchor="r")
    k.teks(xz, 294, "Δ = 50% kenaikan usulan atas dasar pada validasi", size=8.5, color=GREEN_D, anchor="m")

    k.garis([(16, 312), (664, 312)])
    info = [("Keluarga utama", "U1–U5, misalnya usulan vs TIFU-KNN dasar"),
            ("Keluarga pendukung", "D1–D8, ablasi dan kontrol"),
            ("Prosedur", "uji acak 10.000 kali, bootstrap 2.000 kali, Holm per keluarga")]
    for j, (a, b) in enumerate(info):
        xa = 16 + j * 218
        k.kotak(xa, 324, xa + 206, 398, r=6, fill=BLUE_XL if j < 2 else PANEL)
        k.teks(xa + 10, 342, [(a, "b")], size=10, color=BLUE_D if j < 2 else INK)
        k.paragraf(xa + 10, 360, b, size=9.5, maks=186)
    return k


# ======================================================================
def dashboard():
    k = Kanvas()
    k.kotak(16, 12, 664, 400, r=8, fill="white", outline=AXIS, w=1.2)
    k.kotak(16, 12, 664, 32, r=8, fill="#EDEDE8")
    k.kotak(16, 24, 664, 32, r=0, fill="#EDEDE8")
    for j, col in enumerate(("#E0796B", "#E8C15A", "#86C27A")):
        k.bulat(30 + j * 12, 22, 3.5, fill=col)
    k.teks(340, 22, "Dashboard rekomendasi (Streamlit)", size=9, color=MUTED, anchor="m")
    # sidebar
    k.kotak(16, 32, 150, 400, r=0, fill=PANEL)
    k.teks(28, 50, [("Pilihan", "b")], size=10.5)
    for j, (lab, isi) in enumerate([("Bulan", "November 2011"), ("Pelanggan", "13085"),
                                    ("Metode", "Musiman (LLM)"), ("K", "20")]):
        y = 74 + j * 40
        k.teks(28, y, lab, size=9, color=MUTED)
        k.sel(28, y + 6, 138, y + 24, isi, size=9, fill="white", color=INK2, anchor="l")
    k.kotak(28, 248, 138, 270, r=4, fill=BLUE_D)
    k.teks(83, 259, [("Susun dengan LLM", "b")], size=8.5, color="white", anchor="m")
    k.teks(28, 290, "LLM hanya dipanggil", size=8, color=MUTED)
    k.teks(28, 302, "saat tombol ditekan", size=8, color=MUTED)
    # tab
    tab = ["Ringkasan", "Rekomendasi", "Tampilan LLM", "Bobot keranjang", "Pengaturan"]
    x = 162
    for j, nm in enumerate(tab):
        wd = k.lebar(nm, 9) + 16
        aktif = j == 1
        k.kotak(x, 40, x + wd, 58, r=4, fill=BLUE_D if aktif else PANEL)
        k.teks(x + 8, 49, [(nm, "b" if aktif else "r")], size=9, color="white" if aktif else INK2)
        x += wd + 5
    k.teks(162, 74, [("Keranjang aktual:", "b")], size=9.5)
    x = 260
    for nm in ("PAPER CHAIN KIT", "HOT WATER BOTTLE", "LILIN"):
        x = k.chip(x, 74, nm, size=8.5, fill=GREEN_L, color=GREEN_D, h=15, pad=5) + 4
    daftar = [("TIFU-KNN dasar", ["JUMBO BAG RED", "LILIN", "LUNCH BAG", "HOT WATER BOTTLE", "PAPER CHAIN KIT"],
               ["", "", "", "", ""]),
              ("Musiman (label LLM)", ["PAPER CHAIN KIT", "HOT WATER BOTTLE", "LILIN", "JUMBO BAG RED", "LUNCH BAG"],
               ["▲4", "▲2", "▲1", "▼3", "▼2"])]
    beli = {"PAPER CHAIN KIT", "HOT WATER BOTTLE", "LILIN"}
    for c, (judul, isi, gerak) in enumerate(daftar):
        x0 = 162 + c * 192
        k.kotak(x0, 88, x0 + 182, 238, r=6, fill=BLUE_XL if c else PANEL)
        k.teks(x0 + 10, 102, [(judul, "b")], size=9.5, color=BLUE_D if c else INK)
        for j, nm in enumerate(isi):
            y = 122 + j * 22
            ok = nm in beli
            k.teks(x0 + 10, y, str(j + 1), size=9, color=MUTED)
            k.sel(x0 + 22, y - 9, x0 + 140, y + 9, nm, size=8.5, fill=GREEN_L if ok else "white",
                  color=GREEN_D if ok else INK2, outline=None if ok else GRID, anchor="l")
            if gerak[j]:
                naik = gerak[j].startswith("▲")
                k.teks(x0 + 172, y, gerak[j].replace("▲", "+").replace("▼", "−"), size=8.5,
                       color=GREEN_D if naik else CORAL_D, anchor="r")
    # kontribusi
    k.teks(162, 256, [("Kontribusi skor produk teratas", "b")], size=9.5)
    k.kotak(162, 266, 162 + 220 * 0.35, 280, r=2, fill=BLUE_D)
    k.kotak(162 + 220 * 0.35, 266, 382, 280, r=2, fill=BLUE_L)
    k.teks(166, 273, "pribadi", size=8, color="white")
    k.teks(244, 273, "tetangga", size=8, color=BLUE_D)
    k.teks(162, 296, [("relevansi musiman ", "r"), ("r", "i"), ("i", "_i"), ("(t) = +0,75", "b")], size=9, color=INK2)
    # daftar halaman
    k.kotak(548, 88, 656, 392, r=6, fill=PANEL)
    k.teks(558, 104, [("5 halaman", "b")], size=10)
    hal = [("Ringkasan", "metrik, selisih, tren"), ("Rekomendasi", "dua daftar berdampingan"),
           ("Tampilan LLM", "urutan model vs LLM"), ("Bobot keranjang", "bobot d, c, dan w"),
           ("Pengaturan", "parameter validasi")]
    for j, (a, b) in enumerate(hal):
        y = 128 + j * 52
        k.lencana(566, y, str(j + 1), r=7, fill=BLUE if j == 1 else MUTED)
        k.teks(578, y, [(a, "b")], size=9, maks=74)
        k.paragraf(558, y + 16, b, size=8, maks=92)
    k.kotak(162, 314, 538, 392, r=6, fill=AMBER_L)
    k.teks(172, 330, [("Membaca hasil eksperimen yang tersimpan", "b")], size=10, color=AMBER_D)
    k.paragraf(172, 350, "Model tidak dijalankan ulang. Pengguna memilih bulan, pelanggan, metode, dan K untuk "
               "melihat perubahan peringkat akibat informasi musim.", size=9.5, maks=356, color=AMBER_D)
    return k


# ======================================================================
def llm_tampilan():
    k = Kanvas()
    langkah = [
        ("1", "Kandidat", ["30 produk teratas", "metode usulan", "peringkat 21–30 bisa", "naik ke Top-20"], PANEL),
        ("2", "Susun masukan", ["bulan target (tanpa tahun)", "5 keranjang terbaru", "bukti setiap kandidat",
                                "ID acak P01–P30"], PANEL),
        ("3", "LLM × 3", ["list-wise, recency-", "focused prompting", "urutan kandidat", "diacak tiap permintaan"],
         BLUE_XL),
        ("4", "Periksa keluaran", ["buang ID tidak sah", "dan ID ganda", "sah < 80% → tolak",
                                   "yang terlewat ditambah"], PANEL),
        ("5", "Gabung Borda", ["nilai = 31 − posisi", "dijumlah 3 permintaan", "seri → urutan model",
                               ""], PANEL),
    ]
    for j, (no, nm, isi, bg) in enumerate(langkah):
        x0 = 16 + j * 132
        k.kotak(x0, 12, x0 + 120, 160, r=8, fill=bg, outline=BLUE if bg == BLUE_XL else None, w=1.2)
        k.lencana(x0 + 16, 30, no, r=9)
        k.teks(x0 + 30, 30, [(nm, "b")], size=10.5, maks=86, color=BLUE_D if bg == BLUE_XL else INK)
        for i, b in enumerate(isi):
            k.teks(x0 + 10, 58 + i * 18, b, size=9, color=INK2, maks=104)
        if j < 4:
            k.panah([(x0 + 121, 86), (x0 + 131, 86)], kepala=3.5)
    k.panah([(76, 161), (76, 176)])
    k.kotak(16, 178, 420, 254, r=8, fill=GREEN_L)
    k.lencana(32, 196, "6", fill=GREEN, r=9)
    k.teks(46, 196, [("Tampilkan berdampingan dengan urutan model", "b")], size=10.5, color=GREEN_D, maks=362)
    k.paragraf(28, 218, "LLM memberi alasan ≤ 15 kata untuk 10 produk teratas. Jika ketiga permintaan gagal, "
               "dashboard memakai urutan model dan menandainya sebagai cadangan.", size=9.5, maks=384, color=GREEN_D)
    k.kotak(436, 178, 664, 254, r=8, fill=CORAL_L)
    k.teks(448, 196, [("Tidak dikirim ke LLM", "b")], size=10.5, color=CORAL_D)
    k.paragraf(448, 216, "skor dan peringkat model, ID pelanggan, nomor faktur, kode produk, tahun transaksi",
               size=9.5, maks=206, color=CORAL_D)

    k.garis([(16, 268), (664, 268)])
    k.teks(16, 286, [("Evaluasi tampilan LLM", "b"), ("   30 pelanggan acak × 9 bulan uji = 270 pasangan, 810 permintaan",
                                                    "r")], size=10.5, maks=640)
    urutan = [("Urutan metode usulan", "pembanding utama", BLUE_D), ("LLM gabungan 3 permintaan", "hasil Borda", BLUE),
              ("LLM permintaan pertama", "menilai manfaat bootstrapping", BLUE), ("TIFU-KNN dasar", "acuan", MUTED)]
    for j, (a, b, col) in enumerate(urutan):
        x0 = 16 + j * 164
        k.kotak(x0, 300, x0 + 154, 344, r=6, fill=PANEL)
        k.bulat(x0 + 14, 314, 4, fill=col)
        k.teks(x0 + 24, 314, [(a, "b")], size=9, maks=124)
        k.teks(x0 + 12, 332, b, size=8.5, color=INK2, maks=134)
    k.kotak(16, 354, 664, 398, r=6, fill=BLUE_XL)
    k.paragraf(28, 370, "Diukur: Recall@K, NDCG@K, uji acak + bootstrap + Holm terhadap urutan usulan, proporsi "
               "permintaan sah, ID tidak sah atau ganda, pemakaian cadangan, dan rata-rata Kendall τ posisi.", size=9.5,
               maks=624, color=BLUE_D)
    return k


# ======================================================================
def bahan_keras():
    k = Kanvas()
    # bahan
    k.kotak(16, 12, 330, 400, r=8, fill=BLUE_XL)
    k.teks(30, 32, [("3.2 Bahan: dataset Online Retail II", "b")], size=12, color=BLUE_D, maks=290)
    baris = [("Sumber", "UCI Machine Learning Repository"), ("Lisensi", "CC BY 4.0, boleh diolah dengan mencantumkan "
                                                                       "sumber"),
             ("Customer ID", "nomor anonim, tidak dikirim ke LLM"),
             ("Data ke LLM", "nama produk, nama bulan, ringkasan angka; tanpa informasi pribadi"),
             ("Layanan LLM", "ketentuan pemakaian data masukan diperiksa sebelum digunakan")]
    y = 60
    for a, b in baris:
        k.teks(30, y, [(a, "b")], size=11, color=BLUE_D)
        y = k.paragraf(30, y + 18, b, size=10.5, maks=286) + 16
    # perangkat keras
    x0 = 346
    k.kotak(x0, 12, 664, 400, r=8, fill=PANEL)
    k.teks(x0 + 14, 32, [("3.2.1 Perangkat keras", "b")], size=12)
    # ikon laptop
    lx, ly = x0 + 159, 96
    k.kotak(lx - 62, ly - 44, lx + 62, ly + 30, r=5, fill="#2B2B33")
    k.kotak(lx - 55, ly - 37, lx + 55, ly + 23, r=2, fill=BLUE)
    k.d.polygon([((lx - 80) * S, (ly + 32) * S), ((lx + 80) * S, (ly + 32) * S), ((lx + 70) * S, (ly + 42) * S),
                 ((lx - 70) * S, (ly + 42) * S)], fill="#55555F")
    k.teks(lx, ly - 7, [("CPU", "b")], size=14, color="white", anchor="m")
    spes = [("Laptop", "ASUS ROG Strix G513RC"), ("Prosesor", "AMD Ryzen 7 6800HS, 8 inti, 16 utas"),
            ("Memori", "16 GB"), ("Sistem operasi", "Windows 11")]
    for j, (a, b) in enumerate(spes):
        y = 162 + j * 26
        k.teks(x0 + 14, y, a, size=9.5, color=MUTED)
        k.teks(x0 + 110, y, [(b, "b")], size=10, maks=200)
    k.kotak(x0 + 12, 270, 652, 388, r=6, fill=GREEN_L)
    k.teks(x0 + 24, 288, [("Mengapa cukup CPU?", "b")], size=10.5, color=GREEN_D)
    k.paragraf(x0 + 24, 308, "TIFU-KNN tidak melatih jaringan saraf. LLM tidak dilatih, tetapi dipanggil melalui "
               "API untuk pelabelan dan penyusunan tampilan.", size=9.5, maks=282, color=GREEN_D)
    return k


# ======================================================================
def perangkat_lunak():
    k = Kanvas()
    k.kotak(16, 12, 664, 52, r=8, fill=BLUE_D)
    k.teks(30, 26, [("Python 3.11 · Jupyter · Google Colab", "b")], size=12, color="white")
    k.teks(30, 42, "seluruh tahapan dalam notebook yang dapat dijalankan ulang; versi setiap pustaka dicatat",
           size=9.5, color="white")
    tahap = [
        ("Data", BLUE, [("pandas", "2.3", "membersihkan transaksi, membentuk keranjang"),
                        ("openpyxl", "3.1", "membaca file Excel")]),
        ("Model dan statistik", GREEN, [("NumPy", "2.1", "bobot dan matriks"),
                                        ("SciPy", "1.16", "matriks jarang, jarak, uji statistik"),
                                        ("python-dateutil", "2.9", "tanggal Paskah")]),
        ("LLM", AMBER, [("requests", "2.32", "mengirim permintaan ke API LLM"),
                        ("API LLM", "–", "pelabelan produk dan penyusunan tampilan")]),
        ("Visualisasi dan naskah", CORAL, [("Matplotlib", "3.10", "grafik dan diagram alir"),
                                           ("Streamlit", "1.58", "dashboard"), ("Plotly", "6.5", "grafik interaktif"),
                                           ("Typst", "–", "menyusun naskah")]),
    ]
    pucat = {BLUE: BLUE_XL, GREEN: GREEN_L, AMBER: AMBER_L, CORAL: CORAL_L}
    tua = {BLUE: BLUE_D, GREEN: GREEN_D, AMBER: AMBER_D, CORAL: CORAL_D}
    for j, (nm, col, isi) in enumerate(tahap):
        x0 = 16 + j * 164
        k.kotak(x0, 66, x0 + 154, 400, r=8, fill=pucat[col])
        k.teks(x0 + 12, 84, [(nm, "b")], size=11, color=tua[col], maks=132)
        for i, (lib, ver, guna) in enumerate(isi):
            y0 = 100 + i * 74
            k.kotak(x0 + 8, y0, x0 + 146, y0 + 64, r=5, fill="white")
            k.teks(x0 + 16, y0 + 14, [(lib, "b")], size=10.5, maks=84)
            k.chip(x0 + 140, y0 + 14, ver, size=8.5, fill=pucat[col], color=tua[col], h=14, pad=5, anchor="m") \
                if False else k.teks(x0 + 138, y0 + 14, ver, size=9, color=tua[col], anchor="r")
            k.paragraf(x0 + 16, y0 + 33, guna, size=8.5, maks=122)
        if j < 3:
            k.panah([(x0 + 155, 230), (x0 + 163, 230)], kepala=3.2)
    return k


GAMBAR = {
    "34-alur-ringkas": alur_ringkas,
    "35-pembersihan": pembersihan,
    "36-keranjang": keranjang,
    "37-periode": periode,
    "38-pelabelan": pelabelan,
    "39-kualitas-label": kualitas_label,
    "40-aktivitas-label": aktivitas_label,
    "41-kernel-tahunan": kernel_tahunan,
    "42-faktor-tetangga": faktor_tetangga,
    "43-skenario": skenario,
    "44-validasi": validasi,
    "45-uji": uji,
    "46-dashboard": dashboard,
    "47-llm-tampilan": llm_tampilan,
    "48-bahan-keras": bahan_keras,
    "49-perangkat-lunak": perangkat_lunak,
}

if __name__ == "__main__":
    import os
    os.makedirs(OUT, exist_ok=True)
    for nama in sys.argv[2:] or list(GAMBAR):
        print(nama, GAMBAR[nama]().simpan(os.path.join(OUT, nama + ".png")))
