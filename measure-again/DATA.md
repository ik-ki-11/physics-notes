# 数据与复算 · Reproduction guide

[中文导读](README.md) · [English guide](README.en.md) · [认图 / Mapping](questions-zh.pdf) · [再测 / Measuring again](paper-zh.pdf)

所有数据均为合成实验。没有下载的观测数据，没有随机初态抽样。表中列出的是有限集合的精确枚举、解析式或明确标出的数值近似。交互页的随机按钮只改变示范题面。

All inputs are generated from the stated synthetic models. No external data or Monte Carlo sample enters the tables. Random buttons in the lab select examples only.

## 1　快速核对 / Quick check

在本目录运行，保持 Python 断言开启。Run from this directory with Python assertions enabled.

```sh
python3 -S check.py
```

只需 Python 3.10 以上的标准库。重算接头、固定问卷、容错问卷的九张表，验证十八题充分、十七题不足，重放全部路对证人、等权永久碰撞、三棵决策树和四套信件方案，并检查十问失败表、离线压缩包。快速核对不会重算所有最优性下界。

Python 3.10+ standard library only. Regenerates nine tables, proves the fixed-list bound, checks route and collision witnesses, replays all interviews and letters, verifies the timed ten-question obstruction and compares the zip to the page. This quick pass does not rederive every optimum.

另在环长 3–65 的每种长度用六组权重逐拍传播，核对长篇第 27 节的 378 组三读数公式，包括两组退化端点。As a separate test, direct integer propagation verifies the triples in §27 for lengths 3–65 at six weight choices per length, including both degenerate endpoints.

## 2　完整核对 / Full verification

本次使用 Python 3.13.5 和 [requirements.txt](requirements.txt) 中的版本。完整复算还需要可执行的 C++17 编译器。下面的命令适合 macOS / Linux。可用环境变量 `CXX` 指定编译器。仅复核表格和下界时，Python 第三方包只需要 NumPy 和 mpmath。

Tested with Python 3.13.5. Full verification needs NumPy, mpmath and a C++17 compiler (`CXX`, default `c++`). Matplotlib and the Python Typst binding are only needed to rebuild figures and PDFs.

```sh
python3 -m venv /tmp/physics-measure-env
source /tmp/physics-measure-env/bin/activate
python3 -m pip install -r requirements.txt
python3 -u check.py --full
```

完整检查在临时目录重算全部 29 张 CSV，与仓库逐字节比较。另由有符号回声的 Walsh 变换核对 123,120 项预算和每张图上 1,023 个非空闭路乘积的最早可测时刻。最后穷举两轮信件的下界。最后一步可能需要几分钟，编译产物在临时目录内清理。单独重跑该步用 `python3 -S rounds.py --two`。

The full check recomputes all 29 CSVs in a temporary directory and compares bytes. An independent Walsh transform of signed echoes verifies 123,120 budgets and the first accessible times of the 1,023 nonempty even-degree targets on each wiring. The final two-round proof can take several minutes. Its temporary executable is removed automatically. Run that proof alone with `python3 -S rounds.py --two`.

**重建文件 / Rebuild in place.** 下列命令会覆盖本目录的相应产物。These commands overwrite generated artefacts. The usual checks above do not rewrite them.

```sh
python3 -u check.py --write
python3 figures.py
python3 build.py
```

`--write` 写数据表，不替代两轮下界验证。`build.py` 用 [theme.typ](theme.typ)、[paper.typ](paper.typ)、[questions.typ](questions.typ) 生成四份 PDF，用数据表更新 [lab.html](lab.html) 并将完全相同的单页打包成 [experiment.zip](experiment.zip) 的 `index.html`。复算图文需相应字体，图、PDF 不要求跨平台字节相同。

`--write` regenerates tables, without rechecking the C++ bound. `build.py` produces both language editions of both essays and refreshes the embedded lab data and zip. On macOS the manuscript defaults are Hiragino Sans GB, Songti SC, Arial and Menlo. Elsewhere set `NOTES_CJK_SANS`, `NOTES_CJK_SERIF`, `NOTES_LATIN_SANS` and `NOTES_MONO` to installed font family names. The plotter also detects Noto Sans CJK SC and Source Han Sans SC. Fonts and renderers can change figure and PDF bytes.

## 3　不混用的三种实验 / Three distinct experiments

