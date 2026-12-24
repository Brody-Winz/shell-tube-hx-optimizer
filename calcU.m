% CALCU  Overall heat transfer coefficient (W/m²·K)
function [U, A, h_i, h_o] = calcU(x, p)
% Overall heat transfer coefficient U [W/(m^2*K)] and outer area A [m^2].
% Couples both tube-side (Dittus-Boelter) and shell-side (Kern) correlations.
    L   = x(1);
    D_s = x(2);
    N_t = x(3);
    D_o = x(4);
    D_i = max(D_o - 2 * p.t_wall, 0.004);

    % Tube-side convection (cold fluid, heating)
    A_flow_t = N_t * pi * (D_i^2) / 4;
    v_t      = p.m_dot_c / (p.rho_c * A_flow_t);
    Re_t     = p.rho_c * v_t * D_i / p.mu_c;
    Nu_t     = 0.023 * (Re_t^0.8) * (p.Pr_c^0.4);
    h_i      = Nu_t * p.k_c / D_i;

    % Shell-side convection (hot fluid, simplified Kern with B = 0.4 * D_s)
    P_t      = p.pitch_r * D_o;
    B        = 0.4 * D_s;
    A_cross  = D_s * B * ((P_t - D_o) / P_t);
    v_s      = p.m_dot_h / (p.rho_h * A_cross);
    D_e      = (4 * (P_t^2 - pi * D_o^2 / 4)) / (pi * D_o);
    Re_s     = p.rho_h * v_s * D_e / p.mu_h;
    Nu_s     = 0.36 * (Re_s^0.55) * (p.Pr_h^(1/3));
    h_o      = Nu_s * p.k_h / D_e;

    % Overall U based on outer surface area
    R_total = (1 / h_o) ...
            + (D_o / (D_i * h_i)) ...
            + (D_o * log(D_o / D_i) / (2 * p.k_wall)) ...
            + p.Rf;

    U = 1 / R_total;
    A = N_t * pi * D_o * L;
end
