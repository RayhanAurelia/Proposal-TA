// ============================================================
// BAB 3: Metodologi
// Gambar dibuat dengan scripts/buat_gambar.py
// ============================================================

#import "../../template/lib.typ": *
#set par(first-line-indent: (amount: 1cm, all: true), spacing: 0.65em)
#show figure.caption: set text(style: "normal")
#show table: set par(justify: false)
#show figure.where(kind: "kode-semu"): set block(breakable: false)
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
#let diagram(path, caption, width: 10cm) = figure(image(path, width: width), caption: caption, placement: auto)

= METODOLOGI

Bab ini menjelaskan rancangan penelitian, mulai dari pengolahan data, pelabelan produk, perhitungan TIFU-KNN berbasis pola musiman, rancangan evaluasi, hingga penyusunan tampilan _dashboard_ dengan LLM. Bab ini juga menjelaskan bahan dan peralatan yang digunakan serta urutan pelaksanaan penelitian.

== Metode yang Digunakan

Metode yang diusulkan memasukkan informasi musim ke dalam TIFU-KNN sebelum pencarian tetangga melalui dua komponen, yaitu kernel tahunan pada bobot keranjang dan faktor musiman pada produk. Seluruh tahapan akan diimplementasikan dalam _notebook_ Python yang dapat dijalankan ulang di Google Colab, sehingga setiap angka dapat ditelusuri kembali ke kode yang menghasilkannya. Alur penelitian ditunjukkan pada @gambar-alur-penelitian.

#diagram("../../assets/figures/gambar-3-1-alur-penelitian.png", [Diagram Alir Penelitian], width: 9.5cm) <gambar-alur-penelitian>

Berdasarkan @gambar-alur-penelitian, data transaksi dibersihkan dan dibentuk menjadi keranjang, lalu setiap produk diberi label musim dan acara. Parameter dipilih pada periode validasi lalu dibekukan. Pada setiap bulan uji, rekomendasi dibuat dari data sebelum awal bulan dan dibandingkan dengan keranjang pertama pelanggan pada bulan tersebut. Setelah seluruh bulan selesai, hasil dirangkum dan diuji signifikansinya terhadap TIFU-KNN dasar. Terakhir, hasil ditampilkan melalui _dashboard_. Pada tahap ini, LLM menyusun urutan tampilan dari kandidat metode usulan, dan kualitas urutannya dievaluasi pada sampel pelanggan uji.

=== Data dan Pembersihan Data

Data masukan adalah dataset Online Retail II @chen2012online yang terdiri atas dua lembar Excel, yaitu _Year 2009-2010_ dan _Year 2010-2011_. Dataset berisi 1.067.371 baris transaksi dari 53.628 faktur, 5.305 kode produk, dan 5.942 pelanggan pada 1 Desember 2009 hingga 9 Desember 2011. Atributnya adalah _Invoice_, _StockCode_, _Description_, _Quantity_, _InvoiceDate_, _Price_, _Customer ID_, dan _Country_. Lima baris pertama lembar _Year 2009-2010_ ditunjukkan pada @gambar-data-mentah.

#figure(
  image("../../assets/figures/gambar-3-2-data-mentah.png", width: 100%),
  caption: [Lima Baris Pertama Data Mentah Online Retail II],
  placement: auto,
) <gambar-data-mentah>

Berdasarkan @gambar-data-mentah, setiap baris mencatat satu produk pada satu faktur. _Invoice_ adalah nomor faktur, dan nomor yang diawali huruf C menandai pembatalan. _StockCode_ dan _Description_ adalah kode dan nama produk, _Quantity_ adalah jumlah unit, _InvoiceDate_ adalah tanggal dan jam transaksi, _Price_ adalah harga satuan dalam pound sterling, _Customer ID_ adalah nomor pelanggan, dan _Country_ adalah negara pelanggan. Kelima baris tersebut berasal dari faktur 489434 milik pelanggan 13085, sehingga satu faktur tercatat dalam beberapa baris.

Data mentah belum dapat langsung digunakan. Sebanyak 91,94% baris berasal dari United Kingdom, 22,77% baris tidak memiliki _Customer ID_, dan 3,22% baris merupakan duplikat, antara lain karena kedua lembar tumpang tindih pada 1--9 Desember 2010. Data mentah juga memuat faktur pembatalan, _Quantity_ atau _Price_ yang tidak positif, serta kode yang bukan produk. Oleh karena itu, data dibersihkan melalui tahapan berikut secara berurutan.

+ *Memilih transaksi United Kingdom.* Transaksi dari negara lain dibuang agar musim dan acara seluruh pelanggan mengikuti kalender yang sama.
+ *Menghapus duplikat.* Baris yang kedelapan atributnya sama dihapus, termasuk baris ganda akibat tumpang tindih kedua lembar Excel.
+ *Menyeragamkan nilai.* Nomor faktur dan kode produk diubah menjadi teks huruf besar tanpa spasi di awal dan akhir, _InvoiceDate_ diubah menjadi tipe waktu, serta _Quantity_, _Price_, dan _Customer ID_ diubah menjadi angka. Duplikat kemudian diperiksa ulang karena baris yang semula berbeda penulisan dapat menjadi sama.
+ *Menghapus baris yang tidak lengkap.* Baris yang _Customer ID_-nya kosong atau bukan bilangan bulat positif dibuang karena rekomendasi dibuat per pelanggan. Baris tanpa nomor faktur, kode produk, atau tanggal juga dibuang.
+ *Menghapus transaksi yang bukan pembelian.* Faktur pembatalan, yaitu faktur yang nomornya diawali huruf C, serta baris dengan _Quantity_ atau _Price_ yang tidak positif dibuang.
+ *Menghapus kode bukan produk.* Kode seperti POST dan DOT untuk ongkos kirim, D untuk diskon, M untuk pencatatan manual, BANK CHARGES untuk biaya bank, serta kode voucer hadiah dibuang karena tidak dapat direkomendasikan.

Jumlah baris, pelanggan, faktur, dan produk dicatat setelah setiap tahap untuk memeriksa dampak setiap aturan. Setelah pembersihan, baris dikelompokkan per pelanggan dan faktur. Waktu faktur adalah waktu paling akhir pada faktur tersebut, dan faktur milik pelanggan yang sama dengan waktu yang sama digabung menjadi satu keranjang berisi kode produk unik. Nama produk dirapikan menjadi huruf besar tanpa spasi berlebih, lalu disimpan bersama waktu kemunculannya karena satu kode dapat memiliki beberapa variasi nama.

=== Waktu Rekomendasi dan Pembagian Data

Waktu rekomendasi $t$ ditetapkan pada awal setiap bulan. Hanya keranjang yang selesai sebelum $t$ yang boleh digunakan, termasuk untuk calon tetangga, katalog produk, nama produk, dan perhitungan aktivitas label. Nama setiap produk dipilih dari nama yang paling sering muncul sebelum $t$. Pelanggan yang dievaluasi adalah pelanggan yang bertransaksi pada bulan tersebut dan memiliki sedikitnya dua keranjang sebelum $t$. Targetnya adalah keranjang pertama pelanggan pada bulan itu. Produk target yang belum ada di katalog sebelum $t$ tetap dihitung dalam penyebut metrik.

