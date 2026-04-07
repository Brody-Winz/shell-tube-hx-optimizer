% HXCONSTRAINTS  Constraints for fmincon
function [c, ceq] = hxConstraints(x, p)
    D_o = x(4);
    N_t = max(1, round(x(3)));
    L = x(1);

    A = N_t * pi * D_o * L;
    U = calcU(x, p);
    dTlm = calcLMTD(p.T_h_in, p.T_h_out, p.T_c_in, p.T_c_out);

    % Equality: calculated heat transfer must match required duty
    ceq = (U * A * dTlm - p.Q_req) / p.Q_req;

    % Inequalities
    dP = calcDP(x, p);
    c(1) = dP - p.dP_max;                  % pressure drop limit
    c(2) = p.dT_min - min(p.T_h_in  - p.T_c_out, p.T_h_out - p.T_c_in);  % min temperature approach
end