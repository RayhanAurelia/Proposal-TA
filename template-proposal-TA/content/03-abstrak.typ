// ============================================================
// WAJIB EDIT — Abstrak bahasa Indonesia dan Inggris (200–300 kata menurut pedoman ITS + kata kunci)
// ============================================================

#import "../template/lib.typ": *

// ABSTRAK BAHASA INDONESIA — EDIT DI SINI
// 200–300 kata, tanpa sitasi, tanpa singkatan yg belum didefin.
#let id = [
  _Next Basket Recommendation_ (NBR) memperkirakan sekumpulan produk yang akan dibeli pelanggan pada transaksi berikutnya. Metode _Temporal Item Frequency-based User-kNN_ (TIFU-KNN) memberi bobot riwayat belanja hanya berdasarkan urutan keranjang, sehingga pembelian pada musim yang sama tahun lalu mendapat bobot kecil, sedangkan penelitian sebelumnya menambahkan informasi musim dari _Large Language Model_ (LLM) hanya setelah skor dihitung. Penelitian ini akan memasukkan pembobotan musiman ke TIFU-KNN sebelum pencarian tetangga melalui dua komponen. Komponen pertama memindahkan sebagian bobot ke keranjang yang dibeli pada jendela waktu yang sama pada tahun-tahun sebelumnya. Komponen kedua memperbesar produk yang sedang musim dan memperkecil produk di luar musim pada profil pelanggan tanpa mengubah jumlah bobot profil. Label musim dan acara dihasilkan LLM satu kali untuk setiap produk, sedangkan waktu aktif label dipelajari dari riwayat transaksi. Pengujian menggunakan dataset Online Retail II dengan validasi pada Desember 2010 - Februari 2011 dan pengujian bulanan pada Maret - November 2011 menggunakan _Recall_\@K dan _Normalized Discounted Cumulative Gain_ (NDCG\@K). Metode usulan dibandingkan dengan TIFU-KNN dasar, metode berbasis popularitas dan frekuensi, serta pengurutan ulang skor, disertai ablasi serta kontrol berupa kalender yang digeser dan label acak. Label LLM digunakan tanpa koreksi manual, lalu kualitasnya dinilai melalui kesepakatan dengan aturan kata kunci, kesesuaian dengan pola pembelian, dan pengaruhnya pada rekomendasi. Perbedaan kinerja diuji dengan uji acak berpasangan serta koreksi Holm. Pada _dashboard_, LLM mengurutkan 30 kandidat teratas metode usulan dengan pengurutan _list-wise_, _recency-focused prompting_, dan _bootstrapping_ urutan kandidat, lalu urutannya dievaluasi terhadap urutan model.
]

// KATA KUNCI BAHASA INDONESIA — EDIT DI SINI
// Tiap elemen bisa pakai markup, misal: [_Design Thinking_], [Kata Biasa]
#let kata-kunci-id = ([_Large Language Model_], [_Next Basket Recommendation_], [Pelabelan Produk], [Pembobotan Musiman], [TIFU-KNN])

// ABSTRACT IN ENGLISH — EDIT HERE
// 200–300 words.
#let en = [
  Next Basket Recommendation (NBR) predicts the set of products that a customer will buy in the next transaction. Temporal Item Frequency-based User-kNN (TIFU-KNN) weights the purchase history only by basket order, so purchases made in the same season last year receive little weight, while a previous study added seasonal information from a Large Language Model (LLM) only after the scores were computed. This study will bring seasonal weighting into TIFU-KNN before the neighbour search through two components. The first component moves part of the weight to baskets bought in the same time window in previous years. The second component increases in-season products and decreases out-of-season products in the customer profile without changing the total profile weight. Season and event labels are generated once per product by an LLM, while the active period of each label is learned from the transaction history. The experiments use the Online Retail II dataset, with validation from December 2010 to February 2011 and monthly testing from March to November 2011 using Recall\@K and Normalized Discounted Cumulative Gain (NDCG\@K). The proposed method is compared with the base TIFU-KNN, popularity- and frequency-based methods, and score re-ranking, together with ablations and controls in the form of a shifted calendar and shuffled labels. The LLM labels are used without manual correction, and their quality is assessed through agreement with keyword rules, consistency with purchase patterns, and their effect on recommendation quality. Performance differences are tested with a paired randomization test and the Holm correction. In the dashboard, an LLM reorders the top 30 candidates of the proposed method using list-wise ranking, recency-focused prompting, and candidate-order bootstrapping, and its ordering is evaluated against the model ordering.
]

// KEYWORDS IN ENGLISH — EDIT HERE
// Separate with commas.
#let kata-kunci-en = ([Large Language Model], [Next Basket Recommendation], [Product Labeling], [Seasonal Weighting], [TIFU-KNN])

// ============================================================
// Layout — tidak perlu diedit
// ============================================================

#let _render(data, lang, body, kw) = {
  let judul-hal = if lang == "id" { "ABSTRAK" } else { "ABSTRACT" }
  let judul-ta = if lang == "id" { data.judul.id } else { data.judul.en }
  let kw-label = if lang == "id" { "Kata kunci" } else { "Keywords" }
  let abs-label = if lang == "id" { "Abstrak" } else { "Abstract" }
  let dept-val = if lang == "id" { "Teknik Informatika FTEIC – ITS" } else { "Informatics ELECTICS – ITS" }

  headz[#judul-hal]
  v(1cm)

  set par(first-line-indent: 0pt)
  align(center)[#set par(justify: false); #text(weight: "bold")[#eval(judul-ta, mode: "markup")]]
  v(0.5cm)

  {
    set text(weight: "bold")
    if lang == "id" {
      entry-fields((
        ([Nama Mahasiswa / NRP], [#data.mahasiswa.nama / #data.mahasiswa.nrp]),
        ([Departemen], [#dept-val]),
        ([Dosen Pembimbing], [#data.pembimbing.nama]),
        ..data.ko-pembimbing.map(k => ([Dosen Ko-pembimbing], [#k.nama])),
      ), row-gutter: 8pt)
    } else {
      entry-fields((
        ([Full Name / Student ID], [#data.mahasiswa.nama / #data.mahasiswa.nrp]),
        ([Department], [#dept-val]),
        ([Advisor], [#data.pembimbing.nama]),
        ..data.ko-pembimbing.map(k => ([Co-advisor], [#k.nama])),
      ), row-gutter: 8pt)
    }
  }

  v(0.5cm)
  text(weight: "bold")[#abs-label]
  set par(first-line-indent: 1cm, leading: 1em)
  body
  v(0.5cm)
  set par(first-line-indent: 0pt)
  [*#kw-label: #kw.join([, ]).*]
}

// Dipanggil per bahasa dari main.typ; halaman-kosong() dipasang eksplisit di main.typ
#let halaman-abstrak(data, lang: "id") = {
  if lang == "id" { _render(data, "id", id, kata-kunci-id) }
  else { _render(data, "en", en, kata-kunci-en) }
}
