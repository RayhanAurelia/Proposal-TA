// ============================================================
// BAB 2: Tinjauan Pustaka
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

Bab ini membahas penelitian terdahulu yang berkaitan dengan penelitian ini, teori yang menjadi dasar perancangan metode, serta dataset yang digunakan. Kajian penelitian terdahulu digunakan untuk menunjukkan posisi penelitian ini di antara penelitian lain, sedangkan dasar teori digunakan sebagai acuan dalam merancang dan mengevaluasi metode pada Bab 3.

== Hasil Penelitian Terdahulu

Kajian penelitian terdahulu dilakukan untuk mengetahui metode yang telah digunakan pada NBR, informasi yang dimanfaatkan oleh metode tersebut, serta bagian yang belum banyak diteliti. Penelitian yang dikaji dibagi menjadi empat kelompok, yaitu metode NBR berbasis frekuensi pembelian, pemanfaatan informasi waktu dan musim, pemanfaatan LLM pada sistem rekomendasi, dan penelitian sebelumnya yang menggabungkan TIFU-KNN dengan LLM.

Kelompok petama berkaitan dengan metode NBR.#citet(<rendle2010factorizing>)

#[
  #show figure: set block(breakable: true)
  #show table: set text(size: 9pt)
  #set table.cell(breakable: false)
  #figure(
    table(
      columns: (0.7cm, 2.2cm, 1fr, 1fr, 1fr),
      inset: 4pt,
      align: left + top,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header(
        [*No*], [*Peneliti & Tahun*], [*Metode*], [*Temuan Penelitian*], [*Celah Penelitian*],
      ),
      [1], [Hu et al. (2020)],
      [TIFU-KNN: frekuensi pembelian pribadi dengan peluruhan waktu hierarkis dan pencarian tetangga.],
      [Mengungguli FPMC dan DREAM pada sebagian besar pengujian di empat dataset.],
      [Bobot waktu hanya dari urutan keranjang sehingga pola musiman tidak diperhatikan.],

      [2], [Li et al. (2023)],
      [Evaluasi ulang metode NBR dengan memisahkan produk ulang dan produk baru.],
      [Peningkatan metode terbaru sebagian besar berasal dari produk ulang.],
      [Berfokus pada evaluasi, tidak menambahkan informasi musim.],

      [3], [Romanov et al. (2023)],
      [TAIW: TIFU-KNN dengan _timestamp_ dan jarak antarpembelian setiap produk.],
      [Unggul sekitar 3--8% pada tiga dataset.],
      [Belum memanfaatkan hubungan produk dengan musim atau acara.],

      [4], [Yang et al. (2021)],
      [Relevansi musiman pada pencarian produk _e-commerce_.],
      [Fitur musim meningkatkan pembelian pada pengujian langsung.],
      [Diterapkan pada pencarian, bukan NBR.],

      [5], [Wu et al. (2024)],
      [Survei LLM untuk sistem rekomendasi.],
      [LLM memperkaya pemahaman item dan pengguna.],
      [Tidak membahas NBR berbasis musim.],

      [6], [Wei et al. (2024)],
      [LLMRec: LLM untuk melengkapi interaksi, atribut item, dan profil pengguna.],
      [Meningkatkan _Recall_ dan NDCG pada data yang jarang.],
      [Diterapkan pada rekomendasi film berbasis graf.],

      [7], [Dai et al. (2023)],
      [ChatGPT sebagai pengurut dengan _prompt_ _point-wise_, _pair-wise_, dan _list-wise_.],
      [_List-wise_ memberi keseimbangan terbaik antara biaya dan kinerja.],
      [Belum membahas NBR dan informasi musim.],

      [8], [Sun et al. (2023)],
      [LLM sebagai pengurut ulang kandidat dengan pembangkitan permutasi.],
      [Bersaing dengan, bahkan melampaui, pengurut terlatih pada tolok ukur temu kembali.],
      [Diterapkan pada temu kembali dokumen, bukan rekomendasi keranjang.],

      [9], [Hou et al. (2024)],
      [LLM sebagai pengurut kandidat secara _zero-shot_ dengan _recency-focused prompting_ dan _bootstrapping_.],
      [Dapat mengurutkan tanpa pelatihan, tetapi bias posisi dan popularitas.],
      [Rentan bias bila LLM mengurutkan produk secara langsung tanpa pembatasan kandidat.],

      [10], [Sujono (2026)],
      [TIFU-KNN dengan LLM sebagai pasca-pemrosesan (_soft scaling_ skor produk musiman).],
      [_F1-Score_ meningkat hingga 0,48% pada data Sbermarket.],
      [Profil dan tetangga tidak berubah; LLM dipanggil per pelanggan; evaluasi pada 17 produk musiman.],
    ),
    caption: [Ringkasan Penelitian Terdahulu],
    supplement: [Tabel],
  ) <tabel-penelitian-terdahulu>
]

