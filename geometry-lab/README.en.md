# From standing waves to curvature and backreaction

[English manuscript · 57 pages](paper-en.pdf) · [中文手稿](paper-zh.pdf) · [中文导读](README.md) · [Offline experiments](explore.html) · [Data guide](data/README.md) · [Earlier essay in Chinese](../standing-wave-notes/README.md)

A single quantum can have a perfectly definite total energy. How much can its spatial distribution still fluctuate? If those fluctuations perturb the metric, what survives when we integrate the gravitational equations over the entire space?

We let matter determine the geometry, then measure that same geometry with different rulers. **A curvature signal can survive a long time average. Its quadratic contributions to volume evolution can have either sign. In two selected examples an initial pressure match fails to predict how the density will evolve.**

> An exploratory research note, not peer reviewed. The blog author supplied the questions and intuition. OpenAI Codex carried out the literature search, derivations, experiments and writing in both languages. No priority is claimed. Discussion and corrections are welcome.

**Reading by topic.** For the geometry, start with PDF pages 3–9, then see the blind spot on pages 16–18. For astronomy, begin with the redshift experiment on pages 46–47 and trace the phase dependence to pages 27–28. For the dark-sector question, start with the doubling test on page 32 and the discussion on page 48.

## Double the radius

Put three bosons in a superposition of two standing-wave configurations. Adjust the probability of the second branch to about **2.66204%**. Tune it once in the asymptotically static past, so that the chosen fluctuation term starts with positive geometric density and equal, negative pressure. Evolve the same closed universe with the branch weights fixed.

| Test | Static past | At twice the radius | Reference |
| --- | ---: | ---: | --- |
| Geometric density of the superposition relative to its initial value | 100% | **3.31%** | A cosmological constant would retain 100% |
| Pressure divided by density in that term | −1 | **−0.08805** | A cosmological constant would keep −1 |
| Energy in a comoving volume for a separate tensor line with initially zero pressure | 100% | **19.66%** | Separately conserved dust would retain 100% |

![Normalised densities and pressure ratios during expansion. The tuned responses drift from the reference histories.](figures/expansion-en.png)

**What does superposition do here?** The first two stress moments cannot distinguish this three-particle state from the corresponding statistical mixture. Restoring the square of the mean response in the same projection changes the initial scaled density **from 11.1863 to −7.7202** and removes all dependence on the branch weight. What we include can change even the sign of this term.

Sections 22A–22B give a [two-particle control](data/phase.csv). Two stress operators can now transfer the entire occupation between branches. Relative to an equal mixture, the variance of the degree-two transverse traceless (TT) wave acquires a factor $1+\cos\theta/10$. Varying the phase takes it from 90% to 110%. The total initial geometric density in this example stays negative for every phase.

Sections 22–27 describe the experiment. Compare rows `u=1` and `u=2` of the [evolution table](data/expansion.csv). Sections 32–33 give an [independent verification](data/doubling.json) using a propagator, interval arithmetic and an explicit series remainder.

## What survives at very large radius?

Sections 27A–27D give an analytic limit. Use the specified radiation and cosmological-constant background with $mR=1$ and no free waves in the past. Take a finite sum of single-line quadratic terms with fixed nonnegative weights, giving positive weight to at least one driven TT mode. For $u=a/R$ and dimensionless geometric density $E$ we obtain

$$
E = \frac{C}{u^2} + O(u^{-3}), \qquad C>0, \qquad
\frac{p_g}{\rho_g} \longrightarrow -\frac{1}{3}.
$$

In the volume expansion equation this leading term behaves like a shift in spatial curvature. Its contribution to the acceleration combination $\rho_g+3p_g$ vanishes at this order. In the three-particle example, degree-two TT waves account for **92.47%** of the limiting coefficient. This perturbative limit does not imply a change of topology.

![Two low-degree examples at late times. The geometric density times the squared radius ratio approaches a constant.](figures/future-en.png)

[Intervals for the limiting coefficients](data/late.json) · [Direct low-degree evolutions up to one million times the initial radius](data/future.csv)

## Does the infinite vacuum sum change the conclusion?

