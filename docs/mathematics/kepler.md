# Kepler Motion from the Inverse-Square Force

[Mathematical models](models.md) · [Numerical methods](../algorithms/methods.md) · [Kepler Lab](../../experiments/01_kepler/README.md)

## Reduce Two Bodies to One Relative State

For masses $m_1$ and $m_2$, subtract the two Newtonian acceleration equations and put $\mathbf r=\mathbf r_2-\mathbf r_1$. With $r=\|\mathbf r\|$, $\mathbf v=\dot{\mathbf r}$ and $\mu=G(m_1+m_2)$, the relative equation is

$$
\dot{\mathbf v}=-\frac{\mu\mathbf r}{r^3}.
$$

The center of mass moves at constant velocity. Setting $m_2=0$ gives the fixed-primary test-particle model. OrbitLab uses `gm` for $\mu$ and assumes point masses and a collision-free interval. The lab sets $\mu=1$ and takes a periapsis distance of one distance unit (DU) in its conic atlas. The corresponding time unit is $\mathrm{TU}=\sqrt{\mathrm{DU}^3/\mu_{\mathrm{physical}}}$.

The specific energy $\varepsilon=\frac12v^2-\mu/r$ and specific angular momentum $\mathbf h=\mathbf r\times\mathbf v$ are constant. Differentiating the energy gives $\mathbf v\cdot\dot{\mathbf v}+\mu\mathbf r\cdot\mathbf v/r^3=0$. Differentiating $\mathbf h$ gives $\mathbf r\times\dot{\mathbf v}=0$ by centrality. For $h=\|\mathbf h\|>0$, the orbit stays in the plane perpendicular to $\mathbf h$. The radial collision problem requires a separate treatment.

## First Law and the Eccentricity Vector

The inverse-square force also preserves a direction in the plane. Define

$$
\mathbf e=\frac{\mathbf v\times\mathbf h}{\mu}-\hat{\mathbf r}.
$$

Indeed, $\dot{\mathbf v}\times\mathbf h/\mu=\mathbf v/r-\mathbf r(\mathbf r\cdot\mathbf v)/r^3=\dot{\hat{\mathbf r}}$. For $e=\|\mathbf e\|>0$, the angle $\nu$ from $\mathbf e$ to $\mathbf r$ about $\mathbf h$ is the true anomaly. Taking the dot product with $\hat{\mathbf r}$ gives $e\cos\nu=h^2/(\mu r)-1$. Squaring the eccentricity vector gives $e^2=1+2\varepsilon h^2/\mu^2$. Therefore

$$
p=\frac{h^2}{\mu},\quad r=\frac{p}{1+e\cos\nu},\quad
a=-\frac{\mu}{2\varepsilon}=\frac{p}{1-e^2}\quad(\varepsilon\ne0).
$$

| Eccentricity | Shape | Specific energy | Physical branch |
| --- | --- | --- | --- |
| $e=0$ | Circle | Negative | Any angle, with an arbitrary angular origin |
| $0<e<1$ | Ellipse | Negative | Any angle |
| $e=1$ | Parabola | Zero | $-\pi<\nu<\pi$ |
| $e>1$ | Hyperbola | Positive | $|\nu|<\arccos(-1/e)$ modulo $2\pi$ |

The periapsis distance is $q=p/(1+e)$, and the apoapsis distance is $Q=p/(1-e)$ for an ellipse. The local escape speed $\sqrt{2\mu/r}$ makes $\varepsilon=0$. At fixed $q$ the periapsis speed satisfies $v_p^2=\mu(1+e)/q$. This gives a regular family of initial states through $e=1$, even though the signed $a$ diverges. Finite-duration trajectories away from collision depend smoothly on these states, so at fixed flight time the difference from the parabola is $O(|e-1|)$. The lab measures this limit on both sides.

In the perifocal frame, $\mathbf v=\sqrt{\mu/p}\,(-\sin\nu,e+\cos\nu,0)$, obtained from $\dot\nu=h/r^2$ and the polar equation. The scaled velocity traces a unit circle centered at $(0,e)$. An open conic traces a portion of this circle over its physical anomaly range. This velocity-space curve is the **hodograph**.

