# Scientific Figures

Run `make figures` from the repository root to generate PNGs under `gallery/figures/<lab>/`. Exports are 3200 pixels wide; most are 2000 pixels tall, and dense plates use taller canvases so equal-scale orbit panels stay readable. Each local export writes a `run.json` that identifies the source run. `make run LAB=lagrange` generates the Earth–Moon equilibria, Halo family, Floquet and manifold figures in the corresponding run directory under `results/`.

| Laboratory directory | Selected figures |
| --- | --- |
| `kepler/` | Start with `areas.png` for the equal-time Earth-orbit comparison. The atlas also includes sector sampling, conics, spatial elements, hodographs, root maps, period scaling, the parabolic limit, and Verlet diagnostics. |
| `integrators/` | Compare order and rounding in `orders.png`, circular shape and phase in `orbital_drift.png`, accepted steps in `periapsis.png`, and the oscillator growth threshold in `stability.png`. The cost and error-budget views compare settings by force calls and runtime. |
| `nbody/` | [Thirteen figures](../../experiments/03_nbody/README.md#read-the-figures) on binary geometry, planetary motion, encounters, cluster collapse and force algorithms |
| `chaos/` | Figure-eight choreography, finite-time stretch and spectrum, high-resolution lunar section and escape atlas, refinement masks and adjacent terminal trajectories |
| `lagrange/` | L1 saddle and Hill neck opening, Routh transition, Halo family, Floquet spectrum, manifold sections, STM checks |
| `transfer/` | Hohmann, bi-elliptic and Lambert transfers |
| `perturbations/` | Nodal precession, drag decay and ground track |
| `resonance/` | Critical angles, spectra and asteroid perturbations |
| `missions/` | Launch-window map, Pareto front and heliocentric transfer |
| `relativity/` | Mercury's perihelia, theory and numerical refinement |

See the [laboratory index](../../README.md#laboratories) for methods and limitations.
