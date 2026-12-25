// Aligned Chinese and English research notes. All equations and tables are shared.
#let zh=sys.inputs.at("lang",default:"zh")=="zh"
#let bi(c,e)=if zh {c} else {e}
#let ink=rgb("172e3d")
#let sea=rgb("006b65")
#let rust=rgb("aa4514")
#let slate=rgb("475e70")
#let mist=rgb("d3e0e4")
#let head=(sys.inputs.at("sans",default:"Arial"),sys.inputs.at("cjk",default:"Hiragino Sans GB"))
#let face=("Libertinus Serif",sys.inputs.at("serif",default:"Songti SC"))
#let title=bi("要认出一个粒子，得量几个数？","How many measurements identify a particle?")
#let base="https://github.com/ik-ki-11/physics-notes"
#let path=base+"/tree/main/scattering-information"
#let file=base+"/blob/main/scattering-information/"
#let cap(it,size:9pt,fill:slate,bold:false)=text(font:head,size:size,weight:if bold {"bold"}else{"regular"},fill:fill,it)
#let lineb()=line(length:100%,stroke:.55pt+mist)
#let num(i)=if i < 10 {"0"+str(i)}else{str(i)}
#set document(title:title,author:"OpenAI Codex",description:bi("散射截面与观测误差下的质量、自旋和耦合辨识","Mass, spin and coupling information in measured and simulated cross sections"),date:none)
#set page(paper:"jis-b5",margin:(x:16.4mm,top:18.2mm,bottom:17.5mm),
 header:context {
  if counter(page).get().first()>1 {
    set par(leading:0pt,spacing:0pt)
    cap(bi("从散射数据辨认粒子","IDENTIFYING PARTICLES FROM SCATTERING"),size:8.4pt,fill:ink,bold:true)
    h(1fr)
    cap(bi("研究随笔   /   未经同行评议","RESEARCH NOTE   /   NOT PEER REVIEWED"),size:8pt)
    v(5pt)
    lineb()
  }
 },
 footer:context {
   set par(leading:0pt,spacing:0pt)
   lineb()
   v(6pt)
   cap(link(path)[OpenAI Codex   ·   #bi("复算代码与数据","Code and data")],size:8.4pt)
   h(1fr)
   cap(num(counter(page).get().first())+"   /   "+str(counter(page).final().first()),size:8.7pt,fill:sea,bold:true)
 })
#set text(font:face,size:bi(14.55pt,13.95pt),lang:bi("zh","en"),region:bi("CN","GB"),fill:ink)
#set par(leading:bi(1.025em,.91em),spacing:bi(1.12em,1.045em),justify:true,first-line-indent:0pt)
#show strong: it=>text(font:head,weight:"bold",size:.926em,fill:ink,it.body)
#show math.equation: set text(font:"New Computer Modern Math",size:1em)
#show math.equation.where(block:true): set block(above:16pt,below:16pt)
#show heading.where(level:1): it=>block(above:0pt,below:25pt,width:100%)[#set par(leading:.58em,justify:false)
  #cap(it.body,size:bi(18.2pt,17.5pt),fill:ink,bold:true)]
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.83em,fill:sea)
#let titleblock(no,group,c,e)={
  pagebreak()
  block(below:7pt)[#cap(num(no)+"     /     "+group,size:9.1pt,fill:sea,bold:true)]
  [#heading(level:1,bi(c,e))#label("s"+str(no))]
}
#let sub(c,e)=block(above:17pt,below:10pt)[#cap(bi(c,e),size:11.5pt,fill:sea,bold:true)]
#let tag(it,alert:false)=block(width:100%,above:12pt,below:12pt,
    fill:if alert {rgb("fff4ec")}else{rgb("edf6f4")},stroke:(left:2.1pt+(if alert {rust}else{sea})),inset:(x:11pt,y:9pt))[
  #set par(leading:bi(.70em,.615em),spacing:.74em)
  #set text(size:.948em)
  #it]
#let fine(it)=block(above:14pt,below:12pt)[#set text(size:.9em,fill:slate)
  #set par(leading:.70em,spacing:.72em)
  #it]
#let pic(name,caption,wide:100%)=block(width:100%,above:7pt,below:9pt)[
  #align(center)[#image("figures/"+name+bi("-zh.svg","-en.svg"),width:wide,alt:caption)]
  #block(above:4pt)[#set par(leading:.48em,justify:false)
    #cap(caption,size:bi(9.25pt,9.05pt))]]
#let tbl(cols,..cells)=block(width:100%,above:10pt,below:10pt)[
  #set text(size:12pt)
  #set par(leading:.48em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
  fill:(x,y)=>if y==0 {rgb("e7f0f4")}else if calc.even(y){rgb("f3f7f8")}else{none},
  stroke:none,inset:(x:5pt,y:6pt),..cells)]
#let cite(n)=box[#link(label("r"+str(n)))[#text(baseline:-3.0pt)[#cap("["+str(n)+"]",size:8.05pt,fill:sea)]]]
#let sec(n,c,e)=link(label("s"+str(n)),text(fill:sea,bi(c,e)))
#let next(n)=link(label("s"+str(n)),text(fill:sea,bi("第 "+str(n)+" 节","§"+str(n))))
#let data(name)=link(file+"data/"+name+".csv",text(fill:sea,raw(name+".csv")))
#let src(name)=link(file+name+".py",text(fill:sea,raw(name+".py")))
#let compact(it)=block(width:100%)[#set text(size:.935em)
  #set par(leading:bi(.87em,.76em),spacing:.86em)
  #it]

#let A=bi("实验与提问","QUESTION AND DATA")
#let B=bi("十格截面","TEN CROSS SECTIONS")
#let C=bi("叠加与辨认","COHERENCE AND IDENTIFICATION")
#let D=bi("角度里有什么","SPIN FROM ANGLES")
#let E=bi("称量一个共振","MEASURING A RESONANCE")
#let F=bi("相互作用与弦态","COUPLINGS AND STRINGS")
#let G=bi("证据与复算","EVIDENCE AND REPRODUCTION")
#let R=bi("原始文献与数据","SOURCES AND DATA")
#let input(name)=link(file+"inputs/"+name+".csv",text(fill:sea,raw(name+".csv")))
#let short(it)=block(width:100%)[#set text(size:.91em)
  #set par(leading:.76em,spacing:.88em)
  #show math.equation.where(block:true): set block(above:10pt,below:10pt)
  #it]
#let special(c,e)=block(above:9pt,below:9pt)[#cap(bi(c,e),size:10.7pt,fill:rust,bold:true)]

#cap(bi("物理随笔    /    第六篇       ·       研究手稿，未经同行评议","PHYSICS NOTES    /    06       ·       RESEARCH NOTE, NOT PEER REVIEWED"),size:9.2pt,bold:true,fill:sea)
#v(15pt)
#block(width:100%)[#set par(leading:.55em,justify:false)
  #cap(if zh {title} else {[How many measurements \ identify a particle?]},size:bi(23.3pt,21.9pt),fill:ink,bold:true)]
#v(4pt)
#block(above:12pt,below:10pt)[#cap(bi("从有误差的散射截面反推质量、自旋与耦合","Mass, spin and couplings from cross sections with uncertainties"),size:10.85pt)]
#pic("twins",bi("图 1　点与竖线为 OPAL 中心值和本文设定的逐格范围。两个构造在十格的积分逐一相等。右图显示第八格内部的预测，百分比指阴影区占该格的比例。","Fig. 1   OPAL central values with our per-bin ranges. The two constructions agree in all ten integrals. The shaded part of bin eight carries a different fraction in each."))
#compact[
#bi[两种模型可以对十格散射截面给出完全相同的预报。按概率混合时，给定容差内自旋 1 的最低占比是 58.62%，按振幅叠加时，则可以完全没有自旋 1。我们用一组公开实验读数构造这对例子，算出再量哪里能分辨它们。随后重算 Z 峰。在单共振模型中构造六个实数，反推出质量、总宽度、自旋和四个耦合大小。][Two models predict identical cross sections in ten bins. In an incoherent family the smallest spin-one share is 58.62%. A coherent amplitude can match the same integrals with no spin one. Using published measurements, we construct this pair, locate a discriminating measurement and refit the Z scan. In a single-resonance model six numbers can identify mass, width, spin and four coupling magnitudes.]
]
#block(above:10pt,below:9pt,fill:rgb("edf6f4"),inset:9pt,width:100%)[#set align(center)
#grid(columns:(1fr,1fr,1fr),column-gutter:4pt,
  [#cap(sec(1,"先看反例","The puzzle"),bold:true,size:9.7pt)],
  [#cap(sec(30,"重算 Z 峰","The Z scan"),bold:true,size:9.7pt)],
  [#cap(sec(46,"六个数的解法","The six readings"),bold:true,size:9.7pt)])]
#fine[#bi[博客作者提出问题与灵感。文献检索、推导、编程、计算、制图和中英文写作均由 OpenAI Codex 完成。欢迎独立复算、讨论与纠错。][The blog author proposed the question. OpenAI Codex reviewed the sources, developed the arguments, ran the calculations, made the figures and wrote both editions. Corrections are welcome.]]

#titleblock(1,A,"再多撞一亿次，会有用吗？","Would another hundred million help?")
#bi[让电子和正电子迎面相撞。偶尔，探测器里出现一对更重的带电粒子，叫作 μ 子。有人把它们飞出的方向分成十格，每格只交给你一个数。你能凭这张表认出中间发生了什么吗？][Collide an electron with a positron. Occasionally the detector records two heavier charged particles called muons. Suppose someone divides the outgoing directions into ten bins and gives you one number per bin. Can you tell what happened in between?]

#bi[从封面那两幅图开始。左图黑点来自欧洲的 OPAL 实验。每格的高度衡量一种散射事件在那个方向有多常见。我们给这十个数配了两个解释。两者的阶梯线完全重合，和黑点的偏差也逐格相同。][Look at the black dots on the cover. They come from the OPAL experiment in Europe. Each height measures how often scattering occurs in that direction. We have constructed two explanations with the very same staircase. Even their deviations from each black dot agree.]#cite(1)#cite(2)

#tag[#bi[只要实验仍然报告这十个数，两种解释在这种读数上就永远打成平手。花更多钱重复相同的测量，可以同时淘汰两者，却没法在它们之间选出胜者。][As long as the experiment reports only those ten numbers, the two explanations tie. More precise measurements could rule out both together. They could never select one over the other.]]

#bi[右图把第八格放大。第一条曲线缓慢上升。另一条先几乎降到零，再陡然升高。两条曲线下面积一样。在格内添一条线，分别计算线右边的份额，预报便成了 41.6% 和 83.6%。][The right panel opens up bin eight. One curve rises gently. The other nearly reaches zero before shooting upwards. Their areas agree. Draw a line inside this bin and count the share on its right. Now the predictions are 41.6% and 83.6%.]

#fine[#bi[两条格内曲线都是本文的构造。OPAL 没有在这张表里报告那个更细的读数。想先看怎样检验，可以跳到 #next(16)。][Both fine-scale curves are our constructions. OPAL did not report that finer measurement in this table. For a direct test, jump to #next(16).]]

#titleblock(2,A,"“几条信息”有四种算法","Four ways to count information")
#bi[一条截面可能用几百次碰撞才量出来。十条截面可以组合成一个数。两个有统计关联的数也可能分别约束不同的物理参数。先说清楚数的是什么。][Hundreds of collisions can feed one cross section. Ten cross sections can be combined into one number. Even statistically correlated numbers can constrain distinct parameters. The count depends on what we keep.]

#tbl((1.15fr,.7fr,1.8fr),
  bi("任务","Question"),bi("数量","Count"),bi("适用条件","Scope"),
  sec(9,"自旋 1 必需吗","Require spin 1?"),[3],bi("十格里选，概率相加，归一化未知","Select bins, add probabilities, free scale"),
  sec(17,"分开两个例子","Tell two apart"),[41],bi("中心八格的有效事件，只加一道分界","Central events, one new edge"),
  sec(30,"找共振的极点","Locate a pole"),[4],bi("理想化的四参数截面，无误差","Exact rates in a four-parameter model"),
  sec(39,"保住九成信息","Retain 90%"),[12 / 18],bi("从已有能量点中挑，按最弱方向算","Scan rows, worst local direction"),
  sec(46,"一起反推","Joint inverse"),[6],bi("实数摘要，单共振，质量、宽度、自旋及四个强度","One isolated pole, mass, width, spin and four strengths"))

#bi[这里的“独立”有时指一个读数能新增一种约束。若把误差考虑进去，还要看这种约束有多强。六个有噪声的读数给出一个可能范围。它们不会把连续参数钉死在某几个小数上。][An independent reading can mean one that adds a new constraint. Once errors enter, we must also ask how strong that constraint is. Six noisy summaries give a region of possible values. They cannot certify the last digits of continuous parameters.]

#fine[#bi[想先抓住物理图像，读第 1 至 6、14 至 18、33 至 36、41 至 46、49 至 56 节。推导集中在第 7 至 13、19 至 29、37 至 40、47 至 48 节。][For the physical story read §§1 to 6, 14 to 18, 33 to 36 and 41 to 46 and 49 to 56. The detailed arguments are in §§7 to 13, 19 to 29 and 37 to 40 and 47 to 48.]]

#titleblock(3,A,"实验交给我们的是什么","What the experiments released")
#bi[取入射电子的方向作正前方，用负 μ 子与它的夹角 $theta$ 定义 $z=cos theta$。正前方是 $+1$，正后方是 $-1$。在理想的二体质心系，正 μ 子反向飞出。][Take the incoming electron to define forward. The negative muon emerges at angle $theta$, with $z=cos theta$ running from $-1$ backwards to $+1$ forwards. In an ideal two-body centre-of-mass frame the positive muon flies in the opposite direction.]

$ e^- e^+ -> mu^- mu^+, quad N_i approx cal(L) integral_(B_i) epsilon(z) frac(dif sigma,dif z) dif z + b_i. $

#bi[截面 $sigma$ 有面积单位。积分亮度 $cal(L)$ 表示这批束流提供了多少相遇机会，$epsilon$ 是效率，$b_i$ 是背景，$B_i$ 是角区。这个计数公式忽略格间迁移。实验用模拟做了校正。本文把公布的截面当作角度读数，没有用新振幅重做探测器校正。][Cross section $sigma$ has units of area. Integrated luminosity $cal(L)$ measures exposure, $epsilon$ is efficiency, $b_i$ is background and $B_i$ is a bin. This count model omits migration. The published rates use simulation-based corrections. We have not rerun detector corrections for the proposed amplitudes.]#cite(1)

#sub("三组读数各用一次","Three separate uses of the data")
#compact[
#bi[LEP 2 的七个能量各有十格截面。按表中顺序，以第一组标称 189 GeV 做反演，实际平均能量是 188.635 GeV。另用两个嵌套选择的总截面对照理论。][LEP 2 gives ten bins at each of seven energies. We take the first row group, nominally 189 GeV with a mean of 188.635 GeV, for inversion. Two nested total-rate selections provide a separate comparison.]#cite(1)#cite(2)

#bi[LEP 1 在 Z 峰附近的扫描用于拟合线形。另取 OPAL 已经拟合好的极点摘要，结合 SLD 的偏振结果求耦合。后一路与扫描共用实验资料，不能当成独立证据再乘一次。][The LEP 1 scan constrains the Z line shape. Separately we use OPAL pole summaries with SLD polarisation data for the couplings. The summaries reuse scan data. We never multiply the two likelihoods.]#cite(3)#cite(4)#cite(5)#cite(6)
]

#fine[#bi[表 6 的前后计数是 399.5 和 119.5，相加是 519 个事件。半个来自正负两种电荷测法取平均。用它们直接相减再除以总数，得 0.5395。校正后的结果见 #next(6)。][Table 6 lists 399.5 forward and 119.5 backward, or 519 events. Averaging the two charge assignments explains the halves. The raw difference divided by the total is 0.5395. See #next(6) for the corrected result.]#cite(1)]

#titleblock(4,A,"从一格的误差开始","Start with one error bar")
#bi[选择 $s'/s>0.7225$。$s$ 是质心能量平方，$s'$ 大致表示初态辐射后用于产生粒子对的那一部分。十格从 $-1$ 到 $1$ 等宽。表中数字 $y_i$ 是每格 $frac(dif sigma,dif z)$ 的平均值，单位 pb。][Select $s'/s>0.7225$. Here $s$ is the squared collision energy and $s'$ represents the squared energy left for pair production after initial radiation. Each of ten equal bins from $-1$ to $1$ gives an average $y_i$ of $frac(dif sigma,dif z)$ in pb.]#cite(1)#cite(2)

#tbl((.62fr,.92fr,1.35fr,.62fr,.92fr,1.35fr),
  bi("格","Bin"),[$y_i$],bi("统计误差","Stat."),bi("格","Bin"),[$y_i$],bi("统计误差","Stat."),
  [1],[0.67],[+0.32/−0.25],[6],[1.35],[$plus.minus 0.20$],
  [2],[0.47],[+0.18/−0.14],[7],[2.03],[$plus.minus 0.25$],
  [3],[0.54],[+0.20/−0.16],[8],[2.15],[$plus.minus 0.26$],
  [4],[0.62],[$plus.minus 0.13$],[9],[2.85],[$plus.minus 0.30$],
  [5],[1.27],[$plus.minus 0.19$],[10],[3.77],[$plus.minus 0.42$])

#compact[
#bi[在每格的上下统计误差 $d_i^plus.minus$ 外，各加 $1.08%$ 的系统项及 $0.21%$ 的亮度项。把上下端点记作 $L_i,U_i$。][To the two statistical errors $d_i^plus.minus$ we add 1.08% for systematics and 0.21% for luminosity. Write $L_i,U_i$ for the endpoints.]

$ y_i-(d_i^- +0.0129y_i) <= v_i <= y_i+(d_i^+ +0.0129y_i). $

#bi[因此第一格允许 0.411357 至 0.998643 pb。十格可以分别往最不利方向移动，连本应共同变化的亮度也放宽了。这是明确指定的容差测试。它没有预设联合覆盖率。][Thus bin one may range from 0.411357 to 0.998643 pb. Even the normally common luminosity can move separately in each bin. This defines a deterministic stress test with no assigned joint coverage probability.]
]
#fine[#bi[中心值积分为 $0.2 sum y_i=3.144$ pb。原表总截面 $3.14 plus.minus 0.15 plus.minus 0.03$ pb。#input("angles")。][The integral is $0.2 sum y_i=3.144$ pb. The published total is $3.14 plus.minus 0.15 plus.minus 0.03$ pb. #input("angles").]]

