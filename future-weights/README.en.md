# Where do the odds come from?

[English manuscript · 29 pages](paper-en.pdf) · [中文导读](README.md) · [中文版 PDF](paper-zh.pdf) · [Offline experiment](https://github.com/ik-ki-11/physics-notes/raw/main/future-weights/experiment.zip) · [Sources and checks](DATA.md) · [Previous essay](../uncertainty/README.en.md)

I copied the entire past of a universe into four notebooks. The accounts agreed down to the last detail, until one line where they parted ways. In the margin I wrote four quarters.

I reached for the eraser. Who said the four notebooks should carry equal weight?

![Four waves agree at one clock through time zero, including derivatives of every order, then separate.](figures/tails-en.png)

The question came from two freely falling observers in [Theorem A of Vacuum gravitational collapse I](https://github.com/openai/math/blob/main/preprints/Vacuum-gravitational-collapse-I-Failure-of-weak-and-strong-cosmic-censorship-in-vacuum-December-30-2026/build/main.tex#L240-L293). One sends light from ever closer to a singular end. The other crosses a smooth part of a Cauchy horizon. The proposed extensions agree to all orders in his tidal reading at the crossing, yet disagree on the next interval.

**Could quantum randomness and the nonuniqueness of spacetime extensions share an origin?** In §5 I start with a result for a particular nonsmooth potential. Two classical trajectories share one limiting initial point. Their outgoing weights remember how much of a microscopic profile lay on each side. Passing to the point erased the information that selected the weights. This gives a clue, but no odds for gravitational extensions.

The graph uses a one-dimensional wave equation on a known region missing a full Cauchy slice. [Sections 2–5](paper-en.pdf#page=3) separate the wave example, the gravitational claim and the semiclassical limit.

## Turn the notebooks into paths

I borrow an interferometer, an extra assumption. Let each path carry exactly a quarter of the light on every trial. The four phases can follow any joint distribution. I hand the operator six pairwise interference records. Can one lottery reproduce them all?

![The labelled distances agree. Going around a triangle gives zero degrees on the left and ninety on the right.](figures/loops-en.png)

The Euclidean tensor prices from the [standing-wave essay](../standing-wave-notes/README.md) see only labelled distances and give a tie. The loop calculation from [Three stations](../gluing/README.en.md) keeps phase information. Even that needs care. Averages of classical waves can have a nonzero loop phase.

The table on the left admits a lottery over phases. For the table on the right, removing any one path gives a working recipe. Restoring all four defeats every such lottery.

## How much light can get through?

Sum the energy at the first two output ports. The ideal quantum preparation for the right-hand table gives 100%. A scalar wave with equal brightness on every trial can reach at most

$$
s_*=\frac{2+\sqrt 3}{4}\approx 93.30\%.
$$

[Sections 12–14](paper-en.pdf#page=13) use two power sums and a polynomial that touches a line at just two points. In [§15](paper-en.pdf#page=16) scale the off-diagonal entries by visibility $v$. Phase lotteries reproduce the entire matrix exactly for $0\le v\le\sqrt3/2$.

![The transmission reaches the equal-intensity ceiling at visibility root three over two.](figures/threshold-en.png)

[Download the experiment](https://github.com/ik-ki-11/physics-notes/raw/main/future-weights/experiment.zip), unzip it, open index.html and choose English. Try all four presets. They tie for the best score. To reproduce the threshold table exactly in a finite batch of equal durations, each preset must appear equally often. Section 26 identifies the remainder modulo four with a group cohomology class. [Phase recipes](tables/masks.csv) · [Batch errors](tables/batches.csv)

## Change one assumption

Give one path half the light and each of the others one sixth. Rotate the brightest path through the four settings, keeping their phases. Ordinary complex waves now reach **100%** and match the entire first-order coherence matrix. The mean intensity on each path is still one quarter.

How much freedom is necessary? For a unit amplitude column $x$, measure squared chordal distance to equal intensities by $D=1-(\sum_j |x_j|/2)^2$. Set visibility to 90%. Transmission reaches 95%, and the least mean departure is about 0.001316. [Sections 19–20](paper-en.pdf#page=20) prove the bound and give a recipe attaining it for the full matrix. [1,002 visibilities](tables/visibility.csv)

![Least mean departure for a given transmission along the noise line.](figures/departure-en.png)

## Back to the clock

In [§§22–25](paper-en.pdf#page=23) a two-state probe actually reads two pulses. If every interaction turns phases in a common basis, a phase lottery always works. Mixing the two components first and shifting one of them afterwards can produce the tetrahedral records. I still had to specify the interaction and preserve coherent path labels.

There is a constraint even on an ideal probe. Two tidal traces can separate on an arbitrarily short interval. If their derivatives agree to all orders at crossing, a fixed probe sensing only those traces via bounded linear coupling cannot separate its records by a prescribed angle arbitrarily soon.

**The common origin remains a conjecture.** This essay uses a known tetrahedral model and extremum, with self-contained calculations. It supplies no derivation of the Born rule from gravity and no observational evidence of spacetime branching. Not peer reviewed.