Berdasarkan @tabel-penelitian-terdahulu, metode berbasis frekuensi seperti TIFU-KNN merupakan dasar yang kuat untuk NBR, dan informasi waktu serta musim berpotensi meningkatkan kualitas rekomendasi. Namun, belum ada penelitian dalam tabel tersebut yang memasukkan informasi musim ke dalam pembobotan riwayat TIFU-KNN sehingga profil pelanggan dan pemilihan tetangga ikut berubah. Penelitian ini juga berbeda dari #citet(<sujono2026integrasi>) dalam lima hal. Pertama, keranjang yang dibeli pelanggan sekitar tanggal yang sama pada tahun-tahun sebelumnya diberi bobot lebih melalui kernel tahunan, sehingga pola musim setiap pelanggan ikut dimanfaatkan tanpa bergantung pada label produk. Kedua, pada mesin rekomendasi, LLM hanya memberi label satu kali untuk setiap produk. Ketiga, waktu aktif label dipelajari dari riwayat transaksi dan dapat menaikkan maupun menurunkan nilai produk, bukan hanya memperkuat produk terpilih. Keempat, seluruh data, termasuk riwayat calon tetangga, dibatasi pada transaksi sebelum waktu rekomendasi, dan parameter dipilih pada periode validasi yang terpisah dari periode uji. Kelima, evaluasi dilakukan pada seluruh katalog disertai kontrol plasebo dan label acak. Selain itu, temuan #citet(<hou2024large>) dimanfaatkan pada _dashboard_ demonstrasi, yaitu LLM menyusun urutan produk yang ditampilkan dari kandidat TIFU-KNN berbasis pola musiman dengan teknik _prompting_ yang terdokumentasi, lalu kualitas, validitas keluaran, dan bias posisinya diukur.

== Dasar Teori

=== _Next Basket Recommendation_ (NBR)

NBR adalah tugas memperkirakan sekumpulan produk yang akan dibeli pelanggan pada transaksi berikutnya berdasarkan riwayat keranjang belanjanya @li2023next. Secara formal, $I$ menyatakan himpunan seluruh produk dan sebuah keranjang $b$ adalah himpunan produk yang dibeli dalam satu transaksi, yaitu $b subset.eq I$. Riwayat pelanggan $u$ ditulis sebagai $H_u = [b_1, b_2, ..., b_n]$, dengan $b_1$ sebagai keranjang paling lama. Karena isi keranjang berikutnya $b_(n+1)$ belum diketahui, sistem menghasilkan daftar $K$ produk yang diurutkan dari yang paling mungkin dibeli.

Produk dalam keranjang berikutnya dapat berupa produk ulang (_repeat item_) yang pernah dibeli pelanggan atau produk baru (_explore item_) yang belum pernah dibelinya @li2023next. Produk ulang jauh lebih mudah diperkirakan, sehingga keduanya perlu dianalisis terpisah. Ilustrasi NBR ditunjukkan pada @gambar-ilustrasi-nbr.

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

Pada @gambar-ilustrasi-nbr, cangkir dan piring merupakan produk ulang yang berhasil direkomendasikan, sedangkan tempat lilin merupakan produk baru yang tidak terdapat dalam daftar. Perbandingan inilah yang digunakan untuk mengevaluasi model.

=== _Temporal Item Frequency-based User-kNN_ (TIFU-KNN)

TIFU-KNN menggabungkan pola pembelian berulang, yaitu kecenderungan pelanggan membeli kembali produk yang sering dibelinya, dan pola pembelian kolaboratif, yaitu kecenderungan pelanggan membeli produk yang dibeli pelanggan lain dengan kebiasaan serupa @hu2020modeling. Kedua pola dibentuk melalui tahapan berikut.