#titleblock(5,B,"先规定谁可以参加比赛","Which angular laws are allowed?")
#bi[在一个理想的二体反应中，把入射和出射各自两粒子的螺旋度相减，记作 $m,m'$。螺旋度是自旋沿运动方向的投影。外线都是自旋 $1/2$，所以两种差值都只能是 $0, plus.minus 1$。][For each pair, incoming and outgoing, take the difference of the two helicities and call it $m$ or $m'$. Helicity measures spin along the direction of motion. All four particles have spin $1/2$, so both differences belong to $0, plus.minus 1$.]

#bi[旋转把入射轴转到出射轴。角动量 $J$ 的旋转矩阵元叫作 Wigner 小 $d$ 函数。在单个 $s$ 道分波中，它的绝对值平方给出角分布。记 $nu=J+1/2$，$u=J(J+1)$，$D=1-z^2$。][Rotate the incoming axis into the outgoing axis. The rotation matrix element for angular momentum $J$ is a Wigner small $d$ function. Its squared modulus gives the angular law of one $s$-channel partial wave. Put $nu=J+1/2$, $u=J(J+1)$ and $D=1-z^2$.]#cite(7)#cite(8)

$ p_(J,m m')(z)=nu abs(d^J_(m m')(theta))^2, quad integral_(-1)^1 p_(J,m m') dif z=1. $

#compact[
#bi[写 $P=P_(J)(z)$ 为勒让德多项式。除去反射和相同的形状，每个正整数 $J$ 只有四种需要考虑。][Write $P=P_(J)(z)$ for the Legendre polynomial. Up to reflection and repeated shapes only four laws are needed per positive integer $J$.]#cite(9)

$ p_(J,00)=nu P^2, quad p_(J,01)=frac(nu D (P')^2,u), $
$ p_(J,11)=nu (P+frac((1-z)P',u))^2, quad p_(J,1,-1)(z)=p_(J,11)(-z). $

#bi[自旋零只留均匀分布 $1/2$。先允许这些概率密度以任意非负比例相加，所有比例的和为 1。这放宽了许多具体粒子模型对耦合的限制。不同 $J$ 之间的振幅干涉暂时关闭。][Spin zero adds the uniform law $1/2$. Initially we allow any nonnegative mixture of these normalised densities, relaxing the coupling restrictions of many specific models. Interference between different $J$ values is switched off until #next(14).]
]
#fine[#bi[分波里的 $J$ 标记总角动量。把它解释成某个粒子的自旋，还要确认信号来自一个可分离的共振。][$J$ labels total angular momentum. Reading it as particle spin requires an identifiable resonance.]]

#titleblock(6,B,"只看前后，能说多少","What two hemispheres already tell us")
#bi[先试最简单的读数。把前半球的概率减去后半球的概率，叫作 $A_"FB"$。令 $S=D(P')^2$。用勒让德方程 $(D P')'=-u P$ 展开上一页的平方，得到][Subtract the backward probability from the forward probability to get $A_"FB"$. Put $S=D(P')^2$. Expanding the previous square with the Legendre equation $(D P')'=-u P$ gives]

$ (p_(J,11)(z)-p_(J,11)(-z))/2=-frac(nu S'(z),u^2). $

#bi[从 0 积到 1，前后差为 $A_J=frac((2J+1)(P'_(J)(0))^2,u^2)$。偶数阶为零，奇数阶从 $3/4,7/64,11/256$ 往下降。相邻奇数阶之比可由 $P'_(J)(0)=J P_(J-1)(0)$ 得出。][Integrate from 0 to 1. The forward excess is $A_J=frac((2J+1)(P'_(J)(0))^2,u^2)$. It vanishes for even $J$. The odd values decrease from $3/4,7/64,11/256$. Using $P'_(J)(0)=J P_(J-1)(0)$ gives the successive ratio]

$ A_(J+2)/A_J = (2J+5)/(2J+1) (J/(J+3))^2 < 1. $

#bi[反射只改变符号。于是自旋 1 的概率份额 $f_1$ 必须满足][Reflection changes only the sign. Hence the spin-one probability fraction $f_1$ obeys]

$ f_1 >= max(0,(abs(A_"FB")-7/64)/(3/4-7/64)). $

#tag[#bi[OPAL 表 6 在 189 GeV 给出 $0.548 plus.minus 0.039 plus.minus 0.005$，代入中心值为 68.47%。若把两项误差看成独立高斯误差，先把不对称度减去 1.645 个标准差，得到单侧近似 95% 下界 58.37%。这只在上述概率模型和角度校正适用时成立。][OPAL Table 6 gives $0.548 plus.minus 0.039 plus.minus 0.005$ at 189 GeV. This implies 68.47% at the central value. Treat the errors as independent Gaussian terms and subtract 1.645 standard deviations first. The one-sided approximate 95% lower limit is 58.37%, conditional on the model and the angular correction.]#cite(1)]
#fine[#bi[两半球已经用到十格的全部方向。下一问限制能打开哪些原始格。#data("hemispheres")。][The hemispheres use the full angular range. Next we restrict which original bins may be opened. #data("hemispheres").]]

#titleblock(7,B,"把问题倒过来解","Turn the question around")
#bi[每种角分布在十格上的概率记成一列 $M_a$，$a$ 记录自旋和螺旋度。设它占样本的比例为 $lambda_a$。把允许的截面除以十格之和，得到一个候选概率向量 $q$。等宽因子约掉了。][For every angular law form a column $M_a$ of ten bin probabilities. Its label $a$ includes spin and helicities, and its share is $lambda_a$. Divide any allowed set of cross sections by their sum to get a probability vector $q$. The common bin width cancels.]

$ p=sum_a lambda_a M_a, quad q=frac(v,sum_i v_i), quad f_1=sum_(a:J=1) lambda_a. $

#bi[要找 $p=q$ 时最小的 $f_1$。可以尝试无数组配方。还有一种办法，先找十个有正有负的权重 $k_i$，让每一种成分通过下面的测试。][We seek the smallest $f_1$ with $p=q$. We could try countless recipes. Instead, start by finding ten signed weights $k_i$ that pass the following test on every ingredient.]

$ k dot M_a <= cases(1 & J=1, 0 & J!=1). $

#bi[乘以配方里的比例再相加，立刻得到 $k dot p <= f_1$。如果最不利的 $q$ 也有 $k dot q >= b$，便证明下限是 $b$ 或更高。此时只须交出一份恰好含 $b$ 的配方，就封住了另一侧。][Multiply by the shares and sum. Immediately $k dot p <= f_1$. If even the least favourable $q$ has $k dot q >= b$, then $b$ is a lower bound. One feasible mixture with exactly that share settles the other direction.]

#tag[#bi[这就是线性规划里的对偶。计算机负责找配方和权重。读者检验两串不等式就可以判断结果，甚至不必相信搜索程序找到了最优解。][This is linear programming duality. The computer searches for weights and mixtures. A reader can check the inequalities without trusting the search algorithm to have found an optimum.]]
#fine[#bi[下文把自旋 1 简写成“矢量”时，只指 $J=1$ 的角分量。没有把光子与 Z 交换分开。][Here a vector component means $J=1$. Photon and Z exchange have not been separated.]]

#titleblock(8,B,"只打开第 1、3、7 格","Open just bins 1, 3 and 7")
#bi[现在把总截面也藏起来。未知的正数 $t$ 吸收整体归一化。只要求被选的格满足 $t L_i <= p_i <= t U_i$，其他格可以自由变化。单独一格总能靠调 $t$ 配上。][Hide the total cross section as well. A free positive number $t$ absorbs the normalisation. Impose $t L_i <= p_i <= t U_i$ only on selected bins. An isolated measurement can always be matched by rescaling.]

#bi[取 $b=0.4385475174$，其余七格的权重统统设为 $b$。三格用下表。显示值经过舍入，程序用分数。][Set $b=0.4385475174$ and give all seven unobserved bins weight $b$. Use the following three exceptions. Displayed values are rounded. The verification uses fractions.]

#tbl((.68fr,1fr,1fr,1fr),
  bi("格","Bin"),[$k_i$],[$L_i$],[$U_i$],
  [1],[−4.866],[0.411357],[0.998643],
  [3],[−4.780],[0.373034],[0.746966],
  [7],[5.682],[1.753813],[2.306187])

#bi[由于 $sum p_i=1$，写 $c_i=k_i-b$。第一和第三项的系数为负，第七项为正。因此][Since $sum p_i=1$, write $c_i=k_i-b$. The first and third coefficients are negative and the seventh is positive. Thus]

$ k dot p-b >= t (c_1 U_1+c_3 U_3+c_7 L_7)=0. $

#bi[只要证明每种自旋都通过上一页的测试，这三个读数便迫使 $f_1>=43.85%$。#next(11) 至 #next(13) 处理所有整数自旋。][Once every spin passes the previous test these three measurements force $f_1>=43.85%$. See §§11 to 13 for the unbounded spin range.]
#fine[#bi[这个例子只用到两个相对比例，最终甚至可以把判据压成一个带符号的和。采集三格数据、保存两个比例和检验一个不等式，是三种不同成本。#data("sparse_dual")。][There are only two independent ratios here, and one signed sum certifies the conclusion. Acquiring three bins, saving two ratios and testing one inequality have different costs. #data("sparse_dual").]]

#titleblock(9,B,"两格为什么不够","Why two original bins cannot do it")
#bi[把十格的非空子集逐一列出，共 $2^10 -1=1023$ 种。对每一种，只用 $J<=16$ 的成分找一份能满足误差范围的配方。这给出该子集所能强迫的份额的上限，因为允许更多自旋只会使最低要求降低或不变。][Enumerate the $2^10 -1=1023$ nonempty subsets. For each, find a feasible mixture using only $J<=16$. This gives an upper bound on how much spin one that subset can force. Allowing higher spins can only reduce the minimum or leave it unchanged.]

#tbl((.62fr,1.6fr,1.1fr),
  bi("格数","Bins"),bi("一组最优选择","One optimal subset"),bi("最强下限","Best lower bound"),
  [1, 2],bi("任意","Any"),[0],
  [3],[1, 3, 7],[43.8548%],
  [4],[1, 2, 4, 7],[55.7376%],
  [5],[1, 2, 4, 7, 9],[57.5629%],
  [6],[1, 2, 3, 4, 7, 9],[58.1565%],
  [7],[1, 2, 3, 4, 7, 9, 10],[58.6179%],
  [10],bi("全部","All"),[58.6179%])

#compact[
#bi[45 对格子每一对都有 $f_1=0$ 的配方。对每个格数，只需为上限最高的一组找出相同数值的全自旋下界，就能确认冠军。完全放开两个边缘格，只用中间八格，仍能保证 39.5850%。][Every one of the 45 pairs admits $f_1=0$. For each size, an all-spin lower certificate matching the highest upper bound identifies a winner. Leaving both outer bins entirely free still guarantees 39.5850% from the central eight.]
]
#fine[#bi[七格保住了这一项下限。删掉的三格仍可能对质量、其他自旋或检验模型很重要。选择随数据而定，不能作未经校正的显著性检验。#src("sparse")，#data("sparse_witness")。][Seven bins preserve this particular bound. Omitted bins can still matter for other questions. This data-dependent selection has no unadjusted significance interpretation. #src("sparse"), #data("sparse_witness").]]

#titleblock(10,B,"模型能偏离多少","How much mismatch can we allow?")
#bi[设 $X$ 是十个容许区间归一化后的集合。令 $delta$ 表示从模型的分布搬到 $X$ 最多可以移动多少概率。定义][Let $X$ contain all normalised tables within the ten ranges. Allow up to $delta$ of the probability to move between bins to reach $X$. Define]

$ F(delta)=min_(lambda, q in X) f_1 quad "subject to" quad 1/2 sum_i abs(p_i-q_i) <= delta. $

#pic("frontier",bi("图 2　纵轴都是混合模型中自旋 1 的最低占比。左图不许额外偏差。右图保留十格，横轴只计超出表内容差后还需移动的概率。","Fig. 2   Both vertical axes show the minimum spin-one share in the mixture. Left, selected subsets with no extra mismatch. Right, all ten bins with an additional total variation allowance."))

#compact[
#bi[令 $a=min_(q in X) k dot q$，$h=max k_i-min k_i$。每搬动一份概率，读数至多变 $h$ 倍，故 $F(delta)>=a-h delta$。取十二条这样的直线与零线的上包络。每个拐点另有一份可行配方。在两拐点间混合两端配方，正好达到那条线。][Write $a=min_(q in X) k dot q$ and $h=max k_i-min k_i$. Moving probability changes the reading by at most $h$ per unit. Thus $F(delta)>=a-h delta$. Take the upper envelope of twelve lines and zero. We also supply mixtures at every knot. Interpolating their probabilities attains each segment.]

#bi[于是 $F(0)=0.586179$，$F(0.10)=0.246692$。到 $delta=0.182133$ 才能完全拿走自旋 1。这是概率表之间的距离，不能直接解释成背景比例或量子相干程度。][We get $F(0)=0.586179$ and $F(0.10)=0.246692$. Spin one first disappears at $delta=0.182133$. This distance between tables does not measure a background fraction or quantum coherence.]
]

#fine[#bi[归一化的长方体是 1024 个归一化顶点的凸包。归一化前后的凸组合权重相差一个与各顶点总和成正比的因子。][The normalised box is the convex hull of its 1024 normalised vertices. Rescale convex weights in proportion to the vertex totals to see this, or divide by the totals for the converse.]]

#titleblock(11,B,"怎样查到自旋 512","Checking the first 512 spins")
#bi[要排除一种担心。假如自旋 17 或更高的成分恰好能骗过十个权重，线性规划给的下限就会失效。先从分布函数算起。写 $f=P_(J)(x)$，$g=P_(J-1)(x)$，令 $C_J$ 为 $p_(J,00)$ 从 $-1$ 到 $x$ 的积分。][What if spin 17 or higher evades the ten weights? The proposed lower bound would fail. Start with the cumulative distribution $C_J$ of $p_(J,00)$ from $-1$ to $x$. Write $f=P_(J)(x)$ and $g=P_(J-1)(x)$.]

$ C_0=frac(1+x,2), quad C_J=C_(J-1)+frac(x,2) (f^2+g^2)-f g. $

#bi[证明只需把右边求导，代入 $D f'=J(g-x f)$ 和 $D g'=J(x g-f)$，再检查左端点。其余通道也只需边界项。][Differentiate the right-hand side using $D f'=J(g-x f)$ and $D g'=J(x g-f)$, then check the left endpoint. The other channels also differ only by boundary terms.]

$ C_(J,01)= C_J+nu/u D f f', $
$ C_(J,11)= C_J - nu/u^2 (1-x) D(f')^2. $

#bi[第一式来自 $(D f f')'=D(f')^2-u f^2$。第二式用 $S'=2x(f')^2-2u f f'$ 即得。反射后用 $1-C_(J,11)(-x)$。取相邻格点之差就得到整列 $M_a$。][The first follows from $(D f f')'=D(f')^2-u f^2$. For the second use $S'=2x(f')^2-2u f f'$. The reflected cumulative is $1-C_(J,11)(-x)$. Adjacent differences give $M_a$.]

#tag[#bi[所有格点都是有理数。到 16 阶还直接积分多项式核对。第 17 至 512 阶用有理递推，概率向外取整到 $10^(-14)$ 网格，按系数正负选最不利的一端验证。][All bin edges are rational. Direct polynomial integration checks through spin 16. From 17 to 512 the rational recurrence is rounded outwards on a $10^(-14)$ probability grid. Each weight takes the less favourable endpoint.]]

#titleblock(12,B,"再高的自旋怎么办","Beyond the finite check")
#bi[以下给出余下所有自旋的统一上界。只需处理九个内边界，故 $abs(x)<=4/5$。令 $x=sin t$，$c=cos t$，$y=sqrt(c) P_(J)(sin t)$，本节撇号对 $t$ 求导。勒让德方程化成][For the remaining spins only the nine interior edges matter, so $abs(x)<=4/5$. Set $x=sin t$, $c=cos t$, $y=sqrt(c) P_(J)(sin t)$. Primes in this paragraph denote $t$ derivatives. The Legendre equation becomes]

$ y''+(nu^2+V)y=0, quad V=1/(4c^2)<1. $

#short[
#bi[记 $E=(y')^2+(nu^2+V)y^2$。因 $E'=V'y^2$，沿 $abs(t)$ 增大方向，$E$ 递增而 $E/(nu^2+V)$ 递减。所以 $E_0<=E<=(1+nu^(-2))E_0$，其中 $E_0=E(0)$。][Put $E=(y')^2+(nu^2+V)y^2$. Since $E'=V'y^2$, energy increases with $abs(t)$ while $E/(nu^2+V)$ decreases. Thus $E_0<=E<=(1+nu^(-2))E_0$, where $E_0=E(0)$.]

#bi[写 $b_k=frac(binom(2k,k),4^k)$。偶数阶 $J=2k$ 时 $E_0=(nu^2+1/4)b_k^2$，奇数阶 $J=2k+1$ 时 $E_0=J^2 b_k^2$。在 $[0,pi/2]$ 上把 $sin^(2k)t$ 的积分夹在相邻两幂的积分之间，分部积分就得][Write $b_k=frac(binom(2k,k),4^k)$. At $J=2k$ we have $E_0=(nu^2+1/4)b_k^2$. At $J=2k+1$ it is $J^2 b_k^2$. Bound the integral of $sin^(2k)t$ over $[0,pi/2]$ by the adjacent powers and integrate by parts to get]

$ 1/(pi (k+1/2)) < b_k^2 < 1/(pi k), quad 0.31 < rho=E_0/(2nu)<0.33 quad (J>=513). $

#bi[用 $abs(y y')<=E/(2nu)$ 和 $y(0)y'(0)=0$，对下面的等式逐项估计。][Apply $abs(y y')<=E/(2nu)$ and $y(0)y'(0)=0$ to the identity]

$ 2nu^2 integral_0^t y^2 dif t=integral_0^t (E-2V y^2) dif t-y y'. $

#bi[因 $C_J=1/2+nu integral_0^t y^2 dif t$ 且 $abs(t)<1$，舍去 $E-E_0$、势项和端点项三处造成的总误差满足][Since $C_J=1/2+nu integral_0^t y^2 dif t$ and $abs(t)<1$, the three error terms give]

$ abs(C_J-1/2-rho t) <= rho (1/nu^2+(1+nu^(-2))(2/nu^2+1/(2nu))) < 0.20/nu. $
]

#titleblock(13,B,"把无穷多条不等式封住","Closing the infinite family of tests")
#compact[
#bi[沿用上一页。令 $v=y'+y frac(tan(t),2)$，此处 $y'$ 对 $t$ 求导，$f'$ 仍对 $x$ 求导。于是 $D f f'=y v$，$D(f')^2=v^2/c$。由 $c>=0.6$ 和能量界，$abs(y v)<0.35$，$v^2/c<1.12nu$。代入 #next(11)，四种累积概率与 $1/2+rho arcsin x$ 的差都小于 $2.5/nu$。][Put $v=y'+y frac(tan(t),2)$, with $y'$ in $t$ and $f'$ in $x$. Then $D f f'=y v$ and $D(f')^2=v^2/c$. Using $c>=0.6$ and the energy bound gives $abs(y v)<0.35$ and $v^2/c<1.12nu$. In #next(11) all four cumulative probabilities therefore lie within $2.5/nu$ of $1/2+rho arcsin x$.]

#bi[写 $x_i=-1+i/5$，$Delta_i=k_i-k_(i+1)$。把相邻格点相减的式子展开，$J>=513$ 时 $k dot M_a$ 不超过][With $x_i=-1+i/5$ and $Delta_i=k_i-k_(i+1)$, telescope the bin differences. For $J>=513$ an upper bound on $k dot M_a$ is]

$ (k_1+k_10)/2 + max_(rho in {0.31,0.33}) rho sum_(i=1)^9 Delta_i arcsin x_i + 2.5/513.5 sum_(i=1)^9 abs(Delta_i). $

#bi[这一行的最大化只作用在中间一项。对 $x>=0$，反正弦的幂级数取前 64 项，余项小于等于 $x^129/(1-x^2)$。逐项向外包住后，十二条非零支撑线中最靠近零的上界仍小于 $-0.0084$。][The maximum acts on the middle term alone. For $x>=0$, truncate the arcsine series after 64 terms with remainder at most $x^129/(1-x^2)$. Outward bounds give less than $-0.0084$ even for the least negative of the twelve nonzero supporting lines.]
]
#pic("certificate",bi("图 3　零额外偏差时的权重与达到下限的配方。两者合起来证明最优性。分数原值见 rational.csv 和 witnesses.csv。","Fig. 3   Weights at zero extra mismatch and a matching mixture. Together they prove optimality. See rational.csv and witnesses.csv."),wide:88%)

