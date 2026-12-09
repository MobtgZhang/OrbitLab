# Reproduce the Circular Orbit Experiment

```bash
octave-cli --quiet --eval "startup; r=orbitlab('kepler'); disp(r.metrics);"
```

The default uses GM=1, a circular radius of 1, 20 periods, and a maximum fixed step of 0.02. Open `demo_verlet.csv`, `figures/verlet_orbit.png`, and `figures/verlet_errors.png` under the returned `results/kepler/<run_id>/` directory. The eight CSV columns hold time, planar position and velocity, relative energy and angular momentum errors, and position error.

Run an experiment directly from its numbered directory. The neighboring `config.m` shows the experiment's defaults.

```bash
cd experiments/01_kepler
octave-cli -q --eval "r=run_experiment(struct('periods',2,'theme','dark','formats',{{'png','svg','pdf'}})); disp(r.directory);"
```

Use `make figures` for the static gallery or `make gallery` to add animations. `make test` checks the analytic reference, observed integrator order, and figure and data exports.
