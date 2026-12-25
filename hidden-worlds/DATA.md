# 数据、代码与复算 · Reproduction and data

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English PDF](paper-en.pdf) · [离线实验 / Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/hidden-worlds/experiment.zip)

全部输入由公开代码生成，无需下载观测数据。每一拍先旋转再移动。表中的角度用弧度，拍数和帧号从 0 开始。`stride` 是每帧包含的物理拍数。振幅可带负号，能量单位选为单位敲击注入静止装置的平方范数。提问与灵感来自博客作者，研究设计、检索、推导、代码和中英文写作由 OpenAI Codex 完成。

All inputs are generated here. No observational downloads are needed. Each tick rotates, then routes. Tables use radians. Ticks and frames start at 0. `stride` is the number of ticks per frame. Amplitudes are signed. One unit of energy is the squared norm added by a unit launch from rest. The blog author supplied the question and inspiration. OpenAI Codex designed, researched, derived, implemented and wrote both editions.

## 1　从本目录运行 · Run from this directory

只用标准库可以核对两组主要结果。两份程序都不导入生成器，第一份只读取观察者输入，第二份直接枚举九点世界。需要 Python 3.10 或更新版本，不能使用 `-O` 关闭断言。

The two checks below use the Python 3.10+ standard library. Neither imports the generator. The first reads only observer inputs. The second enumerates all nine-site matchings from scratch. Leave assertions enabled.

```bash
python3 -S quick.py
python3 -S miniature.py
```

完整实验用 Python 3.13.5 和 NumPy 2.5.5 复核。安装依赖时需要已有包缓存或网络，运行时不联网。

The full run was checked with Python 3.13.5 and NumPy 2.5.5. Installation requires cached packages or network access. Computation is offline.

```bash
python3.13 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python listener.py
python switch_reader.py
python joint_reader.py
python reproduce.py --check
```

`--check` 在临时目录重生成 8 份匿名或受控输入与 56 张表，比较文件集合、各行各列和数值。`--write` 会改写本目录的输入和表。手稿与图可单独构建。

`--check` regenerates eight free or controlled input records and 56 tables in a temporary directory. It checks file sets, rows, columns and values. `--write` replaces the supplied records and tables. Rebuilding the publications is optional.

```bash
python reproduce.py --write
python -m pip install -r requirements-build.txt
python figures.py
python build.py
```

只更新网页和压缩包可运行 `python build.py --only offline`。网页内嵌数值，打包时无外部脚本。只重排手稿可运行 `python build.py --only papers`。图用 Matplotlib 3.11.2，PDF 用 Typst Python 包 0.15.2。发布版字形为 DejaVu Sans、Hiragino Sans GB、宋体、Arial、Menlo 以及 Typst 内置字形。不同系统上的字体和图形库可能改变分页和文件字节。

Use `python build.py --only offline` for the self-contained page and ZIP, or `python build.py --only papers` for the PDFs. Figures use Matplotlib 3.11.2. Typesetting uses the Typst Python package 0.15.2. The release uses DejaVu Sans, Hiragino Sans GB, Songti SC, Arial, Menlo and Typst’s bundled fonts. Other fonts or graphics libraries may change pagination and binary output.

在装有对应字体的系统上，可以用以下环境变量指定替代字体，再运行绘图和构建命令。On systems with the following families installed, these overrides can be set before drawing and building.

```bash
export NOTES_LATIN_SANS="DejaVu Sans"
export NOTES_CJK_SANS="Noto Sans CJK SC"
export NOTES_CJK_SERIF="Noto Serif CJK SC"
export NOTES_MONO="DejaVu Sans Mono"
```

## 2　观察者知道什么 · Information given to each decoder

### 自由回声 · Free echoes

[world.py](world.py) 构造装置。[listener.py](listener.py) 可单独运行，只看 `ports` 和 `echo[frame][receiver][source]`。已知每帧为同一正交更新，读表的行向量正交归一，发射为读表转置。文件中没有站点坐标、配对、时钟或模拟器状态。以下为解盲参数。

[world.py](world.py) builds the machine. [listener.py](listener.py) runs independently on `ports` and `echo[frame][receiver][source]`. The common orthogonal update, orthonormal sensors and transpose launches are assumptions. Coordinates, pairing, clock interval and hidden state are absent from these files. The table discloses the generation settings.

