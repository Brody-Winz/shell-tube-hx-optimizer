%% Shell-and-Tube Heat Exchanger Cost Optimizer
% Minimizes total annualized capital + pumping cost using fmincon (SQP).
clear; clc; close all;

% --- Process Inputs ---
p.m_dot_h  = 2.0;      % Hot fluid mass flow rate [kg/s]
p.Cp_h     = 4200;     % Hot fluid heat capacity [J/(kg*K)]
p.T_h_in   = 120;      % Hot inlet temp [C]
p.T_h_out  = 70;       % Hot outlet temp [C]

p.m_dot_c  = 2.5;      % Cold fluid mass flow rate [kg/s]
p.Cp_c     = 4200;     % Cold fluid heat capacity [J/(kg*K)]
p.T_c_in   = 20;       % Cold inlet temp [C]

% --- Fluid Properties (Water) ---
p.rho_c    = 992;      % Cold density [kg/m^3]
p.mu_c     = 0.00065;  % Cold dynamic viscosity [Pa*s]
p.k_c      = 0.63;     % Cold thermal conductivity [W/(m*K)]
p.Pr_c     = p.Cp_c * p.mu_c / p.k_c;

p.rho_h    = 965;      % Hot density [kg/m^3]
p.mu_h     = 0.00030;  % Hot dynamic viscosity [Pa*s]
p.k_h      = 0.67;     % Hot thermal conductivity [W/(m*K)]
p.Pr_h     = p.Cp_h * p.mu_h / p.k_h;

% --- Tube & Fouling Properties ---
p.k_wall   = 16.0;     % Stainless steel conductivity [W/(m*K)]
p.t_wall   = 0.0015;   % Tube wall thickness [m]
p.Rf       = 0.0002;   % Fouling resistance [m^2*K/W]
p.pitch_r  = 1.25;     % Tube pitch ratio (P_t / D_o)
p.clear_s  = 0.03;     % Shell-to-bundle diametral clearance [m]

% --- Constraints ---
p.dP_max   = 50000;    % Max tube-side pressure drop [Pa] (50 kPa)
p.dT_min   = 10;       % Min temperature approach [C]

% --- Economic Parameters ---
p.C_unit   = 600;      % Capital cost per heat-transfer area [$/m^2]
p.i_rate   = 0.08;     % Annual interest rate
p.n_years  = 10;       % Equipment lifetime [yr]
p.op_hours = 8000;     % Operating hours per year [hr/yr]
p.elec_cost = 0.10 / 3.6e6; % Electricity cost [$/J] ($0.10/kWh)
p.eta_pump = 0.75;     % Pump efficiency

% --- Energy Balance & LMTD ---
[p.Q_req, p.T_c_out] = energyBalance(p);
p.dTlm = calcLMTD(p.T_h_in, p.T_h_out, p.T_c_in, p.T_c_out);

% --- Optimization Setup: x = [L, D_s, N_t, D_o] ---
x0 = [3.0, 0.50, 100, 0.025];       % Initial guess [m, m, -, m]
lb = [1.0, 0.20,  20, 0.012];       % Lower bounds
ub = [8.0, 1.50, 500, 0.050];       % Upper bounds

opts = optimoptions('fmincon', ...
    'Algorithm', 'sqp', ...
    'Display', 'iter', ...
    'MaxIterations', 500, ...
    'OptimalityTolerance', 1e-6, ...
    'ConstraintTolerance', 1e-4, ...
    'StepTolerance', 1e-8);

[x_opt, fval, exitflag, output] = fmincon( ...
    @(x) hxCost(x, p), x0, [], [], [], [], lb, ub, ...
    @(x) hxConstraints(x, p), opts);

% --- Evaluate Baseline & Optimal Designs ---
[C_tot0, C_cap0, C_op0] = hxCost(x0, p);
[C_tot,  C_cap,  C_op ] = hxCost(x_opt, p);
[U0, A0] = calcU(x0, p);
[U,  A, h_i, h_o] = calcU(x_opt, p);
[dP0, v_t0, Re_t0] = calcDP(x0, p);
[dP,  v_t,  Re_t ] = calcDP(x_opt, p);

% --- Console Summary ---
fprintf('\n=== Optimization Complete (exitflag = %d, iters = %d) ===\n', exitflag, output.iterations);
fprintf('Heat Duty Required : %.2f kW | T_c_out = %.2f C | LMTD = %.2f C\n', p.Q_req/1000, p.T_c_out, p.dTlm);
fprintf('Optimal L          : %.3f m\n', x_opt(1));
fprintf('Optimal D_s        : %.3f m\n', x_opt(2));
fprintf('Optimal N_t        : %.1f tubes\n', x_opt(3));
fprintf('Optimal D_o        : %.2f mm\n', x_opt(4)*1000);
fprintf('Heat Transfer Area : %.2f m^2 (U = %.1f W/m^2K | h_i = %.0f, h_o = %.0f)\n', A, U, h_i, h_o);
fprintf('Tube Pressure Drop : %.2f kPa (limit %.1f kPa) | v_t = %.2f m/s | Re_t = %.0f\n', dP/1000, p.dP_max/1000, v_t, Re_t);
fprintf('Total Annual Cost  : $%.2f/yr (Capital: $%.2f | Operating: $%.2f)\n', C_tot, C_cap, C_op);
fprintf('Baseline x0 Cost   : $%.2f/yr (Reduction: %.1f%%)\n', C_tot0, 100*(C_tot0 - C_tot)/C_tot0);

% --- Plot Results & Electricity Sensitivity Sweep ---
plotResults(x0, x_opt, p, lb, ub, opts);