The atlas holds $q=1$ DU and $\mu=1$ fixed. At periapsis $\varepsilon=\mu(e-1)/(2q)$, so increasing the initial speed moves the same initial position from a bound trajectory through escape to an unbound flyby. The position plot uses coordinates $(y,-x)$ to put the common periapsis below the four branches. The companion hodograph uses the original perifocal velocity components. In those coordinates its defining equation is

$$
\left(\frac{v_x}{\sqrt{\mu/p}}\right)^2+
\left(\frac{v_y}{\sqrt{\mu/p}}-e\right)^2=1.
$$

The open position curves are clipped at 6 DU for display. The velocity arcs extend to their limiting velocities. For a parabola, $\nu\to\pm\pi$ gives zero speed. For a hyperbola, $\cos\nu\to-1/e$ gives $v_\infty=\sqrt{2\varepsilon}$, with different velocity directions on approach and departure.

## Second Law and Elliptic Time

An infinitesimal triangle at the focus sweeps signed area $dA=\frac12r^2\,d\nu$. Its rate is $h/2$ for motion oriented by $\mathbf h$. Equal elapsed times therefore sweep equal areas. At a fixed angular interval, the area increases where the radius is larger.

Write ellipse coordinates relative to the focus as $x=a(\cos E-e)$ and $y=b\sin E$, where $b=a\sqrt{1-e^2}$. The eccentric anomaly $E$ is the parameter of this ellipse. Integrating $dA=(x\,dy-y\,dx)/2$ from periapsis gives

$$
A(E)=\frac{ab}{2}(E-e\sin E),\qquad
M=n(t-t_p)=E-e\sin E,\qquad n=\sqrt{\frac{\mu}{a^3}}.
$$

Here $t_p$ is the periapsis time and $M$ is mean anomaly. The factor $n$ follows by equating $dA/dt=h/2$ with $(ab/2)\,dM/dt$, using $p=b^2/a$. The area figure approximates each sector by a polygon from the focus through samples along its arc. The area formula supplies a separate exact reference. The two converge with arc resolution and differ at finite resolution.

Over a full orbit, $A=\pi ab$ and $T=2\pi ab/h=2\pi\sqrt{a^3/\mu}$. This is the third law at fixed $\mu$. The lab measures $T$ from the next upward $y=0$ crossing of an integrated ellipse that starts at periapsis on the positive $x$ axis. The known dependence sets the time window within which to search. The **measured** time comes from the section event.

### Worked Example of an Earth Orbit

The first figure maps the normalized ellipse to the point-mass Earth model. One DU is 7,000 km and one TU is $\sqrt{\mathrm{DU}^3/\mu_\oplus}=927.64$ s, using $\mu_\oplus=398600.435507\ \mathrm{km^3/s^2}$. At $e=0.72$, the semimajor axis is $a=25000$ km and $b\simeq17349$ km. The apsis radii are $r_p=7000$ km and $r_a=43000$ km. The dotted circle gives Earth's equatorial radius as a length reference. Both the ellipse and the reference circle are drawn to scale.

1. **Locate the focus and apsides.** In $x=a(\cos E-e)$ and $y=b\sin E$, the center is $(-ae,0)$ and Earth occupies the focus at the origin. The spacecraft passes the rightmost point at $E=0$ and the leftmost point at $E=\pi$.
2. **Choose equal time intervals.** With $N=8$, center one interval of width $2\pi/N$ in mean anomaly on $M=0$ and another on $M=\pi$. Their bounds are $[-\pi/8,\pi/8]$ and $[7\pi/8,9\pi/8]$. Solve $E-e\sin E=M$ at the four boundaries. Sampling $E$ between the resulting eccentric anomalies draws each highlighted arc and joining the arc endpoints to the focus closes the sector.
3. **Calculate the time and area.** Since $M=2\pi(t-t_p)/T$, both intervals last $\Delta t=T/N=81.96$ min. Integrating $(x\,dy-y\,dx)/2$ gives $ab(1-e\cos E)\,dE/2$. Its integral between the sector endpoints is $(ab/2)\Delta M=\pi ab/N=1.7033\times10^8\ \mathrm{km^2}$. This equality holds for any starting phase.
4. **Read the angular span and speed.** Follow $\nu=\operatorname{atan2}(y,x)$ continuously along each arc, adding full turns to remove branch jumps when necessary. Its change is about $214^\circ$ near perigee and $10.6^\circ$ near apogee. At either apsis the radial velocity vanishes, so $h=r_p v_p=r_a v_a$. The speed ratio is $v_p/v_a=r_a/r_p=43/7$. Vis-viva, $v=\sqrt{\mu_\oplus(2/r-1/a)}$, gives the displayed values of 9.90 km/s and 1.61 km/s.

