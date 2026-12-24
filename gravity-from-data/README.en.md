# Can finite observations recover gravity?

[English manuscript · 58 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Offline lab](explore.html) · [Data and reproduction](DATA.md)

An observatory leaves you a table of thirteen distances and their uncertainties. Can you tell whether expansion ever accelerated? Can you recognize the equation behind it?

Leave Einstein's equation on the shelf for a moment. Start with three epochs. For a direct example of inferring a law from finite information, try the twenty-cell experiment in Sections 42–46 first.

![Six radial readings and a volume reading constrain the change of expansion speed on either side of redshift 0.934.](figures/clock-en.png)

## One ruler and three epochs

The distribution of galaxies carries a comoving ruler of length $r_d$. In a homogeneous and isotropic expanding universe, multiply its radial distance ratio $u=D_H/r_d$ by $1+z$ to get

$$
g=(1+z)u=\frac{c}{r_d\dot a}.
$$

Here $z$ denotes redshift, $c$ is the speed of light, $D_H=c/H$ and the present scale factor is one. The larger $g$ is, the more slowly the scale factor $a$ grows. We can compare speeds without knowing the length of the ruler.

- At redshift 2.33, $g$ was about 28.74.
- By redshift 0.934 it had risen to 34.12. Expansion slowed.
- The nearest bin at 0.295 gives only a volume distance. This gives a different quantity, $V=32.04$, which together with a distant transverse distance bounds the maximum speed in the recent interval from below.

**Expansion subsequently sped up.** Relative to redshift 0.934, the scale factor grew at least about 13.3% faster at redshift 2.33 and at least about 1.4% faster at some later time. These are rounded, simultaneous 95% lower limits. They do not determine the sign of acceleration today.

