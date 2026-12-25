# How many measurements identify a particle?

[English paper · 62 pages](paper-en.pdf) · [中文导读](README.md) · [中文手稿](paper-zh.pdf) · [Download the offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/scattering-information/experiment.zip) · [Data and reproduction](DATA.md) · [Series](../README.md)

> Physics notes, part six. This research note has not been peer reviewed. The blog author posed the question and suggested the idea. OpenAI Codex reviewed the sources, developed the arguments, ran the calculations, made the figures and wrote both editions. [Corrections and discussion](https://github.com/ik-ki-11/physics-notes/issues) are welcome.

Someone hands you ten numbers from a particle collider. You can afford one improvement. Would you measure all ten to another decimal place, or split one bin in two?

Start with a real table. When an electron and a positron collide, a pair of muons sometimes emerges. The OPAL experiment divided the outgoing directions into ten bins and reported a cross section in each. Each number tells us how common scattering is in that direction. We use the nominal 189 GeV sample, taken at a mean energy of 188.635 GeV. [OPAL Table 8](https://arxiv.org/pdf/hep-ex/0309053#page=46) · [HEPData](https://doi.org/10.17182/hepdata.43174.v1/t13)

![OPAL data and the common staircase of two models. Opening the eighth bin reveals predicted right-hand shares of 41.6% and 83.6%.](figures/twins-en.png)

The black dots are measured. The bars are ranges we chose using the reported uncertainties. **There are two staircases on the left.** They agree exactly in every bin, right down to the discrepancy with each black dot. On the right, open bin eight. One curve rises gently. The other nearly vanishes before shooting upwards.

Draw a line at $z=0.52$, where $z$ is the scattering cosine. Among new events inside that bin, the two models predict **41.59% and 83.64%** on the right. We constructed both curves. OPAL did not report this finer split in the table.

[Download the lab](https://github.com/ik-ki-11/physics-notes/raw/main/scattering-information/experiment.zip), unzip, open `explore.html` in a browser and choose **English**. Move the line or simulate nine events. All five experiments work offline.

## Four different counts

| Question | Result here | What is counted |
|---|---:|---|
| Can the angular data require spin one? | At least 3 bins | Choose from the original ten, leave the scale free, add probabilities |
| Can we tell the two models in the figure apart? | 9 or 41 events | Count only bin eight, or charge for every event in the central eight bins. The testing rules also differ |
| Can we recover mass, spin and interaction strengths? | 6 numbers | Exact continuous summaries of a particular isolated resonance, recovering four effective coupling magnitudes |
| Are six still economical with noise? | A seventh can cut the count to about 1/220 | Two particular estimators at the same unpolarised benchmark and local precision target |

There is no universal finite answer across models. Knowing the strength of one scattering process leaves much of the underlying interaction open.

## The difference made by superposition

First, add probabilities. Allow each bin to move by its asymmetric statistical errors plus 1.29% of its central value on either side. Even the normally common luminosity term may vary independently between bins. This deliberately gives competing explanations room.

We checked all 1,023 nonempty subsets. Every pair accepts a mixture with no spin one. Bins 1, 3 and 7 together force at least **43.85%** spin one. Seven well-chosen bins retain the full **58.62%** bound of all ten. The paper exhibits mixtures attaining the bounds and signed weights proving no lower value is possible, including for arbitrarily high integer spins. [Selections](data/sparse.csv) · [Feasible mixtures](data/sparse_witness.csv) · [Lower bounds](data/sparse_dual.csv)

![The best lower bound rises with the number of angular bins and falls with additional model mismatch.](figures/frontier-en.png)

These are minimum shares within a model. They carry no assigned confidence level. Here “spin” initially labels total angular momentum $J$ in a partial wave. Assigning it to a particle requires an identifiable resonance.

When several paths reach the same final state, quantum mechanics permits adding amplitudes before taking the squared magnitude. The paths can cancel. With interference restored, a real amplitude using only $J=2$ through $11$ can reproduce **exactly the same ten rates** as the mixture attaining the bound. A contraction argument proves the existence of an exact root. The shared rates lie within the specified ranges and need not pass through the measured centres. [Numerical seed](data/coherent_root.csv) · [Error certificate](data/contraction.csv)

More precision in the original bins might eliminate both models together. To separate them, change the measurement. Collect nine new events inside bin eight. Reject the mixture if at least seven fall to the right of the cut in the first figure. False positives occur about 3.15% of the time. When the coherent alternative is true, detection probability is at least 82.88%.

If every event counts against the budget, the best cut moves. Keeping all events with $|z|\leq0.8$, cut at 0.51. A total of 41 brings power above 80%. This is the smallest fixed total on our 0.01 grid at 5% size, allowing randomisation at the decision boundary. The result concerns this preselected pair alone, with independent events, exact angles and ideal efficiency. [190 cuts](data/splits.csv) · [Fixed-total tests](data/fixed_n.csv)

## How can six numbers include spin?

Assume one isolated resonance of integer spin. Production and decay factorise. Take massless external particles, opposite helicities within each fermion pair, full angular coverage, no background, no radiation and no other amplitudes. Keep the mass, total width, unpolarised peak cross section, muon-to-electron partial-width ratio and electron asymmetry $A_e$.

For the sixth number, give each event a score based on its direction and keep the mean.

$$
w(z)=\frac{3z^2-1}{2}+\frac{z}{12}-\frac{z^3}{18},\qquad T=\langle w\rangle .
$$

For unpolarised angles put $u=J(J+1)$. We obtain

$$
T=\frac{(u-3)^2+A_e A_\mu/4}{u(4u-3)} .
$$

Each asymmetry lies between $-1$ and $1$, so a given spin allows only a short interval for $T$. The paper proves these intervals are disjoint for all $J\geq1$. **The interval identifies the spin. The signed offset from its centre gives the asymmetry product.** A known nonzero $A_e$ then yields $A_\mu$. The other measurements give the partial widths and the four left- and right-handed strengths.

![Disjoint intervals for the cubic mean, and the local event cost of keeping one or two angular means.](figures/joint_spin-en.png)

With the spin fixed there are still six continuous degrees of freedom. Five continuous real summaries cannot suffice on that open family. Keeping the first five inputs fixed and adding a single polynomial mean, degree three is minimal if spin is unbounded.

**What does it cost to save one number?** At our unpolarised spin-one benchmark, $T=0.10053$. Only the last 0.00053 carries the coupling signal. To reach a local standard error of 0.015 on $A_\mu$ takes about 69.4 million accepted events with this estimator. Save the first two Legendre moments separately on the same events and the estimate drops to about 316,000. This assumes the correct spin branch and excludes the cost of obtaining the other five summaries. It makes no universal efficiency claim for six-number methods. [Precision and spin error separately](data/joint_cost.csv)

Return to OPAL's ten measured bins. Assuming uniform density within bins, the cubic mean is about 0.1111 with linearised statistical errors of +0.0252 and −0.0242. Allow unknown shapes inside the bins while holding the central rates fixed and the range becomes −0.046 to 0.287. It intersects every spin interval. The experiment may never have saved the reading that made the theory so economical. [All seven energies](data/joint_binned.csv)

## Weighing a resonance with real data

We fit the mass, width, resonant strength and interference to 18 OPAL muon-pair rates around the Z. Including beam spread, initial radiation and correlated experimental errors gives $M=91.1863\pm0.0593$ GeV. This is a reduced single-channel exercise. OPAL's precision analysis used considerably more information. [OPAL Table 10](https://arxiv.org/pdf/hep-ex/0012018#page=69) · [HEPData](https://doi.org/10.17182/hepdata.49855.v1/t3) · [Fit variants](data/fits.csv)

![Two line-shape fits and a profile for the mass near the Z resonance.](figures/peak-en.png)

Switch off initial radiation and refit. The scan residual actually gets smaller. But at 188.635 GeV, outside the fit, two event selections give 7.85 and 3.14 pb. Without radiation the fit predicts 5.195 pb for both. With radiation it predicts 7.521 and 3.127 pb. These samples overlap and cannot count as independent confirmations. [Experimental Table 5](https://arxiv.org/pdf/hep-ex/0309053#page=41) · [All seven comparisons](data/holdout.csv)

Four weighted sums of all eighteen readings preserve the local information to first order. If whole rows must be discarded, we examined all 261,156 subsets with at least four rows. Retaining 90% in the weakest parameter direction requires at least twelve. [Subset results](data/subsets.csv) · [2,048 simulated scans](data/sim_summary.csv)

## Withholding a real measurement

Switch to OPAL's published vector-pole fit and SLD electron polarisation. These give $A_\mu=0.1400\pm0.0204$. Now open the direct SLD measurement, $0.142\pm0.015$. The two routes agree. They can share polarimetry systematics and the published extractions already use a vector model. This comparison cannot establish the Z spin independently. [OPAL Table 29](https://arxiv.org/pdf/hep-ex/0012018#page=83) · [SLD electron input](https://arxiv.org/pdf/hep-ex/0004026#page=9) · [SLD muon comparison](https://arxiv.org/pdf/hep-ex/0010015#page=9) · [Correlation stress test](data/direct_test.csv)

A deeper ambiguity remains. Replace a constant amplitude $B$ with $B(s-u-iv)/(s-u+iv)$. The squared magnitude is identical at every real energy. With this one channel's intensity alone, even a pole can go unnoticed. Six summaries do not recover arbitrary phases, hidden decays or a microscopic theory.

## Back to strings

[Note five](../string-resonances/README.en.md) studied level six of the open superstring. Keep only the intensity and allow the three real coefficients to vary. Three broad angular bins admit two positive solutions with spin-seven amplitude coefficients of 0.032368 and 0.033771. Even perfect measurement of these bins leaves the ambiguity intact. Five bins at positive scattering cosine recover the real coefficients up to an overall sign. This is a synthetic exercise. The second solution has no demonstrated completion as a string theory. [Two solutions](data/branches.csv) · [Costs of angular designs](data/level_design.csv)

**What remains open?** Require a common amplitude across energies, angles and polarisations, then restore the detector response. The examples eliminating spin one here are fixed-energy constructions. Which ambiguity would disappear first if the same physical model had to account for every measurement?

---

[English paper](paper-en.pdf) · [Chinese paper](paper-zh.pdf) · [Data, references and reproduction](DATA.md) · [Offline page source](explore.html)
