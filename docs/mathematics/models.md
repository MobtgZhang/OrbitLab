# Mathematical Models and Units

[Kepler derivation](kepler.md) · [N-body derivations](nbody.md) · [CR3BP and Lagrange orbits](cr3bp.md) · [Transfers, perturbations, resonance, and 1PN](flight-dynamics.md) · [Verification](../validation/verification.md)

## Inertial Gravity

For relative two-body motion, `gm` is the gravitational constant times the bodies' combined mass. The inverse-square central force gives specific energy $E$ and angular momentum $\mathbf h$:

$$
\ddot{\mathbf r}=-\frac{\mu\mathbf r}{r^3},\qquad E=\frac{\|\mathbf v\|^2}{2}-\frac{\mu}{r},\qquad \mathbf h=\mathbf r\times\mathbf v.
$$

In the N-body model, each pair contributes the potential $-Gm_i m_j / \sqrt{r_{ij}^2+\epsilon^2}$. Differentiating gives the softened acceleration denominator $(r_{ij}^2+\epsilon^2)^{3/2}$. An isolated system with pairwise forces conserves total energy and linear and angular momentum. A zero-mass test particle feels gravity while contributing zero to source mass and to system momentum. For separable Hamiltonians $H(q,p)=T(p)+V(q)$, exact subflows of $T$ and $V$ form the drift and kick maps used by splitting integrators.

Classical elements use a fixed convention for singular cases. Circular orbits set argument of periapsis to zero and store argument of latitude as true anomaly. Equatorial orbits set longitude of the ascending node to zero and recover the orbital-plane orientation using the directed angular momentum. Parabolas use semilatus rectum `p`. All orbital angles are in radians.

For normalized two-body motion, DU is the reference distance and `TU=sqrt(DU^3/GM)`. For CR3BP, DU is primary separation, TU is inverse rotation rate, and the total primary mass is one. Earth–Moon experiments use the JPL mass ratio. Solar-system calculations use AU, Julian years and solar masses. Engineering orbits use km, s, and km³/s².

For massive bodies let $\mathbf p_i=m_i\mathbf v_i$. The Hamiltonian underlying the direct N-body model is

$$
H=\sum_i\frac{\|\mathbf p_i\|^2}{2m_i}
-G\sum_{i<j}\frac{m_i m_j}{\sqrt{\|\mathbf r_i-\mathbf r_j\|^2+\epsilon^2}}.
$$

Hamilton's equations give $\dot{\mathbf r}_i=\partial H/\partial\mathbf p_i$ and $\dot{\mathbf p}_i=-\partial H/\partial\mathbf r_i$. Internal forces cancel in pairs, so $d\sum_i\mathbf p_i/dt=0$. Pair torques cancel because their separation is parallel to the pair force. The mass-weighted center consequently moves in a straight line. Zero-mass tracers are evolved in the massive bodies' field without inserting $m_i=0$ into the canonical kinetic term. Softening bounds the near-contact force and changes both trajectories and energy. For a specified softening length, the energy diagnostic uses the corresponding softened potential.

## Rotating Three-Body Dynamics

See the [CR3BP chapter](cr3bp.md) for the rotation from inertial coordinates, the saddle expansion at a neck, the Routh characteristic polynomial, the symmetry behind half-period shooting, and the symplectic structure of the monodromy in rotating velocity coordinates.

The CR3BP uses a rotating barycentric frame. The primaries sit at $(-\mu,0,0)$ and $(1-\mu,0,0)$. Their distances to the test particle are $r_1$ and $r_2$. The effective potential and Jacobi invariant are

$$
\Omega=\tfrac12(x^2+y^2)+\frac{1-\mu}{r_1}+\frac{\mu}{r_2},\qquad
\ddot{\mathbf r}=\nabla\Omega+(2\dot y,-2\dot x,0),\qquad C_J=2\Omega-\|\mathbf v\|^2.
$$

