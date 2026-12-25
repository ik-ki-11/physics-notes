# 数据、方法和复算 · Data, methods and reproduction

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English paper](paper-en.pdf)

两版共用[同一份排版源文件](paper.typ)，节号相同。第 $k$ 节在 PDF 第 $k+1$ 页。`inputs/` 是从公开资料提取的输入，`data/` 是本研究输出。所有结果表都可以离线复算。复算不需要原始事件文件、浏览器或任何生成服务。

Both editions share [one source](paper.typ). Section $k$ is on PDF page $k+1$. Files in `inputs/` come from public records. Files in `data/` are study outputs. The numerical study runs offline with no private event files, browser or generative service.

## 1 · 最短复算路径 / Reproduce the study

在本目录运行，保持 Python 断言开启。以下命令仅检查，不会重写数表。验证环境为 macOS arm64，CPython 3.13.5，NumPy 2.5.5 和 SciPy 1.18.1。

Run from this directory without `python -O`. These checks leave the archive unchanged. Tested on macOS arm64 with CPython 3.13.5, NumPy 2.5.5 and SciPy 1.18.1.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python verify.py --certificate
python reproduce.py --check
```

| 命令 / Command | 工作 / What runs |
|---|---|
| `python verify.py --certificate` | 跳过优化，复核已保存的分数证明、相干解、分界及子集。Checks the archived rational witnesses, coherent root, split tests and subsets without LP optimisation. |
| `python verify.py` | 另用自适应积分、雅可比多项式求积、差分导数和二项尾概率核对。Adds independent adaptive integration, Jacobi quadrature, finite differences and binomial checks. |
| `python reproduce.py --check` | 从输入重算，执行完整检查，再比较 75 张 CSV 共 93,157 个单元格，含表头。Rebuilds, verifies and compares 75 CSVs including 93,157 cells with headers. |
| `python reproduce.py --out path/to/empty-directory` | 保留一份新的复算结果。Writes a separate verified run to an empty or new folder. |
| `python reproduce.py --write` | 验证后更新 `data/`。Refreshes the archived numerical results after verification. |

[复算入口](reproduce.py)对相同字符串直接放行。分数、标签与两边都是整数字符串的值应完全一致。其余数值默认相对容差 $4\times10^{-6}$ 或绝对容差 $2\times10^{-7}$。另有更紧的专项检查，见 [verify.py](verify.py)。不同数值库在退化的线性规划中可能选取不同基。遇到这种差异，可先用 `--certificate` 单独检查归档的证明。

[The comparison](reproduce.py) first accepts identical strings. Fractions, labels and pairs of integer strings must match exactly. Other numerical fields use relative tolerance $4\times10^{-6}$ or absolute tolerance $2\times10^{-7}$. [Dedicated tests](verify.py) apply stricter tolerances. LP implementations can select different bases on degenerate optima. The solver-free certificate check directly tests the deposited witnesses.

## 2 · 实验输入 / Experimental inputs

**核对原始资料 / Check the originals.** 以下命令是可选的联网步骤。它们用 `curl` 临时下载四份公开 PDF 和六份 HEPData 记录，核对 PDF 的 SHA-256、数据集版本与字段，再逐字节比较 12 张输入表。文件名、地址和提取坐标都在 [sources.py](sources.py)。已有本地副本时可用 `python sources.py --local DIR`。只在有意更新输入时加 `--write`。

The optional online comparison uses `curl`. It checks four public PDF digests, the versions and fields of six HEPData records, then compares all 12 input tables byte for byte. [sources.py](sources.py) gives URLs, expected filenames and PDF coordinates. Use `python sources.py --local DIR` for stored originals. Add `--write` only to replace the inputs deliberately.

```sh
python -m pip install -r requirements-build.txt
python sources.py --fetch
```

### OPAL 在高能区 / OPAL above the Z

[实验论文 §4.3 / Event selection](https://arxiv.org/pdf/hep-ex/0309053#page=14) · [表 5–6 / Counts](https://arxiv.org/pdf/hep-ex/0309053#page=41) · [表 8 / Angular rates](https://arxiv.org/pdf/hep-ex/0309053#page=46)

| 输入 / Input | 取值 / Content | 原始表 / Records |
|---|---|---|
| [high.csv](inputs/high.csv) | 7 组平均能量及误差、两种选择的 μ 子对截面与前后差。Seven mean energies, rates and forward–backward asymmetries with uncertainties for both cuts. | HEPData 43174 v1 [T1](https://doi.org/10.17182/hepdata.43174.v1/t1) · [T3](https://doi.org/10.17182/hepdata.43174.v1/t3) · [T8](https://doi.org/10.17182/hepdata.43174.v1/t8) |
| [counts.csv](inputs/counts.csv) | 表 5、6 的亮度、总计数、两半球计数、理论对照。Counts and reference rates in Tables 5 and 6. | [PDF pp. 41–44](https://arxiv.org/pdf/hep-ex/0309053#page=41) |
| [angles.csv](inputs/angles.csv) | 7 个能量各 10 格，微分截面、统计误差的两侧大小、系统及亮度百分数。Ten bin means per energy, statistical excursions, systematic and luminosity percentages. | [T13](https://doi.org/10.17182/hepdata.43174.v1/t13) · [T14](https://doi.org/10.17182/hepdata.43174.v1/t14) |

能量用 GeV，截面用 pb，亮度用逆 pb。`i` 和 `t` 分别指 $s'/s>0.01$ 与 $s'/s>0.7225$。角表只用后者，格宽 0.2。选择包含关系、总量和分格值、同一事件的两条径迹都会引入重复信息。前后计数的半整数来自两种电荷角分布取平均。前后差另有本底、效率及全角外推等校正。实际径迹选择要求 $|\cos\theta|<0.95$。本文没有把奇特振幅重新送入 OPAL 的探测器模拟。

Energies are in GeV, rates in pb and luminosity in inverse pb. `i` and `t` indicate $s'/s>0.01$ and $s'/s>0.7225$. The angular table uses the latter and width 0.2. The cuts are nested. Totals and bins share events. The two tracks are paired. Charge averaging explains half counts. Reported asymmetries include corrections for backgrounds, efficiency and full-angle extrapolation from $|\cos\theta|<0.95$. We did not run the hypothetical amplitudes through OPAL's detector simulation.

### OPAL 在 Z 峰附近 / OPAL near the Z

| 输入 / Input | 原始资料与单位 / Source and units |
|---|---|
| [scan.csv](inputs/scan.csv) | [表 10 / Table 10](https://arxiv.org/pdf/hep-ex/0012018#page=69) · [HEPData 49855 v1 T3](https://doi.org/10.17182/hepdata.49855.v1/t3). 25 行能量和能散用 GeV，截面和统计误差用 nb。25 scan rows, energies and spreads in GeV, rates and statistical errors in nb. |
| [opal13.csv](inputs/opal13.csv) · [opal14.csv](inputs/opal14.csv) | [表 13–14 / Tables 13–14](https://arxiv.org/pdf/hep-ex/0012018#page=72). 早期与后期能量协方差的带符号平方根。Signed square roots of energy covariance entries in MeV. |
| [opal15.csv](inputs/opal15.csv) · [opal16.csv](inputs/opal16.csv) · [opal19.csv](inputs/opal19.csv) | [表 15–16](https://arxiv.org/pdf/hep-ex/0012018#page=73) · [表 19](https://arxiv.org/pdf/hep-ex/0012018#page=75). 能散用 MeV，亮度和 μ 子选择误差用相对量 $10^{-4}$。Spread in MeV, luminosity and selection errors in relative units of $10^{-4}$. |
| [opal31.csv](inputs/opal31.csv) | [表 31 / Table 31](https://arxiv.org/pdf/hep-ex/0012018#page=84). 九个极点参数的无量纲相关矩阵。Dimensionless correlation matrix of the nine pole observables. |
| [figure15.csv](inputs/figure15.csv) | [图 15 / Figure 15](https://arxiv.org/pdf/hep-ex/0012018#page=105). 从矢量图形提取三组各 19 个标记，截面用 nb。57 digitised points in nb. `path` is the drawing index. `z_drawn` is the reconstructed marker position. |
| [pole.csv](inputs/pole.csv) | [OPAL 表 29](https://arxiv.org/pdf/hep-ex/0012018#page=83) 不强加轻子普适性。Nine OPAL parameters without lepton universality, then [SLD electron](https://arxiv.org/pdf/hep-ex/0004026#page=9) and [SLD muon](https://arxiv.org/pdf/hep-ex/0010015#page=9) asymmetries. |

协方差表里的带符号平方根 $a$ 按 $a|a|$ 还原，随后换单位。表 31 是普通相关系数，直接左右乘标准差。主扫描只用 1991–95 年原表第 8 到 25 行，`measured` 列留有束流展宽。1990 年的亮度误差被实验组放大到 30%，印刷精度下表 13 的最小特征值约 −391.55 MeV²。附加试验才纳入 1990 年，改用一个共同能量模式，并断开其跨年相关。1992 年用 18 MeV，1994 年三组数据共用一行能量标定。

Recover signed-square-root covariances as $a|a|$ before changing units. Table 31 is already a correlation matrix, to be scaled by standard deviations on both sides. The main fit uses rows 8–25 of the original scan, 1991–95. The `measured` column still includes beam smearing. OPAL inflated the 1990 luminosity uncertainty to 30%. The printed early calibration block has minimum eigenvalue about −391.55 MeV². Only a sensitivity fit adds 1990, assigning it one common energy mode and severing its cross-year energy correlations. We use 18 MeV for 1992 and a common calibration row for the three 1994 samples.

读图值只用于探索格内形状和读图误差，不作精密拟合。极点摘要与能量扫描共用数据，两个结果分开报告。SLD 的 μ 子测量只用于核对与设定模拟尺度。

Digitised markers only probe within-bin and digitisation uncertainty. We did not recover their experimental error bars. The pole summaries reuse scan events and are analysed separately. The direct SLD muon result is a cross-check and a design scale.
## 3 · 结果表索引 / Output tables

### 4–13 · 角分布的下界 / Lower bounds

- [hemispheres](data/hemispheres.csv) — 原始与校正前后差、模型内份额下界 / Hemisphere counts, corrected asymmetries and conditional limits
- [sparse](data/sparse.csv) · [sparse_witness](data/sparse_witness.csv) · [sparse_dual](data/sparse_dual.csv) · [window](data/window.csv) — 各格数的优胜组、所有可行配方、对偶权重和中间八格 / Best subsets, 1,023 feasible mixtures, dual bounds and the central window
- [frontier](data/frontier.csv) · [rational](data/rational.csv) · [other_boxes](data/other_boxes.csv) — 总变差下限、精确分数和加大误差的对照 / Total-variation envelope in decimal and rational form, and enlarged boxes
- [witnesses](data/witnesses.csv) · [distributions](data/distributions.csv) — 各折点达到下限的配方及两边的分布 / Attaining mixtures and distributions at every knot

### 14–19 · 干涉与决策 / Interference and decisions

- [amplitudes](data/amplitudes.csv) · [interference](data/interference.csv) — 五项简单反例及十格对照 / Simple five-term example, dephased rates and target table
- [coherent_root](data/coherent_root.csv) · [contraction](data/contraction.csv) · [unitarity](data/unitarity.csv) · [matched](data/matched.csv) — 十项解的中心、收缩和幺正检查、绘图点 / Ten-term seed, contraction, unitary checks and plotting grid
- [splits](data/splits.csv) · [split_test](data/split_test.csv) — 190 条分界、九次条件检验 / All candidate cuts and nine in-bin events
- [cut_power](data/cut_power.csv) · [fixed_n](data/fixed_n.csv) — 固定总数时的逐切点功效和最小总数 / Per-cut power bounds and minimum fixed totals

### 20–29 · 角度权重 / Angular weights

- [projectors](data/projectors.csv) · [weights](data/weights.csv) · [series](data/series.csv) — 精确响应、常规与对数多项式系数、级数 / Exact responses, polynomial and log coefficients, Legendre series
- [angular_bins](data/angular_bins.csv) · [alias](data/alias.csv) · [acceptance](data/acceptance.csv) — 分格权重、高自旋与有限接受度串扰 / Step weights, leakage from higher spins and acceptance cuts
- [angular_results](data/angular_results.csv) · [envelopes](data/envelopes.csv) · [peak_markers](data/peak_markers.csv) — 高能样本的角矩及范围、峰区读图结果 / High-energy moments, shape envelopes and digitised peak example
- [events](data/events.csv) · [power](data/power.csv) · [efficiency](data/efficiency.csv) — 一比特计数门槛、抽取的功效曲线和方差 / Bit-count thresholds, sampled power and variance coefficients
- [blur](data/blur.csv) · [shape](data/shape.csv) — 合成热扩散、角分布与权重 / Synthetic heat diffusion, angular laws and weight

### 30–40 · 线形与信息 / Line shape and information

- [fits](data/fits.csv) · [bare_same_cov](data/bare_same_cov.csv) · [starts](data/starts.csv) · [profiles](data/profiles.csv) · [valley](data/valley.csv) — 拟合变体、共用协方差对照、不同起点、轮廓区间与轨迹 / Alternative fits, common covariance, initialisations and profiles
- [scan_cov](data/scan_cov.csv) · [parameter_cov](data/parameter_cov.csv) · [calibration](data/calibration.csv) · [budget](data/budget.csv) — 截面与参数协方差、标定特征值、局部误差分解 / Measurement and parameter covariances, calibration eigenvalues and local error budget
- [points](data/points.csv) · [curves](data/curves.csv) — 原始行的残差、无能散曲线 / Row residuals and nominal-energy curves
- [holdout](data/holdout.csv) · [prediction](data/prediction.csv) · [joint](data/joint.csv) · [gain](data/gain.csv) — LEP 2 样本外检验、预测残差、联合拟合与信息增益 / LEP 2 holdout, predictive checks, joint fit and leverage
- [compression](data/compression.csv) · [scores](data/scores.csv) · [same_inputs](data/same_inputs.csv) · [same_scores](data/same_scores.csv) · [endpoints](data/endpoints.csv) — 压缩权重、线性逆、同分异似然例子和积分节点 / Weights, linear estimates, equal scores with different likelihoods, quadrature endpoints
- [subsets](data/subsets.csv) · [nominal_design](data/nominal_design.csv) · [reduced_fits](data/reduced_fits.csv) — 穷举删行、参考点对照和子集重拟合 / Exhaustive deletion, reference-point design and subset refits
- [sim_fits](data/sim_fits.csv) · [sim_summary](data/sim_summary.csv) — 2,048 次模拟的三组配对拟合及汇总 / Matched fits on three designs for 2,048 simulated scans

### 41–51 · 耦合与未知自旋 / Couplings and unknown spin

- [effective](data/effective.csv) · [effective_cov](data/effective_cov.csv) · [fieller](data/fieller.csv) · [direct_test](data/direct_test.csv) — 有效强度、协方差、比值区间及独立路线的相关性扫描 / Effective strengths, propagated covariance, ratio interval and correlation sensitivity
- [phase](data/phase.csv) · [twins](data/twins.csv) — 等强度复振幅与等乘积的九组实数参数 / Equal-intensity amplitudes and nine equal-product parameter sets
- [spin_alternative](data/spin_alternative.csv) · [joint_intervals](data/joint_intervals.csv) — 单共振的自旋 3 候选与三次均值区间 / Hypothetical spin-three alternative and exact cubic intervals
- [joint_cost](data/joint_cost.csv) · [joint_binned](data/joint_binned.csv) — 一个或两个均值的局部精度、判错界与真实分格数据 / Precision counts, spin-error bounds and actual binned angular means

### 52–55 · 合成的弦态 / Synthetic string pole

- [level6](data/level6.csv) · [level_twins](data/level_twins.csv) — 最高阶角矩、四点等强度例子 / Top moment and a four-point ambiguity
- [branches](data/branches.csv) · [quartic](data/quartic.csv) — 宽三格的正解与消元多项式 / Positive solutions for three broad bins and the elimination polynomial
- [level_bins](data/level_bins.csv) · [level_design](data/level_design.csv) — 分格积分、导数、局部精度与条件数 / Bin integrals, derivatives, local precision and conditioning


## 4 · 数字的适用范围 / Reading the results

**角度与容差 / Angles and tolerances.** [bins.py](bins.py) 和 [frontier.py](frontier.py) 使用非负的逐格区间，统计误差分上下两侧，系统和亮度按百分数线性加入。区间没有联合覆盖率。把每个容许向量除以分量和得到概率表，再加的总变差是概率分布的距离。`frontier.csv` 的每行给出一条直线 $a-h\delta$，取所有直线和零的最大值。[sparse.py](sparse.py) 对每个子集给可行上界，只给指定优胜组和中间八格证明相应下界。

The nonnegative bin ranges add the two fractional systematics linearly to each side's statistical excursion. They have no joint coverage assignment. Each allowed vector is normalised by its sum. Extra total variation is a distance between probability distributions. Take the maximum of the lines $a-h\delta$ in `frontier.csv` and zero. Each stored subset mixture supplies an upper bound on its minimum. Matching all-spin lower bounds are proved for winners and the central eight.

`J_00`、`J_01`、`J_11`、`J_1m` 是四个角度模板，最后一个为 `11` 的反射。`bN` 是第 $N$ 个盒顶点，从低位开始每一位决定该格取下端或上端。`dij` 表示第 $i$ 个单位向量减第 $j$ 个。顶点和转移编码从 0 开始，正文格号从 1 开始。`rational.csv`、`witnesses.csv` 的 `exact` 列和子集证明保留分数，作图用的小数不承担证明。

The four angular labels are `J_00`, `J_01`, `J_11` and `J_1m`, the last reflecting `11`. The low bit of `bN` chooses the lower or upper endpoint in the first bin and so on. `dij` denotes unit vector $i$ minus unit vector $j$. Codes use zero-based indices. Bin numbers in prose are one-based. Fractions in `rational.csv`, the `exact` column in `witnesses.csv` and the subset witnesses carry the exact checks.

**反例与计数 / Counterexamples and counts.** [twins.py](twins.py) 的十项解对应 `interference.csv` 的 `minimiser`，同表 `coherent` 和 `dephased` 指另一组五项反例。相干多项式的绘图点用近似中心，误差另列。它们只是固定能量的角分布。第 16 节的条件二项检验与 [decision.py](decision.py) 的固定总数多项检验不是同一个实验。后者只加一道分界，允许随机化。阈值都针对两个简单假设。第 27 节的公平硬币检验另换了问题。

The ten-wave solution targets `minimiser`. The `coherent` and `dephased` columns use the separate five-wave example. Plot points use the seed and carry an error bound. These are fixed-energy examples. Section 16 conditions on events in the target bin. Section 17 counts all accepted events and permits randomisation for a single new edge. Both compare two fixed hypotheses. The fair-coin test in §27 addresses a different question.

[spin.py](spin.py) 用有理多项式检验权重。[counting.py](counting.py) 用二项分布尾概率逐一核对样本量，`n=0` 表示两个假设容许相同的比特分布。`power.csv` 只保存绘图所需的一部分样本量。模糊模型为球面热扩散，不是 OPAL 的分辨率标定。

Angular weights are checked by rational polynomial integration. The one-bit sample sizes use binomial tails for every candidate count. `n=0` denotes overlapping bit laws. `power.csv` stores only a plotted subset. Heat diffusion on a sphere is an illustrative response, with no OPAL detector calibration.

**能量拟合 / Energy fit.** [lineshape.py](lineshape.py) 和 [inference.py](inference.py) 实现单通道近似。辐射核见 [Liu 等式 (3)–(4)](https://arxiv.org/pdf/2405.09432#page=5)，极点与能量依赖宽度参数的换算见 [OPAL 附录 D](https://arxiv.org/pdf/hep-ex/0012018)。取 $1/\alpha(0)=137.035999177$，光子项用固定 $1/\alpha_Z=128.886$。峰区用初态辐射损失上限 0.99 近似配对不变质量选择。尚未实现完整的末态辐射、弱修正或探测器联合似然。程序在每次广义最小二乘时固定协方差，迭代更新后再固定，误差没有按拟合的约化卡方重新缩放。

The single-channel calculation uses the [radiator in Eqs. (3)–(4)](https://arxiv.org/pdf/2405.09432#page=5) and the OPAL Appendix D conversion. It takes $1/\alpha(0)=137.035999177$ and fixes the photon term with $1/\alpha_Z=128.886$. A loss cut of 0.99 approximates the LEP 1 invariant-mass cut. Full final-state radiation, weak corrections and a detector likelihood are outside this calculation. Covariance is updated between generalised least-squares fits, then frozen. Standard errors are not rescaled by reduced chi-square.

`M,G` 是 LEP 能量依赖宽度约定下的质量和宽度，单位 GeV。`pole_m,pole_w` 为常宽度形式。`eff_MeV` 只是从 $r$ 得到的等效尺度，不能与多通道部分宽度混用。`dM` 等列为局部标准误差。联合拟合只加入高能严格选择。加 2% 或 5% 是另设的共同模型误差。[design.py](design.py) 用选中行的协方差主子阵，穷举且不重新分配曝光量。模拟种子为 PCG64 的 6202601，在固定的均值、协方差和子集下生成同一组 2,048 份高斯扫描。

`M,G` are the LEP running-width mass and width in GeV. `pole_m,pole_w` use a constant width. `eff_MeV` is only a strength scale derived from $r$, distinct from the multichannel widths. Fields such as `dM` denote local errors. Only tight LEP 2 rates enter the joint fit. Extra 2% and 5% shared errors are sensitivity choices. Subsets use principal covariance submatrices without reallocating exposure. PCG64 seed 6202601 generates 2,048 common Gaussian scans under fixed mean, covariance and row selections.

**耦合与弦态 / Couplings and strings.** [couplings.py](couplings.py) 用表 29 与 SLD 电子结果作反演。`width_e,width_mu,product_sqrt` 用 MeV，`H` 用 nb。四个手性强度由宽度和不对称度定义。[joint_spin.py](joint_spin.py) 把实验量级带入另一项理想单共振设计，使用[共振产生公式 (51.1)](https://pdg.lbl.gov/2021/reviews/rpp2021-rev-cross-section-formulae.pdf#page=1)。`n_precision` 用一阶误差传播，`n_spin` 用保守的有界变量偏差上界。前者假设已知正确自旋，两列共享事件。它们并不等于一次真实实验的总成本。

The pole inversion uses Table 29 and the SLD electron result. `width_e,width_mu,product_sqrt` are in MeV and `H` in nb. Chiral magnitudes are defined by widths and asymmetries. The separate synthetic spin design uses the [peak formula (51.1)](https://pdg.lbl.gov/2021/reviews/rpp2021-rev-cross-section-formulae.pdf#page=1). `n_precision` is local error propagation on the correct branch. `n_spin` is a conservative sufficient count for spin at this benchmark. The same events serve both purposes. Neither includes the full experimental cost.

[returning.py](returning.py) 沿用[第五篇的弦态](../string-resonances/README.md)。`n_10pct` 是按全角预期总数计的局部信息尺度，假定已知曝光量、独立泊松分格、无背景。`n_equal_5sd` 只把信号与样本均值标准误差之比设成 5，没有做发现检验。

The [level-six example](../string-resonances/README.en.md) is synthetic. `n_10pct` uses expected full-range counts at known exposure, independent Poisson bins and zero background. `n_equal_5sd` merely sets the signal to five standard errors of a sample mean. It is not a discovery test.

## 5 · 制图与打包 / Figures and release files

```sh
python -m pip install -r requirements-build.txt
python figures.py
python build.py
```

[figures.py](figures.py) 用 Matplotlib 生成 17 对中英文图，每幅都有 PNG 和文字转路径的 SVG。[build.py](build.py) 用 Typst 编译两个 PDF，更新 [explore.html](explore.html) 内嵌数据并生成 [experiment.zip](experiment.zip)。只更新一部分可用 `--only papers` 或 `--only offline`。解压后直接打开 HTML。初始选择中文，右上角可切换英语。模拟抽样的初始种子为 17，重置后可重复。

The build creates 17 figures in each language, each in PNG and outlined SVG, both PDFs and a self-contained HTML page in a ZIP. Use `--only papers` or `--only offline` for a partial rebuild. Unzip, open the HTML file and select English. Reset restores the illustrative draw seed 17.

本机排版使用 Hiragino Sans GB、Songti SC、Arial、Menlo 以及 Typst 自带的西文与数学字体。其他机器可设置 `NOTES_CJK_SANS`、`NOTES_CJK_SERIF`、`NOTES_LATIN_SANS`、`NOTES_MONO` 为已安装字体的家族名。换字体可能改变分页。数值复算不依赖字体。

The reference build uses Hiragino Sans GB, Songti SC, Arial, Menlo and bundled Typst fonts. Set `NOTES_CJK_SANS`, `NOTES_CJK_SERIF`, `NOTES_LATIN_SANS` and `NOTES_MONO` to installed family names when rebuilding elsewhere. Different fonts can change pagination. Numerical checks need no fonts.
