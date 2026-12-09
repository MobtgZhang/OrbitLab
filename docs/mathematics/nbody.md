# Newtonian N-Body Dynamics

[Experiment and figure guide](../../experiments/03_nbody/README.md) · [Measured results](../../experiments/03_nbody/expected_results.md) · [Time integration](integration.md)

## From the pair potential to the equations of motion

An isolated system in an inertial Cartesian frame has masses $m_i>0$, positions $\mathbf r_i$, and canonical momenta $\mathbf p_i=m_i\mathbf v_i$. Its Hamiltonian is

$$
H=T+U_\epsilon,\qquad
T=\sum_i\frac{\|\mathbf p_i\|^2}{2m_i},\qquad
U_\epsilon=-\sum_{i<j}\frac{Gm_im_j}{(r_{ij}^2+\epsilon^2)^{1/2}},
\qquad r_{ij}=\|\mathbf r_i-\mathbf r_j\|.
$$

Each unordered pair appears once. Differentiating its potential gives
$\nabla_i U_{ij}=Gm_im_j(\mathbf r_i-\mathbf r_j)/(r_{ij}^2+\epsilon^2)^{3/2}$.
Hamilton's equations, $\dot{\mathbf r}_i=\partial H/\partial\mathbf p_i$ and
$\dot{\mathbf p}_i=-\partial H/\partial\mathbf r_i$, then give

$$
\ddot{\mathbf r}_i=G\sum_{j\ne i}m_j
\frac{\mathbf r_j-\mathbf r_i}{(r_{ij}^2+\epsilon^2)^{3/2}}.
$$

The lab uses $\epsilon=0$ for the binary, planetary, lunar and scattering studies. For the cluster, $\epsilon>0$ changes the short-range interaction. The pair force approaches a linear restoring force for $r\ll\epsilon$, with coefficient $Gm_im_j/\epsilon^3$. Its magnitude relative to Newtonian gravity is $(1+\epsilon^2/r^2)^{-3/2}$, which is $1/(2\sqrt 2)$ at $r=\epsilon$ and approaches one far away. Energy must use the same softened potential as the acceleration.

A massless particle is evolved using the acceleration equation, the finite limit after cancellation of its inertial mass. It has zero weight as a source and in the massive system's invariants. The expression $\|\mathbf p\|^2/(2m)$ in the massive Hamiltonian is defined only for positive masses.

## Conservation and the center of mass

For time-independent $U_\epsilon$,

$$
\frac{dH}{dt}=\sum_i\mathbf v_i\cdot(m_i\mathbf a_i+\nabla_i U_\epsilon)=0.
$$

Write $\mathbf F_{ij}$ for the force on $i$ due to $j$. The pair contributes $\mathbf F_{ij}+\mathbf F_{ji}=0$ to $\dot{\mathbf P}$, and $(\mathbf r_i-\mathbf r_j)\times\mathbf F_{ij}=0$ to $\dot{\mathbf L}$, since the force is central. Thus

$$
\mathbf P=\sum_i m_i\mathbf v_i,\qquad
\mathbf L=\sum_i m_i\mathbf r_i\times\mathbf v_i,\qquad
\mathbf R(t)=\frac{\sum_i m_i\mathbf r_i(t)}{M}
          =\mathbf R(0)+\frac{\mathbf P(0)}{M}t,
\qquad M=\sum_i m_i.
$$

The translation $\boldsymbol\rho_i=\mathbf r_i-\mathbf R$ and the boost $\dot{\boldsymbol\rho}_i=\mathbf v_i-\mathbf P/M$ leave pair separations and accelerations invariant. The kinetic energy separates into center-of-mass motion and internal motion because $\sum_i m_i\dot{\boldsymbol\rho}_i=0$. Angular momentum separates as $\mathbf L=\mathbf R\times\mathbf P+\sum_i m_i\boldsymbol\rho_i\times\dot{\boldsymbol\rho}_i$.