The Coriolis term is orthogonal to velocity, which yields conservation of $C_J$. The Hill region satisfies $2\Omega\geq C_J$. L4/L5 eigenvalues change stability across the Routh threshold. The state transition matrix maps initial perturbations under the linearization $\dot\Phi=Df(x(t))\Phi$, with $\Phi(0)=I$. Finite-time stretching measures logarithmic growth of a phase-space perturbation divided by the time interval. Near a periodic orbit, the eigenvalues of $\Phi(T)$ give the Floquet multipliers.

For $X=(\mathbf r,\mathbf v)$ the field Jacobian has block form

$$
A(X)=\begin{pmatrix}0&I\\\nabla^2\Omega&B\end{pmatrix},\qquad
B=\begin{pmatrix}0&2&0\\-2&0&0\\0&0&0\end{pmatrix}.
$$

The contribution of each point primary to $\nabla^2\Omega$ is $m_j(3\mathbf d_j\mathbf d_j^T/r_j^5-I/r_j^3)$, with $\mathbf d_j$ the displacement from that primary. Equilibria satisfy $\nabla\Omega=0$. The planar characteristic polynomial at the triangular points is $\lambda^4+\lambda^2+27\mu(1-\mu)/4$. Its roots in $\lambda^2$ are both negative when $27\mu(1-\mu)<1$ and $0<\mu\le1/2$, giving the linear threshold $(1-\sqrt{23/27})/2$. For the collinear points a positive real eigenvalue gives a growing mode.

Symmetric halo and planar Lyapunov solutions begin on $y=0$ with $v_x=v_z=0$. Halo shooting holds the initial $z$ fixed and corrects $x$, $v_y$, and the half-period $\tau$ to zero $y$, $v_x$, and $v_z$ at the midpoint. Planar shooting fixes the initial $x$ and $z=0$ and corrects $v_y$ and $\tau$ to zero $y$ and $v_x$. If $P$ selects the terminal constraints and $U$ selects free initial coordinates, their Newton Jacobian is $[P\Phi(\tau)U,\,Pf(X(\tau))]$. After correction the full-period integration independently evaluates closure and $\Phi(T)$. Displacements along a contracting eigendirection generate stable-manifold approximations under backward propagation. Displacements along an expanding eigendirection generate unstable-manifold approximations under forward propagation. Their accuracy depends on the displacement and the quality of the periodic solution.

## Sections, Escape and Resonance

A full derivation of the fixed-Jacobi coordinates, invariant section area, tangent-flow volume check, and finite-horizon basin diagnostics appears in [Choreography, Return Maps, and Escape](chaos.md).

A Poincaré section records intersections with a chosen state-space surface and a fixed crossing direction. The continuous flow induces a return map wherever the next transverse crossing exists. A periodic orbit can appear as a fixed point or finite cycle in the map. Chaotic trajectories can generate dispersed sections. Finite data, projections and near-tangencies can obscure the distinction, so OrbitLab also tracks finite-time growth. The escape atlas records outcomes for a specified distance criterion, collision radius and finite integration horizon. A trajectory that reaches the time limit belongs to the unresolved class.

For a first-order $(j+1):j$ mean-motion resonance, a typical critical angle is $\phi=(j+1)\lambda_{\rm out}-j\lambda_{\rm in}-\varpi$, using the apsidal longitude $\varpi$ associated with the resonant term. From Kepler's third law, the nominal semimajor-axis ratio is $((j+1)/j)^{2/3}$. Retaining one dominant resonant harmonic leads to a pendulum-like reduced Hamiltonian $H(I,\phi)=I^2/2-k\cos\phi$, with $\dot\phi=I$ and $\dot I=-k\sin\phi$. The separatrix is at $H=k$. Libration appears as bounded phase about the stable point and circulation winds around the angle cylinder. The reduced Laplace example uses $\lambda_{\rm Io}-3\lambda_{\rm Europa}+2\lambda_{\rm Ganymede}$ as the phase and has its stable center at $\pi$. The separate asteroid scan measures finite-time eccentricity excursions under a prescribed circular Jupiter trajectory. The scan is a restricted, softened model with a finite horizon.