#titleblock(14,C,"把量子叠加放回来","Restore quantum superposition")
#bi[考虑能到达同一末态、螺旋度也完全相同的两条路径。总振幅为 $A+B$。截面里多出的 $2 Re(A B^*)$ 能让某些方向变暗，另一些方向变亮。前面证明的不等式约束的是各自的平方，没管这一项。][Two paths lead to the same final state with the same helicities. Their total amplitude is $A+B$. The term $2 Re(A B^*)$ can darken some directions and brighten others. Our inequality controls the separate squares and leaves this term free.]#cite(8)#cite(12)

#bi[把总归一化吸收到系数里，写 $d_J=d^J_(1 1)$，用 $abs(A)^2$ 表示以 pb 计的 $frac(dif sigma,dif z)$。试一个只有五项的振幅。][Absorb the normalisation into coefficients, write $d_J=d^J_(1 1)$ and measure $frac(dif sigma,dif z)=abs(A)^2$ in pb. Try a five-term amplitude.]

$ A=(2d_4+16d_5+31d_6+19d_7-26d_8)/10. $

#bi[每格算 $5 integral_(B_i) abs(A)^2 dif z$。十个答案全在指定范围里，偏离中心最远的一格也只用掉该侧容差的 68.8%。如果把五项拆开，各自平方再相加，第一格会从 0.799 变成 3.196 pb，越过上限 0.999 pb。][Compute $5 integral_(B_i) abs(A)^2 dif z$ in each bin. All ten answers fall within the designated ranges. The largest excursion uses less than 68.8% of its one-sided allowance. Squaring the terms separately instead moves bin one from 0.799 to 3.196 pb, above its 0.999 pb upper endpoint.]

#tag[#bi[正交性保证全角积分前后相同。只量总截面看不到这次变化。接下来让两种算法连十个格子的积分也完全一致。][Orthogonality keeps the total rate invariant. A measurement of that total misses the change. Next we make even the ten separate integrals coincide.]]
#fine[#bi[固定单一能量的运动学反例，未声称在 LEP 发现高自旋粒子。#data("interference")。][This is a fixed-energy kinematic counterexample. It implies no discovery of high-spin particles at LEP. #data("interference").]]

#titleblock(15,C,"浮点巧合，还是精确相等？","Can the ten rates agree exactly?")
#bi[以达到 58.6179% 下限的那份配方为目标，取回未归一化的十个格均值 $v_i$。令 $d=(d_2,...,d_11)^T$，同样排除自旋 1。要找实向量 $c$ 使][Take the mixture attaining 58.6179% and restore its ten absolute bin averages $v_i$. Write $d=(d_2,...,d_11)^T$, still excluding spin one. Seek real coefficients $c$ satisfying]

$ G_(i)(c)= c^T B_i c-v_i=0, quad B_i=5 integral_("bin " i) d d^T dif z. $

#short[
#bi[数值解舍入成有理数 $c_0$。在线性化点记雅可比为 $L$，第 $i$ 行是 $2c_0^T B_i$。程序用分数求逆，得 $norm(L^(-1))_infinity<13.491$，残差 $norm(G(c_0))_infinity<4.77 times 10^(-13)$。][Round the numerical solution to rationals $c_0$. Its Jacobian $L$ has rows $2c_0^T B_i$. Exact inversion gives $norm(L^(-1))_infinity<13.491$ and $norm(G(c_0))_infinity<4.77 times 10^(-13)$.]

#bi[设 $c=c_0+h$，$Q_(i)(h)=h^T B_i h$。在半径 $r=10^(-9)$ 的无穷范数球上，因 $abs(d_J)<=1$，有 $norm(Q)_infinity<=100r^2$，利普希茨常数不超过 $200r$。于是映射][Write $c=c_0+h$, $Q_(i)(h)=h^T B_i h$. In the max-norm ball of radius $r=10^(-9)$, $abs(d_J)<=1$ gives $norm(Q)_infinity<=100r^2$ and Lipschitz constant at most $200r$. The map]

$ h |-> -L^(-1)(G(c_0)+Q(h)) $

#bi[把球送入半径 $6.45 times 10^(-12)$ 的球，收缩因子小于 $2.70 times 10^(-6)$。不动点给出精确解。唯一性只限这个小球。][takes the ball into a ball of radius $6.45 times 10^(-12)$ with contraction factor below $2.70 times 10^(-6)$. Its fixed point gives an exact solution, unique only in this small ball.]

#bi[两种构造精确相等的是同一张允许表。它们不必穿过十个实验中心。把系数当成只有一个螺旋度组合起作用的无质量二体振幅，#next(19) 还会核对单能量的幺正性。][Both match the same admissible table exactly. They need not pass through the ten experimental centres. Section 19 checks single-energy unitarity for one contributing helicity combination.]
]
#fine[#data("coherent_root") #h(8pt) #data("contraction") #h(8pt) #src("twins")]

#titleblock(16,C,"第八格的九次机会","Nine chances in bin eight")
#bi[在每格内部按 0.01 的步长试切，比较两种构造在格内给出的条件概率。190 处中，最大差出现在 $0.4<=z<=0.6$ 内的 $z=0.52$。][Try cuts at intervals of 0.01 inside each bin. Among 190 candidates, the largest gap between conditional probabilities occurs at $z=0.52$ inside $0.4<=z<=0.6$.]

#pic("split",bi("图 4　左图比较格内概率差。右图是预先选定两个假设后，九个全新独立事件的二项概率。橙底为拒绝混合模型的区域。","Fig. 4   Conditional probability gaps, then the binomial laws for nine independent new events under two fixed hypotheses. The shading marks rejection of the mixture."))

#compact[
#bi[只记录落在分界右边的次数 $K$。混合模型给 $p_0=0.41593881$，相干例子给 $p_1 in [0.8364055,0.8364075]$。收满第八格的九个事件后，若 $K>=7$ 就拒绝前者。][Count events on the right. The mixture has $p_0=0.41593881$, and the coherent example has $p_1 in [0.8364055,0.8364075]$. Collect nine new events in bin eight and reject the mixture if $K>=7$.]

#bi[把二项概率从 7 加到 9，误报率 3.153%，检出率至少 82.888%。若只准用这种非随机的上尾规则，误报不超过 5%，少一次能达到的检出率至多 74.42%。][Summing the binomial probabilities from 7 to 9 gives 3.153% false positives and at least 82.888% power. With a nonrandomised upper-tail rule of size at most 5%, eight or fewer give at most 74.42% power.]
]
#fine[#bi[这九个事件必须来自这个角区。设计切点时用过的实验数据不能再当作新检验。#data("split_test")。][All nine must fall inside this bin. The data that suggested the cut cannot serve as a fresh test. #data("split_test").]]

#titleblock(17,C,"把等在格外的时间也算进去","Count the events outside the bin")
#bi[如果预算给的是全部有效事件数 $n$，格外的事件也要算。某格出现的概率 $r$ 两边相同。格内左侧概率分别为 $a,b$。一次观测的三种结果是左、右和格外。][With a fixed total of $n$ accepted events, those outside the target bin count too. Its probability $r$ is common. Let $a,b$ be the conditional left shares. The three outcomes are left, right and elsewhere.]

$ P=(r a,r(1-a),1-r), quad Q=(r b,r(1-b),1-r). $

#bi[列举多项分布的所有计数结果，按似然比从大到小拒绝 $P$，必要时在最后一项随机拒绝，令总误报率为 5%。对任意阈值 $t>=0$，任意同样控制误报的规则，检出率都不超过][Enumerate the multinomial counts. Reject $P$ in descending likelihood ratio, randomising at the boundary if needed to reach 5% size. For any $t>=0$, every test at that size has power at most]#cite(14)

$ 0.05t + sum_x max(0,Q_(n)(x)-t P_(n)(x)). $

#tbl((1.28fr,.7fr,.64fr,.94fr,.93fr),
  bi("接受范围","Acceptance"),bi("切点","Cut"),[$n$],bi("少一次","At n − 1"),bi("本次","At n"),
  [$abs(z)<=1$],[0.98],[37],[≤ 79.71%],[≥ 80.62%],
  [$abs(z)<=0.8$],[0.51],[41],[≤ 79.97%],[≥ 80.89%])

#short[
#bi[第一栏检出率是所有网格切点的上界，第二栏是选中切点的可达值。少于 $n-1$ 也不行，因为可以忽略多给的事件。程序用整数概率分子计算。单事件的舍入误差与振幅误差按总变差至多放大 $n$ 倍，检验预算相应收紧。][The earlier bound covers every grid cut. The last column is attained at the selected cut. Smaller samples cannot help since extra events could be ignored. Integer numerators bound the probabilities. Rounding and root uncertainty cost at most $n$ times the single-event total variation. We debit this from the testing budget.]

#bi[OPAL 要求两条径迹有 $abs(z)<0.95$。第一行的 0.98 超出这个范围，第二行只数中间八格。两行都是理想设计。#data("fixed_n")。][OPAL selected tracks within $abs(z)<0.95$. The first cut lies outside. Row two counts only the central eight bins. These are ideal designs. #data("fixed_n").]#cite(1)
]

#titleblock(18,C,"这一步和信息几何有什么关系","Where information geometry enters")
#bi[现在让一个“点”代表一整张概率表。对每个分量开平方，把表送到单位球上。两点之间的直线距离为][Let a point represent a whole probability table. Taking componentwise square roots puts every table on a unit sphere. The chord length is]

$ d^(2)(P,Q)=sum_i (sqrt(P_i)-sqrt(Q_i))^2=2-2 sum_i sqrt(P_i Q_i). $

#bi[只报原来的十格，两个点重合。多切一刀，只有被切开的那格改变内积。仍用上一页的字母。][The two points coincide with the original ten bins. A new cut changes the inner product in just one bin. With the preceding notation,]

$ d^2=2r (1-sqrt(a b)-sqrt((1-a)(1-b))). $

#bi[这条式子同时奖励格内差别和落进该格的机会。中心八格、切在 0.51 时，$d=0.20065$。独立重复 $n$ 次，内积变成 $(1-d^2/2)^n$。误报与漏报各限多少，仍需上一页的检验。][This rewards both separation inside the bin and the chance of entering it. With the central eight and a cut at 0.51 we get $d=0.20065$. For $n$ independent events the inner product becomes $(1-d^2/2)^n$. Separate error budgets still require the preceding test.]

#tag[#bi[回到系列开头的欧氏张量几何。把两个平方根向量当作站点，连一条二元线，代价 $H$ 恰好等于这个弦长。选平方根这一步来自统计问题。两点的张量公式本身没有增加证据。][Return to the Euclidean geometry of tensors. Put a binary wire between the two square-root vectors as sites. Its price $H$ is exactly this chord. The statistical problem suggested the square roots. A two-site price supplies no extra evidence.]#cite(22)]

#fine[#bi[若 $P_i>0$，沿参数的小位移满足 $4d^2=sum_i (dif P_i)^2/P_i+o(norm(dif P)^2)$，这给出 Fisher 信息的局部度量。][For positive probabilities, $4d^2=sum_i (dif P_i)^2/P_i+o(norm(dif P)^2)$. This induces the local Fisher metric.]]

#titleblock(19,C,"换一种振幅，能骗过多少格","How general is the ambiguity?")
#short[
#bi[*任意有限个正格总量都能配上。* 在每个非空角区构造单位范数实函数 $g_i$，只在本格非零，分两段取相反符号，使它与 $d_1$ 正交。因支撑不交，$sum a_i g_i$ 的各格强度正是 $a_i^2$。][*Any finite list of positive bin integrals can be matched.* In each bin construct a real unit vector $g_i$ supported there. Use opposite signs on two pieces to make it orthogonal to $d_1$. Disjoint support makes the bin integrals of $abs(sum a_i g_i)^2$ equal to $a_i^2$.]

#bi[由 Jacobi 多项式的完备性，$g_i$ 可用 $d_2,...,d_N$ 在平方可积意义下同时逼近。格积分关于系数的二次型及其导数随之收敛。在 $a_i=sqrt(v_i)>0$ 处，极限雅可比为可逆的 $2 "diag"(a_i)$。故充分大的有限 $N$ 也有精确解。具体地，用这个固定逆矩阵做迭代，先把邻域缩小到导数范数低于 $1/2$，再让中心残差足够小，便是收缩映射。][By Jacobi completeness, approximate each $g_i$ in mean square by $d_2,...,d_N$. The bin quadratics and their derivatives then converge on compact coefficient sets. At $a_i=sqrt(v_i)>0$ the limiting Jacobian $2 "diag"(a_i)$ is invertible. A finite sufficiently large $N$ therefore suffices. Use the fixed inverse in a Newton step, choose a ball with step-map derivative norm below $1/2$, then make its centre displacement less than half the radius.]#cite(9)

#bi[还有一个连续例子。把 $sqrt(p_(1,11))$ 乘上相位 $exp(2 pi i ((1+z)/2)^3)$。强度处处不变，与 $d_1$ 的内积却为零，因为 $((1+z)/2)^3$ 正是原分布的累积概率。][For a continuous example multiply $sqrt(p_(1,11))$ by $exp(2 pi i ((1+z)/2)^3)$. The intensity stays exactly the same, yet the overlap with $d_1$ vanishes because $((1+z)/2)^3$ is the original cumulative probability.]

#sub("单一能量上还可以检查什么","A fixed-energy check")
#bi[设只有一个螺旋度组合有贡献，对四种入射态平均。取 $U_"pb"=3.89379 times 10^8$ 为单位换算，$s=188.635^2$，前述十个振幅系数给出的分波跃迁为][Let one helicity combination contribute, averaging over four incoming states. With conversion $U_"pb"=3.89379 times 10^8$ and $s=188.635^2$, the ten coefficients give partial-wave transitions]#cite(7)#cite(13)

$ t_J=sqrt(frac(128 pi s,U_"pb")) frac(c_J,16 pi (2J+1)), quad abs(t_J)<0.000677. $

#bi[给每个 $J$ 配一个二通道散射矩阵，两条对角线元同取 $sqrt(1-4t_J^2)$，非对角元同取 $2i t_J$，直接相乘即知幺正。这个单点补全没有保证跨能量的解析性、交叉对称性或任何具体量子场论。][A two-channel scattering matrix with both diagonal entries $sqrt(1-4t_J^2)$ and off-diagonals $2i t_J$ is unitary by multiplication. This completion at one energy guarantees neither analyticity across energies nor crossing symmetry or a particular field theory.]
]

#titleblock(20,D,"一个数能挑出一种自旋吗？","Can one number select a spin?")
#bi[换个实验。保留每次碰撞的方向，不再只看十个平均值。我们想给每次事件一个分数，使所有不想看的自旋平均下来恰好得零。角度加权与矩方法有很长的应用史。这里试一个要求更强的具体构造。][Change the experiment. Keep each direction instead of the ten averages. Can we score events so every unwanted spin has exactly zero mean? Angular weights and moments have a long history. We consider a specific construction with cancellation across all spins.]#cite(10)#cite(11)

#tag[#bi[*命题。* 在 #next(5) 的全角、非相干模型中，对每个正整数 $L$，存在有界奇函数 $W_L$，使][*Proposition.* In the full-angle incoherent model of #next(5), for every integer $L>=1$ there is a bounded odd function $W_L$ such that]

$ integral_(-1)^1 W_(L)(z) p_(J,m m')(z) dif z = (m m')/2 delta_(J L). $]

#bi[要挑自旋 1，用下面这个函数。端点取连续极限 $W_(1)(plus.minus 1)=plus.minus 1/2$。][For spin one use the function below, with continuous limits $W_(1)(plus.minus 1)=plus.minus 1/2$.]

$ W_(1)(z)= ( z(5-3z^2)+3(1-z^2)^2 "atanh"(z) )/4. $

#bi[加权平均只看见自旋 1 中方向相反的两个螺旋度类别的净差。给它们的份额分别记作 $f_+$ 和 $f_-$，则 $2 ⟨W_1⟩ = f_+-f_-$。因此非零真值能标出自旋 1，零却不能排除它。][This average sees only the net difference between the two spin-one helicity classes of opposite sign. If their shares are $f_+$ and $f_-$, then $2 ⟨W_1⟩=f_+-f_-$. A nonzero population mean tags spin one. A zero mean cannot exclude it.]

#fine[#bi[本命题和接下来的推演不作首创性声明。这里的 $m,m'$ 上限来自外线粒子，不能套给第五篇的 $m=2$ 通道。][We claim no priority for this construction. The allowed $m,m'$ follow from the external spins. The $m=2$ channel of note five lies outside this result.]]

