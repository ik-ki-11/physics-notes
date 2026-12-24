# Can scattering zeros identify a string state?

[English manuscript · 42 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Download the offline experiments](https://github.com/ik-ki-11/physics-notes/raw/main/string-resonances/experiment.zip) · [Data and reproduction](DATA.md)

Imagine an accelerator powerful enough to excite a string to its sixth massive level. Collide two particles head-on and vary the outgoing direction. At five angles the contribution from this resonance vanishes. Three of the zeros have appeared before. Two are new.

**If we cross out the familiar zeros, can what remains stand for a particle on its own?**

In the open-superstring model studied here, the simplest attempt fails. Keeping just the two new zeros produces a negative weight where a squared coupling should be. Restoring one zero seen at an earlier level turns out to fix the relative strength of a particular interaction.

![The angular residue at level six has five zeros. After accounting for the helicities, spin seven carries a forward weight of 162/5005.](figures/resonance-en.png)

> This is the fifth research note in a self-study series. It has not been peer reviewed. The blog author proposed the question. OpenAI Codex checked the literature, developed the arguments, wrote and ran the code, produced the figures and wrote both editions. The inputs are analytic formulae and synthetic data. We use no collider observations. Corrections and independent calculations are welcome in [Issues](https://github.com/ik-ki-11/physics-notes/issues).

## What can we calculate?

Take two coincident D3-branes in flat ten-dimensional type IIB string theory. Open strings end on the branes. The three spatial directions along a brane and time support a four-dimensional scattering experiment. We scatter four massless gauge bosons at weak coupling, keeping the leading disk world-sheet. [Sections 2, 5 and 14](paper-en.pdf#page=3) specify the conventions.

Write $M_s=1/\sqrt{\alpha'}$ for the string scale and $g$ for the gauge coupling. Choose colours 1 and 2 with opposite helicities. These select intermediate colour 3. Colour here labels endpoint matrices in the model.

| Level-six quantity | Result | Interpretation |
| --- | --- | --- |
| Mass | $M_6=\sqrt{6}\,M_s$ | About 2.44949 times the first massive level |
| Highest spin | $J=7$ | One copy at fixed colour, with 15 spin projections |
| Forward weight | $W_6=162/5005$ | About 3.24% of the forward residue in this channel |
| Three-point magnitude | $\lvert\mathcal F_6\rvert=\sqrt{1944/5005}\,gM_s$ | Approximately $0.623227\,gM_s$ |
| Partial width to the specified pair | $\Gamma_{\rm pair}/(g^2 M_6)\simeq 8.58578\times10^{-5}$ | One colour and helicity assignment, counted once in [§18](paper-en.pdf#page=19) |

The highest spin is special because it occurs only once. At the same level and colour there are 128971 spin-one copies. Measuring their joint contribution gives a sum of squared couplings. Rotating the basis in that degenerate subspace leaves the reading unchanged.

We checked the interaction in two ways. We projected a four-point angular distribution and separately evaluated the [vertex of two gauge bosons and a massive string state](https://arxiv.org/pdf/1011.1235#page=10). The calculations share a level-one normalisation. Their relative strengths agree as exact fractions through level 60. [View the table](data/leading.csv)

**Absolute masses and couplings still require calibration.** The calculation gives no mass for the electron and identifies no observed spin-seven particle. On a single brane, an Abelian four-gauge-boson probe would miss every even level.

## Where primes enter

Many combinations of oscillators produce the same level. In the bosonic string, which has 24 transverse oscillator directions, a logarithmic derivative of the state generating function recovers a divisor sum. For integers $n>1$, that sum equals $n+1$ precisely when $n$ is prime.

The superstring adds world-sheet fermions. Repeating the old test on the bosonic states of the superstring now misses even the prime 2. [Sections 3 and 4](paper-en.pdf#page=4) compare the two counts.

This suggests a more precise question about indivisible information in a vibration. Which angular features appear for the first time, and do they pick out an irreducible spin representation? Reducing a fraction will answer the first question. The second takes a scattering calculation.

Near a resonance, one term in the amplitude has denominator $s-M_n^2$. Multiply the amplitude by that denominator and take $s\to M_n^2$. The limit is the **residue** at the pole. Strip the known factors and normalise the angular function to one in the forward direction.

$$
x=\frac{1-\cos\theta}{2},\qquad
F_n(\cos\theta)=\prod_{k=1}^{n-1}\left(1-\frac{nx}{k}\right).
$$

The variable $x$ is a function of the scattering angle. Regular terms or other channels may still contribute at a zero of the residue. This expression follows from [Feng and Taylor's four-gauge-boson amplitude](https://arxiv.org/pdf/1110.1087#page=3).

![Zeros at levels two through twelve. Orange dots mark first appearances. Blue squares mark inherited zeros.](figures/nodes-en.png)

Reduce a zero $k/n$ to its lowest terms $j/d$. Its first level is $d$ and it returns every $d$ levels thereafter. Level six gives the following pattern.

| Position $x$ | $1/6$ | $2/6$ | $3/6$ | $4/6$ | $5/6$ |
| --- | --- | --- | --- | --- | --- |
| First level | 6 | 3 | 2 | 3 | 6 |
| Matrices accepting the mark | 1 | 3 | 4 | 3 | 1 |

The last row connects to our earlier interest in [arithmetic tensor geometry](https://github.com/openai/math/blob/main/preprints/Simultaneous-adelic-comparison-and-arithmetic-tensor-geometry-December-14-2026/build/main.tex#L83-L105). Write an index-$n$ sublattice in row Hermite normal form. Count the matrices that send the column $(k,0)^{\mathsf{T}}$ to zero modulo $n$. The count is $\sigma_1(\gcd(n,k))$. It equals one exactly when the zero is new. [Section 8](paper-en.pdf#page=9) gives a short proof.

The matrix test organises the fractions. Relating them to particle momenta also requires the dynamics of string scattering.

## Why the new factor fails on its own

The two new roots at level six correspond to $z=\cos\theta=\pm2/3$. The polynomial of lowest degree with these roots and unit forward value has the Legendre expansion

$$
B_6(z)=\frac{9z^2-4}{5}=-\frac15P_0(z)+\frac65P_2(z).
$$

In equal-helicity elastic scattering these coefficients must be nonnegative squared-coupling weights. The scalar coefficient fails that test.

There is a geometric check. Superpose three mutually perpendicular incident directions with equal amplitudes. The expression above would give squared norm $1+2B_6(0)=-3/5$. The corresponding triangle has three sides of length $\sqrt{18/5}$ and a circumradius greater than one. It cannot fit on the unit sphere required by the normalisation. [Sections 19 and 31](paper-en.pdf#page=20) connect this obstruction to the earlier [standing-wave note](../standing-wave-notes/README.md).

## How much information is one old zero worth?

Allow spins 1, 3 and 5 in the equal-helicity channel. Require nonnegative weights that sum to one and preserve the two new zeros. Writing $t$ for the spin-five weight gives

$$
(w_1,w_3,w_5)=\left(\frac7{25}+\frac{t}{20},\ \frac{18}{25}-\frac{21t}{20},\ t\right),
\qquad 0\le t\le\frac{24}{35}.
$$

![The same pair of new roots leaves different predictions at the inherited third-level zero.](figures/family-en.png)

The same polynomial gives the opposite-helicity spin-seven weight $W_6=18t/143$. It can range from zero to $432/5005$. Restore the zero at $x=1/3$ first seen at level three. At this point $z$ also equals $1/3$, so

$$
F(1/3)=-\frac15+\frac79 t=0
\quad\Longrightarrow\quad
t=\frac9{35},\quad W_6=\frac{162}{5005}.
$$

[Section 32](paper-en.pdf#page=33) extends this ambiguity to every composite level from six onwards. At a single level, degree, parity, forward normalisation, all new roots and positivity of both diagonal helicity projections still allow the highest-spin strength to vary. Consistency of an entire scattering theory across levels imposes further constraints.

## Withholding the mass formula

The note runs two different tests.

1. **A conditional derivation.** Assume all higher poles disappear together at certain transfers. With a degree bound and angular reflection symmetry this forces equal spacing in squared mass starting at level two. Fixing the first level as well takes additional input. We impose no regular remainders on the first three special rows, a common soft normalisation and two crossing checks. [Sections 9–13](paper-en.pdf#page=10) include a counterexample when one check is removed. Compare the level-truncation analysis of [Cheung, Hillman and Remmen](https://arxiv.org/pdf/2406.02665#page=2).
2. **A numerical inverse.** The program can query synthetic amplitudes far from the poles. It receives no mass list, truncation points or equal-spacing rule. With 110 decimal digits of working precision, 44,706 evaluations recover sixteen squared masses. Further samples outside the physical angular interval recover eight angular distributions. An uneven synthetic spectrum separates the fourth transfer, 6.18, from the squared mass, 7.63. See [§§22–30](paper-en.pdf#page=23) and the [results](data/ladder.csv).

Rounding the inputs to 14 significant digits gives a relative error in $W_6$ of about $1.57\times10^{-3}$ for a full angular fit and $3.08\times10^{-10}$ when using inherited zeros directly. The latter method uses a stronger assumption. Adding a small regular term can stop the search after a single step even though all poles and residues are unchanged.

## Twenty-one directions, very different errors

There are 855552 bosonic polarisations at level six for a fixed colour. Varying the helicities and directions of a pair of gauge bosons reaches a **102-dimensional** span. With all members of the massless vector multiplet available as incident particles and unbroken four-dimensional $\mathcal N=4$ supersymmetry, the accessible bosonic span grows to **2688 dimensions**.

[Sections 33–36](paper-en.pdf#page=34) show that 21 well-chosen directions suffice to span this accessible space when all superpartners and coherent superpositions are available. The condition number of a normalised Gram matrix indicates how well these directions survive errors.

![Twenty-one directions on a triangular grid give a condition number of about 22.8 million. Icosahedral axes give 7.36.](figures/directions-en.png)

An icosahedron has six axes through opposite vertices and fifteen through midpoints of opposite edges. With these 21 axes, absolute errors of 0.01 in each inner product still guarantee full rank. For the triangular grid, entry changes of less than $3\times10^{-7}$ suffice to construct a rank-deficient alternative. These bounds concern inner products. They cannot be transferred directly to detector event counts.

## Try the calculation

[Download the offline experiment](https://github.com/ik-ki-11/physics-notes/raw/main/string-resonances/experiment.zip), unzip it and open `explore.html` in a browser. Select **English**. All four experiments work offline. Try **New roots only**, select spin zero, then open **One old zero** and vary the weight before clicking **Restore old zero**.

[Reproduction instructions](DATA.md) · [Manuscript source](paper.typ) · [Web page source](explore.html) · [Series home](../README.md)
