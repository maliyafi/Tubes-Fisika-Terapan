# Audit Kepatuhan Ketentuan Gnuplot

- Simulasi numerik: Python + NumPy.
- Grafik 1–4: skrip `gnuplot/plot_semua.gp`.
- Visualisasi 3D: skrip `gnuplot/visualisasi_3d.gp`.
- Sumber data grafik kuantitatif: lima CSV hasil Stage 4.
- Dependensi Python: NumPy saja.
- Matplotlib dan Pandas: tidak digunakan dalam alur proyek.

## Status pengujian

Pemeriksaan struktur skrip dan pemetaan kolom CSV telah dilakukan. Eksekusi Gnuplot belum dapat dilakukan pada lingkungan penyuntingan karena program Gnuplot tidak terpasang. Dengan demikian, statusnya adalah **pemeriksaan statis**, bukan pengujian eksekusi. PNG di folder `images/` belum dapat diklaim sebagai hasil dari skrip Gnuplot versi ini.

## Menjalankan visualisasi

Dari direktori akar `PENGGILING-LADA_FINAL`:

```powershell
gnuplot gnuplot/plot_semua.gp
gnuplot gnuplot/visualisasi_3d.gp
```

Kedua skrip menulis PNG ke folder `images/`. Tidak perlu menjalankan ulang simulasi Python jika CSV Stage 4 yang tersedia tetap digunakan.