#titleblock(21,D,"证明一　把平方改写成导数","Proof I   A derivative hidden in a square")
#bi[对 $J>0$，回到 #next(6) 的奇部公式。换变量 $t="atanh" z$，所以 $dif z=D dif t$，点号表示对 $t$ 求导。写][For $J>0$ use the odd part from #next(6). Put $t="atanh" z$ so that $dif z=D dif t$. Dots denote $t$ derivatives. Write]

$ R_J=sqrt(D) P'_(J)(z), quad S_J=sqrt(D) Q'_(J)(z). $

#bi[撇号对 $z$ 求导。$Q_J$ 是区间内部实值的第二类 Ferrers 函数，取 $Q_0="atanh" z$。它和 $P_J$ 满足同一个勒让德方程，$D(P_J Q'_J-P'_J Q_J)=1$。对方程求导再换变量，两支都满足][Primes are $z$ derivatives. The real Ferrers function $Q_J$ of the second kind has $Q_0="atanh" z$. It solves the Legendre equation alongside $P_J$, with $D(P_J Q'_J-P'_J Q_J)=1$. Differentiate and change variables. Both new functions satisfy]#cite(9)

$ (dif^2 y)/(dif t^2)+(u D-1)y=0, quad u=J(J+1). $

#bi[对目标阶 $L$ 定义 $h_L=R_L S_L$，并规定][For the target $L$ put $h_L=R_L S_L$ and define]

$ W_(L)(0)=0, quad W'_(L)(z)=dot(h)_L-z h_L. $

#bi[$h_L$ 为奇函数，在两端有界，故 $W_L$ 是有界奇函数。由于 $D(P'_J)^2=R_J^2$，把奇部公式分部积分，就把目标矩变成][The product $h_L$ is odd and bounded at both ends, making $W_L$ bounded and odd. Since $D(P'_J)^2=R_J^2$, integration by parts on the odd component gives]

$ integral_(-1)^1 W_L p_(J,11) dif z = nu/u^2 integral_(-infinity)^infinity D R_J^2 (dot(h)_L-z h_L) dif t. $

#fine[#bi[记 $Q_J$ 等于 $P_J "atanh" z$ 减去一个多项式。$h_L$ 至多含 $D "atanh" z$ 型的端点余项，点导数也有界。][Write $Q_J$ as $P_J "atanh" z$ minus a polynomial. The endpoint remainder in $h_L$ is at worst of order $D "atanh" z$, with bounded dotted derivatives.]]

#titleblock(22,D,"证明二　不同自旋为什么消失","Proof II   Cancelling the other spins")
#bi[同一个二阶方程的任意两解相乘，得到的乘积 $g$ 服从一个三阶方程。记 $V_u=u D-1$。对乘积连续求三次导数即可验证][Multiply any two solutions of the same second-order equation. Their product $g$ solves a third-order equation. With $V_u=u D-1$, three differentiations give]

$ cal(L)_u g= g^((3)) +4 V_u dot(g)+2 dot(V)_u g=0. $

#bi[这个算子适合分部积分。三阶导数换边后变号。一阶项换边时，多出来的 $4dot(V)_u$ 和最后的乘法项合起来也恰好变号。也就是说它形式上是反自伴的。][On integrating by parts the third derivative changes sign. Moving the first derivative also differentiates its coefficient. Together with the last term this makes the whole operator formally skew-adjoint.]

#bi[取 $g=R_J^2$，$h=h_L$，令 $v=L(L+1)$。$g$ 及前两阶导数在两端指数衰减。$h$ 及其导数有界，故所有边界项消失。][Take $g=R_J^2$, $h=h_L$ and $v=L(L+1)$. The function $g$ and its first two derivatives decay exponentially at both ends. Boundedness of $h$ and its derivatives kills every boundary term.]

$ 0 &= integral ((cal(L)_u g) h + g cal(L)_v h) dif t \
    &= integral g (cal(L)_v-cal(L)_u) h dif t \
    &=4(v-u) integral D g (dot(h)-z h) dif t. $

#tag[#bi[最后一步只用 $dot(D)=-2 z D$。$J!=L$ 时前面的系数非零，上一页所需的积分只能为零。][The last step uses $dot(D)=-2 z D$. For $J!=L$ the prefactor is nonzero, so the integral on the preceding page must vanish.]]

#titleblock(23,D,"证明三　为什么恰好是一半","Proof III   Why exactly one half?")
#bi[还剩 $J=L$。省去下标。由勒让德方程可得 $dot(R)=z R-u sqrt(D)P$，第二支同理。代入两支的朗斯基行列式便得到][It remains to take $J=L$. Drop the subscripts. The Legendre equation gives $dot(R)=z R-u sqrt(D)P$ and the analogous expression for the second solution. Substitution gives the Wronskian]

$ R dot(S)-dot(R) S=u D(P Q'-P' Q)=u. $

#bi[用 $h=R S$ 展开，分出一个全导数。][Expand $h=R S$ and separate a total derivative.]

$ D R^2 (dot(h)-z h)=1/2 frac(dif,dif t) (D R^3 S)+u/2 D R^2. $

#bi[全导数积分为零。余下用一次分部积分和勒让德归一化。][The total derivative integrates to zero. One integration by parts and Legendre normalisation give]

$ integral D R^2 dif t = integral_(-1)^1 D(P'_J)^2 dif z = u integral_(-1)^1 P_J^2 dif z = u/nu. $

#bi[乘回 #next(21) 的 $nu/u^2$ 就得到 $1/2$。反射把答案变成 $-1/2$。任一螺旋度差为零时分布为偶，答案自然为零。这也包含 $J=0$。][Restore the prefactor $nu/u^2$ from #next(21) to obtain $1/2$. Reflection gives $-1/2$. If either helicity difference vanishes the density is even and the answer zero, including at $J=0$.]

#fine[#bi[程序把 $W_L$ 表成一个多项式加上另一个多项式乘 $"atanh" z$。对 $L=1,...,10$、$J=1,...,24$ 的 240 个同号积分，用分数得到严格的对角阵截段。另一路 Jacobi 数值积分查至 $J=64$。#src("spin")，#data("projectors")。][The code represents $W_L$ by a polynomial plus another times $"atanh" z$. Rational arithmetic gives the exact rectangular diagonal block for 240 integrals, $L=1,...,10$ and $J=1,...,24$. A separate Jacobi quadrature checks through $J=64$. #src("spin"), #data("projectors").]]

#titleblock(24,D,"它会漏掉谁，又会认错谁","A missed signal and a false one")
#pic("angular",bi("图 5　左图两块自旋 2 的加权密度堆叠起来，恰好得到虚线所示的自旋 1 偶分布。右图对比新权重和只按半球打分的阶梯。","Fig. 5   Two weighted spin-two densities stack to the dashed even spin-one law. The right panel compares the signed weight with a hemisphere count."))

#compact[
#bi[第一种失败甚至不需要干涉。令 $p_(2,11)^+$ 为该分布和反射的平均，则逐点有][Interference is unnecessary for the first failure. Let $p_(2,11)^+$ average the law and its reflection. Pointwise,]

$ frac(3,8) (1+z^2)=3/5 dot 5/8 (1-3z^2+4z^4)+2/5 dot 15/4 z^2 (1-z^2). $

#bi[右边依次是 $p_(2,11)^+$ 和 $p_(2,01)$ 的贡献。就算知道全部角度分布，也分不清这一对。第二种失败来自真正的叠加。取归一化振幅][The terms on the right come from $p_(2,11)^+$ and $p_(2,01)$. Even the full angular density cannot distinguish this pair. A second failure needs genuine interference. Take the normalised amplitude]

$ A=(sqrt(5/2)d_2+sqrt(7/2)d_3)/sqrt(2). $

#bi[两项各自的 $W_1$ 平均都为零。但 $integral W_1 d_2 d_3 dif z=3/20$，所以总平均是 $frac(3sqrt(35),40) approx 0.444$。单看这个数就会认错。][Both diagonal contributions vanish. Yet $integral W_1 d_2 d_3 dif z=3/20$, giving a mean of $frac(3sqrt(35),40) approx 0.444$. The weight alone would misidentify this state.]
]

#titleblock(25,D,"十格能代替连续权重吗","What survives binning?")
#bi[把十格配成正负五对。若已知 $J<=5$，令 $K$ 在每个正向格取常数 $k_i$，反向取相反数。要求][Pair up the ten bins. If $J<=5$, take $K$ to be a constant $k_i$ on each positive bin and its negative on the reflected bin. Require]

$ sum_(i=1)^5 k_i integral_((i-1)/5)^(i/5) (p_(J,11)(z)-p_(J,11)(-z)) dif z = delta_(J 1)/2. $

#bi[由低到高五个奇部的次数依次为 1、3、5、7、9，最高次系数非零。它们张成对应的奇多项式空间。换成 $z$ 乘 $z^2$ 的多项式，积分就是在五个互不重叠的区间上积分一个至多四次的多项式。五个积分全为零就要求五个不同的根，故矩阵可逆。][The five odd parts have successive degrees 1, 3, 5, 7 and 9 with nonzero leading terms. They span the odd polynomials through degree nine. Substituting $z^2$ turns the integrals into five disjoint interval integrals of a quartic. Five zeros would force it to vanish. The matrix is invertible.]

#pic("bins",bi("图 6　左图的阶梯只对前五阶精确。右图把连续权重用在纯 11 通道，收窄视野后按留下的事件归一化。","Fig. 6   The step function is exact only through spin five. On the right the continuous weight is averaged in pure 11 channels after restricting acceptance."))
#fine[#bi[自旋 6 给 $K_1$ 的假信号为 0.05485。另一处风险是只收 $abs(z)<0.95$。此时纯自旋 2 对 $W_1$ 给出 −0.0651。#data("alias")，#data("acceptance")。][Spin six leaks 0.05485 into $K_1$. With $abs(z)<0.95$, a pure spin two gives −0.0651 for $W_1$. #data("alias"), #data("acceptance").]]

#titleblock(26,D,"真的把权重乘到实验表上","Applying the weights to data")
#pic("moments",bi("图 7　左图从 OPAL 图 15 提取标记。竖线只表示格内形状自由及每点 0.00001 nb 的自设扰动。右图用 LEP 2 正式表格，竖线是独立统计误差的一阶传播。两图误差含义不同。","Fig. 7   Left, OPAL Fig. 15 markers with free within-bin shape and a chosen 0.00001 nb perturbation. Right, LEP 2 tables with linearised independent statistical errors. The two intervals have different meanings."))
#compact[
#bi[峰顶 19 个标记按格中心算得 0.00383。只知道这些格内有多少事件，容许的形状就能把结果从 −0.0477 推到 0.0553。图上没有恢复出的误差条也不能当成零。][Using the centres of 19 peak markers gives 0.00383. Unknown placement within their bins alone nearly spans −0.0477 to 0.0553. We have not treated unrecovered experimental error bars as zero.]#cite(3)

#bi[对 189 GeV，先假设格内均匀，取 $w_i$ 为格内 $W_1$ 平均值。$T=frac(sum_i w_i y_i,sum_i y_i)$，偏导数是 $frac(w_i-T,sum_j y_j)$。取偏导数符号相应的上下误差平方相加，得][At 189 GeV assume uniform density inside each bin and average $W_1$ there to get $w_i$. For $T=frac(sum_i w_i y_i,sum_i y_i)$ the gradient is $frac(w_i-T,sum_j y_j)$. Propagate the appropriate upper and lower errors in quadrature by gradient sign to obtain]

$ T=0.3661_(−0.0322)^(+0.0272), quad T(K_1)=0.3965_(−0.0361)^(+0.0319). $

#bi[放开格内形状，以每格权重的最大、最小值代入，中心表允许 0.2530 至 0.4674。再放开 #next(4) 的范围，得到 0.1582 至 0.5446。两次取界都没有假设自旋上限。][Allow arbitrary shapes and use weight extrema in each bin. The central table allows 0.2530 to 0.4674. Add the #next(4) ranges to get 0.1582 to 0.5446. Neither bound truncates spin.]
]
#fine[#bi[这些高能读数含多种物理贡献。#data("angular_results")，#data("envelopes")。][Multiple processes contribute here. #data("angular_results"), #data("envelopes").]]

#titleblock(27,D,"每次碰撞只留一比特","Save only one bit per event")
#bi[单独做一次计划实验。设全角密度为 $p(z)=frac(3,8)(1+z^2)+A z$，借用 OPAL 极点前后不对称的大小 $A=0.0159$。这给出 $mu=⟨W_1⟩=2A/3=0.0106$。][For a separate design exercise take $p(z)=frac(3,8)(1+z^2)+A z$ over the full range. Borrow the scale of the OPAL pole asymmetry, $A=0.0159$. Then $mu=⟨W_1⟩=2A/3=0.0106$.]#cite(3)

#bi[每次事件独立掷一枚偏硬币。取 $B=0.81$，按下面的概率记为正，否则记为负。][Toss an independent biased coin for each event. With $B=0.81$, save a plus with the following probability, otherwise a minus.]

$ Pr(+ | z)=1/2+frac(W_(1)(z),2B). $

#bi[没有自旋 1 的非相干模型必给公平硬币。上面的备择给 $p_+=0.50654321$。在事先固定的 $n$ 次事件里数正号 $K$，选满足公平硬币 $Pr(K>=k)<=0.025$ 的最小整数 $k$。若 $K>=k$ 或 $K<=n-k$ 则拒绝。][Every incoherent model without spin one gives a fair coin. The proposed alternative gives $p_+=0.50654321$. Fix $n$ in advance. Count pluses $K$ and take the smallest integer $k$ with $Pr(K>=k)<=0.025$ for the fair coin. Reject for $K>=k$ or $K<=n-k$.]

#tag[#bi[逐个算 $n$，首次达到 80% 检出率的是 45867 次。拒绝区为 $K<=22723$ 或 $K>=23144$，实际误报率 4.98665%，检出率 80.00074%。全部更小样本的最高检出率为 79.99783%。][The first sample size reaching 80% power is 45,867. Reject for $K<=22723$ or $K>=23144$. Size is 4.98665% and power 80.00074%. The largest power among all smaller sizes is 79.99783%.]]

#fine[#bi[导数 $W'_1=2-3z^2-3z D "atanh" z$。正根约 0.62317，最大值约 0.80234。因 $frac(2-3z^2,3z D)$ 在正半区严格递减，根唯一。取 0.623 和 0.624 夹住根即可验证 $B$。][The derivative $W'_1=2-3z^2-3z D "atanh" z$ has a positive zero near 0.62317. The maximum is about 0.80234. The ratio $frac(2-3z^2,3z D)$ decreases strictly on the positive half, and a bracket from 0.623 to 0.624 verifies $B$.]]

#titleblock(28,D,"一小撮未知背景够不够","How little contamination matters?")
#pic("count",bi("图 8　左图从理想二项检验中抽点。右图单位为千次，连线仅引导阅读。阴影内两种模型允许的正号率已经重叠。","Fig. 8   Left, sampled exact binomial powers. Right, counts in thousands. Lines guide the eye. The permitted plus probabilities overlap in the shaded range."))

#compact[
#bi[允许至多 $rho$ 的事件来自任意背景，甚至可任意决定它们记录的比特。零假设的正号率最高为 $p_0=1/2+rho/2$。备择最低为][Allow an arbitrary contaminant in up to a fraction $rho$ of the event distribution, with unrestricted output bits. The largest null plus probability is $p_0=1/2+rho/2$. The smallest alternative is]

$ p_1=1/2+((1-rho)mu-rho B)/(2B). $

#bi[用 $p_0$ 决定每一侧的最坏临界值。在 $p>=1/2$ 上，两侧合计的拒绝概率随 $p$ 非减，可由求导直接验证。$rho=0.005$ 时要 860055 次。若 $rho>=mu/(2B+mu) approx 0.00650$，两集合存在相同的二项分布，靠这个计数无法保证分开。][Set each tail at its worst null endpoint. The symmetric rejection probability is nondecreasing above $1/2$ by differentiation. At $rho=0.005$ the count is 860,055. Once $rho>=mu/(2B+mu) approx 0.00650$, identical binomial laws are allowed under both hypotheses. This count cannot separate them uniformly.]

#bi[这些数限定独立同分布的混合，且只用这一比特。直接保留 $W_1$ 更有效率。估计 $A$ 时，每事件的方差系数从 1.476 降到 0.908。][These counts assume independent identical draws and this bit alone. Saving $W_1$ directly reduces the variance coefficient for estimating $A$ from 1.476 to 0.908.]
]
#fine[#data("events") #h(9pt) #data("efficiency")]

#titleblock(29,D,"模糊了再还原，有没有代价","Can angular blur be undone?")
#short[
#bi[奇部依次张成全部奇多项式。由稠密性，任何有界线性权重若在所有 $J$ 给出同一套矩，它的奇部几乎处处只能等于 $W_1$。所以有限阶梯不可能精确替代。展开 $W_1=sum_(k>=0) b_k P_l$，$l=2k+1$，$q=l(l+1)$，则][The odd parts span the odd polynomials. By density, a bounded linear weight giving the same moments at every spin must have odd part $W_1$ almost everywhere. A finite step function cannot do this. In $W_1=sum_(k>=0) b_k P_l$ with $l=2k+1$ and $q=l(l+1)$,]

$ b_k=frac(48(2l+1),q(q-6)(q-20)). $

#bi[核对方法是写成 $W_1=frac(2Q_0,5)-frac(4Q_2,7)+frac(6Q_4,35)$。两条勒让德方程交叉相乘再相减，端点给出 $integral_(-1)^1 P_l Q_m dif z=2/(q-m(m+1))$，这里 $m$ 为偶数。][Use $W_1=frac(2Q_0,5)-frac(4Q_2,7)+frac(6Q_4,35)$. Subtract the cross-multiplied Legendre equations. The boundary terms give $integral_(-1)^1 P_l Q_m dif z=2/(q-m(m+1))$ for even $m$.]

#bi[假设探测器模糊如球面热扩散，衰减因子 $exp(-q sigma^2/2)$。完全反演要指数放大，任何有界权重都做不到。只保留前 $K>=2$ 项，恢复原矩的绝对偏差最多为 $1/2-sum_(k<K) b_k$，因为余项系数皆正且 $abs(P_l)<=1$。][For heat diffusion on the sphere let the attenuation be $exp(-q sigma^2/2)$. Exact inversion demands exponentially growing coefficients, impossible for a bounded weight. Keeping $K>=2$ terms bounds absolute bias by $1/2-sum_(k<K)b_k$, since the remaining coefficients are positive and $abs(P_l)<=1$.]
]
#pic("noise",bi("图 9　左图为第 26 节的形状范围。右图假设扩散尺度 0.15 弧度，45867 次事件。保留 16 项后再加项，标准差会迅速上升。","Fig. 9   Within-bin bounds from §26 and a heat model with 0.15 radians and 45,867 events. Beyond 16 terms noise grows rapidly. This is a synthetic response."),wide:89%)

