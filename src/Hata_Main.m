clc; clear; close all;

% =========================================================================
% --- System Parameters (Task 5) ------------------------------------------
% =========================================================================
fc_MHz   = 1500;                    % Carrier frequency: 1500 MHz
hb       = 70;                      % Base station height: 70 m
hm       = 1.5;                     % Mobile antenna height: 1.5 m
Pt_dBm   = 10 * log10(1000) + 30;  % 1 KW = 60 dBm
Gt_dBi   = 0;                       % Antenna gain (assumed isotropic)
Rx_sens  = -100;                    % Receiver sensitivity: -100 dBm
d_km     = logspace(0, 2, 1000);    % Distance: 1 to 100 km (log spaced)

environments = {'open', 'suburban', 'metro'};
env_labels   = {'Open Rural Area', 'Suburban Area', 'Metropolitan Area'};
colors       = {'r', 'b', 'k'};

% =========================================================================
% --- Task (a): Path Loss vs Distance — 3 environments -------------------
% =========================================================================
figure('Color', 'w');
PL = zeros(length(environments), length(d_km));

for i = 1:length(environments)
    PL(i,:) = HataModel(fc_MHz, hb, hm, d_km, environments{i});
    semilogx(d_km, PL(i,:), colors{i}, 'LineWidth', 1.8, ...
             'DisplayName', env_labels{i});
    hold on;
end

grid on;
title('Hata-Okumura Path Loss Model');
xlabel('Distance (km)');
ylabel('Propagation Path Loss (dB)');
legend('Location', 'NorthWest');
xlim([1 100]);

% =========================================================================
% --- Task (b): Maximum Range for 1 KW, Rx sensitivity = -100 dBm --------
% =========================================================================
fprintf('\n=========================================\n');
fprintf('  Task (b): Maximum Range Analysis       \n');
fprintf('  Pt = 1 KW = %.0f dBm | Rx sens = %d dBm\n', Pt_dBm, Rx_sens);
fprintf('=========================================\n');
fprintf('%-20s | Max Range\n', 'Environment');
fprintf('-----------------------------------------\n');

for i = 1:length(environments)
    PL_max = Pt_dBm + Gt_dBi - Rx_sens;
    idx    = find(PL(i,:) <= PL_max, 1, 'last');
    if isempty(idx)
        fprintf('%-20s | < 1 km\n', env_labels{i});
    else
        fprintf('%-20s | %.2f km\n', env_labels{i}, d_km(idx));
    end
end
fprintf('=========================================\n');

% =========================================================================
% --- Task (c): Parametric sweep — separate figure per environment --------
% =========================================================================
hb_values   = [70, 100, 130, 160];
line_styles = {'-', '--', ':', '-.'};

for e = 1:length(environments)
    figure('Color', 'w');
    for h = 1:length(hb_values)
        PL_sweep = HataModel(fc_MHz, hb_values(h), hm, d_km, environments{e});
        semilogx(d_km, PL_sweep, [colors{e} line_styles{h}], ...
                 'LineWidth', 1.5, ...
                 'DisplayName', sprintf('h_b = %d m', hb_values(h)));
        hold on;
    end
    grid on;
    title(['Hata Model — Effect of Base Station Height — ' env_labels{e}]);
    xlabel('Distance (km)');
    ylabel('Path Loss (dB)');
    legend('Location', 'NorthWest');
    xlim([1 100]);
end

% =========================================================================
% --- Task (d): Cell Design — Suburban, R=5km, Rx=-102dBm, Pt<=3KW -------
% =========================================================================
fprintf('\n=========================================\n');
fprintf('  Task (d): Suburban Cell Design         \n');
fprintf('  R = 5 km | Rx sens = -102 dBm          \n');
fprintf('  Max Pt = 3 KW | 70 <= hb <= 130 m      \n');
fprintf('=========================================\n');
fprintf('%-8s | %-12s | %-12s | %s\n', 'hb (m)', 'PL at 5km', 'Required Pt', 'Feasible?');
fprintf('-------------------------------------------------\n');

hb_range    = 70:10:130;
Rx_sens_d   = -102;
Pt_max_dBm  = 10 * log10(3000) + 30;   % 3 KW = 64.77 dBm

for h = 1:length(hb_range)
    PL_5km   = HataModel(fc_MHz, hb_range(h), hm, 5, 'suburban');
    Pt_req   = Rx_sens_d + PL_5km - Gt_dBi;
    Pt_req_W = 10^((Pt_req - 30) / 10);
    feasible = Pt_req <= Pt_max_dBm;

    if feasible
        flag = 'YES';
    else
        flag = 'NO';
    end
    fprintf('%-8d | %-12.2f | %-8.2f dBm | %s (%.1f W)\n', ...
            hb_range(h), PL_5km, Pt_req, flag, Pt_req_W);
end
fprintf('=========================================\n');
fprintf('Choose the lowest feasible Pt with hb in valid range.\n');