% HXCOST  Total annualized cost ($/yr) — the objective to minimize.
function cost = hxCost(x, p)

    L   = x(1);
    N_t = max(1, x(3));
    D_o = x(4);

    % Heat transfer area
    A = N_t * pi * D_o * L;

    % Annualized capital cost
    CRF          = (p.i_rate * (1 + p.i_rate)^p.n_years) / ((1 + p.i_rate)^p.n_years - 1);
    cost_capital = CRF * p.C_unit * A;

    % Pumping (operating) cost
    dP = calcDP(x, p);
    pump_power = (p.m_dot_t / p.rho_t) * dP / p.eta_pump;  % W
    cost_opex  = pump_power * (p.op_hours*3600) * p.elec_cost;     % $/yr

    cost = cost_capital + cost_opex;
end