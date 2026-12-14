import csv
import json
import math
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent
CONFIG_FILE = ROOT / "config_kasus.json"
OUT_DIR = ROOT / "output"


def load_config(path=CONFIG_FILE):
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def aliran_nozzle(p_gauge, rho_air, D, d, Cv, Cd):
    A1 = 0.25 * math.pi * D**2
    An = 0.25 * math.pi * d**2
    beta = d / D
    E = 1.0 / math.sqrt(1.0 - beta**4)
    v0 = Cv * E * math.sqrt(2.0 * p_gauge / rho_air)
    Q = Cd * An * E * math.sqrt(2.0 * p_gauge / rho_air)
    v1 = Q / A1
    return v0, v1, Q


def hitung_kappa(rho_udara, rho_air, Cd_bola, d_droplet):
    return (3.0 * rho_udara * Cd_bola) / (4.0 * rho_air * d_droplet)


def turunan(s, g, kappa):
    _, _, vx, vy = s
    v = math.hypot(vx, vy)
    return np.array([vx, vy, -kappa * v * vx, -g - kappa * v * vy], dtype=float)


def step_rk4(s, dt, g, kappa):
    k1 = turunan(s, g, kappa)
    k2 = turunan(s + 0.5 * dt * k1, g, kappa)
    k3 = turunan(s + 0.5 * dt * k2, g, kappa)
    k4 = turunan(s + dt * k3, g, kappa)
    return s + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4)


def buat_titik(t, s, w_drag, E0, g, kappa):
    v = math.hypot(s[2], s[3])
    e_mek = 0.5 * v**2 + g * s[1]
    p_drag = -kappa * (v**3)
    return {
        "t": t,
        "x": float(s[0]),
        "y": float(s[1]),
        "vx": float(s[2]),
        "vy": float(s[3]),
        "v": v,
        "E_mek": e_mek,
        "E_norm": e_mek / E0 if E0 > 0 else 1.0,
        "P_drag": p_drag,
        "W_drag": w_drag,
        "galat_usaha_energi": abs((e_mek - E0) - w_drag),
    }


def simulasi_lintasan(v0, theta_deg, h0, g, kappa, dt, t_max):
    th = math.radians(theta_deg)
    s = np.array([0.0, h0, v0 * math.cos(th), v0 * math.sin(th)], dtype=float)
    E0 = 0.5 * (s[2] ** 2 + s[3] ** 2) + g * s[1]

    t = 0.0
    w_drag = 0.0
    baris = [buat_titik(t, s, w_drag, E0, g, kappa)]

    for _ in range(int(t_max / dt)):
        prev = s
        nxt = step_rk4(prev, dt, g, kappa)

        v_prev = math.hypot(prev[2], prev[3])
        v_nxt = math.hypot(nxt[2], nxt[3])
        p_prev = -kappa * (v_prev**3)
        p_nxt = -kappa * (v_nxt**3)

        # Interpolasi linier saat droplet menyentuh tanah (y = 0)
        if nxt[1] <= 0.0 and prev[1] > 0.0:
            frac = prev[1] / (prev[1] - nxt[1])
            dt_eff = frac * dt
            landing = prev + frac * (nxt - prev)
            landing[1] = 0.0
            v_land = math.hypot(landing[2], landing[3])
            p_land = -kappa * (v_land**3)
            w_drag += 0.5 * (p_prev + p_land) * dt_eff
            t += dt_eff
            baris.append(buat_titik(t, landing, w_drag, E0, g, kappa))
            break

        w_drag += 0.5 * (p_prev + p_nxt) * dt
        t += dt
        s = nxt
        baris.append(buat_titik(t, s, w_drag, E0, g, kappa))

    return {
        "baris": baris,
        "R": baris[-1]["x"],
        "y_max": max(b["y"] for b in baris),
        "t_akhir": baris[-1]["t"],
        "v_akhir": baris[-1]["v"],
        "E0": E0,
        "W_drag_akhir": baris[-1]["W_drag"],
        "galat_ue_max": max(b["galat_usaha_energi"] for b in baris),
    }


def solusi_ideal(v0, theta_deg, h0, g):
    th = math.radians(theta_deg)
    vx0 = v0 * math.cos(th)
    vy0 = v0 * math.sin(th)
    t_f = (vy0 + math.sqrt(vy0**2 + 2.0 * g * h0)) / g
    return vx0 * t_f, h0 + (vy0**2) / (2.0 * g), t_f


