function P = init_params()

%% ---------------- SIM ----------------
P.sim.name   = "DEFAULT";
P.sim.notes  = "";
P.sim.Ts     = 2.0;
P.sim.N      = 60;
P.sim.seed   = 1;
P.sim.tEnd   = [];
P.sim.tVec   = [];

%% ---------------- TRUTH ----------------
P.truth.x0              = [];
P.truth.g               = 9.81;
P.truth.ballistic_coeff = 40000;
P.truth.q               = 1.0;
P.truth.Qd              = [];

%% ---------------- TRUTH NOISE ----------------
P.noise.dt     = 0.01;
P.noise.seed_x = 11;
P.noise.seed_h = 17;

%% ---------------- SENSOR ----------------
P.sensor.R_polar           = diag([100^2, 0.017^2]);
P.sensor.pd                = 1.0;

%% ---------------- FILTERS ----------------
P.filters.runKF  = true;
P.filters.runEKF = true;
P.filters.runUKF = true;

%% ---------------- KF ----------------
P.kf.freeze_R            = true;
P.kf.linearization_index = 25;
P.kf.ballistic_coeff     = [];
P.kf.Q                   = [];
P.kf.R                   = [];

%% ---------------- EKF ----------------
P.ekf.ballistic_coeff = [];
P.ekf.Q               = [];
P.ekf.R               = [];

%% ---------------- UKF ----------------
P.ukf.alpha           = 0.1;
P.ukf.beta            = 2;
P.ukf.kappa           = 0;
P.ukf.ballistic_coeff = [];
P.ukf.Q               = [];
P.ukf.R               = [];

%% ---------------- INIT ----------------
P.init.method     = "assignment";
P.init.state_bias = [0; 0; 0; 0];
P.init.P0         = diag([1000^2, 50^2, 1000^2, 50^2]);

%% ---------------- LOGGING ----------------
P.log.save_truth   = true;
P.log.save_sensor  = true;
P.log.save_filters = true;
P.log.save_innov   = true;
P.log.save_cov     = true;

end