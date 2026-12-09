# Numerical Methods

| Algorithm | Implementation |
| --- | --- |
| Fixed step | Euler, symplectic Euler, midpoint RK2, RK4, Velocity Verlet, drift-kick-drift Leapfrog, and Yoshida4. Fixed-step propagation divides the interval into equal steps. The three-stage Yoshida composition includes a negative substep. |
| Dormand–Prince | Seven stages produce a fifth-order advance and a fourth-order embedded error estimate. A component-scaled RMS defect drives rejection and step adjustment. The adjustment multiplier lies in `[0.1,5]`. |
| Kepler propagation | Scaled, bracketed Newton iteration inverts the elliptic clock. A bracketed universal-variable time equation produces Lagrange coefficients. Near zero, Stumpff functions are evaluated with a series. |
| N-body forces | Symmetric direct summation is quadratic. Full and blocked variants use broadcasting. An octree approximates a distant cell when its width is small relative to centroid distance. A cell containing the target is always opened. |
| Chaos | Benettin pairs are periodically rescaled after measuring their growth. Variational QR accumulates `log(abs(diag(R)))`. Escape atlas propagation batches active initial conditions. |
| Periodic orbits | Half-period shooting adjusts free initial coordinates and half-period. Its derivative combines STM columns and the flow at the terminal point. A full-period integration measures closure and Floquet multipliers. |
| Lambert | Universal `z` is bracketed by Stumpff singularities. For each multirevolution interval, the time minimum separates the two root branches. Lagrange coefficients recover endpoint velocities and independent propagation checks the terminal position. |
| Pareto | Flight time and parking-orbit impulse are compared together. A candidate is dominated when another has no larger objective and at least one smaller objective. Tied nondominated solutions are retained. |

## Inverting the Elliptic Clock

After retaining the whole-revolution offset and taking advantage of odd symmetry, `kepler_solver` solves $F(E)=m$ on $[0,\pi]$ for $m=|M_{\mathrm{principal}}|$. The derivative is

$$
F'(E)=(1-e)+2e\sin^2(E/2)>0.
$$

Near periapsis, evaluating $E-e\sin E$ directly subtracts nearly equal numbers. The solver uses $(1-e)E+e(E-\sin E)$ there, with the sine difference evaluated from its odd power series. The same expansion gives

$$
m\simeq (1-e)E+\frac{e}{6}E^3,
$$

which explains the transition from $E\sim m/(1-e)$ to $E\sim(6m/e)^{1/3}$. To keep tiny roots numerically resolvable, the iteration solves for a fraction of a problem-dependent upper bound. The linear bound is $m/(1-e)$. Since $1-\cos s=2\sin^2(s/2)\geq 2s^2/\pi^2$ on $[0,\pi]$, $F(E)\geq 2eE^3/(3\pi^2)$ gives a second bound. The implementation takes the minimum of $\pi$ and twice each bound, allowing for roundoff.

At each iteration, evaluate the scaled residual $F(E)/m-1$, update the bracket by its sign, and propose the Newton step. When the candidate leaves the bracket, use its midpoint. Iteration stops on a small scaled residual, loss of representable progress, or the iteration cap. Anomaly restoration preserves the revolution count at the resolution of the input floating-point number. The cost per input is constant per iteration. Parabolic Barker inversion is explicit in hyperbolic functions, while the hyperbolic clock uses a bracketed scalar solve.

```text
Reduce M to its signed principal value and keep the revolution offset.
Use m = |M_principal|. Return directly for e = 0 or m in {0, pi}.
Choose scale B from the analytic upper bounds and bracket E/B in [0, 1].
Start at fraction u = 1/2.
Repeat up to 64 times:
    Compute residual F(B*u)/m - 1 and test the relative tolerance.
    Narrow the bracket using the residual's sign.
    Update u with Newton's method, or with the bracket midpoint.
    Stop if the new fraction equals the current fraction in floating point.
Restore the sign and revolution offset in the returned anomaly.
```

Absolute residual measures backward error in mean anomaly. Relative residual divides by $m$ and exposes loss of small-time accuracy. The companion map of $dE/dM=1/F'(E)$ measures absolute sensitivity. For a small mean-anomaly perturbation $\delta M$, $\delta E\simeq\delta M/F'(E)$ locally. In particular, $dE/dM$ tends to $(1-e)^{-1}$ as $M\to0$, so high sensitivity can be intrinsic to the orbit even when the solver has a small backward error.

## Time Stepping and Geometric Structure

Classical RK4 forms four slopes at the start, two midpoints and the end. Its step uses the weighted mean $(k_1+2k_2+2k_3+k_4)/6$. For a smooth problem its one-step error is $O(h^5)$ and its fixed-time global error is $O(h^4)$. The eccentric benchmark fits $\log\|q_h(T)-q_{\mathrm{ref}}(T)\|$ against $\log h$ using 48, 96 and 192 steps. The slope is meaningful when truncation error dominates both reference error and rounding. The [integration chapter](../mathematics/integration.md) derives the global error bound and explains the adjacent-grid slopes, oscillator stability limits, and fixed-step reversibility experiment.

