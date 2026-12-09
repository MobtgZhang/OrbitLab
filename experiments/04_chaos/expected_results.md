# Chaos Verification

The default reference uses GNU Octave 11.1.0, a 241 × 241 overview grid, a 177 × 177 lunar grid, a 14 TU escape horizon and an 84 TU return-map horizon. The overview and coarse-timestep zoom use $h=0.00625$ TU. The refined zoom uses $h=0.003125$ TU. Both schedules reset perturbations every 0.125 TU.

| Diagnostic | Observed | Interpretation or check |
| --- | ---: | --- |
| Figure-eight packed state closure | $7.55\times10^{-8}$ | Regression limit $10^{-6}$ |
| Peak one-third-period phase-shift mismatch | $3.41\times10^{-8}$ DU | Regression limit $10^{-6}$ DU |
| Minimum sampled pair distance | 0.6905 DU | From the common 721-point grid |
| Kepler and CR3BP pair rates at 24 TU | 0.1934 and 0.4869 TU$^{-1}$ | Regular-orbit shear and CR3BP finite-window stretching |
| Refined CR3BP pair and first QR rate at 24 TU | 0.3960 and 0.3846 TU$^{-1}$ | The last rapid stretch is sensitive to the paired calculation |
| Absolute sum of six terminal QR rates | $6.80\times10^{-12}$ TU$^{-1}$ | Regression limit $10^{-7}$ TU$^{-1}$ |
| Ascending returns over all 19 seeds | 1,094 | $v_y>0$ at every retained crossing |
| Largest Jacobi residual at a section event | $2.22\times10^{-6}$ | Adaptive propagation plus event interpolation over the full 84 TU horizon |
| Zoom label agreement under step halving | 99.54% | 144 differences among 31,329 cells |
| Refined grid versus coarse spatial reconstruction | 92.96% | 2,204 cells differ when only every fourth grid point is used |
| Zoom events in the second half of the window | 2,158 | These events are unresolved when censored at 7 TU |
| Largest pre-event Jacobi residual on the refined zoom | $1.50\times10^{-4}$ | Residual of the fixed-step batch |

The refined zoom contains 14,124 unresolved cells, 14,853 lunar impacts, 448 exits with negative $x$ and 1,904 exits with nonnegative $x$. The finest horizontal comparison has 2,106 disagreements among 31,152 pairs, or 6.76%, at $\Delta x=7.1023\times10^{-4}$ DU. The fraction rises to 49.10% at $32\Delta x$. The masks and neighboring-pair statistic are observed sensitivities, with no universal pass threshold.

The trajectory-pair figure starts at $x=1.0179545455$ and $1.0186647727$ DU with $v_x=-0.0109090909$ DU/TU. At the same $C_J$, the first hits the Moon threshold at 12.8933714 TU and the second crosses the 2 DU radius at positive $x$ at 12.7758600 TU. Tightening both adaptive tolerances and the step cap keeps both event types and changes each event time by less than $5\times10^{-8}$ TU. The companion calculations and the return map use the batch scan's distance thresholds but locate bracketed events by interpolation.

The offline smoke regression tests an abbreviated return-map horizon. It also compares the two finite-displacement rates at 20 TU, before the late encounter. They differ by about $9.35\times10^{-4}$ TU$^{-1}$ there. The difference grows to $9.09\times10^{-2}$ TU$^{-1}$ by 24 TU, so the final pair rate is reported together with its sensitivity. The independent harmonic oscillator check has zero exponent to $10^{-6}$ TU$^{-1}$.
