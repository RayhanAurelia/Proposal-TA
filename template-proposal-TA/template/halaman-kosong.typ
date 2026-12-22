// ============================================================
// AUTO — Sisipan halaman kosong antar bagian (cetak bolak-balik)
//
// Dipanggil EKSPLISIT di main.typ setelah setiap bagian yang
// harus diikuti blank page. Implementasinya sederhana:
//   1. pagebreak() — masuk ke halaman kosong
//   2. Teks tengah halaman
//   3. pagebreak() — keluar, siap untuk bagian berikutnya
//
// Asumsi: bagian sebelumnya selalu berakhir di halaman ganjil
// (tiap bagian dirancang 1 halaman). Jika genap, blank page akan
// jatuh di halaman ganjil — cukup hapus pemanggilan ini.
// ============================================================

#let halaman-kosong(lang: "id", trailing: true) = {
  let teks = if lang == "id" {
    "Halaman ini sengaja dikosongkan."
  } else {
    "This page is intentionally left blank."
  }
  pagebreak()
  align(center)[#text(style: "italic")[#teks]]
  if trailing { pagebreak() }
}

// Versi bersyarat: halaman kosong hanya disisipkan jika bagian sebelumnya
// berakhir di halaman ganjil, sehingga bagian berikutnya selalu dimulai di
// halaman ganjil. Jika bagian sebelumnya berakhir di halaman genap, tidak ada
// halaman kosong. Halaman kosong dibuat oleh pagebreak(to: "odd"), lalu
// tulisannya dipasang oleh teks-halaman-kosong pada foreground halaman.
#let halaman-kosong-ganjil(lang: "id", trailing: true) = {
  if trailing {
    [#metadata(lang) <akhir-bagian>]
    pagebreak(to: "odd")
  } else {
    // Bagian terakhir dokumen: tambahkan halaman kosong jika jumlah halaman ganjil.
    context if calc.odd(here().page()) { halaman-kosong(lang: lang, trailing: false) }
  }
}

// Dipasang di main.typ: #set page(foreground: teks-halaman-kosong).
// Halaman tepat sesudah akhir bagian yang jatuh di halaman ganjil adalah
// halaman kosong sisipan pagebreak(to: "odd").
#let teks-halaman-kosong = context {
  let p = here().page()
  let tanda = query(<akhir-bagian>).filter(m => {
    let q = m.location().page()
    calc.odd(q) and q == p - 1
  })
  if tanda.len() > 0 {
    let teks = if tanda.first().value == "id" {
      "Halaman ini sengaja dikosongkan."
    } else {
      "This page is intentionally left blank."
    }
    place(top + left, dx: 3cm, dy: 3cm,
      block(width: 16cm, align(center, text(style: "italic")[#teks])))
  }
}
