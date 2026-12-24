# 数据、程序与复算 / Data and reproducibility

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English manuscript](paper-en.pdf) · [离线实验 / Offline lab](explore.html)

## 在本机复算 / Running locally

下面的命令在本篇目录中运行。测试环境为 macOS arm64、CPython 3.13.5，版本固定在 [requirements.txt](requirements.txt) 和 [requirements-paper.txt](requirements-paper.txt)。安装依赖需要软件包来源。之后默认复算不访问网络。请在工作副本里运行，复算会覆盖本目录同名结果。

Run in this folder. Tested on macOS arm64 with CPython 3.13.5 and pinned packages. Package installation needs a source for the dependencies. The default computation then runs offline. Work in a copy, as regeneration replaces the corresponding outputs.

```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python reproduce.py --check
python reproduce.py
```

- `--check` 只检查随附结果。默认完整复算包含拟合、4,096 组模拟、两组各 100,000 次顺序检验、精确代数、数值演化和离线实验数据。请勿用 `python -O`。
- `--check` verifies the supplied results without refitting. The full default run includes fits, 4,096 simulated catalogues, two order tests of 100,000 draws each, exact algebra, numerical evolution and the offline lab data. Keep Python assertions enabled.
- 主入口 [reproduce.py](reproduce.py) 依次执行下列程序。可用 [verify.py](verify.py) 独立检查。本目录的 [build.py](build.py) 根据数表刷新交互页，并用 [paper.typ](paper.typ) 编译双语 PDF。
- [reproduce.py](reproduce.py) coordinates the programs below. [verify.py](verify.py) checks the numerical and algebraic results independently. [build.py](build.py) refreshes the interactive data and compiles [paper.typ](paper.typ) in both languages.

## 两个输入文件 / The two input files

