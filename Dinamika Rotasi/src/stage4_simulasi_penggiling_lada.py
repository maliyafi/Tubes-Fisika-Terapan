"""
STAGE 4 — Simulasi Dinamika Rotasi Penggiling Lada Manual
Model teoritis tak berdimensi sesuai spesifikasi Stage 3.
"""

from pathlib import Path
import csv
import numpy as np

# ============================================================
# 1. PARAMETER SIMULASI
# ============================================================
NILAI_LAMBDA = [0.50, 0.75, 1.00, 1.25, 1.50]
OMEGA_AWAL = 1.0
THETA_AWAL = 0.0
WAKTU_AKHIR = 5.0
LANGKAH_WAKTU = 0.01
TOLERANSI = 1e-9

FOLDER_KELUARAN = Path(__file__).resolve().parents[1] / "data"
FOLDER_KELUARAN.mkdir(parents=True, exist_ok=True)

NAMA_KOLOM = [
    "lambda", "t_star", "omega_star", "alpha_star", "theta_star",
    "P_in_star", "P_res_star", "P_net_star",
    "W_in_star", "W_res_star", "W_net_star"
]

# ============================================================
# 2. PERHITUNGAN MODEL
# ============================================================
def hitung_skenario(lam):
    """Menghitung respons satu skenario lambda hingga waktu akhir/berhenti."""
    alpha = lam - 1.0

    # Untuk lambda < 1, potong tepat pada waktu omega* = 0.
    if lam < 1.0:
        waktu_berhenti = 1.0 / (1.0 - lam)
        waktu_maksimum = min(WAKTU_AKHIR, waktu_berhenti)
    else:
        waktu_berhenti = None
        waktu_maksimum = WAKTU_AKHIR

    # Grid 0,01; titik berhenti ditambahkan tepat jika diperlukan.
    waktu = np.arange(0.0, waktu_maksimum + LANGKAH_WAKTU / 2, LANGKAH_WAKTU)
    waktu = waktu[waktu <= waktu_maksimum + 1e-12]
    if len(waktu) == 0 or not np.isclose(waktu[-1], waktu_maksimum, atol=1e-12):
        waktu = np.append(waktu, waktu_maksimum)

    omega = OMEGA_AWAL + alpha * waktu
    # Menghilangkan residu pembulatan di titik berhenti, bukan mengubah model.
    if waktu_berhenti is not None and np.isclose(waktu[-1], waktu_berhenti, atol=1e-12):
        omega[-1] = 0.0

    theta = THETA_AWAL + waktu + 0.5 * alpha * waktu**2

    p_masuk = lam * omega
    p_disipasi = omega
    p_bersih = alpha * omega

    w_masuk = lam * theta
    w_disipasi = theta
    w_bersih = alpha * theta

    return {
        "lambda": np.full(waktu.shape, lam),
        "t_star": waktu,
        "omega_star": omega,
        "alpha_star": np.full(waktu.shape, alpha),
        "theta_star": theta,
        "P_in_star": p_masuk,
        "P_res_star": p_disipasi,
        "P_net_star": p_bersih,
        "W_in_star": w_masuk,
        "W_res_star": w_disipasi,
        "W_net_star": w_bersih,
    }


# ============================================================
# 3. VERIFIKASI MATEMATIS OTOMATIS
# ============================================================
def verifikasi(data, lam):
    """Memeriksa identitas model dan mengembalikan galat maksimum."""
    t = data["t_star"]
    w = data["omega_star"]
    theta = data["theta_star"]
    alpha = lam - 1.0

    galat = [
        np.max(np.abs(data["alpha_star"] - (lam - 1.0))),
        np.max(np.abs(w - (1.0 + (lam - 1.0) * t))),
        np.max(np.abs(theta - (t + 0.5 * (lam - 1.0) * t**2))),
        np.max(np.abs(data["P_net_star"] -
                      (data["P_in_star"] - data["P_res_star"]))),
        np.max(np.abs(data["W_net_star"] -
                      (data["W_in_star"] - data["W_res_star"]))),
        np.max(np.abs(data["W_net_star"] - 0.5 * (w**2 - OMEGA_AWAL**2))),
    ]

    # Pemeriksaan tambahan untuk kondisi berhenti.
    if lam < 1.0:
        galat.append(abs(data["t_star"][-1] - 1.0 / (1.0 - lam)))
        galat.append(abs(data["omega_star"][-1]))
        if np.any(data["omega_star"] < -TOLERANSI):
            raise AssertionError(f"Kecepatan negatif ditemukan pada lambda={lam}")

    galat_maksimum = max(galat)
    if galat_maksimum > TOLERANSI:
        raise AssertionError(
            f"Verifikasi gagal untuk lambda={lam}: galat={galat_maksimum}"
        )
    return galat_maksimum


# ============================================================
# 4. EKSPOR CSV DAN RINGKASAN VERIFIKASI
# ============================================================
def simpan_csv(data, nama_file):
    with (FOLDER_KELUARAN / nama_file).open("w", newline="", encoding="utf-8-sig") as file:
        penulis = csv.writer(file)
        penulis.writerow(NAMA_KOLOM)
        jumlah_baris = len(data["lambda"])
        for i in range(jumlah_baris):
            penulis.writerow([data[k][i] for k in NAMA_KOLOM])


def gabungkan_data(semua_data):
    return {kolom: np.concatenate([d[kolom] for d in semua_data])
            for kolom in NAMA_KOLOM}



def main():
    semua_data = []
    baris_ringkasan = [f"Toleransi verifikasi: {TOLERANSI:.0e}"]

    for lam in NILAI_LAMBDA:
        data = hitung_skenario(lam)
        galat = verifikasi(data, lam)
        semua_data.append(data)

        simpan_csv(data, f"data_lambda_{lam:.2f}.csv")
        baris_ringkasan.append(
            f"lambda={lam:.2f}: galat maksimum={galat:.3e}; "
            f"titik={len(data['t_star'])}; "
            f"t_akhir*={data['t_star'][-1]:.2f}; "
            f"omega_akhir*={data['omega_star'][-1]:.2f}"
        )

    data_gabungan = gabungkan_data(semua_data)
    simpan_csv(data_gabungan, "data_simulasi_gabungan.csv")

    baris_ringkasan.append("Semua pemeriksaan matematis lulus.")
    baris_ringkasan.append("Grafik dibuat secara terpisah menggunakan Gnuplot.")
    (FOLDER_KELUARAN / "ringkasan_verifikasi.txt").write_text(
        "\n".join(baris_ringkasan) + "\n", encoding="utf-8"
    )

    print("\n".join(baris_ringkasan))
    print(f"\nSeluruh keluaran tersimpan di: {FOLDER_KELUARAN}")


if __name__ == "__main__":
    main()
