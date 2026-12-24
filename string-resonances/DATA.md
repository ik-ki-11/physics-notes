# 数据与复算 · Data and reproduction

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English manuscript](paper-en.pdf) · [离线实验包 · Offline experiment](experiment.zip)

## 1　从干净环境开始 · Start in a clean environment

所有路径相对于 `string-resonances/`。32 张 CSV 共 11766 行数据，均由解析公式、有理数运算和可控的数值实验生成。没有外部观测文件。参考环境为 Python 3.13.5 和 mpmath 1.3.0。不要加 `-O`，代码中的断言参与验收。

All paths are relative to `string-resonances/`. The 32 CSVs contain 11,766 data rows from analytic formulae, rational arithmetic and controlled numerical experiments. No external observation files are needed. The reference run used Python 3.13.5 and mpmath 1.3.0. Run with assertions enabled.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python reproduce.py --check
python verify.py
```

Windows PowerShell 可用 `.venv\Scripts\Activate.ps1` 激活环境。依赖安装后，复算、绘图和文档编译均可离线完成。

On Windows PowerShell activate with `.venv\Scripts\Activate.ps1`. Once dependencies are installed, all calculations, figures and documents build offline.

- [reproduce.py](reproduce.py) 的 `--check` 在临时目录重算并逐字节比较全部 CSV。无参数运行会重写本地 `data/`。用 `python reproduce.py --out my-run` 可另存一份。<br>
  `--check` regenerates every CSV in a temporary directory and compares bytes. Running without arguments rewrites `data/`. Use `--out my-run` for a separate copy.
- [verify.py](verify.py) 独立读取已发布数据，不导入主物理计算模块。它用二项式计数重算最高自旋的投影，用 24 点高斯积分检查前 12 层的分波，直接从样本反推极点，并用保存的方向重新对角化内积矩阵。<br>
  This separate reader does not import the production physics modules. It checks highest-spin overlaps by binomial counting, applies 24-point Gaussian quadrature through level 12, recovers poles from saved samples and diagonalises the Gram matrices from stored coordinates.
- [explore.html](explore.html) 的数据已经内嵌。直接双击打开，或在本地地址后加 `#en` 进入英文界面。质量面板显示保存的扫描截面，浏览器不会重跑高精度搜索。<br>
  The HTML contains its numerical payload. Open it locally, optionally appending `#en` for English. The mass panel displays precomputed slices without rerunning the arbitrary-precision search.

### 重新生成插图和 PDF · Optional document build

```sh
python -m pip install -r requirements-build.txt
python figures.py
python build.py
python verify.py --publication
```

[figures.py](figures.py) 从表格生成 12 组中英文图，每幅有 PNG 与 SVG 两种格式。[build.py](build.py) 把 CSV 摘要嵌入网页，生成只含该页的压缩包，再用 [paper.typ](paper.typ) 编译两份 PDF。可选 `--only offline` 或 `--only papers`。发布检查还核对 42 页文档、内部跳转、18 个文献目标、图像和本地链接，不访问外站。

The figure script renders 12 figures per language in PNG and SVG. The build refreshes the embedded data, packages the single HTML page and compiles both PDFs from [one source](paper.typ). Use `--only offline` or `--only papers` to select a stage. Publication checks also inspect the 42-page PDFs, internal jumps, 18 reference targets, figures and local links without querying external sites.

预编译 PDF 使用 Typst 内置西文正文字体及系统的 Songti SC、Hiragino Sans GB、Arial 和 Menlo。其他系统可以指定已安装的字体。以下为示例。字体变化可能改变分页，需检查渲染。使用仓库内已有的 SVG 编译手稿时不需要重新绘图。

The supplied PDFs use the bundled Latin serif and system fonts Songti SC, Hiragino Sans GB, Arial and Menlo. On other systems choose installed families, for example those below. Font substitution can change page breaks. Inspect the render. The included SVGs can be used without regenerating figures.