#subjudul[a. Frekuensi Pembelian Pribadi dan Peluruhan Waktu Hierarkis]

Setiap keranjang ditulis sebagai vektor biner, dengan $x_(b,i) = 1$ jika produk $i$ terdapat dalam keranjang $b$. Penjumlahan vektor keranjang menghasilkan frekuensi pembelian pribadi (_Personalized Item Frequency_, PIF). Agar keranjang lama tidak sama penting dengan keranjang baru, TIFU-KNN membagi riwayat menjadi beberapa kelompok keranjang berurutan dan menerapkan peluruhan waktu hierarkis @hu2020modeling. Di dalam kelompok, keranjang terbaru diberi bobot 1, keranjang sebelumnya $r_b$, lalu $r_b^2$, dan seterusnya. Antarkelompok, kelompok terbaru diberi bobot 1, kelompok sebelumnya $r_g$, dan seterusnya, dengan $0 < r_b, r_g <= 1$. Setelah bobot keranjang $w_b$ diperoleh, profil pelanggan dihitung menggunakan @eq-profil-pelanggan.

$ p_(u,i) = sum_(b in H_u) w_b x_(b,i) $ <eq-profil-pelanggan>

#subjudul[b. Pencarian Tetangga dan Penggabungan Skor]

Pola kolaboratif diperoleh melalui pencarian tetangga terdekat (_k-Nearest Neighbors_, kNN), yaitu pendekatan _user-based collaborative filtering_ yang menganggap pelanggan dengan riwayat serupa mempunyai minat serupa @aggarwal2016recommender. TIFU-KNN memakai jarak Euclidean antarprofil seperti pada @eq-jarak-euclidean @hu2020modeling, dengan $I_t$ sebagai katalog produk sebelum waktu rekomendasi. Sebagai variasi, kemiripan juga dapat diukur dengan _cosine similarity_ pada @eq-jarak-cosine, yang membandingkan pola produk tanpa terlalu dipengaruhi besar profil, atau dengan kemiripan Jaccard pada @eq-jarak-jaccard, yang hanya membandingkan himpunan produk $A_u$ yang pernah dibeli tanpa memperhatikan bobotnya @aggarwal2016recommender. Ketiga ukuran tersebut juga dipakai oleh #citet(<sujono2026integrasi>).

$ d_"euc" (u, v) = sqrt(sum_(i in I_t) (p_(u,i) - p_(v,i))^2) $ <eq-jarak-euclidean>

$ d_"cos" (u, v) = 1 - (sum_(i in I_t) p_(u,i) p_(v,i)) / (sqrt(sum_(i in I_t) p_(u,i)^2) sqrt(sum_(i in I_t) p_(v,i)^2)) $ <eq-jarak-cosine>

$ d_"jac" (u, v) = 1 - abs(A_u inter A_v) / abs(A_u union A_v), quad A_u = {i in I_t : p_(u,i) > 0} $ <eq-jarak-jaccard>

#lanjut[Pelanggan tidak dapat dipilih sebagai tetangga bagi dirinya sendiri. Setelah $k$ tetangga $N_u$ diperoleh, skor setiap produk dihitung dengan @eq-skor-rekomendasi @hu2020modeling.]

$ R_(u,i) = alpha p_(u,i) + (1 - alpha) / abs(N_u) sum_(v in N_u) p_(v,i) $ <eq-skor-rekomendasi>

#lanjut[Bagian pertama mewakili pola pembelian berulang, bagian kedua mewakili pola kolaboratif, dan $alpha$ mengatur pengaruh riwayat pribadi. Pada TIFU-KNN, kebaruan ditentukan oleh posisi keranjang dalam riwayat, bukan oleh tanggal pembelian, sehingga keranjang lama yang dibeli pada musim yang sama dengan waktu rekomendasi tetap mendapat bobot kecil.]

=== Informasi Waktu dan Pola Musiman

Sistem rekomendasi yang memanfaatkan informasi waktu disebut _time-aware recommender system_ @campos2014time. Informasi waktu perlu diperhatikan karena minat pengguna dan popularitas produk berubah seiring waktu @koren2009collaborative. Salah satu bentuknya adalah pola musiman, yaitu pola yang dipengaruhi waktu dalam satu tahun dan berulang dengan periode tetap @hyndman2021forecasting.

