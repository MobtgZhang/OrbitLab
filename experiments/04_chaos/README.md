# Chaos Lab

How can nearby initial states lead to different orbital outcomes? The lab follows an equal-mass choreography in an inertial frame, measures perturbation growth against a Kepler control, then traces a fixed-Jacobi slice of Earth–Moon phase space from the return map to the escape boundary.

## Reproduce the atlas

From the repository root, run the default light-theme PNG export or request both vector formats and the figure-eight animation.

```bash
make run LAB=chaos
octave-cli --quiet --eval "startup; orbitlab('chaos', struct('theme','dark','formats',{{'png','svg','pdf'}},'animate',true,'frames',72));"
```

PNG exports are 3200 px wide. Exports and their numerical archive live under `results/chaos/<run_id>/`. FFmpeg is required for MP4 export. The bundled JPL mass ratio and figure-eight initial conditions are available offline. The default scan uses a 241 × 241 overview and a separately sampled 177 × 177 lunar zoom. Only the zoom is rerun with half the integration step. For a quicker preview, use `struct('grid',65,'zoom_grid',49,'section_horizon',30)`. The neighboring-orbit plate is emitted when the scan supplies a pair whose terminal labels agree on both batch grids and both adaptive refinements.

## Read the figures

| Figure | Geometry and measurements |
| --- | --- |
| `figure_eight` | Three synchronized snapshots with equal distance scales, the instantaneous triangle and preceding trails. Pair distances cycle between bodies. The residual compares positions after the corresponding one-third-period time shifts. |
| `ftle` | Running exponent, cumulative log stretch and individual reset ratios for the circular Kepler control and one CR3BP state. A third running curve changes the offset, reset interval and integration tolerance. |
| `spectrum` | The six rates of the spatial variational system and the absolute rate sum on a separate scale. |
| `section` | Multiple trajectories at the same Jacobi value. A close view resolves the curves around the lunar island. The highlighted orbit is traced in rotating position space with its ascending crossings. |
| `escape` | First terminal outcomes on the overview and the independently sampled lunar neighborhood. The overview rectangle locates the zoom. An open marker locates the selected neighboring samples when available. |
| `escape_time` | Time of first terminal event and survivor FTLE on identical initial coordinates. Blank cells indicate that the corresponding measurement is unavailable. |
| `refinement` | Identical map limits for changes under step halving, differences from coarse spatial reconstruction and events censored by a half-length horizon. |
| `boundary_structure` | Peak pre-event Jacobi residual and the measured fraction of horizontal pairs with different outcomes at several initial separations. |
| `scattering_pair` | Two adjacent cells on the lunar launch grid and their adaptively integrated flights. Circle and square markers link the launch cells to the corresponding terminal positions. The rotating-space panel shows both absorption circles and the visible arc of the escape circle. The separation panel uses the initial distance as a horizontal guide. |

## Model and numerical setup

The [mathematical chapter](../../docs/mathematics/chaos.md) derives the choreography symmetry, rotating-frame Hamiltonian, section, interpolant, QR volume check and finite-horizon uncertainty statistic. The figure-eight scenario uses three freely moving equal masses with $G=m_i=1$. Earth–Moon tests use normalized rotating units, fixed primaries, and a massless particle. One DU is one primary separation and one TU is the primary period divided by $2\pi$. The 24 TU stretching comparison uses a separate CR3BP sample `[0.807; 0; 0; 0.04; 0.345; 0]` and a circular Kepler orbit of radius one. The chart's growth rate uses the Euclidean norm of normalized positions and velocities.

The return-map and atlas initial states lie on $y=z=v_z=0$, $v_y>0$ with $C_J=3.05$. The positive $v_y=\sqrt{2\Omega-C_J-v_x^2}$ branch determines the launch speed. The atlas follows each allowed state for at most 14 TU. Absorption uses Earth and Moon radii of 0.025 and 0.015 DU. Outward motion at radius at least 2 DU counts as an exit, labeled by the sign of $x$. The batch integrator checks at step endpoints. The return map and selected trajectory pair use adaptively integrated and interpolated events. The return-map horizon is 84 TU or the first terminal event. The section curves are compatible with invariant curves around the Moon. The finite scan leaves long-term fates open for trajectories without a terminal event.

`states.mat` contains the integrated choreography, phase-shift residuals, reset histories, QR spectrum, section tracks and crossing points, atlas classes, event times, finite-time exponents and refinement masks. The replayable figure specifications are stored alongside the data. The [verification record](expected_results.md) gives default measurements and tolerances.
