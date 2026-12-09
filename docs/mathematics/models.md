# Mathematical Models and Units

## Inertial Gravity

For relative two-body motion, `gm` is the gravitational constant times the bodies' combined mass. The inverse-square central force gives specific energy $E$ and angular momentum $\mathbf h$:

$$
\ddot{\mathbf r}=-\frac{\mu\mathbf r}{r^3},\qquad E=\frac{\|\mathbf v\|^2}{2}-\frac{\mu}{r},\qquad \mathbf h=\mathbf r\times\mathbf v.
$$

In the N-body model, each pair contributes the potential $-Gm_i m_j / \sqrt{r_{ij}^2+\epsilon^2}$. Differentiating gives the softened acceleration denominator $(r_{ij}^2+\epsilon^2)^{3/2}$. An isolated system with pairwise forces conserves total energy and linear and angular momentum. A zero-mass test particle feels gravity while contributing zero to source mass and to system momentum. For separable Hamiltonians $H(q,p)=T(p)+V(q)$, exact subflows of $T$ and $V$ form the drift and kick maps used by splitting integrators.

Classical elements use a fixed convention for singular cases. Circular orbits set argument of periapsis to zero and store argument of latitude as true anomaly. Equatorial orbits set longitude of the ascending node to zero and recover the orbital-plane orientation using the directed angular momentum. Parabolas use semilatus rectum `p`. All orbital angles are in radians.

For normalized two-body motion, DU is the reference distance and `TU=sqrt(DU^3/GM)`. For CR3BP, DU is primary separation, TU is inverse rotation rate, and the total primary mass is one. Earth–Moon experiments use the JPL mass ratio. Solar-system calculations use AU, Julian years and solar masses. Engineering orbits use km, s, and km³/s².

## Rotating Three-Body Dynamics

The CR3BP uses a rotating barycentric frame. The primaries sit at $(-\mu,0,0)$ and $(1-\mu,0,0)$. Their distances to the test particle are $r_1$ and $r_2$. The effective potential and Jacobi invariant are

$$
\Omega=\tfrac12(x^2+y^2)+\frac{1-\mu}{r_1}+\frac{\mu}{r_2},\qquad
\ddot{\mathbf r}=\nabla\Omega+(2\dot y,-2\dot x,0),\qquad C_J=2\Omega-\|\mathbf v\|^2.
$$

The Coriolis term is orthogonal to velocity, which yields conservation of $C_J$. The Hill region satisfies $2\Omega\geq C_J$. L4/L5 eigenvalues change stability across the Routh threshold. The state transition matrix maps initial perturbations under the linearization $\dot\Phi=Df(x(t))\Phi$, with $\Phi(0)=I$. Finite-time stretching measures logarithmic growth of a phase-space perturbation divided by the time interval. Near a periodic orbit, the eigenvalues of $\Phi(T)$ give the Floquet multipliers.

## Perturbations, Transfers, and Relativity

Third-body acceleration is the difference between gravitational acceleration at the spacecraft and at the central body. J2 adds the axisymmetric quadrupole to the monopole field and drives a secular change in the orbital plane. The ground-track experiment assumes uniform Earth rotation and geocentric latitude on a sphere. Atmospheric drag uses velocity relative to the co-rotating atmosphere.

The Earth–Mars model links heliocentric two-body arcs with planet-centered hyperbolic excess speeds. The two parking-orbit impulses estimate injection and capture under circular parking orbits and ideal velocity alignment. Departure C3 and flight time characterize the transfer independently of the parking radii.

The 1PN experiment uses the test-particle limit about a static spherical center. With $r=\|\mathbf r\|$ and $v=\|\mathbf v\|$, the added acceleration is

$$
\mathbf a_{1PN}=\frac{\mu}{c^2r^3}
\left[\left(\frac{4\mu}{r}-v^2\right)\mathbf r+4(\mathbf r\cdot\mathbf v)\mathbf v\right].
$$

Mercury uses the physical speed of light by default. Parameter sources are in the [reference guide](../../data/reference/README.md).
