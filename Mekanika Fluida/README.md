# Pemodelan Pengaruh Variasi Tekanan Fluida terhadap Pola dan Jangkauan Penyemprotan Air pada Nozzle

Repositori ini berisi skrip simulasi numerik (**Python** & **MATLAB**), skrip visualisasi grafik (**Gnuplot**), serta kode sumber dokumen laporan (**LaTeX**) untuk menganalisis pengaruh variasi tekanan *gauge* fluida terhadap kecepatan keluar *nozzle*, debit aliran, pengaruh hambatan udara (*drag*), serta jangkauan semprotan air.

---

## Identitas Kelompok & Mata Kuliah

| Keterangan | Detail |
| :--- | :--- |
| **Institusi** | Departemen Teknik Instrumentasi, Fakultas Vokasi — Institut Teknologi Sepuluh Nopember (ITS) |
| **Dosen Pengampu** | Ahmad Radhy, S.Si., M.Si. |
| **Anggota Kelompok** | 1. **Rayyan Aqila Anshori** (`2042261073`)<br>2. **Muhammad Ali Yafi'** (`2042261022`) |

---

## Studi Kasus

Sebuah *nozzle* penyemprot air dipasang pada ujung pipa suplai berdiameter dalam `D = 16 mm` yang menyempit menjadi diameter ujung *nozzle* `dn = 3 mm`. *Nozzle* ditempatkan pada ketinggian `h0 = 1,0 m` dari permukaan tanah dengan sudut elevasi awal `45°`, dan disuplai air oleh pompa dengan tekanan *gauge* sebesar `100–300 kPa` (`1–3 bar`).

Kasus ini memadukan **mekanika fluida** di dalam saluran (hukum kontinuitas dan persamaan Bernoulli dengan koefisien kecepatan `Cv = 0,96` serta koefisien debit `Cd = 0,92`) dan **dinamika gerak proyektil** butiran air (*droplet*, `dp = 2 mm`, `CD = 0,47`) di udara yang dipengaruhi gravitasi serta gaya hambat udara kuadratik.

> Seluruh penurunan rumus lengkap tersedia pada dokumen laporan [laporan.pdf](laporan.pdf) ([laporan.tex](laporan.tex)).

### Skenario & Parameter (`config_kasus.json`)

| Parameter | Nilai | Keterangan |
| :--- | :--- | :--- |
| Tekanan *gauge* (`pg`) | 100, 150, 200, 250, 300 kPa | Lima skenario utama variasi tekanan |
| Sudut semprotan (`θ0`) | 45° *(default)* | Variasi sudut pada simulasi & konfigurasi |
| Sensitivitas diameter *nozzle* (`dn`) | 2,0; 3,0; 4,0 mm | Analisis pengaruh geometri *nozzle* |
| Sensitivitas ukuran *droplet* (`dp`) | 1,0; 2,0; 3,0 mm | Analisis pengaruh hambatan udara |
| Langkah waktu numerik (`Δt`) | 0,001 s | Integrasi RK4 hingga `t_max = 10,0 s` |

---

## Struktur Proyek

```text
.
├── .vscode/
│   ├── settings.json
│   └── tasks.json                  # Tugas otomatis VS Code (Ctrl + Shift + B)
├── figures/
│   ├── fig1_skema_3d.png           # Visualisasi 3D sistem nozzle & lintasan
│   ├── fig2_kecepatan_vs_tekanan.png
│   ├── fig3_trayektori_5skenario.png
│   ├── fig4_dinamika_waktu.png
│   ├── fig5_jangkauan_dan_sudut.png
│   └── fig6_validasi_matlab.png    # Perbandingan Python RK4 vs MATLAB ode45
├── output/                         # Data hasil simulasi (.csv, .dat, .json)
├── config_kasus.json               # Konfigurasi parameter fluida, nozzle, & numerik
├── simulasi_nozzle.py              # Skrip utama simulasi (Python RK4 & verifikasi)
├── validasi_ode45.m                # Skrip validasi pembanding (MATLAB ode45)
├── plot_semua.gp                   # Skrip pembuatan seluruh grafik (Gnuplot)
├── laporan.tex                     # Kode sumber laporan LaTeX
├── laporan.pdf                     # Dokumen laporan akhir
└── README.md
```

