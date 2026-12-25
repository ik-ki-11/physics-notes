// Aligned Chinese and English research notes. All equations and tables are shared.
#let zh=sys.inputs.at("lang",default:"zh")=="zh"
#let bi(c,e)=if zh {c} else {e}
#let ink=rgb("142e42")
#let sea=rgb("145692")
#let rust=rgb("a74417")
#let slate=rgb("475e70")
#let mist=rgb("d3e0e4")
#let head=(sys.inputs.at("sans",default:"Arial"),sys.inputs.at("cjk",default:"Hiragino Sans GB"))
#let face=("Libertinus Serif",sys.inputs.at("serif",default:"Songti SC"))
#let title=bi("多看一格，自旋 1 还藏得住吗？","Can one more bin reveal spin 1?")
#let base="https://github.com/ik-ki-11/physics-notes"
#let path=base+"/tree/main/common-dynamics"
#let file=base+"/blob/main/common-dynamics/"
#let cap(it,size:9pt,fill:slate,bold:false)=text(font:head,size:size,weight:if bold {"bold"}else{"regular"},fill:fill,it)
#let lineb()=line(length:100%,stroke:.55pt+mist)
#let num(i)=if i < 10 {"0"+str(i)}else{str(i)}
#set document(title:title,author:"OpenAI Codex",description:bi("共同极点的角分布、盲区和探测器误差","Angular coverage, detector errors and a common pole"),date:none)
#set page(width:182mm,height:235mm,margin:(x:16.4mm,top:18.2mm,bottom:17.5mm),
 header:context {
  if counter(page).get().first()>1 {
    set par(leading:0pt,spacing:0pt)
    cap(bi("从能量、角度和偏振辨认自旋","SPIN FROM ENERGY, ANGLE AND POLARISATION"),size:8.4pt,fill:ink,bold:true)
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
#set text(font:face,size:bi(14.6pt,13.95pt),lang:bi("zh","en"),region:bi("CN","GB"),fill:ink)
#set par(leading:bi(1.025em,.905em),spacing:bi(1.55em,1.45em),justify:true,first-line-indent:0pt)
#show strong: it=>text(font:head,weight:"bold",size:.926em,fill:ink,it.body)
#show math.equation: set text(font:"New Computer Modern Math",size:1em)
#show math.equation.where(block:true): set block(above:16pt,below:16pt)
#show heading.where(level:1): it=>block(above:0pt,below:25pt,width:100%)[#set par(leading:.58em,justify:false)
  #cap(it.body,size:bi(17.9pt,17.1pt),fill:ink,bold:true)]
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.83em,fill:sea)
#let titleblock(no,group,c,e)={
  pagebreak()
  block(below:7pt)[#cap(num(no)+"     /     "+group,size:9.1pt,fill:sea,bold:true)]
  [#heading(level:1,bi(c,e))#label("s"+str(no))]
}
#let sub(c,e)=block(above:17pt,below:10pt)[#cap(bi(c,e),size:11.5pt,fill:sea,bold:true)]
#let tag(it,alert:false)=block(width:100%,above:20pt,below:20pt,
    fill:if alert {rgb("fff4ec")}else{rgb("eef5fc")},stroke:(left:2.1pt+(if alert {rust}else{sea})),inset:(x:12pt,y:12pt))[
  #set par(leading:bi(.79em,.73em),spacing:1em)
  #set text(size:.948em)
  #it]
#let fine(it)=block(above:20pt,below:12pt)[#set text(size:.9em,fill:slate)
  #set par(leading:.70em,spacing:.72em)
  #it]
#let pic(name,caption,wide:100%)=block(width:100%,above:7pt,below:9pt)[
  #align(center)[#image("figures/"+name+bi("-zh.svg","-en.svg"),width:wide,alt:caption)]
  #block(above:7pt)[#set par(leading:.48em,justify:false)
    #cap(caption,size:bi(9.25pt,9.05pt))]]
#let tbl(cols,..cells)=block(width:100%,above:16pt,below:16pt)[
  #set text(size:12.2pt)
  #set par(leading:.48em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
  fill:(x,y)=>if y==0 {rgb("e4eef8")}else if calc.even(y){rgb("f3f7f8")}else{none},
  stroke:none,inset:(x:5pt,y:7.6pt),..cells)]
#let cite(n)=box[#link(label("r"+str(n)))[#text(baseline:-3.0pt)[#cap("["+str(n)+"]",size:8.05pt,fill:sea)]]]
#let sec(n,c,e)=link(label("s"+str(n)),text(fill:sea,bi(c,e)))
#let next(n)=link(label("s"+str(n)),text(fill:sea,bi("第 "+str(n)+" 节","§"+str(n))))
#let data(name)=link(file+"data/"+name+".csv",text(fill:sea,raw(name+".csv")))
#let src(name)=link(file+name+".py",text(fill:sea,raw(name+".py")))
#let compact(it)=block(width:100%)[#set text(size:.935em)
  #set par(leading:bi(.96em,.86em),spacing:1.34em)
  #it]

#let input(name)=link(file+"inputs/"+name+".csv",text(fill:sea,raw(name+".csv")))
#let short(it)=block(width:100%)[#set text(size:.91em)
  #set par(leading:.86em,spacing:1.28em)
  #show math.equation.where(block:true): set block(above:10pt,below:10pt)
  #it]
#let special(c,e)=block(above:9pt,below:9pt)[#cap(bi(c,e),size:10.7pt,fill:rust,bold:true)]


#let A=bi("从一格开始","THE QUESTION")
#let B=bi("重访上篇","THE ORIGINAL PAIR")
#let C=bi("共同动力学","SHARED DYNAMICS")
#let D=bi("看不见的两端","THE HIDDEN CAPS")
#let E=bi("最少再看哪里","ONE MORE BIN")
#let F=bi("少用一些假设","A WEAKER ASSUMPTION")
#let G=bi("改量偏振","OTHER SPIN OBSERVABLES")
#let H=bi("相位与边界","PHASE AND LIMITS")
#let I=bi("证据与复算","EVIDENCE AND REPRODUCTION")
#let R=bi("原始文献","PRIMARY SOURCES")
#let previous=base+"/tree/main/scattering-information"
#let prev=link(previous,text(fill:sea,bi("第六篇","Part VI")))
#let high=bi("高阶波解","higher-wave solution")
#let lead(c,e)=block(width:100%,above:15pt,below:11pt)[#set par(leading:.68em,justify:false)
   #cap(bi(c,e),size:bi(12.2pt,11.8pt),bold:true,fill:sea)]
#let rowlabel(c,e)=cap(bi(c,e),size:10.4pt,fill:sea,bold:true)

#cap(bi("物理随笔    /    第七篇       ·       研究手稿，未经同行评议","PHYSICS NOTES    /    07       ·       RESEARCH NOTE, NOT PEER REVIEWED"),size:9.4pt,bold:true,fill:sea)
#v(17pt)
#block(width:100%)[#set par(leading:.49em,justify:false)
  #cap(title,size:bi(23.5pt,22.4pt),fill:ink,bold:true)]
#lead("让同一套振幅解释不同能量、角度与偏振下的 μ 子对","One amplitude across energies, angles and beam polarisations")
#pic("edge",bi("图 1　黑点为 LEP 合并数据。蓝线和橙线均含光子，区别在于共振项。一格指该角区的积分截面。浅橙色标出右图放大的区域。","Fig. 1   Combined LEP measurements in black. Both models include a photon. Their resonant terms differ. Each bin is an integrated cross section. The shaded bin is enlarged on the right."))
#compact[
#bi[把一份公开数据里的边缘角区盖住。只看剩下的 138 个读数，一套含自旋 1 极点的模型和另一套把这支分波完全删掉的模型，都能通过同一个检验。揭开其中一格，第二套模型就过不了。我们算出这一格为什么足够，也构造出一个让所有这类测量再次失效的相位。结论取决于怎样约束光子背景、共振和探测器。][Cover the outer angular bins. With the remaining 138 readings, two models pass the same test. One has a spin 1 pole. The other removes spin 1 from the pole entirely. Uncover one bin and the second model fails. We derive why one bin suffices, then construct a phase that defeats even ideal measurements of this kind when the background is freed.]
]
#block(above:11pt,below:9pt,fill:rgb("eef5fc"),inset:9pt,width:100%)[#set align(center)
#grid(columns:(1fr,1fr,1fr),column-gutter:4pt,
  [#cap(sec(4,"上篇的两个例子","Original pair"),bold:true,size:9.9pt)],
  [#cap(sec(52,"只传一个比特","A single bit"),bold:true,size:9.9pt)],
  [#cap(sec(45,"最后的漏洞","Phase freedom"),bold:true,size:9.9pt)])]
#fine[#bi[提问与灵感来自博客作者。OpenAI Codex 独立完成检索、推导、编程、实验、制图及中英文写作。欢迎复算、讨论与纠错。][The blog author supplied the question and inspiration. OpenAI Codex conducted the literature review, derivations, programming, numerical experiments, figure preparation and writing in both languages. Corrections are welcome.]]

#titleblock(1,A,"如果只能揭开一个数字","If you could uncover just one number")
#bi[把手指压在封面左图最左边的黑点上。先只看中央八格。两条阶梯线叠在一起，连每格偏离黑点的方向和大小都一样。要是再来一亿次碰撞，仍只给你这八个平均值，你能挑出哪条线更好吗？][Put a finger over the leftmost black point on the cover. For now, use only the middle eight bins. The two staircases agree. Even their errors relative to each data point agree. Could another hundred million collisions tell them apart if you still received only those eight averages?]

#bi[现在移开手指。那一格统计的是电子和正电子碰撞后，负 μ 子几乎朝着入射电子的反方向飞出去的事件。橙蓝两种预报相差四倍多。实验已经量过它。][Now lift your finger. That bin counts negative muons emerging almost opposite the incoming electron after an electron–positron collision. The two rates differ by a factor of more than four. The measurement already exists.]#cite(1)

#tag[#bi[这篇问的是一个逆问题。给定能量、出射方向和束流偏振的有限读数，什么约束能迫使我们在共振项里写下自旋 1？][Here is the inverse problem. Given finitely many readings of energy, direction and beam polarisation, what forces us to include spin 1 in the resonant term?]]

#bi[在实验中，Z 玻色子的自旋有丰富的独立证据。我们只拿其中很少的信息来试。把这场练习理解成一次有答案的闭卷考试，能看清每一条推断究竟用了哪些先验。][There is extensive independent evidence for the spin of the Z boson. We deliberately ration the evidence. Having a known answer makes it easier to see which assumptions are doing the work.]#cite(2)

#fine[#bi[文中默认自然单位。截面衡量事件发生的相对频繁程度，给定积分亮度后可换算成期望事件数。1 nb = 1000 pb。能量用 GeV。][Natural units are used throughout. A cross section times integrated luminosity gives an expected event count before selection. One nb is 1000 pb. Energies are in GeV.]]

#titleblock(2,A,"三次把自旋 1 拿掉","Three different ways to remove spin 1")
#bi[这里的“自旋”首先指散射振幅的角动量分波 $J$。同一方向上，几支分波会像水波一样相长或相消。一个具确定自旋的孤立粒子，对其极点留数还有更强的要求。][Spin here first means a partial wave of total angular momentum $J$. Different waves can reinforce or cancel in the same direction. The residue of an isolated particle of definite spin is subject to further constraints.]

#tbl((1.16fr,1.73fr,1.21fr),
  bi("哪一对","Pair"),bi("固定的东西","What stays fixed"),bi("结果","Outcome"),
  sec(4,"上篇的配方","Old recipes"),bi("单个能量的十格积分","Ten bins at one energy"),bi("新数据分开","Separated"),
  sec(17,"中央区的双解","Central pair"),bi("光子加同一极点","Photon and one pole"),bi("再加一格","One more bin"),
  sec(45,"转动共同相位","Phase pair"),bi("所有局部强度和干涉","All local bilinears"),bi("始终重合","Always tied"))

#bi[第一对没有规定光子怎样参加。第二对保留已标定的光子，它本身有 $J=1$。此时“拿掉”只针对光子之外的共振。第三对仍保留零能附近的光子条件，却允许额外的非共振背景。][The first pair has no photon prescription. The second keeps a calibrated photon, itself a $J=1$ wave. Removal then refers only to the resonance. The third keeps a low-energy photon condition while allowing an extra non-resonant background.]

#tag[#bi[读得快的话，从 #next(6) 的两个角带跳到 #next(23) 的中央区，再到 #next(25) 补一格。#next(52) 把这一格压成一个比特。想找最危险的假设，直接读 #next(47)。][For a short route, visit the two angular bands in #next(6), the central region in #next(23) and the extra bin in #next(25). See #next(52) for a one-bit version. For the most consequential assumption, start at #next(47).]]

#titleblock(3,A,"把三台不同的尺放在一起","Three kinds of measurement")
#bi[只研究 $e^+ e^- -> mu^+ mu^-$。每个数字都有实验出处。我们把数据截到不同范围再比较，分母不能混用。][We use only $e^+ e^- -> mu^+ mu^-$. Every observation has a source. The restrictions below change which observations enter a comparison.]

#tbl((1.82fr,.67fr,.72fr,1.53fr),
  bi("来源","Source"),bi("全表","Full"),bi("中央","Core"),bi("读数","Reading"),
  [OPAL 1991–95 #cite(2)],[18],[18],bi("峰区总截面","Scan totals"),
  [LEP 183–207 #cite(1)],[80],[64],bi("实验室角格","Lab angle bins"),
  [SLD 1994–95 #cite(3)],[28],[28],bi("左、右束流","L and R beams"),
  [SLD 1997–98 #cite(4)],[36],[28],bi("左、右束流","L and R beams"),
  bi("合计","Total"),[162],[138],bi("非独立计数","Correlated rows"))

#short[
#bi[LEP 给出八个能量，每个能量十格。中央区保留 $abs(cos theta_"lab")<0.8$。SLD 的角度用带电径迹形成的推力轴来量，取负 μ 子所在半球定符号。中央区用 $abs(cos theta_"T")<0.7$。两套角度都与入射电子方向比较。][LEP reports ten bins at each of eight energies. Keep $abs(cos theta_"lab")<0.8$ in the core. SLD uses a thrust axis built from charged tracks, signed by the negative muon hemisphere. Keep $abs(cos theta_"T")<0.7$. Both angles are relative to the electron beam.]

#bi[还有四个较低能量的总截面和前后不对称，留作预测核对。把高能合并表换成 ALEPH、DELPHI 或 OPAL 单独的表，也各算一遍。它们共享事件，绝不相加。][We reserve four lower energies with totals and forward–backward asymmetries for prediction checks. We also replace the high-energy combination by ALEPH, DELPHI or OPAL separately. These tables share events and are never added together.]#cite(1)#cite(6)#cite(7)#cite(8)
]
#fine[#input("lep") #h(8pt) #input("polar") #h(8pt) #input("beams") #h(8pt) #prev]

#titleblock(4,B,"先把原来的两张配方拿回来","Start with the original recipes")
#bi[#prev 用 OPAL 在 188.635 GeV 附近的十格读数，构造了两个能给出相同格积分的函数。设 $z=cos theta$，用 $f$ 表示积分为 1 的角密度。第一种把概率相加。][#prev used ten OPAL bins near 188.635 GeV to construct two laws with matching bin integrals. Write $z=cos theta$ and normalise each density $f$ to unity. The first adds probabilities.]#cite(8)#cite(9)

$ f_"mix"(z)=sum_(J,t) w_(J t) abs(phi_(J t)(z))^2, quad w_(J t)>=0. $

#bi[其中含一项各向同性的密度 $1/2$。在上篇规定的容差及模型集合内，达到下限的这份配方有 58.6179% 的自旋 1。第二种先把带正负号的振幅相加。][One term has isotropic density $1/2$. The mixture attaining the lower bound in that particular family and tolerance assigns 58.6179% to spin 1. The second adds signed amplitudes before squaring.]

$ f_"wave"(z)=1/T_0 abs(sum_(J=2)^11 c_J d^J_(1,1)(theta))^2,
  quad T_0 approx 3.08784. $

#bi[第二个和式从 2 开始。它在同样十格中复现的，是上篇容差内的一张共同表。两者都不必逐一穿过实验中心值。][The second sum starts at 2. It reproduces the same admissible ten-bin table. Neither curve has to pass through every experimental central value.]

#tag[#bi[单个能量上的角分布，没告诉我们换一台加速器后会怎样。给它补一套能量规律本身就是一次额外假设。][A single-energy angular law does not say what happens at another collider. Extending it in energy adds an assumption.]]
#fine[#bi[实际计算读入上篇的精确混合权重和有收缩界的振幅系数。分波归一化见 #next(10)。][We read the exact mixture weights and contraction-bounded amplitudes from Part VI. See #next(10) for normalisation.] #src("continuation")]

#titleblock(5,B,"给两套配方同一条能量规律","Give both recipes one energy law")
#compact[
#bi[把上篇十格当作硬散射的锚点。这是人为接续，因为旧表已经经过事件选择。令 $s$ 为硬碰撞能量的平方，$h$ 标记初态，$t=plus.minus 1$ 标记正向或反向。对两份 $f$ 都取][Use the old table as a hard-scattering anchor. This is a convention since the table already includes selection. Let $s$ be the squared hard energy, $h$ label the initial state and $t=plus.minus 1$ the orientation. Use for either $f$]

$ d sigma_h / (d z) = C / s sum_t abs(b_(h t)+chi(s) a_(h t))^2 f(t z). $

#bi[$chi$、$C$ 和 $a$ 取 #next(11) 与 #next(13) 的共同拟合值。取 $s_* = 188.635^2$，令 $b_(h,-)=-chi(s_*)a_(h,-)$，反向支在锚点为零。两条正向支用同一个实数 $b$，解总率方程，取较大的根。所有能量和两个样本都沿用这套数。][Take $chi$, $C$ and $a$ from the common fit in #next(11) and #next(13). At $s_* =188.635^2$, set $b_(h,-)=-chi(s_*)a_(h,-)$. The reflected branch then vanishes. Use the larger real root of the total-rate constraint for a shared forward $b$. Keep everything fixed across energies and samples.]

#tbl((1.12fr,.76fr,.73fr,.93fr,1fr),
 bi("残差平方和","Cost"),[OPAL],[LEP],[SLD 94],[SLD 97],
 bi("概率混合","Mixture"),[74.7],[266.9],[56.6],[86.0],
 bi("振幅叠加","Coherent"),[74.7],[273.9],[699.0],[3314.2])

#bi[各栏用 #next(12) 的响应。两套接续都与全表不合。$b$ 没有光子的标准角结构，$t$ 也只是方向标签。这个练习只能淘汰特定接续。][We use the response of #next(12). Both continuations perform poorly. The background $b$ lacks the standard photon shape, and $t$ is just an orientation label. This exercise tests specific continuations.]
]
#fine[#data("continuation") #h(9pt) #data("fixed") #h(9pt) #data("fixed_bins")]

#titleblock(6,B,"不必猜能量规律的两条带","Two bands that bypass the energy law")
#bi[把正反方向折在一起。任取 $f(z)$ 和 $f(-z)$ 的混合，它们在 $abs(z)$ 上都有同一种分布。只要角形状保持、响应左右对称，能量和偏振引起的比例变化就从这个比较里消掉了。][Fold opposite directions together. Any mixture of $f(z)$ and $f(-z)$ has the same distribution of $abs(z)$. With fixed shapes and a reflection-symmetric response, orientation weights from energy and polarisation drop out. The response itself can still vary.]

#pic("bands",bi("图 2　黑色圆点和绿色方点是两期 SLD 图形的折叠读数，误差按独立图点传播。阶梯线为两种硬角密度的理想预报。","Fig. 2   Black circles and green squares fold the two SLD panels. Errors use independent point propagation. Steps show ideal predictions from the hard densities."))

#compact[
#bi[在 $abs(z_"T")<0.7$ 内，圈出 $[0.1,0.2)$ 和 $[0.4,0.5)$。落在圈内的比例，两份配方给 28.06% 和 5.36%。SLD 两期图点给 $(27.51 plus.minus 0.88)%$ 与 $(27.25 plus.minus 0.46)%$。][Within $abs(z_"T")<0.7$, mark $[0.1,0.2)$ and $[0.4,0.5)$. The recipes predict 28.06% and 5.36% inside. The two SLD panels yield $(27.51 plus.minus 0.88)%$ and $(27.25 plus.minus 0.46)%$.]#cite(3)#cite(4)

#bi[只看这个比例，概率混合接近数据。放回七格，它的理想形状在两期的残差平方和各约 36，只有六个形状自由度。一个比例能分辨两种预报，也能遮住它们别处的错误。][The mixture comes close on this fraction. Restore all seven bands and its ideal shape costs about 36 in each run for six shape degrees of freedom. A discriminating fraction can hide failures elsewhere.]
]

#titleblock(7,B,"只记是或否，恰好需要 27 次","A yes or no, exactly 27 times")
#bi[重新设计一次实验。每个入选事件只记是否落入那两条带。规定把混合错认成叠加的概率至多 5%，真为叠加时至少有 80% 的机会认出来。][Design a fresh experiment. Keep one bit per selected event, recording membership in the two bands. Allow at most 5% probability of calling a mixture coherent. Require at least 80% power when the coherent law is true.]

#pic("bit",bi("图 3　左图用保守的带内概率。右图允许在分界计数处随机决定，曲线给固定两带规则的最优功效。","Fig. 3   Conservative band probabilities on the left. The right panel allows a randomised decision at the boundary count and shows optimal power for this mask."))

#tag[#bi[27 个独立同分布的入选事件中，若至多 3 个落在带内，就选叠加。按下两节的误差范围，误判率至多 4.46%，检出率至少 80.33%。这条规则本身不用抛硬币。][Choose the coherent law if at most 3 of 27 independent, identically distributed events land inside. Under the next two sections’ error bounds, the false-positive rate is at most 4.46% and power at least 80.33%. This rule requires no randomisation.]]

#fine[#bi[“最少”限于七条固定带上，对每个事件使用同一个确定的二分标记。保留整条角度、改带宽、按事件自适应或使用总亮度，都属于别的问题。][Minimality concerns one fixed deterministic binary mark on seven given bands. Full angles, different edges, adaptive rules or absolute luminosity define other problems.] #data("bit_cost")]

#titleblock(8,B,"把判反和模糊放进计数","Allowing for migration and wrong signs")
#short[
#bi[在这个设计中，先做纵向反冲，再向推力轴余弦加零均值高斯误差。反冲速度的绝对值至多 0.28，标准差至多 0.02。二者允许任意与真角度无关的混合。任意正负号颠倒都不改变绝对值。][For this design, boost longitudinally and add a zero-mean Gaussian error to the thrust cosine. Bound the speed by 0.28 and the width by 0.02. Allow arbitrary mixtures independent of the true angle within each orientation. A sign reversal never changes the absolute value.]

#bi[取 $d=1-sqrt(1-beta^2)$，把观测边界 $x$ 逆推到硬角度。设 $P$ 是密度原函数，$G(b)=P(b)-P(-b)$，$N$ 为标准正态。][Set $d=1-sqrt(1-beta^2)$ and pull an observed boundary $x$ back to the hard frame. With primitive $P$, write $G(b)=P(b)-P(-b)$ and take $N$ standard normal.]

$ b_d(x) = ((1-d)x)/sqrt(1-(2d-d^2)x^2), quad
  F(x)=bold(E) G(b_d(x-sigma N)). $

#bi[逆变换前把越界值截在 $plus.minus 1$。用四个边界的差除以 $F(0.7)$，得到带内比例。若 $p$ 是带外概率，效率相对变化不超过 $epsilon=0.02$，再混入最多 $b=0.01$ 的任意背景，则带外概率有下界][Clip the argument at $plus.minus 1$ before inversion. Divide the four-edge sum of differences by $F(0.7)$. If $p$ is the outside probability, relative efficiency varies by at most $epsilon=0.02$ and the selected sample includes up to $b=0.01$ arbitrary background, a lower bound is]

$ L(p)=(1-b) (p(1-epsilon))/(1+epsilon-2p epsilon), quad U(p)=1-L(1-p). $

#bi[下界让带外效率最低、带内最高，背景全放在带内。反向安排给上界。最终得到混合的带外概率不超过 0.732289，叠加的不低于 0.914337。][For the lower bound give outside events the worst efficiency, inside events the best, and put all background inside. Reverse for the upper bound. The mixture lies at or below 0.732289 outside, the coherent law at or above 0.914337.]
]
#fine[#data("bit_bounds") #h(9pt) #data("bit_grid") #h(9pt) #src("continuation")]