#titleblock(30,E,"只给四个能量，能称出质量吗","Can four energies determine a mass?")
#bi[接下来沿能量轴扫描。假设只有一个矢量共振与已知的光子项，暂时关闭辐射与能量展宽。沿用 OPAL 附录 D 的常宽度形式。$r$ 控制共振强度，$j$ 控制干涉，$C$ 和 $g$ 已知。][Now scan in energy. Assume one vector resonance and a known photon term. Temporarily switch off radiation and beam spread. Use the constant-width form in OPAL Appendix D. The unknown $r$ controls the resonant strength and $j$ the interference. $C$ and $g$ are known.]#cite(3)

$ frac(sigma_(0)(s),C)=g/s+(r s+j(s-u))/((s-u)^2+v^2), quad u=m^2, quad v=m w. $

#bi[给四个不同的正 $s$，每次测一个精确总截面。减去光子项后，分子一次，分母是首一二次式。若两种答案都对，交叉相乘的差至多三次，却有四个不同实根，因而恒等于零。][Take exact total rates at four distinct positive $s$. After subtraction the numerator is linear and the denominator monic quadratic. If two answers fit, their cross-multiplied difference has degree at most three and four distinct real roots. It vanishes identically.]

#bi[取 $m,w>0$ 且分子非零。分母没有实根，不能与实一次式约分。因此分母唯一，两个分子系数又分别给 $r+j$ 和 $-j u$。三点通常还剩一维自由度，四点正好。][For $m,w>0$ and a nonzero numerator, the denominator has no real roots and no common factor with the numerator. The denominator is unique. Numerator coefficients give $r+j$ and $-j u$. Three points generically leave one degree of freedom. Four suffice.]

#tag[#bi[若再引入前后差的一对独立强度和干涉系数，共用同一分母，取两个不同能量的前后差即可补齐它们。六个线形系数仍然不等于四个顶角的耦合。][Adding a forward-minus-backward channel with two free coefficients and the same denominator takes two more distinct energy readings. These six line-shape parameters need not specify the four vertex couplings.]]
#fine[#bi[两点的系数行列式为 $u(s_2-s_1)$。真实扫描受卷积影响，四点定理不能直接沿用。][The two-row determinant is $u(s_2-s_1)$. A folded scan need not share the four-point guarantee.]]

#titleblock(31,E,"碰撞前，电子会发光","Radiation before the collision")
#bi[实验报出束流能量 $E$。粒子在相遇之前就可能发出光子。若初态辐射带走的平方能量分数为 $x$，真正激发共振的能量降为 $E sqrt(1-x)$。本文采用下面的近似。][The beams are labelled by energy $E$. Before annihilation they can emit photons. Losing a fraction $x$ of the invariant energy squared reduces the effective energy to $E sqrt(1-x)$. We use the following reduced model.]#cite(17)
#short[
$ f(E)=integral_0^(x_"max") K(x,E) sigma_(0)(E^(2)(1-x)) dif x, $
$ beta=frac(2alpha,pi) (2 ln(E/m_e)-1), quad B=1+frac(3beta,4)+frac(alpha,pi) (pi^2/3-1/2)+beta^2 (9/32-pi^2/12), $
$ K &= B beta x^(beta-1)-beta(1-x/2) \
    &+ beta^2/8 ( -4(2-x)ln x - (1+3(1-x)^2)/x ln(1-x) -6+x ). $

#bi[对首项的可积奇点换变量 $x=x_"max" y^(1/beta)$。再按每行给出的束流宽度做一次高斯平均。主扫描用 5 点 Hermite 和分段 14 点 Legendre 积分，高能宽选区提高到每段 240 点以解析辐射返回 Z 峰的贡献。][For the integrable singularity substitute $x=x_"max" y^(1/beta)$. Average over a Gaussian with the reported energy spread per row. The main scan uses five Hermite nodes and fourteen Legendre nodes per interval. The high-energy inclusive scan uses 240 nodes per interval to resolve radiative return to the Z.]

#bi[单位取 GeV 和 nb，$U=0.1973269804^2 times 10^7$，$C=frac(4pi alpha^2 U,3)$，$alpha^(-1)=137.035999177$，固定 $g=(137.035999177/128.886)^2$。][Use GeV and nb, with $U=0.1973269804^2 times 10^7$, $C=frac(4pi alpha^2 U,3)$, $alpha^(-1)=137.035999177$ and fixed $g=(137.035999177/128.886)^2$.]#cite(3)#cite(18)
]
#fine[#bi[LEP 1 表 10 的实际选择为 $m_(f f)^2/s>0.01$。本文把它近似为 $x<0.99$。末态辐射、完整弱修正和实验响应需要专门程序。][LEP 1 Table 10 uses a pair invariant-mass cut of 0.01 in squared units relative to $s$. We approximate it by $x<0.99$. Final-state radiation, full weak corrections and detector response require more machinery.]]

#titleblock(32,E,"哪些误差会一起动","Which errors move together?")
#bi[OPAL 表 10 共有 25 行 μ 子对截面。主分析用 1991 至 1995 年的 18 行，取只差束流展宽尚未校正的一列。OPAL 为 1990 年的亮度人为指定了 30% 误差。表 13 的早期能量协方差按印刷精度还原后，最小特征值约为 $-392$ MeV²。][OPAL Table 10 reports 25 muon-pair rates. We take 18 from 1991 to 1995, using the column still affected by beam spread. OPAL assigned a deliberately inflated 30% luminosity error to 1990. At printed precision the early energy covariance in Table 13 has minimum eigenvalue about $-392$ MeV².]#cite(3)#cite(4)

#compact[
#bi[用 $x abs(x)$ 把原文带符号平方根还原成协方差。表 13 至 16 和 19 分别提供能量、能散、亮度和选择项。记模型均值为 $f_i$，能散为 $w_i$，则按附录 C 构造约化版协方差][Undo each signed square root with $x abs(x)$. Tables 13 to 16 and 19 supply energy, spread, luminosity and selection terms. With predictions $f_i$ and beam widths $w_i$, our reduced version of Appendix C is]

$ C_(i j) &= delta_(i j) s_i^2+f_i f_j (V^"lum"+V^"sel")_(i j) \
 &+a_i a_j V_(i j)^E+b_i b_j V_(i j)^w, $
$ a_i=partial_E f_i+2 f_i/E_i, quad b_i=partial_w f_i. $

#bi[$s_i$ 用所报统计误差，未另叠加一个推测的亮度计数误差。$2f/E$ 来自亮度标定。每轮固定协方差做最小二乘，再按新模型刷新。最终误差计算冻结最后一轮的矩阵。][Take $s_i$ from reported statistical errors, without adding an inferred luminosity counting term. The $2 f/E$ comes from luminosity calibration. Fit with fixed covariance, update it from the predictions and iterate. Freeze the final covariance for uncertainty calculations.]
]
#fine[#bi[1992 能量误差取 18 MeV。1994 三个子样本共用校准行。1990 年仅用于另一个敏感性试验。#src("lineshape")，#data("scan_cov")。][The 1992 energy error is 18 MeV. Three 1994 samples share a calibration row. We use 1990 in a separate sensitivity check. #src("lineshape"), #data("scan_cov").]]

#titleblock(33,E,"一个有两种解释的峰","Two interpretations of the peak")
#bi[为便于对照，报告 LEP 常用的跑动宽度参数 $M,G$。代入 #next(30) 时，取 $(m,w)=frac((M,G),sqrt(1+(G/M)^2))$。两套质量相差约 34 MeV，混用会比本文某些统计误差还大。][For comparison quote the LEP running-width parameters $M,G$. In #next(30) use $(m,w)=frac((M,G),sqrt(1+(G/M)^2))$. The convention changes mass by about 34 MeV, more than some uncertainties below.]#cite(3)

#pic("peak",bi("图 10　左图的点带有单点合成误差。曲线在标称能量计算，拟合中还计入各行能散。右图固定质量再调其他参数，阴影是单参数轮廓差不超过 1 的区域。","Fig. 10   Points carry marginal errors. Curves are at nominal energies, with beam spreads included in the fit. Right, refit at fixed mass. Shading marks a profile rise of at most one."))

#short[
$ M &= (91.1863 plus.minus 0.0593) "GeV", quad G=(2.4725 plus.minus 0.0204) "GeV", \
 r &=0.13989 plus.minus 0.00213, quad j=-0.0104 plus.minus 0.1635. $

#bi[残差二次型为 8.684，自由度 14。质量和干涉系数的相关系数为 −0.982。将峰略向右移，同时改变两侧的干涉，就能把曲线拉回原处。][The residual quadratic form is 8.684 with 14 degrees of freedom. Mass and interference correlate at −0.982. Moving the peak slightly to the right and tilting its shoulders by interference almost restores the original curve.]
]
#fine[#bi[本文是单个末态的教学复算。OPAL 的完整多通道分析精确得多。#data("fits")。][This is a one-channel exercise. OPAL's full multichannel analysis is considerably more precise. #data("fits").]]

#titleblock(34,E,"一个误差条里装不下的事","What the error bar leaves out")
#bi[固定最终协方差，逐个固定质量、调整其他参数。与最佳值相比，$Delta chi^2=1$ 的端点是 91.1231 和 91.2494 GeV，$Delta chi^2=3.84$ 时为 91.0633 和 91.3092 GeV。十二组起点都回到同一极小值附近。][Fix the final covariance and profile out the other parameters. At $Delta chi^2=1$ the mass endpoints are 91.1231 and 91.2494 GeV. At $Delta chi^2=3.84$ they are 91.0633 and 91.3092 GeV. Twelve starting values lead to the same neighbourhood.]

#tbl((1.9fr,1fr,1fr,.78fr),
  bi("改动","Change"),[M / GeV],[G / GeV],[$chi^2$],
  bi("主分析","Main"),[91.1863],[2.4725],[8.68],
  bi("仅统计误差","Statistics only"),[91.1877],[2.4722],[8.86],
  [$j=0.0043$],[91.1810],[2.4734],[8.69],
  bi("只留软项","Soft term only"),[91.1865],[2.4489],[9.38],
  bi("关闭初态辐射","No ISR"),[91.2269],[2.8679],[5.44],
  bi("加入 1990 年","Add 1990"),[91.2179],[2.4649],[9.96])

#compact[
#bi[把 $j$ 固定到原文表 45 列出的理论参考值，质量误差会从 59.3 缩到 11.4 MeV。这 48 MeV 的差别说明理论约束有多强。它并没有增加一次碰撞。][Fix $j$ to the theory reference in Table 45 and the mass error shrinks from 59.3 to 11.4 MeV. This shows the strength of a theory constraint. We collected no additional events.]#cite(3)

#bi[关闭初态辐射的拟合甚至有更小的残差，却把宽度推高了 0.395 GeV。用同一协方差重算也保留这个现象。][Switching off initial radiation gives smaller residuals but moves the width up by 0.395 GeV. The effect persists under a common covariance.]
]
#fine[#bi[加入 1990 年时，将该年能量误差简化成一个共同比例模式并断开跨年项。各行样本量和自由参数数目有别。#data("profiles")，#data("bare_same_cov")。][For 1990 use one common energy mode and omit cross-year correlations to it. Sample sizes and parameter counts vary. #data("profiles"), #data("bare_same_cov").]]

#titleblock(35,E,"把预报拿到远离峰顶的地方","A test far above the peak")
#bi[现在冻结两条拟合曲线，拿出未参加拟合的 LEP 2 总截面。名义能量已经越过 Z 峰，但只要先发出足够多的光，粒子对仍可回到共振附近。放宽辐射筛选，应该看到更多事件。][Freeze both fits and bring in LEP 2 rates excluded from the fit. The nominal energy is far above the peak. Sufficient radiation can still return the pair to the resonance. Loosening the radiation cut should admit more events.]#cite(1)#cite(2)

#pic("radiation",bi("图 11　两个选择共享事件。竖线把实验统计和系统误差平方相加再开根号。每条预测只用 1991 至 1995 年的 μ 子对扫描定参数。","Fig. 11   The two samples overlap. Bars combine published statistical and systematic errors in quadrature. Predictions use only the 1991 to 1995 muon scan."))

#compact[
#bi[实际平均能量 188.635 GeV，宽选区报 $7.85 plus.minus 0.25 plus.minus 0.09$ pb，严选区报 $3.14 plus.minus 0.15 plus.minus 0.03$ pb。含辐射预测为 7.521 和 3.127 pb。关闭辐射时两个选择都成了 5.195 pb。][At 188.635 GeV the inclusive selection gives $7.85 plus.minus 0.25 plus.minus 0.09$ pb and the tight one $3.14 plus.minus 0.15 plus.minus 0.03$ pb. The radiation model predicts 7.521 and 3.127 pb. Turning radiation off gives 5.195 pb for both.]

#bi[不论两选择误差怎样相关，差值标准差至多为两者标准差之和，即 0.419 pb。观测差为 4.71 pb。这个检验主要辨别辐射处理，不能直接归功于质量估得准。][Whatever the correlation, the standard deviation of the difference cannot exceed the sum, 0.419 pb. The observed gap is 4.71 pb. This tests radiation modelling more directly than mass precision.]
]
#fine[#data("holdout") #h(10pt) #data("prediction")]

#titleblock(36,E,"离峰越远，反而越有用？","Why can a distant point help?")
#bi[共振项大致按峰心偏离量的平方衰减，干涉项的分子还多一个偏离量。离峰后，干涉相对共振的大小会变。因此一条远处的截面能帮忙区分“峰移了一点”和“干涉强了一点”。][The resonance denominator grows quadratically away from the pole. The interference numerator gains one power of the displacement. A distant rate therefore changes their relative leverage and helps distinguish a small shift in mass from a tilt due to interference.]

#bi[做完样本外比较，再把七个严选区总截面加入。两阶段的误差分块处理。高能统计和能量误差取对角阵，系统误差先设为完全相关，再改变这个选择。][After the prediction test add only the seven tight rates. Use separate covariance blocks for the two runs. High-energy statistical and beam-energy terms are diagonal. Start with common systematics and vary this assumption.]

#tbl((1.65fr,1fr,1fr,.83fr),
  bi("误差模型","Treatment"),[M / GeV],[$s_M$ / MeV],[$rho_(M j)$],
  bi("只用峰区","Peak only"),[91.1863],[59.30],[−0.982],
  bi("共同系统项","Common"),[91.1797],[15.62],[−0.687],
  bi("分开系统项","Independent"),[91.1796],[15.24],[−0.667],
  bi("再加共同 2%","Extra 2%"),[91.1799],[17.16],[−0.750],
  bi("再加共同 5%","Extra 5%"),[91.1807],[23.14],[−0.871])

#compact[
#bi[只加 189 GeV 这一条，在原拟合点线性化时预期质量误差已降到 20.53 MeV。数字依赖光子项、辐射核以及跨能量的共同模型误差。额外百分比是本文自设的压力测试。][The 189 GeV point alone projects a 20.53 MeV uncertainty when linearised at the scan fit. The numbers depend on the photon term, radiation and shared modelling uncertainty. The extra percentages are our own stress tests.]
]
#fine[#bi[OPAL 原文已用高能数据探讨干涉与质量。本文再做一个便于逐步检查的小版本。#data("joint")。][OPAL already used high-energy data to study mass and interference. We repeat a small, inspectable version. #data("joint").]#cite(1)]

#titleblock(37,E,"十八条读数压成四条","Compress eighteen rates to four")
#bi[取一个在看拟合结果前也能指定的参考点 $theta_0=(91.2,2.5,0.14,0)$。把模型均值向量记作 $f$，在参考点的导数矩阵记作 $J$。协方差在此冻结为 $V=L L^T$。做薄 QR 分解。][Use a reference $theta_0=(91.2,2.5,0.14,0)$ that could be specified before fitting. Denote the mean vector by $f$ and its Jacobian there by $J$. Freeze the covariance at $V=L L^T$ and perform a thin QR factorisation.]#cite(15)#cite(16)

$ L^(-1) J=Q R, quad t=Q^T L^(-1)(y-f(theta_0)). $

#pic("scores",bi("图 12　四个读数各自对 18 行截面的权重。为看清正负，每一行按自身最大绝对值缩放。原权重在 compression.csv。","Fig. 12   Four weighted combinations of 18 scan rows. Each row here is scaled by its largest absolute weight. The actual weights are in compression.csv."))

#compact[
#bi[此时 $"Cov"(t)=I$，均值的一阶改变量为 $R dif theta$。四个数保留全部局部 Fisher 信息 $R^T R=J^T V^(-1)J$。由于秩为四，少于四行的线性映射做不到。][Then $"Cov"(t)=I$ and the first-order mean shift is $R dif theta$. All local Fisher information $R^T R=J^T V^(-1)J$ survives. Rank four precludes a linear map to fewer rows.]

#bi[直接算 $theta_0+R^(-1)t$，质量为 91.18598 GeV。非线性全拟合给 91.18628 GeV。生成这四个数仍然读了全部十八行。][Directly computing $theta_0+R^(-1)t$ gives 91.18598 GeV versus 91.18628 GeV from the nonlinear fit. Forming these four numbers still uses all eighteen rows.]
]
#fine[#data("scores") #h(10pt) #src("design")]

#titleblock(38,E,"四条读数丢掉了什么","What those four numbers lose")
#bi[在固定协方差的高斯模型中，若要由线性压缩 $W y$ 保留所有参数对的似然比，$W$ 的行空间就要包含每个 $V^(-1)(f(theta)-f(theta_0))$。把高斯对数似然展开，含数据的项正是这个向量与 $y$ 的内积。][For a Gaussian model with fixed covariance, preserving every likelihood ratio by a linear map $W y$ requires its row space to contain all $V^(-1)(f(theta)-f(theta_0))$. Expand the log likelihood ratio. Its data-dependent term is exactly the scalar product of this vector with $y$.]

#compact[
#bi[*本例的全局秩是 18。* 对强度 $r$ 求导，得到下式，$u=m^2$，$v=m w>0$。$mu_i$ 是第 $i$ 行正积分权重乘以约化能量平方 $s$ 得到的有限测度。][*Here the global rank is 18.* Differentiate in strength $r$. Take $u=m^2$, $v=m w>0$ and let $mu_i$ be the finite positive quadrature measure for row $i$, weighted by reduced squared energy $s$.]

$ partial_r f_i = C integral (dif mu_(i)(s))/((s-u)^2+v^2). $

