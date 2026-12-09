# Resonance Lab

**Question.** How can a critical angle distinguish libration from circulation near a commensurable period ratio?

**Model and methods.** Apply leapfrog to the reduced pendulum $\ddot\phi=-k\sin\phi$ for 2:1 and 3:2 examples. For an exterior 2:1 resonance, $\phi=2\lambda_{out}-\lambda_{in}-\varpi_{out}$. Measure the span of unwrapped angles, compute a detrended FFT, and compare the wrapped phase portraits. The Io–Europa–Ganymede example models the Laplace angle $\lambda_{Io}-3\lambda_{Europa}+2\lambda_{Ganymede}$ in a reduced pendulum about $\pi$. The asteroid experiment integrates a restricted planar model with Jupiter on a prescribed circular orbit.

**Reproduce.** Run `make run LAB=resonance`. The default time horizon is $2\pi\times85$ TU with nominal step 0.045 TU and a 15 by 15 asteroid grid. The phase-map and spectrum figures complement the angle histories.

**Result and interpretation.** The 2:1 and 3:2 angle spans are 0.897 and 1.072 rad, while the circulating control covers 89.478 rad. The reduced Laplace angle spans 0.681 rad. The asteroid experiment measures finite-time eccentricity excitation, which can identify candidates for longer studies of Kirkwood gaps. See [expected results](expected_results.md).