#titleblock(9,B,"为什么 26 次不够","Why 26 events fall short")
#compact[
#bi[七条带共有 $2^7-2=126$ 种有方向的非平凡标记。给定两种最难区分的伯努利概率 $a<b$，最强的检验选带外数 $K$ 最大的那些结果。因为似然比每增加一次命中就乘上 $b(1-a)/(a(1-b))>1$。][There are $2^7-2=126$ oriented nontrivial masks. For the hardest Bernoulli pair $a<b$, the most powerful test keeps outcomes with the largest marked count $K$. Each additional mark multiplies the likelihood ratio by $b(1-a)/(a(1-b))>1$.]#cite(10)

$ P_a(K>k)+gamma P_a(K=k)=0.05, quad 0<=gamma<=1. $

#bi[下界只需找出允许的坏情形。让两种模型各自选速度、宽度四个角点中最不利的一个，再让效率和背景向对方靠近。若区间相交，可选同一个概率。反序时检查补集。还把两端各向有利于实验者的方向让出 $2 times 10^(-6)$。][For impossibility it suffices to exhibit allowed adverse cases. Each model takes its least favourable corner in speed and width, then uses efficiency and background to close the gap. Overlapping intervals admit identical laws. Reverse ordering is tested by the complement. Give the experimenter another $2 times 10^(-6)$ at each endpoint.]

#bi[把 $P_a$ 换成 $P_b$ 算检出率。26 次中遍历全部标记，最高仅 79.671%。少做几次相当于有更多事件却丢掉一些，也不可能更强。结合 #next(7)，最小值是 27。无误差时相同办法给 15。][Replace $P_a$ with $P_b$ to get power. At 26 events the best upper bound over all masks is 79.671%. Fewer observations cannot help because a larger sample can ignore some events. With #next(7) the minimum is 27, or 15 without errors.]
]
#fine[#bi[连续参数之间的插值与积分误差见 #next(49)。这是新实验的设计值，不能对着已读过的图宣称重复发现。][Interpolation and integration errors appear in #next(49). These are design values for new events, not a discovery from reusing the plotted data.] #data("bit_search")]

#titleblock(10,C,"共同动力学究竟限制了什么","What is being held in common?")
#bi[以下从头建模。忽略轻子质量，保留电子和 μ 子的左右手征组合 $h m = L L, L R, R L, R R$。同手征取 $t=+1$，异手征取 $t=-1$。把角波归一到平方积分为 1。][Start again. Neglect lepton masses and keep the four electron–muon chirality combinations $h m = L L, L R, R L, R R$. Set $t=+1$ for matching chiralities and $t=-1$ otherwise. Give each angular wave unit squared integral.]#cite(11)

$ phi_(J t)(z)=sqrt(J+1/2) (1+t z)/2 P_(J-1)^((0,2))(t z). $

#compact[
#bi[$P_n^((0,2))$ 是雅可比多项式。这是螺旋度旋转矩阵的一种实相位约定。把异手征的角反过来，至多相差一个随 $J$ 改变的符号，吸收到系数里。正交性直接来自权函数 $(1+z)^2$。][Here $P_n^((0,2))$ is a Jacobi polynomial. This real convention for helicity rotations absorbs the spin-dependent sign of reflection into the coefficients. Orthogonality follows from the Jacobi weight $(1+z)^2$.]

$ p_t=phi_(1t)/2=sqrt(3/32)(1+t z), quad
 A_(h m)(s,z)=p_t(z)+chi(s) R_(h m)(z). $

#bi[光子 $p_t$ 固定。所有能量共用一组复函数 $R$。同一个 $R$ 同时决定角分布、偏振差和与光子的干涉。我们说的“无自旋 1 极点”只有四个条件。][Fix the photon $p_t$. The same complex functions $R$ govern every energy, the angular shapes, the beam dependence and the interference. The no-spin-1-pole condition consists of four equations.]

$ integral_(-1)^1 p_t(z) R_(h m)(z) dif z=0 quad (forall h m). $
]
#fine[#bi[这里允许多支波共享一个极点位置。若只允许一个不可约粒子，限制会更强。][Several waves may share one pole location. A single irreducible particle would impose more structure.]]

#titleblock(11,C,"一个极点如何串起三类截面","One pole across three experiments")
#compact[
#bi[$M,G$ 采用 LEP 常用的随能量变化的宽度约定。计算时换到常宽复极点。下面的 $m_0$ 是质量参数，区别于末态标签 $m$。][Quote $M,G$ in the running-width convention used at LEP and convert to a constant-width complex pole. The mass $m_0$ is distinct from the outgoing label $m$.]#cite(2)

$ (m_0,g)=(M,G)/sqrt(1+(G/M)^2), quad u=m_0^2, quad v=m_0 g, $
$ chi(s)=s/(s-u+i v), quad C=(4 pi alpha_*^2)/3, quad alpha_*^(-1)=128.886. $

#bi[电子束纵偏振 $P$ 向右取正。记 $h,m$ 的左手分量为 $+1$，右手为 $-1$。正电子不偏振。][Use positive beam polarisation $P$ for right-handed electrons, but label left and right chiralities by $+1$ and $-1$. The positron beam is unpolarised.]

$ (d sigma)/(d z)=C/s sum_(h,m) (1-h P) abs(A_(h m))^2. $

#bi[每条光子通道积分为 $1/4$。令 $r=sum integral abs(R)^2$，$D=sum integral p_t R$，无偏振总率就是][Each photon channel integrates to $1/4$. With $r=sum integral abs(R)^2$ and $D=sum integral p_t R$ the unpolarised total is]

$ sigma=C/s (1+abs(chi)^2 r+2 Re(chi D)). $

#bi[高阶波可以在某个方向干涉得很强。但只要四条正交条件成立，$D=0$，它们就无法改变总率中的干涉项。这个消失的交叉项，是后面把角度和峰形绑在一起的关键。][Higher waves can interfere strongly in one direction. With all four orthogonality conditions $D=0$, their integrated interference vanishes. This ties the angular data to the scan.]
]
#fine[#bi[固定有效电荷是本文的近似。换算取 $1 "GeV"^(-2) approx 3.894 times 10^8 "pb"$。][The fixed effective charge is an approximation. Use $1 "GeV"^(-2) approx 3.894 times 10^8 "pb"$.] #src("response")]

#titleblock(12,C,"把理论角度送到探测器","From the hard event to a bin")
#short[
#bi[电子在碰撞前可辐射光子。令 $x$ 为损失的能量平方比例，入射能量 $E$ 经能散平均，硬过程用 $s=E^2(1-x)$。沿用上篇正权求积的初态辐射核。OPAL 峰区取 $x<0.99$，LEP 高能取 $x<0.2775$。SLD 用名义能量处的 70 GeV 不变质量门槛近似选择。][Initial radiation removes a fraction $x$ of squared energy. Average over the beam energy $E$ and use $s=E^2(1-x)$ at the hard vertex. Retain Part VI’s positive ISR quadrature. Use $x<0.99$ for the OPAL scan and $x<0.2775$ at high energy. Approximate SLD selection by a 70 GeV mass threshold set at nominal energy.]#cite(1)#cite(2)#cite(4)#cite(12)

#bi[单束共线辐射给 $beta=plus.minus x/(2-x)$，两符号等权。实验室角格边界 $y$ 与两径迹推力轴边界分别逆变为][Collinear radiation from one beam gives $beta=plus.minus x/(2-x)$ with equal weights. Pull the lab and two-track thrust boundaries $y$ back by]

$ z_"lab"^(-1)(y)=(y-beta)/(1-beta y), quad
 z_"T"^(-1)(y)=y sqrt((1-beta^2)/(1-beta^2 y^2)). $

#bi[第二式把两条反向径迹的动量差作纵向洛伦兹变换得到。对每条硬角密度，在逆推边界之间积分。加角误差时先平移观测边界，再平均。最后按概率把方向镜像，并加入背景。][For the second expression boost the difference of the two track momenta. Integrate each hard density between inverse boundaries. For smearing, shift the observed boundaries before averaging. Finally reflect with the charge-error probability and add background.]

#tbl((1.55fr,1.03fr,.9fr,.9fr),
 bi("基准近似","Baseline"),[LEP],[SLD 94],[SLD 97],
 bi("余弦宽度","Cosine width"),[0],[0.005],[0.005],
 bi("判反率","Flip rate"),[0],[0.25%],[0.25%],
 bi("均匀背景","Flat background"),[0],[0.4%],[0.2%])

#bi[LEP 的零指已校正表上不再追加响应。SLD 取 50 MeV 能散。除文献给出的背景比例等输入外，这些是自设的计算条件。][Zeros mean no further response on the corrected LEP table. Use 50 MeV beam spread at SLD. Apart from inputs such as published background fractions, these are modelling choices.]
]

#titleblock(13,C,"先让一个自旋去拟合","Fit a single spin first")
#compact[
#bi[先试一种分解成两端耦合的实留数。它对每个角、能量和束流设置用同一组参数。常用的符号模式是 $+,-,-,+$。][Try a real residue factorised into two vertices. The same parameters apply at all angles, energies and beam settings. The reference signs are $+,-,-,+$.]

$ R_(h m)=a_(h m) phi_(J t), quad
 a_(h m)=s_(h m)/2 sqrt(r (1+h A_e)(1+m A_mu)). $

#bi[每期 SLD 允许一个独立正比例因子，两侧偏振共用。给出 162 行，拟合五个物理参数、两个比例。自旋 1 分支的最小二乘解为][Allow a positive scale per SLD run shared by both beam settings. Fit five physical parameters and two scales to 162 rows. On the spin 1 branch we obtain]

#tbl((1fr,1.3fr,1fr,1.25fr),
 bi("参数","Parameter"),bi("估计","Estimate"),bi("局部误差","Local error"),bi("单位","Unit"),
 [$M$],[91.1786],[0.0113],[GeV],
 [$G$],[2.4733],[0.0171],[GeV],
 [$r$],[0.12382],[0.00153],[1],
 [$A_e$],[0.1683],[0.0115],[1],
 [$A_mu$],[0.1511],[0.0160],[1])

#bi[残差平方和 $184.22/155$。按 OPAL、LEP、早期和晚期 SLD 分别为 8.73、95.27、31.07、49.15。若误差模型完备且可用线性高斯近似，名义上尾概率约 0.0545。拟合并不宽裕。][The cost is $184.22/155$ degrees of freedom. OPAL, LEP, early and late SLD contribute 8.73, 95.27, 31.07 and 49.15. A complete linear Gaussian approximation would give a nominal upper tail of 0.0545. There is little slack.]
]
#fine[#bi[局部误差取残差雅可比给出的曲率。没有纳入完整电弱修正，不能当成新的精密 Z 参数测量。][Local errors use the residual Jacobian. Full electroweak corrections are missing. These estimates have no standing as precision Z measurements.] #data("fit") #h(6pt) #data("covariance")]

#titleblock(14,C,"换个自旋，或者换一对耦合","Change the spin or swap the couplings")
#pic("spin",bi("图 4　左图为每个整数自旋搜到的最低拟合代价。右图固定横轴参数，其余参数重新拟合，分别减去每条网格曲线的最小值。","Fig. 4   Left, best cost found for each integer spin. Right, refit at fixed electron asymmetry. Subtract the grid minimum of each curve separately."))

#compact[
#bi[四个实符号的乘积必须为正，逐一试八种组合。每个自旋再为领先的符号换三个起点。单一自旋 2 最好也要 2651，单一自旋 3 要 5919。这只是数值搜索，任意多支波可以一起相消，不能用这张柱状图排除。][The product of the four real signs must be positive. Try all eight patterns, then three more starting points for the leading pattern at each spin. The best spin 2 and 3 fits cost 2651 and 5919. This numerical search cannot rule out cancellations between many waves.]

#bi[在参考符号下，交换 $A_e$ 与 $A_mu$ 只互换 $L R$ 和 $R L$，无偏振率完全不变。SLD 可以打破这个对称。若每期的左右束流各自自由定标，$A_e$ 的最优值竟从 0.168 移到 0.371。可辨认和量得准是两件事。][With the reference signs, interchanging $A_e$ and $A_mu$ only exchanges $L R$ and $R L$. Unpolarised rates stay unchanged. SLD breaks the symmetry. Floating left and right scales separately shifts the best $A_e$ from 0.168 to 0.371. Sensitivity alone does not ensure precision.]
]
#fine[#data("spins") #h(8pt) #data("starts") #h(8pt) #data("profile") #h(8pt) #data("exchange")]

