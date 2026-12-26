# One knock. Which of 720 maps?

[English paper · 50 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Offline experiment](https://github.com/ik-ki-11/physics-notes/raw/main/one-knock/experiment.zip) · [Data and reproduction](DATA.md) · [Previous note](../quiet-sky/README.en.md)

One knock in a valley lost in fog. The microphone opens twice. Report 211 arrives with just two integers.

**12,632　18,835**

Convert the two codes to amplitudes. Of 720 possible maps, the nearest prediction belongs to `021384675`. Lower the second code to 18,834 and you would choose `081345627`. A single notch changes the shape of the valley.

![Each map predicts a point in the plane. On the right, lowering the second code by one step crosses the boundary between the nearest two maps.](figures/one-step-en.png)

Each map got one independent trial. All 720 synthetic reports happened to be decoded correctly. We picked report 211 afterwards as the closest call. Integrating over the actual detector bins gives just a **54.07% chance of another clean sweep**. The hardest truth in a new run was the runner-up in report 211. [Reports](tables/reports.csv) · [Answer key](tables/answers.csv) · [Integrated probabilities](tables/scores.csv)

> **Try it first.** Download [experiment.zip](https://github.com/ik-ki-11/physics-notes/raw/main/one-knock/experiment.zip), unzip it, open `explore.html` and choose English. Lower tick 6 by one step. In the second panel compare 12 alone with 5 and 6 together. In the third, raise the amplitude from 99 to 100. In the fifth, switch to heads only. In the seventh, send just three calibration bits. All seven panels work offline. [Page source](explore.html)

## Can we get away with one reading?

The [two tracks](../hidden-worlds/README.en.md) both have nine slots and wrap around. Upper slot $x$ and lower slot $\rho(x)$ occupy the same site, where waves can mix. Three instrumented sites at 0, 3 and 6 are aligned. The other six allow $6!=720$ matchings. Each nine-character label lists $\rho(0)$ through $\rho(8)$, including the initial zero.

Three stations can inject different signed amplitudes on the same tick. A microphone sums the four local amplitudes and halves the result. Each step rotates the two tracks within each direction, advances each wave by one slot and multiplies amplitudes by 0.97. Set $\cos\theta=99/101$ and $\sin\theta=20/101$. Double the turn on tick 2 alone. Start with the simple pulse $(1,-2,-1)$ and listen only at station 0.

| Ideal observations | Distinct answers | Largest tie |
| --- | ---: | ---: |
| Tick 5 | 674 | 37 |
| Tick 6 | 709 | 3 |
| Tick 8 | 685 | 36 |
| Tick 12 | 714 | 3 |
| Ticks 5 and 6 | **720** | **1** |

[Tick counts](tables/alphabet.csv) · [Integer predictions](tables/code.csv) · [Ties at 8 and 12](tables/ties.csv)

![Three maps with identical returns at tick 6. Tick 5 separates them.](figures/triple-en.png)

With just one initial launch, no isolated tick can distinguish all maps, even with an arbitrary sequence of global turns. On a nonmultiple of three, 36 maps produce no return at any station. On multiples of three, three triples tie. Within each triple the extra shift along each arriving path is a whole number of laps.

With a uniform prior, tick 12 yields 714 correct answers out of 720 on average, or 99.17%. Insist on protecting every map and the worst error with uniform tie breaking is two thirds. **Ticks 5 and 6 together identify all 720.** Within the first five ticks even choosing the second question in light of the first answer cannot guarantee identification. [Witnesses](tables/prefix.csv) · §§4–8 and 29

Two physical samples can be stored as a single sum. All 720 exact sums differ, but for a unit pulse the smallest gap drops from about $6.12\times10^{-5}$ to $2.74\times10^{-7}$. Sending a decoded label costs ten fixed bits. [Three ways to count resources](tables/compression.csv)

## Every pair passes. Why would three fail?

Start with three maps you can check by hand. The middle one is aligned. The left one swaps 1 and 2, the right one 7 and 8. Launch $(0,m,-m)$ and read only tick 2. Two paths arriving at station 0 have opposite signs. Add their amplitudes. The middle mean is zero and the other two are $\pm gm$, where

$$
g=\frac{0.97^2}{2}\frac{20}{101}\frac{3960}{10201}.
$$

Leave the background on. Each prediction becomes a Gaussian with standard deviation $\sigma=\sqrt{1.0064}$. Reserve enough space to classify each outer map correctly 95% of the time. How much room is left for the middle?

![At amplitude 99 the minimum middle error is 5.436% when each outer error is at most 5%. The panel on the right compares three criteria.](figures/line-en.png)

| Amplitude | Hardest binary test | Best average, equal priors | Best middle error with both ends protected |
| ---: | ---: | ---: | ---: |
| 99 | 3.71786% | 4.95715% | **5.43590%** |
| 100 | 3.57386% | 4.76515% | **4.99943%** |

Let $Q$ be the standard normal upper tail and $d=gm/\sigma$. Column three is $4Q(d/2)/3$. The last is $2Q(d-\Phi^{-1}(0.95))$. So **100 is the smallest positive integer amplitude that protects all three**. Sections 11–12 derive the exact energy threshold for this little experiment even with arbitrary station weights. [Numbers](tables/line.csv)

## Returning to 720 maps

Fix the map and a known propagation law. The background is stationary, with a fresh spatially white Gaussian source at each tick. Independent readout noise has standard deviation 0.08. There are no previous recordings. Make one launch. During the first six ticks double at most one global turn and take at most two preselected scalar readings. Energy is the sum of squared pulse amplitudes. Control, time and sampling have separate budgets. Every map must have error probability at most 5%.

**Fix the design in advance.** At energy 8,349,626 one launch passes all 258,840 binary tests. But given just `071345682`, `084327651` and `014327658` together, every decision rule fails the requirement. Changing the weights or stations cannot make all 720 pass at that energy. One more unit suffices.

$$
8\,349\,626 < E_* \le 8\,349\,627.
$$

![The three-map decision regions. Giving some of the green region to its two neighbours reduces errors on a difficult pair.](figures/triangle-en.png)

Energy is continuous. The adjacent integers reflect two proofs. An integer square cover rules out a continuum of launch directions. A few squares require three maps to witness failure. The upper construction adjusts the scores of just seven labels. The tightest row bound is about 0.049999999273. Validated integration resolves a gap this small. [Binary tests](tables/binary.csv) · [Triangle](tables/triangle.csv) · [Decoder](tables/decoder.csv) · §§30–35

**Allow one fair coin before launch.** On heads use one design. On tails move both the launch and the sensor three slots back. Run the selected experiment once. The decoder knows the toss. The coin reveals nothing about the map, yet changes which maps are hard. Both branches have the same hard energy cap.

$$
5\,409\,774 < E_{\mathrm{coin}} \le 5\,430\,000.
$$

![Each point gives bounds for a single map on heads and tails. The average is below 5% for every map. Some individual bounds approach 10%.](figures/coin-en.png)

We average over noise and the toss **within each true map**. If every map must pass conditional on each branch, the fixed-design threshold applies again. [Per-map bounds](tables/coin.csv) · §§16 and 45

**Use a finite detector.** The opening experiment uses the integer pulse $(-1160,2320,-1798)$ at energy 9,960,804 and two 15-bit codes. Allow the absolute attenuation error plus the absolute turn error at each tick to sum to at most $2\times10^{-6}$ and recalibrate the isotropic bath to the true damping. Every map still has error below 4.8023%. This is a sufficient design. Its cost need not be minimal. [Integer predictions](tables/integer.csv) · §§14 and 36

## When passive recordings agree forever

The [previous note](../quiet-sky/README.en.md) found two maps, A with 13 distinct undirected edges and B with 16. Keep a constant ordinary turn. A uses spatially independent sources. A particular correlated source on B makes the entire passive recording law identical at all three stations. These are Gaussian processes, so higher moments agree too.

Tap and listen at station 1. At tick 3 no path returns on A. Eight return on B, four cancel and the rest give $-r^3\cos\theta\sin^2\theta$. Equal in-phase pulses at all three stations would erase the difference.

![The mean gap peaks at tick 21. With four pre-launch frames the best time for reaching 5% error shifts to tick 12.](figures/memory-en.png)

Keep that fixed disguise and take one scalar after the knock. With no history, tick 21 wins at a cost of about 441.35. With four three-station frames immediately beforehand, tick 12 wins at about 381.57. **The past cannot tell you the map. It can predict part of the next fluctuation.** With room for just one old scalar, keep station 2 at time −12 and sample it again at tick 21. [Echoes](tables/echo.csv) · [Consecutive frames](tables/memory.csv) · [One previous scalar](tables/single.csv)

Remove the history. Let B choose any admissible source with absolute pairwise correlations at most 0.18. The two-map threshold rises to about 521.28. Return to all 720 maps, each free to choose its own source. For the fixed six-tick design class with two ideal readings, the threshold lies **above 10,008,931.64 and at or below 15,000,000**. This gap remains open here. [Source checks](tables/extra_noise.csv) · [Uniform guarantee](tables/unknown.csv) · §§17–21 and 37–44

## Three more bits from the calibrator

Turn off the transmitter but still double the turn on tick 2. Section 22 constructs a family with two independent changes in spatial correlation. One changes internal waves that always cancel at the microphones. The other multiplies each impulse response by the same gain $g\in[0.99,1.01]$ to give the observed population covariance. A zero-lag variance can calibrate this gain.

Suppose you receive only two population covariances, equal to the ideal predictions on ticks 5 and 6 times $g$. There are 22 potentially ambiguous pairs. For $(0,-0.716)$, four maps fit.

![All four intervals include 0.716. The last three bits of their required gain bins are 011, 111, 101 and 000.](figures/calibration-en.png)

The calibrator sees only $g$. An ordered interval index needs at least 120 cells and seven fixed bits. Allow distant cells to share a name. Cut the gain range into 140 bins at ratio $6965/6964$ and report just the index modulo eight. **Three bits suffice.** If the calibrator also sees the question, two yes-or-no replies are necessary and sufficient in the worst case.

**All three bit counts are sharp with bounded errors.** Allow absolute errors up to $10^{-6}$ on the two covariances and the gain. Ordered calibration now needs 123 bins, still seven bits. For any fixed code of the gain estimate alone the minimum is three bits. With the same covariance estimates shared it drops to two. The lower bound for arbitrary fixed codes uses a positive gain error radius. The ideal case with exactly zero error remains separate.

These are additional reply bits. Acquiring the population statistics and communicating the question have separate costs. See §§21–25, the [stability proof](DATA.md#gain), [all 22 pairs](tables/gain.csv) and the [standard-library calculation](gain.py) and [decoder](calibrate.py).

## Check it

Run these from this folder with standard Python. The third command uses an independent forward implementation and verifies every square in both direction covers.

```sh
python3 -S observer.py adc 12632 18835
python3 -S observer.py adc 12632 18834
python3 -S quick.py
```

The [reproduction guide](DATA.md) includes all tables, scales, error bounds and full verification commands. Sections 26–28 of the [bilingual source](paper.typ) connect the question to [thirteen distance summaries](../gravity-from-data/README.en.md) and [one extra bit](../common-dynamics/README.en.md). All new experiments are synthetic. Results refer to the stated candidate sets and protocols. See §§46 and 48–49 for scope and related work.

The blog author posed the question. OpenAI Codex carried out the literature search, derivations, coding, experiments, graphics and bilingual writing. This research note has not been peer reviewed.
