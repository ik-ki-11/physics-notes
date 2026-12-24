// Two complete editions share equations, figures and bibliography.
#let zh = sys.inputs.at("lang", default:"zh") == "zh"
#let bi(a,b) = if zh {a} else {b}
#let blue = rgb("16374a")
#let ink = rgb("1a303f")
#let soft = rgb("4b6473")
#let teal = rgb("006e68")
#let fire = rgb("b14321")
#let violet = rgb("495287")
#let pale = rgb("edf6f4")
#let gray = rgb("cedcdf")
#let sky = rgb("ecf2f7")
#let redwash = rgb("fff3eb")
#let head = (sys.inputs.at("sans",default:"Arial"),sys.inputs.at("cjk",default:"Hiragino Sans GB"))
#let body = ("Libertinus Serif",sys.inputs.at("serif",default:"Songti SC"))
#let repo = "https://github.com/ik-ki-11/physics-notes/tree/main/geometry-lab"
#let intro = "https://github.com/ik-ki-11/physics-notes/tree/main/standing-wave-notes"
#let title = bi("从驻波到曲率，量子涨落能留下多少引力？","From standing waves to curvature and gravitational backreaction")
#set document(title:title,author:"OpenAI Codex",description:bi("黎曼空间的张量代价与闭宇宙中的量子应力涨落","Tensor prices on Riemannian spaces and quantum stress fluctuations in a closed universe"),date:none)
#let labeltext(it,sz:9pt,c:soft,bold:false) = text(font:head,size:sz,fill:c,weight:if bold {"bold"}else{"regular"},it)
#let rule() = line(length:100%,stroke:.55pt+gray)
#let padzero(n) = if type(n)==str {n} else if n < 10 {"0"+str(n)}else{str(n)}
#set page(paper:"a4",margin:(x:21mm,top:22mm,bottom:20mm),
  header:context {
    let p = counter(page).get().first()
    if p > 1 {
      set par(leading:0pt,spacing:0pt)
      labeltext(bi("驻波、曲率与引力反作用","STANDING WAVES, CURVATURE AND BACKREACTION"),sz:8.3pt,c:blue,bold:true)
      h(1fr)
      labeltext(bi("研究手稿   /   未经同行评议","RESEARCH NOTE   /   NOT PEER REVIEWED"),sz:8pt)
      v(6pt)
      rule()
    }
  },
  footer:context {
    set par(leading:0pt,spacing:0pt)
    rule()
    v(7pt)
    labeltext(link(repo)[OpenAI Codex  ·  #bi("公式、程序与数据","Derivations, code and data")],sz:8.4pt)
    h(1fr)
    labeltext(padzero(counter(page).get().first())+"   /   "+str(counter(page).final().first()),sz:9pt,c:teal,bold:true)
  })
#set text(font:body,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(11.7pt,11.65pt),fill:ink)
#set par(justify:true,leading:bi(.82em,.67em),spacing:bi(1.19em,1.09em),first-line-indent:0pt)
#show math.equation: set text(font:"New Computer Modern Math",size:1.015em)
#show math.equation.where(block:true): set block(above:1.14em,below:1.14em)
#show heading.where(level:1): it => block(above:0pt,below:14.5pt,width:100%)[#labeltext(it.body,sz:bi(18.2pt,17.5pt),bold:true,c:blue)]
#show strong: it => text(font:head,weight:"bold",size:.92em,fill:blue,it.body)
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.84em,fill:teal)
#let sec(no,group,cn,en) = {
  pagebreak()
  block(below:7pt)[#labeltext(group+"    /    "+padzero(no),sz:9pt,c:teal,bold:true)]
  [#heading(level:1,bi(cn,en))#label("s"+str(no))]
}
#let sub(cn,en) = block(above:19pt,below:10pt,width:100%)[#labeltext(bi(cn,en),sz:bi(11.85pt,11.1pt),bold:true,c:teal)]
#let panel(it,warn:false) = block(above:14pt,below:12pt,width:100%,inset:(x:11.5pt,y:10pt),fill:if warn {redwash}else{pale},stroke:(left:2.1pt+(if warn {fire}else{teal})))[#set par(leading:bi(.78em,.58em),spacing:.85em)
  #set text(size:.965em)
  #it]
#let caption(it)=block(above:6pt,below:12pt,width:100%)[#set par(leading:.55em,justify:false)
  #labeltext(it,sz:bi(9.2pt,9pt))]
#let chart(n,w:100%)=block(width:100%,above:8pt,below:0pt)[#align(center)[#image("figures/"+n+bi("-zh.svg","-en.svg"),width:w)]]
#let refc(i) = box[#link(label("r"+str(i)))[#text(font:head,size:8.5pt,fill:teal)[#super(typographic:false)[#text(size:8.25pt)[〔#i〕]]]]]
#let jump(no,cn,en) = link(label("s"+str(no)),text(fill:teal,bi(cn,en)))
#let out(url,body) = link(url,text(fill:teal,body))
#let tbl(cols,..cells) = block(width:100%,above:12pt,below:12pt)[
  #set text(size:10.5pt)
  #set par(leading:.52em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
    fill:(x,y)=>if y==0 {sky}else if calc.odd(y) {none}else{rgb("f5f8f9")},
    stroke:none,inset:(x:5.1pt,y:5.6pt),..cells)
]
#let proof(cn,en) = block(above:9pt,below:10pt)[#set par(leading:.62em)
  #text(size:.94em,fill:soft,bi(cn,en))]
#let A = bi("Ⅰ   黎曼几何","I   RIEMANNIAN GEOMETRY")
#let B = bi("Ⅱ   量子源与几何响应","II   QUANTUM SOURCE AND GEOMETRY")
#let C = bi("Ⅲ   平均与反作用","III   AVERAGING AND BACKREACTION")
#let D = bi("Ⅳ   膨胀试验","IV   EXPANSION TEST")
#let E = bi("附录","APPENDICES")
#let calE = $cal(E)$
#let calA = $cal(A)$
#let calP = $cal(P)$

#block(above:0pt,below:10pt)[#labeltext(bi("计算物理研究随笔     /     双语研究手稿","COMPUTATIONAL PHYSICS     /     BILINGUAL RESEARCH NOTE"),sz:9pt,c:teal,bold:true)]
#rule()
#v(16pt)
#grid(columns:(1fr,51mm),gutter:6pt,align:horizon,
  [#set par(justify:false,leading:.6em)
   #labeltext(bi([从驻波到曲率 \ 量子涨落能留下 \ 多少引力？],[From standing waves \ to curvature and \ backreaction]),sz:bi(26.5pt,24pt),c:blue,bold:true)
   #v(10pt)
   #labeltext(bi([黎曼空间的张量代价与闭宇宙中的量子应力涨落],[Tensor prices on curved spaces and quantum stress fluctuations in a closed universe]),sz:bi(11.5pt,11pt),c:teal)],
  image("figures/quadrupole.png",width:51mm))
#v(15pt)
#bi([一架测量仪记下两点的驻波读数。另一架沿着空间本身量路程。它们什么时候一定会吵起来？如果连路程也受量子涨落影响，等得足够久，究竟能留下什么？],
[Two instruments compare distant sites. One reads standing waves. The other measures the shortest path through space. When must they disagree? And if quantum fluctuations perturb the paths themselves, what survives a long observation?])
#sub("摘要","Abstract")
#bi([我们求出球冠上张量线代价的最小失真。放宽乘积可加性后，用两种布局读出截面曲率的正负。在辐射支撑的三维球面上，我们计算量子应力引起的曲率和潮汐涨落。有限大小的尺子能漏掉整阶标量信号，保留方向却能测出另一组波，并预言它们造成的红移。],[We find the sharp distortion of spectral wire prices on a round cap. Relaxing product additivity lets us measure signed curvature. On a radiation-supported three-sphere, quantum stress induces curvature and tidal fluctuations. A finite ruler can lose a scalar harmonic degree yet detect tensor waves and predict their redshift contribution.])

#bi([在指定体积平均下，静态二次几何项能给出正密度，压强比可恰好为零或负一。我们用有理区间检验这些关系，给出正贡献的上界。在一组三粒子叠加态中，起初符合宇宙学常数比例的涨落项在半径加倍时只剩初始密度的 3.31%。所选模型晚期的主项按 $a^(-2)$ 衰减。真空与一粒子算例中，保留无限多条谱线仍得到此幂次，但拿掉时间平滑会使系数发散。],[In a specified volume average, static quadratic terms can yield positive density with pressure ratios of zero or minus one. We certify the matches and bound the positive contribution. For a three-particle superposition tuned to the cosmological-constant ratio, doubling the radius leaves 3.31% of the initial fluctuation density. The late term scales as $a^(-2)$. Infinite vacuum and one-particle sums keep this power, with divergent coefficients if time smoothing is then removed.])
#v(6pt)
#chart("expansion",w:94%)
#v(1fr)
#rule()
#caption(bi([问题和灵感来自博客作者。文献检索、推导、数值实验与中英文撰写由 OpenAI Codex 完成。研究随笔，未经同行评议，不主张优先权。欢迎在 #out(repo,[项目页]) 讨论和纠错。封面为三维球面上一个四极函数在大二球上的截面。],[The blog author supplied the question and intuition. OpenAI Codex conducted the search, derivations, experiments and bilingual writing. This exploratory manuscript has not been peer reviewed and makes no priority claim. Corrections are welcome at the #out(repo,[project page]). The cover shows a quadrupole restricted to a great two-sphere.]))

#set text(size:bi(12.4pt,12.25pt))
#set par(leading:bi(1.04em,.84em),spacing:1.33em)

#sec(1,bi("读前说明","ORIENTATION"),"把三个问题分开","Three questions worth separating")
#bi([把一个量子放进没有边界的宇宙。若能用单粒子位置概率描述它，概率积分等于一。如果再等很久，把每一点的能量涨落平均掉，引力会不会也跟着消失？],[Put one quantum in a universe with no boundary. Its position probabilities, when that description is available, sum to one. Wait a long time and average the energy fluctuations. Must the gravitational effect disappear as well?])

#bi([可以先试一个更简单的量。设某个方向上读到的曲率扰动是 $+q$ 或 $-q$，两种情况一样常见。均值为零，平方均值是 $q^2$。真正的物理问题在于，爱因斯坦方程含有哪些平方项，它们前面的符号是什么，又该用哪一只钟、哪一把尺来平均。],[Try a simpler measurement. A curvature perturbation takes the values $+q$ and $-q$ equally often. Its mean vanishes and its mean square is $q^2$. The physics lies in identifying which squares the Einstein equations contain, with which signs, and whose clocks and rulers define the average.])
#sub("第一问　怎样量距离？","What measures distance?")
#bi([#jump(2,[第 2–8 节],[Sections 2–8]) 从上篇的驻波定位走向黎曼几何。先保留全部张量规则，证明它们在球面上必然付出多大失真。再放宽谱规则，把联合代价中失去的可加性变成一个曲率读数。],[#jump(2,[第 2–8 节],[Sections 2–8]) move from standing-wave localisation to Riemannian geometry. We bound the distortion forced by the full tensor rules, then weaken the spectral rules and turn a failure of additivity into a curvature reading.])
#sub("第二问　什么让几何起伏？","What shakes the geometry?")
#bi([#jump(9,[第 9 节],[Section 9]) 起做另一项计算。物质是自由量子场，引力用弱扰动近似。在能量本征态里，总能量可以完全确定，局部应力仍有涨落。计算保留了同一能量下不同空间波形之间的跃迁。],[Beginning in #jump(9,[第 9 节],[Section 9]), a free quantum field sources weak gravitational perturbations. Total energy can be sharp while local stress fluctuates. The calculation retains transitions between distinct wave patterns at the same energy.])
#sub("第三问　能不能把它叫作暗物质或暗能量？","Would it count as dark matter or dark energy?")
#bi([#jump(17,[第 17 节],[Section 17]) 起，把几何项移到平均方程右边，按它们占据的位置定义密度和压强。封面青线是初始满足 $p=-rho$ 的叠加态涨落，橙线是初始满足 $p=0$ 的单条张量谱线。#jump(26,[第 26 节],[Section 26]) 解释为何两条都没有保持这个性质。],[From #jump(17,[第 17 节],[Section 17]) on, geometric terms moved to the source side of the averaged equations define a density and a pressure by their positions in those equations. The teal curve on the cover begins with $p=-rho$ for a superposition. The orange one begins with $p=0$ for a single tensor line. #jump(26,[第 26 节],[Section 26]) shows why neither match persists.])
#panel(bi([两个“张量”各司其职。第一部分的张量记录哪些站点共享同一个标签。爱因斯坦方程的张量描述时空和物质。前者可以用来读出后者给定的空间距离，本文没有从信息代价推导引力定律。],[The word *tensor* has two jobs. In Part I it records how sites share labels. In general relativity it describes spacetime and matter. The first construction probes distances supplied by the second. It does not derive a law of gravity.]))

