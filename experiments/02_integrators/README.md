# Integrator Lab

**Question.** How do convergence order, evaluation cost, phase error, and energy behavior change with the choice of integrator?

**Model and methods.** The normalized inverse-square central force gives an exact circular solution and an eccentric stress case. Eight methods share the propagation interface. The separable Hamiltonian methods apply drift and kick maps. Verlet uses half-kick, full-drift, half-kick, and Yoshida composes symmetric steps to cancel the cubic error term. The embedded Dormand–Prince pair uses the difference between two orders to control adaptive steps. The fixed-step order test uses its fifth-order formula. See [the numerical methods](../../docs/algorithms/methods.md).

**Reproduce.** Run `make run LAB=integrators` for the default 20-period comparison, `make long-term` for 100 and 1,000 periods, and `run_benchmarks('heavy')` in Octave for 10,000 periods. Open `states.mat` to compare settings in `data.budgets` at common position-error limits of `1e-2`, `1e-4`, and `1e-6` DU. Each entry records the fastest sampled setting for that method and budget using median propagation time over three repetitions. An entry is `NaN` when the four tested step sizes all miss the limit. The cost chart traces the nondominated force-count and error samples.

The periapsis study propagates an orbit of eccentricity 0.95 from 1.5 TU before periapsis to 1.5 TU after it and measures position error against universal-variable propagation. Octave's `ode45` provides an independent numerical reference. The fixed-step oscillator study plots the spectral radius of the one-step map for a unit-frequency oscillator. A value above one indicates exponential numerical growth. At radius one, repeated eigenvalues can also produce polynomial growth.

**Result and interpretation.** The eight order fits are 0.992, 1.000, 2.018, 4.010, 2.000, 2.000, 4.999, and 4.000 in the order listed in [expected results](expected_results.md). The plots separate truncation error, phase drift, and conservation. Cost comparisons depend on the chosen error budget, run length, and force implementation.
