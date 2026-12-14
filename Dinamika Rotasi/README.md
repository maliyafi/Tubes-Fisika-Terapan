# TUBES — Pemodelan Dinamika Rotasi Penggiling Lada Manual

Repositori ini memuat naskah akhir, kode simulasi Python, data CSV, skrip Gnuplot, dan hasil visualisasi untuk Tugas Besar Fisika Terapan.

## Deskripsi penelitian

Penelitian ini memodelkan pengaruh variasi torsi masukan terhadap respons dinamika rotasi mekanisme penggiling lada manual. Sistem disederhanakan menjadi satu derajat kebebasan rotasi yang terdiri atas knop, poros, dan rotor yang terhubung kaku. Stator dianggap diam, sedangkan pengaruh gesekan dan beban penggilingan direpresentasikan oleh torsi resistansi ekuivalen.

Penelitian dilakukan melalui pemodelan matematis dan simulasi komputasi. **Tidak dilakukan pembuatan prototipe, pengukuran sensor, ataupun pengujian fisik.** Visualisasi 3D merupakan ilustrasi geometris konseptual, bukan simulasi dinamika tiga dimensi atau rekonstruksi produk komersial.

## Identitas penyusun

- **Rayyan Aqila Anshori** — NRP 2042261073
- **Muhammad Ali Yafi’** — NRP 2042261022
- **Dosen Pengampu:** Ahmad Radhy, S.Si., M.Si.
- **Departemen Teknik Instrumentasi, Fakultas Vokasi**
- **Institut Teknologi Sepuluh Nopember (ITS), Surabaya, Indonesia**

## Tujuan penelitian

1. Menyusun model matematis dinamika rotasi satu derajat kebebasan.
2. Menganalisis pengaruh lima variasi rasio torsi terhadap percepatan sudut, kecepatan sudut, perpindahan sudut, daya, dan usaha.
3. Memeriksa konsistensi numerik terhadap persamaan analitis dan teorema usaha–energi rotasi.
4. Membahas sensitivitas momen inersia dan torsi resistansi secara simbolik.
5. Menjelaskan keterkaitan variabel model dengan rancangan sistem pengukuran yang diusulkan secara konseptual.

## Model matematis

Persamaan gerak rotasi:

\[
I_{eq}\frac{d\omega}{dt}=\tau_{in}-\tau_{res}
\]

Momen inersia ekuivalen:

\[
I_{eq}=I_{knop}+I_{poros}+I_{rotor}
\]

Rasio torsi:

\[
\lambda=\frac{\tau_{in}}{\tau_{res}}
\]

Dengan nondimensionalisasi yang digunakan dalam paper, percepatan sudut tak berdimensi adalah \(\alpha^*=\lambda-1\).

## Skenario simulasi

| Rasio torsi (\(\lambda\)) | Rezim respons | Waktu akhir tak berdimensi |
|---:|---|---:|
| 0,50 | Perlambatan | 2,00 |
| 0,75 | Perlambatan | 4,00 |
| 1,00 | Seimbang | 5,00 |
| 1,25 | Percepatan | 5,00 |
| 1,50 | Percepatan | 5,00 |

Kondisi awal: \(\omega_0^*=1\) dan \(\theta_0^*=0\). Rentang waktu: \(0\leq t^*\leq5\), dengan interval \(\Delta t^*=0,01\). Untuk \(\lambda<1\), simulasi dihentikan tepat saat kecepatan sudut mencapai nol.

## Perangkat lunak

- **Python 3.10 atau lebih baru**
- **NumPy 1.24 atau lebih baru**
- **Gnuplot** dengan dukungan terminal `pngcairo`
- **LaTeX / pdfLaTeX** hanya jika mengompilasi ulang naskah dari sumber LaTeX yang sesuai

Gnuplot merupakan perangkat lunak terpisah dan tidak dipasang melalui `pip`. Matplotlib dan Pandas bukan dependensi alur komputasi proyek ini.

## Struktur repositori