| 输入 / Input | 站数 / Ports | 第二轨步长 / Jump | 每拍角度 / Turn | 每帧拍数 / Stride | 给出的帧 / Frames |
| --- | ---: | ---: | ---: | ---: | ---: |
| [amber](inputs/amber.json) | 12 | 1 | 0° | 1 | 0–16 |
| [plum](inputs/plum.json) | 12 | 13 | 0° | 2 | 0–16 |
| [jade](inputs/jade.json) | 12 | 13 | 0° | 3 | 0–16 |
| [blue](inputs/blue.json) | 12 | 1 | 0° | 6 | 0–16 |
| [copper](inputs/copper.json) | 12 | 13 | 5° | 3 | 0–16 |
| [slate](inputs/slate.json) | 36 | 13 | 0° | 1 | 0–6 |

零角度的前四份记录在两种步长下逐项相同。联合解码重用 `plum`，因为在不混合的情况下，任意固定站点的配对都给出同一记录。[joint.py](joint.py) 另用联合实验真实配对核对了这一点。

The first four records are individually invariant under replacing either free jump by the other. The joint decoder reuses `plum` because every matching that fixes the ports has the same unmixed record. [joint.py](joint.py) checks this with the joint experiment’s actual pairing.

### 受控回声 · Controlled echoes

[weaving.py](weaving.py) 生成两次换轨实验。`exchange`、`turn` 的下标依次为换轨前等候帧数减一、源站、换轨后等候帧数减一、接收站。`spacing` 是站距。每场从静止开始，换轨发生在该拍走完之后，之后自由传播。每项扰动均为 +0.124 或 −0.124。误差小于 1/8 的保证不依赖概率分布。

[weaving.py](weaving.py) generates `exchange` and `turn` indexed by pre-switch wait minus one, source, post-switch wait minus one and receiver. Waits are in frames. `spacing` is the number of slots between ports. Each run starts at rest. Switch after the specified motion, then propagate freely. Each recorded perturbation is +0.124 or −0.124. The strict one-eighth bound is distribution-free.

- [switch.json](inputs/switch.json) 与 [switch_reader.py](switch_reader.py) 使用已知站序、每帧一拍。另一个随机样本，不能与联合实验的答案表混用。Known aligned order, one tick per frame. This shuffle differs from the joint puzzle.
- [joint.json](inputs/joint.json) 与 [joint_reader.py](joint_reader.py) 还用到 [plum.json](inputs/plum.json)。每帧两拍，站名按字母排列。`extra` 是另一次无换轨实验，`launch` 同时单位发射，`receivers` 在 `extra_tick` 拍读数。The joint decoder also reads `plum.json`. Frames span two ticks. Labels are alphabetical. `extra` is a separate free experiment with unit taps at `launch` and the listed `receivers` read at `extra_tick`.
- 联合谜题用第一环中最小站名作起点，再选字母序更早的邻站定正向。恢复结果对应模拟器编号的整体反转。The smallest label of the first ring and its alphabetically earlier neighbour fix the convention. This reverses both tracks relative to the generator. The held-out rotation has the same sign in both directions.

### 九点穷举 · Nine-site enumeration

[natural.py](natural.py) 直接枚举，未使用随机训练集。两轨站位相同，P₀、P₁、P₂ 分别在格子 0、3、6。长度为九的数字串依次给出 $\rho(0)$ 到 $\rho(8)$。用电子表格打开时请按文本导入这类编号、`mask` 和 `twice_signal`，以保留开头的零。

[natural.py](natural.py) enumerates matchings without a training set. The two tracks agree at P₀, P₁ and P₂ in slots 0, 3 and 6. Nine-digit labels list $\rho(0)$ through $\rho(8)$. Import labels, `mask` and `twice_signal` as text in spreadsheets to retain leading zeros.

[miniature.py](miniature.py) 在物理地点编号里跟踪带符号路径。它还把多项式代入 $2^{77}$，用大整数独立复查所有 18 对。前 71 拍的任意系数差绝对值都小于这个底数。若代入结果为零，先对底数取余得常数项为零，依次除去底数，就知系数全为零。

[miniature.py](miniature.py) follows signed paths in physical site coordinates. It also checks all 18 pairs independently by evaluating integer polynomials at $2^{77}$. Every coefficient difference through tick 71 is smaller in magnitude than that base. A zero result forces a zero constant term by reduction modulo the base. Successive divisions prove that all coefficients vanish.


