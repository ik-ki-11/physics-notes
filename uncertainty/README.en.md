# What can uncertainty bounds tell us a world must be like?

[中文](README.md) · [Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/uncertainty/experiment.zip) · [Data, sources and reproduction](DATA.md)

If today’s and yesterday’s observations really belong to one world, is there a mistake that no observer can avoid?

An experimenter hands me two particles. He says he made two independent preparations of the same state. Looking only at the first particle, I could believe him. Looking only at the second, I still could. But together they let me test what he meant by “twice”.

![Two ways to choose two labels. All row and column sums are one sixth. Only the right-hand source forbids repeated labels.](figures/twins-en.png)

The essays can be read separately. **For the question of consistency, try the first six sections of Part IV first.** The PDF outlines are navigable, with one section per page.

| Essay | Start here | Where to check the result |
| --- | --- | --- |
| I · [Can unlimited experience reveal a prior?](paper-en.pdf) · 42 pages | Give the observer control over a redraw button | §§4–8 compare three meanings of repetition. §23 gives a rational improvement. §38 inverts the risk to count emissions |
| II · [Can three error rates reveal what is inside a box?](box-en.pdf) · 38 pages | Ask a box for one of two signs or their product | §§3–8 describe feasible triples. §§16–24 force six dimensions. §25 begins a calibrated count test |
| III · [Is the world consistent? Two tables with an 80% win rate](world-en.pdf) · 53 pages | Both reports pass a score test. Only one has a common quantum explanation | §§8–11 use ordinary vectors. Published counts start at §20. §§36–44 give a minimum horizon |
| IV · [Did I really do the same experiment twice?](repeat-en.pdf) · 35 pages | Use independence, then put it on trial | §§3–6 give a general result. §§14–20 reduce the record to three lights. §§23–28 price a test |

## Start with a coin

There are just two coins on the table. They give heads with probabilities $1/4$ and $3/4$. A report nevertheless claims the chosen coin is fair.

Assign any scores to heads and tails. The fair coin always scores halfway between the two possible averages. Even **all lower bounds on single-flip mean scores** will let this report pass.

Pick one coin and flip it twice independently. Score a match as one. Either coin on the table has mean score

$$
(1/4)^2 + (3/4)^2 = 5/8.
$$

A fair coin gives $1/2$, below the floor. What changed?

![The parabola gives the match probability for each fixed coin. Mixing the two biased coins before a pair of flips gives a point on the chord.](figures/curve-en.png)

Let a finite record have reported distribution $p$. Let $K$ be any nonempty closed set of candidate laws. For two readings $i,j$ set

$$
f_p(i,j)=\frac{1+\mathbf 1_{i=j}-p_i-p_j}{2}.
$$

Two independent draws from the same $q$ match with probability $\sum_i q_i^2$. Each subtracted term has mean $\sum_i q_i p_i$. Completing the square gives

$$
\min_{q\in K}\mathbb E_{q\otimes q}f_p-\mathbb E_{p\otimes p}f_p
=\frac12\min_{q\in K}\sum_i(q_i-p_i)^2.
$$

**The gap is zero exactly when the report is feasible.** Convexity is unnecessary. We design one score per report. Two readings suffice to define the score. Estimating its mean reliably can take many pairs.

Independence matters. Give HH, HT, TH and TT probabilities $1/2,1/4,1/4,0$. Each marginal has heads probability $3/4$, but matches now occur with probability $1/2$. Try moving the dependence slider under “Same experiment” in the offline lab.

## Putting repetition itself on trial

Two particles of dimension six arrive in sequence. Source A makes two independent preparations of one state $\rho$, allowing mixed states and a different recipe for each pair. Source B sends two orthogonal pure states per pair. Each can make either individual system look like $I/6$.

The mean of the swap operator under A is $\operatorname{Tr}(\rho^2)\ge 1/6$. Under B it is zero. How much of the first system will still be available when the second arrives?

![Minimum pair counts for 5% errors. Classical memory needs 2,494 pairs, a one-qubit cap needs 1,192, a conditional mean of one qubit needs 884 and full storage needs 386.](figures/storage-en.png)

Fix the horizon, allow randomised decisions and require at most 5% error on each side. Retain the specified quantum memory inside a pair, only classical information between pairs. The preparation cannot anticipate the observer’s private choice for the current pair. Part IV proves all the minimum budgets in the figure.

How can a mean of one qubit beat a cap of one? Store the entire first system with probability one third, retaining only classical information otherwise. Average usage is one qubit, but three physical qubits must be available. A conditional mean, peak capacity and a hard total budget are different resources.

## Three other ways to change the question

- **I · Control over the source.** The minimax mean squared error of the dial stays at 1 with a fresh ticket per particle. A single ticket held forever gives a limit of $1/4$. Sharing one ticket per pair drives the error to zero. With mid-group decisions, reaching risk 0.21 needs six emissions for the paper-slip source and seven for the spin source.
- **II · What the box must contain.** Minimum errors of 5%, 10% and 25% for two independent fair signs and their product force at least six quantum dimensions. A separate experiment uses a calibrated source that emits orthogonal tags half the time and qubits otherwise. Distinguishing dimension at most five from the specified ideal six-dimensional scheme takes 4,106 trials at 5% per error.
- **III · What stays fixed across settings.** Two tables win 80% under equally likely settings. The right-hand table demands both $+0.2$ and $-0.2$ for the inner product of the same two measurement directions. The total score misses the conflict.

![Four losses of 20% for A. For B the diagonal losses are zero and the other two are 40%.](figures/profiles-en.png)

Part III then changes the protocol. The referee privately selects settings using past records, keeping only each setting and the binary result. Quantum devices can also adapt to the past. Against the specified synthetic B, the minimum fixed horizon is **1,281 trials** at 5% per error. This budget concerns a different experiment from the 4,106-trial test in Part II.

## What follows about the world?

Suppose candidate worlds form a nonempty compact space and predictions for each experiment vary continuously with the world. If **every finite collection** has a common explanation, one world explains the entire family. Otherwise some finite collection exposes a conflict. With independent repetitions under the same law, §4 of Part IV turns those tests into a single mean loss bound.

The quantifier includes combinations we have yet to try. A successful fit to the records available today cannot establish that premise or guarantee uniqueness. Compare the earlier notes on [gravity from data](../gravity-from-data/README.md), [one bit under shared assumptions](../common-dynamics/README.md) and [combining local observations](../gluing/README.md).

## Try the experiments

[Download the archive](https://github.com/ik-ki-11/physics-notes/raw/main/uncertainty/experiment.zip), extract it and open `index.html`. Alternatively open a local copy of [lab.html](lab.html). Choose English in the header. The seven activities work offline. See [Data and reproduction](DATA.md) for the proofs and checks.

These are unreviewed study notes. Part III transcribes aggregate counts from two Delft papers. Part II uses published optical results in a conditional calculation. Other numerical examples are models, computations or labelled simulations. We make no claim of priority or of proving the unconditional consistency of reality.