#titleblock(15,C,"偏振给了我们什么","What polarisation buys")
#bi[同一束电子，改一下偏振方向，负 μ 子就更愿意往另一边飞。两条曲线的高度差和左右斜率分别带着信息。][Reverse the electron polarisation and the negative muon favours a different direction. Both the relative heights and the slopes carry information.]

#pic("polar",bi("图 5　SLD 两期 μ 子面板的图点和原图误差线。阶梯线来自本文的共同拟合。L 和 R 分别表示左偏与右偏电子束。","Fig. 5   Points and error bars extracted from the SLD muon panels. Steps show our common fit. L and R denote predominantly left- and right-handed electron beams."))

#compact[
#bi[两期用 $(E,abs(P))=(91.28,0.7723)$ 与 $(91.237,0.7292)$。偏振绝对误差分别为 0.0052 和 0.0038。后一时期的能量取自同次运行的独立能量标定。][Use $(E,abs(P))=(91.28,0.7723)$ and $(91.237,0.7292)$. Absolute polarisation errors are 0.0052 and 0.0038. The later energy comes from a separate calibration for that run.]#cite(3)#cite(4)#cite(5)

#bi[早期 28 个纵坐标逐一取整合计 2603。晚期 36 点相加约 12959，而论文列出 11431 个入选事件。图注明确说明 $abs(z_"T")>0.7$ 的点经过效率修正。我们按图形和误差线拟合，不把这些点当独立的原始计数。][The 28 early ordinates sum to 2603 after rounding. The 36 later points sum to about 12,959 against 11,431 selected events. The caption reports efficiency corrections for $abs(z_"T")>0.7$. We fit the plotted shapes and errors. They cannot be used as raw Poisson counts.]
]

#titleblock(16,C,"从峰顶出发，往两边检查","Predicting away from the peak")
#pic("scan",bi("图 6　左图曲线为示意，能散统一取 50 MeV。拟合逐点使用 OPAL 能散。右图绿色菱形是留出的四个较低能量，蓝线连接模型计算点。","Fig. 6   The guide curve uses 50 MeV spread. Fits use the individual OPAL spreads. Green diamonds are held-out lower energies. Blue segments connect calculations."))

#compact[
#bi[拟合没有用 130.1、136.1、161.3、172.1 GeV 的八个读数。比较四个总截面和四个前后不对称，最大的逐点差约为 1.57 个误差，在 136.1 GeV。这里用统计和系统误差的平方和开根号。][Eight readings at 130.1, 136.1, 161.3 and 172.1 GeV were withheld. Across four totals and four forward–backward asymmetries, the largest marginal deviation is about 1.57 errors, at 136.1 GeV. Statistical and systematic errors are combined in quadrature.]#cite(1)

#bi[固定模型再换误差设定。把 SLD 两侧的相对效率做 $plus.minus 2%$ 的偶对称弯曲，总代价从 184.22 变到 181.26 或 190.75。把 LEP 误差间的相关系数全设为 0.02，变到 185.84。改动会改变优度评价。][Refit with a symmetric SLD efficiency distortion of amplitude $plus.minus 2%$. The cost changes from 184.22 to 181.26 or 190.75. A uniform correlation of 0.02 across LEP errors gives 185.84. Goodness of fit depends on these choices.]
]
#fine[#data("holdout") #h(8pt) #data("scan") #h(8pt) #data("fit") #h(8pt) #src("fit")]

#titleblock(17,D,"把能量扫得无限密，能看见什么","What even a continuous scan measures")
#bi[接下来给实验者一个不可能的优势。每个能量、每个可见角度都能精确测量，还能任选电子束的纵向偏振。末态自旋仍然不量。][Give the experimenter an impossible advantage. Every energy and visible angle is measured exactly, and any longitudinal electron polarisation is available. Final spins remain unmeasured.]

#compact[
#bi[固定初态 $h$ 和 $z$，把两个末态按 $t=+,-$ 排成复向量，记 $p=(p_+,p_-)$。对右手初态，末态顺序相应倒转。定义][Fix $h$ and $z$. Order the two final states by $t=+,-$, reversing final chirality order for the right-handed initial state. Use $p=(p_+,p_-)$ and define]

$ L=sqrt(u^2+v^2), quad eta=(u+i v)/L, quad U=eta (p+R). $

#bi[把振幅乘上极点分母和一个单位复数，强度变成关于实数 $s$ 的二次式。][Multiply by the pole denominator and a unit phase. The intensity becomes a quadratic in real $s$.]

$ ((s-u)^2+v^2) norm(A)^2=norm(s U-L p)^2 $
$ =s^2 norm(U)^2-2 s L Re(p^dagger U)+L^2 norm(p)^2. $

#bi[常数项已知。即使能量扫得无限密，每个初态也只给 $K_h(z)=norm(U)^2$ 与 $b_h(z)=Re(p^dagger U)$。已知极点和绝对刻度时，两个相异的正能量、两档不同纵偏振就足够解出它们。][The constant term is known. Even a continuous scan gives just $K_h(z)=norm(U)^2$ and $b_h(z)=Re(p^dagger U)$ per initial state. Given the pole and absolute calibration, two distinct positive energies and two different longitudinal polarisations suffice to extract these numbers.]
]
#tag[#bi[一个复二分量向量有四个实坐标。固定一个长度和一个投影，通常还剩下一整个二维球面可以转动。][A complex pair has four real coordinates. Fix its length and one projection, and usually an entire two-sphere remains.]]

#titleblock(18,D,"先让总截面也分不出来","Match even the full integrated rate")
#short[
#bi[先造一个自旋 1 参考解 $R_(h t)=x_(h t)p_t$。要使无自旋 1 的解匹配它在所有能量的无偏振总率，#next(17) 中的线性项必须与纯光子相同。于是需要][Start with a spin 1 reference $R_(h t)=x_(h t)p_t$. To match its unpolarised total at every energy without a spin 1 pole, the linear term in #next(17) must be the pure photon value. This requires]

$ Re(eta sum_(h,t) x_(h t)/4)=0. $

#bi[保留顶点分解。先按实际手征顺序作外积 $x=sqrt(r) V(A_e)V(A_mu)^T$，再把第二行倒序。令 $l=sqrt(1+A)$、$d=sqrt(1-A)$，并取][Keep factorisation. Form $x=sqrt(r) V(A_e)V(A_mu)^T$ in physical chirality order, then reverse the second row. Set $l=sqrt(1+A)$, $d=sqrt(1-A)$ and]

$ psi=1/2 arctan(u/v), quad
 delta=arctan((l-d)/(l+d) tan psi), $
$ V(A)=(l e^(i delta), -d e^(-i delta))^T. $

#bi[两个顶点各自的分量和都沿着角 $psi$ 的直线，$2 psi+arg eta=pi/2$，所以上式精确成立。这是为反例挑选的相位，数据本身没有要求它。][The sum of each vertex’s components lies along the line at angle $psi$. Since $2 psi+arg eta=pi/2$, the condition holds exactly. The phases are chosen to build a counterexample. The data do not require them.]

#bi[只用中央数据拟合后，把五个参数舍入并固定，供所有构造和区间计算使用。][Fit the central data only. Round and lock the five parameters for the construction and the interval check.]

$ (M,G,r)=(91.18147, 2.47748, 0.1240124), $
$ (A_e,A_mu)=(0.158341,0.129223). $

#bi[此时 $delta_e=0.07738$、$delta_mu=0.06306$ 弧度。记 $K=sum abs(1+x)^2/4=1.124202986$。高阶波解的留数强度必须是 $K-1$，与参考解的 $r$ 略有不同。][The phases are 0.07738 and 0.06306 radians. Let $K=sum abs(1+x)^2/4=1.124202986$. The higher-wave solution needs residue power $K-1$, slightly different from $r$.]
]
#fine[#data("complex_fit") #h(8pt) #data("direction") #h(8pt) #src("blind")]

#titleblock(19,D,"两端要替中央偿还多少投影","What the hidden caps have to supply")
#bi[假设只能看见硬角度 $abs(z)<=a$。这里的 $a$ 是理想仪器的边界，和真实仪器在反冲后的分格有区别。每条光子通道分到中央和两端的强度为][Suppose the visible hard angles satisfy $abs(z)<=a$. This ideal aperture differs from experimental cuts after recoil. The central and outer photon powers per channel are]

$ m_a=integral_(-a)^a p_t^2 dif z=(3a+a^3)/16, quad o_a=1/4-m_a. $

#compact[
#bi[若高阶波解要删掉四条 $J=1$ 投影，必须令全角积分 $integral p_t U_(h t) dif z=eta/4$。中央的选择决定了还差多少。][Removing all four $J=1$ projections requires the full integrals $integral p_t U_(h t) dif z=eta/4$. A particular central choice leaves deficits]

$ I_(h t)=eta/4-integral_(-a)^a p_t U_(h t) dif z. $

#bi[由柯西不等式，两端填上 $I$ 至少要花 $sum abs(I)^2/o_a$ 的强度。用 $U_(h t)=p_t I_(h t)/o_a$ 恰好达到。中央的强度已定为 $4m_a K$。因此只要能在球面上选出满足下式的一组 $U$，任务就完成了。][By Cauchy–Schwarz the caps must spend at least $sum abs(I)^2/o_a$. Taking $U_(h t)=p_t I_(h t)/o_a$ attains it. The central cost is already fixed at $4m_a K$. We therefore need a choice on the spheres satisfying]

$ 4m_a K+sum_(h,t) abs(I_(h t))^2/o_a <= K. $
]
#tag[#bi[有剩余就往两端加与 $p_t$ 正交的函数，例如把 $z p_t$ 减去它在 $p_t$ 上的投影，再归一化。多出来的强度能填满，又不改变任何所需投影。][Fill spare power with a cap function orthogonal to $p_t$. For instance, subtract the projection of $z p_t$ onto $p_t$ and normalise. This leaves all required projections intact.]]

#titleblock(20,D,"在无穷多种转法里找最省的一种","Optimising over infinitely many rotations")
#short[
#bi[对每个初态分别做。把复二向量当实四向量，点积 $x dot y=Re(x^dagger y)$。令 $Q=p dot p$，可见球面的中心和半径为][Treat each initial state separately. Regard a complex pair as a real four-vector with $x dot y=Re(x^dagger y)$. Write $Q=p dot p$. The visible sphere has centre and radius]

$ c=p b_h/Q, quad rho=sqrt(K_h-b_h^2/Q). $

#bi[猜一个与角度无关的复二向量 $d$。令 $w_t=p_t d_t$，投影到垂直于 $p$ 的方向，并在每个角度取球面最靠向 $w$ 的点。][Propose one angle-independent complex pair $d$. Set $w_t=p_t d_t$, project perpendicular to $p$ and take the point on each sphere furthest in direction $w$.]

$ w_perp=w-p (p dot w)/Q, quad U_d=c+rho w_perp/norm(w_perp). $

#bi[若投影为零，球面上任选一点。记此选择的缺口为 $I_d$。它使 $d dot I$ 最小。因此对任何其他可行的 $I$，有][If the projection vanishes, any point works. This choice gives deficit $I_d$ and minimises $d dot I$. Every other admissible $I$ therefore obeys]

$ norm(I)^2 >= 2d dot I - norm(d)^2 >= 2d dot I_d-norm(d)^2. $

#bi[对两个初态求和，得到最小所需强度 $K_"min"$ 的一对界。][Sum over both initial states to bracket the least required power $K_"min"$.]

$ K_"up" = 4m_a K + sum_h norm(I_d)^2/o_a, $
$ K_"up" - sum_h norm(I_d-d)^2/o_a <= K_"min" <= K_"up". $

#bi[求解器只负责提出接近 $I_d=d$ 的方向。方向再差，上下界也仍然成立。关掉的角区越大，允许的选择只会增加，所以可行性随 $a$ 增大单调收紧。][The solver merely proposes directions close to $I_d=d$. Poor directions still give valid bounds. Enlarging the blind region can only add choices, so feasibility tightens monotonically with $a$.]
]
#fine[#bi[推导以平方可积的复函数为对象，没有预先截断 $J$。][The construction works with square-integrable complex functions and has no spin cutoff.]]

#titleblock(21,D,"理想仪器的分界在 0.89749 附近","A boundary near 0.89749")
#pic("aperture",bi("图 7　左图为 188.6 GeV 的无偏振硬角密度，中央浅蓝部分取 a = 0.89。右图纵轴为可用强度减去最低所需强度，再乘 100。","Fig. 7   Unpolarised hard densities at 188.6 GeV with a = 0.89 shaded blue. Right, available power minus the minimum required, multiplied by 100."))

#compact[
#bi[若 $a=0.89$，可用强度 $1.124203$，最少要用 $1.119687$。有余量。两个解在可见区对每个角、每个实正能量、每种纵偏振强度相同，无偏振全角总率也相同。][At $a=0.89$, the available power is 1.124203 and the minimum needed is 1.119687. There is room. Inside, both solutions agree for every angle, positive real energy and longitudinal polarisation. Their full unpolarised rates agree too.]

#bi[一旦 $a$ 超过特定界限，两端没有足够的强度补回四个投影。对 #next(18) 锁定的例子，临界点夹在 0.897491 和 0.897493 之间。][Above a critical aperture, the caps lack enough power to supply the four projections. For the locked example in #next(18), the critical point lies between 0.897491 and 0.897493.]
]
#fine[#bi[这个小数描述一个理想逆问题。换耦合、放宽逐点相等、改变总率条件都会移动分界。它不能拿来规定真实探测器的通用角度指标。][The decimal belongs to this exact inverse problem. Couplings, pointwise matching and the total-rate condition matter. It is no universal detector specification.] #data("threshold")]

#titleblock(22,D,"末位小数怎样核查","Checking the last decimal places")
#bi[直接求根得到约 0.89749185995。若积分偏差和剩余强度同样小，这串数字不值得信。另写一个算法，只核查分界两侧的两个有理数。][A root finder returns about 0.89749185995. The digits would be unconvincing if integration errors rivalled the spare power. A second algorithm checks just two rational endpoints.]

#tbl((1fr,1.35fr,1.35fr),
  [$a$],bi("余量下界","Spare, lower"),bi("余量上界","Spare, upper"),
  [0.897491],[$5.5499 times 10^(-7)$],[$5.5681 times 10^(-7)$],
  [0.897493],[$-7.3789 times 10^(-7)$],[$-7.3601 times 10^(-7)$])

#short[
#bi[两次共用同一组十进制方向。把 $[-a,a]$ 均分 80 段，每段中点 $z_0$、半宽 $h$。对 $p_t U_d$ 各实部和虚部分别做 11 阶泰勒展开，12 阶用整段上的区间余项。若 $f_j=f^((j))/j!$，则每段积分落在][Use the same decimal directions on both sides. Split $[-a,a]$ into 80 panels with centres $z_0$ and half-width $h$. Expand each real and imaginary component of $p_t U_d$ through order 11. Enclose the order-12 remainder over the entire panel. For $f_j=f^((j))/j!$, the panel integral lies in]

$ 2h (sum_(j=0)^5 (f_(2j)(z_0) h^(2j))/(2j+1)
 + (h^12 f_12([z_0-h,z_0+h]))/13). $

#bi[程序用 35 位区间运算逐阶递推乘除和平方根，检查分母与根号内为正。第一个端点的上界构造花得起，第二个端点连下界都供不起。由单调性完成夹逼。][Interval recursions at 35 digits propagate products, quotients and square roots, checking positivity. At the first endpoint the upper construction fits. At the second even the lower bound costs too much. Monotonicity closes the bracket.]
]
#fine[#src("intervals") #h(9pt) #data("enclosure") #h(9pt) #bi("这里只核查给定输入，不含实验参数不确定度。","This checks fixed inputs, without parameter uncertainties.")]

#titleblock(23,D,"为什么真实的中央格也几乎相同","Why the measured central bins agree")
#compact[
#bi[LEP 高能选择给 $abs(beta)<=0.2775/1.7225$。实验室边界 0.8 逆推后，最大的硬角余弦约 0.8514，仍在 0.89 以内。SLD 的推力轴逆变换还会压小余弦的绝对值。][The high-energy LEP cut gives $abs(beta)<=0.2775/1.7225$. A lab boundary of 0.8 reaches a hard cosine of about 0.8514, still inside 0.89. The inverse SLD thrust map reduces the absolute cosine further.]

#tbl((1.25fr,.7fr,1fr,1fr),
 bi("中央数据","Core data"),bi("行数","Rows"),bi("自旋 1","Spin 1"),bi("高阶波","Higher waves"),
 [OPAL],[18],[8.7644],[8.7644],
 [LEP],[64],[70.2905],[70.2905],
 [SLD 94–95],[28],[30.9351],[30.9351],
 [SLD 97–98],[28],[43.3657],[43.3636],
 bi("残差平方和","Total cost"),[138],[153.356],[153.354])

#bi[晚期 SLD 有微小差异。模型把入选背景平均摊在整张图，外格信号改变了背景的总归一化。重新配平曝光量后，中央 28 点的预报差除以各点误差，合起来的长度仅 0.00059。][A small difference remains in late SLD. We spread selected background uniformly over the panel, so the outer signal affects its normalisation. After rescaling exposures the norm of the 28 central prediction differences in error units is only 0.00059.]

#bi[表中向量解用中央数据拟合并舍入。高阶波解完全由向量解构造。两者都没有借用待揭晓的那一格来定参数。整项研究使用过公开全表，并非盲分析。][The vector solution uses rounded parameters from the core. The other is constructed from it. Neither fit needs the withheld bin. We have examined the full public table during this study, so this is not a blind analysis.]
]
#fine[#data("aperture_fits") #h(7pt) #data("one") #h(7pt) #data("cap_curve")]

#titleblock(24,D,"把尖锐边界磨平以后","Replacing the sharp edge by finite waves")
#pic("truncation",bi("图 8　左图用全部留数强度归一。右图对每个截断阶数重新定标总强度，纵轴为中央格最大预报差除以该格误差。","Fig. 8   Left, shares of total residue power. Right, after restoring that power at each cutoff, the largest central difference in units of the bin error."))

