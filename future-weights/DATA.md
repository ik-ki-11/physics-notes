# 复算与出处 · Reproduction and sources

[中文](README.md) · [English](README.en.md) · [中文手稿](paper-zh.pdf) · [English manuscript](paper-en.pdf)

两种语言共用 [paper.typ](paper.typ) 的公式。所有例子都是合成的，没有观测样本。引力部分引用一组预印本，有限模型从波动方程、复向量和明确的读出规则开始。

Both editions share the equations in [paper.typ](paper.typ). All examples are synthetic. The gravity discussion takes a preprint as its starting point. The finite model starts from a wave equation, complex vectors and specified readouts.

## 在本目录运行 · Run in this directory

    python3 -m venv /tmp/physics-future-env
    source /tmp/physics-future-env/bin/activate
    python -m pip install -r requirements.txt
    python model.py
    python check.py
    python figures.py
    python build.py

实际使用 Python 3.13.5。只跑前两个脚本仅需 NumPy。图的默认中文字体是 Hiragino Sans GB。重排 PDF 还用到 Arial、Songti SC、Menlo 及 Typst 自带字体。可按本机字体设置 NOTES_CJK_SANS、NOTES_CJK_SERIF、NOTES_LATIN_SANS、NOTES_MONO。Linux 可用 Noto Sans CJK SC、Noto Serif CJK SC、Liberation Sans 和 DejaVu Sans Mono。更换字体可能改变分页。代码不下载数据。

Tested with Python 3.13.5. Only NumPy is required for the first two scripts. Rebuilding figures uses Hiragino Sans GB by default. The PDFs also use Arial, Songti SC, Menlo and Typst fonts. Set NOTES_CJK_SANS, NOTES_CJK_SERIF, NOTES_LATIN_SANS and NOTES_MONO to installed families as needed. Font changes can alter page breaks. The scripts fetch no data.

| 文件 / File | 如何核查 / What to check |
|---|---|
| [model.py](model.py) | 从四个列向量生成相关矩阵、最优混合与三个表。Builds the Gram matrix, optimal mixtures and all CSV files. |
| [check.py](check.py) | 用有向边表独立重建矩阵。七组检查均输出 PASS。Rebuilds the matrix from edge phases and runs seven groups of checks. |
| [tables/masks.csv](tables/masks.csv) | 每行一套旋钮，按四分之一圈计，首路定为零。Rows are settings in quarter turns with a fixed first phase. |
| [tables/visibility.csv](tables/visibility.csv) | 步长 0.001，另插入临界点。共 1,002 个可见度。Transmission, least mean squared chordal departure and feasibility for a phase lottery. |
| [tables/batches.csv](tables/batches.csv) | 1 到 100 次。仅限每次都达到相位上限。Squared Frobenius errors for equal-duration batches of saturating settings only. |
| [figures.py](figures.py) | 四组图均由公式生成。Draws the four bilingual figures from the formulas. |
| [build.py](build.py) | 生成中英文 PDF，将 [lab.html](lab.html) 原样打包为 [experiment.zip](experiment.zip) 内的 index.html。Builds both PDFs and packs the self-contained lab. |

下载实验包后解压，双击 index.html。右上角切到 English。一个文件即可离线运行。实验从四路振幅开始，无法操控真实的时空延拓。

Unzip the lab, open index.html and switch language at the top. One file runs offline. The controls act on four wave amplitudes. They do not manipulate spacetime extensions.

## 等式与误差 · Identities and error controls