Periode validasi adalah Desember 2010--Februari 2011 dan periode uji adalah Maret--November 2011. Karena data dimulai pada Desember 2009, Desember 2010 merupakan bulan pertama yang memiliki bulan yang sama pada tahun sebelumnya di dalam riwayat. Dengan demikian, komponen tahunan sudah dapat dinilai ketika parameter dipilih. Desember 2011 tidak digunakan karena data berhenti pada 9 Desember.

=== Pelabelan Musim dan Acara pada Produk

Label menyatakan musim dan acara yang berkaitan dengan suatu produk. Terdapat dua sumber label, yaitu LLM dan aturan kata kunci, yang menghasilkan struktur yang sama sehingga dapat dipertukarkan.

#subjudul[a. Pelabelan dengan LLM]

LLM yang digunakan adalah model siap pakai yang diakses melalui API. Model dipilih pada awal pelaksanaan berdasarkan dukungan keluaran terstruktur, batas permintaan, dan biaya, lalu nama dan versinya dicatat agar eksperimen dapat diulang. Setiap permintaan berisi sampai 40 pasangan kode dan nama produk dalam format JSON beserta instruksi sistem. _Prompt_ pelabelan memakai instruksi sistem _zero-shot_ @brown2020language @schulhoff2024prompt yang memuat peran, definisi setiap tag, skala kekuatan, dan aturan keluaran. Contoh berlabel tidak diberikan agar label tidak condong ke contoh tertentu. Nama produk dinyatakan sebagai data, bukan instruksi, untuk mencegah _indirect prompt injection_ @greshake2023not. Model tidak menerima data transaksi, sehingga label tidak dapat membocorkan informasi masa depan. Keluaran dibatasi skema JSON @willard2023efficient. Keluaran LLM dapat sedikit berbeda antarpemanggilan, sehingga setiap produk hanya dilabeli satu kali dan labelnya disimpan. Dengan cara ini, seluruh eksperimen memakai label yang sama. Untuk setiap produk, model memilih musim dan acara yang didukung nama produk dengan kekuatan 1 jika disebut eksplisit, 0,75 jika berkaitan kuat, atau 0,5 jika masih masuk akal, atau memberi penanda sepanjang tahun atau tidak jelas.

Setiap label diperiksa kesesuaian kode, nilai tag, rentang kekuatan, dan konsistensi penandanya, dan produk yang gagal dicoba ulang satu per satu sampai tiga kali. Label disimpan per produk beserta respons mentahnya agar dapat diperiksa kembali tanpa memanggil ulang LLM. Jika ada produk tanpa label sah, evaluasi dengan label LLM dihentikan agar label yang hilang tidak diganti diam-diam.

#subjudul[b. Pelabelan dengan Aturan Kata Kunci]

Aturan kata kunci digunakan sebagai pembanding sederhana untuk mengetahui apakah LLM memberi manfaat di luar pencocokan teks. Nama produk dalam huruf besar dicocokkan dengan sebelas pola pada @tabel-aturan-kata-kunci, misalnya CHRISTMAS atau SANTA untuk Natal dan HOT WATER BOTTLE untuk musim dingin. Jika beberapa pola cocok, seluruh labelnya digabungkan. Seluruh label kata kunci diberi kekuatan 1, dan produk yang tidak cocok dengan pola apa pun diberi penanda sepanjang tahun.

#[
  #show table: set text(size: 10pt)
  #figure(
    table(
      columns: (1fr, auto, auto),
      align: left + top,
      inset: 5pt,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header([*Kata pada Nama Produk*], [*Musim*], [*Acara*]),
      [CHRISTMAS, XMAS, SANTA, REINDEER, SNOWMAN, ADVENT, NATIVITY, TINSEL, BAUBLE], [Musim dingin], [Natal],
      [EASTER], [Musim semi], [Paskah],
      [VALENTINE], [--], [Valentine],
      [HALLOWEEN, PUMPKIN, WITCH], [Musim gugur], [Halloween],
      [BONFIRE, FIREWORK, SPARKLER], [Musim gugur], [Bonfire Night],
      [MOTHER'S DAY], [--], [Hari Ibu],
      [FATHER'S DAY], [--], [Hari Ayah],
      [NEW YEAR], [Musim dingin], [Tahun Baru],
      [SUMMER, BEACH, PICNIC, PARASOL, SUNGLASSES, BARBECUE, BBQ], [Musim panas], [--],
      [WINTER, SNOWFLAKE, HOT WATER BOTTLE, HAND WARMER], [Musim dingin], [--],
      [SPRING], [Musim semi], [--],
    ),
    caption: [Aturan Kata Kunci untuk Pelabelan Produk],
    supplement: [Tabel],
    placement: auto,
  ) <tabel-aturan-kata-kunci>
]

Label dari kedua sumber disusun menjadi matriks $W$, dengan $W_(i,ell)$ sebagai kekuatan hubungan produk $i$ dengan tag $ell$. Jika produk memiliki label acara, label musimnya tidak digunakan, sehingga produk Natal tidak dianggap sesuai untuk seluruh musim dingin. Produk sepanjang tahun atau tidak jelas tidak memiliki tag.

#subjudul[c. Pemeriksaan Kualitas Label]

Label LLM digunakan apa adanya tanpa koreksi manual, sehingga hasil penelitian menunjukkan kemampuan LLM itu sendiri dalam memberi label musim dan acara. Kualitas label dinilai secara otomatis dengan tiga cara. Pertama, label LLM dan label kata kunci dibandingkan pada seluruh katalog menggunakan tabel silang dan Cohen's kappa pada @eq-kappa.

Kedua, kesesuaian label dengan pola pembelian diperiksa menggunakan puncak _lift_ setiap produk dari riwayatnya sendiri, yaitu $L_i^* = max_q L_i (q)$ dengan $L_i (q)$ pada @eq-lift-produk. Nilai $L_i^* >= 2$ berarti pada bulan puncaknya produk muncul paling sedikit dua kali lipat dari yang diharapkan bila produk tidak musiman. Nilai ini dihitung dari riwayat sebelum 1 November 2011 untuk produk yang rentang penjualannya paling sedikit 12 bulan, agar setiap bulan kalender berkesempatan muncul dan produk baru tidak tampak musiman hanya karena masa jualnya pendek. Produk dikelompokkan menurut kombinasi keputusan kedua sumber, misalnya musiman menurut LLM tetapi tidak menurut kata kunci, lalu median $L_i^*$ dan porsi produk dengan $L_i^* >= 2$ dibandingkan antarkelompok. Jika produk yang hanya diberi tag oleh LLM memiliki puncak pembelian yang jauh lebih tinggi daripada produk yang tidak diberi tag oleh kedua sumber, LLM menemukan produk musiman yang terlewat oleh kata kunci. Pemeriksaan ini hanya bersifat deskriptif dan tidak mengubah label, sehingga informasi transaksi tidak masuk ke label.

Ketiga, manfaat label pada rekomendasi diukur dengan membandingkan metode usulan berlabel LLM terhadap varian dengan label kata kunci, tanpa label, dan label acak pada @tabel-skenario.

=== Aktivitas Label Berbasis Data

