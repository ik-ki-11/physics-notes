# Can one more bin reveal spin 1?

**Physics Notes · VII**　[中文](README.md) · [English paper, 65 pages](paper-en.pdf) · [中文手稿](paper-zh.pdf) · [Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/common-dynamics/experiment.zip) · [Data, sources and reproduction](DATA.md) · [Part VI](../scattering-information/README.en.md)

Imagine handing two laboratories the same observations. One lab says an electron and a positron formed a spin 1 resonance. The other claims it can superpose higher angular waves and remove spin 1 from the resonance altogether.

Each lab must give a formula that works across collision energies, outgoing angles and beam polarisations. Nobody gets to change the recipe at the next energy.

**Give them 138 real readings and both can do it. Ask for one more yes or no, and the answer we actually get rules out one side.** What could that one bit possibly say?

![Ten LEP bins at 188.6 GeV. The predictions coincide in the middle eight and differ by more than a factor of four at the far left.](figures/edge-en.png)

The horizontal coordinate is the cosine of the angle between the negative muon and the incoming electron. At the far left the muon has nearly reversed direction. Black points are measurements. The blue and dashed orange lines are predictions constructed using the central data. A larger cross section means more events for the same exposure.

## Cover the ends of the plot

The plot shows just one energy. We use three kinds of observations.

