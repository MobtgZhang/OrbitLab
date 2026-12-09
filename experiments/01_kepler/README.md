# Kepler Lab

**Question.** How do conic geometry, Kepler's laws, and numerical state propagation describe the same orbit?

**Model and methods.** In normalized central-inertial coordinates, the acceleration is $-\mu\mathbf r/r^3$, with $\mu=1$. The four initial eccentricities are 0, 0.6, 1, and 1.5. Universal variables and Stumpff functions propagate each conic in both time directions. The areal velocity is $(\mathbf r\times\mathbf v)_z/2$, and the circular period scales as $2\pi a^{3/2}$. The elliptic solver brackets the root of $E-e\sin E=M$ and accepts Newton steps inside the bracket. Classical element conversion fixes undefined circular and equatorial angles by convention. See [the models](../../docs/mathematics/models.md).

**Reproduce.** Run `make run LAB=kepler` from the root. The default Verlet example uses 20 periods and a step near 0.02 TU. Inspect `conics.png`, `roots.png`, and `verlet_errors.png` in the run's `figures/` directory, and `demo_verlet.csv` in the run directory.

**Result and interpretation.** The worst elliptic residual is $1.78\times10^{-15}$ through eccentricity 0.9999. The normalized quarter-period position error is below $6.0\times10^{-16}$. Verlet keeps relative energy variation below $4.0\times10^{-8}$ while its endpoint position error reaches 0.01675 DU over 20 periods. The latter reflects accumulated phase error. See [expected results](expected_results.md).