```sh
export NOTES_CJK_SERIF='Noto Serif CJK SC'
export NOTES_CJK_SANS='Noto Sans CJK SC'
export NOTES_LATIN_SANS='Liberation Sans'
export NOTES_MONO='DejaVu Sans Mono'
python build.py --only papers
```

## 2　输入、约定和依赖 · Inputs, conventions and separation

**模型。** IIB 型弦论，两张重合 D3 膜。固定一个 Chan–Paton 方向，开弦取圆盘树图。自由态数只计 GSO 投影后 NS 扇区。闭弦对照用球面树图和四维外部运动学。$n=1$ 为第一个有质量的能级，$J$ 为四维静止系自旋。

**Model.** Type IIB on two coincident D3-branes. Fix one Chan–Paton direction and keep the open-string disk. Free counts refer to the GSO-projected NS sector. The closed-string control uses a sphere amplitude with four-dimensional external kinematics. Level $n=1$ is the first massive level. $J$ denotes rest-frame spin.

**单位。** $U$ 为任取的质量平方单位。在数值表中，$b,q,\mu$ 分别以 $U$ 为单位，$M$ 以 $\sqrt U$ 为单位。主实验中 $a=M_s^2=1.73U$，$C=0.37$。归一化形状因子 $G$ 无量纲。$C$ 是合成数据的标度，不能据此确定物理规范耦合 $g$。

**Units.** The arbitrary unit $U$ has dimensions of squared mass. Values of $b,q,\mu$ use $U$ and $M$ uses $\sqrt U$. The main generator uses $a=M_s^2=1.73U$ and $C=0.37$. The stripped form factor $G$ is dimensionless. Its synthetic scale $C$ does not determine the physical gauge coupling $g$.

$$
G(b,q)=C\,\frac{\Gamma(1+b/a)\Gamma(1+q/a)}
{\Gamma(1+(b+q)/a)},\qquad b>0,\quad q>0.
$$

| 文件 · Module | 职责 · Role |
| --- | --- |
| [angular.py](angular.py), [exact.py](exact.py) | 有理多项式、矩阵、分波与非负权重区间。Rational polynomials, sublattices, partial waves and feasible weights. |
| [oscillators.py](oscillators.py) | 逐个振子计数，另以 Jacobi 恒等式复查。Oscillator counting with a separate Jacobi check. |
| [bootstrap.py](bootstrap.py) | 截断行、反射约束、交叉检验及反例。Truncated rows, parity, crossing and counterexamples. |
| [vertex.py](vertex.py), [spin_checks.py](spin_checks.py) | 三点振幅、角动量耦合、同根异强度的构造。Vertex, recoupling and alternatives with the same new roots. |
| [visibility.py](visibility.py), [design.py](design.py) | 偏振矩阵秩、超对称计数、选向与条件数。Helicity ranks, supersymmetric images and sampling geometry. |
| [oracle.py](oracle.py) | 正向数据生成器，保存尺度及误差参数。Forward function with its scale and perturbations. |
| [recover.py](recover.py) | 接收可查询的函数，进行差商扫描。只依赖 mpmath 与标准库。Divided-difference search using a callable, mpmath and the standard library. |
| [tomography.py](tomography.py) | 从恢复的转移量和极点拟合留数。Fits residues using recovered transfers and poles. |
| [numerical.py](numerical.py) | 安排实验、压力测试、保留点和真值比较。Runs the inverse, stress tests, holdouts and truth comparisons. |

`recover.py` 和 `tomography.py` 均不导入 `oracle.py`、`angular.py` 或真实质量表。它们使用简单极点、特殊行截断和符号检验等结构假设。只有最后一项位置法估计额外假设此前找到的截断点是本层多项式的全部根。

Neither `recover.py` nor `tomography.py` imports the generator, the exact angular module or a true mass table. They use structural hypotheses such as simple poles, row truncation and a sign test. Only the location shortcut to the leading coupling additionally assumes that earlier transfers exhaust the roots.

## 3　表格索引 · Table index

所有 CSV 使用 UTF-8、逗号分列、首行字段名。`p/q` 为精确分数，`-` 表示未计算、无负项或界限不适用，取决于列。浮点显示值只作阅读用，程序先以工作精度计算误差，随后才将结果舍入。因此两列显示相同的数字仍可有非零误差。

