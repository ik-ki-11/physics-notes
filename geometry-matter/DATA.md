# 数据与复算 · Data and replication

[中文导读](README.md) · [English guide](README.en.md) · [中文手稿](paper-zh.pdf) · [English manuscript](paper-en.pdf) · [实验 / Experiments](explore.html)

## 先做一次小检查 · Start with one calculation

以下命令都在 `geometry-matter/` 内运行。已有表格足以核算三笔账。第一行算同初值对照的额外丰度，第二行从白化残差重算三组 χ²，第三行比较第十二次测量能漏掉的物质量与十四、十五次测量给出的上界。

Run all commands from `geometry-matter/`. This example uses the standard library and the bundled tables. The three results are the excess over the equal-amplitude control, scores from whitened residuals, and a hidden mass fraction in the twelve-reading example alongside the two upper bounds at the same error.

```python
import csv
from pathlib import Path

def one(table, **keys):
    with Path("data", table + ".csv").open(encoding="utf-8") as f:
        return next(r for r in csv.DictReader(f)
                    if all(r[k] == str(v) for k, v in keys.items()))

r = one("combined", mass_eV="1e-19", fast_fraction="0.25",
        align1=1, align2=1, cut=48, free="0.408743970116046")
total = float(r["total_h2"])
print(1e6 * (total - float(r["iso_h2"])) / total)
s = one("residuals", model="two", mass_eV="1e-19")
print([sum(float(s[p + str(i)])**2 for i in range(1, n + 1))
       for p, n in [("G", 3), ("B", 9), ("L", 9)]])
q = one("noise_trials", t="0.004")
e = float(q["max_error_12"])
print(float(q["hidden"]), 12.465 * e, 4 * e)
```

预期约为 29.1718 ppm，(1.398, 7.901, 9.104) 和 (0.000333, 0.000106, 0.000034)。第三行的第一个量是构造出的下界，其余两项是不同实验的上界。这三组 χ² 检验的是同一个固定参数模型，不涉及最优参数的置信区间。

Expect approximately 29.1718 ppm, (1.398, 7.901, 9.104) and (0.000333, 0.000106, 0.000034). The last line compares a realised lower bound with two upper bounds for different designs. The three scores evaluate one fixed model. No parameter confidence region follows from them.

## 四种复算深度 · Four levels of replication

**1. 核对已附结果 · Verify the bundled results.** 用 Python 3.13.5 测试过。建立独立环境后只需 NumPy 和 SciPy。第一条复算命令不会联网。不要加 `-O`，它会禁用断言。

Tested with Python 3.13.5. The offline checks need NumPy and SciPy only, once installed. Run with assertions enabled. Use a fresh working copy if you want to keep the published files for comparison.

```sh
python3.13 -m venv .venv
. .venv/bin/activate
python -m pip install numpy==2.5.5 scipy==1.18.1
python reproduce.py check
```

**2. 只重算推导和思想实验 · Recompute the self-contained calculations.** 加装 FLINT 的 Python 接口就能检验补测次数，也能运行全部 `core` 脚本。下面前两条脚本只重算速度反推和补测方案。最后一条会再次运行它们，另做曲率、量子投影、热史、区间界和有限振幅积分。

Add the Python bindings for FLINT. Run the two short scripts to reproduce the inversion and measurement counts. Alternatively, `core` includes them and the geometry, quantum projection, early universe, interval enclosures and finite-amplitude calculations.

```sh
python -m pip install python-flint==0.9.0
python inverse.py
python design.py
# Or rerun the entire local calculation
python reproduce.py core
```

**3. 从公开输入重算 · Regenerate from public inputs.** 需要 `curl`、`make`、C/C++ 编译器和 GNU Fortran。实测使用 GNU Fortran 14.4.0。`classy` 可能要从源码编译。以下为完整路径，会写入 `data/`。原始下载、Fortran 程序和模型缓存都在项目外。`WAVE_CACHE` 可另指向一个新的空目录，用于独立复算。

Requires `curl`, `make`, C/C++ compilers and GNU Fortran (tested with 14.4.0). The CLASS wrapper may build from source. This sequence overwrites the output tables. Archives, the compiled solver and raw model cache live outside the project. Set `WAVE_CACHE` to a new empty directory to force a clean run.

