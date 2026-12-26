# 只敲一次 · 数据与复算 / One knock · Reproduction

[中文导读](README.md) · [English guide](README.en.md) · [中文 PDF](paper-zh.pdf) · [English PDF](paper-en.pdf) · [双语排版源文件 / Source](paper.typ)

从仓库的 `one-knock/` 目录运行。新数据全部来自离散模型。表里的九位数是字符串，首位为零。误判率以概率存储，乘 100 才是百分数。CSV 只展示舍入值，临界不等式在舍入前核验。

Run from `one-knock/` inside the repository. All new data are synthetic. Read nine-digit labels as strings with a leading zero. Probabilities in the CSVs are fractions. Critical inequalities are checked before rounding the display values.

## 1　从一条记录开始 / Start with one report

```sh
python3 -S observer.py adc 12632 18835
python3 -S observer.py adc 12632 18834
python3 -S quick.py
```

前两行输出 `021384675`、`081345627`。第三行不导入本文计算模块。它把两条轨道按各自格号储存，正向传播带符号整数，逐一检查固定方案的 252 种安排、两份证明中每个闭方格的顶点，再用条件正态积分核对概率。最后这一项是数值复核。严格积分界见 [gaussian.py](gaussian.py)。

The two labels should be `021384675` and `081345627`. [quick.py](quick.py) imports no study modules. It stores the two tracks in separate slot orders, propagates signed integers forwards, checks all 252 schedules and directly tests all four corners of every certified square. Its conditional normal integral is a numerical cross-check. The validated integral uses [gaussian.py](gaussian.py).

[observer.py](observer.py) 只读协议与预报，不读取真图。`adc` 输入两格无符号整数，按格中心做精确整数比较。其他模式输入第 5、6 拍的原始振幅，使用浮点演示判决，恰在边界附近请以证明中的定义为准。实验的方向向量统一缩放到长度 $\sqrt E$，明确列出整数振幅的两行除外。

The decoder uses no answer key. Mode `adc` compares bin centres by exact integers. Other modes take two raw amplitudes and implement the rules in floating point. Near a boundary, the mathematical definitions take precedence. Rescale direction vectors to length $\sqrt E$ except for the explicitly integer pulse.

| 模式 / Mode | 激励 / Pulse or direction | 接收 / Port | 判法 / Rule |
| --- | --- | --- | --- |
| `adc` | $(-1160,2320,-1798)$ | $P_0$ | 两个 15 位码，格中心最近点 / 15-bit bin centres |
| `integer` | 同一整数脉冲 / same integer pulse | $P_0$ | 未量化，最近点 / nearest raw mean |
| `white` | `PULSE` in [settings.py](settings.py), $E=8\,349\,627$ | $P_0$ | 七个分数修正 / seven score offsets |
| `heads` | `FLIP_PULSE`, $E=5\,430\,000$ | $P_0$ | 13 条特殊分界 / 13 shifted bisectors |
| `tails` | $(u_1,u_2,u_0)$ from `heads` | $P_2$ | 平移后还原图号 / undo the relabelling |
| `unknown` | `LAUNCH` in [correlated.py](correlated.py), $E=15\,000\,000$ | $P_0$ | 方差上界与逐对表决 / variance-aware duels |

以上各行均只在第 2 拍加倍转角，先选操作再发射。`heads` 和 `tails` 只有作为一枚独立公平硬币的两面，才有逐图 5% 保证。发射前固定真图，实验者与解码者共享这枚硬币。硬币结果不算一项额外的宇宙观测。

All six modes double tick 2 only. The 5% claim for `heads` and `tails` holds for their fair mixture. Fix the truth first. The independent design bit is shared with the decoder and is counted separately from physical observations.

## 2　完整复算 / Full verification

发布时使用 CPython 3.13.5，计算依赖锁定在 [requirements.txt](requirements.txt)。下列安装步骤需要能取得依赖。安装后计算、复核和作图都能离线进行。保留 Python 断言，避免 `-O` 和 `PYTHONOPTIMIZE`。