#sub("阅读路线","Routes through the manuscript")
#tbl((1.2fr,1fr,1fr),
  [#bi("想检验什么","Question")],[#bi("先读","Start with")],[#bi("再核对","Then check")],
  [#bi("球面代价的障碍","Spherical obstruction")],[#jump(3,[四点不等式],[Four sites])],[#jump(4,[最优常数],[Sharp bound])],
  [#bi("引力涨落多大","Fluctuation size")],[#jump(14,[时间窗],[Clock width])],[#jump("14B",[有限半径],[Finite radius])],
  [#bi("能否放大质量","Mass enhancement")],[#jump(21,[上界],[Upper bound])],[#jump(19,[各项符号],[Sector signs])],
  [#bi("膨胀能否区分","Expansion test")],[#jump(26,[叠加态实验],[State test])],[#jump(25,[平均方程],[Volume laws])],
  [#bi("晚期引力与测量","Late gravity and prices")],[#jump("27A",[解析极限],[Late limit])],[#jump("27F",[方向测量],[Directional test])],
  [#bi("无限多条谱线","Infinitely many lines")],[#jump("27G",[求和条件],[Summability])],[#jump("27L",[缩短时间窗],[Shorter clocks])],
  [#bi("从相位到红移","From phase to redshift")],[#jump("22A",[两粒子态],[Two particles])],[#jump("27M",[光路积分],[Light path])],
)

#sec(2,A,"南北两极为什么会重合？","Why can the poles coincide?")
#bi([#out(intro,[上篇随笔]) 的问题从一只球开始。在单位二球上，用单位向量 $n$ 标记位置。让所有探头沿用同一套坐标、符号和相位。用一个完整简并子空间做标尺，比随手挑一支波更可靠。],[The #out(intro,[earlier essay]) starts with a sphere. On the unit two-sphere let a unit vector $n$ label a point. All probes share coordinates, signs and phases. A complete degenerate eigenspace gives a less arbitrary ruler than a single standing wave.])
$ F_1(n)=n, quad F_2(n)=(n n^top-I/3)/sqrt(2). $
#bi([这三项线性函数和五项独立的无迹二次函数，分别张成一阶和二阶实球谐空间。矩阵用 Frobenius 范数。若 $n dot m=cos theta$，则 $op("tr")(n n^top m m^top)=cos^2 theta$，所以],[These three linear functions and five independent traceless quadratics span the real harmonics of degrees one and two. With the Frobenius norm and $n dot m=cos theta$, we have $op("tr")(n n^top m m^top)=cos^2 theta$. Hence])
$ D_1=2 sin(theta/2), quad D_2=sin theta, quad 0 <= theta <= pi. $
#bi([两把尺都在近处读出 $theta+O(theta^3)$。走到对面，一把读到 2，另一把读到 0。后一把只记录一条无向轴。真正的球上只看偶模，和在实射影平面上测普通标量，都能出现这件事。单凭它无法判定空间拓扑。],[Both rulers read $theta+O(theta^3)$ nearby. At the antipode one reads 2 and the other 0. The latter records an unoriented axis. Observing even modes on a sphere and observing ordinary scalars on a real projective plane both allow this ambiguity. It cannot determine the topology.])
#sub("加回一点奇模，信息就都回来了吗？","Does a little odd signal recover everything?")
$ F_eta=(sqrt(eta) F_1,sqrt(1-eta) F_2), quad
 D_eta^2=2 eta(1-c)+(1-eta)(1-c^2), quad c=cos theta. $
#bi([这里的叠加是两个读数通道的直和。对齐的一阶分量只要有非零权重就能反算 $n$。如果只给两两距离，情况会变。令 $eta=1/3$，直角和对径都有 $D_eta^2=4/3$。把北极、南极、东赤道点换成三条正交的单位轴，三条边的读数全不变，球面构型却不同。],[This combination is a direct sum of readout channels. Any nonzero aligned first channel recovers $n$. Pairwise distances alone can fail. At $eta=1/3$, both a right angle and an antipodal pair give $D_eta^2=4/3$. Replace the north pole, south pole and one equatorial point by three orthogonal unit vectors. All three readings agree although the spherical configurations differ.])
#panel(bi([因此要区分三样东西。整组读数、读数之间的直线距离、沿空间走的最短路。用特征函数嵌入流形有成熟的数学背景。#refc(5) 下面换一个要求，直接拿第三样给张量的线定价。],[Keep three objects distinct. There is a readout vector, a straight distance between readouts and a shortest path in the space. Eigenfunction embeddings have an established mathematical background.#refc(5) We now ask to price wires with the third object directly.]))

#sub("两个可以复核的门槛","Two different thresholds")
$ d/(d theta) D_eta^2 = 2 sin theta (eta+(1-eta)cos theta). $
#bi([因而 $eta >= 1/2$ 时，距离在整个区间严格递增，知道它就能找回夹角。所有夹角定出 Gram 矩阵，构型还可以整体旋转或反射。$0<eta<1/2$ 时，靠近对极的曲线折返。],[Thus $eta >= 1/2$ gives strict increase over the whole interval. Distances recover angles and hence the Gram matrix, up to a common orthogonal transformation. When $0<eta<1/2$, the curve turns back near the antipode.])

#bi([另一个门槛只管已知的两个对径候选。若每次读数有独立任选、范数至多为 $epsilon$ 的误差，两个闭误差球不交当且仅当 $2sqrt(eta)>2epsilon$。等号时中点已经含混。这是二选一问题，不能当作拓扑探测定理。],[A different threshold concerns just two known antipodal candidates. If each reading may incur any error of norm at most $epsilon$, the two closed error balls are disjoint exactly when $2sqrt(eta)>2epsilon$. Equality already admits an ambiguous midpoint. This is a binary decision test, with no implication of topology detection.])

#sec(3,A,"如果每条线都按路程收费","When every wire costs its path length")
#bi([设站点 $i,j$ 共享一比特，记作 $U_(i j)=e_0 ⊗ e_0+e_1 ⊗ e_1$。两个标签独立就用张量积，同一个标签给多个站点则写成 $Delta_(S) (q)=sum_(a=1)^q ⨂_(s in S)e_a$。这里的“代价”是一个实数，不是焦耳。],[Write $U_(i j)=e_0 ⊗ e_0+e_1 ⊗ e_1$ for a bit shared at two sites. A tensor product carries independent labels. A common label at all sites in $S$ is $Delta_(S) (q)=sum_(a=1)^q ⨂_(s in S)e_a$. Its price is a number, with no units of energy.])
#sub("沿用哪几条规则","Rules inherited from the Euclidean theory")
#bi([依据 OpenAI 的预印本定理 1.1，实 Hilbert 空间中存在一套相容价格 $H$。#refc(1) 在每个直径非零的有限站点集上，$H=W(S)log_2 F_S$，其中 $F_S$ 对局部线性映射单调不增，张量积对应乘法，直和对应加法，$F_(S) (0)=0$ 且 $F_(S) (1)=1$。重合站点合并指标，增加空站点不改变原价格。],[Theorem 1.1 of the OpenAI preprint supplies compatible prices $H$ on a real Hilbert space.#refc(1) On each finite set of positive diameter, $H=W(S)log_2 F_S$. Local linear maps cannot increase $F_S$, products multiply it and direct sums add it. Also $F_(S) (0)=0$ and $F_(S) (1)=1$. Group indices at coincident sites. Unused sites preserve old prices.])
$ H(Delta_(S) (q))=W(S)log_2 q, quad W(S)=sqrt(2 pi) bb(E) max_(s in S) ⟨ g,s ⟩ . $
#bi([$g$ 是站点张成空间内的标准高斯向量。两点的 $W$ 是线段长，三点是三角形半周长。因此上一页的两个三点构型，连共用一比特的价格也相同。],[Here $g$ is standard Gaussian in the finite span. Width $W$ is segment length for two points and half the perimeter for three. Even the three-way shared bit cannot distinguish the two configurations on the preceding page.])
#sub("一张四点账单就会出错","A four-site obstruction")
#bi([同一预印本的定理 4.3 给出必要条件。任何相容的谱空间都能等距嵌入一个 CAT(0) 空间。在这种空间中，测地三角形边上两点间的距离不会超过同边长平面三角形中对应点间的距离。只要求每组价格是相容的谱点对数的正倍数，倍数可随站点集改变。这里按原稿调用定理。对按环序排列的四点，式 (4.5) 要求],[Theorem 4.3 of the same preprint gives a necessary condition. Every spectral space embeds isometrically into a CAT(0) space. In such a space, distances between points on a geodesic triangle are bounded above by the corresponding distances on a planar triangle with the same side lengths. This only requires compatible positive multiples of log spectral points. The factors may vary with the site set. We invoke the theorem as stated. For a cyclic labelling, equation (4.5) requires])
$ d_(13)^2+d_(24)^2 <= d_(12)^2+d_(23)^2+d_(34)^2+d_(41)^2. $
#bi([设球半径为 $R$，在一点向四个正交相邻方向各走 $r$，令 $a=r/R in (0,pi/2]$。对角线为 $2r$，四边为 $s_4=2R arcsin(frac(sin a,sqrt(2)))<sqrt(2)r$。严格不等式来自正弦的严格凹性。四点已经排除了原样推广，取再小的正半径也一样。],[On a sphere of radius $R$, follow four rays a right angle apart to radius $r$, with $a=r/R in (0,pi/2]$. The diagonals are $2r$ and each side is $s_4=2R arcsin(frac(sin a,sqrt(2)))<sqrt(2)r$ by strict concavity of sine. Thus the unchanged rules already fail on four points at arbitrarily small scales.])

#sub("用赤道做一次心算","A check on the equator")
#bi([取 $R=1$，$r=pi/2$。两条对角线各长 $pi$，四条边各长 $pi/2$。不等式左边是 $2pi^2$，右边只有 $pi^2$。换成三维空间里穿过球体的弦，对角线改成 2，边改成 $sqrt(2)$，两边都是 8。],[Take $R=1$ and $r=pi/2$. Two diagonals of length $pi$ give $2pi^2$ on the left, and four sides of length $pi/2$ give just $pi^2$ on the right. Use chords through the ball instead. Diagonals of length 2 and sides of length $sqrt(2)$ give 8 on both sides.])
#panel(bi([若坚持全套规则，任意完备连通的黎曼例子都必须是 CAT(0)。它有唯一最短路，因而连平坦环面也被排除。反方向并没有由此证明，完备、单连通的负曲率空间能否总配上完整谱价格，在本文中仍然悬而未决。],[A complete connected Riemannian example satisfying all the rules must itself be CAT(0). Its geodesics are unique, excluding even a flat torus. The converse does not follow. We leave the existence of full spectral prices for general negatively curved Hadamard spaces unresolved.]),warn:true)

#sec(4,A,"坚持全套规则，最少会差多少？","The sharp cost of keeping all the rules")
#bi([对带距离 $d$ 的集合 $X$，允许另选一套谱价格，把它的线距离记作 $delta$。定义不受整体单位影响的最小失真，所有上下确界都取不同点对。],[On a metric set $(X,d)$, let $delta$ range over wire metrics of compatible spectral systems. Distortion ignores the overall choice of units. Take both extrema over distinct pairs.])
$ cal(D)(X) = inf_delta (sup delta/d)/(inf delta/d). $

#panel[#bi([*命题 1　球冠。* 在维数至少为二的圆球上，取半径 $0<r<=pi R/2$ 的闭球冠，距离沿球面量。令 $a=r/R$。取边界某个二维径向平面内的偶数个等分点 $N>=4$。整块球冠与这圈有限点的最小失真分别是],[*Proposition 1. Round cap.* In dimension at least two take the closed cap of geodesic radius $0<r<=pi R/2$, with the ambient spherical metric. Write $a=r/R$. Take an even regular ring of $N>=4$ boundary points in a radial two-plane. The sharp distortions are])
$ cal(D)_"cap"=a/(sin a), quad cal(D)_N=(a sin(pi/N))/(arcsin(sin a sin(pi/N))). $]
#sub("下界　先把多边形摊开","Lower bound by a planar comparison")
#bi([将谱距离放入定理 4.3 给出的 CAT(0) 空间，用测地线按顺序连点。Reshetnyak 的大化定理给出一个平面凸域和到原空间的短映射，边界按弧长对应。#refc(2) 相邻顶点的弦长等于原边长，因其不小于像的距离又不大于边界弧长。其余弦长只会更大。],[Join the sites by consecutive geodesics in the CAT(0) extension. Reshetnyak majorisation supplies a planar convex region and a nonexpanding map preserving boundary arc length.#refc(2) Each adjacent chord equals its original edge, being squeezed between the image distance and the boundary arc. Other chords dominate the corresponding image distances.])
$ sum_i delta_(i,i+N/2)^2 <= (sum_i delta_(i,i+1)^2)/(sin^2(pi/N)). $
#bi([证明上式只须对平面顶点作离散 Fourier 展开。第 $j$ 个频率下，对径差分与相邻差分的平方乘子分别为 $4 sin^2(pi j/2)$ 与 $4 sin^2(pi j/N)$。零频率均为零，其他项逐项比较后用 Parseval 等式。],[For the planar polygon, expand the vertices in discrete Fourier modes. The squared multipliers of opposite and adjacent differences are $4 sin^2(pi j/2)$ and $4 sin^2(pi j/N)$. Both vanish at zero frequency. Compare the remaining modes and apply Parseval.])
#sub("上界　弦长恰好达到下界","Matching upper bound by chords")
#bi([把 $delta$ 缩放到不超过 $d$。原对径和边长分别为 $2r$ 和 $2R arcsin(sin a sin(pi/N))$。代入即得环的下界。欧氏弦长与弧长之比随弧长递减，极端点对正是上述两种，达到等号。令 $N$ 趋于无穷得到球冠下界，弦长仍达到它。更大的球冠包含半球，最优值为 $pi/2$。],[Scale $delta<=d$. Opposites and neighbours in the source have lengths $2r$ and $2R arcsin(sin a sin(pi/N))$. Substitution gives the ring bound. The Euclidean chord-to-arc ratio decreases with arc length, attaining both extrema on those pairs. Chords therefore realise the bound. Let $N$ tend to infinity for the cap. Chords again suffice. Beyond a hemisphere the answer stays $pi/2$.])

#tbl((1fr,1fr,1fr,1fr,1.2fr),[$r/R$],[$N=4$],[$N=8$],[$N=16$],[#bi("整块球冠","Full cap")],
  [0.25],[1.00529],[1.00898],[1.01010],[1.01049],
  [$pi/4$],[1.06066],[1.09687],[1.10718],[1.11072],
  [$pi/2$],[1.41421],[1.53073],[1.56072],[1.57080])
#caption(bi([小球冠上 $cal(D)_"cap"=1+a^2/6+O(a^4)$。Fourier 比较中的极端频率为 $j=1,N-1$，正多边形正好占据它们。],[On a small cap $cal(D)_"cap"=1+a^2/6+O(a^4)$. A regular polygon occupies the extremal Fourier modes $j=1,N-1$.]))

#sec(5,A,"两种能在曲面上使用的代价","Two prices that work on curved spaces")
#sub("第一种　让所有线服从同一张地图","One common map for all wires")
#bi([固定一个度量观测域 $M$ 和定理 1.1 的一套 $H$。对非零张量及其站点 $x$，定义],[Fix an observation domain $M$ with its metric, and one Euclidean price system from Theorem 1.1. For nonzero tensors at sites $x$ put])
$ H_M^↑ (T;x)=sup_(f:M -> ell^2, "Lip"(f)<=1) H(T;f(x)). $
#bi([“短映射”是指不会拉长任何距离的地图。单线 $U_(i j)$ 的上界为 $d_(i j)$，取 $f(z)=d(z,x_i)$ 达到。局部限制的单调性、同一张量取幂时的可加性都保留。一般乘积只剩],[A short map stretches no distance. A wire has upper bound $d_(i j)$, attained by $f(z)=d(z,x_i)$. Monotonicity under local restrictions and additivity on powers survive. For general products we get only])
$ H_M^↑ (T ⊗ U) <= H_M^↑ (T)+H_M^↑ (U). $
#bi([因为左侧必须共用一张地图。有限域内，独立线的总价可直接优化。取居中的半正定 Gram 矩阵 $G$，令 $z_(i j)=G_(i i)+G_(j j)-2G_(i j)$。对全部点对要求 $z_(i j)<=d_(i j)^2$，对计价的边令 $0<=t_(i j)<=sqrt(z_(i j))$，最大化 $sum t_(i j)$。中心点不挂张量也能约束地图。若改变域，价可能改变。直和规则也会失效，见第 34 节。],[The left side must use one map. For a finite domain choose a centred positive semidefinite Gram matrix $G$. Put $z_(i j)=G_(i i)+G_(j j)-2G_(i j)$ and constrain $z_(i j)<=d_(i j)^2$ for every pair. For charged edges impose $0<=t_(i j)<=sqrt(z_(i j))$ and maximise $sum t_(i j)$. An unused centre can constrain the map. The domain matters. Direct sums also fail in Section 34.])
#sub("第二种　沿穿过曲面的测地线切开","Cutting the surface along geodesics")
#bi([在一个简单黎曼圆盘上，边界严格凸，每条测地线都离开圆盘，两点间测地线唯一且光滑依赖端点。对穿入边界的有向测地线 $g$，以入射角 $alpha$ 相对内法线，取测度 $d mu=frac(cos alpha,4) dif alpha dif s$。把张量按切口两边展成矩阵，积分其对数秩。],[On a simple Riemannian disc the boundary is strictly convex, geodesics exit, and any pair is joined by a unique smoothly varying geodesic. For oriented rays $g$ entering at boundary arc length $s$ with angle $alpha$ to the inward normal, use $d mu=frac(cos alpha,4) dif alpha dif s$. Integrate the log rank of the flattening across each cut.])
$ H_"cut"(T)=integral log_2 op("rank")_(g) (T) dif mu(g). $
#bi([测地流保持通量。把截面移到两点之间的线段上，两向计数的角积分为 $integral_0^(2pi) abs(sin theta)dif theta=4$。几乎每条切线至多交一次，且相交等价于分开端点。因此每条线恰好按路程收费。#refc(4) 矩阵秩对张量积相乘，故这个代价严格可加。],[Geodesic flow preserves flux. Move the cross section to the connecting segment. Counting both directions gives $integral_0^(2pi) abs(sin theta)dif theta=4$. Almost every cut meets the segment at most once and exactly when it separates the endpoints. Thus each wire costs its length.#refc(4) Ranks multiply on products, so this price is additive.])
#proof([代价在直和处失效。令 $p$ 为切开站点集的切线中分开一条指定线的比例。把单位张量与该线直和，每单位总切割测度的价格为 $1-p+p log_2 3>log_2(1+2^p)$，其中 $0<p<1$。等边三角形给 $p=2/3$。],[Direct sums fail. Let $p$ be the fraction of separating cuts crossing one wire. For the direct sum of a unit tensor and that wire the price per unit separating mass is $1-p+p log_2 3>log_2(1+2^p)$ when $0<p<1$. An equilateral triangle gives $p=2/3$.])

#panel(bi([最保守的做法是在每个切空间 $T_p M$ 用原来的 $H$。正交换基或沿指定路径平行移动一整组向量，不改标签距离。对连接零向量和速度向量的线沿路径积分，得到路径长。再取下确界得到测地距离。它没有给相隔很远的多站点指定唯一坐标。],[The most conservative construction applies the original $H$ in each tangent space $T_p M$. Orthogonal changes of frame or parallel transport of the entire placement preserve labelled distances. Integrate the wire from zero to the velocity along a path, then minimise over paths. This recovers geodesic distance while leaving separated multi-site placements unspecified.]))

#sec(6,A,"让不可加的部分报告曲率","Reading curvature from nonadditivity")
#bi([每次只用图中的有限点作观测域。$p$ 是中心，$r$ 是向各顶点走的相同路程。定义“缺口”为分开优化每条线的总价，减去所有线合并优化的总价。],[Take just the displayed sites as the domain in each experiment. Every outer vertex lies at distance $r$ from the centre $p$. A defect is the sum of individually optimised prices minus the price obtained when all wires share a map.])
#chart("cells")
#caption(bi([图 1　实线是要收费的线，虚线表示额外的距离约束。右图青线在 $K=+1$ 上计算，橙线在 $K=-1$ 上计算。两条线的短程极限都等于 1。],[Figure 1. Solid edges carry prices. Dashed edges indicate extra constraints. The teal curve uses $K=+1$ and the orange one $K=-1$. Both rescaled defects approach one at small radius.]))
#sub("十字　两条对角线能否同时取满？","Cross. Can both diagonals attain full price?")
#bi([先取常曲率，四边长均为 $s_4$。欧氏像中，两条对角线长度之和的平方至多是平方和的两倍，后者再由四点不等式控制。边长为 $min(s_4,sqrt(2)r)$ 的平面正方形达到上界。],[Start in constant curvature, with each side $s_4$. In a Euclidean image the square of the diagonal sum is at most twice the sum of diagonal squares. Use the four-point bound, then attain it with a centred square of side $min(s_4,sqrt(2)r)$.])
$ Delta_+ = 4r - H_M^↑ (U_(13) ⊗ U_(24)) = 4r - min(4r,2 sqrt(2) s_4). $
#sub("三角形　中心为什么不能删？","Triangle. Why keep an unused centre?")
#bi([改走夹角 $120 degree$ 的三条射线，三边长 $s_3$。令中心的像为原点。其余像 $y_i$ 满足 $norm(y_i)<=r$。质心恒等式给出],[Use three rays $120 degree$ apart with sides $s_3$. Put the image of the centre at the origin. Then $norm(y_i)<=r$ for the three images. The centroid identity gives])
$ sum_(i<j) norm(y_i-y_j)^2 =3sum_i norm(y_i)^2 - norm(sum_i y_i)^2 <=9r^2. $
#bi([再用 Cauchy 不等式，取等边三角形可达。于是三条独立边给出],[Cauchy’s inequality is sharp on a centred equilateral triangle. Three independent edges give])
$ Delta_- = 3s_3 - H_M^↑ (U_(12) ⊗ U_(23) ⊗ U_(31)) = 3s_3 - min(3s_3,3 sqrt(3) r). $
#bi([若删掉中心，三边总能放进平面，缺口消失。若只共享一个标签，合并价是三条独立边的一半。],[Without the centre the three edges always fit in a plane. The defect vanishes. One shared label costs half as much as the three independent edges together.])

#sec(7,A,"从小图形读出带符号的截面曲率","Recovering signed sectional curvature")
#bi([在光滑黎曼流形的一点 $p$ 选一个切向二平面 $P$。把上一页的两组向量用指数映射送进空间，沿环境流形量点对距离。规定圆球的截面曲率 $K=K_(p) (P)$ 为正。记 $q_+=max(q,0)$。],[Choose a tangent two-plane $P$ at $p$ on a smooth Riemannian manifold. Exponentiate both arrangements and measure ambient distances. Our sectional curvature $K=K_(p) (P)$ is positive on a round sphere. Write $q_+=max(q,0)$.])
#panel[#bi([*命题 2　局部曲率。* 对这两个固定有限域分别优化。半径趋于零时],[*Proposition 2. Local curvature.* Optimise separately over the two fixed finite domains. As $r$ tends to zero,])
$ Delta_+ = (K_+ r^3)/3+O(r^4), quad
  Delta_- = (sqrt(3)(-K)_+ r^3)/8+O(r^4), $
$ hat(K)_r := (3Delta_+ - 8Delta_- /sqrt(3))/r^3 = K+O(r). $]
#sub("证明　常曲率模型","Proof in constant curvature")
#bi([令 $s_(K) (t)$ 依 $K$ 的正、零、负分别等于 $sin(sqrt(K)t)/sqrt(K)$、$t$、$sinh(sqrt(-K)t)/sqrt(-K)$。由余弦定理，对 $N=3,4$ 有],[Let $s_(K) (t)$ be $sin(sqrt(K)t)/sqrt(K)$ for positive $K$, $t$ for zero and $sinh(sqrt(-K)t)/sqrt(-K)$ for negative $K$. The cosine law gives, for $N=3,4$,])
$ s_(K) (s_N/2)=s_(K) (r)sin(pi/N), quad
s_N=2r sin(pi/N) (1-frac(K r^2 cos^2(pi/N),6) +O(r^4)). $
#bi([代入第 6 节的两个最小值公式即得结果，且常曲率时估计误差为 $O(r^2)$。],[Substitute in the two minima of Section 6. The estimator error improves to $O(r^2)$ in constant curvature.])
#sub("证明　曲率随位置变化","Proof for varying curvature")
#bi([对长度不超过 $r$ 的两向量 $v,w in P$，正规坐标展开给出下式。#refc(3) 取曲率匹配的常曲率模型，对应项直到四次都相同。],[For vectors $v,w in P$ of length at most $r$, the normal-coordinate expansion is as follows.#refc(3) The matching constant-curvature model agrees through degree four.])
$ d(exp_p v,exp_p w)^2=norm(v-w)^2-K/3(norm(v)^2 norm(w)^2-⟨v,w⟩^2)+O(r^5). $
#bi([有限布局中各非零距离至少是 $r$ 的固定倍数，所以距离的相对误差为 $O(r^3)$。任一短映射缩小 $1-O(r^3)$ 后对另一个模型也可用。交换两个模型，最优价格之差至多为 $O(r^4)$。三角形周长也如此，证毕。],[Every nonzero distance in these fixed cells is bounded below by a constant times $r$. Relative errors are $O(r^3)$. Shrink a short map by $1-O(r^3)$ to use it in the other model. Interchanging the models bounds the optimal price difference by $O(r^4)$. The same holds for the perimeter, proving the claim.])
#proof([半径准确、距离误差至多 $epsilon=o(r)$ 时，同一缩放给出额外误差 $O(epsilon/r^3)$。测得越小未必越准。负曲率的缺口只约束本节的上确界构造。],[For known radii and distance errors at most $epsilon=o(r)$, the same scaling gives an additional $O(epsilon/r^3)$ error. Smaller cells need not give better data. The negative-curvature defect concerns only this envelope construction.])

#sub("推论　用全套规则也能读出正曲率","Corollary for positive curvature under the full rules")
#bi([若 $K>=0$，指数映射下的整块半径 $r$ 的切平面圆盘满足 $cal(D)=1+K r^2/6+O(r^3)$。两模型的平方距离差在 $w=v$ 处连同一阶导数消失。对 $w$ 求两阶导，Taylor 余项为 $O(r^3)$。沿 $v$ 到 $w$ 积分两次得到 $O(r^3 norm(v-w)^2)$，故相对比较一直到对角线旁都有效。套用命题 1 即可。],[For $K>=0$, the entire exponentiated plane disc has $cal(D)=1+K r^2/6+O(r^3)$. The squared-distance difference and its first derivative vanish at $w=v$. Its Hessian in $w$ is $O(r^3)$ by smooth Taylor expansion. Integrating twice from $v$ to $w$ gives $O(r^3 norm(v-w)^2)$, making the comparison uniform up to the diagonal. Apply Proposition 1.])

#sec(8,A,"用一块真正弯曲的空间校验","A ray test on a nonuniform three-sphere")
#bi([在三维空间中，三对正交方向的截面曲率给出 $cal(R)_3=2(K_(12)+K_(23)+K_(31))$。每次用不同切平面重建，便可把张量代价转成一个标量。现在用变曲率度量检验它。以下取 $R=1$，$gamma$ 为单位三维球面的标准度量。],[In three dimensions the three coordinate sections of an orthonormal frame give $cal(R)_3=2(K_(12)+K_(23)+K_(31))$. Use the price measurements in three planes to infer a scalar. Test it on a nonuniform metric. Here $R=1$ and $gamma$ is the unit round three-sphere metric.])
$ h=e^(-2Psi)gamma, quad Psi=epsilon X^top A X, quad A=op("diag")(1,-2,3/2,-1/2), quad X in S^3. $
#bi([在 $p=e_0$，梯度为零，$Delta Psi=-8Psi$。共形变换给出准确答案。],[At $p=e_0$ the gradient vanishes and $Delta Psi=-8Psi$. The conformal transformation gives an exact target.])
$ cal(R)_3=e^(2Psi)(6+4Delta Psi-2norm(nabla Psi)^2), quad cal(R)_3(p)=e^(2epsilon)(6-32epsilon). $
#chart("recovery")
#caption(bi([图 2　左图是球冠最优失真。右图用三个截面的交叉测量重建值与精确曲率比较。对称选点使本例的误差呈二次下降。],[Figure 2. Left, the sharp cap distortion. Right, error in scalar curvature from three cross measurements. Reflection symmetry gives quadratic convergence in this test.]))
#bi([程序沿坐标方向发射单位速率测地线，再调初速度解相邻顶点间的两点边值问题。设 $V=X'$，圆球梯度记作 $nabla$，所用环境坐标方程为],[Launch unit-speed rays along the coordinate directions, then solve a two-point problem by adjusting the initial velocity of the connecting ray. With $V=X'$ and the round gradient $nabla$, the ambient equation is])
$ X''=-norm(V)^2 X+2 ⟨V,nabla Psi⟩ V - norm(V)^2 nabla Psi . $
#bi([反射对称保证同一十字的四边相等。三个截面都为正，故只需 $3Delta_+/r^3$。取 $epsilon=0.02$，精确值为 5.578746。$r=0.06$ 时得 5.582562，$r=0.015$ 时得 5.578984。数值见附表。],[Reflections make all four sides of a given cross equal. All three curvatures are positive, so $3Delta_+/r^3$ suffices. At $epsilon=0.02$ the exact scalar is 5.578746. The reconstruction gives 5.582562 for $r=0.06$ and 5.578984 for $r=0.015$. See the ray table.])

#panel(bi([这里的联合代价完全由测地距离决定。只用经典距离几何也能重做实验。张量规则决定了要比较哪些价格，不能从中推出引力。下一步才让物质方程决定度量，再来问同一类读数会怎样涨落。],[These joint prices depend only on measured distances. Classical distance geometry suffices to reproduce the experiment. The tensor rules select the comparison and supply no gravitational dynamics. We now let matter determine metric perturbations and ask how the same readings fluctuate.]))

#sec(9,B,"让宇宙先停在一个可计算的位置","A closed universe held at rest")
#bi([位置概率的积分没有能量单位。爱因斯坦方程右边需要的是能量密度、动量密度和应力。我们为此选一个既允许精确驻波，又能让支撑空间的物质一起响应的背景。取 $c=ℏ=1$，号差 $(-,+,+,+)$，曲率约定使单位三球面 $op("Ric")=2gamma$。],[Integrated probability carries no units of energy. The Einstein equations couple to energy, momentum and stress. Choose a background with exact standing waves and a supporting material that can respond. Use $c=ℏ=1$, signature $(-,+,+,+)$ and a curvature convention with $op("Ric")=2gamma$ on the unit three-sphere.])
$ dif s^2=R^2(-dif eta^2+gamma_(i j) dif x^i dif x^j), quad eta=t/R, quad V=2pi^2 R^3. $
$ p_f=rho_f/3, quad 4pi G R^2(rho_f+p_f)=1, quad Lambda=3/(2R^2). $
#bi([这些常数由静态 Friedmann 方程和加速度方程联立得到。辐射声速平方为 $1/3$。静态宇宙的均匀扰动不稳定，物理标量谐波 $ell>=2$ 则在声速平方大于 $1/5$ 时线性振荡。#refc(7) 我们只在这一组非均匀模式和同阶向量、张量上求响应。],[These constants solve the two static Friedmann equations. The radiation sound speed squared is $1/3$. A homogeneous perturbation is unstable. Physical scalar modes $ell>=2$ oscillate at linear order when the squared sound speed exceeds $1/5$.#refc(7) We calculate the response for degrees $ell>=2$, including transverse vectors and tensors.])
#sub("量子源的含义","Meaning of the quantum source")
#bi([取实的、自由的、最小耦合标量场 $ϕ$，质量 $m$。能动张量按背景静态真空正规排序，比较同一背景上的态。对每个测得的分量 $O$ 去掉所选态的均值，记为 $delta O$。输入是对称连通二点函数],[Take a free, real, minimally coupled scalar field $ϕ$ of mass $m$. Normal order stress in the static vacuum and compare states on the same background. Subtract each chosen state’s own mean to form $delta O$. Our input is the connected symmetrised covariance])
$ N(O_1,O_2)=1/2 ⟨delta O_1 delta O_2+delta O_2 delta O_1⟩. $
#bi([若线性引力响应为 $cal(L)$，输出协方差就是 $cal(L) N cal(L)^*$。这借用随机引力的诱导涨落思路。#refc(6) 正规排序消去了真空一阶平均，未消去其方差。不必假设所有算符能同时测量，也没有把量子态假定成经典高斯场。],[With linear response $cal(L)$ the induced covariance is $cal(L) N cal(L)^*$. This follows the induced-fluctuation approach of stochastic gravity.#refc(6) Normal ordering removes the vacuum mean while retaining its variance. The observables need not be jointly measurable. Their quantum state need not be Gaussian.])
#panel(bi([保留固定背景上物质诱发的首阶度量与其二次几何项。忽略自由引力初态、量子场对扰动度量的极化响应及其重整化、非线性物质演化。背景均值另行固定。后文求出的几何项只占完整二阶方程的一部分。],[We retain the leading induced metric and its quadratic geometric terms. Free gravitational initial data, renormalised matter polarisation in the perturbed metric and nonlinear matter evolution are omitted. The background mean is fixed separately. The geometric terms below form only part of a second-order solution.]),warn:true)

#sub("为什么剔除最低两阶","Why exclude the lowest degrees?")
#bi([零阶会改变背景本身。一阶标量缺少独立的无迹 Hessian，一阶横向向量包含 Killing 对称性，对紧致空间的总动量有额外约束。只保留 $ell>=2$ 意味着作了一次明确的空间投影。紧致静态空间还可能有二阶可积性条件。#refc(14) 单靠这组一阶解无法证明存在满足同一物质模型的完整时空。],[Degree zero changes the background. Degree-one scalars lack an independent traceless Hessian and the lowest transverse vectors are Killing modes subject to global momentum constraints. Restricting to $ell>=2$ is an explicit spatial projection. Compact static backgrounds may also impose second-order integrability conditions.#refc(14) Linear solutions alone do not prove a full spacetime with the specified matter exists.])

#sec(10,B,"场在振动，为什么有零频读数？","An oscillating field with a static signal")
#bi([用单位三球面的归一化体积平均 $⟨ dot ⟩_0$。取一组实函数 $Y_(j a)$ 满足 $⟨Y_(j a) Y_(n b)⟩_0=delta_(j n)delta_(a b)$。$j$ 是阶数，$a$ 在 $(j+1)^2$ 个独立波形中编号。下标 $I$ 可合并这两个数。#refc(8)#refc(9)],[Use the normalised volume average $⟨ dot ⟩_0$ on the unit three-sphere. Real modes $Y_(j a)$ satisfy $⟨Y_(j a)Y_(n b)⟩_0=delta_(j n)delta_(a b)$. The degree is $j$ and $a$ indexes $(j+1)^2$ independent shapes. A capital index $I$ includes both labels.#refc(8)#refc(9)])
$ -Delta Y_(j a)=j(j+2) Y_(j a), quad mu=m R, quad lambda_j=sqrt(mu^2+j(j+2)). $
$ ϕ(eta,X)=sqrt(R/V) sum_I frac(Y_(I) (X),sqrt(2lambda_i))
  (a_I e^(-"i" lambda_i eta)+a_I^† e^("i"lambda_i eta)). $
#bi([态是沿 $a in S^3$ 选定的一个驻波中含一个量子，填充阶数 $k>=1$。用第二类 Chebyshev 多项式 $U_k$ 写成轴对称波形。这里的 $U_k$ 与第一部分的共享线无关。],[Put one quantum in a standing mode of degree $k>=1$ centred on axis $a in S^3$. Write its zonal profile with the Chebyshev polynomial of the second kind $U_k$, unrelated to the wires of Part I.])
$ Z_(k,a)(X)=U_(k) (a dot X), quad U_(k) (cos chi)=frac(sin((k+1)chi),sin chi). $
#bi([态的总能量为 $lambda_k/R$。取一个观测谐波 $W$，阶数 $ell$，$⟨W^2⟩_0=1$。用 $W$ 加权的局部密度能把粒子换到另一波形。若新旧波形能量相同，两者随时间积累的相位正好相消，连很长的时间平均也保留这项。],[Its total energy is $lambda_k/R$. Choose a probe $W$ of degree $ell$ with $⟨W^2⟩_0=1$. A density measurement weighted by $W$ can transfer the particle to a different shape. When both shapes have the same energy their phases cancel. Even a very long time average retains this contribution.])
#sub("把尺度提到式子外面","Extracting the dimensional scale")
$ L=ell(ell+2), quad d=L-3, quad zeta=4pi G R/V=2G/(pi R^2). $
$ D=R integral W delta rho_s dif V, quad P=R integral W delta p_s dif V, quad Q=D+3P. $
#bi([$p_s$ 表示空间应力迹的三分之一。$4pi G R^2⟨W delta rho_s⟩_0=zeta D$。以下小写引力势及流体变量均先除去 $zeta$。例如 $Psi=zeta sum_A psi_A W_A$，$A$ 遍历同阶观测谐波。方差最后乘回 $zeta^2$。],[Here $p_s$ is one third of the spatial stress trace. We have $4pi G R^2⟨W delta rho_s⟩_0=zeta D$. Divide the metric potentials and fluid responses below by $zeta$. Thus $Psi=zeta sum_A psi_A W_A$ over an orthonormal probe basis. Restore $zeta^2$ for covariances.])
#panel(bi([一个有用的对照是 $W=1$。它读出总能量，能量本征态的连通方差严格为零。$W$ 有正有负时，读出的则是能量如何分布。],[For the control $W=1$ the observable is total energy. Its connected variance vanishes exactly in an energy eigenstate. A signed $W$ measures how that energy is distributed.]))

#sub("把读数接回第一部分","Returning to the geometric instrument")
#bi([对平滑、有限带宽的标量扰动 $h=R^2 e^(-2Psi)gamma$，正交方向 $i,j$ 的线性读数是],[For a smooth, finite-band scalar perturbation $h=R^2 e^(-2Psi)gamma$, the linear reading for orthonormal directions $i,j$ is])
$ R^2 delta K_(i j)=2Psi+nabla_i nabla_i Psi+nabla_j nabla_j Psi . $
#bi([先在每张切片上取小半径极限，再将三个截面相加、乘二、投影到 $W$，正是下一页的 $X_3$ 乘以 $zeta$。第 14A–14C 节保留有限半径。此处只测空间切片，四维间隔并非正定距离。],[Take the small-radius limit on each slice first. Sum over the three planes, double and project onto $W$. This gives $zeta X_3$ on the next page. Sections 14A–14C keep a finite radius. Only spatial distances are used here. Lorentzian intervals are indefinite.])

#sec(11,B,"辐射也会动，不能把它钉住","Letting the radiation respond")
#bi([标量部分取纵向规范，度量为 $R^2[-(1+2Phi)dif eta^2+(1-2Psi)gamma_(i j) dif x^i dif x^j]$。对一个 $W$，用 $D,P$ 的相同归一化写混合分量 $T^0_i=U nabla_i W$，$T^i_j=P W delta^i_j + Pi cal(D)^i_j W$，其中 $cal(D)^i_j=nabla^i nabla_j-delta^i_j Delta/3$。辐射密度与动量系数为 $F,U_f$。撇号是 $eta$ 导数。],[In longitudinal gauge the scalar metric is $R^2[-(1+2Phi)dif eta^2+(1-2Psi)gamma_(i j) dif x^i dif x^j]$. For each $W$, in the units of $D,P$, write $T^0_i=U nabla_i W$ and $T^i_j=P W delta^i_j+Pi cal(D)^i_j W$, with $cal(D)^i_j=nabla^i nabla_j-delta^i_j Delta/3$. Radiation density and momentum coefficients are $F,U_f$. A prime denotes an $eta$ derivative.])
#sub("两组守恒方程，加三条引力关系","Two conservation laws for each source")
$ D'=L U, quad U'=-P+2d Pi/3, quad
 F'=3psi'+L U_f, quad U_f'=-F/3-phi. $
$ -d psi=D+F, quad -psi'=U+U_f, quad psi-phi=2Pi. $
#bi([曲率修正源于 $nabla_i cal(D)^i_j W=-2d nabla_j W/3$。第二行依次是哈密顿约束、动量约束和无迹空间方程。#refc(10) 将 $F'$ 再求导，代入 $psi''=-(D''+F'')/d$ 和 $2d Pi=3P+3D''/L$，得到受迫振子],[The curvature correction follows from $nabla_i cal(D)^i_j W=-2d nabla_j W/3$. The second line gives the Hamiltonian and momentum constraints and the trace-free spatial equation.#refc(10) Differentiate $F'$, then substitute $psi''=-(D''+F'')/d$ and $2d Pi=3P+3D''/L$. The result is a forced oscillator,])
$ F''+omega_∗^2 F=Q, quad omega_∗^2=d/3-1=(L-6)/3. $
#bi([对 $e^(-"i"nu eta)$ 选择没有自由声波的特解，暂时避开共振。外源各向异性应力决定两个势的差，不能预设它们相等。],[For $e^(-"i"nu eta)$ choose the particular solution without free sound waves, away from resonance. Source anisotropic stress sets the difference of the two potentials.])
$ F=Q/(omega_∗^2-nu^2), quad psi=-(D+F)/d, quad psi-phi=(Q-D-3nu^2 D/L)/d. $
#sub("空间、时空和潮汐三种读数","Spatial, spacetime and tidal readings")
$ X_3=(R^2 delta cal(R)_3)/zeta =4(D+F), quad X_4=(R^2 delta cal(R)_4)/zeta =2(2D-Q), $
$ X_E=sqrt(2 L d /3) (psi+phi)/2. $
#bi([等式指每一谐波的系数。四维迹不含无迹辐射。电 Weyl 张量在标量扇区为 $zeta cal(D)^i_j W(psi+phi)/(2R^2)$，其平方积分用到 $⟨norm(cal(D)W)^2⟩_0=2L d/3$，可分部积分验证。背景 Weyl 为零，两种背景曲率为常量，静态切片的外曲率也为零，故这些首阶读数不受小坐标变换影响。],[These are harmonic coefficients. Radiation drops out of the four-dimensional trace. The scalar electric Weyl tensor is $zeta cal(D)^i_j W(psi+phi)/(2R^2)$. Integration by parts gives $⟨norm(cal(D)W)^2⟩_0=2L d/3$. Background Weyl and extrinsic curvature vanish and background scalars are constant. These linear readings are invariant under infinitesimal coordinate changes here.])

#proof([两条独立核对式来自外曲率迹方程和四维 Ricci 标量。若漏掉辐射的响应或应力差，两式一般会同时失败。],[Two independent checks use the trace evolution and the spacetime Ricci scalar. Omitting the radiation response or the potential difference generally spoils both.])
$ 3psi''=L phi+2F+Q, quad X_4=-6psi''+2L phi-4d psi. $

#sec(12,B,"把一个量子送进计算","Putting a quantum into the calculation")
#bi([实模式基底中，令 $M_(I J)=⟨W Y_I Y_J⟩_0$。在 $eta=0$，正规排序的二次观测量写成下式。#refc(11) 这里显式提出 $1/2$，对有序的 $I,J$ 求和。做连通协方差时还要减去期望。],[In a real mode basis set $M_(I J)=⟨W Y_I Y_J⟩_0$. At $eta=0$ a normally ordered quadratic observable takes the form below.#refc(11) We extract a factor $1/2$ and sum over ordered $I,J$. Subtract the expectation when forming connected covariances.])
$ Z=sum_(I,J) M_(I J) [ A_(i j) a_J^† a_I + B_(i j)/2 (a_I a_J + a_I^† a_J^†) ]. $
#bi([令 $u=lambda_i,v=lambda_j$，$sigma=+1$ 表示数守恒项 $A$，$sigma=-1$ 表示成对项 $B$。每条谱线的频率为 $nu=u-sigma v$。从 $rho_s=(dot(ϕ)^2+norm(nabla ϕ)^2/R^2+m^2 ϕ^2)/2$ 与 $rho_s+3p_s=2dot(ϕ)^2-m^2 ϕ^2$ 出发，其中点表示物理时间导数。梯度项按下式分部积分。],[Let $u=lambda_i,v=lambda_j$. Use $sigma=+1$ for number-conserving $A$ and $sigma=-1$ for pair terms $B$. The carrier frequency is $nu=u-sigma v$. Begin with $rho_s=(dot(ϕ)^2+norm(nabla ϕ)^2/R^2+m^2 ϕ^2)/2$ and $rho_s+3p_s=2dot(ϕ)^2-m^2 ϕ^2$, with dots in physical time. Integrate gradients by parts.])
$ ⟨ W nabla Y_I dot nabla Y_J ⟩_0 = (i(i+2)+j(j+2)-L)/2 M_(I J). $
#bi([将模展开代入，去掉公共的 $M_(I J)$ 和相位，密度与主动引力源 $Q$ 的系数为],[Insert the mode expansion. Suppressing the common overlap and phase, the density and active source $Q$ have coefficients])
$ D=((u+sigma v)^2-L)/(4sqrt(u v)), quad Q=(2sigma u v-mu^2)/sqrt(u v). $
#bi([代入第 11 节，得到包含 $D,Q,F,psi,phi,X_3,X_4,X_E$ 等系数的实列向量 $z_(i j)^sigma$。下面的恒等式提供了一条很强的符号检验。],[Section 11 then produces a real column $z_(i j)^sigma$ containing $D,Q,F,psi,phi,X_3,X_4,X_E$ and related quantities. The following identity is a useful sign check.])
#panel[$ X_4=2(2D-Q)=(nu^2-L+2mu^2)/sqrt(u v). $
#bi([当 $ell=2$、$mu=2$ 时，所有零频线的四维曲率迹响应都为零。$D$ 和 $Q$ 本身没有消失。$k=4$ 时，九个四极分量合计的 $X_3$ 与 $X_E$ 均方根分别为 111.18、32.30。只看四维标量会漏掉它们。],[At $ell=2$ and $mu=2$ the four-dimensional curvature trace vanishes for every zero-frequency line. Neither $D$ nor $Q$ vanishes. For $k=4$ the nine-component RMS values of $X_3$ and $X_E$ are 111.18 and 32.30. A spacetime scalar measurement alone misses them.])]
#proof([这里的零频极限会消去正频率的真空对。没有对未平滑的局部应力平方取点值。],[The zero-frequency limit removes positive-frequency vacuum pairs. No point value of unsmeared squared stress is used.])

#sub("手算一条不会被平均掉的线","A surviving line by hand")
#bi([仍取 $ell=2$，但先不指定质量。令 $i=j=k$，$sigma=+1$，$lambda=lambda_k$，则],[Keep $ell=2$ and leave the mass free. Put $i=j=k$, $sigma=+1$ and $lambda=lambda_k$. Then])
$ D=lambda-2/lambda, quad Q=lambda+k(k+2)/lambda, quad F=3Q/2, $
$ psi=-(D+3Q/2)/5, quad phi=-Q/2. $
#bi([取 $k=4,mu=100$，有 $lambda=sqrt(10024)$，$X_3$ 单线系数约为 1002.56。下一节求出总权重 2，故均方根需乘 $sqrt(2)$。],[At $k=4,mu=100$, $lambda=sqrt(10024)$ and the single-line $X_3$ coefficient is about 1002.56. The next section supplies a total weight of two, so multiply by $sqrt(2)$ for the RMS.])

#sec(13,B,"对所有看不见的模式求和","Summing the unresolved modes")
#bi([时间窗取单位积分的高斯，物理标准差为 $sigma_t$，记 $tau=sigma_t/R>0$。幅度乘 $e^(-tau^2 nu^2/2)$。记 $B_(i j)^sigma=e^(-tau^2 nu^2)z_(i j)^(sigma) (z_(i j)^sigma)^top$，此处 $B$ 是协方差矩阵因子。在允许的 $i,j$ 上求和，即],[Use a unit-area Gaussian clock of physical standard deviation $sigma_t$, with $tau=sigma_t/R>0$. It multiplies amplitudes by $e^(-tau^2 nu^2/2)$. Write $B_(i j)^sigma=e^(-tau^2 nu^2)z_(i j)^(sigma) (z_(i j)^sigma)^top$ for a covariance factor. Sum over allowed pairs, meaning])
$ abs(i-j)<=ell<=i+j, quad i+j+ell in 2bb(Z). $
#bi([令 $P_j$ 为第 $j$ 阶正交投影，$Z=Z_(k,a)$。对一个单位探头，写 $w_j=norm(P_(j) (W Z))^2$，$m_W=⟨W Z^2⟩_0$。一粒子态的协方差为],[For a unit probe and $Z=Z_(k,a)$, let $P_j$ be the degree-$j$ orthogonal projector. Put $w_j=norm(P_(j) (W Z))^2$ and $m_W=⟨W Z^2⟩_0$. The one-particle covariance is])
$ C_ell = sum_j (w_j-delta_(j k)m_W^2) B_(j k)^+ + sum_j w_j B_(j k)^-
    +1/2 sum_(i,j) G_(i j) B_(i j)^-. $
#bi([第一项从一个粒子到一个粒子，减去原态投影。第二项是已有粒子带来的成对增强。末项是真空贡献。把成对产生算符作用在一粒子态上，两种真空配对给 $2/4$，四种与已有粒子的收缩给 $4/4$。求时间导数的协方差时，各项再乘 $nu^2$。],[The first term projects one-particle transitions away from the initial vector. The second is stimulated pair production. The last is the vacuum contribution. In the three-particle norm, two vacuum contractions give $2/4$, while four involving the occupied particle give $4/4$. Derivative covariances use an additional $nu^2$ on each line.])
#sub("简并求和可精确完成","Degeneracies can be summed exactly")
$ P_(i) (X,Y)=(i+1) U_(i) (X dot Y), quad
 U_i U_j = sum_(r=0)^min(i,j) U_(i+j-2r). $
#bi([第一式是球谐加法公式，第二式由正弦求和得出。#refc(8) 将两个核相乘再夹上单位探头，得到 $G_(i j)=sum_(a,b)M_((i a)(j b))^2=(i+1)(j+1)/(ell+1)$。改为对所有 $W_A$ 求和，按同一公式交换指标，替换如下。],[The first identity is the addition kernel, the second a finite sine sum.#refc(8) Multiply two kernels and test against $W$ on both sides to get $G_(i j)=sum_(a,b) M_((i a)(j b))^2=(i+1)(j+1)/(ell+1)$. To trace over all $W_A$, permute the three degrees in the same identity and use])
$ G_(i j) -> (ell+1)^2 G_(i j), quad w_j -> ((ell+1)(j+1))/(k+1), quad
  sum_A m_A^2=1 quad (ell=0,2,dots,2k). $
#bi([最后一式因 $Z^2=U_0+U_2+dots+U_(2k)$。因此在无限长时间窗中，只有 $j=k$ 的数守恒项留下，权重为 $(ell+1)-1=ell$，只含 $ell=2,4,dots,2k$。],[The last equality follows from $Z^2=U_0+U_2+dots+U_(2k)$. An infinitely long clock keeps just $j=k$ in the number term, with weight $(ell+1)-1=ell$, at degrees $ell=2,4,dots,2k$.])

#sub("单个方向仍可能什么都看不见","A blind direction can remain")
#bi([令 $W=U_2(b dot X)$、$c=a dot b$、$J=k(k+2)$。将 $b$ 拆成平行与垂直两部分，投影到第 $k$ 阶，得到],[Put $W=U_2(b dot X)$, $c=a dot b$ and $J=k(k+2)$. Resolving $b$ parallel and transverse to $a$ and projecting onto degree $k$ gives])
$ w_k-m_W^2 = (16c^2(1-c^2))/(3J)+(16(1-c^2)^2(J-3))/(45J). $
#bi([平行时为零。$k=4$ 且两轴正交时为 $14/45$。程序一面在余弦坐标上做正交多项式投影，一面用三个角坐标的网格直接积分整个 $S^3$ 的加法核。],[It vanishes on axis and equals $14/45$ at right angles for $k=4$. The code compares an orthogonal-polynomial projection in two cosines with direct integration of the addition kernel over three angular coordinates.])

#sec(14,B,"一只钟能平均掉多少涨落？","What does a longer clock remove?")
#bi([固定 $k=4,mu=100,ell=2$。表中各列是九个实探头的方差之和再开方，等于空间均方根，不再除以三。所有物理曲率读数均需乘 $zeta/R^2$。],[Fix $k=4,mu=100,ell=2$. Each column is the square root of the sum of variances over nine orthonormal probes. This is a spatial RMS, without another division by three. Multiply by $zeta/R^2$ to obtain physical curvature.])
#tbl((1fr,1.2fr,1.2fr,1.2fr),[$tau$],[$X_3$],[$X_4$],[$X_E$],
  [0.005],[2,860.64],[651,866.61],[31,035.07],
  [0.01],[2,860.52],[43,272.01],[1,161.83],
  [1],[2,847.64],[562.13],[735.21],
  [10],[2,002.37],[396.85],[517.09],
  [$infinity$],[1,417.83],[282.39],[366.27])
#chart("clock")
#caption(bi([图 3　左图把三种几何响应放在同一个量纲下。右图只取一个轴对称探头，纵轴为 $X_3$ 的均方根。与原态同轴的探头在长时间极限变盲。],[Figure 3. Left, three geometric responses in common units. Right, RMS of $X_3$ for one zonal probe. The probe aligned with the occupied axis becomes blind in the long-time limit.]))
#bi([短时间窗会放进许多高频的成对项。中间一段，真空对已被压低，邻阶间的低频拍动还在。再等久一点，拍动也被滤去，只剩能量简并。用相同的公式算两个时刻之间的对称相关，只须给每条线再乘 $cos(nu Delta eta)$。],[Short windows admit many high-frequency pairs. In the middle region, pair terms have decayed while beats between nearby shells remain. A longer window removes those beats, leaving degeneracy. A two-time symmetrised correlation follows by multiplying each line by $cos(nu Delta eta)$.])
#panel(bi([*数量级。* 令 $R=10^6 ell_P$，$ell_P=sqrt(G)$。最末行相对背景空间曲率 $6/R^2$ 的涨落为 $1417.83 zeta/6 approx 1.50 times 10^(-10)$。这个小宇宙只为示范单位换算，没有用今天的宇宙拟合参数。],[*Scale check.* Set $R=10^6 ell_P$ with $ell_P=sqrt(G)$. In the last row the RMS relative to the background spatial curvature $6/R^2$ is $1417.83 zeta/6 approx 1.50 times 10^(-10)$. This small universe illustrates units. No parameters were fitted to our universe.]))

#sec("14A",B,"让张量代价去量同一份涨落","Measuring the same noise with tensor prices")
#bi([现在可以把两条思路接在一处。第 10 节把尺子缩到一个点。若尺子有长度，上一页的曲率还能读回多少？在一张静态切片上固定中心 $p$。以下长度均除以 $R$，曲率均乘 $R^2$。],[We can now join the two calculations. Section 10 shrank the instrument to a point. How much curvature from the preceding page can a finite instrument read? Fix a centre $p$ on a static slice. Measure lengths in units of $R$ and curvatures in units of $1/R^2$.])
#sub("用圆球标定一把有限长的尺","Calibrating a finite cross on a round sphere")
#bi([用第 6 节的十字，在单位背景上取 $0<r<pi/2$。记两条对角线分别计价之和为 $4rho$，合并后的 $H_M^↑$ 为 $J$。由读数解出邻近 1 的截面曲率 $kappa$。],[Take the cross of Section 6 with $0<r<pi/2$ on the unit background. Let its diagonal prices sum to $4rho$ separately and to $J$ jointly under $H_M^↑$. Infer a sectional curvature $kappa$ near one by solving])
$ s(r)=2arcsin(frac(sin r,sqrt(2))), quad overline(s)=J/(2sqrt(2))=s(sqrt(kappa)rho)/sqrt(kappa). $
#bi([背景值为 $rho=r$、$overline(s)=s(r)$。因 $s''<0$，有 $r s'-s<0$。记 $delta$ 为首变分。对所有朝向均匀平均，乘六得到空间标量读数。],[At baseline $rho=r$ and $overline(s)=s(r)$. Since $s''<0$, we have $r s'-s<0$. Let $delta$ denote first variation. Average over all orientations at the centre and multiply by six to read scalar curvature.])
$ delta kappa = frac(2(delta overline(s)-s' delta rho),r s'-s), quad
 zeta X_(3,r)=6 bb(E)_"rot" delta kappa. $
#sub("四条边稍不相等时，联合价格怎样变？","What if the four sides become unequal?")
#bi([令边长为 $s_i$。第 6 节给 $J<=sqrt(2sum_i s_i^2)$。另取一个边长正好为 $s_i$ 的近正方形，四点共圆。由 $sum_i arcsin(s_i/(2b))=pi$ 光滑解出外接半径 $b$。中心映到圆心。原先中心距离和对角距离的约束都有严格余量。],[Write the side lengths as $s_i$. Section 6 gives $J<=sqrt(2sum_i s_i^2)$. For a lower bound use a cyclic quadrilateral with sides $s_i$ close to a square. Its radius $b$ varies smoothly by $sum_i arcsin(s_i/(2b))=pi$. Send the centre to the circumcentre. Both the radial and diagonal constraints have strict slack initially.])
#bi([上界平方减此构型的对角线和平方，等于两条对角线的长度差平方，加八倍两中点的距离平方。两项都是二阶小量。因此 $delta overline(s)=sum_i delta s_i/4$，即使最优图像不唯一。],[The squared upper bound minus the squared sum of the two realised diagonals is their squared length difference plus eight times the squared distance between their midpoints. Both are second order. Hence $delta overline(s)=sum_i delta s_i/4$, even without a unique optimiser.])
#sub("一条边的变化只需一次积分","A single path integral per edge")
#bi([对 $e^(-2Psi)gamma$，固定端点的首阶长度变化为 $-integral Psi dif l$，沿未扰动的短弧积分。路径本身的一阶变化因测地线驻值而消失。移动端点的贡献也在 $delta overline(s)-s' delta rho$ 中抵消。由正方形对称，每个顶点只剩相同的径向系数。四点一起径向移动时该差为零，故系数为零。],[For $e^(-2Psi)gamma$ the first length change at fixed endpoints is $-integral Psi dif l$ along the old short arc, by stationarity of geodesic length. Endpoint motions also cancel in $delta overline(s)-s' delta rho$. Square symmetry leaves only equal radial coefficients at all vertices. A common radial motion gives zero, so every coefficient vanishes.])
#sub("要从哪里拿到这些距离？","Where do these lengths come from?")
#bi([可在度量上解测地线，也可设想用许多局部标定过的驻波读数，沿一条已知路径累加小步长，再比较不同路径。第 2 节的 $F_2$ 虽在远处混淆两极，沿光滑路径取网格极限仍给出弧长。若只给两个端点的偶模读数，缺失的路径信息仍无从恢复。],[One can solve for geodesics from the metric. Alternatively, sum small, locally calibrated standing-wave increments along known paths, then compare paths. Even $F_2$ of Section 2 gives arc length in the fine-mesh limit along a smooth path despite the antipodal ambiguity. Endpoint readings alone cannot supply the missing path information.])
#proof([这一定义以圆球的精确关系标定，消除了第 7 节小半径近似本身在圆球上的偏差。先固定 $r$ 再线性化。],[Exact spherical calibration removes the round-space bias of the small-radius approximation in Section 7. Linearisation is at fixed $r$.])

#sec("14B",B,"一种会漏掉整阶信号的测量半径","A radius that hides an entire harmonic degree")
#bi([令 $Z_(ell) (x)=U_(ell) (x)/(ell+1)$，使 $Z_(ell) (1)=1$。对任一 $ell$ 阶谐波 $W$，在离 $p$ 等角距 $t$ 的小球面上平均，得到 $Z_(ell) (cos t) W(p)$。这由第 13 节的投影核及旋转不变性给出。],[Set $Z_(ell) (x)=U_(ell) (x)/(ell+1)$, so $Z_(ell) (1)=1$. Averaging any degree-$ell$ harmonic $W$ over points at angle $t$ from $p$ gives $Z_(ell) (cos t) W(p)$ by rotational invariance and the projection kernel of Section 13.])
$ I_ell=integral_0^r Z_(ell) (cos t)dif t, quad
 J_ell=integral_(-s/2)^(s/2) Z_(ell) (b cos t)dif t, quad b=(cos r)/(cos(s/2)). $
#bi([第一项走半条对角线。第二项把一条边的中点取为 $t=0$。弧上位置向量与 $p$ 的内积满足简谐方程，两端均为 $cos r$，所以是 $b cos t$。对 $Psi=zeta psi W$，上一页两种平均变化即为 $-zeta psi W(p)$ 乘以上述两积分。],[The first integral runs along a half diagonal. The second uses the midpoint of a side as $t=0$. The dot product with $p$ solves a harmonic oscillator with endpoint values $cos r$, hence equals $b cos t$. For $Psi=zeta psi W$ the averaged variations of $rho$ and $overline(s)$ are these integrals times $-zeta psi W(p)$.])
#panel[#bi([*命题 3　有限半径的响应。* 对 $ell>=2$，将上式代入第 14A 节并用 $X_3=-4d psi W(p)$，逐阶得到],[*Proposition 3. Finite-radius response.* For $ell>=2$, substitute in Section 14A and use $X_3=-4d psi W(p)$. Degree by degree,])
$ X_(3,r)=T_(ell) (r) X_3, quad T_(ell) (r) = frac(3(J_ell-s'I_ell),(L-3)(r s'-s)). $]
#bi([展开 $Z_(ell) (cos t)=1-L t^2/6+L(3L-4)t^4/360+O(t^6)$，得 $T_ell=1-L r^2/25+O_(ell) (r^4)$。另一端先取变分再令 $r$ 从左趋于 $pi/2$，此时 $s'->0$，$J_ell->s Z_(ell) (0)$，故],[Expanding $Z_(ell) (cos t)=1-L t^2/6+L(3L-4)t^4/360+O(t^6)$ gives $T_ell=1-L r^2/25+O_(ell) (r^4)$. At the other end take the variation first, then let $r$ approach $pi/2$ from below. Since $s'->0$ and $J_ell->s Z_(ell) (0)$,])
$ lim_(r arrow.t pi/2) T_(ell) (r)= -frac(3sin((ell+1)pi/2),(L-3)(ell+1)). $
#bi([于是每个正的四倍数阶都至少有一个半径令其整阶线性读数消失。这个结论针对朝向平均后的仪器。不同阶的零点可以不同。],[Thus every positive multiple of four has at least one radius that erases its entire linear signal in this orientation average. The radii can differ between degrees.])
#chart("aperture",w:97%)
#caption(bi([图 4　左图空心点为测地线核对。右图放大四阶的反号区域。越过零点后，空间图案的正负颠倒，方差仍非负。],[Figure 4. Circles on the left mark independent ray checks. The right panel enlarges the sign reversal at degree four. The pattern flips sign while the variance stays nonnegative.]))

#sec("14C",B,"从读数能推回多少引力？","How much gravity can the reading recover?")
#sub("四阶零点可以手算到只剩三角函数","Reducing the degree-four zero to trigonometry")
#bi([由 $5Z_4(x)=16x^4-12x^2+1$，可直接积出],[From $5Z_4(x)=16x^4-12x^2+1$ one obtains])
$ 5 I_4 &= r+sin(2r)+frac(sin(4r),2), \
  5 J_4 &= (6b^4-6b^2+1)s+(8b^4-6b^2)sin s+b^4 sin(2s). $
#bi([对下列两端点用 200 位二进制区间算术，$T_4$ 分别约为 $+3.04 times 10^(-16)$ 和 $-2.27 times 10^(-17)$。由连续性，至少有一个零点满足],[At these two endpoints 200-bit ball arithmetic gives $T_4$ near $+3.04 times 10^(-16)$ and $-2.27 times 10^(-17)$, respectively. By continuity at least one zero satisfies])
$ 1.376689376359501 < r_∗ < 1.376689376359502. $
#bi([另取 $Psi=epsilon Z_(ell) (cos t)$，在极坐标直接解测地线，$t$ 为极角，下式点号表示对经度求导。由边的中点出发，令 $dot(t)=0$，调起点使经度走过 $pi/4$ 时恰到极角 $r$。],[Independently take $Psi=epsilon Z_(ell) (cos t)$ and integrate the geodesic in polar angle $t$. Dots here are longitude derivatives. Start at the side midpoint with $dot(t)=0$ and vary the starting angle until a longitude change $pi/4$ reaches $t=r$.])
$ dot.double(t)=sin t cos t + 2cot t dot(t)^2-(partial_t Psi)(sin^2 t+dot(t)^2). $
#bi([用所得长度反解 $kappa$，再对 $epsilon$ 作四阶中心差分。对四个阶数、三个半径，数值结果与第 14B 节的最大差约 $1.5 times 10^(-11)$。],[Infer $kappa$ from the resulting lengths, then take a fourth-order centred difference in $epsilon$. Four degrees and three radii give a maximum discrepancy of about $1.5 times 10^(-11)$ against Section 14B.])
#sub("看不见的份额还在方程里","The missing share remains in the equations")
#bi([取第 14 节的长时间极限。第 17 节的标量内禀曲率项除去 $zeta^2$ 后为 $C_S=sum_ell ⟨abs(X_(3,ell))^2⟩/(8d)$，其中每阶合计所有分量，尖括号还包括连通平均。若直接代入有限尺的读数，每阶多乘 $T_ell^2$，得到 $C_r$。],[Use the long-clock limit of Section 14. The intrinsic scalar term of Section 17 divided by $zeta^2$ is $C_S=sum_ell ⟨abs(X_(3,ell))^2⟩/(8d)$, with a connected average and a trace within each degree. Substituting finite readings weights each term by $T_ell^2$, giving $C_r$.])
#tbl((.75fr,1fr,1fr,1fr,1fr),
  [$r$],[$T_4$],[$"RMS"_4$],[$C_r/C_S$],[$B_4$],
  [0 #bi("极限","limit")],[1],[934.29],[100%],[$infinity$],
  [0.50],[0.77332],[722.51],[77.32%],[802],
  [1.00],[0.26394],[246.60],[36.94%],[207],
  [$r_∗$],[0],[0],[10.88%],[$infinity$],
  [1.50],[$-0.02537$],[23.70],[5.51%],[374])
#caption(bi([第三列是四阶空间曲率读数的均方根，单位 $zeta/R^2$。第四列合计二、四、六、八阶。末列是校正四阶读数的误差放大上界。],[Column three is the degree-four RMS in units $zeta/R^2$. Column four combines degrees 2, 4, 6 and 8. The last bounds error amplification in the degree-four inversion.]))
#proof([每条长度误差至多 $zeta epsilon$，则 $abs(delta rho)<=zeta epsilon/2$，$abs(delta overline(s))<=zeta epsilon$。对一个单位四阶分量除回 $T_4$ 后，线性误差至多 $B_4 epsilon$，其中 $B_4=12(1+s'/2)/((s-r s')abs(T_4))$。零点要换半径。表中改变的是仪器，真实的 $C_S=60761.64$ 从未变化。],[Length errors at most $zeta epsilon$ give $abs(delta rho)<=zeta epsilon/2$ and $abs(delta overline(s))<=zeta epsilon$. Dividing a unit degree-four component by $T_4$ bounds its linear error by $B_4 epsilon$, with $B_4=12(1+s'/2)/((s-r s')abs(T_4))$. At a zero use another radius. The actual $C_S=60761.64$ never changes.])

#sec(15,B,"同一份应力还会激发什么？","What else does the stress excite?")
#bi([仅算标量会漏掉两类几何贡献。把度量写为三加一分解。取横向向量移位 $beta_i$ 和横向无迹空间扰动 $h_(i j)^"TT"$，空间向量规范项置零。以 $zeta$ 为单位，分别记单模幅度为 $b,h$。单位球面上的粗 Laplace 本征值是 $-(L-1)$ 和 $-(L-2)$。#refc(9)],[A scalar calculation misses two other channels. In the space-plus-time split take a transverse shift $beta_i$ and a transverse traceless spatial perturbation $h_(i j)^"TT"$. Set the spatial vector gauge mode to zero. Denote their amplitudes in units of $zeta$ by $b,h$. The unit-sphere rough Laplacian has eigenvalues $-(L-1)$ and $-(L-2)$.#refc(9)])
#sub("横向动量改变移位","Transverse momentum gives a shift")
#bi([选择辐射没有自由涡旋。对单位横向向量谐波 $V$，角重叠为 $⟨V^a Y_I nabla_a Y_J⟩_0$。把导数移到另一因子会变号。故对 $-dot(ϕ)nabla_a ϕ$ 作投影，略去相位和角重叠，动量系数的模与移位满足],[Set free radiation vorticity to zero. A unit transverse vector harmonic $V$ gives overlap $⟨V^a Y_I nabla_a Y_J⟩_0$. Moving the derivative to the other factor reverses its sign. Projecting $-dot(ϕ)nabla_a ϕ$ gives, up to phase and overlap,])
$ abs(U_V)=abs(u+sigma v)/(2sqrt(u v)), quad -d b/2=2 U_V. $
#bi([第二式来自 $nabla^j (nabla_i V_j+nabla_j V_i)=-d V_i$ 的动量约束。这个向量没有独立的传播波。],[The second equation is the momentum constraint since the divergence of the symmetrised derivative of $V$ is $-d V_i/2$. There is no independent propagating vector wave.])
#sub("横向无迹应力激发引力波","Transverse traceless stress drives waves")
#bi([对单位张量谐波 $T$，角重叠为 $⟨T^(a b)nabla_a Y_I nabla_b Y_J⟩_0$。略去此因子后，应力系数为 $1/sqrt(u v)$。混合空间 Ricci 张量的无迹变分为 $L h/2$，四维还多出 $h''/2$。因此],[For a unit tensor harmonic $T$ the angular overlap is $⟨T^(a b)nabla_a Y_I nabla_b Y_J⟩_0$. Dividing it out leaves stress amplitude $1/sqrt(u v)$. The mixed spatial Ricci variation is $L h/2$, and the spacetime tensor adds $h''/2$. Thus])
$ h'' + L h = 4e^(-"i" nu eta)/sqrt(u v), quad
 h_0 = 4/(sqrt(u v)(L-nu^2)). $
#bi([下节的选择定则给 $abs(i-j)+s<=ell<=i+j-s$，$s=1,2$。取 $mu>=1$，数守恒线满足 $abs(nu)<=abs(i-j)$，成对线满足 $nu>=i+j+2$，均避开张量波极点。],[The next section gives $abs(i-j)+s<=ell<=i+j-s$ for spin $s=1,2$. For $mu>=1$ a number line has $abs(nu)<=abs(i-j)$ and a pair line has $nu>=i+j+2$, excluding tensor resonance.])
#panel(bi([在 $k=4,mu=1$ 的例子里，取 $j=8,ell=6$。此时 $nu^2=16$，$L=48$，恰好 $3nu^2=L$。第 19 节会说明，这是一条正密度、零压强的几何谱线。],[At $k=4,mu=1$, choose $j=8,ell=6$. Then $nu^2=16$ and $L=48$, so $3nu^2=L$. Section 19 will identify this as a geometric line of positive density and zero pressure.]))

#sub("归一化检查","Normalisation check")
#bi([若横向模式已归一化，则 $⟨norm((nabla_i V_j+nabla_j V_i)/2)^2⟩_0=d/2$，而 $⟨norm(T)^2⟩_0=1$。这两个因子直接决定平均方程里的剪切项。把两个手征只算一个，会把正贡献减半。],[A normalised vector satisfies $⟨norm((nabla_i V_j+nabla_j V_i)/2)^2⟩_0=d/2$ while $⟨norm(T)^2⟩_0=1$. These factors determine shear in the averaged equations. Omitting one handedness would halve the positive contribution.])

#sec(16,B,"两种横向重叠的精确计数","Counting the transverse overlaps")
#bi([本节把所有输入与输出的角重叠模方相加，包括两种手征。在 $S^3 ≃ "SU"(2)$ 上，标量次数 $i$ 对应左右自旋同为 $a=i/2$，归一化模是 $sqrt(2a+1)$ 乘矩阵元。#refc(12) 令 $b=j/2$。在左不变标架下，梯度作用在右指标上，为 $-2"i" J_c$。],[Sum squared overlaps over both input shells and all output polarisations. On $S^3 ≃ "SU"(2)$ the scalar of degree $i$ has left and right spin $a=i/2$ and normalised modes equal to matrix elements times $sqrt(2a+1)$.#refc(12) Set $b=j/2$. In a left-invariant orthonormal frame a gradient acts by $-2"i" J_c$ on the right index.])
#sub("只需相邻自旋间的一个量","One adjacent-spin norm suffices")
#bi([令 $P_t$ 是 $a ⊗ b$ 中总自旋 $t$ 的投影。定义 $V(t)=sum_c norm(P_(t-1) J_(b,c) P_t)^2_"HS"$。由角动量合成得到],[Let $P_t$ project onto total spin $t$ in $a ⊗ b$. Define $V(t)=sum_c norm(P_(t-1) J_(b,c) P_t)^2_"HS"$. Angular momentum addition gives])
$ V(t)= (( (a+b+1)^2-t^2)(t^2-(a-b)^2))/(4t). $
#bi([可用递推验证。$J_b$ 为自旋一，只连接 $t-1,t,t+1$。对角块等于 $c_t J$，其中 $c_t=(t(t+1)+b(b+1)-a(a+1))/(2t(t+1))$。用 $J_b^2=b(b+1)$ 取迹得到],[For a check, the spin-one operator $J_b$ connects only $t-1,t,t+1$. Its diagonal block is $c_t J$ with $c_t=(t(t+1)+b(b+1)-a(a+1))/(2t(t+1))$. Trace $J_b^2=b(b+1)$ to obtain])
$ V(t)+V(t+1)=(2t+1)(b(b+1)-c_t^2 t(t+1)). $
#bi([顶端 $V(a+b+1)=0$，自旋零的对角贡献为零。代入即验。],[At the top $V(a+b+1)=0$. The spin-zero diagonal term vanishes. Substitution verifies the formula.])
#sub("把梯度投到横向子空间","Projection onto transverse modes")
#bi([横向自旋 $s$ 的左右自旋为 $t=(ell+s)/2$ 与 $t-s$，可互换。较小者须至少为 $abs(a-b)$，较大者不能超过 $a+b$，且 $i+j-ell-s$ 为偶数。其他项为零。将两个标量矩阵元相乘，在左边用 Clebsch–Gordan 正交性求和，剩下公共因子 $(i+1)(j+1)$。],[A transverse spin-$s$ harmonic has left and right spins $t=(ell+s)/2$ and $t-s$, in either order. Both must lie between $abs(a-b)$ and $a+b$, with $i+j-ell-s$ even. Other terms vanish. Multiplying normalised matrix elements and summing left Clebsch–Gordan coefficients leaves the common factor $(i+1)(j+1)$.])
$ G_V=8(i+1)(j+1)V(t), quad
 G_T=32(i+1)(j+1) (V(t)V(t-1))/(2t-1). $
#bi([两次梯度要跨两级，只能经过自旋 $t-1$。其上缩并一个梯度对，按旋转对称性是单位阵的倍数，除以维数 $2t-1$ 即得系数。迹和反对称部分都跨不了两级。固定一个归一化初态时，按不可约性将总和除以 $(k+1)^2$。轴对称态的横向均值为零，因为两侧自旋不同，不能组成对角旋转下的单态。],[Two gradients spanning two steps must pass through spin $t-1$. Contracting one pair there gives a scalar matrix by rotational symmetry, hence division by its dimension $2t-1$. Trace and antisymmetric pieces cannot span two steps. A fixed normalised input divides the result by $(k+1)^2$ by irreducibility. A zonal state has zero transverse mean since unequal spins cannot form a diagonal singlet.])

#proof([表示的核对。固定左自旋 $q$，将右自旋 $q$ 与标架自旋 $s$ 耦合为 $r$。粗 Laplace 算符的负号对应 $(2J+S)^2=2q(q+1)+2r(r+1)-s(s+1)$。当 $abs(q-r)=s$ 时，散度目标的自旋至多为 $s-1$，没有同表示的像。两手征维数相加为 $2((ell+1)^2-s^2)$，与完整横向基计数相同。],[Representation check. At fixed left spin $q$, couple right spin $q$ with frame spin $s$ to get $r$. The negative rough Laplacian is $(2J+S)^2=2q(q+1)+2r(r+1)-s(s+1)$. For $abs(q-r)=s$ the divergence target of spin $s-1$ lacks this representation. The two handednesses give $2((ell+1)^2-s^2)$ modes, exhausting the transverse count.])

#sec(17,C,"平方项会留下来，但符号不统一","Quadratic terms survive with both signs")
#bi([以下平均遍及一张完整的紧致空间切片。空间度量记作 $g$，体积为 $V_g$。定义体积半径 $a_V=(V_g/(2pi^2))^(1/3)$ 和真实体积平均 $⟨ dot ⟩_g$。用 $K_(i j)=-cal(L)_n g_(i j)/2$ 表示外曲率，$n$ 是未来单位法向。此处 $K$ 为外曲率迹。],[Average over the whole compact slice. For its spatial metric $g$ and volume $V_g$ define the volume radius $a_V=(V_g/(2pi^2))^(1/3)$ and proper-volume average $⟨ dot ⟩_g$. With future unit normal $n$ write $K_(i j)=-cal(L)_n g_(i j)/2$. Here $K$ denotes the extrinsic trace.])
$ cal(C)=a_V^2 ⟨cal(R)_3⟩_g-6, quad
 cal(T)=a_V^2 ⟨K^2-K_(i j)K^(i j)⟩_g. $
$ 16pi G a_V^2 ⟨rho⟩_g+2 Lambda a_V^2 -6=cal(C)+cal(T). $
#bi([这是哈密顿约束的积分形式。#refc(10) 右侧包含几何差异。若保持空间体积，正的右侧要求更高的平均物质密度。若把同一项移到背景 Friedmann 方程的物质一侧，其符号反过来。],[This is the integrated Hamiltonian constraint.#refc(10) At fixed volume a positive geometric difference on the right requires a higher mean material density. Moving the same term to the source side of a background Friedmann equation reverses its sign.])
#sub("内禀曲率的二次项","Intrinsic curvature to second order")
#bi([对 $g=R^2 e^(-2Psi) gamma$，第 8 节的公式在闭空间分部积分后给出],[For $g=R^2 e^(-2Psi) gamma$, integrate the formula of Section 8 by parts on the closed space. Then])
$ cal(C)+6=frac(⟨e^(-Psi)(6+2norm(nabla Psi)^2)⟩_0,⟨e^(-3Psi)⟩_0^(1/3)). $
#bi([展开到二阶，$⟨Psi⟩_0=0$，得到 $2⟨norm(nabla Psi)^2-3Psi^2⟩_0$。张量模式符号相反。将度量除去 $R^2$，正规化的总曲率泛函的首变分核是],[Expand to second order with $⟨Psi⟩_0=0$ to get $2⟨norm(nabla Psi)^2-3Psi^2⟩_0$. Tensor modes have the opposite sign. Removing $R^2$, the first variation of normalised total curvature pairs a metric variation with])
$ -op("Ric")^i_j + (cal(R)_3/2-⟨cal(R)_3⟩_g/6)delta^i_j. $
#bi([这里略去公共体积因子。圆度量上该核为零。因此任意二阶度量修正都不改这个二次系数。对横向无迹方向再变分，只有混合 Ricci 项，给 $-L h/2$。Taylor 展开再除二。不同表示在空间积分下正交。],[A common volume factor is suppressed. This kernel vanishes on the round metric. Thus an unknown second-order metric correction cannot change this quadratic coefficient. Differentiating in a transverse traceless direction leaves the mixed Ricci variation $-L h/2$. Taylor expansion contributes another half. Inequivalent representations are orthogonal after spatial integration.])
#panel[$ cal(C) = zeta^2 sum_(ell,A) (2d abs(psi_A)^2 - L/4 abs(h_A)^2)+O(zeta^3). $
#bi([简写的求和分别遍历标量和张量基。$O(zeta^3)$ 指固定平滑形状的微扰展开。],[The shorthand sums over the respective scalar and tensor bases. The remainder refers to perturbations of fixed smooth shape.])]

#sec(18,C,"压强必须再用一条方程","Pressure needs a second equation")
#bi([固定同一切片，选时间坐标使 lapse 也就是法向钟速 $N$ 满足 $⟨N⟩_g=1$。把移位记为 $beta$，$D_t=partial_t-cal(L)_beta$，记 $S$ 为物质空间应力迹，$A_m=4 pi G(rho+S)-Lambda$。体积导数和外曲率迹方程为#refc(10)#refc(13)],[On the same slices normalise the lapse $N$, the local rate of normal clocks, by $⟨N⟩_g=1$. Write $D_t=partial_t-cal(L)_beta$ for shift $beta$, let $S$ denote the spatial stress trace and put $A_m=4pi G(rho+S)-Lambda$. The volume and trace equations are#refc(10)#refc(13)])
$ 3dot(a)_V/a_V=-⟨N K⟩_g, quad D_t K=-Delta_g N + N(K_(i j)K^(i j)+A_m). $
#bi([对封闭空间，$partial_t⟨f⟩_g=⟨D_t f⟩_g-op("Cov")_(g) (f,N K)$。令 $sigma_(i j)=K_(i j)-g_(i j) K/3$。再求一次体积导数，得到准确关系],[On a closed slice $partial_t⟨f⟩_g=⟨D_t f⟩_g-op("Cov")_(g) (f,N K)$. Put $sigma_(i j)=K_(i j)-g_(i j) K/3$. A second derivative of the volume yields the exact relation])
$ 3dot.double(a)_V/a_V &= -⟨N^2 A_m⟩_g + 2/3 op("Var")_(g) (N K) - ⟨N^2 norm(sigma)^2⟩_g \
& quad - ⟨norm(nabla_g N)^2⟩_g - ⟨K D_t N⟩_g. $
#sub("约定一个可被推翻的判据","An explicit diagnostic convention")
#bi([定义 $H_V=dot(a)_V/a_V$。下式精确定义几何密度 $rho_g$ 和压强 $p_g$。物质一侧保留未经 lapse 加权的法向源平均。换一套分组，几何项的解释也要随之改变。],[Let $H_V=dot(a)_V/a_V$. The following equations define the geometric density $rho_g$ and pressure $p_g$. Keep the unweighted normal matter averages on the source side. Moving lapse weights between terms changes the interpretation.])
$ 6(H_V^2+a_V^(-2)) &=16pi G (⟨rho⟩_g+rho_g)+2 Lambda, \
3dot.double(a)_V/a_V &= -⟨A_m⟩_g -4pi G(rho_g+3p_g). $
#bi([以下只报告首阶涨落的二次收缩。静态背景上 $H_V^2$ 到二阶为零。提取共同单位后记],[We report only quadratic contractions of the first-order fluctuations. On the static background $H_V^2$ vanishes through second order. In common units write])
$ (E,P_g,A)=frac(16pi G R^2,zeta^2) (rho_g,p_g,rho_g+3p_g), quad P_g=(A-E)/3. $
#panel(bi([比值 $w_g=P_g/E$ 只在 $E!=0$ 时有意义。尘埃的必要瞬时条件是 $E>0,A=E$，宇宙学常数的是 $E>0,A=-2E$。独立守恒以及对扰动的响应都还没有检验。],[The ratio $w_g=P_g/E$ is meaningful only for $E!=0$. Necessary instantaneous conditions are $E>0,A=E$ for dust and $E>0,A=-2E$ for a cosmological constant. Separate conservation and the response to perturbations remain to be tested.]),warn:true)

#proof([切片检查。静态情形改变法向，使其与旧法向相差一个小的梯度倾斜 $zeta nabla chi$。若只看零频项，外曲率会加上符号依约定的 Hessian，旧剪切与它积分正交。Bochner 恒等式给 $⟨(Delta chi)^2-norm(nabla^2 chi)^2⟩_0=2⟨norm(nabla chi)^2⟩_0$。单独的 $E$ 因而减少这一数值。物质读数和体积也在变。],[Slicing check. Tilt the static normals infinitesimally by $zeta nabla chi$. At zero frequency the added extrinsic Hessian is orthogonal to the old shear after integration. The Bochner identity gives $⟨(Delta chi)^2-norm(nabla^2 chi)^2⟩_0=2⟨norm(nabla chi)^2⟩_0$. The isolated $E$ decreases by this amount. Both the measured matter and the volume change too.])

#sec(19,C,"三种扰动在同一张表里","All three sectors in one balance")
#bi([设单条谱线有因子 $e^(-"i"nu eta)$。表中幅度已除以 $zeta$，暂未乘角重叠、占据数和时间窗。取对称协方差的平稳平均，$psi phi$ 代表实部 $op("Re")(psi^∗ phi)$。],[Consider a line with carrier $e^(-"i"nu eta)$. Amplitudes omit $zeta$, angular overlap, occupation weights and clock factors. Use stationary symmetrised products. Write $psi phi$ for $op("Re")(psi^∗ phi)$.])
#tbl((.66fr,1.25fr,1.8fr),
  [#bi("扰动","Sector")],[$E$],[$A/4$],
  [#bi("标量","Scalar")],[$-2d psi^2-6nu^2 psi^2$],[$-L phi^2-3nu^2 psi phi-6nu^2 psi^2$],
  [#bi("向量","Vector")],[$d abs(b)^2/2$],[$d abs(b)^2/2$],
  [#bi("张量","Tensor")],[$(L+nu^2)abs(h)^2/4$],[$nu^2 abs(h)^2/4$])
#bi([推导时，用 $R K=3zeta psi' W$，剪切的积分模方来自第 15 节。标量加速度项在化简前为],[Use $R K=3zeta psi' W$ at first order and the shear norms of Section 15. Before simplification the scalar acceleration contribution is])
$ A/4=2phi (2F+Q)+L phi^2 -6abs(psi')^2+3 op("Re")((phi')^∗ psi'). $
#bi([代入 $2F+Q=3psi''-L phi$ 即得表格。漏掉法向钟速与主动源的相关项就会改变答案。],[Insert $2F+Q=3psi''-L phi$ to obtain the table. Dropping the covariance of lapse and active source would change the answer.])
#sub("一条正密度、零压强的线","One positive pressureless line")
$ w_T=frac(3nu^2-L,3(L+nu^2)), quad -1/3<=w_T<=1. $
#bi([代入第 15 节的 $4 -> 8$ 数守恒跃迁。$ell=6$ 时，第 16 节给出的角权重是 $G_T/25=23760/7$。解得 $E=132/7$，$P_g=0$。这是筛出一条频率的结果。同一观测阶数取 $tau=0.25$，把全部允许的三个扇区与真空项加回去，得到 $E=54.874$、$P_g=1.900$。],[For the $4 -> 8$ number transition of Section 15 at $ell=6$, the weight is $G_T/25=23760/7$. This gives $E=132/7$ and $P_g=0$ for a selected frequency. At the same output degree with $tau=0.25$, restoring all allowed lines of all three sectors and the vacuum gives $E=54.874$ and $P_g=1.900$.])
#sub("一个反例足以排除单看标量的推断","Why the scalar sign alone is insufficient")
#bi([固定 $k=4,mu=100$。在零频极限对所有 $ell>=2$ 求和，三项 $E$ 分别是 $-60761.638$、$+89.600$、$+0.051$。合计 $-60671.986$，在这个例子中没有正的暗物质式增量。换到更高的 $k$，正负可以互换。],[For $k=4,mu=100$ sum the zero-frequency terms over all $ell>=2$. The three contributions to $E$ are $-60761.638$, $+89.600$ and $+0.051$. Their sum is $-60671.986$, so this example gives no positive dust-like increment. Higher occupied degrees can reverse the sign.])
#proof([加和的是 $E$ 和 $A$，不能先算各项的 $w$ 再平均。采用的滤波顺序是先对一阶读数平滑，再计算它们的二次组合。],[Add $E$ and $A$, never the individual ratios. Smooth the linear readings first and then form quadratic combinations.])

#panel(bi([若只看 $nu=0$ 的标量项，则 $phi=-Q/(L-6)$，$D>0$ 且 $Q>=D$，故 $abs(phi)>=abs(psi)$，有 $A/E>=2L/d>2$。负的密度配上负的主动引力组合，也能给加速方程一个正贡献。仅凭“排斥”二字不能确认暗能量。],[For the static scalar term alone, $phi=-Q/(L-6)$, $D>0$ and $Q>=D$. Thus $abs(phi)>=abs(psi)$ and $A/E>=2L/d>2$. Negative density with negative active source can still contribute positively to acceleration. Repulsion alone cannot identify dark energy.]))

#sec(20,C,"把所有零频线加完","Summing every surviving line")
#bi([先固定有限的角带宽并取时间窗无穷大，再放开角带宽。只剩 $i=j=k$ 的数守恒线，共有有限项。下式已加完全部 $ell>=2$ 的角简并。取],[First take the infinite-clock limit at finite angular bandwidth, then release that bandwidth. Only number lines $i=j=k$ survive, leaving a finite sum. The formulas below include every output degeneracy at $ell>=2$. Write])
$ x=(k+1)^2, quad b=lambda_k^2/x=1+(mu^2-1)/x, quad beta=1-1/x. $
#bi([本节起 $b$ 表示能量参数。令 $a=1,dots,k$，$L=4a(a+1)$，$p=(L-3)/(L-6)$，$q=3beta/(L-6)-L/(4x)$。每一行内对 $a$ 求和。],[Here $b$ is an energy parameter. Take $a=1,dots,k$, $L=4a(a+1)$, $p=(L-3)/(L-6)$, $q=3beta/(L-6)-L/(4x)$. Sum each row over $a$.])
$ E_S/x &=-sum (4a (p b+q)^2)/((L-3)b), & A_S/x &=-sum (8a L (b+beta)^2)/((L-6)^2 b), \
  E_V/x &=sum_(a=2)^k (4a (1-a^2/x))/(a^2-1), & A_V &=4E_V, \
  E_T/x &=sum (2(1-a^2/x)(1-(a+1)^2/x))/((2a+1)b), & A_T &=0. $
#bi([标量和张量对应 $ell=2a$，向量对应 $ell=2a-1$。张量末项自动为零。标量一行直接来自 $D=sqrt(x/b)(b-L/(4x))$ 和 $Q=sqrt(x/b)(b+beta)$。横向两行将 $V(t)=t(x-t^2)/4$ 代入第 16 节即可。],[Scalars and tensors have $ell=2a$, vectors $ell=2a-1$. The last tensor term vanishes. For the scalar line insert $D=sqrt(x/b)(b-L/(4x))$ and $Q=sqrt(x/b)(b+beta)$. In Section 16 use $V(t)=t(x-t^2)/4$ for both transverse lines.])
#chart("balance")
#caption(bi([图 5　左图固定 $mu=1$，总密度从 $k=43$ 到 44 由负变正。右图青线取 $k=1024$，橙线取 $k=524288$。三处过零的密度均为正。每一项都除以 $x$。],[Figure 5. Left, at $mu=1$ the total density changes sign between $k=43$ and 44. Right, teal uses $k=1024$ and orange uses $k=524288$. All three zeros have positive density. Quantities are scaled by $x$.]))
#bi([固定 $b$ 令 $k$ 很大，$E/(x ln k)$ 趋于 $4-b+1/b$，$A/(x ln k)$ 趋于 $12-2b-2/b$。逐行取 $1/a$ 的系数即可，剩余项在求和后为 $O(1)$。在 $b=1$ 时，极限 $w_g=1/3$。],[At fixed $b$ and large $k$, $E/(x ln k)$ tends to $4-b+1/b$ and $A/(x ln k)$ to $12-2b-2/b$. Extract the $1/a$ terms in each row. The remainders sum to $O(1)$ after division by $x$. At $b=1$ the limiting $w_g$ is $1/3$.])

#sec(21,C,"精确相等，也有严格的上限","Exact matches and an upper bound")
#bi([*命题 4。* 取 $m R>=1$。在第 20 节规定的零频、连通、体积平均中，以下三个开区间内各有参数使 $E>0$ 且 $P_g=w E$。区间来自有理数包围，根与密度列是近似值。],[*Proposition 4.* Take $m R>=1$. For the connected zero-frequency volume diagnostic of Section 20, each open interval below contains a value with $E>0$ and $P_g=w E$. The brackets use rational enclosures. Roots and densities are approximate.])
#tbl((.95fr,.55fr,1.3fr,1.35fr,1fr),
  [$k$],[$w$],[$b$ #bi("区间","interval")],[$b$ #bi("数值根","root")],[$E/x$],
  [1,024],[$-1$],[(1.27, 1.28)],[1.276996708],[8.5434],
  [524,288],[0],[(1.13, 1.14)],[1.136901603],[33.8692],
  [524,288],[0],[(1.90, 1.92)],[1.910163620],[16.6181])
#bi([证明分两步。$[A-(1+3w)E]/x$ 的端点值依次约为 $(+0.2711,-0.1167)$、$(-0.1134,+0.0498)$、$(+0.0971,-0.0955)$。附录给出不依赖浮点舍入的符号检验。又因 $abs(q)<p$，$b>=1$ 下 $(dif ((p b+q)^2/b))/(dif b)=p^2-q^2/b^2>0$。向量项不变，张量项递减，所以 $E$ 严格递减，且三个右端点仍为正。连续性给出结论。],[The endpoint values of $[A-(1+3w)E]/x$ are approximately $(+0.2711,-0.1167)$, $(-0.1134,+0.0498)$ and $(+0.0971,-0.0955)$. The appendix certifies their signs without floating-point rounding. Since $abs(q)<p$, $(dif ((p b+q)^2/b))/(dif b)=p^2-q^2/b^2>0$ for $b>=1$. The vector term is constant and the tensor term decreases, so $E$ decreases strictly. It stays positive at all three right endpoints. Apply continuity.])
#sub("为什么不能放大成几倍质量","Why no several-fold enhancement occurs")
#bi([一粒子平均能量密度 $rho_1=lambda_k/(2pi^2 R^4)$。令 $xi=lambda_k ell_P/R$ 为该粒子能量与普朗克能量之比，$H_k=sum_(a=1)^k 1/a$。去掉负标量项，利用 $E_V/x<=4H_k$、$E_T/x<=H_k$，得到],[The mean one-particle density is $rho_1=lambda_k/(2pi^2 R^4)$. Let $xi=lambda_k ell_P/R$ be the particle energy in Planck units and $H_k=sum_(a=1)^k 1/a$. Discard the negative scalar term and use $E_V/x<=4H_k$, $E_T/x<=H_k$. Then])
#panel[$ 0 < rho_g/rho_1 = (zeta E)/(4lambda_k) = (xi^2 E)/(2pi lambda_k^3)
 <= (5 H_k xi^2)/(2pi(k+1)b^(3/2)) <= 5/(4 pi) xi^2 quad (E>0). $]
#bi([最后一步用 $H_k<=1+(k-1)/2$。表中三点乘在 $xi^2$ 前的实际系数仅为 $9.19 times 10^(-4)$、$8.48 times 10^(-6)$、$1.91 times 10^(-6)$。即使压强比恰好吻合，在可信的低能区也无法增重数倍。],[Use $H_k<=1+(k-1)/2$ in the last step. The actual coefficients multiplying $xi^2$ in the three rows are only $9.19 times 10^(-4)$, $8.48 times 10^(-6)$ and $1.91 times 10^(-6)$. A pressure match cannot make this contribution comparable to the particle energy in the low-energy regime.])
#proof([更换静态半径，固定 $m,k$，有 $rho_g=G E/(4pi^3 R^6)$。正值区的 $-(dif ln rho_g)/(dif ln R)>6$。这是不同静态解的比较，下一部分才计算膨胀。],[Across static solutions with fixed $m,k$, $rho_g=G E/(4pi^3 R^6)$. Wherever positive, $-(dif ln rho_g)/(dif ln R)>6$. This compares different static solutions. Part IV evolves an expanding one.])

#sub("测量尺度也能打破相等关系","A resolution check")
#bi([对首行的度量振幅乘 $e^(-sigma^2 L/2)$，二次项遂乘 $e^(-sigma^2 L)$。下表只改变观测分辨率。],[Apply $e^(-sigma^2 L/2)$ to the metric amplitudes of the first example, hence $e^(-sigma^2 L)$ to the quadratic terms. Only the observational resolution changes.])
#tbl((1.45fr,1fr,1fr,1fr,1fr),[$sigma(k+1)$],[0],[1],[3],[10],
  [$E/x$],[8.543],[6.439],[2.979],[$-1.200$],
  [$P_g/E$],[$-1$],[$-1.307$],[$-3.213$],[#bi("密度为负","Negative E")])

#sec(22,C,"把叠加态放进同一台仪器","A superposition in the same instrument")
#bi([让两个归一化驻波 $Z_(k,a),Z_(k,b)$ 同能且正交。由加法公式，它们的内积是 $U_(k) (c)/(k+1)$，其中 $c=a dot b$。把 $N>=3$ 个玻色子全放在第一支或第二支里，制备],[Choose orthogonal normalised standing modes $Z_(k,a),Z_(k,b)$ of equal energy. The addition kernel gives overlap $U_(k) (c)/(k+1)$ with $c=a dot b$. Put all $N>=3$ bosons in one mode or the other and prepare])
$ |Psi_p⟩=sqrt(1-p) |N_a⟩ + e^("i" theta)sqrt(p) |N_b⟩. $
#bi([任意两个应力算符的乘积最多含四个产生或湮灭算符。把一个分支变成另一个需要至少 $2N$ 个，因此一阶和二阶矩都不含相对相位 $theta$。这台仪器无法把叠加和相应的统计混合分开。],[The product of two stress operators contains at most four ladder operators. Connecting these branches requires at least $2N$. First and second moments are therefore independent of the phase $theta$. This instrument cannot distinguish the superposition from the corresponding incoherent mixture.])
#sub("方差中确实有粒子数的平方","The variance really does contain a squared occupation")
#bi([对单个凝聚分支，离开原模式的一粒子跃迁振幅乘 $sqrt(N)$，方差乘 $N$。两分支之间还要加上均值差的平方乘 $p(1-p)$。偶数阶 $ell<=2k$ 的两个标量均值向量是单位向量，内积为 $q_ell=U_(ell) (c)/(ell+1)$。故零频连通权重是],[For one condensate, transitions out of the occupied mode acquire amplitude $sqrt(N)$ and variance factor $N$. Add the between-branch squared mean difference weighted by $p(1-p)$. At even $ell<=2k$ the two scalar mean vectors of the unit-occupation profiles have unit norm and dot product $q_ell=U_(ell) (c)/(ell+1)$. Thus the zero-frequency connected weight is])
$ w_ell^"conn" = N ell +2N^2 p(1-p)(1-q_ell). $
#bi([向量和张量的均值各自为零，只有 $N$ 倍。新增的 $N^2$ 项全进了负号的标量密度，因此第 21 节的上界对本类叠加态仍成立，只要分母改成 $N rho_1$。],[The transverse means vanish in each branch, leaving just the factor $N$. The added $N^2$ term enters the negative scalar density. The positive bound of Section 21 thus still applies to this class, with denominator $N rho_1$.])
#panel[#bi([*容易漏掉的对照。* 如果再加上平均扰动自身的平方，标量权重成为],[*A necessary control.* Restoring the square of the mean perturbation gives the scalar weight])
$ w_ell^"conn" + N^2 [1-2p(1-p)(1-q_ell)] = N ell + N^2. $
#bi([单独调节 $p$ 可以改变涨落的份额，却不能改变这两部分相加的结果。这个恒等式对下一部分的线性演化仍然成立。],[Changing $p$ redistributes power between the connected and mean terms. Their sum remains fixed, including under the linear evolution in Part IV.])]
#proof([这里筛选的是过去的等能数守恒部分。没有把所有宇宙物质都假定为这样的态。],[We select the equal-energy number sector in the past. No assumption about the entire cosmic matter content is made.])

#sub("先把初始条件固定下来","Fixing the initial condition")
#bi([取 $k=1024$、$N=3$、$c=cos(512pi/1025)$，则 $U_(k) (c)=0$。把每粒子的 $E,A$ 都除以 $x$，它们随 $B=2N p(1-p)$ 线性变化。取 $mu=1$，用 $A+2E=0$ 解一个一次方程，得 $B approx 0.155470335$，小根 $p approx 0.026620366$。保持这个权重不变。],[Choose $k=1024$, $N=3$ and $c=cos(512pi/1025)$ so that $U_(k) (c)=0$. Per particle, both $E/x$ and $A/x$ are affine in $B=2N p(1-p)$. At $mu=1$ solve the linear equation $A+2E=0$. It gives $B approx 0.155470335$ and the smaller probability $p approx 0.026620366$. Hold that weight fixed.])

#sec("22A",C,"怎样让相对相位真的出现？","Making the relative phase observable")
#bi([上一页有一个容易误读的条件，$N>=3$。把粒子数减到二，两个应力算符就能一起把一个分支变成另一个。现在直接检验这个差别。],[The condition $N>=3$ matters. With two particles a pair of stress operators can convert one branch into the other. We can test the distinction explicitly.])
$ k=2, quad a dot b=1/2, quad m R=1, quad
 |chi⟩=frac(|2_a⟩+e^("i"theta)|2_b⟩,sqrt(2)). $
#bi([两个球面驻波的轴相隔 $60 degree$，波形却正交，因为 $U_2(1/2)=0$。仍然选择静态过去的等能数守恒部分。对任一 Hermitian 单粒子矩阵 $M$，记其二次量为 $O=sum M_(i j) a_i^† a_j$。],[The axes are $60 degree$ apart, yet the profiles are orthogonal since $U_2(1/2)=0$. Retain the equal-energy number sector of the static past. For a Hermitian one-particle matrix $M$ write $O=sum M_(i j) a_i^† a_j$.])
$ ⟨2_a|O|2_b⟩=0, quad ⟨2_a|O^2|2_b⟩=2 M_(a b)^2. $
#bi([中途恰好每支各有一个量子，两次跃迁都带 $sqrt(2)$。故相对等权统计混合，方差多了 $2 op("Re")(e^("i"theta) M_(a b)^2)$。标量和张量的矩阵元可取为实数，向量因一次时间导数而是纯虚数。这个平方保留了符号。],[The intermediate state has one quantum in each mode. Both transitions carry $sqrt(2)$. Relative to the equal incoherent mixture, the variance gains $2 op("Re")(e^("i"theta) M_(a b)^2)$. Scalar and tensor entries can be real. The vector entry is imaginary from one time derivative. Squaring retains this sign.])
#sub("四个角权重决定这项实验","Four angular weights determine the test")
#bi([表中是传给第 19 节单线公式的权重。对每一列，用第一行加第二行乘以 $cos theta$。下页独立计算第二行。],[These weights multiply the single-line formulas of Section 19. Add the first row to the second times $cos theta$ in each column. The next page derives the second row.])
#tbl((1.3fr,1fr,1fr,1fr,1fr),
  [#bi("权重","Weight")],[$S_2$],[$S_4$],[$V_3$],[$"TT"_2$],
  [#bi("等权混合","Mixture")],[6],[$52/5$],[40],[$320/3$],
  [#bi("相位系数","Phase term")],[$1/2$],[$11/10$],[$-14/3$],[$32/3$])
#panel(bi([因此二阶横向无迹波的方差相对等权混合为 $1+frac(cos theta,10)$ 倍。改相位就能在 90% 与 110% 之间改变这个贡献。两支的该项均值都为零，加回均值平方也不会消去差别。],[The degree-two transverse traceless variance is multiplied by $1+frac(cos theta,10)$ relative to the mixture. A phase change sweeps between 90% and 110%. Both branch means vanish in this sector, so restoring the mean square leaves the contrast intact.]))
#bi([但是，起点四项合计的 $E/(2x)$ 在 $theta=0$、等权混合和 $theta=pi$ 时分别为 $-15.5114$、$-14.0455$、$-12.5796$。相位确实影响了引力诊断量，这一组的总密度始终为负。],[Yet at the start the total $E/(2x)$ is $-15.5114$ at $theta=0$, $-14.0455$ in the mixture and $-12.5796$ at $theta=pi$. Phase affects the gravitational diagnostic. Its total initial density stays negative throughout this family.])
#proof([这里比较固定基底里的两种制备。这个差别不构成对所有经典随机源的排除。第 26 节仍用上一页的三粒子态。],[This comparison concerns specified preparations in a fixed basis. It cannot rule out all classical stochastic sources. Section 26 still uses the three-particle state of Section 22.])

#sec("22B",C,"两粒子实验的角重叠","Angular overlaps for the two-particle test")
#bi([记 $A=Z_(2,a)$、$B=Z_(2,b)$。本页平均都按单位球体积归一化。第 22A 节第一行从第 16、22 节得到。对混合态，分支间的经典均值方差在 $N=2$ 时也适用。求第二行只需两支之间的矩阵元。],[Let $A=Z_(2,a)$ and $B=Z_(2,b)$. Use normalised volume throughout. The first row of Section 22A follows from Sections 16 and 22 since the classical variance of branch means also applies to a two-particle mixture. Only the off-diagonal entries are needed for row two.])
#sub("标量　两个乘积投影","Scalar. Two projections of a product")
#bi([由第 13 节方向公式取 $k=2$、$c=1/2$，得到 $norm(P_2(A B))^2=1/4$。又 $A^2,B^2$ 只含零、二、四阶，各阶交叠为 $1,0,-1/5$，故 $⟨A^2 B^2⟩_0=4/5$。$A B$ 的零阶为零，四阶权重即 $11/20$。二者各乘二。],[The directional formula in Section 13 at $k=2$, $c=1/2$ gives $norm(P_2(A B))^2=1/4$. The overlaps of $A^2$ with $B^2$ at degrees zero, two and four are $1,0,-1/5$. Thus $⟨A^2 B^2⟩_0=4/5$. Since $A B$ has no constant part, degree four contributes $11/20$. Double both values.])
#sub("向量　先除去整体转动","Vector. Remove global rotations")
#bi([令 $Y=(A nabla B-B nabla A)/2$，它无散度。分部积分给],[The field $Y=(A nabla B-B nabla A)/2$ is divergence-free. Integration by parts gives])
$ C=⟨A B nabla A dot nabla B⟩_0=1/4 (24)(-1/5)=-6/5, $
$ ⟨A^2 norm(nabla B)^2⟩_0=8(4/5)-2C=44/5, quad norm(Y)^2=5. $
#bi([对归一化的六个旋转场 $sqrt(2)(X_i partial_j-X_j partial_i)$，将两轴重叠 $U_2(c)/3$ 对旋转求导，投影模方之和为 $2(U_2'(c)/3)^2(1-c^2)=8/3$。选择定则只剩三阶，权重 $5-8/3=7/3$，再乘 $-2$。],[Differentiate $U_2(c)/3$ along the six normalised rotations $sqrt(2)(X_i partial_j-X_j partial_i)$. Their squared projections sum to $2(U_2'(c)/3)^2(1-c^2)=8/3$. The rules leave only degree three with $5-8/3=7/3$. Multiply by $-2$.])
#sub("张量　左右各有五个分量","Tensor. Five components of each handedness")
#bi([把 $X$ 看成单位四元数，$e_i$ 是三个虚单位。取标架 $X e_i$，记 $t_i=(-a e_i)dot b$，故 $norm(t)^2=1-c^2$。二阶横向无迹模正是左右不变标架中的常无迹对称矩阵，见第 16 节的 $(0,2)$ 与 $(2,0)$。],[View $X$ as a unit quaternion with imaginary units $e_i$. In the frame $X e_i$ put $t_i=(-a e_i)dot b$, so $norm(t)^2=1-c^2$. The two degree-two TT spaces are constant symmetric traceless matrices in the left and right frames, the $(0,2)$ and $(2,0)$ of Section 16.])
$ [⟨nabla_i A nabla_j B⟩_0]_"STF"=-8/3(t_i t_j-delta_(i j) norm(t)^2/3). $
#bi([将 $nabla_i A=8(a dot X)((-a e_i)dot X)$ 代入。四个坐标的均值是三种 Kronecker 配对之和除以 24，由旋转对称和 $norm(X)^4=1$ 可得。取对称无迹部分即上式。模方为 $8/3$，左右相加再乘二，得到 $32/3$。],[Insert $nabla_i A=8(a dot X)((-a e_i)dot X)$. Rotational invariance and $norm(X)^4=1$ give the fourth moment as the three Kronecker pairings divided by 24. Its symmetric traceless projection above has squared norm $8/3$. Sum both frames and double to get $32/3$.])

#sec(23,D,"把静态球接到一条膨胀轨道上","From the static sphere to expansion")
#bi([前面改变 $R$，比较的是不同的静态宇宙。现在固定 $R$、粒子质量和宇宙学常数，只让一个宇宙膨胀。为了使场的模式可精确追踪，取 $m R=1$，辐射保持绝热。背景属于带辐射和正宇宙学常数的闭 Friedmann 解族。#refc(15)],[Varying $R$ compared distinct static universes. Now hold $R$, the particle mass and the cosmological constant fixed while one universe expands. Choose $m R=1$ for exact mode evolution and let the radiation evolve adiabatically. This background belongs to the closed Friedmann family with radiation and positive cosmological constant.#refc(15)])
$ a=R u, quad rho_f=3R^2/(16pi G a^4), quad Lambda=3/(2R^2), quad dif t=a dif eta . $
$ (u')^2=1/2 (u^2-1)^2, quad
 u=-frac(1,tanh(eta/sqrt(2)))=(1+y)/(1-y), quad y=e^(sqrt(2)eta), quad eta<0. $
#bi([选择 $u>1$ 的膨胀支。遥远过去 $eta -> -infinity$ 时 $u ->1$，未来 $eta ->0^-$ 时 $u$ 发散。静态解和这一支用的是同一组物质参数。记],[Take the expanding branch $u>1$. As $eta -> -infinity$, $u ->1$. As $eta ->0^-$ it diverges. This branch and the static solution share the same material parameters. Define])
$ alpha=u^(-2), quad cal(H)=a'/a=(u-1/u)/sqrt(2), quad cal(H)'=(u^2-alpha)/2 . $
#sub("同样的频率可以一直追下去","The frequencies remain exactly tractable")
#bi([对最小耦合标量场，把模式乘上 $a$ 得 $v_j$。其方程和解满足],[For a minimally coupled scalar let $v_j$ be the field mode multiplied by $a$. Then])
$ v_j''+[j(j+2)+m^2 a^2-a''/a]v_j=0, quad
 a''/a=u^2-1, quad v_j ∝ e^(-"i"(j+1)eta). $
#bi([质量项的变化和背景项恰好相消。所以可以沿用过去的正频率定义、同一组产生湮灭算符和同一套角重叠，时间导数里要保留 $1/a$ 的变化。这个简化依赖质量与背景的特定关系。],[The varying mass and background terms cancel. We can retain the same positive-frequency convention, ladder operators and angular overlaps. Derivatives must still act on $1/a$. This simplification depends on the specific relation between the mass and the background.])
#panel(bi([*这个实验能检验什么？* 它问一个已经挑好的涨落项在膨胀后能否保持密度和压强关系。正的 $Lambda$ 早已写在背景方程里。宇宙本身的加速不能作为涨落制造暗能量的证据。],[*What is tested?* We ask whether a selected fluctuation term retains its density and pressure relation during expansion. A positive $Lambda$ was already built into the background. Acceleration of the background provides no evidence that fluctuations generated dark energy.]),warn:true)
#proof([新的 $u$ 表示半径比，以下频率改写成 $lambda_i=i+1$。前面的变量 $b$ 不随意套到这条演化轨道上。],[Here $u$ means the radius ratio. Frequencies below are $lambda_i=i+1$. We do not substitute a varying $b$ into a static formula to represent evolution.])

#bi([这里的零频筛选只作用在渐近静态过去。一旦向前演化，保留下来的源也会随膨胀改变。把过去的筛选误作每一时刻都重新取无穷长平均，会得到不同的问题。],[The zero-frequency selection is made in the asymptotically static past. Even the selected sources evolve thereafter. Repeating an infinite time average at each new date would pose a different problem.])

#sec(24,D,"保留过去的相位，解今天的响应","Evolving the response with its past phase")
#bi([去掉每条线的 $e^(-"i"nu eta)$，以 $partial_∗=partial_eta-"i"nu$ 表示对完整量求导后再去相位。仍用 $zeta=2G/(pi R^2)$。写 $s=sqrt(lambda_i lambda_j)$。零下标表示第 11、12 节取 $mu=1$ 时的系数。],[Remove the carrier $e^(-"i"nu eta)$ from each line. The derivative of the full quantity with its carrier stripped is $partial_∗=partial_eta-"i"nu$. Keep $zeta=2G/(pi R^2)$ and write $s=sqrt(lambda_i lambda_j)$. Subscript zero denotes the coefficients of Sections 11–12 at $mu=1$.])
#sub("量子应力是已知的驱动","The known quantum forcing")
#bi([源的物理密度以 $4pi G a^2$ 相乘后写成 $zeta alpha D$，辐射密度与动量同样写成 $zeta alpha f,zeta alpha v$。模式的时间导数因子是 $-"i" lambda_i-cal(H)$ 和 $"i"sigma lambda_j-cal(H)$，所以],[Write the source density multiplied by $4pi G a^2$ as $zeta alpha D$, and the radiation density and momentum as $zeta alpha f,zeta alpha v$. Mode derivatives supply factors $-"i" lambda_i-cal(H)$ and $"i"sigma lambda_j-cal(H)$. Thus])
$ D&=D_0+(cal(H)^2+"i"nu cal(H)+u^2-1)/(2s), quad
 U=-"i"nu D_0/L+cal(H)/(2s), \
 Q&=Q_0+(2cal(H)^2+2"i"nu cal(H)-u^2+1)/s, quad S_0=(Q_0-D_0-3nu^2 D_0/L)/d. $
#bi([直接求导可验 $partial_∗ D+cal(H)(Q-2D)=L U$ 及 $3partial_∗ U+Q-D=d S_0$。无迹空间应力不含时间导数，故 $S_0$ 仍是常系数。],[Direct differentiation gives $partial_∗ D+cal(H)(Q-2D)=L U$ and $3partial_∗ U+Q-D=d S_0$. The traceless spatial source contains no time derivatives, so $S_0$ is constant.])
#sub("约束、辐射与横向波","Constraints, radiation and transverse waves")
$ psi&=-alpha/d [ D+f-3cal(H)(U+v) ], quad phi=psi-alpha S_0, \
 g&=partial_∗ psi+cal(H)phi=-alpha(U+v), \
 partial_∗ f &=3partial_∗ psi+L v, quad partial_∗ v=-f/3-phi, \
 partial_∗^2 h &+ 2cal(H)partial_∗ h+L h=4alpha/s. $
#bi([向量移位是静态振幅的 $alpha$ 倍。初值来自过去的平稳特解，$f_0=Q_0/(omega_∗^2-nu^2)$、$v_0=-"i"nu(f_0-3psi_0)/L$，$h_0$ 见第 15 节。$mu=1$ 时允许的标量线有 $ell$ 与 $nu$ 同奇偶。若共振则 $(ell+1)^2-3nu^2=7$，但左侧模 4 等于 1，矛盾。],[The vector shift is $alpha$ times its static amplitude. Begin with the past particular solution $f_0=Q_0/(omega_∗^2-nu^2)$, $v_0=-"i"nu(f_0-3psi_0)/L$ and $h_0$ of Section 15. At $mu=1$, $ell$ and $nu$ have the same parity. Scalar resonance would require $(ell+1)^2-3nu^2=7$, impossible since the left side equals one modulo four.])
#panel(bi([时间演化独立核对式为 $3(partial_∗ g+cal(H)g)=(L+3(cal(H)^2-cal(H)'))phi+alpha(Q+2f)$。程序在求解后才使用它。],[An independent trace check is $3(partial_∗ g+cal(H)g)=(L+3(cal(H)^2-cal(H)'))phi+alpha(Q+2f)$. The solver uses it only after integration.]))

#proof([辐射动量方程用 $4pi G a^2(rho_f+p_f)=alpha$，密度方程用辐射迹为零。第一行由哈密顿约束 $-d psi-3cal(H)g=alpha(D+f)$ 与动量约束消去 $g$。横向动量中的两个 $cal(H)$ 项在分部积分后相消。],[Radiation momentum uses $4pi G a^2(rho_f+p_f)=alpha$ and the density equation uses its vanishing trace. Eliminate $g$ between the momentum constraint and $-d psi-3cal(H)g=alpha(D+f)$ to get the first line. The two $cal(H)$ terms in transverse momentum cancel after integration by parts.])

#sec(25,D,"膨胀时，平均钟速也得算","Clock terms during expansion")
#bi([沿用第 18 节的钟和法向源定义。记 $G_1=g$ 为上一页的标量，$S_2$ 为外曲率剪切平方积分去掉 $zeta^2/a^2$ 后的系数。令 $D_∗=partial_∗$，下式中乘积均取实对称形式，两复数 $v,w$ 的乘积表示 $op("Re")(v^∗ w)$。],[Keep the lapse and normal matter conventions of Section 18. Write $G_1=g$ for the scalar on the previous page and $S_2$ for the integrated shear square with $zeta^2/a^2$ removed. Put $D_∗=partial_∗$. Products of complex amplitudes $v,w$ denote $op("Re")(v^∗ w)$.])
$ S_2 = d/2 abs(b)^2 + 1/4 abs(D_∗ h)^2. $
#bi([这里 $b$ 又表示向量移位振幅。$E,A$ 始终用固定的 $R$ 换算。各项乘回各自的角权重后相加，缺席的扇区记为零。],[Here $b$ again denotes the vector shift. Keep the fixed $R$ in the units defining $E,A$. Sum each term with its own angular weights, setting absent sectors to zero.])
$ u^2 E &= -2d abs(psi)^2+L/4 abs(h)^2-12cal(H)phi G_1-6abs(G_1)^2+S_2, \
 u^2 A/4 &= 2 phi alpha(Q+2f)+(L-3cal(H)')abs(phi)^2-6abs(D_∗ psi)^2+S_2 \
 & quad -9cal(H)phi G_1+9cal(H)^2 abs(phi)^2+3(D_∗ phi) G_1 . $
#sub("两个容易丢掉的交叉项","Two easy-to-miss cross terms")
#bi([写 $N=1+n$，$⟨n⟩_g=0$。背景迹 $K_0=-3cal(H)/a$，首阶 $delta K=3zeta G_1 W/a$。体积方程给 $⟨K⟩_g=-3H_V-⟨n delta K⟩_g$。故 $2⟨K^2⟩_g/3$ 中除 $6H_V^2$ 和方差外还含 $4H_V⟨n delta K⟩_g$，移项就得到第一行的 $-12$。],[Write $N=1+n$, $⟨n⟩_g=0$. The background trace is $K_0=-3cal(H)/a$ and $delta K=3zeta G_1 W/a$ at first order. Volume evolution gives $⟨K⟩_g=-3H_V-⟨n delta K⟩_g$. Thus $2⟨K^2⟩_g/3$ contains $4H_V⟨n delta K⟩_g$ beyond $6H_V^2$ and the variance. Moving it gives the factor $-12$.])

#bi([再用 $⟨D_t n⟩_g=⟨n N K⟩_g$ 展开 $⟨K D_t N⟩_g$，给出末行三项。$a^2 A_(m,0)=-3cal(H)'$，$a^2 delta A_m=zeta alpha(Q+2f)W$。代回第 18 节即得。把 $u$ 置为 1 时，第 19 节的表逐项恢复。],[Also $⟨D_t n⟩_g=⟨n N K⟩_g$. Expanding $⟨K D_t N⟩_g$ gives the last three terms. Use $a^2 A_(m,0)=-3cal(H)'$ and $a^2 delta A_m=zeta alpha(Q+2f) W$ in Section 18. At $u=1$ we recover every entry in Section 19.])
#panel(bi([为检验这个展开，程序另取一族有限振幅的共形度量与归一化钟速，直接求相应的精确法向源、体积及其导数。将振幅正负配对再外推到零，同时检验了两条平均方程。],[As a check, prescribe finite conformal metrics and a normalised lapse. Compute exact implied normal sources, volumes and derivatives. Pair opposite amplitudes and extrapolate to zero to test both averaged equations.]))

#sub("张量部分有直接的能量交换式","An energy exchange identity for tensors")
#bi([令 $h$ 表示已恢复相位的张量振幅，$J=h''+2cal(H)h'+L h$。对单条张量线直接求导即可验证],[Restore the carrier in $h$ and put $J=h''+2cal(H)h'+L h$. Direct differentiation of a tensor line gives])
$ E_T'+3cal(H)(E_T+P_(g,T))=(op("Re")((h')^∗ J))/(2u^2). $
#bi([零压强只涉及左侧的一项。要让密度按 $a^(-3)$ 变化，还要保证右侧的交换项消失。],[Zero pressure fixes just one term on the left. Dilution as $a^(-3)$ additionally requires the work term on the right to vanish.])

#sec(26,D,"起点精确相等，接着会怎样？","Exact at the start. What happens next?")
#bi([按第 22 节固定三粒子叠加，跟踪过去筛出的所有等能线。定义 $e=E/(N x)$，$x=1025^2$。第二、三列只含连通涨落。第四列把同一投影下平均场响应的平方也加回，仍不含其他二阶物质项。最后一列是独立的 $4 -> 8$ 张量线实验。],[Take the three-particle superposition of Section 22 and evolve all equal-energy lines selected in the past. Put $e=E/(N x)$, $x=1025^2$. The first two results use connected fluctuations. Column four restores the squared mean response in the same projection, still omitting other second-order matter terms. The final column is the separate $4 -> 8$ tensor experiment.])
#tbl((.65fr,1.05fr,1.1fr,1.18fr,1fr),
  [$u$],[$e$],[$w_g$],[$e$ #bi("含均值","with mean")],[$w_T$],
  [1],[11.18630],[$-1.0000$],[$-7.7202$],[0],
  [1.2],[4.60547],[$-0.7462$],[$-0.7492$],[0.0123],
  [1.5],[1.54520],[$-0.4032$],[0.5196],[0.0370],
  [2],[0.36993],[$-0.0880$],[0.2886],[0.0810],
  [4],[0.01244],[0.2257],[0.0170],[0.1824],
  [8],[0.00064],[0.1568],[0.00095],[0.1453])
#bi([宇宙学常数的密度应当保持不变。青线在 $u=2$ 时只剩 $0.0330703$ 倍。无压物质若单独守恒，$u^3 rho$ 应为常数。橙线的这个量只剩起点的 $0.196568$ 倍。两条线在封面共用同一横轴。],[A cosmological constant keeps its density. The teal curve retains a fraction $0.0330703$ at $u=2$. Separately conserved dust keeps $u^3 rho$ fixed. The orange line retains a fraction $0.196568$ of that quantity. Both use the same horizontal axis on the cover.])
#sub("不用积分也能检验零压强线","An analytic check on the pressureless line")
#bi([令 $z=u-1$，则 $z'=sqrt(2)z+O(z^2)$。令去掉相位的 $h=h_0(1+c z+O(z^2))$，$D=L-nu^2$。由第 24 节张量方程逐阶得到],[Set $z=u-1$, so $z'=sqrt(2)z+O(z^2)$. Write the stripped amplitude $h=h_0(1+c z+O(z^2))$ and $D=L-nu^2$. Matching terms in the tensor equation of Section 24 gives])
$ c=(-2D+2"i"sqrt(2)nu)/(D+2-2"i"sqrt(2)nu), quad
 E_(T) (u)/E_(T) (1)=1-593/107 z+O(z^2), quad w_T=5/107 z+O(z^2). $
#bi([后两式用 $L=48,nu^2=16$。尘埃应给 $1-3z$，一阶已经分开。受驱动的张量扰动可以和应力交换能量。],[The last two expansions use $L=48,nu^2=16$. Dust gives $1-3z$, already distinguishable at first order. A driven tensor can exchange energy with its source.])
#panel(bi([起点的精确匹配是刻意挑出来的。后续没有重调参数。所有数字都描述这一族算例，无法外推为量子涨落对任意宇宙的普遍限制。],[The initial match is deliberately selected. No parameter is refitted later. These numbers describe the specified examples, with no universal exclusion of quantum backreaction in other cosmologies.]),warn:true)

#proof([附录的独立传播核给出有余项界的区间计算。$0.03307029226626<e(2)/e(1)<0.03307029226627$。这里的精度仅针对方程的求解，不能当作模型或观测的不确定度。],[The independent propagator in the appendix yields an interval with bounded remainder, $0.03307029226626<e(2)/e(1)<0.03307029226627$. This quantifies numerical evaluation alone. It is no uncertainty estimate for the model or an observation.])

#sec(27,D,"去掉精心挑选的条件","Removing the deliberate tuning")
#sub("检验一　换成没有分支叠加的一粒子态","Test 1. Remove the two-branch superposition")
#bi([固定 $m R=1$，在 $k=556$ 的单一轴对称态上，保留过去同能的全部非均匀物理模式。$u=1$ 时，$E/x=10.12430$，$w_g=-0.999522$。$u=2$ 时，分别变成 $0.33755$ 与 $-0.08429$。近似的起始比例并不需要相干叠加，它在膨胀时同样漂移。],[Use a single zonal quantum at $m R=1$, $k=556$. Retain every nonuniform physical output in the past equal-energy sector. At $u=1$, $E/x=10.12430$ and $w_g=-0.999522$. At $u=2$ they become $0.33755$ and $-0.08429$. An approximate initial match needs no coherent superposition and still drifts with expansion.])
#sub("检验二　恢复不等能线和成对项","Test 2. Reinstate other frequencies and pairs")
#bi([改取 $k=4$。固定输出角带 $2<=ell<=8$，用一粒子态连通协方差减同背景真空连通协方差，保留所有允许的数守恒线和受激成对线。对给定 $k,ell$，选择定则只允许有限个 $j$，所以这个差可以不引入时间窗。它刻画激发相对真空的变化。],[Change to $k=4$ and fix output degrees $2<=ell<=8$. Subtract the connected reference-vacuum covariance from the one-particle covariance on the same background. Keep every allowed number transition and stimulated pair. At fixed $k,ell$ only finitely many $j$ are allowed. This difference requires no clock cutoff and measures the change relative to the vacuum.])
#tbl((.65fr,1.35fr,1.35fr,1.35fr),[$u$],[$E$],[$A$],[$P_g/E$],
  [1],[$-789.955$],[$-5182.51$],[1.854],
  [2],[$-4.8225$],[$-55.829$],[3.526],
  [4],[0.17356],[$-0.25777$],[$-0.828$],
  [8],[0.01737],[0.01895],[0.030])
#bi([这个样本中的密度甚至会跨过零。跨零时 $w_g$ 发散，几何不需要奇异。求和带宽、保留的频率和是否减真空都必须附在结果旁边。],[Here the diagnostic density even crosses zero. A divergent ratio there requires no geometric singularity. Angular bandwidth, retained frequencies and vacuum treatment are part of the result.])
#panel(bi([第二个检验用了不同的态和观测量。它不能用来把第 26 节的 3.31% 改成另一数值。它说明改变问题中的测量程序，得到的“有效流体”也会改变。],[The second test changes both state and observable. It cannot revise the 3.31% result for Section 26. It demonstrates that identifying an effective fluid depends on the measurement prescription.]))

#sub("检验三　把实际的测量算回去","Test 3. Restore the measured mean")
#bi([第 26 节的起点，连通密度为 $11.1863$，加入平均扰动的平方后是 $-7.7202$。两者都按每粒子再除以 $x$。若有人宣称调节相干叠加就生产了可用的引力源，首先要问他是否漏掉了同一场的平均部分。],[At the start of Section 26 the connected density is $11.1863$ per particle after scaling by $x$. Restoring the squared mean response gives $-7.7202$ in the same units. Any claim that tuning the superposition has produced a usable source must first account for the mean part of the same field.])

#sec("27A",D,"把半径推到很大，最后谁留下？","What survives at very large radius?")
#bi([半径加倍能推翻一次吻合。再问得远些，等宇宙膨胀了许多倍，这一类几何项有没有可能重新跟上尘埃或宇宙学常数？在第 23 节的特定背景中，可以直接求极限。],[A doubling can break an initial match. Could these terms eventually settle into the dilution law of dust or of a cosmological constant? On the particular background of Section 23 one can take the limit analytically.])
#panel[#bi([*命题 5　晚期极限。* 取 $m R=1$、第 24 节的无自由波边界和第 25 节的平均约定。只考虑各扇区单线二次量的有限非负加权和，权重固定，至少一条受驱横向无迹线的权重为正。则存在常数 $C>0$ 使],[*Proposition 5. Late limit.* Take $m R=1$, the past boundary without free waves in Section 24 and the averaging of Section 25. Consider a finite sum of single-line quadratic terms with fixed nonnegative weights. At least one driven TT line must have positive weight. Then for some $C>0$,])
$ E=C/u^2+O(u^(-3)), quad A=O(u^(-4)), quad w_g=-1/3+O(u^(-2)). $]
#bi([这包括第 26 节的三粒子态、单独的初始无压线和第 27 节两个有限频带算例。权重可合并同一频率的角简并。结论假定不同频率之间没有额外的相干交叉项。],[This covers the three-particle example, the pressureless initial line and both finite selections in Section 27. Angular degeneracies with the same frequency can be combined. The statement does not allow arbitrary coherent cross terms between different frequencies.])
#sub("先看标量里两个会长大的项","Two growing scalar terms cancel")
#bi([直接计算 $D-3cal(H)U$ 时，两个 $u^2$ 项正好抵消。由第 24 节],[The terms growing as $u^2$ cancel in $D-3cal(H)U$. Section 24 gives])
$ D-3cal(H)U=D_0+(1-alpha)/(2s)+"i"nu cal(H)(1/(2s)+3D_0/L). $
#bi([于是 $psi,phi,g=O((1+abs(f)+abs(v))/u)$。在辐射方程中用 $partial_∗ psi=g-cal(H)phi$，$f,v$ 的一阶系统在剩余有限共形时间上系数和外力都有界。积分不等式即给 $f,v=O(1)$。故 $E_S=O(u^(-3))$。],[Thus $psi,phi,g=O((1+abs(f)+abs(v))/u)$. Substituting $partial_∗ psi=g-cal(H)phi$ into the radiation equations leaves a first-order system for $f,v$ with bounded coefficients and forcing on the finite remaining conformal interval. An integral bound gives $f,v=O(1)$, hence $E_S=O(u^(-3))$.])
#bi([再用 $cal(H)'-cal(H)^2=1-alpha$，第 25 节化成没有大项相消的形式。],[With $cal(H)'-cal(H)^2=1-alpha$, the scalar acceleration in Section 25 simplifies to])
$ u^2 A_S/4 &= 2alpha phi (Q+2f) +(d+3alpha)abs(phi)^2-3abs(g)^2 \
 &quad +3 [(2cal(H)+"i"nu)alpha S_0] g. $
#bi([乘积仍取实对称形式。因 $Q=O(u)$，右侧为 $O(u^(-2))$。向量的 $E_V,A_V$ 均为 $O(u^(-6))$。还要证明张量的主项不会恰好为零。],[Products are real symmetrised as before. Since $Q=O(u)$, the right side is $O(u^(-2))$. Both vector terms decay as $O(u^(-6))$. It remains to show the leading tensor term cannot vanish.])
#proof([这里只对已经提取的微扰系数取极限，不假定非线性误差界对无限长物理时间一致。],[The limit concerns the extracted perturbative coefficients. There is no assumed uniform nonlinear error bound for infinite physical time.])

#sec("27B",D,"每条受驱张量波都留下有限振幅","Every driven tensor line leaves a finite amplitude")
#bi([给 $h$ 加回相位，令 $z=-eta/sqrt(2)>0$，则 $u=coth z$。记 $omega=sqrt(2L)$、$beta=sqrt(2)nu$，$Y=u h$。下式的导数对 $z$ 取。],[Restore the phase of $h$. Put $z=-eta/sqrt(2)>0$, giving $u=coth z$. Write $omega=sqrt(2L)$, $beta=sqrt(2)nu$ and $Y=u h$. Derivatives here are in $z$.])
$ Y''+(omega^2-frac(2,sinh^2 z))Y=8/s tanh z e^("i"beta z). $
#bi([齐次解为 $(±"i"omega-coth z)e^(±"i"omega z)$。在 $z=0$ 旁一支组合为 $O(1/z)$，另一支为 $O(z^2)$。右侧为 $O(z)$，变系数积分给出 $Y=h_infinity/z+O(z)$，故 $h=h_infinity+O(z^2)$ 且 $h'=O(z)$。],[Homogeneous solutions are $(±"i"omega-coth z)e^(±"i"omega z)$. Near zero one combination is $O(1/z)$ and the other $O(z^2)$. The source is $O(z)$. Variation of constants gives $Y=h_infinity/z+O(z)$, hence $h=h_infinity+O(z^2)$ and $h'=O(z)$.])
#sub("用一支正则解把常数取出来","Extracting the constant with a regular solution")
$ v=omega cos(omega z)-coth z sin(omega z)
   =-omega(1+omega^2)z^2/3+O(z^4). $
#bi([令 $W=v Y'-v'Y$，则 $W(0)=omega(1+omega^2)h_infinity$，$W'$ 等于 $v$ 乘驱动项。积分前乘 $e^(-epsilon z)$，最后取 $epsilon arrow.b 0$。过去只含受迫解，$beta != ±omega$，所以 $epsilon integral_0^infinity e^(-epsilon z) W dif z -> 0$。于是按此 Abel 极限有],[For $W=v Y'-v'Y$ we have $W(0)=omega(1+omega^2)h_infinity$ and $W'$ equals $v$ times the source. Integrate with $e^(-epsilon z)$ then send $epsilon arrow.b 0$. Only the forced solution is present in the past and $beta != ±omega$. Thus $epsilon integral_0^infinity e^(-epsilon z)W dif z -> 0$. In this Abel sense,])
$ h_infinity=frac(8,s omega(1+omega^2)) integral_0^infinity
 [sin(omega z)-omega tanh z cos(omega z)]e^("i"beta z) dif z. $
#sub("分两种情形证明非零","Nonvanishing in two cases")
#bi([若 $beta=0$，分部积分给 $h_infinity/h_0=(1+omega I)/(1+omega^2)$，其中 $I=integral_0^infinity frac(sin(omega z),cosh^2 z) dif z$。正负半周期配对给 $I>0$。再分部积分，因 $frac(1,cosh^2 z)$ 的总变差为 1，有 $omega I<2$。],[At $beta=0$, integration by parts gives $h_infinity/h_0=(1+omega I)/(1+omega^2)$ with $I=integral_0^infinity frac(sin(omega z),cosh^2 z) dif z$. Pair half periods to get $I>0$. A second integration by parts gives $omega I<2$ since $frac(1,cosh^2 z)$ has total variation one.])
#bi([若 $beta!=0$，记 $q_±=beta±omega$。对双曲正切项分部积分可得],[If $beta!=0$, put $q_±=beta±omega$. Integrating the hyperbolic tangent term by parts gives])
$ op("Im") h_infinity=-frac(2pi,s(1+omega^2)) (frac(1,sinh(pi q_+/2))+frac(1,sinh(pi q_-/2))) != 0. $
#proof([用到 $integral_0^infinity frac(cos(q z),cosh^2 z) dif z=pi q/(2sinh(pi q/2))$。沿高 $"i"pi$ 的矩形对 $frac(e^("i"q z),cosh^2 z)$ 积分，双极点 $"i"pi/2$ 的留数是 $-"i"q e^(-pi q/2)$，两竖边趋零，即得。两倒数之和若为零，双曲正弦的严格单调性迫使 $beta=0$。],[Here $integral_0^infinity frac(cos(q z),cosh^2 z) dif z=pi q/(2sinh(pi q/2))$. Integrate $frac(e^("i"q z),cosh^2 z)$ on a rectangle of height $"i"pi$. The residue at $"i"pi/2$ is $-"i"q e^(-pi q/2)$ and both vertical sides vanish in the limit. Cancellation of the two reciprocals would force $beta=0$ by strict monotonicity of the hyperbolic sine.])

#sec("27C",D,"为何它更像一项空间曲率","Why the limit resembles spatial curvature")
#bi([由第 25 节，对单条含相位的横向无迹线，$u^2 E_T=(L abs(h)^2+abs(partial_eta h)^2)/4$，$u^2 A_T=abs(partial_eta h)^2$。第 27B 节给出 $u^2 E_T -> L abs(h_infinity)^2/4>0$ 及 $A_T=O(u^(-4))$。乘以权重再求和，命题 5 得证。],[Section 25 gives $u^2 E_T=(L abs(h)^2+abs(partial_eta h)^2)/4$ and $u^2 A_T=abs(partial_eta h)^2$ for one full TT amplitude. Section 27B yields $u^2 E_T -> L abs(h_infinity)^2/4>0$ and $A_T=O(u^(-4))$. Summing with the weights proves Proposition 5.])
#panel(bi([把主项移回第 18 节的膨胀方程左边，在二阶精度下，$1/a_V^2$ 的系数从 1 变成 $1-zeta^2 C/6$。这是一种平均方程中的曲率偏移，无法据此宣布空间拓扑改变。它的主动引力组合在这个阶上为零。],[Moving the leading term to the left in Section 18 shifts the coefficient of $1/a_V^2$ from 1 to $1-zeta^2 C/6$ at quadratic order. This is a curvature shift in a volume equation. It makes no statement about a topology change. The leading active gravitational combination vanishes.]))
#sub("同一极限，两条独立路线","Two independent routes to the limit")
#bi([直接积分从 $eta=-24$ 的静态特解出发，保留载波。为避免大数抵消，标量用第 27A 节的式子。与前面的幂级数在 $u<=8$ 交叠处，抽样的最大归一化差异低于 $3 times 10^(-11)$。再积至 $u=10^6$，六条张量线和极限振幅的最大相对偏差低于 $5 times 10^(-10)$。],[Direct integration starts at $eta=-24$ with the static particular solution and its carrier. The scalar form in Section 27A avoids large cancellations. In the overlap $u<=8$ the sampled normalised differences from the power series are below $3 times 10^(-11)$. At $u=10^6$ six tensor lines differ from the limiting amplitudes by less than $5 times 10^(-10)$ in relative terms.])
#chart("future")
#caption(bi([图 6　两例都取 $k=4$。青线合计过去的等能线，橙线只取第 19 节的张量跃迁。左图点线是解析极限。右图只画到 $u=1000$，以便看清早期变化。],[Figure 6. Both use $k=4$. Teal sums the equal-energy lines. Orange follows the TT transition in Section 19. Dotted levels at left are analytic limits. The right panel stops at $u=1000$ to show the early variation.]))
#bi([三粒子实验则有 $lim_(u->infinity) u^2 e=0.01176087418$，其中二阶张量波贡献约 92.47%。这里 $e=E/(N x)$。极限常数和第 26 节的一次加倍读数反映同一演化的不同阶段。],[For the three-particle test $lim_(u->infinity) u^2 e=0.01176087418$ to the digits shown, with about 92.47% from degree-two TT modes. Here $e=E/(N x)$. The asymptote and the doubling test probe different stages of the same evolution.])

#sec("27D",D,"用有限和检验无限远的结果","A finite check of a future limit")
#bi([把 $tanh z$ 写成 $1-2/(e^(2z)+1)$。第 27B 节的常振幅项用 Abel 极限直接积出，剩余项令 $t=e^(-2z)$，得到],[Write $tanh z=1-2/(e^(2z)+1)$. Integrate the constant-amplitude terms of Section 27B in the Abel limit. Substituting $t=e^(-2z)$ in the remainder gives])
$ B(q) &= integral_0^1 frac(t^(-"i"q/2),1+t) dif t , \
 h_infinity &= frac(8,s(1+omega^2)) [ frac(1+"i"beta,omega^2-beta^2) + frac(B(q_+)+B(q_-),2) ]. $
#bi([用 $(1-t)/2$ 的几何级数展开分母，逐项分部积分。取 $M=120$，前 $M$ 项和余项为],[Expand the reciprocal in powers of $(1-t)/2$ and integrate each term by parts. With $M=120$,])
$ B(q)=sum_(n=0)^(M-1) frac(n!, 2^(n+1) product_(j=1)^(n+1) (j-"i"q/2))+R_M,
 quad abs(R_M)<=frac(2^(-M),M+1). $
#bi([界来自余项被积函数的模不超过 $((1-t)/2)^M$。程序把这份界分别加到实部和虚部，再用区间算术传播。],[The remaining integrand has modulus at most $((1-t)/2)^M$. The program adds that bound separately to both parts before propagating with ball arithmetic.])
#sub("哪一阶贡献最大？","Which degree contributes most?")
#bi([对过去的等能线，令 $b_a=h_infinity/h_0$，$ell=2a$。在一粒子态和第 22 节的多粒子态中，横向无迹方差随粒子数线性变化。故第 20 节的张量和只需逐项乘 $b_a^2$，取该膨胀轨道的初始 $b=1$。],[For the past equal-energy lines put $b_a=h_infinity/h_0$ at $ell=2a$. TT variance scales linearly with occupation for the one-particle state and the family in Section 22. Multiply each TT term of Section 20 by $b_a^2$ with the initial $b=1$ of this branch.])
$ Gamma_k=lim_(u->infinity) frac(u^2 E,N x)
 =sum_(a=1)^(k-1) frac(2(1-a^2/x)(1-(a+1)^2/x),2a+1)b_a^2. $
#tbl((1fr,1.6fr,1.25fr),
  [$k$],[$Gamma_k$],[#bi("二阶张量占比","Degree-two share")],
  [2],[0.00537061282],[100%],
  [4],[0.00917597084],[95.58%],
  [556],[0.01176071394],[92.47%],
  [1,024],[0.01176087418],[92.47%])
#bi([对 $k>=2$，每项随 $k$ 增加。由 $b_a<3/(1+8a(a+1))$，第 $a$ 项小于 $9/(64a^5)$。先取晚期极限再让 $k$ 趋于无穷，只须在前 1024 项去掉两处含 $x$ 的因子，余和小于 $9/(256 dot 1024^4)$，得到约 0.01176094132。],[For $k>=2$ each term increases with $k$. Since $b_a<3/(1+8a(a+1))$, it is below $9/(64a^5)$. Take the late limit first, then increase $k$ without bound. Omit the two factors containing $x$ in the first 1024 terms. The remaining sum is below $9/(256 dot 1024^4)$, giving about 0.01176094132.])
#proof([第 22A 节的两粒子相干态另算。它仅有二阶张量线，故极限为 $Gamma_2 (1+frac(cos theta,10))$。改变相位可以改变系数，幂次仍是负二。],[For Section 22A only the degree-two TT line occurs, giving the separate result $Gamma_2 (1+frac(cos theta,10))$. Phase can change the coefficient while preserving the power of minus two.])

#sec("27E",D,"张量代价能读回这份晚期贡献吗？","Can prices read the leading tensor contribution?")
#bi([第 14A 节对十字的朝向求平均。它能读出标量，却丢掉了横向无迹波的方向信息。这次保留十字平面的法向 $n$。把切片度量除以 $a^2$，每个半径用当时的 $a$ 度量。],[Section 14A averaged away the directional information of TT waves. Now retain the normal $n$ to the cross. Divide the spatial metric by $a^2$ and measure all lengths in units of the current $a$.])
#sub("先用无限小的十字","Start with an infinitesimal cross")
#bi([在三维中，法向的 Ricci 曲率等于标量曲率的一半减去垂直平面的截面曲率。在直接求和的正交基中，这就是三项中去掉一项。设 $Z_(ell A)$ 是空间混合 Ricci 张量变分乘 $a^2/zeta$ 后在单位 TT 谐波上的投影。第 15 节给出],[In three dimensions the Ricci curvature along the normal equals half the scalar curvature minus the sectional curvature of the perpendicular plane. In an orthonormal frame this simply omits one of three terms. Let $Z_(ell A)$ be the TT projection of the perturbed mixed spatial Ricci tensor multiplied by $a^2/zeta$. Section 15 gives])
$ Z_(ell A)=L h_(ell A)/2, quad
 C=lim_(u->infinity) sum_(ell,A) frac(⟨abs(Z_(ell A))^2⟩,L). $
#bi([这里 $C$ 是命题 5 中没有再除以 $N x$ 的系数，尖括号包含所选线的统计权重。测够方向就能由二次型的极化恒等式恢复 Ricci 张量，再投影、平方。],[Here $C$ is the coefficient in Proposition 5 before division by $N x$. The covariance includes the chosen line weights. Enough directional readings recover the Ricci tensor by polarisation, after which one projects and squares.])
#sub("二阶张量波还可用有限半径","A finite ruler for degree-two TT modes")
#bi([在左不变标架中写该阶扰动为常无迹对称矩阵 $zeta T$。令十字沿正交方向 $i,j$，$n=i times j$。由平移对称可把中心取为单位四元数。单位速率大圆在此标架中速度 $v$ 不变，所以短弧的首阶长度变化为 $zeta T(v,v)$ 乘以原长度的一半。],[Write one handedness of the degree-two perturbation as a constant symmetric traceless matrix $zeta T$ in a left-invariant frame. Take orthogonal directions $i,j$ and $n=i times j$. By translation place the centre at the identity quaternion. A unit-speed great circle has constant frame velocity $v$. Its first length change is half its old length times $zeta T(v,v)$.])
#bi([写 $c=cos r$、$t=sin r$。从 $c+t i$ 到 $c+t j$ 的相对四元数为 $c^2+c t(j-i)-t^2 n$。虚部归一化就是边的速度。对 $i,j$ 的四种正负选择求平均，交叉项相消。沿对角线分别取 $v=i,j$，得到],[Write $c=cos r$, $t=sin r$. The relative quaternion from $c+t i$ to $c+t j$ is $c^2+c t(j-i)-t^2 n$. Its normalised imaginary part is the side velocity. Average over the four sign choices of $i,j$ to cancel the cross terms. The diagonals have $v=i,j$, giving])
$ delta rho = -frac(zeta r,4) T(n,n), quad
 delta overline(s)=frac(zeta s,2) frac(1-2c^2,1+c^2) T(n,n). $
#bi([另一手征只将 $n$ 项变号，平均后结果相同。代入第 14A 节，得到下一页的有限尺度读数。],[Switching handedness only flips the normal term in the side velocity. Its sign drops out. Inserting these expressions into Section 14A yields the finite-scale reading on the next page.])

#sec("27F",D,"同一个盲点，另一个通道仍然亮着","A second channel survives the scalar zero")
#panel[$ delta kappa(n)=-4 zeta B_2(r) T(n,n), quad
 B_2(r)=1/8 (frac(3 s sin^2 r,(1+c^2)(s-r s'))-1). $
#bi([这里 $s=2arcsin(frac(sin r,sqrt(2)))$。当 $r->0$ 时 $B_2->1$。局部系数 $-4$ 也能由无迹性和 $L=8$ 的混合 Ricci 变分直接得到。],[Here $s=2arcsin(frac(sin r,sqrt(2)))$. As $r->0$, $B_2->1$. Tracelessness and the mixed Ricci variation at $L=8$ independently give the local coefficient $-4$.])]
#bi([这个通道在 $0<r<pi/2$ 内不会变盲。因为 $s'=2c/sqrt(1+c^2)$，$s<sqrt(2)r$ 且 $s'<sqrt(2)$，故 $r>s s'/2$，即 $s-r s'<frac(s sin^2 r,1+c^2)$。所以 $B_2>1/4$。],[This channel cannot go blind for $0<r<pi/2$. Since $s'=2c/sqrt(1+c^2)$, $s<sqrt(2)r$ and $s'<sqrt(2)$, we have $r>s s'/2$, or $s-r s'<frac(s sin^2 r,1+c^2)$. Hence $B_2>1/4$.])
#sub("在同一把尺上交叉验证","A check with the same ruler")
#bi([代入第 14B 节的 $Z_2(x)=(4x^2-1)/3$ 并积分，可得 $16B_2=1+15T_2$。两种二阶模式的几何响应彼此不同。],[Inserting $Z_2(x)=(4x^2-1)/3$ in Section 14B and integrating gives $16B_2=1+15T_2$. The two degree-two responses are distinct.])
#tbl((1.1fr,1fr,1fr,1.15fr),
  [$r$],[#bi("标量","Scalar") $T_2$],[#bi("标量","Scalar") $T_4$],[#bi("张量","Tensor") $B_2$],
  [0.50],[0.91870],[0.77332],[0.92378],
  [1.00],[0.66282],[0.26394],[0.68389],
  [$r_∗$],[0.36262],[0],[0.40245],
  [1.50],[0.25792],[$-0.02537$],[0.30430])
#bi([混有其他模式时，对固定中心和法向先平均平面内的旋转，再按单位法向球面的归一化测度取矩。右侧是张量投影前的测量。],[For mixed fields first average over rolls within a plane at fixed centre and normal. Take the following moment with normalised solid angle, before projection onto tensor harmonics.])
$ M_(i j)=-frac(15,8 zeta) integral (n_i n_j-delta_(i j)/3) overline(delta kappa(n)) frac(dif Omega,4pi). $
#bi([四阶法向矩的三种配对系数均为 $1/15$。上式对纯二阶 TT 波给出 $M=B_2 T$。整个操作与球面等距变换相容。由第 16 节的左右自旋标记，其他标量、向量和张量阶都不含 $(2,0)$ 或 $(0,2)$。因此对所有中心作二阶 TT 投影后，除以 $B_2$ 就能取回这一阶。],[Each pairing in the fourth normal moment carries $1/15$. For a pure degree-two TT wave this gives $M=B_2 T$. The operator commutes with spherical isometries. By the spin labels of Section 16 no other sector or degree contains $(2,0)$ or $(0,2)$. After degree-two TT projection over all centres, division by $B_2$ recovers this sector.])
#proof([程序还在 $I+epsilon op("diag")(-1/2,-1/2,1)$ 的左不变度量上直接射线。解 $X'=X v$、$(M_0 v)'=2(M_0 v)times v$，其中 $M_0$ 为该度量矩阵。五个半径的差异小于 $10^(-8)$。这是理想切片上的测量。第 27M 节另算这组波对一束光的作用。],[A direct ray test uses the left-invariant metric $M_0=I+epsilon op("diag")(-1/2,-1/2,1)$. Solve $X'=X v$, $(M_0 v)'=2(M_0 v) times v$. All five discrepancies are below $10^(-8)$. These are ideal spatial measurements. Section 27M follows a light ray in this channel.])

#sec("27G",D,"若把无限多条谱线都加回来呢？","What if we put back infinitely many lines?")
#bi([前面只加有限条线。一个自然的反驳是，每条线都在衰减，但能参与的线太多，答案会不会在求和时翻转？把第 23 节的量子场放在过去真空或一粒子驻波态，允许所有 $ell>=2$。在过去的频率分解上，对每一整条源的振幅乘 $exp(-tau^2 nu^2/2)$，再沿用第 24 节的演化。],[A finite sum could miss a collective effect. Could an infinite set of individually decaying lines behave differently? Take the field of Section 23 in its past vacuum or a one-particle standing mode. Allow every degree $ell>=2$. Multiply each source amplitude by $exp(-tau^2 nu^2/2)$ in the past frequency decomposition, then evolve that entire line by Section 24.])

#bi([宽度 $tau$ 以 $R$ 为时间单位。它指定过去静态钟的频率权重，此后保持不变。今天在膨胀背景上用一只钟作局部卷积，会得到另一个问题。],[The width $tau$ is in units of $R$. It prescribes a fixed spectral weight using the past static clock. A local time convolution today on the expanding background would define a different experiment.])
#panel[#bi([*命题 6　先固定时间宽度。* 对每个 $tau>0$，命题 5 的幂次与正性仍适用于真空、固定阶数 $k>=2$ 的一粒子轴对称态，以及一粒子态减去真空的连通协方差。若再令 $tau arrow.b 0$，晚期系数满足],[*Proposition 6. Fix time resolution first.* For each $tau>0$, the powers and positivity in Proposition 5 persist for the vacuum, one zonal particle of fixed degree $k>=2$ and the excess of its connected covariance over the vacuum. Subsequently taking $tau arrow.b 0$, their late coefficients satisfy])
$ C_"one"=C_"vac"+C_"exc", quad
  C_"vac" tilde A_∗ tau^(-3), quad C_"exc"=D_k ln(1/tau)+O(1), $
#bi([其中 $A_∗,D_k$ 均严格为正。这里的 $C$ 只指 $lim_(u->infinity) u^2 E$。],[with $A_∗,D_k>0$. Here $C$ denotes only $lim_(u->infinity) u^2 E$.])]
#bi([一个小心之处是，先对线性源作平滑，再组成二次量。若把静态过去的一条成对线写成 $e^(-"i"nu eta)$，平滑振幅后它的方差乘 $e^(-tau^2 nu^2)$。直接去平均该线恒定的模方，则不会抑制高频。],[The smoothing acts on each linear source before forming quadratic terms. A pair line proportional to $e^(-"i"nu eta)$ in the static past acquires a variance factor $e^(-tau^2 nu^2)$. Time averaging its constant squared modulus directly would leave high frequencies unsuppressed.])
#sub("交换求和与极限需要什么？","What justifies passing through the sum?")
#bi([下文用 $P$ 表示一个可以逐行改变的多项式上界，变量为 $1+i+j$，常数不依赖时间。选择定则约束 $ell<=i+j$。对真空对，$abs(nu)=i+j+2$。对固定 $k$ 的粒子，另一下标很大时频率也线性增大。重数与角权重至多按多项式增长。只要命题 5 的余项常数可用 $P$ 控制，高斯因子就能使解析式绝对可和。],[Write $P$ for a polynomial bound in $1+i+j$, allowed to change from line to line but uniform in time. Selection requires $ell<=i+j$. Vacuum pairs have $abs(nu)=i+j+2$. For fixed $k$ the frequency also grows linearly in the other index at large degree. Multiplicities and angular weights grow at most polynomially. Polynomial control of the remainder constants in Proposition 5 will therefore give absolute summability under the Gaussian.])

#bi([先看横向无迹波。给 $h$ 加回相位，向量 $(sqrt(L) h,h')$ 的齐次演化使范数不增，因阻尼 $2cal(H)>=0$。在 $1<u<=2$ 减去过去的平稳解。源的差由 $P dot (1-alpha+cal(H))$ 控制，两项对共形时间均可积，且 $abs(L-nu^2)>=1$。],[Start with TT waves. Restore the phase. The homogeneous evolution contracts the norm of $(sqrt(L) h,h')$ by damping $2cal(H)>=0$. For $1<u<=2$ subtract the past stationary solution. Residual forcing is bounded by $P dot (1-alpha+cal(H))$, integrable in conformal time, with $abs(L-nu^2)>=1$.])

#bi([此后用原方程，源有界，共形时间有限。由 $(u^2 h')'=-L u^2 h+4e^(-"i"nu eta)/s$ 及 $frac(dif eta,dif u)=sqrt(2)/(u^2-1)$，依次得],[Thereafter use the original bounded forcing over finite conformal time. From $(u^2 h')'=-L u^2 h+4e^(-"i"nu eta)/s$ and $frac(dif eta,dif u)=sqrt(2)/(u^2-1)$ we get, successively,])
$ abs(h)<=P, quad abs(h')<=P/u, quad abs(h-h_infinity)<=P/u^2. $

#sec("27H",D,"标量的统一界和张量的高频抵消","Uniform scalar control and tensor cancellation")
#sub("给高频声波换一把合适的尺","A norm adapted to fast acoustic waves")
#bi([在第 24 节中恢复相位，记 $w=sqrt((L-6)/3)$，令 $Y=(f,d v/w)^top$。消去 $psi,phi$，齐次矩阵分为反对称常数部分和一个小扰动。],[Restore phases in Section 24. Write $w=sqrt((L-6)/3)$ and $Y=(f,d v/w)^top$. Eliminating $psi,phi$ gives a constant skew matrix plus a perturbation in the homogeneous system.])
$ M = mat(0,w;-w,0) +
mat(3alpha cal(H)/d, w/d (3(1-alpha)-9alpha cal(H)^2/d);
    -(1-alpha)/w, -3alpha cal(H)/d). $
#bi([令 $b=1-alpha$。由 $alpha cal(H)=b/(sqrt(2) u)$、$alpha cal(H)^2=b^2/2$，第二个矩阵的范数至多为常数乘 $b$，常数不依赖阶数。由第 27A 节的抵消式，外力与过去纯谐外力之差至多为 $P b$。过去特解也受 $P$ 控制，因为第 24 节排除共振，$abs(w^2-nu^2)>=1/3$。],[Put $b=1-alpha$. With $alpha cal(H)=b/(sqrt(2) u)$ and $alpha cal(H)^2=b^2/2$, the second matrix has norm bounded by a constant times $b$, uniformly in degree. The cancellation in Section 27A bounds the difference from past harmonic forcing by $P b$. The stationary response is polynomially bounded as Section 24 gives $abs(w^2-nu^2)>=1/3$.])

#bi([减去过去特解，把差记为 $Z$。取范数后，反对称项消失，$(norm(Z))'<=c b norm(Z)+P b$。因 $integral_(-infinity)^0 b dif eta=sqrt(2)$，积分因子法给 $norm(Y)<=P$。将第 27A 节的估计逐项乘上允许的多项式，向量项直接代入即可。至此固定 $tau$ 的结论得证。],[Subtract that response to get $Z$. Skew terms drop out of the norm estimate $(norm(Z))'<=c b norm(Z)+P b$. Since $integral_(-infinity)^0 b dif eta=sqrt(2)$, an integrating factor gives $norm(Y)<=P$. Thus Section 27A holds with polynomial constants. Vector terms follow by substitution, proving the claim at fixed $tau$.])
#proof([真空和激发增量在每一条横向无迹线上都有非负权重。真空可取 $i=j=ell=2$，激发增量可取 $i=j=k,ell=2$。两者都存在严格为正的项。],[Vacuum and excess give nonnegative TT weights. Use $i=j=ell=2$ in the vacuum and $i=j=k,ell=2$ in the excess. Each contains a strictly positive term.])
#sub("把振幅中会相消的部分先减掉","Isolate an exact cancellation in the amplitude")
#bi([以下令 $n=abs(nu)$，只需振幅的模。仍用第 27B–D 节的 $omega=sqrt(2L)$、$beta=sqrt(2)n$、$q_±=beta±omega$。记 $F_(n ell)=s h_infinity$，用 $R_0$ 表示一个无量纲函数。],[Use $n=abs(nu)$ as only the modulus matters. Keep $omega=sqrt(2L)$, $beta=sqrt(2)n$ and $q_±=beta±omega$ from Sections 27B–D. Write $F_(n ell)=s h_infinity$ and introduce a dimensionless function $R_0$.])
$ R_0(q)&=B(q)-"i"/q=frac(-"i",q) integral_0^infinity frac(e^("i"q z),cosh^2 z) dif z, \
 F_(n ell)&=frac(8,1+2L) [-frac(1,q_+ q_-)+frac(R_0(q_+)+R_0(q_-),2)]. $
#bi([第一式由 $B(q)=integral_0^infinity (1-tanh z)e^("i"q z)dif z$ 分部积分而得。再做一次，并用第 27B 节的余弦积分，即有],[Integrate $B(q)=integral_0^infinity (1-tanh z)e^("i"q z)dif z$ by parts once. A second integration and the cosine integral of Section 27B give])
$ abs(R_0(q)) <= 2/q^2, quad op("Im") R_0(q)=-frac(pi,2sinh(pi q/2)) != 0. $

#sec("27I",D,"把真空的双重计数压成一行","Summing the vacuum pairs at fixed frequency")
#bi([固定过去频率 $n=i+j+2$ 与张量阶 $ell$。对真空取全部有序对的一半。第 16 节给出精确求和，允许 $2<=ell<=n-4$ 且 $n-ell$ 为偶数。],[Fix past frequency $n=i+j+2$ and tensor degree $ell$. Take half the ordered vacuum sum. Section 16 allows $2<=ell<=n-4$ with $n-ell$ even and gives the exact result])
$ C_(n ell) &= frac(L,4) abs(F_(n ell))^2 frac(1,2)
 sum_(i+j=n-2) frac(G_T,(i+1)(j+1)) \
 &= frac(L (L-3),480)(n^2-ell^2)(n^2-(ell+2)^2) abs(F_(n ell))^2. $
#bi([证明只用一次二项卷积。记 $t=(ell+2)/2$，$v=(i-j)/2$。在 $V(t)V(t-1)$ 里，依赖 $v$ 的多项式等于 $4binom(t+v,2)binom(t-v,2)$。求和可补到 $abs(v)<=t$，边上添的是零。以 $t+v$ 为整数下标，和为 $4binom(2t+1,5)$，即按中间一项数五元子集。],[Put $t=(ell+2)/2$ and $v=(i-j)/2$. In $V(t)V(t-1)$ the polynomial depending on $v$ equals $4binom(t+v,2)binom(t-v,2)$. Extend the sum to $abs(v)<=t$ by adding zero terms. Summing over integer $t+v$ gives $4binom(2t+1,5)$ by counting five-element subsets according to their middle element.])
#sub("贡献最大的阶数随频率一起升高","The dominant degrees move with frequency")
#bi([令 $delta=n-ell-1=3,5,7,dots$。固定这一差值，让 $n$ 增大。此时 $q_- -> sqrt(2)delta$，$q_+ -> infinity$。所以],[Set $delta=n-ell-1=3,5,7,dots$. At fixed gap let $n$ increase. Then $q_- -> sqrt(2)delta$ and $q_+ -> infinity$. Hence])
$ n^2 F_(n ell) -> 2R_0(sqrt(2)delta), quad
 frac(C_(n ell),n^2) -> frac(delta^2-1,30) abs(R_0(sqrt(2)delta))^2. $
#bi([又因 $q_- >= sqrt(2)delta$，第 27H 节给 $abs(F_(n ell))<=6/(L delta^2)$。上面两个括号之积小于 $4n^2(delta^2-1)$，所以 $C_(n ell)/n^2<=3/(10delta^2)$。把不允许的差值补零，用可和上界交换求和与极限。],[Since $q_- >= sqrt(2)delta$, Section 27H gives $abs(F_(n ell))<=6/(L delta^2)$. The two polynomial factors multiply to less than $4n^2(delta^2-1)$, so $C_(n ell)/n^2<=3/(10delta^2)$. Extend disallowed gaps by zero and apply dominated convergence.])
#panel[$ A_∗=lim_(tau arrow.b 0) tau^3 sum_n e^(-tau^2 n^2) sum_ell C_(n ell)
 =frac(sqrt(pi),4) sum_(delta=3,5,dots) frac(delta^2-1,30) abs(R_0(sqrt(2)delta))^2. $]
#bi([最后一步是步长 $tau$ 的 Riemann 和。低于任意固定频率的项都消失，剩余部分的误差由 $integral_0^infinity x^2 e^(-x^2) dif x=sqrt(pi)/4$ 控制。每个允许差值的极限都是正数。],[The last step is a Riemann sum of mesh $tau$. Every fixed finite frequency range drops out. Control the remaining error with $integral_0^infinity x^2 e^(-x^2) dif x=sqrt(pi)/4$. Each allowed gap has a strictly positive limit.])

#sec("27J",D,"减掉真空，为什么还剩一个对数？","Why a logarithm survives vacuum subtraction")
#bi([减去同背景的真空协方差。一个轴对称粒子的剩余项有两类，数守恒跃迁和受激成对项。这里算的是二次读数之差，真空应力的均值早在第 9 节就已减掉。],[Subtract the vacuum covariance on the same background. A single zonal particle leaves number transitions and stimulated pairs. This subtraction compares second moments. The mean vacuum stress was already removed in Section 9.])
#sub("固定一端，另一端可以有多高？","Keep one input fixed and raise the other")
#bi([记 $a=k+1$、$p=j+1$，本节 $a$ 是整数。$p$ 足够大时，允许的 $ell=j+m$ 只有 $m=2-k,4-k,dots,k-2$。两类频率依次为 $n=abs(p-a)$ 与 $n=p+a$。令 $t=(ell+2)/2$，有],[Write $a=k+1$ and $p=j+1$, so $a$ here is an integer. For large enough $p$, the allowed $ell=j+m$ have $m=2-k,4-k,dots,k-2$. The frequencies are $n=abs(p-a)$ and $n=p+a$. With $t=(ell+2)/2$,])
$ V((p+b)/2)=frac((a^2-b^2)((2p+b)^2-a^2),32(p+b))
   =frac(p,8)(a^2-b^2)+O(1). $
#bi([取 $b=m+1,m-1$ 分别给出 $V(t),V(t-1)$。按第 16 节除以初态简并度 $a^2$，定义 $J_m=(a^2-(m+1)^2)(a^2-(m-1)^2)$。],[Choose $b=m+1,m-1$ for $V(t),V(t-1)$ respectively. Divide by the initial degeneracy $a^2$ as in Section 16 and write $J_m=(a^2-(m+1)^2)(a^2-(m-1)^2)$.])
$ frac(G_T,a^2 s^2)=frac(p J_m,2a^2)+O(1), quad
 p^2 F_(n ell)=2R_0(sqrt(2)(±a-m))+O(1/p). $
#bi([后式用到 $R_0$ 在这些非零点附近有界可微，可从积分式直接求导。负号对应数守恒。合并时用 $J_(-m)=J_m$ 及 $R_0(-q)=R_0(q)^∗$。令 $c_n$ 为给定频率的激发增量，因 $p=n+O(1)$，得到],[The integral for $R_0$ has a bounded derivative near these nonzero arguments. The minus sign refers to number transitions. Use $J_(-m)=J_m$ and $R_0(-q)=R_0(q)^∗$. As $p=n+O(1)$, the excited excess $c_n$ at fixed frequency is])
#panel[$ c_n=frac(D_k,n)+O(n^(-2)), quad
 D_k=frac(1,a^2) sum_m J_m abs(R_0(sqrt(2)(a-m)))^2>0. $]
#bi([这里每条线的乘数是 $L abs(F_(n ell))^2/4$。在 $1<=n<=1/tau$ 内，用 $1-e^(-tau^2 n^2)<=tau^2 n^2$ 可知加入高斯权重引起的调和级数部分和变化为 $O(1)$。在更高频率，用积分比较也只多出 $O(1)$。命题 6 得证。],[The angular factor above multiplies $L abs(F_(n ell))^2/4$. Up to $1/tau$, the Gaussian modifies the harmonic sum by $O(1)$ since $1-e^(-tau^2 n^2)<=tau^2 n^2$. The higher frequencies add only $O(1)$ by integral comparison. This proves Proposition 6.])
#proof([这里的 $n=0$ 项单独保留。若换成固定的非负光滑快速衰减权重 $f(tau n)$，$f(0)=1$，同一证明只需把 $sqrt(pi)/4$ 换成 $integral_0^infinity x^2 f(x)dif x$。对数项系数不变。],[The zero-frequency term is kept separately. For any fixed smooth nonnegative rapidly decreasing weight $f(tau n)$ with $f(0)=1$, replace $sqrt(pi)/4$ by $integral_0^infinity x^2 f(x)dif x$. The logarithmic coefficient is unchanged.])

#sec("27K",D,"怎样控制没有算完的无限和","Bounding the terms beyond a finite sum")
#sub("两项极限系数的区间","Intervals for the two leading coefficients")
#bi([程序按第 27D 节以 200 位二进制精度求 $B$，每项带余项。$D_4$ 只需要三个差值。$A_∗$ 要对所有奇差值求和。为此对 $g(z)=1-tanh z$ 的 Fourier 积分分部积分六次。],[The program computes $B$ as in Section 27D at 200-bit precision with a remainder. Three gaps suffice for $D_4$. For the infinite odd-gap sum in $A_∗$, integrate the Fourier integral of $g(z)=1-tanh z$ by parts six times.])
$ abs(R_0(q)-1/q^2-2/q^4)<=frac(16+norm(g^((6)))_1,abs(q)^6)<=frac(3856,abs(q)^6). $
#bi([在零点，$g$ 从零至五阶的导数依次为 $1,-1,0,2,0,-16$。写 $g^((m))=(1-t^2)P_(m) (t)$，$t=tanh z$，则 $P_1=-1$，$P_(m+1)=(1-t^2)P_m'-2t P_m$。系数绝对值之和每次最多乘 $2m$，积分换元给 $norm(g^((6)))_1<=3840$。],[The derivatives of orders zero to five at zero are $1,-1,0,2,0,-16$. Write $g^((m))=(1-t^2)P_(m) (t)$ with $t=tanh z$. Then $P_1=-1$ and $P_(m+1)=(1-t^2)P_m'-2t P_m$. The absolute coefficient sum grows by at most $2m$ per step. Substitution gives $norm(g^((6)))_1<=3840$.])

#bi([直接算到奇数 $D=2047$。后面用 $r_delta=(delta^(-2)+delta^(-4))/2$ 代替 $R_0(sqrt(2)delta)$。二者模均不超过 $delta^(-2)$，误差不超过 $482 delta^(-6)$。故在乘 $sqrt(pi)/4$ 之前，尾项及误差界分别为],[Sum directly through odd $D=2047$. Beyond this use $r_delta=(delta^(-2)+delta^(-4))/2$ for $R_0(sqrt(2)delta)$. Both moduli are bounded by $delta^(-2)$ and the error by $482 delta^(-6)$. Before multiplication by $sqrt(pi)/4$ the approximate tail and error bound are])
$ sum_(delta>D, "odd") frac(delta^(-2)+delta^(-4)-delta^(-6)-delta^(-8),120),
 quad frac(964,30) sum_(j>D) j^(-6) <= frac(964,150 D^5). $
#bi([前一个和可用奇数幂和 $(1-2^(-p))zeta(p)$ 减有限项。这里 $zeta(p)$ 是 Riemann 函数。将程序的区间向外取整得],[Evaluate each odd power sum as $(1-2^(-p))zeta(p)$ minus a finite sum. Here $zeta(p)$ is the Riemann zeta function. Outward rounding gives])
#panel[$ 0.00095418126034 < A_∗ < 0.00095418126035, \
 0.07550246423348 < D_4 < 0.07550246423350. $]
#sub("下一页的有限频率表","The finite-frequency table on the next page")
#bi([第 27I 节给 $sum_ell C_(n ell)<n^2/10$。对 $k=4$ 且 $n>=16$，有 $abs(q_±)>=4$，$abs(F_(n ell))<=3/(4L)$，$V((p+b)/2)<=p a^2/8$。用 $ell+1>=p/2$、$L>=p^2/8$ 和 $p>=n/2$，六项共给 $c_n<=400/n$。],[Section 27I gives $sum_ell C_(n ell)<n^2/10$. For $k=4$ and $n>=16$, use $abs(q_±)>=4$, $abs(F_(n ell))<=3/(4L)$ and $V((p+b)/2)<=p a^2/8$. With $ell+1>=p/2$, $L>=p^2/8$ and $p>=n/2$, the six terms together give $c_n<=400/n$.])
#proof([取 $N=2048$、$y=N tau>=8$。积分比较给 $tau^3 C_"vac"$ 与 $C_"exc"$ 的频率截断误差至多分别为 $(y/20+1/(40y))e^(-y^2)$ 与 $200e^(-y^2)/y^2$。表中浮点舍入另计。],[For $N=2048$, $y=N tau>=8$, integral comparison bounds frequency truncation in $tau^3 C_"vac"$ and $C_"exc"$ by $(y/20+1/(40y))e^(-y^2)$ and $200e^(-y^2)/y^2$ respectively. Floating-point roundoff is separate.])

#sec("27L",D,"积得越多，能不能把质量变大？","Can summing more lines increase the mass?")
#bi([仍取 $k=4$、$m R=1$。比较下表的最后两列。第 27F 节的方向尺能单独恢复二阶张量波。只看这组波，缩短时间宽度几乎不再改变结果。合计全部阶数却会继续增加。],[Keep $k=4$ and $m R=1$. Compare the last two columns. In the degree-two TT channel recovered by the directional ruler of Section 27F, shortening the clock barely changes the signal. Summing all degrees still yields growth.])
#tbl((.86fr,1.15fr,1fr,1.35fr),
  [$1/tau$],[$C_"vac"$],[$C_"exc"$],[$C_"exc"$ #bi("仅二阶张量","TT degree two")],
  [4],[0.0010731],[0.39072],[0.219250],
  [16],[1.3291],[0.49087],[0.219259],
  [64],[176.50],[0.59198],[0.219263],
  [256],[14,278],[0.69612],[0.219263])
#chart("short-clock")
#caption(bi([图 7　横坐标每前进一格，过去的时间分辨宽度减半。左图先乘上 $tau^3$，再把数值放大一千倍。右图比较扣除同一背景真空贡献后的两种读数。],[Figure 7. Each tick halves the past time width. The left panel multiplies the vacuum result by $tau^3$ and scales it by a thousand. The right panel compares two projections of the excess above the same vacuum.]))
#sub("固定阶数时，高频抵消得更彻底","Stronger cancellation at each fixed degree")
#bi([固定 $ell$ 时，激发项只剩有限条。真空仍有无限条，但把 $R_0(q)=1/q^2+O(q^(-4))$ 代回第 27H 节，括号里的首三项恰好合成 $(q_+-q_-)^2/(2q_+^2 q_-^2)$。故 $F_(n ell)=O_(ell) (n^(-4))$，$C_(n ell)=O_(ell) (n^(-4))$。发散来自不断增高的角阶数。],[At fixed $ell$ the excited part has finitely many lines. The vacuum still has infinitely many. Insert $R_0(q)=1/q^2+O(q^(-4))$ in Section 27H. The leading three terms combine to $(q_+-q_-)^2/(2q_+^2 q_-^2)$, giving $F_(n ell)=O_(ell) (n^(-4))$ and $C_(n ell)=O_(ell) (n^(-4))$. Divergence needs ever higher angular degrees.])
#panel(bi([这里变大的是对分辨率敏感的二次量。其晚期稀释幂次依旧是负二。把宽度拿掉会失去有限答案，也可能越出弱场和低能近似。这个极限没有给出经重整化的宇宙能量密度，不能从中挑一个数当作暗物质或暗能量。],[The growing quantity is resolution dependent. Its late dilution power remains minus two. Removing the width loses a finite answer and can take the calculation outside weak-field and low-energy control. The limit supplies no renormalised cosmic density from which to read off dark matter or dark energy.]),warn:true)

#sec("27M",D,"把尺子换成一束光","Replace the ruler with a photon")
#bi([在一张空间切片上测遍各处是一种理想化。天文学家收到的是光。能否挑出一组波，让这两种读数直接相遇？只取第 27F 节的二阶横向无迹波，写共形度量为],[Measuring a whole spatial slice is an idealisation. Astronomers receive light. Can we isolate waves for which the two readings meet directly? Keep only the degree-two TT modes of Section 27F. Write the conformal metric as])
$ a^(-2) dif s^2=-dif eta^2+(gamma_(i j)+zeta h_(i j)^"TT")dif x^i dif x^j. $
#bi([发射面上处处有同样的光源。发射者和接收者都随背景共动，两端时刻由他们的钟指定，光途中不发生散射。沿未扰动光线用 $n$ 表示单位空间切向。令 $q$ 为光子的共形能量，即实测能量乘 $a$。测地线方程的时间分量给出],[Fill the emission slice with identical sources. Emission and reception occur at specified readings of comoving clocks. Let light propagate freely. Write $n$ for the spatial unit tangent of the background ray and $q$ for photon energy times $a$. The time component of the conformal geodesic equation gives])
$ frac(dif ln q,dif eta) = -frac(zeta,2) (partial_eta h^"TT")(n,n)+O(zeta^2). $
#bi([确实，共形仿射参数下 $p_0=-q$，$frac(dif p_0,dif lambda)$ 等于共形度量的时间偏导与两次切向收缩的一半。右边已是一阶，故用背景路径。由 $1+z=(a_o/a_e) q_e/q_o$，定义红移相对背景的对数变化 $Z$，以下取首阶。它与均匀发射温度的相对变化符号相反。#refc(18)],[Indeed, in a conformal affine parameter $p_0=-q$. Its derivative is half the time derivative of the conformal metric contracted twice with the tangent. The source is first order, so evaluate it on the background path. Use $1+z=(a_o/a_e)q_e/q_o$ and keep the linear change $Z$ in log redshift. It has the opposite sign to the fractional temperature change for uniform emission.#refc(18)])
#sub("为什么这组波能这样化简？","Why the integral simplifies in this channel")
#bi([将 空间扰动 $h^"TT"$ 展开为随时间变化的系数，乘左右不变标架下的常矩阵。在三球面大圆上，速度在这两种标架中都恒定。因此沿路径，空间变化对 $h^("TT") (n,n)$ 的全导数没有贡献。],[Expand the spatial perturbation $h^"TT"$ in constant matrices in the left- and right-invariant frames with time-dependent coefficients. A great circle has constant velocity components in both frames. Hence spatial variation makes no contribution to the total derivative of $h^("TT") (n,n)$ along that path.])
$ Z=ln frac((1+z)a_e,a_o) = frac(zeta,2) integral_(eta_e)^(eta_o) (partial_eta h^"TT")(n,n) dif eta
   =frac(zeta,2) [h^("TT") (n,n)]_e^o. $
#panel[#bi([在两端都用法向沿光线、半径占当地尺度因子同样比例 $r$ 的十字。由第 27F 节，张量代价给出的曲率变化满足],[At each end take a cross normal to the ray, of radius $r$ in units of the local scale factor. Section 27F converts the price-based curvature changes to])
$ Z=-frac(delta kappa_o-delta kappa_e,8B_2(r)). $]
#bi([高阶张量波通常沿光路改变形状，不能把它们的积分也改写成这个端点差。实际观测中还要处理光源速度、发射时刻的变化和其他模式。这里比较的是同一个物理模式对两种理想实验的贡献。],[For higher harmonics spatial variation generally prevents the endpoint reduction. A real observation would also involve source velocities, changes of emission time and other modes. Here we compare the contribution of the same physical channel to two ideal experiments.])

#sec("27N",D,"把相对相位传到红移读数","From relative phase to a redshift signal")
#bi([先只选静态过去的等能线。二阶横向无迹波都有相同的时间形状 $b=h/h_0$，与粒子阶数无关。第 24 节给出],[Select lines of equal past energy. Every degree-two TT wave shares the same time profile $b=h/h_0$ regardless of the occupied degree. Section 24 gives])
$ b''+2cal(H)b'+8b=8/u^2, quad b(-infinity)=1, quad b'(-infinity)=0. $
#bi([在每个接收位置对所有方向平均，再对接收位置用归一化背景体积平均。对无迹矩阵 $T$，方向平均给 $bb(E)_n T(n,n)^2=2 norm(T)^2/15$。空间平均使不同谐波正交。把该通道的应力角权重和记作 $W_2$，由第 27M 节，连通方差给],[Average over directions at each receiver and then over receivers using normalised background volume. For a traceless matrix $T$, $bb(E)_n T(n,n)^2=2 norm(T)^2/15$. Volume averaging makes distinct harmonics orthogonal. With $W_2$ the total stress overlap weight in this channel, Section 27M gives the connected RMS])
$ frac(sigma_Z,zeta)=frac(abs(b_o-b_e),2(k+1)) sqrt(frac(W_2,30)). $
#sub("让光在半径为 1.25 时出发，在 2 时抵达","Emit at radius 1.25 and receive at 2")
#bi([半径以 $R$ 为单位。背景红移为 0.6，光走过的角距离为 $ln(3)/sqrt(2)$。有 $b_e approx 0.704893$、$b_o approx 0.364726$。单粒子 $k=4$ 有 $W_2=672$。两粒子实验则用第 22A 节的最后一列。],[Radii are in units of $R$. The background redshift is 0.6 and the angular path length is $ln(3)/sqrt(2)$. We find $b_e approx 0.704893$ and $b_o approx 0.364726$. A single $k=4$ particle has $W_2=672$. The last column in Section 22A gives the two-particle weights.])
#tbl((1.9fr,1fr,1fr),
  [#bi("量子态","State")],[$k$],[$sigma_Z/zeta$],
  [#bi("单粒子","One particle")],[4],[0.160996],
  [#bi("三粒子叠加，见第 26 节","Three particles, Section 26")],[1,024],[63.658232],
  [#bi("两粒子，相位","Two particles, phase") $pi$],[2],[0.101418],
  [#bi("两粒子，等权混合","Two particles, equal mixture")],[2],[0.106904],
  [#bi("两粒子，相位","Two particles, phase") $0$],[2],[0.112122])
#bi([第一行若取 $R=10^6 ell_P$，只是约 $1.02 times 10^(-13)$ 的对数红移均方根。最后三行显示了相位影响。单个位置的一幅天空无法提供上式的全部体积平均。],[For $R=10^6 ell_P$ the first row gives a log-redshift RMS of about $1.02 times 10^(-13)$. The last three rows isolate the phase effect. One sky at a single location does not supply the volume average.])
#sub("独立检查　沿光线往回积分","Independent check by tracing light backwards")
#proof([左不变测试度量取 $M=I+epsilon b T$。令 $q=sqrt(p dot M^(-1)p)$、$v=M^(-1)p/q$。固定接收标架方向，从 $p_o=M_o^(1/2)n$ 反向积分 $X'=X v$、$p'=2p times v$。对 $T=op("diag")(-1/2,-1/2,1)$，$p_3$ 和 $norm(p)$ 守恒，故 $q_e^2=sum_j n_j^2 M_(o,j j)/M_(e,j j)$。另试三轴互异的矩阵。对振幅作四阶中心差分，轴向光线结果与两次空间测地线的代价之差换算所得相差不到 $10^(-10)$。],[For the left-invariant test metric $M=I+epsilon b T$, set $q=sqrt(p dot M^(-1)p)$ and $v=M^(-1)p/q$. From $p_o=M_o^(1/2)n$ integrate $X'=X v$, $p'=2p times v$ backwards. For $T=op("diag")(-1/2,-1/2,1)$ both $p_3$ and $norm(p)$ are constant, giving $q_e^2=sum_j n_j^2 M_(o,j j)/M_(e,j j)$. We also test three distinct axes. Fourth-order differencing in the amplitude agrees on the axial ray with independent spatial price differences to within $10^(-10)$.])

#sec(28,bi("讨论","DISCUSSION"),"这里离暗物质和暗能量还有多远？","What would count as a dark component?")
#bi([最有诱惑力的数字是第 21 节的两个整数，0 和 $-1$。如果计算就在那一页停下，结论会显得非常乐观。继续算半径加倍后的读数，才发现这个吻合到底有多脆弱。],[The most tempting numbers in Section 21 are the integers zero and minus one. Ending the calculation there would have made a striking case. Evolving the readings through a doubling of the radius exposes how fragile those matches are.])
#sub("对最初问题的回答","Answers to the original questions")
#bi([*量子涨落会留下几何读数吗？* 会，在这里选定的诱导响应近似下。简并态间的跃迁能留下静态的连通二点函数。静态随机读数并不意味着同一实验中有一条随时间抖动的经典轨迹。],[*Do quantum fluctuations leave a geometric signal?* Yes, within the chosen induced-response approximation. Transitions between degenerate states leave a static connected two-point function. A static random signal need not describe a classical trajectory jittering in one run.])

#bi([*积分后能多出引力效应吗？* 在明确的平均方程中，二次几何项能留下有限的正或负贡献。它们不能与平均物质的二阶改变量割裂后又重复计入。正规化总曲率的首变分为零，使我们能单独算出这一部分。],[*Can averaging leave a gravitational effect?* Quadratic geometric terms in specified averaged equations can give finite contributions of either sign. They must be distinguished from changes in the mean material sources to avoid double counting. Stationarity of normalised total curvature at the round metric makes this part calculable in isolation.])

#bi([*像暗物质吗？* 某些投影有正密度和零压强。还需独立的稀释规律、低有效声速、结构增长与透镜检验。本文的单线没有通过稀释检验，长时正贡献又受第 21 节压制。],[*Like dark matter?* Some projections have positive density and zero pressure. A dilution law, small effective sound speed, growth and lensing remain to be checked. The selected line fails the dilution test, and the long-time positive contribution is bounded in Section 21.])

#bi([*像暗能量吗？* 一组读数起初精确给出等大负压。相同物理系统继续演化，几何项很快偏离这一关系。把平均场平方放回，起点的密度符号也改变了。第 27A–27F 节进一步说明，所选有限谱的晚期主项按 $a^(-2)$ 衰减，等效于体积方程中的曲率修正。],[*Like dark energy?* One initial signal gives exactly equal and opposite pressure. Under continued evolution it rapidly loses this relation. Restoring the square of the mean reverses the initial density sign. In Sections 27A–27F the leading term of the chosen finite spectrum decays as $a^(-2)$, like a curvature shift in the volume equation.])
#bi([*把所有频率都加上呢？* 第 27G–27L 节给出一个例子。任意固定的正时间宽度都保留同一个晚期幂次。若再把宽度压到零，系数发散。要从这种尺度依赖谈到物理引力，还需一个能控制高频的有效理论和实际的测量过程。],[*What if every frequency contributes?* Sections 27G–27L retain the same late power for each positive clock width. The coefficient diverges as that width is subsequently removed. Connecting this dependence to physical gravity requires a controlled high-frequency theory and an actual measurement protocol.])
#panel(bi([仍值得追问的是，能否给带补偿的全局初态构造一个自洽的二阶解，再把第 27M 节的红移推广到包含其他模式、光束聚焦和物质增长的观测检验。本文没有量子化引力，没有用张量价格推出时空动力学，也没有排除其他量子引力或暗成分模型。],[A useful next question is whether globally compensated data admit a self-consistent second-order solution that extends the redshift test of Section 27M to other modes, beam focusing and matter growth. We have not quantised gravity, derived spacetime dynamics from tensor prices or excluded other quantum-gravity or dark-sector models.]),warn:true)

#sub("一条看似冲突的定理","An apparent conflict")
#bi([Green 与 Wald 对满足一组弱极限假设的精确解族证明了有效应力无迹。#refc(16) 这里研究固定模式的平均、有限振幅展开的二次系数以及选定的观测时间窗。本文没有构造满足那些假设的解族，因而不能把这里的负压读作对该定理的反例。],[Green and Wald obtain a traceless effective stress for exact families satisfying specified weak-limit hypotheses.#refc(16) We study fixed modes, quadratic expansion coefficients and selected measurement windows. No such family of exact solutions has been constructed here. Negative diagnostic pressure in this calculation is no counterexample to that theorem.])

#sec(29,E,"方向投影与共振处的边界条件","Directional projection and resonance")
#sub("第 13 节的方向公式","Directional identity in Section 13")
#bi([写 $x=a dot X$、$b dot X=c x+sqrt(1-c^2)sqrt(1-x^2)z$。归一化测度为 $(1/pi)sqrt(1-x^2)dif x dif z$，两点余弦 $x,z$ 均在 $[-1,1]$。以 $C_n^l$ 表示 Gegenbauer 多项式，$P_l$ 表示 Legendre 多项式。],[Let $x=a dot X$ and $b dot X=c x+sqrt(1-c^2)sqrt(1-x^2)z$. The normalised measure is $(1/pi)sqrt(1-x^2)dif x dif z$ on $[-1,1]^2$. Denote Gegenbauer and Legendre polynomials by $C_n^l$ and $P_l$.])
$ H_l=(1-x^2)^(l/2)C_(k-l)^(l+1)(x)P_(l) (z), quad l=0,1,2. $
#bi([乘积 $W Z$ 关于 $z$ 只有这三阶。记 $J=k(k+2)$。求出范数与投影如下，缺少的 $k<l$ 项删去。],[Only these three orders occur in $W Z$ as a function of $z$. Write $J=k(k+2)$. The following norms and projections omit any $l>k$.])
#tbl((1fr,1fr,1fr,1.1fr),[$l$],[0],[1],[2],
 [$norm(H_l)^2$],[1],[$J/12$],[$J(J-3)/320$],
 [$⟨H_l W Z⟩_0$],[$(4c^2-1)/3$],[$2c sqrt(1-c^2)/3$],[$(1-c^2)(3-J)/30$])
#bi([用 $U_k'=2C_(k-1)^2$、$U_k''=8C_(k-2)^3$，对 $x$ 分部积分并用 $(1-x^2) U_k''-3x U_k'+J U_k=0$ 即可验证。去掉 $l=0$ 项后按投影平方除以范数平方求和。],[Use $U_k'=2C_(k-1)^2$, $U_k''=8C_(k-2)^3$, integration by parts in $x$ and $(1-x^2)U_k''-3x U_k'+J U_k=0$. Remove $l=0$ and sum squared projections divided by squared norms.])
#sub("不能在声波极点上套用平稳特解","A stationary pole is not a prediction")
#bi([对 $k=4 -> j=6,ell=2$，解 $lambda_6-lambda_4=omega_∗$ 得 $mu approx 13.42262$。令这一条外力从 $eta=0$ 开始，取 $F(0)=F'(0)=0$。只对单线作此试验。],[For $k=4 -> j=6,ell=2$, solving $lambda_6-lambda_4=omega_∗$ gives $mu approx 13.42262$. Turn on this line alone at $eta=0$, with $F(0)=F'(0)=0$.])
$ F/Q_0=integral_0^eta frac(sin(omega_∗ (eta-s)),omega_∗) e^(-"i"nu s) dif s. $
#chart("resonance",w:91%)
#caption(bi([图 8　图例给出频率比。共振时包络的首项是 $eta/(2omega_∗)$。线性近似只在响应仍小时适用。这没有模拟整个真空突然开启。],[Figure 8. Labels give frequency ratios. The resonant envelope starts with $eta/(2omega_∗)$. Linear theory applies only while the response remains small. No sudden switch of an entire vacuum is assumed.]))

#sec(30,E,"真空求和的余项与短时间极限","Vacuum tail and the short-clock limit")
#bi([固定 $ell$。真空对按较小下标 $i$ 枚举，$i<=j<=i+ell$，对角项乘一半。令 $n$ 是首个舍弃的 $i$，取 $n>=max(ell,mu,2/tau)$ 且 $mu>=1$。每个协方差矩阵元及其一次时间导数协方差的遗漏量，均由下式控制。],[At fixed $ell$ enumerate vacuum pairs by the smaller index $i<=j<=i+ell$, halving the diagonal. Let $n$ be the first omitted $i$ with $n>=max(ell,mu,2/tau)$ and $mu>=1$. Each covariance entry, including covariances of first time derivatives, has omitted absolute value bounded by])
$ (2^36 n^12 exp(-4tau^2 n^2))/(1-exp(12/n-8tau^2 n)). $
#bi([理由是 $2i<=nu<=6i$、$L<=2i^2$。本阶全探头的简并权重和至多 $9i^4$，用第 11、12 节逐项估计，每个响应系数绝对值至多 $64i^3$。再乘 $nu^2$ 后仍小于分子取 $n=i$ 的值。对数凹性控制后项公比。横向的 $E,A/4$ 也可用此宽松界，因对每个 $i,j$，梯度乘积的总模方至多 $(i+1)^2(j+1)^2 i(i+2)j(j+2)$，且 $nu^2-L>=2i^2$。],[Use $2i<=nu<=6i$ and $L<=2i^2$. Summed probe weights are at most $9i^4$. Each scalar response coefficient in Sections 11–12 is bounded by $64i^3$. Even after multiplying by $nu^2$ the bound fits the numerator with $n=i$. Log concavity bounds the tail ratio. The loose bound covers transverse $E,A/4$ too. For each $i,j$ the gradient-product norm sum is at most $(i+1)^2(j+1)^2 i(i+2)j(j+2)$ and $nu^2-L>=2i^2$.])
#sub("一个高频抵消","A high-frequency cancellation")
#bi([令 $q=j-i$ 遍历 $-ell,-ell+2,dots,ell$，$t=(i+j+2)/2$，$s=sqrt(lambda_i lambda_j)$。计入有序对的一半，以 $t$ 展开。],[Let $q=j-i$ run from $-ell$ to $ell$ in steps of two, $t=(i+j+2)/2$ and $s=sqrt(lambda_i lambda_j)$. Use half the ordered sum and expand at large $t$.])
$ s psi &= a_q+O(t^(-2)), quad a_q=(L-q^2-2)/(4d), \
 s phi &= f_q t^2+(1-q^2)/(2d)+O(t^(-2)), quad f_q=(3q^2-L)/(L d), \
 s (2F+Q)&=-2t^2+q^2/2-3(mu^2-1)+O(t^(-2)). $
#bi([用 $overline(q^2)=L/3$、$overline(q^4)=L(3L-4)/15$，故 $overline(f_q)=0$。在 $-A_S/4=6nu^2 psi^2-phi(2F+Q)$ 的真空和中，$t^4$ 主项消失。令 $T_S=6sum nu^2 psi^2$ 包含全部权重。高斯积分给出],[With $overline(q^2)=L/3$ and $overline(q^4)=L(3L-4)/15$, $overline(f_q)=0$. The order-$t^4$ term in the vacuum sum of $-A_S/4=6nu^2 psi^2-phi(2F+Q)$ cancels. Write $T_S=6sum nu^2 psi^2$ including weights. Gaussian integration gives])
$ lim_(tau -> 0^+) tau^3 (T_S,-A_S/4) = frac(sqrt(pi)(ell+1)^2,64)
  ((4L-10)/(5d),(5L-9)/(15d)). $
#proof([检验另一条极限，可得 $op("Var")(X_E)/op("Var")(X_4) -> 1/120$。这些都是固定 $ell$ 下的数学极限。不能把时间窗拿掉后将发散的方差直接当作暗能量。],[Another check is $op("Var")(X_E)/op("Var")(X_4) -> 1/120$. These limits hold at fixed $ell$. Removing the clock and interpreting a divergent variance as dark energy is unjustified.])

#sec(31,E,"把小数根改成可核对的区间","From decimal roots to certified intervals")
#bi([令 $t_a=4a/(L-3)$，$p_a,q_a$ 如第 20 节。用六个有理系数把整条质量扫描压成两个函数。令 $V=E_V/x$，$T=b E_T/x$，再令],[Set $t_a=4a/(L-3)$ and take $p_a,q_a$ from Section 20. Six rational coefficients reduce the mass scan to two functions. Put $V=E_V/x$, $T=b E_T/x$ and])
$ U=sum t_a p_a^2, quad Z=sum 2 t_a p_a q_a, quad Y=sum t_a q_a^2,
 quad W=sum (8a L)/(L-6)^2. $
$ E/x=-U b-Z+V+(T-Y)/b, quad A/x=4V-W(b+beta)^2/b. $
#bi([对每个有理加数 $r$，用整数向下整除求 $floor(10^24 r)$。总和除回 $10^24$ 是下界，加 $k/10^24$ 是上界。负项也向负无穷取整。把区间代回上式，乘负数时交换两端。每个端点的完整分数写在 #raw("data/brackets.csv")。],[For each rational summand $r$ compute $floor(10^24 r)$ by integer division towards negative infinity. Divide the sum by $10^24$ for a lower bound and add $k/10^24$ for an upper bound. Reverse endpoints for negative multipliers. Full endpoint fractions appear in #raw("data/brackets.csv").])
#sub("根会不会恰好踩在某个共振上？","Could a certified root be resonant?")
#bi([把 $[A-(1+3w)E] b/x$ 写成关于 $b$ 的二次多项式。若判别式在有理数中是平方，那么在不使分母失效的奇素数下也只能是平方或零。下表给出反证，末列是判别式的 Legendre 符号。],[Write $[A-(1+3w)E] b/x$ as a quadratic in $b$. A rational square discriminant reduces to a square or zero modulo any odd prime at which the denominators are invertible. The last column below is the Legendre symbol of the reduced discriminant.])
#tbl((.9fr,.65fr,1.5fr,1.4fr,.65fr),[$k$],[$w$],[$p$],[$Delta "mod" p$],[#bi("符号","Sign")],
  [1,024],[$-1$],[1,000,000,009],[513,448,159],[$-1$],
  [524,288],[0],[2,147,483,647],[1,250,764,437],[$-1$])
#bi([所以三个根的 $b$ 与 $mu^2=1+x(b-1)$ 都是无理数。若一条数守恒线共振，设 $j>i$，则],[Thus all three roots have irrational $b$ and $mu^2=1+x(b-1)$. A number resonance with $j>i$ would require])
$ mu^2 = ([j(j+2)-i(i+2)-omega_∗^2]^2)/(4omega_∗^2)-i(i+2), $
#bi([右侧必为有理数。成对线的频率至少为 $ell+2$。张量的极点另由选择定则排除。这里证明的是精确根不重合，未给出与近共振的统一距离。],[The right side is rational. Pair frequencies are at least $ell+2$. Tensor poles are excluded separately by selection rules. This rules out exact coincidence. It gives no uniform lower bound on detuning.])
#proof([直接求根只是为了给出便于阅读的小数。检验存在性只用整数运算、连续性和正密度的单调界。],[The numerical root finder is for readable decimals. Existence uses integer arithmetic, continuity and the monotone lower bound on density.])

#sec(32,E,"同一膨胀试验的两种算法","Two solvers for the expanding branch")
#sub("算法一　从过去的解析边界递推","Solver 1. Analytic past boundary")
#bi([取 $z=(f,v)$ 或 $z=(h,partial_∗ h)$。第 24 节可写成 $partial_∗ z=M(y) z+r(y)$。标量乘 $P=(1+y)^5$，张量乘 $P=(1+y)^2(1-y)$，都得到多项式 $B=P M$、$F=P r$。将 $z=sum_(n>=0) z_n y^n$ 代入，记 $a_n=sqrt(2)n-"i"nu$，有],[Write $z=(f,v)$ or $z=(h,partial_∗ h)$. Section 24 takes the form $partial_∗ z=M(y)z+r(y)$. For scalars use $P=(1+y)^5$, for tensors $P=(1+y)^2(1-y)$. Then $B=P M$ and $F=P r$ are polynomials. Insert $z=sum_(n>=0)z_n y^n$ and write $a_n=sqrt(2)n-"i"nu$. The recurrence is])
$ (a_n I-B_0) z_n = F_n+sum_(m=1)^min(n,5) (B_m-P_m a_(n-m) I) z_(n-m). $
#bi([补零到五次。$n=0$ 给过去的平稳解。$n>0$ 的矩阵可逆，因为齐次频率为实数。主图在 $1<=u<=8$ 使用 192 项，并用 256 项核对。],[Pad coefficients to degree five. The $n=0$ equation is the past particular solution. Matrices at $n>0$ are invertible since homogeneous frequencies are real. The main calculation uses 192 terms over $1<=u<=8$, checked against 256.])
#sub("算法二　直接解迹方程","Solver 2. Propagate the trace directly")
#bi([只对第 26 节叠加态所需的 $nu=0$。消去辐射变量，并取 $Y_S=u^2 psi$、$Y_T=u h$。两个方程都有形式 $Y''+(Omega^2-2c')Y=J$，且 $c'=c^2-C$。],[For the $nu=0$ lines needed in the superposition, eliminate radiation and set $Y_S=u^2 psi$, $Y_T=u h$. Both equations read $Y''+(Omega^2-2c')Y=J$ with $c'=c^2-C$.])
#tbl((.55fr,.95fr,1.12fr,.55fr,2.25fr),
 [ ],[$Omega^2$],[$c$],[$C$],[$J$],
 [S],[$(L-6)/3$],[$(u+1/u)/sqrt(2)$],[2],[$(Q-2D)/3+(2cal(H)'-L/3)S_0$],
 [TT],[$L$],[$u/sqrt(2)$],[$1/2$],[$4/(s u)$])
#bi([直接代入可验 $(c ± "i"Omega)e^(± "i"Omega eta)$ 是两支齐次解。令 $r=eta-t>0$，则推迟核为],[Direct substitution verifies the two homogeneous modes $(c ± "i"Omega)e^(± "i"Omega eta)$. With $r=eta-t>0$ the retarded kernel is])
$ cal(G)(eta,t)=frac((c(eta)c(t)+Omega^2) sin(Omega r)+Omega(c(t)-c(eta))cos(Omega r), Omega(Omega^2+C)). $
#bi([其对角值为零，对第一个时间求导的右极限为 1。减去过去常解 $Y_0$，从负无穷积分 $cal(G)[J-J_0+2c'Y_0]$ 即可。这里没有借用第一套递推的中间数值。],[It vanishes on the diagonal and its right derivative in the first argument is one. Subtract the constant past solution $Y_0$ and integrate $cal(G)[J-J_0+2c'Y_0]$ from minus infinity. No intermediate numerical values from the recurrence enter.])

#sec(33,E,"半径加倍的区间复算","An interval check at twice the radius")
#bi([固定 $k=1024$，$p_0=k+1=1025$，$nu=0$。此处 $s=p_0$。定义 $f=J-J_0+2c' Y_0$，$j=c/sqrt(2)$，$g=j f$。在 $u=2$ 时 $y=1/3$。用 $f_n,g_n$ 记 $y^n$ 的系数。场的两种驱动为],[Fix $k=1024$, $p_0=k+1=1025$ and $nu=0$, so $s=p_0$. Define $f=J-J_0+2c'Y_0$, $j=c/sqrt(2)$ and $g=j f$. At $u=2$ we have $y=1/3$. Let $f_n,g_n$ be coefficients of $y^n$. The forcings are])
$ f_S&=(cal(H)^2-2(u^2-1))/(3p_0)+(u^2-u^(-2))S_0+2cal(H)^2 psi_0, \
 f_T&=frac(4,p_0)(1/u-1)+(u^2-1)h_0. $
#bi([令 $H_n=4n$ 对正偶数成立，对正奇数为零。由 $cal(H)^2=8y^2/(1-y^2)^2$，逐项得],[Let $H_n=4n$ for positive even $n$ and zero for positive odd $n$. From $cal(H)^2=8y^2/(1-y^2)^2$ obtain])
$ f_(S,n)&=(H_n-8n)/(3p_0)+8n bold(1)_(n " odd") S_0+2H_n psi_0, \
 f_(T,n)&=8(-1)^n/p_0+4n h_0. $
#bi([标量的 $j=(1+y^2)/(1-y^2)$，张量的 $j=(1+y)/(2(1-y))$。对正弦和余弦逐项积分，记 $B_n=2(j+n)g_n+(Omega^2-2n j) f_n$，得到],[For scalars $j=(1+y^2)/(1-y^2)$ and for tensors $j=(1+y)/(2(1-y))$. Integrate sines and cosines termwise. Define $B_n=2(j+n)g_n+(Omega^2-2n j) f_n$. Then])
$ (Y-Y_0,Y'/sqrt(2))=
sum_(n>=1) frac(y^n (B_n, n B_n+c'(g_n-n f_n)),(Omega^2+C)(2n^2+Omega^2)). $
#sub("余项怎样控制","Bounding the infinite remainder")
#bi([从 $abs(psi_0),abs(S_0)<=p_0$、$abs(h_0)<=1/(2p_0)$ 可取 $abs(f_n)<=20p_0 n$、$abs(g_n)<=40p_0 n^2$。在加倍处 $j<=5/4$、$abs(c')<=3/2$ 且 $Omega^2+C>=2$。代回上式，每个分量的第 $n$ 项绝对值均小于 $200p_0 n^2/3^n$。从 $m=121$ 开始舍弃，尾和小于],[Since $abs(psi_0),abs(S_0)<=p_0$ and $abs(h_0)<=1/(2p_0)$, take $abs(f_n)<=20p_0 n$ and $abs(g_n)<=40p_0 n^2$. At doubling, $j<=5/4$, $abs(c')<=3/2$ and $Omega^2+C>=2$. Substitution bounds either component of term $n$ by $200p_0 n^2/3^n$. Beginning the discarded tail at $m=121$ gives])
$ (200 p_0 m^2 3^(-m))/(1-(1+1/m)^2/3)<10^(-45). $
#panel(bi([程序在每个幅度和导数上分别加上这份余量，用 200 位二进制精度的 Arb 球算术传过所有乘法、求和与除法。#refc(17) 独立得到 $e(2)/e(1) approx 0.03307029226626553$ 和 $w_(g) (2) approx -0.08804865055105$。],[Enlarge every amplitude and scaled derivative by this margin. Propagate all products, sums and divisions using Arb ball arithmetic with 200 bits of precision.#refc(17) The independent result is $e(2)/e(1) approx 0.03307029226626553$ and $w_(g) (2) approx -0.08804865055105$.]))

#sec(34,E,"把观测域扩到整张曲面","Extending the price test to a whole surface")
#bi([第 6 节只用了几个站点。若要求同一张短映射定义在整个空间上，两个缺口是否只是截断观测域造成的假象？在圆球和单连通双曲空间中，这个担忧可以直接消除。],[Section 6 used only a few sites. Could the two defects be artefacts of restricting the observation domain? In round spheres and simply connected hyperbolic spaces one can require a common short map on the whole space and get the same defects.])
#sub("球面上可以逐点延拓","A one-point extension on a sphere")
#bi([给定有限球面点 $x_i$ 和短映射的像 $y_i$。要加入新点 $z$，在 $T_z M$ 中为每个 $x_i$ 选一个最短对数向量 $v_i$。球面指数映射的径向伸长率为 1，横向为 $abs(sin t)/t<=1$，其中 $t$ 为弧长除以球半径。因此 $norm(y_i-y_j)<=d(x_i,x_j)<=norm(v_i-v_j)$。],[Given finitely many spherical sites $x_i$ with short images $y_i$, take a new site $z$. For each $x_i$ choose a shortest logarithm $v_i$ at $z$. The spherical exponential has radial stretch one and transverse stretch $abs(sin t)/t<=1$ at arc length $R t$. Thus $norm(y_i-y_j)<=d(x_i,x_j)<=norm(v_i-v_j)$.])
#bi([在已有像的仿射张成空间内，极小化 $max_i (norm(y-y_i)^2-norm(v_i)^2)$。极小点在取到最大值的那些 $y_i$ 的凸包中，否则朝凸包移动就能把最大值降下来。写 $y=sum t_i y_i$，其中 $t_i$ 为只支持在活跃点上的概率权重，则极小值为],[Minimise $max_i (norm(y-y_i)^2-norm(v_i)^2)$ in the affine span of the old images. A minimiser lies in the convex hull of the active $y_i$, since moving towards this hull would otherwise decrease the maximum. Write $y=sum t_i y_i$ with probability weights supported on the active set. The minimum equals])
$ 1/2 sum_(i,j)t_i t_j norm(y_i-y_j)^2 - sum_i t_i norm(v_i)^2
 <= - norm(sum_i t_i v_i)^2 <=0. $
#bi([于是可取 $f(z)=y$。依次加入可数稠密集，再连续延拓。任意有限布局的最优图像都能保留。双曲空间上，以中心为原点的对数映射本身就是短映射，恰好把这两种布局送到切平面中半径 $r$ 的正多边形，达到第 6 节的界。],[Set $f(z)=y$. Add a countable dense set and extend by continuity. This preserves every finite optimal image. In hyperbolic space the logarithm at the centre is itself short. It sends both cells to regular polygons of radius $r$ in a tangent plane, attaining the bounds in Section 6.])
#sub("球上还有一种精确的加法","A second exact addition rule on the sphere")
#bi([均匀随机选一个过球心的超平面作切口。角距为 $theta$ 的点在切口两侧的概率是 $theta/pi$，因为投影到两点张成平面后的法向角均匀。取 $pi R$ 倍的平均对数秩，便得到全局单线精确、乘积严格可加的球面代价。它仍受第 5 节的直和反例约束。],[A uniform random central hyperplane separates sites at angular distance $theta$ with probability $theta/pi$, by rotational symmetry in their span. Multiply the mean log rank by $pi R$ to obtain a global product-additive price with exact spherical wire lengths. The direct-sum example of Section 5 still applies.])
#proof([这两种构造各自保留的规则不同。一般变曲率空间上的命题 2 仍按有限域解释。],[The two constructions preserve different rules. Proposition 2 for variable curvature remains a finite-domain statement.])

#sub("上确界代价也失去直和规则","The supremum also loses the direct-sum rule")
#bi([取圆球上第 6 节十字的四个端点 $S$，两条对角线记作 $T,U$，在未用站点补一维指标。对一张短映射 $f$，记像的宽度为 $w$，两条线的像长为 $x,y$。若 $H_M^↑$ 能以一个固定尺度保留谱直和规则，代入两个单位张量的直和，尺度就必须是 $w_∗=max_f w$。两条线各可单独取满 $2r$，故按此规则，直和应值 $2r+w_∗$。],[Take the four endpoints $S$ of a spherical cross in Section 6 and the diagonal wires $T,U$, padding unused sites by dimension one. A short map gives width $w$ and lengths $x,y$. A fixed scale for spectral direct sums under $H_M^↑$ would have to be $w_∗=max_f w$ by taking the direct sum of two units. Each wire alone attains $2r$, so the direct-sum rule would give $2r+w_∗$.])
$ H(T ⊕ U;f(S)) = w log_2 (2^(x/w)+2^(y/w)) <= w + max(x,y) <= w_∗+2r. $
#bi([若首尾相等，须 $x=y=2r$，与第 6 节矛盾。排除上确界碰到等号也很简单。平移后四个像在三维闭有界集内，约束闭，宽度连续。$w=0$ 时上式按连续性取零。故最大值达到，差距严格为正。],[Equality would require $x=y=2r$, impossible by Section 6. The supremum cannot approach equality either. Translate the images into a bounded closed subset of three-space. The constraints are closed and width is continuous. At $w=0$ use the continuous value zero. The maximum is attained, so the gap is strict.])

#sec(35,E,"怎样独立复算这些数字","Reproducing the numbers")
#bi([全部输入都是解析公式和合成算例。#out(repo,[仓库目录]) 内的两种语言共用一份排版源、同一批表和脚本。若只关心半径加倍的结果，安装 python-flint 后单独运行 #raw("python certificate.py") 即可，它不调用主演化程序。],[All inputs are analytic or synthetic. Both editions in the #out(repo,[project directory]) share one typesetting source, the same tables and the same scripts. To check only the radius-doubling result, install python-flint and run #raw("python certificate.py"). It does not import the main evolution solver.])
#tbl((1.05fr,2.1fr),
  [#bi("文件","File")],[#bi("要检查的量","What to check")],
  [#raw("metric.py")],[#bi("球冠、两种联合代价和射线边值问题","Caps, joint prices and geodesic boundary values")],
  [#raw("aperture.py")],[#bi("有限半径的谐波响应与测地线核对","Harmonic transfer and a polar geodesic check")],
  [#raw("gravity.py")],[#bi("应力系数、线性约束、时间窗与截断","Stress, linear constraints, clock and cutoff")],
  [#raw("transverse.py")],[#bi("向量与横向无迹模的角重叠","Vector and transverse traceless overlaps")],
  [#raw("stationary.py")],[#bi("有限和、区间证书、共振排除","Finite sums, brackets and exclusion of poles")],
  [#raw("evolution.py")],[#bi("过去边界的解析级数与远期直接积分","Past series and direct late-time evolution")],
  [#raw("late.py")],[#bi("晚期振幅、尾项界和短时间极限","Late amplitudes, tail bounds and short clocks")],
  [#raw("ultraviolet.py")],[#bi("真空与一粒子态的频率求和","Vacuum and one-particle frequency sums")],
  [#raw("lightcone.py")],[#bi("红移、类光测地线与方向尺的对照","Redshift, null rays and directional prices")],
  [#raw("checks.py")],[#bi("独立投影、直接积分与非线性几何检验","Independent projections, integration and geometry")])
#sub("检验做到了哪一步","Extent of verification")
#bi([将梯度乘积直接投到离散散度矩阵的零空间，196 个横向计数的最大归一化差异约为 $1.7 times 10^(-15)$。在零自旋块采用绝对奇异值阈值 $10^(-10)$，因为整个散度矩阵理论上为零。另用三个振子直接作用升降算符，检验一粒子方差和两粒子、三粒子态不同的相位响应。第 27I 节的角求和另以逐对枚举核对。],[Projection onto the matrix kernel of divergence checks 196 transverse counts to about $1.7 times 10^(-15)$ in normalised error. An absolute singular-value threshold $10^(-10)$ is used since the spin-zero divergence block vanishes identically. Explicit ladder operations in three oscillators test one-particle covariance and the distinct phase responses for two and three particles. Explicit pair enumeration checks the angular sum of Section 27I.])

#bi([在 1,032 条静态谱线上回代约束、守恒和曲率迹，最大归一化残差约 $1.8 times 10^(-14)$。膨胀时对六组含非零频率的代表性方程，从 $eta=-18$ 在不剥离相位的变量中直接积分，最大归一化差异约 $1.1 times 10^(-10)$。具体舍入随平台变化。],[Substitution into conservation, constraints and curvature identities on 1,032 static lines gives a maximum normalised residual of about $1.8 times 10^(-14)$. For six representative expanding cases including nonzero frequencies, direct integration from $eta=-18$ with the carrier retained differs by about $1.1 times 10^(-10)$ in normalised units. Roundoff varies by platform.])
#sub("只复查一行结果","Checking a single row")
#bi([#raw("data/expansion.csv") 中取 $u=1,2$ 两行。将后一行的 #raw("tuned_E") 除以前一行同列，得到密度比。再用后一行的 #raw("tuned_P") 除以同一行的 #raw("tuned_E")，得到压强比。可与 #raw("data/doubling.json") 中的区间核对。],[Read the rows $u=1,2$ of #raw("data/expansion.csv"). Divide the second #raw("tuned_E") by the first for the density ratio. In the second row divide #raw("tuned_P") by #raw("tuned_E") for the pressure ratio. Compare to the intervals in #raw("data/doubling.json").])
#bi([交互实验 #raw("explore.html") 可离线运行。调整半径和叠加权重，或重做第 14B 节的零点试验。图只显示有限位小数。区间运算不依赖表格小数。],[The offline experiment #raw("explore.html") varies the radius and branch weight, or tests the zero of Section 14B. Plots display rounded numbers. Interval calculations do not rely on those decimals.])
#panel(bi([复算只能检验推导在给定假设下是否自洽。它不能替代独立同行评议、完整二阶初值问题或观测检验。],[Reproduction checks consistency under the stated assumptions. Independent peer review, a full second-order initial-value problem and observational tests remain open.]))

#sec(36,bi("文献与证据","REFERENCES"),"几何、量子源和背景解","Geometry, the source and background")

#caption(bi([题名链接指向原文。给出的定理、页码和公式按所链接版本编号。正文中标作命题的六项是本文推演，未宣称首创。],[Titles link to source texts. Numbering follows the linked versions. The six propositions are deductions in this note, with no priority claim.]))

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([01     OpenAI],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L14-L59",[Euclidean geometry in the asymptotic spectrum of tensors])] \
  #text(size:10.15pt,fill:soft)[2026 · Thm. 1.1   ·   #bi([原稿的欧氏价格及适用范围。],[Euclidean prices and their scope.])  #out("https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/curvature.tex#L176-L229",[Thm. 4.3 · Eq. (4.5)])  #out("https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L99-L117",[Cut example])]
] <r1>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([02     Yu. G. Reshetnyak],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://www.mathnet.ru/php/archive.phtml?jrnid=smj&option_lang=eng&paperid=5577&wshow=paper",[Non-expansive maps in a space of curvature no greater than K])] \
  #text(size:10.15pt,fill:soft)[1968 · Siberian Math. J. 9, 683–689   ·   #bi([大化定理。另附现代证明。],[Majorisation and a modern proof.])  #out("https://arxiv.org/pdf/1903.08539#page=137",[Alexander, Kapovitch & Petrunin · Thm. 9.56])]
] <r2>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([03     X. Pennec],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/1906.07418#page=13",[Curvature effects on the empirical mean in Riemannian and affine manifolds])] \
  #text(size:10.15pt,fill:soft)[2019 · Eq. (9)   ·   #bi([正规坐标中两点距离的平方展开。],[Squared-distance expansion in normal coordinates.])]
] <r3>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([04     M. Cossarini],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/2009.02415#page=22",[Discrete surfaces with length and area and minimal fillings of the circle])] \
  #text(size:10.15pt,fill:soft)[2020 · pp. 22–23   ·   #bi([简单曲面上的 Crofton 长度公式与通量证明。],[Crofton length and its flux proof on simple surfaces.])]
] <r4>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([05     P. Bérard, G. Besson & S. Gallot],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://www.insmi.cnrs.fr/sites/institut_insmi/files/download-file/BBG-Gafa.pdf#page=6",[Embedding Riemannian manifolds by their heat kernel])] \
  #text(size:10.15pt,fill:soft)[1994 · § III, Thm. 5   ·   #bi([无限特征函数嵌入的背景。本文的有限阶标定另外给出。],[Full heat-kernel embedding. Our finite calibration is separate.])]
] <r5>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([06     R. Martín & E. Verdaguer],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/gr-qc/9904021#page=2",[Stochastic semiclassical gravity])] \
  #text(size:10.15pt,fill:soft)[1999 · §§ I–II   ·   #bi([诱导度量关联的思想及综述中的噪声核定义。],[Induced correlations and the review definition of the noise kernel.])  #out("https://arxiv.org/pdf/0802.0658#page=10",[Hu & Verdaguer · Eqs. (3.11)–(3.16)])]
] <r6>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([07     J. D. Barrow, G. F. R. Ellis, R. Maartens & C. G. Tsagas],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/gr-qc/0302094#page=2",[On the Stability of the Einstein Static Universe])] \
  #text(size:10.15pt,fill:soft)[2003 · Eqs. (15)–(17)   ·   #bi([支撑流体的声模和稳定门槛。],[Acoustic modes and the stability threshold.])]
] <r7>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([08     K. Sanders],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/2007.14311#page=26",[Static symmetric solutions of the semi-classical Einstein–Klein–Gordon system])] \
  #text(size:10.15pt,fill:soft)[2021 version · App. B, Eqs. (120)–(121)   ·   #bi([三球面的球谐投影核。],[Harmonic projector on the three-sphere.])]
] <r8>

#sec(37,bi("文献与证据","REFERENCES"),"扰动、平均与数值方法","Perturbations, averaging and numerics")

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([09     L. Lindblom, N. W. Taylor & F. Zhang],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/1709.08020#page=5",[Scalar, Vector and Tensor Harmonics on the Three-Sphere])] \
  #text(size:10.15pt,fill:soft)[2017 · Eqs. (16)–(17), (39)–(47)   ·   #bi([横向基的本征值、散度和迹。],[Transverse eigenvalues, divergences and traces.])  #out("https://arxiv.org/pdf/1709.08020#page=7",[Tensor modes])]
] <r9>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([10     É. Gourgoulhon],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/gr-qc/0703035#page=60",[3+1 Formalism and Bases of Numerical Relativity])] \
  #text(size:10.15pt,fill:soft)[2007 · Eqs. (4.63)–(4.66)   ·   #bi([外曲率约定及约束和演化方程。],[Extrinsic-curvature convention, constraints and evolution.])]
] <r10>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([11     C. J. Fewster & L. H. Ford],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/1909.07295#page=7",[Probability Distributions for Space and Time Averaged Quantum Stress Tensors])] \
  #text(size:10.15pt,fill:soft)[2019 · Eq. (19)   ·   #bi([正规排序二次算符。本文成对项的系数另提出二分之一。],[Quadratic normal ordering. Here we extract a half from pair terms.])]
] <r11>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([12     K. Hamada],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/hep-th/0402136#page=43",[Building Blocks of Physical States in a Non-Critical 3-Brane on R × S³])] \
  #text(size:10.15pt,fill:soft)[2004 · App. B, Eqs. (B.1)–(B.2)   ·   #bi([三球面上两个标量模相乘的归一化。],[Product normalisation of two scalar harmonics.])]
] <r12>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([13     T. Buchert, P. Mourier & X. Roy],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/1912.04213#page=56",[On average properties of inhomogeneous fluids in general relativity III])] \
  #text(size:10.15pt,fill:soft)[2020 version · App. B   ·   #bi([体积平均与时空切片。本稿的法向源分组另行定义。],[Volume averages and foliations. We specify our own source split.])]
] <r13>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([14     B. Losic & W. G. Unruh],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/gr-qc/0408011#page=1",[On the initial value problem for second order scalar fluctuations in Einstein static])] \
  #text(size:10.15pt,fill:soft)[2004 · Abstract and § I   ·   #bi([紧致背景上线性化稳定性的警告，所用物质模型有别。],[Linearisation stability warning in a different matter model.])]
] <r14>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([15     V. Faraoni, S. Jose & S. Dussault],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/2107.12488#page=37",[Multi-fluid cosmology in Einstein gravity])] \
  #text(size:10.15pt,fill:soft)[2021 · § 6.1   ·   #bi([辐射、曲率与宇宙学常数解族，文中直接代回临界分支。],[Radiation, curvature and Λ. We verify the critical branch directly.])  #out("https://arxiv.org/pdf/gr-qc/0211082#page=2",[Ellis & Maartens · § II])]
] <r15>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([16     S. R. Green & R. M. Wald],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/1011.4920#page=16",[A new framework for analyzing the effects of small scale inhomogeneities in cosmology])] \
  #text(size:10.15pt,fill:soft)[2011 · Thm. 1   ·   #bi([满足特定弱极限假设的无迹结论。],[Tracelessness under specific weak-limit assumptions.])]
] <r16>

#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([17     F. Johansson],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/1611.02831#page=1",[Arb – Efficient Arbitrary-Precision Midpoint-Radius Interval Arithmetic])] \
  #text(size:10.15pt,fill:soft)[2016 preprint   ·   #bi([高精度区间运算。],[Ball arithmetic.])  #out("https://python-flint.readthedocs.io/en/latest/arb.html",[python-flint · arb])]
] <r17>


#block(width:100%,above:15.5pt,below:0pt,inset:(top:4.6pt,bottom:4.6pt))[
  #set par(leading:.68em,justify:false,spacing:.45em)
  #labeltext([18     B. Allen, R. Caldwell & S. Koranda],sz:10.3pt,c:blue,bold:true) \
  #text(size:11.55pt)[#out("https://arxiv.org/pdf/astro-ph/9410024#page=7",[CBR Temperature Fluctuations Induced by Gravitational Waves in a Spatially-Closed Inflationary Universe])] \
  #text(size:10.15pt,fill:soft)[1994 preprint · § II.E, Eqs. (2.16)–(2.17)   ·   #bi([闭宇宙中张量扰动沿光路的温度积分。],[Tensor temperature integral along rays in a closed model.])]
] <r18>
