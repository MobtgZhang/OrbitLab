# Contributing

- Open `OrbitLab.md` to find the relevant model and validation criteria. For changes to the science, record assumptions, units, equations, parameter sources, and scope.
- Keep models, integrators, and diagnostics in their respective `src/` directories. Keep experimental inputs and reproduction commands in the numbered experiment directories. Render figures from computed data.
- Run `make test` and `make demos`. When changing visualizations, generate and check the affected figures for axis units, legends, and aspect ratios.
- Include source, sampling parameters, checksum, and usage terms for reference data. Keep large images, movies, and run outputs in their generated directories.
- Write code comments, README files, and project documentation in English.
