# API and Data Flow

`startup` adds the root, scientific functions, scenarios, and benchmarks to the path. `orbitlab` loads the selected numbered experiment directory for the duration of a run. Experiments pass computed states and figure descriptions to the export layer.

| Task | API |
| --- | --- |
| Model propagation and diagnostics | `simulate(system,options)`, `analyze_conservation(result)` |
| General first-order ODE | `propagate(@(t,y) f(t,y),y0,options)` |
| Separable dynamics | `propagate(rhs,y0,options,@(q) acceleration(q))` |
| Orbital elements and analytic propagation | `state_to_elements(r,v,gm)`, `elements_to_state(elements,gm)`, `kepler_universal(r,v,elapsed,gm)` |
| Boundary-value and circular transfers | `hohmann(r1,r2,gm)`, `lambert_solver(r1,r2,tof,gm,options)` |
| Periodic orbits | `lagrange_points(mu)`, `periodic_orbit(seed,period,mu,family)`, `orbit_manifolds(orbit,phases,offset,duration)` |
| Tests, benchmarks, and laboratories | `run_tests()`, `run_benchmarks(profile)`, `orbitlab(name,overrides)` |

`system.positions` and `system.velocities` are N-by-3. The internal column is `[reshape(q.',[],1);reshape(v.',[],1)]`, with each body's coordinates adjacent. `result.y` stores states in rows. `result.positions` and `result.velocities` are N-by-3-by-T. `result.q` and `result.v` are T-by-N-by-3. `result.time` and `result.t` contain the same sample times. The model identifiers are `twobody`, `nbody`, `cr3bp`, and `perturbed`.

Options include `integrator`, `dt`, `t_start`, `t_end`, `rtol`, `atol`, `max_step`, and `output_stride`. `events(t,y)` returns `[value,isterminal,direction]`, where direction follows the order of integration. Opposite signs at consecutive accepted step endpoints trigger cubic Hermite refinement. Use `max_step` to resolve multiple encounters over a short interval. Initial points on the section are skipped until a subsequent crossing. `collision_radius` is a shortcut for a terminal N-body event. Status is `success`, `terminated`, or `failed`, with the cause in `reason`.

A run directory contains `config.json`, provenance and status in `metadata.json`, numeric states and figure inputs in `states.mat`, and measured values in `metrics.csv` and `summary.md`. Callbacks in archived MAT data are serialized as expressions. Repeat a run with the recorded configuration and source data.
