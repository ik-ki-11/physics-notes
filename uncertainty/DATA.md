# 数据与复算 · Data and reproduction

[中文导读](README.md) · [English guide](README.en.md) · [离线实验 / Offline lab](https://github.com/ik-ki-11/physics-notes/raw/main/uncertainty/experiment.zip)

## 从这里开始 · Quick check

在本目录运行。日常检查只用 Python 3.10 及以上的标准库，不联网。请保留断言。下面三条命令按需要选一条。

Run from this directory with assertions enabled. Choose one of the following. The first uses only the Python 3.10+ standard library. No network access is needed for verification.

```sh
python3 -S check.py
python3 -S check.py --bell
python3 check.py --full --bell
```

| 选项 / Option | 检查范围 / What it checks |
| --- | --- |
| 默认 / Default | 在临时目录再生成 30 张 CSV，逐字节核对。另查分数界、区间、试次门槛、正文关键表格、回放和实验包。Rebuilds 30 tables in a temporary directory and checks bytes, numerical bounds, printed tables, replay data and the archive. |
| `--bell` | 另用 C++17 计算 1280 轮下界、构造 1281 轮策略并重新核验。Compiles and runs the two integer certificates for Part III. Requires GCC or Clang with `__uint128_t`. Set `CXX` to the compiler executable if needed. |
| `--full` | 另用 NumPy、SciPy 检查矩阵、线性规划、统计尾和，并用第二种整数求和遍历第四篇全部 48 个临界点。Adds independent matrix, linear-programming and probability checks, plus integer enumeration at all 48 horizons in Part IV. |

**要复核第三篇的最少轮数，请务必选带 `--bell` 的命令。** 普通检查只会核对第三篇的其他结果。`--full` 和 `--bell` 是两个独立选项。The 1,281-round minimum requires `--bell`. The two flags are independent. Check for a final `All checks passed`.

## 输入来自哪里 · Inputs

### 公开汇总数据 · Published aggregates

[readings.csv](readings.csv) 是两篇论文图片中的 12 对计数。保留组别、预告信号、两个设置及相同和相反的次数。每组按 00、01、10、11 排列。These are 12 same/opposite counts transcribed from published figures, in 00, 01, 10, 11 order within each herald class.

- 2015 年负号组见 [Hensen et al., Fig. 4a, p. 6](https://arxiv.org/pdf/1508.05949#page=6)。目标为 11 相反，其余相同。This gives 196 wins in 245 trials.
- 2016 年两组见 [Hensen et al., Fig. 2, p. 3](https://arxiv.org/pdf/1603.05705#page=3)。负号组仍为 11 相反，正号组换为 10 相反。统一为同一游戏时，正号组在 $u=1$ 时反转左边的符号。The negative herald uses opposite signs only at 11. The positive herald uses opposite signs only at 10, equivalent to flipping the left output at $u=1$. Together they give 179 + 58 = 237 wins in 300 trials.

第三篇第 21–22 节先将每格频率当作精确条件概率，另设四格等概率。这种相容性演算和第 23–25 节按实际试次求的尾概率用不同权重。合并行是假定 545 轮预先固定的示范。没有逐事件顺序、时间窗或随机源记录，不对实验重做审计。两种合并读法见[第二篇实验论文第 4 页](https://arxiv.org/pdf/1603.05705#page=4)。

Part III §§21–22 use equally weighted cells with frequencies temporarily treated as laws. §§23–25 use the observed trial counts. The pooled row illustrates an ideal fixed horizon of 545. These figures do not provide an event stream for auditing timing, event selection or settings. See [the second experiment, p. 4](https://arxiv.org/pdf/1603.05705#page=4) for the pooling issue.

第二篇第 13 节使用 [Spekkens et al., pp. 3–5](https://arxiv.org/pdf/0805.1463#page=4) 报告的两个中心值。将 0.851929 当作单题可达成功率，将 0.504 当作乘积可猜中概率的上限，演示怎样代入不等式。后一个是额外条件。这一步没有用中心值构造置信区间。Part II §13 is a conditional substitution of reported central values. The interpretation of 0.504 as a cap is an additional assumption. No confidence statement follows from substituting these numbers.

### 合成输入 · Synthetic inputs

[trace.csv](trace.csv) 存的是第三篇第 44 节的一条模拟路线。列为剩余轮数、抽对角题概率的分子、实际设置、胜负。分母固定 $2^{22}$。对角题 452 场全胜，另两格 829 场赢 510 场。裁判最终排除量子假设。这条路线不参与最优性证明。

The archived replay is a synthetic B run from [bell.cpp](bell.cpp), with a fixed simulation seed of 1281. Divide `diagonal_numerator` by $2^{22}$ for the probability before each draw. Read `setting` as a two-character label, preserving leading zeroes. The 962 wins and the final rejection illustrate the policy. A simulation is never used to certify error rates. Other platforms may produce different search candidates or random draws.

其余输入均由各程序中写出的模型、常数和试验条件给出。网页上的模拟使用浏览器随机数，只作示范。All other inputs are specified in the models and the source files. The interactive simulations are illustrative.

## 表格索引 · Map of the tables

CSV 文件均在 [tables](tables/) 下，用 UTF-8、逗号分隔、小数点和换行符 LF。分数写成 `a/b`。除明确标为上下界的列外，小数供阅读、绘图和数值核对。完整判断保留在程序里。

All CSV files use UTF-8, commas and LF endings. Rational strings use `a/b`. Unless identified as directed bounds, decimal fields are for reading, plots and numerical comparisons. The scripts retain the comparisons behind the claims.

| 篇 / Part | 生成程序 / Generator | 表 / Tables | 内容 / Meaning |
| --- | --- | --- | --- |
| I | [source.py](source.py) | [source](tables/source.csv) · [strength](tables/strength.csv) · [six](tables/six.csv) | 同签、重抽、批长与分批风险。Fresh or shared tickets, information and grouped risks |
| I | [source.py](source.py) | [classical_feedback](tables/classical_feedback.csv) · [trade](tables/trade.csv) · [certificate](tables/certificate.csv) · [filters](tables/filters.csv) | 纸条与两道量子试探。Feedback, a rational witness and filter parameters |
| I | [intervals.py](intervals.py) | [enclosures](tables/enclosures.csv) | 六颗下界与可达策略的有理数包围。Interval certificate for six emissions |
| II | [box.py](box.py) | [triples](tables/triples.csv) · [circle](tables/circle.csv) · [joint](tables/joint.csv) · [mean](tables/mean.csv) · [hidden](tables/hidden.csv) | 三项错误、联合猜测与隐藏乘积。Error triples, simultaneous guesses and hidden parity |
| II | [box.py](box.py) | [stability](tables/stability.csv) · [resolution](tables/resolution.csv) | 六维的充分精度与证明常数。Sufficient accuracy and stability constants |
| II | [memory.py](memory.py) | [memory](tables/memory.csv) · [horizon](tables/horizon.csv) | 校准输入下的维数界和固定轮数检验。Dimension bounds and fixed-horizon tests with a trusted source |
| III | [worlds.py](worlds.py) | [models](tables/models.csv) · [losses](tables/losses.csv) · [trials](tables/trials.csv) · [singlet](tables/singlet.csv) | 模型、计数、理想检验与一组可行方向。Model laws, aggregate counts, ideal tails and example directions |
| III | [worlds.py](worlds.py) | [repair](tables/repair.csv) · [brackets](tables/brackets.csv) · [sources](tables/sources.csv) · [settings](tables/settings.csv) | 局域修正、抽题概率下限及实现。Local repairs, setting floors and constructions |
| III | [bets.py](bets.py) | [growth](tables/growth.csv) · [lograte](tables/lograte.csv) · [tests](tables/tests.csv) | 对数增长、停止时间与两个可行检验。Growth, stopping bounds and two sufficient tests |
| IV | [repeat.py](repeat.py) | [meter](tables/meter.csv) · [repeats](tables/repeats.csv) | 三结果概率、抗偏差界及 24 组门槛。Three outcomes, distortion radii and 24 minima |

## 四次计算的边界 · What is certified

**Ⅰ　估计。** 每颗发射计一次。沿用或重抽是经典命令。自旋源的签由设备保管，可以按已知配方再次制备。第 25–36 节的下界允许中间量子操作和记忆。区间程序用有理数运算与整数平方根包围系数，检查区间两端斜率异号、内部各项不等式与风险范围。仅靠扫描旋钮不能证明最优。

[six.csv](tables/six.csv) 按第 17–18 节固定两点先验 $v=1/2$，给出平均风险或条件平均风险。例如三对的 $37/160$ 是这份先验下的值。若要求对所有旋钮都保底，三对取 [source.csv](tables/source.csv) 的 ¤paired_risk¤，约为 0.236183。

One unit buys one emission. In [six.csv](tables/six.csv), $37/160$ for three pairs is a Bayes risk at $v=1/2$. The corresponding minimax value in [source.csv](tables/source.csv) is about 0.236183. The observer has quantum memory and classical keep/redraw commands. Part I §§25–36 give the lower bound. Rational enclosures and integer square roots check the crossing and inequalities. The 64-dimensional checks in [matrix_check.py](matrix_check.py) reconstruct measurements on the original states as a separate test.

**Ⅱ　维数。** 第 16–24 节中的错误率是各问题分别最优时的错误率。第 25 节另起一项检验。源先均匀抽取两枚符号，再以各一半的概率发出对应的正交标记态或量子比特，编码器不能直接看到输入符号。仅有规定维数的传输，没有预共享纠缠和分支旁证。4105 轮最强检验的检出率仍小于 0.949935。4106 轮超过 3778 次正确即判大，等于时以 $171/200$ 概率判大。

The dimension statement uses true minimum errors. The count test has a calibrated 50/50 tag–qubit source, no extra channel and no shared entanglement. Its alternative is a specific ideal six-dimensional strategy. [memory.py](memory.py) brackets algebraic success probabilities and compares integer binomial tails. A separate 5,000-trial example allows the specified conditional drift. The `relaxed` row is an upper bound on attainable power. The `sufficient` rows give lower bounds on power.

**Ⅲ　抽题。** 第 12–18 节的局域模型允许抽题器与装置有共同过去，条件于隐藏变量时两开关独立，外面看到四格均匀。第 26 节改用独立于当前装置的私有抽题，允许两开关互相相关。两侧都可使用公开历史，记录只有格号和胜负。乙表各轮条件律固定。量子一侧每轮可换一张量子表。第 35 节限制平均停止时间，第 36 节起必须在预定轮数内裁决。

The dependent-setting model and the private adaptive experiment use different assumptions. In the latter, B has fixed conditional win probabilities. A quantum process may adapt to public history but cannot anticipate the private current choice. A one-sided expected stopping time and a two-sided fixed horizon have different meanings. The minimum of 1,281 is a computer-assisted result for the latter.

[bell.cpp](bell.cpp) 可以单独运行。推荐先用前面的 `--bell` 命令，它会自动在临时目录编译。To inspect the two witnesses and a synthetic path separately, run the following in a shell with a C++17 compiler.

```sh
work=$(mktemp -d)
c++ -std=c++17 -O3 bell.cpp -o "$work/bell"
"$work/bell" lower
"$work/bell" upper
"$work/bell" trace > "$work/replay.txt"
```

- `lower` 用凹函数弦线和向下取整。一次复算在 $t=49/32$ 得 $V_{1280}(t)\ge139170394056/2^{40}$。除以 $1+t$，较大错误率超过 0.0500048。The comparison rejecting 1,280 rounds uses integers.
- `upper` 将选题概率放在 $2^{-22}$ 的格点上，风险上界向上取整到 $2^{-40}$。一次构造的两个分子为 54903330168 和 54903330164。Both certified errors are below 0.049935. Floating point suggests candidates. It does not certify feasibility.
- `trace` 还将各层策略保存在内存中，由叶子向上用另一种取整顺序复算。这里一次得到 7,001,557 个节点，两个上界分子为 54903330168 和 54903329870。搜索舍入可能使不同平台返回别的可行分数。This higher-memory mode rechecks every stored node and then plays one synthetic path. The proof requires the inequalities. Compilers may select different valid strategies.

**Ⅳ　重复。** 每对系统各六维。给定过去，制备在本对测量的私有选择之前完成，两对之间不留量子记忆。`r` 是存储维数。`8/3` 与 `13/3` 是随机全存或只留经典信息的等效值，分别对应每对条件平均 1 和 2 量子比特。`s` 是备择的交换期望或纯度下限。`s=0` 对应正交，另两组见第 31 节。零误报列的原假设另要求相同纯态。

The counts in [repeats.csv](tables/repeats.csv) are in pairs. For each row compare the optimal power at `n-1` to the achieved power at `n`. Read `plus` and `minus` as two boundary counts. The third count is the remainder. For `s=0,1/2,1` use base triples $(5,6,7)$, $(15,11,7)$, $(2,1,0)$ respectively in the order plus, outside, minus. Raise each base to its count and multiply, with $0^0=1$. Call the alternative above the boundary product, or at equality with probability `tie_num_1e8 / 100000000`. [repeat_check.py](repeat_check.py) independently enumerates all relevant triples under `--full`.

第四篇第 12 节采用 [Roy 与 Scott 的加权基底构造](https://arxiv.org/abs/quant-ph/0703025)，第 11 节对照[有限记忆下分块测交换的方案](https://arxiv.org/pdf/2611.36429#page=30)。有限记忆的三结果模拟、条件平均预算和上表的具体试次数按正文推导。The measurement and the reduction to three outcomes are separated in the proof. See the references in each PDF for related literature. No priority claim is intended.

## 重建图文 · Rebuild

如只想核对，请运行开头的命令。以下步骤会更新本目录的表格、网页内嵌数据、图和 PDF，请在工作副本中执行。The following commands rewrite the generated files. The numerical checks above work without rebuilding the PDFs. The recorded build used Python 3.13.5.

```sh
work=$(mktemp -d)
python3 -m venv "$work/env"
. "$work/env/bin/activate"
python3 -m pip install -r requirements.txt
python3 check.py --write
python3 figures.py
python3 build.py lab paper box world repeat
python3 check.py --full --bell
```

- [requirements.txt](requirements.txt) 列的是本次构建用的版本。安装这些包可能要联网。Once installed, the rebuild uses local inputs. No external source data are downloaded.
- [figures.py](figures.py) 生成 27 组中英文图，每组有 SVG 与 PNG。[build.py](build.py) 以 [theme.typ](theme.typ) 和四份双语源文件排出八份 PDF，另将实验数据写入 [lab.html](lab.html)，打包为只含 `index.html` 的 [experiment.zip](experiment.zip)。Run `python3 build.py lab` to update the archive alone without the typesetting dependencies.
- 默认字体为 Hiragino Sans GB、Songti SC、Arial 和 Menlo。可分别通过 `NOTES_CJK_SANS`、`NOTES_CJK_SERIF`、`NOTES_LATIN_SANS` 和 `NOTES_MONO` 指定已安装的替代字体。排印使用 Typst 自带的数学字体。Changing fonts can change line and page breaks. Check them after a font substitution.
- 当前版本的核验包括表格逐字节比对。不同数学库对个别浮点末位的舍入可能不同。若发现差异，先查看具体列。图形字节和模拟轨迹不要求跨平台相同。The original matrix, interval and integer checks remain distinct from typography and simulation.