[model.py](model.py) 中 `map` 是九位字符串，首位的零不能省。上环顶点 $i$ 的下环编号是 $\rho(i)$，固定 $0,3,6$。A–I 是上环的九条边，J–R 是下环各编号到下一编号的边。边掩码从最低位 A 到最高位 R。同一条边走偶数次相消。点号 `.` 是空路或空集。用文本方式读 `map`、`reply`、`archive`、`vertices`，防止电子表格吞掉前导零或把正负号当成公式。

Read maps and reply strings as text, preserving leading zeros. Numeric mask bit 0 is edge A. The dot is an empty path or set. Do not interpret sign strings as spreadsheet formulas.

| 协议 / Protocol | 变化的对象 / Variables | 实际读出 / Readout |
| --- | --- | --- |
| [两拍接头 / Relay](ring.py) | 每个接头只选两种九点接线之一 / one of two wirings | 三站的奇模式 / odd station mode |
| [可选路 / Routing](atlas.py) | 给定地图，原始十八个边符号自由 / free edge signs on a given map | 一次总能量 / one total intensity |
| [自然分流 / Ordinary echoes](station.py) | 不可选路，边符号自由，地图可给可不给 / unknown signs, wiring given or hidden | 原点有符号振幅 / real signed return |

短篇研究的是第二行**能否**保证完成任务。实验室知道地图，访谈者只从可行性回答中学习地图。答复与真实符号无关。没有假定访谈者能直接观察所有世界。每个问题分别允许指定的查档次数。协议计算的是答复位数，不把问题长度、计算时间或能量算成零位通信。

The short essay asks a lab knowing the map about the feasibility of row two. Each question gets its own file allowance. No sign value is delivered. The price counts reply bits only, separately from question lengths, time, computation and experimental energy.

## 4　只问能不能 / Interview certificates

[questions.py](questions.py) 枚举每张图的 1,024 个偶度边集。先选树外 I–R 的十位，再按树 A–H 补齐。非空边集的最早时间是其中各边两端到 0 的距离之和加一的最大值。把每道题的回答存成一个 720 位集合，空列和全满列不产生切分。同一个回答集合只用一份。

The ten off-tree bits determine the even-degree support uniquely. For an edge with endpoints $u,v$ its round-trip cost is $d_u+1+d_v$. A target's threshold is its maximum edge cost. Across all maps 14,783 nonempty products can be feasible somewhere. There are 4,751 distinct nonconstant answer columns when deadlines are allowed.

| 表 / Table | 怎样核对 / How to read |
| --- | --- |
| [capabilities](tables/capabilities.csv) | 允许不超过给定时限的所有问题后，等价类数、单例数、最大组。Classes, singletons and largest class using all deadlines up to the cap. |
| [trees](tables/trees.csv) | `mode` 分 `plain`、`clock`、`file`。各从 `node=0` 起，按回答跳到 `yes` 或 `no`，至 `leaf`。Untimed questions use T=9, equivalent to unlimited time. Child counts retain the number of candidate maps. |
| [lengths](tables/lengths.csv) | 三棵树每个深度的叶数。Leaf-depth counts for those trees. |
| [ten_limit](tables/ten_limit.csv) | 枚举第一问后两边各不超过 512 的五种列。在较大支上枚举两边各不超过 256 的第二问。末两列为每个子组的最小较大孙支。At least one exceeds 128. Blank second question means even the second cut fails. |
| [clocks](tables/clocks.csv) | 2 至 9 中预选两种或三种时限。`twins` 表示有两张图不可分，`tree` 表示完整决策递推。Only menus 4/5/8 and 4/5/9 meet depth eleven among these menus. |
| [fixed](tables/fixed.csv) | 18 题题名是列头，1 表示能。Each row of the fixed questionnaire is unique. |
| [obstacles](tables/obstacles.csv) | 两张图在 69 个代表问题中只会被该行 `tests` 分开。Each row must be hit at least once. Witnesses are original wirings. |
| [batches](tables/batches.csv) | `limit` 是 1、2、3、6 轮方案。各从节点 0 开始，将 `tests` 全问完，在同一方案里找 `parent` 等于当前节点且 `reply` 是整封回信的子行。`bits_used` and `rounds_used` are cumulative on entry. A leaf has one map. |
| [pairs24](tables/pairs24.csv) | 每一对图只在所列题目上有分歧。51 道各出现两次，18 道不出现。Each of the 69 classes separates either two or zero of these pairs. |
| [reliable](tables/reliable.csv) | 五份固定问卷。题名每出现一次就计一位。末行不重复。Each occurrence counts separately. The last list has no duplicates. Columns closest1 and closest2 certify the stated minimum distance. |

