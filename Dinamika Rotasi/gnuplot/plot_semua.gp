# Grafik dinamika rotasi dari CSV Stage 4.
# Jalankan dari direktori akar repositori:
# gnuplot gnuplot/plot_semua.gp

reset
set datafile separator comma
set datafile commentschars "#"
set encoding utf8
set terminal pngcairo size 2000,1400 enhanced font "Arial,17" linewidth 2
set grid xtics ytics back lc rgb "#D9DDE3" lw 1
set border lw 1.2
set tics out nomirror
set key opaque box samplen 2 spacing 1.1 font ",13"

files = "data/data_lambda_0.50.csv data/data_lambda_0.75.csv data/data_lambda_1.00.csv data/data_lambda_1.25.csv data/data_lambda_1.50.csv"
lambdas = "0.50 0.75 1.00 1.25 1.50"

# Palet yang sama dipakai pada seluruh grafik.
set style line 1 lc rgb "#0072B2" lw 2.5 pt 7 ps 1.5
set style line 2 lc rgb "#D55E00" lw 2.5 pt 5 ps 1.5
set style line 3 lc rgb "#009E73" lw 2.5 pt 9 ps 1.7
set style line 4 lc rgb "#CC79A7" lw 2.5 pt 11 ps 1.6
set style line 5 lc rgb "#E69F00" lw 2.5 pt 13 ps 1.6

# Grafik 1: kelima titik dihubungkan sesuai hubungan linear analitis
# alpha* = lambda - 1. Garis hanya panduan hubungan model, bukan data ukur.
set terminal pngcairo size 2000,1250 enhanced font "Arial,18" linewidth 2
set output "images/grafik_1_percepatan_vs_lambda.png"
set title "Percepatan Sudut Tak Berdimensi terhadap Rasio Torsi" font ",22"
set xlabel "Rasio torsi, {/Symbol l}"
set ylabel "Percepatan sudut tak berdimensi, {/Symbol a}*"
set xrange [0.4:1.6]
set yrange [-0.6:0.6]
set xtics 0.2
set ytics 0.2
set key top left
set arrow 1 from 1, graph 0 to 1, graph 1 nohead dt 2 lc rgb "#667085" lw 1.5
# Karena pemisah data global adalah koma, data inline juga harus memakai koma.
# Kurva pertama menghubungkan kelima titik; lima seri berikutnya memberi
# penanda dan legenda terpisah untuk setiap skenario.
plot for [i=1:words(files)] word(files,i) skip 1 every ::0::0 using 1:4 \
     with points ls i title sprintf("{/Symbol l} = %s", word(lambdas,i)), \
     '-' using 1:2 with lines lc rgb "#475569" lw 2.5 notitle
0.50,-0.50
1.50,0.50
e
unset arrow 1
unset output

# Grafik 2: kecepatan sudut terhadap waktu.
set output "images/grafik_2_kecepatan_vs_waktu.png"
set title "Respons Kecepatan Sudut terhadap Waktu" font ",22"
set xlabel "Waktu tak berdimensi, t*"
set ylabel "Kecepatan sudut tak berdimensi, {/Symbol w}*"
set xrange [0:5]
set yrange [0:*]
set key top left
plot for [i=1:words(files)] word(files,i) skip 1 using 2:3 \
     with lines ls i title sprintf("{/Symbol l} = %s", word(lambdas,i))
unset output

# Grafik 3: perpindahan sudut terhadap waktu.
set output "images/grafik_3_sudut_vs_waktu.png"
set title "Respons Perpindahan Sudut terhadap Waktu" font ",22"
set xlabel "Waktu tak berdimensi, t*"
set ylabel "Perpindahan sudut tak berdimensi, {/Symbol q}*"
set xrange [0:5]
set yrange [0:*]
set key top left
plot for [i=1:words(files)] word(files,i) skip 1 using 2:5 \
     with lines ls i title sprintf("{/Symbol l} = %s", word(lambdas,i))
unset output

# Grafik 4: tiga panel daya terhadap waktu dan tiga panel usaha terhadap sudut.
# Kolom CSV: t*=2, theta*=5, Pin*=6, Pres*=7, Pnet*=8,
# Win*=9, Wres*=10, Wnet*=11.
set terminal pngcairo size 3000,1900 enhanced font "Arial,17" linewidth 2
set output "images/grafik_4_daya_dan_energi.png"
set multiplot layout 2,3 rowsfirst title "Respons Daya dan Usaha Tak Berdimensi" font ",25"
set key top left opaque box font ",10" samplen 1.5 spacing 1.0
set border lw 1.2
set grid xtics ytics back lc rgb "#E1E5EA" lw 1
set format y "%.1f"

# Baris pertama: daya sebagai fungsi waktu.
set xrange [0:5]
set title "(a) Daya masukan" font ",17"
set xlabel "Waktu tak berdimensi, t*"
set ylabel "Daya masukan, P_{in}*"
set yrange [0:5.5]
set ytics 1
plot for [i=1:words(files)] word(files,i) skip 1 using 2:6 with lines ls i title sprintf("{/Symbol l} = %s",word(lambdas,i))

set title "(b) Magnitudo daya hambatan" font ",17"
set xlabel "Waktu tak berdimensi, t*"
set ylabel "Magnitudo daya hambatan, P_{res}*"
set yrange [0:3.7]
set ytics 0.5
plot for [i=1:words(files)] word(files,i) skip 1 using 2:7 with lines ls i title sprintf("{/Symbol l} = %s",word(lambdas,i))

set title "(c) Daya bersih" font ",17"
set xlabel "Waktu tak berdimensi, t*"
set ylabel "Daya bersih, P_{net}*"
set yrange [-0.6:1.9]
set ytics 0.5
plot for [i=1:words(files)] word(files,i) skip 1 using 2:8 with lines ls i title sprintf("{/Symbol l} = %s",word(lambdas,i))

# Baris kedua: usaha sebagai fungsi perpindahan sudut, bukan waktu.
set xrange [0:12]
set title "(d) Usaha masukan" font ",17"
set xlabel "Perpindahan sudut tak berdimensi, {/Symbol q}*"
set ylabel "Usaha masukan, W_{in}*"
set yrange [0:18]
set ytics 3
plot for [i=1:words(files)] word(files,i) skip 1 using 5:9 with lines ls i title sprintf("{/Symbol l} = %s",word(lambdas,i))

set title "(e) Magnitudo usaha hambatan" font ",17"
set xlabel "Perpindahan sudut tak berdimensi, {/Symbol q}*"
set ylabel "Magnitudo usaha hambatan, W_{res}*"
set yrange [0:12]
set ytics 2
plot for [i=1:words(files)] word(files,i) skip 1 using 5:10 with lines ls i title sprintf("{/Symbol l} = %s",word(lambdas,i))

set title "(f) Usaha bersih" font ",17"
set xlabel "Perpindahan sudut tak berdimensi, {/Symbol q}*"
set ylabel "Usaha bersih, W_{net}*"
set yrange [-0.7:6.2]
set ytics 1
plot for [i=1:words(files)] word(files,i) skip 1 using 5:11 with lines ls i title sprintf("{/Symbol l} = %s",word(lambdas,i))
unset multiplot
unset output