All CSVs use UTF-8 with comma separators and a header. `p/q` denotes an exact rational. A dash means unavailable, no negative entry or an inapplicable bound as appropriate. Errors are computed before rounding the output, so equal printed numbers may have a nonzero reported difference.

### 振子、零点、权重 · Oscillators, zeros and weights

| 数据 · Table | 范围和解释 · Scope and interpretation |
| --- | --- |
| [levels](data/levels.csv) | 1–60。`bosonic_count` 是 24 个玻色方向的对照，`rank` 是同螺旋度归一化角核的秩。`mean_L`、`var_L` 对应 $J(J+1)$ 的矩。The last columns give the angular mean square, its decimal and $F_n(0)$. |
| [ns](data/ns.csv) | 1–24。`states` 数偏振，`multiplets` 数自旋表示份数，未数完整超多重态。Spin copies and polarisation counts, logarithmic reading, divisor sum and visible spin counts. |
| [multiplicity](data/multiplicity.csv) | 分自旋逐项列出投影数、表示份数、偏振数及两种耦合权重。Per-spin projection counts, copies, polarisations and two diagonal weights. |
| [nodes](data/nodes.csv) | 1770 个内部根。`x=k/n`，`z=1−2x`，`first_level` 是最简分母。`accepted` counts marked covers and equals one at new zeros. |
| [covers](data/covers.csv) | 2–60。每行是一个矩阵 $H=(A,B;0,D)$。`rank_score` 是各素数处局部秩除以 2 后的乘积。One row per cover, using unweighted classes. |
| [weights](data/weights.csv) | `open00` 同螺旋度，`open22` 相反螺旋度，均算到 60 层。`closed00` 算到 24 层，`primitive` 是只保留新根的最低次因子。Only nonzero weights are stored. The primitive factor can have negative coefficients. |
| [signs](data/signs.csv) | `negative_spins` 是负权重的自旋编号。1–60 层中有负项的是 6、12、18、24、30、60。Finite sign scan only. This list gives no general classification. |
| [bounds](data/bounds.csv) | 2–18。保留新根并要求非负，枚举线性约束多面体的顶点。`lower` and `upper` are extrema of each equal-helicity weight over that single-level slice. |
| [identification](data/identification.csv) | 1–60。`dimension` 为自由度，`step` 为第 32 节构造的步长。`low_example` and `high_example` are two witnesses for the spin-$(n+1)$ weight, not claimed to be extrema. |
| [cancellations](data/cancellations.csv) | `T=t/a`。按整数分拆分组的带符号振幅贡献。Signed terms in an exponential series. No Fock-state probabilities are assigned. |
| [curves](data/curves.csv) | 401 个等距 $z$。第五层、第六层、只留新根和权重区间两端的曲线。Samples for the plots and the level-six family. |
| [leading](data/leading.csv) | 1–60。`colors` 是两个端点生成元的编号。`vertex_ratio_sq` 是三点强度与第一层之比。`F2_over_g2Ms2` and `F_over_gMs` give the collinear strength and magnitude. The last column is one partial width divided by $g^2 M_n$. |

### 交叉约束和方向 · Crossing, ranks and directions