```sh
python -m pip install -r requirements.txt
export WAVE_CACHE="$HOME/.cache/physics-notes/matter-1"
python inputs.py --build
python reproduce.py all --verify
```

- `python inputs.py` 只下载并核对固定归档。`--build` 还会在缓存区用 `make` 编译 AxiECAMB。默认 `FC=gfortran`，也可指定可执行文件路径。若归档摘要不符，先核实上游内容或打包变更。<br>
  `inputs.py` downloads and verifies fixed archives. The optional `--build` runs `make` in the AxiECAMB cache. Set `FC` for a different GNU Fortran path. Investigate upstream changes before replacing any mismatched archive digest.
- 若 macOS 的 C++ 头文件找不到，先在当前 shell 设置 `export SDKROOT="$(xcrun --show-sdk-path)"`、`export CC=/usr/bin/clang CXX=/usr/bin/clang++` 和 `export CPLUS_INCLUDE_PATH="$SDKROOT/usr/include/c++/v1"`，再装依赖。<br>
  On macOS, the three environment settings above can help if the C++ headers cannot be found. Set them before installing requirements.
- `all` 先生成基准和零动量对照，然后运行 `core`、增长和透镜、坍缩、三波与粒子对照，最后执行检查。`sky` 和 `relic` 是局部重跑模式，依赖随稿附带或上一步算出的表。`--verify` 额外调用 Cobaya 的 CMBlikes。<br>
  `all` builds the reference and zero-momentum controls before the core, remaining sky, collapse, angular and particle calculations, then checks the results. `sky` and `relic` rerun individual groups using the included or regenerated prerequisites. `--verify` also calls Cobaya CMBlikes.

**4. 重建图文 · Rebuild figures and text.** 需要 Matplotlib 和 Python 版 Typst。图使用数据表，正文中的表格和叙述保留出版时的数值。更改参数后须重新核对正文。实验页内嵌的数据保留约七位有效数字，读完整精度请看 CSV。

The figures use the tables. Numerical prose and typeset tables in [paper.typ](paper.typ) describe the published run. Review them manually if changing parameters. The offline page embeds selected data at about seven significant digits. Use the CSV files for numerical work.

```sh
python reproduce.py paper
# Only refresh the embedded data in the existing experiment page
python build.py --lab
# Only compile the two PDFs with the existing SVG files
python build.py --pdf
```

中文绘图可用 `NOTES_CJK` 指向字体文件。仅画英文图可执行 `python figures.py --language en`。PDF 默认使用 Hiragino Sans GB、Songti SC、Arial、Menlo 和 Typst 自带字体。用 `NOTES_CJK_SANS`、`NOTES_CJK_SERIF`、`NOTES_LATIN_SANS`、`NOTES_MONO` 指定其他已安装的**字体族名**。换字体后应检查换页。

For plots, set `NOTES_CJK` to a font **file** or run `python figures.py --language en` for the English figures alone. For PDF text, override the four system **family names** with the variables above. Check pagination if substituting fonts. The published PDFs require no font installation.

## 公开输入 · Public inputs

[inputs.py](inputs.py) 记录三个归档的固定提交及 SHA-256。上游源码和原始数据不随稿再分发。下表给出这次实际取用的版本。

[inputs.py](inputs.py) pins revisions and SHA-256 digests. The upstream code and raw archives are downloaded separately.

