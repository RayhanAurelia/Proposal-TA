// ============================================================
// BAB 1: Pendahuluan
// ============================================================

#set par(first-line-indent: (amount: 1cm, all: true), spacing: 0.65em)
#let citet(key) = cite(key, form: "prose")

= PENDAHULUAN

== Latar Belakang

Dalam beberapa tahun terakhir, _online shopping_ telah berkembang pesat sehingga pelanggan dihadapkan pada banyak pilihan produk. Kondisi ini membuat pelanggan kesulitan untuk menemukan produk yang sesuai dengan kebutuhannya. Sistem rekomendasi membantu untuk mengatasi masalah tersebut dengan menyarankan produk berdasarkan riwayat interaksi pelanggan @ricci2022recommender. Salah satu bentuk sistem rekomendasi adalah _Next Basket Recommendation_ (NBR), yaitu sistem untuk memperkirakan sekumpulan produk yang akan dibeli pelanggan pada transaksi berikutnya berdasarkan keranjang belanja sebelumnya @li2023next. Berbeda dengan rekomendasi satu produk, NBR harus memperkirakan isi satu keranjang sekaligus. Isi keranjang tersebut dapat berupa produk yang sudah pernah dibeli sebelumnya, maupun produk baru @li2023next.

Salah satu metode NBR yang banyak digunakan adalah _Temporal Item Frequency-based User-kNN_ (TIFU-KNN) @hu2020modeling. TIFU-KNN memanfaatkan dua pola pembelian. Pola pertama adalah pola pembelian berulang, yaitu seberapa sering pelanggan membeli setiap produk, dengan bobot yang lebih besar untuk keranjang yang lebih baru. Pola kedua adalah pola pembelian kolaboratif, yaitu produk yang dibeli oleh pelanggan lain dengan riwayat mirip, yang disebut tetangga. Meskipun sederhana, TIFU-KNN mampu untuk bersaing dengan metode yang jauh lebih kompleks @hu2020modeling, dan evaluasi ulang oleh #citet(<li2023next>) menunjukkan bahwa metode berbasis frekuensi seperti ini sering mengungguli metode _deep learning_.

Namun, TIFU-KNN memiliki keterbatasan dalam memanfaatkan pola musiman. Pertama, bobot setiap keranjang hanya ditentukan oleh urutannya di dalam riwayat. Sebagai contoh, pembelian hiasan Natal pada bulan November tahun lalu dapat menjadi petunjuk bahwa pelanggan akan membeli hiasan lagi menjelang Natal tahun ini. Akan tetapi, keranjang tersebut sudah jauh di belakang dalam urutan riwayat sehingga bobotnya kecil. Kedua, TIFU-KNN hanya mengenal produk sebagai kode, sehingga tidak mengetahui produk mana yang berkaitan dengan musim atau acara tertentu. Padahal, penelitian sebelumnya menunjukkan bahwa waktu transaksi memberi informasi yang tidak terlihat dari urutan saja @koren2009collaborative @romanov2023time, dan produk yang relevan dapat berbeda antarmusim @yang2021seasonal.

Waktu musim juga tidak selalu sama dengan kalender. Pemeriksaan awal pada dataset Online Retail II, yaitu data transaksi toko _online_ di Inggris yang banyak melayani pedagang grosir @chen2012online @chen2012data, menunjukkan bahwa produk Natal paling banyak dibeli pada September--November dengan puncaknya pada bulan Oktober. Produk Paskah juga paling banyak dibeli pada Januari--Maret, padahal hari raya Paskah jatuh pada bulan April. Pola ini terjadi karena pedagang grosir biasanya membeli stok dagang sebelum musim tiba. Oleh karena itu, aturan sederhana seperti "produk Natal cocok untuk bulan Desember" dapat memberi informasi musim pada waktu yang salah, sehingga waktu aktif suatu musim atau acara perlu dipelajari dari riwayat transaksi.

Untuk mengetahui produk mana yang berkaitan dengan musim atau acara diperlukan pengetahuan tentang produk tersebut. Cara paling sederhana adalah dengan membuat aturan kata kunci, misalnya produk yang namanya mengandung kata "Christmas" dianggap sebagai produk Natal. Namun, aturan ini harus ditulis secara manual dan dapat melewatkan produk musiman yang namanya tidak memuat kata tersebut. _Large Language Model_ (LLM) dapat membantu karena memiliki pengetahuan umum yang luas dan mampu untuk memahami teks seperti nama produk @wu2024survey.