The release used CPython 3.13.5 with the pinned [calculation dependencies](requirements.txt). Package installation needs access to those wheels. Calculation, checking and drawing then run offline. Leave Python assertions enabled.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python reproduce.py --check
python reproduce.py --check --renew
python crosscheck.py
```

- [reproduce.py](reproduce.py) 默认在临时目录重算 29 张表，读入并逐格验证两份方向证书。加 `--renew` 会先重新搜索，再验证发布的证书。若要替换本地发布表和两份压缩文件，才用 `python reproduce.py --write`。
- [crosscheck.py](crosscheck.py) 是另一份数值复核。它独立构造平移和配对矩阵，用级数倍增求平稳协方差，用整块历史协方差直接求条件方差，并逐一核对 5,760 个协方差映射。发布环境测到的最大单行差约为 $1.17\times10^{-7}$，解析预算为 $2.3\times10^{-6}$。
- 浮点只用于搜索、演示和另行复核。不同平台可能找到不同的有效划分或近似右逆。验证以整数不等式和有界误差为准。保留的近似列除逐字一致外，也接受相对差 $2\times10^{-11}$ 或绝对差 $10^{-18}$。这些容差只用于比较展示表，不能放松证明断言。

The default rebuilds 29 tables in a temporary directory and replays both published covers. With `--renew` it also searches afresh. Only `python reproduce.py --write` replaces the tables and compressed files. The separate numerical audit constructs the shifts independently, sums the stationary series by doubling and conditions directly on the entire history. It compares all 5,760 sensitivity maps. The largest measured row difference was about $1.17\times10^{-7}$ against an analytic allowance of $2.3\times10^{-6}$.

Alternative valid covers or approximate right inverses can occur across platforms. The display comparison tolerates relative differences up to $2\times10^{-11}$ or absolute differences up to $10^{-18}$ on approximate columns. Those tolerances never relax a proof assertion.

**目录外的输入 / Inputs outside this directory**

- 完整计算只从上一篇读取 [minimax.csv](../quiet-sky/tables/minimax.csv) 的 `i,j,exact_correlation,exact_weight`。表中的长分数按精确有理数处理。这里不用旧文生成程序。[取用时的版本](https://github.com/ik-ki-11/physics-notes/blob/a44300e1dc6e9f0c3cfc7c806d68012fbb954bac/quiet-sky/tables/minimax.csv)
- 手稿第 27 节另引 [six-map table](../hidden-worlds/data/two_numbers.csv) 的六行作手算。第 28 节的两个例子分别来自 [gravity-from-data](../gravity-from-data/README.md) 和 [common-dynamics](../common-dynamics/README.md)，未重做真实观测拟合。

The only external file read by full computation is the rational witness in the previous note’s [pinned table](https://github.com/ik-ki-11/physics-notes/blob/a44300e1dc6e9f0c3cfc7c806d68012fbb954bac/quiet-sky/tables/minimax.csv). The six-row check in §27 is by hand. Section 28 discusses two earlier examples without refitting their observational data.

## 3　实验和索引约定 / Model and indexing

[apparatus.py](apparatus.py) 按字典序排列六个非测站格的置换，程序下标从零起，读者看到的是九位图号。状态顺序为正向上轨、正向下轨、反向上轨、反向下轨，每组按上轨地点 $x=0,\ldots,8$ 存放。$P_0,P_1,P_2$ 在 0、3、6。每个读出行有四个 $1/2$，激励用转置。先转后走，最后衰减。普通旋转的 $(c,s)$ 为 $(99,20)/101$，加倍旋转为 $(9401,3960)/10201$。衰减 $r=97/100$。

Permutations use lexicographic order with zero-based program indices. The 36 channels are positive upper, positive lower, negative upper, negative lower, each ordered by the upper site. Each sensor row has four halves. Injection uses its transpose. Rotate within direction, advance by one on each track, damp by $r=97/100$. The ordinary and doubled cosine-sine pairs are $(99,20)/101$ and $(9401,3960)/10201$.

$$
F_t=rU_t,\qquad z_0=x_0+C^\top u,\qquad z_t=F_tz_{t-1}+\xi_t,\qquad y_t=Cz_t+\nu_t.
$$

白源实验里 $x_0\sim N(0,I)$，各拍新驱动为 $N(0,(1-r^2)I)$，读出噪声为 $N(0,0.08^2 I)$，所有输入独立。背景一直运行。共用 $\sigma^2=629/625$。单步走不到任何测站，故第 5、6 拍的噪声独立。未知波源实验改用协方差 $(1-r^2)W$，实验前已在普通转角下平稳，不能沿用单位初始协方差。

In the white experiment the initial background is standard Gaussian. All innovations and readout errors are independent across time and from each other, with the covariances above. Stationarity survives angle changes in this case. No station connects to any station in one step, so the fifth and sixth noise samples are independent. With correlated innovations, initialise at the stationary covariance for the ordinary turn.

### 理想响应与五拍证据 / Exact responses and the five-tick obstruction

[atlas.py](atlas.py) 将候选读数写成整数行乘发射向量再除以公分母。有一次加倍落在前 $k$ 拍时，分母 $D_k=4\cdot100^k\cdot101^{k+1}$，否则最后一项为 $101^k$。比较相等只用整数。下表的简单发射是 $(1,-2,-1)$。两拍通分至

$$
D=D_6=428854140842804000000000000.
$$

The denominator includes both port factors and all damping and turn factors. Integer comparisons determine exact ties. For the second pulse, start just after tick 1, so the first turn it experiences is doubled. Total charged input energy is the sum of the squared input norms.

| 表 / Table | 行 / Rows | 读法 / Meaning |
| --- | ---: | --- |
| [alphabet](tables/alphabet.csv) | 12 | 每拍不同响应行数、简单发射的不同答案数、最大同答组、分母和正间距。首拍无正间距，以零记 / row counts, symbols, ties, denominator and gap |
| [code](tables/code.csv) | 720 | `five,six,stored_sum,two_pulses` 除以 $D$，`eight,twelve` 各除以当拍分母 / exact numerators |
| [ties](tables/ties.csv) | 45 | 8 拍的 36 张和 12 拍的三个三元组 / all nontrivial ties at 8 and 12 |
| [compression](tables/compression.csv) | 3 | 单位激励最小间距为 $\sqrt{\text{gap2_num}/\text{norm2}}/D$ / minimum gap per unit input |
| [prefix](tables/prefix.csv) | 48 | 第一次提问的同答组及每个后续问题仍分不开的一对 / adaptive two-query witnesses |
| [masks](tables/masks.csv) | 252 | `switch=0` 不加倍，`other=1` 表示第二站不同。239 次同律，5 次亲和度界，8 次须覆盖 / collision, affinity or direction test |

把转角写成 $c_t I+s_t J$，逐拍选 $I$ 或 $J$。五拍检查给出完整的带符号路径系数。七种加倍安排下的固定实验则需要检查两项均值和一项互协方差。时刻相同、站点不同，互协方差为零。异拍用中间那段传播。五个亲和度见证各自的相关系数绝对值都小于 0.16，足以同时用于固定实验和公平硬币的下界。

For the prefix check each word of identities and signed quarter turns gives a separate coefficient. For Gaussian laws compare the two mean rows and one cross-covariance. In the five affinity cases the absolute correlations of both named witnesses are below 0.16. This stronger check also excludes them from either branch of a fair design.

## 4　高斯检验与两份方向证书 / Gaussian tests and two covers

给固定设计，前六拍至多一次加倍。两项理想实读数预先选定。首站经平移可设为 $P_0$。同一时刻只允许不同站。反射可以交换其余两站。这里只用对称性减少方案数，每张有标记的图仍单独考核。

For a deterministic schedule, double at most one of the first six turns and select at most two distinct scalar samples in advance. A translation moves the first port to zero. Reflection interchanges the other two choices. This symmetry reduces designs only. No truth is dropped.

- 固定方案所需预算 $8\,349\,626<E_*\le 8\,349\,627$。只剩 8 种安排。均值经 $\sigma$ 标准化后，距离 $d$ 的二选一最坏错误为 $Q(d/2)$。另有三张图的联合障碍，详见手稿第 33–34 节。
- 一枚公平硬币的预算 $5\,409\,774<E_*^{\rm coin}\le5\,430\,000$。每一面上，每张图都须满足错误率至多 10%。图 `084327651` 在平移、反射下不变，至少一面还须对它达到 5%。只需证这一面不存在。涉及这张图的两点检验改用 $\Phi^{-1}(0.90)+\Phi^{-1}(0.95)$。
- The deterministic proof uses a binary obstruction and a weighted three-label obstruction. For the fair mixture each branch separately must achieve 10% and at least one must achieve 5% on `084327651`. This invariant label survives the schedule reduction. The necessary gap for a pair containing it on that branch is the sum of the two corresponding quantiles.

### 为什么有限张表能排除连续方向 / From finitely many squares to all directions

[cover.py](cover.py) 取绝对值最大分量所在轴，将其缩放到 1。其余两分量在 $[-1,1]^2$ 中，按轴的循环顺序排列。根结点 $(x,y,h)=(0,0,1)$，子结点为 $(2x\pm1,2y\pm1,2h)$。在每个闭格，分子用凸性取四角最大，分母取最小。对响应 $M_i/D$，用交叉相乘后的整数不等式检查

$$
d_{ij}^2 \le
\frac{625E}{629D^2}
\frac{\max_{a,b\in\{-1,1\}}\|(M_i-M_j)(h,x+a,y+b)^\top\|_2^2}
{h^2+\max(|x|-1,0)^2+\max(|y|-1,0)^2}.
$$

Normalize a largest component to 1, cycling coordinates accordingly. Each root covers a closed square. Bound the convex numerator by its largest vertex and minimise the denominator independently. Each leaf names the pair or triple to test. The proof uses integer comparisons after clearing denominators. NumPy filters only propose witnesses.

| 证书 / Witness | 顺序与门槛 / Thresholds | 核对结果 / Replay |
| --- | --- | --- |
| [squares.bin.gz](tables/squares.bin.gz) · [cover.csv](tables/cover.csv) | $E=8\,349\,626$，普通对 3.2897072539，三角形三边 3.289734、6.798、6.234 | 221,980 nodes, 166,459 binary leaves, 32 triples, depth 30 |
| [coin.bin.gz](tables/coin.bin.gz) · [coin_cover.csv](tables/coin_cover.csv) | $E=5\,409\,774$，普通对 2.5631031310，含指定图的对 2.9264051924 | 249,528 nodes, 187,152 binary leaves, depth 32 |

压缩前每结点三字节，大端无符号，先根遍历。外层依次为加倍拍 2、3、5、6，第二站 0、1，最大分量轴 0、1、2。零值四分，孩子顺序 $(-,-),(-,+),(+,-),(+,+)$。1 表示固定方案的三元组，按零基下标 489、659、26 循环取边。其余值为 $2+720i+j$，$0\le i<j<720$。验证器必须正好耗尽所有字节。

Each decompressed stream consists of 3-byte big-endian nodes in preorder. Loop over doubled tick (2, 3, 5, 6), second port (0, 1) and axis (0, 1, 2), axis fastest. Zero splits into the four sign combinations above. One means the fixed-design triangle (489, 659, 26) in cyclic edge order. Other codes are $2+720i+j$. Both checkers enforce full stream consumption.

### 风险怎样算 / Comparing probabilities

用 [settings.py](settings.py) 中的精确整数方向和十进制常数。令 $m_i$ 为标准化均值，得分 $-\|Y-m_i\|^2/2+b_i$。真图 $i$ 输给 $j$ 的概率是 $Q(d_{ij}/2+(b_i-b_j)/d_{ij})$。一个对手给一条半平面。三元组中两个输区有交集，按 [Plackett 的相关系数公式](https://doi.org/10.1093/biomet/41.3-4.351) 积分，扣掉一次。其余对手用并集界。对比三角形的先验正比于 $\exp(b_i)$。手稿第 33 节证明用边长上界放大三角形的合法性，相关背景见 [Corradini 和 Strokorb，式 (5) 及定理 4.7](https://orca.cardiff.ac.uk/id/eprint/167111/4/s10687-024-00486-0.pdf#page=21)。

[gaussian.py](gaussian.py) uses integer directions, rational squared distances and 144-bit Arb balls. For two losing half-planes in the designated triangle, subtract their intersection once. Integrate the bivariate normal correlation derivative from independence to the cosine of the vertex angle. The implementation uses [validated quadrature](https://arxiv.org/abs/1802.07942). The comparison triangle uses priors proportional to $\exp(b_i)$. Section 33 proves monotonicity in squared distances by Gaussian interpolation. Far pairs beyond 20 standard deviations contribute at most $719Q(9)$ per row for the fixed score rule, or $719Q(10)$ for the fair-coin bisectors.

| 表 / Table | 行 / Rows | 读法 / Meaning |
| --- | ---: | --- |
| [line](tables/line.csv) | 25 | 振幅 86 至 110，三张共线图的三种误差 / binary, uniform and protected-middle risks |
| [binary](tables/binary.csv) | 12 | 在下端预算检查全部 258,840 对后，保留最短 12 对 / shortest gaps for the binary-only design |
| [triangle](tables/triangle.csv) | 6 | 放大三角形和实际上界三角形。`joint` 是两次输掉的交集 / enlarged and constructed triangles |
| [decoder](tables/decoder.csv) | 720 | 上端设计，标准化坐标、修正、最近邻、整行上界 / fixed score decoder and row bounds |
| [coin](tables/coin.csv) | 720 | 图号、平移后图号、正面标准化坐标、两面及平均上界 / two conditional bounds and their mean |
| [coin_cuts](tables/coin_cuts.csv) | 13 | 特殊分界距第一张预报的标准化距离为 `threshold_x10000` 除以一万 / distance from the first endpoint |

[coin.py](coin.py) 在反面用 $P_2$ 接收。令 $T\rho(x)=\rho(x-3)+3\bmod 9$，则反面真图 $\rho$ 的预报恰好是正面 $T\rho$ 的预报。算完逐对胜负后，选赢过所有其他候选者的图。若没有，就选字典序第一张。反面在此之后用 $T^{-1}$ 恢复图号。只要真图赢遍所有对手就不会错，因此每行相加仍给出上界。

On tails, cycle the pulse and use $P_2$. The identity above is checked by integer propagation on all maps. Use the heads comparison table on the relabelled maps and undo the translation. An undefeated label wins. If there is none use the first label in the working coordinates. The fallback cannot spoil a correct undefeated truth.

## 5　有限刻度与报告 / The detector

[practical.py](practical.py) 给出 15 位等宽量化器，范围 $[-1024,1024)$，越界饱和，格中心 $(2j-32767)/32$。真衰减在整个实验中固定，真实角度按拍指定，满足 $|r'-r|+|\theta'_t-\theta_t|\le2\times10^{-6}$，角以弧度计。驱动方差同步改为 $1-r'^2$。两坐标均值漂移范数与舍入误差相加小于 0.094。越界单计 $4Q(16)$。

[adc.py](adc.py) 在标称参数下按整数比较每个格中心的距离，精确平手选小编号。每轴距均值 10 以内，固定第一格，第二格的胜区是一段整数区间。被截去的格在任一轴至少偏离 $10-1/32>9\sigma$，每图遗漏小于 $4Q(9)$。720 张全对概率的截尾误差至多 $720\cdot4Q(9)$，另有球算术和 CSV 显示舍入。极小概率行可能只显示截尾上界。

In the drift test the actual damping is constant, each actual angle is fixed in advance and the isotropic bath tracks the actual damping. Combine the rotation and damping deviations as above. The nominal computation exactly compares squared distances at bin centres, with smaller index winning ties. Integrate vertical strips within 10 raw units of each mean on each axis. The missing mass per map is bounded by $4Q(9)$, including clipping. The product changes by at most the sum of those allowances. Tiny entries can show the truncation bound alone.

| 表 / Table | 行 / Rows | 读法 / Meaning |
| --- | ---: | --- |
| [integer](tables/integer.csv) | 720 | 原始预报、分子、最近邻及含漂移上界 / integer pulse, divide `num5,num6` by $D$ |
| [nominal](tables/nominal.csv) | 720 | 无标定误差，含量化，逐图误判 / nominal quantised risk estimates |
| [scores](tables/scores.csv) | 1 | 总错误数期望、全对概率、最大单图误判和截尾 / sweep summaries |
| [reports](tables/reports.csv) | 720 | 打乱顺序，两格原始码 / shuffled raw ADC codes |
| [answers](tables/answers.csv) | 720 | 按报告号连接，含真图和前两名 / answer key, nearest two and distances |

[demonstration.py](demonstration.py) 以 20261226 为固定种子，按图号字典序，从已证明的二维独立高斯边缘律直接抽样，再打乱。每张图一次，图与图独立。第 211 份是两名距离之差最小的一份，选择发生在评分之后。无需把这次全对当作风险界的证据。

The example uses Python’s `Random(20261226)`, draws the proven two-dimensional marginal law once per map in label order and shuffles the results. Selection of report 211 by the smallest distance margin was retrospective. This run illustrates the decoder. The probability guarantee comes from the bounds.

## 6　两张伪装图 / The matched pair

甲 `012378645` 与乙 `015372648` 用固定普通转角。甲的 $W=I$。乙采用旧表给出的 $W$ 时，三站平稳高斯输出同律。[twins.py](twins.py) 在有理数上核对正定性、平稳方程、前 72 个时滞和行空间见证。两系统直和的特征多项式把核对延至所有时滞。第 0 组每三拍封闭一次。组内对称矩阵有 78 个独立分量，三个组的组内非对角相关共有 198 个。只要求时滞 0、3、6、9 就产生秩为 27 的必要方程。跨组相关无法改变这些约束。旧表的对偶向量给出最大绝对相关的下界，表中原解达到它。

For the ordinary constant turn, A uses identity source covariance. The earlier witness for B passes exact tests of positive definiteness, stationarity and 72 lags. The 72-dimensional direct sum then gives all lags by recurrence. The rank-27 necessary system for 198 within-block correlations ignores cross-block entries legitimately because the selected lags are multiples of three. The old rational primal and dual meet at about 0.1796218060276.

[另一种实验](tables/variance.csv) 中乙只需满足绝对相关上限 0.18。每站读出方差可由 $K=F_B^\top K F_B+(1-r^2)cc^\top$ 和 $\operatorname{tr}(KW)$ 算出，另加读出方差 0.0064。1、2 号站取每个非对角元的符号就能同时取满该站的上界，两个站各有自己的最优波源。0 号站只需一个方差更大的可行例。手稿第 41 节用似然比接受区间给出最优能量的隐式方程，单阈值成本和一个稍低的不可行成本给出显式窄区间。

When B may use any correlation matrix with absolute off-diagonal entries at most 0.18, each of ports 1 and 2 attains its individual variance upper bound with a sign choice. The two sources need not coincide. Port 0 uses only a witness. Section 41 gives the implicit optimum via a likelihood-ratio interval. A one-sided rule supplies a nearby sufficient design.

[memory.py](memory.py) 只处理固定伪装。时间零的旧帧取在注入之前，每帧三站。无旧记录、任意一项旧读数、连续旧帧是三种不同预算。条件方差递推用 640 位球算术，从无旧信息和初态全知两端各迭代 64 次。末次两端夹住无限历史最优值。表中能量都允许选择最好的三站脉冲方向。

History is priced only for the fixed disguise. Frame zero is taken immediately before injection. A full frame contains three readings. One old scalar is a different allowance. The two 640-bit recursions start respectively with no previous information and exact earlier state knowledge. After 64 three-tick updates they bracket the optimum with unlimited history.

| 表 / Table | 行 / Rows | 读法 / Meaning |
| --- | ---: | --- |
| [echo](tables/echo.csv) | 96 | 时滞 0–95，精确 $d_k$、最佳间距和 1 号站单位激励预报 / echo coefficient, gain and means |
| [pair](tables/pair.csv) | 6 | 第 21 拍均值、中点与单阈值风险 / mean shifts and single-threshold costs |
| [sources](tables/sources.csv) | 594 | 三站各自的核与波源符号，按通道下标 / kernels and source witnesses by port |
| [variance](tables/variance.csv) | 3 | 非对角总量、保留量、信号方差与含读出噪声的标准差 / variance checks |
| [memory](tables/memory.csv) | 65 | 连续帧数、有效帧数、两时刻成本、最优值和全知下界 / contiguous history, costs and oracle lower bound |
| [single](tables/single.csv) | 12 | 只许一个旧数时最省的 12 项，`age` 表示第几拍以前 / best single-history choices |

## 7　允许未知空间相关 / Unknown spatial correlations

对每张图允许不同的 $W\succeq0$，对角为一，非对角绝对值至多 0.18。它在同一世界的全部过去和六拍实验中保持不变。把 $X=W-I$ 展平成 1,296 项，包含上下两个三角。手稿第 42–44 节的 $A$ 把它映到两个方差和一个互协方差的增量。上界判决完全不读取 $W$。

A different positive semidefinite correlation matrix may be chosen per world. It stays fixed from the stationary past to the end of the experiment. Flatten $X=W-I$ in row-major order, counting both off-diagonal halves. The three rows of $A$ produce the variance increments and the covariance increment. Decoding never uses the actual $W$.

### 整数误差账 / Integer scales in [correlated.py](correlated.py)

1. 从第 6 拍回推到 −294，共保存 301 个时刻。轨道向量按 $S=10^8$ 倍保存。普通步整数分母 10,100，加倍步 1,020,100。乘整数转移矩阵后加半个分母再向下取整，负数同样有半单位的误差界。每步欧氏误差至多 $3/S$，累计至多 $3/[S(1-r)]=10^{-6}$。
2. 外积范数误差至多 $2\times10^{-6}+10^{-12}$。权重之和不超过一。截尾取最坏的第 5 拍，自第 300 个未保留的滞后起，余量至多 $r^{600}$。协方差行用对称外积，满足同一界。
3. 设 $m$ 为双倍对称外积的整数和。按 $S$ 倍保存灵敏度所需的量为 $591m/(2\times10^{12})$。代码先做 `m//1000`，再乘 591，最后加 $10^9$ 后整除 $2\times10^9$。这一步每项误差小于 0.501 个整数单位，整行弗罗贝尼乌斯误差加 $36\times0.501/S$。因此单行误差小于 $2.3\times10^{-6}$，三行合成的算子范数误差小于 $4\times10^{-6}$。
4. 带符号 64 位容限可逐项查。即使用 301 个最大幅度给出粗界，双倍内积也小于 $602(S+101)^2<6.03\times10^{18}$。先缩小再乘 591，程序另验 $|m|<4\times10^{17}$。对后面的整数乘积，用 $1296\cdot10^8\cdot13\,000\,000<1.69\times10^{18}$ 等界即可。方格证书和大分母计算使用任意精度整数。

