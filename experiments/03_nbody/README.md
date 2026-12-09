# N-Body Lab

How do gravitating bodies exchange energy and momentum, and how can we tell physical effects from integration and force errors? The lab uses analytical controls, DE421 states, a massless particle in a rotating binary, and a softened star cluster. [Mathematical derivations](../../docs/mathematics/nbody.md) · [Measured results](expected_results.md)

## Reproduce

```bash
make run LAB=nbody
octave-cli --quiet --eval "startup; orbitlab('nbody',struct('theme','dark','formats',{{'png','svg','pdf'}},'animate',true));"
```

Each run writes configuration, source metadata, metrics, states and figures to `results/nbody/<run_id>/`. PNG exports are 3200 px wide, and SVG and PDF retain vector geometry. The static binary and lunar views use equal-scale orthographic screen coordinates. Their Qt workbench counterparts retain all three physical coordinates. The optional FFmpeg animation shows the inner Solar System in the barycentric Ecliptic J2000 frame.

| Setting | Default | Role |
| --- | --- | --- |
| `years` | 3 | Solar System propagation duration in Julian years |
| `seed` | 2026 | Twister seed for the cluster and benchmark clouds |
| `cluster_bodies` | 96 | Equal-mass cluster particles |
| `encounter_samples` | 61 | Launch heights uniformly spaced over −1.5 to +1.5 DU |
| `sizes` | `[32,64,128,256]` | Number of bodies in each force benchmark cloud |
| `repeats` | 3 | Benchmark timing repetitions |

## Read the figures

| Figure | What to look for |
| --- | --- |
| `binary` | Chords join simultaneous stellar positions, with a dot at each drifting midpoint. The face-on center-of-mass view shows the shared circle and labels the stars at opposite ends of a diameter. |
| `conservation` | Compare the binary position error against a slope-two guide. Separate vertical scales resolve the periodic energy error and the near-roundoff momentum and center-of-mass deviations. |
| `solar` | Both Sun-centered maps preserve spatial scale within each panel. Hollow circles mark the epoch and filled squares mark the final state. The outer dashed circles use radii from the simplified model. |
| `ephemeris` | Compare heliocentric vector residuals at cached DE421 dates with the changes from tightening the integration at those same dates. |
| `lunar` | The spokes join Earth's center to sampled lunar positions. The two time plots compare Earth–Moon range and the vector differences from the isolated analytical Kepler solution. |
| `scattering` | Follow the incoming path to the closest-approach marker. In primary-centered coordinates, the separation vector meets the local relative tangent at a right angle. The shaded disk marks the collision threshold. |
| `exchange` | The particle's inertial energy change overlays its angular momentum change times binary frequency. Their difference measures the rotating integral error. |
| `impact_scan` | Launch height selects closest approach, collisions, and headings at the time horizon. |
| `cluster` | Common-scale snapshots use gold for bodies inside the three-dimensional half-mass sphere. The dashed rim shows its projection. Gold markers on the 50% radius curve identify the three snapshot times. |
| `softening` | Compare half-mass radii and absolute differences from the baseline for a halved step and doubled force softening. |
| `scaling` | Four force algorithms share configurations. The storage estimates cover temporary numeric arrays. |
| `tree` | Opening ratio changes force accuracy, wall time, and momentum balance. |
| `sampling` | A large output stride can hide energy excursions while keeping the computed endpoint and force work unchanged. |

## Setup and interpretation

- **Binary.** The stars each have mass 0.5 and are separated by 1 DU with G = 1. The plane is tilted 45 degrees. Both stars receive the same translation and velocity boost. Four Verlet grids use 56–448 steps per period over four periods.
- **Solar System.** Ten Newtonian point masses represent the Sun, inner planets, Moon and giant-planet system barycenters. The DE421 run starts at JD 2459001.5 TDB. The circular mode uses the same masses with approximate coplanar initial states and an Earth–Moon pair. Both models and the isolated Moon use zero softening. [Data provenance](../../data/reference/README.md)
- **Encounter.** The particle starts at `(-4, b, 0)` DU with velocity `(1.1, 0, 0)` DU/TU. At the 9 TU horizon, a survivor at barycentric radius at least 4 DU and moving outward is marked far and outbound. Inward crossings of 0.015 DU terminate integration. Nonterminal local-minimum events locate closest approaches. The scan classifies finite-time outcomes.
- **Cluster.** Centered Gaussian draws initialize positions and velocities. Scale velocities to set initial $2T/|U_\epsilon|=0.25$. Compare step sizes 0.01 and 0.005 TU at softening 0.06 DU, then softening 0.12 DU at the baseline step. These results concern one seed and a finite duration.
- **Force study.** The four algorithms use the same positions. The octree sweeps seven dimensionless opening ratios from 0.15 to 1.15. Timing includes tree construction and traversal. [Benchmark definitions](../../docs/algorithms/methods.md#n-body-force-and-event-algorithms)

Curve-end labels and shared keys identify series without covering the data. Raw diagnostics are archived separately from display transforms. Logarithmic plots floor small values for visibility. The octree time versus error panel groups errors below its displayed floor of `1e-8`.
