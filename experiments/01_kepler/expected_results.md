# Kepler Verification

| Check | Reference run | Acceptance |
| --- | ---: | ---: |
| Elliptic Kepler residual through `e = 0.9999` | `1.78e-15` | `< 1e-12` |
| Normalized circular quarter-orbit position error | `5.98e-16` | `< 1e-12` |
| Maximum relative energy change, 20-period Verlet | `4.00e-8` | `< 1e-6` for the default step |

`make test` also checks the near-degenerate element conversions by comparing reconstructed states and checks fixed-step RK4 against the unit circular trajectory. Use `demo_verlet.csv` for the separate position and invariant error histories.
