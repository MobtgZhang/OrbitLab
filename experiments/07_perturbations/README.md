# Perturbation Lab

**Question.** Can a propagated trajectory reproduce secular J2 nodal precession while resolving energy loss from drag?

**Model and methods.** Use an Earth-centered inertial state in km and s. The point-mass term can be combined with axisymmetric J2, differential third-body acceleration, simplified solar radiation pressure, and exponential-atmosphere drag relative to a rigidly rotating atmosphere. Unwrap the osculating node angle and fit its slope. The first-order reference is $-3J_2 n(R_E/a)^2\cos i/[2(1-e^2)^2]$. The ground track uses uniform Earth rotation and geocentric coordinates.

**Reproduce.** Run `make run LAB=perturbations` for the default three-day experiment. The output includes nodal evolution, ground track, drag and J2 diagnostics, and a solar-synchronous parameter map.

**Result and interpretation.** The fitted rate is $-6.32078\times10^{-7}$ rad/s against the reference $-6.30610\times10^{-7}$ rad/s, a relative difference of 0.233%. In the drag case, specific orbital energy changes by $-2.59\times10^{-4}$ km²/s² and semimajor axis by $-0.06285$ km. Drag, radiation pressure, and the rotation model are pedagogical approximations. See [expected results](expected_results.md).
