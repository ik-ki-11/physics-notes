# Does −1/3 survive matter backreaction?

[English manuscript · 54 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Offline experiments](explore.html) · [Previous study](../geometry-lab/README.en.md)

Suppose an expanding universe acquires a small gravitational correction. At one instant its pressure vanishes. Have we found a little dark matter?

One way to check is to treat the extra density as dust and predict how much more it should focus a narrow beam. Then send light through the actual geometry.

In an axisymmetric model solved here, the pressure correction crosses zero twice. At these instants the increase in local focusing is just **49.36% and 61.37%** of the prediction for homogeneous dust of equal density. This comparison holds spatial curvature and the reference model fixed. Even in this simple universe a measurement of expansion alone can misidentify what is gravitating.

> A research note for discussion, without peer review. The blog author proposed the questions. OpenAI Codex searched the literature, derived the equations, performed the computations and checks, and wrote both editions. Corrections and counterexamples are welcome in [Issues](https://github.com/ik-ki-11/physics-notes/issues).

## Back to the original three particles

The [previous study](../geometry-lab/README.en.md) placed standing waves on a three-sphere. Matter perturbed the geometry. How does the new geometry change the waves? Where does the radiation supporting the universe flow? How much must its initial abundance change to maintain equilibrium in the distant past?

Let $u$ be the volume radius in units of the reference radius $R$. Compare solutions when each reaches the **same volume**. The plotted $w$ refers only to the pressure and density of the correction. A separately conserved density proportional to $u^{-j}$ has $w=j/3-1$.

![The corrected pressure ratio crosses zero twice and approaches the same late limit as the geometric contribution](figures/crossings-en.png)

Keep the original three-particle superposition, mass $mR=1$ and mode selection. Include number-conserving fluctuations within one energy level. The volume calculation contains 3,070 angular channels with degeneracies included in their weights. Interval calculations cover the full future trajectory.

| Volume radius $u$ | Geometry alone | Including field, radiation and initial adjustment |
|---|---:|---:|
| Limit from above at 1 | −1 | Density tends to zero, no finite pressure ratio |
| 1.25 | −0.680 | −0.815 |
| 2 | −0.08805 | **+0.17968** |
| 4 | +0.226 | +0.317 |
| Late limit | −1/3 | **−1/3** |

At the starting point the geometric contribution is $+11.18630$ in the units of §11. The field contributes $-31.56051$, radiation motion and redistribution $+13.72916$, and the initial adjustment $+6.64505$. Their sum is exactly zero while pressure remains negative. Tuning the geometric term to $w=-1$ does not tune the sum.

The quadratic density coefficient at late times is

$$
e(u)=\frac{0.01176103924\ldots}{u^2}
-\frac{1.85052\ldots\times10^{-12}}{u^3}
+\frac{15.389487\ldots}{u^4}+O(u^{-5}).
$$

- **The late ratio survives.** The leading coefficient rises by about 14 parts per million. This term cancels out of $\rho+3p$.
- **The term with dust dilution is negative here.** Total pressure vanishes at $u\approx1.62825$ and $36.34859$. Balancing just radiation-like and curvature-like pressures already predicts the second zero at $u\approx36.17$.
- **The resemblance is brief.** For an illustrative tolerance $|w|<0.05$, the longer interval extends from $31.287$ to $42.241$, about 35% growth in radius. The only interval with $|w+1|<0.05$ is approximately $1.21340<u<1.22758$. The instant with $w=-1$ is the density maximum.

See [expansion.csv](data/expansion.csv) for the trajectory and [intervals.json](data/intervals.json) for root brackets, coefficients and bounds over all radii.

## Could particles gravitate several times more strongly?

Let $X=1025\,\ell_{\rm P}/R$ be the initial energy per particle in Planck units. Write $F_{\rm conn}$ for the connected quadratic correction and $F_d$ for the direct first-order contribution of the particles to the squared expansion rate. Sections 27A and 31A give

$$
0<\frac{F_{\rm conn}}{F_d}<2.559 X^2\quad (u>1).
$$

Restricting to the two intervals with $|w|<0.05$ lowers the upper bound to $0.005652X^2$. These bounds apply to the specified quadratic contribution. Higher orders are outside the estimate.

For illustration set $R=10^6\ell_{\rm P}$. At double radius the correction is about $2.29\times10^{-9}$ of the direct particle contribution. Divide instead by what remains after reducing the initial radiation to maintain equilibrium. The same correction is now about $0.117\%$ of the net first-order change. The large difference comes from cancellation in the denominator. No observed abundance enters this example.

## Which equations were solved together?

Three calculations address different aspects of the question.

| Example | Scope | Checks |
|---|---|---|
| Axisymmetric three-sphere, §§4–9 | Two nonlinear branches at equal total occupation, axial and uniform. Gravity, a free scalar field and radiation coevolve | [Finite couplings](data/nonlinear.csv) · [Future boundary](data/nonlinear_future.csv) |
| Original three-particle superposition, §§10–17 | Compute the quadratic volume response to commuting source coefficients. Contract it with the symmetrised covariance of the projected number operators | [Channel coefficients](data/coefficients.csv) · [Enclosures](data/intervals.json) |
| One particle in a wave with nodes, §§18–22 | Solve the metric, field, radiation density and flow point by point through second order under spherical symmetry. Repeat at $k=2$ and $4$ | [Local and integrated answers](data/radial.csv) · [Seven residuals](data/residuals.csv) |

For a concrete check on the last row, the wave at $k=2$ is $4\cos^2\chi-1$. At $\chi=\pi/3$ its value vanishes while the squared gradient equals 12. A map of field magnitude alone would miss energy at this node. After integrating the local solution the quadratic density coefficients agree with an independent volume calculation to better than $5\times10^{-12}$ in absolute value at ten test points.

The semiclassical source here is the finite stress difference between occupied and reference states evaluated on the same metric. The three-particle calculation supplies no joint pointwise quantum metric for arbitrary noncommuting fluctuations. Full vacuum polarisation, noise and dissipation, transitions between energy levels and quantised gravity remain outside the model. For stochastic versus mean-stress equations see [Martín and Verdaguer, §II](https://arxiv.org/pdf/gr-qc/9904021#page=2). Compare the static compact-space constraints with [Losic and Unruh](https://arxiv.org/pdf/gr-qc/0408011#page=2).

## What can a superposition phase do?

Place two particles in axial or transverse standing waves, form the orthogonal branches of §8 and vary their relative phase. At $\cos\theta=-1/3$, about $109.47^\circ$, the mean stress is isotropic. If axial and transverse occupations are resolved first and their separately computed solutions averaged, half the axial quadratic response survives.

![Phase dependence of two distinct prescriptions for the quadratic response](figures/phase-en.png)

Conditional averaging adds a branch assumption. A superposition alone does not specify the gravitational prescription. In the original three-particle state two number-conserving bilinears can move at most two particles. They cannot detect the relative phase between the two three-particle branches. The two-particle illustration deliberately exposes the distinction.

## Where Euclidean tensor geometry enters

Consider a cross with four endpoints. Each diagonal carries an independent shared bit. Maximise their joint price over Euclidean placements that increase no pair distance. [Theorem 1.1 of the OpenAI preprint](https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf#page=2) supplies the Euclidean price. The outer maximisation is the curved-space readout chosen in the [earlier study](../geometry-lab/README.en.md).

![Two calibrated crosses and the increasing sensitivity of shape reconstruction on larger spheres](figures/rulers-en.png)

Sections 9A–9D prove a local result for a nearly round geometry with a known symmetry axis. **Two distinct arm lengths recover the volume radius and the axial deformation together**, provided both arms are shorter than a quarter of the reference great circle. Four prices at two epochs then predict redshift in this model. Against independent photon propagation, 68 noiseless tests give a maximum absolute discrepancy of about $5.6\times10^{-12}$ in $1+z$. Shrinking both arms at fixed ratio increases error amplification as the inverse fourth power of arm length. The prices serve as measurements. Einstein's equations supply the dynamics.

[Cross inversion](data/ruler.csv) · [Photon check](data/light.csv) · [Quaternion geodesics, Eq. (4)](https://arxiv.org/pdf/1504.05472#page=4) · [Cut time on the three-sphere, Theorem 2](https://arxiv.org/pdf/1710.02945#page=3)

## A second test with beams of light

The two zeros in the opening example belong to the axial model, at $u\approx2.034$ and $6.502$. There is an identity valid even at finite deformation. Let $b$ denote the shape variable, $\mathcal Q$ the change in sky-averaged null Ricci focusing at unit local photon energy in the units of §26A, and $F,P$ the density and pressure differences inferred from volume expansion and acceleration. Then

$$
F+P-\mathcal Q
=\frac{\dot b^2}{2}+\frac{2[1-\mathcal K(b)]}{3u^2},
\qquad \mathcal K(b)=\frac{4e^b-e^{4b}}{3}\leq 1 .
$$

An additional homogeneous fluid reproducing those $F,P$ at fixed curvature would give zero on the right. Either nonzero shape or shear lets a beam distinguish the two interpretations.

**What if we refit curvature?** Section 26D allows arbitrary matter in a homogeneous and isotropic fit, holding the full volume expansion history, the reference and the scale-factor normalisation fixed. A single observation of local focusing can always be matched. The two epochs above require different curvatures. Even the best constant curvature gives a relative error of about **64.34%** or more in at least one of the two focusing increments.

Each denominator is small. At $\epsilon=0.01$ the two quadratic increments amount to only 2.13 and 6.55 parts per million of the zeroth-order background focusing. The comparison uses ideal models and does not estimate observational sensitivity.

![The mean angular distance can agree near redshift 0.63437 while the directional scatter remains](figures/optics-en.png)

Now select sources at the same **observed redshift**. Force a round model to copy the full axial expansion history. For $u_o=2$ near $z\approx0.63437$, mean angular diameter distances can agree through second order while differences between directions appear at first order. This redshift depends on the background and observing epoch. The finite-beam calculation uses the [standard screen and Jacobi map definitions](https://arxiv.org/pdf/1410.8473#page=3). Sections 26B–26C and 37A–37C give the trajectories and bounds.

[Local focusing](data/focusing.json) · [Refitting curvature](data/curvature_fit.csv) · [Distances](data/optics.csv) · [Independent bundles](data/bundles.csv) · [Redshift bracket](data/light_bounds.json)

## Changing the mass changes the answer

![Slow dilution for a light field and a small cycle mean inside much larger heavy-field oscillations](figures/mass-en.png)

- **A dark-energy-like example.** At $mR=0.1$ the late axial contrast is positive with $w\to-0.99555$. For coupling $\epsilon=0.01$, the field feedback is about $0.041\%$ of the direct field contribution. The original light field supplies nearly all the slow component. The background already contains a positive cosmological constant.
- **A dust-like example.** At $mR=1.6$ multiply the field's quadratic density and pressure by $u^3$ and average over a full cycle in $\ln u$. The density coefficient is positive and mean pressure vanishes. One cycle spans a radius factor of about 6.39. The more slowly decaying geometric term still leads the full contrast.
- **Even the sign matters.** At $mR=1.2$ the mean field correction is negative. At least one sign change lies in $1.509732<mR<1.509734$. This concerns a field contribution to a difference between branches. Uniqueness is open.

[Mass enclosures](data/mass_bounds.json) · [Sign bracket](data/sign_change.json) · [Late field exponents, Eqs. (11)–(12)](https://arxiv.org/pdf/2205.11550#page=5) · [Scale-dependent clustering of wave dark matter](https://arxiv.org/pdf/astro-ph/0003365#page=1)

Wave feedback can produce both kinds of scaling in these restricted examples. Explaining the actual dark sector would also require the correct abundance, structure growth and lensing. The present results do not establish such an explanation.

## Reproduction

Download the raw [explore.html](explore.html) file and open it in a browser. Choose **English**. All data are embedded. Try **Second zero**, then **Phase → Zero mean shape**. In **Light beams**, choose **Mean match** and check the directional scatter where the curves meet. Keep the PDFs beside the file to use the local links.

From this directory, the following commands use Python 3.13 with the versions in [requirements.txt](requirements.txt). To run just the tests after installing dependencies, use `python checks.py` with the published tables.

```bash
python3 -m venv ~/.venvs/geometry-feedback
source ~/.venvs/geometry-feedback/bin/activate
python -m pip install -r requirements.txt
python experiment.py
python enclosure.py
python mass_bounds.py
python light_bounds.py
python checks.py
python figures.py
python build.py
```

- [experiment.py](experiment.py) generates floating-point results. [enclosure.py](enclosure.py), [mass_bounds.py](mass_bounds.py) and [light_bounds.py](light_bounds.py) rebuild the enclosures without reading the floating-point curves. The bounds rely on the analytic tail estimates and specified parameters.
- [checks.py](checks.py) runs 25 tests. The paper distinguishes observed numerical agreement from analytic remainder control. All inputs are model parameters. No observational dataset is used.
- [figures.py](figures.py) accepts `--language en`. For Chinese plots, set `NOTES_CJK` to an installed Chinese font file if needed. The vector figures are included, so this step is optional for rebuilding the manuscripts.
- [build.py](build.py) refreshes the standalone data and compiles both editions from [paper.typ](paper.typ). The defaults use macOS fonts. Override installed family names with `NOTES_CJK_SANS`, `NOTES_CJK_SERIF`, `NOTES_LATIN_SANS` and `NOTES_MONO`.
- The [data index](data/README.md) explains units, normalisations and checks. Numbered cross-references in the PDFs are clickable.
