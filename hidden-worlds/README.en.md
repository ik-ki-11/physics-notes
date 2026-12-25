# Can a clock split a universe in two?

**Physics notes · 08**　[中文](README.md) · [English paper, 33 pages](paper-en.pdf) · [中文手稿](paper-zh.pdf) · [Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/hidden-worlds/experiment.zip) · [Data and reproduction](DATA.md) · [Previous note](../common-dynamics/README.en.md)

You have twelve ports and a clock. Nobody gives you a map.

Tap A. Three ticks later F and G each report half a unit. Repeat from every port. Connect the pairs that exchange signals at the first recorded arrival. The picture on the left emerges.

Now cross out every odd tick in the log. Draw the map again.

![One ring of twelve ports with a full clock, and two disconnected hexagons with an even clock.](figures/clock-en.png)

The observer on the right can learn a law that predicts **every future frame correctly**. If they say a signal from a blue port will never reach an orange one, you cannot refute them with their allowed launches, meters and clock.

Three questions meet inside one little machine. What does a limited observer forget about reversible motion? Could the vibrations themselves tell us which places are close? How does the law we recover change with resolution?

> A reproducible research note, not peer reviewed. All signals and errors are synthetic. The model uses reversible classical waves. It contains no gravitational field, quantum measurement or astronomical observations.

