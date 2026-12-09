# Numerical Methods

| Algorithm | Implementation |
| --- | --- |
| Fixed step | Euler, symplectic Euler, midpoint RK2, RK4, Velocity Verlet, drift-kick-drift Leapfrog, and Yoshida4. Fixed-step propagation divides the interval into equal steps. The three-stage Yoshida composition includes a negative substep. |
| Dormand–Prince | Seven stages produce a fifth-order advance and a fourth-order embedded error estimate. A component-scaled RMS defect drives rejection and step adjustment. The adjustment multiplier lies in `[0.1,5]`. |
| Kepler propagation | Elliptic mean anomaly is shifted to the principal interval. A bracketed universal-variable time equation produces Lagrange coefficients. Near zero, Stumpff functions are evaluated with a series. |
| N-body forces | Symmetric direct summation is quadratic. Full and blocked variants use broadcasting. An octree approximates a distant cell when its width is small relative to centroid distance. A cell containing the target is always opened. |
| Chaos | Benettin pairs are periodically rescaled after measuring their growth. Variational QR accumulates `log(abs(diag(R)))`. Escape atlas propagation batches active initial conditions. |
| Periodic orbits | Half-period shooting adjusts free initial coordinates and half-period. Its derivative combines STM columns and the flow at the terminal point. A full-period integration measures closure and Floquet multipliers. |
| Lambert | Universal `z` is bracketed by Stumpff singularities. For each multirevolution interval, the time minimum separates the two root branches. Lagrange coefficients recover endpoint velocities and independent propagation checks the terminal position. |
| Pareto | Flight time and parking-orbit impulse are compared together. A candidate is dominated when another has no larger objective and at least one smaller objective. Tied nondominated solutions are retained. |

The convergence fit uses the three finest samples of a log-log endpoint error study. Near-zero invariant baselines use absolute change or an explicit supplied scale. Log plots use machine epsilon for their display floor and CSV or MAT files retain the original values.

References include [Yoshida's symplectic composition](https://doi.org/10.1016/0375-9601(90)90092-3), [Dormand and Prince's embedded pair](https://doi.org/10.1016/0771-050X(80)90013-3), and the [Barnes–Hut tree](https://doi.org/10.1038/324446a0).
