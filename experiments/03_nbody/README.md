# N-Body Lab

**Question.** How do gravitational force approximations and integration choices affect collective motion and conserved quantities?

**Model and methods.** Each body accelerates by the sum of the other bodies' inverse-square forces. The softened cluster uses $(r_{ij}^2+\epsilon^2)^{3/2}$ in the force denominator and the corresponding softened potential in its energy diagnostic. The massless scattering particle responds to the primaries without contributing a force. Direct pair summation, complete and blocked broadcasting, and a Barnes–Hut octree share the force interface. Direct summation scales quadratically. The octree's work and error depend on the opening criterion and the distribution of bodies.

**Reproduce.** Run `make run LAB=nbody` or `make benchmarks`. The default lab includes a circular equal-mass binary, Earth–Moon, three years of DE421-initialized solar-system motion, particle scattering, and a softened cluster. The solar system uses AU, Julian years, and solar masses in a barycentric ecliptic frame. See [data provenance](../../data/reference/README.md).

The cluster benchmark independently sweeps three Verlet step sizes and three output strides with the same initial conditions. `data.benchmark.sampling` in `states.mat` records median simulation time, force evaluations, retained time and state array bytes, sampled energy and angular momentum error, and terminal state differences.

**Result and interpretation.** The maximum circular binary position error is $8.30\times10^{-4}$ DU. The direct and full-vectorized accelerations differ by about $3.00\times10^{-16}$ in relative Frobenius norm. Octree timings are implementation- and machine-dependent. The integrated solar-system plot uses ephemeris initial conditions and then evolves under the experiment's Newtonian force model. See [expected results](expected_results.md).
