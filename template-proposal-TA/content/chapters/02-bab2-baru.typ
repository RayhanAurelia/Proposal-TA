// ============================================================
// BAB 2: Tinjauan Pustaka
// Struktur mengikuti TA Sujono (2026): 2.1 Hasil Penelitian Terdahulu,
// 2.2 Dasar Teori, 2.3 Dataset. Isi disesuaikan dengan alur penelitian
// TIFU-KNN berbasis pola musiman (lihat Bab 3).
// Label persamaan/gambar/tabel yang dipakai Bab 3 tetap dipertahankan.
// ============================================================

#import "../../template/lib.typ": *
#set par(first-line-indent: (amount: 1cm, all: true), spacing: 0.65em)
#show figure.caption: set text(style: "normal")
#show table: set par(justify: false)
#counter(math.equation).update(0)
#set math.equation(
  numbering: (..n) => {
    let bab = counter(heading).get().at(0)
    "(" + str(bab) + "." + str(n.pos().at(0)) + ")"
  },
  supplement: [Persamaan],
)
#let citet(key) = cite(key, form: "prose")
#let subjudul(isi) = block(above: 1.2em, below: 0.65em, sticky: true, par(first-line-indent: 0pt, strong(isi)))
#let lanjut(isi) = par(first-line-indent: 0pt, isi)

= TINJAUAN PUSTAKA

== Hasil Penelitian Terdahulu

Kajian penelitian terdahulu dilakukan untuk mengetahui perkembangan metode NBR, informasi yang sudah dimanfaatkan oleh metode tersebut, serta celah yang masih dapat diteliti. Subbab ini membahas penelitian tentang metode NBR, pemanfaatan informasi waktu dan musim, pemanfaatan LLM pada sistem rekomendasi, serta penelitian sebelumnya yang menggabungkan TIFU-KNN dengan LLM.

Penelitian tentang NBR terus berkembang dari waktu ke waktu. #citet(<rendle2010factorizing>) memodelkan perpindahan dari satu keranjang ke keranjang berikutnya dengan _Factorizing Personalized Markov Chains_ (FPMC). #citet(<yu2016dynamic>) kemudian menggunakan _Recurrent Neural Network_ (RNN) melalui _Dynamic Recurrent Basket Model_ (DREAM) untuk mempelajari urutan keranjang. Menurut #citet(<hu2020modeling>), model berbasis RNN tersebut belum bisa menangkap seberapa sering setiap pelanggan membeli suatu produk. Oleh karena itu, mereka mengusulkan TIFU-KNN, yaitu metode yang lebih sederhana, namun dapat mengungguli metode pembanding pada sebagian besar pengujian. #citet(<li2023next>) kemudian mengevaluasi ulang berbagai metode NBR dan menemukan bahwa sebagian besar peningkatan kinerja metode terbaru berasal dari produk yang pernah dibeli oleh pelanggan. Mereka juga menemukan bahwa metode berbasis frekuensi sering mengungguli metode _deep learning_. Meskipun demikian, metode-metode tersebut hanya melihat urutan dan frekuensi pembelian, sehingga belum dapat memanfaatkan pola musiman, misalnya kebiasaan membeli produk tertentu setiap menjelang acara tahunan.

Penelitian lain menunjukkan bahwa informasi waktu dapat meningkatkan kualitas rekomendasi. #citet(<koren2009collaborative>) menunjukkan bahwa minat pengguna dan popularitas produk berubah seiring waktu, sehingga model yang memperhatikan waktu memberi hasil yang lebih baik. Pada NBR, #citet(<romanov2023time>) mengembangkan TIFU-KNN menjadi _Time-Aware Item-based Weighting_ (TAIW). TAIW tidak hanya memakai urutan keranjang, melainkan juga _timestamp_ dan jarak waktu antarpembelian setiap produk, dan hasilnya lebih baik daripada metode pembanding pada tiga dataset. Pengaruh musim pada belanja _online_ ditunjukkan oleh #citet(<yang2021seasonal>). Pada pencarian produk di toko _e-commerce_, sekitar 39% kata kunci pencarian sangat dipengaruhi oleh musim, sehingga produk yang relevan untuk kata kunci yang sama dapat berbeda antarmusim. Pengujian langsung juga menunjukkan bahwa penambahan fitur musim dapa meningkatkan pembelian. Namun, TAIW belum memanfaatkan pengetahuan tentang hubungan produk dengan musim atau acara, sedangkan penelitian #citet(<yang2021seasonal>) diterapkan pada pencarian produk, bukan pada NBR.

Dalam beberapa tahun terakhir, LLM mulai dimanfaatkan pada sistem rekomendasi. #citet(<wu2024survey>) mengelompokkan peran LLM pada sistem rekomendasi menjadi dua, yaitu LLM sebagai pembentuk representasi yang memperkaya informasi item dan pengguna, serta LLM sebagai pembangkit yang langsung menghasilkan rekomendasi. Conto peran pertama adalah LLMRec dari #citet(<wei2024llmrec>), yang memakai LLM untuk menambah data yang kurang lengkap, yaitu data interaksi pengguna, atribut item, dan profil pengguna. Tambahan data ini meningkatkan kualitas rekomendasi, terutama ketika setiap pengguna hanya memiliki sedikit riwayat interaksi. Contoh peran kedua adalah LLM sebagai pengurut kandidat. #citet(<dai2023uncovering>) membandingkan tiga bentuk _prompt_ pengurutan, yaitu _point-wise_, _pair-wise_, _list-wise_, dan menemukan bahwa _list-wise_ memberi keseimbangan terbaik antara biaya dan kinerja. #citet(<sun2023chatgpt>) juga menunjukkan bahwa LLM dapat mengurutkan ulang kandidat secara _list-wise_ dengan menghasilkan urutan bari dari seluruh kandidat.

Selanjutnya, #citet(<hou2024large>) menemukan bahwa LLM dapat mengurutkan kandidat rekomendasi tanpa pelatihan tambahan. Namun, LLM masih kurang memperhtikan urutan riwayat pengguna dan dipengaruhi oleh posisi serta popularitas kandidat. Masalah tersebut dapat dikurangi dengan _prompt_ yang menekankan interaksi terbaru dan mengurutkan kandidat beberapa kali dalam urutan masukan yang berbeda. Temuan ini menunjukkan bahwa LLM bermanfaat, tetapi perannya perlu dibatas agar biasnya tidak memengaruhi hasil rekomendasi.

