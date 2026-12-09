# Kepler Verification

These are default-run observations on GNU Octave on December 9, 2026. The acceptance column gives reproducibility tolerances. The raw values are available in the run's `metrics.csv` and `states.mat`.

| Check | Reference run | Acceptance |
| --- | ---: | ---: |
| Maximum absolute elliptic clock residual, $e\leq1-10^{-8}$ | `1.33e-15 rad` | `< 1e-12 rad` |
| Maximum relative clock residual, $M\in[10^{-13},\pi]$ | `1.99e-15` | `< 1e-12` |
| Maximum $dE/dM$ over the same grid | `9.95e7` | Conditioning measurement |
| Equal-time area, exact expression | `5.55e-16` relative | `< 1e-12` |
| Equal-time area, 128-point arc polygons | `4.47e-5` relative | `< 1e-3` at default geometry |
| Earth-orbit windows at perigee and apogee | `81.956 min` and `1.70327e8 km²` each | Analytic areas agree within `1e-12` in normalized units |
| Cross-product areal rates across the four conics | `1.33e-15` relative | `< 1e-12` |
| Circular quarter-orbit geometric error | `4.58e-16` normalized | `< 1e-12` |
| RK45 period return | `2.94e-11` maximum relative error | `< 1e-8` |
| Measured log-log period slope | `1.500000` | Within `1e-8` of `1.5` |
| Universal versus branch-specific conic position and velocity | `6.44e-15 DU`, `2.31e-15 DU/TU` | Both `< 1e-11` |
| Element round-trip position and velocity | `2.00e-16 DU`, `4.04e-16 DU/TU` | Both `< 1e-10` |
| Parabolic limit, elliptic and hyperbolic position slopes | `1.0001`, `0.9999` | Within `0.01` of `1` |
| Maximum relative energy change, 20-period Verlet | `4.00e-8` | `< 1e-6` at default step |
| Signed final phase, 20-period Verlet | `-0.01675 rad` | Phase measurement at default step |

The conic clock cross-check covers the circle, two ellipses, the parabola and a hyperbola, each at 49 times on `[-4,4]` TU. The element study reconstructs Cartesian states for circular, prograde and retrograde equatorial, nearly parabolic, parabolic and hyperbolic cases. The parabolic limit fit uses 13 eccentricity gaps from `1e-8` to `1e-2` and the maximum separation over times `[-4,-1,1,4]` TU.

`make test` additionally checks signed tiny mean anomalies against a series evaluation, a high-eccentricity area case, export formats, data schemas and the circular RK4 reference. Reducing `dt` while holding the duration fixed gives a separate check on the Verlet phase error. See the [step-refinement exercise](../../docs/tutorials/first-run.md#refine-the-circular-control).