#bi[固定 $v$，把它看作 $u$ 的有理函数。各行最大节点都不同。若线性组合在开区间恒为零，最大节点产生的复极点只能来自一行，其系数必须为零。逐行删除，所有系数都为零。][Fix $v$ and view each entry as a rational function of $u$. The largest nodes are distinct across rows. In a combination vanishing on an interval, the complex pole at the largest node occurs in only one row. Its coefficient vanishes. Remove that row and repeat.]

#bi[结论针对实际使用的正求积和。若换成支撑上端不同的紧支撑连续测度，利用解析延拓及 $frac(v,pi (x^2+v^2))$ 在 $v$ 趋零时逼近单位脉冲，也能证明。无限尾高斯不由此论证覆盖。][This proves the claim for the positive quadrature used here. For compact measures with distinct upper endpoints one can continue analytically and take the approximate identity $frac(v,pi (x^2+v^2))$ as $v$ tends to zero. This endpoint proof does not cover infinite Gaussian tails.]
]
#tag[#bi[两组人工数据都有 $t=0$、参考点 $chi^2=1$。换到同一个远点，分别得到 5.917 和 5.356。#data("same_scores")。][Two synthetic data sets have $t=0$ and reference $chi^2=1$. At the same displaced point they give 5.917 and 5.356. #data("same_scores").]]

#titleblock(39,E,"如果只能保留原表中的几行","What if we must keep actual rows?")
#bi[这次直接删行，协方差只取留下的主子矩阵。记全部局部信息为 $I$，子集为 $I_S$，用下式衡量最吃亏的参数方向。][Now discard rows and take the principal covariance submatrix for those retained. Let $I$ denote the full local information and $I_S$ its subset counterpart. Measure the least favourable direction by]

$ eta(S)=min_(a!=0) (a^T I_S a)/(a^T I a), quad I_S=J_S^T V_(S S)^(-1) J_S. $

#pic("design",bi("图 13　左图实线取同样行数中最好的子集。虚线为中位数，色带为第 10 到 90 百分位。右图是同一批模拟中取四行与十八行的质量误差，每格 25 MeV。","Fig. 13   Solid line, best subset of each size. Dashed line, median. Band, 10th to 90th percentiles. Right, four and eighteen rows on the same simulated scans in 25 MeV bins."))

#compact[
#bi[从 18 行里保留至少四行，有 261156 种选择。以主拟合点计算，最佳四行是原表的 11、19、20、23，最弱方向只保住 21.91%。最佳十一行保住 86.97%，十二行保住 92.77%。要过 90%，至少十二行。][There are 261,156 subsets with at least four rows. At the scan fit, the best four are original rows 11, 19, 20 and 23, retaining just 21.91% in the weakest direction. The best eleven give 86.97%, the best twelve 92.77%. Twelve are necessary to pass 90%.]
]
#fine[#bi[改在 #next(37) 的参考点选，十一行和十二行分别为 86.94% 和 92.70%。没有重新分配束流时间。#data("subsets")。][At the reference in #next(37) the figures are 86.94% and 92.70%. Beam time is held fixed. #data("subsets").]]

#titleblock(40,E,"再做两千次虚拟扫描","Repeat the scan two thousand times")
#bi[线性信息量能不能预告非线性拟合的表现？固定主拟合曲线与最终协方差，生成 2048 份独立高斯模拟扫描。每份都拟合全部数据、最佳十二行和最佳四行，沿用同一组选择。][Does linear information predict nonlinear fits? Freeze the main fitted mean and covariance. Generate 2,048 independent Gaussian scans. For each, fit all rows, the best twelve and the best four. The selections stay fixed throughout.]

#tbl((.57fr,.84fr,1fr,1fr,1fr),
 bi("行数","Rows"),bi("偏差","Bias"),bi("标准差","SD"),bi("覆盖率","Coverage"),bi("抽样误差","MC error"),
 [18],[+0.66],[58.62],[67.58%],[1.03%],
 [12],[+0.92],[59.71],[67.43%],[1.04%],
 [4],[+9.34],[119.69],[69.14%],[1.02%])

#bi[前两项误差单位为 MeV。覆盖率指输入质量落在拟合值上下各一个局部标准差内的次数比例。最后一栏是该比例的二项抽样标准差。四行的质量散布约翻倍。][Bias and standard deviation are in MeV. Coverage counts how often the input mass falls within one fitted local standard error. The final column gives the binomial sampling error of that fraction. The four-row mass scatter roughly doubles.]

#tag[#bi[四行拟合四个自由参数，在真实子集上能把残差压到接近零。这也同时拿走了检验曲线形状的自由度。再多一个独立读数，可能最有价值的作用就是让模型有机会答错。][Four rows and four adjustable parameters can drive the real subset residual almost to zero. This also consumes the degrees of freedom for checking the shape. The main value of an extra independent reading may be that it gives the model a chance to fail.]]

#fine[#bi[模拟不包括未知的理论误差，不能验证实际覆盖率。随机源为 PCG64，种子 6202601。#data("sim_summary")，#data("sim_fits")。][The simulations omit unknown theory errors. They do not establish real-world coverage. Generator PCG64, seed 6202601. #data("sim_summary"), #data("sim_fits").]]

#titleblock(41,F,"在怎样的意义下六个数刚好够","When exactly six numbers suffice")
#bi[指定一个可因子化的矢量共振。只问质量 $M$、总宽度 $G$ 和电子、μ 子四个左右手性强度的大小。允许其他衰变自由补足总宽度。定义六个实数型极点摘要][Specify one factorising vector resonance. Ask for the mass $M$, total width $G$ and four effective chiral magnitudes for electrons and muons. Other decays may fill the rest of the width. Take six real pole summaries]#cite(3)

$ M, quad G, quad H=sigma_h^0/R_mu, quad Q=R_e/R_mu, quad A_e, quad F=A_"FB"^(0,mu). $

#compact[
#bi[$R_f=Gamma_h/Gamma_f$。因而 $H$ 是 μ 子的极点截面，$Q=Gamma_mu/Gamma_e$。用 #next(31) 的单位换算 $U$，反演如下。][Here $R_f=Gamma_h/Gamma_f$. Thus $H$ is the muon pole cross section and $Q=Gamma_mu/Gamma_e$. With the conversion $U$ of #next(31), invert as follows.]

$ P=M G sqrt(H/(12 pi U)), quad Gamma_e=P/sqrt(Q), quad Gamma_mu=P sqrt(Q), $
$ A_mu=(4F)/(3A_e), quad h_(f,"L/R")=sqrt((12 pi Gamma_f)/M (1 plus.minus A_f)). $

#bi[左右手性分别取正负号。只要 $A_e!=0$，两个部分宽度为正且 $abs(A_f)<1$，就有唯一的正解。这里还要求 $G>Gamma_e+Gamma_mu$。反方向也能光滑地写出，故在这个开集上秩为六。][Use the plus sign for left and minus for right. With $A_e!=0$, positive partial widths, $abs(A_f)<1$ and $G>Gamma_e+Gamma_mu$, the positive solution is unique. The reverse map is also smooth, giving rank six on this open domain.]

#bi[少一个实数，导数秩至多为五，不会有光滑的局部逆。若只要求连续且一一对应，把不足六维的输出补零到六维，像集没有内部，与区域不变定理矛盾。][Five real outputs cannot admit a smooth local inverse of rank six. Even continuous injection fails. Pad the lower-dimensional output with zeros in six dimensions. Its image has empty interior, contradicting invariance of domain.]
]
#fine[#bi[已指定自旋。若另假定只有单个纯分波且真实 $⟨W_1⟩!=0$，可用 $3⟨W_1⟩/2$ 代替 $F$ 并同时标记自旋 1。实际的极点摘要没有做这项独立检验。][Spin is assumed. For one pure, helicity-conserving partial wave with $⟨W_1⟩!=0$, replacing $F$ by $3⟨W_1⟩/2$ also tags spin one. The published summaries do not perform that test.]]

#titleblock(42,F,"把真实的六个数代进去","Putting the six numbers to work")
#bi[改用 OPAL 表 29 的多通道结果，不要求三种轻子相同。这里的 $M,G$ 与 #next(33) 的单通道复算来自不同的拟合。另加 SLD 的左、右偏振截面差。][Switch to the OPAL multichannel fit in Table 29 without lepton universality. Its $M,G$ differ from the single-channel exercise in #next(33). Add the SLD left-right polarised cross-section asymmetry.]#cite(3)#cite(5)

#tbl((1.05fr,1.2fr,1.05fr,1.2fr),
  bi("摘要","Input"),bi("数值","Value"),bi("摘要","Input"),bi("数值","Value"),
  [M / GeV],[$91.1858 plus.minus 0.0030$],[G / GeV],[$2.4948 plus.minus 0.0041$],
  [H / nb],[$1.9942 plus.minus 0.0056$],[Q],[$1.0044 plus.minus 0.0047$],
  [$A_e$],[$0.15138 plus.minus 0.00216$],[F],[$0.0159 plus.minus 0.0023$])

#compact[
#bi[取原文表 31 的相关矩阵，将标准差乘到行和列。SLD 的输入与 OPAL 分开处理。按非线性变换的雅可比传播协方差。][Use the Table 31 correlations, multiplying rows and columns by their standard deviations. Treat SLD as separate from OPAL. Propagate the covariance through the Jacobian of the nonlinear map.]

$ Gamma_e=(83.665 plus.minus 0.204) "MeV", quad Gamma_mu=(84.031 plus.minus 0.299) "MeV". $
]
#tbl((.86fr,1.5fr,1.5fr),
  bi("末态","Species"),bi("左手性","Left"),bi("右手性","Right"),
  [$e$],[$0.19957 plus.minus 0.00031$],[$0.17133 plus.minus 0.00030$],
  [$mu$],[$0.19901 plus.minus 0.00182$],[$0.17285 plus.minus 0.00207$])

#fine[#bi[部分宽度与 OPAL 表 34 同精度相符。宽度含末态和电弱修正，不对称度则用实有效耦合约定。这四个 $h$ 是本文通过两者定义的无量纲强度，不能当成裸拉格朗日量的系数。#data("effective_cov")。][Widths agree with OPAL Table 34 at the reported precision. Widths absorb final-state and electroweak corrections. Asymmetries use real effective couplings. Our four dimensionless strengths combine those conventions and are not bare Lagrangian coefficients. #data("effective_cov").]]

#titleblock(43,F,"把 μ 子那张成绩单先扣下","Hold back the muon measurement")
#pic("chiral",bi("图 14　左图蓝带来自 OPAL 的前后差，橙带来自 SLD 电子偏振。右图用未参加反演的 μ 子测量核对，横线为一个标准差。","Fig. 14   Blue band from OPAL forward-backward asymmetry. Orange from SLD electron polarisation. Right, a withheld muon comparison with one-standard-deviation bars."))

#compact[
#bi[先只用 $F$ 和 $A_e$，算出 $A_mu=0.140045 plus.minus 0.020356$。比值的误差还可以不用一阶展开。假设两输入独立高斯，对候选值 $a$，把下面的不等式直接解成区间。][Use only $F$ and $A_e$ to get $A_mu=0.140045 plus.minus 0.020356$. For a ratio we can go beyond first-order propagation. Under independent Gaussian inputs, solve the following inequality for the candidate value $a$.]#cite(23)

$ (4F/3-a A_e)^2 <= 1.959964^2 ((4s_F/3)^2 + a^2 s_e^2). $

#bi[95% 区间为 $[0.10024,0.18007]$。SLD 直接给 $A_mu=0.142 plus.minus 0.015$。两条路线有共同的偏振标定风险。把两个 SLD 输入的相关系数从 −1 扫到 1，差值的绝对值约为合成标准差的 0.074 到 0.081 倍。][The 95% interval is $[0.10024,0.18007]$. SLD directly reported $A_mu=0.142 plus.minus 0.015$. Shared polarimetry may correlate the two routes. Varying the correlation between SLD inputs from −1 to 1 gives a difference of about 0.074 to 0.081 combined standard deviations.]#cite(6)
]
#fine[#bi[一致是一次有用的核对。不能从这一点的一致推断其他相互作用都已确定。#data("fieller")，#data("direct_test")。][Agreement checks a particular relation. Other interactions remain open. #data("fieller"), #data("direct_test").]]

#titleblock(44,F,"能量点无限多，还会有歧义吗","Would infinitely many energies suffice?")
#bi[只在第 41 节的一个无偏振纯矢量极点通道里测量，峰高约束 $Gamma_e Gamma_mu$，前后差约束 $A_e A_mu$。可以同时把一边加倍、另一边减半，再调节其他衰变保持总宽度不变，只要各项仍物理可行。][For the vector pole of §41, the unpolarised height fixes $Gamma_e Gamma_mu$ and the forward excess fixes $A_e A_mu$. One factor can increase as the other decreases. Adjust other decays to keep the total width fixed, within physical limits.]

#bi[再加一条已知的实背景 $B$。即使看得见干涉，截面仍可能丢掉复相位。取无量纲例子][Add a known real background $B$. Even visible interference can leave a complex ambiguity in the rate. Take a dimensionless example]#cite(19)

$ A(s)=B+(c+i d)/(s-u+i v), quad abs(A)^2=((B(s-u)+c)^2+(B v+d)^2)/((s-u)^2+v^2). $

#pic("phase",bi("图 15　取 B = u = 1，c = 0.35，v = 0.3。d 从 0.1 换成 −0.7。两条强度曲线完全重合，复平面轨迹不同。点是 s = 1。","Fig. 15   B = u = 1, c = 0.35, v = 0.3. Changing d from 0.1 to −0.7 preserves the entire intensity but moves the amplitude in the complex plane. Dots mark s = 1."),wide:91%)

#fine[#bi[$d$ 换成 $-2B v-d$，每个实能量的截面都不变。要消除这个二义性，可以测量相对于另一独立相位参考的干涉。#data("phase")，#data("twins")。][Replacing $d$ with $-2B v-d$ leaves the rate invariant at every real energy. Interference with an independent phase reference could break the ambiguity. #data("phase"), #data("twins").]]

#tag[#bi[取 $B!=0,v>0,c=d=0$。一个振幅恒为 $B$，另一个为 $B frac(s-u-i v,s-u+i v)$。后者有极点，前者没有。实轴上的强度都恒为 $B^2$。若只看这个通道的强度，连极点是否存在都可能问不出来。][Set $B!=0,v>0,c=d=0$. One amplitude is constant $B$, the other $B frac(s-u-i v,s-u+i v)$. Only the latter has a pole. Both intensities equal $B^2$ on the real axis. Even the presence of a pole can be undecidable from this one channel's intensity.]]

#titleblock(45,F,"如果把自旋也藏起来","Hide the spin as well")
#bi[第 41 节先认定了自旋 1。现在只许有一个孤立的共振，整数自旋 $J>=1$ 未知。取无质量外线，顶点只允许相反螺旋度的一对费米子，故 $abs(m)=abs(m')=1$。忽略背景、辐射与其他振幅。测量全角分布。][Section 41 fixed spin one. Now allow one isolated pole of unknown integer spin $J>=1$. Take massless external particles and only opposite helicities within each fermion pair, so $abs(m)=abs(m')=1$. Assume full angular coverage, no radiation, background or other amplitudes.]

#compact[
#bi[定义 $A_f$ 为左、右两个通道的部分宽度之差除以和。极点留数按两端分解。对无偏振束，入射和出射符号的均值各为 $A_e,A_mu$。符号相同的概率是 $(1+X)/2$，其中 $X=A_e A_mu$。于是][Define $A_f$ by the difference of left and right partial widths divided by their sum. The residue factorises. With unpolarised beams the two signs have means $A_e,A_mu$. They match with probability $(1+X)/2$, where $X=A_e A_mu$. Thus]

$ p(z)=frac(1+X,2)p_(J,11)(z)+frac(1-X,2)p_(J,11)(-z). $

#bi[只给前后差 0.0159 和 $A_e=0.15138$。由 #next(6)，自旋 1 可以用 $A_mu=0.14004$，自旋 3 可以用 $A_mu=0.96031$。后者仍小于 1。峰高可以靠调整部分宽度配上。][Give just a forward excess of 0.0159 and $A_e=0.15138$. By #next(6), spin one requires $A_mu=0.14004$, spin three $A_mu=0.96031$. Both are physical ratios. Partial widths can be rescaled to match the peak height.]

#bi[若另能直接量到 $A_mu=0.142$，把三项输入各放宽三倍原误差，前后差至少为 0.009。所有 $J>=2$ 最多给 $(7/64)(0.15138+3 times 0.00216)(0.142+3 times 0.015)<0.00323$。][Suppose $A_mu=0.142$ were also measured directly. Widen each input by three quoted errors. The forward excess is at least 0.009. Every $J>=2$ gives at most $(7/64)(0.15138+3 times 0.00216)(0.142+3 times 0.015)<0.00323$.]
]
#tag(alert:true)[#bi[这个思想实验借用了 OPAL 和 SLD 的数值尺度。原实验提取极点参数已经用到矢量模型。不能拿这些数反过来宣布排除了自旋 3。][These numbers set the scale of a thought experiment. The OPAL and SLD extractions already use vector physics. They cannot be recycled as a spin-three exclusion.]#cite(3)#cite(5)#cite(6)]

#titleblock(46,F,"一个三次多项式，两个答案","One cubic, two answers")
#bi[还用六个数，能把自旋也算出来吗？保留 #next(41) 的 $M,G,H,Q,A_e$。这里 $H$ 直接指无偏振的纯共振峰高，$Q$ 由两种衰变的比率测量。第六个数改成角度加权的平均值 $T$。][Can six numbers still give the spin? Retain $M,G,H,Q,A_e$ from #next(41). Now $H$ denotes the unpolarised pure peak cross section and $Q$ comes from a ratio of decay rates. Replace the sixth reading with an angular mean $T$.]

$ w(z)=frac(3z^2-1,2)+frac(z,12)-frac(z^3,18), quad T=⟨w(z)⟩. $

#compact[
#bi[设 $u=J(J+1)$，$D_u=u(4u-3)$。下一页将证明][Put $u=J(J+1)$ and $D_u=u(4u-3)$. We will show that]

$ T=frac((u-3)^2+X/4,D_u). $

#bi[每个自旋圈出一小段允许范围，因为 $abs(X)<=1$。这些区间两两不交。先找 $T$ 属于哪段，便知道了 $J$。再量它离区间中心多远、往哪边偏，便得 $X=4(D_u T-(u-3)^2)$。无偏振时用 $A_mu=X/A_e$，须有 $A_e!=0$。][Each spin gives a short interval since $abs(X)<=1$. The intervals are disjoint. Find the one containing $T$ to read off $J$. The signed offset then gives $X=4(D_u T-(u-3)^2)$. For unpolarised angles use $A_mu=X/A_e$, requiring $A_e!=0$.]

