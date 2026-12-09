# Time Integration of Kepler Orbits

The [Integrator Lab](../../experiments/02_integrators/README.md) isolates four questions that give different answers on the same force law. How fast does a fixed-time error decrease? How much work buys a given accuracy? Does an integration retain the orbit's geometry over many revolutions? How close is a step to an instability? This chapter derives the quantities used by the atlas.

## Scaling and the Continuous Flow

With length unit $d$, set the time unit to $\sqrt{d^3/\mu}$ and the velocity unit to $d/\mathrm{TU}$. In these units $\mu=1$. The relative position and specific momentum satisfy

$$
\dot q=p,\qquad \dot p=-q/\|q\|^3,
\qquad H(q,p)=\tfrac12 p\cdot p-\|q\|^{-1}.
$$

Hamilton's equations give $\dot H=\nabla_q H\cdot\nabla_p H-\nabla_p H\cdot\nabla_q H=0$. The angular momentum $\mathbf L=q\times p$ is constant since $p\times p=0$ and the force is parallel to $q$. For the unit circular initial data $q_0=(1,0,0)$, $p_0=(0,1,0)$, the solution is $q(t)=(\cos t,\sin t,0)$ and the period is $2\pi$. The eccentric order test fixes the periapsis radius to 1 DU. The periapsis stress test fixes the semimajor axis to 1 DU. Both conventions are explicit because the dynamical time and the numerical answer depend on this length scale.

## Splitting and Discrete Geometry

Split $H=T(p)+V(q)$. The exact flows of the two parts are a drift $D_h:(q,p)\mapsto(q+hp,p)$ and a kick $K_h:(q,p)\mapsto(q,p-h\nabla V(q))$. For either flow, the derivative has a shear form

$$
D D_h=\begin{bmatrix}I&hI\\0&I\end{bmatrix},\qquad
D K_h=\begin{bmatrix}I&0\\-h\nabla^2 V&I\end{bmatrix}.
$$

For $J=\begin{bmatrix}0&I\\-I&0\end{bmatrix}$, substitution gives $M^TJM=J$ because both shear blocks are symmetric. Compositions therefore preserve the canonical symplectic form. On a central-force problem, a kick changes angular momentum by $-h q\times\nabla V=0$, and a drift changes it by $h p\times p=0$. This explains the small angular-momentum errors of symplectic Euler and the splitting methods in the circular experiment. Their remaining angular-momentum errors accumulate from floating-point operations.

| Map, rightmost applied first | Method | Order | Force calls per step here |
| --- | --- | ---: | ---: |
| $D_hK_h$ | Symplectic Euler | 1 | 1 |
| $K_{h/2}D_hK_{h/2}$ | Velocity Verlet | 2 | 2 |
| $D_{h/2}K_hD_{h/2}$ | Leapfrog | 2 | 1 |
| $S_{ah}S_{bh}S_{ah}$, with $S_h$ the Verlet map | Yoshida 4 | 4 | 6 |

The inverse of a drift or kick uses the negative step. The palindromic maps satisfy $S_{-h}=S_h^{-1}$ since reversing the factor order gives the same pattern. Symplectic Euler's inverse reverses the drift and kick order, so running that same implementation backward produces a nonzero mismatch. In a formal flow expansion of Verlet, symmetry leaves only odd powers in $\log S_h=hA+h^3B+O(h^5)$. In the symmetric product $S_{ah}S_{bh}S_{ah}$, the first- and third-order coefficients are $(2a+b)A$ and $(2a^3+b^3)B$. Set $2a+b=1$ and $2a^3+b^3=0$ to obtain $a=1/(2-2^{1/3})$ and $b=1-2a$. Cancellation through order four yields the fourth-order method in [`integration_step.m`](../../src/integrators/integration_step.m). The negative middle stage is an internal substep and can probe positions or times outside the macrostep's forward traversal.

