# Choreography, Return Maps, and Escape in Three-Body Dynamics

The Chaos Lab studies two distinct models. Three equal masses move freely in a barycentric inertial frame in the figure-eight example. In the planar Earth–Moon circular restricted three-body problem (CR3BP), two primaries move on prescribed circular orbits and a test particle has zero back reaction. The figure eight provides a closure and symmetry check. The restricted problem provides a fixed-energy surface on which nearby initial conditions can be compared.

## The figure eight as a time-shift symmetry

Use $G=m_A=m_B=m_C=1$. The governing equation is

$$
\ddot{\mathbf q}_i=\sum_{j\ne i}\frac{\mathbf q_j-\mathbf q_i}{\|\mathbf q_j-\mathbf q_i\|^3}.
$$

The initial coordinates are $\mathbf q_A=(-0.97000436,0.24308753)$, $\mathbf q_B=-\mathbf q_A$, and $\mathbf q_C=0$. The two outer bodies start with $\mathbf v_A=\mathbf v_B=(0.4662036850,0.4323657300)$ and the central body starts with $\mathbf v_C=-2\mathbf v_A$. Thus both the center of mass and the total momentum start at zero. Each pair force cancels in the sum of momenta, so this choice fixes the center of mass throughout the exact solution. The initial total angular momentum also vanishes because the two opposite outer positions carry the same velocity.

With $T=6.32591398$ TU, the choreography obeys $\mathbf q_B(t)=\mathbf q_A(t+T/3)$ and $\mathbf q_C(t)=\mathbf q_A(t+2T/3)$ modulo $T$. The same three positions recur with cyclically permuted labels every third of a period. In particular,

$$
d_{AB}(t+T/3)=d_{BC}(t),\qquad
d_{BC}(t+T/3)=d_{CA}(t),\qquad
d_{CA}(t+T/3)=d_{AB}(t).
$$

