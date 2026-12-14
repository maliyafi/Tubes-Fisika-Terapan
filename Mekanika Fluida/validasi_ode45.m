% Validasi hasil Python RK4 dengan MATLAB ode45
clear; clc;

root_dir = fileparts(mfilename('fullpath'));
cfg = jsondecode(fileread(fullfile(root_dir, 'config_kasus.json')));
py_res = jsondecode(fileread(fullfile(root_dir, 'output', 'ringkasan_verifikasi.json')));

rho_air   = cfg.fluida.rho_air;
rho_udara = cfg.fluida.rho_udara;
g         = cfg.fluida.g;
D_pipa    = cfg.nozzle.D_pipa_m;
d_nozzle  = cfg.nozzle.d_nozzle_m;
Cv        = cfg.nozzle.Cv;
Cd        = cfg.nozzle.Cd;
h0        = cfg.nozzle.tinggi_nozzle_m;
theta_deg = cfg.nozzle.sudut_default_deg;
d_drop    = cfg.droplet.d_droplet_m;
Cd_bola   = cfg.droplet.Cd_bola;

beta  = d_nozzle / D_pipa;
E_fac = 1.0 / sqrt(1.0 - beta^4);
An    = 0.25 * pi * d_nozzle^2;
kappa = (3.0 * rho_udara * Cd_bola) / (4.0 * rho_air * d_drop);
th    = deg2rad(theta_deg);

opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-12, 'Events', @event_tanah);
tekanan_list = cfg.eksperimen.skenario_tekanan_kpa;
perbandingan = struct([]);

for i = 1:length(tekanan_list)
    pk = tekanan_list(i);
    p_pa = pk * 1000.0;
    v0 = Cv * E_fac * sqrt(2.0 * p_pa / rho_air);
    Q_Lmin = Cd * An * E_fac * sqrt(2.0 * p_pa / rho_air) * 60000.0;

    s0 = [0.0; h0; v0 * cos(th); v0 * sin(th)];
    [t_mat, s_mat, te, se, ~] = ode45(@(t, s) ode_droplet(t, s, g, kappa), [0, cfg.numerik.t_max_s], s0, opts);

    R_mat = se(end, 1);
    t_mat_akhir = te(end);
    ymax_mat = max(s_mat(:, 2));

    py_sk = py_res.ringkasan_skenario(i);
    R_py = py_sk.R_rk4_m;
    t_py_akhir = py_sk.t_akhir_s;

    selisih_R = abs(R_py - R_mat);
    rel_R_pct = (selisih_R / R_mat) * 100.0;

    csv_path = fullfile(root_dir, 'output', sprintf('skenario_%dkpa.csv', pk));
    T_py = readtable(csv_path);
    s_interp = interp1(t_mat, s_mat, T_py.t_s, 'pchip', 'extrap');

    res_y = T_py.y_m - s_interp(:, 2);
    res_v = T_py.v_ms - hypot(s_interp(:, 3), s_interp(:, 4));
    rmse_y = sqrt(mean(res_y.^2));
    mae_y  = mean(abs(res_y));
    max_y  = max(abs(res_y));
    nrmse_y_pct = (rmse_y / (max(T_py.y_m) - min(T_py.y_m))) * 100.0;

    perbandingan(i).p_kpa = pk;
    perbandingan(i).v0_mat_ms = v0;
    perbandingan(i).Q_mat_Lmin = Q_Lmin;
    perbandingan(i).R_py_m = R_py;
    perbandingan(i).R_mat_m = R_mat;
    perbandingan(i).selisih_R_m = selisih_R;
    perbandingan(i).selisih_R_rel_pct = rel_R_pct;
    perbandingan(i).t_py_s = t_py_akhir;
    perbandingan(i).t_mat_s = t_mat_akhir;
    perbandingan(i).ymax_mat_m = ymax_mat;
    perbandingan(i).rmse_y_m = rmse_y;
    perbandingan(i).mae_y_m = mae_y;
    perbandingan(i).max_res_y_m = max_y;
    perbandingan(i).nrmse_y_pct = nrmse_y_pct;
    perbandingan(i).rmse_v_ms = sqrt(mean(res_v.^2));

    fprintf('p = %3d kPa | R_py = %.6f m | R_mat = %.6f m | |dR| = %.2e m | RMSE_y = %.2e m\n', ...
        pk, R_py, R_mat, selisih_R, rmse_y);

    if pk == 200
        fid = fopen(fullfile(root_dir, 'output', 'validasi_matlab_200kpa.dat'), 'w');
        fprintf(fid, '# t_s  x_py_m  y_py_m  x_mat_m  y_mat_m  res_y_mm\n');
        for k = 1:length(T_py.t_s)
            fprintf(fid, '%8.4f  %10.5f  %10.5f  %10.5f  %10.5f  %12.6f\n', ...
                T_py.t_s(k), T_py.x_m(k), T_py.y_m(k), s_interp(k, 1), s_interp(k, 2), res_y(k) * 1000.0);
        end
        fclose(fid);
    end
end

fid_js = fopen(fullfile(root_dir, 'output', 'ringkasan_validasi_matlab.json'), 'w');
fprintf(fid_js, '%s', jsonencode(perbandingan, 'PrettyPrint', true));
fclose(fid_js);

function ds = ode_droplet(~, s, g, kappa)
    vx = s(3);
    vy = s(4);
    vmag = hypot(vx, vy);
    ds = [vx; vy; -kappa * vmag * vx; -g - kappa * vmag * vy];
end

function [value, isterminal, direction] = event_tanah(~, s)
    value = s(2);
    isterminal = 1;
    direction = -1;
end
