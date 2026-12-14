set terminal pngcairo size 1000,650 enhanced font "Arial,12" lw 2
set grid lc rgb "#dddddd" lt 1
set border lw 1.5

# Gambar 1: Skema 3D Nozzle & Lintasan 200 kPa
set output "figures/fig1_skema_3d.png"
set title "Visualisasi Tiga Dimensi Konseptual Sistem Nozzle dan Semprotan Air"
set xlabel "X - Arah Jangkauan Semprotan (m)" rotate parallel
set ylabel "Y - Arah Lateral (m)" rotate parallel
set zlabel "Z - Ketinggian (m)" rotate parallel
set xrange [-1.0:8.0]
set yrange [-1.0:1.0]
set zrange [0.0:4.0]
set view 65, 32
set ticslevel 0
set key top right box opaque
splot "output/skema_3d_nozzle.dat" index 0 using 1:2:3 with lines lw 5 lc rgb "#555555" title "Pipa & Nozzle (h_0 = 1,0 m, {/Symbol q}_0 = 45{/Symbol \260})", \
      "output/skema_3d_nozzle.dat" index 1 using 1:2:3 with lines lw 3 lc rgb "#1f77b4" title "Lintasan Semprotan (p_g = 200 kPa)", \
      "output/skema_3d_nozzle.dat" index 2 using 1:2:3 with lines lw 2 dt 2 lc rgb "#d62728" title "Proyeksi Jangkauan Horizontal"

# Gambar 2: Kecepatan keluar & debit vs tekanan
set xlabel norotate
set ylabel rotate by 90
set output "figures/fig2_kecepatan_vs_tekanan.png"
set title "Kecepatan Keluar Nozzle dan Debit terhadap Tekanan Fluida"
set xlabel "Tekanan Gauge Fluida, p_g (kPa)"
set ylabel "Kecepatan Keluar, v_0 (m/s)"
set y2label "Debit Air, Q (L/menit)"
set ytics nomirror
set y2tics
set xrange [80:320]
set yrange [10:26]
set y2range [4:11]
set key top left box opaque
plot "output/ringkasan_skenario.dat" using 1:2 axes x1y1 with linespoints pt 7 ps 1.3 lw 2.5 lc rgb "#1f77b4" title "Kecepatan keluar v_0 (m/s)", \
     "output/ringkasan_skenario.dat" using 1:3 axes x1y2 with linespoints pt 5 ps 1.2 lw 2.2 dt 2 lc rgb "#d62728" title "Debit aliran Q (L/menit)"

unset y2tics
unset y2label

# Gambar 3: Lintasan y(x) 5 variasi tekanan
set output "figures/fig3_trayektori_5skenario.png"
set title "Pola Lintasan Penyemprotan Air pada Lima Variasi Tekanan ({/Symbol q}_0 = 45{/Symbol \260})"
set xlabel "Jarak Horizontal, x (m)"
set ylabel "Ketinggian Semprotan, y (m)"
set xrange [0:8.8]
set yrange [0:*]
set key top right box opaque
plot "output/trayektori_5skenario.dat" index 0 using 1:2 with lines lw 2.5 lc rgb "#1f77b4" title "p_g = 100 kPa", \
     "output/trayektori_5skenario.dat" index 1 using 1:2 with lines lw 2.5 lc rgb "#ff7f0e" title "p_g = 150 kPa", \
     "output/trayektori_5skenario.dat" index 2 using 1:2 with lines lw 2.5 lc rgb "#2ca02c" title "p_g = 200 kPa", \
     "output/trayektori_5skenario.dat" index 3 using 1:2 with lines lw 2.5 lc rgb "#d62728" title "p_g = 250 kPa", \
     "output/trayektori_5skenario.dat" index 4 using 1:2 with lines lw 2.5 lc rgb "#9467bd" title "p_g = 300 kPa"

# Gambar 4: Kecepatan, daya disipasi, dan energi terhadap waktu
set terminal pngcairo size 1000,1050 enhanced font "Arial,11" lw 2
set output "figures/fig4_dinamika_waktu.png"
set multiplot layout 3,1 title "Respons Kecepatan, Daya Disipasi, dan Energi Mekanik terhadap Waktu" font "Arial,13"

set xrange [0:1.9]
set key top right horizontal box opaque
set title ""
unset xlabel
set ylabel "Kecepatan v (m/s)"
set yrange [0:28]
plot "output/deret_waktu_5skenario.dat" index 0 using 1:4 with lines lw 2.2 lc rgb "#1f77b4" title "100 kPa", \
     "output/deret_waktu_5skenario.dat" index 1 using 1:4 with lines lw 2.2 lc rgb "#ff7f0e" title "150 kPa", \
     "output/deret_waktu_5skenario.dat" index 2 using 1:4 with lines lw 2.2 lc rgb "#2ca02c" title "200 kPa", \
     "output/deret_waktu_5skenario.dat" index 3 using 1:4 with lines lw 2.2 lc rgb "#d62728" title "250 kPa", \
     "output/deret_waktu_5skenario.dat" index 4 using 1:4 with lines lw 2.2 lc rgb "#9467bd" title "300 kPa"