Under the smooth, sufficiently small fixed-step assumptions of backward error analysis, the symplectic map approximately follows a modified Hamiltonian $\widetilde H=H+h^pH_p+\cdots$. A truncated modified Hamiltonian explains an oscillation of size comparable to $h^p$ in the original $H$ over suitable times. The phase can still accumulate an $O(h^p t)$ error if the modified flow has a frequency error of that order. Conservation and phase therefore answer separate questions. Circular initial conditions can suppress leading terms in an invariant, so the order fit uses an eccentric trajectory and a direct state error.

## Fixed-Time Order and Work

Suppose $\Phi_h$ makes a local error $O(h^{p+1})$ on a smooth trajectory and perturbations grow by at most a factor $1+Lh$ per step. With identical initial states, the global error satisfies $e_{n+1}\leq(1+Lh)e_n+Ch^{p+1}$. Summing the geometric series for $nh=T$ gives an $O(h^p)$ bound at fixed $T$. Away from a symmetry cancellation, an actual endpoint error often satisfies $E(h)\simeq Ch^p$. Taking logs makes $p$ the slope. The ratio $\log_2[E(h)/E(h/2)]$ checks the slope locally before a least-squares fit is interpreted.

The benchmark evaluates all eight update maps on exactly the same nodes, with $T=1.1$ TU and $h=T/N$ for $N=24,48,96,192,384,768$. The Dormand–Prince fifth-order advance is evaluated directly in this fixed-grid experiment. Its fifth-order error reaches the floating-point floor on the finest grids. The reported fit uses $N=48,96,192$ for every method. The reference position is computed by [universal Kepler propagation](kepler.md#universal-variables).

Force calls count each evaluation in the implemented update, including the unused embedded stage of the RK45 fixed-grid comparison. Velocity Verlet currently evaluates both kicks in each step, so its count reflects that implementation. Timings measure the same fixed-grid loop using the median of three trials. The Pareto frontier keeps points for which there is no sampled setting with lower or equal work and lower or equal error, with at least one strict inequality. The atlas computes two such frontiers, one for force calls and one for wall time. An error budget of $\varepsilon$ restricts the choice to runs with $E(h)\leq\varepsilon$. The fastest and the fewest-call settings can differ.

## An Oscillator as a Stability Probe

For $\ddot q=-\omega^2 q$, use $(q,u)$ with $u=v/\omega$ and $z=h\omega$. Exact advance over one step is a rotation. The following matrices result by substituting the linear force in each update or multiplying its shear factors:

$$
A_{\rm E}=\begin{bmatrix}1&z\\-z&1\end{bmatrix},\qquad
A_{\rm SE}=\begin{bmatrix}1-z^2&z\\-z&1\end{bmatrix},\qquad
A_{\rm V}=\begin{bmatrix}1-z^2/2&z\\-z(1-z^2/4)&1-z^2/2\end{bmatrix}.
$$

The Euler modulus is $\sqrt{1+z^2}>1$ for every $z\ne0$. For the last two maps, $\det A=1$ and $\mathrm{tr}(A)=2-z^2$. The characteristic equation $\lambda^2-\mathrm{tr}(A)\lambda+1=0$ has conjugate roots of unit modulus for $0<z<2$. At $z=2$ the repeated root is $-1$ and these matrices have a Jordan block, so generic iterates can grow linearly even at spectral radius one. Above the boundary the roots are real and reciprocal and one grows exponentially. Kick-drift-kick Verlet preserves $u^2+(1-z^2/4)q^2$ exactly in exact arithmetic. This quadratic form is positive definite for $z<2$, degenerate at $z=2$ and indefinite above it. The phase portrait shows the narrow and broad ellipses of the same map below the boundary and the unstable iteration above it on the same axis scales.

Below the boundary, the Verlet eigenvalues are $e^{\pm i\theta}$ with $\cos\theta=1-z^2/2$. Thus $\theta=2\arcsin(z/2)=z+z^3/24+O(z^5)$. Over time $t=nh$ the map accumulates an extra phase of $n(\theta-z)=t\omega^3h^2/24+O(th^4)$ at fixed $\omega$. This calculation exhibits how a stable map can preserve a quadratic invariant and run on a shifted clock. The sign and coefficient are specific to the oscillator. The nonlinear circular Kepler run measures its phase directly.

For an explicit Runge–Kutta method applied to $\dot y=\lambda y$, the step multiplies $y$ by its stability polynomial $R(h\lambda)$. Thus the oscillator growth is $|R(iz)|$. Midpoint has $R(w)=1+w+w^2/2$ and $|R(iz)|^2=1+z^4/4$. Classical RK4 uses the degree-four Taylor polynomial and $|R(iz)|^2=1+z^6(z^2-8)/576$, yielding the upper boundary $\sqrt8$. For Dormand–Prince the experiment brackets the crossing of $|R(iz)|=1$. For the Yoshida map it uses $|\mathrm{tr} A|=2$, since $\det A=1$ still holds. The numerical code obtains each matrix by advancing the two coordinate basis vectors. The thresholds characterize the specified fixed-step oscillator maps.

## Adaptive Steps near Periapsis

The fifth- and fourth-order Dormand–Prince formulas share the internal slopes $k_j$. If their weights are $b_j$ and $\hat b_j$, the embedded defect is $d=h\sum_j (b_j-\hat b_j)k_j$. The lower-order local error is of size $O(h^5)$, so the controller estimates

$$
\eta=\sqrt{\frac1m\sum_{j=1}^{m}
  \left(\frac{d_j}{\mathrm{atol}+\mathrm{rtol}\max(|y_j|,|y^{\rm trial}_j|)}\right)^2}.
$$

The step is accepted when $\eta\leq1$. The next magnitude is multiplied by $0.9\eta^{-1/5}$ with clipping to $[0.1,5]$ and the configured maximum. Rejected trials count toward work even though they have no output position. Step spacing in the atlas is taken between accepted timestamps, with the point at the time midpoint of the step. An accepted local defect does not directly bound the final global position error.

For $a=1$ and $e=0.95$, $r_p=a(1-e)=0.05$ and vis-viva gives $v_p=\sqrt{2/r_p-1/a}=\sqrt{39}$. The ratio $\tau_p=r_p/v_p\simeq0.0080$ TU estimates the time to move by one local radius. A fixed step of $0.15$ TU spans nearly nineteen such timescales. The stress figure shows which accepted samples follow the rapidly turning orbit and whether the adaptive controller resolves the passage. The benchmark computes position residuals at each method's own times against Kepler propagation. Octave's `ode45` supplies a separate implementation for checking the analytic reference.

## Separating Radius, Phase, and Invariants

For the circular control, let $R_h(t)=\|q_h(t)\|$ and $\phi_h(t)=\operatorname{unwrap}(\operatorname{atan2}(y_h,x_h))-t$. The position error separates exactly as

$$
\|q_h-q\|^2=(R_h-1)^2+4R_h\sin^2(\phi_h/2).
$$

The first term measures shape and the second measures where the method places the body on the orbit. The unwrapped phase measures the accumulated clock error across revolutions, even once the instantaneous position error wraps around. Unwrapping assumes that adjacent output angles differ by less than $\pi$. The published integrations retain outputs at intervals no greater than 0.25 TU. Histories store signed and absolute normalized changes in energy and $L_z$, as well as the radial and angular errors. Figures use absolute changes for logarithmic comparisons and show values below machine epsilon at the display floor. The 100- and 1,000-period validation tables report sampled peaks and terminal phase. These values characterize the specified experiment, including its fixed-step and adaptive settings.

The [benchmark implementation](../../benchmarks/integrator_accuracy.m), [long-run diagnostics](../../benchmarks/long_term_stability.m), and [integrator verification record](../../experiments/02_integrators/expected_results.md) give the computation, settings and measurements. The algorithm references are [Yoshida (1990)](https://doi.org/10.1016/0375-9601(90)90092-3) and [Dormand and Prince (1980)](https://doi.org/10.1016/0771-050X(80)90013-3).
