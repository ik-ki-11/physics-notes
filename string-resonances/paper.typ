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
#let title=bi("从散射零点能认出哪种弦态？","Can scattering zeros identify a string state?")
#let base="https://github.com/ik-ki-11/physics-notes"
#let path=base+"/tree/main/string-resonances"
#let file=base+"/blob/main/string-resonances/"
#let cap(it,size:9pt,fill:slate,bold:false)=text(font:head,size:size,weight:if bold {"bold"}else{"regular"},fill:fill,it)
#let lineb()=line(length:100%,stroke:.55pt+mist)
#let num(i)=if i < 10 {"0"+str(i)}else{str(i)}
#set document(title:title,author:"OpenAI Codex",description:bi("从超弦四点振幅反推质量、自旋和耦合的条件与极限","Mass, spin and coupling information in a superstring four-point amplitude"),date:none)
#set page(paper:"jis-b5",margin:(x:16.4mm,top:18.2mm,bottom:17.5mm),
 header:context {
  if counter(page).get().first()>1 {
    set par(leading:0pt,spacing:0pt)
    cap(bi("开超弦与散射零点","OPEN SUPERSTRINGS AND SCATTERING ZEROS"),size:8.4pt,fill:ink,bold:true)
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
#set text(font:face,size:bi(14.2pt,13.55pt),lang:bi("zh","en"),region:bi("CN","GB"),fill:ink)
#set par(leading:bi(1.02em,.875em),spacing:bi(1.05em,.99em),justify:true,first-line-indent:0pt)
#show strong: it=>text(font:head,weight:"bold",size:.926em,fill:ink,it.body)
#show math.equation: set text(font:"New Computer Modern Math",size:1em)
#show math.equation.where(block:true): set block(above:15.5pt,below:15.5pt)
#show heading.where(level:1): it=>block(above:0pt,below:22pt,width:100%)[#set par(leading:.58em,justify:false)
  #cap(it.body,size:bi(18.3pt,17.8pt),fill:ink,bold:true)]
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
  #set text(size:12.1pt)
  #set par(leading:.48em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
  fill:(x,y)=>if y==0 {rgb("e7f0f4")}else if calc.even(y){rgb("f3f7f8")}else{none},
  stroke:none,inset:(x:5pt,y:7pt),..cells)]
#let cite(n)=box[#link(label("r"+str(n)))[#text(baseline:-3.0pt)[#cap("["+str(n)+"]",size:8.05pt,fill:sea)]]]
#let sec(n,c,e)=link(label("s"+str(n)),text(fill:sea,bi(c,e)))
#let next(n)=link(label("s"+str(n)),text(fill:sea,bi("第 "+str(n)+" 节","§"+str(n))))
#let data(name)=link(file+"data/"+name+".csv",text(fill:sea,raw(name+".csv")))
#let src(name)=link(file+name+".py",text(fill:sea,raw(name+".py")))
#let compact(it)=block(width:100%)[#set text(size:.935em)
  #set par(leading:bi(.74em,.65em),spacing:.86em)
  #it]
#let A=bi("问题与模型","QUESTION AND MODEL")
#let B=bi("零点与质量","ZEROS AND MASSES")
#let C=bi("自旋与相互作用","SPIN AND INTERACTIONS")
#let D=bi("从散射读数反推","INVERSE EXPERIMENT")
#let E=bi("检验与边界","CHECKS AND LIMITS")
#let R=bi("推导与文献","DERIVATIONS AND SOURCES")

#cap(bi("物理随笔    /    第五篇       ·       研究手稿，未经同行评议","PHYSICS NOTES    /    05       ·       NOT PEER REVIEWED"),size:9.2pt,bold:true,fill:sea)
#v(10pt)
#block(width:100%)[#set par(leading:.56em,justify:false)
  #cap(if zh {title} else {[Can scattering zeros identify \ a string state?]},size:bi(24pt,22.2pt),fill:ink,bold:true)]