Penelitian yang paling dekat dengan penelitian ini adalah penelitian #citet(<sujono2026integrasi>), yang menggabungkan TIFU-KNN dengan LLM untuk memanfaatkan konteks musim pada data belanja Sbermarket. Pada penelitian tersebut, LLM menerima riwayat belanja setiap pelanggan, lalu memilih produk musiman dari kandidat hasil TIFU-KNN. Skor produk yang terpilih dikalikan dengan faktor 1,05 hingga 1,25, yang disebut dengan _soft scaling_, dan _F1-Score_ meningkat hingga 0,48%. Karena hanya 61 dari 881 produk pada data tersebut yang memiliki nama, evaluasi dibatasi menjadi 17 produk musiman yang sebagian besar berupa buah-buahan. Penelitian tersebut menyarankan beberapa pengembangan, di antaranya mencoba cara penggabungan informasi musim selain _soft scaling_ da memperkaya konteks LLM, misal dengan kategori produk dan hari libur.

Ringkasan seluruh penelitian tersebut disajikan pada @tabel-penelitian-terdahulu. Secara umum, penelitian-penelitian tersebut menunjukkan bahwa TIFU-KNN merupakan dasar yang kuat untuk NBR, informasi musim dapat berpotensi untuk meningkatkan kualitas rekomendasi, dan LLM dapat membantuk untuk mengenali produk musiman selama perannya dibatas. Ketiga hal ini menjadi dasar bagi penelitian ini.


  #show figure: set block(breakable: true)
  #show table: set text(size: 9pt)
  #set table.cell(breakable: false)
  #figure(
    table(
      columns: (0.6cm, 1.9cm, 1fr, 1.7cm, 1fr, 1fr),
      inset: 4pt,
      align: left + top,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header(
        [*No*], [*Peneliti & Tahun*], [*Metode*], [*Dataset*], [*Temuan Penelitian*], [*Celah Penelitian*],
      ),
      [1], [Rendle et al. (2010)],
      [FPMC: faktorisasi matriks dan rantai Markov antarkeranjang.],
      [Data toko obat _online_],
      [Menggabungkan selera umum pengguna dan perpindahan antarkeranjang dapat meningkatkan kualitas NBR.],
      [Belum memakai tanggal transaksi dan pola musim.],

      [2], [Yu et al. (2016)],
      [DREAM: _recurrent neural network_ untuk urutan keranjang.],
      [Ta-Feng, T-Mall],
      [Urutan keranjang dapat dipelajari dengan jaringan saraf berulang.],
      [Model kompleks; belum memakai informasi musim.],

      [3], [Hu et al. (2020)],
      [TIFU-KNN: frekuensi pembelian pribadi dengan peluruhan waktu hierarkis dan pencarian tetangga.],
      [Ta-Feng, Dunnhumby, Instacart, ValuedShopper],
      [Mengungguli FPMC dan DREAM pada sebagian besar pengujian.],
      [Bobot waktu hanya dari urutan keranjang sehingga pola musiman tidak diperhatikan.],

      [4], [Li et al. (2023)],
      [Evaluasi ulang metode NBR dengan memisahkan produk ulang dan produk baru.],
      [Ta-Feng, Dunnhumby, Instacart],
      [Peningkatan metode terbaru sebagian besar berasal dari produk ulang.],
      [Berfokus pada evaluasi, tidak menambahkan informasi musim.],

      [5], [Koren (2009)],
      [_Collaborative filtering_ dengan dinamika waktu.],
      [Netflix Prize],
      [Minat pengguna dan popularitas produk berubah seiring waktu.],
      [Diterapkan pada rating film, bukan NBR.],

      [6], [Romanov et al. (2023)],
      [TAIW: TIFU-KNN dengan tanggal transaksi dan jarak antarpembelian setiap produk.],
      [Tiga dataset belanja publik],
      [Lebih baik daripada TIFU-KNN pada ketiga dataset.],
      [Belum memanfaatkan hubungan produk dengan musim atau acara.],

      [7], [Yang et al. (2021)],
      [Relevansi musiman pada pencarian produk _e-commerce_.],
      [Data pencarian Amazon],
      [Fitur musim meningkatkan pembelian pada pengujian langsung.],
      [Diterapkan pada pencarian, bukan NBR.],

      [8], [Wu et al. (2024)],
      [Survei LLM untuk sistem rekomendasi.],
      [-- (survei)],
      [LLM dapat memperkaya pemahaman tentang produk dan pengguna.],
      [Tidak membahas NBR berbasis musim.],

      [9], [Wei et al. (2024)],
      [LLMRec: LLM untuk melengkapi interaksi, atribut produk, dan profil pengguna.],
      [MovieLens, Netflix],
      [Meningkatkan _Recall_ dan NDCG pada data yang jarang.],
      [Diterapkan pada rekomendasi film berbasis graf.],

      [10], [Dai et al. (2023)],
      [ChatGPT sebagai pengurut dengan _prompt point-wise_, _pair-wise_, dan _list-wise_.],
      [Dataset rekomendasi publik dari beberapa domain],
      [_List-wise_ memberi keseimbangan terbaik antara biaya dan kinerja.],
      [Belum membahas NBR dan informasi musim.],

      [11], [Sun et al. (2023)],
      [LLM sebagai pengurut ulang kandidat dengan pembangkitan permutasi.],
      [TREC DL, BEIR],
      [Dapat bersaing dengan pengurut yang dilatih khusus.],
      [Diterapkan pada temu kembali dokumen, bukan rekomendasi keranjang.],

      [12], [Hou et al. (2024)],
      [LLM sebagai pengurut kandidat _zero-shot_ dengan _recency-focused prompting_ dan _bootstrapping_.],
      [MovieLens, Amazon Games],
      [Dapat mengurutkan tanpa pelatihan, tetapi terpengaruh posisi kandidat dan popularitas.],
      [Rentan bias bila LLM mengurutkan langsung tanpa pembatasan kandidat.],

      [13], [Sujono (2026)],
      [TIFU-KNN dengan LLM sebagai pasca-pemrosesan (_soft scaling_ skor produk musiman).],
      [Sbermarket],
      [_F1-Score_ meningkat hingga 0,48%.],
      [Profil dan tetangga tidak berubah; LLM dipanggil per pelanggan; evaluasi hanya pada 17 produk musiman.],
    ),
    caption: [Ringkasan Penelitian Terdahulu],
    supplement: [Tabel],
  ) <tabel-penelitian-terdahulu>
]