`figure_eight` uses dots, squares, and diamonds for simultaneous positions, with colored trails immediately preceding each sampled time. The lower panels show the cyclic exchange and the location mismatch after time shifting. Closure is measured independently as $\|X(T)-X(0)\|_2$ for the full packed position and velocity state. The shift residual uses interpolated positions on a common 721-point time grid. Both tests include the effects of the rounded published-orbit approximation, the rounded period and numerical integration. The existence theorem for a choreography and the numerical accuracy of this tabulation are separate results. See Chenciner and Montgomery, [*A Remarkable Periodic Solution of the Three-Body Problem in the Case of Equal Masses*](https://doi.org/10.2307/2661357).

## Rotating coordinates and the Jacobi integral

Set the primary separation, total primary mass and orbital angular speed to one. A distance unit (DU) is one primary separation and a time unit (TU) is the primary orbital period divided by $2\pi$. These scales are independent of the normalization in the figure-eight problem. With mass fraction $\mu=m_2/(m_1+m_2)$ the primary positions are $(-\mu,0)$ and $(1-\mu,0)$. The lab reads $\mu$ from the bundled JPL periodic-orbit fixture.

Define $r_1^2=(x+\mu)^2+y^2$, $r_2^2=(x-1+\mu)^2+y^2$, and

$$
\Omega(x,y)=\tfrac12(x^2+y^2)+\frac{1-\mu}{r_1}+\frac{\mu}{r_2}.
$$

In the rotating frame $\ddot x=2\dot y+\Omega_x$ and $\ddot y=-2\dot x+\Omega_y$. The quadratic term in $\Omega$ supplies centrifugal acceleration. The velocity-dependent terms are perpendicular to the velocity, so dotting the acceleration with $\mathbf v$ gives $\mathbf v\cdot\dot{\mathbf v}=\mathbf v\cdot\nabla\Omega$. Consequently

$$
\frac{d}{dt}\left(2\Omega-\|\mathbf v\|^2\right)=0,
\qquad C_J=2\Omega-\|\mathbf v\|^2.
$$

The rotating canonical momenta are $p_x=v_x-y$ and $p_y=v_y+x$. Substitution into

$$
H=\tfrac12(p_x^2+p_y^2)+yp_x-xp_y-\frac{1-\mu}{r_1}-\frac{\mu}{r_2}
$$

gives $H=-C_J/2$. The accessible region in position space satisfies $2\Omega\ge C_J$. Its zero-velocity boundary can change topology as $C_J$ passes a saddle value. For the bundled mass ratio the values at $L_1$, $L_2$, and $L_3$ are approximately $3.1883$, $3.1722$, and $3.0121$. At $C_J=3.05$ the $L_1$ and $L_2$ necks are open and the $L_3$ neck is closed. A particle can reach the exterior via the open necks and later reach negative $x$. The sign at a large-radius exit identifies a hemisphere of the diagnostic circle, rather than the neck traversed earlier.

## From a four-dimensional flow to a two-dimensional map

The planar state has four coordinates. Fixing $C_J$ and imposing $y=0$ adds two scalar constraints. Selecting the ascending sheet gives

$$
\Sigma_C^+=\{(x,0,v_x,v_y): v_y=\sqrt{2\Omega(x,0)-C-v_x^2}>0\}.
$$

This equation specifies both the launch grid and the coordinates $(x,v_x)$ of the return map. A nonpositive radicand gives no transverse ascending state. Starting exactly at a primary singularity also gives no section state. The initial point at $t=0$ is excluded from the return data. For each later sign bracket $y_n<0\le y_{n+1}$, the propagator interpolates the full state with a cubic Hermite polynomial. In particular, with step $h$ and $s=(t-t_n)/h$,

$$
X(s)=(2s^3-3s^2+1)X_n+(s^3-2s^2+s)h f_n
     +(-2s^3+3s^2)X_{n+1}+(s^3-s^2)h f_{n+1}.
$$

Find a zero of its $y$ component and retain crossings with $v_y>0$. The same interpolant orders inward collision and outward exit crossings. A terminal event stops the map trajectory. The algorithm requires an endpoint bracket and can miss an even number of crossings within an accepted step.

The section inherits area preservation wherever the Hamiltonian return map is defined. On $y=0$, $p_x=v_x$, and the pullback of $dx\wedge dp_x+dy\wedge dp_y$ reduces to $dx\wedge dv_x$. The extra term from differentiating the return time vanishes on the fixed-energy surface because the Hamiltonian vector field contracted with the symplectic form is proportional to $dH$. A periodic orbit yields a finite cycle of section points. On a quasiperiodic invariant torus, its section typically traces one or more invariant curves. The layered sampling around the Moon is consistent with such an island. Sparse off-island points can include short transients as well as irregular returns. The lab plots them without connecting points across seeds or declaring individual asymptotic classifications.

## Stretching, finite-time rates, and the QR volume check

The tangent perturbation solves $\dot\xi=A(X(t))\xi$, where $A=Df$. Its solution is $\xi(t)=\Phi(t)\xi(0)$ with $\dot\Phi=A\Phi$. For three spatial coordinates and three velocities,

$$
A=\begin{pmatrix}0&I\\ \nabla^2\Omega&B\end{pmatrix},\qquad
B=\begin{pmatrix}0&2&0\\-2&0&0\\0&0&0\end{pmatrix}.
$$

Here the spatial potential adds the centrifugal term only in $x$ and $y$ and uses three-dimensional distances. For a primary of mass fraction $m_j$ and displacement $\mathbf d_j$, the Hessian contribution is $m_j(3\mathbf d_j\mathbf d_j^\mathsf{T}/r_j^5-I/r_j^3)$. The nominal stretching sample is planar, while its QR basis includes out-of-plane perturbations. This accounts for six reported QR rates even though the atlas section has two coordinates.

The Benettin trajectory-pair calculation approximates one tangent vector by advancing a reference trajectory and a companion with $\|\delta X\|=\epsilon$. If the distance before the $k$th reset is $d_k$, record $\ell_k=\log(d_k/\epsilon)$, rescale the difference by $\epsilon/d_k$, and accumulate

$$
\lambda_T=\frac{1}{T}\sum_k\ell_k,\qquad
e^{T\lambda_T}=\prod_k d_k/\epsilon.
$$

The product reconstructs accumulated stretch along the propagated and repeatedly normalized direction. It differs from the physical separation of two uninterrupted trajectories once the latter leaves the linear regime. The phase-space Euclidean norm treats nondimensional positions and velocities as coordinates. Changing their relative weighting can change finite-time values. The atlas companion initially shifts $v_x$ alone, so the reported FTLE uses an ambient perturbation that can change $C_J$ by $O(\epsilon)$. The fixed-$C_J$ restriction applies to the nominal launches. A smaller perturbation and more frequent resets probe dependence on the finite-difference approximation. Very small offsets increase subtractive cancellation, whereas excessively long reset windows can leave the linear regime.

For a circular Kepler orbit, a perturbation of semimajor axis alters the angular frequency by $\delta n\simeq-3n\,\delta a/(2a)$. Hence phase shear can grow linearly in time and produce a positive running log rate of order $\log(T)/T$ over a finite window despite its zero asymptotic exponential rate. The `ftle` plate shows the circular control alongside the restricted sample and its refinement. The individual ratios $d_k/\epsilon$ display contractions as well as expansions. A finite-time sample with a positive rate describes stretching over the measured interval.

For the spectrum, start each segment with an orthogonal basis $Q_{k-1}$ and propagate it using the variational equations. Factor $\Phi_k Q_{k-1}=Q_k R_k$ and accumulate each $\log|R_{k,jj}|$. The reported columns follow the QR basis order and are not the sorted logarithms of the singular values of one total finite-time transition matrix. Since $\mathrm{tr}\,A=0$, Jacobi's determinant formula yields

$$
\frac{d}{dt}\log|\det\Phi|=\mathrm{tr}\,A=0,\qquad
\sum_j\lambda_{T,j}=\frac{1}{T}\sum_k\log|\det R_k|\approx 0.
$$

The volume check is sensitive to some variational integration errors even when individual rates vary sharply. Its success alone cannot bound each rate's error. The lab uses OrbitLab's embedded RK pair for the two finite-difference trajectories and Octave `ode45` for the variational segments. See Benettin et al. for the [theory](https://doi.org/10.1007/BF02128236) and [numerical method](https://doi.org/10.1007/BF02128237).

## Escape, absorption, and resolution

The atlas launches one state per regular $(x,v_x)$ sample. A vectorized RK4 loop steps only trajectories still active. It tests these outcomes in order. A sampled point at or below a configured primary radius is absorbed. Otherwise a state at $r\ge2$ DU with $xv_x+yv_y>0$ is classified by the sign of $x$. A state that reaches the horizon without either event is recorded as unresolved. Numerical failure and lack of an admissible initial state have separate codes. The radii $0.025$ and $0.015$ DU are chosen model thresholds for Earth and Moon, respectively. A finite-radius outward crossing is an operational escape label. A permanent escape claim would require additional analysis of the exterior orbit.

The atlas detects events at step endpoints. RK4 force evaluations inside half a collision radius use that half-radius as a denominator floor to keep intermediate stage evaluations finite. The dynamics outside the collision radius are the original point-primary equations. A single step can still skip a grazing collision or perturb the fate of a near-boundary trajectory. The atlas stores peak $|C_J(t_n)-C_J(0)|$ over active samples before absorption or exit. A small Jacobi residual measures consistency with the energy surface and can coexist with a wrong terminal classification.

For $N$ samples, $M$ full time steps and $N_k$ active columns at step $k$, the batch costs $O(\sum_k N_k)$ operations and $O(N)$ working storage. The worst case is $O(NM)$. A companion trajectory per active sample gives the survivor FTLE. The reset interval is held fixed under step halving so that the comparison changes the integration step without also changing the measurement times.

The selected collision and escape pair moves one cell in $x$ at the same $C_J$ and $v_x$. The constraint gives the local derivative

$$
\left.\frac{\partial v_y}{\partial x}\right|_{C_J,v_x}=\frac{\Omega_x(x,0)}{v_y}.
$$

Thus the neighboring launch cells generally differ in both $x$ and $v_y$. The two states are re-integrated with adaptive tolerances and interpolated terminal events on the unclipped field. The check compares adaptive event types at two resolutions and measures the shift of the event times. The separation plot tracks $\|\mathbf r_b(t)-\mathbf r_a(t)\|_2$ against its initial value $|x_b-x_a|$ until the first terminal event. This is an uninterrupted position-space measurement. The FTLE uses periodically renormalized position and velocity perturbations.

The `refinement` plate compares three effects on identical local coordinates. The first panel compares endpoint labels at $h$ and $h/2$ wherever both runs have usable labels. The second compares the finer grid with nearest-neighbor reconstruction from every fourth grid point, including the final endpoint. The third marks cells whose recorded event would be censored at half the horizon. It is extracted from the same trajectory batch, so the effect of time horizon is isolated from a change to the step grid. The numerical archive retains the full scalar ranges. For display the FTLE map caps the top percentile of finite values, with an upper limit of at least $0.5$ TU$^{-1}$, and the Jacobi map clips $-\log_{10}|\Delta C_J|$ to $[3,12]$.

For an integer grid offset $j$, `boundary_structure` estimates

$$
U(j\,\Delta x)=\frac{\#\{(i,k):B_{i,k}\ne B_{i,k+j}\}}{\#\{(i,k):\text{both outcomes comparable}\}}.
$$

Here $B$ is the finite-time label and the comparison holds $v_x$ fixed. The horizontal separations are powers of two times $\Delta x$. If the boundary had an isotropic uncertainty law $U(\epsilon)\propto\epsilon^\alpha$ across a resolved scale range on a two-dimensional section, the corresponding box dimension would be related to $2-\alpha$. This directional, finite-horizon sample provides scale-dependent evidence of interleaving. Fitting a dimension would also require direction, resolution, horizon, and numerical-error controls across multiple decades. See the [experiment guide](../../experiments/04_chaos/README.md) for commands and the [verification record](../../experiments/04_chaos/expected_results.md) for measured tolerances.