The velocity Verlet kick adds equal and opposite pair impulses along each pair separation, preserving $\mathbf P$ and $\mathbf L$ in exact arithmetic for symmetric forces. The drift changes $\mathbf L$ by $h\sum_i m_i\mathbf v_i\times\mathbf v_i=0$. Energy still varies with step size. This explains why conservation of momentum can be near roundoff while orbital positions have visible phase error. Near a zero initial invariant, measure an absolute error or use a fixed physical scale. The binary plot uses one normalized momentum unit and one DU as fixed scales for linear momentum and center-of-mass errors. It scales angular momentum by the exact internal value $1/4$.

## Exact circular binary

For $\mathbf r=\mathbf r_2-\mathbf r_1$, subtract the two equations with $\epsilon=0$ to get $\ddot{\mathbf r}=-GM\mathbf r/r^3$. In the center-of-mass frame,

$$
\boldsymbol\rho_1=-\frac{m_2}{M}\mathbf r,\qquad
\boldsymbol\rho_2=\frac{m_1}{M}\mathbf r.
$$

At constant separation $a$, circular balance gives $n^2a=GM/a^2$ and period $2\pi/n$. Choose orthonormal in-plane directions $\mathbf e_1=(1,0,0)$ and $\mathbf e_2=(0,\cos i,\sin i)$. The experiment uses $G=M=a=1$, equal masses, $i=45^\circ$, and $n=1$, so

$$
\mathbf r_{1,2}(t)=\mathbf R(0)+t\mathbf V
             \mp\tfrac12(\mathbf e_1\cos t+\mathbf e_2\sin t).
$$

The reference includes the same tilt, translation and boost as the simulation. On grids with 56 to 448 steps per period, the lab measures $\max_{t,i}\|\mathbf r_{i,h}(t)-\mathbf r_{i,\mathrm{exact}}(t)\|$ over four periods. A fit of $\log(\mathrm{error})$ against $\log h$ estimates the global order. The two-body reduction also gives an exact Earth–Moon relative trajectory when the other planets and Sun are omitted. That control has $\mu=G(m_E+m_M)$ and uses the same relative initial state as the full model.

In the inertial figure each chord joins $\mathbf r_1(t_k)$ to $\mathbf r_2(t_k)$ at the same sampled time. The chord vector has constant magnitude $a$ in the exact solution, and the midpoint $(\mathbf r_1+\mathbf r_2)/2$ is $\mathbf R(t_k)$ for equal masses. Orthographic projection is linear, so the midpoint property survives projection even though a tilted chord may appear shorter. After subtracting $\mathbf R(t)$, both points trace a common circle of radius $a/2$ in the panel facing the orbital plane. The displacement panel resolves the linear law $R_\alpha(t)-R_\alpha(0)=V_\alpha t$ into its three Cartesian components.

## Solar tides and ephemeris comparisons

Let $\mathbf x=\mathbf r_M-\mathbf r_E$ and $\mathbf D=\mathbf r_S-\mathbf r_E$, where the subscripts denote Moon, Earth and Sun. Subtracting the equations for the Earth and Moon yields a solar contribution

$$
\mathbf a_{M,S}-\mathbf a_{E,S}=Gm_S
\left(\frac{\mathbf D-\mathbf x}{\|\mathbf D-\mathbf x\|^3}
      -\frac{\mathbf D}{\|\mathbf D\|^3}\right)
=\frac{Gm_S}{D^3}\bigl(3\hat{\mathbf D}\hat{\mathbf D}^{\mathsf T}-I\bigr)\mathbf x
 + O\left(\frac{Gm_S\|\mathbf x\|^2}{D^4}\right).
$$

