# 结果索引 · Results by question

[中文主页](README.md) · [English overview](README.en.md) · [署名与引用 / Credits and citation](CITING.md)

每条对应一篇笔记。编号只用于定位，引用时请保留题目和提交号。程序链接指向相关计算或检查，完整条件和运行方法见各篇说明。未经过同行评议。

Each entry pairs a model-specific finding with its manuscript and code. IDs are locators, independent of the original series numbering. Cite the title and revision. Follow the linked guide for assumptions, data provenance and reproduction steps. These notes have not been peer reviewed.

## 量子概率与重复实验 · Quantum probability and repetition

### PN-001

[未来有了，概率从哪儿来？](future-weights/paper-zh.pdf) · [Where do the odds come from?](future-weights/paper-en.pdf)

四路等亮随机相位的通过率上限为 (2+√3)/4。只要求平均等亮时，普通复波也能达到 100%。

Four-path interference. Random phases at equal intensity on every trial give at most (2+√3)/4. Equal mean intensities allow 100% with ordinary complex waves.

[代码 / Code](future-weights/check.py) · [说明 / Methods](future-weights/DATA.md)

### PN-002

[我真的把同一个实验做了两次吗？](uncertainty/repeat-zh.pdf) · [Did I really do the same experiment twice?](uncertainty/repeat-en.pdf)

六维粒子对的指定检验中，两类错误各限 5%。经典记忆需 2,494 对，最多存一个量子比特需 1,192 对。

Testing repeated preparation in dimension six at 5% per error takes 2,494 pairs with classical memory or 1,192 under a one-qubit cap in the stated protocol.

[代码 / Code](uncertainty/repeat_check.py) · [说明 / Methods](uncertainty/DATA.md)

### PN-003

[世界自洽吗？两张胜率都是八成的表](uncertainty/world-zh.pdf) · [Is the world consistent? Two tables with an 80% win rate](uncertainty/world-en.pdf)

两张合成表胜率都是 80%，其中一张却对同一对方向的内积给出相反要求。

Two synthetic tables win 80% under uniform settings. One would require a single inner product to equal both +0.2 and −0.2.

[代码 / Code](uncertainty/matrix_check.py) · [说明 / Methods](uncertainty/DATA.md)

### PN-004

[只知道三种误差，能看见盒子里面吗？](uncertainty/box-zh.pdf) · [Can three error rates reveal what is inside a box?](uncertainty/box-en.pdf)

在文中两枚独立公平符号及其乘积的任务中，5%、10%、25% 的最小错误率迫使量子维数至少为六。

For two independent fair signs and their product, the specified minimum error rates of 5%, 10% and 25% require at least six quantum dimensions.

[代码 / Code](uncertainty/check.py) · [说明 / Methods](uncertainty/DATA.md)

### PN-005

[给我无穷多次经验，能推出先验吗？](uncertainty/paper-zh.pdf) · [Can unlimited experience reveal a prior?](uncertainty/paper-en.pdf)

独立重复两次，能用匹配得分检验一份有限分布是否属于候选闭集。

Two independent draws turn a match score into a test of membership in a closed set of finite probability laws via squared Euclidean distance.

[代码 / Code](uncertainty/check.py) · [说明 / Methods](uncertainty/DATA.md)

## 有限观测与反演 · Inverse problems and observability

### PN-006

[每个人看到的宇宙都是真的，为什么拼不成一个宇宙？](gluing/paper-zh.pdf) · [Can three true reports describe an impossible world?](gluing/paper-en.pdf)

双环模型中，逐对核对放行 573 份报告，只有 225 份可以整体实现。

Pairwise checks accept 573 reports in a two-ring model. Only 225 admit a global wiring. A cycle obstruction gives a hand-checkable example.

[代码 / Code](gluing/check.py) · [说明 / Methods](gluing/DATA.md)

### PN-007

[只问“能不能测”，能画出宇宙地图吗？](measure-again/questions-zh.pdf) · [Can we map a world just by asking what can be measured?](measure-again/questions-en.pdf)

在指定的可测性问答中，辨认 720 张图最坏要 10 个自适应问题，预先写好则要 18 个。

Identifying one of 720 maps using the allowed measurability queries takes 10 adaptive questions or 18 fixed in advance in the worst case.

[代码 / Code](measure-again/check.py) · [说明 / Methods](measure-again/DATA.md)

### PN-008

[宇宙已经告诉了你答案，为什么还要再测一次？](measure-again/paper-zh.pdf) · [Why measure again when the answer is already in the archive?](measure-again/paper-en.pdf)

九个独立公平符号的环上，一次能量测量配一条档案记录，能判定全部 512 种输入的乘积。

In a nine-sign circuit one energy reading and one archived sign determine the product for all 512 inputs. With fair independent signs either alone leaves even odds.

[代码 / Code](measure-again/check.py) · [说明 / Methods](measure-again/DATA.md)

### PN-009

[只敲一次，怎么认出 720 张地图？](one-knock/paper-zh.pdf) · [One knock. Which of 720 maps?](one-knock/paper-en.pdf)

固定发射时，能量 8,349,626 足够通过全部两两检验，仍有三张图不能同时达到误差要求。

At fixed launch energy 8,349,626 a design passes all pairwise tests. A particular triple still defeats every joint decision rule under the stated error criterion.

[代码 / Code](one-knock/reproduce.py) · [说明 / Methods](one-knock/DATA.md)

### PN-010