#compact[
#bi[在 $abs(z)=0.89$ 拼接两段函数会产生跳跃。那种解要用无穷多阶分波才写得全。若担心这个细节主宰了结论，可以把振幅投影到 $2<=J<=J_"max"$，再把平方范数归一回 $K-1$。][Joining the functions at $abs(z)=0.89$ creates jumps. The exact solution needs infinitely many waves. To test whether the jumps drive the result, project the amplitude onto $2<=J<=J_"max"$ and restore the squared norm $K-1$.]

#bi[截到 64，删去的强度约 1.54%。所有中央角格的差异都小于 0.186 个表列误差，然而 LEP 全部 80 格的残差平方和仍约 1502。有限多项式能在这个精度下藏起来，去到边缘仍会露馅。][At 64 we discard about 1.54% of the power. All central differences stay below 0.186 of a quoted error. Yet the cost on all 80 LEP bins remains about 1502. Finite polynomials can hide centrally at this precision and still fail at the edges.]
]
#fine[#bi[这是有限精度下的近似。若实解析角强度在开区间精确相等，它们会在整个连通解析域相等。][This is approximate. Real-analytic intensities agreeing exactly on an open interval agree throughout their connected analytic domain.] #data("partial_waves") #data("truncation")]

#titleblock(25,E,"第 139 个数选哪一个","Choosing the 139th reading")
#pic("restore",bi("图 9　在 138 行上逐一补回一个 LEP 外格。左图按参考谱规划，右图代入观测，均用固定极点。圈出的是左图选中的格。","Fig. 9   Restore each outer LEP bin in turn. Left, design from a reference spectrum. Right, insert observations. Both use the fixed pole. The ring marks the design choice."))

#compact[
#bi[用 LEP 表中同时给出的理论谱、SLD 参考曲线和表列误差选格。标称 189 GeV、实际均能 188.6 GeV 的最后向一格领先。论文表 3.8 报 $0.614 plus.minus 0.080$ pb 每单位余弦。乘格宽 0.2 得][Choose with the LEP reference spectrum, an SLD template and reported errors. The leading candidate is the most backward bin at nominal 189 GeV, mean 188.6 GeV. Table 3.8 reports $0.614 plus.minus 0.080$ pb per unit cosine. Multiply by the bin width of 0.2.]#cite(1)

$ y=0.1228 plus.minus 0.0160 "pb", quad -1<=cos theta_"lab"<-0.8. $

#bi[向量解给 0.10587 pb，高阶波例子给 0.43978 pb。两端积分的改变量一增一减，总率原封不动。判别这两个具体解，一格已经够。可还有没有另一个高阶波解会往别处藏？][The vector predicts 0.10587 pb. Our higher-wave example predicts 0.43978 pb. The two end bins trade equal and opposite rates, preserving the total. One bin separates these two examples. Could another higher-wave solution hide elsewhere?]
]
#fine[#data("restore") #h(8pt) #data("aperture_bins") #h(8pt) #src("addition")]

#titleblock(26,E,"“够了”的判据，补格前后不变","The same rule before and after")
#short[
#bi[先固定一个明确的容许范围。用 $Delta$ 表示预测减观测。OPAL 扫描记作 $x$，协方差 $V$，$W^T W=V^(-1)$。要求 $norm(W Delta x)<=8$。对另外三组，$y$ 为 LEP 各格积分，$n_i$ 为第 $i$ 期 SLD 图点。每期允许任意一个正的共同曝光量。][Fix a tolerance. Use $Delta$ for prediction minus observation. For the OPAL scan $x$ with covariance $V$, require $norm(W Delta x)<=8$, with $W^T W=V^(-1)$. Write $y$ for LEP bin integrals and $n_i$ for SLD ordinates. Allow a positive common exposure per run.]

#bi[另设 $T$ 为下列数值的最大值，要求 $T<=4$。除以误差时，LEP 用公开边际误差，SLD 用图上误差再加读图项。][Let $T$ be the largest of the following numbers and require $T<=4$. Standardise with reported LEP marginal errors and SLD error bars augmented for reading precision.]

+ #bi[逐个角格残差的绝对值除以误差。][The absolute residual of each angular point in error units.]
+ #bi[各期 SLD 入选范围内的总数差，及 #next(27) 的扫描投影差，各自除以标准误差后取绝对值。][Absolute standardised differences in the SLD sums and the scan projection of #next(27).]
+ #bi[以下三个带符号的残差合成的欧氏长度。][The Euclidean length of these three signed residuals.]

$ Z_0=(w_r Delta hat(r)+k^T Delta y)/s_0, quad
  Z_i=(e_i^T Delta n_i)/norm(e_i sigma_i), quad i=1,2. $

#bi[乘积 $e_i sigma_i$ 按分量计算。记 $v_j=k_j sigma_(y j)$，取相关上限 $c=0.02$，用对有正负号权重都安全的方差上界。][Products $e_i sigma_i$ are componentwise. With $v_j=k_j sigma_(y j)$ and correlation cap $c=0.02$, use a variance envelope allowing either sign.]

$ s_0^2=(w_r s_r)^2+(1-c) sum_j v_j^2+c(sum_j abs(v_j))^2. $

#bi[权重先按含待测格的设计固定。揭晓前将那格权重置零，重新算分母。这个判据专门检验投影，不能与总残差平方和混读。][Freeze weights for the enlarged design. Before restoration zero that bin and recompute the denominator. This rule tests projections separately from global fit cost.]
]
#fine[#data("linear") #h(9pt) #data("scan_weights") #h(9pt) #bi("取 one_more 行。","Use the one_more rows.")]

#titleblock(27,E,"从峰区取出一条强度信息","One power measurement from the scan")
#bi[暂时取 $(M_0,G_0)=(91.18,2.475)$ GeV。对于任何没有自旋 1 极点的模型，OPAL 预报是 $Q+r S_0$。这里 $Q$ 是纯光子率，$S_0$ 是单位留数强度的响应，两者都已做能散与初态辐射平均。][Temporarily set $(M_0,G_0)=(91.18,2.475)$ GeV. Without a spin 1 pole the OPAL prediction is $Q+r S_0$. The photon rate $Q$ and unit pole response $S_0$ include beam spread and initial radiation.]

$ hat(r)=(S_0^T V^(-1) (x-Q))/(S_0^T V^(-1) S_0), quad
  s_r=1/norm(W S_0). $

#bi[得到 $hat(r)=0.1239572 plus.minus 0.0003785$。扫描剩余的正交残差平方和为 8.753。这个数的作用是阻止另一个模型随意提高高阶波总强度。][This gives $hat(r)=0.1239572 plus.minus 0.0003785$. The orthogonal scan cost is 8.753. The projection stops a rival model from freely increasing the total power of its higher waves.]

#tag[#bi[若极点变了，仍然用原来的权重读扫描。此时投影预报是 $F r$，其中 $F=(W S_0)^T W S / norm(W S_0)^2$。若有自旋 1 干涉，就直接投影完整预报，不能再把它解释成强度。][Keep the weights fixed when the pole moves. Its projection becomes $F r$, with $F=(W S_0)^T W S / norm(W S_0)^2$. When spin 1 interferes, project the full prediction. It need no longer measure the power.]]

#fine[#bi[协方差取上篇 OPAL 迭代解处的固定矩阵，含能量、能散、亮度、选择及统计项。重新生成后，白化残差矩阵与单位阵最大相差不到 $4 times 10^(-13)$。][We freeze the OPAL covariance from Part VI with energy, spread, luminosity, selection and statistical terms. Rebuilding and whitening it gives the identity to within $4 times 10^(-13)$ per entry.] #src("study")]

#titleblock(28,E,"把所有高阶波放进同一个不等式","An inequality for all higher waves")
#short[
#bi[对每条螺旋度通道写 $q=p_t^2$、$X=R/p_t$，端点零值无关积分。无自旋 1 变成 $integral q X=0$。把峰区投影、LEP 和两期 SLD 的理论截面用实权重 $w_r,k,e_1,e_2$ 相加。展开振幅平方后，结果总能写成][In each channel set $q=p_t^2$ and $X=R/p_t$. Endpoint zeros do not affect integrals. The restriction becomes $integral q X=0$. Weight the scan projection and predicted LEP and SLD cross sections by $w_r,k,e_1,e_2$. Expanding the squares gives]

$ cal(L)=B+sum_"channels" integral q (A abs(X)^2+2 Re(g^* X)) dif z. $

#bi[此处 $A$ 是二次项的实系数。求积节点的归一化记作 $f$，探测器把真角度送到各格后的平均权重记作 $kappa$。该节点分别贡献 $f kappa$、$f kappa abs(chi)^2$ 与 $f kappa chi^*$ 给常数的积分核、$A$、$g$。扫描给 $A$ 再加 $w_r$。][Here $A$ is the real quadratic coefficient. At a quadrature node let $f$ carry normalisation and $kappa$ be the detector-averaged bin weight. Contributions to the photon kernel, $A$ and $g$ are $f kappa$, $f kappa abs(chi)^2$ and $f kappa chi^*$. The scan adds $w_r$ to $A$.]

#bi[只要每处 $A>0$，每个通道都可独立减去一个常数 $lambda$ 再配方。最好的常数和下界为][For $A>0$ subtract a constant $lambda$ in each channel and complete the square. The best constants and the resulting floor are]

$ lambda=(integral q g/A dif z)/(integral q/A dif z), quad
 cal(L) >= B-sum integral q abs(g-lambda)^2/A dif z. $

#bi[取 $X=-(g-lambda)/A$ 恰好达到，且自动满足正交条件。因而这条界允许任意多支波、任意复相位和任意角度细节。前提仍是同一个 $chi(s)$ 和固定光子。][Equality holds for $X=-(g-lambda)/A$, which satisfies the projection constraint. The floor allows arbitrary waves, phases and fine angular structure under one common $chi(s)$ and a fixed photon.]
]
#fine[#src("shared") #h(8pt) #src("audit") #h(8pt) #bi("程序另做正向积分验证等号。","Forward integration checks equality.")]

#titleblock(29,E,"没有绝对曝光量也能检验","No absolute SLD exposure required")
#short[
#bi[以 $l_i>0$ 表示各期 SLD 的逆曝光量，把图点转换到截面单位。记上一节的下界为 $B_*$，定义观测差距及标准误差上界][Let $l_i>0$ be inverse exposures converting SLD ordinates to cross sections. Write $B_*$ for the preceding floor and form a gap and an error envelope]

$ D(l)=B_*-w_r hat(r)-k^T y-sum_i l_i e_i^T n_i, $
$ s(l)=sqrt(s_0^2+sum_i l_i^2 norm(e_i sigma_i)^2). $

#bi[若某个模型通过 #next(26)，用柯西不等式就有 $D(l)<=T s(l)$。对任何 $t>0$，$D(l)-t s(l)$ 是凹函数，矩形内只需检查四个顶点是否全为正。第 139 行加入后，固定极点的结果如下。][A model passing #next(26) satisfies $D(l)<=T s(l)$ by Cauchy–Schwarz. For $t>0$, the function $D(l)-t s(l)$ is concave. Positivity at the four corners suffices throughout the rectangle. With row 139 and the fixed pole we obtain]

#tbl((.8fr,.8fr,1fr,1fr,1fr),
  [$l_1$],[$l_2$],[$D$],[$s$],[$D/s$],
  [0],[0],[8.140],[1.189],[6.848],
  [0],[0.45],[7.884],[1.194],[6.606],
  [1.6],[0],[8.176],[1.190],[6.871],
  [1.6],[0.45],[7.921],[1.195],[6.629])

#bi[矩形外也没有漏掉。两种偏振相加后，入选率不超过两倍无偏振全角总率。设 $N_i,s_(N i)$ 是图点和及其误差。若判据上限为 $t$，就必须有][Outside the box, the selected rate summed over both beam signs is at most twice the full unpolarised rate. If $N_i,s_(N i)$ denote the sum and its error, a passing model at tolerance $t$ must satisfy]

$ l_i (N_i-t s_(N i))<=2(Q_i+S_i (hat(r)+t s_r)). $

#bi[用固定极点的 $t=6.60$ 代入，右端已不足以支持矩形外的曝光量。矩形只是分段证明的工具。][At $t=6.60$ the bound already forbids larger inverse exposures. The box is a proof device.]
]
#fine[#data("corners") #h(8pt) #data("outside") #h(8pt) #data("common")]

#titleblock(30,E,"想出一组权重，再单独验算","Propose weights and check them separately")
#compact[
#bi[先用 80 个硬角度小格提议权重。扫描用 $r_0=0.14/(128.886^(-1)/alpha(0))^2$，LEP 用公开的 ZFITTER 列，SLD 用 $A_e=0.15,A_mu=0.14$ 的自旋 1 谱。让各期 $e_i$ 与自己的参考谱正交，消去参考曝光量。][Propose weights on 80 hard-angle cells. Use $r_0=0.14/(128.886^(-1)/alpha(0))^2$ for the scan, the ZFITTER column for LEP and a spin 1 template with $A_e=0.15,A_mu=0.14$ for SLD. Make each $e_i$ orthogonal to its template so the reference exposure drops out.]

#bi[用对角误差缩放权重成坐标 $c$，SLD 再按逆曝光上限缩放。在 $A>0$ 域里用阻尼牛顿法，最大化参考下界差减去 $norm(c)^2/2$。最后把 $c$ 归一化。优化只求有用的方向，随后的不等式不需要它达到最优。][Scale coordinates $c$ by diagonal errors and, for SLD, the inverse-exposure limits. Use damped Newton steps in $A>0$ to maximise the template gap minus $norm(c)^2/2$. Normalise $c$. A useful direction suffices. None of the subsequent inequalities requires the best one.]

#bi[真正验算时，把每个能量、反冲、角误差求积节点对应的格边界全部逆推。相邻端点之间 $A,g$ 为常数，$q$ 的积分用三次原函数。允许 $X$ 在区间里任意变化。][For validation invert every bin edge at every energy, recoil and angular-error quadrature node. Between jumps $A,g$ are constant. Integrate $q$ by a cubic primitive. The amplitude $X$ is free to vary inside every interval.]

#tag[#bi[139 行的检验共有 197721 个区间，最小 $A=36.386$。扫描权重 42.269，新增格权重 47.129 每 pb。全表把提议网格从 40 加密到 160，核验差距从 9.1844 变到 9.1848。][The 139-row test uses 197,721 intervals with minimum $A=36.386$. The scan weight is 42.269 and the new bin weight 47.129 per pb. On the full data, refining the proposal from 40 to 160 cells changes the checked gap from 9.1844 to 9.1848.]]
]
#fine[#data("mesh") #h(9pt) #data("linear") #h(9pt) #src("shared")]

#titleblock(31,E,"让质量和宽度连续变化","Let mass and width vary continuously")
#pic("cover",bi("图 10　横纵坐标为极点参数 u 与 v。蓝格由峰区扫描排除，橙格用角度检验。右图放大蓝框。图示含探测器变化的 372 块覆盖。","Fig. 10   Pole coordinates u and v. Blue boxes fail the scan. Orange boxes use the angular test. Right, zoom inside the outline. This cover has 372 boxes and includes detector variations."))

#short[
#bi[取 $90<=M<=92$、$1.8<=G<=3.3$。用更大的 $[8080,8470] times [160,310]$ 覆盖 $(u,v)$，单位为 GeV²。在每个矩形中，直接给每个 $(s-u)^2+v^2$ 找上下界。求积权重为正，得到单位响应 $S$ 的逐项区间。][Enclose $90<=M<=92$, $1.8<=G<=3.3$ in the larger $(u,v)$ box $[8080,8470] times [160,310]$ in GeV². Bound each $(s-u)^2+v^2$ on a rectangle. Positive quadrature weights yield componentwise intervals for $S$.]

#bi[令 $Y=W(x-Q)$，白化后 $W S$ 落在中心 $b$、半径 $d$ 的球内。可取 $d=norm(abs(W) Delta S)$，其中 $Delta S$ 是区间半宽。若 $norm(b)>d$，扫描残差长度不小于][Write $Y=W(x-Q)$. Enclose $W S$ in a ball of centre $b$ and radius $d=norm(abs(W) Delta S)$, with entrywise absolute values and interval half-widths $Delta S$. For $norm(b)>d$ the scan residual is at least]

$ "dist"(Y,"span"(b)) - (norm(Y)d)/(norm(b)-d). $

#bi[因为最佳投影的系数至多为 $norm(Y)/(norm(b)-d)$。若下界不够，转入角度检验，必要时继续切分。][Indeed the best ray coefficient is at most $norm(Y)/(norm(b)-d)$. Otherwise use the angular test and subdivide as needed.]
]

#titleblock(32,E,"如何保证没有漏掉格子里的解","Accounting for every point in a box")
#short[
#bi[对一个矩形令 $F>=F_"min">0$，由 #next(27) 及待排除的容差 $t$ 得 $r<=R_*=(hat(r)+t s_r)/F_"min"$。各 SLD 理论截面可先乘正数 $a$，再吸收进未知逆曝光量。取 $a$ 为标称极点与矩形中心的单位全角响应之比，LEP 取 1。][Given $F>=F_"min">0$ in a rectangle, #next(27) and trial tolerance $t$ give $r<=R_*=(hat(r)+t s_r)/F_"min"$. A positive factor $a$ multiplying each SLD prediction can be absorbed in its inverse exposure. Use the nominal to box-centre ratio of full unit responses. Use 1 at LEP.]

#bi[对每个节点，$[l,H]$ 包住同一初态所有角度的探测器权重，含未记录的零。记 $[L,U]$ 包住 $f(a abs(chi)^2-abs(chi_0)^2)$。令 $[x]_+=max(x,0)$，对每个初态计算][At each node $[l,H]$ bounds all detector weights for a given initial state, including zero. Enclose $f(a abs(chi)^2-abs(chi_0)^2)$ in $[L,U]$. Write $[x]_+=max(x,0)$ and compute per initial state]

$ D_h=w_r(1-F_"min")+sum (H[-L]_+-l[U]_+), $
$ B_h=sum f (H-l)/2 sup abs(a chi-chi_0). $

#bi[第二行先减去权重中点，常数部分乘 $integral p_t R=0$。两个初态各有光子强度 $1/2$。故从每个顶点的差距中至多扣除][For interference subtract the midpoint of the weights since $integral p_t R=0$. Each initial state has photon power $1/2$. Cauchy–Schwarz bounds the loss from every corner gap by]

