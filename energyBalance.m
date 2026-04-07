% ENERGYBALANCE-Calculates heat duty and cold outlet temperature.
% In Counter Flow, with greatest driving power for thermal exchange
function [Q_req, T_c_out] = energyBalance(p)
    % Heat released by hot liquid
    Q_req = p.m_dot_h * p.Cp_h * (p.T_h_in - p.T_h_out);
    % Cold outlet from energy balance  Q_hot = Q_cold
    T_c_out = p.T_c_in + Q_req / (p.m_dot_c * p.Cp_c);

    dT1 = p.T_h_in - T_c_out;
    dT2 = p.T_h_out - p.T_c_in;

    if min(dT1,dT2) < 0
        error('energyBalance: temperature cross — outcome is thermodynamically impossible.');
    end

    fprintf('--- Energy Balance ---\n');
    fprintf('  Heat duty Q     = %.2f kW\n', Q_req / 1000);
    fprintf('  Cold outlet T   = %.1f C\n',  T_c_out);
    fprintf('  Min approach dT = %.1f C\n',  min(dT1, dT2));
end

