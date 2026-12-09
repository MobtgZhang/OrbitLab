# Verification Record

The reference runs used Ubuntu 26.04.1 LTS and GNU Octave 11.1.0 on December 9, 2026. `make test` runs 35 offline checks across the unit, integration, and regression suites. `make demos` exercises all ten default computations. `make benchmarks` and `make long-term` cover accuracy, cost, force scaling, and 100- and 1,000-period integrations. The optional 10,000-period study is available as `run_benchmarks('heavy')`.

## Numerical Checks

| Check | Acceptance | Observed |
| --- | ---: | ---: |
| Circular RK4, one orbit, nominal step 0.01 TU | Position error `< 1e-6` DU | `1.52e-9` DU |
| Elliptic Kepler solver | Absolute and relative residuals `< 1e-12` on the atlas grid | `1.33e-15` absolute and `1.99e-15` relative through `e = 1 - 1e-8` |
| Equal-time Kepler sectors | Analytic area relative difference `< 1e-12` and polygon relative difference `< 1e-3` at default settings | `5.55e-16` and `4.47e-5` |
| Kepler period scaling | Maximum relative return-time error `< 1e-8` and fitted slope within `1e-8` of `1.5` | `2.94e-11`, slope `1.500000` |
| Kepler conic clocks | Universal versus branch-specific state differences `< 1e-11` | `6.44e-15` DU and `2.31e-15` DU/TU |
| Element conversion | Packed state error `< 1e-10` | Passes elliptic, circular, equatorial, parabolic, and hyperbolic cases |
| Eight integrator order fits | Within 0.3 of reference order | Largest discrepancy `0.0182` |
| Eccentricity 0.95 periapsis passage | Dormand–Prince and Octave `ode45` positions within `1e-8` and `1e-10` DU of Kepler reference | `3.643e-10` and `1.972e-12` DU across each solver's output times |
| Tilted and boosted binary | Verlet order within 0.02 of two and center-of-mass error `< 1e-12` DU | Order `1.99768` and peak center-of-mass error `5.51e-15` DU |
| Direct versus vectorized and blocked N-body force | Relative Frobenius difference `< 1e-14` | `4.10e-16` for both methods in the default lab |
| Earth and Mars at DE421 dates through day 96 | Heliocentric residual exceeds the change under integration refinement | Up to `7.309 km` versus `0.000498 km` |
| Isolated Earth–Moon pair versus Kepler propagation | Position difference `< 0.02` km | `0.00503 km` over one quarter year |
| Massless encounter | Closest distance agrees across refinements within `1e-7` DU and rotating energy change `< 1e-7` | `2.35e-10` DU and `6.20e-10` DU²/TU² |
| N-body output stride at fixed step | Same force count and terminal state across strides | Identical across all nine step and stride settings when grouped by step |
| Figure-eight choreography | Packed closure and positional time-shift residual `< 1e-6` | `7.55e-8` and `3.41e-8` DU for the positional residual |
| CR3BP variational QR | Absolute terminal sum of rates `< 1e-7/TU` | `6.80e-12/TU` |
| Earth–Moon equilibrium gradient | Norm `< 1e-10` | `2.00e-15` |
| Northern L1 Halo | State closure `< 1e-7` | `1.16e-14` |
| Default Earth–Mars Lambert grid | Maximum relative endpoint error `< 1e-7` | `1.70e-13` across 572 solutions |
| Earth interpolation at DE421 midpoints | Position `< 30 km`, velocity `< 2e-4 km/s` | `23.91 km`, `1.35e-5 km/s` |
| Mars interpolation at DE421 midpoints | Position `< 30 km`, velocity `< 2e-4 km/s` | `2.22 km`, `8.22e-8 km/s` |
| Three-day J2 nodal-rate fit | Relative difference `< 1%` | `0.233%` |
| Refined 1PN perihelion advance | Within `0.02 arcsec/century` of 42.98 | `42.98045 arcsec/Julian century` |

The [laboratory index](../../README.md#laboratories) links to per-experiment measurements and tolerances. The [integrator verification](../../experiments/02_integrators/expected_results.md) reports the 100- and 1,000-period energy and angular momentum peaks, the terminal phase errors and force counts. The fixed-grid benchmark verifies that every method uses the same timestamps and checks its counted stages. Differences in timing and floating-point rounding are expected across machines.

The [N-body verification](../../experiments/03_nbody/expected_results.md) records the default encounter scan, cluster collapse and exact-force and octree comparisons. The scalar virial uses the softened forces. The isolated lunar comparison and the DE421 refinement use independent error measures.

The [Chaos verification](../../experiments/04_chaos/expected_results.md) records section conservation, stretching-window sensitivity, matched-step and sampled-grid agreements, and terminal event checks for the selected neighboring states. The horizon diagnostic counts observed terminal events in the second half of the run while keeping the integration schedule fixed.

The [Lagrange verification](../../experiments/05_lagrange/expected_results.md) separates equilibrium-force residuals, closed-orbit errors, and instability. Compare the Routh spectrum to the characteristic roots, the neck widths to a local saddle expansion, and the STM to independently propagated initial-condition differences. The symplectic and reciprocal-pair checks use the rotating-velocity form. The JPL comparison checks reference orbits, not ephemeris truth or the newly continued family.

## Independent References and Refinement

The Kepler checks use exact coordinate formulas for the circular orbit and separate anomaly clocks for the general conics. The third-law check evaluates a continuously interpolated section return in a numerical integration. The area experiment compares both polygon wedges and the exact ellipse integral, whose errors probe arc discretization and inversion, respectively. The [Kepler verification record](../../experiments/01_kepler/expected_results.md) gives the grids, measured errors and tolerances.

Global position, invariant drift and phase are distinct diagnostics. Use a fixed final time and successively smaller step ceilings for a convergence study. For an event-driven measurement, compare the event times after changing both tolerances and the step ceiling because interpolation contributes additional error. Floating-point plateaus should be excluded from order fits.

## Workflow Checks

- PNG, SVG, PDF, CSV, and MAT exports are exercised by the integration suite. The Kepler PNG test reads the decoded image to check its 3200 × 2000 dimensions and dark canvas color. A deliberately failing BIST returned a nonzero Make exit status. `make gallery` produces static figures and an MP4 for each laboratory. The Qt workbench has a local virtual-display smoke test for selecting a lab, running it, and exporting a figure.
- The Earth–Moon periodic-orbit catalog files and DE421 samples match their recorded SHA-256 digests. A mocked Horizons response passed the download, checksum, and vector import checks, and incomplete responses were rejected. Live Horizons requests timed out during verification. The default mission experiment uses the [bundled samples](../../data/reference/README.md).
- The [GitHub Actions workflow](../../.github/workflows/octave-ci.yml) specifies an Ubuntu 26.04 container with the offline test and demo commands. The reference verification was executed locally and the hosted workflow has yet to be observed.
