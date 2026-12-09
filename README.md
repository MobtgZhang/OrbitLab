# OrbitLab

OrbitLab is a GNU Octave laboratory for computational orbital mechanics and celestial dynamics. Its ten experiments cover Keplerian motion, geometric integration, N-body gravity, chaos, Earth–Moon periodic orbits, transfers, perturbations, resonance, launch windows, and Mercury's relativistic perihelion advance.

[Scientific figures](gallery/figures/README.md) · [Animations](gallery/animations/README.md) · [Verification](docs/validation/verification.md)

## Quick Start

On Ubuntu 26.04 LTS, install Octave 11.1, GNU Make, and the headless graphics tools. FFmpeg is required for MP4 export.

```bash
sudo apt install octave make git gnuplot-nox ghostscript fonts-dejavu-core ffmpeg
make list
make test
make run LAB=kepler
make demos
make gallery
```

`make demos` computes all ten labs offline. `make figures` generates the static gallery locally, including the Earth–Moon escape atlas at `gallery/figures/chaos/escape.png`. `make gallery` also produces MP4 files. `make benchmarks` measures convergence, conservation, runtime at shared accuracy budgets, force error, and the effects of integration step and output stride. `make long-term` runs the 100- and 1,000-orbit benchmarks. Use `run_benchmarks('heavy')` for the 10,000-orbit tier.

```octave
startup;
sys = scenario_binary_star();
res = simulate(sys, struct('integrator','verlet','dt',0.01,'t_end',20*pi,'output_stride',10));
report = analyze_conservation(res);
plot_orbits(res);
```

```bash
octave-cli --quiet --eval "startup; orbitlab('missions', struct('plot',false));"
octave --no-gui --eval "startup; orbitlab('workbench'); waitfor(gcf());"
```

The optional Qt workbench accepts JSON configuration overrides, runs experiments, displays diagnostics, and exports PNG figures. Each experiment writes configuration, environment and source metadata, CSV metrics, MAT data, and selected exports to `results/<lab>/<run_id>/`. Computation and the bundled fixtures work offline using core Octave functions.

## Laboratories

| Laboratory | Measurements and outputs |
| --- | --- |
| [01 Kepler](experiments/01_kepler/README.md) | Conic geometry, equal-area sectors, orbital elements, hodographs, conditioning, measured periods, parabolic limit, Verlet phase error |
| [02 Integrators](experiments/02_integrators/README.md) | Eight methods, convergence, conservation, cost, oscillator stability, periapsis accuracy |
| [03 N-Body](experiments/03_nbody/README.md) | Drifting binary, DE421 residuals, lunar tides, scattering, cluster collapse, octree error and cost |
| [04 Chaos](experiments/04_chaos/README.md) | Figure-eight choreography, perturbation growth, QR spectrum, lunar return map, escape-boundary zoom and verified neighboring trajectories |
| [05 Lagrange](experiments/05_lagrange/README.md) | Hill neck opening, Routh transition, JPL Halo and Lyapunov orbits, Floquet growth, manifold sections and independent STM checks |
| [06 Transfer](experiments/06_transfer/README.md) | Hohmann, bi-elliptic, plane changes, multibranch Lambert |
| [07 Perturbations](experiments/07_perturbations/README.md) | J2, drag, third-body gravity, radiation pressure, ground tracks |
| [08 Resonance](experiments/08_resonance/README.md) | Critical angles, FFT, reduced Laplace model, asteroid scan |
| [09 Missions](experiments/09_missions/README.md) | Earth–Mars launch windows, C3, patched-conic cost, Pareto front |
| [10 Relativity](experiments/10_relativity/README.md) | Mercury 1PN apsidal advance and refinement |

- [First-run tutorial](docs/tutorials/first-run.md) · [Design specification](OrbitLab.md) · [Mathematical models](docs/mathematics/models.md) · [Kepler derivation](docs/mathematics/kepler.md) · [Time integration](docs/mathematics/integration.md) · [N-body dynamics](docs/mathematics/nbody.md) · [Chaos and return maps](docs/mathematics/chaos.md) · [CR3BP and Lagrange orbits](docs/mathematics/cr3bp.md) · [Numerical methods](docs/algorithms/methods.md) · [API](docs/architecture/api.md)
- [Transfers, perturbations, resonance, and 1PN](docs/mathematics/flight-dynamics.md) · [MIT license](LICENSE) · [Contributing](CONTRIBUTING.md) · [Citation](CITATION.cff)
