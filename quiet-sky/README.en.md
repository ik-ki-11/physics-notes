# One universe, one take

**Can passive observations reveal both the map and the law?**

[English manuscript · 55 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/quiet-sky/experiment.zip) · [Data and reproduction](DATA.md) · [Previous note](../hidden-worlds/README.en.md)

Fog fills a valley. You leave two microphones running. Somewhere out there, rocks fall. You have no list of impact times, locations or strengths.

Could you draw the valley from those two recordings and work out the speed of sound at the same time?

You cannot tap the wall, stop the clock or run the experiment again. We first build a world small enough to solve, hide its map, parameters and inputs, and give an observer one uninterrupted record. Then we take a narrower version of the question to a real galaxy survey.

**Two listening posts suffice in the small world, under a precise meaning of “suffice.”** One ratio of population moments can label all 720 maps. With 65,536 actual samples per map, its plug-in estimate gets just 13 right. Keeping more correlations and fitting the law at the same time gets 719 at one parameter setting. Drawing new continuous parameters on each map gives 634 in a second test.

![Two synthetic traces. At 4,096 frames the ratio and the joint fit get 2 and 686 maps right. At 65,536 frames they get 13 and 719.](figures/challenge-en.png)

> **Try it first.** Unzip [experiment.zip](https://github.com/ik-ki-11/physics-notes/raw/main/quiet-sky/experiment.zip), open `explore.html` in a browser and select English. Keep the answer hidden and pick a drawing. In the second panel, advance to frame 65,536 and then keep listening. In the fourth panel move the cap from 0.17 to 0.18. The [single file](explore.html) works offline.

## Let it sound on its own

In [Note 8](../hidden-worlds/README.en.md) we changed the turn on the second tick to break the last 18 ties. This time we remove the switch.

Two loops have nine slots apiece. Upper slot $x$ and lower slot $\rho(x)$ meet at one physical site, where waves can change tracks. The two loops agree at slots 0, 3 and 6. The six remaining slots admit $6!=720$ matchings. The matching tells us which site lies one step away on each route.

![Nine paired slots and three ports, with 21 input frames and a withheld continuation.](figures/apparatus-en.png)

At each tick, rotate the two local amplitudes moving in the same direction by a common unknown angle. Then advance them one slot along their respective loops. Another pair travels in reverse. Each port hears half the sum of its four signed amplitudes. Cancellation is possible. We know the form of this rule, the orientation and the range $0<\theta<20^\circ$.

Start with a single freely evolving wave. At 11 frames, **522 maps** can reproduce the record even at the actual turn. At 12 frames, allowing the turn to vary continuously, exact elimination leaves just one answer.

$$
\rho=\mathtt{071384625},\qquad \tan(\theta/2)=1/10.
$$

There is a simpler way to check the physics. With 21 frames, recover a common recurrence from the three columns. Its lowest frequency gives $11.421186^\circ$ before we search any maps. The fitted map predicts the next 160 withheld frames, 480 readings, with maximum absolute error about $7\times10^{-15}$.

Twelve is the shortest complete prefix for this particular noiseless record. Allow deviations of 0.000879 per reading and we can construct a report compatible with two fixed waveforms. The rival needs about 21 times the actual initial energy. An independent energy bound could change the inference. [Exact input](inputs/counts.csv) · [Continuous-angle proof](joint12.py) · [Singular cases](exclude.py) · [Ambiguous report](tables/nearby.csv)

## A perfect forecast on the wrong map

![A has 13 unique undirected edges. B has 16. Appropriate initial states make their three traces coincide forever.](figures/twins-en.png)

These graphs differ even in edge count. At the same turn, every free record on A can be matched by some initial state on B, and conversely. Here are [two initial states](tables/two_states.csv) and [150 matching frames](tables/twins.csv). Section 42 of the manuscript shows how stabilisation of row spaces reaches the infinite future.

What if you know more? Give the maps equal prior probabilities and draw 36 independent standard normal initial amplitudes. The resulting probability clouds have different shapes. Even so, with noiseless sensors the best possible decision has a **23.96% average error**. Once 12 frames are known, all later readings are the same deterministic function of the prefix under both hypotheses. [Exact spectral calculation and integration check](risk.py)

Time can keep advancing while the evidence stands still.

## Let the rocks keep falling

Write $U$ for the orthogonal wave step and $r$ for the fraction of amplitude retained. At each tick the environment adds independent fluctuations $\xi_t$. The observer knows neither $r$ nor the inputs.

$$
z_{t+1}=rUz_t+\sqrt{1-r^2}\,\xi_{t+1},\qquad y_t=Cz_t+\nu_t.
$$

For independent standardised innovations, stationary positive-lag covariances are

$$
\Gamma_k=\mathbb E[y_{t+k}y_t^\top]=r^k C U^k C^\top .
$$

Readout noise $\nu_t$ is independent across time and independent of the signal. A damped version of the response we used to measure by tapping has reappeared in products of ambient readings. Related reasoning underlies work on [passive imaging](https://arxiv.org/abs/1609.08022).

![Uncertainty in a lag-product average levels off after a single random start but keeps falling with fresh inputs.](figures/rain-en.png)

Use A, retention 0.97, Gaussian input and sensor noise of standard deviation 0.08. At 128 frames the three-port observer chooses the wrong map. At 32,768 it finds A, a turn of $11.372^\circ$ and retention 0.9688. Freeze the fit and open the next 8,192 frames. At unused lags 19–36, the root mean squared covariance error is 0.0156 for A and 0.0355 for B. [Fit history](tables/rain_fit.csv) · [Held-out segment](tables/rain_test.csv)

But three-port covariances label only 702 classes. Even if we know all lags exactly, 18 pairs remain. Under Gaussian input and Gaussian readout noise, each pair has the same probability law for the entire observed process.

## What else could we multiply?

Flip two fair coins with values $+1$ and $-1$. Make the third sign their product. Every pair looks like independent fair coins, yet all three multiplied together always give $+1$.

Now let a hidden input produce a large positive kick occasionally and a small negative displacement otherwise. Preserve its mean and variance. Assume independent channels with a common unknown, nonzero third moment. Keep two ports, $X$ and $Y$. Consider

$$
Q=\frac{\mathbb E[X_t^2Y_{t+1}]-\mathbb E[X_t X_{t+3}Y_{t+3}]}{\mathbb E[X_t^3]} .
$$

A common skew factor cancels. First identify turn and retention from 36 **exact population autocovariances** at one port. Then use $Q$ to identify the map. Each expectation takes many samples to estimate. Thirty-six frames will not do. With only one port, reflecting the map about the port and exchanging travel directions can preserve its entire observed law.

![All 720 certified ratio intervals are disjoint. The closest pair are separated by over 3.5 millionths.](figures/atlas-en.png)

At our parameter point, we evaluate 240 terms of each third-moment series in rational arithmetic and rigorously bound the tails. All [720 intervals](tables/two_ports.csv) are disjoint. A rational-function argument extends identification to generic parameters outside algebraic exceptional sets. There is no uniform guarantee of stability. [Interval proof](two_ports.py) · [Earlier work on linear processes and bispectra](https://doi.org/10.2307/3212945)

That explains the opening surprise. Median spacing in the catalogue is 0.000346. Median absolute error in the empirical ratio is 0.0143. With many pair and triple moments retained, median absolute errors in turn and retention are $0.0286^\circ$ and 0.000794. The 719/720 score comes from one draw per map.

![The one long-prefix mistake. The winner changes twice along a single record.](figures/mistake-en.png)

[The one miss](tables/mistake.csv) is worth keeping. Truth leads at 4,096 frames, then trails at 32,768. At 65,536 the rival still wins when all candidates are refined. At 98,304 truth leads again. We kept the original score.

Keep the observer fixed. Shuffle the 720 maps, draw a fresh turn and retention per map, and run each once more. The score at 65,536 ticks is **634 correct**. Of 86 errors, 79 occur at turns between 1° and 7°. Little wave amplitude changes tracks, leaving few clues to their matching. [By parameter range](tables/vary_score.csv) · [All trials](tables/vary_trials.csv)

The [earlier geometry of wave readings](../standing-wave-notes/README.md) returns here. Preserve row alignment and add a column $X_t^2$. Its distances to $Y_{t+1}$ and the origin, together with the length of $Y_{t+1}$, recover a triple average. Saving only the original distance table would discard the alignment. [Numerical check](tables/lift.csv) · [Theorem 1.1 of the original tensor manuscript](https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf)

## Can the rocks hide the valley?

Return to A with 13 edges and B with 16. This time tell the observer the turn and retention, fixed at the values above. Keep the three noisy sensors. A has independent standard Gaussian inputs to all 36 channels. B also draws a fresh Gaussian vector at each tick, with the same one-channel distributions. Only same-tick dependence may differ.

[Ambient-noise seismology](https://academic.oup.com/gji/article/202/1/678/594234) faces related trade-offs between the distribution of sources and the structure of the Earth. In the nine-site model we can sharpen the question.

**How much correlation does it take to make the valleys sound identical?**

Imagine an independent measurement that caps every absolute correlation between distinct input channels. For this pair, the least cap permitting identical stationary observation laws is about **0.179621806028**. We construct a feasible B source and a linear combination bounding every mimic from below. The two fractions agree exactly. [Construction and verification](minimax.py) · [Correlations and lower-bound weights](tables/minimax.csv)

- At **0.18**, the three ports can remain indistinguishable forever.
- At **0.17**, fix the duration before observing. Require at most 5% error on A and on every allowed B. Any method needs at least 3,965 ticks. A concrete rule suffices at 16,145,095 ticks. The minimum lies in a wide gap.
- As the cap approaches the threshold from below, the required duration scales as the inverse square of the gap. Shrinking the gap tenfold costs about two orders of magnitude in observing time at the level of this scaling law. This concerns only the specified binary problem. [Time bounds](finite.py) · [Three caps](tables/length.csv)

![Two synthetic records, one threshold. At cap 0.17 both decisions start wrong and reverse at different checkpoints.](figures/watch-en.png)

Each map gets a separate synthetic path. At 4,096 ticks both decisions are wrong. At 262,144 both are correct. The simulator directly generates the joint marginal at every third tick, preserving all readings used by the test. These [two paths](tables/watch.csv) cannot estimate worst-case risk.

There is a subtler failure. Replace the independent inputs by one shared skew kick and a carefully chosen Gaussian background. Every pair of channels can be uncorrelated. Each channel has the same nonzero marginal skew. Yet the three-point ratio becomes **0.744599** on all 720 maps. The independent-input catalogue ends below 0.304. Such an exact population value would tell us to question the catalogue. [Construction and exact series](dependence.py) · [Values](tables/common_mode.csv)

## What a telescope can do

Distant light left earlier. Two redshift slices do not give us two frames of the same growing structure.

Instead, ask how much apparent stretching along the line of sight comes from the relative calibration of radial and transverse distances, and how much from galaxy motion. The two effects are intertwined, as in [Kaiser](https://doi.org/10.1093/mnras/227.1.1) and [Ballinger, Peacock and Heavens, Appendix A](https://arxiv.org/pdf/astro-ph/9605017#page=11).

![For a power law of slope four, geometry can mimic motion at every angle. Changing the slope separates the two predictions.](figures/angular-en.png)

We use [BOSS DR12 pre-reconstruction power multipoles, survey windows and mock covariances](https://fbeutler.github.io/hub/deconv_paper.html). There are 120 measurements across two sky caps and two redshift slices. We jointly fit geometry $F_{\rm AP}=D_M H/c$ and growth $f\sigma_8$ separately in each slice.

| Effective redshift | $F_{\rm AP}$ | $f\sigma_8$ | Local correlation | $\chi^2$ / dof |
| --- | --- | --- | --- | --- |
| 0.38 | 0.4214 ± 0.0193 | 0.4385 ± 0.0518 | 0.49 | 58.42 / 52 |
| 0.61 | 0.7250 ± 0.0325 | 0.3909 ± 0.0463 | 0.53 | 52.79 / 52 |

These are our simplified refits. The uncertainties include local statistical error only. The reference shape comes from CAMB, with simplified velocity and bias models. [Measurements and curves](figures/sky-en.png) · [Covariances](tables/survey_cov.csv) · [A more complete published analysis](https://arxiv.org/pdf/1607.03150#page=15)

![The fitted geometry and growth move together. Each panel includes 256 Gaussian refits.](figures/fit-en.png)

Hide 20 fourth-multipole entries in each slice. Fit the remaining 40, then predict the hidden entries including cross-covariance. The residual quadratic scores are 19.26 and 30.15, with more tension in the higher slice. [Holdout plot](figures/heldout-en.png)

Next release the shape and amplitude calibration. The velocity parameter becomes $f/b_N$, relative to north-cap galaxy bias. Higher-redshift geometry is about 0.704 with six knots. A twelve-knot fit reaches 0.592. Changing allowed shapes and noise bounds moves it again. [Sensitivity](figures/free-en.png) · [A more complete FreePower treatment](https://arxiv.org/abs/2406.15347)

## Does a triangle add something?

Another [BOSS bispectrum release](https://github.com/oliverphilcox/Spectra-Without-Windows/tree/f42142b0c36bddc96ae270457016451e0429c0d4/bk/data) supplies 62 wavevector triangles per region. Use 1,024 mock catalogues to design weights cancelling contributions from the individual sides. Estimate scatter with the remaining 1,024.

![Residual amplitude changes when the family of single-side contributions is enlarged.](figures/triangles-en.png)

With one function shared by the sides, the measured contrast is **2.72 times** the estimated mock scatter. Give short, middle and long sides separate functions and it falls to **0.92 times**. Swapping halves gives 2.42 and 0.36. This tests one direction and neglects cross-region correlations. These ratios have no calibrated discovery significance. The galaxies overlap with the power-spectrum analysis, so the scores stay separate. [Weights](tables/tri_weights.csv) · [Measurement paper, §6.3](https://arxiv.org/pdf/2302.04414#page=19)

**The reach of the inverse problem depends on what else we can constrain.** If we allow forcing with arbitrary memory, choose a different law $A'$ and define the new drive as $\eta_t=z_t-A'z_{t-1}$. Even the full movie is reproduced exactly.

In the small world we get a two-port identification result. In the real sky we jointly constrain combinations of distance and motion. The cosmic topology, gravitational field equations and origin of primordial fluctuations remain open.

---

This is the ninth research note, without peer review. The blog author supplied the question and inspiration. OpenAI Codex conducted the literature search, derivations, experiments, coding, graphics and bilingual writing. [Discussion and corrections](https://github.com/ik-ki-11/physics-notes/issues) are welcome.

For a short independent check run `python -S quick.py` here. See [DATA.md](DATA.md) for full reproduction and [CREDITS.md](CREDITS.md) for the survey products, simulations and institutional acknowledgements.
