# Scientific Figures

Run `make figures` from the repository root to generate the PNG files under `gallery/figures/<lab>/`. Each local export writes a `run.json` that identifies the source run. `make run LAB=lagrange` generates the Earth–Moon equilibria, Halo family, Floquet and manifold figures in the corresponding run directory under `results/`.

| Laboratory directory | Selected figures |
| --- | --- |
| `kepler/` | Four conics, areal velocity, orbital elements, circular-orbit errors |
| `integrators/` | Convergence, orbital drift, conservation, cost, reversibility, oscillator stability and periapsis error |
| `nbody/` | Solar system, conservation, octree forces, scattering, cluster and sampling sensitivity |
| `chaos/` | Figure eight, FTLE, Poincaré section and escape basin |
| `lagrange/` | Hill regions, equilibria, Halo family and manifolds |
| `transfer/` | Hohmann, bi-elliptic and Lambert transfers |
| `perturbations/` | Nodal precession, drag decay and ground track |
| `resonance/` | Critical angles, spectra and asteroid perturbations |
| `missions/` | Launch-window map, Pareto front and heliocentric transfer |
| `relativity/` | Mercury's perihelia, theory and numerical refinement |

See the [laboratory index](../../README.md#laboratories) for methods and limitations.