| 数据 · Table | 范围和解释 · Scope and interpretation |
| --- | --- |
| [crossing](data/crossing.csv) | `h` 是截断点间隔，`u` 是手稿中的 $\rho=\mu_1/\xi_1$。`relative_scale` 为 $A_n/C$。The last columns compare the two row evaluations and their signed gap. |
| [overlap](data/overlap.csv) | 400 个正间隔。比较第三层第一个根和第六层第二个根。The two angular roots and their difference. |
| [ranks](data/ranks.csv) | 1–24。`equal`、`opposite` 与 `flip` 给出手稿第 33 节矩阵。The final three columns count spin copies reached by gauge pairs, all massless vector-multiplet pairs in the bosonic image, and the whole free bosonic spectrum. |
| [reach](data/reach.csv) | 每层合计。`directions` 是单一正螺旋度对的轨道秩。`gauge_copies` counts copies, while `gauge_states` and `multiplet_bosons` include spin projections. Fractions use `free_bosons` as denominator. |
| [directions](data/directions.csv) | 1–10。整数消元记录三角网格的正主子式数和行列式位数。The extended grid appends the antipode of the first direction. Its determinant vanishes. |
| [axes](data/axes.csv) | 第六层两组各 21 个单位向量。One representative per axis, stored with up to 28 significant digits. |
| [eigenvalues](data/eigenvalues.csv) | 内积矩阵由小到大的特征值。Ordered eigenvalues of the two normalised Gram matrices. |
| [design](data/design.csv) | 最小、最大特征值，谱条件数、保证满秩的严格阈值和显式降秩例子。`sufficient_entry_error` requires a strict inequality. `singular_shift` is the largest entry change in one construction. |
| [characteristic](data/characteristic.csv) | 正二十面体选向的首一特征多项式，按幂次递增。Exact monic characteristic polynomial for the icosahedral set, in ascending powers. |

### 反推与稳定性 · Inversion and stability

| 数据 · Table | 范围和解释 · Scope and interpretation |
| --- | --- |
| [ladder](data/ladder.csv) | 1–16。初始夹逼区间、每层扫描的转移量次数、找回的截断点和质量平方、质量、分子与质量平方之比、误差及保留点检查。`evaluations` counts trial transfers. Multiply by $n+2$ for calls to the generator. |
| [samples](data/samples.csv) | 共 168 个样本，均在定位之后取值。每层前 $n-1$ 行为锚点，其余依次为三个探针。Post-search rows support an independent re-evaluation of the two mass ratios. They do not contain the entire scan. |
| [scan](data/scan.csv) | 1、2、3、6 层各 103 个转移量。用于作图，使用精确的旧质量。`difference` is the right estimate minus the left. `descending` records the positivity and monotonicity guard. |
| [controls](data/controls.csv) | 每组 7 层。整体改标、转移轴伸缩、非线性间隔。`rescale`, `warp` and `nonlinear` distinguish genuine changes of units from artificial inputs. |
| [recovered_spins](data/recovered_spins.csv) | 前 8 层共 36 个勒让德系数，保留理论为零的项。`scale` is the fitted forward value before normalisation. `withheld_2n_rel` tests an unused transfer. |
| [angles](data/angles.csv) | 8 层各 6 个保留角度。由外推曲线预测，再与物理通道的独立伽马函数极限比较。Absolute differences are evaluated before printing 42 significant digits. |
| [inferred](data/inferred.csv) | `full` 为主扫描，其他行对应规定的有效数字。`top_nodes` uses previously inferred locations. `top_fit` uses a fitted polynomial. `F_over_gMs` calibrates the mass unit with the first inferred pole. `input_error` is the maximum relevant location error after inversion. |
| [condition](data/condition.csv) | 1–16。`main`、`wide` 为含端点的切比雪夫点，`left`、`right` 为真实扫描的两个探针对加锚点。`k_mass`, `k_den` and `lower_den` correspond to the two amplification factors and the lower bound on the second in §29. |
| [alternating](data/alternating.csv) | 假定截断点和旧质量准确，对单步估计施加交替正负误差。No bound is printed if $\epsilon K_D\ge1$. |
| [stress](data/stress.csv) | 整链测试，每组留下首次失败行。`ripple` uses eight deterministic phases per error cap. `contact` adds a regular term. The 12-level cap censors longer successful runs. |
| [rounding](data/rounding.csv) | 每次调用的输出舍入到 10、14、18、24、36、48 位有效数字，最多 16 层。`largest_rel` is the larger relative error of the transfer and the squared mass. |

## 4　怎样复查关键步骤 · Auditing the calculations

### 分波和三点振幅 · Partial waves and the three-point check

在 $m=0,2$ 两种通道中，完整角函数包含 $((1+z)/2)^m$。除去这一因子后，基底为 $P_{J-m}^{(0,2m)}(z)$。验证脚本用下面的正交投影独立计算权重，精度为 80 位十进制数。

