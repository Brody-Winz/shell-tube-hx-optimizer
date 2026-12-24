% CALCDP - Tube-side frictional pressure drop [Pa] using Darcy-Weisbach & Blasius.
function [dP_t, v_t, Re_t] = calcDP(x, p)
    L   = x(1);
    N_t = x(3);
    D_o = x(4);
    D_i = max(D_o - 2 * p.t_wall, 0.004);

    A_flow_t = N_t * pi * (D_i^2) / 4;
    v_t      = p.m_dot_c / (p.rho_c * A_flow_t);
    Re_t     = p.rho_c * v_t * D_i / p.mu_c;

    if Re_t >= 2300
        f = 0.316 * Re_t^(-0.25); % Blasius correlation
    else
        f = 64 / max(Re_t, 1);    % Laminar flow
    end

    dP_t = f * (L / D_i) * 0.5 * p.rho_c * v_t^2;
end
