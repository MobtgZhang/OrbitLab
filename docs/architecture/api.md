# API and Data Flow

`startup` adds the root, scientific functions, scenarios, and benchmarks to the path. `orbitlab` loads the selected numbered experiment directory for the duration of a run. Experiments pass computed states and figure descriptions to the export layer.

| Task | API |
| --- | --- |
| Model propagation and diagnostics | `simulate(system,options)`, `analyze_conservation(result)` |
| General first-order ODE | `propagate(@(t,y) f(t,y),y0,options)` |
| Separable dynamics | `propagate(rhs,y0,options,@(q) acceleration(q))` |
| Orbital elements and analytic propagation | `state_to_elements(r,v,gm)`, `elements_to_state(elements,gm)`, `kepler_universal(r,v,elapsed,gm)` |
| Boundary-value and circular transfers | `hohmann(r1,r2,gm)`, `lambert_solver(r1,r2,tof,gm,options)` |
| Periodic orbits | `lagrange_points(mu)`, `periodic_orbit(seed,period,mu,family)`, `orbit_manifolds(orbit,phases,offset,duration[,gates])` |
| Tests, benchmarks, and laboratories | `run_tests()`, `run_benchmarks(profile)`, `orbitlab(name,overrides)` |

`system.positions` and `system.velocities` are N-by-3. The internal column is `[reshape(q.',[],1);reshape(v.',[],1)]`, with each body's coordinates adjacent. `result.y` stores states in rows. `result.positions` and `result.velocities` are N-by-3-by-T. `result.q` and `result.v` are T-by-N-by-3. `result.time` and `result.t` contain the same sample times. The model identifiers are `twobody`, `nbody`, `cr3bp`, and `perturbed`.

Options include `integrator`, `dt`, `t_start`, `t_end`, `rtol`, `atol`, `max_step`, and `output_stride`. `events(t,y)` returns `[value,isterminal,direction]`, where direction follows the order of integration. Opposite signs at consecutive accepted step endpoints trigger cubic Hermite refinement. Use `max_step` to resolve multiple encounters over a short interval. Initial points on the section are skipped until a subsequent crossing. `collision_radius` is a shortcut for a terminal N-body event. Status is `success`, `terminated`, or `failed`, with the cause in `reason`.

A run directory contains `config.json`, provenance and status in `metadata.json`, numeric states and figure inputs in `states.mat`, and measured values in `metrics.csv` and `summary.md`. Callbacks in archived MAT data are serialized as expressions. Repeat a run with the recorded configuration and source data.

## Kepler State and Study Data