The matrix follows by differentiating $\mathbf D/\|\mathbf D\|^3$. Its eigenvalues are $2,-1,-1$ after division by $Gm_S/D^3$. The differential force stretches along the Sun line and compresses perpendicular to it. For $D=1$ AU and $\|\mathbf x\|=384{,}400$ km, the scale $Gm_S\|\mathbf x\|/D^3$ is about $1.5\times10^{-5}$ m/s². Over several lunations it alters the Moon's phase and range. The plot compares both the scalar separation $\|\mathbf x\|$ and the vector difference $\|\mathbf x_{\rm full}-\mathbf x_{\rm isolated}\|$.

The DE421 fixtures are geometric Sun-centered Ecliptic J2000 states in km and km/s at TDB Julian dates. To initialize the solver, subtract the mass-weighted position and velocity and transform to AU, Julian years, and solar masses. In these units $G=GM_\odot(365.25\cdot86400)^2/\mathrm{AU}_{\mathrm{km}}^3$. When comparing at a later tabulated date, subtract the numerically propagated Sun's state and convert back to km and km/s. Time interpolation uses the propagated positions and velocities as Hermite endpoint data. The tightened run halves the step cap and divides both tolerances by eight. At the same DE421 dates it measures two quantities,

$$
e_{\rm DE421}=\|\mathbf r^{\rm helio}_{\rm tight}-\mathbf r_{\rm DE421}\|,qquad
e_{\rm refine}=\|\mathbf r^{\rm helio}_{\rm tight}-\mathbf r^{\rm helio}_{\rm base}\|.
$$

The latter includes sensitivity to time interpolation and is a refinement indicator. DE421 incorporates physical effects and ephemeris modeling beyond the lab's ten Newtonian point masses, including relativistic terms and lunar dynamics. The two curves give evidence about numerical sensitivity and model discrepancy without assigning the discrepancy to an individual omitted effect. The available dates limit the comparison, even when the propagated trajectories continue beyond the bundled table. [DE421 report](https://ipnpr.jpl.nasa.gov/progress_report/42-178/178C.pdf)

## A massless particle in the field of a circular binary

Write $\Phi(\mathbf x,t)=-\sum_{j=1}^2Gm_j/\|\mathbf x-\mathbf r_j(t)\|$. Its specific inertial energy satisfies $\dot e=\partial_t\Phi$, where $e=\|\mathbf v\|^2/2+\Phi$. The potential rotates rigidly with frequency $n$ and depends on azimuth $\phi$ through $\phi-nt$. Since the torque per unit mass is $\dot\ell_z=-\partial_\phi\Phi$, it follows that $\dot e=n\dot\ell_z$. Consequently

$$
J=e-n\ell_z
 =\tfrac12\|\dot{\mathbf x}_{\rm rot}\|^2+\Phi-
           \tfrac12n^2(x^2+y^2).
$$

The second equality follows by substituting
$\mathbf v=\dot{\mathbf x}_{\rm rot}+n\hat{\mathbf z}\times\mathbf x$
in rotating coordinates. In the lab's circular normalization, $n=1$ and the CR3BP Jacobi constant is $-2J$. The two inertial changes therefore overlay to within numerical error, even through a strong close approach.

For each primary let $\mathbf d=\mathbf x-\mathbf r_j$. An inward crossing of $g_c=\|\mathbf d\|-r_c$ stops the calculation. An upward crossing of $g_p=\mathbf d\cdot\dot{\mathbf d}$ marks a local minimum of distance, since $d(\|\mathbf d\|^2/2)/dt=g_p$. The smallest event or endpoint distance is reported, alongside the sampled minimum. The propagator brackets sign changes over accepted steps and uses cubic Hermite interpolation of the state to refine roots. Step-size refinement checks the nominal event. Grazing contacts or several crossings within a step can escape an endpoint sign check. The launch-height scan uses a fixed time horizon and labels survivors beyond radius $4$ DU and moving outward at that time. These labels describe finite-time motion.

