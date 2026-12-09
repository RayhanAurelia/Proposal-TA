// ============================================================
// BAB 1: Pendahuluan
// ============================================================

#set par(first-line-indent: (amount: 1cm, all: true), spacing: 0.65em)
#let citet(key) = cite(key, form: "prose")

= PENDAHULUAN

== Latar Belakang

Perkembangan belanja _online_ membuat pelanggan dihadapkan pada pilihan produk yang sangat banyak, sehingga pelanggan sering kesulitan menemukan produk yang sesuai dengan kebutuhannya. Sistem rekomendasi membantu mengatasi masalah tersebut dengan menyarankan produk berdasarkan riwayat interaksi pelanggan @ricci2022recommender. Salah satu bentuknya adalah _Next Basket Recommendation_ (NBR), yaitu sistem yang memperkirakan sekumpulan produk yang akan dibeli pelanggan pada transaksi berikutnya berdasarkan keranjang belanja sebelumnya @li2023next. Berbeda dengan rekomendasi satu produk, NBR harus memperkirakan isi satu keranjang sekaligus, baik produk yang pernah dibeli maupun produk baru.

Salah satu metode NBR yang banyak digunakan adalah _Temporal Item Frequency-based User-kNN_ (TIFU-KNN) @hu2020modeling. TIFU-KNN memanfaatkan pola pembelian berulang, yaitu seberapa sering pelanggan membeli setiap produk dengan bobot lebih besar untuk keranjang yang lebih baru, serta pola pembelian kolaboratif dari pelanggan lain yang riwayatnya mirip. Meskipun sederhana, metode berbasis frekuensi seperti TIFU-KNN sering mengungguli metode _deep learning_ @li2023next.

Namun, TIFU-KNN belum memanfaatkan pola musiman. Pertama, bobot keranjang hanya ditentukan oleh urutannya di dalam riwayat. Pembelian hiasan Natal pada November tahun lalu sebenarnya dapat menjadi petunjuk menjelang Natal tahun ini, tetapi keranjang tersebut sudah jauh di belakang sehingga bobotnya kecil. Kedua, TIFU-KNN hanya mengenal produk sebagai kode, sehingga tidak mengetahui produk mana yang berkaitan dengan musim atau acara tertentu. Padahal, waktu transaksi memberi informasi yang tidak terlihat dari urutan saja @koren2009collaborative @romanov2023time, dan produk yang relevan dapat berbeda antarmusim @yang2021seasonal.

Waktu musim juga tidak selalu sama dengan kalender. Pada dataset Online Retail II, yaitu data transaksi toko _online_ di Inggris yang banyak melayani pedagang grosir @chen2012online @chen2012data, produk Natal paling banyak dibeli pada September--November, sedangkan produk Paskah paling banyak dibeli pada Januari--Maret. Hal ini terjadi karena pedagang grosir membeli stok sebelum musim tiba. Oleh karena itu, waktu aktif suatu musim atau acara perlu dipelajari dari riwayat transaksi, bukan hanya dari kalender.

Untuk mengenali produk musiman, aturan kata kunci seperti "nama mengandung kata Christmas" harus ditulis secara manual dan dapat melewatkan produk yang namanya tidak memuat kata tersebut. _Large Language Model_ (LLM) dapat membantu karena memiliki pengetahuan umum yang luas dan mampu memahami teks seperti nama produk @wu2024survey. #citet(<sujono2026integrasi>) telah memanfaatkan LLM untuk memilih produk musiman dari kandidat hasil TIFU-KNN pada data Sbermarket, lalu mengalikan skornya dengan faktor 1,05 sampai 1,25 yang disebut _soft scaling_. Cara ini meningkatkan _F1-Score_ hingga 0,48%, tetapi evaluasinya terbatas pada 17 produk buah musiman. Penelitian tersebut menyarankan cara penggabungan informasi musim selain _soft scaling_ dan konteks LLM yang lebih kaya, misalnya kategori produk dan hari libur.

