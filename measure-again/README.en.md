# Can we map a world just by asking what can be measured?

[Short essay · 30 pages](questions-en.pdf) · [Long essay · 56 pages](paper-en.pdf) · [中文导读](README.md) · [Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/measure-again/experiment.zip) · [Reproduction guide](DATA.md) · [Previous essay](../gluing/README.en.md)

The laboratory refuses to release a single experimental result. So I ask a different question.

“Could you determine the product of the signs on edges A and J if you were allowed to consult one archived sign?”

The lab replies yes or no. I never get to see the archived sign either.

![On map A, edge K closes a triangle with A and J. On map B, their remote endpoints have no connecting edge.](figures/triangle-en.png)

**Ten questions identify the wiring among 720 possibilities, even in the worst case.** If the same kind of questions must all be written in advance, the minimum rises to eighteen.

The [short essay](questions-en.pdf) starts with this interview. The [long essay](paper-en.pdf) asks why an observer might want to measure something already determined by a complete archive. Both use synthetic models and have not been peer reviewed.

## The first question by hand

Two nine-site rings share their sites. A map lists the lower labels in upper order. Labels 0, 3 and 6 must agree, leaving $6! = 720$ possibilities. A through I are the upper edges in order, J through R the lower edges in lower order. Each edge contributes a freely varying sign, identical in both directions.

The lab knows the wiring. It can route waves from station 0 back to 0 and interfere them with reference arms. Reversing every sign incident to one vertex changes no round trip. This gives a test.

- With no file and no deadline, an even number of target edges must meet at each vertex. This suffices too. Connect each target edge to 0 by tree paths and multiply the returns. All connecting factors occur evenly.
- A file entry lets the lab add or remove one edge. For a two-edge question the edges must be parallel or completable to a triangle.

On map A, `024318657`, A and J form a triangle with K. The lab can measure the product AJK and multiply by K from the archive. On map B, `048357612`, the remote ends are 1 and 7. No edge joins them.

![Without a file entry 120 maps answer yes. With one entry, 336 maps say yes and 384 say no.](figures/first-en.png)

Let $\rho(i)$ be the lower label of upper site $i$. There are 120 maps with $\rho(1)=1$, giving parallel edges. A triangle requires $\rho(2)=1$ or $\rho(1)=2$. Each condition adds 120 maps, with 24 counted twice. The total is $120+120+120-24=336$.

