# 数据与复算 · Data and reproduction

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English PDF](paper-en.pdf) · [离线实验 / Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/common-dynamics/experiment.zip)

两版手稿的节号相同。第 52–54 节给一个比特的推导，页码比节号大一。下文按计算路径列出全部 8 张本篇输入表和 85 张结果表。原始论文、实验公布的汇总数字、本文的响应模型和假想新实验分开处理。

Both editions share section numbers. Add one for the PDF page. Start with §§52–54 for the one-bit argument. This index covers all eight local input tables and 85 output tables. Published summaries, the response model and proposed experiments play separate roles.

## 最短复算路径 · Quick start

在完整仓库根目录运行。第一条 Python 命令只用标准库，复核后向格、两条带、二项判别、光子投影、偏差预算、一比特、泊松计数和自旋 1 的份额。它读取已保存的权重和界。完整程序还需要同级目录 [scattering-information](../scattering-information/)。

Start in the repository root. The first Python command uses only the standard library. It checks eight pieces of arithmetic from stored measurements, weights and bounds. The full run needs Part VI alongside this directory.

```sh
cd common-dynamics
python3 quick.py

python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python reproduce.py --check
```

- [reproduce.py](reproduce.py) 默认在临时目录生成全部表格并比较。`--write` 会改写 `data/*.csv`。请保持 Python 断言开启。运行数值计算无需联网。<br>
  The default builds and checks the tables in temporary storage. `--write` replaces the output CSVs. Keep Python assertions enabled. No network is needed after installation.
- [audit.py](audit.py) 单独运行 `python audit.py` 可做 33 项数值比较，另有直接断言。例子包括用另一套积分算角度变换、扫描协方差白化、二项尾概率、拟合曲率及正向代入达到下界的振幅。<br>
  Run `python audit.py` for 33 numerical comparisons plus direct assertions, including a separate lab-angle integral, covariance whitening, binomial tails, fit curvature and forward evaluation of a minimising amplitude.
- [certificate.py](certificate.py) 可用 `python certificate.py` 单独核对七套排除界。它读取保存的权重，不调用求权重的优化器、原响应矩阵、原阶梯积分器或原覆盖程序。按二分树重建每块的准确端点，检查没有缺口或重叠，再用另一种配方计算下界。七套共 5450 个矩形。两种实现共用原始输入、OPAL 协方差及初态辐射求积。<br>
  Run `python certificate.py` to check all seven covers from frozen weights. A separate implementation recovers exact dyadic endpoints, checks every branch for gaps and overlap, rebuilds the angular weights and recomputes the bounds. It shares the inputs, OPAL covariance and ISR nodes, with no use of the search, original transfer matrices, step integrator or cover routines. There are 5,450 boxes in total.
- 测试用 CPython 3.13.5。版本见 [requirements.txt](requirements.txt) 与 [requirements-build.txt](requirements-build.txt)。表格一般保留 13 位有效数字。逐字段先比较文本，非线性拟合相关表的数值相对、绝对容差为 $3\times10^{-5}$ 和 $2\times10^{-6}$，其他表为 $3\times10^{-8}$ 和 $10^{-8}$。专门验算另有更严格门槛。<br>
  Tested with CPython 3.13.5 and the pinned packages above. Most tables use 13 significant figures. Text is compared first. Relative and absolute tolerances are $3\times10^{-5}$ and $2\times10^{-6}$ for fit-dependent tables, $3\times10^{-8}$ and $10^{-8}$ elsewhere. Dedicated checks use separate tolerances.

## 回到原文 · Source audit

[提取程序 / Source extractor](sources.py) 记录六份论文 PDF 的 SHA-256、页号、图形路径和筛选条件。`--fetch` 用 curl 把公开文献放在临时目录。也可用 `--local` 指定本地副本。两者任选其一，默认与仓库输入逐字节比较。只有明确加 `--write` 才会改写输入。若档案版本变动，请先核对版次、表和图，别直接跳过哈希。

