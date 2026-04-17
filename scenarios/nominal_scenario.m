function P = nominal_scenario(P)

P.sim.name  = "NOMINAL";
P.sim.notes = "Baseline ballistic tracking case";

P.truth.x0              = [232000; -2255.2; 88000; -397.6543];
P.truth.ballistic_coeff = 40000;
P.truth.q               = 1.0;

P.sensor.R_polar = diag([100^2, 0.017^2]);
P.sensor.pd      = 1.0;

P.kf.ballistic_coeff  = P.truth.ballistic_coeff;
P.ekf.ballistic_coeff = P.truth.ballistic_coeff;
P.ukf.ballistic_coeff = P.truth.ballistic_coeff;

P.init.state_bias = [500; 20; -500; -20];

end