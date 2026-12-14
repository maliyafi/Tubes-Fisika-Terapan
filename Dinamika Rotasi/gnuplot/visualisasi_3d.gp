# Visualisasi geometris konseptual mekanisme penggiling lada manual.
# Seluruh ukuran bersifat skematis, bukan ukuran produk aktual.
# Jalankan dari direktori akar repositori: gnuplot gnuplot/visualisasi_3d.gp

reset
set encoding utf8
set terminal pngcairo size 2600,2000 enhanced font "Arial,19"
set output "images/visualisasi_3d_mekanisme_penggiling_lada.png"

set title "Mekanisme Penggiling Lada Manual — Representasi Geometris" font "Arial,25,bold" offset 0,-1
set xlabel "X — lebar (satuan skematis)" offset 0,-1
set ylabel "Y — kedalaman (satuan skematis)" offset -1,0
set zlabel "Z — tinggi (satuan skematis)" offset 2,0
set xrange [-1.55:1.35]
set yrange [-1.35:1.35]
set zrange [0:3.15]
set xyplane 0
set view 62, 34, 1.05, 1.0
set ticslevel 0
set border lw 1.2 lc rgb "#64748B"
set grid xtics ytics ztics back lc rgb "#E2E8F0" lw 0.7
set key off
set hidden3d
set parametric
set urange [0:2*pi]
set vrange [0:1]
set isosamples 100,36
set style fill solid 1.0
set pm3d depthorder
unset colorbox

# Keterangan diletakkan di ruang kosong di sisi kanan/kiri objek.
set label 1 "KNOP / PEGANGAN" at -1.48,-0.12,3.02 tc rgb "#24516B" font ",15,bold"
set label 2 "ENGKOL" at -0.55,-0.48,2.91 tc rgb "#24516B" font ",14,bold"
set label 3 "POROS PENGGERAK" at 0.35,-0.42,2.68 tc rgb "#34445A" font ",14,bold"
set label 4 "ROTOR (BERPUTAR)" at 0.82,-0.78,1.12 tc rgb "#9A5B20" font ",14,bold"
set label 5 "STATOR (DIAM)" at 0.86,0.72,1.82 tc rgb "#526174" font ",14,bold"
set label 6 "ARAH ROTASI" at 0.84,0.55,2.48 tc rgb "#087F68" font ",14,bold"
set label 7 "Skema konseptual; bukan ukuran atau rekonstruksi produk komersial." at screen 0.03,0.025 tc rgb "#475569" font ",12"

# Panah tangensial pada lintasan putar rotor.
set arrow 1 from 0.58,0.40,2.02 to 0.40,0.58,2.02 head filled size screen 0.022,16,45 lc rgb "#087F68" lw 4

# Stator: dinding luar, dinding dalam, serta bibir atas dan bawah.
# Bukaan tengah sengaja dipertahankan agar rotor terlihat.
splot \
  0.76*cos(u), 0.76*sin(u), 0.38+1.42*v with pm3d fc rgb "#AAB8C8", \
  0.64*cos(u), 0.64*sin(u), 0.38+1.42*v with pm3d fc rgb "#718096", \
  (0.64+0.12*v)*cos(u), (0.64+0.12*v)*sin(u), 1.80 with pm3d fc rgb "#8797A9", \
  (0.64+0.12*v)*cos(u), (0.64+0.12*v)*sin(u), 0.38 with pm3d fc rgb "#8797A9", \
  (0.46+0.025*cos(16*u))*cos(u), (0.46+0.025*cos(16*u))*sin(u), 0.58+0.94*v with pm3d fc rgb "#C58B45", \
  0.46*v*cos(u), 0.46*v*sin(u), 1.52 with pm3d fc rgb "#D5A45F", \
  0.46*v*cos(u), 0.46*v*sin(u), 0.58 with pm3d fc rgb "#A8753C", \
  0.115*cos(u), 0.115*sin(u), 1.48+1.10*v with pm3d fc rgb "#526174", \
  0.19*cos(u), 0.19*sin(u), 2.38+0.22*v with pm3d fc rgb "#64748B", \
  -0.98+0.17*v*cos(u), 0.17*v*sin(u), 2.54+0.17*sin(u) with pm3d fc rgb "#2D78A5", \
  -0.98+0.17*cos(u), 0.17*sin(u), 2.28+0.52*v with pm3d fc rgb "#2D78A5", \
  -0.98+0.17*v*cos(u), 0.17*v*sin(u), 2.28 with pm3d fc rgb "#24658F", \
  -0.98+0.17*v*cos(u), 0.17*v*sin(u), 2.80 with pm3d fc rgb "#24658F", \
  -0.98+0.98*v, 0.075*cos(u), 2.54+0.075*sin(u) with lines lc rgb "#244B68" lw 8, \
  0.58*cos(u), 0.58*sin(u), 2.08 with lines lc rgb "#087F68" lw 4

unset output