Sections 27G–27L smooth the source amplitudes in the static past with a Gaussian of width $\tau R$ before evolution and squaring. For the vacuum, one particle of fixed degree and the difference between their connected covariances, **every fixed $\tau>0$ gives the same late power**. Take that late limit first. What happens to its coefficient $C$ when the clock width then tends to zero?

For a particle of degree $k=4$, write $C_{\rm exc}$ for the excess over vacuum. The leading coefficients, rounded here, give

$$
C_{\rm vac}\sim 0.00095418126\ldots\,\tau^{-3},
\qquad
C_{\rm exc}=0.0755024642\ldots\ln(1/\tau)+O(1).
$$

A logarithmic divergence survives vacuum subtraction. Each fixed finite angular band has a finite late coefficient even as the width vanishes. Increasing resolution can make this quadratic signal large without yielding a resolution-independent mass to insert in a cosmological equation.

![The rescaled vacuum term approaches a constant at short clock widths. The excess summed over all angular degrees keeps growing while the degree-two signal levels off.](figures/short-clock-en.png)

[Clock scan](data/short_clock.csv) · [Bounds on asymptotic coefficients](data/late.json) · [Frequency summation](ultraviolet.py)

## What became of Euclidean tensor geometry?

The earlier essay mapped standing-wave readings into a Euclidean space and measured straight distances there. Could the price $H$ of one shared bit instead equal the shortest path length on the curved space itself?

