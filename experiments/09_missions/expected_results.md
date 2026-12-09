# Mission Verification

- The default DE421 grid yields 572 solutions and nine Pareto candidates. The minimum parking-orbit cost is `5.88118 km/s` at JD TDB `2459055.5` to `2459261.5`. Its departure `C3` is `13.73556 km²/s²`.
- The maximum relative propagated endpoint residual is `1.70e-13`, within the `1e-7` Lambert limit. The zero-revolution solver has a separate analytic elliptic velocity check.
- The midpoint ephemeris regression requires position error below 30 km and velocity error below `2e-4 km/s` over the bundled date range. A synthetic Horizons-format fixture checks parsing and unit rejection offline.

See [the data source notes](../../data/reference/README.md) for frame, epoch, sample spacing, and the live API command.
