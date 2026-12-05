# Bahan untuk Buku TA (dikeluarkan dari proposal)

Isi folder ini dikeluarkan dari proposal pada 26 November 2026 karena berupa hasil atau
detail implementasi. Bahan ini akan dipakai lagi di buku TA, bukan di proposal.

## lampiran-dari-proposal.typ

Isinya adalah salinan utuh lampiran proposal yang lama. Berkas ini tidak dapat dikompilasi
langsung dari folder ini karena masih memakai jalur impor `../template/lib.typ`.

| Lampiran lama | Isi | Tempat di buku TA |
|---|---|---|
| 1 | Instruksi sistem pelabelan LLM dan skema keluaran label | Lampiran buku (versi akhir *prompt*) |
| 2 | Tabel aturan kata kunci | **Sudah dipindah ke Bab 3 proposal** (`@tabel-aturan-kata-kunci`) |
| 3 | Hasil uji kewajaran pada data sintetis | Bab 4, hasil uji kewajaran |
| 4 | Hasil studi pendahuluan Online Retail II (label kata kunci) | Bab 4, hasil dan pembahasan; angka harus diperbarui dengan label LLM |
| 5 | Cuplikan kode `campur_bobot` dan `terapkan_faktor_produk` | Bab implementasi atau lampiran kode sumber |
| 6 | Instruksi sistem penyusunan tampilan *dashboard*, skema, dan contoh pesan | Lampiran buku (versi akhir *prompt*) |

## Kalimat yang dihapus dari Bab 3 proposal (detail implementasi)

- Seluruh tahapan diimplementasikan dalam satu modul Python yang juga dibangun menjadi
  *notebook* Google Colab. *Dashboard* memakai fungsi dari modul yang sama, termasuk untuk
  menyusun tampilan dengan LLM.
- Label disimpan per produk dengan kunci *hash* SHA-256 dari model, sidik instruksi, kode,
  dan nama produk beserta respons mentahnya, sedangkan kunci API tidak pernah disimpan.
- Setiap eksperimen menyimpan *manifest* berisi *seed*, periode, sidik SHA-256 dataset,
  model LLM, sidik instruksi, dan versi pustaka.
- Keluaran LLM yang sah disimpan dengan kunci *hash* SHA-256 dari nama model, sidik
  instruksi, dan teks permintaan. Kunci API dibaca dari variabel lingkungan atau
  penyimpanan rahasia dan tidak pernah ditulis ke berkas.
- Pada pemeriksaan awal, satu eksperimen lengkap tanpa pemanggilan LLM selesai dalam
  sekitar tiga menit.
- Versi pustaka yang benar-benar dipakai pada setiap eksperimen disimpan otomatis di
  *manifest*.

## Hasil pembersihan data (dari subbab 3.1.1 proposal, untuk Bab 4)

Bab 3 proposal kini hanya menjelaskan tahapan pembersihan. Angka hasil pelaksanaannya
dipindah ke sini. Angka ini dihasilkan oleh `bersihkan_transaksi` dan `bentuk_keranjang`
di *notebook* (bagian 1).

| Tahap | Baris | Pelanggan | Faktur | Produk |
|---|---:|---:|---:|---:|
| Seluruh negara | 1.067.371 | 5.942 | 53.628 | 5.305 |
| Hanya United Kingdom | 981.330 | 5.410 | 49.108 | 5.303 |
| Tanpa duplikat, nilai diseragamkan | 948.321 | 5.410 | 49.108 | 5.129 |
| *Customer ID* dan atribut lain sah | 716.115 | 5.410 | 40.505 | 4.631 |
| Bukan pembatalan; *Quantity* dan *Price* positif | 700.388 | 5.350 | 33.541 | 4.616 |
| Bukan kode nonproduk dan voucer | 699.626 | 5.334 | 33.361 | 4.606 |

Data bersih terdiri atas 699.626 baris dari 5.334 pelanggan dan 4.606 produk. Data ini
membentuk 33.192 keranjang dengan rata-rata 20,8 produk per keranjang.

## Hasil olahan data lain yang dikeluarkan dari Bab 3 (untuk Bab 4)

**Grafik _lift_ bulanan tag kata kunci.** Gambarnya ada di
`template-proposal-TA/assets/figures/gambar-3-3-lift-tag.png` dan datanya di
`template-proposal-TA/assets/data/lift-tag-kata-kunci.csv`. Gambar dapat dibuat ulang dengan
`python scripts/buat_gambar.py`. Nomor "3-3" pada nama berkas mengikuti penomoran proposal lama.
Teks lamanya:

> Pendekatan ini dipilih karena waktu pembelian pada toko ini tidak mengikuti kalender secara
> langsung. Gambar ini menunjukkan _lift_ empat tag kata kunci yang dihitung dari riwayat
> sebelum 1 November 2011. Produk Natal mencapai puncak pada Oktober dengan _lift_ 2,67,
> sedangkan pada Desember hanya 1,28. Produk Paskah mencapai puncak pada Februari, padahal
> Paskah jatuh pada April. Produk musim dingin dan musim panas juga mencapai puncak sebelum
> musim meteorologinya. Pola ini sesuai dengan sifat pelanggan grosir yang membeli stok
> sebelum musim tiba.

Contoh perhitungan untuk Natal (riwayat sebelum 1 November 2011, label kata kunci):
porsi rata-rata 25.545 / 617.874 = 4,13%; Oktober 9.433 / 85.292 = 11,06% (_lift_ 2,67);
Desember 2.693 / 50.743 = 5,31% (_lift_ 1,28); April 104 / 44.572 = 0,23% (_lift_ 0,06).
Untuk Bab 4, sebaiknya grafik dibuat untuk label kata kunci dan label LLM berdampingan.

**Pemeriksaan titik acuan kernel ($h = 15$).** Median tanggal keranjang target pada periode
uji adalah hari ke-13, dan median setiap bulan uji berada pada hari ke-12 sampai ke-16.
Pengecualiannya adalah Desember 2010, dengan median hari ke-8, karena transaksi pada bulan
itu berhenti pada 23 Desember. Untuk $\sigma$ = 15, 30, dan 45 hari, rata-rata nilai kernel
keranjang yang dibeli tepat satu tahun sebelum tanggal target hampir sama antara $h = 15$ dan
pusat di hari ke-13, dengan selisih paling besar 0,010.

**Jumlah pelanggan yang dievaluasi.** Jumlahnya 521–664 per bulan validasi dan 599–1.139 per
bulan uji, atau 7.027 pasangan pelanggan dan bulan pada periode uji.

**Jumlah permintaan pelabelan LLM.** Sekitar 4.700 pasangan kode dan nama produk dilabeli
dengan sekitar 120 permintaan berisi 40 produk.
