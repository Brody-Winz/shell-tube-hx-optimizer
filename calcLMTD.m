% CALCLMTD - Counter-current log mean temperature difference [C].
function dTlm = calcLMTD(T_h_in, T_h_out, T_c_in, T_c_out)
    dT1 = T_h_in - T_c_out;
    dT2 = T_h_out - T_c_in;

    if dT1 <= 0 || dT2 <= 0
        dTlm = NaN;
    elseif abs(dT1 - dT2) < 1e-6
        dTlm = 0.5 * (dT1 + dT2);
    else
        dTlm = (dT1 - dT2) / log(dT1 / dT2);
    end
end