Label menyatakan _apa_ musim atau acara sebuah produk, sedangkan riwayat transaksi menentukan _kapan_ label tersebut aktif. Untuk setiap bulan kalender $q in \{1, ..., 12\}$ dan tag $ell$, dihitung $n_(q,ell)$, yaitu jumlah kemunculan produk bertag $ell$ pada keranjang bulan $q$ dikalikan kekuatan labelnya, serta $N_q$, yaitu jumlah seluruh kemunculan produk pada bulan $q$. Keduanya dihitung hanya dari keranjang sebelum $t$. _Lift_ bulanan setiap tag dihitung dengan @eq-lift, dengan $pi_ell$ sebagai porsi rata-rata tag $ell$ pada seluruh bulan.

$ L_ell (q) = (n_(q,ell) + beta pi_ell) / ((N_q + beta) pi_ell), quad pi_ell = (sum_(q'=1)^12 n_(q',ell)) / (sum_(q'=1)^12 N_(q')) $ <eq-lift>

#lanjut[Parameter $beta = 100$ berperan sebagai jumlah pengamatan semu yang menyusutkan _lift_ ke arah 1 pada bulan yang datanya sedikit. Tag dengan total bukti kurang dari 20 kemunculan diberi _lift_ 1 pada semua bulan. Relevansi musiman produk $i$ pada bulan $q_t$ dari waktu rekomendasi $t$ kemudian dihitung dengan @eq-relevansi.]

$ r_i (t) = (sum_ell W_(i,ell) tanh(ln L_ell (q_t))) / (max(nu, sum_ell W_(i,ell))), quad nu in {0, 1} $ <eq-relevansi>

#lanjut[Nilai $r_i (t)$ berada pada rentang $-1$ sampai 1 dan bernilai 0 untuk produk tanpa tag. Karena $tanh(ln L) = (L^2 - 1) \/ (L^2 + 1)$, _lift_ 2 menghasilkan 0,6 dan _lift_ 0,5 menghasilkan $-0.6$, sehingga produk yang sedang musim mendapat nilai positif dan produk di luar musim mendapat nilai negatif yang setara. Parameter $nu$ menentukan peran kekuatan label. Dengan $nu = 0$, relevansi adalah rata-rata berbobot, sehingga produk dengan satu tag berkekuatan 0,5 mendapat relevansi yang sama dengan produk bertag 1. Dengan $nu = 1$, produk yang jumlah kekuatan tagnya di bawah 1 mendapat relevansi sebanding dengan kekuatannya, misalnya tag tunggal 0,5 memberi setengah efek. Label kata kunci selalu berkekuatan 1 sehingga kedua cara memberi hasil yang sama, sedangkan untuk label LLM nilai $nu$ dipilih pada validasi.]

Pendekatan ini dipilih karena waktu pembelian pada toko ini tidak selalu mengikuti kalender. Seperti dijelaskan pada Subbab 1.1, pelanggan grosir membeli stok sebelum musim tiba, sehingga puncak pembelian produk musiman dapat mendahului hari rayanya. Aturan kalender dapat mengaktifkan label pada bulan yang salah, sedangkan _lift_ mempelajari waktu tersebut dari data. Kedua cara ini dibandingkan melalui varian kalender bulanan pada @tabel-skenario.

=== TIFU-KNN Dasar

Bobot dasar keranjang mengikuti aritmetika kode resmi TIFU-KNN @hu2020modeling. Riwayat setiap pelanggan diurutkan dari keranjang paling lama dan dibagi menjadi kelompok berurutan, dengan sisa pembagian ditempatkan pada kelompok yang lebih baru. Bobot dasar dihitung dengan @eq-bobot-dasar.

$ d_b = (r_b^(n - 1 - b) r_g^(m - 1 - j)) / (abs(G_j) g) $ <eq-bobot-dasar>

#lanjut[Simbol $n$ adalah jumlah keranjang pelanggan, $b$ posisi keranjang (mulai dari 0), $j$ posisi kelompok, $m$ jumlah kelompok yang diminta, $g$ jumlah kelompok yang terbentuk, dan $abs(G_j)$ ukuran kelompok ke-$j$. Jika $n < m$, setiap keranjang menjadi satu kelompok, tetapi pangkat peluruhan kelompok tetap memakai $m$. Bobot ini digunakan pada seluruh varian agar perbandingan konsisten.]

=== Pembobotan Keranjang dengan Kernel Tahunan

Komponen pertama memindahkan sebagian bobot ke keranjang yang dibeli pada jendela waktu yang sama pada tahun-tahun sebelumnya. Titik acuan adalah pertengahan bulan target, yaitu $t + h$ dengan $h = 15$ hari. Nilai ini dipilih sebagai titik tengah bulan yang sederhana karena keranjang target dapat terjadi pada tanggal berapa pun dalam bulan tersebut. Kecocokan keranjang $b$ yang dibeli pada waktu $tau_b$ dihitung dengan kernel Gaussian pada @eq-kernel-gaussian terhadap titik acuan satu sampai tiga tahun sebelumnya, seperti pada @eq-kernel-tahunan.

$ c_b = max_(y in \{1, 2, 3\}) exp(- (tau_b - a_y)^2 / (2 sigma^2)), quad a_y = t + h - y "tahun" $ <eq-kernel-tahunan>

#lanjut[Parameter $sigma$ adalah lebar jendela dalam hari. Karena $sigma$ paling kecil 15 hari, pergeseran titik acuan beberapa hari hanya sedikit mengubah nilai kernel. Oleh karena itu, $h$ tidak dijadikan parameter yang dipilih, tetapi kesesuaiannya akan diperiksa terhadap median tanggal keranjang target pada setiap bulan uji. Kernel ini sengaja tidak memakai jarak bulan saja. Jika hanya bulan yang dibandingkan, keranjang bulan lalu juga dianggap dekat dengan bulan target, sehingga informasi musim tercampur dengan kebaruan yang sudah ditangani bobot dasar. Pada kernel tahunan, keranjang bulan lalu berjarak sekitar sebelas bulan dari $a_1$ sehingga nilainya hampir nol. Bobot akhir dihitung dengan @eq-bobot-musiman, dengan $D_u = sum_(b in H_u) d_b$ dan $S_u = sum_(b in H_u) c_b$.]

$ w_b = cases(
  (1 - lambda_u) d_b + lambda_u (D_u c_b) / S_u & "jika" S_u > 0,
  d_b & "jika" S_u = 0,
), quad lambda_u = lambda min(1, S_u) $ <eq-bobot-musiman>

#lanjut[Rumus ini mempertahankan jumlah bobot pelanggan, yaitu $sum_b w_b = D_u$, sehingga yang berubah hanya pembagian bobot antarkeranjang. Sifat ini penting karena jarak Euclidean dipengaruhi besar profil. Faktor keyakinan $min(1, S_u)$ membuat pelanggan yang hampir tidak memiliki keranjang di jendela musim tidak dipaksa memindahkan bobot. Jika $lambda = 0$, metode kembali menjadi TIFU-KNN dasar. Sebagai contoh, dua keranjang dengan bobot dasar 0,1 dan 0,3 serta nilai kernel 1 dan 0,2 menghasilkan $S_u = 1.2$ dan $lambda_u = lambda = 0.25$. Bobot akhirnya menjadi 0,1583 dan 0,2417, dengan jumlah tetap 0,4.]