| 输入 / Input | 用途 / Use |
| --- | --- |
| [AxiECAMB · 9f9a9a0](https://github.com/Ra-yne/AxiECAMB/tree/9f9a9a077c644081f804214b60456040b4681214) | 零动量标量场的独立求解器。 [waves.py](waves.py) generates parameter files and reads the unchanged Fortran executable’s output. |
| [BOSS DR12 · bb0c1c9](https://github.com/CobayaSampler/bao_data/tree/bb0c1c9009dc76d1391300e169e8df38fd1096db) | `sdss_DR12Consensus_final.dat`, `final_consensus_covtot_dM_Hz_fsig.txt`. 每个红移三项。 Three entries per redshift, including covariance between redshifts. |
| [Planck PR3 · 621f4c5](https://github.com/CobayaSampler/planck_supp_data_and_covmats/tree/621f4c5db33b08f4d28527e3459a922476f49618/lensing/2018) | `consext8` and `CMBmarged`. 九段透镜、协方差、窗口与线性修正。 Nine lensing bands with response corrections through $L=2500$. |
| [CAMB](https://github.com/cmbant/CAMB) · [CLASS](https://github.com/lesgourg/class_public) · [Cobaya](https://github.com/CobayaSampler/cobaya) | 分别用于冷基准、粒子对照与透镜复核。 Cold reference, particle comparison and likelihood verification. Versions in [requirements.txt](requirements.txt). |

两次使用独立缓存、重新编译的同机复算给出一致的表格。七组谱在本地和 Cobaya 的透镜分数相差不超过 $5\times10^{-13}$。不同编译器、硬件和数学库可改变末位。程序对齐不能替代物理建模的误差分析，见 §§33–37、48、73。

Two runs with separate caches and solver builds on the same machine reproduced the tables. Local and Cobaya lensing scores for seven spectra agreed to within $5\times10^{-13}$. Last digits can vary across machines, compilers and libraries. See §§33–37, 48 and 73 for the larger modelling uncertainties.

## 文件索引 · Output index

[common.py](common.py) 管单位、参数和表格格式。[observations.py](observations.py) 管观测次序、窗口和协方差。[reproduce.py](reproduce.py) 规定运行顺序。[checks.py](checks.py) 实施数值与反例检查。

[common.py](common.py) sets units, reference values and table formats. [observations.py](observations.py) handles data order, windows and covariance. [reproduce.py](reproduce.py) orders the runs. [checks.py](checks.py) checks invariants and negative examples.

| 节 / § | 程序 / Script | 内容 / Content | 输出 / Output |
| --- | --- | --- | --- |
| 2–9 | [geometry.py](geometry.py) | 局部体积、交叉尺与投影量子态<br>Local volume, crossed rulers and projected quantum state | [rulers](data/rulers.csv) · [two_modes](data/two_modes.csv) |
| 3–6 | [octahedron.py](octahedron.py) | 十二条边、欧氏实现、分辨率<br>Twelve edges, Euclidean realisation and resolution | [edges](data/edges.csv) · [octahedron](data/octahedron.csv) · [resolution](data/resolution.csv) |
| 7–9, 65 | [beam.py](beam.py) | 测地线打靶、窗口与光束涨落<br>Geodesic shooting, windows and optical fluctuations | [beam_shots](data/beam_shots.csv) · [windows](data/windows.csv) · [local_signals](data/local_signals.csv) · [beam_checks](data/beam_checks.json) |
| 10–13, 62–64 | [past.py](past.py) | 静态过去的温度界与散射<br>Temperature bound and scattering in the static-past model | [past](data/past.json) · [scattering](data/scattering.csv) · [heavy_bound](data/heavy_bound.csv) |
| 14–18, 66–67 | [hot.py](hot.py) | 振荡作用量、响应与截断<br>Action, response and cutoff dependence | [radiation](data/radiation.json) · [hot_kernel](data/hot_kernel.csv) · [hot_cuts](data/hot_cuts.csv) · [hot_scan](data/hot_scan.csv) · [streaming_kernel](data/streaming_kernel.csv) |
| 18–21, 68–71 | [certify.py](certify.py) | 辐射极限的区间包围与尾界<br>Enclosures and tails in the radiation limit | [enclosures](data/enclosures.json) · [mix_bounds](data/mix_bounds.json) |
| 19–21 | [superpose.py](superpose.py) | 有向交叉作用和混合<br>Directed cross terms and mixtures | [cross_terms](data/cross_terms.csv) · [mixtures](data/mixtures.csv) |
| 22–24, 72 | [finite.py](finite.py) | 单一波数、弱场极限与初值反算<br>Single carrier, weak limit and shooting | [weak_limit](data/weak_limit.csv) · [finite](data/finite.csv) · [shooting](data/shooting.csv) |
| 22–25, 72 | [combined.py](combined.py) | 两波的非线性背景和分项丰度<br>Nonlinear two-wave background and abundance budget | [combined](data/combined.csv) |
| 18–21 | [diagnose.py](diagnose.py) | 符号、响应矩阵与时间演化<br>Sign, response matrix and histories | [sign_curve](data/sign_curve.csv) · [mix_curve](data/mix_curve.csv) · [mixture](data/mixture.json) · [history](data/history.csv) · [envelope](data/envelope.csv) |
| 45–46 | [balance.py](balance.py) | 二阶矩相等时的三波区间检验<br>Three-carrier bounds at balanced second moments | [balance](data/balance.json) |
| 47 | [thermal.py](thermal.py) | 电子与正电子的平衡分布和退耦对照<br>Equilibrium pairs and decoupling sensitivity | [plasma](data/plasma.csv) · [thermal](data/thermal.csv) |
| 26–30 | [standard.py](standard.py) | CAMB 基准、功率和透镜势谱<br>CAMB reference, power and lensing potential | [reference](data/reference.json) · [reference_power](data/reference_power.csv) · [reference_lens](data/reference_lens.csv) |
| 26–31, 73 | [survey.py](survey.py) | AxiECAMB 参数扫描、观测向量、阈值和精度<br>AxiECAMB scan, observational vectors, thresholds and precision | [control](data/control.csv) · [predictions](data/predictions.csv) · [power_ratios](data/power_ratios.csv) · [boss_points](data/boss_points.csv) · [lens_points](data/lens_points.csv) · [criteria](data/criteria.json) · [precision](data/precision.csv) |
| 37 | [weight.py](weight.py) | 只改冷物质丰度时的响应<br>Change of cold abundance alone | [derivative](data/derivative.csv) · [budget](data/budget.csv) |
| 32–36 | [streams.py](streams.py) | 单一载波的方向、投影和冷对照<br>Single-carrier directions, projection and matched cold reference | [streams](data/streams.csv) · [stream_points](data/stream_points.csv) · [stream_power](data/stream_power.csv) · [directions](data/directions.csv) · [matched_cold](data/matched_cold.csv) · [stream_checks](data/stream_checks.csv) · [limber](data/limber.csv) |
| 35–37 | [mixstreams.py](mixstreams.py) | 两波的主结果、误差变体与预报<br>Two-carrier models, sensitivity variants and predictions | [mixed_streams](data/mixed_streams.csv) · [mixed_points](data/mixed_points.csv) · [mixed_power](data/mixed_power.csv) · [mixed_budget](data/mixed_budget.csv) |
| 36 | [particles.py](particles.py) | CLASS 各向同性粒子与流体对照<br>CLASS isotropic particles and fluid variants | [relic](data/relic.csv) · [relic_power](data/relic_power.csv) |
| 36 | [mixrelic.py](mixrelic.py) | 两种动量的粒子对照<br>Two-momentum particle comparison | [mixed_relic](data/mixed_relic.csv) · [mixed_relic_power](data/mixed_relic_power.csv) |
| 38–41 | [collapse.py](collapse.py) | 合成球对称峰、投影与偏折角<br>Synthetic spherical peak, projection and deflection | [collapse](data/collapse.csv) · [peak_profiles](data/peak_profiles.csv) · [peak_lens](data/peak_lens.csv) · [peak_matching](data/peak_matching.csv) · [peak](data/peak.json) |
| 48 | [angular.py](angular.py) | 三波的角积分、预测与功率比<br>Three-carrier angle integral, predictions and power ratios | [angular](data/angular.csv) · [angular_points](data/angular_points.csv) · [angular_power](data/angular_power.csv) |
| 49–53 | [inverse.py](inverse.py) | 匿名余弦读数、边际反推、伪装与留出检验<br>Cosine record, marginals, impostor and held-out tests | [probes](data/probes.csv) · [inverse](data/inverse.json) · [diagonals](data/diagonals.csv) · [comparison](data/comparison.csv) · [unseen](data/unseen.csv) |
| 54–59 | [design.py](design.py) | 补测方案、噪声反例和秩证明<br>Probe choices, perturbations and rank certificates | [design_probes](data/design_probes.csv) · [design](data/design.csv) · [noise_trials](data/noise_trials.csv) · [rank](data/rank.json) |
| 60 | [information.py](information.py) | 真实增长差、白化残差和可分辨度<br>Growth contrast, whitened residuals and distinguishability | [growth_contrast](data/growth_contrast.json) · [residuals](data/residuals.csv) · [separation](data/separation.csv) |
| 61 | [tomography.py](tomography.py) | 九条局部光线和一份密度读数<br>Nine local rays and one density reading | [tomography](data/tomography.json) |

## 常用列和单位 · Columns and units

- `mass_eV` 为标量质量，单位 eV。`k_h` 为结构的共动波数，单位 $h\,\mathrm{Mpc}^{-1}$。`q_Mpc` 为载波共动波数，单位 $\mathrm{Mpc}^{-1}$。`beta` 为 $q/(ma_m)$，使用自然单位。<br>
  `mass_eV` is the field mass. Structure wavenumbers `k_h` carry the factor $h$ in the unit. Carrier wavenumbers `q_Mpc` do not. `beta` is dimensionless.
- `total_h2`、`iso_h2`、`delta_h2` 均为 $\Omega h^2$ 的值或差。`share` 为无量纲比值，乘 $10^6$ 才是 ppm。`fast_fraction` 为初始丰度预算中的短波份额，`fast_today` 为演化后的份额。`free` 是自由飞行辐射的份额。<br>
  Density columns use $\Omega h^2$. Multiply `share` by one million to get ppm. The initial budget fraction and evolved short-wave fraction differ. `free` is the free-streaming radiation share.
- `variant=primary` 为主设置。`P02`、`P1`、`P5` 是红移 3 的三处线性功率比。`band` 是 8 至 12 的对数波数平均。`planck4`、`nl9` 依次改变频段数或借用冷模型的非线性比，均为稳健性检查。<br>
  Use `primary` where present. Individual power ratios are evaluated at 0.2, 1 and 5. `band` averages over logarithmic wavenumber. `planck4` and `nl9` test a shorter multipole range and a cold nonlinear correction separately.
- `B1`–`B9` 按红移 0.38、0.51、0.61 排列，各为 $D_M r_f/r_d$（Mpc）、$H r_d/r_f$（km/s/Mpc）和 $f\sigma_8$，$r_f=147.78$ Mpc。`L1`–`L9` 为透镜重建频段。`reference_lens` 中的谱已经乘 $[L(L+1)]^2/(2\pi)$。<br>
  In prediction tables, `B1`–`B9` are triples of scaled distance, expansion rate and growth in increasing redshift order. `L1`–`L9` are predicted lens bands. The reference lensing potential spectrum includes the factor above.
- **例外 / Exception.** [residuals.csv](data/residuals.csv) 的 `G`、`B`、`L` 是三套分别白化的残差。求每一组的平方和得分。相减后求平方和得到两个预测间的协方差距离平方。不能把 `G` 和 `B` 相加。<br>
  These columns are independently whitened residuals. Square and sum within a group to obtain its χ². Subtract two rows before squaring to obtain a squared covariance distance. The growth subset `G` is already part of `B`.
- `peak_lens` 中 `b_kpc` 为物理投影半径，`angle_mas` 为约化偏折角（毫角秒），`kappa` 和 `shear` 无量纲。<br>
  Projected radii are physical kpc. Deflections are reduced angles in milliarcseconds. Convergence and shear are dimensionless.
- `design_probes` 里的 `nx, ny, nz` 要乘 $\pi/16$。`G12`、`G14`、`G15` 是每个设计选用哪些行的标记。`noise_trials` 中的 `hidden` 是显式构造的份额。`rank.json` 给出每批排除的数目、所用列号和最小通过值，列号从 0 起。<br>
  Multiply the probe indices by $\pi/16$. Selection flags identify the three designs. The noise trials give constructed examples. Rank certificates record groups of tuples, zero-based column indices and minimum accepted integer magnitudes. [design.py](design.py) reruns the complete enumeration.