#block(above:6pt,below:12pt)[#cap(bi("从开超弦的四点散射反推质量、自旋和耦合","Mass, spin and coupling information in four-particle open-string scattering"),size:10.75pt)]
#pic("resonance",bi("图 1　左图为归一化留数的公共多项式，右图在还原偏振因子后投影。橙色柱对应唯一的最高自旋表示。","Fig. 1   The common residue polynomial and the spin projection after restoring the helicity factor. The orange bar comes from one highest-spin representation."))
#compact[
#bi[一个从未出现过的散射零点，能不能标出一个基本粒子？在开超弦的树图模型里，第六层首次出现的两个零点单独给出负的自旋权重。补回低层信息后，所有零点一起决定了一个自旋 7 态与两个规范玻色子的相对耦合。本文给出一组让质量平方等间隔的充分条件，再把质量表藏起来，从交叉通道的合成振幅反推出前十六层。误差实验表明，准确识别高层需要极高精度。][Can a new angular zero identify a particle? In an open-superstring tree amplitude, the two new zeros at level six give a negative spin weight when taken alone. Together with the inherited zeros and the helicities, they determine a relative coupling of a spin-seven state to two gauge bosons. We give sufficient conditions for equally spaced squared masses and recover sixteen poles from synthetic crossed-channel amplitudes. Small input errors sharply limit this inversion.]
]
#block(width:100%,above:12pt,below:11pt,fill:rgb("edf6f4"),inset:9pt)[
#set align(center)
#set par(leading:.56em)
#grid(columns:(1fr,1fr,1fr),column-gutter:6pt,
  [#cap(sec(17,"第六层的粒子","The level-six state"),bold:true,size:9.7pt) \ $J=7$],
  [#cap(sec(28,"两种耦合估计","Two coupling fits"),bold:true,size:9.7pt) \ $W_6=162/5005$],
  [#cap(sec(36,"最少选向数","Directions at level six"),bold:true,size:9.7pt) \ $6+15=21$])]
#fine[#bi[博客作者提出问题与灵感。文献检索、推导、计算、绘图和中英文写作由 OpenAI Codex 完成。欢迎讨论、复算和纠错。][The blog author proposed the question. OpenAI Codex researched the literature, developed the arguments, ran the calculations, made the figures and wrote both editions. Corrections are welcome.]]

#titleblock(1,A,"三种不同的“拆不开”","Three meanings of an indivisible signal")
#bi[假如只给你一段共振的角分布，有几个方向的信号完全消失。把以前见过的零点划掉，剩下的部分能否独自代表一个粒子？][Imagine a resonance whose signal vanishes in several directions. Cross out every zero seen at an earlier resonance. Could what remains stand for a particle on its own?]

#bi[这个问题有三种读法。把零点的位置写成最简分数，是在做算术。把一个振动态拆到不能再分的旋转表示，是在辨认自旋。把许多能量读数化成一个简单极点，是在识别一个质量。三件事可以发生在同一条散射曲线上。][There are three questions here. Reducing a fraction is an arithmetic operation. Decomposing vibrations into irreducible representations of rotations identifies spins. Resolving a single simple pole in energy identifies a mass. All three operations can be performed on the same scattering data.]

#tag[#bi[最具体的结果在 #next(17)。取一对指定颜色和相反螺旋度的规范玻色子。第六个有质量的共振层里，有一个可以单独辨认的自旋 7 态，质量为 $sqrt(6) M_"s"$。它的三点振幅大小为 $0.62323 g M_"s"$。两个尺度 $M_"s"$ 与 $g$ 均需外部标定。][For a concrete answer, see #next(17). A specified pair of gauge bosons with opposite helicities selects a single spin-seven copy at the sixth massive level. Its mass is $sqrt(6) M_"s"$ and its three-point amplitude has magnitude $0.62323 g M_"s"$. The string mass scale $M_"s"$ and gauge coupling $g$ need separate calibration.]]

#sub("可以从三处开始读","Three routes through the calculation")
#bi[想知道素数去了哪里，从 #next(7) 开始。想先看一次抹掉质量公式的推导，读 #next(9) 至 #next(13)。想检验程序会不会照抄输入，从 #next(22) 开始。公式里的所有质量都在自然单位 $ℏ=c=1$ 下书写。][Start at #next(7) for primes, §§9–13 for a conditional derivation with the mass formula removed, or #next(22) for a test that withholds the mass list from the code. We use $ℏ=c=1$ throughout.]

#bi[本文用到的输入是弦论的解析公式和据此生成的数值。没有使用粒子实验数据，也没有把某条共振指定为电子或其他已知粒子。][All inputs are analytic formulae and calculated numbers. We use no collider events and associate no resonance with an observed particle.]

#sub("本文的符号","A short notation guide")
#tbl((.72fr,3.7fr),
  [#bi("记号","Symbol")],[#bi("读法","Meaning")],
  [$mu_n$],[#bi("第 n 层质量的平方，取平方根才是质量","Squared mass at level n. Take its square root for mass.")],
  [$F_n$],[#bi("去掉常数与外态偏振因子后的角留数","Angular residue with the external helicity factor removed.")],
  [$W_n$],[#bi("相反螺旋度中最高自旋的前向权重","Leading-spin share of the opposite-helicity residue.")])
#titleblock(2,A,"先给弦选一个家","A concrete string background")
#bi[在平直十维的 IIB 型弦论中放一叠重合的 D3 膜。开超弦两端落在膜上。沿膜的三个空间方向加上时间，正好容纳一次四维散射。取弱耦合、零分离、无额外紧化的定向开弦。忽略膜的反作用，只算世界面为圆盘的最低阶过程。#cite(17)][Place coincident D3-branes in flat ten-dimensional type IIB string theory. The endpoints of an oriented open superstring lie on the branes. Three spatial directions and time support four-dimensional scattering. Work at weak coupling with zero separation, no further compactification and negligible backreaction. Keep the disk, the leading order in the open-string expansion.#cite(17)]

#bi[两端的标签可以合成一个矩阵，叫作 Chan–Paton 矩阵。它扮演规范理论的颜色标签。下文的颜色属于这个模型，未与强相互作用的真实色荷作鉴定。][The endpoint labels assemble into a Chan–Paton matrix. Its components play the role of gauge colour. We do not identify this model colour with QCD colour.]

#sub("量子化给出的正向答案","The forward answer from quantisation")
#bi[在给出时空玻色子的 Neveu–Schwarz 扇区，玻色振子有整数模，世界面费米振子有半整数模。GSO 投影在这里保留奇数个费米振子的态。#cite(1)#cite(2) 写 $N_B$ 和 $N_F$ 为按模号加权的占据数之和。][In the Neveu–Schwarz sector, which supplies spacetime bosons, bosonic modes have integer labels and world-sheet fermions have half-integer labels. Here the GSO projection keeps an odd number of fermionic excitations.#cite(1)#cite(2) Let $N_B$ and $N_F$ be sums of occupations weighted by their mode numbers.]

$ n=N_B+N_F-1/2, quad mu_n=M_n^2=n / alpha', quad M_"s"=1/sqrt(alpha'). $

#bi[这里 $n=0$ 是无质量层。之后 $n=1,2,...$ 都是单根弦的激发层。一根弦可以同时激发几个模式。一个能级也可以容纳许多种粒子。][Here $n=0$ is massless. Every $n=1,2,...$ labels excitations of a single string. Several oscillators can be excited at once. Many particle species can occupy one level.]

#tag[#bi[举个最小例子。在 $n=0$，一个半整数模 $psi_(-1/2)$ 就用完了振子预算。沿膜的两个偏振给规范玻色子，垂直膜的六个偏振给标量。再加一次基频玻色振动，质量平方增加 $1/alpha'$。][For $n=0$ a single half-integer mode $psi_(-1/2)$ uses up the oscillator budget. Two brane polarisations give a gauge boson and six transverse ones give scalars. Adding one fundamental bosonic excitation raises the squared mass by $1/alpha'$.]]
#fine[#bi[上式留作核对。第二部分将撤去等间隔假设，第四部分的数值反推程序也不接收这张质量表。][We keep this formula for validation. Section 9 drops equal spacing, and the numerical inverse in §22 never receives this list of masses.]]

#titleblock(3,A,"把自旋也数进去","Counting spins before scattering")
#bi[先固定一个端点矩阵。光锥规范留下八个横向方向。在膜上的一个旋转平面内，两个圆偏振的角动量投影为 $+1,-1$，另六个方向的投影为零。用变量 $y$ 记录投影，用 $u$ 记录两倍的振子能级。#cite(1)][There are eight transverse directions in light-cone gauge for a fixed endpoint matrix. A rotation in the brane plane gives projections $+1,-1$ to two circular polarisations and zero to six internal directions. Track this projection with $y$ and twice the oscillator level with $u$.#cite(1)]

$ Z(u,y) = product_(a in W) product_(k>=1) (1+y^a u^(2k-1))/(1-y^a u^(2k)), $
$ W=(1,-1,0,0,0,0,0,0). $

#bi[读取 $u^(2n+1)y^m$ 的系数 $c_(n,m)$。奇次幂自动实现上述投影。一个质量非零的自旋 $J$ 表示，对从 $-J$ 到 $J$ 的每个投影各贡献一次。因此自旋 $J$ 的份数可以直接相减得到。][Take the coefficient $c_(n,m)$ of $u^(2n+1)y^m$. Odd powers select the desired sector. Each massive spin-$J$ copy contributes once at every projection from $-J$ through $J$. Subtraction therefore gives its multiplicity.]

$ d_(n,J)=c_(n,J)-c_(n,J+1), quad n>=1. $

#tbl((.7fr,1fr,1fr,1fr,1fr,1fr),[$n$],[1],[2],[3],[5],[6],
  [#bi("态","States")],[128],[1152],[7680],[200448],[855552],
  [#bi("份","Copies")],[70],[546],[3250],[72300],[290000])
#bi[第一层就有 42 个自旋 0、27 个自旋 1 和一个自旋 2 的表示。数偏振便是 $42+3 dot 27+5=128$。表中只计玻色态，未计 Ramond 扇区。][Already at level one there are 42 scalars, 27 vectors and one spin-two copy. Counting polarisations gives $42+3 dot 27+5=128$. The table includes only bosonic states and excludes the Ramond sector.]

#tag[#bi[也可以直接数。振子级数 $3/2$ 可以用一个 $3/2$ 模、一个 1 模加一个 $1/2$ 模，或三个偏振不同的 $1/2$ 模来凑。结果是 $8+8 times 8+binom(8,3)=128$。][Count again at oscillator level $3/2$. Use one mode of $3/2$, a mode of 1 paired with a mode of $1/2$, or three different polarisations of mode $1/2$. This gives $8+8 times 8+binom(8,3)=128$.]]
#fine[#bi[在 #src("oscillators") 中以整数多项式逐项相乘。#data("multiplicity") 给出前 24 层的逐自旋计数。][The integer products in #src("oscillators") give the first 24 levels in #data("multiplicity").]]

#titleblock(4,A,"先让原来的猜想吃一次亏","What happens to the divisor signal?")
#bi[最初的灵感来自一个确实成立的等式。玻色弦有 24 个横向振子方向。忽略零点能的平移，用 $v$ 标记总级数。取对数，再求导，乘法里的约数就显现出来。][The starting idea has a precise origin. A bosonic string has 24 transverse oscillator directions. Suppress the shift of the ground energy and mark oscillator level by $v$. A logarithmic derivative exposes divisibility.]

$ Z_24=product_(k>=1) (1-v^k)^(-24), quad
  [v^n] (v partial_v log Z_24)/24 = sum_(d divides n) d = sigma_1(n). $

#bi[对 $n>=2$，读数恰为 $n+1$ 当且仅当 $n$ 为素数。原因很朴素，合数的 1 和自身之间至少还夹着一个约数。把实验移到第 3 节的超弦会怎样？][For $n>=2$ the reading is $n+1$ exactly at primes. Every composite supplies an additional divisor. What happens if we repeat this test with the superstring of §3?]

$ Z_"NS"(v) = sum_(n>=0) sum_m c_(n,m) v^n
  = 8 product_(k>=1) ((1+v^k)/(1-v^k))^8 . $

#bi[这里用了投影后两扇区态数相等的恒等式，取文献总数的一半。#cite(1) 分子的对数抵消了分母中偶数次重复的贡献。][We use the equality of the projected bosonic and fermionic counts and take half the published total.#cite(1) In the logarithm, the numerator cancels even repetitions in the denominator.]

$ R_n=[v^n](v partial_v log Z_"NS")/16
    =sum_(d divides n, n slash d in 2 ZZ+1) d = sigma_1(n)-sigma_1(n/2). $

#bi[非整数处把 $sigma_1$ 定为零。于是 $R_(2n)=2R_n$。第二层的读数变成 2，第六层从 12 变成 8。第五层的读数仍然是 6，态数却从 176256 变成 200448。][Set $sigma_1$ to zero at non-integers. Then $R_(2n)=2R_n$. At level two we get 2. At level six, 12 becomes 8. Level five retains the reading 6 while its state count changes from 176256 to 200448.]

#tag[#bi[仍可用 $sigma_1(n)=R_n+sigma_1(n/2)$ 递推找回约数和。但同一个算术读数可以容纳完全不同的粒子谱。下一步让弦实际发生散射。][The recursion $sigma_1(n)=R_n+sigma_1(n/2)$ recovers the divisor sum. Identical arithmetic readings can accompany different spectra. We now let the strings scatter.]]

#titleblock(5,A,"要读的是峰的位置和形状","Where is the pole, and what is its shape?")
#bi[让两束无质量规范玻色子迎面相撞。在质心系里，$sqrt(s)$ 是总能量，$t$ 记录动量转移，$theta$ 是一束出射粒子相对入射方向的夹角。以下不再用 $u$ 记录振子。][Collide two massless gauge bosons. In the centre-of-mass frame $sqrt(s)$ is the total energy, $t$ measures momentum transfer and $theta$ is the deflection angle of a chosen outgoing particle. We now use $u$ for the third invariant.]

$ s+t+u=0, quad z=cos theta, quad x=(1-z)/2=-t/s, quad a=M_"s"^2. $

#bi[先选一个以 $s,t$ 为相邻通道的循环排序。圆盘上的四点振幅等于相应的杨–米尔斯树图振幅乘以下列形状因子。这里沿用 Feng 与 Taylor 的约定，并按相邻通道给因子重命名。#cite(3)][Choose a cyclic order with adjacent channels $s,t$. The disk amplitude is the corresponding Yang–Mills tree amplitude times a form factor. We follow Feng and Taylor, labelling the factor by the adjacent invariants.#cite(3)]

$ V(s,t)=(Gamma(1-s/a) Gamma(1-t/a))/(Gamma(1-(s+t)/a)). $

#bi[在入射与出射各自同螺旋度的弹性通道，去掉固定相位、颜色和整体常数后，树图是 $(s/t)V$。靠近第 $n$ 个有质量极点，定义][For elastic scattering with equal helicities in each pair, strip a fixed phase, colour and overall constants. The result is $(s/t)V$. Near massive pole $n$ define]

$ s/t V(s,t) = (mu_n F_n(z))/(s-mu_n)+O(1), quad F_n(1)=1. $

#tag[#bi[留数是把振幅乘以 $s-mu_n$ 后再取极限剩下的量。极点位置给出质量，留数随角度的变化则反映自旋和耦合。文中“零点”均指这个角函数的零点。][The residue is what survives after multiplying by $s-mu_n$ and taking the limit. Pole location gives a mass. Angular dependence carries spins and couplings. Our zeros refer to the angular residue.]]

#fine[#bi[树图给出零宽极点。先固定 $t$ 取留数，再连续延拓到正前方。其余通道和正则项可能在留数为零时仍有贡献。实际总截面还要处理颜色、偏振、线宽和背景。][Tree poles have zero width. Take the residue at fixed $t$ before continuing to the forward direction. Regular terms and other channels can survive a residue zero. A measured cross section also involves colours, polarisations, finite widths and backgrounds.]]

#titleblock(6,A,"一条积分如何藏起整座谱","How one integral hides a tower")
#bi[把 $s,t$ 取成 $-b,-q$，其中 $b,q>0$ 都有质量平方量纲。此时 $u=b+q>0$。只保留已选排序的形状因子，允许一个未知的常数标定 $C>0$。由欧拉积分，][Take $s=-b$, $t=-q$ with both $b,q>0$ in units of mass squared. Then $u=b+q>0$. Retain the selected ordered form factor with an unknown scale $C>0$. Euler's integral gives]

$ G(b,q)=C V(-b,-q)=C q/a integral_0^1 v^(b/a) (1-v)^(q/a -1) dif v. $

#bi[展开最后一个因子，逐项积分。$q>0$ 时各积分的绝对值可求和，非终止情形的尾项为 $O(n^(-1-q/a))$。][Expand the last factor and integrate. The absolute integrals are summable for $q>0$, with a non-terminating tail of order $O(n^(-1-q/a))$.]

$ p_n(q)=[v^(n-1)](1-v)^(q/a -1)= product_(j=1)^(n-1) (1-q/(j a)), $
$ G(b,q) = C q sum_(n>=1) p_n(q)/(b+mu_n), quad mu_n=n a. $

#bi[令 $b=-s$，分母抵消一个负号，得到 $V$ 的留数 $t p_n(-t)$。在极点处 $-t=mu_n x$，于是 $F_n(z)=p_n(mu_n x)$。空乘积为 1。][Put $b=-s$. The sign of the denominator gives residue $t p_n(-t)$ for $V$. At the pole $-t=mu_n x$, so $F_n(z)=p_n(mu_n x)$. An empty product is one.]

#sub("一次真的相消","An explicit cancellation")
#bi[也可从 $exp((1-q/a) sum_(m>=1) v^m/m)$ 取系数。当 $n=5,q=2a$ 时，4 的五种分拆依次给出][Equivalently extract coefficients of $exp((1-q/a) sum_(m>=1) v^m/m)$. At $n=5,q=2a$ the five partitions of four give]

$ underbrace(-1/4,4) + underbrace(1/3,3+1) + underbrace(1/8,2+2) - underbrace(1/4,2+1+1) + underbrace(1/24,1+1+1+1)=0. $

#fine[#bi[这些有正有负的项来自展开振幅。第 3 节数态时，每个物理态都贡献正的份数。$q=0$ 必须直接取 $G(b,0)=C$，不能把零代进无穷和的每一项。][These signed terms expand an amplitude. Each physical state in §3 contributed positively. At $q=0$ take $G(b,0)=C$ directly. Setting $q$ to zero term by term would give the wrong limit.]]

#titleblock(7,B,"一个零点最早出现在哪一层？","When does an angular zero first appear?")
#bi[由第 6 节，$F_n$ 在 $x=k/n$ 处为零，$1<=k<n$。把 $k/n$ 约成 $j/d$。它在第 $m$ 层出现的条件是 $m j/d$ 为整数，即 $d$ 整除 $m$。所以首次出现的层号就是 $d$。][By §6, $F_n$ vanishes at $x=k/n$ for $1<=k<n$. Reduce $k/n$ to $j/d$. The same zero occurs at level $m$ exactly when $m j/d$ is integral, or when $d$ divides $m$. Its first level is $d$.]

#pic("nodes",bi("图 2　横坐标是由角度算出的 x。第三层的 1/3 到了第六层又出现。第五层的四个零点都是新的。","Fig. 2   The horizontal axis is the angular variable x. The zero at 1/3 returns at level six. All four zeros at level five are new."),wide:91%)

#bi[把首次出现在第 $d$ 层的因子放在一起，统一在 $x=0$ 归一化。][Group factors by their first level, normalising at $x=0$.]

$ B_d(z)=product_(1<=j<d, gcd(j,d)=1) (1-d x/j), quad
 F_n(z)=product_(d divides n, d>1) B_d(z). $

#bi[新零点有 $phi(n)$ 个。对 $n>=2$，全部都是新的当且仅当 $n$ 为素数。这里的“不可分解”限于无法从低层继承。每个 $B_d$ 在有理数上仍可拆成一次因子。][There are $phi(n)$ new zeros. For $n>=2$ all zeros are new exactly for prime $n$. Here “indivisible” means absent at earlier levels. Each $B_d$ still splits into linear factors over the rationals.]

#titleblock(8,B,"把上一次的矩阵接上来","An arithmetic dictionary for the zeros")
#bi[用整数矩阵的两行生成指数为 $n$ 的子格。据此可列出环面连通无分支覆盖的等价类。固定基底后使用行 Hermite 标准形。#cite(4)#cite(5)][Use the rows of an integer matrix to generate an index-$n$ sublattice. These classify connected unbranched covers of a fixed torus. Choose a basis and use row Hermite form.#cite(4)#cite(5)]

$ H=mat(A,B;0,D), quad A D=n, quad A,D>0, quad 0<=B<D. $

#bi[共有 $sum_(D divides n)D=sigma_1(n)$ 个。现在给 $k/n$ 做一个标记，问有多少矩阵满足 $H(k,0)^top equiv 0 mod n$。第一行要求 $n$ 整除 $A k$，恰好等于要求 $D$ 整除 $k$。][There are $sum_(D divides n)D=sigma_1(n)$ matrices. Mark $k/n$ by asking how many satisfy $H(k,0)^top equiv 0 mod n$. The first row requires $n$ to divide $A k$, equivalent to $D$ dividing $k$.]

$ N(n,k) = sum_(D divides gcd(n,k)) D=sigma_1(gcd(n,k)). $

#tag[#bi[恰好一个矩阵接受标记，当且仅当零点是新的。第六层的五个读数为 $1,3,4,3,1$。第 16、17 节将用这样的筛选结果计算自旋矩和耦合。][Exactly one matrix accepts the mark if and only if the zero is new. At level six the readings are $1,3,4,3,1$. Sections 16 and 17 will use this selection to compute a spin moment and a coupling.]]

#bi[例如 $k=2$ 时，$D$ 可取 1、2。前者只有 $B=0$，后者有 $B=0,1$，故标记数为 3。这里没有按覆盖的自同构群大小加权。][For example at $n=6,k=2$, take $D=1,2$. There is one choice of $B$ in the first case and two in the second. This gives three marks. No weighting by cover automorphisms enters.]
#compact[
#bi[另取算术张量几何中矩阵局部秩的极限，#cite(6) 定义本文的分数 $Pi(H)=product_p (("rank"_(FF_p) H)/2)$，每个素数处都除以 2。$n>=2$ 时至少一个素数使秩下降。$n$ 为素数时所有矩阵得 $1/2$。若有两种素因子，至多得 $1/4$。若 $n=p^r,r>=2$，对角矩阵 $"diag"(p,p^(r-1))$ 得零。][Taking the limiting local matrix ranks in arithmetic tensor geometry,#cite(6) define our score $Pi(H)=product_p (("rank"_(FF_p) H)/2)$ with a factor of two in each denominator. For $n>=2$ at least one prime drops rank. Every matrix scores $1/2$ at prime $n$. Two distinct prime divisors give at most $1/4$. At $n=p^r,r>=2$, $"diag"(p,p^(r-1))$ scores zero.]
]
#fine[#bi[矩阵是辅助的算术表示。开弦树图的世界面仍是圆盘。只从覆盖数或秩分数得不到角度到动量之间的动力学关系。][The matrices are an arithmetic representation. The open-string tree world-sheet remains a disk. Neither the cover count nor the rank score supplies a relation between zeros and physical momenta.]]

#titleblock(9,B,"把质量公式遮住","Hide the mass formula")
#bi[第 6 节还有一条可检验的性质。在 $q=r a$ 固定动量转移，所有 $n>r$ 的极点同时消失。用伽马函数的递推式可以直接算出剩余振幅。][There is another testable feature of §6. At fixed transfer $q=r a$, all poles with $n>r$ vanish together. Gamma recursion evaluates what remains.]

$ G(b,r a) = C product_(j=1)^r (j a)/(b+j a). $

#bi[下文称固定 $q$ 后随 $b$ 变化的函数为“一行”。这种在特殊行只剩有限个极点的性质称为层截断，文献已将它用于弦谱的自洽推导。#cite(7) 现在连同伽马函数一起，遮住上式两边的具体数值。][We call the function of $b$ at one fixed $q$ a row. This finite-pole property at special transfers is known as level truncation and has been used to bootstrap string spectra.#cite(7) Now hide the gamma function and the numerical sequences on both sides.]

#sub("条件命题的输入","Inputs to a conditional result")
#bi[设有 $N>=4$ 个依次增大的正质量平方 $mu_n$，还有依次增大的正截断点 $xi_1,...,xi_(N-1)$。以 $xi_1$ 为单位，故 $xi_1=1$。把第 $n$ 个极点的系数写成 $q A_n p_n(q)$，$A_n$ 为非零常数。要求][Take $N>=4$ ordered positive squared masses $mu_n$ and increasing positive transfers $xi_1,...,xi_(N-1)$. Use $xi_1$ as unit so $xi_1=1$. Write the pole numerator as $q A_n p_n(q)$ with constant $A_n eq.not 0$. Require]

$ p_n(0)=1, quad deg p_n<= n-1, quad p_n(xi_j)=0 quad (j<n), $
$ p_n(mu_n-q)=(-1)^(n-1) p_n(q). $

#bi[最后一行是交换出射方向时的奇偶性，已经选定了颜色对称性。次数上限相当于限制这个通道能看到的最高自旋。两者都是额外的物理输入。][The reflection law is the parity of a fixed exchange symmetry under reversing the outgoing direction. The degree bound limits the spin visible in this channel. Both are physical inputs.]

#tag[#bi[结论预告。加上第 12 节的前三行条件后，在这 $N$ 层内，$mu_n=n$ 且 $xi_j=j$。不需要假定其他动量处的振幅形式。][With the first three row conditions in §12, the conclusion is $mu_n=n$ and $xi_j=j$ throughout the specified range. No amplitude formula away from those rows is required.]]

#titleblock(10,B,"根的反射迫使间隔相等","Reflected roots force equal gaps")
#bi[一个次数至多为 $n-1$ 的多项式，已经知道了 $n-1$ 个不同根和原点处的值。因而第 9 节的第一行严格固定][We know $n-1$ distinct roots and the value at the origin of a polynomial of degree at most $n-1$. The first line of §9 fixes it completely.]

$ p_n(q)= product_(j<n, j>=1) (1-q/xi_j). $

#bi[反射把最小的根送到最大的根，把第二小的根送到第二大的根。由第一对得到 $mu_n=1+xi_(n-1)$，包括 $n=2$ 时唯一根被送回自身的情况。再用第二对，][Reflection sends the smallest root to the largest, and the second smallest to the second largest. The first pair gives $mu_n=1+xi_(n-1)$, including the fixed single root for $n=2$. For the next pair,]

$ 1+xi_(n-1)=mu_n=xi_2+xi_(n-2), quad 4<=n<=N. $

#bi[令 $h=xi_2-1>0$。移项后，每个相邻差都等于 $h$。第一层没有根，所以反射管不到它。全部可能解正好是][Put $h=xi_2-1>0$. Rearranging forces every successive difference to equal $h$. The first level has no roots. The complete family is]

$ xi_j=1+(j-1)h, quad mu_1=rho, quad mu_n=2+(n-2)h quad(n>=2). $

#tbl((1fr,1fr,1fr,1fr,1fr,1.1fr),
  [$n$],[1],[2],[3],[4],[5],[$xi_n$],[1],[$1+h$],[$1+2h$],[$1+3h$],[$1+4h$],
  [$mu_n$],[$rho$],[2],[$2+h$],[$2+2h$],[$2+3h$])

#bi[反过来直接代入，根成对关于 $mu_n/2$ 对称，最高次项给出奇偶号。任意 $h>0,0<rho<2$ 都通过检验。若把 $xi_j=mu_j$ 悄悄当成定义，最关键的一步就已经假定了答案。][Conversely these roots pair about $mu_n/2$ and the leading term gives the prescribed sign. Every $h>0$, $0<rho<2$ passes. Defining $xi_j=mu_j$ from the start would already have assumed the key step.]

#tag[#bi[此处已经确定的是第二层往后的质量平方间隔相同。它的数值和第一层的位置还各缺一个条件。][The squared masses are equally spaced from level two onwards. The gap and the location of level one are still free.]]

#titleblock(11,B,"第三层和第六层的重合","A coincidence at levels three and six")
#bi[若能分辨到第六层，图 2 给出一种额外测量。比较第三层的第一个根和第六层的第二个根。它们用同一个角度变量表示，量纲已消掉。][If six levels are resolved, Fig. 2 suggests an extra measurement. Compare the first root of level three with the second of level six in the same dimensionless angular variable.]

$ Delta x=x_(3,1)-x_(6,2)=1/(2+h)-(1+h)/(2+4h)
   =(h(1-h))/((2+h)(2+4h)). $

#pic("crossing",bi("图 3　间隔为正时，两条曲线仅在 h = 1 相交。左端两者也越来越接近，说明有噪声时需要先验下界。","Fig. 3   For positive spacing the curves meet only at h = 1. They also approach one another at the left boundary, which matters with finite errors."),wide:93%)

#bi[因此精确重合强制 $h=1$。若已知 $1/2<=h<=2$，把右边的系数反过来，可把角度读数的误差传给间隔。][Exact coincidence therefore forces $h=1$. If $1/2<=h<=2$ is known, invert the factor multiplying $1-h$ to control errors.]

$ abs(h-1) = (4/h+10+4h) abs(Delta x) <= 20 abs(Delta x). $

#fine[#bi[若只知道两根各自误差不超过 $delta$ 且测量值相等，右边至多 $40 delta$。若允许 $h$ 接近零，接近重合也可能来自极密的谱。这里仍未得到 $rho$。][When the measured roots agree and each error is at most $delta$, the upper bound is $40 delta$. Without a lower bound on $h$, nearly coincident roots can also mean a dense spectrum. This test still leaves $rho$ undetermined.]]

#titleblock(12,B,"再用两次交叉检验","Two crossing checks close the system")
#compact[
#bi[补充一个明确的动力学假设。在 $r=1,2,3$ 三行上，振幅完全由存活的极点给出，不含正则余项。每一行都满足同一个零动量归一化，并在第一列满足交叉对称。][Add a dynamical assumption. On rows $r=1,2,3$, the surviving poles exhaust the amplitude without a regular remainder. Impose the same zero-momentum value in each row and crossing against row one.]

$ G(b,xi_r)=xi_r sum_(n=1)^r (A_n p_n(xi_r))/(mu_n+b), quad
    G(0,xi_r)=C, $
$ G(1,xi_r)=G(xi_r,1). $

#bi[用 $q p_n(q)/xi_n=p_n(q)-p_(n+1)(q)$ 望远镜求和，前两式的解为 $A_n=C mu_n/xi_n$。因 $p_r(xi_r) eq.not 0$，这个三角方程组的解唯一。再将交叉等式两边各自除以 $C$，用 1 减去它们并约去 $xi_r$，得到][Telescoping $q p_n(q)/xi_n=p_n(q)-p_(n+1)(q)$ gives $A_n=C mu_n/xi_n$. Since $p_r(xi_r) eq.not 0$, the triangular system has a unique solution. For each side of the crossing relation, divide by $C$, subtract from one and cancel $xi_r$ to find]

$ sum_(n=1)^r p_n(xi_r)/(xi_n (1+mu_n)) = 1/(rho+xi_r). $

#bi[右边也能在相同的多项式基中展开。把下一式乘以 $rho+q$ 逐项相减，余项正比于 $p_(r+1)(q)$，在 $q=xi_r$ 为零。][Expand the right side in the same basis. Multiplication by $rho+q$ telescopes, leaving a remainder proportional to $p_(r+1)(q)$, zero at $q=xi_r$.]

$ 1/(rho+q)=sum_(n=1)^r p_n(q) (product_(j<n,j>=1) xi_j)/(product_(j=1)^n (rho+xi_j)) quad (q=xi_r). $

#bi[由三角唯一性，$1+mu_n=product_(j=1)^n(1+rho/xi_j)$。第 1 行自动满足，第 2 行以及第 3 行与第 2 行之比分别给出][Uniqueness gives $1+mu_n=product_(j=1)^n(1+rho/xi_j)$. Row one is automatic. Row two and the ratio of rows three and two give]

$ rho^2+(h+2) rho -2(h+1)=0, quad h(1+2h)=3rho. $

#bi[代入并乘以 9 得 $2(h-1)(2h^3+7h^2+15h+9)=0$。正解只有 $h=rho=1$。若已知第 11 节的重合，只需用前两行。这就证明了第 9 节的命题。][Substitution and multiplication by nine give $2(h-1)(2h^3+7h^2+15h+9)=0$. Positivity forces $h=rho=1$. With the coincidence of §11, the first two rows suffice. This proves the claim in §9.]
]
#fine[#bi[恢复量纲后 $M_n=sqrt(n xi_1)$。角度本身无量纲，不能给出 $xi_1$ 的绝对值。][Restoring units gives $M_n=sqrt(n xi_1)$. Angles alone cannot supply the dimensionful $xi_1$.]]

#titleblock(13,B,"少用一个条件会怎样？","What does the second check exclude?")
#bi[令 $h=1/5,rho=4/5,C=1$。这是满足第一条二次方程的另一组数据。用第 12 节给出的有限和在有理数上精确计算。][Take $h=1/5,rho=4/5,C=1$. These numbers satisfy the quadratic constraint. Evaluate the finite sums of §12 exactly in rational arithmetic.]

#tbl((.5fr,.7fr,.7fr,1.15fr,1.15fr,1fr),
 [$r$],[$xi_r$],[$mu_r$],[$G(1,xi_r)$],[$G(xi_r,1)$],[#bi("差","Gap")],
 [1],[1],[$4/5$],[$4/9$],[$4/9$],[0],
 [2],[$6/5$],[2],[$2/5$],[$2/5$],[0],
 [3],[$7/5$],[$11/5$],[$257/720$],[$4/11$],[$-53/7920$])

#bi[这组数据也能通过一项很强的检验。记 $F_n$ 为第 6 节的原始多项式，取 $0<h<=1$ 及 $n>=2$。由比较全部根及归一化可得][The same data pass a substantial extra check. Let $F_n$ be the original polynomial of §6. For $0<h<=1$ and $n>=2$, matching roots and normalisation gives]

$ F_n^((h))(z)=F_n(z/c_n)/F_n(1/c_n), quad c_n=(n h)/(2+(n-2)h)<=1. $

#bi[若 $F_n$ 的勒让德展开非负，伸缩后也非负。原因是 $z partial_z$ 在这组基底中的矩阵元均非负，取 $tau=log(1/c_n)>=0$ 后指数化即得伸缩。分母为正。][Nonnegative Legendre weights stay nonnegative. The matrix of $z partial_z$ in this basis has nonnegative entries. Exponentiation with $tau=log(1/c_n)>=0$ implements the dilation. The denominator is positive.]

$ z P_j'(z) = j P_j(z) + sum_(k=j-2,j-4,...) (2k+1) P_k(z) quad (k>=0). $

#tag(alert:true)[#bi[这是极点和特定行的数据，尚未构成另一套自洽的弦论。即使满足所有截断行，加入 $lambda sin(pi b) sin(pi q)$ 也不改变这些行和留数。完整振幅还需要高能行为等约束。][These are pole and row data only. Even with every row fixed at integer transfers, adding $lambda sin(pi b) sin(pi q)$ leaves those rows and the residues intact. Determining the full amplitude needs further conditions such as growth bounds.]]

#fine[#bi[代码 #src("bootstrap") 另检查了前 30 层的伸缩。表格见 #data("crossing")。][See #src("bootstrap") for dilation checks through level 30 and #data("crossing") for the row test.]]

#titleblock(14,C,"保留能看见共振的颜色","Choose colours that see the resonance")
#bi[回到真正的圆盘振幅。孤立的循环排序便于追踪零点，但要把留数解释为耦合的模方，必须指定同一物理初末态。取两张膜上的 $U(2)$，用泡利矩阵定义 $T^i=sigma_i/2$，再加 $T^0=I_2/2$。归一化为 $"Tr"(T^a T^b)=delta^(a b)/2$。][Return to the disk amplitude. A partial ordering is convenient for zeros. To interpret residues as squared couplings we specify identical physical initial and final channels. Take $U(2)$ on two branes with Pauli generators $T^i=sigma_i/2$ and $T^0=I_2/2$, so $"Tr"(T^a T^b)=delta^(a b)/2$.]

#bi[把具有 $s$ 极点的两个排序相加时，由 $F_n(-z)=(-1)^(n-1)F_n(z)$，奇数层取反对易子，偶数层取对易子。#cite(3) 选择下列两种颜色组合，令两个因子的大小完全一样。][Adding the two orderings with an $s$ pole uses $F_n(-z)=(-1)^(n-1)F_n(z)$. Odd levels select the anticommutator, even levels the commutator.#cite(3) Choose colours so their forward factors agree.]

$ n in 2 ZZ+1: quad {T^1,T^1}=T^0, quad
    4g^2 "Tr"((T^0)^2)=2g^2, $
$ n in 2 ZZ: quad [T^1,T^2]=i T^3, quad
   -4g^2 "Tr"((i T^3)^2)=2g^2. $

#bi[令 $m$ 为两粒子螺旋度差的绝对值。对 $++ arrow.r ++$ 有 $m=0$，对 $+ - arrow.r + -$ 有 $m=2$。两种螺旋度振幅的旋量分子之比给出 $(u/s)^2=((1+z)/2)^2$，略去共同约定下的相位。][Let $m$ be the absolute helicity difference. It is zero for $++ arrow.r ++$ and two for $+ - arrow.r + -$. The ratio of the spinor numerators gives $(u/s)^2=((1+z)/2)^2$ in a common phase convention.]

$ "Res"_(s=mu_n) cal(M)_m = 2 g^2 mu_n ((1+z)/2)^m F_n(z). $

#tag[#bi[只用单张膜上的阿贝尔规范玻色子，对易子为零，整列偶数层都会缺席。即使质量谱一个也没改，散射实验也可以完全漏掉第六层。][On one brane the Abelian commutator vanishes. All even levels drop out of this four-boson probe. Level six can disappear from the experiment with no change to the underlying masses.]]

#titleblock(15,C,"自旋分解能认出多少态？","How many states can a spin fit identify?")
#bi[自旋 $J$ 的中间态旋转一个角度后，投影仍为 $m$ 的振幅由 Wigner 矩阵元 $d^J_(m m)$ 给出。#cite(3) 约去两边的共同因子，得到雅可比多项式展开。][For spin $J$, the rotation amplitude for projection $m$ to return to $m$ is the Wigner element $d^J_(m m)$.#cite(3) Remove its common factor to obtain a Jacobi expansion.]

$ d^J_(m m)=((1+z)/2)^m P_(J-m)^((0,2m))(z), quad
 F_n=sum_(J=m)^(n-1+m) w_(n J)^((m)) P_(J-m)^((0,2m)). $

#bi[弹性极点因子化给出 $2 g^2 mu_n w_(n J)^((m)) = sum_lambda abs(cal(F)_(n J lambda)^((m)))^2$。$lambda$ 遍历该颜色与自旋下可能重合的粒子种类。所有权重非负，且在 $z=1$ 取值可知权重之和为 1。][Elastic factorisation gives $2 g^2 mu_n w_(n J)^((m)) = sum_lambda abs(cal(F)_(n J lambda)^((m)))^2$. The label $lambda$ runs over degenerate species at fixed colour and spin. Each weight is nonnegative. Evaluation at $z=1$ gives unit sum.]

#pic("states",bi("图 4　同一层的自由态份数与两种散射权重。左图的纵轴为对数。一个非零柱可以来自多种粒子。","Fig. 4   Free spin multiplicities on a log scale and two scattering projections. One nonzero bar can represent many species."),wide:94%)

#fine[#bi[第六层有 128971 份自旋 1 表示。同螺旋度通道测到的 $41/140$ 只给出这整个子空间里耦合向量的长度平方，无法区分其中哪些态参与。最高自旋 7 只有一份，情况就不同了。][There are 128971 spin-one copies at level six. The equal-helicity weight $41/140$ fixes the squared length of a coupling vector in that whole subspace. It cannot tell which copies contribute. For spin seven there is only one copy.]]

#titleblock(16,C,"从新零点相加得到自旋矩","Adding new zeros gives a spin moment")
#bi[先取 $m=0$。这时雅可比多项式就是勒让德多项式 $P_J$。用 $P'_J(1)=J(J+1)/2$，只需测量正前方的斜率，便能读出按耦合加权的角动量平方。][For $m=0$ the Jacobi polynomials reduce to Legendre polynomials $P_J$. Since $P'_J(1)=J(J+1)/2$, the forward slope measures a coupling-weighted angular momentum squared.]

$ L_n = sum_J w_(n J)^((0)) J(J+1) = 2 F'_n(1) = n H_(n-1), $
$ H_r=sum_(j=1)^r 1/j, quad I_d=2B'_d(1)=sum_(1<=k<d, gcd(k,d)=1) d/k,
 quad L_n=sum_(d divides n, d>1) I_d. $

#bi[最后一步用的是乘积的求导法则，每个因子在前向都是 1。现在第 8 节数出的矩阵可以直接参与计算，只保留 $N(d,k)=1$ 的标记，把 $d/k$ 加起来。][The last step is the product rule with all forward factors equal to one. To use the matrices in §8, keep the marks with $N(d,k)=1$ and add $d/k$.]

$ L_6 = I_2+I_3+I_6 = 2+9/2+36/5 = 137/10. $

#bi[独立核算。第六层的同螺旋度权重在 $J=1,3,5$ 处依次为 $41/140,9/20,9/35$。加权求和为 $2 dot 41/140+12 dot 9/20+30 dot 9/35=13.7$。][For an independent check, the equal-helicity weights at $J=1,3,5$ are $41/140,9/20,9/35$. Their moment is $2 dot 41/140+12 dot 9/20+30 dot 9/35=13.7$.]

#tag[#bi[对一般 $m$，利用雅可比多项式的前向导数得到 $⟨J(J+1)⟩_m=L_n+m(m+1)$。相反螺旋度把第六层的结果从 13.7 提到 19.7。它改变的是抽样各个自旋的方式。][The forward Jacobi derivative gives $⟨J(J+1)⟩_m=L_n+m(m+1)$. Opposite helicities move the result from 13.7 to 19.7 at level six by changing which spins the probe samples.]]

#bi[第六层有个容易误导人的巧合。对 $d=2,3,6$，同组 $d/k$ 的和恰等于积。对 $d=5$，和为 $125/12$，积为 $625/24$。下一节的乘积公式需要另外证明。][At $d=2,3,6$ each group's sum accidentally equals its product. At $d=5$ the sum is $125/12$ and the product is $625/24$. The product formula in the next section needs a separate argument.]
#fine[#bi[这里 $I_d$ 是一个斜率贡献。第 19 节说明为何不能自动把它解释为另一种粒子的自旋矩。][Each $I_d$ contributes a slope. Section 19 explains why this need not be a spin moment of a separate particle.]]

#titleblock(17,C,"一次能单独认出的相互作用","One coupling that can be isolated")
#bi[在第 $n$ 层要达到投影 $n+1$，唯一的办法是一个最低频率的正圆偏振费米振子，加上 $n$ 个最低频率的正圆偏振玻色振子。费米振子不能在同一模式重复。其他选法都要花更多能级。][To reach projection $n+1$ at level $n$, take one lowest positive-helicity fermionic oscillator and $n$ lowest positive-helicity bosonic oscillators. The fermion cannot be repeated in the same mode. Every alternative costs more level.]

$ 1/sqrt(n!) psi^+_(-1/2) (alpha^+_(-1))^n |0,k⟩. $

#bi[固定端点矩阵后，自旋 $n+1$ 恰有一份。取 $m=2$，比较第 15 节左右两边 $z^(n-1)$ 的系数，公因子 $2^(-(n-1))$ 消去。所有零点都要用到。][For a fixed endpoint generator there is exactly one spin-$n+1$ copy. At $m=2$, compare the coefficients of $z^(n-1)$ in §15. A common $2^(-(n-1))$ cancels. Every zero contributes.]

$ W_n := w_(n,n+1)^((2)) =
  (product_(d divides n,d>1) product_(1<=k<d,gcd(k,d)=1) (d/k))/binom(2n+2,n-1)
 = (n^(n-1) (n+3)!)/((2n+2)!). $

#bi[第六层的分子分成 $2 dot (9/2) dot (36/5)=324/5$ 三组，分母为 2002。选第 14 节的颜色 1、2 和相反螺旋度，中间态颜色为 3。][At level six the numerator groups as $2 dot (9/2) dot (36/5)=324/5$, with denominator 2002. Choose colours 1 and 2 of §14 and opposite helicities. The intermediate colour is 3.]

#tag[
$ M_6=sqrt(6) M_"s", quad J=7, quad W_6=162/5005, $
$ abs(cal(F)_6)^2=2g^2 mu_6 W_6=1944/5005 g^2 M_"s"^2. $
#bi[沿选定轴的三点振幅大小为 $0.62322676 g M_"s"$。模平方无法给出整体相位。][The collinear three-point amplitude has magnitude $0.62322676 g M_"s"$. The overall phase is inaccessible to this square.]
]
#fine[#bi[这里的 $W_n$ 是正前向留数中这一项所占的比例。它和总衰变的分支比、角积分后的截面比例是三个不同的量。][The weight $W_n$ is a fraction of the forward residue. A branching fraction and an angle-integrated cross-section fraction are different observables.]]

#titleblock(18,C,"换一条路，从三点顶角出发","A second route from the three-point vertex")
#compact[
#bi[可以不用四点函数来核对相对强度。在重粒子的静止系，令两个规范玻色子沿 $± z$ 飞出，螺旋度相反。选横向圆偏振后，两者在固定坐标系中平行，各自与所有动量正交，彼此的不取复共轭的点积也为零。Schlotterer 的式 (3.8) 只剩第一项。#cite(8)][Check the relative strength without a four-point function. In the massive rest frame the two gauge bosons travel along $± z$ with opposite helicities. Their transverse circular vectors are parallel in the fixed frame. Their contractions with all momenta and their mutual bilinear dot product vanish. Only the first term in Schlotterer's Eq. (3.8) remains.#cite(8)]

$ cal(A)_n prop n (2 alpha')^((n-1)/2)/sqrt(n!) dot
 phi(e_+,e_+,underbrace(bold(k)","dots","bold(k),n-1)), quad abs(bold(k))=M_n/2. $

#bi[这里 $phi$ 是归一化的自旋 $n+1$ 极化张量。$1/sqrt(n!)$ 来自第 17 节的振子态。从两个投影 $+1$ 开始，每次加一个投影为 0 的自旋 1，耦合到最大自旋。Clebsch–Gordan 系数的平方逐次相乘给出][Here $phi$ is a unit spin-$(n+1)$ polarisation tensor. The $1/sqrt(n!)$ comes from the oscillator norm in §17. Start with two projections $+1$ and add a spin one of projection zero at each step, keeping maximal spin. Multiply the squared Clebsch–Gordan coefficients.]

$ O_n^2=product_(l=3)^(n+1) (l^2-4)/(l(2l-1)), quad
 abs(cal(F)_n)^2/abs(cal(F)_1)^2 = n^2/(n!) (n/2)^(n-1) O_n^2 = n W_n. $

#bi[第六层得到 $O_6^2=16/1001$，强度比为 $972/5005$。最后一个等号可把阶乘展开逐项消去。两条路线共用第一层的归一化与同样大小的颜色因子。][At level six $O_6^2=16/1001$ and the strength ratio is $972/5005$. Expanding factorials proves the last equality. The routes share the level-one normalisation and equal colour magnitudes.]

#sub("一个指定末态的部分宽度","Partial width for a specified final pair")
#bi[固定无序末态 $((1,+),(2,-))$，平均初态的 $2J+1$ 个自旋投影。两种颜色可区分，交换记号不再计一次。用二体相空间公式，#cite(9)][Fix the unordered final pair $((1,+),(2,-))$ and average over the $2J+1$ initial spin projections. The colours are distinct. Count the pair once. Two-body phase space gives#cite(9)]

$ Gamma_"pair" = abs(cal(F)_6)^2/(16 pi (2J+1) M_6), quad
 Gamma_"pair"/(g^2 M_6)= W_6/(120 pi) approx 8.58578 times 10^(-5). $

#bi[其他颜色、螺旋度和其他衰变道均未求和。][No other colours, helicity assignments or decay channels have been summed.]
]

#titleblock(19,C,"新零点能单独代表粒子吗？","Can the new factor stand on its own?")
#bi[取第六层的两个新零点 $x=1/6,5/6$，即 $z=±2/3$。只用这两个根，取最低次数、前向为 1 的多项式。][Take only the two new zeros $x=1/6,5/6$, or $z=±2/3$, at level six. Form the polynomial of lowest degree that equals one in the forward direction.]

$ B_6(z)=(9z^2-4)/5=-1/5 P_0(z)+6/5 P_2(z). $

#pic("sign",bi("图 5　只保留新根时出现负的自旋 0 权重。下方的三方向检验甚至不需要做分波积分。","Fig. 5   Keeping only the new roots gives a negative scalar weight. The three-direction test below does not even require partial-wave integration."),wide:94%)

#bi[同螺旋度弹性留数可写成单位向量间的内积，见第 31 节。选三个两两垂直的方向，内积矩阵的对角元是 1，非对角元都是 $B_6(0)=-4/5$。等权叠加 $(1,1,1)/sqrt(3)$ 给出][An equal-helicity elastic residue is a Gram kernel of unit vectors, as shown in §31. Take three mutually perpendicular directions. The diagonal entries are one and every off-diagonal entry equals $B_6(0)=-4/5$. The equal superposition $(1,1,1)/sqrt(3)$ gives]

$ 1+2 B_6(0)=-3/5<0. $

#tag(alert:true)[#bi[内积的模方和不能为负。即使暂时不要求第六层的奇宇称，单独的 $B_6$ 也不可能是正范数中间态在这个通道的全部归一化留数。这个反例否定了最直接的粒子解释。][A squared norm cannot be negative. Even before imposing level-six parity, $B_6$ cannot be the entire normalised residue of positive-norm intermediate states in this channel. The simplest particle interpretation fails.]]

#titleblock(20,C,"缺的那条信息值多少？","How much does one old zero buy?")
#bi[保留第六层的次数上限和奇宇称，在 $J=1,3,5$ 上设非负权重。只知道 $F(1)=1,F(2/3)=0$ 时，线性方程的全部解为][Keep the level-six degree bound and odd parity. Assign nonnegative weights at $J=1,3,5$. With only $F(1)=1,F(2/3)=0$, the full solution is]

$ (w_1,w_3,w_5)=(7/25+t/20,18/25-21t/20,t), quad 0<=t<=24/35. $

#pic("family",bi("图 6　虚线和点线是允许区间的两个端点，实线是弦论答案。它们穿过同样的橙点，在旧零点处却各不相同。","Fig. 6   Dashed and dotted curves bound the family. The disk curve is solid. All pass through the orange dots but disagree at the inherited zero."),wide:93%)

#bi[这里 $t$ 是自由权重。取第三层已经出现过的 $x=1/3$，也就是 $z=1/3$。这个旧零点只需一个标量读数。][Here $t$ denotes a free weight. Use $x=1/3$, or $z=1/3$, inherited from level three. This requires one additional scalar reading.]

$ F(1/3)=-1/5+7t/9=0 quad ==> quad t=9/35. $

#bi[若该读数的绝对误差至多为 $delta$，其他约束精确，则 $t$ 的误差至多为 $9delta/7$。最高次项给出 $W_6=(18/143)t$。所以只用新根，$W_6$ 可在 $[0,432/5005]$ 变化，补回旧根就锁定 $162/5005$。][With absolute error at most $delta$ in this reading alone, the error in $t$ is at most $9delta/7$. Leading terms give $W_6=(18/143)t$. The new roots permit the entire range $[0,432/5005]$. The old root fixes $162/5005$.]

#fine[#bi[这是对单层、两个对角螺旋度投影的约束。第 32 节证明两个投影都能保持非负，并把不唯一性推广到更高层。][These bounds use single-level diagonal projections. Section 32 proves that both helicity projections stay nonnegative and extends the ambiguity to higher levels.]]

#titleblock(21,C,"再换成闭弦，零点位置完全相同","Closed strings share the zero locations")
#bi[最后做一个物理对照。考虑平直背景下 II 型闭弦的四引力子球面树图。动量和偏振取在四维子空间，入射与出射各自同螺旋度。相同的 $alpha'$ 约定下，闭弦的极点在 $alpha' s/4=n$。归一化的角留数是开弦结果的平方。#cite(10)#cite(11)][As a physical control, take a four-graviton sphere amplitude in flat type II theory. Choose momenta and polarisations in a four-dimensional subspace and equal helicities within each pair. With the same $alpha'$, closed-string poles occur at $alpha' s/4=n$. The normalised angular residue is the square of the open result.#cite(10)#cite(11)]

$ mu_n^("closed")=4n/alpha', quad F_n^("closed")(z)=F_n(z)^2. $

#pic("square",bi("图 7　第五层。闭弦曲线在各根处与横轴相切。同螺旋度通道可见的最高自旋由 4 变为 8。","Fig. 7   At level five the closed curve touches the axis at every root. The largest spin seen in the equal-helicity channel changes from four to eight."),wide:93%)

#bi[两者都在 $x=k/n$ 消失。闭弦的角零点为二重，能量极点仍为简单极点。由正前向斜率，$L_n$ 变成 $2 L_n$。仅记录零点位置、漏掉重数和外态，即使记录了无限多层，也会遇到这两个不同的物理答案。][Both vanish at $x=k/n$. The closed angular zeros are double while energy poles remain simple. The forward slope takes $L_n$ to $2 L_n$. Recording only zero locations, without multiplicity or external states, leaves these two physical answers indistinguishable even across infinitely many levels.]

#fine[#bi[图中的平方是树图留数间的关系。它与把一个振幅取模平方来计算散射概率是两个不同的运算。][Squaring relates two tree residues here. Computing a scattering probability from an absolute square is a separate operation.]]

#titleblock(22,D,"只让程序看见远离共振的读数","Give the inverse only off-pole readings")
#bi[现在做一场数值实验。出题程序 #src("oracle") 知道伽马函数，给它两个正数 $b,q$，它会返回一个实数 $G(b,q)$。答题程序 #src("recover") 只允许向这个函数提问。它能否在完全看不到峰的地方，恢复峰的位置？][The data generator #src("oracle") knows the gamma function. Hand it positive $b,q$ and it returns one real value $G(b,q)$. The inverse module #src("recover") can only query this function. Can it recover the poles without sampling near a single peak?]

#sub("算法知道什么","What the inverse knows")
#bi[它知道要找的是一列简单极点，且在某些未知的转移量上，高层会一起消失。逐层去掉旧极点后，余下项在对应区间需要同号。它使用由此导出的过零规则，但没有收到 $alpha'$、$C$、质量表、截断点、零点分数或任何相邻间隔相等的指令。][It looks for simple poles with simultaneous truncations at unknown transfers. After eliminating lower poles, the tail must have one sign in the relevant interval. The algorithm uses a crossing rule derived from this property. It receives no $alpha'$, $C$, mass list, truncation points, fractional roots or equal-spacing rule.]

#sub("它看到了什么","What it actually sees")
#bi[以任意质量平方单位 $U$ 报数。主扫描使用 $0.25 U<= b<=24 U$，寻找每一行时改变 $q$。这对应所选排序的两个相邻不变量均为负。程序可直接获得剥去颜色和运动学因子的函数值，信息量远多于实验中的无偏振事件计数。][Report numbers in an arbitrary squared-energy unit $U$. The main scan uses $0.25 U<= b<=24 U$ and varies $q$ for each row. Both adjacent invariants of this ordering are negative. Direct values of a colour- and kinematics-stripped function are much richer data than unpolarised event counts.]

#tag[#bi[这次检验的意义是条件可辨识性。已知正向振幅，先问逆运算能否成功。其他从低能信息恢复弦谱的方法见文献 #cite(12)。本文直接在有限转移量上取样。][This is a test of conditional identifiability with a known forward model. For another way to infer a string spectrum from low-energy information see #cite(12). Here samples are taken at finite transfer.]]

#fine[#bi[所有参数、失败判据和代码都公开。实验是可复算的合成数据检验，没有声称双盲。][The parameters, failure criteria and code are public. The data are synthetic, with no double-blind claim.]]

#titleblock(23,D,"先消掉已经知道的峰","Eliminate the poles already found")
#bi[寻找第 $r$ 个极点。假设 $mu_1,...,mu_(r-1)$ 已准确知道。固定 $q$，取 $r-1$ 个不同的正锚点 $b_i$。用方括号表示差商，对 $r$ 个不同输入定义][To find pole $r$, assume $mu_1,...,mu_(r-1)$ are known exactly. Fix $q$ and choose $r-1$ distinct positive anchors $b_i$. Square brackets denote the divided difference on $r$ distinct inputs.]

$ [x_1,...,x_r]f = sum_(i=1)^r f(x_i)/(product_(j eq.not i)(x_i-x_j)). $

#bi[它会把次数低于 $r-1$ 的多项式完全消掉。先乘上已知极点的分母，再取差商。第 1 层没有锚点，直接使用 $G$。][It kills every polynomial of degree below $r-1$. Multiply by the known denominators first and then take this difference. At $r=1$ there are no anchors and the result is simply $G$.]

$ D(b)=product_(j=1)^(r-1) (b+mu_j), quad
 ell(b)=(-1)^(r-1)[b_1,...,b_(r-1),b](D G). $

#bi[低层各项乘完都是至多 $r-2$ 次多项式。对其余每一项，长除法只留下 $D(-mu_n)/(b+mu_n)$。用 $[x_1,...,x_r](1/(dot+mu))=(-1)^(r-1)/product_i (x_i+mu)$ 得][Every lower term becomes a polynomial of degree at most $r-2$. For each remaining term, long division leaves only $D(-mu_n)/(b+mu_n)$. Apply $[x_1,...,x_r](1/(dot+mu))=(-1)^(r-1)/product_i (x_i+mu)$ to get]

$ ell(b)=sum_(n>=r) K_n/(mu_n+b), quad
 K_n=C q (-1)^(r-1) p_n(q) product_(j=1)^(r-1) (mu_n-mu_j)/(mu_n+b_j). $

#tag[#bi[对圆盘模型，$xi_(r-1)<q<xi_r$ 时每个 $p_n,n>=r$ 恰有 $r-1$ 个负因子，所以 $K_n>0$。在 $q=xi_r$，只剩 $K_r$。这里设 $xi_0=0$。][For the disk, each $p_n$ with $n>=r$ has exactly $r-1$ negative factors when $xi_(r-1)<q<xi_r$, so $K_n>0$. At $q=xi_r$ only $K_r$ survives. Set $xi_0=0$.]]

#fine[#bi[差商是有限次线性组合。用第 6 节的绝对收敛性逐项运算，无须单独求和长除法中可能发散的多项式部分。][The difference uses finitely many samples. Absolute convergence in §6 permits termwise elimination without separately summing potentially divergent polynomial parts.]]

#titleblock(24,D,"三个位置如何检验单一质量","Three probes test a single mass")
#bi[若 $ell(b)=K/(mu+b)$，从任意两个位置就能解出 $mu$。现在取三个不同的正位置 $A<B<E$，避开锚点，比较相邻两对算出的量。][For $ell(b)=K/(mu+b)$ any two points determine $mu$. Take three distinct positive probes $A<B<E$ away from the anchors and compare the two adjacent pairs.]

$ m_(A B)=(B ell(B)-A ell(A))/(ell(A)-ell(B)), quad
 Delta=m_(B E)-m_(A B). $

#bi[代入上一节的一般和式。令 $v_n=K_n/((mu_n+A)(mu_n+B))$，$f_n=(mu_n+A)/(mu_n+E)$。得到两个加权平均][Insert the general sum from §23. Put $v_n=K_n/((mu_n+A)(mu_n+B))$ and $f_n=(mu_n+A)/(mu_n+E)$. The estimates are two weighted averages.]

$ m_(A B)=(sum_n v_n mu_n)/(sum_n v_n), quad
 m_(B E)=(sum_n v_n f_n mu_n)/(sum_n v_n f_n). $

#bi[$f_n$ 随质量平方严格递增。通分并把 $i,j$ 与 $j,i$ 两项配对，差的符号就完全显现。][The factor $f_n$ increases strictly with squared mass. Put the difference over a common denominator and pair terms with exchanged indices.]

$ Delta=(sum_(i<j) v_i v_j (mu_j-mu_i)(f_j-f_i))/((sum_n v_n)(sum_n v_n f_n)). $

#tag[#bi[只要还有两个不同质量且所有非零 $K_n$ 为正，$Delta>0$。在区间右端 $Delta=0$，两个估计都等于 $mu_r$。同质量的多种粒子在这个检验中仍只算一个极点。][With two distinct masses remaining and all nonzero $K_n$ positive, $Delta>0$. At the right endpoint $Delta=0$ and both estimates equal $mu_r$. Degenerate species still count as a single pole.]]

#bi[在右端附近，每个 $n>r$ 的项恰有一个公共因子 $1-q/xi_r$。分子中含 $i=r$ 的项是一阶，其余是二阶，故差值从正变负。对圆盘振幅，局部一致收敛由带对数因子的幂律尾界保证。][Near the endpoint every $n>r$ term contains the common factor $1-q/xi_r$ exactly once. Terms with $i=r$ are first order and the rest second order. The gap changes from positive to negative. For the disk the power-law tail, with logarithms for derivatives, gives local uniform convergence.]

#titleblock(25,D,"第六个峰是这样找到的","Locating the sixth pole")
#bi[以第一层为例，直接在三个 $b$ 位置比较。找到第一个过零点后，把恢复的质量平方传给下一层。第六层需要五个公共锚点和三个探针。图 8 用准确的前五个质量画出局部形状，真正的扫描用前面估计出的质量。][For the first pole use three $b$ values directly. Pass the recovered squared mass to the next step. Level six needs five common anchors and three probes. Figure 8 shows the local shape with exact earlier masses for clarity. The actual scan carries forward its estimates.]

#pic("scan",bi("图 8　两对估计在 q = 10.38 U 相交。此时纵坐标给出的质量平方也是 10.38 U。两个相等关系由不同运算得到。","Fig. 8   The two estimates meet at q = 10.38 U. The vertical reading is also 10.38 U. Different operations produce the two coordinates."))

#bi[每试一次 $q$ 要读 $r+2$ 个数。用网格找到变号区间，再二分。对 16 层共作 44706 次函数求值，另计拟合和验证。横轴给出 $xi_r$，纵轴给出 $mu_r$。由第 23 节还能还原原始分式分子的绝对值。][One trial $q$ costs $r+2$ values. Bracket a sign change on a mesh, then bisect. The 16-pole search used 44706 function values, excluding fits and validation. The horizontal coordinate gives $xi_r$, the vertical gives $mu_r$. Section 23 also yields the magnitude of the original pole numerator.]

$ abs(a_(r r))=(mu_r+A)ell(A) product_(j=1)^(r-1)(mu_r+b_j)/(mu_r-mu_j). $

#fine[#bi[圆盘模型在该处有 $abs(p_r(xi_r))=1$，所以 $abs(a_(r r))/mu_r=C$。数值程序并未把它设成已知量。有限网格可能跨过很窄的变号区间。第 24 节的证明没有替任意网格作保证。][For the disk $abs(p_r(xi_r))=1$, so $abs(a_(r r))/mu_r=C$. Its value was withheld. A finite mesh might skip a narrow sign change. The argument in §24 does not certify an arbitrary mesh.]]

#titleblock(26,D,"把截断点和质量故意错开","Force the two coordinates apart")
#bi[揭晓主实验的设置。弦尺度平方为 $1.73 U$，形状因子乘上 $C=0.37$。用 110 位十进制工作精度，二分区间收缩到参考尺度的 $10^(-78)$。结果如下。][The main generator used $M_"s"^2=1.73 U$ and $C=0.37$. Arithmetic carried 110 decimal digits and bisection narrowed the bracket to $10^(-78)$ times the reference scale.]

#tbl((.6fr,1fr,1fr,1.2fr,1.2fr),
 [$r$],[$xi_r/U$],[$mu_r/U$],[$M_r/sqrt(U)$],[$abs(a_(r r))/mu_r$],
 [1],[1.73],[1.73],[1.315295],[0.370000],
 [6],[10.38],[10.38],[3.221801],[0.370000],
 [16],[27.68],[27.68],[5.261179],[0.370000])
#bi[16 个质量平方的最大相对误差为 $2.69 times 10^(-70)$。为防算法只是在抄横坐标，另造了八个不等距极点，给它们七个不同的公共截断点，仍保持第 23 节的符号结构。][The largest relative error in squared mass was $2.69 times 10^(-70)$. To check for copying the horizontal coordinate, we supplied eight uneven poles with seven distinct truncation points, preserving the sign structure of §23.]

#pic("control",bi("图 9　右图为人为构造的对照。第四次过零发生在 6.18，反推的质量平方是 7.63。","Fig. 9   Artificial control on the right. Its fourth crossing occurs at 6.18 and yields a squared mass of 7.63."),wide:88%)

#fine[#bi[这个对照不要求交叉对称。它只检验代码能否区分两个不同的未知数。另有整体改标和单轴伸缩，见 #data("controls")。][The control need not obey crossing symmetry. It tests whether the code can separate two unknowns. See #data("controls") for rescaling and a one-axis stretch as well.]]

#titleblock(27,D,"在物理角区外反推自旋","Infer spin from outside the physical angles")
#bi[现在只把找到的 $xi_r,mu_r$ 交给 #src("tomography")。每行另取 $r$ 个 $b$ 值，解一个柯西矩阵方程，拟合该行的分子系数。每行再留五个位置，仅用于核查。][Pass only the recovered $xi_r,mu_r$ and the sampler to #src("tomography"). Fit each row at $r$ fresh values of $b$ by solving a Cauchy system. Reserve five other points per row for validation.]

$ G(b_i,xi_r)=sum_(n=1)^r a_(n r)/(b_i+mu_n), quad
   a_(n r)/xi_r=C F_n(1-2 xi_r/mu_n). $

#bi[要推第 $n$ 层时，故意只用 $r=n,...,2n-1$ 这 $n$ 行。理想圆盘模型给出 $z<=-1$，没有一个点位于物理角区内部。对这 $n$ 个带符号数拟合至多 $n-1$ 次的勒让德展开。系数和给出前向标定，除以它就得到权重。][For level $n$ use only rows $r=n,...,2n-1$. In the exact disk model these all have $z<=-1$, outside the interior of the physical angular interval. Fit a Legendre expansion of degree at most $n-1$ to the $n$ signed values. Divide by the sum of coefficients, the fitted forward scale.]

#tbl((2.35fr,1.15fr,.6fr),
 [#bi("核查项目","Check")],[#bi("最大误差","Max. error")],[#bi("个数","Count")],
 [#bi("逐行保留读数，相对","Held-out row values, relative")],[$1.63 times 10^(-77)$],[80],
 [#bi("保留的第 2n 行，相对","Extra row 2n, relative")],[$8.70 times 10^(-75)$],[8],
 [#bi("分波系数，绝对","Spin coefficients, absolute")],[$1.78 times 10^(-68)$],[36],
 [#bi("物理角区，绝对","Physical angles, absolute")],[$2.19 times 10^(-54)$],[48])

#bi[前八层各取六个物理角度，直接在 $s/a=n±10^(-27)$ 处用伽马函数求两侧留数近似，再平均以消去奇次误差。这一步没有使用零点乘积。][For each of eight levels test six physical angles. Evaluate the gamma functions at $s/a=n±10^(-27)$, extracting and averaging the two residue estimates to cancel odd errors. This check does not use the root product.]

#tag[#bi[这些小误差衡量算法在特定合成输入上的一致性。把区间外的多项式外推回来，对舍入很敏感。下一节把同一问题再算一遍。][The tiny errors measure consistency for these synthetic inputs. Extrapolating the polynomial back into the physical interval is sensitive to rounding. We repeat the calculation at lower precision next.]]

#titleblock(28,D,"知道哪些根会回来，能省下多少精度？","What is the value of root inheritance?")
#bi[比较两条路线。第一条按第 27 节拟合角分布，再把最高次系数换到 $m=2$ 的基底。第二条直接使用前面量到的截断点是本层所有根这一条件。两条路线都不代入 $mu_n=n a$。][Compare two routes. The first fits an angular distribution as in §27 and converts its leading coefficient to the $m=2$ basis. The second directly uses the assumption that the earlier truncation transfers are precisely all the roots. Neither substitutes $mu_n=n a$.]

$ W_n^("fit")=w_(n,n-1)^((0)) binom(2n-2,n-1)/binom(2n+2,n-1), $
$ W_n^("roots")=1/binom(2n+2,n-1) product_(j=1)^(n-1) mu_n/xi_j. $

#bi[让每次返回的 $G$ 值只保留指定的有效数字，然后重新跑整条反推链。下表给出 $W_6$ 的相对误差。][Round each returned value of $G$ to a fixed number of significant digits and rerun the chain. The table gives relative errors in $W_6$.]

#tbl((1fr,1fr,1.28fr,1.28fr),
 [#bi("有效数字","Digits")],[#bi("找回层数","Levels")],[#bi("角分布拟合","Angular fit")],[#bi("截断位置","Locations")],
 [10],[8],[#bi("行数不足","Too few rows")],[$3.12 times 10^(-6)$],
 [14],[13],[$1.57 times 10^(-3)$],[$3.08 times 10^(-10)$],
 [18],[16],[$8.64 times 10^(-7)$],[$3.18 times 10^(-15)$],
 [24],[16],[$4.45 times 10^(-13)$],[$1.13 times 10^(-19)$])

#bi[若 $mu_n$ 和用到的各 $xi_j$ 的相对误差均至多为 $e<1$，每个比值最多放大 $(1+e)/(1-e)$ 倍。于是][If relative errors of $mu_n$ and each required $xi_j$ are at most $e<1$, every ratio changes by a factor at most $(1+e)/(1-e)$. Thus]

$ abs(hat(W)_n^("roots")/W_n-1)<=((1+e)/(1-e))^(n-1)-1. $

#fine[#bi[这里 $e$ 是找回位置后的误差，不能直接换成仪器误差。角拟合要更多行，却能独立检验零点假设。位置法用更强的先验，仅求最高自旋权重。表中层数沿用第 30 节的 1% 判据，上限为 16。][Here $e$ concerns recovered locations, not instrument accuracy. The fit costs more rows but can check the zero assumption. The location route uses a stronger prior and targets only the leading weight. Counts use the 1% criterion of §30 with a cap of 16.]]

#titleblock(29,D,"误差为什么会迅速放大？","Why the inverse becomes ill-conditioned")
#bi[单独分析一步。已知正确的 $xi_r$ 和先前的全部质量。在圆盘截断行，第 9 节给出 $D(b)G(b,xi_r)=K/(mu+b)$，其中 $mu=mu_r$。取 $r-1$ 个锚点和一对探针，合记为 $x_0,...,x_r$。][Isolate one step with exact $xi_r$ and all previous masses given. At a disk truncation §9 gives $D(b)G(b,xi_r)=K/(mu+b)$, with $mu=mu_r$. Combine the $r-1$ anchors and a probe pair into $x_0,...,x_r$.]

$ v_i=1/(product_(j eq.not i)(x_i-x_j)), quad P=product_i(mu+x_i). $

#bi[把第 24 节的比值交叉相乘，就是说 $(hat(mu)+b)D G$ 的 $r$ 阶差商为零。令各次读数额外乘以 $1+e_i$。用 $sum v_i=0$ 与 $sum v_i/(mu+x_i)=(-1)^r/P$ 可得][Cross multiplying the ratio in §24 says that the order-$r$ difference of $(hat(mu)+b)D G$ is zero. Multiply each reading by $1+e_i$. Using $sum v_i=0$ and $sum v_i/(mu+x_i)=(-1)^r/P$ gives]

$ hat(mu)-mu=(-sum_i v_i e_i)/(((-1)^r)/P+sum_i v_i e_i/(mu+x_i)). $

#bi[若 $abs(e_i)<=epsilon$ 且 $epsilon K_D<1$，定义两个放大系数，有][For $abs(e_i)<=epsilon$ and $epsilon K_D<1$, define two amplification factors to obtain]

$ K_M=P/mu sum_i abs(v_i), quad K_D=P sum_i abs(v_i)/(mu+x_i),
 quad abs(hat(mu)/mu-1)<=(epsilon K_M)/(1-epsilon K_D). $

#bi[交替取正负误差可使分子最大并让分母最小。设采样区间为 $[l,h]$。$K_D$ 恰为在 $-mu$ 处拉格朗日基函数的绝对值之和。对区间上线性缩放的切比雪夫多项式 $T_r$ 应用插值公式，有][Alternating error signs can maximise the numerator while minimising the denominator. On a sampling interval $[l,h]$, $K_D$ equals the sum of absolute Lagrange basis values at $-mu$. Interpolate a rescaled Chebyshev polynomial $T_r$ to obtain]

$ K_D>=abs(T_r((2mu+l+h)/(h-l))). $

#fine[#bi[切比雪夫极值点让各项同号而取等。这里只优化分母的条件数，不能据此断言整条搜索或任意算法的最优性。][At the Chebyshev extrema the terms align, giving equality. This minimises the denominator factor alone. It gives no optimality theorem for the full scan or other algorithms.]]

#titleblock(30,D,"把误差真正加进读数","Perturb the readings and start over")
#bi[在 $0.25 U$ 到 $24 U$ 的切比雪夫极值点，分母放大系数 $K_D$ 从第六层的 927 涨到第十六层的 $5.76 times 10^12$。把上限拉到 $100 U$ 能降低放大系数，但需要更大的动量范围。][With Chebyshev extrema on $0.25 U$ to $24 U$, the denominator factor $K_D$ rises from 927 at level six to $5.76 times 10^12$ at level sixteen. Extending the upper limit to $100 U$ reduces amplification at the expense of transfer range.]

#pic("stability",bi("图 10　左图固定截断点和旧质量。右图在原范围内重跑整条搜索，不给程序正确的旧质量。","Fig. 10   Left, fixed truncation and exact earlier poles. Right, a fresh end-to-end scan in the original range without supplying earlier masses."))

#bi[整链测试把主扫描的每次读数乘以下式，$b,q$ 用 $U$ 作单位，取八个等分相位 $phi=2pi j/8$，$j=0,...,7$。每一层要求 $xi_r$ 和 $mu_r$ 的相对误差都在 1% 以内，第一次失败即停止。][In the end-to-end test multiply each value by the expression below with $b,q$ in units of $U$ and eight phases $phi=2pi j/8$, $j=0,...,7$. Both $xi_r$ and $mu_r$ must be within 1% at each step. Stop at the first failure.]

$ 1+epsilon cos(2b+3q+phi) sin(3b-q+phi/2). $

#bi[相对扰动上限依次为 $10^(-3),10^(-6),10^(-10),10^(-14)$ 时，连续通过的层数分别为 1–2、5–6、9–10、12。最后一组碰到了测试上限。][At relative error caps $10^(-3),10^(-6),10^(-10),10^(-14)$ the runs passed 1–2, 5–6, 9–10 and 12 successive levels. The last group reached the test cap.]

#fine[#bi[八个相位是确定性压力测试，不构成置信区间。另加正则项 $C times 10^(-6) b q/a^2$ 时，真实留数丝毫不变，搜索却只通过一层。定位依赖整个函数的结构。][Eight deterministic phases give no confidence interval. Adding the regular term $C times 10^(-6) b q/a^2$ leaves every true residue intact, yet the search passes just one level. It relies on the full functional structure.]]

#titleblock(31,E,"回到驻波，把方向变成几何","Back to standing waves and geometry")
#bi[取同螺旋度通道。令 $bold(u),bold(v)$ 为单位方向，$Y_(J k)$ 为在球面上正交归一的一组实球谐函数。把每个方向放入一个欧氏空间，以全部可见分波的振幅作为坐标。][Take equal helicities, unit directions $bold(u),bold(v)$ and real spherical harmonics $Y_(J k)$ orthonormal on the sphere. Map each direction into Euclidean space with one coordinate per angular mode.]

$ Phi_(J k)(bold(u))=sqrt((4 pi w_(n J)^((0)))/(2J+1)) Y_(J k)(bold(u)), quad -J<=k<=J. $

#bi[球谐加法定理给出 $Phi(bold(u)) dot Phi(bold(v))=F_n(bold(u) dot bold(v))$。前向值为 1，所以这些向量都在单位球上。两组读数的直线距离满足][The addition theorem gives $Phi(bold(u)) dot Phi(bold(v))=F_n(bold(u) dot bold(v))$. The forward value is one, so these vectors have unit norm. The chord between two readings obeys]

$ norm(Phi(bold(u))-Phi(bold(v)))^2=2(1-F_n(cos theta))=L_n/2 theta^2+O(theta^4). $

#bi[第六层的局部长度倍率为 $sqrt(137/20)$。同螺旋度通道的坐标数为 $3+7+11=21$，与 855552 个玻色偏振态相差很大。这里数的是方向读数张成的空间维数。奇数层只有偶自旋，对径方向的读数又完全相同。][At level six the local length scale is $sqrt(137/20)$. Equal helicities give $3+7+11=21$ independent coordinates, far fewer than the 855552 bosonic polarisations. This counts the span of direction readings. At odd levels only even spins occur, making antipodal directions identical again.]

#compact[#bi[把读数当作张量的站点，欧氏张量几何中两点共享一比特的代价正是这条弦长。#cite(18) 第 19 节的三个假想站点能拼成边长 $sqrt(18/5)$ 的等边三角形，但外接圆半径 $sqrt(6/5)>1$。排除它的是物理归一化带来的单位球约束。][As tensor sites the readings have a two-site shared-bit cost equal to this chord.#cite(18) The three hypothetical sites in §19 form an equilateral triangle of side $sqrt(18/5)$ in Euclidean space. Its circumradius $sqrt(6/5)>1$ violates the unit sphere required by physical normalisation.]]
#sub("可用来复查的第二个矩","A second moment to cross-check")
#bi[记 $X=J(J+1)$。用 $8P_J''(1)=X(X-2)$，从乘积对数的二阶导数得到][Write $X=J(J+1)$. The identity $8P_J''(1)=X(X-2)$ and a second logarithmic derivative of the product give]

$ "Var"_(m=0)(X)= L_n^2 + 2 L_n - 2 n^2 sum_(j=1)^(n-1) 1/j^2. $

#fine[#bi[第六层为 $10971/100$。这里得到的度量属于散射方向的信息空间。动力学中的时空度量是前面选定的平直背景，两者并无自动等同关系。][Level six gives $10971/100$. This metric lives on the space of directional readings. The spacetime metric in the dynamics remains the independently chosen flat background.]]

#titleblock(32,E,"所有不小于六的合数层都留有余地","Every composite level from six is ambiguous")
#compact[
#bi[限定在单层，保留次数、反射奇偶性、前向归一化和所有新根，并要求两个对角通道的自旋权重非负。对 $n>=3$，允许的系数集合的仿射维数是][At one level impose the degree bound, parity, forward normalisation, all new zeros and nonnegative weights in both diagonal channels. For $n>=3$ the affine dimension of the allowed coefficient set is]

$ D_n=floor((n+1)/2)-1-phi(n)/2. $

#bi[第一步。写成 $z^a Q(z^2)$，其中 $a$ 是 $n-1$ 的奇偶余数。每对新根在 $z^2$ 上只给出一个点，再加前向的 1。互异点给出独立的插值条件，故有以上维数。][First write the polynomial as $z^a Q(z^2)$ with $a$ the parity of $n-1$. A new pair fixes one value of $Q$. Add the value at one. Interpolation at distinct points gives independent conditions, yielding the dimension above.]

#bi[第二步。圆盘答案在相应奇偶性的每个勒让德分量上严格为正。文献 #cite(10) 第 4.1 节给出六维时空下的非负 Gegenbauer 展开。最高次系数严格为正，且 $C_j^((3/2))=P'_(j+1)=sum_(k=j,j-2,...) (2k+1)P_k$ 覆盖所有同奇偶的较低阶。因此四维权重位于正区域内部。][Second, all allowed Legendre components of the disk answer are strictly positive. Section 4.1 of #cite(10) gives a nonnegative Gegenbauer expansion in six spacetime dimensions. Its leading term is positive and $C_j^((3/2))=P'_(j+1)=sum_(k=j,j-2,...) (2k+1)P_k$ reaches every lower degree of matching parity. This puts the four-dimensional weights in the interior.]

#bi[第三步。$P_l d^2_(2 2)$ 是两个旋转矩阵元的乘积。耦合角动量后，$d^J_(2 2)$ 的系数为 $abs(⟨l 0,2 2|J 2⟩)^2$，由此另一个通道也非负。][Third, $P_l d^2_(2 2)$ is a product of rotation matrix elements. Coupling angular momenta gives coefficient $abs(⟨l 0,2 2|J 2⟩)^2$ for $d^J_(2 2)$. Hence the other channel stays nonnegative as well.]

#bi[对合数 $n>=6$，$phi(n)<=n-3$。此时下式保留所有条件，同时改变最高次项，因而改变自旋 $n+1$ 的强度。取足够小的 $eta>0$ 即可。][For composite $n>=6$, $phi(n)<=n-3$. For sufficiently small $eta>0$, the following alternatives preserve the constraints and change the top coefficient, hence the spin-$(n+1)$ strength.]

$ F_n(z) ± eta (1-z^2) z^(n-3-phi(n)) B_n(z). $

#bi[素数层和第四层的维数为零。前两层可单独直接检查。这个构造没有要求替代物同时满足不同能级间的交叉关系。][Prime levels and level four have dimension zero. Levels one and two can be checked directly. The alternatives need not satisfy crossing relations between different levels.]
]
#fine[#bi[见 #src("spin_checks") 与 #data("identification")。前 60 层逐项用有理数检查。][See #src("spin_checks") and #data("identification") for rational checks through level 60.]]

#titleblock(33,E,"叠加四种偏振，能多看见多少？","Superpose all four helicity pairs")
#bi[把初态换成几种螺旋度的相干叠加。对固定 $n,J$，每对螺旋度都有一个指向简并态空间的耦合向量。把它们两两作内积，除以 $2g^2 mu_n$。所得矩阵的秩就是这些向量能张成多少个方向。][Prepare coherent superpositions of helicity pairs. At fixed $n,J$, each pair defines a coupling vector into the degenerate species space. Take their Gram matrix divided by $2g^2 mu_n$. Its rank counts the independent directions these vectors span.]

#bi[依次取 $++$, $--$, $+-$, $-+$，记 $a=w_(n J)^((0))$, $b=w_(n J)^((2))$，缺项补零。在第 14 节的颜色下，去掉各自的 Wigner 角函数后得到 #cite(3)][Use $++$, $--$, $+-$, $-+$ in that order. Put $a=w_(n J)^((0))$, $b=w_(n J)^((2))$, setting absent terms to zero. With the colours of §14 and each Wigner function stripped, the matrix is#cite(3)]

$ R_J=mat(a,0,0,0;0,a,0,0;0,0,b,s b;0,0,s b,b), quad s=(-1)^(n+J+1). $

#bi[转成全入射记号，四个螺旋度中必须恰有两个为负，所以若干条目为零。交换末态给出颜色因子 $(-1)^(n-1)$，角函数另给 $(-1)^J$。重选态的相位可改变非对角元的相位，不能改变特征值 $a,a,2b,0$。][With all legs incoming exactly two helicities must be negative. This explains the zeros. Swapping final legs gives colour parity $(-1)^(n-1)$ and a rotation sign $(-1)^J$. Rephasing states may change off-diagonal phases but preserves the eigenvalues $a,a,2b,0$.]

#tbl((1.7fr,1fr,1fr,1fr,1fr,1fr,1fr,1fr,1fr),
  [$n=6$,  $J$],[0],[1],[2],[3],[4],[5],[6],[7],
  [#bi("矩阵秩","Rank")],[0],[2],[1],[3],[1],[3],[1],[1])

#bi[第六层有 12 个独立的自旋表示组合。让入射轴转遍球面，每份表示又给出 $2J+1$ 个偏振。由第 32 节，$a$ 在所有允许奇偶阶上为正，$b$ 在 $2<=J<=n+1$ 上为正。故][Level six has 12 independent spin copies in the image. Rotating the incoming axis spans $2J+1$ polarisations per copy. By §32, $a$ is positive at all allowed parities and $b$ at $2<=J<=n+1$. Thus]

$ sum_J (2J+1) "rank"(R_J)=2 dot (n(n+1))/2 + sum_(J=2)^(n+1) (2J+1)= n(2n+5). $

#fine[#bi[第六层为 102 维。这里算的是可由选定粒子对激发的线性组合，简并子空间内部的基底仍可旋转。][At level six this is 102 dimensions. These are accessible linear combinations. The basis within a degenerate subspace remains arbitrary.]]

#titleblock(34,E,"允许全部无质量超伙伴参加","Let the full massless multiplet participate")
#compact[
#bi[最后扩大允许入射的粒子集合，仍固定颜色。两张重合 D3 膜保留四维 $cal(N)=4$ 超对称，分离为零时这里没有中心荷。每个无质量矢量多重态有 16 个偏振态，包含两个规范偏振、六个标量和八个费米偏振。现在两束粒子都可以任选其中之一。#cite(13)#cite(14)][Finally enlarge the set of incident species at fixed colour. Coincident D3-branes preserve four-dimensional $cal(N)=4$ supersymmetry. Here the central charges vanish. Each massless vector multiplet has 16 states, comprising two gauge polarisations, six scalars and eight fermionic states. Either beam can use all of them.#cite(13)#cite(14)]

#sub("为什么每个方向恰给出 256 维","Why each direction supplies 256 dimensions")
#bi[两粒子总动量是类时的。在静止系，可把超荷归一为八对费米产生湮灭算符，满足 $lr({a_i,a_j^dagger})=delta_(i j)$。不可约空间 $S$ 有 $2^8=256$ 维。两个不同动量模式的入射空间正好有 $16^2=256$ 维，所以只有一份 $S$。][The pair has timelike total momentum. In its rest frame the supercharges reduce to eight fermionic oscillator pairs with $lr({a_i,a_j^dagger})=delta_(i j)$. An irreducible space $S$ has dimension $2^8=256$. Two distinct incoming momentum modes have $16^2=256$ states, exactly one copy of $S$.]

#bi[选取使正螺旋度规范玻色子对成为共同真空的约定。每个入射方向 $bold(u)$ 的三点映射与所有超荷相容。把重态空间写成 $S ⊗ V$ 后，由 Schur 引理，该映射由真空的像唯一确定。][Choose the convention in which the positive-helicity gauge pair is the common vacuum. The three-point map at each direction $bold(u)$ intertwines all supercharges. Write the massive space as $S ⊗ V$. By Schur's lemma the image of the vacuum fixes the entire map.]

$ T_(bold(u)): s ↦ s ⊗ v(bold(u)), quad
  (⟨v(bold(u)),v(bold(w))⟩)/(2g^2 mu_n)=F_n(bold(u) dot bold(w)). $

#bi[第二个等号正是 $++$ 弹性振幅的因子化。由第 31 节，向量 $v$ 张成 $n(n+1)/2$ 维。每份 $S$ 有 128 个玻色态和 128 个费米态。因此整套两体探针能激发的玻色子空间维数为][The second equation is elastic $++$ factorisation. Section 31 fixes the span of $v$ to dimension $n(n+1)/2$. Each $S$ contains 128 bosons and 128 fermions. The bosonic image of the enlarged probe therefore has dimension]

$ 128 dot (n(n+1))/2=64 n(n+1). $

#bi[第一层的 128 个玻色态都在其中。第六层只有 2688 个独立组合，约占 0.314%。把超对称破缺、分离的膜或额外外态纳入后，需要重新推导。][All 128 bosons at level one are reached. Level six has 2688 independent accessible combinations, about 0.314%. Broken supersymmetry, separated branes or further external states require a new analysis.]
]

#titleblock(35,E,"真的需要无穷多个方向吗？","Do we need infinitely many directions?")
#bi[上一节的结论能在有限个方向上实现。令 $d=n-1$，对所有 $i,j>=0$ 且 $i+j<=d$ 的整数对，取单位方向][The span in §34 can be realised with finitely many directions. Set $d=n-1$. For all integer pairs $i,j>=0$ with $i+j<=d$, use]

$ bold(u)_(i j)=(i,j,1)/sqrt(i^2+j^2+1). $

#pic("reach",bi("图 11　第六层的一组构造。右边比较固定颜色下两种入射粒子集合能激发的玻色态维数与自由谱总数。","Fig. 11   An explicit grid for level six. The right panel compares the accessible bosonic dimensions of two fixed-colour probes with the free spectrum."),wide:94%)

#bi[把每个 $l$ 次球谐函数写成齐次调和多项式，再乘以半径的 $d-l$ 次幂。这样恰好张成所有 $d$ 次齐次多项式。去掉方向归一化，限制在第三个坐标为 1 的平面，就得到次数至多 $d$ 的二元多项式。用 $binom(x,k) binom(y,l)$ 为基，按总次数排序，格点取值矩阵是对角为 1 的三角阵。][Multiply the degree-$l$ solid harmonics by radius to the power $d-l$. They span the homogeneous polynomials of degree $d$. Remove direction normalisation and restrict to the plane with third coordinate one. These are bivariate polynomials of degree at most $d$. In the basis $binom(x,k) binom(y,l)$ ordered by total degree, grid evaluation is unit triangular.]

#tag[#bi[所以 $n(n+1)/2$ 个方向足够，每个方向只有一个真空像，也就不能更少。这个最小数针对全部超伙伴可用的情形，要求精确的复振幅和可控的相干叠加。][Thus $n(n+1)/2$ directions suffice. One vacuum image per direction makes this minimal for the full-multiplet probe, with exact complex amplitudes and controllable coherent superpositions.]]

#fine[#bi[#src("visibility") 用整数消元检查前十层。第六层的 21 个顺序主子式都为正，追加第一个方向的对径方向后行列式变为零。][#src("visibility") checks ten levels by integer elimination. All 21 leading minors are positive at level six. Appending the first point's antipode gives zero determinant.]]

#titleblock(36,E,"相同的 21 次选向，结果有多稳？","Twenty-one directions, very different errors")
#bi[第六层还有一种选择。正二十面体的相对顶点给 6 条轴，相对棱的中点再给 15 条。每条轴取一个单位向量。换向只会使内积矩阵 $G_(i j)=F_6(bold(u)_i dot bold(u)_j)$ 的一行和一列同时变号，不改变特征值。][For level six, join opposite vertices of an icosahedron to get six axes, then join midpoints of opposite edges for fifteen more. Pick either unit vector on each axis. Reversing one flips a row and column of $G_(i j)=F_6(bold(u)_i dot bold(u)_j)$ and preserves its eigenvalues.]

#pic("directions",bi("图 12　同一半球的等面积投影。三角网格挤在一角，它最弱的独立方向很容易被误差掩盖。","Fig. 12   Equal-area hemisphere views. The triangular grid clusters in one sector, leaving its weakest combination hard to resolve."))

#compact[
#bi[将 $det(x I-G)$ 略去非零常数后，正二十面体一组的精确结果为][Up to a nonzero constant, the exact characteristic polynomial of the icosahedral set is]

$ (64x-81)^4 (128x-81)^5 (16000x^2-27954x+6561)^3 $
$ times (32000x^2-80342x+29889)^3. $

#bi[最小特征值 $tau approx 0.27938$。每项绝对误差至多 $delta$ 时，矩阵误差的算子范数至多 $21delta$。所以即使 $delta=0.01$，仍保证满秩。][The smallest eigenvalue is $tau approx 0.27938$. Entrywise absolute errors of at most $delta$ give operator norm at most $21delta$. Full rank survives even at $delta=0.01$.]

#bi[三角网格则有 $tau approx 2.99 times 10^(-7)$。矩阵 $(G-tau I)/(1-tau)$ 仍半正定且对角为 1，却已降秩，每项改动小于 $3 times 10^(-7)$。这是只依靠内积数据时的误差分析。][For the grid $tau approx 2.99 times 10^(-7)$. The matrix $(G-tau I)/(1-tau)$ is positive semidefinite with unit diagonal but has lost rank. Every entry changes by less than $3 times 10^(-7)$. This tests inference from Gram data alone.]
]
#fine[#bi[#src("design") 在含黄金比的二次整数环中核对特征多项式。这里没有主张这种选向最优。][#src("design") checks the polynomial over the integer ring generated by the golden ratio. We claim no optimality.]]

#titleblock(37,E,"哪些是已知结果，哪些是这里的推演？","What was assumed, and what was inferred?")
#sub("文献和物理输入","Established ingredients")
#bi[开弦态计数、圆盘振幅、按螺旋度拆出自旋和衰变耦合、投影的正性，以及用截断点约束谱，均有直接文献基础。尤其是从四规范玻色子振幅推断高自旋性质，已有明确计算。#cite(3)#cite(7)#cite(8)#cite(10) 更强的唯一性工作还研究了高能行为、振幅强制出现的零点或六点一致性。#cite(15)#cite(16)][Open-string counting, disk amplitudes, spin and decay projections, positivity and level truncation all have direct precedents. In particular, extracting higher-spin properties from four gauge bosons is established work.#cite(3)#cite(7)#cite(8)#cite(10) Other uniqueness analyses impose high-energy behaviour, required residue zeros or six-point consistency.#cite(15)#cite(16)]

#sub("本文组织和检查的推演","Arguments developed and checked here")
#bi[本文按零点第一次出现的层号组织信息，把矩阵筛选、斜率求和和最高自旋的乘积联系起来。第 9–13 节单列出足够恢复质量比的有限条件。第 19、20、32 节量化抹掉旧零点的损失。后面的数值反推和可激发空间计数检验了两种不同的信息限制。未作首创性认定。][We organised information by the first occurrence of zeros and linked the matrix test to a slope sum and a leading-spin product. Sections 9–13 isolate finite sufficient conditions for mass ratios. Sections 19, 20 and 32 quantify the loss from erasing inherited zeros. The numerical inverse and image-rank calculations address different information limits. We make no priority claim.]

#sub("还差什么","What is still missing")
#bi[去掉振幅相位，只保留有角分辨率和背景误差的事件数，能否给特定的耦合设上下界？高层简并在圈修正下分裂时，哪些组合仍能追踪？这些问题需要额外输入，本文没有求解。][Can event counts alone, with finite angular resolution and background errors, bound a particular coupling after the phases are lost? If loops split the degeneracies, which combinations remain trackable? These questions require further input and remain open here.]

#tag[#bi[最值得保留的直觉是追问每次测量新增了多少独立信息。第六层的两个新根没有单独给出一个粒子。恰好是第三层已经见过的一个旧根，让那次相互作用的强度有了确定答案。][The useful question is how much independent information each reading adds. The two new roots at level six failed to specify a particle. A root already seen at level three fixed the strength of the interaction.]]

#titleblock(38,R,"复算与反驳这篇随笔","How to reproduce and challenge the note")
#bi[在 #link(path)[#text(fill:sea)[#bi("项目目录","the project directory")]] 中下载文件。数值复算仅需 Python 和 mpmath，默认不访问网络。先用下列两条命令检查发布表格。][Download the #link(path)[#text(fill:sea)[project directory]]. Numerical checks need only Python and mpmath. After installation both commands run offline.]

#tag[#raw("python reproduce.py --check",block:true)
#raw("python verify.py",block:true)]

#bi[第一条命令在临时目录重算表格，逐字节比较。第二条检查关键恒等式和留出的读数。排版与绘图的可选环境、误差定义和全部字段见 #link(file+"DATA.md")[#text(fill:sea)[DATA.md]]。][The first command regenerates the tables in a temporary directory for byte comparison. The second checks key identities and withheld readings. See #link(file+"DATA.md")[#text(fill:sea)[DATA.md]] for optional rendering dependencies, error definitions and columns.]

#sub("三项可直接推翻结论的检查","Three ways to try to falsify the calculation")
#compact[
#bi[一、从 #data("nodes") 提取 $n=6$ 的五个有理数，按第 17 节直接算 $W_6$。比较 #data("leading") 的三点顶角结果。验证到第 60 层时只用分数，不设浮点容差。][1. Read the five level-six fractions from #data("nodes"), compute $W_6$ using §17 and compare with the vertex calculation in #data("leading"). The check through level 60 uses fractions with zero tolerance.]

#bi[二、把 #data("samples") 的截断行当作单独输入，重新解第 24 节的两个比值。表中保存的是定位后的读数。重新寻找过零点须调用生成函数，全部 44706 次询问没有塞进表格。][2. Use the located rows in #data("samples") as separate inputs for the two ratios of §24. These are post-search readings. Repeating the search requires the generator. The table does not contain all 44706 queries.]

#bi[三、检查 #data("ranks") 中每个自旋的可激发份数是否超过第 3 节的自由计数。按 $2J+1$ 加权求和，重建图 11。][3. Check whether any accessible spin multiplicity in #data("ranks") exceeds its free count in §3. Multiply by $2J+1$ and sum to reconstruct Fig. 11.]
]
#sub("数值环境","Numerical environment")
#bi[复算表格使用 Python 3.13.5 与 mpmath 1.3.0。若需另建环境，可先运行 #raw("python -m pip install -r requirements.txt")。][The tables used Python 3.13.5 and mpmath 1.3.0. In a fresh environment use #raw("python -m pip install -r requirements.txt") before running the checks.]
#fine[#bi[中英文版由同一份源码生成。引用编号可跳到文献，文献标题直接链接原文。欢迎把错误、反例和复算记录发到 #link(base+"/issues")[GitHub Issues]。][Both editions share one source. Reference numbers lead to the bibliography and titles link to the papers. Corrections and counterexamples are welcome in #link(base+"/issues")[GitHub Issues].]]

#let refitem(n,authors,name,site,cn,en)={
  let url = if site.starts-with("https") {site} else {"https://arxiv.org/pdf/"+site}
  block(width:100%,above:18pt,below:18pt)[
    #set par(leading:.65em,spacing:.69em,justify:false)
    #grid(columns:(26pt,1fr),gutter:3pt,
      [#cap("["+str(n)+"]",size:10pt,fill:sea,bold:true)],
      [#cap(authors,size:10.65pt,bold:true,fill:slate) \
       #text(size:13.5pt,fill:sea)[#link(url)[#name]] \
       #text(size:bi(12.3pt,12.2pt),fill:ink)[#bi(cn,en)]])
    #label("r"+str(n))
  ]
}
#titleblock(39,R,"原文索引 · 弦谱与算术","Sources · Spectra and arithmetic")
#refitem(1,"D. Lüst, N. Mekareeya, O. Schlotterer & A. Thomson",
"Refined Partition Functions for Open Superstrings with 4, 8 and 16 Supercharges","1211.1018#page=53",
"第 2 节与式 (6.6)。式中 16 的系数包含两个扇区，本文取玻色部分。",
"Section 2 and Eq. (6.6). The factor 16 counts both sectors. We retain the bosons.")
#refitem(2,"B. E. Baaquie & L. C. Kwek",
"Superstrings, Gauge Fields and Black Holes","hep-th/0002165#page=12",
"综述第 3.2 节，Neveu–Schwarz 投影和半整数模约定。",
"Review, §3.2. Neveu–Schwarz projection and half-integer modes.")
#refitem(3,"W.-Z. Feng & T. R. Taylor",
"Higher Level String Resonances in Four Dimensions","1110.1087#page=3",
"第 2 节式 (1)–(25)，附录 A。颜色、螺旋度、留数和 Wigner 矩阵。",
"Section 2, Eqs. (1)–(25) and App. A. Colour, helicity, residues and Wigner functions.")
#refitem(4,"R. Dijkgraaf, G. Moore, E. Verlinde & H. Verlinde",
"Elliptic Genera of Symmetric Products and Second Quantized Strings","hep-th/9608096#page=10",
"第 3.1 节式 (3.7)–(3.10)。环面映射矩阵与自同构因子。",
"Section 3.1, Eqs. (3.7)–(3.10). Torus maps and the automorphism factor.")
#refitem(5,"S. Monni, J. S. Song & Y. S. Song",
"The Hurwitz Enumeration Problem of Branched Covers and Hodge Integrals","hep-th/0009129#page=5",
"式 (2.2)–(2.3)。无分支情形的计数。本文用未加权的等价类数。",
"Eqs. (2.2)–(2.3). We use the unweighted count of unbranched cover classes.")
#refitem(6,"OpenAI",
"Simultaneous adelic comparison and arithmetic tensor geometry",
"https://github.com/openai/math/blob/main/preprints/Simultaneous-adelic-comparison-and-arithmetic-tensor-geometry-December-14-2026/build/main.tex#L83-L105",
"引言第 83–105 行。采用局部秩的极限。标记与分数的组合由本文定义。",
"Introduction, lines 83–105. The local rank limit motivates our own mark and score.")

#titleblock(40,R,"原文索引 · 从散射到粒子","Sources · From scattering to particles")
#refitem(7,"C. Cheung, A. Hillman & G. N. Remmen",
"Bootstrap Principle for the Spectrum and Scattering of Strings","2406.02665#page=2",
"第 2–3 页。公共截断点与交叉关系。其振幅假设和本文的有限行条件不同。",
"Pages 2–3. Level truncation and crossing. Our finite-row hypotheses differ.")
#refitem(8,"O. Schlotterer",
"Higher Spin Scattering in Superstring Theory","1011.1235#page=10",
"式 (2.1)、(3.1)、(3.8)。最高自旋顶角、颜色和两规范玻色子的耦合。",
"Eqs. (2.1), (3.1), (3.8). Leading spin, colour and a two-gauge-boson vertex.")
#refitem(9,"L. A. Anchordoqui, H. Goldberg & T. R. Taylor",
"Decay widths of lowest massive Regge excitations of open strings","0806.3420#page=6",
"式 (15)、(25)–(26)。二体相空间、第一层归一化和双计数。",
"Eqs. (15), (25)–(26). Phase space, level-one normalisation and pair counting.")
#refitem(10,"N. Arkani-Hamed, L. Eberhardt, Y.-t. Huang & S. Mizera",
"On Unitarity of Tree-Level String Amplitudes","2201.11575#page=5",
"式 (1.13)–(1.16) 和第 4.1 节。角分解正性及 II 型闭弦留数。",
"Eqs. (1.13)–(1.16) and §4.1. Positivity and type II closed-string residues.")
#refitem(11,"M. B. Green & C. Wen",
"Superstring Amplitudes, Unitarity, and Hankel Determinants of Multiple Zeta Values","1908.08426#page=18",
"第 3 节式 (3.3) 与第 4 节式 (4.7)–(4.9)。对比开弦和闭弦极点。",
"Eq. (3.3) and Eqs. (4.7)–(4.9). Comparison of open and closed poles.")
#refitem(12,"S.-L. Wan & S.-Y. Zhou",
"Matrix moment approach to positivity bounds and UV reconstruction from IR","2411.11964#page=37",
"第 5.2.1 节。另一种谱恢复方法，从低能矩出发研究 Veneziano 振幅。",
"Section 5.2.1. A different inverse problem using low-energy moments.")