=== Faktor Musiman Produk

Komponen kedua menyesuaikan nilai produk pada profil berdasarkan relevansi $r_i (t)$ pada @eq-relevansi. Profil $p_(u,i)$ dari @eq-profil-pelanggan yang dibentuk dengan bobot $w_b$ diubah menjadi profil musiman dengan @eq-faktor-produk, dengan $M_u = sum_i p_(u,i)$ dan $tilde(M)_u = sum_i p_(u,i) (1 + gamma r_i (t))$.

$ tilde(p)_(u,i) = p_(u,i) (1 + gamma r_i (t)) M_u / tilde(M)_u, quad 0 <= gamma < 1 $ <eq-faktor-produk>

#lanjut[Produk yang sedang musim diperbesar, produk di luar musim diperkecil, dan jumlah profil setiap pelanggan tetap. Sebagai contoh, dengan $gamma = 0.5$, produk dengan $r_i (t) = 0.6$ dikali 1,3, sedangkan produk dengan $r_i (t) = -0.9$ dikali 0,55 sebelum penskalaan ulang. Penyesuaian dilakukan pada tingkat produk, bukan pada tingkat keranjang, agar produk umum yang kebetulan dibeli bersama produk musiman tidak ikut diperbesar.]

=== Profil, Pencarian Tetangga, dan Lingkup Penerapan

Profil musiman $tilde(p)$ digunakan untuk mencari $k$ tetangga dengan metode pencarian tetangga TIFU-KNN dasar terpilih dan untuk menghitung skor dengan @eq-skor-rekomendasi. Metode tersebut dipilih antara jarak Euclidean dan _cosine_ karena keduanya peka terhadap bobot profil. Jarak Jaccard hanya dipakai sebagai pembanding karena himpunan $A_u$ tidak berubah oleh bobot musim, sehingga informasi musim tidak dapat memengaruhi pilihan tetangga. Untuk mengetahui tahap yang paling dipengaruhi informasi musim, profil untuk mencari tetangga $p^"cari"$ dan profil untuk menghitung skor $p^"skor"$ dapat dipisahkan seperti pada @eq-skor-lingkup.

$ R_(u,i) = alpha p_(u,i)^"skor" + (1 - alpha) / abs(N_u) sum_(v in N_u) p_(v,i)^"skor", quad N_u = "kNN"(p_u^"cari") $ <eq-skor-lingkup>

#lanjut[Pada metode utama, kedua profil adalah profil musiman. Pada varian _profil saja_, tetangga dicari dari profil dasar, sedangkan pada varian _tetangga saja_, skor dihitung dari profil dasar. Pada varian _pengurutan ulang_, kedua profil adalah profil dasar dan informasi musim diterapkan pada skor akhir dengan @eq-pengurutan-ulang.]

$ R'_(u,i) = R_(u,i) (1 + gamma r_i (t)) $ <eq-pengurutan-ulang>

#lanjut[Varian ini mewakili pendekatan pasca-pemrosesan #citet(<sujono2026integrasi>) yang mengalikan skor produk musiman dengan faktor 1,05 sampai 1,25, tetapi faktor diberikan kepada semua produk menurut relevansinya. Produk kemudian diurutkan dari skor terbesar, dan hanya produk berskor positif yang direkomendasikan. Jika skor sama, urutan kode produk digunakan. Setiap rekomendasi disimpan bersama kontribusi profil pribadi dan kontribusi tetangga. Langkah perhitungan metode usulan ditunjukkan pada @kode-tifu-musiman.]

#kode-semu(caption: [TIFU-KNN Berbasis Pola Musiman])[
  ```
  1   INPUT  : riwayat H sebelum t, label W, parameter
  2            m, r_b, r_g, k, alpha, lambda, sigma, gamma, nu
  3   OUTPUT : Top-K produk untuk setiap pelanggan uji
  4   FOR each keranjang b DO
  5       d_b <- r_b^(n-1-b) * r_g^(m-1-j) / (|G_j| * g)
  6       c_b <- MAX_y EXP(-(tau_b - a_y)^2 / (2 * sigma^2))
  7   END FOR
  8   FOR each pelanggan u DO
  9       D_u <- SUM d_b;  S_u <- SUM c_b
  10      lambda_u <- lambda * MIN(1, S_u)
  11      w_b <- (1 - lambda_u) * d_b + lambda_u * D_u * c_b / S_u
  12  END FOR
  13  L   <- LIFT bulanan setiap tag dari H
  14  r_i <- SUM W_i * tanh(ln L(bulan t)) / MAX(nu, SUM W_i)
  15  P   <- SUM w_b * x_b per pelanggan
  16  P~  <- P * (1 + gamma * r), skalakan agar jumlah P tetap
  17  FOR each pelanggan uji u DO
  18      N_u <- k pelanggan terdekat dari P~ (tanpa u sendiri)
  19      R_u <- alpha * P~_u + (1 - alpha) * RATA-RATA(P~_v, v IN N_u)
  20      Top_K <- K produk dengan R_u terbesar DAN R_u > 0
  21  END FOR
  22  RETURN Top_K beserta kontribusi skor
  ```
] <kode-tifu-musiman>

=== Metode Pembanding, Ablasi, dan Kontrol

Metode usulan dibandingkan dengan beberapa pembanding dan varian yang dijalankan pada pelanggan, katalog, dan target yang sama. Varian ablasi digunakan untuk mengetahui sumbangan setiap komponen, sedangkan varian kontrol digunakan untuk memastikan bahwa peningkatan berasal dari informasi musim. Seluruh varian dirangkum pada @tabel-skenario.

#[
  #show table: set text(size: 10pt)
  #set table.cell(breakable: false)
  #figure(
    table(
      columns: (2.6cm, 3.6cm, 1fr),
      align: left + top,
      inset: 5pt,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header([*Kelompok*], [*Varian*], [*Keterangan*]),
      table.cell(rowspan: 5)[Pembanding],
      [Populer], [Produk dengan jumlah keranjang terbanyak sebelum $t$.],
      [Populer tahunan], [Popularitas pada bulan yang sama tahun sebelumnya.],
      [Frekuensi pribadi], [Proporsi keranjang pelanggan yang memuat setiap produk.],
      [TIFU-KNN dasar], [Bobot dasar dengan pencarian tetangga terbaik antara Euclidean dan _cosine_.],
      [TIFU-KNN metode tetangga lain], [Dua metode pencarian tetangga lainnya dari Euclidean, _cosine_, dan Jaccard, masing-masing dengan $k$ dan $alpha$ terbaiknya.],
      [Usulan], [Musiman (label LLM)], [Kernel tahunan dan faktor produk pada profil dan tetangga.],
      table.cell(rowspan: 5)[Ablasi komponen],
      [Tahunan saja], [Kernel tahunan tanpa label ($gamma = 0$).],
      [Faktor produk saja], [Faktor produk tanpa kernel tahunan ($lambda = 0$).],
      [Musiman (kata kunci)], [Metode usulan dengan label kata kunci.],
      [Musiman (tanpa label)], [Relevansi dari _lift_ setiap produk pada riwayatnya sendiri (@eq-lift-produk).],
      [Kalender bulanan], [Jarak bulan melingkar, aktivasi label menurut kalender, dan porsi label tingkat keranjang $eta$.],
      table.cell(rowspan: 3)[Ablasi tahap],
      [Profil saja], [Informasi musim hanya pada profil skor.],
      [Tetangga saja], [Informasi musim hanya pada pencarian tetangga.],
      [Pengurutan ulang], [Informasi musim hanya pada skor akhir (@eq-pengurutan-ulang).],
      table.cell(rowspan: 2)[Kontrol],
      [Plasebo], [Kernel dan aktivitas label digeser enam bulan.],
      [Label acak], [Label dipertukarkan secara acak antarproduk.],
    ),
    caption: [Metode Pembanding, Ablasi, dan Kontrol],
    supplement: [Tabel],
    placement: auto,
  ) <tabel-skenario>
]

