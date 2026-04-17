function P = validate_params(P)

%% ---------------- FINALISE: SIM DERIVED ----------------
P.sim.tEnd = (P.sim.N-1) * P.sim.Ts;
P.sim.tVec = 0:P.sim.Ts:P.sim.tEnd;

%% ---------------- FINALISE: TRUTH DERIVED ----------------
T = P.sim.Ts;
theta = [T^3/3, T^2/2; T^2/2, T];
P.truth.Qd = P.truth.q * blkdiag(theta, theta);
P.truth.LQd = chol(P.truth.Qd, 'lower');

%% ---------------- FINALISE: FILTER DEFAULTS ----------------
if isempty(P.kf.ballistic_coeff)
    P.kf.ballistic_coeff = P.truth.ballistic_coeff;
end
if isempty(P.ekf.ballistic_coeff)
    P.ekf.ballistic_coeff = P.truth.ballistic_coeff;
end
if isempty(P.ukf.ballistic_coeff)
    P.ukf.ballistic_coeff = P.truth.ballistic_coeff;
end

if isempty(P.kf.Q)
    P.kf.Q = P.truth.Qd;
end
if isempty(P.ekf.Q)
    P.ekf.Q = P.truth.Qd;
end
if isempty(P.ukf.Q)
    P.ukf.Q = P.truth.Qd;
end

if isempty(P.kf.R)
    P.kf.R = P.sensor.R_polar;
end
if isempty(P.ekf.R)
    P.ekf.R = P.sensor.R_polar;
end
if isempty(P.ukf.R)
    P.ukf.R = P.sensor.R_polar;
end

%% ---------------- VALIDATE ----------------
if isempty(P.truth.x0)
    error("P.truth.x0 must be specified.");
end

if ~isequal(size(P.truth.x0), [4, 1])
    error("P.truth.x0 must be a 4x1 column vector.");
end

if P.sim.Ts <= 0
    error("P.sim.Ts must be positive.");
end

if P.sim.N < 2
    error("P.sim.N must be at least 2.");
end

if ~isequal(size(P.sensor.R_polar), [2, 2])
    error("P.sensor.R_polar must be 2x2.");
end

if P.truth.ballistic_coeff <= 0
    error("P.truth.ballistic_coeff must be positive.");
end

if P.truth.q < 0
    error("P.truth.q must be nonnegative.");
end

if ~isequal(size(P.init.state_bias), [4, 1])
    error("P.init.state_bias must be a 4x1 column vector.");
end

if P.sensor.pd < 0 || P.sensor.pd > 1
    error("P.sensor.pd must lie in [0, 1].");
end

if ~(P.filters.runKF || P.filters.runEKF || P.filters.runUKF)
    error("At least one filter must be enabled.");
end

if P.ukf.alpha <= 0
    error("P.ukf.alpha must be positive.");
end

if P.kf.linearization_index < 1 || P.kf.linearization_index > P.sim.N
    error("P.kf.linearization_index must lie between 1 and P.sim.N.");
end

valid_methods = ["assignment", "first_measurement"];
if ~any(strcmp(P.init.method, valid_methods))
    error("P.init.method must be 'assignment' or 'first_measurement'.");
end


end