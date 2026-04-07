% CALCU  Overall heat transfer coefficient (W/m²·K)
function U = calcU(x,p)
    % Design variables x = [L, D_s, N_t, D_o]
    D_o = x(4);
    D_i = D_o - 2*p.t_wall;
    N_t = max(1, x(3));
    
    A_flow = N_t * pi/4 * D_i^2; % total flow area (m²)
    v_t = (p.m_dot_t / p.rho_t) / A_flow; % fluid velocity (m/s)

    % --- Reynolds and Prandtl numbers ---
    Re = p.rho_t * v_t * D_i / p.mu_t;    % Reynolds number (dimensionless)
    Pr = p.mu_t  * p.Cp_t / p.k_t;        % Prandtl number (dimensionless)

    Nu  = 0.023 * Re^0.8 * Pr^0.4;
    h_i = Nu * p.k_t / D_i;               % tube-side h (W/m²·K)
    
    % --- Shell-side h ---
    h_o = p.h_o;                           % W/m²·K

    % --- Tube wall conduction resistance (cylindrical) ---
    r_o = D_o / 2;
    r_i = D_i / 2;
    R_wall = (r_o * log(r_o / r_i)) / p.k_wall;

    % --- Overall U (W/m²·K) based on outer tube area ---
    U = 1 / (1/h_i + R_wall + 1/h_o + p.R_fouling);
end

