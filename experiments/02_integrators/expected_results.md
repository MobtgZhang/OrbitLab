# Integrator Verification

| Method | Expected order | Measured order | Peak relative energy change at 100 / 1,000 periods |
| --- | ---: | ---: | ---: |
| Euler | 1 | 0.992 | `8.33e-1` / `9.30e-1` |
| Symplectic Euler | 1 | 1.000 | `2.50e-3` / `2.50e-3` |
| Explicit midpoint RK2 | 2 | 2.018 | `9.40e-3` / `7.38e-2` |
| Classical RK4 | 4 | 4.010 | `5.46e-6` / `5.46e-5` |
| Velocity Verlet | 2 | 2.000 | `1.56e-6` / `1.56e-6` |
| Leapfrog | 2 | 2.000 | `3.89e-7` / `3.89e-7` |
| Dormand–Prince | 5 | 4.999 | `2.18e-7` / `2.18e-6` |
| Yoshida4 | 4 | 4.000 | `4.14e-11` / `4.15e-11` |

`make test` requires the order fit to be within 0.3 and forward–reverse mismatch below `1e-12` for the three symmetric splitting methods. The two long runs use nominal fixed step 0.05 TU and the adaptive controller for Dormand–Prince. The published energy comparison uses each method's sampled history. Phase, angular momentum, evaluation counts, and matched-budget runtimes are saved separately.

For the `1e-6` DU endpoint budget, a passing sample was found for RK4, Dormand–Prince, and Yoshida4. RK4 passed using 96 force evaluations. The fastest sampled setting per method can vary with the timing environment. In the oscillator sweep, the RK4 growth boundary lies between 2.82 and 2.83 in dimensionless step size. Verlet and Leapfrog reach spectral radius one at step size 2 and show exponential growth above it. The independent `ode45` periapsis run agrees with the Kepler position reference to `3.05e-13` DU across its output times.