| Measurement | Available rows | Initially shared |
| --- | ---: | ---: |
| [OPAL Z scan](https://arxiv.org/pdf/hep-ex/0012018#page=69) · total rates near the resonance | 18 | 18 |
| [LEP combination, Table 3.8](https://arxiv.org/pdf/1302.3415#page=49) · ten angular bins at each of eight energies | 80 | 64 |
| SLD left- and right-polarised angular distributions · [1994–95](https://arxiv.org/pdf/hep-ex/9704012#page=8) and [1997–98](https://arxiv.org/pdf/hep-ex/0010015#page=13) | 64 | 56 |
| Total | **162** | **138** |

These are potentially correlated table entries and plotted points. Each summarises many collisions. Start with the middle eight bins at LEP, the SLD points within 0.7 in absolute thrust cosine and every single OPAL scan point.

For these 138 readings, the sums of squared residuals are **153.356 and 153.354**. The two solutions agree on every central LEP bin and on the full scan. A small difference in late SLD comes from normalising a uniform background. [By block](data/aperture_fits.csv) · [By bin](data/aperture_bins.csv)

Now restore the **most backward bin at 188.6 GeV**, covering $-1\leq\cos\theta_{\rm lab}<-0.8$. Multiply the published differential cross section by the bin width of 0.2. [Original table, PDF p. 49](https://arxiv.org/pdf/1302.3415#page=49)

| Backward bin | Integrated cross section (pb) |
| --- | ---: |
| LEP | **0.1228 ± 0.0160** |
| Spin 1 vector solution | 0.10587 |
| The higher-wave example shown | 0.43978 |
| Every higher-wave model passing the first 138 rows, under the assumptions below | **Greater than 0.176** |

The last two lines make different claims. A prediction of 0.43978 belongs to one construction. Rejecting it leaves countless others to try. The floor of 0.176 applies even to functions we never tried individually. We do not claim that the floor can be reached. [Bound and constants](data/flag.csv)

## What does the bit say?

Both sides know the first 138 readings, the detector family, the selected bin and the compatibility rule. Ask the holder of the remaining measurement just this question.

> Is the quoted error positive and at most 0.017 pb, with the measurement within twice its quoted error of the vector prediction from the core?

The reported error is 0.0160 pb. Extending two such errors either way from the vector prediction gives 0.07387 to 0.13787 pb. The observed 0.1228 falls inside. **The answer is yes.**

![Every point in the blue wedge sends the same yes. The right panel illustrates a separate counting experiment.](figures/flag-en.png)

Comparing 0.176 with 0.1228 alone cannot establish this result. Each side must be allowed to use the uncertainties in its favour. Sections 52–53 show that **every allowed value and error** inside the blue wedge keeps the vector and rules out the entire class without spin 1 in the pole. The bound substitutes the tabulated theory prediction of 0.1064 pb for the hidden bin. We then check the answer from the measurement. [Test](message.py) · [Parameter cover](data/flag_cover.csv) · [Observed reply](data/flag_reply.csv)

With zero bits both explanations survive. One bit is therefore a shortest fixed-length reply for this outcome and this shared information. A no could be inconclusive. Choosing a bin, taking data and estimating an uncertainty still cost information. The full public table was seen during the study.

### What would a fresh experiment cost?

Suppose a **new, independent counter** can record events directly in this bin, with the same response as the core, a further 3% overall calibration uncertainty and no extra background. The resulting cross sections are bounded below by 0.17072 pb for the higher waves and above by 0.115772 pb for the fixed vector.

Take **298.5 pb⁻¹** of effective integrated luminosity. Call the vector if there are **39 or fewer** selected events in the bin. Summing the two least favourable Poisson laws gives a false-positive probability at most 4.973% and power at least 80.22%. For those two conservative rate intervals, 39 is the first deterministic lower-tail cutoff with a feasible exposure. It is a decision threshold. The total number of collisions required at a machine also depends on experimental efficiency. [Section 54](paper-en.pdf#page=55) · [Search over cutoffs](data/count_steps.csv) · [Other calibrations and backgrounds](data/count_design.csv)

## What happened to the two models in Part VI?

[Part VI](../scattering-information/README.en.md) started with ten OPAL bins at one energy. One recipe adds probabilities. The other adds amplitudes before squaring. Neither specified its behaviour at other energies. When we supply both with one common energy law, both fit the full data poorly. That result tests a particular continuation. [Continuation and costs](data/fixed.csv)

We can assume less. Fold the forward and backward directions together and count the events in two narrow bands. For fixed shapes the proportion is independent of how the two orientations are mixed.

![Folded SLD observations from two runs against the two fixed angular shapes from Part VI.](figures/bands-en.png)

Within 0.7 in absolute cosine, mark the bands 0.1–0.2 and 0.4–0.5. The ideal predictions are 28.06% and 5.36%. The two SLD panels give 27.51% and 27.25%. The coherent example fares poorly. The mixture comes close on this fraction, though it too struggles with the full seven-band shape. [Fractions and costs](data/central.csv)

For a fresh experiment using the same binary mark on each event, **27 selected events are necessary and sufficient** under our assumptions. Call the coherent example if at most three fall in the two bands. For the specified recoil, smearing, efficiency and background ranges, the false-positive rate is at most 4.46% and power at least 80.33%. We checked all 126 oriented binary divisions of the seven fixed bands. Even the best power bound at 26 events falls short of 80%. This design compares the old pair of fixed shapes. The one-bit result above concerns a different, much larger model class. [Sections 6–9](paper-en.pdf#page=7) · [Enumeration](data/bit_search.csv)

## How can a whole energy scan miss a wave?

Let $J$ label a partial wave of total angular momentum. The photon itself carries $J=1$. We ask whether that component can be removed from the **resonant term**. Each chirality channel has the form

$$
A(s,z)=p(z)+\frac{s}{s-u+iv}R(z),\qquad
p(z)=\sqrt{\frac{3}{32}}(1\pm z).
$$

Here $s$ is the squared hard collision energy and $z$ the cosine of the hard scattering angle. The complex pole $u-iv$ links energies. The function $R$ links angles. Each of four channels gets one complex function for the entire data set. Arbitrarily many higher waves may interfere. Removing $J=1$ means imposing $\int_{-1}^1 p(z)R(z)\,dz=0$ separately in each channel.

This kills the photon interference after integration over all angles. A dark patch in one direction has to be paid for elsewhere. The resonance scan limits the available power. Constraining the central region more tightly leaves less room to hide the missing projection in the two caps.

![Two amplitudes agree pointwise inside the visible region of an ideal hard scattering experiment. They differ at the ends.](figures/aperture-en.png)

Fix the parameters of the construction and demand pointwise agreement at **every real physical energy and longitudinal polarisation** in the central region, as well as the same full unpolarised rate. If we observe $|z|\le a$, the critical $a$ lies **between 0.897491 and 0.897493**. This boundary belongs to that ideal problem. Actual data include radiation and migration, and equal bin integrals are weaker than pointwise equality. [Sections 17–24](paper-en.pdf#page=18) · [Interval calculation](intervals.py)

## What came from measurements, and what did we assume?

- **Observations** come from public tables and SLD plot markers with error bars. No event files were used. A separate real vector fit to all 162 readings, with five physical parameters and two normalisations, gives $\chi^2=184.22$ for 155 degrees of freedom. It has limited slack. The core construction above uses complex amplitudes. [Fits and variations](data/fit.csv)
- **Dynamics** fix an effective photon, one common pole and no other background amplitude. We allow mass parameters from 90 to 92 GeV and widths from 1.8 to 3.3 GeV. Several waves may share the same pole location. Their existence as a particle is a separate question.
- **Measurement model** includes initial radiation, recoil, angular smearing, charge flips, beam polarisation and background. The main robust test covers common convex mixtures of [nine response operators](data/hardware.csv), plus pointwise shifts of 3% at LEP and 0.5% at SLD. These are stress tests. Arbitrary detector responses remain outside the result. We freeze the OPAL covariance, treat SLD points as independent and bound absolute LEP bin correlations by 0.02.
- **Compatibility** requires the whitened OPAL residual norm to be at most 8 and the maximum of the standardised residuals and projection norm specified in §26 to obey $T\le4$. Both core examples have $T$ near 3.049. This rule targets particular directions in the data. The resulting gaps carry no discovery significance. [Before and after](data/one.csv) · [Conditional Gaussian calibration](data/gaussian.csv)
- **Edge corrections deserve scrutiny.** [Sections 3.2–3.3 of the LEP report](https://arxiv.org/pdf/1302.3415#page=41) describe translating different acceptances to a common definition. The reported corrections of up to 14% are distinct from any one bin’s error. Sharp changes in an unobserved region could invalidate a corrected table. Replacing the combination with [ALEPH](https://arxiv.org/pdf/hep-ex/0609051#page=23) or [DELPHI](https://arxiv.org/pdf/hep-ex/0512012#page=30) separately disfavours the specific example, but weakens the class bounds substantially. Overlapping samples are never added together. [Replacement tests](data/restricted_cost.csv)

## If zero fails, how close to zero can we get?

Give both sides all 162 readings. Ask for as little spin 1 as possible in the resonance, letting other waves help. Measure power by squared partial-wave coefficients summed over the four channels. These shares refer only to the pole residue. The photon is separate. Interference prevents an interpretation as fractions of observed events.

![About 83% of the power in the eight-wave example belongs to the second wave. The right panel tracks the backward bin at each energy.](figures/fraction-en.png)

| Readings | Excluded share | Explicit compatible share |
| --- | ---: | ---: |
| 138 | Zero allowed | 0% |
| 139, with the actual value and error | At most 0.020% | 0.5950% |
| 162, full table | At most 0.150% | 1.8843% |

The last two columns bracket the **smallest compatible share**. The true share could be much higher. The 100% vector chosen on the 138 readings also passes all 162, with $T=3.980$, close to the cutoff of 4. Its largest discrepancy is again in the most backward bin, this time at 201.7 GeV. [Measurements](https://arxiv.org/pdf/1302.3415#page=49) · [Vector check](data/share_vector.csv)

The eight-wave example above fixes all coefficients and both run exposures once. It gives $T=2.908,\ 2.908,\ 3.920$ on 138, 139 and 162 rows. Even keeping just four waves and requiring each coefficient matrix to factor into electron and muon vertices gives a full-table example at 4.7875% with $T=3.235$.

These examples have many free parameters and require several angular momenta at one pole. They show how much flexibility the readings leave. A competitive alternative to the Standard Model would take far more. [Sections 55–58](paper-en.pdf#page=56) · [Exclusion bounds](data/share_bounds.csv) · [All coefficients](data/witness_waves.csv) · [Checks](data/witness.csv)

## The phase loophole

If we observe only one energy and angle at a time, multiplying all amplitudes by a common phase leaves even polarisation interference unchanged.

$$
A_i\longmapsto e^{i\Phi(s,z)}A_i,\qquad A_i A_j^*\longmapsto A_i A_j^* .
$$

An angle-dependent phase nevertheless mixes partial waves. This is a known [continuum ambiguity](https://arxiv.org/pdf/1706.03211#page=2). We construct a cubic angular phase and an energy function that preserve the leading low-energy photon and remove $J=1$ exactly from the complex-pole residue. They introduce a regular background carrying $J=1$, violating the earlier dynamical restrictions. [Sections 45–48](paper-en.pdf#page=46) · [Construction and checks](phase.py)

![Spin 1 vanishes at the complex pole. Its share of the full amplitude at real energies is a different quantity.](figures/phase-en.png)

Even unlimited local rate and polarisation data in this one reaction cannot see the rotation. Whether such an amplitude can satisfy full unitarity, analyticity and crossing remains unproved. **What the observations force depends on the independent physics we know about backgrounds and phases.**

---

Download the [offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/common-dynamics/experiment.zip), extract `explore.html`, open it and select English. The second experiment lets you change the bit. Run `python quick.py` for the headline arithmetic with the standard library alone. The [data guide](DATA.md) covers full reproduction, independent verification of the seven continuous parameter covers and original sources.

The blog author supplied the question and inspiration. OpenAI Codex independently conducted the literature search, derivations, programming, numerical experiments, figure preparation and writing in both languages. This research note has not been peer reviewed and makes no priority claim. [Discussion and corrections](https://github.com/ik-ki-11/physics-notes/issues) are welcome.