```text
PENGGILING_LADA_MANUAL/
├── README.md
├── requirements.txt
├── AUDIT_KETENTUAN_GNUPLOT.md
├── AUDIT_KODE_DAN_VISUALISASI.md
├── SHA256_CSV.txt
├── VERIFIKASI.md
├── paper/
│   ├── PAPER_PENGGILING_LADA_FINAL.pdf
│   ├── referensi.bib
│   └── README.txt
├── src/
│   └── stage4_simulasi_penggiling_lada.py
├── data/
│   ├── data_lambda_0.50.csv
│   ├── data_lambda_0.75.csv
│   ├── data_lambda_1.00.csv
│   ├── data_lambda_1.25.csv
│   ├── data_lambda_1.50.csv
│   ├── data_simulasi_gabungan.csv
│   └── ringkasan_verifikasi.txt
├── gnuplot/
│   ├── plot_semua.gp
│   └── visualisasi_3d.gp
└── images/
    ├── grafik_1_percepatan_vs_lambda.png
    ├── grafik_2_kecepatan_vs_waktu.png
    ├── grafik_3_sudut_vs_waktu.png
    ├── grafik_4_daya_dan_energi.png
    └── visualisasi_3d_mekanisme_penggiling_lada.png
```

## Cara menjalankan

Jalankan perintah dari direktori utama repositori.

### 1. Pasang dependensi Python

```powershell
python -m pip install -r requirements.txt
```

### 2. Menjalankan simulasi dan menghasilkan CSV

```powershell
python src/stage4_simulasi_penggiling_lada.py
```

Langkah ini menghitung lima skenario, melakukan verifikasi numerik, dan menulis data CSV. CSV yang sudah disertakan merupakan data hasil simulasi yang diarsipkan dalam proyek.

### 3. Membuat Grafik 1–4 dengan Gnuplot

```powershell
gnuplot gnuplot/plot_semua.gp
```

### 4. Membuat visualisasi 3D konseptual

```powershell
gnuplot gnuplot/visualisasi_3d.gp
```

Kedua skrip Gnuplot menyimpan gambar pada direktori `images/`. Grafik kuantitatif membaca data CSV yang terdapat pada direktori `data/`.

### 5. Membaca paper

Buka berkas `paper/PAPER_PENGGILING_LADA_FINAL.pdf`.

## Hasil utama yang dilaporkan

- \(\lambda<1\): sistem mengalami perlambatan hingga kecepatan sudut nol.
- \(\lambda=1\): kecepatan sudut konstan.
- \(\lambda>1\): sistem mengalami percepatan.
- Pada dua skenario perlambatan, usaha bersih akhir bernilai \(-0,50\), meskipun daya bersih bernilai nol pada saat sistem berhenti.
- Ringkasan verifikasi numerik melaporkan galat seluruh skenario di bawah toleransi \(10^{-9}\).

Verifikasi numerik menguji konsistensi implementasi terhadap persamaan analitis, bukan validasi terhadap penggiling lada nyata.

## Relevansi Teknik Instrumentasi

Paper membahas rancangan pengukuran konseptual menggunakan sensor torsi, rotary encoder, pengondisi sinyal, dan sistem akuisisi data (DAQ). Rancangan tersebut merupakan usulan pengembangan dan **belum dirakit, dipasang, dikalibrasi, atau diuji secara fisik**. Spesifikasi sensor tidak ditetapkan tanpa dasar datasheet dan rancangan mekanis yang memadai.

## Catatan sumber naskah

PDF pada folder `paper/` merupakan versi akhir dengan format satu kolom mengikuti contoh format paper yang digunakan. Berkas `PAPER.tex` dari paket komputasi sebelumnya tidak disertakan karena tata letak dan blok identitasnya tidak sama dengan PDF akhir. Dengan demikian, repositori ini tidak menyajikan berkas LaTeX lama seolah-olah merupakan sumber yang menghasilkan PDF final tersebut. Referensi bibliografi tetap disertakan sebagai `paper/referensi.bib`.

## Batasan penelitian

- Model menggunakan satu derajat kebebasan rotasi.
- Momen inersia ekuivalen dan torsi resistansi dianggap konstan pada setiap skenario.
- Gesekan statis, getaran, deformasi, dan interaksi rinci partikel lada tidak dimodelkan.
- Tidak dilakukan pengujian laboratorium atau validasi eksperimental.
- Hasil simulasi tidak digunakan untuk menyatakan kecepatan aktual, produktivitas, ukuran partikel, atau efisiensi produk komersial.

## Lisensi dan penggunaan

Repositori ini disiapkan sebagai dokumentasi Tugas Besar Fisika Terapan. Referensi ilmiah yang digunakan tercantum pada naskah dan `paper/referensi.bib`.