The backward pass stores 301 times from 6 to −294 at scale $S=10^8$. Nearest rounding of 36 components costs at most $3/S$ per step. Attenuation limits its total to $10^{-6}$. The row error includes the outer-product error, a tail at most $r^{600}$ and final entrywise rounding. The two-stage integer rescaling in item 3 loses less than 0.501 units per entry. The bound for one row is $2.3\times10^{-6}$ and for all three rows in operator norm $4\times10^{-6}$. Item 4 bounds signed 64-bit intermediates. Direction tests and long rational expressions use arbitrary-precision integers.

### 从近似见证到严格存在 / From a numerical proposal to exact feasibility

用 $\widehat A$ 表示上述整数近似还原后的算子。浮点先找近似右逆 $H$，再交替裁剪与投影 32 次，建议一个近似解 $X$。程序把 $H^\top$ 乘 $10^5$ 取整，把 $X$ 乘 $10^7$ 取整，检查每一行重排后都对称且对角为零。下表六列在每种安排下分别取 720 张图的最大值。

Floating point proposes a right inverse and a clipped, projected approximate solution. Round $H^\top$ at scale $10^5$ and $X$ at $10^7$. Each stored row is reshaped to a symmetric zero-diagonal matrix. [extra_noise.csv](tables/extra_noise.csv) gives column maxima over all 720 maps for each of eight schedules. Put $t=(0.2,0.2,0)^\top$.