`kepler_universal(r,v,elapsed,gm)` takes one three-dimensional initial position and velocity. Elapsed times refer to that same state at zero and may include negative, zero, and positive entries. The returned position and velocity each have one row per requested time. The elements interface uses radians, accepts `p` in preference to `a`, and reports finite period and apoapsis only for closed orbits. See the [frame and singular-angle conventions](../mathematics/kepler.md#classical-elements-and-singular-angles).

The Kepler run's archive stores data in the `data` struct.

| Field | Contents |
| --- | --- |
| `sectors` | Boundary times and positions, equal-time polygon and analytic areas, and equal-angle analytic areas. `apsis_windows` contains perigee and apogee in that order, with mean and eccentric anomaly bounds, angular spans, radii, speeds, areas, and the Earth figure's unit conversion factors. |
| `orientation`, `element_roundtrips` | Inclined orbit, angular landmarks, test eccentricities and inclinations, Cartesian errors |
| `root_study` | Anomaly and eccentricity axes, signed residuals in radians, relative residual magnitudes, and sensitivity. Rows index eccentricity. |
| `period_study` | Semimajor axes, analytic and measured periods, fitted exponent and relative differences |
| `conic_elements`, `conic_reference` | Four atlas elements and independently evaluated position and velocity differences |
| `parabolic_limit` | Eccentricity gaps, sample times, maximum position and velocity differences. Columns are elliptic then hyperbolic. |
| `circle`, `verlet_metrics`, `verlet_phase_error` | Circular integration, original CSV columns, signed phase in radians at the saved times |

View definitions contain arrays, labels and optional rendering properties. The numeric arrays are suitable for independent analysis without running the plotting backend. A root map displays floored residual magnitudes while the archived residuals keep their signs and zeros.

## Integrator Study Data

In an Integrator Lab archive, `data.methods` fixes the method order. Columns of `data.error`, `data.cost`, `data.seconds` and `data.return_errors` follow that same order. Rows follow `data.intervals` and `data.step`. `data.fit_rows` selects the regression interval and `data.local_orders` contains the slopes between adjacent step sizes.

`data.budgets` stores fastest settings (`step`, `seconds`, `error`, `force_calls`) and least-force settings (`min_force_step`, `min_force_calls`) independently. A missing choice is `NaN`. The `stability` struct contains the normalized step grid, spectral radius and determinant by method, and the first growth boundary for each map. The `periapsis` struct uses a different grid for each method, with times measured from the exact periapsis and a separate `ode45` reference check. Every entry of `data.histories` contains the saved times, states, radius and phase errors, signed and absolute invariant changes, and integration statistics.

## N-Body Study Data

The N-Body archive includes baseline `simulate` results in `data.binary`, `data.solar`, `data.circular_reference`, `data.lunar`, `data.scattering` and `data.cluster`. `data.solar_tracks` contains one T-by-3 barycentric track per body in AU.

| Structure | Contents |
| --- | --- |
| `data.binary_check` | Analytic T-by-N-by-3 positions, center of mass, step sizes, position error, convergence order and conservation histories |
| `data.solar_check` | Parallel cell arrays of elapsed DE421 days, body names, heliocentric position residuals and refinement differences in km |
| `data.lunar_check` | Time in Julian years, relative positions in km, isolated analytical trajectory and vector errors on each run's own time grid |
| `data.encounter` | Closest distance, time, primary index and packed state. Per-launch outcome codes are 0 for other at horizon, 1 for collision and 2 for far and outbound. Headings are degrees or NaN. |
| `data.cluster_check` | Enclosed-mass radii in DU at 25%, 50%, 75% and 90%, virial and kinetic-to-potential ratios, refined and softened radii, and snapshot indices |
| `data.benchmark` | Runtime and force error indexed by size and method, tree error and cost indexed by size and opening ratio, and sampling diagnostics indexed by step and stride |

`data.scattering.event_kind` uses 1 for a collision and 2 for a local minimum. The standard archive writer sanitizes function handles from options. Saved view specifications can be exported again with `export_views`. [Figure guide](../../experiments/03_nbody/README.md)
## Chaos Study Data

The Chaos Lab stores normalized section coordinates and the corresponding runs under `data.return_study`. `crossings` has six state columns in CR3BP order. `owner` indexes the originating row of `seeds`, and `sections` stores each trajectory's event times and states. `poincare_section` appends an optional user event monitor after its own coordinate event, and returns only coordinate crossings in `section`. The propagation result keeps the entire event list, with index 1 reserved for the section.

`data.atlas_study.overview`, `zoom`, and `refined` use `escape_basin` grids indexed as `(v_x row, x column)`. Codes 0 through 6 represent the time horizon, first and second primary absorption, negative and nonnegative x exits, missing section state, and numerical failure. `time` stores first sampled event time or the run horizon and uses `NaN` for codes 5 and 6. `ftle` is defined on resolved stretching calculations that reach the time horizon. `jacobi_residual` is the peak absolute residual over active steps. `step` and `renormalization_interval` report the effective, evenly divided windows. `witness` gives the independently refined orbit pair when one was found.

## Lagrange Study Data

- `data.geometry` contains the three sampled potential windows (rows are y, columns are x), the five critical Jacobi values in L1–L5 order, and analytic and numerical Routh results. Columns of `neck_half_width` and `quadratic_half_width` refer to L1 and L2; rows share the positive Jacobi deficit axis.
- `data.halo`, `data.planar`, and each `data.family` member store `states` as N-by-6 rows and `stm` as N-by-36 rows; `reshape(orbit.stm(k,:),6,6)` reconstructs the derivative at sample `k`. `family_checks` aligns one-to-one with `family`. `halo_check` and `planar_check` also include catalog differences and independent state-only STM tests.
- `data.manifolds` stores `phase` as a fraction of the parent period and `t` as signed elapsed propagation time. `gate` is 1 or 2 for a detected first hit at `data.gates(gate)`, and 0 for no hit. `section_state` contains the terminal N=1 state row or is empty. `side` refers to the signed eigenvector offset and does not by itself identify a destination; eigenvector signs are arbitrary.