[宇宙只演一次，能听出地图和定律吗？](quiet-sky/paper-zh.pdf) · [One universe, one take](quiet-sky/paper-en.pdf)

合成模型每张图给 65,536 帧。矩比值估计认对 13 张，一个固定参数下的联合拟合认对 719 张。

With 65,536 synthetic frames per map the moment ratio recovers 13 of 720 maps. A joint fit recovers 719 at one parameter setting. The BOSS survey study is separate.

[代码 / Code](quiet-sky/reproduce.py) · [说明 / Methods](quiet-sky/DATA.md)

### PN-011

[漏看一拍，宇宙怎么断成了两半？](hidden-worlds/paper-zh.pdf) · [Can a clock split a universe in two?](hidden-worlds/paper-en.pdf)

十二个端口的可逆模型只保留偶数拍，重建的一条环就分成两条。

Temporal subsampling changes inferred connectivity. Keeping only even ticks turns one apparent twelve-port ring into two hexagons.

[代码 / Code](hidden-worlds/audit.py) · [说明 / Methods](hidden-worlds/DATA.md)

## 散射与粒子辨识 · Scattering and particle identification

### PN-012

[多看一格，自旋 1 还藏得住吗？](common-dynamics/paper-zh.pdf) · [Can one more bin reveal spin 1?](common-dynamics/paper-en.pdf)

在指定共同极点模型里，138 项读数仍容许两种自旋解释。额外一项边缘角区检验能区分它们。

In the common-pole comparison two spin interpretations fit 138 readings. A further test in an edge angular bin distinguishes them under the stated restrictions.

[代码 / Code](common-dynamics/audit.py) · [说明 / Methods](common-dynamics/DATA.md)

### PN-013

[要认出一个粒子，得量几个数？](scattering-information/paper-zh.pdf) · [How many measurements identify a particle?](scattering-information/paper-en.pdf)

两个构造模型在十个角区完全吻合。细分后右侧份额预测为 41.59% 和 83.64%，这两个数是预测。

Two models agree in ten OPAL angular bins but predict 41.59% and 83.64% to the right of a finer split. Those shares are predictions, not OPAL measurements.

[代码 / Code](scattering-information/verify.py) · [说明 / Methods](scattering-information/DATA.md)

### PN-014

[从散射零点能认出哪种弦态？](string-resonances/paper-zh.pdf) · [Can scattering zeros identify a string state?](string-resonances/paper-en.pdf)

开超弦树图第六层只保留两个新零点会产生负权重。恢复一个旧零点可确定特定相对耦合。

At level six of a tree-level open-superstring example, two new zeros alone give a negative weight. One earlier zero fixes a relative coupling.

[代码 / Code](string-resonances/verify.py) · [说明 / Methods](string-resonances/DATA.md)

## 引力与几何 · Gravity and geometry

### PN-015

[只凭有限观测，能反推出引力方程吗？](gravity-from-data/paper-zh.pdf) · [Can finite observations recover gravity?](gravity-from-data/paper-en.pdf)

两条膨胀历史给出相同的十三项距离预测，在红移 0.706 处加速度符号相反。

Two histories give the same thirteen distance predictions and opposite acceleration signs at redshift 0.706. The construction uses the DESI DR2 distance setting.

[代码 / Code](gravity-from-data/verify.py) · [说明 / Methods](gravity-from-data/DATA.md)

### PN-016

[驻波的引力反馈够做暗物质吗？](geometry-matter/paper-zh.pdf) · [Can wave feedback supply dark matter?](geometry-matter/paper-en.pdf)

双波算例中交叉项可翻转反馈符号。主算例的反馈只占所需暗物质约百万分之二十九。

A cross term can reverse the sign of the feedback. Feedback alone supplies about 29 parts per million of the required dark matter in the main example.

[代码 / Code](geometry-matter/checks.py) · [说明 / Methods](geometry-matter/DATA.md)

### PN-017

[把物质的反馈算进去，−1/3 还在吗？](geometry-feedback/paper-zh.pdf) · [Does −1/3 survive matter backreaction?](geometry-feedback/paper-en.pdf)

轴对称算例两次过零压时，光束聚焦增量约为同密度均匀尘埃预测的 49% 和 61%。

At two pressure zeros in the axisymmetric example, extra focusing is about 49% and 61% of the equal-density homogeneous dust prediction.

[代码 / Code](geometry-feedback/checks.py) · [说明 / Methods](geometry-feedback/README.en.md)

### PN-018

[从驻波到曲率，量子涨落能留下多少引力？](geometry-lab/paper-zh.pdf) · [From standing waves to curvature and gravitational backreaction](geometry-lab/paper-en.pdf)

闭宇宙三粒子算例中半径加倍，所选几何项只剩初始密度的 3.31%。

Doubling the radius leaves 3.31% of the initial density of a selected geometric term in the three-particle closed-universe model.

[代码 / Code](geometry-lab/checks.py) · [说明 / Methods](geometry-lab/README.en.md)

### PN-019

[两极的驻波读数一样，空间就少了一半吗？](standing-wave-notes/README.md) · [Do identical readings at the poles halve the space?](standing-wave-notes/README.md)

二阶读数把两极认作同一位置，一阶读数可以区分。只看这个简并不足以判定空间拓扑。

The quadratic readout identifies antipodes while the linear one separates them. That degeneracy alone does not fix spatial topology.

[代码 / Code](standing-wave-notes/reproduce.py) · [说明 / Methods](standing-wave-notes/README.md)