组装自适应实验时，我在小整数发射权重中试选，把振幅归一化到平方和 2，按第一项把 720 张图排序，再试相邻读数之间的分界。选定 $(-1,1,4)/3$ 和 0.8139 后，用有理数界对整个候选集重算，不作最优性或样本外泛化的主张。解码时只读第一项、所选的第二项和最后一项。表中另一条路上的数值仅供验算。离线实验 08 不加噪声。只要第一项误差不足以越过分界，便可用三个闭区间分别筛选候选图。

To design the adaptive trial, we tried small integer launch weights normalised to energy two, sorted the 720 cases by their first value and tested cuts between adjacent values. Once the weights $(-1,1,4)/3$ and threshold 0.8139 were fixed, we certified them over the whole finite family using rational bounds. No optimum or out-of-family performance is claimed. The decoder sees only the first, chosen middle and final measurements. The unused branch in the table is for verification. Experiment 08 is noiseless. While errors cannot cross the threshold, candidates can be filtered by three closed intervals.

## 3　表格索引 · Table index

每个表的首行是字段名。以下按生成步骤列出。Each CSV begins with column names. The groups follow the computations.

### 读表、记忆和精度 · Observation, memory and precision

[memory.py](memory.py) · [listener.py](listener.py) · [relations.py](relations.py)

| 表 / Table | 含义 | Meaning |
| --- | --- | --- |
| [reports](data/reports.csv) | 六份记录的首次传递、图、连续记忆、秩和不可见维数 | First transfer, graph, consecutive history, rank and invisible dimensions |
| [prediction](data/prediction.csv) | 按已知帧数列理论、直接算子和新初态的下一帧均方误差 | One-step MSE by length, theory, operator check and fresh states |
| [noise](data/noise.csv) | 校准准确，过去各站各帧叠加独立高斯误差 | Exact echoes, independent Gaussian errors on the supplied movie |
| [rollout](data/rollout.csv) | 前 48 个试验滚动 96 帧，无真实值回填 | Free recursion on 48 states for 96 steps, no teacher forcing |
| [rank_check](data/rank_check.csv) | 三种特征值阈值下的最短长度与秩 | Length and rank at three absolute eigenvalue cutoffs |
| [clocks](data/clocks.csv) | 45 组站距和采样间隔，含退化分量 | 45 spacing and stride choices including degeneracies |
| [twins](data/twins.csv) | 反号初态之一的能量、站内平方和、读数及两者距离 | One of two opposite states, energy, port energy, readings and separation |
| [kernels](data/kernels.csv) | 消元卷积中第 2 至 28 帧的核大小与重建误差 | Eliminated memory kernel at lags 2–28 and echo residual |
| [rounding](data/rounding.csv) | 只舍入校准回声，`decimals=0` 表示原始双精度 | Calibration rounding only, 0 denotes native precision |
| [prices](data/prices.csv) | 同时刻与两时刻叠加的站间欧氏距离 | Simultaneous and superposed two-port Euclidean distances |
| [energy](data/energy.csv) | 最小相容能量比例的理论值、样本均值和标准差 | Minimum consistent energy fraction, theory and sampled moments |
| [continuum](data/continuum.csv) | 重标度环图拉普拉斯谱及交错模 | Rescaled cycle eigenvalues and staggered partners |

### 画图和补拍 · Maps and extra exposures

[maps.py](maps.py) · [weaving.py](weaving.py)