Varian plasebo menghitung rekomendasi Januari seolah-olah konteksnya Juli, sedangkan batas riwayat tetap sebelum $t$. Jika plasebo memberi hasil yang sama baiknya dengan metode usulan, peningkatan kemungkinan berasal dari perubahan bobot itu sendiri, bukan dari kecocokan musim. Varian kontrol diturunkan dari parameter metode usulan tanpa penyetelan ulang.

Varian musiman tanpa label digunakan untuk mengetahui apakah label diperlukan. Setiap produk diperlakukan sebagai tag sendiri, sehingga _lift_ dihitung dari riwayat produk itu saja seperti pada @eq-lift-produk. Penyebutnya adalah kemunculan yang diharapkan bila produk tidak musiman, dan $beta_p = 20$ pengamatan semu menarik produk yang jarang dibeli ke arah 1. Relevansi produk menjadi $r_i (t) = tanh(ln L_i (q_t))$, sedangkan tahap lainnya sama dengan metode usulan. Jika varian ini lebih buruk daripada metode usulan, pengelompokan produk melalui label memberi manfaat, terutama bagi produk yang jarang dibeli atau baru dijual.

$ L_i (q) = (n_(q,i) + beta_p) / (N_q pi_i + beta_p), quad pi_i = (sum_(q') n_(q',i)) / (sum_(q') N_(q')) $ <eq-lift-produk>

=== Validasi Parameter

Parameter dipilih pada periode validasi dalam dua tahap. Tahap pertama mencari parameter TIFU-KNN dasar dalam dua langkah. Langkah 1a memilih bobot riwayat, $k$, dan $alpha$ dengan jarak Euclidean sesuai kode resmi dari 756 kombinasi. Langkah 1b memakai bobot terpilih, lalu membandingkan jarak Euclidean, _cosine_, dan Jaccard dengan $k$ dan $alpha$ dipilih ulang untuk setiap metode dari 126 kombinasi. TIFU-KNN dasar memakai metode terbaik antara Euclidean dan _cosine_, sedangkan dua metode lainnya menjadi pembanding. Tahap kedua memakai parameter dasar terpilih, lalu mencari parameter tambahan setiap varian. Kandidat nilai parameter ditunjukkan pada @tabel-parameter.

#figure(
  table(
    columns: (1fr, 1.6cm, 5cm),
    align: (left + top, center + top, left + top),
    inset: 5pt,
    fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
    table.header([*Parameter*], [*Simbol*], [*Kandidat Nilai*]),
    table.cell(colspan: 3)[_Tahap 1a: bobot riwayat TIFU-KNN dasar dengan jarak Euclidean (756 kombinasi)_],
    [Jumlah kelompok], [$m$], [3; 7],
    [Peluruhan keranjang], [$r_b$], [0,7; 0,9; 1],
    [Peluruhan kelompok], [$r_g$], [0,5; 0,7; 0,9],
    [Jumlah tetangga], [$k$], [5; 10; 15; 25; 50; 100; 200],
    [Bobot profil pribadi], [$alpha$], [0,1; 0,2; 0,3; 0,5; 0,7; 0,9],
    table.cell(colspan: 3)[_Tahap 1b: metode pencarian tetangga (126 kombinasi)_],
    [Metode pencarian tetangga], [–], [Euclidean; _cosine_; Jaccard],
    [Jumlah tetangga, bobot profil pribadi], [$k, alpha$], [Seperti tahap 1a],
    table.cell(colspan: 3)[_Tahap 2: parameter musiman setiap varian_],
    [Kekuatan kernel tahunan], [$lambda$], [0; 0,1; 0,25; 0,5],
    [Lebar kernel tahunan], [$sigma$], [15; 30; 45 hari],
    [Kekuatan faktor produk], [$gamma$], [0; 0,25; 0,5; 0,75; 0,9],
    [Kekuatan pengurutan ulang], [$gamma$], [0; 0,05; 0,1; 0,25; 0,5; 0,75; 0,9],
    [Cara menghitung relevansi (khusus label LLM)], [$nu$], [0; 1],
    [Kalender bulanan], [$lambda, sigma, eta$], [$lambda$ seperti di atas; $sigma$: 1; 2; 3 bulan; $eta$: 0; 0,5; 1],
  ),
  caption: [Kandidat Nilai Parameter pada Validasi],
  supplement: [Tabel],
  placement: auto,
) <tabel-parameter>

Setiap kombinasi dievaluasi pada Desember 2010, Januari 2011, dan Februari 2011 dengan cara yang sama seperti evaluasi uji. Kombinasi terbaik dipilih berdasarkan rata-rata NDCG\@20 antarbulan, lalu _Recall_\@20, lalu tambahan musim yang lebih kecil jika masih sama. Nilai 0 selalu tersedia sehingga validasi dapat memilih untuk tidak memakai informasi musim jika informasi tersebut tidak membantu. Jika $nu = 0$ dan $nu = 1$ sama baiknya, rumus rata-rata berbobot ($nu = 0$) yang dipakai. Setelah validasi, parameter dibekukan.

=== Evaluasi dan Analisis Hasil

Evaluasi dilakukan bergulir pada setiap bulan uji. Riwayat bertambah ketika evaluasi berpindah bulan, tetapi parameter tetap. _Recall_\@K dan NDCG\@K pada $K = 5$, 10, dan 20 dihitung per pelanggan, dirata-ratakan per bulan, lalu dirata-ratakan antarbulan sehingga setiap bulan berbobot sama. Analisis tambahan meliputi _recall_ produk ulang dan produk baru, hasil per bulan karena manfaat musim diperkirakan terkonsentrasi menjelang puncak musim, serta studi kasus pembagian bobot keranjang dan kontribusi skor pelanggan tertentu. Selain itu, dianalisis subset musiman, yaitu produk target yang _lift_ produknya sendiri (@eq-lift-produk) paling sedikit 2 pada bulan evaluasi, beserta porsi produk tersebut di dalam Top-$K$. Kriteria ini tidak bergantung pada sumber label mana pun, sehingga adil bagi label LLM maupun label kata kunci. Kriteria berbasis label, yaitu produk bertag kata kunci atau LLM dengan _lift_ tag paling sedikit 1,5, hanya dipakai sebagai pembanding. Penanda subset ini hanya untuk analisis dan tidak dipakai model. Untuk menjelaskan hasil, juga dihitung selisih per bulan setiap varian ablasi dan porsi pelanggan uji yang memiliki keranjang di sekitar tanggal yang sama pada tahun sebelumnya.