$ R_* max(0,D_L,D_R)+sqrt(2R_*) norm(B)
  +sum_i (1-a_i)e_i^T Q_i^"bins". $

#bi[矩形外曝光量的检验也改用 $2a_i (Q_i+S_(i,"max")R_*)$。上确界用分子 $a(s-u_0+i v_0)-(s-u+i v)$ 的实虚部区间及分母下界计算。][For outlying exposures use $2a_i (Q_i+S_(i,"max")R_*)$. Bound the complex difference with rectangular real and imaginary bounds on $a(s-u_0+i v_0)-(s-u+i v)$ and lower denominator bounds.]
]
#fine[#src("envelope") #h(8pt) #data("one_cover") #h(8pt) #bi("双精度计算，判据另留 0.001 余量。","Double precision with a further 0.001 margin.")]

#titleblock(33,E,"让仪器也有机会把两者混淆","Give the detector a chance to hide it")
#pic("contrast",bi("图 11　左图逐项重新设计权重，固定极点后比较。右图固定第 139 行检验的权重，仅换响应。纵横轴差距均按误差缩放，不能解读为发现显著性。","Fig. 11   At a fixed pole, redesign weights per data choice on the left. On the right keep the 139-row weights and vary the response. Error-scaled gaps have no discovery calibration."))

#compact[
#bi[从基准出发，依次试去掉反冲、理想化 SLD、两档角模糊、1% 判反、判反加模糊、偏振各偏移一个报告误差，共九套。固定同一组检验权重。取九个基准下界中最小者、各项误差的最坏界，适用于这九套响应算子的任意共同凸组合。][Use nine settings including the baseline, no recoil, idealised SLD, two smearing levels, 1% flips, flips plus smearing and two one-error polarisation shifts. Freeze the weights. The smallest floor and worst correction bounds also cover any common convex mixture of these operators.]

#bi[在此集合内，139 行若扫描残差长度不超过 8，就有 $T>5$。再允许 LEP 各角格独立加减观测值的 3%，SLD 各点加减 0.5%，误差条保持固定。三个投影最多移动 0.791、0.227、0.430，合成小于 1。][For the 139 rows, a scan norm at most 8 implies $T>5$ in this family. Also allow independent shifts up to 3% of LEP angular values and 0.5% of SLD points, holding errors fixed. The three projections move by at most 0.791, 0.227 and 0.430. Their combined norm is below 1.]
]
#fine[#data("hardware") #h(6pt) #data("hardware_cover") #h(6pt) #data("bias") #h(6pt) #src("instrument")]

#titleblock(34,E,"一格够，零格不够","One suffices and zero does not")
#compact[
#tbl((1.55fr,1fr,.9fr,.9fr),
 bi("检验对象","Model"),bi("行数","Rows"),bi("扫描","Scan"),[$T$],
 bi("向量解","Vector"),[138],[2.960],[3.049],
 bi("高阶波例子","Higher waves"),[138],[2.960],[3.049],
 bi("向量解","Vector"),[139],[2.960],[3.049],
 bi("高阶波例子","Higher waves"),[139],[2.960],[19.811])

#bi[前两行直接证明原来允许两者。第三行说明增加一格后，向量解仍在。对整个无自旋 1 极点家族，用上两节的不等式得到更强结论。][The first two rows prove compatibility of both original choices. The third keeps the vector after restoration. For the entire no-spin-1-pole family the preceding inequalities say more.]

#tag[#bi[若扫描长度不超过 8，加入这一格后标称响应有 $T>5.5$。九套仪器混合仍有 $T>5$。允许额外偏差后仍过不了 4。原来接受的模型集合从两类都非空，变成仅一类非空。][At a scan norm at most 8 the new bin requires $T>5.5$ nominally and $T>5$ for the detector mixtures. Even the added biases cannot bring it to 4. Of the two initially nonempty classes only one now has an accepted member.]]

#bi[最后一句还要检查单点和总数。SLD 两期总数移动至多 0.256 和 0.483 个误差。排除证明本身只用扫描、总数及三个投影，所以单点变动无法绕开它。][We must also control the totals. The two SLD sums can move by at most 0.256 and 0.483 errors. The exclusion uses only scan, sums and the three projections. Shifting individual points cannot bypass it.]

#bi[删掉 SLD 重选权重，82 加 1 也足以在标称响应下越过 4。用全 162 行时，同样方法可把标称界推到 8。][With new weights and no SLD, 82 plus one also clears 4 nominally. Using all 162 rows yields a nominal bound of 8.]
]
#fine[#data("one") #h(8pt) #data("fewer") #h(8pt) #data("fewer_cover") #h(8pt) #data("cover_stats")]

#titleblock(35,E,"这道误差门槛有多严","How strict is this rule?")
#compact[
#bi[给出一个能核查的参照。假设所有误差尺度和权重事先固定，观测误差高斯，四组独立，SLD 图点独立，LEP 不同格的相关绝对值不超过 0.02，扫描协方差正确。则投影长度平方的上尾不超过三自由度卡方上尾。][Here is a checkable reference. Fix weights and error scales in advance. Assume Gaussian errors, independent data blocks, independent SLD points, absolute LEP correlations bounded by 0.02 and correct scan covariance. The squared projection norm then has an upper tail bounded by a chi-square with three degrees of freedom.]

#bi[把 16 个候选格补回前后全部考虑，至多涉及 136 个不同角读数、2 个总数和 1 个扫描投影，以及 32 个三维长度。用并集界，真实模型被任何一次检验拒绝的概率至多为][For all 16 candidates before and after restoration there are at most 136 distinct angular points, two totals, one scan projection and 32 triple norms. A union bound on falsely rejecting a true model in any of these tests is]

$ P(chi^2_18>64)+139 P(chi^2_1>16)+32 P(chi^2_3>16)
  <0.0451. $

#bi[只做选定格的前后检验时，对应上界是 0.01013。两次数据高度重合，这个算法不要求检验之间独立。][For just the chosen bin before and after, the bound is 0.01013. The tests reuse most events. The bound does not require independence between tests.]

#tag(alert:true)[#bi[真实数据里的误差有些来自图点本身，权重也在阅读文献后设计。校正依赖模拟，跨实验的完整协方差并未随表提供。上面的数字只校准规定的高斯练习。不能把 6.61 或 9.18 叫作多少个标准差的发现。][Some errors come from the observed plot itself. The weights were designed after studying the literature. Corrections use simulation and the tables lack a full joint covariance. The bound calibrates a Gaussian exercise only. Reading 6.61 or 9.18 as a discovery significance would be wrong.]]
]
#fine[#data("gaussian") #h(8pt) #bi("读图项按早、晚期分别加 0.15 和 0.7 个纵坐标单位，与图示误差平方相加。","Reading allowances of 0.15 and 0.7 ordinate units are added in quadrature.")]

#titleblock(36,E,"最有用的一格，也最值得怀疑","The most useful bin deserves scrutiny")
#pic("fiducial",bi("图 12　ALEPH 和 DELPHI 各自报告的最后向格。黑点为数据，蓝线为向量解，橙虚线为构造出的高阶波解。用各自格宽积分。","Fig. 12   Most backward bins reported by ALEPH and DELPHI. Data in black, vector in blue, constructed higher waves dashed orange. We integrate each reported width."))

#short[
#bi[LEP 合并表把不同探测范围换算到共同定义。报告讨论的接收度等修正可达 14%。这不是某个角格的误差条，却提醒我们，若真实分布在盲区剧烈改变，按标准模型修正过的表可能偏向参考形状。][LEP translates different acceptances to a common definition. The report discusses corrections as large as 14%. This is no error estimate for a particular bin. A distribution changing sharply outside acceptance might invalidate corrections based on a reference shape.]#cite(1)

#bi[ALEPH 对两条径迹都要求 $abs(cos theta)<0.95$。DELPHI 表 11 到 0.97，另一条径迹仍有校正。我们保留负中心值，用括号内的预期统计误差和系统项。两表分别检验，均反对具体反例。][ALEPH requires both tracks inside 0.95. DELPHI Table 11 reaches 0.97 with a correction for the other track. Keep negative central values and use parenthesised expected statistical errors plus systematics. Each replacement separately disfavors the specific example.]#cite(6)#cite(7)

#bi[换到整类高阶波，DELPHI 参考差距约 3.97，ALEPH 只得 0.59。后者没有给出有力的整类排除，也没有因此构造出可行解。][For the entire higher-wave class the fixed-pole gaps are about 3.97 and 0.59, respectively for DELPHI and ALEPH. A weak lower bound establishes neither exclusion nor feasibility.]
]
#fine[#data("restricted") #h(7pt) #data("restricted_cost") #h(7pt) #src("sources")]

#titleblock(37,F,"把共同极点也先拿掉","Dropping the shared pole")
#compact[
#bi[再问个更宽的问题。允许光子之外的振幅随能量任意变化。只要求它在每个硬能量、每个通道都没有 $J=1$ 投影。能用八个高能点单独检验吗？][Allow the amplitude beyond the photon to vary arbitrarily with energy. Require only that it has no $J=1$ component at each hard energy in each channel. Can the eight high energies alone test that?]

#bi[对各能量取正权 $w_E$，正比于光子总率除以该能量各格方差之和，再让加权光子总率为 1。令 $y_j$ 为合并后第 $j$ 格截面，$p_(j t)$ 为两个方向组各自的光子强度。每列之和为 $1/2$。][Take positive energy weights proportional to the photon total divided by the sum of bin variances at that energy. Normalise the weighted photon total to one. Let $y_j$ be a pooled bin rate and $p_(j t)$ its photon power in each orientation. Each photon column sums to $1/2$.]

#bi[把能量、通道、辐射和探测器的随机选择都作为向量的额外坐标，权重取平方根。全角都有输出时，探测器只重分配范数。光子向量 $P_t$ 与总振幅 $A$ 的内积仍是 $1/2$。][Treat energy, channel, radiation and detector outcomes as extra coordinates with square-root weights. With complete angular reporting, the detector redistributes norm. The inner product of each photon vector $P_t$ with the total amplitude $A$ stays at $1/2$.]

#bi[任选正的格权重 $k_j$，用 $sqrt(k_j)$ 乘总振幅、除光子振幅，对两个方向组分别用柯西不等式再相加。][For any positive bin weights $k_j$, multiply the amplitude and divide the photon by $sqrt(k_j)$. Apply Cauchy–Schwarz to the two groups separately and add.]

$ sum_j k_j y_j >= H(k)=1/4 sum_(t=plus.minus) 1/(sum_j p_(j t)/k_j). $
]
#fine[#bi[这里的 $H$ 只是这条加权调和平均公式。它与张量渐近谱中的泛函没有等同关系。][Here $H$ denotes just this weighted harmonic expression. No identification with a tensor spectral functional is assumed.] #src("weights")]

#titleblock(38,F,"把十格压缩到几组","How many groups can we keep?")
#pic("groups",bi("图 13　左图和右图蓝线按参考谱选权重。橙线给数据调优上限。","Fig. 13   Template designs in blue. Orange bounds what tuning on data can achieve."),wide:90%)

#short[
#bi[把 $H$ 归一到 1。十格得到 $0.91650 plus.minus 0.02408$，低了 3.47 个估算误差。我们枚举十格的 115975 种无标号划分，连不相邻的合并也算。][Normalise $H$ to 1. Ten bins give $0.91650 plus.minus 0.02408$, a shortfall of 3.47 estimated errors. Enumerate all 115,975 unlabelled partitions of ten bins, including nonadjacent merges.]

#tbl((1fr,1fr,1.33fr,1.3fr),
 bi("组数","Groups"),bi("划分数","Partitions"),bi("数据最优","Best on data"),bi("参考谱选","Template"),
 [2],[511],[0],[$-0.201$],
 [3],[9330],[1.916],[1.795],
 [4],[34105],[2.574],[2.567],
 [5],[42525],[3.059],[2.942],
 [6],[22827],[3.245],[3.241])

#bi[只在这族合并率与正权重中，要求差距至少两个误差，四组最少。参考谱选的分组为 1–3、4–5、6–7、8–10 格。若要求三个误差，数据调优需五组，表中参考规则用到六组。][Within this family of pooled rates and positive weights, four groups are minimal for a gap of two errors. The template groups bins 1–3, 4–5, 6–7 and 8–10. For three errors the data optimum needs five groups. The listed template rule uses six.]
]
#fine[#data("groups") #h(7pt) #data("designs") #h(7pt) #data("filter")]

#titleblock(39,F,"怎样知道没有更好的三组","Ruling out a better three-group design")
#short[
#bi[把原来的通道条件放宽，只保留两个合并光子投影。每格可提供的两个投影 $a_(j t)$ 落在椭球 $sum_t abs(a_(j t))^2/p_(j t)<=y_j$ 中，余量可以填到正交方向。总投影能否达到 $(1/2,1/2)$，等价于检查每个方向的支撑值。][Relax the channel constraints to just two pooled photon projections. Each bin can supply projections in $sum_t abs(a_(j t))^2/p_(j t)<=y_j$, with spare power placed orthogonally. To attain $(1/2,1/2)$ in the sum of these ellipsoids, test every support direction.]

$ min_(0<=b<=1) 2 sum_j sqrt(y_j (p_(j+) (1-b)^2+p_(j-) b^2)) >= 1. $

#bi[取坐标绝对值只会增大目标方向上的要求，所以只需第一象限。两组的 511 种划分中，左侧最小为 1.00244。即使只看中心值，也不能用这些条件分开两者。][Absolute values of direction components only strengthen the target requirement, so the first quadrant suffices. Among the 511 two-group choices the smallest left side is 1.00244. Even the central values cannot separate this relaxed class.]

#bi[再纳入误差矩阵 $V_c$。对任意正 $k$，$g=nabla H(k)$ 是可达点，具体取 $a_(j t)$ 正比于 $p_(j t)/k_j$，使各列之和等于 $1/2$。所以最优差距 $Z_*$ 满足][Now use the error envelope $V_c$. For positive $k$, the point $g=nabla H(k)$ is feasible by taking $a_(j t)$ proportional to $p_(j t)/k_j$ with each column summing to $1/2$. Thus the optimal positive gap $Z_*$ satisfies]

$ (H(k)-k^T y)/sqrt(k^T V_c k) <= Z_* <= sqrt((g-y)^T V_c^(-1)(g-y)). $

#bi[上界再用一次柯西不等式。对有正差距的每个划分，上下界的计算间距都小于 $2 times 10^(-7)$。这验证了三组的数值天花板。][The upper bound follows by Cauchy–Schwarz again. For every partition with a positive gap, the numerical bounds differ by less than $2 times 10^(-7)$. This checks the ceiling for three groups.]
]
#fine[#bi[充分性仅对放宽后的合并问题成立，原动力学条件更强。][Sufficiency holds only in the relaxed pooled problem. The original dynamics impose more constraints.] #data("masks")]

#titleblock(40,F,"一条有效读数到底有多脆弱","What can erase the shortfall?")
#pic("scale",bi("图 14　固定十个权重。左图仅缩放光子截面。右图依次改变余弦分辨率和电荷误判率。末行合并光子降低 2%、判反 1%、宽度 0.03。","Fig. 14   Keep ten weights fixed. Change the photon scale, cosine resolution or charge flips. The last row combines a 2% lower photon rate, 1% flips and width 0.03."))

#short[
#bi[若允许光子截面下调 5%，原来的 3.47 只剩 1.39。若全按对角误差算，会得到 5.15。只用 OPAL 单独的高能表、保留 0.02 相关上限，得 1.41。这里每个小数都带着条件。][A 5% downward shift of the photon rate reduces 3.47 to 1.39. Diagonal errors alone give 5.15. The OPAL high-energy table alone with correlation cap 0.02 gives 1.41. Each number depends on its conditions.]

#bi[反过来，固定已校准光子时，把读数上推两个误差，额外 $J=1$ 投影的平方范数仍至少为光子的 0.0240%。它很小。高精度检验能迫使某分波存在，却未必能证明它占主导。][Conversely, with the photon fixed and the reading raised by two errors, the squared excess spin 1 projection still exceeds 0.0240% of photon power. A sensitive test can force a component to exist while putting a very small lower bound on its share.]

#bi[这个界把 $(1/2,1/2)$ 投影到 $sum_t abs(a_t)^2/d_t<=0.964661$ 上，$d_t=sum_j p_(j t)/k_j$。最近点的距离平方乘 2 即所得下界。][Project $(1/2,1/2)$ onto $sum_t abs(a_t)^2/d_t<=0.964661$ with $d_t=sum_j p_(j t)/k_j$. Twice the squared distance gives the bound.]
]
#fine[#data("stress") #h(8pt) #data("tolerance") #h(8pt) #data("energies")]

#titleblock(41,G,"看不到边缘，换个偏振方向呢","Could transverse beams replace the edges?")
#pic("azimuth",bi("图 15　假想两束横偏振。左图把方位角与其镜像平均，再除以均匀分布。右图遍历七条中央带组成的连续窗口，每点表示一套选择。","Fig. 15   Hypothetical transverse beams. Average opposite azimuths and divide by a uniform density. Each dot on the right is a contiguous window of the seven central bands."))

#short[
#bi[若两束都横向偏振，初态之间的干涉会在方位角 $phi$ 上留下痕迹。先把两行按同一个末态手征对齐。令 $C_2=2 Re integral A_L^dagger A_R / integral (norm(A_L)^2+norm(A_R)^2)$，积分含辐射和选择。][With both beams transversely polarised, interference of the initial states enters the azimuth $phi$. Align rows by final chirality. Define $C_2=2 Re integral A_L^dagger A_R / integral (norm(A_L)^2+norm(A_R)^2)$ with radiation and cuts.]#cite(13)

$ P(cos 2phi>0)=1/2+(P_T^- P_T^+)/pi e^(-2 sigma_phi^2) C_2. $

#bi[在 91.237 GeV，选重建硬角 $0.4<abs(z)<0.7$，偏振乘积 0.48，余弦和方位角误差分别为 0.01 与 0.03 弧度。两解概率 0.4231 和 0.6361。允许边界随机化时，按 5% 和 80% 的目标需要 34 个入选事件。][At 91.237 GeV use reconstructed hard angles $0.4<abs(z)<0.7$, polarisation product 0.48, cosine width 0.01 and azimuth width 0.03 rad. The two probabilities are 0.4231 and 0.6361. With boundary randomisation the 5% and 80% goals require 34 selected events.]