== Dasar Teori

Subbab ini menjelaskan konsep dan rumus yang menjadi dasar dalam merancang mengevaluasi metode penelitian. Pembahasan dimulai dari NBR dan TIFU-KNN, dilanjutkan dengan informasi waktu dan pola musiman, LLM, dan teknik _prompting_, kemudian diakhiri dengan metrik evaluasi dan uji signifikansi statistik

=== _Next Basket Recommendation_ (NBR)

NBR adalah tugas untuk memperkirakan sekumpulan produk yang akan dibeli oleh pelanggan pada transaksi berikutnya berdasarkan riwayat keranjang belanjanya @li2023next. Keranjang merupakan kumpulan produk yang dibeli dalam satu transaksi. Berbeda dengan rekomendasi yang hanya menebak satu produk berikutnya, NBR hars menebak beberapa produk sekaligus karena pelanggan umumnya membeli banyak produk dalam satu transaksi.

Secara formal, $I$ menyatakan himpunan seluruh produk dam keranjang $b$ adalah himpunan produk yang dibeli dalam satu transaksi, yaitu $b subset.eq I$. Riwayat pelanggan $u$ ditulis sebagai $H_u = [b_1, b_2, ..., b_n]$ dengan $b_1$ sebagai keranjang paling lama dan $b_n$ sebagai keranjang paling baru. Isi keranjang berikutnya, yaitu $b_(n+1)$, belum diketahui. Oleh karena itu, model NBR menghitung skor untuk setiap produk, lalu menghasilkan daftar $K$ produk dengan skor tertinggi sebagai rekomendasi.

Produk dalam keranjang berikutnya dapat dibagi menjadi dua jenis @li2023next. Produk ulang (_repeat item_) adalah produk yang sudah pernah dibeli oleh pelanggan sebelumnya dan produk baru (_explore item_) adalah produk yang belum pernah dibeli oleh pelanggan.Produk ulang lebih mudah ditebak karena terlihat pada riwayat pelanggan, sedangkan produk baru hanya dapat ditebak dari informai lainnya, misal dari pelanggan yang memiliki riwayat serupa. Karena tingkat kesulitannya berbeda, kedua jenis produk baru perlu dianalisis secara terpisah. Ilustrasi NBR ditunjukkan pad @gambar-ilustrasi-nbr 
#figure(
  {
    set par(first-line-indent: 0pt, justify: false, spacing: 0.5em)
    set text(size: 10pt)
    let kotak(isi) = rect(width: 100%, inset: 6pt, radius: 3pt, isi)
    grid(
      columns: (1fr, 0.6cm, 2.3cm, 0.6cm, 3.4cm),
      row-gutter: 4pt,
      align: center + horizon,
      kotak[
        *Riwayat Keranjang* ($H_u$)
        #v(2pt)
        #grid(
          columns: (1fr, 1fr, 1fr),
          gutter: 4pt,
          kotak[$b_1$ \ cangkir \ piring],
          kotak[$b_2$ \ cangkir \ tas belanja],
          kotak[$b_3$ \ piring \ hiasan Natal],
        )
      ],
      [→],
      kotak[*Model NBR*],
      [→],
      kotak[*Daftar Rekomendasi* \ 1. cangkir \ 2. piring \ 3. tas belanja],
      [], [], [], [], [↕ _dibandingkan_],
      [], [], [], [], kotak[*Keranjang Aktual* ($b_4$) \ cangkir (ulang) \ piring (ulang) \ tempat lilin (baru)],
    )
  },
  caption: [Ilustrasi _Next Basket Recommendation_],
  kind: image,
  supplement: [Gambar],
) <gambar-ilustrasi-nbr>

Pada @gambar-ilustrasi-nbr, riwayat pelanggan terdiri atas tiga keranjang. Model NBR membaca riwayat tersebut dan menghasilkan daftar tiga produk, yaitu cangkir, piring, dan tas belanja. Daftar ini kemudian dibandingkan dengan keranjang yang benar-benar dibeli, yaitu $b_4$. Cangkir dan piring merupakan produk ykang yang berhasil ditebak. Tempat lilin merupakan produk baru yang tidak terdapat dalam daftar, sedangkan tas belanja direkomendasikan tetapi tidak dibeli. Perbandingan seperti ini menjadi dasar perhitungan metrik evaluasi yang dijelaskan pada bagian akhir subbab ini.

=== _Temporal Item Frequency-based User-kNN_ (TIFU-KNN)

TIFU-KNN adalah metode NBR yang menggabungkan dua pola pembelian @hu2020modeling. Pola pertama adalah pola pembelian berulang, yaitu kecenderungan pelanggan untuk membeli kembali produk yang sering dibelinya. Pola kedua adalah pola pembelian kolaboratif, yaitu kecenderungan pelanggan membeli produk yang juga dibeli oleh pelanggan lain dengan kebiasaan serupa. Nama metode ini menggabarkan kedua bagian tersebut. _Temporal Item Frequency_ menyatakan frekuensi pembelian produk yang diberi bobot waktu, sedangkan _User-kNN_ menyatakan pencarian $k$ pelanggan yang paling mirip. Perhitungan TIFU-KNN terdiri dari tiga bagian berikut.

#subjudul[a. Profil Pelanggan Berbasis Frekuensi dan Waktu]

Setiap keranjang ditulis sebagai vektor biner, dengan $x_(b,i) = 1$ jika produk $i$ terdapat dalam keranjang $b$ dan $x_(b,i) = 0$ jika tidak. Jika seluruh vektor keranjang dijumlahkan, maka diperoleh frekuensi pembelian pribadi (_Personalized Item Frequency_, PIF), yaitu berapa kali pelanggan membeli setiap produk. Namun, penjumlahan biasa menganggap keranjang lama sama penting dengan keranjang baru, padahal kebutuhan pelanggan dapat berubah.

