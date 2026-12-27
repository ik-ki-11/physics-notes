# 三份记录 · 数据与复算 / Three reports · Reproduction

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English PDF](paper-en.pdf) · [排版源文件 / Source](paper.typ)

全部实验来自文中指定的离散双环，没有外部观测数据。下列命令在 `gluing/` 内运行。地图编号、立方体角标和符号码均为字符串，请保留前导零。大整数不要用浮点表格软件读入。主张以精确整数和有理数为准。

All data are synthetic. Run inside `gluing/`. Keep map IDs, corner IDs and code words as strings with leading zeros. Avoid automatic floating-point conversion of large integers. All decisions use exact arithmetic.

## 1　先查一个反例 / Start small

```sh
python3 -S check.py
```

仅用标准库。临时重算 13 张表并逐字节比对。另从初始激励出发，直接推进波形，独立核对两套协议共 1,440 次实验。逐个遍历 2,678 种填法，验证它们的配对计数相同、校验互异。最后用 36 个单位初态检验删一亮一的临界左关系，并比对离线压缩包与单页源文件。

Standard library only. Recompute 13 CSVs in a temporary directory and compare bytes. A separate forward implementation checks all 1,440 pulses. Enumerate the 2,678 histograms and verify their identical margins and distinct checksums. Test the supplied extremal left relation on each of 36 basis states and compare the archive against its HTML source.

## 2　完整复算 / Full run

```sh
python3 -m venv /tmp/two-rings-env
. /tmp/two-rings-env/bin/activate
python3 -m pip install python-flint==0.9.0
python3 check.py --full
```

额外检查按素数逐层检验的整格和实初态实验，20 张表全部重新计算并比对。`python3 check.py --write` 会重建 `tables/` 中的发布表。请保持断言开启。测试环境为 Python 3.13.5。

This adds the integer lattice and initial-wave experiments. The full run compares all 20 CSVs. Use `python3 check.py --write` to regenerate the published tables in place. Leave assertions enabled. Tested with Python 3.13.5.

## 3　各表的含义 / Table guide

**[model.py](model.py)** 沿用[前一篇的传播器](../one-knock/apparatus.py)，按听筒行向后传播。第 2 拍的整数读数乘 $931491/1030301000$，第 3 拍的整数读数乘 $912673/208120802000000$ 即为物理振幅。两场发射分别为 $(1,-2,-1)$ 与 $(1,0,0)$，均在第 2 拍转双倍角。第 25 节起不切换，直接用物理振幅。 <br>
The microphone rows propagate backwards. Multiply integer readings by the respective units above. The third protocol uses ordinary rotations throughout and physical units.

| 程序与章节 / Script and sections | 数据 / Files | 核对内容 / What to check |
| --- | --- | --- |
| [matching.py](matching.py) §§1–7 | [matching](tables/matching.csv) · [ghosts](tables/ghosts.csv) · [cycle](tables/cycle.csv) | 720 个接线矩阵与结果，348 个假点的首个失败原因、证人和最大范数距离，26 份逐边选择。Matrix entries, reports, first failure, pair witnesses, distances and edge choices. |
| [lifts.py](lifts.py) §§8–10, 32 | [degrees](tables/degrees.csv) · [places](tables/places.csv) · [first_test](tables/first_test.csv) | 最高总次数、真矩阵秩、幸存数；每个素数的迭代轮数和累计降指数，每份假记录首次被拒绝的位置。Degree, rank, survivors, index exponents and first rejections. |
| [population.py](population.py) §§11–15, 22 | [population](tables/population.csv) · [cubes](tables/cubes.csv) · [coding](tables/coding.csv) | 三元组图数、剥离轮次、两个箱子的符号和五种局部划分的所有组合。Map multiplicities, peeling rounds, signed cubes and 125 triples of partitions. |
| [population.py](population.py) §§14–15 | [holes](tables/holes.csv) · [boxes](tables/boxes.csv) | 520 份假点的配对见证、连通性检验、污染上限与 19 个七角补法。Pair witnesses, link tests, contamination caps and seven-corner fillings. |
| [bits.py](bits.py) §§16–21 | [fibres](tables/fibres.csv) · [short_vectors](tables/short_vectors.csv) · [budgets](tables/budgets.csv) | 固定宽度和的最大纤维，指数 5423–5429 的零值差，按批量给出的下界。Fibre maxima, short kernel vectors and bounds by batch size. |
| [counts.py](counts.py) §§23–24 | [collision](tables/collision.csv) · [precision](tables/precision.csv) | 首对碰撞的两份非负直方图，最低位校验下的最小间隔、达到间隔的差、物理均值临界误差。First collision, attainable gaps, witnesses and exact physical radii. |
| [waves.py](waves.py) §§25–31 | [wave_maps](tables/wave_maps.csv) · [wave_ranks](tables/wave_ranks.csv) | 每图首次非零障碍、任删检验、长度 1 至 18 的各站与块矩阵秩。First obstruction, deletion tests, individual and stacked ranks. |
| [waves.py](waves.py) §§29–30 | [wave_pulses](tables/wave_pulses.csv) · [wave_witness](tables/wave_witness.csv) | 1,260 种删亮位置的精确半径和一份最紧见证。Exact radii for all patterns and one attaining relation. |

