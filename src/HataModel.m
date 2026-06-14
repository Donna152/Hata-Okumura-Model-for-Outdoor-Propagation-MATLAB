function PL_dB = HataModel(fc_MHz, hb, hm, d_km, env)
% =========================================================================
% HataModel: Computes path loss using the Hata-Okumura model.
%
% Inputs:
%   fc_MHz - Carrier frequency in MHz (valid: 150 – 1500 MHz)
%   hb     - Base station antenna height in meters (valid: 30 – 200 m)
%   hm     - Mobile antenna height in meters (valid: 1 – 10 m)
%   d_km   - Distance array in kilometers (valid: 1 – 20 km)
%   env    - Environment string:
%            'open'         Open rural area
%            'suburban'     Suburban area
%            'small_city'   Small / medium city
%            'metro'        Metropolitan area
%
% Output:
%   PL_dB  - Path loss array in dB
% =========================================================================

    % --- Mobile antenna correction factor a(hm) ---
    if strcmpi(env, 'metro') && fc_MHz <= 200
        a_hm = 8.29 * (log10(1.54 * hm))^2 - 1.1;
    elseif strcmpi(env, 'metro') && fc_MHz > 200
        a_hm = 3.2 * (log10(11.75 * hm))^2 - 4.92;
    else
        % Small/medium city, suburban, open — same a(hm)
        a_hm = (1.1 * log10(fc_MHz) - 0.7) * hm - (1.56 * log10(fc_MHz) - 0.8);
    end

    % --- Correction factor C ---
    switch lower(env)
        case 'open'
            C = -4.78 * (log10(fc_MHz))^2 + 18.33 * log10(fc_MHz) - 40.98;
        case 'suburban'
            C = -2 * (log10(fc_MHz / 28))^2 - 5.4;
        otherwise
            % small_city and metro
            C = 0;
    end

    % --- Common factors A and B ---
    A = 69.55 + 26.16 * log10(fc_MHz) - 13.82 * log10(hb) - a_hm;
    B = 44.9  - 6.55  * log10(hb);

    % --- Path loss ---
    PL_dB = A + B * log10(d_km) + C;
end