# 数据索引 · Data guide

[中文导读](../README.md) · [English guide](../README.en.md) · [中文手稿](../paper-zh.pdf) · [English PDF](../paper-en.pdf)

所有文件均由本目录上一级的程序从模型方程生成。没有观测数据。CSV 使用十进制浮点数，部分表格同时包含不同阶次的系数。各文件中的同名列只能按下表的定义比较。

All tables are generated from equations. No observed data enter the calculation. The CSV files contain floating-point samples. Identically named columns in different families can have different normalisations.

$$
u=(V/2\pi^2)^{1/3}/R,\qquad \mu=mR,\qquad \zeta=2G/(\pi R^2),\qquad
n^2=k(k+2)+\mu^2,\qquad \epsilon=2\zeta Nn/3 .
$$

单位为 $c=\hbar=1$。长度以 $R$ 为单位，角度使用弧度。$F=\Delta h^2$，$P$ 按 §2 定义。这里的 $P$ 不是无量纲比值 $w=P/F$。非零耦合的精确分支与微扰系数在不同列。

Lengths are in units of $R$, angles in radians. $F$ is a difference of squared dimensionless expansion rates and $P$ its pressure counterpart from §2. Their ratio $w$ is undefined for zero density. Finite-coupling quotients are distinguished from limiting coefficients.

## 三粒子与等能投影 · Equal-energy projection

| 文件 / File | 含义 / Meaning |
|---|---|
| [expansion.csv](expansion.csv) | §§11–16。将 `E,P` 乘 $\zeta^2Nn^2/6$ 才是二阶连通贡献。Multiply by this factor for the connected quadratic contribution. Suffixes `g,phi,r,c` denote geometry, field, radiation redistribution and initial compensation. `restored` also includes the squared mean in the same nonuniform projection. |
| [coefficients.csv](coefficients.csv) | §§17、37。`C2g+C2phi=C2`，`C3s+C3t=C3`。`single` 与 `phase` 是另外的权重。The phase example here is the earlier study's two-particle covariance test, distinct from §8. |
| [intervals.json](intervals.json) | §§27A、29–31A。[enclosure.py](../enclosure.py) 从独立递推构造。`roots_in_u` 的数字键给 $w$ 选定水平的根，`active` 给 $e+3p_e=0$。The first entry contains the full root analysis. Divide out $X^2$ or $X^4$ as indicated by the suffix in `amplitudes`. `matched` uses the first-order contribution after radiation compensation. |
| [summary.json](summary.json) | 运行参数、红移、局部与光学核对。Floating-point diagnostics from [experiment.py](../experiment.py), including measured errors and root estimates. |

## 非线性轨道与质量 · Nonlinear branches and mass

这里采用轴向支减均匀支，$k=2$。The following comparisons use the axial branch minus the uniform branch at fixed volume.

| 文件 / File | 含义 / Meaning |
|---|---|
| [nonlinear.csv](nonlinear.csv) | §§5–7、23。`F,P` 为除过 $\epsilon^2$ 的有限耦合差商，`F2,P2` 是二阶极限。`delta_rad` is the difference of the radiation constants divided by $\epsilon^2$. Constraint columns record maximum absolute residuals. |
| [nonlinear_future.csv](nonlinear_future.csv) | §§7、28。先在有限耦合下取晚期系数，再除以 $\epsilon^2$。The geometry and field columns sum to `C2`. `norm_defect` measures the field charge error. |
| [phase.csv](phase.csv) | §8。`mean` 是先平均应力的响应，`additional` 是条件分支平均多出的部分，均相对纯轴向响应。Finite quotients use $\epsilon=0.003$. Limit columns are the squared mean and the variance of the normalised slope. |
| [mass_curves.csv](mass_curves.csv) | §§23–25。`F,P` 是二阶系数。`field+geometry+compensation=F`。`direct` is the coefficient of the direct field energy at **first order**. A physical field feedback fraction is $\epsilon$ times `field/direct`. |
| [cycles.csv](cycles.csv) | §24。以 $\ln u=40$ 起算一个周期，`cycle` 是周期分数。The field density and pressure coefficients have been multiplied by $u^3$. The two endpoints repeat the limiting phase. |
| [mass_bounds.json](mass_bounds.json) · [sign_change.json](sign_change.json) | §§34–36。[mass_bounds.py](../mass_bounds.py) 传播实二次矩。`field,direct,geometry` 为 $D_2,D_1,G_2$，`ratio` 为 $D_2/D_1$。Heavy-field coefficients use full-cycle means after rescaling. `tail_error` bounds the late moment propagation, not a physical modelling error. |