The magnified nominal encounter uses $\mathbf d(t)$ as its trajectory and centers the collision disk at $\mathbf d=0$. At the minimum $t_*$, the segment from the origin to $\mathbf d(t_*)$ has length $d_*$ and is perpendicular to the tangent $\dot{\mathbf d}(t_*)=\mathbf v(t_*)-\mathbf v_j(t_*)$. The distance plot marks the same event in time. The ratio $d_*/r_c$ compares the resolved distance directly to the collision threshold.

## Cluster collapse and the softened virial

For barycentric coordinates, define the moment $I=\sum_i m_i\|\boldsymbol\rho_i\|^2$. Differentiating twice gives

$$
\tfrac12\ddot I=2T_{\rm int}+W,\qquad
W=\sum_i \boldsymbol\rho_i\cdot\mathbf F_i
 =-\sum_{i<j}\frac{Gm_im_j r_{ij}^2}{(r_{ij}^2+\epsilon^2)^{3/2}}.
$$

Here the pair contribution is $(\boldsymbol\rho_i-\boldsymbol\rho_j)\cdot\mathbf F_{ij}$. For $\epsilon=0$, $W=U$. The softened force instead multiplies each potential contribution by $r_{ij}^2/(r_{ij}^2+\epsilon^2)$. This is why the lab plots $2T_{\rm int}/|W|$ and archives $2T_{\rm int}/|U_\epsilon|$ separately. The latter initializes the cluster at $0.25$. An instantaneous crossing of unity gives $\ddot I=0$ at that moment. A time-averaged virial statement additionally needs a bounded system and a negligible boundary term from averaging $\ddot I$.

The equal-mass cluster is sampled from a centered Gaussian and given a centered velocity draw rescaled to its initial energy ratio. Sort the three-dimensional radii $\|\boldsymbol\rho_i(t)\|$ in ascending order. The discrete radius enclosing a fraction $f$ of the mass is the $\lceil fN\rceil$-th value in this ordering. In a projected snapshot the dashed circle is the rim of the projected half-mass sphere. A point can project inside the circle while lying beyond the sphere along the line of sight. The gold markers use the three-dimensional ordering, with membership given by $\|\boldsymbol\rho_i\|\leq r_{0.5}$. The time plot marks $r_{0.5}(t_k)$ at the corresponding snapshot times, including its smallest stored value.

A half-step run controls time discretization. A second run doubles $\epsilon$ with identical initial positions and velocities, showing sensitivity to the force law. The softening figure shows the three $r_{0.5}$ curves and both absolute differences $|r_{0.5}^{\rm variant}(t)-r_{0.5}^{\rm baseline}(t)|$ at matched times. The logarithmic difference panel displays values below $10^{-6}$ DU at that floor.

## Evaluating the force

The exact force can be assembled with one kernel evaluation per unordered pair, or with broadcast arrays of all ordered displacements. Blocking a target batch of $B$ rows bounds the dominant arrays by $O(BN)$ while still evaluating $O(N^2)$ entries. For the octree, a cell of width $s$ and center of mass $\mathbf c$ replaces its bodies by a monopole of mass $M_c$ when $s/d<\theta$, where $d=\|\mathbf c-\mathbf r_i\|$. A node containing the target is always opened, and leaves sum explicitly. The opening ratio is dimensionless.

To see the order of the approximation, expand the kernel $\mathbf K(\mathbf c-\mathbf r_i+\boldsymbol\delta_j)$ about the cell centroid. The term linear in $\boldsymbol\delta_j=\mathbf r_j-\mathbf c$ cancels because $\sum_j m_j\boldsymbol\delta_j=0$. For an isolated distant cell with $d$ large compared with its radius, the first remaining term is quadrupolar and its relative magnitude is generally of order $(s/d)^2$. Cancellation between cells and a small total acceleration can enlarge a body's relative error. Tree traversals depend on the target and can violate exact pairwise momentum balance. The lab measures both the global norm ratio and per-body errors, and measures net force directly. [Barnes and Hut (1986)](https://doi.org/10.1038/324446a0)

[Implementation and benchmark protocol](../algorithms/methods.md#n-body-force-and-event-algorithms)
