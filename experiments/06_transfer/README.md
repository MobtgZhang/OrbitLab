# Transfer Lab

**Question.** How do energy change, transfer geometry, and flight time affect impulsive transfer costs?

**Model and methods.** The Hohmann transfer uses two tangential burns at the apsides of an ellipse with $a_t=(r_1+r_2)/2$. A bi-elliptic transfer adds an intermediate apsis, and plane changes use the difference of the two velocity vectors. The rocket equation gives $m_0/m_f=\exp(\Delta v/(I_{sp}g_0))$. The Lambert solver brackets universal-variable roots by revolution interval, splits multirevolution roots at the time minimum, and checks each endpoint by propagation. The reference elliptic velocity test derives both velocities directly from the eccentric anomaly.

**Reproduce.** Run `make run LAB=transfer`. The default Earth-centered example transfers from radius 6678.1363 km to 42164 km. Other views expose radius-ratio dependence and short, long, and multirevolution transfer paths.

**Result and interpretation.** The default Hohmann transfer takes 18990.13 s and requires 3.89255 km/s. Its position residual is $9.48\times10^{-11}$ km, and the largest relative Lambert endpoint residual is $4.56\times10^{-15}$. These costs assume point-mass two-body gravity and instantaneous burns. Near-collinear endpoints and infeasible branch times have explicit error states. See [expected results](expected_results.md).
