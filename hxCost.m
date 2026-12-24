% HXCOST - Total annualized capital + tube-side pumping cost [$/yr].
function [C_total, C_cap, C_op] = hxCost(x, p)
    [~, A] = calcU(x, p);
    dP_t   = calcDP(x, p);

    CRF   = (p.i_rate * (1 + p.i_rate)^p.n_years) / ...
            ((1 + p.i_rate)^p.n_years - 1);
    C_cap = p.C_unit * A * CRF;

    W_pump   = (p.m_dot_c * dP_t) / (p.rho_c * p.eta_pump); % [W]
    E_annual = W_pump * p.op_hours * 3600;                  % [J/yr]
    C_op     = E_annual * p.elec_cost;

    C_total = C_cap + C_op;
end