For $H(q,p)=T(p)+V(q)$ with quadratic kinetic energy, the exact $T$ subflow is a drift $q\gets q+h\nabla_p T$. The exact $V$ subflow is a kick $p\gets p-h\nabla_q V$. Each flow preserves the canonical two-form $\sum_j dq_j\wedge dp_j$, so their composition also preserves it. Velocity Verlet is the symmetric kick–drift–kick composition. Each central kick changes momentum parallel to position and each drift changes position parallel to momentum, so angular momentum is preserved in exact arithmetic. The two-form condition $D\Psi_h^T J D\Psi_h=J$ does not impose exact energy or phase. A small perturbation to the numerical orbital frequency can accumulate a secular phase error even with a small bounded energy oscillation.

If $S(h)$ is the symmetric second-order split, Yoshida's fourth-order composition is $S(w_1 h)S(w_0 h)S(w_1 h)$ with

$$
w_1=\frac{1}{2-2^{1/3}},\qquad w_0=\frac{-2^{1/3}}{2-2^{1/3}}.
$$

These satisfy $2w_1+w_0=1$ and $2w_1^3+w_0^3=0$, cancelling the cubic leading error in the symmetric composition. The negative middle substep makes the intermediate states unsuitable for the runner's forward event localization.

Dormand–Prince uses shared stage evaluations to compute a fifth-order state $y_5$ and embedded fourth-order state $y_4$. The controller scales $d=y_5-y_4$ componentwise by $\mathrm{atol}+\mathrm{rtol}\max(|y_n|,|y_5|)$ and accepts when the RMS of the scaled defect is at most one. An $O(h^5)$ defect implies a next-step factor proportional to the inverse fifth root of the estimate. This controls the local scaled defect. Global trajectory accuracy is measured independently.

For an event detected by endpoint signs, the cubic interpolant for $s=(t-t_n)/h$ is

$$
y(s)=(2s^3-3s^2+1)y_n+(s^3-2s^2+s)hf_n+(-2s^3+3s^2)y_{n+1}+(s^3-s^2)hf_{n+1}.
$$

The root finder operates on the event function evaluated on this curve. Event time error includes both interpolation and state error and grows when the section is nearly tangent to the flow. A short enough accepted step is needed to resolve multiple crossings. The Kepler period experiment uses a transverse ascending crossing and a fixed nondimensional step ceiling across the scale study.

Rescaling position by $a$ and time by $\sqrt{a^3/\mu}$ puts the ellipses at the same dimensionless initial state. This is why the step ceiling grows as $a^{3/2}$. A common fractional timing bias would preserve the slope of a log-log fit, so the experiment also checks the relative error of each measured period against its analytic value.

## Spatial Approximation and Boundary-Value Problems

The direct N-body method evaluates pair forces with $O(N^2)$ work and exploits the equal-and-opposite pair interactions. A fully broadcast implementation forms dense pair arrays. Blocking limits the temporary memory to $O(NB)$ for block size $B$. Barnes–Hut replaces a distant cell by its mass at its centroid when the width-to-distance ratio is below the opening angle. At the centroid the mass dipole vanishes, so higher moments control the remaining far-field error. The tree force is approximate and its target-dependent grouping need not preserve pairwise momentum cancellation. Tightening the opening angle trades runtime for accuracy, with worst-case work still quadratic.

For Lambert's boundary-value problem with endpoint lengths $r_1,r_2$ and transfer angle $\Delta\theta$, set $A=\sqrt{2r_1r_2}\cos(\Delta\theta/2)$ and use universal variable $z$. For $C(z)>0$ and positive $y$, the time equation is

$$
\begin{aligned}
y(z)&=r_1+r_2+A\frac{zS(z)-1}{\sqrt{C(z)}},\\
\sqrt\mu\,t(z)&=\left(\frac{y}{C(z)}\right)^{3/2} S(z)+A\sqrt y.
\end{aligned}
$$

Solve $t(z)=t_{\rm requested}$ on the selected branch, then compute $f=1-y/r_1$, $g=A\sqrt{y/\mu}$ and $\dot g=1-y/r_2$. The initial velocity is $(\mathbf r_2-f\mathbf r_1)/g$ and the final velocity is $(\dot g\mathbf r_2-\mathbf r_1)/g$. Collinear endpoints need a separate treatment. Near a multirevolution time minimum, two roots can coalesce and inversion is ill-conditioned. Forward propagation checks the delivered endpoint in configuration space.

The mission scan compares feasible grid points using dominance in flight time and parking-orbit cost. A point lies on the discrete Pareto front when no feasible point is at least as good in all included objectives and strictly better in one. The front depends on grid spacing, ephemeris coverage and the selected Lambert family.