Semua varian pada @tabel-skenario dihitung dan dilaporkan dalam tiga tabel, yaitu tabel utama yang memuat pembanding dan metode usulan, tabel pendukung yang memuat ablasi dan kontrol, serta lampiran yang memuat pembanding tambahan. Uji signifikansi hanya dilakukan pada pasangan yang ditetapkan sebelum validasi dan uji dijalankan, seperti pada @tabel-uji-terencana. Pasangan tersebut dibagi menjadi keluarga utama dan keluarga pendukung. Setiap pasangan diuji pada NDCG\@20 dan _Recall_\@20 dengan uji acak berpasangan sebanyak 10.000 pertukaran tanda per pelanggan (@eq-uji-acak) dan selang kepercayaan _bootstrap_ klaster pelanggan sebanyak 2.000 kali. Koreksi Holm diterapkan di dalam setiap keluarga untuk setiap metrik.

#[
  #show table: set text(size: 10pt)
  #set table.cell(breakable: false)
  #figure(
    table(
      columns: (1.1cm, 3.3cm, 3.1cm, 1fr),
      align: left + top,
      inset: 5pt,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header([*Kode*], [*Varian*], [*Pembanding*], [*Pertanyaan*]),
      table.cell(colspan: 4)[_Keluarga utama_],
      [U1], [Musiman (label LLM)], [TIFU-KNN dasar], [Apakah metode usulan lebih baik daripada TIFU-KNN dasar?],
      [U2], [Musiman (kata kunci)], [TIFU-KNN dasar], [Apakah metode usulan dengan label kata kunci lebih baik daripada TIFU-KNN dasar?],
      [U3], [TIFU-KNN dasar], [Frekuensi pribadi], [Apakah TIFU-KNN dasar merupakan pembanding yang kuat?],
      [U4], [Musiman (label LLM)], [Musiman (kata kunci)], [Apakah label LLM berbeda dari label kata kunci?],
      [U5], [Musiman (label LLM)], [Pengurutan ulang], [Apakah informasi musim sebelum pencarian tetangga lebih baik daripada setelah skor dihitung?],
      table.cell(colspan: 4)[_Keluarga pendukung_],
      [D1], [Faktor produk saja], [Tahunan saja], [Komponen mana yang lebih berpengaruh?],
      [D2], [Musiman (label LLM)], [Faktor produk saja], [Apakah kernel tahunan menambah manfaat di atas faktor produk?],
      [D3], [Musiman (kata kunci)], [Kalender bulanan], [Dengan label yang sama, apakah aktivasi berbasis data lebih baik daripada kalender?],
      [D4], [Musiman (label LLM)], [Profil saja], [Apakah informasi musim pada pencarian tetangga menambah manfaat?],
      [D5], [Musiman (label LLM)], [Tetangga saja], [Apakah informasi musim pada profil skor menambah manfaat?],
      [D6], [Musiman (label LLM)], [Musiman (tanpa label)], [Apakah label lebih berguna daripada _lift_ setiap produk tanpa label?],
      [D7], [Plasebo], [TIFU-KNN dasar], [Apakah informasi musim yang digeser enam bulan merugikan?],
      [D8], [Musiman (label LLM)], [Label acak], [Apakah label yang benar lebih baik daripada label yang diacak?],
    ),
    caption: [Pasangan Uji Terencana],
    supplement: [Tabel],
    placement: auto,
  ) <tabel-uji-terencana>
]

Hasil yang tidak signifikan tidak berarti kedua varian sama. Karena itu, sebelum uji dijalankan ditetapkan batas setara sebesar 50% dari kenaikan metode usulan atas TIFU-KNN dasar pada periode validasi, sehingga batas ini tidak dipengaruhi data uji. Dua varian dinyatakan setara jika selisihnya tidak signifikan dan seluruh selang kepercayaan 95%-nya berada di dalam batas tersebut. Jika selisihnya tidak signifikan tetapi selang kepercayaannya melewati batas, hasilnya dinyatakan belum dapat disimpulkan. Karena kenaikan pada validasi cenderung lebih besar daripada pada data uji, penilaian setara juga diulang sebagai analisis kepekaan dengan batas yang lebih ketat, yaitu setengah dari kenaikan metode usulan pada data uji. Jumlah pasangan yang hasilnya naik, turun, dan tetap juga dilaporkan. Untuk mencegah kebocoran data dan kesalahan perhitungan, pengujian unit akan memeriksa batas waktu riwayat, keunikan produk dalam keranjang, larangan memilih diri sendiri sebagai tetangga, kesamaan jumlah bobot sebelum dan sesudah pembobotan musim, kesesuaian jumlah kontribusi dengan skor, relevansi berbobot kekuatan, penanda subset musiman, dan prosedur uji terencana. _Seed_, periode, versi dataset, model LLM, instruksi, dan versi pustaka dicatat agar setiap eksperimen dapat diulang.

=== Penyusunan Tampilan _Dashboard_ dengan LLM

Pada _dashboard_, LLM menyusun urutan produk yang ditampilkan untuk pelanggan yang dipilih. Peran ini sengaja dibatasi agar bias LLM sebagai pengurut langsung @hou2024large tidak memengaruhi mesin rekomendasi. LLM hanya mengurutkan ulang $n_c = 30$ kandidat teratas metode usulan pada waktu $t$, tidak dapat menambahkan produk di luar kandidat, dan tidak mengubah skor TIFU-KNN. Dengan 30 kandidat, LLM dapat menaikkan produk pada peringkat 21--30 ke dalam Top-20. Langkah perhitungannya ditunjukkan pada @kode-tampilan-llm.

#subjudul[a. Masukan _Prompt_]

Masukan disusun hanya dari riwayat sebelum $t$ dan dikirim sebagai data JSON yang terpisah dari instruksi sistem. Isinya dirangkum pada @tabel-masukan-llm. Riwayat ditulis dari keranjang paling lama ke paling baru, dan keranjang terbaru disebut lagi dalam satu kalimat sesuai _recency-focused prompting_ @hou2024large. Bukti setiap kandidat merangkum komponen yang dipakai metode usulan, yaitu frekuensi dan kebaruan pembelian pribadi, pembelian sekitar tanggal yang sama pada tahun sebelumnya, porsi tetangga yang pernah membeli, serta relevansi musiman $r_i (t)$. Skor dan peringkat model tidak dikirim, dan ID kandidat P01--P30 dibagikan secara acak agar LLM tidak sekadar menyalin urutan model. Identitas pelanggan, nomor faktur, kode produk, dan tahun transaksi juga tidak dikirim. Waktu dinyatakan dalam jumlah hari sebelum $t$, sehingga data yang dikirim tidak memuat informasi pribadi dan lebih sulit dikenali sebagai bagian dari dataset publik.

