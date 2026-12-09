# Chaos Lab

**Question.** How can orbital sensitivity be measured and distinguished from a visually complicated trajectory?

**Model and methods.** Propagate the normalized equal-mass figure eight, and use separate Kepler-circle and Earth–Moon CR3BP cases as controls for finite-time stretching. A Benettin pair accumulates $\log(\|\delta x\|/\delta_0)$ between renormalizations. Variational QR computes a finite-time spectrum. The Poincaré section refines rotating-frame $y=0$ crossings with $v_y>0$. For the planar escape atlas, solve $C_J=2\Omega-v_x^2-v_y^2=3.05$ for the positive $v_y$ at each initial $(x,v_x)$.

**Reproduce.** Run `make run LAB=chaos`. The default atlas uses a 65 by 65 grid, 14 TU, and a step near 0.012 TU. Outside barycentric radius 2 DU with positive radial motion, the sign of $x$ labels escape direction. Primary collision radii are 0.025 and 0.015 DU. The batch scan checks events at step boundaries. The step sensitivity compares identical initial conditions at two step sizes. The resolution sensitivity compares the full atlas with nearest-neighbor reconstruction from nested coarse samples.

**Result and interpretation.** The figure-eight state closes to $7.57\times10^{-8}$, eight section crossings are recorded, and the two finite-time exponents are 0.1934 and 0.4869 per TU. Halving the step preserves 97.9% of the nested coarse classifications. Nearest-neighbor reconstruction recovers 81.8% of the full grid. Finite-time growth depends on the initial perturbation and integration window. Undetermined grid cells reached the time horizon without a detected event. See [expected results](expected_results.md) and [Chenciner and Montgomery's figure-eight study](https://doi.org/10.2307/2661357).