| Berkas / Folder | Keterangan |
| :--- | :--- |
| `config_kasus.json` | Menyimpan seluruh parameter fluida, dimensi *nozzle*, ukuran *droplet*, skenario tekanan, dan konfigurasi numerik. |
| `simulasi_nozzle.py` | Menghitung kecepatan keluar dan debit *nozzle*, melakukan integrasi numerik RK4, analisis sensitivitas, serta verifikasi analitik. |
| `validasi_ode45.m` | Membandingkan hasil RK4 Python terhadap *solver* `ode45` di MATLAB pada toleransi ketat. |
| `plot_semua.gp` | Menghasilkan enam grafik utama (`fig1`–`fig6`) ke dalam folder `figures/`. |
| `laporan.tex` & `laporan.pdf` | Sumber LaTeX dan dokumen laporan akhir yang sudah dikompilasi. |
| `output/` | Folder penyimpanan keluaran simulasi dalam format `.csv`, `.dat`, dan `.json`. |
| `figures/` | Folder penyimpanan grafik hasil Gnuplot dalam format `.png`. |

---

## Prasyarat Sistem

- **Python 3** beserta pustaka `numpy`:
  ```powershell
  py -m pip install numpy
  ```
- **Gnuplot** untuk membuat grafik visualisasi.
- **MATLAB** *(opsional)* — hanya diperlukan jika ingin menjalankan validasi `ode45`.
- **Distribusi LaTeX** (**MiKTeX** / **TeX Live**, atau **Overleaf**) untuk mengompilasi `laporan.tex` menjadi `laporan.pdf`.

---

## Cara Menjalankan

Buka terminal di direktori utama proyek, lalu jalankan perintah berikut secara berurutan:

### 1. Menjalankan Simulasi Utama (Python)

Menghasilkan seluruh file data di folder `output/`:

```powershell
# Menggunakan Python Launcher Windows
py simulasi_nozzle.py

# Atau gunakan perintah standar jika Python sudah terdaftar di PATH
python simulasi_nozzle.py
```

### 2. Menjalankan Validasi Pembanding (MATLAB — Opsional)

Menghasilkan `output/validasi_matlab_200kpa.dat` dan `output/ringkasan_validasi_matlab.json`:

```powershell
matlab -batch "run('validasi_ode45.m')"
```

> Jika dijalankan langsung melalui aplikasi MATLAB, arahkan **Current Folder** ke direktori proyek lalu ketik `validasi_ode45` pada **Command Window**.

### 3. Membuat Grafik Visualisasi (Gnuplot)

Menghasilkan grafik `fig1_skema_3d.png` hingga `fig6_validasi_matlab.png` di dalam folder `figures/`:

```powershell
gnuplot plot_semua.gp
```

### 4. Mengompilasi Laporan PDF (LaTeX)

Jalankan kompilasi sebanyak dua kali agar referensi silang gambar, tabel, dan daftar pustaka terbaca dengan benar:

```powershell
pdflatex -interaction=nonstopmode laporan.tex
pdflatex -interaction=nonstopmode laporan.tex
```

> Jika menggunakan **Overleaf**, unggah `laporan.tex`, `config_kasus.json`, `simulasi_nozzle.py`, `validasi_ode45.m`, `plot_semua.gp`, dan folder `figures/`, lalu klik **Recompile**.

### Pintasan di VS Code

Jika proyek dibuka menggunakan **VS Code**, tekan **`Ctrl + Shift + B`** untuk menjalankan seluruh rangkaian *build task* secara otomatis dan berurutan:
1. Simulasi Python (`py simulasi_nozzle.py`)
2. Plot Grafik Gnuplot (`gnuplot plot_semua.gp`)
3. Kompilasi Laporan LaTeX (`pdflatex -interaction=nonstopmode laporan.tex`)