| 列 / Field | 除数 / Divide by | 还原量 / Quantity | 程序检查 / Limit |
| --- | ---: | --- | ---: |
| `h2` | $10^{10}$ | $H$ 的弗罗贝尼乌斯范数平方 / squared Frobenius norm | $<130^2$ |
| `w2` | $10^{14}$ | $X$ 的弗罗贝尼乌斯范数平方 / squared Frobenius norm | $<4$ |
| `max_entry` | $10^7$ | $X$ 最大绝对元素 / maximum absolute entry | $\le0.177$ |
| `square_norm` | $10^{14}$ | $X^2$ 最大绝对行和 / maximum absolute row sum | $<0.81$ |
| `inverse_res` | $10^{13}$ | $\widehat A H-I$ 最大绝对元素 / maximum absolute entry | $<10^{-4}$ |
| `target_res` | $10^{15}$ | $\widehat A X-t$ 最大绝对元素 / maximum absolute entry | $<10^{-6}$ |

由上界，$\|AH-I\|_{\rm op}<0.001$ 且 $\|AX-t\|_2<10^{-5}$，因此可以写出精确解

$$
X'=X+H(AH)^{-1}(t-AX).
$$

修正范数小于 $130\times10^{-5}/(1-0.001)<0.00131$。原来 $X$ 的谱范数小于 0.9，所以 $I+X'$ 正定，所有非对角项仍小于 0.18。两项读数的协方差可精确达到 $1.2064I_2$。按 $754/629$ 放大固定白源问题的能量下界，得到 $E_{\rm corr}>10\,008\,931.64$。

