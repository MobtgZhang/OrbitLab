# Integrator Verification

These Octave measurements use the circular and eccentric initial states specified in the [experiment guide](README.md). The equations and observable definitions are in the [mathematical chapter](../../docs/mathematics/integration.md).

## Convergence, Work, and Stability

The fixed-time test uses six grids and fits the endpoint position errors at 48, 96 and 192 steps. The fifth-order Dormand–Prince formula runs on the same grid as the other maps. At the finest grids its error reaches the floating-point and reference floor. The adjacent-grid estimate then loses its interpretation as an order of truncation error.

| Method | Expected order | Measured order | Fewest calls for $10^{-6}$ DU | First oscillator growth boundary $h\omega$ |
| --- | ---: | ---: | ---: | ---: |
| Euler | 1 | 0.9916 | — | 0 |
| Symplectic Euler | 1 | 1.0002 | — | 2 |
| Explicit midpoint RK2 | 2 | 2.0182 | 768 | 0 |
| Classical RK4 | 4 | 4.0097 | 96 | $\sqrt{8}$ |
| Velocity Verlet | 2 | 2.0001 | 1,536 | 2 |
| Leapfrog | 2 | 1.9999 | 768 | 2 |
| Dormand–Prince | 5 | 5.0226 | 168 | 0.997189 |
| Yoshida 4 | 4 | 3.9996 | 288 | 1.573402 |

An em dash indicates that no sampled setting reaches the stated budget. The fewest-call results count this implementation's actual evaluations, including all seven Dormand–Prince stages per trial. Fastest settings depend on the timing environment. The regression suite checks that the fitted orders are within 0.3 of theory, the grid and stage counts agree, and the three symmetric splitting methods return within `1e-12` of the initial state on the reversal test. At $h\omega=2$, the Verlet amplification matrix has a double eigenvalue $-1$ and admits linearly growing iterates. The unit spectral radius at the boundary is insufficient for bounded motion.

## Circular Runs at 100 and 1,000 Periods

Read each cell as `100 / 1,000 periods`. The fixed-step ceiling is $0.05$ TU. Dormand–Prince uses adaptive control with relative and absolute tolerances `1e-9` and `1e-11`. The invariant peaks are measured over saved samples, with sample spacing bounded by $0.25$ TU. The phase is signed and unwrapped. A negative value is an angular lag, and a positive value is an angular lead.

| Method | Peak relative energy change | Peak relative $L_z$ change | Final phase error [rad] | Force calls |
| --- | ---: | ---: | ---: | ---: |
| Euler | `8.326e-1 / 9.301e-1` | `1.361 / 2.380` | `-5.471e2 / -6.032e3` | `12,567 / 125,664` |
| Symplectic Euler | `2.501e-3 / 2.502e-3` | `1.155e-14 / 1.732e-14` | `-1.100 / -11.09` | `12,567 / 125,664` |
| Explicit midpoint RK2 | `9.402e-3 / 7.379e-2` | `4.733e-3 / 3.907e-2` | `-5.363 / -3.813e2` | `25,134 / 251,328` |
| Classical RK4 | `5.456e-6 / 5.458e-5` | `2.728e-6 / 2.729e-5` | `2.661e-3 / 2.581e-1` | `50,268 / 502,656` |
| Velocity Verlet | `1.556e-6 / 1.557e-6` | `4.996e-15 / 2.143e-14` | `-5.230e-1 / -5.231` | `25,134 / 251,328` |
| Leapfrog | `3.892e-7 / 3.893e-7` | `1.465e-14 / 2.576e-14` | `-5.227e-1 / -5.227` | `12,567 / 125,664` |
| Dormand–Prince | `2.181e-7 / 2.181e-6` | `1.090e-7 / 1.090e-6` | `-1.020e-4 / -1.027e-2` | `82,502 / 825,237` |
| Yoshida 4 | `4.144e-11 / 4.146e-11` | `9.326e-15 / 5.784e-14` | `3.638e-3 / 3.639e-2` | `75,402 / 753,984` |

Verlet's sampled energy envelope stays near $1.56\times10^{-6}$ while its accumulated lag grows by a factor of ten. Dormand–Prince gives the smallest terminal phase error in these runs. Yoshida gives the smallest sampled energy change. The two diagnostics answer different questions about the same trajectory. The optional 10,000-period configuration is `run_benchmarks('heavy')`.

## High-Eccentricity Periapsis

The integration spans $[-0.9,0.9]$ TU relative to the exact periapsis. The figure shows $[-0.48,0.48]$ TU around the passage. At $e=0.95$ and $a=1$ DU the local timescale $r_p/v_p$ is approximately $0.0080$ TU. The fixed step is $0.15$ TU. The table compares each method's sampled positions with the analytic reference at those same output times over the entire integration.

| Method | Maximum position error [DU] |
| --- | ---: |
| Classical RK4 | `3.519` |
| Velocity Verlet | `8.562` |
| Yoshida 4 | `18.44` |
| Dormand–Prince | `3.643e-10` |
| Octave `ode45` | `1.972e-12` |

Dormand–Prince accepted 320 steps and rejected two trials, using 2,254 force evaluations. Its shortest accepted step was $1.621\times10^{-4}$ TU near closest approach. The regression suite requires agreement within `1e-8` DU for the local implementation and `1e-10` DU for Octave `ode45`.
