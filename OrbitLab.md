# OrbitLab Design Specification

**Computational Orbital Mechanics & Celestial Dynamics Laboratory**

OrbitLab brings equation-driven orbital modeling, independent numerical algorithms, offline validation, and reproducible scientific visualization to GNU Octave. The original project plan is retained in `.plans/OrbitLab.md`. The full mathematical and implementation references below describe this workspace.

## 1. Goals

Build ten executable experiments from foundational Kepler dynamics through long-term integration, multibody dynamics and chaos, Earth–Moon periodic orbit design, transfers, perturbations, resonance, patched-conic mission design, and relativistic motion. Record assumptions, sources, units, algorithms, verification, and limitations with each experiment. OrbitLab is a research and educational simulation environment.

## 2. Runtime

Use GNU Octave 11.1 and core Octave functions on Ubuntu 26.04 LTS. The CLI and headless batch runner use Make and Octave. Figure export uses gnuplot and Ghostscript. MP4 generation uses FFmpeg. The optional desktop workbench uses Qt. Data fetchers and fixture preparation are independent of the offline computational core.

## 3. Equations and Conventions

Use km/s engineering states, AU/Julian-year/solar-mass astronomical states, or explicitly normalized states. Each scenario records units, frame, epoch, and time scale where applicable. See [mathematical models](docs/mathematics/models.md) for two-body invariants, singular elements, CR3BP normalization, and perturbations.

## 4. Laboratory Scope

| Lab | Algorithms and experiments | Verification |
| --- | --- | --- |
| Kepler | Four conics, three Kepler laws, element conversions, Kepler root solving, universal variables | Analytic circle, conic round trips, root residuals |
| Integrators | Euler, symplectic Euler, RK2, RK4, Verlet, Leapfrog, Dormand–Prince, Yoshida4 | Convergence, reversibility, long-term conservation, cost |
| N-Body | Pairwise, vectorized, blocked, octree forces, collision detection, binary, lunar, terrestrial and outer planets, test particle, cluster | Circular binary, momentum, center of mass, direct-force cross-check |
| Chaos | Figure eight, Benettin FTLE, QR spectrum, directional Poincaré section, escape classes | Periodic closure, regular control, precision and grid sensitivity |
| Lagrange | Five equilibria, effective potential, Hill regions, planar and Halo orbits, STM, continuation, Floquet multipliers, stable and unstable branches | JPL catalog state and Jacobi constant, closure, finite-difference STM |
| Transfer | Hohmann, bi-elliptic, plane changes, rocket equation, zero- and multiple-revolution Lambert | Analytic burns and sampled endpoints, independent benchmark |
| Perturbations | J2, rotating exponential atmosphere, differential third-body gravity, solar radiation pressure, ground tracks | Secular nodal rate, unperturbed limit, drag work |
| Resonance | First-order 2:1 and 3:2 pendulum models, reduced Io–Europa–Ganymede Laplace phase, restricted asteroid scan | Bounded-angle versus circulation tests and sensitivity |
| Missions | Interpolated Earth and Mars states, launch-window mesh, C3, arrival v-infinity, ideal parking burns, Pareto ranking | Held-out ephemeris states and Lambert terminal residual |
| Relativity | Solar test-particle 1PN acceleration, Newtonian control, interpolated perihelia | Secular theory, observed apsides and tolerance refinement |

## 5. Architecture

### 5.1 Layers

Experiments construct initial values and model settings. The common propagator advances separable Hamiltonian systems or general first-order ODEs. Diagnostics consume state histories independently of plotting. CLI, figure, animation, and workbench layers use common experiment results.

### 5.2 Repository Layout