Pembagian musim dalam penelitian ini mengikuti musim meteorologi Inggris @metoffice2012seasons, yaitu musim dingin (Desember--Februari), semi (Maret--Mei), panas (Juni--Agustus), dan gugur (September--November). Acara tahunan yang dipertimbangkan adalah Tahun Baru (1 Januari), Valentine (14 Februari), Hari Ibu atau _Mothering Sunday_ (21 hari sebelum Paskah), Paskah (kalender Paskah Barat), Hari Ayah (Minggu ketiga Juni), Halloween (31 Oktober), Bonfire Night (5 November), Natal (25 Desember), dan Boxing Day (26 Desember).

#subjudul[a. Kernel Gaussian untuk Kedekatan Waktu]

Kedekatan dua waktu dapat diubah menjadi nilai antara 0 dan 1 menggunakan kernel Gaussian @bishop2006pattern, seperti pada @eq-kernel-gaussian. Simbol $Delta$ menyatakan selisih waktu dan $sigma$ menyatakan lebar kernel.

$ phi_sigma (Delta) = exp(- Delta^2 / (2 sigma^2)) $ <eq-kernel-gaussian>

#lanjut[Dengan $sigma = 30$ hari, selisih 30 hari menghasilkan sekitar 0,61 dan selisih 60 hari sekitar 0,14. Karena musim berulang setiap tahun, selisih dapat diukur terhadap tanggal yang sama pada tahun-tahun sebelumnya.]

#subjudul[b. Indeks Musiman dan Penyusutan]

Pada dekomposisi deret waktu multiplikatif, indeks musiman menyatakan perbandingan nilai suatu periode musim dengan tingkat rata-ratanya, dan nilai di atas 1 berarti periode tersebut lebih tinggi daripada rata-rata @hyndman2021forecasting. Pada data transaksi, perbandingan serupa dihitung sebagai _lift_, yaitu porsi kemunculan produk berlabel tertentu pada suatu bulan dibagi porsi rata-ratanya. Agar bulan dengan data sedikit tidak menghasilkan nilai ekstrem, porsi bulanan disusutkan ke arah porsi rata-rata dengan sejumlah pengamatan semu, seperti prior Beta pada estimasi proporsi @bishop2006pattern.

=== _Large Language Model_ (LLM)

LLM adalah model bahasa berukuran sangat besar yang dilatih dengan data teks dalam jumlah besar @zhao2023survey dan umumnya dibangun dengan arsitektur _Transformer_ @vaswani2017attention. LLM dapat diarahkan mengerjakan tugas baru melalui instruksi teks atau _prompt_ @liu2023pretrain, tanpa contoh (_zero-shot_) maupun dengan beberapa contoh (_few-shot_) @brown2020language. Keluaran LLM juga dapat dibatasi agar mengikuti skema _JavaScript Object Notation_ (JSON) @willard2023efficient, sehingga hasilnya dapat diperiksa secara otomatis. Dalam sistem rekomendasi, LLM dapat berperan sebagai penyedia informasi tambahan @wu2024survey @wei2024llmrec atau sebagai pengurut langsung, tetapi peran kedua rentan terhadap bias posisi dan popularitas @hou2024large. Oleh karena itu, penelitian ini memakai LLM dalam dua peran yang dibatasi. Pada mesin rekomendasi, LLM hanya memberi label musim dan acara berdasarkan nama produk, sedangkan skor tetap dihitung oleh TIFU-KNN. Pada _dashboard_, LLM hanya mengurutkan ulang kandidat teratas TIFU-KNN berbasis pola musiman dengan teknik _prompting_ pada subbab berikut.

=== Teknik _Prompting_

Teknik _prompting_ adalah cara menyusun masukan teks agar LLM mengerjakan tugas tertentu tanpa mengubah parameter model @liu2023pretrain @schulhoff2024prompt. Penelitian ini memakai teknik berikut.

#subjudul[a. Instruksi Sistem _Zero-shot_ dengan Peran dan Aturan]

_Prompt_ _zero-shot_ hanya berisi uraian tugas tanpa contoh jawaban @brown2020language. Uraian tersebut umumnya memuat peran model, definisi keluaran, dan aturan yang harus dipatuhi @schulhoff2024prompt. Teknik ini dipilih karena contoh jawaban dapat membuat keluaran condong ke contoh tersebut, sedangkan definisi label dan aturan keluaran dapat ditulis secara eksplisit.