The extractor records the SHA-256 hashes, source pages and vector paths for six public PDFs. Use either `--fetch` for temporary downloads via curl or `--local` for an existing directory. It checks the input CSVs byte for byte unless `--write` is explicitly added. Inspect a changed source edition before accepting a new hash.

```sh
python -m pip install -r requirements-build.txt
python sources.py --fetch
# Or with the six files named below
python sources.py --local /path/to/pdfs
```

### 本篇直接提取 · Extracted in this part

| 本地 PDF 与一手来源 / File and primary source | 输入 / Inputs | 取数与单位 / Extraction and units |
| --- | --- | --- |
| `comb.pdf` · [LEP 3.1](https://arxiv.org/pdf/1302.3415#page=40), [3.4](https://arxiv.org/pdf/1302.3415#page=44), [3.7–3.8](https://arxiv.org/pdf/1302.3415#page=48) | [lep](inputs/lep.csv) · [lower](inputs/lower.csv) | 八个高能点共 80 格。`y,sd,zfitter` 都按每单位余弦的 pb 列出。四个低能点仅作留出检验。 / 80 differential bins in pb per unit cosine. Four lower energies supply held-out totals in pb and dimensionless forward–backward asymmetries. |
| `slea.pdf` · [SLD, Fig. 1](https://arxiv.org/pdf/hep-ex/9704012#page=8) · `slm.pdf` · [SLD, Fig. 1](https://arxiv.org/pdf/hep-ex/0010015#page=13) | [polar](inputs/polar.csv) · [ticks](inputs/ticks.csv) | 左右束流分开，从矢量图读出 28 和 36 个点。坐标轴标定和误差棒均保留。 / Vector marker centres and error-bar ends for the two beam signs, with tick calibration for both panels. |
| 以上两篇及 `sle.pdf` · [SLD energy](https://arxiv.org/pdf/hep-ex/0004026#page=4) | [beams](inputs/beams.csv) | 碰撞能量、偏振及误差、入选总数、效率和背景。数字按文中抄录，程序检查关键原文。 / Nominal collision energy, polarisation and error, sample totals, efficiencies and background fractions. Transcribed constants with source checks. |
| `lep0609.pdf` · [ALEPH, Tables 1, 6 and 8](https://arxiv.org/pdf/hep-ex/0609051#page=23) | [aleph](inputs/aleph.csv) · [aleph_total](inputs/aleph_total.csv) | 70 格，两条径迹都要求余弦绝对值小于 0.95。独立总率仅核对。 / 70 bins with both tracks inside 0.95 in absolute cosine. Totals cross-check the bin integration. |
| `delphi.pdf` · [DELPHI, Tables 9–11 and Eq. 9](https://arxiv.org/pdf/hep-ex/0512012#page=28) | [delphi](inputs/delphi.csv) | 80 格，余弦到 0.97。保留负中心值。误差取括号内的预期统计项与系统项平方和开根。 / 80 bins out to 0.97. Retain negative values. Combine expected statistical errors in parentheses and systematics in quadrature. |

**读图细节。** `path` 为 PyMuPDF 的路径序号，从零起。`y_pt,top_pt,bottom_pt` 以 PDF 点计，原点在上方。`events` 由刻度线拟合的比例换算。`z_drawn` 保留作图位移，物理边界用 `low,high`。早期逐点取整为 2603，晚期图点合计约 12959 而论文入选数为 11431。晚期图 1 说明外角点有额外效率修正。每点误差另按平方和加入早期 0.15 或晚期 0.7 个纵轴单位的读图余量。每期只拟合一个共同正比例，左右束流的相对曝光视为已知。释放它会明显改变耦合推断。

**Reading the plots.** `path` is a zero-based PyMuPDF drawing index. PDF points are measured from above. `events` uses the fitted tick scale. `z_drawn` retains the graphical offset, and `low,high` give the physical bin. The early rounded sum is 2,603. The later ordinates sum to about 12,959 against 11,431 selected events. The later caption documents efficiency corrections in the outer bins. Add reading allowances of 0.15 or 0.7 ordinate units in quadrature. Each period gets one positive scale shared by the beam settings. Releasing their relative exposure changes the coupling inference.

### 承接第六篇 · Inputs from Part VI

- [OPAL Z 峰表 10](https://arxiv.org/pdf/hep-ex/0012018#page=69)与表 13–16、19 → [扫描输入](../scattering-information/inputs/scan.csv)、[协方差](../scattering-information/data/scan_cov.csv)和[辐射及系统项](../scattering-information/lineshape.py)。使用 1991–95 年 18 行，单位 nb。协方差固定在上篇迭代解处，不再加入上篇拟合参数作观测。<br>
  The 18 OPAL scan rows from 1991–95 are in nb. The fixed covariance carries statistical, beam energy, spread, luminosity and selection terms. We never add the previous parameter estimates as new measurements.
- [OPAL 高能表 8](https://arxiv.org/pdf/hep-ex/0309053#page=46)及[表 11](https://arxiv.org/pdf/hep-ex/0309053#page=49) → [角格](../scattering-information/inputs/angles.csv)和[能量](../scattering-information/inputs/high.csv)。单实验替换用上下统计误差均值，再加系统与亮度项。<br>
  For the separate OPAL high-energy replacement, average asymmetric statistical errors and combine with systematic and luminosity contributions in quadrature.
- [概率混合权重](../scattering-information/data/witnesses.csv) · [叠加系数](../scattering-information/data/coherent_root.csv) · [共同十格目标](../scattering-information/data/interference.csv) · [第六篇计算说明](../scattering-information/DATA.md)。<br>
  The original pair uses the index-zero rational mixture, the contraction-bounded coherent coefficients and the common ten-bin target. The original OPAL mean energy was 188.635 GeV. This study’s combined LEP mean is 188.6 GeV.

## 观测约定 · Reading the numbers

[study.py](study.py) 读输入并统一单位。[response.py](response.py) 把硬散射角变到实验室角或推力轴角，再叠加模糊、方向误判和背景。散射角格的截面乘实际格宽，单位 pb。扫描用 nb，能量、质量与宽度用 GeV，复极点坐标用 GeV²。表中 `row,bin,index` 通常从 1 开始。硬散射角形状、实验室角读数和推力轴读数不可混用。

[study.py](study.py) standardises units. [response.py](response.py) maps hard angles into lab or thrust bins, with optional smearing, charge flips and backgrounds. Cross sections in angular output tables are integrated in pb. Scan values are in nb. Energies, masses and widths are in GeV, pole coordinates in GeV². Row, bin and index fields usually start at one. Keep hard, laboratory and thrust angles distinct.

- 手稿第 10–12 节固定有效光子，采用无质量轻子和简化的共线初态辐射。核见 [Liu 等式 3、4](https://arxiv.org/pdf/2405.09432#page=5)。OPAL 峰区损失分数小于 0.99，LEP 高能小于 0.2775，SLD 用 70 GeV 门槛近似。默认 14 阶辐射求积、5 点能散和 9 点角模糊求积。<br>
  Sections 10–12 fix the effective photon and use massless leptons with a reduced collinear ISR model. Use the kernel in the linked equations, loss cuts 0.99 and 0.2775 for OPAL and LEP, and an approximate 70 GeV SLD threshold. Default orders are 14 for ISR, 5 for beam spread and 9 for angular smearing when active.
- 标称 LEP 表已校正，不追加模糊或判反。SLD 取 50 MeV 能散、余弦宽度 0.005、误判率 0.25%、背景 0.4% 或 0.2%。这些是本文缩减模型的设定，其中背景比例取自实验。<br>
  Nominal LEP values receive no additional smearing or flips after correction. SLD uses 50 MeV spread, cosine width 0.005, flip probability 0.25% and 0.4% or 0.2% flat background. Background fractions come from the experiments. The rest are approximations.
- [LEP 第 41 页](https://arxiv.org/pdf/1302.3415#page=41)讨论共同信号定义的修正，[第 48 页](https://arxiv.org/pdf/1302.3415#page=48)讨论格间相关。取相关绝对值上限 0.02 是本文检验条件。没有重建实验组的联合似然、完整响应矩阵或全套辐射修正。<br>
  The linked pages discuss corrections to a common signal definition and bin correlations. The absolute correlation cap of 0.02 is our test condition. The full experimental likelihood, detector matrix and radiative corrections have not been reconstructed. Single-experiment replacements overlap the combination and are kept separate.

## 结果表地图 · Output tables

表内英文缩写与手稿符号一致。若只想核对“是”，先读 `one` 的前两行、`flag` 的常数和 `flag_reply` 的回答。下列都是本篇计算产生的表，含原始读数的列由输入复制或换算。

Names follow the paper. To check the yes, begin with the first two rows of `one`, the constants in `flag` and the outcome in `flag_reply`. All tables here are generated. Observation columns are copies or unit conversions of the source data.

### §§4–9, 49 · 旧配方和 27 次判别 / Old recipes and 27-event test

[continuation.py](continuation.py) 先复原上篇十格，再用同一能量规律接续。另一路只比较折叠后固定的角形状。二项实验要求每个入选事件独立同分布，且使用同一确定标记。统计决定可在分界点随机化。

The old ten bins are restored before imposing a common energy dependence. The folded comparison needs only fixed shapes. It assumes independent, identically distributed selected events with the same deterministic bit for each. The decision may randomise at the boundary.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [twins](data/twins.csv) [continuation](data/continuation.csv) | 两个归一化角密度的勒让德系数与接续振幅。`r` 在接续表是通道振幅。 / Legendre coefficients and continuation amplitudes. Here `r` denotes a channel amplitude. |
| [fixed](data/fixed.csv) [fixed_scan](data/fixed_scan.csv) [fixed_bins](data/fixed_bins.csv) | 旧模型接续的总览、峰区与逐格预报。 / Costs, scan and individual predictions of the specified continuations. |
| [folded](data/folded.csv) [central](data/central.csv) [old_split](data/old_split.csv) | 七格折叠、两带比例、第八格旧分法的误差敏感性。 / Folded seven-band shapes, two-band fractions and the old split under smearing. |
| [bit_grid](data/bit_grid.csv) [bit_bounds](data/bit_bounds.csv) | 97×97 界计算的抽稀网格和连续上、下界。数字均为两带**之外**的概率。 / Subsample of the 97×97 grid and continuous bounds on probability **outside** the two bands. |
| [bit_masks](data/bit_masks.csv) [bit_search](data/bit_search.csv) [bit_cost](data/bit_cost.csv) | 126 个有方向的二分标记，分别算理想和不利角点。`m1011011` 为带外，带外至少 24 等于带内至多 3。 / Two cases for 126 oriented masks. At least 24 outside equals at most 3 inside for 27 events. |

连续设计容许纵向反冲速度绝对值至多 0.28、余弦高斯宽度至多 0.02、相对效率变化至多 2%、任意背景占入选数至多 1%。按每个假设分别取不利情形。角度无关的反冲和宽度可混合。全表的九种响应是另一组条件。

The continuous design allows boost magnitude up to 0.28, cosine smearing up to 0.02, relative efficiency deformation up to 2% and up to 1% arbitrary selected background. Take adverse cases separately under each hypothesis. Angle-independent mixtures of recoil and widths are allowed. The nine responses in the joint analysis form a different uncertainty family.

### §§10–16 · 一套动力学 / One common dynamics model

[fit.py](fit.py) 对实数、可分解为两顶点的耦合做最小二乘拟合。每次联合使用一份高能表。这里的最优值是多个起点里找到的最好值。第 28 节覆盖任意高阶波的计算不依赖这项搜索达到全局最优。

Least squares uses real factorised residues and one high-energy table per fit. The search reports the best result found. The all-wave bound in §28 is independent of this numerical optimality.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [fit](data/fit.csv) [covariance](data/covariance.csv) | 主拟合与 25 种变化，五个物理参数的局部协方差。 / Baseline and 25 variations, local covariance of five parameters after profiling the scales. |
| [scan](data/scan.csv) [angular](data/angular.csv) [holdout](data/holdout.csv) | 峰区残差，单支自旋 1、2 的角格，以及留出的四个能量。扫描表 `sd` 只列统计项。 / Scan residuals, angular fits for spins 1 and 2, and four held-out energies. Scan `sd` is statistical only. |
| [starts](data/starts.csv) [spins](data/spins.csv) | 自旋 1 到 12，允许的八种实符号和附加起点。 / Spins 1–12, eight factorised sign patterns and extra starts. |
| [profile](data/profile.csv) [exchange](data/exchange.csv) | 固定电子手征不对称重拟合，互换电子与 μ 子耦合的检验。 / Fits at fixed electron asymmetry and a coupling-swap diagnostic. |

### §§17–24, 36 · 中央区双解 / Two solutions in the centre

[blind.py](blind.py) 负责复向量解、中央区构造及有限分波截断。[intervals.py](intervals.py) 用区间泰勒展开核对理想角度临界值。参数以 `DECIMALS` 为准。精确重合只针对规定的硬散射区域及无偏振全角总率。

The benchmark, higher-wave completion and finite truncations use the decimals specified in `blind.py`. Interval Taylor enclosures check the ideal aperture bracket. Exact agreement refers to the stated hard-angle region and full unpolarised rates.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [complex_fit](data/complex_fit.csv) [direction](data/direction.csv) | 复顶点拟合、锁定小数及各通道方向。`sign` 表示同手征或异手征。 / Complex fits, locked decimals and per-channel directions. `sign` distinguishes equal and opposite chiralities. |
| [threshold](data/threshold.csv) [enclosure](data/enclosure.csv) | 最小强度上下界、余量及两个临界端点的区间核对。 / Feasibility brackets, spare power and interval checks on both sides of the transition. |
| [cap_curve](data/cap_curve.csv) [aperture_bins](data/aperture_bins.csv) [aperture_fits](data/aperture_fits.csv) | 5305 个硬角密度点、经过仪器的两种预报与数据、分块代价。 / 5,305 hard-angle points, folded predictions versus data and block costs. |
| [partial_waves](data/partial_waves.csv) [truncation](data/truncation.csv) | 1–128 阶复系数及从 2 开始的有限截断。 / Complex coefficients up to 128 and finite expansions starting at 2. |
| [outer](data/outer.csv) [restricted](data/restricted.csv) [restricted_cost](data/restricted_cost.csv) | 两端对比、ALEPH 和 DELPHI 单实验替换。 / Outer-bin contrasts and separate ALEPH and DELPHI replacements. |

### §§25–35 · 所有高阶波 / Exclusion over all higher waves

[shared.py](shared.py) 在参考谱上提议权重，逐一处理离散求积的所有反推边界，配平方得到下界。[envelope.py](envelope.py) 把质量和宽度区间切成可复核的小块。[addition.py](addition.py) 比较 16 个候选格并固定前后判据。[instrument.py](instrument.py) 固定同一组权重，更换响应。

The search proposes weights using templates. The bound completes the square on all actual jumps of the quadrature. The pole cover subdivides the parameter range. The restoration study ranks 16 possible bins. The hardware study freezes the chosen weights across responses.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [restore](data/restore.csv) [one](data/one.csv) [fewer](data/fewer.csv) | 各补一格、138 加 1、删去偏振后按另一规则做 82 加 1。 / Restore one bin at a time, 138 plus one, and a redesigned 82 plus one without SLD. |
| [common](data/common.csv) [linear](data/linear.csv) [scan_weights](data/scan_weights.csv) [mesh](data/mesh.csv) | 固定极点的差距，角格和扫描系数，提议网格加密。`one_more` 对应主问题。 / Fixed-pole gaps, signed angular and scan weights, and design mesh refinement. Use `one_more` for the main result. |
| [corners](data/corners.csv) [outside](data/outside.csv) | 逆曝光量矩形的角点及矩形外约束。 / Inverse-exposure corners and checks outside their box. |
| [cover](data/cover.csv) [cover_stats](data/cover_stats.csv) [one_cover](data/one_cover.csv) [fewer_cover](data/fewer_cover.csv) | 全表 1314 块、补格 510 块和无偏振 161 块。 / Full 1,314, restored 510 and unpolarised 161 boxes. |
| [one_stress](data/one_stress.csv) [hardware](data/hardware.csv) [hardware_cover](data/hardware_cover.csv) [bias](data/bias.csv) | 前者逐次重新设计。其余固定权重，九种响应共同凸组合的 372 块覆盖和偏差余量。 / First table redesigns each time. The others freeze weights for nine responses, 372 boxes for their common convex hull, and shift allowances. |
| [gaussian](data/gaussian.csv) | 固定误差与权重的假想高斯校准。 / Conditional Gaussian union bounds for fixed weights and errors. |

两项门槛都要过。OPAL 白化残差长度至多 8。另取各单点、两期总数、扫描投影的标准化残差绝对值与三个指定投影的合成长度的最大值 $T$，要求至多 4。真实误差尺度、权重设计和选题都用到了已公开资料。`gap_min`、`bound`、`T` 与全局卡方的含义不同，不能引用为发现显著性。覆盖在正权离散求积下成立，使用双精度和 0.001 余量。第 22 节的区间核查只用于理想视野边界。

Both requirements apply. The OPAL whitened norm must be at most 8. The maximum $T$ of individual standardised angular residuals, two sums, the scan projection and the length of the specified three-component projection must be at most 4. The study used already public information for error scales and design. `gap_min`, `bound` and `T` differ from the global chi-square and carry no discovery significance. Covers use positive discrete quadrature and double precision with a 0.001 guard. The interval calculation in §22 concerns only the ideal aperture.

### §§37–40, 50 · 光子标定与压缩 / Calibrated photon and compression

[weights.py](weights.py) 放开共同极点，仍要求每个硬能量都没有光子以外的自旋 1。先跨能量加权合并，再穷举十格的 115975 种无标号划分。只有放宽到合并后的两个投影时，椭球条件才是充要的。

The energy law is freed but the additional spin 1 projection must vanish at every hard energy. Pool energies and enumerate 115,975 unlabelled partitions of ten bins. Ellipsoid feasibility is sufficient only for the relaxed two-projection problem.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [filter](data/filter.csv) [photon_summary](data/photon_summary.csv) [energies](data/energies.csv) | 十权重、加权读数与逐能量贡献。 / Ten filter weights, pooled reading and contributions by energy. |
| [groups](data/groups.csv) [designs](data/designs.csv) [masks](data/masks.csv) | 各组数的汇总、达到的权重、三组以内与相邻合并细目。`b` 后相同数字表示同组。 / Summaries, retained weights and details through three groups or for adjacent groups. Repeated digits after `b` share a group. |
| [stress](data/stress.csv) [tolerance](data/tolerance.csv) [thinning](data/thinning.csv) | 误差模型变化、补足缺口所需变化、随机抽稀后单计数器的代价。 / Error variations, changes needed to erase the gap and a separate random-thinning design. |

### §§41–48, 51 · 偏振与相位 / Spin observables and phase

[analyzers.py](analyzers.py) 研究假想的横向偏振和末态螺旋度分析。[phase.py](phase.py) 构造等强度转相。下面的偏振计划和相位路径都是计算输出。

The transverse and outgoing polarisation designs are hypothetical. The phase construction changes partial waves while preserving local bilinears. These are calculated outcomes.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [azimuth](data/azimuth.csv) [azimuth_cuts](data/azimuth_cuts.csv) | 两束横偏振的方位角标记、不同角区及有效事例数。 / Two-beam transverse azimuth mark, angular cuts and event requirements. |
| [helicity_limits](data/helicity_limits.csv) [tag_curve](data/tag_curve.csv) [tag_budget](data/tag_budget.csv) | 初末态标签的界和代价，含正 μ 子衰变几率。`efficiency` 是不确定度幅度。 / Helicity bounds and tag budgets with positive-muon decay losses. `efficiency` is the allowed deformation. |
| [contraction](data/contraction.csv) [phase_spectrum](data/phase_spectrum.csv) [phase_path](data/phase_path.csv) | 三次相位定根、极点留数的分波、实能量的相位开关与自旋 1 份额。 / Cubic root certificate, pole-residue spectrum and real-energy phase path. |

### §§52–54 · 一个比特 / One binary reply

[message.py](message.py) 把最后一格替换为表列理论值 0.1064 pb，固定设计误差 0.016 pb。用额外的 1099 块覆盖求界。最后才代入该格的实验读数。第 54 节另用 0.176 pb 和 0.1124 pb 两个保守端点设计独立实验。

The reply calculation substitutes the tabulated 0.1064 pb template and holds the design error at 0.016 pb. Another 1,099 boxes bound the result before consulting the measured value. The separate counter design uses conservative endpoints of 0.176 and 0.1124 pb.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [flag](data/flag.csv) [flag_cover](data/flag_cover.csv) [flag_vector](data/flag_vector.csv) | 一比特不等式、参考值覆盖、向量解九种响应。 / One-bit constants, cover with redacted data and nine vector predictions. |
| [flag_curve](data/flag_curve.csv) [flag_reply](data/flag_reply.csv) | 误差与回答区域、真实回答。仅在误差不超过 0.017 pb 时使用蓝区。 / Error versus decision boundaries and the observed answer. Apply the yes wedge only through 0.017 pb. |
| [count_design](data/count_design.csv) [count_steps](data/count_steps.csv) [count_reply](data/count_reply.csv) | 标定与额外背景敏感性，确定下尾规则的前 40 个门槛，假想计数器的大小与功效。 / Calibration and extra background, the first 40 lower-tail cutoffs, and size and power for a hypothetical counter. |

### §§55–58 · 共振里还剩多少自旋 1 / How much spin 1 remains in the pole?

[fraction.py](fraction.py) 与 [envelope.py](envelope.py) 放开自旋 1 等于零的条件。固定低比例上限，允许扫描和偏振总率都出现干涉。留数的四通道展开使用单位范数的 $\phi_{Jc}$。令 $C_{cJ}$ 为复系数，份额为 $\sum_c |C_{c1}|^2 / \sum_{c,J}|C_{cJ}|^2$。在 139 行的计算中使用完整格值与误差。162 行的投影改用 `baseline` 权重。

Cap the spin 1 component instead of setting it to zero. Keep interference in the scan and polarised totals. With unit-norm partial waves the share is the sum of squared coefficient magnitudes at $J=1$ divided by the sum over all $J$. The 139-row calculation uses the value and uncertainty. The 162-row projection uses `baseline` weights.

| 表 / Tables | 内容 / Contents |
| --- | --- |
| [share_vector](data/share_vector.csv) [share_bounds](data/share_bounds.csv) | 中央向量模型的复核、可排除份额与最弱界。 / Tests of the core vector, excluded shares and weakest bounds. |
| [share_weights](data/share_weights.csv) [share_139](data/share_139.csv) [share_162](data/share_162.csv) | 九套响应下配平方的通道常数，1159 与 835 块含干涉的覆盖。 / Channel constants for nine detectors and the covers with interference, 1,159 and 835 boxes. |
| [witness](data/witness.csv) [witness_waves](data/witness_waves.csv) [witness_bins](data/witness_bins.csv) | 三个非零小份额例子的判据、全部复系数和独立积分。`white` 为白化后的 18 个扫描坐标。 / Checks, complex coefficients and independent integrations for three small nonzero shares. `white` denotes the 18 whitened scan coordinates. |

[witness.py](witness.py) 用十位小数保存搜索所得系数或顶点因子，以及两个曝光量的自然对数。通道顺序为 LL、LR、RL、RR，首字母指电子，次字母指负 μ 子。`four_162` 单独保存电子和 μ 子的两个手征因子，每支波取外积。对每个例子固定 $M=91.18$ GeV、$G=2.475$ GeV，标称响应，无额外偏移。先通过勒让德展开求值，再用雅可比多项式的二项式公式将复振幅写成普通多项式，从反推格边界直接计算原函数差。两条路径共用原始数据、辐射求积和扫描协方差。程序比较全部 162 行，包括针对 139 行构造的例子未参加搜索的行。

The frozen examples use ten-decimal coefficients or vertex factors and the natural logs of two exposures. The channel order is LL, LR, RL, RR, electron then negative muon. For `four_162` take an outer product of the two chiral vertex vectors for each wave. Use $M=91.18$ GeV, $G=2.475$ GeV, nominal response and zero added shifts. One calculation uses a Legendre expansion. The other expands the Jacobi polynomial as a binomial sum and integrates ordinary polynomials between inverse bin edges. They share inputs, ISR quadrature and scan covariance. The script compares all 162 predictions, including unused rows of the 139-row design.

`python witness.py --search` 另做一次局部搜索。用 L-BFGS-B 最小化自旋 1 份额加超限量平方的加权和。惩罚系数依次取 0.002、0.03、1、30。搜索目标取扫描长度 7.8、$T$ 为 3.92（外积分解用 3.85）、总残差长度为 $\sqrt{154}$ 或 $\sqrt{184}$，只用来寻找例子。目标和起点在看过数据后选择。局部优化器可能找到不同系数，正式验算直接读固定例子。它们给出最低可行份额的上界，不证明最优，也未比较模型证据。

The optional command reruns a local L-BFGS-B search. It minimises the share plus squared positive exceedances with penalties 0.002, 0.03, 1 and 30. Search targets are 7.8 for the scan norm, 3.92 for $T$ (3.85 for products), and $\sqrt{154}$ or $\sqrt{184}$ for the residual norm. Targets and starts were chosen after inspection. Different local optima are possible. Verification uses the frozen examples directly. They upper-bound the smallest compatible share without establishing optimality or a model preference.

## 重建图文 · Rebuild the publication

```sh
python -m pip install -r requirements-build.txt
python figures.py
python build.py
```

[figures.py](figures.py) 从计算表生成 19 幅双语图的 PNG 与 SVG，SVG 字体转为轮廓。[paper.typ](paper.typ) 是共用双语源文件。[build.py](build.py) 重建两版 PDF 及单文件离线页 [explore.html](explore.html)，并将该页单独打包为 `experiment.zip`。可只选 `--only offline` 或 `--only papers`。离线页内嵌数据，切换语言或调整读数无需联网。

The figure script builds 19 charts in both languages, as PNG and outlined SVG. The shared Typst source builds both PDFs. The build script refreshes embedded data in the standalone HTML and packages that page alone in `experiment.zip`. Pass `--only offline` or `--only papers` for a partial build. The lab runs offline.

默认中文字体为冬青黑体简体和宋体，西文标题及等宽体为 Arial 和 Menlo。其他平台可按已安装的字体族设置 `NOTES_CJK_SANS`、`NOTES_CJK_SERIF`、`NOTES_LATIN_SANS`、`NOTES_MONO`。换字体后应重新检查分页。计算不依赖这些字体。

The released build uses Hiragino Sans GB, Songti SC, Arial and Menlo. Override the four family names with the environment variables above. Recheck pagination after changing fonts. Numerical reproduction has no font dependencies.

原始方法、统计依据及物理文献见两版手稿第 61–64 节。本文是研究随笔，未经同行评议。 / Primary references appear in §§61–64 of both editions. This is an unreviewed research note.