set ylabel "Daya Disipasi P_{drag} (W/kg)"
set yrange [-3600:500]
set key bottom right horizontal box opaque
plot "output/deret_waktu_5skenario.dat" index 0 using 1:6 with lines lw 2.2 lc rgb "#1f77b4" title "100 kPa", \
     "output/deret_waktu_5skenario.dat" index 1 using 1:6 with lines lw 2.2 lc rgb "#ff7f0e" title "150 kPa", \
     "output/deret_waktu_5skenario.dat" index 2 using 1:6 with lines lw 2.2 lc rgb "#2ca02c" title "200 kPa", \
     "output/deret_waktu_5skenario.dat" index 3 using 1:6 with lines lw 2.2 lc rgb "#d62728" title "250 kPa", \
     "output/deret_waktu_5skenario.dat" index 4 using 1:6 with lines lw 2.2 lc rgb "#9467bd" title "300 kPa"

set xlabel "Waktu, t (s)"
set ylabel "Energi Ternormalisasi E/E_0"
set yrange [0:1.05]
set key top right horizontal box opaque
plot "output/deret_waktu_5skenario.dat" index 0 using 1:5 with lines lw 2.2 lc rgb "#1f77b4" title "100 kPa", \
     "output/deret_waktu_5skenario.dat" index 1 using 1:5 with lines lw 2.2 lc rgb "#ff7f0e" title "150 kPa", \
     "output/deret_waktu_5skenario.dat" index 2 using 1:5 with lines lw 2.2 lc rgb "#2ca02c" title "200 kPa", \
     "output/deret_waktu_5skenario.dat" index 3 using 1:5 with lines lw 2.2 lc rgb "#d62728" title "250 kPa", \
     "output/deret_waktu_5skenario.dat" index 4 using 1:5 with lines lw 2.2 lc rgb "#9467bd" title "300 kPa"

unset multiplot

# Gambar 5: Jangkauan vs sudut & perbandingan ideal vs RK4
set terminal pngcairo size 1000,820 enhanced font "Arial,11" lw 2
set output "figures/fig5_jangkauan_dan_sudut.png"
set multiplot layout 2,1 title "Analisis Jangkauan Horizontal terhadap Sudut Elevasi dan Tekanan" font "Arial,13"

set xlabel "Sudut Elevasi Nozzle, {/Symbol q}_0 (derajat)"
set ylabel "Jangkauan R (m)"
set xrange [5:85]
set yrange [0:9.5]
set key top right horizontal box opaque
plot "output/jangkauan_sudut_5skenario.dat" index 0 using 1:2 with lines lw 2.2 lc rgb "#1f77b4" title "100 kPa ({/Symbol q}_{opt}=32,5{/Symbol \260})", \
     "output/jangkauan_sudut_5skenario.dat" index 1 using 1:2 with lines lw 2.2 lc rgb "#ff7f0e" title "150 kPa ({/Symbol q}_{opt}=30,0{/Symbol \260})", \
     "output/jangkauan_sudut_5skenario.dat" index 2 using 1:2 with lines lw 2.2 lc rgb "#2ca02c" title "200 kPa ({/Symbol q}_{opt}=30,0{/Symbol \260})", \
     "output/jangkauan_sudut_5skenario.dat" index 3 using 1:2 with lines lw 2.2 lc rgb "#d62728" title "250 kPa ({/Symbol q}_{opt}=30,0{/Symbol \260})", \
     "output/jangkauan_sudut_5skenario.dat" index 4 using 1:2 with lines lw 2.2 lc rgb "#9467bd" title "300 kPa ({/Symbol q}_{opt}=27,5{/Symbol \260})"

set xlabel "Tekanan Gauge Fluida, p_g (kPa)"
set ylabel "Jangkauan R (m)"
set xrange [80:320]
set yrange [0:65]
set key top left box opaque
plot "output/ringkasan_skenario.dat" using 1:4 with linespoints pt 5 ps 1.2 lw 2.2 dt 2 lc rgb "#7f7f7f" title "Model Ideal (tanpa hambatan udara)", \
     "output/ringkasan_skenario.dat" using 1:5 with linespoints pt 7 ps 1.3 lw 2.5 lc rgb "#1f77b4" title "Model RK4 (dengan hambatan udara)"

unset multiplot

# Gambar 6: Validasi Python RK4 vs MATLAB ode45 (200 kPa)
set terminal pngcairo size 1000,820 enhanced font "Arial,11" lw 2
set output "figures/fig6_validasi_matlab.png"
set multiplot layout 2,1 title "Validasi Lintas-Solver: Python RK4 vs MATLAB ode45 (p_g = 200 kPa)" font "Arial,13"

set xlabel "Waktu, t (s)"
set ylabel "Ketinggian Semprotan, y (m)"
set xrange [0:1.75]
set yrange [0:4.5]
set key top right box opaque
plot "output/validasi_matlab_200kpa.dat" using 1:3 with lines lw 2.8 lc rgb "#1f77b4" title "Python RK4 (dt = 0,001 s)", \
     "output/validasi_matlab_200kpa.dat" using 1:5 every 15 with points pt 7 ps 0.9 lc rgb "#d62728" title "MATLAB ode45 (Dormand-Prince)"

set xlabel "Waktu, t (s)"
set ylabel "Residual y_{Py} - y_{Mat} (mm)"
set xrange [0:1.75]
set yrange [-0.02:0.02]
set key top right box opaque
plot "output/validasi_matlab_200kpa.dat" using 1:6 with lines lw 1.5 lc rgb "#2ca02c" title "Residual y_{Python} - y_{MATLAB} (RMSE = 0,0064 mm)"

unset multiplot
unset output