[DESI DR2 Results II, v3, §§II–III and Table 4](https://arxiv.org/html/2503.14738v3) 给出距离定义、参考模板与系统误差处理。数值主输入是 [CobayaSampler 的 BAO 数据库](https://github.com/CobayaSampler/bao_data/tree/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2) 中的 DESI DR2 ALL GCcomb。只取合并的 LRG3+ELG1 行，未另计两个单独示踪体。最后一对来自莱曼 α 森林。

The primary numerical input is the DESI DR2 ALL GCcomb summary in the [Cobaya BAO data repository](https://github.com/CobayaSampler/bao_data/tree/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2). Only the combined LRG3+ELG1 measurement enters. The last pair is from the Lyα forest. Distances, templates and systematics are documented by [DESI DR2 Results II](https://arxiv.org/html/2503.14738v3). Please credit the DESI collaboration and the data maintainers when using these measurements.

| File / 原件 | SHA-256 |
| --- | --- |
| [Mean / 均值](https://raw.githubusercontent.com/CobayaSampler/bao_data/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2/desi_gaussian_bao_ALL_GCcomb_mean.txt) | `9ac154ab583ce759c0f7eef3c978c7c70a6ead2d18774caceadf1a350a640585` |
| [Covariance / 协方差](https://raw.githubusercontent.com/CobayaSampler/bao_data/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2/desi_gaussian_bao_ALL_GCcomb_cov.txt) | `252a143274c8a07c78694c119617d36594f6d7965d00319ca611c6ffb886e509` |

[observations.py](observations.py) 核对原始文件的摘要，另对按顺序排列的红移、比值、协方差和类别做一次数值校验。随附的两个 CSV 恢复出相同的二进制浮点数。其余导出表通常保留 12 位有效数字，显示误差也经舍入。需要联网核对时可以这样做。

[observations.py](observations.py) checks both original hashes and a separate digest for the numbers and labels in order. The two bundled input tables preserve all binary64 input values exactly. Other output tables typically display 12 significant digits. For an optional source check use the following commands.

```bash
python reproduce.py --source fetch --check
python reproduce.py --source cache
```

`fetch` 通过 `curl` 下载缺少的版本固定文本，`cache` 只使用已校验的本地文件。默认缓存路径 `~/.cache/physics-notes/gravity-1`，可用环境变量 `GRAVITY_CACHE` 改写。指定一个空目录就能进行全新核验。校验不符会停止，不会静默切换来源。

`fetch` uses `curl` only for missing pinned files. `cache` reads just those verified originals. The default cache is `~/.cache/physics-notes/gravity-1`. Set `GRAVITY_CACHE` to an empty folder for a fresh download. A mismatch stops the run. No alternative dataset is substituted.

## 计算边界 / Scope of the calculation

1. [order.py](order.py) 与 [sensitivity.py](sensitivity.py) 只需 FLRW 光路、共同尺长和固定高斯误差。曲率引理假定最远光源前没有经过第一个对跖点。21 个比值的校正用于平直或负曲率情形。允许正曲率时再加入 V 的上限与最远横向距离的下限，共 23 个单侧界。顺序检验单独取平直空间。种子为 20261224。

   [order.py](order.py) and [sensitivity.py](sensitivity.py) use FLRW light paths, a common ruler and fixed Gaussian errors. The curvature lemma assumes no passage beyond the first antipode. The 21-ratio correction is for flat or open space. Allowing positive curvature adds an upper limit on V and a lower limit on the farthest transverse distance for 23 one-sided bounds. The separate order tests use flat geometry and seed 20261224.
2. [quartets.py](quartets.py) 先解两个连续的差值比方程。对六条径向中心值枚举全部组合，失败的组合不会被当成零指数。四个完美时钟实验另用合成数。

   [quartets.py](quartets.py) solves two nested continuous ratio equations. All radial quartets are retained. A failed quartet is never assigned a zero exponent. The four-clock controls are synthetic.
3. [histories.py](histories.py) 与 [inference.py](inference.py) 在原生距离比中计算加权损失 Q。长度标定 L 解析消去，T 为最远红移处的对数膨胀率增幅。主结果是多起点数值最小值。3.84 截面只比较形状。模拟种子为 144061，参考点取基准拟合，真实读数和每份模拟都用相同的五个起点策略重新拟合自由模型。两次自由拟合触及指数边界。大幅外推结果受 T 上限影响。删除一箱时，使用保留数据的边缘协方差。表 4 数值复算是敏感性试验。

   [histories.py](histories.py) and [inference.py](inference.py) score original distance ratios with the full covariance. The length L is profiled analytically. T is the log expansion-rate increase to the last bin. The minima are numerical. A 3.84 rise compares shapes without an exact coverage interpretation. Simulations use seed 144061 at the fitted benchmark, with the same five-start free fit for the observation and every mock. Two free fits reached the exponent boundary. Extrapolations depend on the T cap. When a bin is omitted, fits use the remaining marginal covariance. Printed Table 4 inputs serve only as a sensitivity check.
4. [twins.py](twins.py)、[dynamics.py](dynamics.py) 和 [information.py](information.py) 构造反例、把密度响应送回演化方程并比较预言。数值再积分的初值为 X = 1、χ = 0。漂移示例取每秒每兆秒差距 70 千米的哈勃常数，尺长作相应调整。这个取值只用于量级换算。

   [twins.py](twins.py), [dynamics.py](dynamics.py) and [information.py](information.py) construct counterexamples, evolve their density responses and compare predictions. The integration starts from X = 1 and χ = 0. The drift illustration uses 70 km/s/Mpc and a consistent ruler length for unit conversion only.
5. [metric.py](metric.py) 的 p 与 n 是两个候选指数，T 与对数标定为干扰方向。权重乘以实测减预测的残差。费舍尔信息描述局部响应。与 [directions.py](directions.py) 的曲率代数及 [curvature.py](curvature.py) 的符号变分是三个不同的问题。方向实验使用合成张量，随机核验种子为 63702。

   In [metric.py](metric.py) the shape parameters are p and n, with T and log calibration projected out. Multiply the signed weights by data minus prediction. This local information calculation, the algebra in [directions.py](directions.py), and the symbolic variation in [curvature.py](curvature.py) are distinct. Local observers use synthetic tensors, with seed 63702 for the randomized check.

6. [angular.py](angular.py) 处理另一种有限检验。输入为 28 个合成的代数黎曼张量，曲率分量按 12、13、23、01、02、03 六个平面排序，平面间没有混合项。每次只用同一速率的轴向和对角方向，按第 42–46 节构造观察者静止空间的曲率矩阵并取特征值。数表的三位标签按升序排列。第 1–20、22、28 行组成 22 行的设计。加入标为 extra 的六行就是完整设计。

   [angular.py](angular.py) starts from 28 synthetic algebraic Riemann tensors, diagonal in the plane order 12, 13, 23, 01, 02, 03. It computes the rest-space curvature eigenvalues for axial and diagonal observers at a single speed, as in Sections 42–46. The three-digit cell labels are sorted eigenvalues. Rows 1–20, 22 and 28 constitute the 22-row design. Adding the six extra rows gives the second design.

   在 stability 表里，先用 000、333 格减掉标定直线。以 f 开头的三位标签列是一组能达到最坏偏差的剩余值，L01–L28 是相应上界的有理数权重。把这些权重乘以 angular 表中对应行再相加，得到目标格减去两端线性插值。权重绝对值之和等于目标偏差，所有启用行的偏差绝对值都不超过一。线性规划只用于寻找候选，验算用精确分数。不同求解器可能选出不同的等价证明。

   In stability, subtract the line through 000 and 333. The f columns contain a witness attaining the largest possible deviation in the target cell. L01–L28 give rational weights proving the upper bound. Applied to the angular rows, they recover that target minus its endpoint interpolant. Their absolute sum matches the attained deviation and every active test has absolute residual at most one. Linear programming finds candidates. Exact fractions certify them. Different solvers may choose different optimal witnesses.

   网格加密时，每个新格只对第一个非整数坐标使用一次插值比较。测试行数和误差传播深度由程序逐格检查，秩由新增主元逐个计数。误差界针对表格的一致性，假定曲率和观察者方向已知。没有用巡天数据测量局部曲率块。

   On refined grids each new cell gets one interpolation check on its first noninteger coordinate. The code builds the dependency order and checks depth and counts by traversing cells. Rank follows from the fresh pivots. The error bound concerns consistency of a shared table with exact angular and curvature control. No local curvature measurements are inferred from the survey.

## 数表索引 / Numerical outputs

距离单位取共同尺长。除明确说明，红移、方向实验和模型比较均为无量纲数。误差上界和模拟概率的空值表示不适用。各文件的首行为列名。

Lengths use the common ruler. Redshifts, local probes and model comparisons are dimensionless unless noted. Blank entries indicate inapplicable quantities. Each CSV starts with a header.

| CSV | 内容 | Contents |
| --- | --- | --- |
| [readings](data/readings.csv) | 十三项测量，按发布文件顺序。最后一对先径向后横向 | Thirteen measurements in release order. The last pair is radial first |
| [covariance](data/covariance.csv) | 完整协方差，行列对应读数编号 | Full covariance in reading order |
| [clock](data/clock.csv) | 体积读数换算的 V 以及六个 g 和边缘标准差 | Normalized volume V and six g estimates with marginal errors |
| [pairs](data/pairs.csv) | 21 对单侧检验，平直或负曲率下的同时下界 | Twenty-one one-sided contrasts and simultaneous limits for flat or open space |
| [curvature](data/curvature.csv) | 加入两项校正的 23 重同时界，允许正曲率 | Twenty-three simultaneous bounds including positive curvature |
| [order](data/order.csv) | 平直空间顺序限制与模拟。空格表示只给解析上界 | Flat order restrictions and simulation. Blank entries use an analytic bound only |
| [robustness](data/robustness.csv) | 发布文件与论文表 4 的独立重算，使用同一片天空 | Release and published Table 4 recalculation on the same sky |
| [synthetic](data/synthetic.csv) | 四点反演、对数极限、纯幂律对照与第五点预言 | Synthetic inversions, log limits, pure-power control and fifth-clock predictions |
| [quartets](data/quartets.csv) | 六个径向中心值任选四个，解与延拓范围 | All radial quartets, solutions and endpoint extension checks |
| [models](data/models.csv) | 四种数据处理和各个参数条件下的拟合 | Fits across four observation settings and parameter restrictions |
| [predictions](data/predictions.csv) | 平直主模型逐项预测和边缘残差，残差采用预测减实测 | Per-reading predictions and marginal pulls, model minus data |
| [widths](data/widths.csv) | 在局部最低点两侧找损失上升 1 与 3.84146 的交点 | Nearest crossings for loss increases of 1 and 3.84146 |
| [profiles](data/profiles.csv) | 沿 p 轴重新拟合 n 与其余参数 | Refits along p with n and other parameters free |
| [slices](data/slices.csv) | 121 个固定 n 的切片，各有自己的最小值 | 121 slices at fixed n, each with its own minimum |
| [tails](data/tails.csv) | 把搜索扩至给定的 10 个远端指数，复核积分阶数 | Remote exponent probes at two quadrature orders |
| [unbounded](data/unbounded.csv) | 逃向负无穷的序列与解析极限 | Explicit negative-exponent sequence and its limit |
| [holdout](data/holdout.csv) | 每次留出整个红移箱的拟合和预测损失 | One complete redshift bin held out at a time |
| [extrapolation](data/extrapolation.csv) | 拿掉最远箱后固定 T 的外推试验 | Endpoint sensitivity at fixed T with the last pair withheld |
| [null_draws](data/null_draws.csv) | 基准模型下的逐次模拟与重新拟合 | Refitted catalogues drawn under the fitted benchmark |
| [null_check](data/null_check.csv) | 模拟计数、尾概率估计和二项区间 | Simulation counts, tail estimates and binomial intervals |
| [twins](data/twins.csv) | 两条不可区分的历史及均匀窗口检验 | Two indistinguishable histories and the uniform-window check |
| [hidden](data/hidden.csv) | 反例曲线的局部采样，横向列为变化量 | Local samples of the two histories. Transverse columns are shifts |
| [design](data/design.csv) | 追加单次径向测量的选点和误判率 | Placement and decision risk for one new radial observation |
| [evolution](data/evolution.csv) | 从密度响应重新演化，三档收敛检查 | Reintegration from density responses at three resolutions |
| [integrated](data/integrated.csv) | 演化后重算全部读数，检查与构造值的差别 | All recovered readings compared with their constructed values |
| [drift](data/drift.csv) | 两条历史的红移漂移，速度单位为米每秒 | Redshift drift in both histories. Velocities in metres per second |
| [information](data/information.csv) | 冻结各模型后的距离、相对熵和等先验误判率 | Distances, relative entropy in nats and equal-prior error for fixed predictions |
| [superposition](data/superposition.csv) | 四点叠加试验，去掉体积读数前后 | Four-point superposition with and without the volume reading |
| [metric](data/metric.csv) | 投影后的费舍尔信息与局部噪声尺度 | Projected Fisher matrices and local noise scales |
| [contrasts](data/contrasts.csv) | 相对于各个基准解的最灵敏带符号权重 | Local signed contrasts at three anchor solutions |
| [observers](data/observers.csv) | 十个观察者二次型的分量系数，速度大小取 3/5 或零 | Ten quadratic-form rows at speed 3/5 or rest |
| [ranks](data/ranks.csv) | 按最高次数计算的精确秩与子式余数 | Exact ranks and minor residues by maximum degree |
| [certificate](data/certificate.csv) | 八次以内的 39 条整数条件，按基本对称单项式标列 | 39 integer constraints through degree eight, in elementary symmetric monomials |
| [angular](data/angular.csv) | 28 组局部曲率、三组特征值及二阶差的整数系数 | 28 local curvatures, three spectra per comparison and integer test coefficients |
| [stability](data/stability.csv) | 36 组最坏偏差的例子与上界权重 | Exact witnesses and dual weights for all 36 coordinatewise optima |
| [refinement](data/refinement.csv) | 加密格点后的表格大小、秩、检验数与误差上界 | Size, rank, row count and uniform error guarantee for finer grids |
| [weyl](data/weyl.csv) | 从度规直接求曲率及剪切变分 | Metric-to-curvature calculation and shear variations |

## 图片与双语手稿 / Figures and bilingual manuscripts

[figures.py](figures.py) 从表格生成九幅双语矢量图和导读中的 PNG。完整渲染也会运行文字、链接、页数和实验内嵌数据的检查。

[figures.py](figures.py) creates nine figures per language as vectors and the PNG previews. A full render also validates document structure, links and embedded experiment tables.

```bash
python -m pip install -r requirements-paper.txt
python reproduce.py --render
python reproduce.py --check --render
```

仅从已有数表重画图片和手稿，可用以下两条命令。更换字体可能改变换行和页数。公开 PDF 采用 JIS B5，每版 58 页。正文用 Libertinus Serif、宋体，标题用 Arial、Hiragino Sans GB，公式用 New Computer Modern Math，程序文件名用 Menlo。图中文字需要中文字体。

To render from existing tables only, run the next two commands. The distributed PDFs are JIS B5 with 58 pages each. Fonts used are Libertinus Serif, Songti SC, Arial, Hiragino Sans GB, New Computer Modern Math and Menlo. Different fonts can change wrapping and pagination.

```bash
python figures.py
python build.py
```

可用 `NOTES_CJK` 指定绘图的中文字体文件。手稿可用 `NOTES_CJK_SANS`、`NOTES_CJK_SERIF`、`NOTES_LATIN_SANS`、`NOTES_MONO` 指定本机已有的字体族名。也可以仅运行 `python figures.py --language en`。替换字体后请检查换页，页数检查会提示版面偏移。数值计算不依赖这些字体。

Set `NOTES_CJK` to a local CJK font file for plots. The manuscript accepts installed font family names in `NOTES_CJK_SANS`, `NOTES_CJK_SERIF`, `NOTES_LATIN_SANS` and `NOTES_MONO`. English plots alone need only `python figures.py --language en`. Inspect page breaks after changing fonts. The page-count check detects layout changes. The science run is independent of typography.

## 可以独立核对的数 / Independent checkpoints

- 重新计算 23 个单侧界中的关键两项，对数下界约为 0.014272 和 0.124862。Recomputed simultaneous log bounds are about 0.014272 and 0.124862.
- 用 38 位十进制精度直接对红移积分，分别检查平直与弯曲的主要拟合。The alternate light-path calculation uses 38 decimal digits and integrates in redshift.
- 在本次固定环境中，基准模拟有 590 / 4096 份达到观测的损失改善幅度。Benchmark simulation count at or above the observed gain in the reference environment is 590 / 4096.
- 八次整数表删去常数和一次列后的子式对 1000003 取余为 858038。独立程序用 1000033 再做消元。The degree-eight minor is 858038 modulo 1000003. Verification repeats elimination modulo 1000033.
- 013 格在 22、28 行设计中的最坏偏差为 29/2、13/2。Both designs have rank 18 and sharp errors of 29/2 and 13/2 in cell 013.
- 编译后的中英文版共享公式、数据和章节号。The editions share mathematics, measurement tables and section numbers.