| 表 / Table | 含义 | Meaning |
| --- | --- | --- |
| [growth](data/growth.csv) | 全部格子可读时，从第一拍信号建图，逐层计数 | Shells and balls of first-transfer graphs with all cells sensed |
| [wires](data/wires.csv) | 36 点全测站图的双向邻接表，编号打乱 | Both directions of each 36-site edge with scrambled labels |
| [equivalent](data/equivalent.csv) | 同一反馈激励下两种接线的读数差 | Gap under identical feedback, with matched starting states |
| [extra_port](data/extra_port.csv) | 在格子 1 新装测站后的首拍读数 | Tick 1 after adding a receiver at slot 1 |
| [patterns](data/patterns.csv) | 第一环 64 种敲法对十二种站序的分辨力 | All 64 binary tap designs with all six receivers |
| [selection](data/selection.csv) | 按敲击数汇总可分的最大类别数 | Best separation by number of taps |
| [weaves](data/weaves.csv) | 敲 A、I、J 时十二种接法的两倍读数编码 | Doubled response words for twelve orders, tapping A, I and J |
| [gallery](data/gallery.csv) | 图 2 的三套边，逐条注明属于哪条轨道 | Edges by track in the three examples in Fig. 2 |
| [balls](data/balls.csv) | 4,356 点三类接线的球体积和随机样本范围 | Ball sizes and sample range at 4,356 sites |
| [random_maps](data/random_maps.csv) | 每次配对从 0 出发的最远距离、平均距离和邻域点数 | Eccentricity, average distance and ball sizes from zero per wiring |

### 换轨和联合解码 · Switching and joint recovery

[switch_reader.py](switch_reader.py) · [joint_reader.py](joint_reader.py) · [joint.py](joint.py)

| 表 / Table | 含义 | Meaning |
| --- | --- | --- |
| [switch_tests](data/switch_tests.csv) | 六种规模、无误差和有误差的逐例结果汇总 | Six sizes, exact and perturbed success counts |
| [pairing](data/pairing.csv) | 单拍已知站序实例的真值和恢复值 | Ground truth and recovered partners for the one-tick example |
| [switch_limit](data/switch_limit.csv) | 误差半径 1/8 的反例，只列不同的项 | Entries differing between the two one-eighth witnesses |
| [other_rates](data/other_rates.csv) | 24 组不同站距、站数与采样间隔 | Checks at 24 other spacing, count and cadence settings |
| [one_switch](data/one_switch.csv) | 只用同一种正交开关一次的反例 | Counterexamples with one use of a fixed orthogonal control |
| [joint_choices](data/joint_choices.csv) | 分开检验奇数帧和偶数帧，空白表示无合法配对 | Odd and even tests separately, blank forecast if no valid matching |
| [menu](data/menu.csv) | 12 或 6 张候选图的敲击和接收子集联合穷举 | All source and receiver subsets grouped by size for 12 or 6 orders |
| [two_numbers](data/two_numbers.csv) | 敲 A、I 后 B、D 的理想读数 | Ideal B and D after simultaneous A and I taps |
| [relabel](data/relabel.csv) | 只平移奇数格的六种等效偶数拍实验 | Six shifts of odd slots preserving even probes |
| [joint_pairing](data/joint_pairing.csv) | 以恢复的站序为准的 36 个配对 | All 36 partners in the recovered convention |
| [forecast](data/forecast.csv) | A 发射的逐站真值、预报、候选范围及按行跨源最大差 | Truth, forecast and envelope for source A plus row maximum over sources |

### 固定跳步与独立核对 · Fixed skip and matrix checks

[clocks.py](clocks.py) · [audit.py](audit.py)

| 表 / Table | 含义 | Meaning |
| --- | --- | --- |
| [echoes](data/echoes.csv) | 0 号格发射，前 36 拍和之后每 36 拍的读数 | Tap zero, first 36 ticks and lap samples thereafter |
| [formula](data/formula.csv) | 闭式冲激解与逐拍仿真的最大差 | Largest difference between impulse formula and direct simulation |
| [laws](data/laws.csv) | 两帧和四帧方程残差固定按每三拍读取，秩按 `stride` 计算 | Both equation residuals use stride three, ranks use the given stride |
| [periods](data/periods.csv) | 两个整圈序列的首次非正时刻和离散回复系数 | First nonpositive sample times and recurrence coefficients |
| [beats](data/beats.csv) | 三种角度下的和、差、原站与两侧 | Sum, contrast, centre and flank at three angles |
| [delay](data/delay.csv) | 已知转角、单位发射，三站整圈读数首次相差超过两倍误差 | First full-lap gap above twice the error bound for a known turn and unit launch |
| [threshold](data/threshold.csv) | 首次回声连线的阈值敏感性 | Threshold dependence of the first transfer graph |
| [matrix_check](data/matrix_check.csv) | 逐元素另建矩阵，检查正交、倒放、守恒和读数 | Independent matrix, orthogonality, reversal, conservation, echoes |
| [power_check](data/power_check.csv) | 最慢变号前后，矩阵快速幂与相位法比较 | Binary matrix powers versus phase reduction around slow crossings |

