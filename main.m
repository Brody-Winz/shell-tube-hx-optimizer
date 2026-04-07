%% main.m — Heat Exchanger Cost Optimization
clear; clc;
%% ---- Process conditions ----
p.T_h_in  = 120;   p.T_h_out = 70;    % °C  hot stream
p.T_c_in  = 20;                       % °C  cold stream inlet
p.m_dot_h = 2.0;   p.m_dot_c = 2.5;   % kg/s
p.Cp_h    = 4200;  p.Cp_c    = 4200;  % J/kg·K
% Step 2 — energy balance
[p.Q_req, p.T_c_out] = energyBalance(p);
%% ---- Fluid properties (tube side = hot water) ----
p.rho_t    = 1000;    % kg/m³
p.m_dot_t  = 2.0;     % kg/s (hot stream flows in tubes)
p.mu_t     = 8.9e-4;  % Pa·s
p.Cp_t     = 4200;    % J/kg·K
p.k_t      = 0.6;     % W/m·K
p.t_wall   = 0.002;   % m  tube wall thickness
p.k_wall   = 50;      % W/m·K  steel
p.h_o      = 1500;    % W/m²·K  shell-side h (assumed)
p.R_fouling= 0.0002;  % m²·K/W
%% ---- Cost and operational parameters ----
p.C_unit   = 600;     % $/m²  exchanger cost per unit area
p.i_rate   = 0.08;    % interest rate (8%)
p.n_years  = 10;      % project lifetime
p.op_hours = 8000;    % operating hours per year
p.elec_cost= 0.30/3600000; % $/J  (converted from $0.10/kWh)
p.eta_pump = 0.75;    % pump efficiency
%% ---- Constraints ----
p.dP_max   = 50000;   % Pa  max pressure drop
p.dT_min   = 10;      % °C  min temperature approach
%% ---- Optimizer setup ----
% Design variables: x = [L,   D_s,  N_t,  D_o]
x0 = [3.0,  0.5,  100,  0.025];   % initial guess
lb = [1.0,  0.2,   20,  0.012];   % lower bounds
ub = [8.0,  1.5,  500,  0.050];   % upper bounds
options = optimoptions('fmincon', ...
   'Algorithm',           'sqp', ...
   'Display',             'iter', ...
   'MaxIterations',        500,  ...
   'OptimalityTolerance',  1e-6, ...
   'ConstraintTolerance',    1e-4,  ...
   'StepTolerance',          1e-8);
%% ---- Run optimizer ----
[x_opt, cost_opt, exitflag] = fmincon( ...
   @(x) hxCost(x, p), ...
   x0, [], [], [], [], lb, ub, ...
   @(x) hxConstraints(x, p), ...
   options);

%% ---- Display results ----
fprintf('\n========= OPTIMAL DESIGN =========\n');
fprintf('  Tube length      L  = %.3f m\n',  x_opt(1));
fprintf('  Shell diameter   Ds = %.3f m\n',  x_opt(2));
fprintf('  Number of tubes  Nt = %d\n',      round(x_opt(3)));
fprintf('  Tube outer diam  Do = %.4f m\n',  x_opt(4));
fprintf('  Min annual cost     = $%.0f/yr\n', cost_opt);
fprintf('  Exit flag           = %d\n',       exitflag);
if exitflag == 1
   fprintf('  Optimizer converged successfully.\n');
else
   fprintf('  Warning: check exitflag — may not have converged.\n');
end
%% ---- Plot results ----
plotResults(x_opt, cost_opt, p);