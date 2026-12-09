# Reference Data

- The [JPL Three-Body Periodic Orbits catalog](https://ssd.jpl.nasa.gov/tools/periodic_orbits.html) supplies Earth–Moon L1 northern Halo and planar Lyapunov samples. `data/periodic_orbits/` contains the original API v1.0 responses, queries, UTC retrieval times, and SHA-256 checksums.
- The [JPL DE421 SPK](https://naif.jpl.nasa.gov/pub/naif/generic_kernels/spk/planets/a_old_versions/de421.bsp) was sampled with `jplephem`. Earth and Mars tables use four-day intervals. A distinct set of midpoint samples provides interpolation references. `data/ephemerides/de421.json` records the frame, units, extraction settings, and SHA-256 checksums. The original kernel is also distributed in `skyfield-data==7.0.0`.
- The [JPL Horizons API](https://ssd-api.jpl.nasa.gov/doc/horizons.html) can be queried with `bash tools/fetch_jpl.sh horizons 399 2020-06-01 2022-02-01 '4 d' earth.txt`. Mission Lab accepts geometric Sun-centered J2000 ecliptic states in TDB, km, and km/s.
- [JPL Astrodynamic Parameters](https://ssd.jpl.nasa.gov/astro_par.html) supplies the gravitational-parameter baseline. AU, Julian year and light speed use standard conversion values. `orbit_constants` records the simple Earth radius, J2 and rotation assumptions.
- [Chenciner and Montgomery](https://doi.org/10.2307/2661357) establish the equal-mass figure eight. The experiment uses commonly reported rounded initial conditions. Initial rounding and integration error both contribute to the closure residual.

Data retain the attribution and usage terms of their respective sources. The MIT license covers OrbitLab code and original documentation.