#[
  #show table: set text(size: 10pt)
  #figure(
    table(
      columns: (3.6cm, 1fr),
      align: left + top,
      inset: 5pt,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header([*Komponen*], [*Isi*]),
      [Bulan target], [Nama bulan dari $t$, tanpa tahun.],
      [Keranjang terbaru], [Lima keranjang terakhir sebelum $t$, dari yang paling lama. Setiap keranjang berisi jumlah hari sebelum $t$ dan paling banyak 15 nama produk, dengan produk kandidat didahulukan.],
      [Catatan keranjang terbaru], [Satu kalimat berisi jumlah hari dan lima nama produk pada keranjang terakhir.],
      [Keranjang musim sebelumnya], [Paling banyak dua keranjang lain yang dibeli dalam 30 hari dari $a_y$ pada @eq-kernel-tahunan, dengan $y in {1, 2, 3}$.],
      [Bukti setiap kandidat], [Nama produk, jumlah keranjang pelanggan yang memuatnya, jumlah hari sejak pembelian terakhir, penanda pembelian sekitar tanggal yang sama pada tahun sebelumnya, porsi $k$ tetangga yang pernah membelinya, $r_i (t)$, dan tag musim atau acara.],
    ),
    caption: [Komponen Masukan LLM pada Penyusunan Tampilan _Dashboard_],
    supplement: [Tabel],
    placement: auto,
  ) <tabel-masukan-llm>
]

#subjudul[b. Teknik _Prompting_]

Teknik yang digunakan beserta referensinya dirangkum pada @tabel-teknik-prompting. Instruksi sistem memuat peran, tugas mengurutkan seluruh kandidat, sumber bukti yang boleh dipakai, lima petunjuk domain, dan aturan keluaran. Petunjuk domain diturunkan dari kajian NBR dan dari rancangan metode usulan. Produk ulang merupakan bagian keranjang yang paling mudah diperkirakan @li2023next, keranjang terbaru paling mencerminkan kebutuhan saat ini, produk yang sedang musim dinaikkan dan produk di luar musim diturunkan sesuai $r_i (t)$, produk yang dibeli tetangga menjadi tambahan setelah produk ulang, serta posisi dan ID kandidat tidak bermakna. Selain peringkat lengkap, LLM memberi alasan paling banyak 15 kata untuk sepuluh produk teratas agar pengguna dapat memeriksa dasar urutannya.

