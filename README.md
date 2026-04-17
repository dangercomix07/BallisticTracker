# BallisticTracker

MATLAB/Simulink project for tracking a ballistic re-entry target with a radar using nonlinear state estimation. 

### Baseline Implementation

Unscented Kalman Filter (UKF)

## Structure

- `BallisticTracker.slx` — main Simulink model
- `scripts/init_params.m` — default parameter struct
- `scripts/validate_params.m` — finalize + validate params
- `scripts/setup_path.m` — add repo folders to MATLAB path
- `scripts/run_scenario.m` — run a single scenario
- `scripts/run_monte_carlo.m` — run Monte Carlo analysis
- `scenarios/nominal_scenario.m` — nominal baseline case
- `results/` — saved plots

## Run

Single run:

```matlab
run_scenario(@nominal_scenario);
```

Monte Carlo:

```matlab
MC = run_monte_carlo(@nominal_scenario, 100);
```

## Logged outputs

A run returns a `SimulationOutput` with fields such as:

- `state` — estimated state history (N x 4)
- `truth_state` — true state history (N x 4)
- `covariance` — state covariance history (4 x 4 x N)
- `innovation` — innovation history (N x 2)
- `meas` — measurement history (N x 2)

## Results

Monte Carlo summary over 100 successful runs

- x position: mean RMSE = 250.826, std = 65.263
- x velocity: mean RMSE = 10.079, std = 2.229
- h position: mean RMSE = 555.599, std = 152.139
- h velocity: mean RMSE = 13.740, std = 2.870

- ANEES mean = 2.951, std = 0.881
- Fraction outside NEES bounds: mean = 0.109, std = 0.083