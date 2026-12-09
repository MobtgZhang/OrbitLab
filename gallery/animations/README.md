# Scientific Animations

Install FFmpeg and run `make gallery` from the repository root to generate the MP4 files under `gallery/animations/`. The JSON written next to each local export identifies its source run. Its MAT file contains the physical trajectories and time samples. Playback FPS is independent of model time.

```bash
octave-cli -q --eval "startup; orbitlab('lagrange',struct('animate',true,'frames',96,'fps',24));"
```

The files are named `kepler.mp4`, `integrators.mp4`, `nbody.mp4`, `chaos.mp4`, `lagrange.mp4`, `transfer.mp4`, `perturbations.mp4`, `resonance.mp4`, `missions.mp4`, and `relativity.mp4`.

Generate the [static gallery](../figures/README.md) and open `gallery/figures/relativity/apsides.png` to resolve Mercury's small precession at physical scale.
