function plotResults(x0, x_opt, p, lb, ub, opts)
% Generates comparison and electricity-price sensitivity plots.

    % --- Figure 1: Baseline vs. Optimal Cost & Pressure Drop ---
    [~, C_cap0, C_op0] = hxCost(x0, p);
    [~, C_cap1, C_op1] = hxCost(x_opt, p);
    dP0 = calcDP(x0, p) / 1000;
    dP1 = calcDP(x_opt, p) / 1000;

    figure('Name', 'Baseline vs Optimal Design', 'Color', 'w');
    subplot(1, 2, 1);
    bar(categorical({'Baseline (x0)', 'Optimal'}), ...
        [C_cap0 C_op0; C_cap1 C_op1], 'stacked');
    ylabel('Annualized Cost ($/yr)');
    title('Cost Breakdown');
    legend('Capital', 'Operating (Pumping)', 'Location', 'best');
    grid on;

    subplot(1, 2, 2);
    bar(categorical({'Baseline (x0)', 'Optimal'}), [dP0, dP1]);
    hold on;
    yline(p.dP_max/1000, 'r--', 'LineWidth', 1.5, 'Label', '50 kPa Limit');
    ylabel('Pressure Drop (kPa)');
    title('Tube-Side Pressure Drop');
    grid on;

    % --- 20-Point Electricity Price Sensitivity Sweep ---
    rates = linspace(0.05, 0.30, 20); % [$/kWh]
    C_tot_s = zeros(size(rates));
    C_cap_s = zeros(size(rates));
    C_op_s  = zeros(size(rates));
    L_s     = zeros(size(rates));
    Nt_s    = zeros(size(rates));
    dP_s    = zeros(size(rates));

    sweep_opts = optimoptions(opts, 'Display', 'off');
    x_guess = x_opt;

    for k = 1:numel(rates)
        p_k = p;
        p_k.elec_cost = rates(k) / 3.6e6;
        [xk, ~, ef] = fmincon(@(x) hxCost(x, p_k), x_guess, [], [], [], [], ...
                              lb, ub, @(x) hxConstraints(x, p_k), sweep_opts);
        if ef > 0
            x_guess = xk;
        end
        [C_tot_s(k), C_cap_s(k), C_op_s(k)] = hxCost(xk, p_k);
        L_s(k)  = xk(1);
        Nt_s(k) = xk(3);
        dP_s(k) = calcDP(xk, p_k) / 1000;
    end

    % --- Figure 2: Cost Sensitivity ---
    figure('Name', 'Electricity Price Sensitivity', 'Color', 'w');
    plot(rates, C_tot_s, 'k-o', 'LineWidth', 1.8, 'MarkerSize', 5); hold on;
    plot(rates, C_cap_s, 'b--s', 'LineWidth', 1.4, 'MarkerSize', 4);
    plot(rates, C_op_s,  'r--^', 'LineWidth', 1.4, 'MarkerSize', 4);
    xlabel('Electricity Price ($/kWh)');
    ylabel('Annualized Cost ($/yr)');
    title('Optimal Cost vs. Electricity Price (420 kW Duty)');
    legend('Total Cost', 'Capital Cost', 'Pumping Cost', 'Location', 'northwest');
    grid on;

    % --- Figure 3: Optimal Geometry & Pressure Drop Trends ---
    figure('Name', 'Optimal Design Sensitivity', 'Color', 'w');
    subplot(1, 3, 1);
    plot(rates, L_s, 'b-o', 'LineWidth', 1.5);
    xlabel('Electricity Price ($/kWh)');
    ylabel('Tube Length L (m)');
    title('Optimal Length');
    grid on;

    subplot(1, 3, 2);
    plot(rates, Nt_s, 'm-o', 'LineWidth', 1.5);
    xlabel('Electricity Price ($/kWh)');
    ylabel('Tube Count N_t');
    title('Optimal Tube Count');
    grid on;

    subplot(1, 3, 3);
    plot(rates, dP_s, 'r-o', 'LineWidth', 1.5); hold on;
    yline(p.dP_max/1000, 'k--', 'LineWidth', 1.2);
    xlabel('Electricity Price ($/kWh)');
    ylabel('Pressure Drop (kPa)');
    title('Optimal Pressure Drop');
    grid on;

    if ~exist('figures', 'dir'); mkdir('figures'); end
    saveas(figure(1), fullfile('figures', 'baseline_vs_optimal.png'));
    saveas(figure(2), fullfile('figures', 'cost_sensitivity.png'));
    saveas(figure(3), fullfile('figures', 'design_sensitivity.png'));
end
