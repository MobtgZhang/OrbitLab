# Resonance Verification

The default angle spans are `0.89717 rad` for the 2:1 pendulum, `1.07179 rad` for the 3:2 pendulum, and `89.47819 rad` for the rotating control. On halving the step, the maximum change among those spans is about `0.00125 rad`. The Laplace phase span is `0.68112 rad` in its reduced model. The restricted asteroid scan records a maximum eccentricity excursion of `0.16201` across the selected grid and time window.

`make test` checks classification using a known sinusoidal libration and a uniform circulation. The physical interpretation of a finite interval requires a separate check of the selected initial conditions and observation window.