```text
OrbitLab/
├── OrbitLab.md
├── README.md
├── LICENSE
├── CITATION.cff
├── CHANGELOG.md
├── CONTRIBUTING.md
├── Makefile
├── startup.m
├── orbitlab.m
├── run_tests.m
├── run_benchmarks.m
├── src/
│   ├── core/
│   ├── dynamics/
│   ├── integrators/
│   ├── orbital/
│   ├── transfer/
│   ├── stability/
│   ├── chaos/
│   ├── analysis/
│   ├── visualization/
│   └── utils/
├── experiments/
│   ├── 01_kepler/
│   ├── 02_integrators/
│   ├── 03_nbody/
│   ├── 04_chaos/
│   ├── 05_lagrange/
│   ├── 06_transfer/
│   ├── 07_perturbations/
│   ├── 08_resonance/
│   ├── 09_missions/
│   └── 10_relativity/
├── scenarios/
├── data/
│   ├── ephemerides/
│   ├── periodic_orbits/
│   └── reference/
├── tests/
│   ├── unit/
│   ├── integration/
│   └── regression/
├── benchmarks/
│   ├── integrator_accuracy.m
│   ├── long_term_stability.m
│   ├── nbody_scaling.m
│   └── vectorization.m
├── docs/
│   ├── mathematics/
│   ├── algorithms/
│   ├── architecture/
│   ├── validation/
│   └── tutorials/
├── gallery/
│   ├── figures/
│   └── animations/
├── results/
├── tools/
└── .github/workflows/
    └── octave-ci.yml
```

## 6. Interfaces and Outputs

`simulate` accepts N-by-3 initial positions and velocities. `propagate` operates on first-order state columns, accepts terminal and nonterminal events, and separates integration steps from saved sampling. See the [public API](docs/architecture/api.md) for result shapes, status and event semantics.

## 7. Numerical Studies

Compare fitted order, force counts, and median propagation time at shared endpoint-error budgets. Use a unit-frequency oscillator to measure fixed-step amplification and an eccentric Kepler orbit to test periapsis accuracy against the analytic propagation and Octave's `ode45`. Report energy, angular momentum, and phase on long circular runs. Measure direct and approximate N-body forces using identical mass and position draws. Vary integration step and saved sampling stride independently and report how much trajectory data and peak invariant error each setting retains. See [numerical methods](docs/algorithms/methods.md).

## 8. Visualization

The scientific gallery contains independent figures and MP4 animations with labeled axes, units, frames, and physical time. Themes can be chosen per run. The Qt workbench selects labs, changes parameters, browses diagnostic views, and exports figures.

## 9. Verification

Use Octave BIST with a nonzero process exit upon failure. Check circular RK4 endpoint error below `1e-6`, ordinary elliptic roots below `1e-12`, element round trips below `1e-10`, fitted order within 0.3, Earth–Moon equilibrium residual below `1e-10`, and Halo and Lambert endpoint errors below `1e-7`. See the [verification record](docs/validation/verification.md).

## 10. Reproducibility and Sources

Runs use unique directories with machine-readable configuration and metadata, numeric arrays, metrics, and reports. Offline JPL fixtures retain source identifiers, request or extraction details, and SHA-256 checksums. The default mission fixture uses DE421 samples. A separate Horizons importer supports geometrical Sun-centered J2000 ecliptic states. See [references](data/reference/README.md).

## 11. Documentation and License

Each numbered experiment has a README, configuration, direct entry point, and verification notes. The MIT license covers OrbitLab code and original documentation. Upstream data keeps its source attribution and usage terms.

## 12. Acceptance Builds

`make test` runs short offline tests. `make demos` exercises every computation. `make gallery` reproduces the scientific figures and animations. `make benchmarks` and `make long-term` run cost and conservation studies. The 10,000-orbit tier is optional.

## 13. First Experiment

`make run LAB=kepler` reproduces a 20-orbit nondimensional circular Verlet propagation. Its independent exact reference is `[cos(t), sin(t)]`. See the [tutorial](docs/tutorials/first-run.md).

## 14. Model Boundaries

The default resonance scan uses a circular Jupiter orbit and a finite horizon. The Laplace example is a reduced phase model. Atlas labels are finite-time classifications. The Earth–Mars parking-orbit budgets use an ideal patched-conic model. The 1PN study measures the relativistic contribution in an isolated Sun–Mercury model.

## 15. References

The [data reference guide](data/reference/README.md), [algorithm notes](docs/algorithms/methods.md), and individual reports link to JPL sources and algorithm literature.
