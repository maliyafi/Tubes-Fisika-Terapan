# Laporan Verifikasi Revisi Visualisasi

## Perubahan pada revisi ini

1. `gnuplot/plot_semua.gp`: grafik 1--3 dipertahankan. Grafik 4 diatur ulang menjadi dua baris dan tiga kolom agar label terbaca.
2. Panel daya menggunakan waktu tak berdimensi (`t*`) sebagai sumbu-x. Panel usaha menggunakan perpindahan sudut tak berdimensi (`theta*`) sebagai sumbu-x, sesuai definisi usaha sebagai fungsi perpindahan sudut.
3. Interval tanda skala sumbu-y grafik 4 ditetapkan per panel untuk menghindari penumpukan label pada panel usaha.
4. `gnuplot/visualisasi_3d.gp`: geometri konseptual dipertahankan. Stator ditampilkan sebagai selubung berongga dengan bibir atas dan bawah agar batas rotor lebih mudah dibedakan. Warna permukaan ditetapkan per komponen dan colorbox dinonaktifkan.
5. `paper/PAPER.tex`: uraian dan caption Gambar daya-usaha disesuaikan dengan enam panel dan sumbu-x yang benar.
6. `README.md`: penjelasan grafik 4 dan catatan status eksekusi diperbarui.

## Berkas yang sengaja tidak diubah

- Seluruh enam CSV pada `data/`.
- `src/stage4_simulasi_penggiling_lada.py`.
- `requirements.txt`.
- Persamaan, parameter, kondisi awal, dan skenario model.

## Status pengujian

| Pemeriksaan | Status |
|---|---|
| Pemeriksaan visual PNG paket sebelumnya | Dilakukan; grafik 4 dan visualisasi 3D memiliki masalah tata letak/warna |
| Perbaikan skrip Gnuplot | Dilakukan pada berkas sumber |
| Eksekusi ulang Gnuplot | Belum dapat dilakukan: executable tidak tersedia pada lingkungan ini |
| Validasi PNG hasil skrip revisi | Belum dilakukan |
| Perbandingan isi CSV | Tidak ada CSV yang diubah; SHA-256 sumber tetap dipertahankan dalam paket |
| Eksekusi ulang Python | Tidak dilakukan karena model dan kode numerik tidak diubah |
| Kompilasi ulang PDF | Belum dilakukan karena gambar hasil Gnuplot revisi belum tersedia |

## Pengujian pada komputer pengguna

Jalankan dari direktori akar repositori:

```powershell
gnuplot --version
gnuplot gnuplot/plot_semua.gp
gnuplot gnuplot/visualisasi_3d.gp
```

Pastikan empat PNG grafik dan satu PNG visualisasi 3D terbentuk ulang dan dapat dibuka. Periksa khususnya bahwa panel (d)--(f) grafik 4 menggunakan `theta*` sebagai sumbu-x dan bahwa warna stator serta rotor berbeda. Setelah gambar hasil revisi lolos pemeriksaan visual, kompilasi paper dari direktori `paper/` menggunakan `pdflatex PAPER.tex` dua kali.

Verifikasi numerik Stage 4 menilai konsistensi komputasi terhadap persamaan model, bukan validasi eksperimental terhadap mekanisme fisik.