A yes leads to AB. A no leads to DL. [Follow a complete transcript](questions-en.pdf#page=6) from 720 possibilities to one.

## Why a deadline helps

| Permitted feasibility questions | Optimal worst-case replies |
| --- | ---: |
| Any product, no file, unlimited time | 15 |
| Any product, no file, choose the deadline each time | 11 |
| Two edges, one optional entry, unlimited time | **10** |

All eighteen edges together always close. The untimed answer is always yes. Ask about five steps instead, and the same target splits the maps into groups of 408 and 312. Turning off a detector early loses echoes. Asking whether an echo could arrive in time reveals distances.

The [proof of the fifteen-question bound](questions-en.pdf#page=9) uses swaps of two labels. With deadlines, [eight rows of counts](tables/ten_limit.csv) rule out every ten-question interview. An eleven-question tree needs only deadlines 4, 5 and 8. [Clock menus](tables/clocks.csv) · [Three trees](tables/trees.csv)

## What if a reply takes a year?

Fix the third rule in the table. Commit to each letter before seeing its replies. Subsequent letters may adapt. We count reply bits only. Asking questions, laboratory computation and waiting carry separate costs.

![From one to six rounds, the optimal worst-case reply counts are 18, 13, 11, 11, 11, 10.](figures/mail-en.png)

The first letter below leaves ten possibilities on map A. The second separates them with six questions.

![Replies on map A are 1111011 and 011001.](figures/letters-en.png)

- **One round** takes [eighteen questions](tables/fixed.csv). Just [887 pairs of maps](tables/obstacles.csv) suffice to rule out seventeen.
- **Two rounds** take thirteen. At a total budget of twelve, prefix capacity and removal of redundant tests leave 3,209,626 nonempty first letters. Each has a possible reply for which no single remaining questionnaire suffices.
- **Three to five rounds** take eleven. **Six rounds** attain ten. With uniform maps this last plan takes nine questions on 304 maps and ten on 416. Its mean also attains the unrestricted binary-tree lower bound.

[All letters and branches](tables/batches.csv) · [Derivation](questions-en.pdf#page=17) · [How to check the lower bounds](DATA.md)

The lab knows the map and reports its capabilities truthfully. Its answers themselves carry information about wiring. A silent reading in a single trial cannot establish impossibility.

## The same mistake twice

Put every question in a single letter. If any one reply can be copied incorrectly, the minimum is **37 tests**. If the laboratory can get one class of question consistently wrong, the minimum rises to **49 distinct tests**. Questions belong to the same class when their truthful answers agree on all 720 maps.

![Only EF, EO and FO separate these maps. On the left FO occurs twice and both stories give 100. On the right a different test lets us tell 110 from 100.](figures/errors-en.png)

In tab 07 choose “Always invert FO”. The 37 questions leave two possible maps. Switch to 49 with the same error and only the true map remains. Choose “One FO slip” and 37 are enough.

**60 tests** guarantee identification despite two isolated inversions. Allow two persistently wrong classes and the illustrated maps can give the same answer to every question, defeating even an adaptive interview.

### How short can the letter be?

Count errors by occurrence. Allow up to $e$ inversions and $u$ erasures at known positions. Set $d=2e+u+1$. Identification is guaranteed exactly when any two truthful strings differ in at least $d$ places.

| Required minimum distance | 1 | 2 | 3 | 4 | 5 | All other positive integers $d$ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Shortest list | 18 | 24 | **37** | 48 | 60 | $12d$ |

A collection of [24 pairs](tables/pairs24.csv) proves the lower bound $12d$. Each question adds a unit of distance to at most two of these pairs. Lists for distances 2 and 5 attain equality, so concatenation covers every even distance and all odd distances from 5 on. The extra unit for distance 3 is explained in [§26](questions-en.pdf#page=27).

[Five lists](tables/reliable.csv) · [Ruling out 36 and 48](reliability.py) · [Two persistent faults](questions-en.pdf#page=29)

## Why measure again when the answer is already in the archive?

In the [long essay](paper-en.pdf), each of nine contacts may reverse a wave. Yesterday we measured every contact. Today we want the sign of a complete circuit but have time to inspect only one entry.

![The meter reads half scale. One bright pair gives a minus sign, cancelled by the negative ninth entry.](figures/nine-en.png)

Partition the first eight signs into two groups. In each group send two arms through two signs each and subtract the fields. The difference port is bright when the four signs multiply to a negative value. A single total reports the bright count $J$. Look up the last entry. The answer is $F=(-1)^J x_9$.

For independent fair signs, either the last entry or the meter alone gives even odds. Together they decide all 512 cases. Someone able to read the entire archive $X$ gains zero new conditional information about the target.

$$
I(F;J\mid X)=0,\qquad I(F;J)=0,\qquad I(F;J\mid x_9)=1\ \mathrm{bit}.
$$

### Exact cost of one energy reading

A path carries the signs of the edges it uses an odd number of times. Interference contributes a cross term on the symmetric difference of two such sets. With at most $k$ raw entries, let $b$ be the minimum number of cross terms whose product completes the target. Assume any finite list of allowed pairs can run on separate modes, routing stays fixed during exposure, waiting incurs the same loss and only one total energy is read.

For $0<b<\infty$, field retention $a$ per layer, depth $T$, launch energy $E$ including references and bounded readout error $\epsilon$, uniform success is attainable exactly when

$$
\text{ordered bins}\ \ge b+1,\qquad Ea^{2T}>2b\epsilon.
$$

Even choosing entries after seeing the report cannot improve this bound. A fixed front end approaching the noise limit has a forced histogram. The example below has weights $1:4:6:4:1$.

![At optimal noise tolerance, uniform files induce equally spaced binomial readings.](figures/grid-en.png)

[Construction](paper-en.pdf#page=8) · [Lower bound with later queries](paper-en.pdf#page=35) · [Gaussian and counting noise](paper-en.pdf#page=31)

### The two maps exchange places

Return to the nine sites. Now the map is given and we need the product of all eighteen edge signs. Launch and collect at 0, with five steps per arm. Each of A and B permits 22 distinct return products. Without file access, A needs one fewer bin. With three entries, B wins by one bin. Its remote triangle EOP fits the file allowance exactly.

![With zero queries A needs four bins and B five. With three queries A still needs four and B only three.](figures/reversal-en.png)

[Geometric proof](paper-en.pdf#page=18) · [123,120 exact budgets](tables/frontier.csv) · [Route witnesses](tables/plans.csv)

### No route switches, no map

Change the observable. Waves split naturally. Record **signed real amplitude** at the origin, with no archive queries. For equal track weights, 248 of the 720 wirings admit opposite targets with identical echoes for all time, even given the map.

Change the amplitude weights to $3:4$. Tick nine alone suffices, even without the map. Multiply the normalised reading by $14^9$ and divide by two. Modulo 12, residues 5 and 7 mean positive, 1 and 11 negative. Every mixed walk pairs with its reverse, leaving a factor of 12 after halving.

The price is precision. Absolute readout error must stay strictly below $4/14^9\approx1.9360\times10^{-10}$ with perfect weights. For equal dyadic bins on $[-1,1)$, 32 bits still leave 36 mixed bins. At 33 bits none remain. If the upper share $3/7$ can drift by about $2.52982\times10^{-9}$, even an exact reading can collide.

For $n\ge3$, allow a fresh choice of weights for each length and take just the sample at tick $n$. With the same uniform bins, the fewest bits guaranteeing success on every wiring satisfy

$$
n+\log_2 n-2 < w_{\min}\le \lceil n\log_2 14\rceil .
$$

The lower bound uses three readings. Align the tracks and reverse two far edges in succession. The target alternates twice in a tiny interval. Two thresholds have to fit there, however the uniform grid is shifted. [Odd and even cycles](paper-en.pdf#page=28)

[Residue proof](paper-en.pdf#page=24) · [A 32-bit collision](tables/adc.csv) · [Calibration frontier](figures/calibration-en.png)

## Try it

[Download the experiment](https://github.com/ik-ki-11/physics-notes/raw/main/measure-again/experiment.zip), unzip and open `index.html`. Switch to English at the top. Tabs 05–07 reproduce the short essay, the first four the longer one. No network connection is needed. [Single-page source](lab.html) · [Reproduction guide](DATA.md)

Both essays ask how much structure the conditions of observation can reveal. Their conclusions depend on explicit candidates, calibration conventions and permitted operations. The sign product already takes linear time to compute sequentially. These results neither resolve P versus NP nor establish a priori necessity from finite experiments.