#[
  #show table: set text(size: 10pt)
  #figure(
    table(
      columns: (3.4cm, 1fr, 3.3cm),
      align: left + top,
      inset: 5pt,
      fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
      table.header([*Teknik*], [*Penerapan*], [*Referensi*]),
      [Instruksi sistem _zero-shot_], [Peran, tugas, sumber bukti, petunjuk domain, dan aturan keluaran tanpa contoh jawaban.], [#citet(<brown2020language>); #citet(<schulhoff2024prompt>)],
      [Pengurutan _list-wise_], [Seluruh 30 kandidat diurutkan dalam satu permintaan.], [#citet(<dai2023uncovering>); #citet(<sun2023chatgpt>)],
      [_Recency-focused prompting_], [Riwayat kronologis dan kalimat khusus tentang keranjang terbaru.], [#citet(<hou2024large>)],
      [_Bootstrapping_ urutan kandidat], [$Z = 3$ permintaan dengan urutan kandidat acak, digabung dengan hitungan Borda (@eq-borda).], [#citet(<hou2024large>); #citet(<dwork2001rank>); #citet(<liu2024lost>)],
      [Pemisahan data dan instruksi], [Masukan pengguna dinyatakan sebagai data JSON, bukan instruksi.], [#citet(<greshake2023not>)],
      [Keluaran terstruktur], [Skema JSON membatasi ID pada kandidat dan jumlahnya sama dengan $n_c$.], [#citet(<willard2023efficient>)],
    ),
    caption: [Teknik _Prompting_ pada Penyusunan Tampilan _Dashboard_],
    supplement: [Tabel],
    placement: auto,
  ) <tabel-teknik-prompting>
]

#subjudul[c. Validasi dan Penggabungan Keluaran]

Setiap keluaran diperiksa oleh kode. ID yang tidak ada di kandidat dan ID ganda dibuang. Jika ID yang sah kurang dari 80% kandidat, keluaran ditolak. Jika tidak, ID yang terlewat ditambahkan di akhir menurut urutan model. Peringkat dari permintaan yang sah digabung dengan @eq-borda, dan nilai yang sama diurutkan menurut urutan model. Jika ketiga permintaan gagal, _dashboard_ menampilkan urutan model dan menandainya sebagai cadangan. Keluaran yang sah disimpan sehingga tampilan yang sama dapat dibuka ulang tanpa memanggil LLM kembali.

#kode-semu(caption: [Penyusunan Tampilan _Dashboard_ dengan LLM])[
  ```
  1   INPUT  : pelanggan u, waktu t, metode usulan, LLM, Z = 3, n_c = 30
  2   OUTPUT : urutan tampilan, alasan, dan status
  3   C   <- n_c produk teratas metode usulan untuk u pada t
  4   ID  <- P01..P30 dibagikan acak ke anggota C
  5   M   <- bulan target, keranjang terbaru, keranjang musim
  6          sebelumnya, dan bukti setiap kandidat (data < t)
  7   FOR z = 1 TO Z DO
  8       pi_z  <- urutan acak anggota C
  9       out_z <- LLM(instruksi sistem, M dengan kandidat pi_z, skema)
  10      buang ID asing atau ganda dari out_z
  11      IF ID sah < 0.8 * n_c THEN out_z ditolak
  12      ELSE lengkapi out_z dengan ID hilang menurut urutan model
  13  END FOR
  14  IF ada out_z yang sah THEN
  15      urutan <- urutkan C menurut Borda dari out_z yang sah
  16  ELSE
  17      urutan <- urutan metode usulan (cadangan)
  18  RETURN urutan, alasan, status
  ```
] <kode-tampilan-llm>

#subjudul[d. Evaluasi Tampilan LLM]

Karena LLM dipanggil per pelanggan, evaluasi dilakukan pada sampel acak 30 pelanggan untuk setiap bulan uji dengan _seed_ tetap, yaitu 270 pasangan pelanggan dan bulan atau 810 permintaan. Pada pelanggan yang sama dibandingkan empat urutan: urutan metode usulan sebagai pembanding utama, urutan LLM hasil gabungan tiga permintaan, urutan LLM dari permintaan pertama saja untuk menilai manfaat _bootstrapping_, dan TIFU-KNN dasar. Kualitas diukur dengan _Recall_\@K dan NDCG\@K, lalu selisih terhadap urutan metode usulan diuji dengan uji acak berpasangan, selang kepercayaan _bootstrap_, dan koreksi Holm seperti pada evaluasi utama. Selain itu dilaporkan proporsi permintaan yang sah, jumlah ID tidak sah atau ganda, proporsi pelanggan yang memakai cadangan, dan rata-rata $tau_"pos"$ pada @eq-tau-posisi. Urutan LLM selalu ditampilkan berdampingan dengan urutan model beserta metriknya, sehingga pengguna dapat melihat apakah urutan LLM membantu atau justru menurunkan kualitas rekomendasi.

=== _Dashboard_ Demonstrasi

Hasil rekomendasi akan ditampilkan melalui _dashboard_ berbasis _web_ yang dibangun dengan Streamlit. _Dashboard_ membaca hasil eksperimen yang telah disimpan, sehingga model tidak perlu dijalankan ulang. _Dashboard_ dirancang terdiri atas lima halaman. Halaman ringkasan menampilkan _Recall_\@K dan NDCG\@K setiap varian, selisih terhadap TIFU-KNN dasar beserta selang kepercayaan dan nilai _p_ Holm, tren per bulan, serta hasil evaluasi tampilan LLM. Halaman rekomendasi per pelanggan menampilkan keranjang aktual dan dua daftar rekomendasi berdampingan, dengan penanda produk yang dibeli, relevansi musiman, perubahan peringkat, serta kontribusi profil pribadi dan tetangga. Halaman tampilan LLM menampilkan urutan model dan urutan LLM berdampingan beserta alasan singkat, metrik terhadap keranjang aktual, rincian setiap permintaan, dan _prompt_ yang dikirim. Halaman bobot keranjang menampilkan $d_b$, $c_b$, dan $w_b$, sedangkan halaman pengaturan menampilkan parameter hasil validasi dan catatan pengaturan eksperimen. Pengguna dapat memilih bulan, pelanggan, metode, dan nilai $K$, sehingga perubahan peringkat akibat informasi musim dapat diamati secara langsung. LLM hanya dipanggil ketika pengguna menekan tombol penyusunan pada halaman tampilan LLM.

== Bahan dan Peralatan yang Digunakan

Bahan penelitian adalah dataset Online Retail II yang tersedia secara publik di UCI Machine Learning Repository @chen2012online. Dataset ini dilisensikan dengan Creative Commons Attribution 4.0 International (CC BY 4.0), sehingga boleh digunakan dan diolah untuk penelitian dengan mencantumkan sumbernya. _Customer ID_ pada dataset berupa nomor anonim, dan nomor tersebut tidak dikirim ke LLM. Data yang dikirim ke LLM hanya berupa nama produk, nama bulan, dan ringkasan angka tanpa informasi pribadi, sehingga tetap aman meskipun penyedia layanan menyimpan atau meninjau masukan. Ketentuan layanan penyedia LLM yang dipilih, terutama tentang pemakaian data masukan, diperiksa sebelum layanan digunakan. Peralatan penelitian terdiri atas perangkat keras dan perangkat lunak berikut.

=== Perangkat Keras

Pengolahan data dan eksperimen akan dijalankan pada komputer jinjing ASUS ROG Strix G513RC dengan prosesor AMD Ryzen 7 6800HS (8 inti, 16 utas), memori 16 GB, dan sistem operasi Windows 11. Seluruh perhitungan menggunakan _Central Processing Unit_ (CPU), dan _notebook_ yang sama juga dapat dijalankan di Google Colab. Penelitian ini tidak melatih LLM karena pelabelan dan penyusunan tampilan dilakukan oleh layanan LLM melalui API.

=== Perangkat Lunak

Perangkat lunak yang digunakan disajikan pada @tabel-perangkat-lunak.

#figure(
  table(
    columns: (4.2cm, 2cm, 1fr),
    align: left + top,
    fill: (_, row) => if row == 0 { rgb("#E8E8E8") },
    table.header([*Perangkat Lunak*], [*Versi*], [*Kegunaan*]),
    [Python, Jupyter, Google Colab], [3.11], [Menjalankan seluruh tahapan dalam _notebook_.],
    [pandas dan openpyxl], [2.3; 3.1], [Membaca Excel, membersihkan transaksi, membentuk keranjang.],
    [NumPy dan SciPy], [2.1; 1.16], [Menghitung bobot, matriks jarang, jarak, dan uji statistik.],
    [python-dateutil], [2.9], [Menentukan tanggal Paskah.],
    [requests dan API LLM], [2.32; --], [Mengirim permintaan pelabelan produk dan penyusunan tampilan.],
    [Matplotlib], [3.10], [Membuat grafik dan diagram alir.],
    [Streamlit dan Plotly], [1.58; 6.5], [Membangun _dashboard_ dan grafik interaktif.],
    [Typst], [--], [Menyusun naskah.],
  ),
  caption: [Perangkat Lunak dan Kegunaannya],
  supplement: [Tabel],
) <tabel-perangkat-lunak>

== Urutan Pelaksanaan Penelitian

Penelitian direncanakan berlangsung selama enam bulan, yaitu Januari--Juni 2027, dan dilaksanakan di Departemen Teknik Informatika, Fakultas Teknologi Elektro dan Informatika Cerdas, Institut Teknologi Sepuluh Nopember, Surabaya. Kegiatan mengikuti urutan pada @gambar-alur-penelitian: studi literatur dan pemantapan rancangan, persiapan data, pelabelan dan pemeriksaan kualitas label, implementasi beserta pengujian unit, validasi parameter, evaluasi bulanan beserta ablasi dan kontrol, analisis hasil, pembuatan _dashboard_ beserta perancangan _prompt_ tampilan, evaluasi tampilan LLM, serta penyusunan buku Tugas Akhir. Beberapa kegiatan berjalan bersamaan, misalnya pemeriksaan kualitas label dilakukan sambil menyelesaikan implementasi, dan perancangan _prompt_ tampilan dimulai sambil menganalisis hasil. Lini masa pengerjaan dalam satuan bulan ditunjukkan pada @tabel-jadwal.

#[
  #show table: set text(size: 10pt)
  // (nomor aktivitas, bulan ke-): bulan 1 = Januari 2027, ..., bulan 6 = Juni 2027
  #let jadwal = (
    (1, 1), (2, 1), (3, 2), (4, 2), (4, 3), (5, 2), (5, 3), (6, 4), (7, 4),
    (8, 4), (8, 5), (9, 5), (10, 5), (10, 6), (11, 4), (11, 5), (11, 6),
  )
  #figure(
    table(
      columns: (0.9cm, 1fr) + (1.15cm,) * 6,
      inset: (x: 4pt, y: 5pt),
      align: (col, row) => if col == 1 and row > 0 { left + horizon } else { center + horizon },
      fill: (col, row) => if row > 0 and jadwal.any(p => p.at(0) == row and p.at(1) == col - 1) { rgb("#9CC2E5") },
      table.header(
        [*No*], [*Aktivitas*], ..([Jan], [Feb], [Mar], [Apr], [Mei], [Jun]).map(b => strong(b)),
      ),
      ..(
        [Studi literatur dan pemantapan rancangan],
        [Persiapan data dan analisis pola musiman],
        [Pelabelan produk dengan LLM dan kata kunci],
        [Pemeriksaan kualitas label],
        [Implementasi dan pengujian unit],
        [Validasi parameter],
        [Evaluasi bulanan, ablasi, dan kontrol],
        [Analisis hasil dan uji signifikansi],
        [Pembuatan _dashboard_ dan perancangan _prompt_ tampilan],
        [Evaluasi tampilan LLM pada sampel pelanggan],
        [Penyusunan buku dan persiapan sidang],
      ).enumerate().map(((i, nama)) => ([#(i + 1)], nama) + ([],) * 6).flatten(),
    ),
    caption: [Lini Masa Pengerjaan Penelitian],
    supplement: [Tabel],
  ) <tabel-jadwal>
]
