// ============================================================
// AUTO — Entry point utama, orchestrator dokumen. Jangan diubah.
// ============================================================

#import "template/lib.typ": *
#import "template/template.typ": template
#import "content/01-halaman-judul.typ": halaman-judul
#import "content/02-lembar-pengesahan.typ": lembar-pengesahan
#import "content/03-abstrak.typ": halaman-abstrak

// Load metadata dari data.yaml
#let data = yaml("data.yaml")

// Document metadata
#set document(
  title: data.judul.id.replace("_", ""),
  author: data.mahasiswa.nama,
)

// Wrap semua konten dalam template
#show: template

// Tulisan pada halaman kosong sisipan halaman-kosong-ganjil().
#set page(foreground: teks-halaman-kosong)

// ============================================================
// HALAMAN SAMPUL (tanpa nomor halaman)
// ============================================================
#set page(numbering: none)

// 1. Halaman judul dalam (putih)
#halaman-judul(data, lang: "id")
#halaman-kosong(lang: "id")
#halaman-judul(data, lang: "en")
#halaman-kosong(lang: "en")

// ============================================================
// FRONT MATTER — penomoran romawi, mulai i dari Lembar Pengesahan
// halaman-kosong-ganjil() hanya menyisipkan halaman kosong jika bagian
// sebelumnya berakhir di halaman ganjil, sehingga setiap bagian dan setiap
// bab selalu dimulai di halaman ganjil.
// ============================================================
#set page(numbering: "i")
#counter(page).update(1)

// Lembar Pengesahan
#lembar-pengesahan(data, lang: "id")
#halaman-kosong-ganjil(lang: "id")
#lembar-pengesahan(data, lang: "en")
#halaman-kosong-ganjil(lang: "en")

// Abstrak
#halaman-abstrak(data, lang: "id")
#halaman-kosong-ganjil(lang: "id")
#halaman-abstrak(data, lang: "en")
#halaman-kosong-ganjil(lang: "en")

// Daftar Isi
#include "content/04-daftar-isi.typ"
#halaman-kosong-ganjil(lang: "id")

// Daftar Gambar
#include "content/05-daftar-gambar.typ"
#halaman-kosong-ganjil(lang: "id")

// Daftar Tabel
#include "content/06-daftar-tabel.typ"
#halaman-kosong-ganjil(lang: "id")

// Daftar Kode Semu
#include "content/07-daftar-kode-semu.typ"
#halaman-kosong-ganjil(lang: "id")

// Daftar Kode Sumber tidak dipakai: proposal tidak memuat kode sumber.
// Kode sumber dan lampiran hasil disimpan di ../bahan-buku-TA untuk buku TA.

// Daftar Singkatan
#include "content/09-daftar-singkatan.typ"
#halaman-kosong-ganjil(lang: "id")

// Daftar Simbol
#include "content/10-daftar-simbol.typ"
#halaman-kosong-ganjil(lang: "id")

// ============================================================
// MAIN MATTER — penomoran arab
// ============================================================

// #pagebreak()
#set page(numbering: "1")
#counter(page).update(1)
#counter(heading).update(0)

// Bab-bab — edit di content/chapters/01-bab1.typ dst.
#include "content/chapters/01-bab1.typ"
#halaman-kosong-ganjil(lang: "id")

#include "content/chapters/02-bab2.typ"
#halaman-kosong-ganjil(lang: "id")

#include "content/chapters/03-bab3.typ"
#halaman-kosong-ganjil(lang: "id")

// Daftar Pustaka
#include "content/11-daftar-pustaka.typ"
#halaman-kosong-ganjil(lang: "id", trailing: false)