Oleh karena itu, TIFU-KNN memberi bobot yang lebih kecil pada keranjang yang lebih lama melalui peluruhan waktu hierarkis @hu2020modeling. Riwayat dibagi menjadi $m$ kelompok keranjang berurutan. Setiap keranjang dikalikan dengan faktor peluruhan keranjang $r_b$ sebanyak jaraknya dari keranjang terbaru, dan setiap kelompok  dikalikan dengan faktor peluruhan kelompok $r_g$ sebanyak jaraknya dari kelompok terbaru, dengn $0 < r_b, r_g <= 1$. Bobot tersebut juga dibagi dengan ukuran kelompok dan jumlah kelompok, sehingga profil pelanggan berupa rata-rata berbobot. umus lengkap bobot ini dijelaskan pada Bab 3. Setelah bobot keranjang $w_b$ diperoleh, nilai produk $i$ pada profil pelanggan $u$ dijitung dengan @eq-profil-pelanggan

$ p_(u,i) = sum_(b in H_u) w_b x_(b,i) $ <eq-profil-pelanggan>

#lanjut[Simbol $p_(u,i)$ menyatakan nilai produk $i$ pada profil pelanggan $u$. Nilainya besar jika produk tersebut sering dibeli dan muncul pada keranjang yang baru. Seluruh nilai $p_(u,i)$ untuk satu pelanggan membentuk vektor profil yang digunakan pada tahap berikutnya. Contoh pembentukan profil ditunjukkan pada gambar profil-tifu]

#figure(
  image("../../assets/figures/gambar-2-tifu-pola-berulang.png", width: 100%),
  caption: [Contoh Pembentukan Profil Pelanggan pada TIFU-KNN],
  placement: auto,
) <gambar-profil-tifu>

Pada @gambar-profil-tifu, pelanggan memiliki enam keranjang yang dibagi menjadi tiga kelompok, dengan $r_b$ sebesar 0,9 dan $r_g$ sebesar 0,7. Keranjang keenam merupakan keranjang terbaru pada kelompok terbaru, sehingga bobotnya adalah 1 dibagi ukuran kelompok (2) dan jumlah kelompok (3), yaitu 0,167. Keranjang kelima berjarak satu keranjang dari keranjang terbaru, sehingga bobotnya 0,9 × 0,167 = 0,150. Keranjang keempat berada pada kelompok kedua dan berjarak dua keranjang dari keranjang terbaru, sehingga bobotnya 0,9² × 0,7 × 0,167 = 0,095. Nilai profil diperoleh dengan menjumlahkan bobot keranjang yang memuat produk tersebut. Sebagai contoh, tas belanja pada keranjang pertama, kedua, dan ketiga, sehingga nilainya 0,048 + 0,054 + 0,085 = 0,187.

Lilin memperoleh nilai tertinggi, yaitu 0,544, karena dibeli pada lima keranjang dan sering muncul pada keranjang terbaru. Sebaliknya, hiasan Natal hanya dibeli pada Oktober dan November 2010, sehingga nilainya paling kecil, yaitu 0,102. Padahal, rekomendasi dibuat untuk November 2011, yaitu menjelang Natal ketika hiasan tersebut kembali dibutuhkan. Contoh ini menunjukkan bahwa bobot TIFU-KNN hanya mengikuti urutan keranjang dan belum memperhatikan musim.

#subjudul[b. Pencarian Tetangga dengan _k-Nearest Neighbors_ (kNN)]

Pola kolaboratif diperoleh dengan mencari $k$ tetangga terdekat(_k-Nearest Neighbors_, kNN). Pendekatan ini termasuk _user-based collaborative filtering_, yaitu pendekatan yang menganggap pelanggan dengan riwayat serupa memiliki minat yang serupa pula @aggarwal2016recommender. Kedekatan dua pelanggan dihitung dari vektor profilnya dan dapat dinyatakan dengan dua cara. Cara pertama adalah ukuran kemiripan (_similarity_). Semakin besar nilainya, semakin mirip kedua pelanggan, sehingga tetangga dipilih dari nilai tebesar. Cara kedua adalah ukuran jarak (_distance_). Semakin kecil nilainya, semakin mirip kedua pelanggan, sehingga tetangga dipilih dari nilai terkecil. Ukuan kemiripan daapat diubah menjadi ukuran jarak dengan mengurangkan nilainya dari 1. Penelitian ini menunjukkan tiga ukuran jarak yang juga diuji oleh #citet(<sujono2026integrasi>), yaitu sebagai berikut.

#subsubjudul[i. Jarak Euclidean]
Jarak Euclidean adalah panjang garis lurus antara dua profil seperti pada @eq-jarak-eculidean. Ukuran ini digunakan pada TIFU-KNN asli @hu2020modeling

$ d_"euc" (u, v) = sqrt(sum_(i in I_t) (p_(u,i) - p_(v,i))^2) $ <eq-jarak-euclidean>

#lanjut[Simbol $u$ dam $v$ menyatakan dua pelanggan, sedangkan $I_t$ menyatakan katalog produk seblum waktu rekomendasi $t$. Karena memperhitungkan besar setiap nilai, jarak Euclidean dipengaruhi oleh banyaknya belanja pelanggan. Pelanggan yang berbelanja sangat banyak dapat terlihat jauh dari pelanggan yang berbelanja sedikit, meskipun pola belanjanya sama]

#subsubjudul[ii. Jarak _Cosine_]
Jarak _cosine_ adalah satu dikurangi _cosine similarity_, seperti pada @eq-jarak-cosine @aggarwal2016rcommender. Ukuran ini membandingkan arah atau pola profil, sehingga dua pelanggan dengan pola belanja yang sama dianggap mirip meskipun jumlah belanjanya berbeda.

$ d_"cos" (u, v) = 1 - (sum_(i in I_t) p_(u,i) p_(v,i)) / (sqrt(sum_(i in I_t) p_(u,i)^2) sqrt(sum_(i in I_t) p_(v,i)^2)) $ <eq-jarak-cosine>