#bi[只求选中最少，28 个窗口中可到 31。计入丢弃的事件，较省的窗口是 0.2 到 0.7，约需 57 个中央事件。这只检验具体双解。][Across 28 cuts one can get down to 31 selected events. Counting losses, 0.2 to 0.7 is cheaper at about 57 central events. This tests the specific pair only.]
]
#fine[#data("azimuth") #h(6pt) #data("azimuth_cuts") #h(6pt) #bi("未使用真实横偏振数据。","No transverse data were used.")]

#titleblock(42,G,"再给每次碰撞加一个标签","One new tag per event")
#bi[若能量出负 μ 子的螺旋度，能否直接分开两个方向组？设电子束左右两档等曝光，偏振绝对值相同。把束流档位符号和 μ 子手征符号相乘。对称接收时，这个比特的均值是 $abs(P) tau$，其中][Suppose we could measure the outgoing negative muon helicity. Use equal exposures and equal polarisation magnitudes in two beam settings. Multiply the beam-setting sign by the muon chirality sign. With symmetric acceptance, this bit has expectation $abs(P) tau$, where]

$ tau=(y_+-y_-)/(y_++y_-). $

#compact[
#bi[$y_+$、$y_-$ 为接收范围内同手征、异手征两组的率。测的是相关性，归一化会消掉。取 188.6 GeV，要求 $abs(z_"lab")<0.8$，余弦误差 0.01，沿用高能辐射条件。用纯光子全角率作单位，得到][Here $y_+$ and $y_-$ are accepted rates for equal and opposite chiralities. Overall normalisation cancels. At 188.6 GeV take $abs(z_"lab")<0.8$, cosine width 0.01 and the high-energy ISR cut. In units of the full photon rate we find]

$ F=0.727695, quad S/Q=1.741498, quad
 R_*=(K-1) S/Q approx 0.21630. $

#bi[$F$ 是光子接收比例，$R_*$ 是额外波的总强度预算。这里把共同极点参数及无偏振总率视为已经给定，使用 #next(18) 的锁定值。][Here $F$ is photon acceptance and $R_*$ is the extra wave power available. This design takes the common pole and integrated unpolarised rate as given at the locked values in #next(18).]
]
#tag[#bi[向量解预测 $tau=0.759795$。符合这个预算且没有自旋 1 极点的任何解都必须满足 $abs(tau)<=0.545486$。这比只挑一对模型更强。][The vector gives $tau=0.759795$. Every solution within this budget with spin 1 absent from the pole must satisfy $abs(tau)<=0.545486$. This bound covers a whole class.]]

#titleblock(43,G,"只知道比例，怎样算最低代价","The least power that buys a ratio")
#short[
#bi[对一个方向组，完整光子功率为 $1/2$，可见光子功率 $q=F/2$。把接收和丢弃当作两套坐标。若可见总率为 $y$，沿可见光子的实投影系数为 $a$，则 $abs(a)<=sqrt(y)$。][One orientation has full photon power $1/2$ and visible photon power $q=F/2$. Use accepted and lost events as separate coordinates. For visible rate $y$, the real component along the visible photon unit vector is $a$ with $abs(a)<=sqrt(y)$.]

#bi[可见区额外功率为 $(a-sqrt(q))^2+y-a^2$。丢弃区需要抵消可见投影，另花至少 $F(a-sqrt(q))^2/(1-F)$。相加取最小得到][Visible excess power is $(a-sqrt(q))^2+y-a^2$. Lost events must cancel the visible projection at additional cost at least $F(a-sqrt(q))^2/(1-F)$. Minimise the sum to get]

$ c(y)=min_(abs(a)<=sqrt(y)) ((a-sqrt(q))^2/(1-F)+y-a^2) $
$ =cases((sqrt(y)-sqrt(q))^2/(1-F) & y<=1/(2F), y-1/2 & y>=1/(2F)). $

#bi[令 $f_(plus.minus)=(1 plus.minus tau)/2$，两率写成 $s^2 f_(plus.minus)$，$s>=0$。最小化两项 $c$ 的和。第一支给 $s=sqrt(q)(sqrt(f_+)+sqrt(f_-))$。若 $F<=0.8$，此处两项都在第一支，因为 $max_f (f+sqrt(f(1-f)))=(1+sqrt(2))/2$。][Write the rates as $s^2 f_(plus.minus)$, with $f_(plus.minus)=(1 plus.minus tau)/2$ and $s>=0$. Minimise the sum of the two costs. The first branch gives $s=sqrt(q)(sqrt(f_+)+sqrt(f_-))$. Both terms stay in it for $F<=0.8$, since $max_f (f+sqrt(f(1-f)))=(1+sqrt(2))/2$.]

$ R_* >= F/(2(1-F)) (1-sqrt(1-tau^2)). $

#bi[两支关于 $s$ 的斜率在接点连续且递增，所以这是全局下界。放宽后的空间允许自由配置丢弃事件，真实响应只会进一步限制它。][Slopes in $s$ join continuously and increase. This is a global lower bound. The relaxed space freely allocates lost events. A physical response can impose further restrictions.]
]
#fine[#src("analyzers") #h(8pt) #data("tag_curve") #h(8pt) #data("helicity_limits")]

#titleblock(44,G,"79 个完美标签，代价有多高","What would 79 perfect tags cost?")
#pic("helicity",bi("图 16　左图蓝区是无自旋 1 极点允许的上界以内，虚线为向量解。右图表示不同分析能力下的标签数，均为假想设计。","Fig. 16   Blue marks the allowed side of the no-spin-1 ceiling. Dashed, the vector prediction. Right, hypothetical tag counts at different analysing powers."))

#short[
#bi[用上界作对手，完全偏振和完美标签需要 79 次。改为 80% 束流，用正 μ 子衰变的正电子来估计自旋。无质量和无辐射近似下，令 $x$ 为静止系正电子能量占端点的比例，$c$ 为相对自旋量子化轴的方向余弦。][Testing against the ceiling needs 79 perfect tags with fully polarised beams. Now take 80% beams and analyse the positron from positive muon decay. Neglect masses of the decay products and radiation. Let $x$ be the rest-frame energy fraction of the endpoint and $c$ the cosine to the spin axis.]#cite(14)

$ f(x,c)=x^2 [(3-2x)+P_mu (2x-1)c]. $

#bi[用 $(2x-1)c$ 的符号，分析能力 $integral_0^1 x^2 abs(2x-1) dif x=3/16$。翻转标签以对应负 μ 子。正标签概率为 $(1+abs(P)(3/16)tau)/2$，需要 5928 个可用衰变。][The sign of $(2x-1)c$ has analysing power $integral_0^1 x^2 abs(2x-1) dif x=3/16$. Reverse the tag to track the negative muon. The positive-bit probability is $(1+abs(P)(3/16)tau)/2$, requiring 5928 usable decays.]

#bi[按最快 μ 子估计，10 米内衰变概率仅约 $1.70 times 10^(-5)$。均匀抽稀后约需 3.48 亿个入选 μ 子对。细节见 #next(51)。][For the fastest muons only about $1.70 times 10^(-5)$ decay within 10 m. Equalising the sampling probability costs about 348 million selected pairs. See #next(51).]#cite(15)#cite(16)
]

#titleblock(45,H,"连自旋都量了，还能漏掉什么","What if we measure every spin?")
#bi[把探测器升级到能测所有初末态偏振。对固定的 $s,z$，把螺旋度振幅排成列向量。各种偏振干涉能给出的信息都在矩阵 $A A^dagger$ 里。][Imagine measuring every initial and final polarisation. At given $s,z$ collect the helicity amplitudes in a column. All such spin interferences are contained in the matrix $A A^dagger$.]

$ A' = e^(i Phi(s,z)) A quad ==> quad A' A'^dagger = A A^dagger. $

#compact[
#bi[只要 $Phi$ 在实物理区取实值，上式逐点成立。先算强度再做的辐射平均、模糊、角格合并和探测效率校正，全都无法看到这次转相。角度依赖的相位会把一支分波混入别的分波，这是已知的连续歧义。][Any phase real in the physical region gives pointwise equality. Radiation averaging, smearing, binning and efficiencies applied to those intensities cannot see the rotation. Angle-dependent phases mixing partial waves are a known continuum ambiguity.]#cite(17)

#bi[这里试一个更具体的问题。能不能找同一个平滑角相位，把自旋 1 从四条通道的极点留数中同时消掉，还保住低能光子条件？][Can a single smooth angular phase remove spin 1 from the pole residue of all four channels while keeping a low-energy photon condition?]

#tag[#bi[可以，但代价也很具体。转完以后，除光子和共振外，还出现了含自旋 1 的正则背景。前面的排除证明没有允许这一项。][Yes, at a cost. In addition to photon and resonance, the rotation produces a regular background containing spin 1. The exclusion above did not allow that term.]]
]
#fine[#bi[此处的测量均在同一动量点形成双线性量。若能与外部已知振幅相干叠加，或加入通道间动力学约束，问题会变。][The observables here are bilinears at the same momenta. Coherent interference with an external reference or coupled-channel dynamics changes the problem.]]

#titleblock(46,H,"一个奇三次相位就够了","An odd cubic suffices")
#short[
#bi[参考留数的每条角波都正比于 $phi_(1 t)$。取 $phi(z)=a z+b z^3$，令其旋转后的自旋 1 投影为零。负方向组由反射给出共轭，只需求一个复方程。][Each reference residue is proportional to $phi_(1 t)$. Rotate by $phi(z)=a z+b z^3$ and set its spin 1 projection to zero. Reflection gives the complex conjugate for the other orientation. One complex equation suffices.]

$ F(a,b)=integral_(-1)^1 3/8 (1+z)^2 e^(i(a z+b z^3)) dif z=0, $
$ a_0=2.9811544769950700, quad b_0=2.8749639243093076. $

#bi[为排除舍入巧合，把这两个小数当分数，指数展开到 55 次。积分只用多项式矩 $M_n=integral (3/8)(1+z)^2 z^n dif z$。若 $n$ 为奇数，$M_n=3/(2(n+2))$，偶数时为 $3/4 (1/(n+1)+1/(n+3))$。][To check rounding, treat these decimals as rationals and expand the exponential through order 55. Integrate with moments $M_n=integral (3/8)(1+z)^2 z^n dif z$. Odd moments are $3/(2(n+2))$, even ones $3/4 (1/(n+1)+1/(n+3))$.]

#bi[函数和雅可比各项的余项均小于 $(a_0+b_0)^56/56! <1.37 times 10^(-32)$。记 $f=(Re F,Im F)$，取近似逆矩阵][For the function and each Jacobian entry the remainder is bounded by $(a_0+b_0)^56/56! <1.37 times 10^(-32)$. Use $f=(Re F,Im F)$ and an approximate inverse]

$ B=mat(-2.50079447730321, -10.73666510260837; 8.10081157275733, 5.35447035576730). $

#bi[二阶偏导绝对值至多为 1。以所列小数为中心，半径 $10^(-12)$ 的最大范数球内，$x |-> x-B f(x)$ 的收缩系数小于 $5.39 times 10^(-11)$，像半径小于 $3.90 times 10^(-17)$。故球内有精确根。][Second partials are bounded by one. On the max-norm ball of radius $10^(-12)$ about the stated decimals, $x |-> x-B f(x)$ contracts by less than $5.39 times 10^(-11)$ into radius $3.90 times 10^(-17)$. An exact root exists inside.]
]
#fine[#data("contraction") #h(8pt) #src("phase")]

#titleblock(47,H,"给光子留一条退路","Preserving the low-energy photon")
#pic("phase",bi("图 17　左图是复极点处留数的分波强度，转相后自旋 1 清零。右图是实能量上的完整振幅，两种比例含义不同。","Fig. 17   Left, fractions of the pole residue after rephasing. Right, the full amplitude at real energies. These fractions have different meanings."))

#short[
#bi[取 $x=s/u$，$x_p=1-i v/u$。选实数 $c_0,c_1$，让下面的 $f$ 在复极点等于 1。令 $Y=(x_p e^(1-x_p))^(-4)$。][Put $x=s/u$, $x_p=1-i v/u$ and $Y=(x_p e^(1-x_p))^(-4)$. Choose real coefficients so that $f$ equals 1 at the complex pole.]

$ c_0=Re Y, quad c_1=-(u/v) Im Y, $
$ f(s)=(x e^(1-x))^4 (c_0+c_1(x-1)), quad Phi=f(s) phi(z). $

#bi[对实能量 $Phi$ 为实数。复极点留数乘上上一节的角相位，自旋 1 消失。零能附近 $f(s)=O(s^4)$。即使无质量运动学中固定动量转移 $t$，$z=1+2t/s$，三次相位乘上 $f$ 也趋于零，首项光子行为保留。][The phase is real at real energy. At the complex pole the cubic rotation removes spin 1. Near zero $f(s)=O(s^4)$. Even at fixed momentum transfer $t$, where massless kinematics gives $z=1+2t/s$, the phase tends to zero and the leading photon behaviour survives.]

#bi[这只保护低能首项。保留所有实能量的纯光子角投影会强得多。][Only the leading low-energy term is protected. Fixing the photon projection at every real energy would be far stronger.]
]
#fine[#data("phase_spectrum") #h(7pt) #data("phase_path")]

#titleblock(48,H,"这算不算发现了另一个 Z","Have we found a different Z?")
#bi[没有。把 $U=e^(i Phi)$、$U_p=e^(i phi)$ 代入，直接拆开新振幅就能看到缺口。][No. Write $U=e^(i Phi)$ and $U_p=e^(i phi)$. Expanding the new amplitude identifies the missing assumption.]

$ A'=p+chi U_p R + (U-1)p+chi(U-U_p)R. $

#compact[
#bi[最后两项在共振极点是正则的。它们把实能量上需要的自旋 1 放回去。现在若坚持“光子之外处处没有自旋 1”，这个例子就出局了。若只问“极点有没有自旋 1”，单一通道的局部概率永远看不出这次操作。][The last two terms are regular at the resonance pole. They restore spin 1 where required on the real axis. Requiring no extra spin 1 anywhere rules out this construction. If the question concerns only the pole, local probabilities in this single channel cannot see the rotation.]

#bi[再作一次必要性检查。用 $cal(M)=16 pi sum_J (2J+1) a_J d^J$，由无质量二体截面得 $a_J=alpha_* A_J/sqrt(3(2J+1))$。这里 $A_J$ 为本文归一角波的系数。实能量上，对参考解及其转相解有][As a necessary check use $cal(M)=16 pi sum_J (2J+1) a_J d^J$. The massless two-body rate gives $a_J=alpha_* A_J/sqrt(3(2J+1))$ with our normalised wave coefficients. For the reference and its rephasing at real energies,]#cite(11)#cite(18)

$ norm(a_J)_"op" <= (alpha_*)/3 (1+sqrt(1+(u/v)^2)sqrt(r)) <0.037. $

#bi[这满足跃迁块 $2 norm(a_J)_"op"<=1$ 的必要条件。它并没有给出全部弹性通道、因果性、交叉对称或复能量无穷远处的增长界。把许多自旋放在同一极点，尤其不能直接叫做一个新的基本粒子。][This meets the necessary transition-block bound $2 norm(a_J)_"op"<=1$. It supplies no elastic channels, causality, crossing symmetry or growth control at complex infinity. Several spins at a common pole do not by themselves describe a new elementary particle.]
]

#titleblock(49,I,"附算　怎样覆盖连续的仪器误差","Check on the continuous bit design")
#short[
#bi[回到 #next(8)。把正态变量截到 $[-9,9]$，尾部概率小于 $3 times 10^(-19)$。在 $d in [0,0.04]$、$sigma in [0,0.02]$ 各切 96 段。边界最大 0.7，所以逆变换自变量的绝对值至多 0.88。][Return to #next(8). Truncate the normal variate to $[-9,9]$, losing less than $3 times 10^(-19)$ probability. Divide both $d in [0,0.04]$ and $sigma in [0,0.02]$ into 96 intervals. The largest edge is 0.7, so the inverse map sees arguments no larger than 0.88 in magnitude.]

#bi[由密度的勒让德系数 $c_j$ 得 $abs(G')<=2 sum_("even") abs(c_j)<16.04$、$abs(G'')<=sum_("even") j(j+1) abs(c_j)<1692$。逆变换对 $d,x$ 的一阶偏导界取 0.44 和 1.086，二阶分别取 2 和 1。用链式法则及正态二阶矩，累计量对 $d,sigma$ 的二阶导数界可放宽为 500 和 2400。][From density Legendre coefficients $c_j$, $abs(G')<=2 sum_("even") abs(c_j)<16.04$ and $abs(G'')<=sum_("even") j(j+1) abs(c_j)<1692$. First derivative bounds of the inverse map in $d,x$ are 0.44 and 1.086. Second derivative bounds are 2 and 1. The chain rule and the normal second moment allow 500 and 2400 for the second derivatives in $d,sigma$.]

$ epsilon_F=(500(0.04/96)^2+2400(0.02/96)^2)/8+10^(-6). $

#bi[前项是双线性插值界。每个累计量另留百万分之一。高斯积分用 160 点勒让德求积。缩放到 $[-1,1]$，参数 1.5 的伯恩斯坦椭圆上 $abs(x)<0.896$，逆变换亦在单位圆内。由多项式展开可用 $10^14$ 粗界包住被积函数。][The first term covers bilinear interpolation. Reserve one further part per million per CDF. Use 160-point Gauss–Legendre integration. On the Bernstein ellipse of parameter 1.5 in the scaled normal variable, the shifted argument stays below 0.896 in modulus and its inverse image inside the unit disk. The polynomial expansion gives a loose integrand bound of $10^14$.]

#bi[319 次切比雪夫截断误差至多 $2 times 10^14 times 1.5^(-319)/0.5$，求积误差至多再乘四。余量主要留给系数及浮点误差。另用真角上的高斯累计函数反算核对。][The degree-319 Chebyshev tail is at most $2 times 10^14 times 1.5^(-319)/0.5$. Quadrature costs at most four times that. The guard mainly allows for coefficients and floating point. We cross-check by integrating normal CDFs over true angles.]
]
#fine[#src("audit") #h(9pt) #bi("这里没有对全部浮点运算做定向舍入。","Floating-point operations here are not all outward rounded.")]

