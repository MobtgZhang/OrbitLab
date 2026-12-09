# Verification Record

The reference runs used Ubuntu 26.04.1 LTS and GNU Octave 11.1.0 on December 9, 2026. `make test` runs 30 offline checks across the unit, integration, and regression suites. `make demos` exercises all ten default computations. `make benchmarks` and `make long-term` cover accuracy, cost, force scaling, and 100- and 1,000-period integrations. The optional 10,000-period study is available as `run_benchmarks('heavy')`.

## Numerical Checks

| Check | Acceptance | Observed |
| --- | ---: | ---: |
| Circular RK4, one orbit, nominal step 0.01 TU | Position error `< 1e-6` DU | `1.52e-9` DU |
| Elliptic Kepler solver | Absolute residual `< 1e-12` | `1.78e-15` through `e = 0.9999` |
| Element conversion | Packed state error `< 1e-10` | Passes elliptic, circular, equatorial, parabolic, and hyperbolic cases |
| Eight integrator order fits | Within 0.3 of reference order | Largest discrepancy `0.0182` |
| Eccentricity 0.95 periapsis passage | Octave `ode45` position within `1e-10` DU of Kepler reference | `3.05e-13` DU across solver output times |
| Direct versus vectorized N-body force | Agreement within suite tolerance | `3.00e-16` relative Frobenius difference in the default lab |
| N-body output stride at fixed step | Same force count and terminal state across strides | Identical across all nine step and stride settings when grouped by step |
| Earth–Moon equilibrium gradient | Norm `< 1e-10` | `2.00e-15` |
| Northern L1 Halo | State closure `< 1e-7` | `1.16e-14` |
| Default Earth–Mars Lambert grid | Maximum relative endpoint error `< 1e-7` | `1.70e-13` across 572 solutions |
| Earth interpolation at DE421 midpoints | Position `< 30 km`, velocity `< 2e-4 km/s` | `23.91 km`, `1.35e-5 km/s` |
| Mars interpolation at DE421 midpoints | Position `< 30 km`, velocity `< 2e-4 km/s` | `2.22 km`, `8.22e-8 km/s` |
| Three-day J2 nodal-rate fit | Relative difference `< 1%` | `0.233%` |
| Refined 1PN perihelion advance | Within `0.02 arcsec/century` of 42.98 | `42.98045 arcsec/Julian century` |

The [laboratory index](../../README.md#laboratories) links to per-experiment measurements, tolerances, and modeling limits. The 100- and 1,000-orbit energy histories are summarized in the [integrator verification](../../experiments/02_integrators/expected_results.md). Differences in timing and floating-point rounding are expected across machines.

## Workflow Checks

- PNG, SVG, PDF, CSV, and MAT exports are exercised by the integration suite. A deliberately failing BIST returned a nonzero Make exit status. `make gallery` generates 60 PNG figures and 10 MP4 animations. The Qt workbench has a local virtual-display smoke test for selecting a lab, running it, and exporting a figure.
- The Earth–Moon periodic-orbit catalog files and DE421 samples match their recorded SHA-256 digests. A mocked Horizons response passed the download, checksum, and vector import checks, and incomplete responses were rejected. Live Horizons requests timed out during verification. The default mission experiment uses the [bundled samples](../../data/reference/README.md).
- The [GitHub Actions workflow](../../.github/workflows/octave-ci.yml) specifies an Ubuntu 26.04 container with the offline test and demo commands. The reference verification was executed locally and the hosted workflow has yet to be observed.
