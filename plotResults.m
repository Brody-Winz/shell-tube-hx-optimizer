function plotResults(x_opt, cost_opt, p)
% PLOT_RESULTS  Visualize the optimized design.

    L   = x_opt(1);
    N_t = x_opt(3);
    D_o = x_opt(4);
    A   = N_t * pi * D_o * L;

    % --- Cost breakdown ---
    CRF          = (p.i_rate*(1+p.i_rate)^p.n_years) / ...
                   ((1+p.i_rate)^p.n_years - 1);
    cost_capital = CRF * p.C_unit * A;
    cost_opex    = cost_opt - cost_capital;

    figure(1); clf;
    pie([cost_capital, cost_opex], ...
        {sprintf('Capital\n$%.0f/yr', cost_capital), ...
         sprintf('Operating\n$%.0f/yr', cost_opex)});
    title('Annual cost breakdown at optimum');
    colormap([0.85 0.35 0.30; 0.22 0.54 0.85]);

    % --- Sensitivity: cost vs electricity price ---
    elec_range = linspace(0.05, 0.30, 20);
    costs = zeros(size(elec_range));
    x0    = x_opt;
    opts  = optimoptions('fmincon','Algorithm','sqp','Display','none');
    lb    = [1.0, 0.2, 20, 0.012];
    ub    = [8.0, 1.5, 500, 0.050];

    for k = 1:length(elec_range)
        p_temp           = p;
        p_temp.elec_cost = elec_range(k) / 3600000;
        [~, costs(k)]    = fmincon(@(x) hxCost(x, p_temp), x0, ...
                           [], [], [], [], lb, ub, ...
                           @(x) hxConstraints(x, p_temp), opts);
    end

    figure(2); clf;
    plot(elec_range, costs, 'b-o', 'LineWidth', 2, 'MarkerSize', 5);
    xlabel('Electricity price ($/kWh)');
    ylabel('Optimal annual cost ($/yr)');
    title('Sensitivity to electricity price');
    grid on;
end