| Window | Eccentric anomaly bounds [rad] | True anomaly swept | Tangential speed at midpoint |
| --- | ---: | ---: | ---: |
| Perigee | $[-0.997637,\ 0.997637]$ | $213.90^\circ$ | $9.897\ \mathrm{km/s}$ |
| Apogee | $[2.912442,\ 3.370743]$ | $10.63^\circ$ | $1.611\ \mathrm{km/s}$ |

The velocity arrows use one shared display scale. At $E=0$ the tangent points up, and at $E=\pi$ it points down. Their length ratio is $v_p/v_a=6.14$. The **instantaneous** angular rate has a different ratio because $\dot\nu=v_{\rm tangential}/r=h/r^2$, giving $\dot\nu_p/\dot\nu_a=(43/7)^2\simeq37.7$. The **integrated** angle ratio for these two finite windows is about 20.1. The radius changes continuously along each arc.

The area-comparison plot divides the complete orbit into $N$ intervals that start at perigee. The equal-time partition fixes $\Delta M$ so its normalized area is one. The equal-angle partition fixes $\Delta\nu$ and has area $\frac12\int_{\nu_1}^{\nu_2}r(\nu)^2\,d\nu$ in each interval. Near apogee, the larger radius gives more area and more elapsed time per degree. Both partitions cover the same ellipse, so the mean of their normalized areas is one in exact arithmetic. The plotted equal-time areas are 128-point polygon approximations, and the two highlighted windows on the Earth figure are centered on the apsides.

## Clocks for Open Conics

For a parabola use $D=\tan(\nu/2)$ and integrate $r^2\,d\nu=h\,dt$. Barker's equation is

$$
D+\frac{D^3}{3}=\frac{2\sqrt{\mu}}{p^{3/2}}(t-t_p).
$$

For a hyperbola set $a_h=|a|$, $x=a_h(e-\cosh H)$ and $y=a_h\sqrt{e^2-1}\sinh H$. The hyperbolic anomaly $H$ obeys

$$
e\sinh H-H=\sqrt{\frac{\mu}{a_h^3}}(t-t_p),\qquad
\tan\frac{\nu}{2}=\sqrt{\frac{e+1}{e-1}}\tanh\frac H2.
$$

`kepler_solver` uses $M$ in the ellipse, the right-hand side of Barker's equation for the parabola, and the scaled time on the left of the hyperbolic inversion. The lab converts these independent anomalies to states and compares them against universal-variable propagation at identical times, including negative times. These open orbits have no finite period or apoapsis.

## Universal Variables

Introduce $\alpha=2/r_0-v_0^2/\mu=1/a$, and the universal anomaly $\chi$ with $d\chi/dt=\sqrt\mu/r$. For $z=\alpha\chi^2$, define the Stumpff functions by the entire series

$$
C(z)=\sum_{k=0}^{\infty}\frac{(-z)^k}{(2k+2)!},\qquad
S(z)=\sum_{k=0}^{\infty}\frac{(-z)^k}{(2k+3)!}.
$$

The radius equation in this rescaled time is $d^2r/d\chi^2=1-\alpha r$. Its initial derivative is $\sigma_0=\mathbf r_0\cdot\mathbf v_0/\sqrt\mu$. Solving and integrating $dt/d\chi=r/\sqrt\mu$ yields the scalar time equation

$$
\sqrt\mu\,\Delta t=r_0\chi+\sigma_0\chi^2 C(z)+(1-\alpha r_0)\chi^3 S(z).
$$

Its right-hand derivative is $r(\chi)>0$ along a collision-free orbit. Since $C(0)=1/2$ and $S(0)=1/6$, the equation has a regular parabolic limit. Once $\chi$ is known, the Lagrange coefficients give the Cartesian state