The correction has norm below 0.00131. Since $X$ is symmetric and its squared matrix has row-sum norm below 0.81, $\|X\|_{\rm op}<0.9$. The correction preserves positivity, symmetry, unit diagonal and the cap. Thus the exact two-reading covariance $1.2064I_2$ is attainable. Scaling the deterministic lower bound by $754/629$ gives the stated strict lower bound.

上界对每一对原始均值差 $(x,y)$，沿 $(10x+t y,10y-t x)$ 的单位方向 $n$ 切分。令 $m=(n_1^2,n_2^2,2n_1n_2)$。投影方差上界为 $1.0064+0.18(\|m\widehat A\|_1+0.0002)$。额外项来自 $2\cdot36\cdot2.3\times10^{-6}<0.0002$。距离超过 50 的对手用中点，因为 $W\preceq7.3 I$，两维读数协方差至多为 $7.3064I$。这是将全部独立驱动的协方差同时放大 7.3 倍所得的界，白源在这两个时刻互不相关。逐行另加 $719Q(9)$。

For the upper bound, normalise the tilted difference above. Only six pairs have nonzero tilt. Divide the projected gap in proportion to the two upper standard deviations. For raw gaps above 50 use the midpoint. Scaling each input covariance by 7.3 dominates the allowed sources, so the two-output covariance is at most $7.3064I$ including readout. Add $719Q(9)$ per row for far rivals.