#subjudul[b. Pengurutan _List-wise_ dan _Recency-focused Prompting_]

Pada pengurutan _list-wise_, LLM menerima seluruh kandidat sekaligus dan mengembalikan urutan lengkapnya @dai2023uncovering @sun2023chatgpt. Karena LLM kurang memperhatikan urutan riwayat, #citet(<hou2024large>) menyusun riwayat secara kronologis dan menambahkan kalimat yang menyebut interaksi terbaru secara eksplisit. Teknik ini disebut _recency-focused prompting_.

#subjudul[c. _Bootstrapping_ Urutan Kandidat dan Agregasi Borda]

LLM cenderung lebih memperhatikan informasi di awal atau akhir masukan @liu2024lost, sehingga posisi kandidat dapat memengaruhi hasil pengurutan @hou2024large. #citet(<hou2024large>) mengurangi bias ini dengan mengurutkan kandidat beberapa kali dengan urutan masukan yang diacak, lalu menggabungkan hasilnya. Penggabungan dilakukan dengan hitungan Borda @dwork2001rank pada @eq-borda, dengan $Z$ sebagai jumlah permintaan, $n_c$ jumlah kandidat, dan $rho_z (i)$ posisi produk $i$ (mulai dari 1) pada peringkat ke-$z$.

$ "Borda"(i) = sum_(z=1)^Z (n_c - rho_z (i) + 1) $ <eq-borda>

#lanjut[Produk diurutkan dari nilai Borda terbesar. Kecenderungan LLM mengikuti urutan masukan diukur dengan Kendall $tau$ antara posisi kandidat pada masukan dan posisi pada keluaran, seperti pada @eq-tau-posisi, dengan $n_s$ dan $n_d$ sebagai jumlah pasangan kandidat yang urutannya searah dan berlawanan. Nilai mendekati 1 berarti LLM sekadar mengikuti urutan masukan, sedangkan nilai sekitar 0 berarti urutan masukan tidak memengaruhi keluaran.]

$ tau_"pos" = (n_s - n_d) / (n_c (n_c - 1) \/ 2) $ <eq-tau-posisi>

#subjudul[d. Keluaran Terstruktur dan Pemisahan Data dari Instruksi]

Pembangkitan terpandu (_guided generation_) membatasi token yang boleh dihasilkan LLM agar keluaran mengikuti skema JSON atau tata bahasa tertentu @willard2023efficient. Dengan cara ini, bentuk keluaran dapat dibatasi, misalnya ID yang boleh dipilih hanya ID kandidat dan jumlahnya harus sama dengan jumlah kandidat. Banyak layanan LLM melalui API menyediakan fitur ini, dan keluaran tetap diperiksa oleh kode jika layanan yang dipakai tidak menyediakannya. Teks dari pihak luar, seperti nama produk, dapat berisi kalimat yang terbaca sebagai perintah. Serangan ini disebut _indirect prompt injection_ @greshake2023not. Karena itu, instruksi sistem menyatakan bahwa masukan pengguna adalah data, bukan instruksi, dan setiap keluaran tetap divalidasi oleh kode.

=== Metrik Evaluasi

Evaluasi dilakukan dengan membandingkan daftar rekomendasi dengan keranjang yang benar-benar dibeli. Penelitian ini menggunakan _Recall_\@K dan NDCG\@K, dua metrik yang juga digunakan oleh #citet(<hu2020modeling>). _Recall_\@K pada @eq-recall mengukur banyaknya produk yang berhasil ditemukan, dengan $P_u^K$ sebagai himpunan $K$ produk teratas dan $T_u$ sebagai keranjang aktual.

$ "Recall@"K = abs(P_u^K inter T_u) / abs(T_u) $ <eq-recall>

NDCG\@K memberi nilai lebih besar jika produk yang sesuai berada di urutan atas @jarvelin2002cumulated. Nilai $"rel"_j$ adalah 1 jika produk pada peringkat ke-$j$ terdapat dalam keranjang aktual. Perhitungan _Discounted Cumulative Gain_ (DCG) dan NDCG\@K ditunjukkan pada @eq-dcg dan @eq-ndcg.

$ "DCG@"K = sum_(j=1)^K "rel"_j / (log_2(j + 1)) $ <eq-dcg>