**固定问卷。** [fixed.py](fixed.py) 直接按平行或补三角形计算所有 153 种双边问法，留下 69 个非恒定且互异的回答列。对每对地图取所有不同答复所在的列。下界只用至多九个选择的行，去重保留极小集。逐行分支试选题，互不相交的未满足行数超过余量即剪枝。只在下界删约束。上界在全部地图上直接检查。

**Fixed list.** The hitting-set lower bound relaxes the instance to 887 necessary rows. At each branch pick the first selected member of a short row. Forbid its earlier options in the later branches. A disjoint packing larger than the remaining allowance rules out that branch. The eighteen-question upper bound is tested on every map.

**轮次。** [rounds.py](rounds.py) 以剩余候选、题数和轮数递推。一封信内不许改题，每个回答组都要在剩余预算内成功。若前 $j$ 题已有一组超过 $2^{d-j}$ 张，任何含这个前缀的固定问卷都不行。六轮上界额外偏好等深叶子。五轮、十题的不可行性验证关闭该偏好，穷举所有有用的分批。

**Two rounds.** [two_rounds.cpp](two_rounds.cpp) gets 69 exact columns from `rounds.py`. No symmetry reduction is assumed. For a twelve-bit budget, first lists of lengths 1 through 8 surviving prefix capacity and removal of prefix-redundant questions number 69, 2,346, 51,555, 479,579, 1,434,090, 1,116,575, 125,184 and 228. Longer lists do not survive. Each opening fails on some reply group whose remaining fixed list cannot distinguish it. All operations are on finite sets. The constructive first letters for one, two, three and six rounds are stored in `OPENING`. The corresponding worst cases are 18, 13, 11 and 10. Four and five rounds inherit the eleven-bit value by monotonicity.

**错误和擦除。** [reliability.py](reliability.py) 中的问卷由整数优化找出，证明和复算只用整数。对每份问卷，核对 258,840 对图。若容许最多 $e$ 次反转和 $u$ 次已知位置的擦除，所需最小距离为 $2e+u+1$。距离 2 和 5 的问卷可拼接，达到第 25 节的下界 $12d$。距离 3 若用 36 题，则 24 行的和都恰等于 3，另 18 列必为零。把后者从 887 条必要约束中删去，去重、删超集，余 398 条。传播整数上下限，在无法收紧时分支，2008 个节点排除等号。

**Slips and erasures.** Integer optimisation supplied the witnesses. Verification uses only integers and checks all 258,840 pairs for each list. The distance-2 and distance-5 lists concatenate to achieve $12d$ for all positive distances except 1 and 3. At length 36 and distance 3, all 24 selected row sums must equal 3, forcing 18 unused columns to vanish. Removing them from the 887 necessary constraints and keeping minimal sets leaves 398 lower bounds. Propagation and branching on every remaining integer value rule out equality in 2008 nodes.

**持续错误。** 同一类的定义是对 720 张图有相同的正确答复列。若某一类会始终反向回答，重复问这一类不增加保障。必须区分三类的图对强制选出 30 种题。对仍需 $r$ 项的行，任删 $r-1$ 个候选，留下的集合仍须命中。保留 309 条极小约束后，沿用固定问卷的搜索，6214 个节点排除再选 18 题。表中 `once` 是 49 题的上界。37、49、60 都是固定一封信的最少题数。允许两种持续错误的反例则适用于任意轮数。

**Persistent faults.** A class consists of all questions sharing one ideal column on the 720 wirings. If one class always answers backwards, repeating it provides no guarantee. Pairs separated by only three classes force 30 tests. For each row needing $r$ more hits, delete any $r-1$ options and require a hit in each residual set. This gives 309 minimal rows. The fixed-list search excludes 18 additions in 6214 nodes. The last list attains 49. The 37, 49 and 60 minima apply to a single letter. The impossibility under two persistent faults applies to any number of rounds.

## 5　能量表与回声 / Energy and echo data

