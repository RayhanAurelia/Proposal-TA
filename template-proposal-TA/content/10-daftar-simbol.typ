// ============================================================
// OPSIONAL EDIT — Daftar simbol, tambah/hapus baris sesuai kebutuhan
// ============================================================

#import "../template/lib.typ": headz

#headz[DAFTAR SIMBOL]
#v(1cm)
#set text(size: 12pt)
#table(
  columns: (3.2cm, 1fr),
  stroke: none,
  inset: (x: 0pt, y: 0.55em),
  [*Simbol*], [*Keterangan*],
  [$t$], [Waktu pembuatan rekomendasi (awal bulan)],
  [$u$, $v$], [Pelanggan yang diberi rekomendasi dan pelanggan lain],
  [$i$, $I_t$], [Produk dan katalog produk sebelum waktu rekomendasi],
  [$b$, $H_u$], [Keranjang dan riwayat keranjang pelanggan],
  [$x_(b,i)$], [Penanda ada atau tidaknya produk $i$ dalam keranjang $b$],
  [$n$, $m$, $g$], [Jumlah keranjang, kelompok yang diminta, dan kelompok yang terbentuk],
  [$j$, $G_j$], [Posisi kelompok dan kumpulan keranjang dalam kelompok tersebut],
  [$r_b$, $r_g$], [Faktor peluruhan keranjang dan kelompok],
  [$d_b$, $w_b$], [Bobot dasar dan bobot akhir keranjang],
  [$p_(u,i)$, $tilde(p)_(u,i)$], [Nilai produk pada profil pelanggan sebelum dan sesudah faktor musiman produk],
  [$k$, $N_u$], [Jumlah tetangga dan himpunan tetangga pelanggan],
  [$d_"euc"$, $d_"cos"$, $d_"jac"$], [Jarak Euclidean, jarak _cosine_, dan jarak Jaccard antarpelanggan],
  [$A_u$], [Himpunan produk yang pernah dibeli pelanggan],
  [$alpha$], [Bobot pengaruh profil pribadi],
  [$R_(u,i)$, $R'_(u,i)$], [Skor rekomendasi dan skor setelah pengurutan ulang],
  [$phi_sigma$, $sigma$], [Kernel Gaussian dan lebar kernel (hari)],
  [$tau_b$], [Waktu pembelian keranjang $b$],
  [$h$, $a_y$], [Geseran titik acuan (15 hari) dan titik acuan $y$ tahun sebelum $t$],
  [$c_b$], [Nilai kernel tahunan keranjang],
  [$D_u$, $S_u$], [Jumlah bobot dasar dan jumlah nilai kernel tahunan pelanggan],
  [$lambda$, $lambda_u$], [Kekuatan pembobotan tahunan dan kekuatan efektif pelanggan],
  [$ell$, $W_(i,ell)$], [Tag musim atau acara dan kekuatan hubungan produk dengan tag],
  [$q$, $q_t$], [Bulan kalender dan bulan dari waktu rekomendasi],
  [$n_(q,ell)$, $N_q$], [Kemunculan produk bertag $ell$ dan seluruh kemunculan produk pada bulan $q$],
  [$pi_ell$, $beta$], [Porsi rata-rata tag dan jumlah pengamatan semu penyusutan],
  [$L_ell (q)$], [_Lift_ bulanan tag $ell$],
  [$L_i (q)$, $n_(q,i)$, $pi_i$], [_Lift_ bulanan, kemunculan, dan porsi rata-rata produk $i$ pada varian tanpa label],
  [$beta_p$], [Jumlah pengamatan semu penyusutan per produk],
  [$r_i (t)$], [Relevansi musiman produk pada waktu rekomendasi],
  [$nu$], [Batas bawah penyebut relevansi: 0 untuk rata-rata berbobot, 1 untuk berbobot kekuatan],
  [$gamma$], [Kekuatan faktor musiman produk atau pengurutan ulang],
  [$M_u$, $tilde(M)_u$], [Jumlah profil pelanggan sebelum dan sesudah faktor musiman],
  [$eta$], [Porsi label tingkat keranjang pada varian kalender bulanan],
  [$K$, $P_u^K$, $T_u$], [Jumlah rekomendasi, himpunan rekomendasi, dan keranjang aktual],
  [$delta_(u,e)$, $T$], [Selisih metrik berpasangan dan statistik uji],
  [$B$, $J$], [Jumlah pengulangan uji acak dan jumlah perbandingan pada koreksi Holm],
  [$p_o$, $p_e$, $kappa$], [Kesepakatan teramati, kesepakatan karena kebetulan, dan Cohen's kappa],
  [$L_i^*$], [Puncak _lift_ bulanan produk $i$ dari riwayatnya sendiri pada pemeriksaan label],
  [$n_c$], [Jumlah kandidat yang diurutkan LLM pada _dashboard_],
  [$Z$, $z$], [Jumlah permintaan dengan urutan kandidat acak dan indeks permintaan],
  [$rho_z (i)$], [Posisi produk $i$ pada peringkat keluaran permintaan ke-$z$],
  [$"Borda"(i)$], [Nilai Borda produk $i$ hasil gabungan peringkat],
  [$tau_"pos"$, $n_s$, $n_d$], [Kendall $tau$ posisi serta jumlah pasangan searah dan berlawanan],
)
