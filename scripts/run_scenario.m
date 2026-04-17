function out = run_scenario(scenario_fn, model_name)

if nargin < 2
    model_name = "BallisticTracker";
end

 %% ---------------- SETUP ----------------
setup_path();

%% ---------------- LOAD NOMINAL PARAMETERS ----------------
P = init_params();

%% ---------------- APPLY SCENARIO ----------------
if ~isa(scenario_fn, 'function_handle')
    error("scenario_fn must be a function handle, e.g. @baseline_scenario");
end

P = scenario_fn(P);

%%  ---------------- VALIDATE PARAMS ----------------
P = validate_params(P);

rng(P.sim.seed, "twister");

%% ---------------- PUSH PARAMETERS TO SIMULINK ----------------
assignin("base", "P", P);

%% ---------------- RUN SIMULATION ----------------
out = sim(model_name);

xhat  = out.state;
xtrue = out.truth_state;
Pcov  = out.covariance;
ymeas = out.meas;

N  = size(xtrue,1);
Ts = P.sim.Ts;
t  = (0:N-1)' * Ts;

% Make covariance shape = 4 x 4 x N
if size(Pcov,1) == size(xhat,1)
    Pcov = permute(Pcov,[2 3 1]);
end

N  = size(xhat,1);
nx = size(xhat,2);
Ts = 2;                      % or Pstruct.sim.Ts if you have it
t  = (0:N-1)' * Ts;

state_names = {'x position','x velocity','h position','h velocity'};

% Error
e = xtrue - xhat;

% RMSE
rmse = sqrt(mean(e.^2,1));

fprintf('RMSE:\n');
for i = 1:nx
    fprintf('%s: %.6f\n', state_names{i}, rmse(i));
end

% 3-sigma bounds
sigma3 = zeros(N,nx);
for k = 1:N
    sigma3(k,:) = 3*sqrt(diag(Pcov(:,:,k))).';
end

figure;
for i = 1:nx
    subplot(2,2,i);
    plot(t, e(:,i), 'g', 'LineWidth', 1.5); hold on;
    plot(t, sigma3(:,i), 'k--', 'LineWidth', 1.5);
    plot(t, -sigma3(:,i), 'k--', 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Error');
    title(['UKF: ' state_names{i}]);
end

% NEES
nees = zeros(N,1);
for k = 1:N
    ek = e(k,:).';
    Pcovk = 0.5*(Pcov(:,:,k) + Pcov(:,:,k).');
    nees(k) = ek.' * (Pcovk \ ek);
end

alpha = 0.05;
zeta1 = chi2inv(alpha, nx);
zeta2 = chi2inv(1-alpha, nx);

fraction_outside = mean((nees < zeta1) | (nees > zeta2));
anees = mean(nees);

fprintf('\nFraction outside NEES bounds: %.6f\n', fraction_outside);
fprintf('Average NEES: %.6f\n', anees);

figure;
plot(t, nees, 'LineWidth', 1.5); hold on;
yline(zeta1, 'k--', 'LineWidth', 1.5);
yline(zeta2, 'k--', 'LineWidth', 1.5);
grid on;
xlabel('Time [s]');
ylabel('NEES');
title('UKF Simulink NEES');
legend('NEES','Lower bound','Upper bound');

t = (0:size(out.truth_state,1)-1)' * P.sim.Ts;
figure;
plot(t, out.truth_state(:,3), 'LineWidth', 1.5); hold on;
yline(9144, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('Time [s]');
ylabel('Altitude [m]');
title('True altitude with density switch level');

end