#bi[再用共振产生公式。入射自旋平均给 $1/4$，动量是 $M/2$。记 $C_J=4 pi(2J+1)$，用 $U$ 把截面换到 nb。][Use the resonance formation formula with initial spin average $1/4$ and momentum $M/2$. Put $C_J=4 pi(2J+1)$ and convert to nb with $U$.]#cite(25)

$ H=frac(C_J U Gamma_e Gamma_mu,M^2 G^2), quad h_(f,"L/R")=sqrt(frac(C_J Gamma_f,M) (1 plus.minus A_f)). $

#bi[求部分宽度只需把第 41 节 $P$ 公式里的 $12 pi$ 换成 $C_J$。这里的 $h$ 由宽度定义。不同自旋的微观相互作用可以有不同量纲。][For the widths replace $12 pi$ by $C_J$ in the formula for $P$ in §41. These $h$ are dimensionless strengths defined through widths. Microscopic operators at different spins can have different dimensions.]
]
#fine[#bi[固定任意一个自旋，连续参数仍有六维。第 41 节的下界仍适用。若 $T$ 掉进间隙或算出不物理的宽度或不对称度，精确模型就没有解。][Fix any spin. The six-dimensional lower bound of §41 still applies. A gap or unphysical inferred widths or asymmetries imply no exact solution.]]

#titleblock(47,F,"为什么这个平均值有效","How the cancellation works")
#bi[把 $d_j=d^j_(1 1)$ 写成 $(1+z)/2$ 乘以雅可比多项式 $P_(j-1)^((0,2))$。三项递推给出][Write $d_j=d^j_(1 1)$ as $(1+z)/2$ times the Jacobi polynomial $P_(j-1)^((0,2))$. Its three-term recurrence gives]#cite(9)

$ z d_j=a_j d_(j+1)+ b_j d_j +c_j d_(j-1), $
$ a_j=frac(j(j+2),(j+1)(2j+1)), quad b_j=frac(1,j(j+1)), quad c_j=frac(j^2-1,j(2j+1)). $

#short[
#bi[先看 $p_(j,11)$。算 $z^k$ 的均值，只需看乘 $k$ 次后回到 $d_j$ 的系数，其余项正交。写 $r=a_j c_(j+1)$，$s=c_j a_(j-1)$，$b=b_j$。到三次为止，路径很少。][$p_(j,11)$ gives a particularly simple rule. To average $z^k$, retain only the coefficient returning to $d_j$ after $k$ multiplications. The rest are orthogonal. Put $r=a_j c_(j+1)$, $s=c_j a_(j-1)$ and $b=b_j$. Enumerate paths of length up to three.]

$ m_1 &= b, quad m_2=b^2+r+s, \
  m_3 &= b^3+r(2b+b_(j+1))+s(2b+b_(j-1)). $

#bi[在 $j=1$ 时直接略去最后的下行路径。用 $P_2=(3z^2-1)/2$ 和 $P_3=(5z^3-3z)/2$，再按 #next(45) 把反射通道加回来。奇次矩乘 $X$，偶次矩不变。结果为][Omit the downward path at $j=1$. Use $P_2=(3z^2-1)/2$ and $P_3=(5z^3-3z)/2$ and include the reflected channel of #next(45). The odd moments pick up $X$. The even moment stays fixed. This gives]

$ ⟨P_1⟩=frac(X,u), quad ⟨P_2⟩=frac((u-3)^2,D_u), quad ⟨P_3⟩=frac(9(u-2)X,D_u). $

#bi[关键是让一阶和三阶里面最大的两项相消。取 $w=P_2+(P_1-4 P_3/9)/20$。括号的均值只剩 $5X/D_u$。展开便是上一页的三次式。][Cancel the leading contributions in the odd moments. With $w=P_2+(P_1-4 P_3/9)/20$ the parentheses average to just $5X/D_u$. Expansion gives the cubic on the previous page.]
]
#fine[#bi[程序另用分数逐项积分到自旋 24，并以雅可比求积核对 36 组反演。#src("joint_spin")。][Independent rational integrals through spin 24 and 36 inversions by Jacobi quadrature check the derivation. #src("joint_spin").]]

#titleblock(48,F,"为什么两段不会碰上","Why no two intervals touch")
#bi[中心为 $t(u)=(u-3)^2/D_u$，半宽为 $1/(4D_u)$。最初三段的次序值得看一眼。][Each interval has centre $t(u)=(u-3)^2/D_u$ and half-width $1/(4D_u)$. Notice the order of the first three.]

#tbl((.6fr,1fr,1fr,1fr),
 [$J$],bi("左端","Lower"),bi("中心","Centre"),bi("右端","Upper"),
 [2],[$5/72$],[$1/14$],[$37/504$],
 [1],[$3/40$],[$1/10$],[$1/8$],
 [3],[$323/2160$],[$3/20$],[$65/432$])

#short[
#bi[自旋 2 与 1 的间隙是 $1/630$。从 $J=2$ 开始，记 $v=(J+1)(J+2)$。有 $v-u>=6$，$v<=2u$。直接微分得][The gap from spin two to one is $1/630$. For $J>=2$ write $v=(J+1)(J+2)$. Then $v-u>=6$ and $v<=2u$. Differentiation gives]

$ t'(u)=frac((u-3)(21u-9),D_u^2)>=frac(39,64u^2). $

#bi[积分得中心距离至少是 $39(v-u)/(64u v)>=117/(64 u^2)$。两段半宽之和不超过 $1/(7u^2)$。故从 2 开始依次分开，再把自旋 1 插回去即证。][Integrating gives centre spacing at least $39(v-u)/(64u v)>=117/(64 u^2)$. The two radii sum to at most $1/(7u^2)$. Thus the intervals from spin two upwards are ordered and separated. Insert spin one as shown above.]

#sub("一次或二次权重能做到吗","Could a lower degree do this?")
#bi[只准存一个固定多项式的平均值，其他五个摘要不变。次数不超过二时，结果必为 $a+b X/u+c t(u)$。若 $b=0$ 就看不见 $X$。否则固定非零的 $A_e$，让 $A_mu$ 在开区间内变化。每段宽度按 $J^(-2)$ 缩小，中心间距至多是 $J^(-3)$ 量级。相邻段最终必重叠。][Allow one fixed polynomial mean with the other five summaries unchanged. Degree at most two gives $a+b X/u+c t(u)$. If $b=0$, it loses $X$. Otherwise fix nonzero $A_e$ and vary $A_mu$ in an open interval. Widths scale as $J^(-2)$ while adjacent centres are at most order $J^(-3)$ apart. Eventually they overlap.]

#bi[固定峰高也救不了它。所需部分宽度随 $J$ 增大而下降。三次是这类读数的最低次数。][A fixed peak height does not help. The required partial widths decrease with spin. Three is minimal in this class.]
]

#titleblock(49,F,"把两个数合成一个，值不值","Is it worth saving one number?")
#pic("joint_spin",bi("图 16　左图每个自旋允许不对称参数取遍全部范围。橙点取 T = 0.10053。右图按局部误差估计次数，假定自旋已读对。两种方法都用同一批角度。","Fig. 16   Left, allowed ranges with the full asymmetry domain. The orange dot is T = 0.10053. Right, local precision counts assuming correct spin assignment. Both methods use the same angles."))

#compact[
#bi[以自旋 1 为例。无偏振时 $A_e=0.15138$，取 $A_mu=0.140045$，得到 $X=0.0212$。三次权重的均值为 $0.10053$。辨认自旋时看的是 0.1 附近的区间。估计耦合时，信号却只剩 0.00053。单个事件的标准差约 0.469。][Take spin one, unpolarised beams, $A_e=0.15138$ and $A_mu=0.140045$, so $X=0.0212$. The cubic mean is $0.10053$. To identify spin we look for the interval around 0.1. For the coupling the signal is only 0.00053. The single-event standard deviation is about 0.469.]

#bi[多存一个平均值。把 $⟨P_2⟩$ 交给自旋，取最近的中心。再用 $⟨z⟩=X/2$ 估计耦合。两种方法对 $X$ 的斜率分别为 $1/40$ 和 $1/2$。第二种斜率大了 20 倍，噪声只多了三成多。][Keep a second mean. Use the nearest centre to $⟨P_2⟩$ for spin, then $⟨z⟩=X/2$ for the coupling. The slopes in $X$ are $1/40$ and $1/2$. The second slope grows twentyfold while the noise increases by about a third.]
]
#fine[#bi[这里比较两个具体估计量。可以先在仪器中处理多个平均值，再传输拟合结果。六个输出本身并不必然浪费事件。][This compares two estimators. One can process several means before sending fitted results. Six reported numbers need not by themselves cost more events.]]

#titleblock(50,F,"从平均值换算到事件数","From means to event counts")
#short[
#bi[把电子束左手过量记作 $p$，正电子束无偏振。入口权重乘 $1 plus.minus p$ 后重新归一化，有 $X=lambda A_mu$，$lambda=(A_e+p)/(1+p A_e)$。只在取角度时改变偏振。取 $p=1$ 甚至可以处理 $A_e=0$。][Give the electron beam a left excess $p$ with unpolarised positrons. Reweight the incident signs by $1 plus.minus p$ and renormalise. Then $X=lambda A_mu$ with $lambda=(A_e+p)/(1+p A_e)$. Change the polarisation only for the angles. Taking $p=1$ even accommodates $A_e=0$.]

#bi[在正确自旋分支上设斜率为 $b$，单次方差为 $V$，精确积分自旋 1 的角分布获得。独立的 $A_e$ 误差取 0.00216。假设 $p$ 精确已知。按一阶误差传播，要求][On the correct branch use slope $b$ and single-event variance $V$, integrated exactly under spin one. Take independent uncertainty 0.00216 on $A_e$ and exactly known $p$. First-order error propagation gives the target]

$ frac(V,n b^2 lambda^2)+(0.00216 A_mu frac(partial ln abs(lambda),partial A_e))^2<=0.015^2. $
]
#tbl((.58fr,1.05fr,1fr,1fr,1fr),
 [$p$],bi("一项 · 精度","One, error"),bi("两项 · 精度","Two, error"),bi("一项 · 自旋","One, spin"),bi("两项 · 自旋","Two, spin"),
 [0],[69 424 270],[315 832],[11 965],[29 207],
 [0.7],[2 646 872],[11 915],[14 400],[29 207],
 [1],[1 570 449],[7 024],[15 500],[29 207])

#short[
#bi[后两列另算。若平均值偏移小于 $d$，自旋一定读对。单项取 $d=(1-abs(X))/40$ 到区间边缘，两项取 $d=1/70$ 到最近中点。单次取值跨度 $R$ 分别不超过 $3/2+13/90$ 和 $3/2$。独立事件用 Hoeffding 界 $2 exp(-2 n d^2/R^2)<=0.01$。][The last columns concern spin. A shift smaller than $d$ guarantees correct spin. Use $d=(1-abs(X))/40$ to the cubic interval edge or $d=1/70$ to the nearest midpoint for two means. Single-event spans $R$ are bounded by $3/2+13/90$ and $3/2$. For independent events require the Hoeffding bound $2 exp(-2 n d^2/R^2)<=0.01$.]#cite(26)

#bi[同一批事件可取两列较大值。前者是局部精度估算，后者是本例保守的充分数。都没有计入测其余五项的成本。自旋无限增高时，区间趋向 $1/4$，不存在统一的正间隔。][Use the larger count on the same events. The precision is local and the spin bound sufficient at this benchmark. Neither includes the other five inputs. Intervals approach $1/4$ at high spin, with no uniform positive gap.]
]
#fine[#data("joint_cost") #h(9pt) #data("joint_intervals") #h(9pt) #data("spin_alternative")]

#titleblock(51,F,"把三次权重交给真实的十格","Give the cubic the real ten bins")
#bi[现在交还 OPAL 标称 189 GeV 的十格表。即使相信全部校正，我们拿到的也是每格的面积。还要猜格子里的形状，才能算出每个事件本来会得多少分。][Return to the ten OPAL bins at nominal 189 GeV. Even accepting all corrections, the table gives only areas. Computing event weights from it requires a model of the shape inside each bin.]#cite(1)#cite(2)

#tbl((.69fr,1.38fr,1.22fr,1.24fr),
  bi("权重","Weight"),bi("格内均匀","Uniform"),bi("形状自由","Free shape"),bi("再加容差","Plus ranges"),
  [$w$],[$0.1111_(−0.0242)^(+0.0252)$],[−0.046 … 0.287],[−0.102 … 0.370],
  [$P_2$],[$0.0928_(−0.0240)^(+0.0253)$],[−0.064 … 0.269],[−0.118 … 0.352],
  [$z$],[$0.3621_(−0.0354)^(+0.0299)$],[0.262 … 0.462],[0.171 … 0.546])

#short[
#bi[第一列数值沿用 #next(26) 的独立统计误差算法。第二列只改格内形状，按每格权重的极值求界。第三列再允许 #next(4) 的十个范围。表中三行共用事件，各行极值不一定能同时达到。][The first numeric column uses the independent statistical propagation of §26. The second varies shape alone using the extrema in each bin. The third also allows the §4 ranges. The rows reuse events and their extrema need not be attainable together.]

#bi[只拿三次均值，格内未知便足以让区间碰到所有自旋。反过来，看最朴素的 $z$。哪怕每格都往左边挤，截面也往最坏方向挪，平均值仍然至少有 0.17107。可在 #next(45) 的单自旋模型中，所有 $J>=2$ 都有][For the cubic alone, within-bin freedom gives a range intersecting every spin interval. Now take plain $z$. Move everything to the left edge of each bin and shift the rates as adversely as allowed. The mean is still at least 0.17107. Yet for every $J>=2$ in the single-spin model of §45,]

$ abs(⟨z⟩)=frac(abs(X),J(J+1))<=frac(1,6) approx 0.16667. $

#bi[一个较简单的读数在这道特定问题上反而保住了区分力。这个结论只比较角度模板。这里远离 Z 峰，还有光子交换、辐射和干涉，不能据此判定某个新粒子的自旋。][The simpler reading retains discriminating power for this particular question. This compares angular templates only. Far above the Z pole, photon exchange, radiation and interference preclude a new particle spin assignment from this argument.]
]
#fine[#bi[每个区间端点单独舍入到三位。用未舍入数作比较。#data("joint_binned")。][Range endpoints rounded separately. Decisions use unrounded values. #data("joint_binned").]]

#titleblock(52,F,"把第五篇的弦态请回来","Return to the string resonance")
#bi[第五篇在两张重合 D3 膜的弱耦合开超弦树图中，固定颜色，取两个规范玻色子的相反螺旋度通道。第六层的质量为 $sqrt(6)M_s$。这次把能级当作已知，只交给观察者该极点留数的强度。][Note five used the weakly coupled open-superstring tree amplitude on two coincident D3 branes. Fix the colour and opposite helicities of the gauge bosons. The sixth level has mass $sqrt(6)M_s$. This time give the observer the level and only the intensity of its pole residue.]#cite(20)#cite(21)

$ R(z)=g(z) sum_(j in {1,3,5}) w_j P_(j)(z), quad g(z)=((1+z)/2)^2, quad I=R^2. $

#bi[基准取 $(w_1,w_3,w_5)=(41/140,9/20,9/35)$。反演时不把总振幅标度告诉程序。故这三个实系数独立变化，不强制和为 1。这扩大了候选空间。][The benchmark is $(w_1,w_3,w_5)=(41/140,9/20,9/35)$. In the inverse problem the overall amplitude scale is unknown. Allow the three real coefficients to vary independently without fixing their sum. This enlarges the candidate family.]

#compact[
#bi[实际螺旋度差为 2。将 $R$ 按 $d^J_(2 2)$ 展开，比较 $z^7$ 项，最高分波的振幅系数为 $frac(18 w_5,143)$。在上述基准归一化下得到第五篇的 $162/5005$。][The physical helicity difference is two. Expand $R$ in $d^J_(2 2)$. Matching $z^7$ gives a highest-wave amplitude coefficient $frac(18 w_5,143)$. The benchmark yields $162/5005$ as in note five.]

#bi[强度中也有一条只看最高次项的投影。$P_(14)$ 与更低次数全部正交，因此][There is a top-degree projection directly on the intensity. Orthogonality of $P_(14)$ against every lower degree gives]

$ integral_(-1)^1 I P_(14) dif z=frac(2,29) frac(2^14,binom(28,14)) (frac(63 w_5,32))^2. $
]
#fine[#bi[这是合成的孤立留数实验。还原实际截面需要宽度、通量、其他振幅、探测效率和绝对尺度。本文没有用 LEP 数据找弦。][This is a synthetic isolated-residue experiment. An actual rate needs widths, flux, other amplitudes, efficiency and an absolute scale. We do not use LEP to search for strings.]]

#titleblock(53,F,"取三个点，还是五个点","Three directions or five?")
#bi[写 $R(z)=g(z) z H(z^2)$，$H$ 是次数至多为二的实多项式。若三项系数非负且不全为零，在 $z>0.91$ 的区域，三个勒让德多项式全为正。$P_5$ 的最大根约 0.90618。][Write $R(z)=g(z) z H(z^2)$ with $H$ a real polynomial of degree at most two. Assume nonnegative weights with at least one positive. For $z>0.91$ all three Legendre polynomials are positive. The largest zero of $P_5$ is about 0.90618.]

#sub("知道符号，可以直接开方","Known signs permit square roots")
#bi[取三个不同的前向点，开正平方根，除去 $g z$，插值就能找回三个系数。三个互不重叠的前向格积分也够。若两组强度在每格的积分相等，差值在每格内部至少有一个零点。和因子为正，差因子是至多二次的多项式，不能有三个不同根，除非恒为零。][Take three distinct forward points, extract positive square roots, divide by $g z$ and interpolate. Three disjoint forward integrals also suffice. Equal integrals force a zero of the intensity difference inside each bin. The sum factor is positive, and the difference factor is at most quadratic in $z^2$. Three roots force identity.]

#sub("拿掉符号限制","Remove the sign constraint")
#bi[只保留实系数，$H^2$ 至多四次，故任意五个不同的正向点，或五个互不重叠的正向区间，能确定 $H$ 到共同正负号。四个点通常还不够。][With real coefficients of either sign, $H^2$ has degree at most four. Five distinct positive points or five disjoint positive intervals determine $H$ up to a global sign. Four point samples cannot generally do so.]#cite(24)