## Perturbations, Transfers, and Relativity

Third-body acceleration is the difference between gravitational acceleration at the spacecraft and at the central body. J2 adds the axisymmetric quadrupole to the monopole field and drives a secular change in the orbital plane. The ground-track experiment assumes uniform Earth rotation and geocentric latitude on a sphere. Atmospheric drag uses velocity relative to the co-rotating atmosphere.

The Earth–Mars model links heliocentric two-body arcs with planet-centered hyperbolic excess speeds. The two parking-orbit impulses estimate injection and capture under circular parking orbits and ideal velocity alignment. Departure C3 and flight time characterize the transfer independently of the parking radii.

The 1PN experiment uses the test-particle limit about a static spherical center. With $r=\|\mathbf r\|$ and $v=\|\mathbf v\|$, the added acceleration is

$$
\mathbf a_{1PN}=\frac{\mu}{c^2r^3}
\left[\left(\frac{4\mu}{r}-v^2\right)\mathbf r+4(\mathbf r\cdot\mathbf v)\mathbf v\right].
$$

Mercury uses the physical speed of light by default. Parameter sources are in the [reference guide](../../data/reference/README.md).

For the zonal coefficient $J_2$, the added potential per unit mass is $\mu J_2 R^2 P_2(z/r)/r^3$, where $P_2(s)=(3s^2-1)/2$. Differentiation gives the position-dependent correction used by `perturbed_orbit`. First-order orbit averaging gives the nodal drift

$$
\dot\Omega=-\frac32 n J_2\left(\frac{R}{p}\right)^2\cos i.
$$

The implementation's drag uses an exponential density and $\mathbf v_{\rm rel}=\mathbf v-\boldsymbol\omega\times\mathbf r$. Its acceleration is antiparallel to $\mathbf v_{\rm rel}$ and quadratic in its magnitude. The third-body model subtracts the acceleration of the origin from that of the spacecraft, leaving a differential force. Radiation pressure points away from its source with inverse-square magnitude.

In the impulsive two-body transfer model, vis-viva gives the speed $\sqrt{\mu(2/r-1/a)}$ at each burn. For a Hohmann transfer, $a=(r_1+r_2)/2$ and the coast takes half of its period. A pure plane change through $\Delta i$ at speed $v$ has impulse magnitude $2v\sin(\Delta i/2)$ by vector subtraction. Lambert's problem fixes both positions and elapsed time, leaving the endpoint velocities to be recovered by the [time-of-flight solve](../algorithms/methods.md#spatial-approximation-and-boundary-value-problems). The mission laboratory subtracts the endpoint planet velocities to obtain the hyperbolic excess vectors. At a circular parking radius $r$, the ideal tangential impulse is $\sqrt{v_\infty^2+2\mu_p/r}-\sqrt{\mu_p/r}$, with $\mu_p$ the planet's gravitational parameter. The launch characteristic energy is $C_3=v_{\infty,\mathrm{depart}}^2$.

For a weak-field relativistic orbit the first-order apsidal shift per revolution is $6\pi\mu/[a(1-e^2)c^2]$. It arises from the resonant cosine term after inserting the Newtonian conic into the Schwarzschild orbit equation $u''+u=\mu/h^2+3\mu u^2/c^2$, where $u=1/r$ and primes denote angle derivatives. The code integrates Cartesian 1PN acceleration, locates upward crossings of $\mathbf r\cdot\mathbf v=0$ at perihelion and fits the unwrapped apsidal angle over time. The Newtonian control and the tighter-step run help distinguish the relativistic trend from numerical drift. The calculation models a single static, spherical mass.
