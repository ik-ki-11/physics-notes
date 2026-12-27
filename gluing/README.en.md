# Can three true reports describe an impossible world?

[English PDF · 37 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Offline experiment](https://github.com/ik-ki-11/physics-notes/raw/main/gluing/experiment.zip) · [Data and reproduction](DATA.md) · [Previous essay](../one-knock/README.en.md)

Three stations send one number each. Give me any two letters and I can wire up a world where both readings are correct. Give me all three and every wiring fails.

![The readings are 40, 0 and 40. Ten maps realise each of the first two pairs, six realise the third, and none realise all three.](figures/cycle-en.png)

What must agree or disagree here is a hidden choice at each station. The first two edges require three equal choices. The last edge requires opposite choices at the ends. Swap the names of the two options at a station and two edges change together. The conflict around the loop survives.

This loop lives on the readers’ sheet of paper. It tells us nothing by itself about the topology of their physical space.

## A map you can check by hand

As in [One Knock](../one-knock/README.en.md), there are two nine-site rings. A map lists the lower label at each upper site in order. Sites 0, 3 and 6 are aligned and marked with microphones. The other six labels give 720 maps. Each tick mixes two real amplitudes per direction, shifts them along their respective rings and multiplies by 0.97. Double the rotation angle on tick 2.

Launch $(1,-2,-1)$ at the three stations and listen only at tick 2. These rows use the same integer scale. Each is a feasible experiment. Readers retain the entries in bold.

| Map | X | Y | Z |
| --- | ---: | ---: | ---: |
| `012345687` | **40** | **0** | −40 |
| `021354687` | 120 | **0** | **40** |
| `012354687` | **40** | 40 | **40** |

An upper-first route contributes 79 and a lower-first route contributes −119. [Sections 3–6](paper-en.pdf#page=4) derive both signs and the contradiction. Of the 573 triples admitted by the pair projections, only 225 actually occur. Among the other 348, pruning eliminates 241 and crossing parity eliminates 106. Just the opening triple survives both local checks without admitting a consistent matrix. [Edge witnesses](tables/cycle.csv) · [All false reports](tables/ghosts.csv)

## What if we lost only the trial numbers?

Change protocols. Launch at station zero only and listen at tick 3. Reset before each trial. Maps may vary. Keep three exact pair histograms from the same 400 trials. Recover the joint histogram of readings, with no demand to reconstruct their order or their maps.

Of the 404 possible triples, whenever a pair occurs in just one cell, that cell is fixed. Subtract and repeat. Four rounds leave two cubes sharing one corner. Add and subtract alternately on either cube and all three pair tables remain unchanged.

![Seven signed corners fill one hole. All eight corners can hide a change from every pair.](figures/boxes-en.png)

An extra device sees the full triples. Both sides get the pair tables free. We charge the final fixed-length message, requiring zero error on all batches.

| Encoder | Minimum alphabet | Bits |
| --- | ---: | ---: |
| Number the answers separately for each set of pair tables | 2,678 | **12** |
| Add fixed increments and send the sum in a fixed finite abelian group, priced by its order | 5,430 | **13** |

The second device needs just two events. Add 3 at $(-31799180,80952011,80952011)$ and subtract 1600 at $(8596780,99565991,99565991)$. Ignore other triples. Work modulo 5430. At 401 trials this counter already has a collision.

![One fibre of size 2678 versus the set of differences an additive encoder must handle across fibres.](figures/fibre-en.png)

[Sections 16–21](paper-en.pdf#page=17) prove both bounds. From 464 trials onwards fixed addition costs at least one extra bit. General streaming memory is a separate question.

**Try it.** [Download and unzip](https://github.com/ik-ki-11/physics-notes/raw/main/gluing/experiment.zip), open `index.html` and select English. Click a pair cell and trace its three summands. Move the sliders. Then decode checksum `2916`. The answer is 52 and 39, leaving the shared corner empty. [Single-page source](lab.html)

## Integer points on a line can be far apart

With exact pair laws, even all moments through degree three leave a free direction. Adding the expectation of $X^2YZ$ resolves it. For integer histograms with exact pair counts, the first collision with the same exact $\sum XYZ$ requires **100,792,138,392 trials**. Divide that example by its size to see why a single cubic moment fails for probabilities. [Sections 22–24](paper-en.pdf#page=23) also price errors in the final mean and low-order check bits. An exact large integer can be expensive.

## Allow any initial wave

Use the ordinary angle throughout and allow arbitrary real initial conditions with no energy limit or ongoing drive. Listen only at ticks 0 through 11.

![Omit tick 3 at the first station and enter a one at tick 4. All other entries are zero.](figures/pattern-en.png)

Every pair fits every map with some initial wave. The 35 entries together exclude all maps. Erase any further entry and they fit again. In fact *any* 34 positions in this window accept arbitrary real values for some map. A fixed report first fits at uniform error about 0.0014766842866. Perturbing both sides halves that threshold. [Exact fractions](tables/wave_pulses.csv) · [Sections 25–31](paper-en.pdf#page=26)

## What the arithmetic suggested

We represent the obstruction by a cohomology class, express unseen changes as rank-one tensors and price differences on an integer lattice. In a separate test on the raw integer readings, real polynomial equations first detect all false reports at degree ten. Congruences suffice at degree nine, with three survivors at degree eight. [Proof and certificates](paper-en.pdf#page=9)

[Sections 32–36](paper-en.pdf#page=33) discuss the four Synthetic Arithmetic Cohomology manuscripts and earlier work on relational joins, contingency tables and cellular sheaves. The results here rely solely on the specified model and finite arguments. They neither depend on BSD nor verify the preprints. Synthetic experiments, not peer reviewed.