### 容易误读的列 / Reading the certificates

- `places.finished_prime=0` 表示最后一个假点已被排除，未求完九次格指数。次数较低已拒绝的点不再送入高次检验。附常数坐标后，低次测试也是高次测试。`first_test` 的轮次依赖基和顺序，首次可分的次数不依赖。 <br>
  Zero means an early stop. No complete degree-nine index is claimed. Lower-degree tests remain available. The first degree is intrinsic, while the rejection round can depend on basis and ordering.
- `holes.id=168` 是正文例子。设图数向量为 $m$，七角补法为 $d$。消元要求 $m+\lambda d+s h_1+t h_2\ge0$，其中 $\lambda=720\alpha/(1-\alpha)$。逐步消去 $t,s$，再代回见证。`link_x=1` 等表示该站的邻接图已经给出反证。 <br>
  ID 168 is the worked example. Eliminate $t,s$ from the displayed inequalities and back-substitute a witness. A link flag of one means a separating component exists.
- `short_vectors.b=*` 覆盖该行的全部 $0\le b<a$。合法差满足 $L\le400$。对 $0\le n\le100$，横坐标范围是 $-\min(\lfloor(400-3n)/4\rfloor,\lfloor(400-4n)/3\rfloor)\le m\le100-n$。 <br>
  A star covers every residue. The displayed interval is the full section at height $n$. Negation covers negative heights. Bounds count the entire preassigned output group.
- `wave_maps.parallel` 计左核列向量中线性相关的无序对。`lower` 是一组基给的下界。`wave_pulses.num/den` 才是对整套地图取最小后的距离。代码在余维较高时补充正交投影下界，对最优位置求出临界初态并逐项代回。 <br>
  The parallel count refers to unordered dependent column pairs. The per-map basis lower bound differs from the exact union distance in `num/den`. Projection bounds cover higher codimensions. A rational solve verifies attainability.
- `coding` 只计每站每次输出的定长位数，假定另知编码后三站的精确联合分布。`budgets` 计一批试次最后补发的位数。 <br>
  Local output widths assuming exact encoded laws and a final message for one batch are different resources.

## 4　图片、手稿、离线页 / Figures, PDFs and lab

```sh
python3 -m pip install matplotlib==3.11.2 numpy==2.5.5 typst==0.15.2
python3 figures.py
python3 build.py
```

[绘图程序](figures.py)生成中英文 PNG 和文字转路径的 SVG。[构建程序](build.py)用同一份 [Typst 稿](paper.typ) 生成两本 PDF，把 [lab.html](lab.html) 原样打包为 [experiment.zip](experiment.zip) 里的 `index.html`。已随文提供成品。无需重画即可使用现有 SVG 编译。字体默认使用 macOS 上的 Hiragino Sans GB、Songti SC、Arial 和 Menlo，另用 Typst 自带的 Libertinus Serif 与 New Computer Modern Math。其他平台可设置 `NOTES_CJK_SANS`、`NOTES_CJK_SERIF`、`NOTES_LATIN_SANS`、`NOTES_MONO`。字体差异会影响换行。

The included SVGs suffice to compile both PDFs without regenerating plots. The build also packages the self-contained HTML as `index.html`. Override the four font families with the variables above if needed. Pagination may vary.

## 5　出处 / Sources

[手稿第 33–36 节](paper-zh.pdf#page=34)列出方法来源与具体区别。[OpenAI 数学手稿库说明](https://github.com/openai/math)和[原始摘要](https://github.com/openai/math/blob/main/CONTENTS.md)用于辨认合成算术上同调 I–IV。文中的素数分解、秩、最小信息量均在有限模型内单独证明或计算。

[Sections 33–36](paper-en.pdf#page=34) distinguish methodological inspiration from dependencies. The cited manuscripts are not assumptions of the computations here.