$$
\begin{aligned}
\mathbf r&=f\mathbf r_0+g\mathbf v_0,&
f&=1-\chi^2C(z)/r_0,&g&=\Delta t-\chi^3 S(z)/\sqrt\mu,\\
\mathbf v&=\dot f\mathbf r_0+\dot g\mathbf v_0,&
\dot f&=\frac{\sqrt\mu}{r_0r}(\alpha\chi^3 S(z)-\chi),&
\dot g&=1-\chi^2 C(z)/r.
\end{aligned}
$$

`kepler_universal` brackets a root from zero in the sign of $\Delta t$ for each requested sample. General-purpose floating-point propagation has finite range, especially for very large hyperbolic arguments, near-collisions and very long multi-period intervals. The branch sweep in the lab keeps $q$ and flight time fixed.

## Classical Elements and Singular Angles

In the perifocal frame, the state is $\mathbf r=r(\cos\nu,\sin\nu,0)$ with velocity given by the hodograph equation. `elements_to_state` applies $R_z(\Omega)R_x(i)R_z(\omega)$ to both vectors, using active right-handed rotations on column vectors. The diagram shows $\Omega$ from inertial $+x$ to the ascending-node ray in the equatorial plane, $i$ between the planes, $\omega$ from the node to periapsis, and $\nu$ from periapsis to the selected radius.

`state_to_elements` recovers the normal $\hat{\mathbf h}$, the node $\hat{\mathbf z}\times\hat{\mathbf h}$ and the periapsis vector $\mathbf e$. The oriented angle from $\mathbf u$ to $\mathbf w$ in the plane uses $\operatorname{atan2}(\hat{\mathbf h}\cdot(\mathbf u\times\mathbf w),\mathbf u\cdot\mathbf w)$.

- The circular convention sets $\omega=0$ and stores the angle from the node as `nu`.
- The equatorial convention sets $\Omega=0$ and takes the inertial $+x$ ray as reference. Angles retain orientation about the actual angular momentum, including retrograde orbits.
- A circular equatorial orbit uses both conventions. A parabola requires `p` because `a` is infinite. The routine uses a small tolerance for classifying singular states.

Validate conversion by reconstructing $(\mathbf r,\mathbf v)$. In a singular orbit, different angle tuples can encode the same Cartesian state.

### Read the Spatial Diagram

Let $\mathbf n=(\cos\Omega,\sin\Omega,0)$ point along the ascending node. Within the equatorial plane, $\mathbf s=(-\sin\Omega,\cos\Omega,0)$ is perpendicular to $\mathbf n$. Rotating $\mathbf s$ about $\mathbf n$ through $i$ produces $\mathbf s'=\cos i\,\mathbf s+\sin i\,\hat{\mathbf z}$ in the orbital plane. The upper-right section looks along the node line, so $\mathbf n$ projects to a point, $\mathbf s$ is horizontal and $\mathbf s'$ makes its true angle $i$ to the horizontal. Equivalently, $\hat{\mathbf z}\cdot(\mathbf n\times\mathbf s')=\cos i$, the cosine of the angle between the two plane normals.

Write $u=\omega+\nu$ for the argument of latitude. A radius in the orbital plane is $\mathbf r=r(\cos u\,\mathbf n+\sin u\,\mathbf s')$, so $z=r\sin u\sin i$. At $u=0$ the orbit crosses upward along $+\mathbf n$. At $u=\pi$ it crosses down along $-\mathbf n$. Those two points lie on the purple hinge line in the left panel. The solid teal segment lies at $z\geq 0$ and the dashed teal segment lies at $z\leq 0$. The dotted line from the selected position follows $\hat{\mathbf z}$ to its equatorial projection. The teal and blue grids mark the orbital and reference planes. Their spacing is one distance unit along the local basis directions.

The lower-right view takes $(\mathbf r\cdot\mathbf n,\mathbf r\cdot\mathbf s')$ as its coordinates. It shows the unforeshortened ellipse, the arrow from the node ray to periapsis ($\omega$), and the arrow from periapsis to the selected radius ($\nu$). The left view shows $\Omega$ in the reference plane. An oblique projection changes the apparent size of that angle. This example uses $a=2$, $e=0.55$, $i=45^\circ$, $\Omega=60^\circ$, $\omega=45^\circ$ and $\nu=90^\circ$ for the selected point. `states.mat` stores the elements, the two nodes, the periapsis, the selected position, and the normal used to build the panels.