- 第 8–11 节用复内积，线性在第二个变量。路径矩阵约定为 $C_{ij}=\mathbb E[z_i\bar z_j]$。若记录器向量是 $E_j=\bar v_j$，则 $C_{ij}=\langle E_j,E_i\rangle=v_i^\dagger v_j$。The conjugation aligns the Gram and partial-trace conventions. The six pairwise distances are those of rank-one projectors divided by $\sqrt2$.
- 第 12–15 节的上界是对连续相位的证明。把首相位固定后，代码枚举 $4^3=64$ 个四次单位根设置，核对有且只有四个取等者。The grid checks the equality recipes. The continuous bound comes from the polynomial argument. The two odd coefficients cancel exactly.
- 第 16–17、26 节用整数枚举核对到 24 次，在零和格基底上算行列式及生成元的阶。The index is four. Enumeration checks the minimum through 24 trials. The order-four obstruction is a property of exact replication under the stated batching rule.
- 第 18–21 节逐点重建整个矩阵，并用夹角公式独立检查最低代价。双精度矩阵比较用绝对容差 $4\times10^{-13}$。额外抽 20,000 个纯态，种子 605，仅作数值排错。The reported cost is a minimum over decompositions into unit scalar-wave vectors. Random checks supplement the proof. The fixed-run 44-pass calculation assumes a conditional cap each trial, without discarding outcomes.
- 第 22–25 节重新代入两次脉冲和记录器。取 $\hbar=1$ 并假设有限维、共同初态、有界线性耦合。The finite probe inequality is conditional. No coupling, coherent control of geometries or Born rule follows here from the Einstein equations.

## 文献与旧稿 · Reading trail

1. [Vacuum gravitational collapse I, Theorems A and B](https://github.com/openai/math/blob/main/preprints/Vacuum-gravitational-collapse-I-Failure-of-weak-and-strong-cosmic-censorship-in-vacuum-December-30-2026/build/main.tex#L210-L354) and [formalisation scope](https://github.com/openai/math/blob/main/lean/docs/390.md). 条件性引用，未重跑 Lean。We use the reported extension and tidal comparison statements conditionally. No Lean rerun.
2. [Athanassoulis & Paul, On the selection of the classical limit for potentials with BV derivatives](https://arxiv.org/pdf/1201.5622#page=4), Theorem 2.1 and Corollary 2.2. 半经典集中极限，保留初态族的微观信息。The limiting point loses information about the initial family.
3. [Hartle, Spacetime Quantum Mechanics and the Quantum Mechanics of Spacetime](https://arxiv.org/pdf/gr-qc/9304006#page=43), §IV. 历史粗粒化、交叉项与概率加法。Coarse graining and probability sum rules.
4. [Kayser, Luoma & Strunz, Geometric Characterization of True Quantum Decoherence](https://arxiv.org/pdf/1508.04027#page=3), Eq. (4) and §IV. 四面体相关矩阵及白噪声线已有先例。Their noise fraction is $1-v$. A change of ordering or conjugation just changes the orientation convention here.
5. [Szymusiak, Pure states of maximum uncertainty with respect to a given POVM](https://arxiv.org/pdf/1701.01139#page=5), Theorem 2 and Remark 2. 对四面体测量概率 $p_j=t_j^2/2$ 最大化 $\sum_j\sqrt{p_j}$ 给同一极值。Rényi order one half gives the equivalent extremum.
6. [Girard et al., On the mixed-unitary rank of quantum channels](https://cs.uwaterloo.ca/~watrous/Papers/MixedUnitaryRank.pdf#page=19), Propositions 12–13. 复相关矩阵的相位混合与低维结论。Phase mixtures and the low-dimensional result.
7. [Euclidean geometry in the asymptotic spectrum of tensors, Theorem 1.1 and Fig. 1](https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L34-L75) and [the earlier wave essay](../standing-wave-notes/README.md). 按这一定价，固定张量时只看带标签距离。The price depends on labelled distances for each fixed tensor.
8. [Synthetic arithmetic cohomology I–IV](https://github.com/openai/math/blob/main/CONTENTS.md#family-387) and [三站随笔 / Three stations](../gluing/README.md). 只借局部比较与保留整结构的提问方式。本文计算的是图与循环群的上同调。These manuscripts motivate the questions. The actual arguments use graph and cyclic group cohomology and do not depend on the arithmetic preprints.

本篇没有优先权主张，未经同行评议。No priority or peer-review claim.
