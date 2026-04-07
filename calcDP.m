% CALCDP  Tube-side pressure drop using Darcy-Weisbach (Pa).
function dP = calcDP(x,p)
    D_o = x(4);
    L   = x(1);
    D_i = D_o - 2 * p.t_wall;
    N_t = max(1, x(3));

    A_flow = N_t * pi/4 * D_i^2;
    v_t    = (p.m_dot_t / p.rho_t) / A_flow;
    Re     = p.rho_t * v_t * D_i / p.mu_t;

    % Blasius friction factor (smooth tubes, Re 4000–100000)
    f  = 0.316 * Re^(-0.25);

    % Darcy-Weisbach pressure drop
    dP = f * (L / D_i) * (p.rho_t * v_t^2 / 2);
end