# Reproduce the Kepler Atlas

Run from the repository root.

```bash
make run LAB=kepler
```

Octave prints the run directory under `results/kepler/`. Open `figures/areas.png` first. Both highlighted windows last about 82 minutes. Near perigee the spacecraft sweeps more than half a turn about Earth. Near apogee it sweeps about eleven degrees. Compare the lengths of the tangent arrows at those points, then open `figures/area_comparison.png` to compare whole-orbit partitions by time and angle. Follow the [Earth-orbit derivation](../mathematics/kepler.md#worked-example-of-an-earth-orbit) to recover the figure's values.

Open `figures/conics.png` and `figures/hodograph.png` together. The first plot holds the starting position fixed while changing the speed. The second shows how the shape of the resulting path in velocity space follows from angular momentum. Use `figures/inclination.png` to study orientation separately, with the solid spatial orbit, the dashed projection, and the four angle arcs. See the [spatial diagram derivation](../mathematics/kepler.md#read-the-spatial-diagram).

## Check the Second and Third Laws

In an Octave session, create a run with higher eccentricity and load its data.

```octave
startup;
run = orbitlab('kepler',struct('area_eccentricity',0.9,'sector_count',12));
archive = load(fullfile(run.directory,'states.mat'));
sectors = archive.data.sectors;
windows = sectors.apsis_windows;
disp(windows.angular_span*180/pi);
disp(windows.elapsed*windows.time_unit_s/60);
disp(windows.area*windows.distance_unit_km^2);
disp([sectors.polygon_areas,sectors.analytic_areas,sectors.equal_angle_areas]/sectors.expected_area);
periods = archive.data.period_study;
disp([periods.semimajor,periods.measured,periods.measured./periods.predicted-1]);
disp(periods.slope);
```

The first two area columns should be close to one. The equal-angle column varies because an increment of true anomaly covers different elapsed times around the orbit. Its mean should also be one because the sectors cover the same ellipse. The fractional period differences should remain small and the slope close to $3/2$. See the [area and period derivation](../mathematics/kepler.md#second-law-and-elliptic-time).

## Refine the Circular Control

The default circular control uses `gm=1`, radius 1 DU, 20 periods and a step ceiling of 0.02 TU. It compares the Verlet state with $\mathbf r(t)=(\cos t,\sin t,0)$ at the same time. Halve the step ceiling and compare the signed final phase errors.

```octave
coarse = orbitlab('kepler',struct('plot',false,'dt',0.02));
fine = orbitlab('kepler',struct('plot',false,'dt',0.01));
disp([coarse.metrics.end_phase_error_rad,fine.metrics.end_phase_error_rad]);
disp(abs(coarse.metrics.end_phase_error_rad/fine.metrics.end_phase_error_rad));
```

The ratio should be about four, consistent with a second-order method at a fixed final time. The orbital overlay can look nearly identical even when the phase plot shows a clear lag. Read `figures/verlet_phase.png` and `figures/verlet_errors.png` from a plotted run to compare position accuracy with invariant drift. The eight columns of `demo_verlet.csv` hold time, planar position and velocity, relative energy and angular momentum errors, and position error.

## Export from the Experiment Directory

```bash
cd experiments/01_kepler
octave-cli -q --eval "r=run_experiment(struct('periods',2,'theme','dark','formats',{{'png','svg','pdf'}})); disp(r.directory);"
```

From the repository root, `make figures` exports the static gallery and `make gallery` adds animations. `make test` checks the analytic references, observed integrator orders and export workflow.

## Read a Fixed-Step Convergence Plot

```octave
run = orbitlab('integrators',struct('periods',4));
archive = load(fullfile(run.directory,'states.mat'),'data');
study = archive.data;
disp([study.intervals.',study.step,study.error(:,4)]);
disp(study.local_orders(:,4));
```

Read the RK4 column alongside `figures/orders.png`. Halving the step at the same final time should reduce the endpoint error by about a factor of sixteen in the truncation regime. Check the Dormand–Prince column on the finest grids to see where dividing successive errors ceases to measure the truncation order. In `figures/periapsis.png`, compare the fixed step against $r_p/v_p$ and find the sharp reduction in Dormand–Prince's accepted steps. The two experiments use the same point-mass law with different length scales and eccentricities. See the [integration derivations](../mathematics/integration.md).

## Separate Physics from Numerical Error in N-Body Motion

Run `make run LAB=nbody` and open `lunar.png` and `ephemeris.png`. Both lunar calculations start with the same Earth–Moon relative state. The isolated calculation has an analytical Kepler control. The full model includes the Sun and other planets. In the ephemeris figure, compare each body's DE421 residual with the change from tightening the solver at the same dates.

```octave
run = orbitlab('nbody', struct('plot', false, 'years', 0.25));
archive = load(fullfile(run.directory,'states.mat'));
moon = archive.data.lunar_check;
[max(moon.integration_error_km), max(moon.solar_difference_km)]
b = archive.data.binary_check;
log(b.max_error(1:end-1)./b.max_error(2:end)) ./ log(b.steps(1:end-1)./b.steps(2:end))
```

In the binary figure, follow the midpoint of successive chords joining the stars. It follows a straight line. The companion panel translates with that midpoint and recovers the circular motion. [N-body mathematics](../mathematics/nbody.md)

## Follow Two Neighboring States to Different Outcomes

Run `make run LAB=chaos`, open `escape.png`, and locate the rectangle around the Moon's neighborhood on the left-hand overview. In `scattering_pair.png`, the local rectangle shows two samples of that same zoom grid separated along the fixed $v_x$ row. Match the circle and square to their rotating trajectories. The separation history stops as soon as the first of the two events occurs.

```octave
archive = load(fullfile(run_directory,'states.mat'),'data');
atlas = archive.data.atlas_study;
pair = atlas.witness;
disp([pair.x; pair.vx*[1,1]; pair.class]);
disp(cellfun(@(track) track.t(end),pair.tracks));
disp(pair.time_refinement);
```

Set `run_directory` to the default Chaos Lab run path printed by Octave. Compare these event types with the corresponding cells in `refinement.png`. Then check how many different labels are encountered at larger initial separations in `boundary_structure.png`. The [chaos chapter](../mathematics/chaos.md) explains how the section coordinates recover the full launch state and how the atlas masks distinguish changes in time step, spatial sampling, and integration horizon.

## Read the Lagrange Atlas

Run `make run LAB=lagrange`. In `hill.png`, follow the allowed region near the Moon as $C_J$ decreases through $C_1$ and then $C_2$. In `manifolds.png`, follow the same stable or unstable color from the spatial plot to its first hits. These cuts use a different energy, the reference Halo's $C_J$, and the figure shows just positions on the cuts.

```octave
archive = load(fullfile(run_directory,'states.mat'),'data');
data = archive.data;
initial = horzcat(data.family.initial);
disp([initial(3,:).', [data.family.period].', [data.family_checks.radius].']);
left = data.manifolds([data.manifolds.gate] == 1);
disp(vertcat(left.section_state));
```

Use the printed Lagrange run directory for `run_directory`. The third column of the first table can increase while every orbit still closes accurately. The displayed section states retain velocities, which the planar projection omits. See the [CR3BP derivation](../mathematics/cr3bp.md) for why these observations are compatible.
