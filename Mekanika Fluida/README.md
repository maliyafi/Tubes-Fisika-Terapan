Pemodelan Pengaruh Variasi Tekanan Fluida terhadap Pola dan Jangkauan Semprotan Nozzle Air

Repositori ini berisi skrip simulasi numerik (Python & MATLAB), skrip visualisasi grafik (Gnuplot), serta sumber dokumen laporan (LaTeX) untuk menganalisis pengaruh variasi tekanan gauge terhadap kecepatan keluar nozzle, pengaruh hambatan udara (drag), serta variasi sudut semprotan terhadap jarak jatuh aliran air.
Persamaan Utama:
• Kecepatan keluar nozzle: v0 = (Cv / sqrt(1 - beta^4)) * sqrt(2 * pg / rho)
• Persamaan gerak proyektil dengan hambatan udara kuadratik: dv/dt = -g*j - kappa*|v|*v

Struktur Berkas


Berkas / Folder	Keterangan
config_kasus.json
	Konfigurasi parameter utama (sifat fluida, dimensi nozzle, ukuran droplet, dan variasi tekanan).
simulasi_nozzle.py
	Skrip utama perhitungan aliran nozzle, integrasi numerik Runge-Kutta orde 4 (RK4), analisis sensitivitas, dan verifikasi analitik.
validasi_ode45.m
	Skrip pembanding numerik menggunakan solver ode45 di MATLAB.
plot_semua.gp
	Skrip Gnuplot untuk menghasilkan seluruh grafik hasil simulasi ke folder figures/.
laporan.tex
	Kode sumber dokumen laporan dalam format LaTeX.
laporan.pdf
	Dokumen laporan akhir yang sudah dikompilasi.
output/
	Folder penyimpanan hasil perhitungan (.csv, .dat, dan .json).
figures/
	Folder penyimpanan gambar grafik hasil Gnuplot (.png).


Prasyarat Sistem

• Python 3 beserta pustaka numpy (instal melalui py -m pip install numpy atau pip install numpy)
• Gnuplot untuk membuat grafik
• MATLAB (opsional, hanya diperlukan jika ingin menjalankan skrip validasi ode45)
• Distribusi LaTeX seperti MiKTeX / TeX Live (atau dapat dikompilasi melalui Overleaf)

Cara Menjalankan Simulasi

Buka terminal di dalam direktori proyek (simulasi-nozzle-air/), lalu jalankan perintah berikut secara berurutan:
1. Menjalankan simulasi utama (Python):
Menghasilkan seluruh data keluaran di folder output/.powershell
# Menggunakan Python Launcher Windows
py simulasi_nozzle.py

# Atau gunakan perintah standar jika Python sudah terdaftar di PATH
python simulasi_nozzle.py
Gunakan kode dengan hati-hati.
2. Menjalankan validasi pembanding (MATLAB - Opsional):
Menghasilkan output/validasi_matlab_200kpa.dat dan output/ringkasan_validasi_matlab.json.powershell
matlab -batch "run('validasi_ode45.m')"
Gunakan kode dengan hati-hati.
(Jika dijalankan langsung dari aplikasi MATLAB, arahkan Current Folder ke direktori proyek lalu ketik validasi_ode45 pada Command Window).
3. Membuat grafik visualisasi (Gnuplot):
Menghasilkan grafik fig1 hingga fig6 di dalam folder figures/.powershell
gnuplot plot_semua.gp
Gunakan kode dengan hati-hati.
4. Mengompilasi laporan PDF (LaTeX):
Jalankan kompilasi sebanyak dua kali agar referensi silang gambar dan tabel terbaca dengan benar.powershell
pdflatex -interaction=nonstopmode laporan.tex
pdflatex -interaction=nonstopmode laporan.tex
Gunakan kode dengan hati-hati.
(Jika menggunakan Overleaf, unggah laporan.tex, config_kasus.json, simulasi_nozzle.py, validasi_ode45.m, plot_semua.gp, dan folder figures/, lalu klik Recompile).

Pintasan di VS Code

Jika proyek dibuka menggunakan VS Code, tekan Ctrl + Shift + B untuk menjalankan seluruh rangkaian tugas (Python, Gnuplot, dan pdfLaTeX) secara otomatis.