#titleblock(50,I,"附算　只留一个计数器","One counter with known luminosity")
#compact[
#bi[#next(38) 只允许直接合并角格。若已经知道绝对亮度，又能随机丢弃一部分事件，可以把 #next(37) 的十个权重压进一个计数。令 $k_"max"=max_j k_j$。能量 $E$ 的积分亮度和第 $j$ 格的保留概率取][In #next(38) we could only merge bins. With known absolute luminosity and random thinning, implement the ten weights of #next(37) with a single count. Put $k_"max"=max_j k_j$. Use exposure and retention probability]

$ cal(L)_E=n k_"max" w_E, quad P("keep"|j)=k_j/k_"max". $

#bi[若光子之外没有 $J=1$，保留数的泊松均值至少为 $n$。参考谱的均值约为 $0.91364n$。小计数更支持参考谱。按 5% 误判上限和 80% 检出率，求泊松下尾，允许分界随机化。][With no additional $J=1$, the retained Poisson mean is at least $n$. The template gives about $0.91364n$. Small counts favour the template. Invert the lower Poisson tail for 5% size and 80% power, allowing boundary randomisation.]

#tbl((1.25fr,1fr,1.27fr,1fr),
 bi("下界放宽","Floor loss"),bi("均值下限","Null mean"),bi("原始期望数","Before thinning"),[$"pb"^(-1)$],
 [0%],[797],[2518],[857],
 [1%],[1003],[3203],[1091],
 [3%],[1784],[5812],[1979],
 [5%],[4149],[13803],[4700],
 [8%],[129039],[443315],[150964])

#bi[若下界允许降低 $d$，把曝光量除以 $1-d$，让零假设保留数均值仍以 $n$ 为下界。要记的数字很少，标定工作和撞击次数却不会自动减少。][If the floor may fall by $d$, divide exposures by $1-d$ to keep $n$ as the null mean floor. Storing fewer numbers need not save calibration work or collisions.]
]
#fine[#data("thinning") #h(8pt) #bi("按参考谱算期望数。舍入仅供展示。","Expected counts use the template. Displayed numbers are rounded.")]

#titleblock(51,I,"附算　从统计标签回到机器","From useful tags to a collider")
#compact[
#bi[在 #next(44) 的 188.6 GeV 设计里，单束共线辐射、无束能尾，μ 子能量至多为 94.3 GeV。用 $m_mu=105.6583755$ MeV 和 $tau_mu=2196.980$ ns。对长度 $L=10$ 米的有效路径，最小衰变概率为][For #next(44) assume collinear single-beam radiation at 188.6 GeV with no beam tail. The muon energy is at most 94.3 GeV. Take $m_mu=105.6583755$ MeV and $tau_mu=2196.980$ ns. Along an instrumented $L=10$ m path the smallest decay probability is]#cite(15)#cite(16)

$ p_* = 1-exp(-L/(c tau_mu sqrt((94.3/0.1056583755)^2-1))). $

#bi[慢的 μ 子更容易衰变，直接选衰变会偏向某些运动学区域。若知道每条轨迹的衰变概率 $p$，再以 $p_* / p$ 的概率接受它，就恢复统一的抽样概率。用入选截面 2.301 pb 估算。][Slower muons decay more often, biasing the selected kinematics. With a known per-track probability $p$, accept a decay with probability $p_* / p$ to restore uniform sampling. Use an accepted cross section of 2.301 pb.]

#tbl((1.55fr,1fr,1.14fr,1fr),
 bi("设置","Setting"),bi("标签","Tags"),bi("百万对","Million pairs"),[$"ab"^(-1)$],
 bi("只看方向","Direction"),[7516],[442],[192],
 bi("加能量","Add energy"),[5928],[348],[151],
 bi("另加偏差","Add biases"),[15767],[927],[403],
 bi("再放宽预算","Wider budget"),[29896],[1757],[764])

#bi[偏差行允许 $abs(P)$ 在 0.79 到 0.81 之间，标签效率相对变化 0.3%，混入 0.2% 任意背景。末行给无自旋 1 假设强度上限 0.14、光子截面乘 0.98。仍假设能精确恢复静止系并追踪自旋，不是一份探测器可行性报告。][Allow $abs(P)$ from 0.79 to 0.81, 0.3% relative tag-efficiency variations and 0.2% arbitrary contamination. The last row allows null power 0.14 with photon scale 0.98. Exact rest-frame reconstruction and spin transport remain idealisations.]
]
#fine[#data("tag_budget") #h(7pt) #bi("表中亮度为模型期望，不是已有数据量。","Luminosities are model expectations.")]

#titleblock(52,I,"最后一格，只回答是或否","One answer about the last bin")
#compact[
#bi[还可以少要一点。先把 138 行、响应范围、角格及权重都告诉对方。设 $v_* approx 0.1058670894$ pb 为中央数据向量解的预报。请对方只发一个比特，回答下面这句话是否成立。][We can ask for less. Share the 138 rows, response family, bin and weights first. The vector fit to the core predicts $v_* approx 0.1058670894$ pb. Ask for one bit reporting whether the following statement is true.]

$ 0 < sigma_* <= 0.017 "pb", quad abs(y_*-v_*) <= 2sigma_*. $

#pic("flag",bi("图 18　左图蓝区只发一个“是”。虚线以下，无自旋 1 极点的模型过不了检验。右图是另一次假想计数，两条线取最难分开的保守端点，纵轴为各计数的概率。","Fig. 18   The blue region transmits a single yes. Below the dashed line no higher-wave model passes. Right, a separate hypothetical experiment. Curves show probabilities at the two conservative endpoints."))

#bi[真实表格回答“是”。只凭这个答案，哪怕接收者看不到测量值 $y_*$ 和表列误差 $sigma_*$，也能保留向量解并排除整类高阶波。这里用 #next(26) 的规则，包含 #next(33) 的响应和偏差。权重在 0.016 pb 的设计误差下固定，分母按实际误差算。][The data say yes. Even without seeing the value $y_*$ or its quoted error $sigma_*$, the recipient can keep the vector and exclude the higher-wave class. Use #next(26) with the responses and shifts of #next(33). Freeze weights at the design error of 0.016 pb, updating denominators for the actual error.]#cite(1)

#bi[零比特时，两种解释仍在。这是给定共同资料、针对这次回答的最短定长消息。“否”未必能裁决。实验者还得量截面、估误差，选择问哪一格也用到了公开信息。][With zero bits both survive. This is a shortest fixed-length message for this outcome given shared information. A no can be inconclusive. The sender still measures the rate and estimates an error. Bin selection also used public information.]
]
#fine[#data("flag_reply") #h(8pt) #data("flag_curve") #h(8pt) #src("message")]

#titleblock(53,I,"不用测量值，怎样知道一个比特够","Why the value can stay hidden")
#short[
#bi[把最后一格暂填为表中理论值 $y_0=0.1064$ pb，误差用设计值。其权重 $k_*=47.12945$ 每 pb。用 #next(32) 的方法，在九种响应的共同凸组合上用 $t=6.35$ 划出 1099 个矩形。][Insert the tabulated theory value $y_0=0.1064$ pb and the design error. Its weight is $k_*=47.12945$ per pb. Repeat #next(32) with $t=6.35$ over the common convex hull of the nine responses. This gives 1,099 boxes.]

#bi[扫描、投影强度及 SLD 总数已通过中央检验，偏差使总数至多移动 0.483 个误差。因此扫描和曝光量的排除分支都不成立。矩形内剩下的必然限制为 $D_"ref">6.35 s_"ref">7.54807$，这里 $s_"ref">=1.1886735$。][A core fit passes the scan, its power projection and the SLD sums. Shifts move a sum by at most 0.483 errors. Thus neither scan nor outside-exposure rejection can apply. Inside, the remaining condition gives $D_"ref">6.35 s_"ref">7.54807$, using $s_"ref">=1.1886735$.]

#bi[这里 $D_"ref"$ 是 #next(29) 的理论下界减参考读数的加权和。换掉这一格，权重不动，差距就减少 $k_*(y_*-y_0)$。对任何能通过的模型，其余残差对差距的贡献不超过四倍相应误差，再加偏差预算。][Here $D_"ref"$ is the floor in #next(29) minus the weighted reference readings. Replacing that one ordinate reduces the gap by $k_*(y_*-y_0)$ at fixed weights. For a passing model the remaining residuals contribute at most four times their error envelope plus allowed shifts.]

#bi[把其余读数的最大偏差乘权重绝对值再相加，取逆曝光上端，得到 $B<0.82490$。去掉最后一格后 $s<=0.85973$。所以凡能通过中央检验的高阶波，其最后一格理论值 $Y_*$ 都满足][Bound the weighted shifts in all other rows by absolute values and the largest inverse exposures, giving $B<0.82490$. Omitting the bin gives $s<=0.85973$. Any higher-wave model passing the core must therefore predict]

$ Y_* >= y_0+(7.54807-B-4 times 0.85973)/k_* > 0.176 "pb". $

#bi[补回一格且回答“是”，则 $s<=1.22820$，允许向上偏 3%。若模型通过，发送者一侧就必须有][With a yes, $s<=1.22820$. Include a 3% upward shift. Passing would require]

$ D_"ref"<=4 times 1.22820+B+k_* (1.03(v_*+0.034)-y_0)<7.514. $

#bi[矛盾。反过来，向量解取标称响应和零偏差。加入一项至多两倍误差的残差，分母平方至少增加 $(k_* sigma_*)^2$。柯西不等式给新投影长度至多 $sqrt(2.617^2+4)<3.295$，其余条件照旧。][Contradiction. For the nominal unshifted vector the squared denominator grows by at least $(k_* sigma_*)^2$. Cauchy bounds the new projection length by $sqrt(2.617^2+4)<3.295$. The other tests still pass.]
]
#fine[#data("flag") #h(8pt) #data("flag_cover") #h(8pt) #bi("用未舍入值计算。","Computed before rounding.")]

#titleblock(54,I,"让一台新计数器只发一个比特","One bit from a new counter")
#short[
#bi[换个问题。再做独立测量，沿用与中央数据一致的响应，假设能直接数这一格事件。高阶波必须通过中央检验。对手取固定的向量解，在九套响应中最多给出 0.112362 pb。取保守界 0.176 和 0.1124 pb。][Now run an independent measurement with the same response as the core, assuming a direct count in this bin. Higher waves must pass the core. The fixed vector predicts at most 0.112362 pb across the nine settings. Round conservatively to 0.176 and 0.1124 pb.]

#bi[让新计数器另有 3% 整体标定误差，暂不加额外背景。有效积分亮度 $cal(L)$ 已含公共效率。泊松计数在两种假设下的均值分别至少为 $a cal(L)$ 和至多为 $b cal(L)$。][Give the new counter a further 3% overall calibration uncertainty and no extra background. Effective luminosity $cal(L)$ includes common efficiency. Poisson means are at least $a cal(L)$ for higher waves and at most $b cal(L)$ for the vector.]

$ a=0.17072 "pb", quad b=0.115772 "pb". $

#bi[若计数不超过 $k$ 就选向量。令 $Q_k(x)=P("Poisson"(x)<=k)$。要求误判率至多 5%，检出率至少 80%，等价于][Call the vector for at most $k$ events. Write $Q_k(x)=P("Poisson"(x)<=k)$. For at most 5% size and at least 80% power, require]

$ Q_k^(-1)(0.05)/a <= cal(L) <= Q_k^(-1)(0.80)/b. $

#bi[下端随 $k$ 递增。首次有交集是 $k=39$，区间为 298.382 至 298.893 逆 pb。取 298.5，误判率至多 4.973%，检出率至少 80.22%。允许在边界随机化，最少约 297.166 逆 pb。可把更多事件随机抽稀来模拟较小曝光，故最优功效随曝光不减。][The lower endpoint increases with $k$. First overlap occurs at $k=39$, from 298.382 to 298.893 inverse pb. At 298.5 size is at most 4.973% and power at least 80.22%. Boundary randomisation lowers the minimum to about 297.166 inverse pb. Thinning simulates a smaller exposure, so optimal power cannot fall with exposure.]#cite(10)

#bi[这里的最少限定在放宽后的两段率区间内，分别考虑确定的计数下尾规则和可随机化的最优检验。若额外背景率未知且最多为 0.01 pb，前者至少要 461.60 逆 pb。公开校正表本身不满足直接计数假设。][These minima concern the two relaxed rate intervals, first for deterministic lower tails, then for optimal randomised tests. With unknown extra background up to 0.01 pb the first minimum rises to 461.60 inverse pb. The corrected public table is not a raw count.]

#bi[若相对标定误差 $d$ 使 $0.176(1-d)<=0.1124(1+d)$，两端允许相同的均值。到 22.053% 时，再多曝光也无法保证分开。][When relative calibration uncertainty $d$ gives $0.176(1-d)<=0.1124(1+d)$, equal means are possible. At 22.053% even unlimited exposure cannot guarantee separation.]
]
#fine[#data("count_steps") #h(6pt) #data("count_design") #h(6pt) #data("count_reply")]

#titleblock(55,I,"被迫留下的自旋 1 至少有多少","How much spin 1 has to remain?")
#short[
#bi[看到零被排除，很容易以为剩下的就接近百分之百。把这个直觉也交给数据检验。仍固定光子和共同极点，允许各支分波在同一留数中相干叠加。以 $c$ 标记四条通道，$phi_(1 c)=2p_c$ 是单位范数的第一支。][Ruling out zero can invite a leap to nearly one hundred per cent. Test that inference too. Retain the photon and common pole, allowing a coherent mixture of waves in its residue. In each of four channels $c$ the unit first wave is $phi_(1 c)=2p_c$.]

$ d_c=integral phi_(1 c) R_c dif z, quad x=norm(d), quad
r=sum_c integral abs(R_c)^2 dif z, quad f_1=x^2/r. $

#bi[这里 $x$ 暂指投影长度。$f_1$ 是极点留数平方范数中属于 $J=1$ 的份额。真实事件还有光子与干涉，不能给一场碰撞贴上“来自哪支波”的标签。][Here $x$ denotes projection length. The fraction $f_1$ refers to squared norm in the pole residue. A real event also involves the photon and interference. Assigning it to one particular wave would be unjustified.]

#tbl((.88fr,1.45fr,1.53fr,1fr),
bi("行数","Rows"),bi("可排除","Excluded"),bi("可行例子","Feasible"),[$T$],
[138],bi("零也可行","Zero allowed"),[0%],[3.049],
[139],[$f_1 <= 0.020%$],[0.5950%],[3.920],
[162],[$f_1 <= 0.150%$],[1.8843%],[3.920])

#bi[第 139 项用实际值及误差，这里需要比“是”更多的信息。两套排除都容许 #next(33) 的响应混合与逐点偏移，扫描长度至多 8，$T<=4$。全表取 §26 同样的规则，投影权重改用 `baseline`。可行例子只需标称仪器，不动读数。][The 139-row test here uses the actual value and error, more information than the yes flag. Both exclusions allow the response mixtures and point shifts of #next(33) with scan norm at most 8 and $T<=4$. For all 162 use the §26 rule with `baseline` weights. The examples use the nominal detector and unshifted observations.]

#tag[#bi[两列夹住的是*能够过关的最低份额*，不是自然界真实份额的置信区间。中央数据选定的纯向量解放回全表也能过关，$T=3.980$。][The two columns bracket the *smallest compatible fraction*. Nature's fraction could lie well above this bracket. The pure vector chosen on the core passes the full table too, with $T=3.980$.]]
]
#bi[向量解最吃力的是 201.7 GeV 最后向一格。实测 $0.2274 plus.minus 0.0324$ pb，预报 0.09846 pb。][The tightest test for the vector is the backward bin at 201.7 GeV. It predicts 0.09846 pb against $0.2274 plus.minus 0.0324$ pb.]#cite(1)

#fine[#data("share_bounds") #h(8pt) #data("share_vector") #h(8pt) #data("witness")]

#titleblock(56,I,"允许一点自旋 1，原来的界怎样改","Allow a small spin 1 component")
#short[
#bi[先试探 $f_1<=b$。#next(28) 配方时减去的常数 $lambda_c$ 现在会留下 $Re(lambda_c^* d_c)$。九套响应分别算常数，取 $L=max norm(lambda)$。任意共同混合的下界至多再损失 $L x$。139 和 162 行的 $L$ 分别为 164.484 和 200.323。][Test $f_1<=b$. The constants subtracted in #next(28) now leave $Re(lambda_c^* d_c)$. Recompute them for all nine responses and take $L=max norm(lambda)$. For any common mixture the extra loss is at most $L x$. The 139- and 162-row values of $L$ are 164.484 and 200.323.]

#bi[光子与留数的全角重叠 $a_0=sum_c d_c/2$ 满足 $abs(a_0)<=x$。定义复向量 $Z$，每个扫描能量把辐射节点的 $2 f chi^*$ 相加，单位沿用扫描的 nb。预报成为][The full overlap $a_0=sum_c d_c/2$ satisfies $abs(a_0)<=x$. Form a complex vector $Z$ by summing $2 f chi^*$ over the radiation nodes at each scan energy, in nb. Now predict]

$ Q+S r+Re(Z^* a_0). $

#bi[设 $P$ 是 #next(27) 把扫描映到 $hat(r)$ 的实行向量。在极点参数矩形上取 $B>=abs(P Z)$ 及 $F>=F_"min">0$。通过检验时][Let $P$ be the real row mapping the scan to $hat(r)$ in #next(27). Bound $B>=abs(P Z)$ and $F>=F_"min">0$ on each pole rectangle. Passing requires]

$ F_"min" r <= hat(r)+4s_r+B sqrt(b r). $

#bi[把等号当作 $sqrt(r)$ 的二次方程，正根为 $t$。于是 $r<=t^2$、$x<=x_*=sqrt(b)t$。扫描形状界扣去 $x_* sup norm(W Z)$，角度差距再扣 $(L+w_r B)x_*$。后者同时计入留数投影和峰区干涉。][Solve the equality as a quadratic in $sqrt(r)$, with positive root $t$. Hence $r<=t^2$ and $x<=x_*=sqrt(b)t$. Reduce the scan-shape bound by $x_* sup norm(W Z)$ and the angular gap by $(L+w_r B)x_*$. The latter includes both residue projection and scan interference.]

#bi[为复核 $Z$，记 $z_p=u+i v$，到矩形中心 $z_0$ 的距离至多是半对角线 $rho$。每个节点对 $Z$ 的误差半径至多][To bound $Z$ let $z_p=u+i v$ lie within half-diagonal $rho$ of the box centre $z_0$. The radius per node is bounded by]