Penelitian ini melanjutkan saran tersebut dengan mengembangkan TIFU-KNN berbasis pola musiman. Pertama, LLM memberi label musim dan acara pada setiap produk berdasarkan namanya. Pelabelan dilakukan satu kali untuk setiap produk, sehingga LLM tidak perlu dipanggil untuk setiap pelanggan. Kedua, waktu aktif setiap label dipelajari dari riwayat transaksi. Ketiga, informasi musim dimasukkan ke dalam TIFU-KNN sebelum pencarian tetangga melalui kernel tahunan dan faktor musiman produk, sehingga profil pelanggan dan tetangga yang terpilih ikut mencerminkan musim. Metode ini dibandingkan dengan TIFU-KNN dasar dan dengan pengurutan ulang skor akhir yang mewakili pendekatan #citet(<sujono2026integrasi>). Hasil rekomendasi ditampilkan pada _dashboard_, dengan LLM hanya mengurutkan ulang kandidat teratas karena LLM yang mengurutkan kandidat secara langsung mudah dipengaruhi oleh posisi kandidat @hou2024large.

Oleh karena itu, penelitian ini berfokus pada perancangan dan evaluasi TIFU-KNN berbasis pola musiman dengan pelabelan produk berbasis LLM. Penelitian ini diharapkan dapat menunjukkan cara memasukkan pola musiman ke dalam TIFU-KNN serta bagian yang paling berperan dalam memanfaatkan informasi musim. Selain itu, perbandingan antara label LLM dan aturan kata kunci diharapkan dapat menunjukkan sejauh mana pengetahuan LLM bermanfaat bagi rekomendasi produk musiman.

== Rumusan Masalah

Tantangan utama dalam NBR adalah memahami kapan suatu produk dibutuhkan pelanggan. TIFU-KNN sudah memanfaatkan pola pembelian berulang dan kemiripan antarpelanggan, tetapi belum memanfaatkan pola musiman yang berulang setiap tahun. Di sisi lain, LLM memiliki pengetahuan umum tentang musim dan acara yang dapat digunakan untuk mengenali produk musiman dari namanya. Berdasarkan uraian tersebut, rumusan masalah penelitian ini adalah sebagai berikut.

+ Bagaimana memanfaatkan LLM untuk memberi label musim dan acara pada produk berdasarkan nama produk, dan bagaimana kualitas label tersebut?
+ Bagaimana memasukkan informasi musim, dengan waktu aktif yang dipelajari dari riwayat transaksi, ke dalam pembobotan riwayat dan pencarian tetangga TIFU-KNN?
+ Bagaimana kinerja TIFU-KNN berbasis pola musiman dibandingkan dengan TIFU-KNN dasar dan metode pembanding lainnya, serta pengaruh setiap komponennya?
+ Bagaimana kualitas urutan rekomendasi yang disusun LLM pada _dashboard_ dibandingkan dengan urutan model?

== Batasan Masalah

Batasan masalah ditetapkan agar penelitian tetap terarah pada tujuan utamanya, yaitu memasukkan pola musiman ke dalam TIFU-KNN. Batasan ini juga diperlukan agar penelitian dapat diselesaikan dengan sumber daya dan waktu yang tersedia. Adapun batasan masalah dalam penelitian ini adalah sebagai berikut.

+ Data yang digunakan adalah dataset Online Retail II @chen2012online periode Desember 2009--Desember 2011 yang dibatasi pada pelanggan United Kingdom agar seluruh pelanggan mengikuti musim dan kalender acara yang sama. Dataset ini tidak memuat profil pelanggan, seperti usia, jenis kelamin, atau lokasi.
+ Label terdiri atas empat musim meteorologi Inggris @metoffice2012seasons dan sembilan acara tahunan, yaitu Tahun Baru, Valentine, Hari Ibu, Paskah, Hari Ayah, Halloween, Bonfire Night, Natal, dan Boxing Day.
+ Metode yang dikembangkan hanya TIFU-KNN dan tidak mencakup metode _deep learning_.
+ LLM digunakan melalui _Application Programming Interface_ (API) tanpa pelatihan ulang dan tidak digunakan untuk menghitung skor rekomendasi.
+ _Dashboard_ dibangun dengan Streamlit sebagai demonstrasi hasil eksperimen yang telah disimpan, bukan sebagai sistem yang terhubung langsung dengan toko _online_.