[Download eight experiments](https://github.com/ik-ki-11/physics-notes/raw/main/hidden-worlds/experiment.zip), unzip and open `explore.html` in a browser. Select **English** at the top right. No network or installation required. Try **05 Two silences** and **08 Choose next** first. The same [self-contained file](explore.html) is in the repository.

## A puzzle that needs only addition

Start with these six possible maps. Read each row as a loop, joining its last letter to A. Reset the machine. Tap A and I together. At tick three, each tapped port sends half a unit to each neighbour.

Listen only at B and D. After accounting for the error bounds, both readings are zero. Which map fits?

| Map | Order around the loop |
| --- | --- |
| 1 | `AEIDLGJFHCKB` |
| 2 | `ADIGLFJCHBKE` |
| 3 | `AGIFLCJBHEKD` |
| 4 | `AFICLBJEHDKG` |
| 5 | `ACIBLEJDHGKF` |
| 6 | `ABIELDJGHFKC` |

<details>
<summary>Show the answer and the actual measurements</summary>

B leaves 2, 3 and 4. D leaves 4, 5 and 6. Only **map 4** survives both.

The decoder received −0.124 and +0.124. The only ideal readings in this trial are 0, 0.5 and 1. With a known error bound of 0.124 per reading, both have to be zero.

Suppose all six orders were equally likely. The first silence carries one bit. Given silence at B, only one of the remaining three maps also predicts silence at D. The second silence carries $\log_2 3$ conditional bits. Together they give about 2.585 bits. This number depends on the prior.

[Six predictions](data/two_numbers.csv) · [Perturbed records](inputs/joint.json) · [Receiver designs](data/menu.csv)

</details>

## Who supplied those six rows?

Take two circular tracks, each with 36 slots. Waves can travel either way. At every third slot the tracks share a port. A port adds the four amplitudes there and divides by two. All the energy can be sitting at the meter while the reading is zero.

On the even clock the two hexagons can be interleaved into a loop in twelve ways. There is another unknown. With the ports fixed, the tracks have $24!$ possible labelled matchings of their internal slots. As long as the waves never change tracks in transit, every one gives the same port echoes.

![Aligned tracks, a fixed skip and a random matching. Crossings off the vertices are only an effect of drawing the graph.](figures/gallery-en.png)

Scale up to 4,356 sites. A walker may change tracks freely at any common site. Within 16 steps of the origin, the first wiring reaches **33** sites and the second reaches **545**. All 128 sampled shuffles reach **4,356** sites. The sparse ports still hear identical echoes. Waves in this trial cannot take those arbitrary changes of track.

**What would it mean for two waves to be at the same place?** Let one switch tracks during its journey. The slot where it resumes its journey now has a measurable consequence.

We add two globally synchronised operations. One exchanges the amplitudes. The other exchanges them and changes one sign. Adding the two readings cancels one channel. Using both operations from each port gives 24 movies and 1,440 scalar readings. For this shuffle six interleavings remain. That is how we got the opening table.

![Six predictions for B and D at left. At right, the range of forecasts at F under a new five-degree turn, with a separate check.](figures/forecast-en.png)

Once the decoder has chosen a map, turn the amplitudes by 5° at every tick. The decoder knows this new operation but has seen no readings under it. Tap A. Its forecast for F at tick 3 is **0.494314**. Check all twelve sources, twelve receivers and 73 frames. The largest absolute discrepancy across 10,512 values is about $4.44\times10^{-16}$. Each alternative misses at least one entry by more than 0.5.

This compares two implementations in the same model family. Decoder inputs include errors. Forecasts are scored against noiseless amplitudes. [Decoder](joint_reader.py) · [Examiner](joint.py) · [Errors by candidate](data/joint_choices.csv)

## What if nature supplies the interaction?

Remove the convenient switches and shrink the world to nine sites. With three known ports the six hidden slots allow $6! = 720$ matchings.

Turn by a constant 5° at every tick. Even with every source and receiver, **18 pairs** have identical echoes forever. Repeating the experiments at different constant angles leaves those pairs indistinguishable. Integer polynomials and a finite-dimensional recurrence support the word “forever”.

Change the first three turns to 5°, 0°, 5°. Tap the first port and read the second at tick three. Once the original data tell you which pair you are in, **this single reading splits every pair**. The smallest gap is about 0.003798.

We can also design a fresh experiment from scratch. The ports in order are P₀, P₁, P₂.

1. From rest, launch +1 at P₀ and −1 at P₁ simultaneously.
2. At every site use 5°, 10°, 5°, 5°, 5° over the first five ticks. Rotate before moving.
3. Read P₀ and P₁ at tick 3. Read P₀ again at ticks 4 and 5.

![The four readings in order distinguish 205, 369, 689 and 720 records. The closest pair only differs in the last reading.](figures/four-en.png)

Five ticks, four readings, all 720 matchings. Comparing all 258,840 record pairs gives guaranteed separation for absolute errors up to 0.000487 per entry. At 0.000488 one pair can produce the same noisy record.

Two sharp limits hold under explicit assumptions. The two tracks, port positions and rotate-then-move rule are known. There is one initial launch. The rotation angle may vary at each tick but is common to all sites and both directions. **Even all readings through tick four are insufficient. Within five ticks, any three preselected single-port readings are also insufficient.** Next we let the first reading guide the choice of the second. Sections 25–27 give the proof and numerical bounds.

[Four readings for each matching](data/four_samples.csv) · [Witnesses for failed designs](data/oracle_masks.csv) · [Independent enumeration](miniature.py)

## What if you can choose after listening?

Redistribute the same launch energy across all three ports. Use amplitudes $-1/3, 1/3, 4/3$, whose squares still sum to two. Keep the five angles unchanged. A pause now lets you read another port on the same tick. Reading leaves the wave undisturbed.

You have a budget of three readings. Start at P₀ on tick three and finish at P₀ on tick five. For the middle reading, listen to P₁ on the paused third tick or wait for P₀ on tick four.

| When to take the second reading | Distinct records among 720 matchings |
| --- | ---: |
| Always read P₁ now | 719 |
| Always wait for P₀ | 716 |
| Choose using the first reading | **720** |

<details>
<summary>Try experiment 08 before revealing the rule</summary>

Wait if the first reading exceeds **0.8139**. Otherwise listen now. The choice is a function of the first reading. It requires no hint about the actual map.

The first reading in case 1 is 0.81443919. Listen now and the candidate counts run 720 → 40 → 36 → 2. Wait and they run 720 → 40 → 2 → 1. Case 2 needs the opposite choice.

At absolute error 0.000367 per entry, the branch and the result are both safe. At 0.000368 the branch is still safe, but one pair on the same branch can be confused. We did not optimise noise tolerance.

[Values for all 720 matchings](data/adaptive_samples.csv) · [Error bounds](data/adaptive_limits.csv) · [Counterexamples for each first question](data/two_queries.csv)

</details>

**Three readings are necessary and sufficient in the worst case with this kind of pause.** If we can only listen at one port per tick, even using all five ticks cannot guarantee success. Some wirings respond only at tick three in that window. That happens to be the very moment when we need two ports. Sections 28 and 29 give an explicit example and the two-query lower bound.

The first number can tell us **where to look for the next one**.

## Two more threads to follow

**Energy below the readings.** With the full clock, six consecutive frames determine the next one for every freely evolving state. The readings pin down only 66 out of 144 real directions. For an isotropic Gaussian initial state the minimum energy required by the record averages 45.83% of the true energy. The rest remains in the model. Its gravitational consequences would require an additional coupling law.

**Two clocks in one wave.** Tap A on the fixed-skip graph and read every 36 ticks. Compare the sum at A, H and L with A minus the mean of the flanks. At 5° per tick these two signals first become nonpositive at ticks 36 and 720 respectively. Make the turn ten times smaller and the second crossing moves to tick 71,460.

![Full-lap samples show a fast sum and a slow centre-to-flank contrast.](figures/beats-en.png)

The Euclidean tensor geometry of the earlier [standing-wave note](../standing-wave-notes/README.md) returns in §6. Superpose the launch and its evolution to the first transfer to obtain a vector for each port. The price of a binary wire now picks out neighbours. The choice of times matters. The construction adds no new observations.

## Reproduce the results

From this directory, both independent checks use only the Python 3.10+ standard library.

```bash
python3 -S quick.py
python3 -S miniature.py
```

[Full reproduction and index of 56 tables](DATA.md) · [English PDF](paper-en.pdf) · [中文手稿](paper-zh.pdf) · [Discussion and corrections](https://github.com/ik-ki-11/physics-notes/issues)

The blog author supplied the questions and inspiration. OpenAI Codex conducted the literature search, derivations, programming, experiments, graphics and writing in both languages. Sections 31–32 give the sources for earlier work. We make no priority claim.
