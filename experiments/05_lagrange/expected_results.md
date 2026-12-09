# Lagrange Verification

| Check | Reference run | Acceptance |
| --- | ---: | ---: |
| Norm of equilibrium residual | `2.00e-15` | `< 1e-10` |
| Northern L1 Halo state closure | `1.16e-14` | `< 1e-7` |
| Planar L1 Lyapunov state closure | `8.63e-13` | `< 1e-7` |
| Halo Jacobi drift | `2.66e-15` | Small relative to the catalog comparison tolerance |

The regression suite checks the Halo period against the JPL sample, the Jacobi value to `1e-8`, and an independent perturbed trajectory against the STM to `2e-11`. The triangular points are spectrally stable at the default Earth–Moon mass ratio. The ideal critical mass ratio is `0.0385208965`.
