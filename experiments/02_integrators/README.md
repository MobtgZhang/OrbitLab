# Integrator Lab

Eight time-stepping maps advance the same Kepler orbit. The experiment measures how refinement improves endpoint accuracy, how much work reaches a given error budget, and how numerical orbits retain their shape and timing across many revolutions. A separate oscillator and a close periapsis passage probe stability and resolution.

## Model and Methods

In normalized units the relative position satisfies $\ddot q=-q/\|q\|^3$. The circular control starts at $(1,0,0)$ with velocity $(0,1,0)$ and has exact radius 1 and angular frequency 1. Its specific energy is $H=\|v\|^2/2-1/\|q\|$ and its angular momentum is $q\times v$. A central force conserves both. The eccentric cases use exact Kepler propagation as the position reference.

| Method | Order | Force calls per macrostep |
| --- | ---: | ---: |
| Euler | 1 | 1 |
| Symplectic Euler | 1 | 1 |
| Explicit midpoint RK2 | 2 | 2 |
| Classical RK4 | 4 | 4 |
| Velocity Verlet | 2 | 2 |
| Drift-kick-drift Leapfrog | 2 | 1 |
| Dormand–Prince | 5 with embedded 4 | 7 per trial |
| Yoshida 4 | 4 | 6 |

Splitting methods apply exact drifts and kicks. Their compositions preserve the canonical two-form. Palindromic splittings recover the initial state to roundoff when advanced backward on the same grid. Dormand–Prince combines shared stages into two formulas. The scaled difference drives the adaptive step controller. See the [derivation of the maps and diagnostics](../../docs/mathematics/integration.md).

## Reproduce the Atlas

Run from the repository root.

```octave
startup
short = orbitlab('integrators', struct('formats', {{'png', 'svg', 'pdf'}}));
century = orbitlab('integrators', struct('periods', 100, 'dt', 0.05));
millennium = orbitlab('integrators', struct('periods', 1000, 'dt', 0.05));
```

`make run LAB=integrators` runs the default 20-period circular comparison with nominal fixed step 0.045 TU. `make long-term` runs the 100- and 1,000-period configurations and the N-body benchmark. The opt-in `run_benchmarks('heavy')` also integrates 10,000 periods. The circular runs cap steps at 0.25 TU. Their RK45 run uses the adaptive controller with relative and absolute tolerances of `1e-9` and `1e-11`. Set `plot=false` for a data-only run or `theme='dark'` for a dark canvas. PNG exports are 3200 px wide. All figures are saved under the timestamped run's `figures/` directory.

| Figure | What to compare |
| --- | --- |
| `orders` | The eccentric orbit uses $e=0.6$, $r_p=1$ DU and $T=1.1$ TU. Compare the six grid sizes and the adjacent-grid slopes. The three interior grids $N=48,96,192$ define the fitted order shown in the key. The RK45 fixed-grid test uses its fifth-order update. |
| `cost` | The same endpoint errors against force evaluations and median time from three trials. The dashed fronts are the nondominated measured settings on each cost axis. |
| `error_budget` | Fewest calls and shortest time that achieve each of $10^{-2},10^{-4},10^{-6}$ DU. A missing point means no sampled step passed the budget. |
| `orbital_drift` | The equal-scale trajectories show the shape change of Euler and midpoint relative to the exact circle. The phase panel shows the smaller angle errors of RK4, Verlet and Yoshida over the same interval. End markers use a common time of four reference periods or the end of a shorter run. |
| `energy`, `momentum`, `phase` | Sampled relative invariant changes and signed unwrapped phase. The phase panels use separate vertical scales to keep the smaller errors visible. |
| `time_reversal` | State mismatch after $N$ positive steps and $N$ negative steps of the same magnitude. |
| `stability` | Oscillator amplification around the neutral line $\rho=1$ and sampled Verlet phase portraits on either side of $h\omega=2$. Large growth values above the displayed range remain in the archive. |
| `periapsis` | For $a=1$ DU and $e=0.95$, compare accepted locations, step sizes and residuals around closest approach. Dashed chords connect the fixed-step samples and leave the local viewport after the passage. The amber point marks the force center. A 0.15 TU fixed step spans about 19 local passage times. Dormand–Prince adapts with `rtol=1e-10` and `atol=1e-12`. |

The archive defines the reference exactly. `states.mat` contains `data.error`, `data.return_errors`, `data.fit_rows`, `data.budgets`, `data.stability`, `data.periapsis` and each method's `data.histories`. Budget arrays retain the fastest and fewest-call choices separately. The logarithmic plots clip zero and positive errors below machine epsilon to the display floor. Stored values are unchanged. Numerical quantities and regression tolerances are in the [verification record](expected_results.md).

## Reading the Results

Phase grows even when a position trace is visually indistinguishable from the exact orbit. Look at `orbital_drift` before interpreting the long-run energy curves. A method that preserves angular momentum to roundoff can still lead or lag the exact orbit. Conversely, high short-run order does not establish bounded long-run invariant error. The cost ordering also depends on the force implementation, the hardware, the chosen accuracy, and whether the method can take adaptive steps. The run near periapsis deliberately uses an under-resolved fixed step. A split method can retain its symplectic structure through that run while giving a poor trajectory.

See the [mathematical chapter](../../docs/mathematics/integration.md), the [Kepler reference derivation](../../docs/mathematics/kepler.md), and the original papers by [Yoshida](https://doi.org/10.1016/0375-9601(90)90092-3) and [Dormand and Prince](https://doi.org/10.1016/0771-050X(80)90013-3).