def simpan_skema_3d(cfg):
    fl = cfg["fluida"]
    nz = cfg["nozzle"]
    dr = cfg["droplet"]
    num = cfg["numerik"]

    h0 = nz["tinggi_nozzle_m"]
    th = math.radians(nz["sudut_default_deg"])
    kappa = hitung_kappa(fl["rho_udara"], fl["rho_air"], dr["Cd_bola"], dr["d_droplet_m"])

    v0, _, _ = aliran_nozzle(200_000.0, fl["rho_air"], nz["D_pipa_m"], nz["d_nozzle_m"], nz["Cv"], nz["Cd"])
    sim = simulasi_lintasan(v0, nz["sudut_default_deg"], h0, fl["g"], kappa, num["dt_s"], num["t_max_s"])

    with (OUT_DIR / "skema_3d_nozzle.dat").open("w", encoding="utf-8") as f:
        f.write("# Pipa dan nozzle (X, Y, Z)\n")
        for s in np.linspace(-0.8, 0.0, 12):
            f.write(f"{s * math.cos(th):8.4f}  {0.0:8.4f}  {h0 + s * math.sin(th):8.4f}\n")
        f.write("\n\n# Trayektori 200 kPa (X, Y, Z)\n")
        for b in sim["baris"]:
            f.write(f"{b['x']:8.4f}  {0.0:8.4f}  {b['y']:8.4f}\n")
        f.write("\n\n# Proyeksi tanah Z = 0\n")
        for b in sim["baris"]:
            f.write(f"{b['x']:8.4f}  {0.0:8.4f}  {0.0:8.4f}\n")
        f.write("\n\n")


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    cfg = load_config()

    fl = cfg["fluida"]
    nz = cfg["nozzle"]
    dr = cfg["droplet"]
    exp = cfg["eksperimen"]
    num = cfg["numerik"]

    rho, g = fl["rho_air"], fl["g"]
    D, d = nz["D_pipa_m"], nz["d_nozzle_m"]
    Cv, Cd = nz["Cv"], nz["Cd"]
    h0, theta_def = nz["tinggi_nozzle_m"], nz["sudut_default_deg"]
    dt, t_max = num["dt_s"], num["t_max_s"]
    kappa = hitung_kappa(fl["rho_udara"], rho, dr["Cd_bola"], dr["d_droplet_m"])

    tekanan_list = exp["skenario_tekanan_kpa"]
    ringkasan, verifikasi, gabungan_rows = [], [], []
    header_csv = ["p_kpa", "t_s", "x_m", "y_m", "v_ms", "E_mek_norm", "P_drag_Wkg", "W_drag_Jkg"]

    with (
        (OUT_DIR / "ringkasan_skenario.dat").open("w", encoding="utf-8") as f_ring,
        (OUT_DIR / "trayektori_5skenario.dat").open("w", encoding="utf-8") as f_tray,
        (OUT_DIR / "deret_waktu_5skenario.dat").open("w", encoding="utf-8") as f_waktu,
    ):
        f_ring.write("# p_kpa  v0_ms  Q_L_min  R_ideal_m  R_rk4_m  y_max_m  t_akhir_s  v_akhir_ms  W_drag_Jkg\n")

        for pk in tekanan_list:
            v0, _, Q = aliran_nozzle(pk * 1000.0, rho, D, d, Cv, Cd)
            R_id, _, _ = solusi_ideal(v0, theta_def, h0, g)
            sim = simulasi_lintasan(v0, theta_def, h0, g, kappa, dt, t_max)

            sim_nd = simulasi_lintasan(v0, theta_def, h0, g, 0.0, dt, t_max)
            drift_nd = max(abs(b["E_mek"] - sim_nd["E0"]) / sim_nd["E0"] for b in sim_nd["baris"])

            verifikasi.append({
                "p_kpa": pk,
                "jumlah_titik": len(sim["baris"]),
                "galat_analitik_R_m": abs(sim_nd["R"] - R_id),
                "drift_energi_tanpa_drag": drift_nd,
                "galat_usaha_energi_drag_Jkg": sim["galat_ue_max"],
            })

            ringkasan.append({
                "p_kpa": pk,
                "v0_ms": v0,
                "Q_L_min": Q * 60000.0,
                "R_ideal_m": R_id,
                "R_rk4_m": sim["R"],
                "y_max_m": sim["y_max"],
                "t_akhir_s": sim["t_akhir"],
                "v_akhir_ms": sim["v_akhir"],
                "W_drag_Jkg": sim["W_drag_akhir"],
            })

            f_ring.write(
                f"{pk:6.1f}  {v0:8.3f}  {Q * 60000:8.3f}  {R_id:9.4f}  {sim['R']:9.4f}  "
                f"{sim['y_max']:8.4f}  {sim['t_akhir']:8.4f}  {sim['v_akhir']:8.3f}  {sim['W_drag_akhir']:10.3f}\n"
            )

            with (OUT_DIR / f"skenario_{pk}kpa.csv").open("w", newline="", encoding="utf-8") as f_c:
                writer = csv.writer(f_c)
                writer.writerow(header_csv)
                for b in sim["baris"]:
                    row = [
                        pk, f"{b['t']:.4f}", f"{b['x']:.5f}", f"{b['y']:.5f}",
                        f"{b['v']:.5f}", f"{b['E_norm']:.6f}", f"{b['P_drag']:.4f}", f"{b['W_drag']:.4f}",
                    ]
                    writer.writerow(row)
                    gabungan_rows.append(row)

            f_tray.write(f"# Tekanan {pk} kPa\n")
            f_waktu.write(f"# Tekanan {pk} kPa\n")
            for b in sim["baris"]:
                f_tray.write(f"{b['x']:10.5f}  {b['y']:10.5f}\n")
                f_waktu.write(
                    f"{b['t']:8.4f}  {b['x']:10.5f}  {b['y']:10.5f}  "
                    f"{b['v']:10.5f}  {b['E_norm']:10.6f}  {b['P_drag']:10.4f}\n"
                )
            f_tray.write("\n\n")
            f_waktu.write("\n\n")

    with (OUT_DIR / "data_gabungan.csv").open("w", newline="", encoding="utf-8") as f_gab:
        writer = csv.writer(f_gab)
        writer.writerow(header_csv)
        writer.writerows(gabungan_rows)

    # Sapuan sudut elevasi 5 - 85 deg
    sudut_grid = np.arange(5.0, 85.1, 2.5)
    sudut_opt = []
    with (OUT_DIR / "jangkauan_sudut_5skenario.dat").open("w", encoding="utf-8") as f_s:
        for pk in tekanan_list:
            v0, _, _ = aliran_nozzle(pk * 1000.0, rho, D, d, Cv, Cd)
            f_s.write(f"# Tekanan {pk} kPa\n")
            best_R, best_th = -1.0, 0.0
            for th in sudut_grid:
                sim = simulasi_lintasan(v0, float(th), h0, g, kappa, dt, t_max)
                R_id, _, _ = solusi_ideal(v0, float(th), h0, g)
                f_s.write(f"{th:6.1f}  {sim['R']:10.4f}  {R_id:10.4f}\n")
                if sim["R"] > best_R:
                    best_R, best_th = sim["R"], float(th)
            f_s.write("\n\n")
            sudut_opt.append({"p_kpa": pk, "theta_opt_deg": best_th, "R_max_m": best_R})

    simpan_skema_3d(cfg)

    # Uji konvergensi dt pada 200 kPa
    v0_200, _, _ = aliran_nozzle(200_000.0, rho, D, d, Cv, Cd)
    R_ref = simulasi_lintasan(v0_200, theta_def, h0, g, kappa, 0.0001, t_max)["R"]
    konvergensi = []
    for dt_uji in [0.02, 0.01, 0.005, 0.002, 0.001, 0.0005]:
        s_k = simulasi_lintasan(v0_200, theta_def, h0, g, kappa, dt_uji, t_max)
        s_nd = simulasi_lintasan(v0_200, theta_def, h0, g, 0.0, dt_uji, t_max)
        drift_e = max(abs(b["E_mek"] - s_nd["E0"]) / s_nd["E0"] for b in s_nd["baris"])
        konvergensi.append({
            "dt_s": dt_uji,
            "R_rk4_m": s_k["R"],
            "galat_relatif_R": abs(s_k["R"] - R_ref) / R_ref,
            "drift_energi_tanpa_drag": drift_e,
        })

    # Uji sensitivitas diameter nozzle & droplet pada 200 kPa
    sens_diameter = []
    for dn_mm in exp.get("sensitivitas_diameter_mm", [2.0, 3.0, 4.0]):
        v0_s, _, Q_s = aliran_nozzle(200_000.0, rho, D, dn_mm / 1000.0, Cv, Cd)
        s_d = simulasi_lintasan(v0_s, theta_def, h0, g, kappa, dt, t_max)
        sens_diameter.append({
            "d_nozzle_mm": dn_mm,
            "v0_ms": v0_s,
            "Q_L_min": Q_s * 60000.0,
            "R_rk4_m": s_d["R"],
        })

    sens_droplet = []
    for dp_mm in exp.get("sensitivitas_droplet_mm", [1.0, 2.0, 3.0]):
        kap_s = hitung_kappa(fl["rho_udara"], rho, dr["Cd_bola"], dp_mm / 1000.0)
        s_p = simulasi_lintasan(v0_200, theta_def, h0, g, kap_s, dt, t_max)
        sens_droplet.append({
            "d_droplet_mm": dp_mm,
            "kappa_1_m": kap_s,
            "R_rk4_m": s_p["R"],
            "y_max_m": s_p["y_max"],
            "t_akhir_s": s_p["t_akhir"],
        })

    hasil_json = {
        "ringkasan_skenario": ringkasan,
        "sudut_optimum": sudut_opt,
        "verifikasi": verifikasi,
        "konvergensi": konvergensi,
        "sensitivitas_diameter": sens_diameter,
        "sensitivitas_droplet": sens_droplet,
        "margin_kavitasi_kpa": (fl["p_atm_pa"] - fl["p_uap_pa"]) / 1000.0,
    }
    with (OUT_DIR / "ringkasan_verifikasi.json").open("w", encoding="utf-8") as f_js:
        json.dump(hasil_json, f_js, indent=2)

    print("Hasil simulasi 5 skenario:")
    for r in ringkasan:
        print(
            f"p = {r['p_kpa']:3d} kPa | v0 = {r['v0_ms']:5.2f} m/s | Q = {r['Q_L_min']:5.2f} L/mnt | "
            f"R_ideal = {r['R_ideal_m']:5.2f} m | R_RK4 = {r['R_rk4_m']:5.2f} m | t = {r['t_akhir_s']:5.3f} s"
        )


if __name__ == "__main__":
    main()