#lanjut[Rumus ini memuat dua ukuran yang berbeda. Bagian pecahan pada @eq-jarak-cosine adalah _cosine similarity_, yaitu ukuran kemiripan. Nilainya 1 jika kedua profil memiliki pola yang sama persis dan 0 jika kedua pelanggan tidak pernah membeli produk yang sama. Karena tetangga dipilih dari jarak terkecil, kemiripan tersebut diubah menjadi jarak dengan cara mengurangkannya dari 1, sehingga nilainya menjadi terbalik. Jarak _cosine_ bernilai 0 untuk dua pelanggan dengan pola yang sama dan bernilai 1 untuk dua pelanggan yang tidak memiliki produk yang sama.]

#subsubjudul[iii. Jarak Jaccard]

Jarak Jaccard hanya membandingkan himpunan produk yang pernah dibeli, tanpa memperhatikan bobotnya, seperti pada @eq-jarak-jaccard @aggarwal2016recommender

$ d_"jac" (u, v) = 1 - abs(A_u inter A_v) / abs(A_u union A_v), quad A_u = {i in I_t : p_(u,i) > 0} $ <eq-jarak-jaccard>

#lanjut[Simbol $A_u$ menyatakan himpunan produk yang pernah dibeli pelanggan $u$, yaitu produk dengan $p_(u,i) > 0$. Pembilang menghitung produk yang dibeli oleh kedua pelanggan, sedangkan penyebut menghitung seluruh produk yang dibeli oleh salah satu atau kedua pelanggan.]

Perbedaan ketiga ukuran dapat dilihat dari contoh berikut. Misalkan katalog hanya berisi tiga produk. Profil pelanggan $u$ adalah (0,4; 0,2; 0), pelanggan $v$ adalah (0,2; 0,2; 0,1), dan pelanggan $w$ adalah (0,8; 0,4; 0). Pelanggan $w$ membeli produk yang sama dengan pola yang sama seperti 

=== Informasi Waktu dan Pola Musiman

Sistem rekomendasi yang memanfaatkan informasi waktu disebut _time-aware recommender system_ @campos2014time. Informasi waktu penting karena minat pengguna dan popularitas produk berubah dari waktu ke waktu @koren2009collaborative. Salah satu bentuk perubahan tersebut adalah pola musiman, yaitu pola yang dipengaruhi waktu dalam satu tahun dan berulang dengan periode yang tetap @hyndman2021forecasting. Contohnya, penjualan hiasan Natal selalu naik pada akhir tahun dan turun pada pertengahan tahun.

Pembagian musim dalam penelitian ini mengikuti musim meteorologi Inggris @metoffice2012seasons, yaitu musim dingin (Desember--Februari), musim semi (Maret--Mei), musim panas (Juni--Agustus), dan musim gugur (September--November). Acara tahunan yang dipertimbangkan adalah Tahun Baru (1 Januari), Valentine (14 Februari), Hari Ibu atau _Mothering Sunday_ (21 hari sebelum Paskah), Paskah (mengikuti kalender Paskah Barat), Hari Ayah (Minggu ketiga bulan Juni), Halloween (31 Oktober), Bonfire Night (5 November), Natal (25 Desember), dan Boxing Day (26 Desember). Untuk memanfaatkan musim dan acara tersebut, penelitian ini memakai dua konsep berikut.

#subjudul[a. Kernel Gaussian untuk Kedekatan Waktu]

Kedekatan dua waktu dapat diubah menjadi nilai antara 0 dan 1 menggunakan kernel Gaussian @bishop2006pattern, seperti pada @eq-kernel-gaussian. Simbol $Delta$ menyatakan selisih waktu dan $sigma$ menyatakan lebar kernel, yaitu seberapa cepat nilai menurun ketika selisih waktu bertambah.

$ phi_sigma (Delta) = exp(- Delta^2 / (2 sigma^2)) $ <eq-kernel-gaussian>

#lanjut[Jika kedua waktu sama ($Delta = 0$), nilainya 1. Semakin jauh selisihnya, nilainya semakin mendekati 0. Sebagai contoh, dengan $sigma = 30$ hari, selisih 30 hari menghasilkan sekitar 0,61 dan selisih 60 hari menghasilkan sekitar 0,14. Karena musim berulang setiap tahun, selisih waktu dapat diukur terhadap tanggal yang sama pada tahun-tahun sebelumnya. Dengan cara ini, keranjang yang dibeli sekitar bulan yang sama tahun lalu dianggap dekat dengan waktu rekomendasi.]

#subjudul[b. Indeks Musiman, _Lift_, dan Penyusutan]

Pada dekomposisi deret waktu multiplikatif, indeks musiman menyatakan perbandingan nilai suatu periode dengan nilai rata-ratanya @hyndman2021forecasting. Nilai di atas 1 berarti periode tersebut lebih ramai daripada biasanya, sedangkan nilai di bawah 1 berarti lebih sepi. Pada data transaksi, perbandingan serupa dapat dihitung sebagai _lift_, yaitu porsi kemunculan produk dengan label tertentu pada suatu bulan dibagi porsi rata-ratanya pada seluruh bulan. Sebagai contoh, jika produk Natal rata-rata mengisi 4% dari seluruh pembelian tetapi pada bulan Oktober mengisi 11%, _lift_ Natal pada bulan Oktober sekitar 2,7.

Bulan yang datanya sedikit dapat menghasilkan _lift_ yang ekstrem hanya karena kebetulan. Untuk mengatasinya, porsi bulanan disusutkan (_shrinkage_) ke arah porsi rata-rata dengan menambahkan sejumlah pengamatan semu. Cara ini sama dengan pemakaian prior Beta pada estimasi proporsi @bishop2006pattern. Jika data pada suatu bulan banyak, hasilnya hampir sama dengan porsi aslinya. Jika datanya sedikit, hasilnya tertarik ke arah rata-rata sehingga _lift_ mendekati 1.

=== _Large Language Model_ (LLM)

LLM adalah model bahasa berukuran sangat besar yang dilatih dengan data teks dalam jumlah sangat banyak @zhao2023survey. Sebagian besar LLM dibangun dengan arsitektur _Transformer_ @vaswani2017attention. Karena dilatih dengan teks dari berbagai sumber, LLM memiliki pengetahuan umum yang luas, termasuk pengetahuan bahwa suatu produk berkaitan dengan musim atau acara tertentu, misalnya bahwa _advent calendar_ berkaitan dengan Natal.