Pemanfaatan LLM untuk konteks musim pada TIFU-KNN telah diteliti oleh #citet(<sujono2026integrasi>) menggunakan data belanja Sbermarket. Pada penelitian tersebut, LLM menerima riwayat belanja setiap pelanggan dan memilih produk musiman dari kandidat hasil TIFU-KNN. Skor produk yang dipilih kemudian dikalikan dengan faktor pengali 1,05 sampai 1,25, yang disebut sebagai _soft scaling_, dan _F1-Score_ meningkat hingga 0,48%. Penelitian tersebut menunjukkan bahwa pengetahuan LLM tentang musim dapat dimanfaatkan dalam TIFU-KNN. Karena hanya sebagian kecil produk pada data tersebut yang memiliki nama, evaluasinya dibatasi pada 17 produk buah musiman. Penelitian tersebut juga menyarankan dua arah pengembangan, yaitu mencoba cara penggabungan informasi musim selain _soft scaling_ dan memperkaya konteks LLM, misalnya dengan kategori produk dan hari libur (_holiday events_).

Penelitian ini melanjutkan penelitian tersebut dengan mengembangkan TIFU-KNN berbasis pola musiman. Terdapat tiga pengembangan utama. Pertama, LLM digunakan untuk memberi label musim dan acara pada setiap produk berdasarkan kode dan nama produk. Pelabelan dilakukan satu kali untuk setiap produk dan hasilnya disimpan, sehingga LLM tidak perlu dipanggil untuk setiap pelanggan. Label mencakup empat musim dan sembilan acara tahunan yang ada di Inggris. Kedua, waktu aktif setiap label dipelajari dari riwayat transaksi sebelum waktu rekomendasi, sehingga nilai produk dapat dinaikkan ketika sedang musim dan diturunkan ketika di luar musim. Ketiga, informasi musim dimasukkan ke dalam perhitungan TIFU-KNN sebelum pencarian tetangga melalui dua komponen. Komponen pertama, yaitu kernel tahunan, memberi bobot lebih pada keranjang yang dibeli sekitar tanggal yang sama pada tahun-tahun sebelumnya. Komponen kedua, yaitu faktor musiman produk, memperbesar nilai produk yang sedang musim dan memperkecil nilai produk di luar musim pada profil pelanggan. Dengan cara ini, tetangga yang terpilih juga memiliki pola musim yang serupa, sehingga produk musiman yang belum pernah dibeli pelanggan berpotensi direkomendasikan melalui tetangga tersebut.

Kinerja metode akan diuji setiap bulan pada dataset Online Retail II dengan seluruh katalog produk menggunakan _Recall_\@K dan _Normalized Discounted Cumulative Gain_ (NDCG\@K).   Parameter dipilih pada periode validasi yang terpisah dari periode uji agar data uji tidak memengaruhi pemilihan parameter. Metode usulan dibandingkan dengan TIFU-KNN dasar dan dengan pengurutan ulang skor akhir yang mewakili pendekatan #citet(<sujono2026integrasi>), sehingga dapat diketahui apakah informasi musim lebih bermanfaat bila dimasukkan sebelum pencarian tetangga atau cukup diterapkan pada skor akhir. Label LLM juga dibandingkan dengan aturan kata kunci. Selain itu, dilakukan ablasi untuk mengukur peran setiap komponen, serta kontrol berupa musim yang digeser enam bulan dan label yang diacak untuk memastikan bahwa perubahan hasil benar-benar berasal dari informasi musim. Perbedaan hasil antarmetode diuji dengan uji signifikansi statistik.

Hasil rekomendasi akan ditampilkan melalui _dashboard_ berbasis _web_ agar perubahan rekomendasi akibat informasi musim dapat diamati. Pada _dashboard_, LLM juga digunakan untuk menyusun urutan produk yang ditampilkan beserta alasan singkatnya. LLM tidak menghitung skor dan tidak dapat menambahkan produk baru, tetapi hanya mengurutkan ulang 30 kandidat teratas metode usulan. Pembatasan ini diperlukan karena LLM yang mengurutkan kandidat secara langsung kurang memperhatikan urutan riwayat dan dipengaruhi oleh posisi kandidat @hou2024large. Karena itu, _prompt_ disusun dengan teknik yang sudah terdokumentasi, dan urutan LLM dibandingkan dengan urutan model untuk mengetahui apakah urutan tersebut membantu atau justru menurunkan kualitas rekomendasi.

Oleh karena itu, penelitian ini berfokus pada perancangan dan evaluasi TIFU-KNN berbasis pola musiman, dengan pelabelan produk berbasis LLM. Penelitian ini diharapkan dapat menunjukkan cara memasukkan pola musiman ke dalam TIFU-KNN, serta seberapa besar dan dari bagian mana manfaat informasi musim tersebut muncul.



== Rumusan Masalah

Dalam pengembangan NBR, tantangan utama terletak pada kemampuan model dalam memahami kapan suatu produk dibutuhkan pelanggan. TIFU-KNN mampu memanfaatkan pola pembelian berulang dan kemiripan antarpelanggan, tetapi belum memanfaatkan pola musiman yang berulang setiap tahun. Di sisi lain, LLM memiliki pengetahuan umum tentang musim dan acara yang dapat digunakan untuk mengenali produk musiman dari namanya. Berdasarkan uraian tersebut, rumusan masalah penelitian ini adalah sebagai berikut.