#tag[#bi[给定四个不同的 $y_i=z_i^2$，取 $U=(y-y_1)(y-y_2)$，$V=(y-y_3)(y-y_4)$。两解 $H=U+V$ 与 $H=U-V$ 在四点给出相同强度，又并非整体差一个符号。][For four distinct $y_i=z_i^2$, set $U=(y-y_1)(y-y_2)$ and $V=(y-y_3)(y-y_4)$. The choices $H=U+V$ and $H=U-V$ have identical intensities there but differ by more than an overall sign.]]
#fine[#bi[这里的反例针对四个点。没有断言每种四格积分设计都会失败。#data("level_twins")。][The counterexample concerns four points. It makes no claim about every four-bin design. #data("level_twins").]]

#titleblock(54,F,"把三格放宽，第二个解出现了","Wide bins reveal a second solution")
#bi[把分界放在 $0,0.5,0.8,1$。三格的总强度都给得无限精确，并要求三个系数为正。此时得到两组不同答案。][Use boundaries $0,0.5,0.8,1$. Give all three integrated intensities exactly and require positive coefficients. Two different answers survive.]

#tbl((.86fr,1fr,1fr,1fr,1.04fr),
 bi("解","Solution"),[$w_1$],[$w_3$],[$w_5$],[$frac(18 w_5,143)$],
 bi("基准","Input"),[0.29286],[0.45000],[0.25714],[0.032368],
 bi("另一组","Other"),[0.30092],[0.43312],[0.26829],[0.033771])

#short[
#bi[令 $D=g(P_1,P_3,P_5)^T$，第 $i$ 格的目标积分为 $Y_i$，矩阵 $B_i=(integral_i D D^T dif z)/Y_i$。令 $v=(1,x,y)^T$。需要三个 $v^T B_i v$ 相等，再缩放为 1。用第二和第三个分别减去第一个，得到][Put $D=g(P_1,P_3,P_5)^T$ and $B_i=(integral_i D D^T dif z)/Y_i$ for target integral $Y_i$. Seek $v=(1,x,y)^T$ with all three $v^T B_i v$ equal. Rescale to unity afterwards. Subtract the first form from each of the others.]

$ a x^2+b(y)x+c(y)=0, quad A x^2+B(y)x+C(y)=0. $

#bi[令 $h=A b-a B$，$k=A c-a C$，则 $x=-k/h$。消元多项式为][Set $h=A b-a B$, $k=A c-a C$ so $x=-k/h$. The elimination polynomial is]

$ a k^2-b h k+c h^2=0. $

#bi[基准根 $y=36/41$。四次式在 0.89 与 0.90 两端异号，$h$ 在该区间不为零。对区间二分，用有理界核对 $x>0$，从而确证另一个正解。][The input root is $y=36/41$. The quartic changes sign between 0.89 and 0.90, where $h$ never vanishes. Bisection and rational sign bounds show $x>0$ at the additional root.]
]
#fine[#bi[第二个解属于放宽的角多项式族，它能否嵌入自洽的超弦理论仍需另证。#data("branches")，#src("returning")。][The second solution belongs to the enlarged angular family. It has no demonstrated completion as a superstring theory. #data("branches"), #src("returning").]]

#titleblock(55,F,"唯一解也可能极难测准","Unique can still mean imprecise")
#pic("level",bi("图 17　左图放大到 z = 0.81，纵轴对数。两解各格总强度相同，谷底位置不同。右图按全角预期总数比较局部精度，橙点存在第二个解。","Fig. 17   Left, log intensity up to z = 0.81. The minima differ despite equal bin integrals. Right, local precision in expected full-range counts. The orange design has a second solution."))

#short[
#bi[固定曝光量 $L$，各格独立泊松，均值 $L Y_i$。在基准处全角期望数 $N=L integral I dif z$，求局部信息矩阵][Fix exposure $L$ with independent Poisson means $L Y_i$. At the benchmark the full-range expected total is $N=L integral I dif z$. The local information is]

$ cal(I) = L sum_i frac((nabla Y_i)(nabla Y_i)^T,Y_i). $

#bi[以逆矩阵的 $w_5$ 标准差达到相对 10% 为目标。前向三格边界 0.91、0.94、0.97、1，虽接住约 82.5% 的事件，却要 $1.95 times 10^6$ 次量级。正向五等格只需约 1726，连续角极限约 527。它们是局部下界换算的数量级，不能保证有限样本拟合达到。][Target a 10% relative standard error on $w_5$ via the inverse matrix. Forward edges 0.91, 0.94, 0.97 and 1 capture 82.5% of events but imply about 1.95 million. Five equal positive bins imply about 1,726. Exact angles give about 527. These are local information scales with no guarantee of finite-sample attainment.]

#bi[若只取 $P_(14)$ 的样本平均，均值才 $1.269 times 10^(-4)$，方差 0.11896。将标准误差压到均值大小就需约 738 万次。这个方法只借用了最高次项。][For the $P_(14)$ sample mean the expectation is only $1.269 times 10^(-4)$ with single-event variance 0.11896. Even unit signal-to-noise takes about 7.38 million. This method uses only the top degree.]
]
#fine[#data("level_design") #h(10pt) #data("level6")]

#titleblock(56,G,"回到开头那三件事","What can we say about a particle?")
#sub("质量","Mass")
#bi[如果线形已知到四个系数，理想四点能定位一个极点。现实中，质量与干涉几乎能互相冒充。峰外和峰内一起测，比把有限时间全花在峰顶更值得检验。][Four exact rates locate a pole of the four-parameter line shape. In the scan, mass and interference nearly mimic each other. The value of measurements away from the peak deserves testing before concentrating exposure at its maximum.]

#sub("自旋","Spin")
#bi[在明确的概率混合模型里，三格截面能强迫自旋 1 出现。允许同一螺旋度内的振幅相干叠加，十格都完全相同也未必有自旋 1。再加一条分界可以区分给定的两个例子。若每次都允许对手换一组任意高的分波，任何固定的有限分格仍有漏洞。][In a specified probability mixture, three bins can require spin one. With coherent sums within a helicity channel, ten identical rates need not contain spin one. Another edge separates a specified pair. If the alternative can change and use arbitrarily high waves, every fixed finite binning remains vulnerable.]

#sub("相互作用","Interactions")
#bi[第 45 节的单共振模型里，六个连续摘要连未知自旋也能还原。多保留一个，精度可以大幅提高。若还要求耦合符号、相位、未知衰变道和所有高能行为，就没有这样的统一数字。][Six summaries can also recover an unknown spin in the family of §45. A seventh can radically improve precision. Coupling signs, phases, unknown decay modes and high-energy behaviour do not come with the same finite guarantee.]

#tag[#bi[下一项可以被证伪的设想，是要求多组能量共享同一个解析振幅和同一套偏振参数。那时，能否让不含自旋 1 的反例既配上十格，又配上辐射返回和偏振观测？本篇的单能量证明没有回答它。][One falsifiable extension would tie several energies to one analytic amplitude and common polarisation parameters. Could a model without spin one still match the ten bins, radiative return and polarisation together? The fixed-energy construction leaves that open.]]

#titleblock(57,G,"怎样检查这篇文章","How to check the results")
#bi[下载项目，在本文目录安装依赖。第一条检验命令直接验算已存的分数证明，无需重做最优化。第二条从本地输入表重算整个项目。第三条另需制稿依赖和网络，逐一核对公开原始文件。][Download the project and install the dependencies in this note's directory. The first check verifies the stored rational certificates without reoptimising. The second recomputes the study offline. The last two lines install additional tools and compare against public originals online.]

#block(width:100%,fill:rgb("edf6f4"),inset:12pt)[
#set par(leading:.6em,justify:false)
```
python -m pip install -r requirements.txt
python verify.py --certificate
python reproduce.py --check

python -m pip install -r requirements-build.txt
python sources.py --fetch
```
]
#compact[
#bi[可从三个地方挑错。先用 #data("sparse_witness") 找一组只开两格的反例。再拿 #data("rational") 的十个系数独立计算高自旋余项。最后用 #data("coherent_root") 复算格内曲线，检查另一条分界是否能超过文中的检出率。][Three useful checks are to recover a two-bin counterexample from #data("sparse_witness"), evaluate the large-spin tail with the ten weights in #data("rational"), or use #data("coherent_root") to test whether a different edge can beat our grid result.]

#bi[独立自适应积分在抽查的扫描点和高能选择上与主程序最大相对差约 $2.1 times 10^(-11)$。角积分另外以分段求积核对。数值吻合只能检验实现，无法消除共同模型假设。][Independent adaptive integration differs from the main calculation by at most about $2.1 times 10^(-11)$ relatively on the checked rates. Separate composite quadrature tests the angular identities. Agreement checks implementation while leaving shared assumptions open.]
]
#fine[#link(file+"DATA.md")[#text(fill:sea)[#bi("数据索引与误差说明","Data index and uncertainties")]] #h(12pt) #link(base+"/issues")[#text(fill:sea)[#bi("讨论与纠错","Discussion and corrections")]]]
#let refitem(n,authors,name,site,cn,en)={
  let url = if site.starts-with("https") {site} else {"https://arxiv.org/pdf/"+site}
  block(width:100%,above:16pt,below:16pt)[
    #set par(leading:.65em,spacing:.69em,justify:false)
    #grid(columns:(26pt,1fr),gutter:3pt,
      [#cap("["+str(n)+"]",size:10pt,fill:sea,bold:true)],
      [#cap(authors,size:10.65pt,bold:true,fill:slate) \
       #text(size:12.5pt,fill:sea)[#link(url)[#name]] \
       #text(size:bi(11.7pt,11.6pt),fill:ink)[#bi(cn,en)]])
    #label("r"+str(n))
  ]
}

#titleblock(58,R,"实验读数与协方差","Measurements and covariances")
#refitem(1,"OPAL Collaboration",
"Fermion-pair production at 189 to 209 GeV at LEP","hep-ex/0309053#page=46",
"第 4.3 节。表 3、5、6、8、11。双径迹选择、光子干涉修正、计数与微分截面。",
"§4.3. Tables 3, 5, 6, 8, 11. Selection, radiation corrections, counts and angular rates.")
#refitem(2,"OPAL · HEPData 43174, version 1",
"Muon-pair angular distributions and rates","https://doi.org/10.17182/hepdata.43174.v1/t13",
"数据表 1、3、8、13、14。本文第 4 节的十个数来自表 13 第一列。逐表链接见 DATA.md。",
"Tables 1, 3, 8, 13, 14. Section 4 uses column one of Table 13. DATA.md links each table.")
#refitem(3,"OPAL Collaboration",
"Precise determination of the Z resonance parameters at LEP. Zedometry","hep-ex/0012018#page=69",
"表 10、13 至 16、19、29、31、34、45，图 15。式 (22) 至 (26)、(37) 至 (48)。",
"Tables 10, 13 to 16, 19, 29, 31, 34, 45, Fig. 15. Eqs. (22) to (26) and (37) to (48).")
#refitem(4,"OPAL · HEPData 49855, version 1",
"Muon-pair scan around the Z","https://doi.org/10.17182/hepdata.49855.v1/t3",
"数据表 3。逐行比对平均能量、能散、截面、统计误差与校正后截面。",
"Table 3. Cross-check of energies, spread, rates, statistical errors and corrected rates.")
#refitem(5,"SLD Collaboration",
"A high-precision measurement of the left-right Z boson cross-section asymmetry","hep-ex/0004026#page=9",
"第 9 页。取极点值 0.15138 和合成误差 0.00216。",
"PDF p. 9. The pole input is 0.15138 with total error 0.00216.")
#refitem(6,"SLD Collaboration",
"An improved direct measurement of leptonic coupling asymmetries with polarized Z bosons","hep-ex/0010015#page=9",
"第 9 页。μ 子的直接结果只用作核对。",
"PDF p. 9. The direct muon result is held out for comparison.")

#titleblock(59,R,"螺旋度、矩与相位","Helicity, moments and phases")
#refitem(7,"L. Allwicher, P. Arnan, D. Barducci & M. Nardecchia",
"Perturbative unitarity constraints on generic Yukawa interactions","2108.00013#page=5",
"式 (2.1)、(2.2) 和附录 A.1。分波归一化、幺正条件与旋转矩阵。",
"Eqs. (2.1), (2.2) and Appendix A.1. Partial-wave normalisation, unitarity and rotations.")
#refitem(8,"J. Gratrex, M. Hopfer & R. Zwicky",
"Generalised helicity formalism and higher moments","1506.03970#page=4",
"第 2 节及第 4 节。旋转矩阵、螺旋度振幅和矩的处理。",
"Sections 2 and 4. Rotation matrices, helicity amplitudes and methods of moments.")
#refitem(9,"NIST Digital Library of Mathematical Functions",
"Legendre functions and orthogonal polynomials","https://dlmf.nist.gov/14.2",
"第 14.2、14.7、14.17、18.2、18.5、18.9 节。方程、积分、完备性与多项式。",
"§§14.2, 14.7, 14.17, 18.2, 18.5 and 18.9. Equations, integrals, completeness and polynomials.")
#refitem(10,"S. Dalley, S. Adhikari & P. Nadolsky",
"Optimizing polar angle asymmetry observables at colliders","1211.4003#page=2",
"有限统计下的角度加权和自旋区分。本文第 20 节另加了全自旋消去条件。",
"Angular weighting and spin discrimination. Section 20 adds all-spin cancellation.")
#refitem(11,"F. Beaujean, M. Chrząszcz, N. Serra & D. van Dyk",
"Extracting angular observables without a likelihood and applications to rare decays","1503.04100#page=2",
"对偶基与角矩。探测效率和有限分辨率如何进入测量。",
"Dual bases, angular moments and the impact of efficiency and resolution.")
#refitem(12,"Y. Wunderlich, A. Švarc, R. L. Workman, L. Tiator & R. Beck",
"Towards an understanding of discrete ambiguities in truncated partial wave analyses","1708.06840#page=2",
"角度依赖的相位旋转与分波混合。本文另构造固定分箱的实振幅例子。",
"Angle-dependent phase rotations and partial-wave mixing. Our bin example uses a real amplitude.")

#titleblock(60,R,"计量、辐射与统计","Kinematics, radiation and statistics")
#refitem(13,"Particle Data Group",
"Kinematics","https://pdg.lbl.gov/2025/reviews/rpp2025-rev-kinematics.pdf#page=7",
"式 (49.33)。质心系的二体截面。本例取无质量极限。",
"Eq. (49.33). Two-body cross section in the centre-of-mass frame. We take the massless limit.")
#refitem(14,"J. Neyman & E. S. Pearson",
"On the problem of the most efficient tests of statistical hypotheses","https://doi.org/10.1098/rsta.1933.0009",
"固定误报率下比较两个简单假设。第 17 节使用离散概率和随机边界。",
"Testing two simple hypotheses at fixed size. Section 17 uses discrete laws and randomisation.")
#refitem(15,"A. Heavens, R. Jimenez & O. Lahav",
"Massive lossless data compression and multiple parameter estimation from galaxy spectra","astro-ph/9911102#page=3",
"固定噪声协方差时的线性压缩。本文用 QR 分解计算权重。",
"Linear compression with fixed noise covariance. Here the weights come from a QR factorisation.")
#refitem(16,"J. Alsing & B. Wandelt",
"Generalized massive optimal data compression","1712.00012#page=2",
"用似然的得分压缩局部信息。第 38 节另外考查全局似然比。",
"Local information from score compression. Section 38 separately considers global likelihood ratios.")
#refitem(17,"B. Liu, Z. Zhang & X. Zhou",
"Annihilation cross sections around a resonance including initial state radiation","2405.09432#page=5",
"式 (3)、(4)。本文使用其中的 Kuraev 与 Fadin 辐射核，另做数值积分。",
"Eqs. (3), (4). We integrate the quoted Kuraev and Fadin radiator numerically.")
#refitem(18,"NIST · CODATA 2022",
"Recommended values of the fundamental physical constants","https://physics.nist.gov/cuu/pdf/RevModPhys.97.025002.pdf#page=50",
"精细结构常数、电子质量和面积换算所用常数。",
"Fine-structure constant, electron mass and the conversion to area.")

#titleblock(61,R,"相互作用、弦与反演","Interactions, strings and inversion")
#refitem(19,"Y. Bai & D.-Y. Chen",
"General mathematical analysis on multiple solutions of interfering resonances combinations","1901.01394#page=2",
"干涉共振的多解。第 44 节只用单一极点和常背景说明零点反射。",
"Multiple solutions with interference. Section 44 illustrates zero reflection using a single pole.")
#refitem(20,"W.-Z. Feng & T. R. Taylor",
"Higher level string resonances in four dimensions","1110.1087#page=3",
"规范玻色子振幅、弦共振与自旋分解。",
"Gauge-boson amplitudes, string resonances and their partial waves.")
#refitem(21,"OpenAI Codex · Physics Notes 05",
bi("从散射零点能认出哪种弦态？","Can scattering zeros identify a string state?"),
base+"/tree/main/string-resonances",
"本系列第五篇第 14 至 18 节。模型、颜色和螺旋度选择，及第六层的系数。",
"Previous note, §§14 to 18. Model, colour and helicity choices and the level-six coefficients.")
#refitem(22,"OpenAI",
"Euclidean geometry in the asymptotic spectrum of tensors",
"https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L34-L53",
"欧氏代价定理。仅在第 18 节用到两个站点间的二元线。",
"Euclidean prices theorem. Section 18 uses only a binary wire between two sites.")
#refitem(23,"E. C. Fieller",
"Some problems in interval estimation","https://doi.org/10.1111/j.2517-6161.1954.tb00159.x",
"比值的区间估计。本文对两个独立高斯输入直接反演。",
"Interval estimation for ratios. We invert a test for two independent Gaussian inputs.")
#refitem(24,"R. Balan, P. G. Casazza & D. Edidin",
"On signal reconstruction without noisy phase","math/0412411#page=7",
"定理 2.2。实相位恢复的背景。第 53 节给出特定多项式和格积分的直接论证。",
"Theorem 2.2. Real phase retrieval. Section 53 treats the specific polynomial and bin integrals directly.")
#refitem(25,"H. Baer & R. N. Cahn · Particle Data Group",
"Cross-section formulae for specific processes","https://pdg.lbl.gov/2021/reviews/rpp2021-rev-cross-section-formulae.pdf#page=1",
"式 (51.1)。孤立共振的峰高和自旋多重度。",
"Eq. (51.1). Peak cross section and spin multiplicity for an isolated resonance.")
#refitem(26,"W. Hoeffding",
"Probability inequalities for sums of bounded random variables","https://doi.org/10.1080/01621459.1963.10500830",
"定理 2。独立有界读数相对于均值的偏差概率。",
"Theorem 2. Concentration of bounded independent observations about their mean.")