LLM dapat diarahkan untuk mengerjakan tugas baru hanya melalui instruksi teks yang disebut _prompt_, tanpa perlu dilatih ulang @liu2023pretrain. Tugas dapat diberikan tanpa contoh jawaban (_zero-shot_) atau dengan beberapa contoh jawaban (_few-shot_) @brown2020language. Keluaran LLM juga dapat dibatasi agar mengikuti format _JavaScript Object Notation_ (JSON) tertentu @willard2023efficient, sehingga hasilnya dapat dibaca dan diperiksa secara otomatis oleh program.

Dalam sistem rekomendasi, LLM dapat berperan sebagai penyedia informasi tambahan, misalnya untuk melengkapi atribut produk @wu2024survey @wei2024llmrec, atau sebagai pengurut produk secara langsung. Peran kedua memiliki kelemahan karena hasil pengurutan dapat dipengaruhi posisi kandidat dan popularitas produk @hou2024large. Oleh karena itu, penelitian ini memakai LLM dalam dua peran yang dibatasi.

+ *Pada mesin rekomendasi*, LLM hanya memberi label musim dan acara pada setiap produk berdasarkan nama produk. Skor rekomendasi tetap dihitung oleh TIFU-KNN.
+ *Pada _dashboard_*, LLM hanya mengurutkan ulang kandidat teratas hasil metode usulan dan memberi alasan singkat. LLM tidak dapat menambahkan produk baru di luar kandidat.

=== Teknik _Prompting_

Teknik _prompting_ adalah cara menyusun masukan teks agar LLM mengerjakan tugas tertentu tanpa mengubah parameter model @liu2023pretrain @schulhoff2024prompt. Hasil LLM sangat bergantung pada cara _prompt_ disusun, sehingga teknik yang dipakai perlu dijelaskan dan didasarkan pada penelitian sebelumnya. Penelitian ini memakai teknik-teknik berikut.

#subjudul[a. Instruksi Sistem _Zero-shot_ dengan Peran dan Aturan]

_Prompt zero-shot_ hanya berisi uraian tugas tanpa contoh jawaban @brown2020language. Uraian tersebut biasanya memuat peran yang harus dijalankan model, definisi keluaran yang diharapkan, dan aturan yang harus dipatuhi @schulhoff2024prompt. Teknik ini dipilih karena contoh jawaban dapat membuat keluaran LLM condong meniru contoh tersebut, sedangkan definisi label dan aturan keluaran dapat ditulis dengan jelas tanpa contoh.

#subjudul[b. Pengurutan _List-wise_ dan _Recency-focused Prompting_]

Pada pengurutan _list-wise_, LLM menerima seluruh kandidat sekaligus dan mengembalikan urutan lengkapnya dalam satu jawaban @dai2023uncovering @sun2023chatgpt. Cara ini lebih hemat daripada meminta LLM menilai kandidat satu per satu atau berpasangan. Masalahnya, LLM kurang memperhatikan urutan riwayat pengguna. Untuk mengatasinya, #citet(<hou2024large>) menyusun riwayat secara kronologis lalu menambahkan satu kalimat yang secara khusus menyebut interaksi terbaru. Teknik ini disebut _recency-focused prompting_.

#subjudul[c. _Bootstrapping_ Urutan Kandidat dan Agregasi Borda]

LLM cenderung lebih memperhatikan informasi yang berada di awal atau di akhir masukan @liu2024lost. Akibatnya, posisi kandidat di dalam _prompt_ dapat memengaruhi hasil pengurutan @hou2024large. #citet(<hou2024large>) mengurangi bias ini dengan meminta LLM mengurutkan kandidat beberapa kali dengan urutan masukan yang diacak, lalu menggabungkan hasilnya. Penggabungan dilakukan dengan hitungan Borda @dwork2001rank seperti pada @eq-borda. Simbol $Z$ menyatakan jumlah permintaan, $n_c$ jumlah kandidat, dan $rho_z (i)$ posisi produk $i$ (dimulai dari 1) pada hasil permintaan ke-$z$.

$ "Borda"(i) = sum_(z=1)^Z (n_c - rho_z (i) + 1) $ <eq-borda>

#lanjut[Produk di posisi pertama mendapat nilai $n_c$, produk di posisi kedua mendapat $n_c - 1$, dan seterusnya. Nilai dari semua permintaan dijumlahkan, lalu produk diurutkan dari nilai Borda terbesar. Untuk mengetahui apakah LLM hanya mengikuti urutan masukan, dihitung Kendall $tau$ antara posisi kandidat pada masukan dan posisi pada keluaran, seperti pada @eq-tau-posisi. Simbol $n_s$ dan $n_d$ menyatakan jumlah pasangan kandidat yang urutannya searah dan berlawanan.]

$ tau_"pos" = (n_s - n_d) / (n_c (n_c - 1) \/ 2) $ <eq-tau-posisi>

#lanjut[Nilai yang mendekati 1 berarti LLM sekadar menyalin urutan masukan, sedangkan nilai sekitar 0 berarti urutan masukan tidak memengaruhi keluaran.]

#subjudul[d. Keluaran Terstruktur dan Pemisahan Data dari Instruksi]

Pembangkitan terpandu (_guided generation_) membatasi token yang boleh dihasilkan LLM agar keluarannya mengikuti skema JSON atau tata bahasa tertentu @willard2023efficient. Dengan cara ini, bentuk keluaran dapat dikendalikan, misalnya ID yang boleh dipilih hanya ID kandidat dan jumlahnya harus sama dengan jumlah kandidat. Banyak layanan LLM melalui _Application Programming Interface_ (API) sudah menyediakan fitur ini. Walaupun demikian, keluaran tetap diperiksa kembali oleh program.

Selain itu, teks dari pihak luar seperti nama produk dapat berisi kalimat yang terbaca sebagai perintah oleh LLM. Serangan ini disebut _indirect prompt injection_ @greshake2023not. Untuk mencegahnya, instruksi sistem menyatakan dengan jelas bahwa masukan pengguna adalah data, bukan instruksi, dan setiap keluaran divalidasi oleh program sebelum dipakai.

