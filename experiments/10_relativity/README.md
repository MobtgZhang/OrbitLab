# Relativity Lab

**Question.** Can a numerical 1PN calculation recover the relativistic contribution to Mercury's perihelion advance?

**Model and methods.** In heliocentric inertial km and s, use Newtonian point-mass gravity with the first post-Newtonian correction for a test particle around a static spherical source. Locate perihelion at the positive crossing of $\mathbf r\cdot\mathbf v=0$, unwrap the perihelion longitude, and fit it against time. Compare the fit with the theoretical advance per orbit $6\pi\mu/[a(1-e^2)c^2]$. Integrate a Newtonian control and repeat the 1PN run with smaller steps. See [the models](../../docs/mathematics/models.md).

**Reproduce.** Run `make run LAB=relativity`. The default run uses 22 orbits and a nominal step limit at 1/65 of the orbit period before refinement. Inspect the event data, precession fit, and step comparison in the output.

**Result and interpretation.** The refined run yields 42.98045 arcsec per Julian century. The model predicts 42.98046. The Newtonian control gives about $5.13\times10^{-5}$ arcsec per century from numerical error. The comparison isolates the modeled 1PN contribution, with planetary perturbations and the Sun's quadrupole outside the model. See [expected results](expected_results.md).