The calculation uses the [DESI DR2 distance summary](https://arxiv.org/html/2503.14738v3) and its [pinned means and covariance](DATA.md). It assumes a common ruler, FLRW light propagation and a fixed Gaussian error model. Either sign of spatial curvature is allowed. In closed space the most distant source must lie before the first antipode. Sections 5–7 use the farthest transverse distance to bound the curvature correction and account for 23 comparisons. A fiducial cosmology and reconstruction templates entered the original measurement.

[Sutherland](https://arxiv.org/pdf/1105.3838#page=3) proposed an acceleration test using two BAO measurements. [Herold, Addison and Riess](https://arxiv.org/pdf/2610.40785#page=4) already applied related tests to DESI DR2. The manuscript distinguishes this earlier work from the simultaneous speed bounds worked out here.

## Point to one measured row

At the measured redshift 0.706, was the universe accelerating or decelerating?

![The radial readings agree at redshift 0.706, while the deceleration parameters are minus 0.2 and plus 0.2.](figures/twins-en.png)

Perturb the radial distance curve in a small neighbourhood of that point. Make the perturbation vanish at the centre and integrate to zero on either side separately. Every measured radial and transverse distance is unchanged. The slope at the centre can move.

The two histories give **identical predictions for all thirteen measurements**. One has $q=-0.2$ and the other $q=+0.2$ at the central epoch. Each can be assigned its own background gravitational law with exactly the same conserved dust. Integrating from identical initial conditions recovers all thirteen predictions. Sections 21–25, 29 and 47 give the construction, bounds and [numerical checks](data/evolution.csv).

The counterexample targets the effective-redshift summary. It also survives an additional uniform-window experiment. Real galaxy pairs and survey windows are more complicated.

What if we observe that same comoving source twenty years later? **Even the first redshift drift agrees.** With 70 km/s/Mpc as an illustrative calibration, the second-order difference corresponds to about $1.04\times10^{-10}$ metres per second. See Section 48 and the [high-precision light-ray integration](data/drift.csv).

## Asking the data for an equation

Suppose that a change of units preserves ratios of differences on a transformed clock scale. Require the same invariance when three epochs are translated together in $x=\ln(1+z)$. Under continuity and strict monotonicity these conditions give

$$
s=\frac{d\ln H}{dx},\qquad \frac{ds}{dx}=ns-ps^2,\qquad \dot H=-sH^2.
$$

For nonzero exponents this is equivalent to $H^p=A+B(1+z)^n$. Let the measurements choose the powers. Sections 12–13 show that within this family four exact, strictly increasing clocks determine the two exponents uniquely if their three successive log secant slopes are strictly ordered. A pure power is degenerate.

![The preferred expansion power follows the imposed redshift power. Releasing that assumption produces a broad trough in the loss.](figures/powers-en.png)

| Prior restriction | Fitted $p$ | Weighted loss $Q$ on thirteen readings |
| --- | ---: | ---: |
| $n=2$ | 1.172 | 8.00 |
| $n=3$ | 2.049 | 9.83 |
| $n=4$ | 2.916 | 12.03 |
| Both free, yielding $n=-0.242$ | −0.844 | 6.19 |
| Benchmark with $p=2,n=3$ fixed | 2 | 10.27 |

The interesting question about 2.049 is who supplied the 3. Conserved pressureless particles of fixed mass supply a cubic dilution law. Moving that power into the equation also requires an affine response of a clock scale to density.

Near the benchmark, changing the two exponents moves the predicted readings in almost opposite directions. The angle has cosine −0.998935. Fixing or freeing $n$ changes the local noise scale for $p$ by a **factor of 21.67**. Sections 50–51 turn this into a [signed sum of thirteen residuals](data/contrasts.csv). The Riemannian metric here measures distinguishability in prediction space. It has a different meaning from the spacetime metric.

The free fit has the smallest loss but diverges when extrapolated to redshift 6.34. In 4,096 simulated datasets drawn at the benchmark fit, 590 improve by at least as much. This is insufficient to displace the benchmark.

## What a local observer adds

Allow comparisons across different local geometries. Section 30 states three new assumptions.

1. The energy densities seen by all observers at one event arise from a common symmetric stress tensor.
2. For each observer the spatial block of the four-dimensional curvature in that observer's frame suffices to determine the density.
3. The same rule works for every algebraic Riemann tensor and all observers.

Average the readings of two observers moving in opposite directions. The energy flux terms cancel. Requiring agreement with the curvature readings forces the density to be affine in the sum of three spatial sectional curvatures. For nonzero response, recovering the full tensor gives

$$
G_{\mu\nu}+\Lambda g_{\mu\nu}=\kappa T_{\mu\nu}.
$$

**This is a conditional derivation.** The three premises carry the crucial physical content. The coupling and constant still require independent calibration. The thirteen distances did not test these premises.

![Equal slopes hide a quadratic contribution. Unequal slopes reveal it and reduce the surviving coefficient space.](figures/frame-en.png)

We also try to break the argument. In every ideal FLRW geometry a nonlinear response can pass the observer consistency test. Among symmetric polynomials through degree eight, isotropic checks leave 13 of 41 coefficients free. Eleven additional independent constraints with unequal slopes reduce the number to two. The [integer certificate](data/certificate.csv) permits exact verification. These are algebraic experiments.

Sections 40–41 give a stronger alternative. A Weyl-squared term in the gravitational action is invisible to the entire ideal FLRW background. Stretch one direction while compressing another and a fourth time derivative appears. This shows what the second premise excludes.

## Erase the equation and leave twenty blank cells

This experiment comes closest to the original question. Sections 42–46 even remove the polynomial assumption.

Give an observer three curvature eigenvalues, each drawn from 0, 1, 2 and 3 with repetition. Ignoring order leaves 20 cells. For example, 013 represents the values 0, 1 and 3. Start with any energy density in each cell.

Eight observers move at one speed. Two travel along each of two axes and four along the diagonals. If they measure one symmetric stress tensor, the diagonal mean must be the midpoint of the two axial means. We can use this relation to add and subtract readings.

**Try one row.** Choose a local geometry where the axial groups read 012 and 003 while the diagonals also read 012. Then

$$
f_{012}-2f_{012}+f_{003}=0.
$$

This forces $f_{003}=f_{012}$. After [22 such comparisons](data/angular.csv) the twenty entries have only two free parameters. Every cell must satisfy $f_{ijk}=b_0+b_1(i+j+k)$.

![Largest allowed deviations across the twenty cells. Six more comparisons lower the worst error from 14.5 to 6.5.](figures/angular-en.png)

Allow an absolute residual of 1 per row. Using 000 and 333 to calibrate a line, cells 013 and 023 can depart from it by as much as 14.5. Six more questions leave the rank unchanged but cut the worst departure to **6.5**. Both values are attainable. [Exact rational certificates](data/stability.csv) and the [fourth offline experiment](explore.html) exhibit the tables.

Refining to 49 levels gives [20,825 cells](data/refinement.csv). With exact angular and curvature control, the interpolation tests still bound the worst error by 8. An independent bound on how rapidly the response varies can also control the gaps between grid points.

Different comparisons may use different hypothetical local geometries. **Sharing one table across them** is a physical premise. Finite tests alone constrain the sampled cells. A field equation for continuous spacetime still requires a reason for the same rule to hold everywhere.

## Try the experiments

Download [explore.html](explore.html) and open it in a browser. Switch to English at the top. All four experiments work offline. Section 1 of the [manuscript](paper-en.pdf) suggests reading routes. [DATA.md](DATA.md) explains reproduction. The previous study asks [whether standing-wave feedback can supply dark matter](../geometry-matter/README.en.md).

The blog author proposed the question and inspiration. OpenAI Codex conducted the literature search, source checks, derivations, programming, calculations, figure design and writing in both languages. This research note has not been peer reviewed. No priority is claimed. Discussion and corrections are welcome.
