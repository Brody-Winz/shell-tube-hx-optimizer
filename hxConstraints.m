% HXCONSTRAINTS - Nonlinear constraints for fmincon: c <= 0, ceq == 0.
function [c, ceq] = hxConstraints(x, p)
    D_s = x(2);
    N_t = x(3);
    D_o = x(4);

    [U, A] = calcU(x, p);
    dP_t   = calcDP(x, p);

    % Equality: meet required heat duty
    ceq = (U * A * p.dTlm - p.Q_req) / p.Q_req;

    % Inequality 1: tube-side pressure drop limit
    c1 = (dP_t - p.dP_max) / p.dP_max;

    % Inequality 2: minimum temperature approach
    dT_approach = min(p.T_h_in - p.T_c_out, p.T_h_out - p.T_c_in);
    c2 = p.dT_min - dT_approach;

    % Inequality 3: geometric shell diameter >= bundle diameter + clearance
    % Triangular pitch, 1-pass correlation: D_bundle = D_o * (N_t / 0.319)^(1/2.142)
    D_bundle = D_o * (N_t / 0.319)^(1 / 2.142);
    D_s_min  = D_bundle + p.clear_s;
    c3 = (D_s_min - D_s) / D_s_min;

    c = [c1; c2; c3];
end
