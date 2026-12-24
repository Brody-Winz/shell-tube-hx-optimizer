% ENERGYBALANCE-Computes required heat duty and cold-side outlet temperature.
% In Counter Flow, with greatest driving power for thermal exchange
function [Q_req, T_c_out] = energyBalance(p)
    Q_req   = p.m_dot_h * p.Cp_h * (p.T_h_in - p.T_h_out); % [W]
    T_c_out = p.T_c_in + Q_req / (p.m_dot_c * p.Cp_c);     % [C]
end