+ Bagaimana memanfaatkan LLM untuk memberi label musim dan acara pada produk berdasarkan nama produk, dan bagaimana kualitas label tersebut?
+ Bagaimana memasukkan informasi musim ke dalam pembobotan riwayat dan pencarian tetangga TIFU-KNN, dengan waktu aktif musim yang dipelajari dari riwayat transaksi?
+ Bagaimana kinerja TIFU-KNN berbasis pola musiman dibandingkan dengan TIFU-KNN dasar dan metode pembanding lainnya, dan bagaimana pengaruh setiap komponennya terhadap kualitas rekomendasi?
+ Bagaimana memanfaatkan LLM untuk menyusun urutan dan alasan rekomendasi yang ditampilkan pada _dashboard_, dan bagaimana kualitas urutan tersebut dibandingkan dengan urutan model?

== Batasan Masalah

Batasan masalah ditetapkan agar penelitian tetap terarah dan dapat diselesaikan dengan sumber daya serta waktu yang tersedia. Adapun batasan masalah dalam penelitian ini adalah sebagai berikut.

+ Data yang digunakan adalah dataset Online Retail II @chen2012online periode Desember 2009--Desember 2011. Data dibatasi pada pelanggan United Kingdom agar seluruh pelanggan mengikuti musim dan kalender acara yang sama. Dataset ini tidak memuat profil pelanggan seperti usia, jenis kelamin, atau lokasi.
+ Label terdiri atas empat musim meteorologi Inggris @metoffice2012seasons dan sembilan acara tahunan, yaitu Tahun Baru, Valentine, Hari Ibu, Paskah, Hari Ayah, Halloween, Bonfire Night, Natal, dan Boxing Day.

== Tujuan

Penelitian ini bertujuan untuk mengembangkan TIFU-KNN yang memanfaatkan pola musiman. Adapun tujuan khusus penelitian ini adalah sebagai berikut.

+ Memanfaatkan LLM untuk memberi label musim dan acara pada produk berdasarkan nama produk, serta menilai kualitas label tersebut.
+ Merancang kernel tahunan dan faktor musiman produk yang waktu aktifnya dipelajari dari riwayat transaksi, lalu menerapkannya pada pembobotan riwayat dan pencarian tetangga TIFU-KNN.
+ Mengevaluasi kinerja TIFU-KNN berbasis pola musiman dibandingkan dengan TIFU-KNN dasar dan metode pembanding lainnya menggunakan _Recall_\@K dan NDCG\@K, serta menganalisis pengaruh setiap komponennya melalui ablasi dan kontrol.
+ Memanfaatkan LLM dengan teknik _prompting_ untuk menyusun urutan dan alasan rekomendasi pada _dashboard_, serta membandingkan kualitas urutan tersebut dengan urutan model.

== Manfaat

Penelitian ini diharapkan dapat memberikan manfaat secara teoritis, praktis, dan sosial sebagai berikut.

=== Manfaat Teoritis

Penelitian ini diharapkan memberikan kontribusi akademik dalam bidang NBR, yaitu sebagai berikut.

+ Memberikan cara memasukkan pola musiman ke dalam riwayat dan pencarian tetangga TIFU-KNN.
+ Memberikan bukti tentang bagian yang paling berperan dalam memanfaatkan informasi musim, yaitu kernel tahunan, faktor musiman produk, atau pengurutan ulang skor akhir.
+ Memberikan gambaran tentang kemampuan LLM sebagai pemberi label musim dan acara dibandingkan dengan aturan kata kunci.

=== Manfaat Praktis

Dari segi praktis, penelitian ini diharapkan menghasilkan sistem yang dapat digunakan dan diuji ulang, yaitu sebagai berikut.

+ Menghasilkan mesin rekomendasi dalam bentuk _notebook_ yang dapat dijalankan ulang di Google Colab.
+ Menunjukkan pemanfaatan LLM yang biayanya terkendali, karena label dibuat satu kali untuk setiap produk sehingga biaya tidak bergantung pada jumlah pelanggan.
+ Menghasilkan _dashboard_ yang menampilkan sistem rekomendasi, alasan singkat, dan perubahan peringkat akibat informasi musim.

=== Manfaat Sosial

Selain manfaat akademik dan praktis, penelitian ini diharapkan dapat memberikan manfaat sosial, yaitu sebagai berikut.

+ Mendukung layanan belanja untuk membantu pelanggan menemukan produk yang sesuai dengan kebutuhannya pada waktu yang tepat.
+ Menjadi bahan pembelajaran tentang penerapan sistem rekomendasi berbasis riwayat belanja, musim dan LLM.