| 表 / Table | 内容 / Meaning |
| --- | --- |
| [relays](tables/relays.csv) | 两种接线、两个旋转日程、三个入射基向量。`old` uses the double angle on tick two. `square` uses two quarter turns. Port values include the known minus sign. |
| [nine](tables/nine.csv) | 九格档案的 512 种符号选择。Four path signs, number of bright ports, last entry and total product. |
| [energy](tables/energy.csv) · [depth](tables/depth.csv) · [scaling](tables/scaling.csv) | 能量除以绝对误差的严格门槛。`T` is layers, not raw ticks of the two-tick relay. `bits` counts ordered-bin indices. `scaling` compares selected file lengths and bit budgets. |
| [frontier](tables/frontier.csv) | 720 张图 × 9 个时限，每行的 `k0` 至 `k18` 是交叉项数 $b$。−1 表示无解，0 表示不用表，正数需 $b+1$ 档。`returns` includes the waiting arm. |
| [distribution](tables/distribution.csv) | 各时限、查档额度和成本的地图张数。Counts by deadline, allowance and cost. |
| [plans](tables/plans.csv) · [returns](tables/returns.csv) | 每次所需档案格数下降时的 $2b$ 条臂和余边。`returns` gives each of the 22 distinct masks on each highlighted map at T=5. |
| [echoes](tables/echoes.csv) | 等权时最早可判的整段前缀终点。−1 表示永远不可判。For finite times the pair agrees through the previous tick. For −1 the two series agree through tick 17 and hence forever. |
| [fourier](tables/fourier.csv) | 指定拍的闭路条数和截至该拍的不同支持数。Number of closed walks at that tick and distinct cumulative supports through that tick. |
| [ratios](tables/ratios.csv) | 互素权重和不超过 7，第九拍的最小异号分子差。`ambiguous_maps` counts within-map failures even on the unknown-map row. `runs` counts contiguous labels across all maps, −1 if impossible. |
| [adc](tables/adc.csv) | 固定 $3:4$，区间 $[-1,1)$ 等分，0 起编号。Mixed bins and a witness pair for each resolution where they occur. |
| [gaussian](tables/gaussian.csv) | [noise.py](noise.py) 用 70 位工作精度算密度交点和正态分布函数。Numerical thresholds, mixture risk, nearest-level risk and advantage. These are not interval-certified constants. |

自然回声的状态编号先把上环 A–H 的符号换为正。I 为最低位，R 为最高位，1 表示负号。每张图剩 1,024 个代表。全部枚举 $720\times1024$ 种。此处只在闭路量上约去局部相位，原始档案有自己的参考相位。`station.py` 中的矩阵幂分子用有符号 64 位整数，行绝对和界在乘法前检查。个别证人另用 Python 任意精度整数直接传播。

For echo IDs fix A–H positive by vertex phase choices. I is the low bit and R the high bit. A set bit means negative. Each map has 1,024 representatives. Closed products and source returns are invariant under this convention. Raw archive entries retain calibrated phases. The matrix powers use checked 64-bit bounds, and selected witnesses are propagated again using arbitrary-precision Python integers.

## 6　分流器校准 / Calibration

[calibration.py](calibration.py) 令上环份额为 $3/7+u$，下环份额为 $4/7-u$，同一次发射内保持不变。不同候选的偏差可不同。取 $P(u)=14^9 y_9$，所有多项式系数都是整数。第九拍自然回声的读出误差按实际归一化振幅计。

The stationary splitting ratio can differ across candidate worlds. All polynomial coefficients refer to the numerator $P(u)=14^9 y_9$. Readout tolerances are in normalised amplitude units.

| 表 / Table | 内容 / Meaning |
| --- | --- |
| [competitors](tables/competitors.csv) | 1,596 对名义中心，初始差为 8、12 或 16。`slack` is the exact linear gap above the extremal comparison at $H=2.53\times10^{-9}$, before the common quadratic allowance. |
| [extremes](tables/extremes.csv) | 四个中心的 20 个配置及各自完整多项式。Coefficients in ascending powers of drift. |
| [gap_polynomial](tables/gap_polynomial.csv) | 两个极端候选向内靠近时的 $G(h)$。Exact closing polynomial. |
| [calibration_root](tables/calibration_root.csv) | 首个正根两侧的有理数。Opposite signs, bracket width below $10^{-32}$. |
| [calibration](tables/calibration.csv) | 采样显示严格误差门槛 $G(h)/(2\cdot14^9)$。A zero entry means a collision even for an exact meter. The proof covers the whole interval independently of the plotting grid. |

证明、数值和资源各有限制。文中的图不声称来自真实天文观测。The figures describe these models only. They are not measurements of an astronomical system.