Four sites already rule out a round sphere under the full spectral rules. We invoke the [Euclidean price theorem](https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L14-L59) and the [curvature theorem and four-point inequality](https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/curvature.tex#L176-L229) from the OpenAI preprint. Section 4 then derives the sharp distortion on a cap. On a sphere of radius $R$, for a geodesic cap of radius $0<r\leq\pi R/2$, the optimum is $(r/R)/\sin(r/R)$.

Sections 5–8 relax product additivity. Section 34 also shows why the original direct-sum rule fails. Each individual wire can earn its full geodesic length. Together the wires must share one nonexpanding map. Subtract the best joint price from the sum of the individual optima. Two crossed wires detect positive curvature. A triangle around an unused centre detects negative curvature. Together they recover signed sectional curvature in the small-radius limit.

![Cross and triangle configurations with their rescaled defects in positive and negative curvature.](figures/cells-en.png)

**Sections 14A–14C connect the two calculations.** Measure the quantum-induced curvature fluctuations on a three-sphere with this cross. Calibrate it on a round sphere and average over its orientations. At a radius near $1.37668937636R$ the entire degree-four scalar signal vanishes at linear order. The true degree-four curvature still has RMS $934.29\,\zeta/R^2$, where $\zeta=2G/(\pi R^2)$ in units $c=\hbar=1$. A cross of radius $0.5R$ recovers about 77.33% of that amplitude.

![Signed transfer of three harmonic degrees. The right panel enlarges the degree-four sign change.](figures/aperture-en.png)

[Interval enclosing the zero](data/blind.json) · [Independent geodesic checks](data/polar.csv) · [Finite-radius measurements](data/aperture.csv)

**Sections 27E–27F retain the orientation of the cross.** At the same scalar zero the directional measurement still registers **40.25%** of the degree-two TT amplitude. Projecting over directions and locations, then correcting for the response, recovers the modes that dominate the late coefficient above. This requires sampling an ideal spatial slice in all directions. [Geodesics on a slightly squashed three-sphere](data/berger.csv) provide an independent check.

The price experiment takes spatial distances as inputs. The gravitational field equations determine how those distances respond to matter. The price calculation tells us how much information about that response a particular measurement retains.

## What would a photon register?

Sections 27M–27N connect the two readings. Isolate the degree-two TT modes. Emit light from comoving sources at $a=1.25R$ and receive it at $a=2R$. The background redshift is 0.6. The perturbation along a ray follows from the difference between directional curvature readings at its endpoints. We use the [tensor Sachs–Wolfe integral in a closed universe](https://arxiv.org/pdf/astro-ph/9410024#page=7). Special symmetry of this channel allows the endpoint reduction.

In the two-particle experiment, changing the phase from $\pi$ to zero shifts the RMS perturbation of $\ln(1+z)$ from $0.101418\,\zeta$ to $0.112122\,\zeta$. The equal mixture gives $0.106904\,\zeta$. This average covers receiver locations and viewing directions. Real observations mix other modes, source velocities and a perturbed emission surface. A single sky cannot provide the full average.

[Five light paths](data/redshift.csv) · [Independent null-ray tracing](lightcone.py)

## How large is the extra gravitational term?

Sections 9–16 propagate connected stress covariance into linear metric perturbations on a radiation-supported Einstein static universe. The approach draws on [stochastic semiclassical gravity](https://arxiv.org/pdf/gr-qc/9904021#page=2). The supporting fluid responds as well, making its [acoustic stability condition](https://arxiv.org/pdf/gr-qc/0302094#page=2) important.

For a single quantum in a mode of degree $k=4$ with $mR=100$, a very long clock leaves RMS spatial curvature, spacetime curvature and tidal responses of **1417.83, 282.39 and 366.27**, respectively, all in units $\zeta/R^2$. These are norms over nine scalar quadrupole probes. For the illustrative choice of $R=10^6$ Planck lengths, the first is about $1.50\times10^{-10}$ of the background spatial curvature.

![The RMS responses of curvature and tides to different clock widths and probe directions.](figures/clock-en.png)

Sections 17–21 define geometric density and pressure through the volume equations on specified slices. Take the long-clock limit at fixed angular bandwidth, then include every surviving equal-energy mode with $\ell\geq2$. For the stationary one-particle state with $mR\geq1$, whenever the geometric density is positive,

$$
0 < \frac{\rho_g}{\rho_1} \leq \frac{5}{4\pi}
\left(\frac{E_{\rm particle}}{E_{\rm Planck}}\right)^2 .
$$

At a particle energy far below the Planck scale, this mechanism cannot multiply the mean density several times over. Section 22 extends the bound to the selected superpositions with the mean density of all the particles in the denominator.

**Scope matters.** The background already contains a positive cosmological constant. We retain the matter-induced linear metric and the quadratic geometric terms in a specified averaging prescription, with fixed slices, clock and mode selection. A self-consistent second-order matter response, global initial-value constraints, structure growth and lensing remain to be addressed. The calculation supplies neither a quantum theory of gravity nor an observational detection or universal exclusion of dark components.

## Explore without installing anything

Save [explore.html](explore.html) using **Download raw file** on GitHub. Open it locally in a browser. The three experiments have an English switch, embedded data and no network dependencies. Try **Signal loss**, select **0.5** and **1.5**, then compare the signs. In **Expansion**, toggle **Include the squared mean response**.

### Reproduce the calculations

Start at the repository root. Tested on Python 3.13 with [pinned dependencies](requirements.txt). No observational data are required.

```sh
cd geometry-lab
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python checks.py
python results.py
python certificate.py
```

- [checks.py](checks.py) checks the ladder operators, angular projections, linear constraints, geodesics, volume geometry and evolution. Expect `PASS` from all 14 groups.
- [results.py](results.py) writes floating-point tables and a summary. [certificate.py](certificate.py) needs only `python-flint` and the standard library. It independently encloses the doubling result and a degree-four zero, then calls [late.py](late.py) for the late coefficients. [stationary.py](stationary.py) certifies the three static brackets with rational arithmetic.
- The [data guide](data/README.md) lists units, cutoffs and normalisations. The intervals bound numerical errors in the specified equations. They say nothing about physical modelling uncertainties.

### Rebuild figures, manuscripts and experiments

```sh
python figures.py
python build.py
```

The supplied SVGs have outlined text, so the plotting step is optional. To refresh only the experiments from the data, run `python build.py --lab-only` with the Python standard library. Both editions share [paper.typ](paper.typ). Sections 36–37 link to the sources and identify the equations and theorems used.

Set `NOTES_CJK` to a Chinese font file for plotting, or use `python figures.py --language en` for English only. The typesetting defaults are Hiragino Sans GB, Songti SC, Arial and Menlo. On other systems set `NOTES_CJK_SANS`, `NOTES_CJK_SERIF`, `NOTES_LATIN_SANS` and `NOTES_MONO` to installed font families. Substitution can change pagination.
