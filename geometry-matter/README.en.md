# Can wave feedback supply dark matter?

[English manuscript](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Offline experiments](explore.html) · [Data and replication](DATA.md) · [Previous note](../geometry-feedback/README.en.md)

Prepare either of two standing waves on its own. Each leaves slightly less matter at late times than its isotropic counterpart. Divide the same budget between them and let both waves evolve in one geometry. Now they leave *more*. How much more? Could that extra gravity account for what holds galaxies together?

**Imagine dividing today's target dark matter density into a million equal parts.** In our main example, rearranging the waves and allowing the change in shape to act back on them adds about 29 parts. The isotropic run with the same initial amplitudes already supplies the other 999,971.

![Both ends of the curve are negative. The shared geometry makes the middle positive. The dashed curve retains only self terms.](figures/mixing-en.png)

> **Short answer.** Feedback alone falls far short here. Given a massive field with enough energy to begin with, one two-wave example meets our abundance, linear clustering and CMB lensing checks together. The abundance sets the initial amplitudes. We have no derivation of those amplitudes from quantum vacuum fluctuations and no discovery of dark matter or dark energy.

This is the third research note in a series. The blog author supplied the questions and ideas. OpenAI Codex retrieved and checked the literature, developed the derivations, wrote the programs, ran the calculations and prepared the figures and both manuscripts. The work has not been peer reviewed and makes no priority claim. [Questions, counterexamples and corrections](https://github.com/ik-ki-11/physics-notes/issues) are welcome.

## Three ways in

| Question | Sections | A result to check |
| --- | --- | --- |
| How do mass, geometry and a quantum superposition connect? | §§2–9, 42, 61 | The same distances and mean expansion can give density readings of 0.3200 or 0.2925. |
| Can waves supply matter, cluster and deflect light? | §§10–43, 45–48 | At the same mass, nearly identical CMB lensing predictions can coexist with a difference in light bending near a synthetic peak. |
| What can a finite record tell us about motion? | §§44, 49–60 | Starting with the same eleven numbers, exact recovery and stability require different measurements. |

Section numbers, equations and data match across both editions. The cover is PDF page 1 and section $n$ is on page $n+1$. Sections 62–74 contain derivations and checks. Sections 75–80 locate the primary sources and public inputs.

## 1. Account for the energy first

The closed universe of the [previous note](../geometry-feedback/README.en.md) had a static past. Retain its stationary field, adiabatic radiation, positive cosmological constant and adopted present parameters. Its maximum photon temperature is then about 28.82 K. Even the reference temperature at recombination is about 2,973 K. We keep this failed case and separately study a spatially flat universe with directional expansion, starting in a hot radiation era.

Each wavenumber in the new model uses a pair of distinct real scalar fields with sine and cosine profiles. Their combined density is homogeneous, yet their pressures depend on direction. The two pairs share a metric. The shorter wave oscillates earlier and alters the physical wavelength felt by the longer wave before the latter starts to oscillate. These different histories allow the cross terms to outweigh two negative self terms.

Take a mass of $10^{-19}\,\mathrm{eV}$ and dimensionless wavenumbers $\beta=(1.2,4)$, corresponding to comoving wavenumbers of about 220.40 and 734.67 inverse Mpc. Split the leading late-time abundance budget three to one. The two initial amplitudes in reduced Planck units are 0.01287533 and 0.01422349. Write $\omega=\Omega h^2$ and compare at equal volume.

| Evolution at identical initial amplitudes | Late field density $\omega$ |
| --- | ---: |
| Each group split equally among three axes | 0.12019649355 |
| Both groups on the same axis | 0.12020000000 |
| Aligned minus isotropic | +0.00000350645 |

Divide the difference by the aligned total to get $2.917\times10^{-5}$. The total already includes it. Adding it as a separate fluid would count it twice. Split the short wave equally between the two transverse axes and the correction becomes about −19.15 ppm. Interval arithmetic and analytic tail bounds check the sign of the leading radiation-limit coefficient. The finite-amplitude results rely on numerical integration. [Budget](data/combined.csv) · [Sign check](data/mix_bounds.json) · [Electron–positron sensitivity](data/thermal.csv)

## 2. What counts as clustering and lensing agreement?

Adopt the flat reference parameters in [Planck 2018 VI, Table 2](https://arxiv.org/pdf/1807.06209#page=16). Hold the primordial amplitude fixed for both [BOSS DR12 galaxy distances, expansion and growth](https://arxiv.org/pdf/1607.03155#page=20) and the [Planck 2018 CMB lensing reconstruction](https://arxiv.org/pdf/1807.06210#page=9). Use the published covariance in each case, including band windows and response corrections for lensing. The three growth entries already belong to the BOSS nine. Their scores cannot be added.

| Aligned pair mass (eV) | Feedback (ppm) | Short-scale power ratio | BOSS χ², 9 entries | Planck χ², 9 bands |
| --- | ---: | ---: | ---: | ---: |
| $10^{-22}$ | +923.75 | 0.0036 | 7.88 | 9.14 |
| $10^{-21}$ | +291.84 | 0.2104 | 7.90 | 9.11 |
| $10^{-20}$ | +92.26 | 0.6111 | 7.90 | 9.10 |
| $10^{-19}$ | +29.17 | **0.9391** | 7.90 | 9.10 |

The last two columns barely change even as the small-scale power changes dramatically. The power ratio compares linear matter power with cold dark matter at redshift 3, averaged over directions and over $\ln k$ between 8 and $12\,h\,\mathrm{Mpc}^{-1}$. We chose a threshold of 0.90 for this band and three individual scales, with separate checks on scale dependence of growth and three χ² values. Of these four pairs only the final one clears every check. [All entries and variants](data/mixed_streams.csv) · [Thresholds](data/criteria.json)

![The two angular means nearly coincide, but the two-wave model has a pronounced directional split.](figures/balanced-en.png)

At $k=10\,h\,\mathrm{Mpc}^{-1}$ the main pair retains just 82.2% of the cold power along its axis and almost all of it perpendicular to the axis. Adding a third wavelength makes the three directional second moments of velocity exactly equal at leading order while keeping positive feedback. Fourth moments still distinguish the axes. Section 46 gives a check with integer weights.

**Scope.** Finite carrier perturbations use a subhorizon counterstream approximation matched to cold transfer functions. We also ran a zero-momentum scalar control and an isotropic particle comparison. A complete anisotropic perturbation calculation evolving the fields, radiation and metric together from superhorizon initial data remains open. There is no joint fit to primary CMB data, the Lyman-alpha forest, haloes or galaxy lensing. Our thresholds have no interpretation as observational mass limits.

A separate shell calculation evolves the same seed to a time before shell crossing. At 30 kpc in projection the reduced deflections are 2.026 and 1.926 milliarcseconds for the cold and heavy cases. **This is a prediction for a synthetic peak.** The observational lensing test in the table uses the CMB. [Peak and light rays](data/peak_lens.csv)

## 3. Reading energy from geometry

The [sphere essay](../standing-wave-notes/README.md) began with the two-site price in Euclidean tensor geometry. Here we place seven stations on a spatial slice and measure twelve edges. The extension adopted in this series maximises the sum of independent link prices over Euclidean placements that expand no pairwise geodesic distance. All twelve bounds can be reached simultaneously for a sufficiently small array. Total length gives spatial scalar curvature. Individual length rates give expansion and shear. With a known cosmological constant, the [Hamiltonian constraint of general relativity](https://arxiv.org/pdf/gr-qc/0703035#page=60) then gives the total energy density measured by a normal observer.

How much could light alone reveal? Section 61 directs nine local beams through a single event. Differences between opposite directions give energy flux components. Three diagonals recover off-diagonal stresses. **Raising the density from 0.32 to 0.39 with the corresponding vacuum pressure leaves all nine focusing values unchanged.** Even all possible null directions miss a term proportional to the metric. With a known cosmological constant, the density from the stations supplies exactly the missing datum. This is a local focusing statement. Vacuum energy still affects distance through expansion. [Nine-ray inversion](data/tomography.json)

In a separate two-particle superposition, a density harmonic can disappear while transverse light still responds to pressure fluctuations. State normalisation, stress covariance and the approximate late-time conservation of oscillator action play distinct roles. The finite-mode experiment has yet to yield the macroscopic initial conditions used in the cosmology. [Station readings](data/octahedron.csv) · [Light and fluctuations](data/beam_checks.json)

## 4. Can measurements suggest the model?

Switch off self-gravity and dispersion. Impose a faint density grating on matter with unknown velocities and let it stream freely. The surviving in-phase component is $G(s)=\langle\cos(s\cdot v)\rangle$. Give the inversion the [first eleven axial readings](data/probes.csv), withholding the number of streams. It can recover the separate distributions along each axis. Perfect knowledge of every marginal would still leave open which components move together.

![Two distributions give identical results for the first eleven axial probes. Four diagonals distinguish them.](figures/diagonal-en.png)

Fix those eleven probes, the absolute component bound of 16 and the integer sampling box $|n_x|,|n_y|\leq3$, $|n_z|\leq5$ with step $\pi/16$. For this particular record the required count depends on the aim.

- **11 + 1.** Add $(1,1,5)$. Exact data identify the part of the velocity distribution symmetric under reversal. With errors bounded by $\epsilon$, the largest hidden share of a specified class of oblique motions scales as $\sqrt{\epsilon}$.
- **11 + 3.** Use $(1,1,2)$, $(1,1,-2)$ and $(2,2,0)$ instead. The hidden share is now bounded by a constant times $\epsilon$. No pair suffices.
- **11 + 4.** Require every added direction to have three nonzero coordinates and the minimum rises to four. The rank condition behind the counterexamples was checked for all 955,860 triples using integer minors with rounding bounds.

The share counts material with at least two absolute velocity components between 4 and 12, inclusive. The error bars are centred on the ideal record. Other data, noise models or experimental freedoms call for a new calculation. A sky survey does not hand us these cosine measurements. Section 60 separately quantifies how well real survey summaries can distinguish two fixed alternatives.

![A realised lower bound with twelve readings and guaranteed upper bounds for two other designs.](figures/stability-en.png)

## Try it

- Download [explore.html](explore.html) and open it in a browser. The single file works offline. Select English in the top right. GitHub previews the source.
- The [data and replication guide](DATA.md) maps tables to scripts and records the inputs. Only NumPy and SciPy are required for `python reproduce.py check` in this directory.
- To test the measurement counts alone, add `python-flint` and run `python design.py`. The script uses the bundled axial readings without downloading survey data. Try changing the [near-indistinguishable distribution](data/noise_trials.csv).

[Part I](../geometry-lab/README.en.md) · [Part II](../geometry-feedback/README.en.md) · [Contents](../README.md)
