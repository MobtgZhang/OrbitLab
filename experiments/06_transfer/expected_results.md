# Transfer Verification

The default Hohmann impulse sum is `3.8925546 km/s` and the transfer takes `18990.13148 s`. Kepler propagation gives a terminal position residual of `9.48e-11 km`. The default Lambert family gives a maximum relative position residual of `4.56e-15`, below the acceptance limit of `1e-7`.

The test suite checks signed circularization burns for raising and lowering, both one-revolution branches, a hyperbolic zero-revolution case, an analytic elliptic velocity benchmark, and rejection of collinear and infeasible requests.
