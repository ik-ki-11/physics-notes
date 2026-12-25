# 数据与复算 · Data and reproduction

[中文导读](README.md) · [English guide](README.en.md) · [中文 PDF](paper-zh.pdf) · [English PDF](paper-en.pdf) · [来源与致谢 · Credits](CREDITS.md)

数值脚本在本目录运行，默认分析随文输入。主流程不连接网络。合成实验与巡天产品分开存放、分别计分。CSV 使用 UTF-8，九位地图编号要按字符串读，不能丢开头的零。

Run the commands in this directory. Numerical checks use local files and require no network after dependency installation. Synthetic records and survey products have separate analyses. Read nine-digit matching labels as **strings** to preserve leading zeroes. CSV files use UTF-8.

## 三条路线 · Three ways in

**1. 几分钟内翻看结果 · Quick reader’s checks**

```sh
python3 -S quick.py
```

[quick.py](quick.py) 只用标准库。直接从读数解九元方程，以三角多项式二分求转角，预报 480 个数。它也核对 720 个公开区间的间隔，重算两轮成绩、公共模比值、相关系数上下界的相等性、两段理想谱及实测三角形的加权值。它不重新生成区间证明或拟合。

The independent standard-library route solves the recurrence by pivoted elimination and finds the turn by bisection. It checks the withheld continuation, published enclosures and scores, a common-mode sum, the equality of the two correlation bounds, an ideal two-band calculation, and triangle-weight cancellations. It does not regenerate the interval proofs or survey fits.

**2. 自己当观察者 · Run the observers**