| 表 / Table | 行 / Rows | 读法 / Meaning |
| --- | ---: | --- |
| [extra_noise](tables/extra_noise.csv) | 8 | 上述整数见证最大值 / certificate maxima |
| [duels](tables/duels.csv) | 1,581 | 距离不超过 50，`tilt10` 对应上式的 $t$，两侧标准差界与误判界 / close-pair rules |
| [unknown](tables/unknown.csv) | 720 | 能量 15,000,000 时逐图、对所有允许波源的上界 / bounds uniform over admissible sources |

<a id="gain"></a>

## 8　两项相关与一则校准消息 / Two covariances and a calibration message

手稿第 21–25 节。运行 `python3 -S gain.py` 即可单独复算。它只用标准库与 [apparatus.py](apparatus.py)，会重建 [gain.csv](tables/gain.csv) 的 22 行。`smaller` 和 `larger` 按预报长度排序。正整数 `x,y` 是两图第 6 拍绝对值乘第 3 节的 $D$。`floor_log` 是长度比以 $\lambda$ 为底的对数下取整。两个余数列给出格号差的可能余数。`gap` 为收到同一条三位消息后，两种理想预报的分离下界。

Run `python3 -S gain.py` for §§21–25. The [calculation](gain.py) uses the standard library and the local propagation module. It regenerates all 22 rows of [gain.csv](tables/gain.csv). Labels are ordered by length. Integers `x,y` give tick 6 magnitudes times $D$. The next columns are the floor of the base-$\lambda$ log of their ratio and the two possible index-difference residues. The last gives a lower bound on separation given a common three-bit message.

使用 [calibrate.py](calibrate.py) 读入两项估计协方差，按下文的 $10^{-6}$ 误差界逐图求相容区间。第一行列出所有候选和可能消息，后三行分别用三位余数、七位有序格号、两位共享序号解出同一张 `045372618`。保留前导零。共享序号从零起，按相容增益升序排列。程序的共享序号始终按最坏情形留两位，离线演示在只有两个候选时可以少发一位。

```sh
python3 -S calibrate.py 0 -0.716
python3 -S calibrate.py 0 -0.716 --low 011
python3 -S calibrate.py 0 -0.716 --ordered 1110100
python3 -S calibrate.py 0 -0.716 --rank 11
```

The decoder intersects gain intervals under the $10^{-6}$ error bounds. List all candidates, or supply one of the three replies. In this example all three replies give `045372618`. Preserve leading zeros. The shared rank counts from zero in increasing gain order, always using two bits in the command line tool. The interactive demonstration saves a bit for a two-label list.

### 两个参数如何进入听筒 / Two parameters at the ports

每个方向内令 $u,v$ 分别为上、下轨的均匀单位向量。正反方向分块写成

$$
X=uv^\top-vu^\top,\qquad
K=\begin{pmatrix}0 & X\\-X & 0\end{pmatrix},\qquad
J=\begin{pmatrix}0 & I\\ I & 0\end{pmatrix}.
$$

$K$ 对称，$K^3=K$。均匀子空间上两个方向做相同旋转，平移作用为恒等。$X$ 在该平面是直角旋转，在正交补为零。因此 $UKU^\top=K$，并且 $KC^\top$ 每列非零，都在不可观测子空间。另一方面 $JC^\top=C^\top$。令 $|\alpha|\le1/2, |\beta|\le0.01$。取

$$
\Sigma=I+\alpha K+\beta J,\qquad
W=I+\alpha K+\frac{\beta}{1-r^2}(J-r^2 UJU^\top).
$$

每个允许转角都有 $\Sigma=r^2U\Sigma U^\top+(1-r^2)W$。交换方向的 $J$ 与转角交换，所以 $UJU^\top$ 不随转角变化。它在同轨上交换方向并移动两格，$J$ 原地交换，$K$ 跨轨。三者支撑互不相交且对角为零。$W$ 对角为一，最大非对角绝对值至多 $\max(1/18,0.01/(1-r^2))<0.18$，$\|W-I\|_2\le1/2+0.01(1+r^2)/(1-r^2)<0.83$。已对每张图、两种转角逐一做整数核验。

The uniform upper and lower unit vectors span a plane in each direction. Transport fixes uniform waves and the same rotation acts on both planes. This proves invariance of $K$, a symmetric matrix with $K^3=K$. Each nonzero column of $KC^\top$ stays in the subspace of opposite uniform waves, invisible to $C$. The swap $J$ fixes $C^\top$. Conjugating the swap by the step removes the common rotation and shifts by two slots. The three terms have disjoint off-diagonal supports. The norm bound above guarantees a positive definite correlation matrix. Both turns and all maps are checked with integers.

取独立零均值高斯驱动，单拍协方差 $(1-r^2)W$，从协方差 $\Sigma$ 出发。第 2 拍加倍转角是一次外部干预。没有发射，边缘协方差不变，跨拍相关仍须按实际转角顺序算。以 $a=(1,-2,-1)^\top$，$k=5,6$，$g=1+\beta$，定义