$ "NDCG@"K = ("DCG@"K) / (sum_(j=1)^(min(K, abs(T_u))) 1 / (log_2(j + 1))) $ <eq-ndcg>

#lanjut[Penyebut pada @eq-ndcg adalah DCG terbaik yang mungkin dicapai (_Ideal Discounted Cumulative Gain_, IDCG). Pada @gambar-ilustrasi-nbr, dua dari tiga produk ditemukan sehingga _Recall_\@3 = 0,667. Produk yang benar berada di posisi pertama dan kedua, sehingga DCG\@3 sekitar 1,631, IDCG\@3 sekitar 2,131, dan NDCG\@3 sekitar 0,765. Jika tas belanja berada di posisi kedua dan piring di posisi ketiga, _Recall_\@3 tetap 0,667 tetapi NDCG\@3 turun menjadi sekitar 0,704. Kedua metrik bernilai 0 sampai 1, dan nilai yang lebih besar menunjukkan hasil yang lebih baik.]

=== Uji Signifikansi Statistik

Selisih rata-rata metrik antara dua metode dapat muncul karena kebetulan, sehingga perbandingan perlu disertai uji signifikansi @smucker2007comparison. Karena kedua metode dinilai pada pelanggan dan bulan yang sama, untuk setiap pasangan dihitung selisih $delta_(u,e)$, misalnya NDCG\@20 metode usulan dikurangi NDCG\@20 TIFU-KNN dasar untuk pelanggan $u$ pada bulan evaluasi $e$. Statistik uji $T$ adalah rata-rata selisih setiap bulan yang dirata-ratakan kembali antarbulan.

#citet(<smucker2007comparison>) menunjukkan bahwa uji acak (_randomization test_) lebih dapat diandalkan daripada uji peringkat bertanda Wilcoxon @wilcoxon1945individual dan uji tanda pada evaluasi sistem temu kembali. Jika kedua metode sebenarnya setara, tanda selisih setiap pelanggan dapat dipertukarkan. Uji acak mengulang pertukaran tanda secara acak sebanyak $B$ kali, menghitung statistik $T^((s))$ setiap pengulangan, lalu menghitung nilai _p_ dengan @eq-uji-acak @efron1993introduction.

$ p = (1 + sum_(s=1)^B bb(1)[abs(T^((s))) >= abs(T)]) / (1 + B) $ <eq-uji-acak>

#lanjut[Karena seorang pelanggan dapat muncul pada beberapa bulan, tanda ditukar per pelanggan, bukan per pasangan, sehingga ketergantungan antarbulan pada pelanggan yang sama tetap dihormati. Besar selisih dinyatakan dengan selang kepercayaan _bootstrap_ 95% @efron1993introduction, yaitu persentil ke-2,5 dan ke-97,5 dari statistik $T$ pada sampel ulang pelanggan dengan pengembalian.]

Jika beberapa metode dibandingkan dengan metode dasar yang sama, peluang memperoleh hasil signifikan secara kebetulan ikut meningkat. Koreksi Holm mengurutkan $J$ nilai _p_ dari yang terkecil, lalu menyesuaikannya dengan @eq-holm @holm1979simple.

$ p_((l))^"Holm" = min(1, max_(j' <= l) (J - j' + 1) p_((j'))) $ <eq-holm>

#lanjut[Simbol $p_((l))$ menyatakan nilai _p_ pada urutan ke-$l$. Sebagai contoh, tiga nilai _p_ sebesar 0,01; 0,02; dan 0,04 menjadi 0,03; 0,04; dan 0,04 setelah koreksi. Perbandingan dinyatakan signifikan jika nilai _p_ terkoreksi lebih kecil dari 0,05.]

=== Kesepakatan Label

Label produk dari LLM maupun aturan kata kunci dapat keliru. Pada data nyata, label sebenarnya tidak diketahui, sehingga kesepakatan dua sumber label diukur dengan Cohen's kappa pada @eq-kappa @cohen1960coefficient, dengan $p_o$ sebagai proporsi kesepakatan teramati dan $p_e$ sebagai proporsi kesepakatan yang diharapkan secara kebetulan.

$ kappa = (p_o - p_e) / (1 - p_e) $ <eq-kappa>

#lanjut[Nilai $kappa = 1$ berarti selalu sepakat dan 0 berarti tidak lebih baik daripada kebetulan. Ukuran ini diperlukan karena sebagian besar produk tidak musiman.]
