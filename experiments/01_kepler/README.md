# Kepler Lab

Start with the Earth-orbit figure, `figures/areas.png`. Both highlighted sectors take **82 minutes** and sweep **170 million km²**. The near-Earth sector spans about **214°**, while the far sector spans just **11°**. The spacecraft reaches **9.90 km/s** at perigee and slows to **1.61 km/s** at apogee. The default ideal orbit has perigee and apogee radii of 7,000 and 43,000 km measured from Earth's center.

## Model and Initial Conditions

The relative state obeys $\ddot{\mathbf r}=-\mu\mathbf r/r^3$ in an inertial frame, with point masses and $\mu=1$. The conic family starts at $\mathbf r=(1,0,0)$ DU with $\mathbf v=(0,\sqrt{1+e},0)$ DU/TU. That fixes periapsis while varying specific energy and angular momentum. The first-law plot uses $p=1+e$ in $r=p/(1+e\cos\nu)$. The second-law plot uses the focus and $M=E-e\sin E$ to put each boundary at the correct elapsed time. The numerical period study keeps $e=0.45$ and varies semimajor axis from 0.5 to 4 DU.

The [mathematical chapter](../../docs/mathematics/kepler.md) derives the conics, clocks, rotations and universal variables from Newton's equation. The [algorithm notes](../../docs/algorithms/methods.md#inverting-the-elliptic-clock) derive the scaled Newton bracket and discuss how event time and phase errors enter the measurements.

## Reproduce the Atlas

```bash
make run LAB=kepler
octave-cli --quiet --eval "startup; r=orbitlab('kepler',struct('area_eccentricity',0.9,'sector_count',12,'theme','dark','formats',{{'png','svg','pdf'}})); disp(r.directory);"
```

Run `run_experiment()` from this directory for a standalone entry point. Static PNGs are 3200 px wide. SVG and PDF are available for vector export. The area study accepts `area_eccentricity` in `[0,0.95]` and `sector_count` from 4 to 24. The circular control integrates `periods=20` with maximum fixed step `dt=0.02` TU by default. Set `animate=true` to export an MP4 of the four conics on a common time grid. Set `plot=false` for a data-only run.

## Read the Figures in Order

| Figure stem | Mathematical reading |
| --- | --- |
| `areas`, `area_comparison` | The two colored sectors take equal time. The dotted circle gives Earth's reference radius, and the tangent arrows share a velocity scale. Then compare two ways to divide the entire orbit, using equal time or equal polar angle. |
| `conics` | Four branches share a focus and periapsis. Open curves are clipped for the atlas, and dashed lines mark the hyperbolic asymptotes. |
| `inclination` | The blue and teal planes meet along the node line. Solid and dashed teal arcs show the portions of one orbit above and below the reference plane. The upper-right section displays the true $i=45^\circ$ and the lower-right face-on view shows $\omega$ and $\nu$. The arc for $\Omega$ lies in the reference plane of the main view. |
| `hodograph` | Rescale velocity by $\sqrt{\mu/p}$. Every conic traces a unit circle or an arc of one, with center at $(0,e)$. |
| `roots`, `conditioning` | The first map shows relative backward error, with a display floor of `eps/4`. The second shows the growth of $dE/dM$ as $e\to 1$ and $M\to0$. Both use the same logarithmic grid. |
| `third_law` | Compare the RK45 return times and fitted exponent with Kepler's power law on the left. The right panel shows the relative period residual that the overlay cannot resolve. |
| `parabolic_limit` | At fixed periapsis and flight time, elliptic and hyperbolic positions converge linearly in $|e-1|$ to the parabolic trajectory. |
| `verlet_errors`, `verlet_phase`, `verlet_orbit` | Compare position error, conservation, and the accumulated angle lag. Read the signed radial deviation beside the equal-scale orbit overlay rather than inferring it from overlapping curves. |

## Measurements and Limits

The run reports a relative Kepler residual of about $2\times10^{-15}$ over its test grid even where the absolute inverse slope is about $10^8$. Exact equal-time areas agree within roundoff, while the polygon approximation agrees within about $4.5\times10^{-5}$ relative at default settings. The measured period slope is 1.5, with a worst relative period difference of $2.94\times10^{-11}$. See [verification values and tolerances](expected_results.md).

The signed phase error is the unwrapped angle from the analytic radius to the numerical radius. For the default Verlet run it reaches approximately $-0.01675$ rad even though the relative energy error stays below $4.0\times10^{-8}$. This makes phase a separate convergence diagnostic. The root maps cover a finite elliptic grid, the parabolic comparison uses four finite flight times, and the model omits perturbing forces and collisions.

Every run saves numeric values in `metrics.csv`, `summary.md` and `states.mat`. `demo_verlet.csv` retains the circular trajectory and the original eight-column error schema. The MAT archive adds the sector data, raw root residuals and sensitivities, period measurements, element round trips, conic clock comparisons and the phase history.

To reproduce the numbers printed on the Earth figure, follow the [worked derivation](../../docs/mathematics/kepler.md#worked-example-of-an-earth-orbit) and the [Octave exercise](../../docs/tutorials/first-run.md).