$$
z_k=\operatorname{Cov}((y_k)_0,a^\top y_0)=g(H_k a)_0,\qquad
g=\operatorname{Var}((y_0)_0)-0.0064.
$$

There is no launch. The doubled turn on tick 2 is still a control. Independent centred Gaussian sources have covariance $(1-r^2)W$. With the specified initial covariance, time marginals are constant. For the cross-time statistics use the actual ordered product of steps. The record supplied to the decoder consists of two population covariances and an optional message about $g$.

### 三种通信限制 / Three communication rules

1. 单调区间编号。预报原长比最接近一的是 $q=230913238293547/230874664977297$。有 $q^{119}<101/99<q^{120}$。等比刻度最少 120 格。等宽刻度另算，最小冲突间隔是 $0.99(q-1)$，严格介于 $0.02/121$ 和 $0.02/120$，故最少 121 格。两者定长均为 7 位。
2. 固定等比刻度的低位。取 $\lambda=6965/6964$，回传 $\lfloor\log_\lambda(g/0.99)\rfloor\bmod 8$。对每一对 $x<y$，用有理数幂验证某个 $j$ 满足 $\lambda^{8j+1}<y/x<\lambda^{8j+7}$。同余格号的增益比不能落在这个开区间。这里用了 140 个物理格，只传 3 位。
3. 双方已知题面的追问。37 个相关区间的最大重叠为四，$(0,-0.716)$ 达到。按相容增益排序，对半询问，最坏 2 位回答。若校准员没有题面，问题或阈值的发送必须另计。这里没有断言任意单向划分也能用 2 位。

For ordered cells a geometric grid needs 120 bins, an equal-width grid 121, both seven fixed bits. For the last bits of a geometric index the rational power inequalities separate all pairs with 140 bins and three bits. With both statistics shared, at most four compatible gains remain and two binary replies are optimal. Communicating thresholds is a separate cost when the calibrator lacks this side information.

**精确增益下等比刻度的低两位为何失败 / Why two low bits of a geometric grid fail even at zero error**

把图 9 的四个原长从小到大写成 $s_1,\ldots,s_4$。公比 $b>q$ 时首格已有冲突。若 $1<b\le q$，四个增益 $t/s_i$ 全合法的 $t$ 范围是 $[0.99s_4,1.01s_1]$。端点比严格大于 $q$，在对数上足以遍历一整格相位。按 4 取余的圆上，有两点间距小于一就能移进同一格。否则四点必等距。于是 $s_2/s_1,s_3/s_1$ 都应是 $b$ 的正整数次幂。但这两个既约分数的分母同为 182688983858297，分子分别为 183020012782497、184111879862097。若幂次为 $m,n$，交叉乘方后分母相等迫使 $n=m$，矛盾。

For Fig. 9 write the four lengths in increasing order. With grid ratio $b>q$ the first bin already fails. Otherwise the admissible common magnitude $t\in[0.99s_4,1.01s_1]$ spans more than a whole log cell. Under this common shift a gap below one on the circle modulo four yields a collision. Equal spacing would make both ratios above integer powers of the same base, impossible for distinct reduced fractions with identical denominator greater than one.

### 三位消息对估计误差的余量 / Stability of the three-bit rule

写一张图的未放大预报为 $p=(p_1,p_2)$，另一张为 $v$。对 $g,h\in[0.99,1.01]$，$\|gp-hv\|_\infty$ 的下界可以取下列三项的最大值

$$
\frac{0.99|\det(p,v)|}{\min(\|p\|_1,\|v\|_1)},\qquad
|p_i-v_i|-0.01(|p_i|+|v_i|),\quad i=1,2.
$$

第一项用行列式消去一个未知增益。其余两项用三角不等式。除表列 22 对外，另 258,818 对逐一核验都严格大于 $2.5\times10^{-5}$。对重叠对，记 $L=\lambda^{8j+1},U=\lambda^{8j+7},R=y/x$。若报告的增益对应同余格号，其比避开 $(L,U)$。两项预报的最大坐标差至少为

$$
0.99(x/D)\min(R-L,U-R)>4.1\times10^{-6}.
$$

将增益估计截回合法区间再编码。重叠对的两张图都满足 $\|p\|_\infty<1$。若每项相关与增益的绝对误差均不超过 $10^{-6}$，每个候选按报告增益投影的点至多偏离观察值 $2\times10^{-6}$。同一条三位消息不能使两个候选同时相容。可逐图检查是否存在允许的真实增益与报告增益，满足误差界和消息约束。两者都是实数变量，其可行集由区间交和有限枚举给出。

The determinant eliminates one unknown gain. The coordinate bounds follow by the triangle inequality. Outside the 22 pairs the resulting lower bound exceeds 25 micro-units. For each overlapping pair the common-message gap exceeds 4.1 micro-units. Both relevant vectors have sup norm below one. Clip an estimated gain to its range before encoding. Errors up to one micro-unit on each covariance and gain move each reported prediction at most two micro-units from the observation. Two compatible maps cannot remain. A decoder tests feasibility over true and reported gains, intersecting intervals for each allowed cell.

### 有限误差下三种最小开销 / Three sharp costs with bounded errors

固定 $e=10^{-6}$。两项相关、校准增益各有不超过 $e$ 的任意绝对误差，要求每种允许误差下都答对。增益估计先截到 $[l,u]=[0.99,1.01]$。只算校准员的定长回信，题面和仪器成本另计。

| 校准员收到什么 / Information available | 允许的回复 / Rule | 最小开销 / Minimum |
| --- | --- | --- |
| 估计增益 / estimated gain | 每个连续区间一个独立编号 / ordered intervals | 123 格，7 位 / 123 bins, 7 bits |
| 估计增益 / estimated gain | 任意预定编码 / any fixed code | 3 位 / bits |
| 再给同一份估计相关 / shared estimated covariances | 在相容表中定位 / index in a shared list | 2 位 / bits |

**一、连续区间。** 记最接近的原长比为 $q=t/s$，其中 $s<t$。只看估计增益的内部范围 $[l+e,u-e]$。一格与它相交得到端点 $a,b$。若 $s(b+e)+e>t(a-e)-e$，短图取较大增益，长图取较小增益，两个可能读数区间就有交集。严格不等式使得开端点也无济于事。故每格必须满足

