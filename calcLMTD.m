% CALCLMTD  Log-mean temperature difference for counterflow exchanger.
function dTlm = calcLMTD(T_h_in, T_h_out, T_c_in, T_c_out)
    % Delta T at Inlet of Hot / Outlet of Cold
    dT1 = T_h_in - T_c_out;
    % Delta T at Inlet of Cold / Outlet of Hot
    dT2 = T_h_out - T_c_in;

    % Checking if temp crossed
    if dT1 <= 0 || dT2 <= 0
        error('calcLMTD: temperature cross — hot must always exceed cold.');
    end
    % Checking diff for equilibrium
    if abs(dT1 - dT2) < 1e-6
        dTlm = dT1;             % both ends equal — avoid log(1)/0
    else
        dTlm = (dT1 - dT2) / log(dT1 / dT2);
    end
end