# Mission Lab

**Question.** Which Earth–Mars departure dates and flight times trade lower idealized burn costs against shorter transfers?

**Model and methods.** Interpolate geometric heliocentric J2000 ecliptic positions and velocities in JD TDB using cubic Hermite interpolation. For each valid pair of epochs, solve the heliocentric two-body Lambert problem, verify the endpoint, and compute planet-relative hyperbolic excess velocity and $C_3=\|\mathbf v_{\infty,dep}\|^2$. Compute tangential parking-orbit departure and capture impulses using patched conics. The Pareto front compares total idealized impulse and flight time.

**Reproduce.** Run `make run LAB=missions` offline with the bundled DE421 samples. `config.m` accepts other ephemeris files, including matching Horizons vector output. See [data provenance and source parameters](../../data/reference/README.md). The run saves the departure and arrival epochs, porkchop contours, C3, arrival excess speed, and the Pareto solutions.

**Result and interpretation.** The 572 default solutions have a maximum relative endpoint error of $1.70\times10^{-13}$. The cheapest grid candidate leaves at JD TDB 2459055.5 and arrives at 2459261.5, with 5.8812 km/s in idealized parking-orbit burns. Nine candidates lie on the Pareto front. The grid and the patched-conic assumptions determine the result. Operational constraints such as launch asymptote, plane alignment, and finite burns are outside the model. See [expected results](expected_results.md).