$$
\frac ba\le q-\frac{e(2+s+t)}{sa}\le c=q-\frac{e(2+s+t)}{s(u-e)}.
$$

逐格连乘，有 $c^{122}<(u-e)/(l+e)$，122 格不够。反之取公比 $b_0=1.0001627$，从 $l$ 开始，在 $u$ 截断，恰有 123 格。对所有 22 对 $s_i<s_j$ 均验得 $l(s_j-b_0s_i)>e(2+s_i+s_j)$。同一格里的两个误差范围不会相交。

**二、任意固定编码。** 三位的上界已由上一段给出。证明两位不够甚至用不到相关误差。对图 9 的四个原长，固定题面 $(0,-t)$，令 $t$ 走遍公共区间 $[ls_4,us_1]$。每张图能发出的消息集合非空，而且四个集合两两不交。如果只有四种消息，每个集合必为单点。对同一张图，任何两个相邻到使误差区间重合的 $t$ 必发同一消息。有限步即可横跨整个区间。于是每段增益 $[ls_4/s_i,us_1/s_i]$ 上消息恒定。可端点比 $us_1/(ls_4)>q$，恒定区间里就会藏着一对相差 $q$ 倍的增益，使原长比最小的那两图再次碰撞。这对任意正的增益误差半径都成立，不要求编码连续。恰好零误差时，任意单向编码的两位可行性不由这项论证决定。

**三、共享题面。** 若两个候选同时相容，它们必为 22 对之一。将 37 个原长的可能观测段都扩到 $[ls_i-e,us_i+e]$，逐一在左端点数重叠，最大仍为四。各候选相容的估计增益区间互不相交，否则即使三位消息也不够。双方共享同一份估计相关，按增益顺序发两位即可。图 9 给出下界。

Here $e=10^{-6}$ bounds each of the three errors independently in magnitude. Clip the gain to $[l,u]$. Charge only the fixed-length reply. For ordered cells, intersect each with the inner gain range. The pair of lengths $s<t$ with smallest ratio would collide if $s(b+e)+e>t(a-e)-e$. Thus the endpoint ratio is at most $c$ above. Taking products excludes 122 cells. The grid of ratio 1.0001627 needs 123 and the 22 strict separation inequalities certify it.

For arbitrary fixed codes, the three-bit upper bound was proved above. Suppose only four messages exist. Vary the common magnitude of the four compatible observations in Fig. 9. At each magnitude, each map must have a singleton message across its whole gain-error interval, since four nonempty disjoint message sets are required. Overlap propagates constancy along the entire gain range of each map. Its endpoint ratio exceeds $q$. Two gains a factor $q$ apart within that constant range now cause a collision on the closest pair. This needs only a positive gain error radius and exact covariances suffice for the contradiction. It does not decide the unrestricted ideal problem with zero error.

When the two estimated covariances are shared, enlarging the 37 possible magnitude intervals by $e$ at both ends still gives a maximum overlap of four. Feasible reported gain intervals for different candidates are disjoint by the three-bit separation proof. Sending their rank takes two bits and Fig. 9 proves necessity.

**很松的样本上界 / A conservative sample bound**

允许独立重置，重复同一受控过程 $N$ 次。用两项乘积和一项平方的样本平均估计上式中三个总体量，平方项减读出方差。每站方差至多 $V=1.0164$，初始加权量的方差至多 $6V$。零均值联合高斯有 $\operatorname{Var}(XY)=\operatorname{Var}(X)\operatorname{Var}(Y)+\operatorname{Cov}(X,Y)^2$，三项估计量方差分别至多 $12V^2/N,12V^2/N,2V^2/N$。切比雪夫不等式与并集界给出

$$
P(\text{任一误差超过 }10^{-6})\le \frac{26V^2\,10^{12}}{N}<0.05
\quad\text{当 }N=5.4\times10^{14}.
$$

这只是充分次数，极其保守。这里既没有把重置当成免费，也没有把一段相关记录当作独立重复。

With independent reinitialisations, use sample means of two products and one square, subtracting the readout variance from the last. The centred Gaussian product variance identity gives the three bounds above. Chebyshev and the union bound show that $5.4\times10^{14}$ repetitions suffice. This is deliberately loose. Neither free resets nor independence of overlapping windows from one trajectory is assumed.

## 9　重画、排版和离线页 / Rebuilding the publication

```sh
python -m pip install -r requirements-build.txt
python figures.py
python build.py
```

[figures.py](figures.py) 生成中英文各十张图的 SVG 与 PNG。SVG 的字形已转路径。手稿直接用仓库里的 SVG，只排版时用 `python build.py --only papers`。只需更新离线实验时用 `python3 -S build.py --only offline`，它从已核对的表和方向预报重填 [explore.html](explore.html) 中的数据块，生成只含该页的 [experiment.zip](experiment.zip)。网页不请求外部资源。

[build.py](build.py) uses the Typst Python binding for both editions and the standard library for the lab. The checked-in SVGs contain outlined glyphs, so rebuilding the figures is optional. The lab has no external requests. Its HTML is both the template and the usable standalone file. Rebuilding replaces the embedded data and creates a ZIP containing that page alone.

发布环境的字体为 Arial、Hiragino Sans GB、Songti SC、Menlo，正文西文字体为 Libertinus Serif，数学为 New Computer Modern Math。可通过 `NOTES_LATIN_SANS`、`NOTES_CJK_SANS`、`NOTES_CJK_SERIF` 和 `NOTES_MONO` 选择已安装的替代字体。换字体后页数和换行可能变化。图表用 DejaVu Sans 和可用的中文无衬线字体。

The release uses Arial, Hiragino Sans GB, Songti SC and Menlo, with Libertinus Serif and New Computer Modern Math. Set the four environment variables above to installed substitutes, for example Noto Sans CJK SC and Noto Serif CJK SC for the Chinese faces. Pagination may change. The plotting code uses DejaVu Sans and a Chinese sans-serif face.
