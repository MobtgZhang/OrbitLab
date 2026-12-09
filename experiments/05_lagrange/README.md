# Lagrange Lab

**Question.** How do equilibrium geometry and linearized stability organize periodic orbits in the Earth–Moon CR3BP?

**Model and methods.** Use rotating barycentric coordinates, unit primary separation, and unit rotation rate. The equilibria satisfy $\nabla\Omega=0$. Solve the collinear points by brackets and compute the triangular points analytically. Integrate $\dot\Phi=A\Phi$ with $\Phi(0)=I$ and use the state transition matrix in half-period differential correction. Solve a nearby sequence using previous corrected solutions as seeds. The eigenvalues of $\Phi(T)$ are the Floquet multipliers. Propagate stable offsets backward and unstable offsets forward. See [the models](../../docs/mathematics/models.md).

**Reproduce.** Run `make run LAB=lagrange`. The lab uses bundled northern L1 Halo and planar L1 Lyapunov samples from the JPL periodic-orbit catalog. Inspect Hill regions, family continuation, and manifold geometry, or select the `periodic_orbits` sources in the run metadata.

**Result and interpretation.** The largest equilibrium residual is $2.00\times10^{-15}$. Full-period closure is $1.16\times10^{-14}$ for the Halo and $8.63\times10^{-13}$ for the planar orbit. The Halo Jacobi drift is $2.66\times10^{-15}$. These values characterize corrected initial conditions in the ideal CR3BP. See [expected results](expected_results.md) and the [JPL API documentation](https://ssd-api.jpl.nasa.gov/doc/periodic_orbits.html).
