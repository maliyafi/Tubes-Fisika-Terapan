# Audit Kode, Data, dan Visualisasi

## Arsitektur yang dipertahankan

- Python dan NumPy: simulasi dinamika rotasi serta ekspor CSV.
- Gnuplot: seluruh grafik kuantitatif dan visualisasi 3D konseptual.
- CSV Stage 4: sumber data untuk seluruh grafik kuantitatif.
- LaTeX: naskah makalah.

Tidak ada Matplotlib atau Pandas dalam alur proyek ini. `requirements.txt` hanya memuat NumPy; Gnuplot merupakan aplikasi terpisah dan tidak dipasang melalui `pip`.

## Pemeriksaan data yang tersedia

Lima CSV skenario memiliki jumlah baris data dan kondisi akhir berikut:

| Rasio torsi (λ) | Jumlah titik | Waktu akhir (t*) | Kecepatan akhir (ω*) |
|---:|---:|---:|---:|
| 0,50 | 201 | 2,00 | 0,00 |
| 0,75 | 401 | 4,00 | 0,00 |
| 1,00 | 501 | 5,00 | 1,00 |
| 1,25 | 501 | 5,00 | 2,25 |
| 1,50 | 501 | 5,00 | 3,50 |

Kolom CSV yang digunakan oleh Gnuplot:

- Grafik 1: kolom 1 (`lambda`) dan 4 (`alpha_star`); titik diambil dari setiap CSV. Garis lurus adalah hubungan analitis `alpha_star = lambda - 1`.
- Grafik 2: kolom 2 (`t_star`) dan 3 (`omega_star`).
- Grafik 3: kolom 2 (`t_star`) dan 5 (`theta_star`).
- Grafik 4 panel (a)–(c): kolom 2 terhadap kolom 6–8; panel (d)–(f): kolom 5 terhadap kolom 9–11.

## Berkas pembuat visualisasi

- `gnuplot/plot_semua.gp`: menghasilkan Grafik 1–4.
- `gnuplot/visualisasi_3d.gp`: menghasilkan ilustrasi geometris konseptual mekanisme.

Visualisasi 3D bukan simulasi dinamika tiga dimensi, bukan rekonstruksi produk komersial, dan dimensinya bersifat skematis.

## Batas verifikasi

CSV dan ringkasan verifikasi berasal dari simulasi Stage 4 yang telah tersedia. Kode simulasi dan CSV tidak diubah dalam revisi ini. Skrip Gnuplot diperiksa secara statis, tetapi belum dieksekusi pada lingkungan penyuntingan karena Gnuplot tidak tersedia. Oleh sebab itu:

1. Jangan menganggap PNG yang saat ini berada di `images/` sebagai keluaran terverifikasi dari skrip Gnuplot.
2. Jalankan kedua skrip Gnuplot pada komputer yang telah memasang Gnuplot dengan dukungan `pngcairo`.
3. Setelah berhasil, periksa kelima PNG dan gunakan keluaran tersebut pada makalah.

## Perintah dari direktori akar proyek

```powershell
gnuplot gnuplot/plot_semua.gp
gnuplot gnuplot/visualisasi_3d.gp
```

Simulasi Python tidak perlu dijalankan ulang selama CSV Stage 4 yang tersedia tetap digunakan.