### 九点识别 · Nine-site identification

[natural.py](natural.py) · [miniature.py](miniature.py)

| 表 / Table | 含义 | Meaning |
| --- | --- | --- |
| [constant_classes](data/constant_classes.csv) | 恒定 5°，逐拍不同记录数和异值间隔下界 | Classes by tick and scalar separation lower bounds at constant 5° |
| [constant_check](data/constant_check.csv) | 18 对候选逐系数等式核验至第 71 拍 | Coefficient equality for 18 pairs through tick 71 |
| [changed_tick](data/changed_tick.csv) | 5°、0°、5° 时每对各源站和接收站的第三拍读数与差值系数 | Tick-three readings and gap coefficients after 5°, 0°, 5° |
| [changed_ports](data/changed_ports.csv) | 补看一项时，按源和接收站汇总能拆开的对数 | Pairs resolved by each additional source-receiver combination |
| [oracle_time](data/oracle_time.csv) | 给出截至某拍的全部操作串整数系数后能分出的类数 | Classes distinguished by the full coefficients of all control words up to a tick |
| [oracle_masks](data/oracle_masks.csv) | 793 种指定测量方案。`30 31 40` 指第 3 拍 P₀、P₁ 和第 4 拍 P₀ | 793 plans with collision witnesses. Each two-digit code gives tick then port |
| [oracle_limit](data/oracle_limit.csv) | 保留一到四项时的类别数上界，`full` 只数系数可分的方案 | Best upper bounds by sample count. `full` counts separating coefficient records only |
| [four_samples](data/four_samples.csv) | 720 张图的四个读数中心、最近邻及最大范数距离 | Four rational-centre readings for each matching plus nearest neighbour and sup gap |
| [sample_limit](data/sample_limit.csv) | 最小间隔的上下界。严格小于 `safe_epsilon` 保证分离 | Bounds on the minimum gap. Strictly below `safe_epsilon` is sufficient |
| [readout_sets](data/readout_sets.csv) | 16 个子集，四位依次对应 30、31、40、50 | Subsets of the four readings. Bits follow 30, 31, 40, 50 |
| [readout_noise](data/readout_noise.csv) | 误差单位为百万分之一。`isolated` 为与其他误差盒都不相交的候选数 | Error in millionths. `isolated` counts records disjoint from all others |
| [two_queries](data/two_queries.csv) | 每个第一问固定一组给出同一回答的图。对每个第二问列出这组里的反例 | One subset per first question with identical first coefficients. A witness pair inside that subset for each possible second question |
| [adaptive_samples](data/adaptive_samples.csv) | 四个潜在读数、第二项选择、同一路的最近邻与三项最大范数距离 | Four possible readings, choice of middle value, nearest neighbour on the same branch and three-reading sup distance |
| [adaptive_limits](data/adaptive_limits.csv) | 各路首项范围、到分界的余量下界、前一两项类别、最小间隔证书和误差 0.000368 时的重叠对数 | First range, margin bound, counts after one and two readings, certified minimum gap and overlaps at 0.000368 |

最后两张自适应表里的振幅和差值均为整数，乘 $10^{-12}$ 得到物理读数单位。前两项类别数分路统计。`now` 用 30、31、50，`wait` 用 30、40、50。`two_queries` 里只用系数相等来证明无法分开。若首问不在第 3 拍，取保持模 3 余数的 36 张图。若在第 3 拍，则取与 `common_example` 首问系数相同的所有 40 张图。

In the two adaptive tables multiply integer amplitudes, margins and gaps by $10^{-12}$. Group counts are per branch. `now` uses 30, 31, 50 and `wait` uses 30, 40, 50. Equal coefficient lists in `two_queries` certify collisions. For a first question off tick three use the 36 matchings preserving residues modulo three. On tick three use all 40 matchings agreeing with `common_example` on the first coefficient list.

**注意**　相交关系不具传递性。误差盒相交的图对数量不能直接从 720 里减掉来计算“剩余类别”。Pairwise overlap is not transitive. Subtracting the overlapping-pair count from 720 does not yield a number of residual classes.


## 4　随机数与容差 · Randomness and tolerance