=== Metrik Evaluasi

Evaluasi dilakukan dengan membandingkan daftar rekomendasi dengan keranjang yang benar-benar dibeli pelanggan. Penelitian ini menggunakan dua metrik, yaitu _Recall_\@K dan NDCG\@K, yang juga digunakan oleh #citet(<hu2020modeling>). Nilai $K$ menyatakan jumlah produk teratas yang dinilai, karena dalam praktik pelanggan hanya melihat beberapa produk teratas.

#subjudul[a. _Recall_\@K]

_Recall_\@K mengukur berapa bagian dari keranjang aktual yang berhasil ditemukan di dalam $K$ rekomendasi teratas, seperti pada @eq-recall. Simbol $P_u^K$ menyatakan himpunan $K$ produk teratas untuk pelanggan $u$ dan $T_u$ menyatakan keranjang aktual.

$ "Recall@"K = abs(P_u^K inter T_u) / abs(T_u) $ <eq-recall>

#lanjut[Metrik ini hanya melihat apakah produk yang benar masuk ke dalam daftar, tanpa memperhatikan posisinya di dalam daftar.]

#subjudul[b. _Normalized Discounted Cumulative Gain_ (NDCG\@K)]

NDCG\@K memberi nilai lebih besar jika produk yang benar berada di urutan atas @jarvelin2002cumulated. Perhitungannya dimulai dari _Discounted Cumulative Gain_ (DCG) pada @eq-dcg. Nilai $"rel"_j$ adalah 1 jika produk pada peringkat ke-$j$ terdapat dalam keranjang aktual dan 0 jika tidak. Pembagi $log_2(j + 1)$ membuat produk benar di posisi bawah mendapat nilai yang lebih kecil.

$ "DCG@"K = sum_(j=1)^K "rel"_j / (log_2(j + 1)) $ <eq-dcg>

#lanjut[Agar nilainya dapat dibandingkan antarpelanggan yang ukuran keranjangnya berbeda, DCG dibagi dengan nilai DCG terbaik yang mungkin dicapai (_Ideal Discounted Cumulative Gain_, IDCG), seperti pada @eq-ndcg.]

$ "NDCG@"K = ("DCG@"K) / (sum_(j=1)^(min(K, abs(T_u))) 1 / (log_2(j + 1))) $ <eq-ndcg>

#lanjut[Sebagai contoh, pada @gambar-ilustrasi-nbr dua dari tiga produk aktual ditemukan sehingga _Recall_\@3 = 0,667. Produk yang benar berada di posisi pertama dan kedua, sehingga DCG\@3 sekitar 1,631, IDCG\@3 sekitar 2,131, dan NDCG\@3 sekitar 0,765. Jika tas belanja berada di posisi kedua dan piring di posisi ketiga, _Recall_\@3 tetap 0,667, tetapi NDCG\@3 turun menjadi sekitar 0,704. Contoh ini menunjukkan bahwa NDCG\@K juga menilai urutan, bukan hanya keberadaan produk. Kedua metrik bernilai 0 sampai 1, dan nilai yang lebih besar menunjukkan hasil yang lebih baik.]

=== Uji Signifikansi Statistik

Selisih rata-rata metrik antara dua metode dapat muncul hanya karena kebetulan. Oleh karena itu, perbandingan perlu disertai uji signifikansi @smucker2007comparison. Karena kedua metode dinilai pada pelanggan dan bulan yang sama, perbandingan dilakukan secara berpasangan. Untuk setiap pasangan dihitung selisih $delta_(u,e)$, misalnya NDCG\@20 metode usulan dikurangi NDCG\@20 TIFU-KNN dasar untuk pelanggan $u$ pada bulan evaluasi $e$. Statistik uji $T$ adalah rata-rata selisih pada setiap bulan yang kemudian dirata-ratakan lagi antarbulan.

#subjudul[a. Uji Acak Berpasangan]

#citet(<smucker2007comparison>) menunjukkan bahwa uji acak (_randomization test_) lebih dapat diandalkan daripada uji peringkat bertanda Wilcoxon @wilcoxon1945individual dan uji tanda pada evaluasi sistem temu kembali. Gagasannya sederhana. Jika kedua metode sebenarnya sama baiknya, tanda selisih setiap pelanggan (positif atau negatif) dapat ditukar tanpa mengubah kesimpulan. Uji acak mengulang penukaran tanda secara acak sebanyak $B$ kali, menghitung statistik $T^((s))$ pada setiap pengulangan, lalu menghitung nilai _p_ dengan @eq-uji-acak @efron1993introduction.

$ p = (1 + sum_(s=1)^B bb(1)[abs(T^((s))) >= abs(T)]) / (1 + B) $ <eq-uji-acak>

#lanjut[Fungsi $bb(1)[dot]$ bernilai 1 jika kondisi di dalamnya benar dan 0 jika tidak. Nilai _p_ yang kecil berarti selisih sebesar $T$ jarang muncul secara kebetulan. Karena seorang pelanggan dapat muncul pada beberapa bulan, tanda ditukar per pelanggan, bukan per pasangan, sehingga keterkaitan antarbulan pada pelanggan yang sama tetap diperhitungkan.]

#subjudul[b. Selang Kepercayaan _Bootstrap_]

Nilai _p_ hanya menunjukkan apakah selisih signifikan, tetapi tidak menunjukkan seberapa besar selisihnya. Besar selisih dinyatakan dengan selang kepercayaan _bootstrap_ 95% @efron1993introduction. Pelanggan diambil ulang secara acak dengan pengembalian, statistik $T$ dihitung pada setiap sampel ulang, lalu persentil ke-2,5 dan ke-97,5 dari seluruh nilai $T$ dijadikan batas bawah dan batas atas selang.

#subjudul[c. Koreksi Holm untuk Perbandingan Berganda]

Jika banyak pasangan metode diuji sekaligus, peluang memperoleh hasil signifikan secara kebetulan ikut meningkat. Koreksi Holm mengatasi hal ini dengan mengurutkan $J$ nilai _p_ dari yang terkecil, lalu menyesuaikannya dengan @eq-holm @holm1979simple.

