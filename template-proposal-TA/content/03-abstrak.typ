// ============================================================
// WAJIB EDIT — Abstrak bahasa Indonesia dan Inggris (200–300 kata menurut pedoman ITS + kata kunci)
// ============================================================

#import "../template/lib.typ": *

// ABSTRAK BAHASA INDONESIA — EDIT DI SINI
// 200–300 kata, tanpa sitasi, tanpa singkatan yg belum didefin.
#let id = [
  _Next Basket Recommendation_ (NBR) memperkirakan sekumpulan produk yang akan dibeli pelanggan pada transaksi berikutnya. Metode _Temporal Item Frequency-based User-kNN_ (TIFU-KNN) memberi bobot lebih besar pada keranjang terbaru dan memanfaatkan kemiripan antarpelanggan. Namun, pembelian pada musim yang sama tahun lalu mendapat bobot kecil, sedangkan penelitian sebelumnya menambahkan informasi musim dari _Large Language Model_ (LLM) hanya pada skor akhir. Penelitian ini akan memasukkan informasi musim ke TIFU-KNN sebelum pencarian tetangga melalui dua komponen. Komponen pertama memindahkan sebagian bobot ke keranjang yang dibeli pada waktu yang sama pada tahun-tahun sebelumnya, sedangkan komponen kedua memperbesar produk yang sedang musim pada profil pelanggan. Label musim dan acara diberikan oleh LLM berdasarkan nama produk, sedangkan waktu aktifnya dipelajari dari riwayat transaksi. Kualitas label dinilai dari kesesuaiannya dengan aturan kata kunci dan pola pembelian serta pengaruhnya pada rekomendasi. Metode usulan dibandingkan dengan TIFU-KNN dasar dan pengurutan ulang skor, disertai ablasi dan kontrol. Kinerja diukur dengan _Recall_\@K dan _Normalized Discounted Cumulative Gain_ (NDCG\@K), lalu perbedaannya diuji secara statistik. Penelitian ini memakai dataset Online Retail II yang berisi 1.067.371 baris transaksi dari 5.942 pelanggan pada Desember 2009--Desember 2011. Hasil rekomendasi juga ditampilkan pada _dashboard_ dengan urutan yang disusun oleh LLM. Hasil yang diharapkan adalah ukuran pengaruh pembobotan musiman terhadap kualitas rekomendasi serta penilaian kualitas label LLM.
]

// KATA KUNCI BAHASA INDONESIA — EDIT DI SINI
// Tiap elemen bisa pakai markup, misal: [_Design Thinking_], [Kata Biasa]
#let kata-kunci-id = ([_Large Language Model_], [_Next Basket Recommendation_], [Pelabelan Produk], [Pembobotan Musiman], [TIFU-KNN])

// ABSTRACT IN ENGLISH — EDIT HERE
// 200–300 words.
#let en = [
  Next Basket Recommendation (NBR) predicts the set of products that a customer will buy in the next transaction. Temporal Item Frequency-based User-kNN (TIFU-KNN) gives larger weights to the most recent baskets and exploits similarity between customers. However, purchases made in the same season last year receive little weight, while a previous study added seasonal information from a Large Language Model (LLM) only to the final scores. This study will bring seasonal information into TIFU-KNN before the neighbour search through two components. The first component moves part of the weight to baskets bought at the same time in previous years, while the second component increases in-season products in the customer profile. Season and event labels are assigned by an LLM from the product names, while their active periods are learned from the transaction history. Label quality is assessed through agreement with keyword rules and purchase patterns and through the effect on recommendations. The proposed method is compared with the base TIFU-KNN and score re-ranking, together with ablations and controls. Performance is measured with Recall\@K and Normalized Discounted Cumulative Gain (NDCG\@K), and the differences are tested statistically. This study uses the Online Retail II dataset, which contains 1,067,371 transaction rows from 5,942 customers between December 2009 and December 2011. The recommendations are also presented in a dashboard whose display order is arranged by an LLM. The expected outcomes are a measure of the effect of seasonal weighting on recommendation quality and an assessment of the LLM label quality.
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