使用 `numpy.random.default_rng`。固定种子只保证在相同实现和调用顺序下复现。Seeds assume the same NumPy implementation and order of draws.

| 任务 / Task | Seed |
| --- | --- |
| `slate` 站名 / labels | 535 |
| 六份预报试验 / six prediction runs | 2490–2495 |
| `copper` 舍入 / rounding | 2494 |
| 站距对照 / spacing | $130b+h$ |
| 首拍图编号 / first-graph labels | $34+N+p$ |
| 自适应等价 / adaptive equivalence | 332 |
| 开关配对与扰动 / switching and errors | 79033 |
| 4,356 点随机图 / large shuffles | 9352 |
| 联合谜题 / joint matching and perturbations | 7896 |
| 其他采样间隔 / other sampling rates | 266 |
| 四帧方程 / mixed wave law | 7431 |
| 独立矩阵检查 / matrix audit | 4841 |
| 最低能量比例 / minimum energy | 7395 |

[reproduce.py](reproduce.py) 把浮点数写成 13 位有效数字。比较时除 `copper.json` 允许 $3\times10^{-14}$ 绝对差，其余输入逐字节比较。普通数值栏的容差是相对 $3\times10^{-8}$、绝对 $10^{-9}$。仅 `rollout`、`rounding` 和 `power_check` 中列明的浮点误差诊断栏放宽至相对 $10^{-4}$、绝对 $5\times10^{-7}$，以兼容线性代数库差异。整数与决策仍须一致。九点识别表中从 `oracle_time` 到 `adaptive_limits` 的十张表逐字段严格相等。脚本还在写表前单独检查理论恒等式和误差界，不依赖这些文件比较容差。

[reproduce.py](reproduce.py) writes floating-point values with 13 significant digits. Inputs are byte-compared except for an absolute allowance of $3\times10^{-14}$ on `copper.json`. General numeric comparison uses relative $3\times10^{-8}$ and absolute $10^{-9}$. Only listed diagnostic error columns of `rollout`, `rounding` and `power_check` allow relative $10^{-4}$ and absolute $5\times10^{-7}$ for numerical-library variation. Integers and decisions must match. The ten nine-site tables from `oracle_time` to `adaptive_limits` use exact field comparison. Assertions test theoretical identities and bounds before file comparison.

在九点构造中，舍入中心与真实值逐项相差小于 $2\times10^{-10}$，最大范数距离误差不超过 $4\times10^{-10}$。这里的证书与上面的跨机器文件容差分开。For the nine-site construction the rational-centre error is below $2\times10^{-10}$ per reading, and at most $4\times10^{-10}$ for a sup distance. This certificate is independent of the file-comparison tolerances.

## 5　原始文献 · Primary sources

下列文献解释已有工具。手稿第 31、32 节说明各自在文中的用途。具体装置、选择的参数、全部数据和数值界来自本项目。These references concern background methods. Sections 31 and 32 identify their specific roles. The apparatus, parameters, numerical results and bounds are computed in this project.

1. [Shannon, *A Mathematical Theory of Communication*, introduction](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf#page=1)
2. [Aharonov et al., *Quantum Walks on Graphs*, §3.1](https://arxiv.org/pdf/quant-ph/0012090#page=3)
3. [Aldroubi, Davis and Krishtal, *Exact Reconstruction of Spatially Undersampled Signals in Evolutionary Systems*, §1](https://arxiv.org/pdf/1312.3203#page=1)
4. [Yue et al., *System Aliasing in Dynamic Network Reconstruction*, introduction](https://arxiv.org/pdf/1605.08590#page=1)
5. [*Euclidean geometry in the asymptotic spectrum of tensors*, Euclidean prices theorem, item 1](https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L35-L53)
6. [Cao, Carroll and Michalakis, *Space from Hilbert Space*, equations (13)–(14)](https://arxiv.org/pdf/1606.08444#page=11)
7. [Ho and Kalman, *Effective construction of linear state-variable models from input/output functions*, NASA record 19670049337](https://ntrs.nasa.gov/citations/19670049337)
8. [Mori, *Transport, Collective Motion, and Brownian Motion*, abstract](https://doi.org/10.1143/PTP.33.423)
9. [Burgarth and Maruyama, *Indirect Hamiltonian Identification through a small gateway*, §I](https://arxiv.org/pdf/0903.0612#page=1)