## 局部二阶解 · Pointwise solution

这里是一粒子态，保留均匀能量。These tables include the homogeneous response of a one-particle state and use $\zeta$ rather than $\epsilon$ as expansion parameter.

| 文件 / File | 含义 / Meaning |
|---|---|
| [radial.csv](radial.csv) | §§21、33。`F2,P2` 是固定体积的 $\zeta^2$ 系数。`integrated_` comes from independent volume equations. `rad1,rad2` are radiation-constant coefficients. `norm1,norm2` are field charge residuals. |
| [harmonics.csv](harmonics.csv) | §§18–20、32。按 $U_\ell$ 分解。`psi,phi,p,q` 为两阶空间势和钟速势，`R,V` 为剥去相位的 $R_1,R_2$。`f,v` give radiation modes, `c,d` the log-radius shifts and `cp,dp` their conformal-time derivatives. Here `u` labels the background slice. |
| [profiles.csv](profiles.csv) | §21。`density_1,density_2` 是按实际体积半径归一的辐射静止系密度对比度系数。Velocities are covariant components along $dx$ with $x=\cos\chi$, not components along $d\chi$. |
| [residuals.csv](residuals.csv) | §22。代回未展开方程后，在指定时刻和网格取绝对最大值。Sample maxima of unexpanded residuals. Each halving of $\zeta$ should reduce a leading cubic residual by about eight. |

## 测量和光束 · Rulers and beams

| 文件 / File | 含义 / Meaning |
|---|---|
| [ruler.csv](ruler.csv) | §§9A–9D。臂长为 $0.8R,1.45R$。`Hshort,Hlong` are optimised prices from geodesic shooting. `noise_logu,noise_b` are the largest observed errors at four corners of a log-price perturbation of $\pm10^{-6}$. |
| [light.csv](light.csv) | §9D。`redshift_factor` 是直接积分的 $1+z$，`from_rulers` 由两时刻的四个价格重建。`cosine` is the viewing cosine at reception. |
| [focus.csv](focus.csv) · [focusing.json](focusing.json) | §26A。`F,P,ricci,deficit` 为除过 $\epsilon^2$ 的有限差商。The residual checks the null-focusing identity. The JSON encloses the **quadratic limit** at the pressure zeros and at late times. Its two-epoch fit uses the curvature shifts and weights in §26D. |
| [curvature_fit.csv](curvature_fit.csv) | §26D。每个有限耦合都从非线性解重新定位两次压强过零。两次曲率改变量 $\gamma_i$ 及折中值 $\gamma$ 满足 $\kappa=1-\epsilon^2\gamma$。The signed errors are relative to each actual focusing increment. The last two columns give the maximum absolute pressure ratio at the roots and the maximum scaled identity residual. |
| [cones.csv](cones.csv) | §§26B–26C。`Dref,Dmatch,Dsky` 是均匀参考、按膨胀率匹配的圆球、轴向全天平均三种角直径距离。The remaining coefficients are finite-coupling quotients. `redshift_error` checks the emission-time inversion. |
| [bundles.csv](bundles.csv) | §37A。`angular_distance` 由路径积分给出，`shooting` 由九条光线求得。Both use the same emission event for the central ray. `error` is shooting minus the path formula. |
| [optics.csv](optics.csv) | §§37B–37C。`Cmatch,Csky,gap` 为 $C_h,C_s,C_b=C_s-C_h$，均属二阶。`rms1` is a first-order directional standard deviation. The observer has $u_o=2$. |
| [light_bounds.json](light_bounds.json) | [light_bounds.py](../light_bounds.py) 用光路矩和显式原函数独立重算。The first five rows enclose fixed redshifts. The final interval spans both ends of the sign bracket to bound the directional scatter throughout. |

### 区间怎样读 · Reading enclosures

`[m +/- r]` 表示中点为 $m$、半径为 $r$ 的实数球。用 [Arb](https://arxiv.org/pdf/1611.02831#page=1) 运算，JSON 使用字符串以保存精度。例子中的正负号针对所列方程的数值解。它们不包括更换初态、缺失量子涨落或改变观测权重导致的差异。

A ball written `[m +/- r]` encloses a real quantity within radius $r$ of midpoint $m$. JSON stores balls as strings to retain precision. The enclosures control the specified calculations. They do not include uncertainty from changes in physical assumptions, missing quantum sectors or observational selection.
