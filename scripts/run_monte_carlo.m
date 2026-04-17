function MC = run_monte_carlo(scenario_fn, Nmc, model_name)
% Example:
%   MC = run_monte_carlo(@nominal_scenario, 100);

    if nargin < 3
        model_name = "BallisticTracker";
    end

    setup_path();

    %% ---------------- PREALLOC ----------------
    MC.outputs = cell(Nmc,1);
    MC.ok      = false(Nmc,1);
    MC.seeds   = zeros(Nmc,1);

    % Will fill after first successful run
    initialized = false;

    %% ---------------- RUN MC ----------------
    for k = 1:Nmc
        P = init_params();
        P = scenario_fn(P);

        % Master seed for this run
        P.sim.seed = k;

        % Finalize + validate
        P = validate_params(P);

        % Push params to base workspace for Simulink
        assignin("base","P",P);

        try
            out = sim(model_name);

            MC.outputs{k} = out;
            MC.ok(k)      = true;
            MC.seeds(k)   = P.sim.seed;

            if ~initialized
                xhat0  = out.state;
                xtrue0 = out.truth_state;
                Pcov0  = out.covariance;

                if size(Pcov0,1) == size(xhat0,1)
                    Pcov0 = permute(Pcov0,[2 3 1]);   % N x 4 x 4 -> 4 x 4 x N
                end

                N  = size(xhat0,1);
                nx = size(xhat0,2);
                Ts = P.sim.Ts;
                t  = (0:N-1)' * Ts;

                state_names = {'x position','x velocity','h position','h velocity'};

                rmse_all     = zeros(Nmc, nx);
                anees_all    = zeros(Nmc, 1);
                frac_out_all = zeros(Nmc, 1);
                nees_all     = zeros(N, Nmc);

                alpha = 0.05;
                zeta1 = chi2inv(alpha, nx);
                zeta2 = chi2inv(1-alpha, nx);

                initialized = true;
            end

            % ---------- Extract this run ----------
            xhat  = out.state;
            xtrue = out.truth_state;
            Pcov  = out.covariance;

            if size(Pcov,1) == size(xhat,1)
                Pcov = permute(Pcov,[2 3 1]);   % N x 4 x 4 -> 4 x 4 x N
            end

            % ---------- Error ----------
            e = xtrue - xhat;

            % ---------- RMSE ----------
            rmse_all(k,:) = sqrt(mean(e.^2,1));

            % ---------- NEES ----------
            nees = zeros(N,1);
            for i = 1:N
                ek = e(i,:).';
                Pk = 0.5*(Pcov(:,:,i) + Pcov(:,:,i).');
                nees(i) = ek.' * (Pk \ ek);
            end

            nees_all(:,k)  = nees;
            anees_all(k)   = mean(nees);
            frac_out_all(k)= mean((nees < zeta1) | (nees > zeta2));

            fprintf('MC run %d/%d complete\n', k, Nmc);

        catch ME
            warning('MC run %d failed: %s', k, ME.message);
        end
    end

    %% ---------------- KEEP ONLY SUCCESSFUL RUNS ----------------
    valid_idx = find(MC.ok);
    Nr = numel(valid_idx);

    if Nr == 0
        error('No successful Monte Carlo runs.');
    end

    rmse_all     = rmse_all(valid_idx,:);
    anees_all    = anees_all(valid_idx);
    frac_out_all = frac_out_all(valid_idx);
    nees_all     = nees_all(:,valid_idx);

    %% ---------------- SUMMARIZE ----------------
    MC.Nruns = Nr;
    MC.t = t;
    MC.state_names = state_names;

    MC.rmse_all  = rmse_all;
    MC.rmse_mean = mean(rmse_all,1);
    MC.rmse_std  = std(rmse_all,0,1);

    MC.anees_all  = anees_all;
    MC.anees_mean = mean(anees_all);
    MC.anees_std  = std(anees_all);

    MC.frac_out_all  = frac_out_all;
    MC.frac_out_mean = mean(frac_out_all);
    MC.frac_out_std  = std(frac_out_all);

    MC.nees_all       = nees_all;
    MC.nees_mean_time = mean(nees_all,2);
    MC.nees_p05_time  = prctile(nees_all',5)';
    MC.nees_p95_time  = prctile(nees_all',95)';

    MC.zeta1 = zeta1;
    MC.zeta2 = zeta2;

    %% ---------------- PRINT SUMMARY ----------------
    fprintf('\n=====================================================\n');
    fprintf('Monte Carlo summary over %d successful runs\n', Nr);
    fprintf('=====================================================\n');

    for i = 1:nx
        fprintf('%s: mean RMSE = %.3f, std = %.3f\n', ...
            state_names{i}, MC.rmse_mean(i), MC.rmse_std(i));
    end

    fprintf('\nANEES mean = %.3f, std = %.3f\n', MC.anees_mean, MC.anees_std);
    fprintf('Fraction outside NEES bounds: mean = %.3f, std = %.3f\n', ...
        MC.frac_out_mean, MC.frac_out_std);

    %% ---------------- PLOTS ----------------

    % 1) RMSE bar plot with error bars
    figure('Name','Monte Carlo RMSE Summary');
    bar(MC.rmse_mean); hold on;
    errorbar(1:nx, MC.rmse_mean, MC.rmse_std, 'k.', 'LineWidth', 1.5);
    grid on;
    set(gca,'XTick',1:nx,'XTickLabel',state_names);
    ylabel('RMSE');
    title(sprintf('Monte Carlo RMSE over %d runs', Nr));

    % 2) RMSE histograms
    figure('Name','RMSE Distributions');
    for i = 1:nx
        subplot(2,2,i);
        histogram(MC.rmse_all(:,i), 15);
        grid on;
        xlabel('RMSE');
        ylabel('Count');
        title(state_names{i});
    end
    sgtitle(sprintf('RMSE distributions over %d runs', Nr));

    % 3) ANEES histogram
    figure('Name','ANEES Distribution');
    histogram(MC.anees_all, 15);
    grid on;
    xlabel('ANEES');
    ylabel('Count');
    title(sprintf('ANEES distribution over %d runs', Nr));

    % 4) Fraction outside NEES histogram
    figure('Name','Fraction Outside NEES Bounds');
    histogram(MC.frac_out_all, 15);
    grid on;
    xlabel('Fraction outside bounds');
    ylabel('Count');
    title(sprintf('NEES outside-bound fraction over %d runs', Nr));

    % 5) Mean NEES over time with 5-95 percentile band
    figure('Name','Monte Carlo NEES Over Time');
    plot(MC.t, MC.nees_mean_time, 'LineWidth', 1.5); hold on;
    plot(MC.t, MC.nees_p05_time, 'k--', 'LineWidth', 1.0);
    plot(MC.t, MC.nees_p95_time, 'k--', 'LineWidth', 1.0);
    yline(MC.zeta1, 'r--', 'LineWidth', 1.5);
    yline(MC.zeta2, 'r--', 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('NEES');
    title(sprintf('Monte Carlo NEES over %d runs', Nr));
    legend('Mean NEES','5th percentile','95th percentile','Lower bound','Upper bound');

    % 6) Boxplot of RMSEs
    figure('Name','RMSE Boxplots');
    boxplot(MC.rmse_all, 'Labels', state_names);
    grid on;
    ylabel('RMSE');
    title(sprintf('RMSE boxplots over %d runs', Nr));

end