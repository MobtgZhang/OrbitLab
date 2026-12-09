# N-Body Verification

The reference run used GNU Octave 11.1 with seed 2026, 96 cluster bodies, 61 launch heights, three Solar System years, and three force timing repetitions. The archive reports errors in physical or normalized units and retains every underlying configuration.

| Check | Observation |
| --- | --- |
| Circular binary over four periods | Verlet position order `1.99768`. Finest-grid peak position error `8.33e-4` DU. Linear momentum and center-of-mass errors `6.89e-16` and `5.51e-15` in normalized units. |
| Isolated Earth–Moon pair | Maximum vector residual against universal-variable propagation `0.00503` km. The difference between the full model and isolated solution reaches `106,967` km over one quarter year. |
| Solar System through day 96 | The largest heliocentric residuals at DE421 dates are `7.309` km for Earth and `2.426` km for Mars. Tightening tolerances and halving the step cap changes the evaluated states by at most `0.000498` km. |
| Nominal massless encounter | Closest distance `0.08534527` DU at about `2.679` TU. The sampled minimum is `0.08534607` DU. Repeating with a smaller cap and tighter tolerance changes the event distance by `2.35e-10` DU. Maximum rotating energy deviation `6.20e-10` DU²/TU². |
| Launch-height scan | 8 collision events, 50 far and outbound survivors, and 3 other survivors at 9 TU. The nominal launch has no collision. |
| Softened cluster | The half-mass radius falls from `1.474` to `0.4641` DU. Halving the step gives a minimum of `0.4641` DU to the shown precision. Doubling the softening gives `0.4606` DU. Baseline peak relative energy deviation `2.50e-4`. |
| Exact force kernels | Full and blocked broadcast agree with the symmetric direct force within `4.10e-16` in relative Frobenius norm. |
| Octree at 256 bodies | Opening ratio `0.15` gives roundoff-level force differences. At `1.15`, relative RMS difference is `0.02895`. Timings depend on the host and geometry. The Octave octree is slower than the three exact kernels over the default size grid. |

At the 0.01 TU step, changing output stride from 1 to 25 reduces the retained time and state arrays from 927,816 to 41,544 bytes. Both runs use 400 force calls and produce identical endpoints. The sampled peak relative energy deviation changes from `2.91e-5` to `5.14e-6`. Sparse sampling hides part of the signal. It leaves the fixed-step map unchanged.

The offline regression suite checks the analytic order and center-of-mass control, force agreement, the isolated lunar error, the refined encounter and rotating integral, and stride independence. A separate integration test terminates a head-on approach at a collision radius of 0.3 DU and checks event separation to `1e-10` DU. See [the mathematics](../../docs/mathematics/nbody.md) for the conditions behind each conservation identity and for the limits of endpoint-bracketed events.