For chaotic dynamics, a trajectory pair gives a finite-time growth estimate by repeatedly measuring separation and resetting it to a small prescribed length. Variational QR evolves a basis $Q$ under the tangent flow, factors the result as $QR$, and accumulates $\log|R_{jj}|$ over successive intervals. Dividing by elapsed time estimates the exponents of independently stretching directions without letting all basis vectors align with the most unstable direction. Finite-time values depend on the orbit, length of the time window and the metric used on phase space. See the [rotating dynamics and stability derivation](../mathematics/models.md#rotating-three-body-dynamics).

References include [Yoshida's symplectic composition](https://doi.org/10.1016/0375-9601(90)90092-3), [Dormand and Prince's embedded pair](https://doi.org/10.1016/0771-050X(80)90013-3), and the [Barnes–Hut tree](https://doi.org/10.1038/324446a0).

## N-Body Force and Event Algorithms

Direct summation forms a single kernel for each pair $i<j$. Add the kernel times $m_j$ to acceleration $i$ and subtract it times $m_i$ from acceleration $j$. Broadcasting computes ordered target–source displacements and gives the diagonal an infinite denominator. Blocking restricts the target rows at each iteration.

| Force method | Work | Force storage |
| --- | --- | --- |
| Symmetric direct | $N(N-1)/2$ pair evaluations | $O(N)$ row arrays |
| Full broadcast | $O(N^2)$ | $O(N^2)$ |
| Blocked broadcast | $O(N^2)$ | $O(N\min(B,N))$ for batch size $B$ |
| Barnes–Hut | Distribution and opening dependent. Often near $O(N\log N)$ for well-behaved distributions at fixed opening, with quadratic traversal possible. | Tree and leaf indices |

The octree bounds positions in a cube and recursively partitions occupied octants. Each node records its width, mass and mass centroid. Stops include a small leaf, zero mass, zero width or the depth limit.

```text
accumulate(node, target):
    Return zero for a zero-mass node.
    For a leaf, sum every source contribution except self-interaction.
    For an internal node outside the target's ancestry:
        If width < theta * distance(target, centroid), return its monopole.
    Otherwise sum contributions from the occupied children.
```

At each size the benchmark shares one normalized equal-mass Gaussian cloud between the methods. Relative RMS error is the Frobenius norm of the acceleration difference divided by the norm of the direct acceleration. The 90th percentile is the per-body relative error at ascending rank $\lceil0.9N\rceil$. The internal force residual is $\|\sum_i m_i\mathbf a_i^{\rm tree}\|/\sum_i m_i\|\mathbf a_i^{\rm direct}\|$. Timings include construction and traversal and report a median. Numeric memory estimates omit interpreter and allocator overhead, result arrays, and tree storage.

The scattering callback returns inward collision-threshold functions and upward squared-distance derivative functions for both primaries. The propagator orders roots by time within each accepted step and truncates at the first terminal root. A smaller step cap and tighter tolerances give an independent refinement of the nominal encounter. Output stride changes which accepted states are retained. Events are checked on every accepted step and the endpoint is kept. [Mathematical derivations](../mathematics/nbody.md)

## CR3BP periodic shooting and manifold sections

`periodic_orbit` integrates 42 variables using `ode45`: the six-dimensional state followed by a column-major STM. Each Newton iteration propagates to the current half-period and solves a dense two- or three-variable linear system; its columns come from the STM and the terminal field. The initial `z0` (Halo) or `x0` (planar Lyapunov) is held fixed. A converged half-period is followed by a separate full-period pass at 301 output times; these are sampling times, not an integration step. Branch continuation resets `z0` and uses the previous solution and period without claiming to cross a turning point.

For `orbit_manifolds`, real stable and unstable eigenvectors of the monodromy are first transported to each sample phase. The no-section call keeps the `ode45` trajectory sampling. With section gates, the signed adaptive RK45 propagator locates the first bracketed root of `x - x_gate` using cubic Hermite state interpolation and stops, recording the six-dimensional endpoint. Both signs of each direction are seeded, and a branch without an event retains its finite-horizon endpoint. This is a finite-segment approximation rather than a boundary-value computation of a global connection.

The lab separately tests the tangent flow against state-only differences and checks the monodromy with the pulled-back symplectic form. See the [derivation](../mathematics/cr3bp.md) for the use of velocity instead of canonical momentum in the integrator.

## Fixed-Jacobi basin scans

The regular launch grid lifts $(x,v_x)$ to the positive transverse branch using the Jacobi integral. The batched RK4 scan advances only active columns, checks their terminal conditions at fixed step endpoints, and computes peak Jacobi residuals on pre-event samples. An independently propagated companion provides the survivor FTLE. Renormalization windows divide the full horizon evenly, and step-halving comparisons preserve the window duration. The adaptive verification of two neighboring samples uses dense Hermite event location and the unmodified CR3BP field. [Derivations and scope](../mathematics/chaos.md#escape-absorption-and-resolution)
