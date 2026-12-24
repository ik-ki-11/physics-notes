# 数据字典 · Data guide

[中文导读](../README.md) · [English guide](../README.en.md) · [中文全文](../paper-zh.pdf) · [English manuscript](../paper-en.pdf)

所有输入都是合成算例。CSV 约保留 14 位有效数字。区间计算使用独立的解析表达式，不能用四舍五入后的 CSV 作为证明输入。

All cases are synthetic. CSVs keep approximately 14 significant digits. The certified bounds use analytic expressions independently of rounded CSV entries.

## 单位和记号 · Units and notation

- $c=\hbar=1$, $\zeta=2G/(\pi R^2)$, $\mu=mR$, $x=(k+1)^2$, $b=1+(\mu^2-1)/x$, $L=\ell(\ell+2)$. $R$ 是静态背景半径，$k$ 是占据阶数，$\ell$ 是探头阶数。Here $R$ is the static radius, $k$ the occupied degree and $\ell$ the output degree.
- `R3`, `R4`, `W` 指空间标量曲率、时空标量曲率及电 Weyl 潮汐的无量纲扰动，分别为手稿的 $X_3,X_4,X_E$。Multiply RMS values by $\zeta/R^2$ to recover physical curvature, and variances by its square.
- `C`, `T`, `B` 是静态平均方程的中间系数。除以共同单位后的几何诊断量满足 $E=-C-T$, $A=-4B$, $P=(A-E)/3$。The letters `S`, `V` and `TT` distinguish scalar, vector and transverse traceless sectors.

$$
(E,P,A)=\frac{16\pi G R^2}{\zeta^2}(\rho_g,p_g,\rho_g+3p_g).
$$

下表额外的 `/x` 或 `/(Nx)` 同时作用于三列。The same extra divisors apply to all three columns. Compute $w=P/E$ only when $E\ne0$. Use the fixed reference radius $R$ even in expansion.

## 从距离到读数 · Distance and response

| 文件 · File | 内容 · Contents |
| --- | --- |
| [cap.csv](cap.csv) | §4　角半径 `angle` 以弧度计。`D4`, `D8`, `D16` and `Dcap` are optimal distortions on even rings and the full cap. Zero denotes the small-radius limit of the argument. |
| [cells.csv](cells.csv) | §§6–7　常曲率 $K$ 和测地半径 $r$。`side4/3` are polygon sides, `joint4/3` the joint prices, `defect4/3` the separate minus joint prices and `K_est` the signed estimate. |
| [rays.csv](rays.csv) | §8　变曲率三球面。`eps` is the conformal amplitude. `K12…` and `est12…` are actual and inferred sectional curvatures. `s12…` are measured sides. `residual` bounds monitored numerical drift and endpoint mismatch for the shot rays. |
| [aperture.csv](aperture.csv) | §§14A–C　$r$ 以 $R$ 为单位。`T2…T8` are signed scalar transfer factors, `rms2…rms8` the measured RMS for $k=4$, $\mu=100$ in the long-clock limit. `C_apparent` is the inferred scalar intrinsic term, `C_fraction` its ratio to the true value. Endpoints $0,\pi/2$ are limits. |
| [polar.csv](polar.csv) | §14C　用极坐标直接解非线性测地线。`analytic` uses the harmonic integral, `shooting` a fourth-order centred difference of the independent calibrated ray calculation. |
| [blind.json](blind.json) | §14C　四阶零点的端点和函数值包围。The two endpoints have opposite signs. This proves existence inside the interval without asserting uniqueness. |
| [noise.csv](noise.csv) | §14C　首阶测距误差放大上界。`raw_bound` precedes division by the transfer. `corrected_l4_bound` includes inversion at degree four. |
| [berger.csv](berger.csv) | §§27E–F　略压扁的三球面。The normal to the cross follows the distinguished axis of the Berger metric. Compare the degree-two TT amplitude response `tensor_transfer` with `shooting` from geodesic boundary values at five radii in units of the slice radius. |

## 量子源与静态平均 · Quantum source and static averages

| 文件 · File | 内容 · Contents |
| --- | --- |
| [clock.csv](clock.csv) | §§10–14, 30　$k=4$, $\mu=100$, $\ell=2$. `tau` is the Gaussian standard deviation in units of $R$. `rms_*` traces nine scalar probes. `R3_parallel`, `R3_perpendicular`, `R3_60` are single-probe RMS values at 0°, 90° and 60°. `R3_var_*` separates number, stimulated-pair and vacuum-pair **variances**. The smaller vacuum index runs through 1600. |
| [plateau.csv](plateau.csv) | §§12–20　$k=4$，长时间极限。Each row covers one output degree at one mass. `C_S`, `T_V` and `C_TT` precede the sign reversal in $E$. `E,P,A` are totals over the three sectors for that degree. |
| [retarded.csv](retarded.csv) | §29　单条受迫声波。Absolute responses per unit forcing with zero initial data at frequency ratios 1, 1.1 and 1.5. `envelope` gives the leading resonant growth. |
| [shell.csv](shell.csv) | §20　$\mu=1$，每个 $k$ 加完保留的所有等能线。All columns except `k` divide by $x$. |
| [roots.csv](roots.csv) | §21　三个静态匹配的近似根。`target` is $w$. `slope` is $-d\log\rho_g/d\log R$ across static solutions at fixed $k,m$. `rho_ratio_over_zeta` equals $\rho_g/(\zeta\rho_1)$. |
| [brackets.csv](brackets.csv) | §§21, 31　分数形式的下上界。Each endpoint brackets $E/x$ and the residual $[A-(1+3w)E]/x$ by exact rational arithmetic. |
| [nonresonance.csv](nonresonance.csv) | §31　静态根与声学极点不重合。Coefficients of the residual multiplied by $b$, reduced modulo the listed prime. The last column is the Legendre symbol of the discriminant. |
| [smoothing.csv](smoothing.csv) | §21　只改静态角分辨率。Cases follow the order in `roots.csv`. A metric mode of degree $\ell$ receives the factor $\exp(-\sigma^2 L/2)$ in amplitude. `blur_times_kplus1` is $\sigma(k+1)$. |