The full angular residue includes $((1+z)/2)^m$ for $m=0,2$. The verification script uses the projection below at 80 decimal digits. It evaluates $F_n$ through a gamma ratio rather than the polynomial recurrence.

$$
w_{nJ}^{(m)}=\frac{2J+1}{2}\int_{-1}^{1}
F_n(z)\left(\frac{1+z}{2}\right)^{2m}P_{J-m}^{(0,2m)}(z)\,dz .
$$

顶角核对还有一个简单的计数解释。把自旋 $n+1$ 想成 $n+1$ 个自旋 1 的最高自旋组合，每个自旋 1 又是两个自旋半的对称态。要把总投影降到 2，需翻转 $n-1$ 个自旋半。在前两对保持向上、其余每对各翻一个的条件下，投影模方为

For the maximal spin, combine $n+1$ spin-one factors, each a symmetric pair of spin halves. Lower the aligned state to projection two. Of all ways to flip $n-1$ spin halves, keep the first two pairs up and flip one member in each remaining pair. This gives the squared overlap

$$
O_n^2=\frac{2^{n-1}}{\binom{2n+2}{n-1}}.
$$

结合 [Schlotterer 式 (3.8)](https://arxiv.org/pdf/1011.1235#page=10) 和 $1/\sqrt{n!}$ 态归一化，得到三点强度比 $n^2(n/2)^{n-1}O_n^2/n!=nW_n$。这与 [Feng 与 Taylor 式 (11)–(15)](https://arxiv.org/pdf/1110.1087#page=5) 的四点极点因子化一致。

With the three-point vertex and oscillator normalisation, the strength ratio is $nW_n$. The absolute normalisation uses the same level-one colour convention as the four-point calculation. The relative check does not measure $g$.

### 反推算法的输入 · Sampling protocol

- 第 $r$ 步在 $[0.25,24]U$ 取 $r+2$ 个含端点的切比雪夫极值点，递增排列。取从零开始编号的 $0,\lfloor(r+1)/2\rfloor,r+1$ 三个为探针，其余为锚点。<br>
  At step $r$ the ordered Chebyshev extrema include both ends. Use the three displayed indices as probes and the remaining $r-1$ points as common anchors.
- 第一次的参考尺度为 $U$，其后为估计的 $\mu_1$。从上次找到的截断点加 0.039 倍参考尺度开始，初始截断点取零。每次步进 0.14 倍，最多 120 步。发现差值从正变为非正后再二分。单调性或正性失效就停止。<br>
  The scale is initially $U$ and then the estimated $\mu_1$. Start 0.039 scales above the previous transfer, initially zero. Step by 0.14 scales for at most 120 trials before bisection. Failure of the sign, positivity or monotonicity tests stops the search.
- 主扫描的工作精度为 110 位，二分容差为参考尺度的 $10^{-78}$。控制实验使用 46 位的相对区间目标。压力和舍入实验的工作精度为 63 位，二分目标分别为 $10^{-23}$ 和 $10^{-50}$ 倍参考尺度。<br>
  The reference run uses 110 decimal digits with a bracket tolerance of $10^{-78}$ times the scale. Controls use a factor of $10^{-46}$. Stress and rounding tests use 63 working digits and factors $10^{-23}$ and $10^{-50}$ respectively.
- 每个定位后的截断行另外询问 $r$ 个 $b$ 值，范围 $[0.17,17.9]U$，第一行只取 $0.8U$。另留 $0.11,1.61,4.07,13.19,25.73$ 五个位置作验证。<br>
  After locating each row, fit its $r$ coefficients from additional samples in the stated range. Use $0.8U$ for the first row. The five other positions are held out.
- 第 $n$ 层拟合使用 $r=n,\ldots,2n-1$ 的数据，另留第 $2n$ 行。保留角的 $x$ 值是 0.083、0.203、0.413、0.631、0.781、0.947。直接在 $s/a=n\pm10^{-27}$ 处对称取样核查物理通道留数。<br>
  The fit withholds row $2n$ and the six listed physical angles. A symmetric two-sided evaluation of the gamma functions checks the Laurent limit independently.

压力测试中使用无量纲数值 $B=b/U,Q=q/U$，相位 $\varphi=2\pi j/8$，其中 $j=0,\ldots,7$。相对扰动为

For the end-to-end stress test use the dimensionless values $B,Q$ and eight phases above. The relative perturbation is

$$
\epsilon\cos(2B+3Q+\varphi)\sin(3B-Q+\varphi/2).
$$

`contact` 在原函数上加 $C\epsilon bq/a^2$。压力和舍入两类实验把质量平方和截断点的两个相对误差都不超过 1% 记为通过。这个判据用到了已知的合成真值。<br>
The regular-term control adds $C\epsilon bq/a^2$. A stress or rounding step passes if both the squared mass and transfer have relative errors at most 1%. This scoring rule uses the synthetic truth.

### 可激发空间与选向 · Accessible subspaces and direction sets

对完整无质量矢量多重态的结果假设未破缺的四维 $\mathcal N=4$ 超对称、无中心荷、固定颜色和可控的两粒子入射态。每个动量方向的两个无质量多重态共 $16^2=256$ 维。每份有质量的不可约超荷表示有 128 个玻色态，按自旋 0、1、2 分别为 42、27、1 份。与同螺旋度留数可见的每个轨道自旋作张量积并按角动量规则分解，得到 `ranks.csv` 的第七列。

The full multiplet probe assumes unbroken four-dimensional supersymmetry with sixteen supercharges, zero central charge, fixed colour and controlled two-particle inputs. At fixed direction the pair forms one 256-dimensional Clifford module. The even sector contains 42 scalars, 27 vectors and one spin two. Tensor it with each orbital representation present in the equal-helicity residue to recover column seven of `ranks.csv`. This is an image dimension at tree level. Extra particles, symmetry breaking and detector limitations change the question.

令 $\phi=(1+\sqrt5)/2$。正二十面体的 12 个顶点取 $(0,\pm1,\pm\phi)$ 的循环置换。长为 2 的 30 条棱各取两端向量之和，和原顶点一起对径去重得到 21 条轴。用每条轴的未归一向量 $v_i$，写 $D_{ii}=\lVert v_i\rVert^5$。$DGD^{-1}$ 与内积矩阵 $G$ 同谱。其元素可在 $\mathbb Q(\sqrt5)$ 中精确计算。

Use cyclic permutations of $(0,\pm1,\pm\phi)$, add endpoint vectors for edges of length two and identify antipodes. For the unnormalised representatives $v_i$, write $p=v_i\cdot v_j$ and $u_i=v_i\cdot v_i$. Removing square roots by a diagonal similarity gives

$$
(DGD^{-1})_{ij}
=\frac{p(9p^2-u_i u_j)(9p^2-4u_i u_j)}{40u_j^5}.
$$

[design.py](design.py) 清去公分母，在 $\mathbb Z[\phi]$ 中用整数对运算，通过牛顿恒等式从矩阵幂迹恢复特征多项式，并与手稿第 36 节的因子分解精确比较。另以 65 位十进制精度直接对角化。坐标表的 28 位显示精度不参与精确证明。

The code clears denominators, uses integer pairs with $\phi^2=\phi+1$ and obtains the characteristic polynomial from traces by Newton identities. It compares the result exactly with the factorisation in §36. A second calculation diagonalises the normalised matrix at 65 decimal digits. Rounded CSV coordinates play no role in that exact check.

## 5　如何理解复算结果 · Interpretation

重复得到相同文件说明计算过程可复现。相同模型的两种算法相符也不能验证模型在自然界实现。具体文献、假设和结论范围见[中文手稿第 37–41 节](paper-zh.pdf#page=38)。

Matching files establish reproducibility. Agreement of two calculations within a model cannot establish that nature realises the model. See [English §§37–41](paper-en.pdf#page=38) for scope, prior work and the source index.
