# Chaos Verification

- The figure-eight closure is `7.57e-8` in packed normalized state, within the `1e-6` regression limit.
- The directional section contains eight crossings. At the selected horizon the CR3BP Benettin run gives `0.4869/TU` and the circular Kepler run gives `0.1934/TU`. A separate harmonic-oscillator control checks a zero exponent to `1e-6`.
- The sum of the six CR3BP finite-time QR exponents is `2.08e-11/TU`. Halving the atlas step preserves `97.9%` of the nested coarse classifications. Nearest-neighbor reconstruction from the coarse grid agrees with `81.8%` of the full atlas.

The two atlas agreements are measured sensitivity, with no pass threshold. Near-boundary trajectories can change outcome under spatial or temporal refinement.