$ p_((l))^"Holm" = min(1, max_(j' <= l) (J - j' + 1) p_((j'))) $ <eq-holm>

#lanjut[Simbol $p_((l))$ menyatakan nilai _p_ pada urutan ke-$l$. Sebagai contoh, tiga nilai _p_ sebesar 0,01; 0,02; dan 0,04 menjadi 0,03; 0,04; dan 0,04 setelah koreksi. Perbandingan dinyatakan signifikan jika nilai _p_ terkoreksi lebih kecil dari 0,05.]

=== Kesepakatan Label

Label produk yang dihasilkan LLM maupun aturan kata kunci dapat keliru. Pada data nyata, label yang benar tidak tersedia, sehingga kualitas label tidak dapat dihitung secara langsung. Sebagai gantinya, tingkat kesepakatan antara dua sumber label diukur dengan Cohen's kappa pada @eq-kappa @cohen1960coefficient. Simbol $p_o$ menyatakan proporsi produk yang labelnya sama menurut kedua sumber, sedangkan $p_e$ menyatakan proporsi kesepakatan yang diharapkan muncul secara kebetulan.

$ kappa = (p_o - p_e) / (1 - p_e) $ <eq-kappa>

#lanjut[Nilai $kappa = 1$ berarti kedua sumber selalu sepakat, sedangkan nilai 0 berarti kesepakatannya tidak lebih baik daripada kebetulan. Ukuran ini lebih tepat daripada persentase kesepakatan biasa, karena sebagian besar produk tidak musiman. Jika kedua sumber sama-sama memberi label "tidak musiman" pada hampir semua produk, persentase kesepakatan akan tinggi walaupun keduanya jarang sepakat pada produk musiman.]

== Dataset

Data yang digunakan dalam penelitian ini adalah dataset Online Retail II yang tersedia secara publik di UCI Machine Learning Repository @chen2012online. Dataset ini berisi transaksi sebuah toko _online_ di Inggris yang menjual berbagai barang hadiah dan perlengkapan untuk banyak acara, seperti hiasan Natal, perlengkapan pesta, dan dekorasi rumah. Sebagian besar pelanggannya adalah pedagang grosir yang membeli barang untuk dijual kembali @chen2012data. Transaksi tercatat dari 1 Desember 2009 sampai 9 Desember 2011 dan disimpan dalam dua lembar Excel, yaitu _Year 2009-2010_ dan _Year 2010-2011_. Secara keseluruhan, dataset ini berisi 1.067.371 baris transaksi dari 53.628 faktur, 5.305 kode produk, dan 5.942 pelanggan. Setiap baris mencatat satu produk pada satu faktur dengan delapan atribut yang dijelaskan pada @tabel-atribut-dataset.

#[
  #show table: set text(size: 10pt)
  #figure(
    table(
      columns: (2.6cm, 1fr),
      align: left + top,
      inset: 5pt,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header([*Atribut*], [*Keterangan*]),
      [_Invoice_], [Nomor faktur. Nomor yang diawali huruf C menandai faktur pembatalan.],
      [_StockCode_], [Kode produk.],
      [_Description_], [Nama produk dalam bahasa Inggris, ditulis dengan huruf besar.],
      [_Quantity_], [Jumlah unit produk yang dibeli pada faktur tersebut.],
      [_InvoiceDate_], [Tanggal dan jam transaksi.],
      [_Price_], [Harga satuan produk dalam pound sterling.],
      [_Customer ID_], [Nomor unik pelanggan.],
      [_Country_], [Negara tempat pelanggan berada.],
    ),
    caption: [Atribut Dataset Online Retail II],
    supplement: [Tabel],
  ) <tabel-atribut-dataset>
]

Dataset ini dipilih karena tiga alasan. Pertama, setiap transaksi memiliki tanggal dan jam yang lengkap, sehingga pembelian dapat dikelompokkan menjadi keranjang dan dapat dihitung jaraknya terhadap tanggal yang sama pada tahun sebelumnya. Kedua, rentang waktunya sekitar dua tahun, sehingga sebagian besar bulan pada tahun 2011 memiliki bulan yang sama pada tahun sebelumnya di dalam riwayat. Ketiga, setiap kode produk memiliki nama produk. Hal ini berbeda dengan dataset Sbermarket pada penelitian #citet(<sujono2026integrasi>) yang hanya memiliki nama untuk 61 dari 881 produk. Dengan tersedianya nama untuk seluruh produk, LLM dapat memberi label musim dan acara pada seluruh katalog, sehingga evaluasi tidak perlu dibatasi pada sebagian kecil produk. Banyaknya produk bertema musim dan acara, seperti produk Natal, Paskah, Valentine, dan Halloween, juga membuat dataset ini sesuai untuk meneliti pola musiman.

Walaupun demikian, dataset ini memiliki beberapa keterbatasan yang perlu diperhatikan.

+ Dataset tidak memuat profil pelanggan seperti usia, jenis kelamin, atau lokasi rinci, sehingga rekomendasi hanya dapat dibuat dari riwayat transaksi.
+ Dataset tidak memuat kategori produk. Satu-satunya informasi tentang produk adalah nama produk yang singkat, sehingga label musim dan acara perlu dibuat sendiri dari nama tersebut.
+ Satu kode produk dapat memiliki beberapa variasi penulisan nama, sehingga nama produk perlu dirapikan dan dipilih salah satunya.
+ Data mentah memuat transaksi dari banyak negara, baris tanpa _Customer ID_, baris duplikat, faktur pembatalan, serta kode yang bukan produk, seperti ongkos kirim dan diskon. Data tersebut perlu dibersihkan sebelum digunakan, dan tahapannya dijelaskan pada Bab 3.
+ Karena data hanya mencakup sekitar dua tahun, sebagian besar bulan uji hanya memiliki satu tahun sebelumnya sebagai acuan musim. Oleh karena itu, pola musiman yang dapat dipelajari masih terbatas.
+ Sebagian besar pelanggan adalah pedagang grosir, sehingga waktu pembelian produk musiman cenderung lebih awal daripada hari rayanya. Pola ini dapat berbeda dengan pola belanja pelanggan perorangan.