== Tujuan

Penelitian ini bertujuan untuk mengembangkan TIFU-KNN yang memanfaatkan pola musiman dengan bantuan LLM. Tujuan tersebut dijabarkan menjadi beberapa tujuan khusus yang sesuai dengan rumusan masalah. Adapun tujuan khusus penelitian ini adalah sebagai berikut.

+ Memanfaatkan LLM untuk memberi label musim dan acara pada produk berdasarkan nama produk, serta menilai kualitas label tersebut.
+ Menerapkan kernel tahunan dan faktor musiman produk, yang waktu aktifnya dipelajari dari riwayat transaksi, pada pembobotan riwayat dan pencarian tetangga TIFU-KNN.
+ Mengevaluasi TIFU-KNN berbasis pola musiman dibandingkan dengan TIFU-KNN dasar dan metode pembanding lainnya dengan _Recall_\@K dan _Normalized Discounted Cumulative Gain_ (NDCG\@K), serta menganalisis peran setiap komponennya.
+ Memanfaatkan LLM dengan teknik _prompting_ untuk menyusun urutan dan alasan rekomendasi pada _dashboard_, serta membandingkan kualitas urutan tersebut dengan urutan model.

== Manfaat

Penelitian ini diharapkan dapat memberikan manfaat bagi pengembangan ilmu maupun penerapannya. Manfaat tersebut dibagi menjadi tiga, yaitu manfaat teoretis, praktis, dan sosial. Penjelasan setiap manfaat adalah sebagai berikut.

=== Manfaat Teoretis

Dari segi teoretis, penelitian ini diharapkan memberikan kontribusi dalam bidang NBR. Kontribusi tersebut terutama berkaitan dengan cara memanfaatkan pola musiman dan pengetahuan LLM pada metode berbasis frekuensi. Manfaat teoretis penelitian ini adalah sebagai berikut.

+ Memberikan cara memasukkan pola musiman ke dalam pembobotan riwayat dan pencarian tetangga TIFU-KNN.
+ Memberikan bukti tentang bagian yang paling berperan dalam memanfaatkan informasi musim, yaitu kernel tahunan, faktor musiman produk, atau pengurutan ulang skor akhir.
+ Memberikan gambaran tentang kemampuan LLM sebagai pemberi label musim dan acara dibandingkan dengan aturan kata kunci.

=== Manfaat Praktis

Dari segi praktis, penelitian ini diharapkan menghasilkan sistem yang dapat dijalankan dan diuji ulang. Hasil tersebut dapat digunakan sebagai acuan dalam membangun sistem rekomendasi yang memperhatikan musim. Manfaat praktis penelitian ini adalah sebagai berikut.

+ _Notebook_ mesin rekomendasi yang dapat dijalankan ulang di Google Colab.
+ Cara pemanfaatan LLM yang hemat biaya karena label dibuat satu kali per produk.
+ _Dashboard_ yang menampilkan rekomendasi, alasannya, dan perubahan peringkat akibat musim.

=== Manfaat Sosial

Selain manfaat teoretis dan praktis, penelitian ini juga diharapkan memberikan manfaat sosial. Manfaat ini berkaitan dengan pelanggan yang menggunakan layanan belanja _online_ dan pihak yang mempelajari sistem rekomendasi. Manfaat sosial penelitian ini adalah sebagai berikut.

+ Membantu pelanggan menemukan produk yang dibutuhkan pada waktu yang tepat.
+ Menjadi bahan pembelajaran tentang penerapan sistem rekomendasi berbasis riwayat belanja, musim, dan LLM.
