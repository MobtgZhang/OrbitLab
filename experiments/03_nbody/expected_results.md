# N-Body Verification

- The equal-mass circular binary shows a maximum position error of `8.29e-4` DU over four periods. Linear momentum and center-of-mass drift are zero to the reported precision for the symmetric initial state.
- The direct and full-vectorized force agree to `3.00e-16` in relative Frobenius norm on the default benchmark. Force tests also check blocked summation, softened forces, massless particles, and agreement when the tree opens all cells.
- The scattering run passes within `0.08535` DU of a primary at a saved time sample. There are no collision events at the `0.015` DU threshold. A separate head-on integration test stops at a `0.3` DU collision radius and checks the refined event separation to `1e-10` DU.

Compare octree accuracy at each opening angle. Runtime and estimated working-array memory describe this Octave implementation and depend on the host and distribution of particles.

At 0.01 TU per step, saving every 25th step instead of every step reduced the retained time and packed state arrays from 310,344 bytes to 13,896 bytes. Both runs used 400 force evaluations and returned identical final states. The sampled peak relative energy change fell from `6.86e-4` to `1.06e-4`, illustrating how sparse sampling can miss excursions.