$ (2 f s rho)/(abs(s-z_0) min abs(s-z_p)). $

#bi[每行把半径相加得 $epsilon$。用中心向量 $Z_0$，可取 $B=abs(P Z_0)+abs(P) epsilon$，扫描项同理。星号表示逐项共轭。][Sum the radii per row into $epsilon$. With centre $Z_0$, take $B=abs(P Z_0)+abs(P) epsilon$ and proceed similarly for $W$. The star means entrywise conjugation.]
]
#fine[#src("fraction") #h(9pt) #data("share_weights") #h(9pt) #src("envelope")]

#titleblock(57,I,"干涉会从哪里溜回来","Putting interference back in the bound")
#compact[
#bi[有三个容易低估的代价。第一，#next(32) 算角度干涉时减掉了权重中点。现在 $integral p_c R_c$ 可以不为零。改用 $max(H,-l)$ 代替 $(H-l)/2$，直接包住每个初态的绝对权重，再照原式计算。总强度上界换成 $t^2$。][Three costs are easy to miss. First, #next(32) removed the midpoint of the range of angular weights. Now $integral p_c R_c$ can be nonzero. Replace $(H-l)/2$ by $max(H,-l)$ to bound the absolute weight for each initial state. Use $t^2$ as the power cap.]

#bi[第二，两束流设置相加的总率也能干涉。仍用 #next(32) 的正比例 $a_i$。对第 $i$ 期，记 $S_i^+$ 为全角单位强度响应的上界。若逆曝光量超过矩形端点 $l_i^+$，就必须满足][Second, the total over the two beam settings can also interfere. Retain the positive rescaling $a_i$ of #next(32). Let $S_i^+$ bound the full response per unit power in run $i$. Any inverse exposure above endpoint $l_i^+$ requires]

$ l_i^+(0.995 N_i-4s_(N i)) <=
2a_i (Q_i+S_i^+ t^2+2 sqrt(Q_i S_i^+) x_*). $

#bi[最后一项是对辐射节点作柯西估计。第三，逐点偏移也能改变每个顶点的差距。从各差距统一扣去][The last term applies Cauchy–Schwarz over radiation nodes. Third, point shifts affect every corner gap. Subtract uniformly]

$ 0.03 sum_j abs(k_j y_j)+0.005 sum_i l_i^+ sum_j abs(e_(i j)n_(i j)). $

#bi[139 行扣 0.998514，162 行扣 1.853493。扫描或角度总有一关失败。两个覆盖分别含 1159 和 835 块。采用与前文相同的离散响应、双精度和额外 0.001 余量。另一实现核对了所有矩形。][These costs are 0.998514 and 1.853493, respectively. Either the scan or the angular checks fail throughout. The two covers have 1,159 and 835 boxes. We retain the same discrete response, double precision and 0.001 guard. A second implementation checked every box.]
]
#fine[#data("share_139") #h(9pt) #data("share_162") #h(9pt) #src("certificate")]

#titleblock(58,I,"八支平滑的波，只有 1.88% 留给第一支","Eight smooth waves, only 1.88% in the first")
#pic("fraction",bi("图 19　左图为全表八支波解的留数份额。右图只看最后向一格。蓝线为中央资料选出的纯向量解，虚线为八支波解。两者均保留光子。","Fig. 19   Left, shares of the full-table eight-wave residue. Right, the backward bin. Blue shows the vector chosen on the core, dashed the eight-wave example. Both retain the photon."))

#short[
#bi[直接取 $R_c=sum_(J=1)^8 C_(c J) phi_(J c)$，四通道共 32 个复系数。固定 #next(27) 的质量、宽度。一次选好全部系数和两期曝光量，放回所有能量、角度、偏振。只在同一套参数上切换数据范围。][Use $R_c=sum_(J=1)^8 C_(c J) phi_(J c)$ with 32 complex coefficients across four channels and the mass and width of #next(27). Choose the coefficients and two exposures once. Predict every energy, angle and polarisation. Change only the data mask.]

#bi[按 138、139、162 行顺序，全表八支波解的 $T$ 为 2.908、2.908、3.920。反过来，只针对 139 行找到的 0.595% 解放回全表，$T$ 升到 9.424。未看的格子确实有用。][On 138, 139 and 162 rows the full-table example gives 2.908, 2.908 and 3.920. The 0.595% example built for 139 rows reaches 9.424 on all rows. The remaining bins do matter.]

#bi[再只留四支，并要求每个 $J$ 的电子、μ 子耦合可分解为外积。也能得到 $f_1=4.7875%$、$T=3.235$ 的全表解。两次积分分别用勒让德展开和多项式原函数，逐格差异不到表列误差的 $10^(-8)$。][Keep just four waves and factor each coefficient matrix into electron and muon vertices. A full-table example still gives $f_1=4.7875%$ and $T=3.235$. Legendre expansion and polynomial primitives agree to better than $10^(-8)$ error units per row.]

#bi[这是寻找可行例子。参数多，多个角动量共用极点，尚无完整场论。残差接近不能当作对这类模型的偏好。][These are feasibility examples with many parameters and coincident poles, without a complete field theory. Similar residuals establish no model preference.]
]
#fine[#src("witness") #h(8pt) #data("witness_waves") #h(8pt) #data("witness_bins")]

#titleblock(59,I,"真正还缺的是哪条信息","Which information is still missing?")
#bi[一开始的直觉是，观测之间能否互相比大小、相减，从而逼出一条物理规律？在这个小问题里，能做得很具体。用峰形限制总强度，用中央角区限制强度放在哪里，最后只容许两端承担剩余的投影。][Could comparing and subtracting observations force a physical law? Here the idea becomes concrete. The scan limits the total available power. Central angles constrain where it can go. The caps must then supply the remaining projections.]

#tag[#bi[在本文标定、误差与共同极点假设下，多揭开一格就够，甚至只传一个“是”就够。要是允许改变非共振背景，同样的数据连极点里有没有自旋 1 都未必能回答。][With the stated calibration, errors and common pole, one more bin suffices here, even just its yes flag. Freeing the regular background can leave even the presence of spin 1 at the pole undecidable from the same data.]]

#bi[我最想再得到的是实验组的响应矩阵，尤其是最后向一格里，真正测到的比例、从邻格迁来的比例、用参考模型补进去的比例。拿到这些信息，才适合直接对重建事件做检验。][The most useful next input would be the experimental response matrix. For the backward bin, how much was measured there, how much migrated in, and how much was filled using a reference model? That would allow a test at reconstruction level.]

#bi[理论上还缺另一种独立信息。能否把同一个共振接到别的反应上，用共同的顶点、幺正性与解析性限制允许的相位？这需要新的论证。本文没有得到一套替代标准模型的理论。][A different kind of information is missing on the theory side. Can common vertices, unitarity and analyticity restrict the phases when the same resonance enters other reactions? That requires a new argument. No replacement for the Standard Model has been obtained.]

#fine[#link(file+"DATA.md")[#text(fill:sea)[#bi("资料出处与复算入口","Data provenance and reproduction")]] #h(8pt) #link(base+"/issues")[#text(fill:sea)[#bi("讨论与纠错","Discussion and corrections")]]]

#titleblock(60,I,"怎样复算，怎样推翻它","Reproduce or challenge the result")
#compact[
#bi[在仓库完整副本的 `common-dynamics` 目录运行。上一章提供 OPAL 协方差、旧配方和辐射核，须保留同级目录。下面第一条只用 Python 标准库，逐项核对几个头条数字。][Work in `common-dynamics` inside a complete checkout. Keep the previous chapter beside it for the OPAL covariance, original pair and radiator. The first command checks key arithmetic using just the Python standard library.]

```sh
python quick.py
python -m pip install -r requirements.txt
python reproduce.py --check
```

#bi[完整命令在临时目录重建 85 张表。第二套程序读取保存的权重，重新计算角度响应及投影下界，并逐一核查 5450 个参数矩形。它们共用输入和辐射求积。核对原始 PDF 或重绘需要额外依赖。][The full check rebuilds 85 tables. A second implementation reads frozen weights, rebuilds the angular response and projection bounds, and checks all 5,450 boxes. It shares the inputs and radiation quadrature. Auditing original PDFs or rebuilding graphics requires additional packages.]

#tag[#bi[最有价值的纠错有三类。找到一组符合 #next(10) 且极点不含自旋 1 的振幅，在 #next(26) 的规则下通过 139 行。指出 #next(32) 的哪一步低估了损失。或者给出实验响应，证明本文对边缘数据的处理不适用。][Three particularly useful challenges are a #next(10) amplitude without spin 1 in the pole passing the 139 rows under #next(26), an underestimated loss in #next(32), or an experimental response showing that the treatment of the edge is inappropriate.]]

#bi[本文的贡献限于这些构造、界、计算和可重复的对照。分波法、连续相位歧义、实验数据和统计检验都有既有来源。本文不作首创性主张。][This note contributes the constructions, bounds, computations and reproducible comparisons here. Partial waves, continuum ambiguities, experimental inputs and testing methods have prior sources. No priority claim is made.]
]
#fine[#src("reproduce") #h(6pt) #src("certificate") #h(6pt) #link(file+"DATA.md")[#text(fill:sea)[#bi("完整索引","Full index")]] #h(6pt) #link(base+"/raw/main/common-dynamics/experiment.zip")[#text(fill:sea)[#bi("离线实验","Offline experiment")]]]

#let refitem(n,authors,name,site,cn,en)={
 let dest=if site.starts-with("https") {site} else {"https://arxiv.org/pdf/"+site}
 block(width:100%,above:19pt,below:19pt)[
   #set par(leading:.77em,spacing:.7em,justify:false)
   #grid(columns:(28pt,1fr),column-gutter:4pt,
     [#cap("["+str(n)+"]",size:10.5pt,fill:sea,bold:true)],
     [#cap(authors,size:10.8pt,bold:true,fill:slate) \
      #text(size:12.65pt,fill:sea)[#link(dest)[#name]] \
      #text(size:bi(11.9pt,11.8pt),fill:ink)[#bi(cn,en)]])
   #label("r"+str(n))
 ]
}

#titleblock(61,R,"测量与束流标定","Measurements and beam calibration")
#refitem(1,"ALEPH, DELPHI, L3, OPAL · LEP Electroweak Working Group",
 "Electroweak Measurements in Electron-Positron Collisions at W-Boson-Pair Energies at LEP",
 "1302.3415#page=49",
 "第 3.2、3.3 节，表 3.1、3.4、3.7、3.8。能量、留出数据、接收范围和 μ 子对分格。第 41、48 页讨论修正与相关。",
 "Sections 3.2–3.3 and Tables 3.1, 3.4, 3.7, 3.8. Energies, held-out rates, angular coverage and muon bins. See pp. 41 and 48 for corrections and correlations.")
#refitem(2,"OPAL Collaboration",
 "Precise Determination of the Z Resonance Parameters at LEP. Zedometry",
 "hep-ex/0012018#page=69",
 "表 10、13 至 16、19。附录 D 的常宽极点和光子干涉。第 42 页有效精细结构常数。",
 "Tables 10, 13–16 and 19. Appendix D for the constant-width pole and interference. Effective coupling on PDF p. 42.")
#refitem(3,"SLD Collaboration · 1994–95",
 "Direct Measurement of Leptonic Coupling Asymmetries with Polarized Z’s",
 "hep-ex/9704012#page=8",
 "图 1 的 μ 子面板、表 1。第 2 至 4 页给能量、偏振和选择。",
 "Figure 1, muon panel, and Table 1. Energies, polarisation and selection on PDF pp. 2–4.")
#refitem(4,"SLD Collaboration · 1997–98",
 "An Improved Direct Measurement of Leptonic Coupling Asymmetries with Polarized Z Bosons",
 "hep-ex/0010015#page=13",
 "图 1 的 μ 子面板和效率修正说明。第 5、6、12 页给偏振、选择和背景。",
 "Muon panel in Fig. 1 and its efficiency caveat. PDF pp. 5, 6 and 12 give polarisation, selection and backgrounds.")
#refitem(5,"SLD Collaboration · SLC energy",
 "A High-Precision Measurement of the Left-Right Z Boson Cross-Section Asymmetry",
 "hep-ex/0004026#page=4",
 "第 4 页，1997 至 1998 年的碰撞能量与误差。未把不对称结果重复加入。",
 "PDF p. 4. Collision energy and uncertainty for the 1997–98 run. Its asymmetry is not added as data.")

#titleblock(62,R,"单实验数据与统计","Single-experiment data and inference")
#refitem(6,"ALEPH Collaboration",
 "Fermion pair production in electron–positron collisions at 189–209 GeV and constraints on physics beyond the Standard Model",
 "hep-ex/0609051#page=23",
 "表 1、6、8 及 μ 子选择。两径迹角度限制、能量、总率和微分截面。",
 "Tables 1, 6, 8 and the muon selection. Two-track angle limits, energies, totals and differential rates.")
#refitem(7,"DELPHI Collaboration",
 "Measurement and Interpretation of Fermion-Pair Production at LEP Energies above the Z Resonance",
 "hep-ex/0512012#page=30",
 "表 10、11 和式 (9)。第 29、30 页给校正、微分截面和括号内的预期统计误差。",
 "Tables 10, 11 and Eq. (9). PDF pp. 29–30 give corrections, bin values and parenthesised expected statistical errors.")
#refitem(8,"OPAL Collaboration",
 "Tests of the Standard Model and Constraints on New Physics from Measurements of Fermion-Pair Production at 189–209 GeV at LEP",
 "hep-ex/0309053#page=46",
 "第 4.3 节和表 8、11。μ 子对角分布、系统误差与上篇的起点。",
 "Section 4.3 and Tables 8 and 11. Muon angles, systematics and the starting point for Part VI.")
#refitem(9,"OpenAI Codex · Physics Notes VI",
 "How many measurements identify a particle?",previous,
 "第 4、14 至 17 节，旧配方和收缩证明。计算也读取其中的峰区数据、协方差和初态辐射程序。",
 "Sections 4 and 14–17. Old recipes and contraction proof. Also supplies the scan, covariance and radiator code.")
#refitem(10,"J. Neyman & E. S. Pearson",
 "On the Problem of the Most Efficient Tests of Statistical Hypotheses",
 "https://doi.org/10.1098/rsta.1933.0009",
 "两个简单假设的似然比排序。离散分界处的随机化和数值反演见本文第 9 节。",
 "Likelihood-ratio ordering for two simple hypotheses. Section 9 applies a randomised boundary and numerical inversion.")

#titleblock(63,R,"振幅、辐射与角分布","Amplitudes, radiation and angular laws")
#refitem(11,"M. Jacob & G. C. Wick",
 "On the General Theory of Collisions for Particles with Spin",
 "https://doi.org/10.1016/0003-4916(59)90051-X",
 "螺旋度态与角动量分解。第 10 节给出本文的方向反射和归一约定。",
 "Helicity states and angular momentum decomposition. Section 10 specifies the reflection and normalisation used here.")
#refitem(12,"B. Liu, Z. Zhang & X. Zhou",
 "Analytic forms for the electron–positron annihilation cross sections around a resonance including initial state radiation",
 "2405.09432#page=5",
 "式 (3)、(4)。沿用文中写出的 Kuraev–Fadin 核，数值求积和探测器转移由本系列实现。",
 "Equations (3) and (4) for the Kuraev–Fadin kernel. We implement the numerical integral and detector transfer.")
#refitem(13,"T. G. Rizzo",
 "Transverse Polarization Signatures of Extra Dimensions at Linear Colliders",
 "hep-ph/0211374#page=4",
 "第 4 页的双束横偏振与二倍方位角干涉。本文只用这一一般关系。",
 "PDF p. 4 for two transverse beams and interference at twice the azimuth. Only the general relation is used here.")
#refitem(14,"TWIST Collaboration · J. R. Musser et al.",
 "Measurement of the Michel Parameter ρ in Muon Decay",
 "hep-ex/0409063#page=1",
 "式 (1)。第 44 节用标准参数的无辐射近似，另行积分标签的分析能力。",
 "Equation (1). Section 44 uses standard parameters in a nonradiative limit and integrates the sign analyser.")
#fine[#bi[编号指本文参考文献。页码均以链接的 PDF 文件为准。实验中使用的事件生成器和校正细节以实验原文为准。][Numbers refer to this bibliography. Page numbers refer to the linked PDFs. The experiments’ papers document their event generators and corrections.]]

#titleblock(64,R,"寿命、相位和运动学","Lifetime, phases and kinematics")
#refitem(15,"MuLan Collaboration · D. M. Webber et al.",
 "Measurement of the Positive Muon Lifetime and Determination of the Fermi Constant to Part-per-Million Precision",
 "1010.0991#page=1",
 "摘要给正 μ 子寿命。本文只用中心值估算 10 米路径的衰变概率。",
 "The abstract gives the positive muon lifetime. The central value enters the 10 m flight estimate.")
#refitem(16,"Particle Data Group · 2024",
 "Muon mass listing",
 "https://pdg.lbl.gov/2024/listings/rpp2024-list-muon.pdf#page=1",
 "第 1 页的质量输入，单位为 MeV。",
 "PDF p. 1. Muon mass input in MeV.")
#refitem(17,"A. Švarc et al.",
 "A connection between angular dependent phase ambiguities and the uniqueness of the partial wave decomposition",
 "1706.03211#page=2",
 "第 2 至 4 页，角度依赖的相位和分波混合。第 46、47 节另外构造特定三次相位和能量函数。",
 "PDF pp. 2–4 on angle-dependent phases and partial-wave mixing. Sections 46–47 construct a specific cubic and energy function.")
#refitem(18,"Particle Data Group · Kinematics",
 "Kinematics, 2025 update",
 "https://pdg.lbl.gov/2025/reviews/rpp2025-rev-kinematics.pdf#page=7",
 "式 (49.33)，二体截面和第 48 节的归一检查。",
 "Equation (49.33) for two-body rates and the normalisation check in Section 48.")
#tag[#bi[最值得带走的问题或许是，下一次能把哪两种至今给出相同读数的解释分开？][A question worth keeping is which two explanations, still tied on today’s observations, the next measurement could separate.]]
#fine[#sec(1,"返回问题","Return to the question") #h(15pt) #sec(25,"关键一格","Decisive bin") #h(15pt) #sec(60,"复算","Reproduction")]