The release used CPython 3.13.5. A separate environment avoids changing an existing scientific installation. 创建独立环境后安装 [数值依赖](requirements.txt)。下列激活命令适用于 macOS 和 Linux。

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python listener.py inputs/first.csv
python rain.py inputs/rain.csv
python third_reader.py inputs/only_two.csv.gz
```

| 程序 · Observer | 输入 · Visible input | 预期结果 · Expected |
| --- | --- | --- |
| [listener.py](listener.py) | 连续 21 帧，三站有符号读数。21 free frames, three signed channels | `071384625`, 11.421186° |
| [rain.py](rain.py) | 三站高斯驱动记录。Three-port Gaussian record | `012378645`, 11.371619°, 0.968806 |
| [third_reader.py](third_reader.py) | 两站偏斜驱动记录。Two-port skew record | `012348675` over `012375648`, 11.449449°, 0.970883 |

第三个命令直接输出弧度。读数文件第一行是表头，此后连续帧号从 0 起，后面两列或三列是站点读数。每个观察程序只读传入的记录，不导入生成器、答案表或后续记录。它们预先知道装置族、传感矩阵和搜索范围。脚本意义上的盲测没有预注册或独立第三方封存。

The third command reports radians. Input is a header followed by consecutive zero-based ticks and two or three signed columns. None of the three observer programs imports the generator or reads answer tables or the future. They know the device family, sensor convention and search ranges. “Blind” describes that software boundary. This was an exploratory analysis without preregistration or independent custody of the data.

**3. 重算 · Reproduce**

```sh
python reproduce.py --check
python reproduce.py --check --full --workers 3
```

- [reproduce.py](reproduce.py) 默认在临时目录重算主要结果并比较。快速路径复用已发布的子式因子、两站区间和两轮评分，略过耗时的模拟与整表证明。`--full` 从头重算全部 63 张表和 6 份合成输入，包含 720 张图的有理区间和全部盲测。保留 Python 断言。机器较小时可用 `--workers 1`。
- Core mode reuses the released minor factors, ratio enclosures and both two-port score tables, reporting which long passes it skips. Full mode generates all 63 tables and six synthetic inputs in a temporary directory. Assertions must be enabled. Allow several minutes for full mode. Exact certificates are compared literally. Text tables generally use 13 significant digits. Numerical solvers, platform libraries and rounding can affect the last digits.
- `python reproduce.py --write --workers 3` performs the full passes and replaces the local synthetic inputs and tables after calculation. It does not download observational data. 这个命令会覆盖生成结果，建议在干净副本里使用。[store.py](store.py) 控制表格输出。
- The [offline lab](experiment.zip) is self-contained. Only its first two panels display precomputed map fits. It calculates nearest ratios and totals, shows varied-parameter scores, evaluates precision and duration bounds, plots angular curves, reads survey fits, and recombines triangle estimates. 离线页面从已完成的实验回放数据，滑条改变观察者可见的前缀或模型设置，不向模拟宇宙施加干预。

## 原始资料核对 · Optional source audit

These commands are independent of the main run. The first two download public numerical products into a cache if absent. Choose any cache path outside this folder. Only the measurement files are parsed. The third reruns CAMB locally.

```sh
python survey_input.py --cache ../quiet-sky-cache/power
python tri_input.py --archive ../quiet-sky-cache/bispectra.tar.gz
python -m pip install -r requirements-shape.txt
OMP_NUM_THREADS=1 python spectrum.py
```

[功率谱读取程序](survey_input.py) 用 `curl` 获取 16 份文件，逐个核对 SHA-256，重算格点与响应矩阵。[双谱读取程序](tri_input.py) 从固定版本压缩包流式读取 8,196 份文本，不运行下载的代码。按相对路径排序，每行由文件 SHA-256、两个空格、相对 `bk/data/` 的文件名和换行构成，按天区再求一次 SHA-256。[参考谱程序](spectrum.py) 使用 [可选环境](requirements-shape.txt)，以相对容差 $3\times10^{-5}$ 核对表格。

Power products are verified by file digest before rebinning. Bispectrum source checks use a per-region digest over sorted lines of the form `file_sha256  relative_path` plus LF, relative to `bk/data/`. The [pinned archive](https://github.com/oliverphilcox/Spectra-Without-Windows/tree/f42142b0c36bddc96ae270457016451e0429c0d4/bk/data) is read as streams without executing its code. The CAMB check compares the numerical template and settings at relative tolerance $3\times10^{-5}$. Details and citations are in [CREDITS.md](CREDITS.md).

## 重建图文 · Rebuild the editions

```sh
python -m pip install -r requirements-build.txt
python figures.py
python build.py
```

[figures.py](figures.py) 生成中英文各 14 张图，PNG 用于网页，SVG 文字转路径用于手稿。[build.py](build.py) 从 [paper.typ](paper.typ) 编译双语 PDF，并更新 [explore.html](explore.html) 内嵌数据及离线压缩包。可分别用 `--only papers` 和 `--only offline`。构建环境见 [requirements-build.txt](requirements-build.txt)。

The published layout uses Libertinus Serif, New Computer Modern Math, Arial, Hiragino Sans GB, Songti SC and Menlo. On other systems set `NOTES_CJK_SANS`, `NOTES_CJK_SERIF`, `NOTES_LATIN_SANS` and `NOTES_MONO` to installed family names. Font changes can shift page breaks. The released PDFs and SVGs need no additional fonts to read.

## 输入清单 · Input inventory

| 文件 · File | 来源和用法 · Source and role |
| --- | --- |
| [first.csv](inputs/first.csv) | 三站自由波 0–20 拍。Full-precision training prefix |
| [counts.csv](inputs/counts.csv) | 同一记录前 12 帧的精确整数，共用单位 $1/(200\cdot101^{11})$。The inverse only needs relative values |
| [future.csv](inputs/future.csv) | 21–180 拍，仅在预报后比较。The 160-frame continuation |
| [rain.csv](inputs/rain.csv) | 三站平稳高斯驱动，前 32,768 帧。Gaussian stream for fitting |
| [later.csv](inputs/later.csv) | 紧接上段的 8,192 帧。Contiguous holdout from the same stream |
| [only_two.csv.gz](inputs/only_two.csv.gz) | 两站偏斜驱动的完整示例，65,536 帧。One full two-port record |
| [manifest.csv](inputs/manifest.csv) | 四组功率谱、窗口、宽角矩阵和协方差文件指纹。Power file identities |
| [multipoles.csv](inputs/multipoles.csv) | 各组 17 格，含格中心、有效波数、模式数、偶多极矩和边际误差。Rebinned measurements |
| [survey.npz](inputs/survey.npz) | 每组 `P` 长 51，`cov` 为 51×51，`WM` 为 51×1200。Ordered by multipole, then wavenumber |
| [shape.csv](inputs/shape.csv) · [template.csv](inputs/template.csv) | CAMB 归一化谱与设置。Model input, excluded from spline fits |
| [triangle_source.csv](inputs/triangle_source.csv) | 每组一个 BOSS 文件、2,048 个模拟文件。Per-region manifest digests |
| [triangles.csv](inputs/triangles.csv) | 每组 62 个波数三角形与实测双谱零阶。BOSS monopoles in billions |
| [triangles.npz](inputs/triangles.npz) | 边长、实测向量、按目录号 1–1024 与 1025–2048 分半的均值及协方差。Split Patchy summaries |

Read the NPZ files with `np.load(path, allow_pickle=False)`. Power keys start with `NGC_z1`, `SGC_z1`, `NGC_z3` or `SGC_z3`. Triangle region keys use lower case. Wave numbers use $h/\mathrm{Mpc}$. All observation files are summaries. The small-wave time sequences are simulated independently of BOSS.

## 结果索引 · Results by question

### 单次自由演化 · One free episode

[生成器 · source.py](source.py) 在各轨自身坐标推进。观察者用上环坐标在候选之间比较。[lab.py](lab.py) 保管续段、误差和反例，[certificate.py](certificate.py) 用整数行关系核对。转角固定的表采用 $u=\tan(\theta/2)=1/10$。能量是 36 个振幅的平方和。

The simulator travels in native track coordinates. The observer works in upper-track site labels. For fixed-turn tests use $(\cos\theta,\sin\theta)=(99,20)/101$. The episode draws the matching first, zero-based index 500 in lexicographic order, then 36 standard normals rounded to hundredths with seed 20261225. The twin example uses seed 302. Random seeds throughout refer to NumPy `default_rng`.

| 输出 · Output | 如何读 · Interpretation |
| --- | --- |
| [prefix](tables/prefix.csv) · [families](tables/families.csv) · [class_sizes](tables/class_sizes.csv) | 前缀能容纳哪些图。The directional spectrum, free record space and three-port driven covariance give 96, 645 and 702 classes at this turn. Class labels use the first member. |
| [minors](tables/minors.csv) · [minor_factors](tables/minor_factors.csv) · [exceptional](tables/exceptional.csv) | [连续角消元](joint12.py) 与 [奇异秩核查](exclude.py)。Factor IDs link the polynomial gcds to coefficients in ascending powers of $u$. The test checks augmented ranks even when a selected minor vanishes. |
| [turn](tables/turn.csv) · [roots](tables/roots.csv) · [map_fits](tables/map_fits.csv) | 21 帧解出的转角、回文递推与全图拟合。Phases are in radians. Residuals are Euclidean norms and fitted energies use minimum-norm initial states. |
| [forecast](tables/forecast.csv) | 同一续段，两种预报。Recurrence alone and fitted-map predictions for each withheld value. |
| [separation](tables/separation.csv) · [nearby](tables/nearby.csv) | 固定真角寻找最小二乘替代图，再取中点。A constructive ambiguity in the maximum absolute error, with no claim that this is the closest possible pair in that norm. |
| [edges](tables/edges.csv) · [two_states](tables/two_states.csv) · [twins](tables/twins.csv) | 甲 `012378645`，乙 `015372648`。Simple undirected edges, one matched pair of states and their first 150 frames. |
| [affinity](tables/affinity.csv) · [risk](tables/risk.csv) | 高斯初态同先验下的错误上下界和 [最优误判率](risk.py)。The latter uses the exact generalised eigenvalues and checks the gamma integral two ways. |

### 一直有新扰动 · Continuing inputs

[statistics9.py](statistics9.py) 用同一段观测的前缀检验算法。三站高斯示例用地图甲、种子 24601。另用 39061 有放回抽取 96 张地图，第 $j$ 段用种子 $80500+j$，从 0 数。方差模拟另用 4726。

For the main driven experiment $r=0.97$, readout noise SD is 0.08 and the turn is unchanged. Channels P0, P1, P2 are sites 0, 3, 6. The noise-free positive-lag formula survives independent, centred white readout error. Errors in turns use degrees unless a column says radians. A trial uses one record. Repeated trials assess the procedure, never pool observations for it.

| 输出 · Output | 如何读 · Interpretation |
| --- | --- |
| [lag_counts](tables/lag_counts.csv) · [three_lags](tables/three_lags.csv) · [two_ties](tables/two_ties.csv) | [延迟核证明](lag_certificate.py)。Three selected entries store integers $4(101/r)^k(\Gamma_k)_{ab}$ at the indicated lag and port indices. The 20 two-port pairs persist for all turns, including the 18 three-port pairs. |
| [rain_fit](tables/rain_fit.csv) · [rain_top](tables/rain_top.csv) | 三站高斯单段的逐次答案和候选。Loss is the sum of squared discrepancies over entries and positive lags 1–18. |
| [lags](tables/lags.csv) · [rain_test](tables/rain_test.csv) | 训练与后续 8,192 帧分开求平均。Lags 19–36 are also outside the fitting range. Rows label later port first. |
| [contrast](tables/contrast.csv) · [contrast_trials](tables/contrast_trials.csv) | 比较一次起步和持续输入时延迟 12 的方差。The `iid` columns pretend overlapping summands are independent. `avg_error_upper` takes the smaller of the one-sided variance bound for a midpoint decision and 0.5 from random guessing. A displayed 0.5 need not bound the midpoint rule. |
| [stream_trials](tables/stream_trials.csv) · [stream_score](tables/stream_score.csv) | 另抽 96 张图的高斯试验。`right_class` credits the entire indistinguishable class. Summary error columns are quantiles of absolute errors. |

### 让三点量参与 · Adding triples

[third.py](third.py) 的三站试验每组取 36 张图。`p=0` 是高斯对照，`0.01` 和 `0.001` 是标准化伯努利正脉冲概率，按此顺序使用 181926、181927、181928。两站全图试验另抽记录，见 [challenge.py](challenge.py)。

Skew streams start from zero and discard 832 steps. In the two-port test every matching gets one independent record at $p=0.01$. Simulate in blocks of 24 consecutive labels with seed 791314 plus zero-based block number. The sample record is `012348675`. Shorter lengths are nested prefixes. The final error diagnosis uses the original generator and seed to extend the very same stream.

| 输出 · Output | 如何读 · Interpretation |
| --- | --- |
| [skew_witness](tables/skew_witness.csv) | 三站 18 对的另一个比值。In §16 notation use $T_{022}(3,15)/\sum_{i=0}^2T_{iii}(0,0)$. The 224-term bounds are compared as fractions before rounding for display. Every within-pair gap exceeds 0.0022. |
| [skew_trials](tables/skew_trials.csv) · [skew_score](tables/skew_score.csv) | 已给出二选一候选和真角、真衰减的三站检验。Known pair and dynamics, fitted skew. |
| [blind_trials](tables/blind_trials.csv) · [blind_score](tables/blind_score.csv) | 三站仍从 720 张里找。Same recordings with map, turn and retention hidden. `options` is the selected covariance group. |
| [two_ports](tables/two_ports.csv) | [两站区间证明](two_ports.py)。Outward rounding to 12 decimal places encloses the 240-term calculation with its tail. `first`, `second` and `denominator` omit the common skew factor. `mirror` fixes site 0. |
| [two_trials](tables/two_trials.csv) · [two_score](tables/two_score.csv) | 逐图比较查表和联合拟合。`nearest` gets the true-parameter catalogue. `selected` estimates both parameters, using many triples only inside a covariance tie. `right_if_tied` counts successes among selected ties. |
| [mistake](tables/mistake.csv) · [mistake_test](tables/mistake_test.csv) | [事后追查](failure.py) 固定原成绩。The later segment scores the five leading original fits without refitting. Empty ranks mean the map was outside the refined set. |
| [lift](tables/lift.csv) | [逐行乘积与欧氏距离](lift.py) 交叉核算。RMS column lengths and distances recover the three empirical moments by polarisation. |

### 换参数和波源 · Change parameters and sources

[vary.py](vary.py) 把 720 张图打乱，每格 80 张。按先转角、后保留率的字典序遍历九格。每格内独立均匀抽取两项参数。用两个环自己的坐标生成数据，观察者设置与原来相同。此轮在看到原成绩之后设计，未用来改算法。

The shuffle and continuous parameters use seed 884072. Each consecutive block of 20 maps has a new stream seeded with 884073 plus block index. Use $p=0.01$, noise SD 0.08, and 3,072 discarded steps since $r$ can approach 0.99. Each map enters one cell. Do not treat cell differences as paired effects on fixed maps.

| 输出 · Output | 如何读 · Interpretation |
| --- | --- |
| [vary_trials](tables/vary_trials.csv) · [vary_score](tables/vary_score.csv) | 转角与保留率的取值区间从 `min_deg` 和 `min_r` 开始，宽度分别为 6 度和 0.06。Cell −1 pools the nine cells. Error summaries use absolute deviations. |
| [couplings](tables/couplings.csv) | [同拍相关反例](dependence.py) 中的两个对称阵。Nonzero upper entries of the sign matrix $H$ and the projected matrix $D=PHP$ in zero-based order. Each block has nine sites. The four blocks are forward upper, forward lower, reverse upper and reverse lower. |
| [common_mode](tables/common_mode.csv) | 非高斯公共模的三项几何级数与比值。Exact rational sums, omitting the common factor from source skew, damping normalisation and sensor gain. This is a different source law from the independent-input catalogue. |
| [minimax](tables/minimax.csv) | [无对易限制的最小相关](minimax.py)。The 198 within-group pairs give the primal correlations and the weights in the matching lower bound. The other 432 pairs have zero entries. Use the two `exact_` columns as fractions. |

`python minimax.py --search` 另起一次数值搜索，再用有理数验证新解。完整复算只需核验所附解及下界。这里允许每一拍内任意空间协方差，但固定甲图的独立输入、乙图的每通道单位方差、两图的转角、保留率和读出噪声。每拍独立。结论针对三站的整个平稳高斯观测分布。

The optional search uses linear programming to propose a sign pattern and a smooth penalty to find a positive definite completion. Neither optimiser is trusted for the proof. Exact elimination verifies a feasible covariance and a row combination bounding every feasible peak. A separate full-state floating audit uses the discrete Lyapunov equation and its adjoint, physical sensor gains, 500 lags and all 630 off-diagonal pairs. The exact system uses twice the sensor rows to clear denominators.

### 有限观测究竟要多久 · Finite listening time

[finite.py](finite.py) 的界只对手稿第 24–25、47–50 节的固定二选一问题有效。误判限为每侧 5%，乙侧须对所有允许输入成立。推导假设平稳高斯过程，转角和保留率已知。观测总长在看记录之前确定。

These bounds concern a specified pair, with known dynamics, stationary Gaussian observations and a fixed horizon. They do not give a sample size for simultaneous inference over 720 maps. At a cap equal to or above the exact peak, no duration gives the required worst-case guarantee.

| 输出 · Output | 如何读 · Interpretation |
| --- | --- |
| [length](tables/length.csv) | 相关上限、分界、判别阈值、方差上界的系数、必要与充分帧数。`split` gives the fraction of the mean gap from A to the threshold. `affinity_ratio` is the endpoint bound $e$ in §49. |
| [contrast_weights](tables/contrast_weights.csv) | 六个延迟各有 3×3 个有理权重。Use `later` as the row and `earlier` as the column in each $A_j$, with actual lag $3j$. `exact_weight` gives the fraction. |
| [watch](tables/watch.csv) | 两条长记录的检查点。Two trajectories at cap 0.17, with seeds 401285 and 401286. A uses identity driving, B the optimiser mixed with identity to attain the cap. The procedure has no access to the labels. |

**从下界到统计量 · From a certificate to a test**

乙图的 $F=rU_B$。令 $O$ 依次堆叠 $CF^k$，$0\le k\le17$。把对偶行组合 $z$ 恢复成 36×3 矩阵 $R$，第 0 组 12 行按顺序填入 $2z$，其他行置零。系数 2 补回精确计算时使用的双倍传感器。解 $O^\top A=PR$ 的最小范数解，逐项核对等式。非零的块只落在 0、3、6、9、12、15 拍。

The resulting column stack $A$ satisfies $O^\top A=PR$ exactly. Pairing it with lag covariances gives zero for identity-driven B and $t_*$ for A, checked using the physical sensor. A change $X$ in B’s stationary state covariance shifts the mean by the Frobenius product of $PR$ with $XC^\top$, precisely the linear form $g w$. This remains true in the presence of correlations between groups since the weights use only multiples of three ticks.

**误差保证 · Why the correlated windows are allowed**

令 $v_h$ 为相隔 $h$ 个窗口的统计量协方差。不同窗口起点相隔三拍。程序用高斯四阶矩配对计算 $0\le h\le96$ 的精确值。更远时，对前一个窗口最后的状态和后一个窗口最初的状态取条件期望。马尔可夫性和独立读出误差使协方差只需用这两个条件均值计算。它们是中心化二次式，方差都不超过 $v_0$。端点状态已白化，互协方差是 $r^{3(h-5)}$ 乘正交矩阵。四阶配对给两份衰减。

For identity driving the endpoint argument gives $|v_h|\le v_0r^{6(h-5)}$ for $h>5$. Bound the variance of the mean over $m$ windows by $V/m$, where

$$
V=v_0+2\sum_{h=1}^{96}\max(v_h,0)+\frac{2v_0r^{6(97-5)}}{1-r^6}.
$$

For every third tick on B, each individual past input vector contributes through the same 12-component group to all retained observations it can reach. Thus its effective covariance is bounded above by $(1+11c)I$ by row sums. Independence across ticks propagates this bound to the entire retained record, including readout noise. If $\Sigma\preceq b\Sigma_0$, the variance of a Gaussian quadratic form with symmetric matrix $D$ grows by at most $b^2$. In $2\|\Sigma^{1/2}D\Sigma^{1/2}\|_F^2$, insert $\Sigma_0^{-1/2}\Sigma_0^{1/2}$ on both sides of $D$ and use the operator norm bound $\|\Sigma^{1/2}\Sigma_0^{-1/2}\|\le\sqrt b$. Here $D$ denotes the matrix of the whole statistic.

阈值 $q=t_*-\mathrm{split}\,(t_*-c)$。统计量超过 $q$ 选甲，否则选乙。上界对两边分别使用单侧方差不等式。下界用高斯亲和度，浮点对数只提名候选帧数，程序用向外取整的有理数重新检查整数边界。网页上其他上限用同一公式做浮点计算。

**长记录的模拟 · Streaming the long examples**

只用第 0、3、6、… 拍。若全集状态平稳协方差为 $V$，第 0 组上的三步矩阵 $F_3$ 是 $F^3$ 的对应块，记状态协方差的对应块为 $V_3$。三拍合并后的独立增量协方差为 $V_3-F_3V_3F_3^\top$。每次处理 8,192 个采样点，块间保留末状态及五个待用读数。程序只生成判别所用的联合边缘分布。

The three-tick transition exactly integrates out the unrecorded ticks in the Gaussian model. There is one stationary draw and one uninterrupted continuation for each candidate. A doubling algorithm evaluates the affine recurrence inside a chunk. The first chunk is checked against direct stepping. In $N$ elapsed ticks the rule uses $\lfloor(N-13)/3\rfloor$ windows, counting only complete windows. No simulated trajectory sets or validates the 5% bound. It is established analytically.

### 真实星系 · Survey measurements

[sky.py](sky.py) 和 [survey_test.py](survey_test.py) 先用校准过的参考谱。[free_shape.py](free_shape.py) 另用无此标定的曲线。[triangles.py](triangles.py) 用另一批估计量检验双谱。输入来源与分组见 [CREDITS.md](CREDITS.md)。

In the power tables `AP` denotes $D_M H/c$ and `g` is its ratio to the fiducial value. `alpha` is the isotropic dilation. `F` or `growth` is $f\sigma_8$ for the calibrated template. `BN` and `BS` denote $b_i\sigma_8$, `beta` is $f/b_N$. The free spectrum fixes a transverse length convention, absorbs north bias into the power and uses `ratio` for $b_S/b_N$. `d` is the damping coefficient in the exponent, using the respective model’s parallel wavenumber. Residual constant powers `NN` and `NS` use $10^3(\mathrm{Mpc}/h)^3$. The tables of power measurements and knot heights use $(\mathrm{Mpc}/h)^3$. Wavenumbers are in $h/\mathrm{Mpc}$.

| 输出 · Output | 如何读 · Interpretation |
| --- | --- |
| [survey_fits](tables/survey_fits.csv) · [survey_pred](tables/survey_pred.csv) · [survey_cov](tables/survey_cov.csv) | 每个红移段的基准解、变体、120 个数据点和参数协方差。`run=base` selects the eight-parameter fit. Plotted marginal residuals differ from whitened residuals. `chi` means $\chi^2$. |
| [survey_starts](tables/survey_starts.csv) · [profiles](tables/profiles.csv) | 每段 15 个起点和两个参数的逐点约束拟合。Profiles refit the remaining parameters at a series of fixed values measured in local error units. |
| [survey_draws](tables/survey_draws.csv) · [survey_scatter](tables/survey_scatter.csv) | 每段各 256 次高斯重拟合，用种子 6427 加 1 或 3。These draws are from the fitted model, distinct from Patchy mocks. `floor` counts fits reaching the damping floor. |
| [p4](tables/p4.csv) · [p4_points](tables/p4_points.csv) | 隐去第四阶多极矩。`quad_S` uses conditional noise alone. `quad_V` adds local fitted-parameter uncertainty. Each slice predicts 20 withheld measurements. |
| [free_fits](tables/free_fits.csv) · [free_nodes](tables/free_nodes.csv) · [free_starts](tables/free_starts.csv) · [free_profiles](tables/free_profiles.csv) | 自由谱的节点、初值、边界和剖面。Profiles use six main knots. Curvature estimates can be unreliable near bounds or multiple minima. They are local diagnostics, without a coverage guarantee. |
| [tri_weights](tables/tri_weights.csv) · [tri_score](tables/tri_score.csv) · [tri_combined](tables/tri_combined.csv) | `training=0` 用前半定权，`1` 交换两半。`common` shares a function across sides, `ordered` allows a function per sorted position, `constant` cancels an offset only. Sum `term` within a region, then combine by inverse validation variance. |

功率谱的误差没有覆盖全部理论和观测系统误差。三角形合并忽略组间协方差，`standardized` 只表示与另一半模拟散布相比有多大。两份产品包含重叠星系，不能直接叠加成联合显著性。

Power fits omit some modelling and observational systematics. Triangle amplitudes divided by held-out mock scatter are descriptive. The approximate regional combination ignores cross-region covariance. The two BOSS analyses use overlapping galaxies and do not furnish independent evidence.