#titleblock(41,R,"原文索引 · 对称性与几何","Sources · Symmetry and geometry")
#refitem(13,"W.-Z. Feng, D. Lüst & O. Schlotterer",
"Massive Supermultiplets in Four-Dimensional Superstring Theory","1202.4466#page=12",
"第 3 节。无中心荷时的超荷代数，无质量和有质量表示。",
"Section 3. Supercharges and massless and massive representations without central charges.")
#refitem(14,"R. H. Boels",
"Three particle superstring amplitudes with massive legs","1201.2655#page=26",
"第 2、4 节及式 (4.54)–(4.55)。超振幅因子化的相关高维先例。第 34 节按四维入射空间重新计数。",
"Sections 2 and 4, Eqs. (4.54)–(4.55). Higher-dimensional precedent for superamplitude factorisation. Section 34 counts the four-dimensional image.")
#refitem(15,"C. Cheung, G. N. Remmen, F. Sciotti & M. Tarquini",
"Strings from Almost Nothing","2508.09246",
"最少零点与高能行为约束下的唯一性问题。",
"Uniqueness with minimal zeros and assumptions about high-energy behaviour.")
#refitem(16,"I. Sung",
"Six-point consistency and uniqueness of the Veneziano amplitude","2609.29919",
"引言和主结果。六点一致性、超对称与色散假设的作用。",
"Introduction and main result. Six-point consistency, supersymmetry and dispersion assumptions.")
#refitem(17,"J. Maldacena",
"The Large N Limit of Superconformal Field Theories and Supergravity","hep-th/9711200#page=3",
"第 2 节。D3 膜上的无质量规范多重态。本文保留有限弦张力，未取退耦极限。",
"Section 2. The D3 massless gauge sector. We retain finite string tension throughout.")
#refitem(18,"OpenAI",
"Euclidean geometry in the asymptotic spectrum of tensors",
"https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L34-L53",
"引言的欧氏代价定理。只用两点共享一比特时的距离公式。",
"Euclidean prices theorem in the introduction. We use its two-site binary wire formula.")
