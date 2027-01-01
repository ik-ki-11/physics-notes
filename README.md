# 物理随笔

[English](README.en.md) · [按问题查结果与代码](RESULTS.md) · [署名与引用](CITING.md)

项目署名为 [ik-ki-11](https://github.com/ik-ki-11)。我提出问题、选择方向并维护仓库，OpenAI Codex 完成了大量推导、计算及中英文写作。随笔未经同行评议。

我在自学物理。这里记下那些让我想拿纸笔算一算的问题，也把用到的图和代码放在一起。欢迎在 [Issues](https://github.com/ik-ki-11/physics-notes/issues) 里讨论、纠错，或提出更好的例子。

## [未来有了，概率从哪儿来？](future-weights/README.md)

把宇宙的过去抄进四本笔记，下一页分开了。我在页边写了四个四分之一。写完就想擦掉。谁说四份笔记得一样重？

[![四条波在一只钟上的读数。零时刻以前完全相同，之后才分开。](future-weights/figures/tails-zh.png)](future-weights/paper-zh.pdf)

量子随机性和经典时空的多种延拓会不会同源？我把这个猜想带到一台四路干涉仪前。每次四路等亮，随便怎样抽相位，最高通过 93.30%。改成平均等亮，普通波就能通过 100%。再算一算，一只读潮汐的探针能多快分清两种未来。思想实验，未经同行评议。

[中文导读](future-weights/README.md) · [中文手稿](future-weights/paper-zh.pdf) · [English guide](future-weights/README.en.md) · [English PDF](future-weights/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/future-weights/experiment.zip) · [数据与复算](future-weights/DATA.md)

## [能从不确定性的下界，知道世界必须是什么样吗？](uncertainty/README.md)

实验员给我两颗粒子，说他把同一个态独立制备了两次。只看第一颗，他说得通。只看第二颗，也说得通。两颗放在一起，我却能检验他说的那句“独立制备了两次”。

假如另一台机器每对发两个正交态，两台都能把单颗做成完全一样。在六维的例子里，要把误报和漏报都压到 5% 以内，只能留经典记录，最少得等 2494 对。第一颗能留一个量子比特到第二颗来，降到 1192 对。若允许偶尔存三个，每对平均只用一个，884 对就够。

[![两张六乘六的抽签表，横看竖看都均匀。右边第二次不准抽到同一个标签。](uncertainty/figures/twins-zh.png)](uncertainty/repeat-zh.pdf)

四篇从同一个猜想出发。独立重复能让概率的平方进入平均分。借助这个平方，可以用一个损失下界检验一份报告能否实现。接着，就轮到独立性本身受检验了。含公开实验的汇总计数与合成算例，未经同行评议。

[中文导读](uncertainty/README.md) · [Ⅰ 经验与先验](uncertainty/paper-zh.pdf) · [Ⅱ 盒子里的维数](uncertainty/box-zh.pdf) · [Ⅲ 世界自洽吗](uncertainty/world-zh.pdf) · [Ⅳ 同一个实验](uncertainty/repeat-zh.pdf) · [English guide](uncertainty/README.en.md) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/uncertainty/experiment.zip) · [数据与复算](uncertainty/DATA.md)

## [只问“能不能测”，能画出宇宙地图吗？](measure-again/README.md)

实验室一项读数也不肯给。我只能点名两条边，问它能不能保证测出这两条边的符号乘积。允许实验室翻一格旧档案，它只答“能”或“不能”。这样问下去，最坏十问就能从 720 张图里认出它所在的那一张。把问题全部写在一封信里，却得问十八题。

要是回信得等一年呢？同一套问题，分两轮最少十三题，三轮降到十一题，接下来连等两轮都省不下一题。第六轮才降到十题。

回信如果最多抄错两位，一封信写六十题就能保证查清。要是实验室对两种问题一直判断反了，哪怕一题一题追问下去，也有两张地图永远分不开。

姊妹篇《宇宙已经告诉了你答案，为什么还要再测一次？》从一份完整却来不及读的档案出发，计算用一次干涉换取读档时间所需的能量、刻度和精度。合成实验，未经同行评议。

[![允许一至六轮信件往返，保证认图所需的最坏答复位数依次为 18、13、11、11、11、10。](measure-again/figures/mail-zh.png)](measure-again/README.md)

[中文导读](measure-again/README.md) · [只问能不能测](measure-again/questions-zh.pdf) · [为什么要再测](measure-again/paper-zh.pdf) · [English guide](measure-again/README.en.md) · [Mapping](measure-again/questions-en.pdf) · [Measuring again](measure-again/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/measure-again/experiment.zip) · [数据与复算](measure-again/DATA.md)

## [每个人看到的宇宙都是真的，为什么拼不成一个宇宙？](gluing/README.md)

三座测站各寄来一个数。任挑两封信，都能找出一张地图，按它接好线路，真的测到这两个数。拆开第三封信，720 张地图却全被淘汰了。

再做 400 次实验。如果三台记录器都保留了两站的计数，只丢了试次编号，最少补多少信息才能找回三站的联合计数？看完表再编号，最坏要补 12 位。让仪器每次只做一次固定的加法，直接交出计数器的值，就要 13 位。文里做出了一台恰好够用的计数器，也找到了让它在第 401 次失手的两份记录。合成实验，未经同行评议。

[![前两对测站要求三个隐藏选择相同，最后一对要求首尾相反。](gluing/figures/cycle-zh.png)](gluing/README.md)

[中文导读](gluing/README.md) · [中文手稿](gluing/paper-zh.pdf) · [English guide](gluing/README.en.md) · [English PDF](gluing/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/gluing/experiment.zip) · [数据与复算](gluing/DATA.md)

## [只敲一次，怎么认出 720 张地图？](one-knock/README.md)

雾里敲一声，只开一只听筒。第 5 拍读一个数，第 6 拍再读一个，720 张地图就能全部分开。换成有噪声的听筒，事情有点奇怪。有一套发射方案，任挑两张来考，误判率都能压到 5% 以内。可偏有三张，放在一起考，任何判法都过不了关。

这篇从一份只差一格就会认错的记录讲起。固定六拍内的实验规则，可以把每张图都达到 95% 正确率所需的发射能量夹到相邻两个整数之间。若真图已经选定，发射前允许抛一次公平硬币来选方案，能省下约 35% 的能量。再回到那两张连整段被动录音的概率分布都相同的地图，看看旧录音还能帮什么忙。最后关掉发射器，给定两项相关估计，算一算校准员还要说几位。合成实验，未经同行评议。

[![两次读数对应 720 个预报点。把第 211 份合成记录的第二个数减一格，最近的地图就变了。](one-knock/figures/one-step-zh.png)](one-knock/README.md)

[中文导读](one-knock/README.md) · [中文手稿](one-knock/paper-zh.pdf) · [English guide](one-knock/README.en.md) · [English PDF](one-knock/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/one-knock/experiment.zip) · [数据与复算](one-knock/DATA.md)

## [宇宙只演一次，能听出地图和定律吗？](quiet-sky/README.md)

两只听筒，一段落石声。山谷长什么样，声音走得多快，能一起猜出来吗？在九个地点组成的小世界里，一个精确的三点比值能区分全部 720 张地图。真让它听 65,536 帧，每张地图只给一段记录，它却只认对了 13 张。保留更多相关信息，连传播规律一起猜，在一组固定参数下认对了 719 张。换成连续随机抽取的参数，又测一轮，认对了 634 张。

这篇研究随笔追踪了第一轮的那一次误判，还算出一对地图能借波源的空间关联伪装到什么程度。再走到望远镜前，用 BOSS DR12 的公开星系功率谱同时估计几何和增长，用另一份双谱测量检查三角形还带来多少信息。地图实验使用合成数据，巡天推断依赖模型。未经同行评议。

[![同一份合成观测，单个比值和多组相关的辨认成绩相差悬殊](quiet-sky/figures/challenge-zh.png)](quiet-sky/README.md)

[中文导读](quiet-sky/README.md) · [中文手稿](quiet-sky/paper-zh.pdf) · [English guide](quiet-sky/README.en.md) · [English PDF](quiet-sky/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/quiet-sky/experiment.zip) · [数据与复算](quiet-sky/DATA.md)

## [漏看一拍，宇宙怎么断成了两半？](hidden-worlds/README.md)

十二个测站，每拍都听，画出一个大环。只听偶数拍，画出两个永远不通的六边形。住在里面的人能算对往后每一帧，却连两列波究竟在哪里相遇都说不准。让波换个轨，再补听两站，恰好两个零，把六张地图筛成一张。

这篇研究随笔把有限记忆、从振动猜空间、改变观测分辨率放进同一个可逆模型。另有一个九点小实验。720 种配对，恒定转角下有 18 对永远分不开。只把第二拍的转角加倍，一次正负叠加发射，五拍内预先选好的四个读数就能全部辨认。把能量重新分给三个站，再让第一声决定下一站，三个数就够了。全篇使用合成数据，未经同行评议。

[![每拍记录得到十二站大环，只在偶数拍记录得到两个六边形](hidden-worlds/figures/clock-zh.png)](hidden-worlds/README.md)

[中文导读](hidden-worlds/README.md) · [中文手稿](hidden-worlds/paper-zh.pdf) · [English guide](hidden-worlds/README.en.md) · [English PDF](hidden-worlds/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/hidden-worlds/experiment.zip) · [数据与复算](hidden-worlds/DATA.md)

## [多看一格，自旋 1 还藏得住吗？](common-dynamics/README.md)

一边说共振里有自旋 1，另一边说高阶波叠加起来也行。要求它们各用同一套动力学解释不同能量、角度与偏振下的 138 项真实读数，双方都能过关。再请实验者看一格已经量过的数据，只回一个“是”字，就能把两边分开。这个字究竟回答了什么？

这篇研究随笔从 OPAL、LEP 和 SLD 的公开测量出发，把仪器误差和角度盲区算进去。一个比特够用，依赖双方已经共享的资料、固定的光子背景和共同极点等条件。即使用上全部 162 项，也有自旋 1 只占共振留数强度 1.88% 的解能过关。放宽背景后，还能构造出所有局部强度都相同、极点分波却不同的例子。未经同行评议。

[![LEP 在 188.6 GeV 的角分布，两种解释在中央八格重合，最后向格预报相差四倍多](common-dynamics/figures/edge-zh.png)](common-dynamics/README.md)

[中文导读](common-dynamics/README.md) · [中文手稿](common-dynamics/paper-zh.pdf) · [English guide](common-dynamics/README.en.md) · [English PDF](common-dynamics/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/common-dynamics/experiment.zip) · [数据与复算](common-dynamics/DATA.md)

## [要认出一个粒子，得量几个数？](scattering-information/README.md)

把 μ 子飞出的方向分成十格。先只许把概率相加，十格数据在设定的误差范围内至少需要 58.62% 的自旋 1 分波。改成先叠加振幅，完全不含自旋 1 的一组解，竟能和达到下限的配方在每格报出相同的截面。把第八格再分开，右边该有多少事件？一种说 41.6%，另一种说 83.6%。

这篇研究随笔用 OPAL 和 SLD 的公开数据，追问误差和量子叠加怎样改变答案。在一个理想的单共振模型里，六个数就能反推质量、总宽度、未知自旋和四个有效耦合大小。多存第七个数，在文中的例子里却能把所需事件数降到约 1/220。未经同行评议。

[![OPAL 的十格读数与两种构造。第八格内部的预报明显不同](scattering-information/figures/twins-zh.png)](scattering-information/README.md)

[中文导读](scattering-information/README.md) · [中文手稿](scattering-information/paper-zh.pdf) · [English guide](scattering-information/README.en.md) · [English PDF](scattering-information/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/scattering-information/experiment.zip) · [数据与复算](scattering-information/DATA.md)

## [从散射零点能认出哪种弦态？](string-resonances/README.md)

把一根开超弦激发到第六层。改变散射角，共振的贡献在五处消失。三个零点以前见过，两个是新的。只留下新的，竟然会给出负的耦合平方权重。补回第三层就见过的一个零点，自旋 7 的弦态与两个规范玻色子的相互作用强度就能定下来。

这篇研究随笔把“不可分解的振动信息”放进开超弦的树图散射。先把质量表藏起来，从合成振幅里反推前十六层，再用三点和四点振幅核对同一个耦合。绝对质量和耦合的尺度仍需标定。未经同行评议。

[![第六层的五个散射零点与相反螺旋度通道的自旋分解](string-resonances/figures/resonance-zh.png)](string-resonances/README.md)

[中文导读](string-resonances/README.md) · [中文手稿](string-resonances/paper-zh.pdf) · [English guide](string-resonances/README.en.md) · [English PDF](string-resonances/paper-en.pdf) · [离线实验](https://github.com/ik-ki-11/physics-notes/raw/main/string-resonances/experiment.zip) · [数据与复算](string-resonances/DATA.md)

## [只凭有限观测，能反推出引力方程吗？](gravity-from-data/README.md)

假如望远镜只留下十三个距离，你能看出宇宙曾经加速吗？在文中的观测假设下，可以。可要是把手指按在已经测过的红移 0.706 上，两条历史却能给出完全相同的十三项预测，一条正在加速，另一条正在减速。

再把方程擦掉，留一张二十格的空表。让不同方向的观察者按同一套规则换算能量，试试能填出什么规律。这篇研究随笔用 DESI DR2 的公开距离摘要和一组独立的代数思想实验，追问哪些信息来自观测，哪些必须另作假设。未经同行评议。

[![十三项距离预测相同，两条历史在红移 0.706 的加速度符号相反](gravity-from-data/figures/twins-zh.png)](gravity-from-data/README.md)

[中文导读](gravity-from-data/README.md) · [中文手稿](gravity-from-data/paper-zh.pdf) · [English guide](gravity-from-data/README.en.md) · [English PDF](gravity-from-data/paper-en.pdf) · [离线实验](gravity-from-data/explore.html) · [数据与复算](gravity-from-data/DATA.md)

## [驻波的引力反馈够做暗物质吗？](geometry-matter/README.md)

两支波分开算，反馈各自都是负的。让它们在同一个宇宙里振荡，合计却变成了正的。假如今天所需的暗物质有一百万份，主算例的反馈只贡献约 29 份。其余的能量从一开始就得有。

把场本身算进去，有一组参数能同时通过本文的丰度、线性结构增长和微波背景透镜检验。把问题倒过来，只给有限的读数，又能推回多少物理？这篇研究随笔也做了一个从十一项测量开始的反推实验。结果限于文中模型，未经同行评议。

[![两支波单独出现时反馈都为负，混合时交叉项能使总和变正](geometry-matter/figures/mixing-zh.png)](geometry-matter/README.md)

[中文导读](geometry-matter/README.md) · [中文手稿](geometry-matter/paper-zh.pdf) · [English guide](geometry-matter/README.en.md) · [English PDF](geometry-matter/paper-en.pdf) · [离线实验](geometry-matter/explore.html) · [数据与复算](geometry-matter/DATA.md)

## [把物质的反馈算进去，−1/3 还在吗？](geometry-feedback/README.md)

如果一份额外的引力刚好没有压强，能把它认作暗物质吗？让一束光穿过去试试。在一个能直接求解的轴对称宇宙里，二阶压强两次过零，光束聚焦的增量却分别只有同密度均匀尘埃预测的约 49% 和 61%。

这篇续作把场和辐射的反应算回引力方程，重算上篇的三粒子叠加态，再用两把不同长度的十字尺反推空间形变，检验红移和角直径距离。最后改变场的质量，追问哪些条件能让负压持续。结果限于文中的模型，未经同行评议。

[![按膨胀率匹配的两种几何在某个红移上的平均角直径距离吻合到二阶，方向差异仍可见](geometry-feedback/figures/optics-zh.png)](geometry-feedback/README.md)

[中文导读与复算](geometry-feedback/README.md) · [中文手稿](geometry-feedback/paper-zh.pdf) · [English guide](geometry-feedback/README.en.md) · [English PDF](geometry-feedback/paper-en.pdf) · [离线实验](geometry-feedback/explore.html)

## [从驻波到曲率，量子涨落能留下多少引力？](geometry-lab/README.md)

换一把尺，空间里同一组曲率涨落竟然读不到了。换一个时刻，起初恰好满足宇宙学常数压强比例的几何项，在宇宙半径加倍后只剩初始密度的 3.31%。这两个现象各自从哪里来？

这篇研究随笔接着下方的球面定位问题，尝试把欧氏张量几何用到弯曲空间，再计算一个闭宇宙模型中的量子应力、曲率涨落和引力反作用。结果限于文中的模型和测量方法，未经同行评议。

[![不同测量半径对曲率信号的影响，右图放大四阶信号消失的位置](geometry-lab/figures/aperture-zh.png)](geometry-lab/README.md)

[中文导读与复算](geometry-lab/README.md) · [中文手稿](geometry-lab/paper-zh.pdf) · [English guide](geometry-lab/README.en.md) · [English PDF](geometry-lab/paper-en.pdf) · [离线实验](geometry-lab/explore.html)

## [两极的驻波读数一样，空间就少了一半吗？](standing-wave-notes/README.md)

从北极走到南极，里程表说你走了半圈，定位仪却说你回到了起点。两台仪器都没坏。只靠一路记下的驻波读数，能看出自己到底去了哪儿吗？

[![两幅球面驻波图和两组读数随球心角变化的距离曲线](standing-wave-notes/figures/poles.png)](standing-wave-notes/README.md)

[阅读全文](standing-wave-notes/README.md) · [查看计算和绘图代码](standing-wave-notes/reproduce.py)

在仓库根目录运行 `python3 standing-wave-notes/reproduce.py` 即可复算。正文的折叠段落给出推导，文末附有重画配图的方法和写作分工。