## 膨胀 · Expansion

[expansion.csv](expansion.csv) 使用 $u=a/R$，有 180 个采样点。Every triple contains density, pressure and the active combination, in that order. All models here have $mR=1$. The first four groups retain equal-energy number terms in the asymptotically static past.

| 列前缀 · Prefix | 对象 · Observable | 额外除数 · Divisor |
| --- | --- | ---: |
| `tuned_` | §26　三粒子叠加的连通部分。Connected two-branch state, $k=1024,N=3$, tuned once at $u=1$. | $Nx$ |
| `single_` | §22　只保留一个分支。Single condensate branch with the same $k,N$. | $Nx$ |
| `restored_` | §26　加回同一投影下平均扰动的平方。Second moment including the squared mean response. | $Nx$ |
| `near_` | §27　未经配平的一粒子对照。One particle, $k=556$. | $x$ |
| `line_` | §§19, 26　单独的张量线。One TT transition $4\to8$, $\ell=6$, $\nu^2=16$. | 1 |
| `excess_` | §27　一粒子减真空的连通协方差。$k=4$, $2\leq\ell\leq8$, all allowed number and stimulated pair terms. | 1 |

[doubling.json](doubling.json) 由 [certificate.py](../certificate.py) 用 200 位二进制球算术生成。The strings enclose the occupation probability, the weight $B=2Np(1-p)$, scaled initial and final values, density ratio and pressure ratio. Here $B$ denotes a weight, distinct from the static acceleration coefficient. The displayed ball radii include the series remainder.

[phase.csv](phase.csv) 对应第 22A–B 节的两粒子相位对照。The two orthogonal degree-two modes have axes with $a\cdot b=1/2$ and equal occupation probabilities. All density, pressure and active terms divide by $Nx=18$. The sector sums at $\cos\theta=0$ agree with those of the equal mixture. This is specific to the observables tabulated here.

## 远期极限 · Late limit

[future.csv](future.csv) 直接积分到 $u=10^6$，初始共形时间为 $\eta=-24$。All triples in this file include an extra **multiplication by** $u^2$. The following divisors apply thereafter.

| 列前缀 · Prefix | 选取的谱线 · Selection | 额外除数 · Divisor |
| --- | --- | ---: |
| `equal4_` | $k=4$ 的等能线。One particle, all retained equal-energy number lines. The left panel of Figure 6 multiplies the tabulated values by 25 to plot $u^2 E$. | $x=25$ |
| `excess_` | $k=4$, $2\leq\ell\leq8$. Excitation minus vacuum with all allowed number and stimulated pair lines, as in `expansion.csv`. | 1 |
| `line_` | 初始无压的单条张量波。The TT transition $4\to8$, $\ell=6$. | 1 |

[late.json](late.json) 以 200 位二进制精度及 120 项带余项界的展开计算。For each `k`, `scaled_limit` is the equal-energy limit of $u^2E/(Nx)$ for the one-particle or Section 22 state. `fraction_ell2` is the share from TT degree two. `limit_after_k_to_infinity` takes the late-time limit first, then $k\to\infty$. The separate `line_4_8` entry gives the real and imaginary parts of $h_\infty$ per angular overlap and the limit of $u^2E$ including the angular weight.

## 短时间窗与光路 · Short clocks and photons

[short_clock.csv](short_clock.csv) 先取 $u\to\infty$ 再改变过去的时间宽度。The matter case is one zonal particle of degree $k=4$. Each frequency carries a covariance weight $\exp(-\tau^2\nu^2)$. The calculation sums through $|\nu|=2048$, with $\tau\geq 1/256$. Section 27K bounds truncation separately from floating-point error.

- `vacuum` and `excess` give $C=\lim u^2E$ for the vacuum and the connected one-particle excess. Add them for the one-particle result. There is no further division by $x$.
- `vacuum_TT2` and `excess_TT2` restrict the corresponding sums to degree-two TT modes. `tau3_vacuum` multiplies the full vacuum coefficient by $\tau^3$. Figure 7 scales this column by 1,000.
- The `short_clock` block of [late.json](late.json) gives two enclosures. `vacuum_tau_cubed` is $A_*$ from the infinite odd-gap sum with the tail after 2,047 enclosed. `excess_log` is the coefficient $D_4$ of $\ln(1/\tau)$.

[redshift.csv](redshift.csv) 只选择静态过去等能的二阶横向无迹线。The columns `u_emit`, `u_obs` and `chi` record the emission and reception scale ratios and conformal distance. `b_emit` and `b_obs` give the normalised metric amplitudes. `analytic_axis` and `ray_axis` are first derivatives of the axial log-redshift shift with respect to test amplitude, from the analytic transfer and finite null rays.

All `rms_` columns are RMS changes in $\ln(1+z)$ divided by $\zeta$, including the angular and occupation weights. `k4` is one particle, `cat` the three-particle state of Section 26. `k2_pi`, `k2_mix` and `k2_zero` are the two-particle states at phase $\pi$, the equal mixture and phase zero. Here `zero` refers to phase, not particle count.

[summary.json](summary.json) 汇总浮点复算值与几个交叉核对结果。The entry `tt_dust_energy_ratio_at_two` is $8E_T(2)/E_T(1)$, with the **comoving** volume factor included. The entries in the interval files take precedence over rounded point estimates.
