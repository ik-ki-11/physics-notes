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
#let repo = "https://github.com/ik-ki-11/physics-notes/tree/main/geometry-feedback"
#let intro = "https://github.com/ik-ki-11/physics-notes/tree/main/geometry-lab"
#let title = bi("把物质的反馈算进去，−1/3 还在吗？","Does −1/3 survive matter backreaction?")
#set document(title:title,author:"OpenAI Codex",description:bi("闭宇宙中驻波的二阶引力反馈、局部解与晚期标度","Second-order gravitational feedback of standing waves in a closed universe"),date:none)
#let labeltext(it,sz:9pt,c:soft,bold:false) = text(font:head,size:sz,fill:c,weight:if bold {"bold"}else{"regular"},it)
#let rule() = line(length:100%,stroke:.55pt+gray)
#let padzero(n) = if type(n)==str {n} else if n < 10 {"0"+str(n)}else{str(n)}
#set page(paper:"a4",margin:(x:21mm,top:22mm,bottom:20mm),
  header:context {
    let p = counter(page).get().first()
    if p > 1 {
      set par(leading:0pt,spacing:0pt)
      labeltext(bi("闭宇宙中的二阶引力反馈","SECOND-ORDER FEEDBACK IN A CLOSED UNIVERSE"),sz:8.3pt,c:blue,bold:true)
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
#set text(font:body,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(12.6pt,12.45pt),fill:ink)
#set par(justify:true,leading:bi(.93em,.78em),spacing:bi(1.26em,1.19em),first-line-indent:0pt)
#show math.equation: set text(font:"New Computer Modern Math",size:1.03em)
#show math.equation.where(block:true): set block(above:1.14em,below:1.14em)
#show heading.where(level:1): it => block(above:0pt,below:14.5pt,width:100%)[#labeltext(it.body,sz:bi(18.2pt,17.5pt),bold:true,c:blue)]
#show strong: it => text(font:head,weight:"bold",size:.92em,fill:blue,it.body)
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.84em,fill:teal)
#let sec(no,group,cn,en) = {
  pagebreak()
  block(below:7pt)[#labeltext(group+"    /    "+padzero(no),sz:9pt,c:teal,bold:true)]
  [#heading(level:1,bi(cn,en))#label("s"+str(no))]
}
#let sub(cn,en) = block(above:19pt,below:10pt,width:100%)[#labeltext(bi(cn,en),sz:bi(12.5pt,12.1pt),bold:true,c:teal)]
#let panel(it,warn:false) = block(above:14pt,below:12pt,width:100%,inset:(x:11.5pt,y:10pt),fill:if warn {redwash}else{pale},stroke:(left:2.1pt+(if warn {fire}else{teal})))[#set par(leading:bi(.85em,.69em),spacing:.85em)
  #set text(size:.965em)
  #it]
#let caption(it)=block(above:6pt,below:12pt,width:100%)[#set par(leading:.55em,justify:false)
  #labeltext(it,sz:bi(9.2pt,9pt))]
#let chart(n,w:100%)=block(width:100%,above:8pt,below:0pt)[#align(center)[#image("figures/"+n+bi("-zh.svg","-en.svg"),width:w)]]
#let refc(i) = box[#link(label("r"+str(i)))[#text(font:head,size:8.5pt,fill:teal)[#super(typographic:false)[#text(size:8.25pt)[〔#i〕]]]]]
#let jump(no,cn,en) = link(label("s"+str(no)),text(fill:teal,bi(cn,en)))
#let out(url,body) = link(url,text(fill:teal,body))
#let tbl(cols,..cells) = block(width:100%,above:12pt,below:12pt)[
  #set text(size:11.05pt)
  #set par(leading:.52em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
    fill:(x,y)=>if y==0 {sky}else if calc.odd(y) {none}else{rgb("f5f8f9")},
    stroke:none,inset:(x:5.1pt,y:5.6pt),..cells)
]
#let proof(cn,en) = block(above:9pt,below:10pt)[#set par(leading:.62em)
  #text(size:.94em,fill:soft,bi(cn,en))]
#let I = bi("Ⅰ   问题与约定","I   SETUP")
#let II = bi("Ⅱ   直接解非线性方程","II   NONLINEAR SOLUTIONS")
#let III = bi("Ⅲ   返回原来的叠加态","III   THE ORIGINAL SUPERPOSITION")
#let IV = bi("Ⅳ   从每个位置重新计算","IV   POINTWISE RECONSTRUCTION")
#let V = bi("Ⅴ   改变质量与检验观测","V   MASS AND OBSERVABLES")
#let App = bi("附录   推导与复算","APPENDICES   DERIVATIONS AND CHECKS")
#let Ref = bi("证据与文献","SOURCES")
#let small(body) = block(above:6pt,below:7pt)[#set text(size:.93em)
  #set par(leading:bi(.74em,.64em),spacing:.8em)
  #body]
#let mathhint(it) = block(above:5pt,below:4pt,inset:(x:7pt,y:5pt),width:100%,fill:sky)[#set text(size:.95em)
  #it]
#let j(n)=link(label("s"+str(n)),text(fill:teal)[§#str(n)])
#let mirror = "https://github.com/ik-ki-11/physics-notes/blob/3132df5a6684a55bccca13da0549bf87cb386f70/geometry-lab/"
#let old = mirror+bi("paper-zh.pdf","paper-en.pdf")
#block(above:0pt,below:17pt)[#labeltext(bi("计算宇宙学    /    研究随笔之二                                      未经同行评议","COMPUTATIONAL COSMOLOGY     /     RESEARCH NOTE II                         NOT PEER REVIEWED"),sz:9pt,c:teal,bold:true)]
#block(below:9pt)[#labeltext(title,sz:bi(23.4pt,23.1pt),c:blue,bold:true)]
#block(below:20pt)[#labeltext(bi("闭宇宙中驻波的二阶引力效应、局部解与晚期标度","Standing waves in a closed universe, from local solutions to late-time scaling"),sz:bi(13.3pt,12.2pt),c:soft)]
#rule()
#v(6pt)

#bi([一条曲线两次穿过零压强。只保留曲率和辐射这两种稀释速度，居然就能估准第二次过零的时刻。那一刻，宇宙里到底多出了什么？],[A pressure curve crosses zero twice. Keeping only the curvature and radiation scalings almost predicts the second crossing. What has actually been added to the universe?])
#chart("crossings")
#caption(bi([横轴是体积半径与参考半径之比，取对数刻度。圆点标出含物质反馈的两次过零。浅色带是本文用来计时的 $abs(w)<0.05$。图中只画二阶修正，不含背景宇宙学常数。],[The horizontal axis is the volume radius in reference units on a log scale. Dots mark the two zeros after matter responds. The band denotes $abs(w)<0.05$. Only the second-order correction is shown. The background cosmological constant is excluded.]))
#v(3pt)
#panel[#bi([*主要结果。* 在上篇的等能投影中补入场、辐射和初值的响应后，晚期主项仍按半径的负二次方衰减。它下面确有负三次项，但这个算例中的符号为负。换到能直接求解的轴对称模型，负三次项可以为正。再减小质量，物质响应还会压过曲率项，产生更持久的负压。],[*Main result.* Completing the field, radiation and initial-data response in the earlier equal-energy projection leaves an inverse-square leading term. An inverse-cube term is present and negative. In a separately solvable axial model its sign can be positive. Lowering the mass can even let the material response overtake the curvature term and sustain negative pressure.])]
#v(8pt)
#grid(columns:(1fr,1fr,1fr),gutter:12pt,
 [#labeltext([1.6283],sz:17.5pt,bold:true,c:fire) \ #labeltext(bi("第一次零压强","First zero of pressure"))],
 [#labeltext([36.3486],sz:17.5pt,bold:true,c:fire) \ #labeltext(bi("第二次零压强","Second zero of pressure"))],
 [#labeltext([−1/3],sz:17.5pt,bold:true,c:teal) \ #labeltext(bi("原质量的晚期极限","Late limit at original mass"))])
#v(1fr)
#rule()
#caption(bi([提问与灵感来自博客作者。文献检索、推导、计算、检验及中英文撰写由 OpenAI Codex 完成。欢迎读者指出错误。#out(intro,[上篇])　#out(repo,[程序与数据])],[The blog author proposed the questions. OpenAI Codex performed the literature search, derivations, computations and checks and wrote both editions. Corrections are welcome. #out(intro,[Previous note])   ·   #out(repo,[Code and data])]))

#sec(1,I,"先问清楚，哪一个量等于负三分之一？","Which quantity tends to minus one third?")

#bi([把一个小扰动放进宇宙。第一步，物质中的波让空间发生起伏。第二步，已经起伏的空间会改变波的能量，原先托着空间的辐射也要重新分布。#out(old,[上篇]) 算到了第一步，并且把几何的起伏平方，测了一次整体膨胀。读者追问，如果把第二步补齐，结论会不会翻转？],[Put a small disturbance into the universe. Waves in matter perturb the geometry. The perturbed geometry then changes the energy of those waves, while the radiation that supported the initial universe redistributes. The #out(old,[previous note]) calculated the first response and its quadratic geometric contribution to expansion. Does the answer change when matter responds as well?])

#bi([这里的 $w$ 是*这份改变量*的压强除以密度。若它单独满足能量守恒，密度随半径按 $u^(-j)$ 变化，则 $w=j/3-1$。所以 $0$ 对应无压尘埃，$-1$ 对应常密度，$-1/3$ 对应曲率的稀释速度。最后一种的 $rho+3p$ 为零，对加速度没有直接贡献。],[Here $w$ is the pressure divided by the density *of the change*. For a separately conserved term varying as $u^(-j)$, one obtains $w=j/3-1$. Dust gives zero and a constant density gives $-1$. The value $-1/3$ corresponds to the dilution rate of spatial curvature. Its $rho+3p$ vanishes, so it has no direct effect on acceleration.])

#sub("三次计算，各自负责什么","Three calculations and their scope")

#bi([#j(4)–#j("9D")　*能把所有方程一起解的例子。* 让三个方向中的一个略有不同。直接积分这个对称性下的非线性方程，再检查二阶近似。再用两粒子叠加、两把十字尺和一束光检验它。],[#j(4)–#j("9D")   *All equations within a symmetry class.* Allow one of three directions to differ. Solve the nonlinear system directly and check its second-order limit. Test it with a two-particle superposition, two crosses and a photon.])

#bi([#j(10)–#j(17)　*回到原来的三粒子算例。* 计算所选协方差对体积膨胀的全部二阶贡献。它依赖一个明确的响应处方。这里没有算出任意量子态在每一点的量子度量。],[#j(10)–#j(17)   *The original three-particle test.* Calculate the complete second-order volume contribution of the selected covariance under a specified response prescription. This does not produce a quantum metric at every point for an arbitrary state.])

#bi([#j(18)–#j(22)　*逐点检验。* 在有波节、有密度差的球对称例子中，同时解出引力、场和辐射的二阶空间分布，再检查积分会不会漏掉什么。],[#j(18)–#j(22)   *Pointwise check.* For a spherical standing wave with nodes, solve for the second-order spatial profiles of gravity, field and radiation and check the integral independently.])
#panel[#bi([只想看“万一”的读者，可以先翻到 #j(23)–#j(27)。那里改动一个物理条件，找到了负压的正例，也说明它何以这么小。附录给出可复算的推导和误差界。],[For the most promising exception, start at #j(23)–#j(27). Changing one physical input gives a positive example with negative pressure and explains its small amplitude. The appendices give derivations and numerical bounds.])]

#sub("三种容易混淆的“零”","Three different zeros")
#tbl((1.1fr,1.85fr),
[#bi("条件","Condition")],[#bi("物理含义","Physical content")],
[$P=0, F>0$],[#bi("一瞬间像无压物质","A moment with the dust ratio")],
[$F+3P=0$],[#bi("这一项对加速度的贡献为零","No contribution to acceleration")],
[$F+P=0, F>0$],[#bi("这一刻密度的斜率为零","Zero density slope at that instant")])

#bi([如果只一次测到 $P=0$，下一刻的密度可以偏离尘埃曲线。要检验一个物理解释，还得看它持续多久，绝对值多大，能否在星系尺度上聚集。],[A single zero of $P$ does not fix the subsequent density. The duration, absolute size and behaviour on galactic scales all matter.])

#sec(2,I,"让两个宇宙在同样大的时候相遇","Compare universes at the same volume")

#bi([取 $c=ℏ=1$，空间拓扑为三球面，单位圆度量记为 $gamma$。整张空间切片的体积为 $V$，用 $u=(V/(2pi^2))^(1/3)/R$ 定义无量纲半径。法向钟速在真实空间体积上的平均定为 1，所对应的时间除以 $R$ 记为 $T$。点表示对 $T$ 求导。],[Set $c=ℏ=1$ and take spatial topology $S^3$, with unit round metric $gamma$. Define the dimensionless radius $u=(V/(2pi^2))^(1/3)/R$ by the volume $V$ of the full slice. Normalise the proper-volume average of the lapse to one and call the corresponding time divided by $R$ the variable $T$. Dots denote derivatives with respect to $T$.])
$ h=dot(u)/u, quad cal(H)=u'/u=u h, quad dif T=u dif eta, quad zeta=2G/(pi R^2). $

#bi([撇表示对共形时间 $eta$ 求导。比较两个解时，把同一个体积半径代进去。先分别求导再比较，不能把两个宇宙的钟强行对齐。用 $Delta$ 表示两解之差，定义],[Primes denote conformal time $eta$. Differentiate each solution using its own clock, then compare at equal volume radius. With $Delta$ denoting a difference, define])
$ F=Delta(h^2), quad P= -1/3 Delta(2 dot.double(u)/u+h^2), quad w=P/F. $

#bi([将 $F,P$ 乘 $3/(8pi G R^2)$ 就得到 Friedmann 方程中相应的密度与压强差。任何沿单调轨道的这种比较都满足],[Multiply $F,P$ by $3/(8pi G R^2)$ to get differences in density and pressure in Friedmann units. Such a comparison on monotone branches always obeys])
#panel[$ frac(dif F,dif ln u)=-3(F+P), quad Delta(dot.double(u)/u)=-1/2(F+3P). $]

#bi([第一式来自 $dif h^2/dif ln u=2 dot(h)$。它也是核对独立计算的两条爱因斯坦方程有没有漏项的方法。我们常把共同的小参数平方提出去，以下同一对符号的比值不受影响。$F=0$ 处不定义 $w$。],[The first relation follows from $dif h^2/dif ln u=2 dot(h)$. It also checks two Einstein equations evaluated independently. A common quadratic factor will often be removed from both quantities. This leaves their ratio unchanged. At $F=0$ the ratio is undefined.])

#sub("背景由辐射和正宇宙学常数支撑","Radiation and a positive cosmological constant")
$ Lambda R^2=3/2, quad 8pi G R^2 rho_r=3/(2u^4), quad h_0^2=1/2(1-u^(-2))^2, $
$ u=-coth(eta/sqrt(2)), quad eta<0, quad cal(H)=(u-u^(-1))/sqrt(2). $

#bi([把解代回 Friedmann 方程即可核对。遥远过去 $u=1$ 是双根，未来 $h -> 1/sqrt(2)$。我们要解释的是这条轨道上的修正。宇宙学常数已在输入中。#refc(1)],[Substitution verifies the Friedmann equation. The past endpoint $u=1$ is a double root and the future has $h -> 1/sqrt(2)$. We study a correction along this branch. The cosmological constant is already an input.#refc(1)])

#sub("哪些数据保持不变","What is held fixed")

#bi([固定 $R,G,Lambda$ 和总占据数。辐射在每条轨道上绝热，在不同轨道间的总量由过去的静态约束决定。我们会把这笔改变单独记账。比较 $u=1$ 时取微扰系数的右极限。加入占据后，精确平衡点一般会稍稍移动。],[Hold $R,G,Lambda$ and total occupation fixed. Radiation is adiabatic along each branch. Its amount across branches follows from the static constraints and is recorded separately. At $u=1$ we use right limits of perturbative coefficients. The exact equilibrium generally shifts when particles are added.])

#sec(3,I,"让波和几何相互作用","How waves and geometry interact")

#bi([用一个质量为 $m$、最小耦合的自由实标量场，记 $mu=m R$。每个复正频模式与其共轭一起构造实场。给定同一个度量 $g$，比较激发态和参考态的应力。两者的二点函数相差有限个光滑的模式乘积，可以先作差再取重合极限。#refc(2)],[Use a free minimally coupled real scalar field with $mu=m R$. Each complex positive-frequency mode enters the real field together with its conjugate. On one and the same metric $g$, subtract the reference stress from the occupied-state stress. Here the two-point functions differ by a finite sum of smooth mode products, so one can subtract before taking the coincidence limit.#refc(2)])
$ cal(M)_(a b)[g]=⟨hat(T)_(a b)⟩_("occ",g)-⟨hat(T)_(a b)⟩_("ref",g). $
$ G_(a b)+Lambda g_(a b)=8pi G (T_(a b)^r+cal(M)_(a b)[g]), quad (square-m^2)φ=0. $

#bi([这里 $square$ 表示洛伦兹度量下的波算符，号差为 $(-,+,+,+)$。两个态的场都要在改变后的度量上求解。一个正频模式多占据一个量子，增加的应力相当于归一化的复经典解的双线性应力。把波形固定住再改度量，通常就破坏了守恒。],[Here $square$ denotes the wave operator with signature $(-,+,+,+)$. Evolve both sets of modes on the perturbed metric. One additional particle in a mode gives the bilinear stress of a normalised complex classical solution. Holding its profile fixed while changing the geometry generally breaks conservation.])

#sub("“完整”在本文里的含义","What is complete here")

#bi([引力与物质构成了一个封闭的、可计算的系统。每条模式都满足波动方程，所以应力差守恒。把未占据态的整份应力从源里拿掉，是本文的物理建模选择。它还去掉了依赖度量的真空极化，通常不能仅靠重定义 $Lambda$ 做到这一点。],[This gives a closed system. The difference stress is conserved because each mode solves the wave equation. Removing the entire reference stress is a modelling choice. It removes metric-dependent vacuum polarisation too, which a redefinition of $Lambda$ alone generally cannot do.])
#panel(warn:true)[#bi([在这个系统里，可以完整地解某些对称性下的二阶局部问题。另一个问题是量子涨落如何决定度量的概率分布。仅用平均应力的爱因斯坦方程没有给出这条规则。下文会把平均应力、条件分支和协方差三种读法分开。#refc(3)],[Within this system one can solve local second-order problems completely in specific symmetry classes. The probability law of a fluctuating metric is a separate question. An Einstein equation sourced by a mean stress supplies no such law. We distinguish the mean-stress, conditional-branch and covariance calculations.#refc(3)])]

#bi([本篇也没有引入半经典理论中全部高曲率耦合、耗散响应与引力场本身的量子涨落。#j(26) 说明其中哪些共同项在特定差值里有机会消掉。],[The full higher-curvature sector, dissipative kernels and intrinsic quantum fluctuations of gravity are outside this calculation. Section 26 identifies common contributions that can cancel from particular differences.])

#sub("归一化决定绝对量级","Normalisation fixes the absolute scale")

#bi([单位三球面的体积为 $2pi^2$。取空间模式 $W$ 的均方为 1。静态过去的频率为 $n/R$，单个正频解可写成 $W e^(-"i" n eta)/(2pi R sqrt(n))$。空间积分后的单粒子能量恰为 $n/R$。所以在 $u=1$ 处，$N$ 粒子给出的未补偿一阶 $h^2$ 源为],[The unit sphere has volume $2pi^2$. Give $W$ unit mean square. For past frequency $n/R$, one positive-frequency mode is $W e^(-"i" n eta)/(2pi R sqrt(n))$. Its integrated one-particle energy is $n/R$. The uncompensated first-order source of $h^2$ for $N$ particles at $u=1$ is therefore])
$ epsilon=frac(8pi G R^2,3) frac(N n,2pi^2 R^4)=2/3 zeta N n. $

#sec(4,II,"只让一个方向特殊，方程就能封闭","One distinguished direction closes the system")

#bi([把三球面看成群 $op("SU")(2)$。取左不变的一组正交余标架 $sigma_i$，使 $sum sigma_i^2=gamma$ 的截面曲率为 1。考虑轴对称的 Bianchi IX 度量。#refc(4)],[View $S^3$ as $op("SU")(2)$. Choose a left-invariant coframe $sigma_i$ so that $sum sigma_i^2=gamma$ has sectional curvature one. Consider the axisymmetric Bianchi IX metric.#refc(4)])
$ frac(dif s^2,R^2)=-dif T^2+u^2[e^(-b)(sigma_1^2+sigma_2^2)+e^(2b)sigma_3^2]. $

#bi([三个方向上的倍率相乘为 1。于是 $u$ 确实量体积，$b$ 单独描述形状。利用对偶标架的对易式 $[e_i,e_j]=2epsilon_(i j k)e_k$ 可得空间曲率与剪切平方。],[The three shape factors have unit product. Thus $u$ measures volume while $b$ measures shape. The dual-frame brackets $[e_i,e_j]=2epsilon_(i j k)e_k$ give the intrinsic curvature and shear norm])
$ cal(K)(b)=frac(R^2 u^2,6) cal(R)_3=frac(4e^b-e^(4b),3)=1-2b^2+O(b^3), quad
 R^2 norm(sigma_"shear")^2=3/2 dot(b)^2. $

#bi([首阶形变在这个标架中正比于 $op("diag")(-1,-1,2)$。它迹为零、散度为零，在圆球谐波中恰属 $ell=2$ 的张量模。上篇的三粒子算例中，仅此阶就在几何晚期主项里占约 92.47%。这给了选它的理由。#refc(5)],[At linear order the deformation is proportional to $op("diag")(-1,-1,2)$ in this frame. It is trace free and transverse and belongs to tensor degree $ell=2$ on the round sphere. That entire degree supplied about 92.47% of the previous three-particle geometric tail, motivating the choice.#refc(5)])

#sub("为什么空间中有波，密度却能处处相同","How nonconstant waves give homogeneous stress")

#bi([取偶数 $k>=2$，记 $K=k(k+2)$ 和 $n=sqrt(K+mu^2)$。标量谐波是自旋 $k/2$ 表示的矩阵元。均匀占据全部左指标，同一列的矩阵元模方之和由幺正性固定。对右指标 $m_3$，逆度量把角拉普拉斯本征值改成],[Choose even $k>=2$, $K=k(k+2)$ and $n=sqrt(K+mu^2)$. The scalar harmonics are spin-$k/2$ matrix elements. Populate the left indices equally. Unitarity fixes the sum of squared moduli in each column. For right index $m_3$, the inverse metric changes the angular eigenvalue to])
$ lambda_(m_3)=(K-4m_3^2)e^b+4m_3^2 e^(-2b). $

#bi([这从三个角动量平方之和为 $K/4$ 直接得到。选右指标为零的列，$lambda=K e^b$。与之比较的态均匀占据所有列，始终有 $b=0$，$lambda=K$。动量为零，均匀辐射与法向共动。],[This follows from the angular Casimir $K/4$. Select the column $m_3=0$, so $lambda=K e^b$. In the reference case populate all columns equally, giving $b=0$ and $lambda=K$ throughout. Momentum vanishes and homogeneous radiation moves with the normals.])

#sub("曲率因子可以手算","A short check of the curvature factor")

#bi([在实际正交标架中，令三个循环对易系数为 $a_i$，暂时约掉 $R u$。将 Koszul 公式代入 Ricci 收缩，可得],[In the rescaled orthonormal frame, denote the three cyclic bracket coefficients by $a_i$, removing the common length $R u$. The Koszul formula followed by Ricci contraction gives])
$ (R u)^2 op("Ric")_(i i) = 1/2[a_i^2-(a_j-a_k)^2], quad (a_1,a_2,a_3)=(2e^(-b),2e^(-b),2e^(2b)). $

#bi([三项相加得到 $8e^b-2e^(4b)$。最大值在圆球 $b=0$。它的一阶导数在那里消失，因而微小的形变只能从二阶开始改变平均空间曲率。],[Summing gives $8e^b-2e^(4b)$, maximal at the round sphere $b=0$. Its derivative vanishes there, so a small shape deformation first changes the mean scalar curvature at second order.])

#sec(5,II,"先解静态约束，再让它膨胀","Start with the static constraints")

#bi([场的复振幅记作 $y$，取 $u^3 op("Im")(y^∗ dot(y))=-n$。把辐射常数记为 $cal(R)$，即 $8pi G R^2 rho_r=3cal(R)/(2u^4)$。定义场的无量纲密度与平均主压强],[Let $y$ be the complex mode amplitude with $u^3 op("Im")(y^∗ dot(y))=-n$. Write $8pi G R^2 rho_r=3cal(R)/(2u^4)$ for radiation. Define dimensionless field density and mean principal pressure])
$ D=frac(abs(dot(y))^2+(mu^2+lambda/u^2) abs(y)^2,2 n^2), quad
 J=frac(abs(dot(y))^2-(mu^2+lambda/(3u^2)) abs(y)^2,2 n^2). $

#bi([下标 $b$ 表示求偏导。从哈密顿约束、加速度方程、无迹空间方程和场方程，得到一组没有截断的常微分方程。#refc(6)],[Subscript $b$ denotes a derivative. The Hamiltonian constraint, acceleration equation, trace-free spatial equation and field equation give this untruncated system.#refc(6)])
#panel[$ h^2 &= 1/2 + cal(R)/(2u^4)+epsilon D+dot(b)^2/4-cal(K)/u^2, \
 frac(dot.double(u),u) &= 1/2-cal(R)/(2u^4)-epsilon/2(D+3J)-dot(b)^2/2, \
 dot.double(b)+3 h dot(b) &= frac(2cal(K)_b,u^2)-epsilon frac(lambda_b abs(y)^2,n^2 u^2), \
 dot.double(y)+3h dot(y) &+ (mu^2+lambda/u^2)y=0. $]

#bi([场与形状交换能量，$dot(D)+3h(D+J)=lambda_b dot(b)abs(y)^2/(2n^2 u^2)$。代回可验证第一式的传播。参考支上取 $lambda_b=0$。],[Field and shape exchange energy according to $dot(D)+3h(D+J)=lambda_b dot(b)abs(y)^2/(2n^2 u^2)$. Substitution propagates the constraint. Use $lambda_b=0$ on the reference branch.])

#sub("遥远过去的平稳解","Stationary data in the distant past")

#bi([设 $omega_s^2=mu^2+lambda_s/u_s^2$，此时 $abs(y_s)^2=n/(u_s^3 omega_s)$。令膨胀、加速度、形变速度及其导数都为零，消去辐射量。],[Set $omega_s^2=mu^2+lambda_s/u_s^2$ and $abs(y_s)^2=n/(u_s^3 omega_s)$. Set expansion, acceleration, shape velocity and its derivative to zero and eliminate the radiation constant.])
$ frac(cal(K)_s,u_s^2)=1+frac(epsilon mu^2,2n u_s^3 omega_s), quad
2cal(K)_(b,s)=frac(epsilon lambda_(b,s),n u_s^3 omega_s), $
$ cal(R)=u_s^4[1-epsilon(D_s+3J_s)]=1-2epsilon+O(epsilon^2). $

#bi([如果直接把 $cal(R)$ 固定成 1，又坚持原来的平衡条件，第一阶就会出错。数值解从这个新平衡点的增长方向离开。],[Fixing $cal(R)=1$ while retaining equilibrium would already fail at first order. Numerically we leave the corrected equilibrium along its growing direction.])

#bi([数值积分时，把前两式相加，消掉辐射，改用共形时间的迹方程。],[For integration add the first two equations to eliminate radiation and evolve the trace in conformal time.])
$ frac(u'',u)=u^2-cal(K)-frac(b'^2,4)+frac(epsilon u^2,2)(D-3J). $
#proof([记第一式左边减右边为 $C_H$。用迹方程、形变方程和场方程直接求导，得到 $C_H'+4cal(H) C_H=0$。所以可以把辐射量留到最后，单独核对约束。这个传播系数取决于我们用哪一个方程演化离开约束面的数值误差。],[Write $C_H$ for the left minus right side of the first equation. Differentiation using the trace, shape and field equations gives $C_H'+4cal(H) C_H=0$. We can thus reserve the radiation constant for a separate constraint check. The propagation coefficient depends on the evolution equation used off the constraint surface.])

#sec(6,II,"把一项额外的引力从两解之差里取出来","Isolating the extra gravitational response")

#bi([下文先固定上篇的质量 $mu=1$。两支都含有同样的均匀一阶能量。在固定 $u$ 处取轴向支减各向同性支。记 $c_b=K/(8n^2)$，$A=abs(u y)$。],[First keep the previous mass $mu=1$. Both branches have the same uniform first-order energy. Subtract the isotropic solution from the axial one at fixed $u$. Write $c_b=K/(8n^2)$ and $A=abs(u y)$.])
$ b=epsilon B+O(epsilon^2), quad Delta A=epsilon Z+O(epsilon^2), quad
 Delta cal(R)=4c_b^2 epsilon^2+O(epsilon^3). $

#bi([最后一项可以直接从静态约束读出。平衡半径的一阶移动 $-epsilon/(4n^2)$ 在两支相同。背景是双根，两支半径的二阶差在这一阶乘零。剩下的三项为],[The last term follows directly from the static constraint. Both radii shift by $-epsilon/(4n^2)$ at first order. At a double root the second-order radius difference multiplies zero. The remaining three terms are])
$ 0=frac(Delta cal(R),2epsilon^2)+frac(K B_s,2n^2)+2B_s^2+O(epsilon), quad B_s=-c_b. $

#sub("形状的变化又驱动场","A shape change drives the field")

#bi([由归一化消去相位，$A''+(u^2+lambda-u''/u)A=n^2/A^3$。背景上 $u''/u=u^2-1$，故 $A_0=1$。两支均匀的一阶膨胀相消，差方程成为],[Eliminating the phase gives $A''+(u^2+lambda-u''/u)A=n^2/A^3$. Since $u''/u=u^2-1$ on the background, $A_0=1$. The common first-order expansion drops out of the difference, leaving])
$ B''+2cal(H) B'+8B=-frac(K,n^2u^2), quad Z''+4n^2 Z=-K B, $
$ (B,Z)_"past"=(-c_b,2c_b^2), quad (B',Z')_"past"=(0,0). $

#bi([将结果代回第一条爱因斯坦方程。定义 $F_2=lim_(epsilon -> 0) F/epsilon^2$，同样定义 $P_2$。],[Substitute back into the first Einstein equation. Define $F_2=lim_(epsilon -> 0) F/epsilon^2$ and likewise $P_2$.])
#panel[$ F_2=frac(2B^2+B'^2/4,u^2)+frac(2c_b^2,u^4)
 +frac(-2cal(H) Z'+2(cal(H)^2+u^2-1)Z+K B,2n^2 u^4). $]

#bi([第一项来自几何，第二项来自改变静态初值，第三项来自场的反应。令 $u=1$，它们按 $2+2-4=0$ 相消，单位是 $c_b^2$。],[The first term is geometric, the second is the change in static data and the last is field response. At $u=1$ they cancel as $2+2-4=0$ in units of $c_b^2$.])

#sub("压强的独立表达式","The independent pressure expression")

#bi([从加速度方程也能直接读出形状、辐射和场的三项。换入同一对 $B,Z$，有],[Acceleration gives another expression in terms of shape, radiation and field. With the same $B,Z$ it is])
$ P_2=frac(B'^2/4-2B^2/3,u^2)+frac(2c_b^2,3u^4)
+frac(Lambda_1-2(u^2+K/3) Z-K B/3,2n^2u^4), $
$ Lambda_1=2(cal(H)^2-n^2)Z-2cal(H) Z'. $

#bi([这里 $Lambda_1$ 只是动能变化的缩写。对上一框求导并代入两个受迫波方程，恰得 $dif F_2/dif ln u=-3(F_2+P_2)$。场与几何之间的交换项抵消。],[Here $Lambda_1$ abbreviates a kinetic variation. Differentiate the boxed formula and use both forced equations. One recovers $dif F_2/dif ln u=-3(F_2+P_2)$ as the field and geometric exchanges cancel.])

#sec(7,II,"把二阶近似交给非线性解检验","Check the expansion against nonlinear solutions")

#bi([取 $k=2$。直接积分 #j(5)，用两条轨道各自达到 $u=2$ 时的结果相减，最后才除以 $epsilon^2$。第三列采用加速度方程独立计算。],[Take $k=2$. Integrate #j(5) directly and subtract when each trajectory reaches $u=2$. Divide by $epsilon^2$ only at the end. The third column is evaluated independently from the acceleration equation.])
#tbl((1fr,1.5fr,1.5fr,1.25fr),
[$epsilon$],[$10^3 F/epsilon^2$],[$10^5 P/epsilon^2$],[#bi("密度相对差","Density error")],
[0.0400],[1.789241],[−1.27552],[1.139%],
[0.0200],[1.779097],[−1.50791],[0.566%],
[0.0100],[1.774077],[−1.62193],[0.282%],
[0.0050],[1.771579],[−1.67841],[0.141%],
[#bi("二阶预测","Quadratic")],[1.769091],[−1.73453],[—])

#bi([把耦合减半，除去平方以后的差也近似减半，这是三阶误差的特征。这个例子在 $u=2$ 给出 $w_2=-0.00980$，十分接近零。到 $u=4$ 已变成 $+0.10052$，到 $u=8$ 又变成 $-0.05883$。],[Halving the coupling approximately halves the discrepancy after division by its square, as expected for a cubic remainder. Here $w_2=-0.00980$ at $u=2$, strikingly close to zero. It becomes $+0.10052$ at $u=4$ and $-0.05883$ at $u=8$.])

#sub("反过来，先把完整方程推到晚期","Reverse the order and take the late limit first")

#bi([直接跟踪场的两支衰减解，避免从两份接近 $1/2$ 的膨胀率平方中提取极小差值。#j(28) 推出 $F/epsilon^2=C_2/u^2+C_3/u^3+o(u^(-3))$。],[Track the two field falloffs directly to avoid subtracting nearly equal squared expansion rates close to $1/2$. Section 28 derives $F/epsilon^2=C_2/u^2+C_3/u^3+o(u^(-3))$.])
#tbl((1.2fr,1.25fr,1.25fr),[$epsilon$],[$10^4 C_2$],[$10^4 C_3$],
[0.400],[8.35708],[0.35405],[0.040],[7.97806],[1.1683],[0.001],[7.93559],[1.2421],
[#bi("二阶极限","Quadratic limit")],[7.93450],[1.24394])

#bi([按 $u^(-3)$ 衰减的次项系数为正。领先的 $u^(-2)$ 项也为正，且衰减更慢。这里已经有一个完整算例，能同时看到尘埃标度的次项与 $-1/3$ 的晚期极限。],[The inverse-cube term is positive. The leading term is also positive and decays more slowly. This full example exhibits both a subleading dust scaling and a late limit of $-1/3$.])

#sub("数值上最容易出错的地方","A numerical pitfall")

#bi([静态解本身永远不会自己离开平衡。对实振幅系统线性化，取唯一的正增长特征方向，令初始半径偏移 $10^(-7)$。沿每条轨道独立找到目标半径，用约束右边计算 $h^2$，同时用一阶导数直接构造左边。表中弱耦合计算的最大约束残差低于 $3 times 10^(-12)$。],[The exact stationary solution stays put. Linearise the real-amplitude system, take its one positive growing eigenvector and start with radius offset $10^(-7)$. Locate the target radius separately along each trajectory. Evaluate $h^2$ from the constraint and check it against the first derivative. The largest constraint residual in the weak-coupling runs is below $3 times 10^(-12)$.])
#proof([这里较大的 $epsilon$ 只用来检验非线性方程。若把它解释成仅仅两三个量子的引力，未必还在低能近似中。],[Large $epsilon$ is a stress test of the nonlinear equations. Interpreting it as the gravity of just two or three quanta need not be consistent with a low-energy approximation.])

#sec(8,II,"把叠加相位放回实验","A superposition with an adjustable phase")

#bi([取 $k=2$ 的九个实模式 $sqrt(3)D_(a i)$，$D$ 是自旋 1 的旋转矩阵。用 $|2_(a i)⟩$ 表示两粒子都在同一模式，其余为空。构造正交态],[Use nine real $k=2$ modes $sqrt(3)D_(a i)$ with $D$ the spin-one rotation matrix. Write $|2_(a i)⟩$ for two particles in the indicated mode, all others empty. Form the orthogonal states])
$ |Z⟩=frac(1,sqrt(3)) sum_a |2_(a 3)⟩, quad
 |T⟩=frac(1,sqrt(6)) sum_(a=1)^3 sum_(i=1)^2 |2_(a i)⟩, $
$ |±⟩=(|Z⟩±|T⟩)/sqrt(2), quad |Psi_theta⟩=(|+⟩+e^("i" theta)|-⟩)/sqrt(2). $

#bi([第二个和遍历三个 $a$ 和两个横向 $i$。每个数守恒二次算符至多移动一个粒子，故不同双占据项之间没有单体交叉项。测到轴向双占据的概率 $p_Z=(1+cos theta)/2$。轴向本征值的斜率是 8，横向本征值 $4(e^b+e^(-2b))$ 的斜率是 $-4$。把斜率除以 8，记为 $q$。],[The second sum runs over all three $a$ and both transverse $i$. A number-conserving bilinear moves at most one particle. Hence different doubly occupied terms have no one-body cross terms. The axial probability is $p_Z=(1+cos theta)/2$. The axial eigenvalue has slope 8 and the transverse one $4(e^b+e^(-2b))$ has slope $-4$. Call the slope divided by 8 the contrast $q$.])
$ overline(q)=(1+3cos theta)/4, quad op("Var")(q)=9/16 sin^2 theta. $
#chart("phase",w:93%)

#bi([一阶形状正比于平均斜率，二阶差值正比于它的平方。先解各分支再平均，则系数为 $overline(q^2)$。当 $cos theta=-1/3$，平均应力支精确各向同性，条件分支平均仍有 $1/2$ 倍的轴向响应。两种计算的辐射量各自按静态约束设置。],[The shape is linear in the mean slope and the quadratic contrast scales with its square. Averaging the separate branch solutions instead gives $overline(q^2)$. At $cos theta=-1/3$ the mean stress is exactly isotropic while branch averaging retains half the axial response. Radiation is set by the static constraints in each prescription.])
#proof([这检验的是一个可交换的占据量。条件平均另加了分支假设。仅凭叠加态本身不能决定引力采用哪一种规则。],[This test measures a commuting occupation contrast. Conditional averaging adds a branch assumption. A superposition alone cannot dictate which gravitational rule is realised.])

#sec(9,II,"用光子读出同一份方向差","Reading the same anisotropy with light")

#bi([沿光线令 $xi$ 是接收者正交标架里光线与第三轴的方向余弦。令 $delta=b_e-b_o$，$e,o$ 分别指发射、接收。两端的观察者与辐射共动。扣掉共同的体积红移，剩余的对数红移为],[Let $xi$ be the direction cosine with the third axis in the receiver's orthonormal frame. Write $delta=b_e-b_o$ for the shape difference between emission and observation. Both observers move with the fluid. After removing the volume redshift, the log residual is])
$ Z=ln frac((1+z)u_e,u_o)=1/2 ln[(1-xi^2)e^delta+xi^2 e^(-2delta)]. $

#bi([理由很简单。光子在左不变标架里的共形协动量 $p$ 满足旋转方程，$p dot p$ 和 $p_3$ 都守恒。共形能量的平方是 $e^b(p_1^2+p_2^2)+e^(-2b)p_3^2$。在接收端归一化成 1，立刻得到上式。],[The conformal covector $p$ in the left-invariant frame obeys a rotation equation preserving $p dot p$ and $p_3$. Conformal energy squared is $e^b(p_1^2+p_2^2)+e^(-2b)p_3^2$. Normalising it to one at reception gives the stated result.])

#sub("方向平均在二阶留下什么","What survives a sky average")
$ Z=1/2 (1-3xi^2) delta+9/4 xi^2(1-xi^2) delta^2+O(delta^3). $

#bi([按接收端的固体角均匀平均，$⟨xi^2⟩=1/3$，$⟨xi^4⟩=1/5$。首项平均为零，连同 $b$ 自己未知的二阶改正一起消失。],[For uniform observed solid angle $⟨xi^2⟩=1/3$ and $⟨xi^4⟩=1/5$. The first term averages to zero, including the unknown second variation of $b$.])
#panel[$ ⟨Z⟩=3/10 delta^2+O(delta^3)=3/2 op("Var")(Z)+O(delta^3). $]

#bi([还有一个精确核对。直接积分 $[a+(c-a)xi^2]^(-3/2)$，在 $0$ 到 $1$ 上的积分为 $1/(a sqrt(c))$。取 $a=e^delta,c=e^(-2delta)$，所以 $⟨e^(-3Z)⟩=1$。],[There is an exact check. Integrating $[a+(c-a)xi^2]^(-3/2)$ from zero to one gives $1/(a sqrt(c))$. Set $a=e^delta,c=e^(-2delta)$ to obtain $⟨e^(-3Z)⟩=1$.])

#bi([取 $k=2,mu=1$，$u_e=1.25,u_o=2$。轴向支有 $delta/epsilon -> -0.03779635$，故 $⟨Z⟩/epsilon^2 -> 0.00042857$。这是假设整个发射面同时发光的理想天空，不能直接拿来拟合星系红移。],[At $k=2,mu=1$ with $u_e=1.25,u_o=2$, the axial branch gives $delta/epsilon -> -0.03779635$, hence $⟨Z⟩/epsilon^2 -> 0.00042857$. This ideal sky has a simultaneous emission surface. A galaxy redshift survey would require an explicit source model.])
#proof([与上篇 §27F、§27M 的几何读数相接时，只须将那里的 $zeta T$ 换成 $b op("diag")(-1,-1,2)$。有限半径十字从边长变化读出首阶 $b$，已经足够预言这一阶的平均红移。欧氏张量代价在此充当量尺，动力学来自爱因斯坦方程。],[For the ruler in §§27F and 27M of the previous note replace $zeta T$ by $b op("diag")(-1,-1,2)$. The finite cross reads the first-order $b$ from length changes, sufficient for the quadratic mean redshift. Tensor prices supply the ruler, while Einstein's equations supply the dynamics.])

#sub("同一张天空，两种平均","Two prescriptions for the same sky")

#bi([在 #j(8) 的 $cos theta=-1/3$ 处，平均应力支的 $b$ 恒为零，额外方向红移也为零。若记录分支后才平均，二阶天空均值除以 $epsilon^2$ 是 $0.000214285$。这里比较的是固定体积半径端点的同一类实验。若改为固定实测红移或按光源数加权，需要重新计算。],[At $cos theta=-1/3$ in #j(8), the mean-stress branch has $b=0$ exactly and no extra directional redshift. If the branch is recorded first, the quadratic sky mean divided by $epsilon^2$ is $0.000214285$. This comparison fixes volume radii at the two endpoints. Fixing observed redshift or weighting by source count requires a new calculation.])
#sec("9A",II,"只给两把尺的读数，能把天空算回来吗？","Can two rulers predict the sky?")

#bi([上一页已知半径和形变。现在把它们藏起来。设对称轴方向已知，取垂直于轴的两个正交方向。从中心沿这两个方向各向正反两边走同一段固有长度 $rho$。得到四点，按环绕次序编号。用另一个长度重复一次。],[Now hide both the radius and the deformation. Suppose the symmetry axis is known. Choose two orthogonal directions perpendicular to it. From a common centre travel proper distance $rho$ both ways along each direction. Number the four endpoints cyclically. Repeat at another arm length.])

#sub("欧氏张量几何在这里做什么","The role of Euclidean tensor geometry")

#bi([第 1、3 点共享一比特，第 2、4 点另共享一个独立比特。把四点放进欧氏空间得到像 $x_i$。按 #out("https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf#page=2",[欧氏张量几何原稿定理 1.1])，这两个独立比特的联合价格是两条对角线像长之和。沿用 #out(old,[上篇 §6])，只许压缩距离，取所有放法中的最大值。],[Sites 1 and 3 share a bit, sites 2 and 4 a separate bit. For Euclidean images $x_i$, #out("https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf#page=2",[Theorem 1.1 of the Euclidean pricing preprint]) prices these independent bits by the sum of the two image diagonals. As in #out(old,[§6 of the previous note]), maximise this over placements that do not increase any distance.])
$ H_rho^↑ = max_(norm(x_i-x_j)<=d_(i j)) (norm(x_1-x_3)+norm(x_2-x_4)). $

#bi([这个最大化是给弯曲空间选定的一种读法。上篇已说明它会丢失欧氏谱价格的部分代数性质。这里两个十字各算一次，不要求两个最优放法彼此兼容。],[This maximum is a chosen readout on a curved space. Some algebraic properties of spectral prices are lost, as discussed previously. Optimise each cross separately. No common maximising placement is required.])

#sub("四个距离约束决定答案","Four side constraints determine the price")

#bi([记 $a=R u$，$r=rho/a$。旋转对称使四条边等长，写作 $a S(r,b)$。对角线长 $2rho$。任意欧氏四边形的对角线平方和等于四边平方和减去两对角线中点距离平方的四倍。故价格不超过 $2sqrt(2)a S$。],[Write $a=R u$ and $r=rho/a$. Symmetry makes the four sides equal to $a S(r,b)$. Each diagonal is $2rho$. In a Euclidean quadrilateral the sum of squared diagonals equals the sum of squared sides minus four times the squared distance between the diagonal midpoints. Thus the price is at most $2sqrt(2)a S$.])
#panel[$ H_rho^↑=2sqrt(2)a S(r,b) quad (  S(r,b)<sqrt(2)r ). $]

#bi([取边长 $a S$ 的欧氏正方形达到上界。对固定 $0<r<pi/2$，圆球的 $S(r,0)=2arcsin(sin r/sqrt(2))$ 满足严格不等式，因而小形变时结论仍成立。],[A Euclidean square of side $a S$ attains the bound. For each fixed $0<r<pi/2$ the round value $S(r,0)=2arcsin(sin r/sqrt(2))$ satisfies the strict inequality. Hence the same formula holds for small deformations.])
#proof([这里的算术很朴素。全部信息来自有限个距离。张量几何说明为何询问这两条线的联合代价，但单独把同一条边测四次，不会多出四份独立数据。],[All information here comes from finitely many distances. Tensor geometry specifies the joint cost being queried. Four measurements of symmetry-related sides do not yield four independent numbers.])

#sub("先试着分开两条线","What if we optimise the wires separately?")

#bi([若一次只放一条线，沿到一个端点的距离函数就能取到 $2rho$，因为三角不等式保证它不放大任何距离。两条线分开测总是 $4rho$，其中没有任何关于 $a,b$ 的信息。把它们放在同一组欧氏像中，剩下的可测量差才是],[A single wire attains $2rho$ by mapping every site to its distance from one endpoint. The triangle inequality makes this a contraction. Separate optima always sum to $4rho$ and convey no information about $a,b$. A common placement produces the measurable gap])
$ 4rho-H_rho^↑=4rho (1-frac(S(r,b),sqrt(2)r)). $

#bi([这一差别是引入四点约束的理由。用两个单独的两点价格无从完成后面的反演。],[The four-point constraint matters. Two separate pair prices would be insufficient for the inversion.])

#sec("9B",II,"一个四元数给出边长","The side length from a quaternion")

#bi([以单位四元数表示三球面。令 $i_1,i_2,i_3$ 为三个虚单位，$i_1 i_2=i_3$。沿第一、第二主轴的测地线是单参数子群。在 #j(4) 的度量中，两相邻端点为 $exp(alpha i_1)$ 与 $exp(alpha i_2)$，其中 $alpha=r e^(b/2)$。左移第一个点到单位元，目标变为],[Use unit quaternions for the three-sphere. Write $i_1,i_2,i_3$ for the imaginary units, $i_1 i_2=i_3$. Geodesics along the first two principal axes are one-parameter subgroups. In #j(4) the adjacent endpoints are $exp(alpha i_1)$ and $exp(alpha i_2)$ with $alpha=r e^(b/2)$. Translate the first to the identity. The target becomes])
$ Q=cos^2 alpha+sin alpha cos alpha (i_2-i_1)-sin^2 alpha i_3. $

#bi([令 $M=op("diag")(e^(-b),e^(-b),e^(2b))$，$lambda=e^(-3b)-1$。一条参数从 0 到 1 的测地线可写作],[Set $M=op("diag")(e^(-b),e^(-b),e^(2b))$ and $lambda=e^(-3b)-1$. A geodesic over parameter time 0 to 1 can be written as])
$ g(t)=exp[t(p_1 i_1+p_2 i_2+q i_3)] exp(t lambda q i_3). $

#bi([验证方法是令 $v=g^(-1)g'$。它的第三分量为 $(1+lambda)q$，水平速度以角速率 $-2lambda q$ 转动，故 $(M v)'=2(M v)times v$。也可对照 #out("https://arxiv.org/pdf/1504.05472#page=4",[Podobryaev 与 Sachkov 式 (4)]) 的四元数提升。],[Indeed $v=g^(-1)g'$ has third component $(1+lambda)q$ and transverse rotation rate $-2lambda q$. Hence $(M v)'=2(M v)times v$. Compare the quaternion lift in #out("https://arxiv.org/pdf/1504.05472#page=4",[Podobryaev and Sachkov, Eq. (4)]).])

#sub("只需求一个标量根","Only one scalar root is needed")

#bi([把目标的实部和第三虚部分量写成一个复数，右乘第二因子的逆。记 $l^2=p_1^2+p_2^2+q^2$，有],[Combine the scalar and third imaginary components into one complex number and cancel the right factor. With $l^2=p_1^2+p_2^2+q^2$,])
$ D=(cos^2 alpha-"i"sin^2 alpha) exp(-"i"lambda q), quad
 l=arccos(op("Re") D), quad q=frac(l,sin l)op("Im") D. $
#panel[$ S(r,b)^2=e^(-b)(l^2+lambda q^2). $]

#bi([最后一式就是初始速度的模方。水平分量由另外两个坐标恢复。在圆球处 $D$ 与 $q$ 无关，求根方程左减右对 $q$ 的导数为 1，附近有唯一光滑分支。],[The last expression is the squared initial speed. The other two coordinates recover the horizontal components. At the round metric $D$ is independent of $q$, and the derivative of the scalar residual in $q$ is one. The nearby branch is unique and smooth.])
#proof([切点以前才是短程距离。按 #out("https://arxiv.org/pdf/1710.02945#page=3",[Podobryaev 定理 2])，重标时间的切时不小于 $pi/(1+max(lambda,0))$。当 $lambda>0$ 时，对称轴上取到该值。程序检查 $l$ 和对角线对应的 $2alpha$ 都小于此界。],[Distance requires a minimiser. By #out("https://arxiv.org/pdf/1710.02945#page=3",[Podobryaev, Theorem 2]), the rescaled cut time is at least $pi/(1+max(lambda,0))$, attained on the axis for $lambda>0$. The code checks both $l$ and the diagonal time $2alpha$ against this bound.])

#sub("在圆球处直接求导","Differentiating at the round sphere")

#bi([以后用下标 0 表示 $b=0$，记 $s=S(r,0)$。$D$ 的第二因子在这里等于 1，导数中 $q_b$ 的系数为零。因而 $lambda_b=-3$ 给出],[Let subscript 0 denote $b=0$ and write $s=S(r,0)$. The second factor of $D$ is then one. The coefficient of $q_b$ vanishes and $lambda_b=-3$ gives])
$ q_0=-frac(s sin^2 r,sin s), quad l_b|_0 =r s'/2+3q_0^2/s, $
$ partial_b(S^2)|_0=-s^2+2s(r s'/2+3q_0^2/s)-3q_0^2. $

#bi([这里 $s'=dif s/dif r$。用 $sin^2 s=sin^2 r(1+cos^2 r)$ 化简后，正好给出上一研究随笔里有限臂长的响应。],[Here $s'=dif s/dif r$. Using $sin^2 s=sin^2 r(1+cos^2 r)$ recovers the finite-arm response of the previous study.])

#sec("9C",II,"两把不同长度的尺为什么够用","Why any two distinct lengths suffice locally")
#panel[#bi([*局部命题。* 在已知轴向的度量族 #j(4) 中，给定任意两支固定臂长 $0<rho_1<rho_2<pi a_0/2$。两个价格在 $(a,b)=(a_0,0)$ 附近光滑且唯一地决定 $(a,b)$。],[*Local statement.* In the family #j(4) with known axis, fix any $0<rho_1<rho_2<pi a_0/2$. The two prices determine $(a,b)$ uniquely and smoothly in a neighbourhood of $(a_0,0)$.])]

#bi([*证明。* 记 $s=S(r,0)$，$c=cos r$，$g=1-r s'/s$。固定臂长而改变 $a$，有 $partial_(ln a)ln H=g$。在 #j("9B") 中 $q_0=-s sin^2 r/sin s$。对边长求导，$partial_b S=(r s'-s+3q_0^2/s)/2$。故每把尺的对数读数的导数行为],[*Proof.* Write $s=S(r,0)$, $c=cos r$, $g=1-r s'/s$. At fixed arm length $partial_(ln a)ln H=g$. Section 9B gives $q_0=-s sin^2 r/sin s$. Differentiating the length yields $partial_b S=(r s'-s+3q_0^2/s)/2$. Thus each log price has derivative row])
$ partial_((ln a,b))ln H_rho^↑=g(1,4B), quad
 B=1/8 (frac(3sin^2 r,(1+c^2)g)-1). $

#bi([这里的 $B$ 是上篇的十字响应 $B_2$。因 $s$ 严格凹且 $s(0)=0$，有 $g>0$。只需证明 $B$ 严格递减。令 $tau=s/2$，$r(tau)=arcsin(sqrt(2)sin tau)$，则 $r'(tau)=sqrt(2)/sqrt(1-tan^2 tau)$。],[Here $B$ is the cross response $B_2$ of the earlier note. Strict concavity of $s$ and $s(0)=0$ imply $g>0$. It suffices to show that $B$ decreases strictly. Set $tau=s/2$ so that $r(tau)=arcsin(sqrt(2)sin tau)$ and $r'(tau)=sqrt(2)/sqrt(1-tan^2 tau)$.])

#bi([写 $t=tan tau$，$w=tan(x tau)$。有 $t^2=sin^2 r/(1+c^2)$。用 $r(tau)=tau integral_0^1 r'(x tau)dif x$ 得到],[Set $t=tan tau$ and $w=tan(x tau)$. We have $t^2=sin^2 r/(1+c^2)$. Inserting $r(tau)=tau integral_0^1 r'(x tau)dif x$ gives])
#small[$ frac(g,t^2)=integral_0^1 frac(1-sqrt((1-t^2)/(1-w^2)),t^2)dif x
=integral_0^1 frac(1-(w/t)^2,sqrt(1-w^2)(sqrt(1-w^2)+sqrt(1-t^2)))dif x. $]

#bi([当 $0<x<1$，$w/t$ 随 $tau$ 严格减小，因为 $2y/sin(2y)$ 在 $0<y<pi/4$ 递增。被积式分子变大、分母变小，故 $g/t^2$ 严格增加，$B$ 严格减小。于是],[For $0<x<1$, $w/t$ decreases strictly with $tau$ because $2y/sin(2y)$ increases on $0<y<pi/4$. The numerator increases and the denominator decreases. Thus $g/t^2$ increases strictly and $B$ decreases strictly. Hence])
$ det J=4g_1 g_2 (B_2-B_1)<0. $

#bi([此处下标编号两把尺。逆函数定理完成证明。只有一把尺时，$g>0$ 意味着总能局部调整 $a$ 抵消 $b$ 的变化。],[Subscripts now label the two arms. Apply the inverse function theorem. With a single price, $g>0$ means a small change in $b$ can always be offset locally by changing $a$.])
#proof([短臂展开为 $g=r^2/6+O(r^4)$，$B=1-3r^2/10+O(r^4)$。若两臂按固定比例同时缩短，行列式按臂长六次方消失。可逆并不保证好测。],[For small arms $g=r^2/6+O(r^4)$ and $B=1-3r^2/10+O(r^4)$. Shrinking both at fixed ratio makes the determinant vanish to sixth order. Invertibility does not imply good conditioning.])

#sub("误差放大多少","Sensitivity to finite precision")

#bi([若每笔对数价格的绝对误差不超过 $sigma$，把两行分别除以 $g_i$ 后作差，圆球处形变的最坏线性误差为 $sigma G_b$，其中],[Let each log price have absolute error at most $sigma$. Divide each row by $g_i$ and subtract. At the round metric the worst linear error in shape is $sigma G_b$ with])
$ G_b=frac(1/g_1+1/g_2,4(B_1-B_2)) tilde frac(5(r_1^(-2)+r_2^(-2)),r_2^2-r_1^2). $

#bi([两个误差符号相反时取到线性界。右式取固定臂长比的短臂极限。球半径增加一倍时，固定短尺的放大率约变成 16 倍。],[Opposite signs attain this linear bound. The asymptote assumes a fixed ratio of shrinking arms. Doubling the sphere radius at fixed short proper lengths multiplies this gain by about 16.])

#sec("9D",II,"从四个数算出一束光的红移","A redshift from four numbers")

#bi([用轴向解，$k=2,mu=1,epsilon=0.04$。在发射和接收时各给两笔价格。表中以 $R$ 为长度单位，前两列是输入，后两列是反算。臂长是已标定的 $0.8R$ 和 $1.45R$。],[Take the axial solution at $k=2,mu=1,epsilon=0.04$. Measure the two prices at emission and again at reception. In units of $R$ the first two columns give inputs and the last two the inversion. The calibrated arms are $0.8R$ and $1.45R$.])
#tbl((1.2fr,1.2fr,1fr,1.3fr),[$H_1/R$],[$H_2/R$],[$a/R$],[$b$],
[3.079948225],[4.973362719],[1.2500],[−0.0031574533],
[3.155565933],[5.518394256],[2.0000],[−0.0016298024])

#bi([程序先用四元数测地线方程独立射线，得到边长和价格。再只用两臂和两价，在每个时刻分别反解 #j("9B")。把恢复的四个参数代回 #j(9)，沿轴与横向的 $1+z$ 分别约为 1.6024461 和 1.5987783。],[Forward data come from independently shooting the quaternion geodesic equations. Invert #j("9B") at each epoch using only lengths and prices. Inserting the four recovered parameters in #j(9) gives $1+z$ of about 1.6024461 along the axis and 1.5987783 transversely.])
#chart("rulers",w:92%)
#caption(bi([左图只示意连线。右图为圆球处任一对数价格误差不超过 1 单位时，线性反算的最大形变误差，即逆矩阵第二行的绝对值和。],[Left, connectivity only. Right, the sum of absolute values in the second row of the inverse Jacobian, the worst linearised shape error per unit bound on each log price at the round metric.]))

#bi([用未舍入的数据，分别取 $epsilon=0.04,0.02,0.01,0.005$，每组 17 个方向。独立积分光子的共形能量和动量，$1+z$ 的最大绝对差为 $5.6 times 10^(-12)$。在 $epsilon=0.04$ 给两笔对数价格各加 $±10^(-6)$，遍历四个角点。发射、接收时 $b$ 的最大实测偏差分别为 $1.29 times 10^(-5)$ 和 $1.00 times 10^(-4)$。],[Using unrounded data we test $epsilon=0.04,0.02,0.01,0.005$ with 17 directions each. Independent integration of photon momenta and conformal energy agrees in $1+z$ to a maximum absolute difference of $5.6 times 10^(-12)$. At $epsilon=0.04$, perturb both log prices by $±10^(-6)$. Across the four corners the largest errors in $b$ are $1.29 times 10^(-5)$ and $1.00 times 10^(-4)$ at emission and reception.])
#proof([这个反算利用了已知对称性、已校准的长度与同时切片。它不能从普通星系目录直接实施。十字只提供几何观测，无法单靠读数确定引力的源。],[The inversion assumes known symmetry, calibrated rods and simultaneous slices. An ordinary galaxy catalogue does not supply them. These geometric observations alone cannot identify the source of gravity.])

#bi([复算光路可用共形动量 $p$，置 $v=M^(-1)p$ 和 $E^2=p dot v$。以共形时间积分 $p'=2p times v/E$ 及 $E'=p dot (M^(-1))' p/(2E)$。从接收端 $E=1$ 反向传播，再乘真实的 $a_o/a_e$。这里的 $M$ 是 #j("9B") 的矩阵。],[To reproduce the photon check put $v=M^(-1)p$ and $E^2=p dot v$ for the conformal momentum $p$. Integrate $p'=2p times v/E$ and $E'=p dot (M^(-1))' p/(2E)$ backwards in conformal time from $E=1$ at reception, then multiply by the actual $a_o/a_e$. Here $M$ is the matrix in #j("9B").])

#sec(10,III,"回到原来的三粒子，先说明平均什么","What is averaged for the original three particles?")

#bi([上一部分特意选了能封闭的真实占据态。现在恢复上篇的统计问题。取 $mu=1$，$n=k+1$，模式空间有 $n^2$ 维。过去只保留同一能级内的数守恒矩阵 $hat(M)_(I J)=a_I^dagger a_J$。上篇 §§20–22 已给出它的角权重。],[The previous part used an actual occupation state in a closed symmetry sector. Now restore the previous statistical question. At $mu=1$ let $n=k+1$. The shell has dimension $n^2$. In the static past retain only the number-conserving matrix $hat(M)_(I J)=a_I^dagger a_J$ within that shell. Its angular weights are given in §§20–22 of the previous note.])

#sub("一个明确的二阶处方","A specified second-order prescription")

#bi([用实坐标 $M_A$ 表示厄米矩阵，先当作普通源的系数。对给定矩阵，让场在它自己的一阶几何中传播，辐射也随之运动。提取固定半径的二阶体积响应 $sum_(A B) Q_(A B) M_A M_B$。下文的“连通”就是做一次替换],[Use real coordinates $M_A$ for a Hermitian matrix. First treat these as commuting source coefficients. Propagate the field on the resulting first-order geometry, with radiation responding too. Extract the quadratic volume response $sum_(A B) Q_(A B) M_A M_B$ at fixed radius. The connected calculation makes the replacement])
$ M_A M_B mapsto 1/2 ⟨delta hat(M)_A delta hat(M)_B+delta hat(M)_B delta hat(M)_A⟩. $

#bi([它等价于用同一协方差的实随机系数求二次型的平均。系数不必对应正的密度矩阵。这一步给出线性应力涨落的特定二阶延拓。完整的量子噪声、响应核和算符排序需要另行指定。#refc(3)],[Equivalently, average a quadratic form over real random coefficients of the same covariance. Individual samples need not be positive density matrices. This extends a linear stress fluctuation to second order in a particular way. A quantum theory would also have to specify the full noise and response kernels and operator ordering.#refc(3)])

#sub("为什么这一步可按角模式分开","Why the angular channels separate")

#bi([只取 $ell>=2$。均匀模另算，空间等距变换对应的总角动量模不在这项投影内。圆球的等距对称使不同不可约角表示之间的体积二次型为零。每个表示内换一组正交基不改结果。由此只需逐条求响应，再乘相应方差。#refc(7)],[Take $ell>=2$. Treat the uniform mode separately and exclude the total angular momentum associated with spatial isometries. Round-sphere symmetry kills cross terms between inequivalent irreducible angular representations in a volume scalar. The result is invariant under orthogonal changes of basis within each representation. Solve each response and weight it by the variance.#refc(7)])
#panel(warn:true)[#bi([这个选模只在静态过去做一次。它不包含不同能级的跃迁和成对产生湮灭，也没有把上篇的真空高频尾巴当作有限物质密度。],[The projection is imposed once in the static past. It excludes unequal-energy transitions and pair terms. The high-frequency vacuum tail from the previous note is not used as a finite matter density.])]

#sub("和前面的分支平均有什么关系","Relation to the conditional calculation")

#bi([若只保留 #j(8) 的一个可交换量 $q$，这里的规则恰好提取 $Q op("Var")(q)$。它是条件分支平均与平均源解之差的二阶系数。量子数矩阵一般不能同时对角化，所以不能把这个等价性沿用到所有模式。],[For just the commuting variable $q$ in #j(8), this prescription extracts exactly $Q op("Var")(q)$. That is the quadratic difference between conditional branch averaging and the mean-source solution. General number matrices need not commute, so the equivalence need not extend to all modes.])

#bi([这一点也限制了“能量”的解释。$Q$ 可以有负方向。正定的协方差与它收缩后仍可能给负数。负的修正量没有要求任一物理分支含有负占据数。],[There is a corresponding limitation on the word energy. The form $Q$ can have negative directions. Contracting it with a positive covariance can still give a negative correction, with no negative occupation in either physical branch.])

#sec(11,III,"固定原来的叠加，保留全部 3,070 组角模式","Keep all 3,070 angular channels of the test")

#bi([令 $Z_a,Z_b$ 是以两点为轴的归一化驻波，中心夹角 $chi=512pi/1025$。它们在 $k=1024$ 上正交。取 $N=3$，设 $|N_a⟩$ 表示所有粒子都占据第一支。],[Let $Z_a,Z_b$ be normalised zonal waves at two centres separated by $chi=512pi/1025$. They are orthogonal at $k=1024$. With $N=3$ let $|N_a⟩$ put every particle in the first mode.])
$ |Psi⟩=sqrt(1-p)|N_a⟩+e^("i" θ)sqrt(p)|N_b⟩, quad b_0=2N p(1-p). $

#bi([两个数守恒双线性算符最多把两个粒子从一支移到另一支，因而这次的前两矩读不到 $θ$。这和 #j(8) 的两粒子实验不同。记 $x=n^2$，$q_ell=sin((ell+1)chi)/((ell+1)sin chi)$。表内权重已经除以 $N x$。],[Two number-conserving bilinears can transfer at most two particles between branches. The first two moments are blind to $θ$, unlike the two-particle test in #j(8). Define $x=n^2$ and $q_ell=sin((ell+1)chi)/((ell+1)sin chi)$. All weights below are divided by $N x$.])
#tbl((.88fr,1.35fr,2.4fr),[#bi("类型","Sector")],[#bi("角阶数","Degrees")],[#bi("连通权重","Connected weight")],
[#bi("标量","Scalar")],[$ell=2,4,…,2k$],[$(ell+b_0(1-q_ell))/x$],
[#bi("向量","Vector")],[$ell=2a-1$],[ $2a(1-a^2/x)$ ],
[#bi("张量","Tensor")],[$ell=2a$],[$frac(2a(a+1)(x-a^2)(x-(a+1)^2),(2a+1)x)$])

#bi([向量行 $2<=a<=k$，张量行 $1<=a<=k-1$。共 $1024+1023+1023$ 组，已将同一阶的简并和两种手征计入权重。用上篇的几何项单独解 $E_g(1)+P_g(1)=0$，得到],[Use $2<=a<=k$ for vectors and $1<=a<=k-1$ for tensors. This gives $1024+1023+1023$ groups including degeneracy and both helicities in the weights. Solving $E_g(1)+P_g(1)=0$ for the geometric part alone as before gives])
$ b_0=0.1554703345810377…, quad p=0.02662036633…. $

#bi([以下固定这组数，不再按总压强调节。把投影后的均值平方加回时，仅标量权重变为 $(ell+N)/x$。这个操作仍未包括一阶均匀能量和它的二阶自身响应。],[Freeze these values without retuning the total pressure. Restoring the projected mean square changes only the scalar weight to $(ell+N)/x$. This still omits the homogeneous first-order energy and its own second-order response.])
#mathhint[#bi([下文逐条列出 $(E,P)$，再用表内权重相加为 $(e,p_e)$。它们对应 #j(2) 的 $(F,P)$ 乘 $6/(zeta^2 N x)$，只取非均匀扰动的二阶部分。],[We give line values $(E,P)$ below, then form $(e,p_e)$ with the table weights. These are the nonuniform quadratic parts of $(F,P)$ in #j(2) multiplied by $6/(zeta^2 N x)$.])]

#sub("为什么标量多出一项","Origin of the extra scalar variance")

#bi([同一凝聚分支内的跃迁权重为 $N ell$。两条分支的标量均值向量模长都是 $N$，由三球面加法公式，内积是 $N^2 q_ell$。均值之差的模方乘 $p(1-p)$，再除以 $N x$，正好补出表内第二项。轴对称标量波的向量、张量均值为零。],[Transitions within a condensate have weight $N ell$. The scalar means each have norm $N$ and their inner product is $N^2 q_ell$ by the three-sphere addition theorem. The squared difference times $p(1-p)$ divided by $N x$ gives the extra term. Zonal scalar waves have zero vector and tensor means.])

#bi([作为对照，后面的一粒子表直接置 $b_0=0$，不另作拟合。若需核对向量与张量重叠的求和，见 #out(old,[上篇 §§15–16、20])。],[For one-particle controls we simply set $b_0=0$ without a new fit. The transverse overlap sums are derived in #out(old,[§§15–16 and 20 of the previous note]).])

#sec(12,III,"第一轮，求波激起的度量和辐射","First pass through gravity and radiation")

#bi([设 $L=ell(ell+2)$，$d=L-3$，$alpha=u^(-2)$。用均方归一的标量 $W$、横向向量 $V_i$ 和横向无迹张量 $T_(i j)$。空间度量除以 $(R u)^2$ 后，首阶改变量为 $zeta(-2psi W gamma_(i j)+h_T T_(i j))$，钟速为 $1+zeta phi W$。标量移位为零。],[Let $L=ell(ell+2)$, $d=L-3$ and $alpha=u^(-2)$. Use unit mean-square scalar $W$, transverse vector $V_i$ and transverse traceless tensor $T_(i j)$. The spatial metric divided by $(R u)^2$ has first variation $zeta(-2psi W gamma_(i j)+h_T T_(i j))$. The lapse is $1+zeta phi W$ with zero scalar shift.])

#bi([写辐射密度对比度为 $4zeta f W/3$，速度为 $zeta v nabla W$。定义],[Write the radiation contrast as $4zeta f W/3$ and its velocity as $zeta v nabla W$. Define])
$ D_0=n-L/(4n), quad Q_0=2n-1/n, quad S_0=(Q_0-D_0)/d. $

#bi([每一条的角重叠已经提到方程外。哈密顿、动量和无迹空间约束，加上辐射守恒，给出上篇 §24 在等能线上的方程。],[With angular overlaps factored out, the Hamiltonian, momentum and trace-free spatial equations and radiation conservation reduce to the equal-energy case of §24 in the previous note.])
#panel[$ psi &=-alpha/d [D_0+(1-alpha)/(2n)+f-3cal(H)v], quad phi=psi-alpha S_0, \
 g &=psi'+cal(H)phi=-alpha(v+cal(H)/(2n)), \
 f' &=3psi'+L v, quad v'=-f/3-phi. $]

#bi([张量由独立的受迫振子描述。横向移位沿 $V$，在单位重叠的归一化下，幅值的模为 $4alpha/d$。辐射没有自由涡旋。],[A driven oscillator gives the tensor mode. The transverse shift along $V$ has magnitude $4alpha/d$ for unit overlap. There is no free fluid vorticity.])
$ h_T''+2cal(H)h_T'+L h_T=4alpha/n. $

#sub("过去没有另加自由波","No additional incoming waves")
$ f_s=3Q_0/(L-6), quad v_s=0, quad h_(T,s)=4/(n L), quad h'_(T,s)=0. $

#bi([第一个值由静态下 $phi=-f/3$ 和约束联立得到。取 $ell>=2$ 后，$L-6$ 严格为正。只留平稳受迫解相当于排除了可以任意加进来的声波与引力波。这是额外的边界条件。],[The first value follows from $phi=-f/3$ at rest together with the constraints. For $ell>=2$, $L-6$ is strictly positive. Keeping only the stationary particular solution excludes optional sound and gravitational waves. The particle state alone does not impose that choice.])
#proof([一个方便的复算。令 $U=cal(H)/(2n)$，$D=D_0+(cal(H)^2+u^2-1)/(2n)$。在 $-d psi-3cal(H)g=alpha(D+f)$ 中代入动量约束。两项看似会随 $u^2$ 增大的量合并为 $D-3cal(H)U=D_0+(1-alpha)/(2n)$。先做此步可避免晚期浮点抵消。],[For a numerical check put $U=cal(H)/(2n)$ and $D=D_0+(cal(H)^2+u^2-1)/(2n)$. Substitute the momentum constraint into $-d psi-3cal(H)g=alpha(D+f)$. Two apparently growing terms combine to $D-3cal(H)U=D_0+(1-alpha)/(2n)$. This eliminates late cancellation before floating-point evaluation.])

#sec(13,III,"哪些引力项必须保留到二阶？","Which gravitational terms survive averaging?")

#bi([在体积半径和平均钟速的约定下，用 $A_g=E_g+3P_g$。对纯标量，令 $Q=Q_0+(alpha-1)/n$。两条平均方程给出],[Use $A_g=E_g+3P_g$ with the volume radius and lapse convention fixed above. For scalars set $Q=Q_0+(alpha-1)/n$. The two averaged equations give])
$ u^2 E_g &=-2d psi^2-12cal(H)phi g-6g^2, \
 u^2 A_g/4 &=2alpha phi (Q+2f)+(d+3alpha)phi^2-3g^2+6cal(H)alpha S_0 g. $

#bi([对纯向量和纯张量，结果更短。],[For the vector and tensor channels the expressions are shorter.])
#tbl((1fr,2fr,1.5fr),
[#bi("类型","Sector")],[$u^2 E_g$],[$u^2 A_g$],
[#bi("向量","Vector")],[$8alpha^2/d$],[$32alpha^2/d$],
[#bi("张量","Tensor")],[$(L h_T^2+(h_T')^2)/4$],[$(h_T')^2$])

#sub("二阶度量自己去哪儿了","Where is the second-order metric?")

#bi([对空间度量 $g_3$，把总标量曲率除以体积的三分之一次方。这个泛函在圆球处的首变分为零。于是任意二阶非均匀度量乘首变分都给零。二阶均匀体积变化则已经放进被求解的 $h^2$。外曲率的非均匀部分以方差、剪切平方和它与钟速的相关进入。#refc(6)#refc(8)],[Divide total scalar curvature of $g_3$ by the cube root of volume. Its first variation on the round sphere vanishes. Every second-order nonuniform metric variation multiplying that first variation thus drops out. The homogeneous change is contained in the unknown $h^2$. Nonuniform extrinsic curvature enters through variance, shear squared and correlation with lapse.#refc(6)#refc(8)])

#bi([例如外曲率迹取 $K_0=-3cal(H)/(R u)$，首阶为 $3zeta g W/(R u)$。体积导数给的是 $⟨N_"lapse" K⟩$，而约束含 $⟨K^2⟩$。把它们换到同一个均值时就出现 $-12cal(H) phi g$。漏掉它，下一步的守恒检验会失败。],[For example, the extrinsic trace has background $K_0=-3cal(H)/(R u)$ and perturbation $3zeta g W/(R u)$. The volume derivative involves $⟨N_"lapse" K⟩$ but the constraint involves $⟨K^2⟩$. Expressing them with the same mean produces $-12cal(H) phi g$. Omitting it breaks the conservation check below.])
#panel[#bi([这解释了一个省力但有严格条件的做法。为求二阶体积，可以不显式求每个二阶角模式。为检查局部引力场是否成立，仍须解那些模式。#j(18) 起进行这项检查。],[This gives a useful reduction with precise limits. Second-order volume needs no explicit solution for every second-order angular mode. Local validity still requires them. The check begins in #j(18).])]

#sub("用单条张量波试一次","A single-line exchange test")

#bi([对第三行直接求导，利用张量方程，得到],[Differentiate the tensor row and use the driven equation to get])
$ E_(g,T)'+3cal(H)(E_(g,T)+P_(g,T))=frac(2h_T',n u^4). $

#bi([右边一般不为零。若用密度斜率代替独立压强，会在这一步悄悄把几何和场之间的能量交换错当成压强。],[This is generally nonzero. Inferring the geometric pressure from its density slope alone would mistake energy exchanged with the field for pressure.])

#sec(14,III,"第二轮，让场重新求解波动方程","Second pass through the wave equation")

#bi([令 $X$ 是场乘 $u$ 后的复模式，约掉共同的归一化。两端都在 $k$ 壳层的作用量矩阵元，略去已提出的角重叠和无关常数，为],[Let $X$ be the complex mode multiplied by $u$, stripping the common normalisation. For a matrix element within shell $k$ the action, up to angular overlap and an overall constant, is])
$ (1+zeta A)abs(X'-cal(H)X)^2-[K+u^2+zeta B]abs(X)^2. $

#bi([记 $K=n^2-1$。用 $∫ W nabla Y_I dot nabla Y_J=(K-L/2)∫ W Y_I Y_J$，标量取下式。张量只留下梯度的扰动。],[With $K=n^2-1$, use $∫ W nabla Y_I dot nabla Y_J=(K-L/2)∫ W Y_I Y_J$. The scalar terms follow below. For a tensor only the gradient changes.])
$ A_S=-3psi-phi, quad B_S=(phi-psi)(K-L/2)+(phi-3psi)u^2, $
$ A_T=0, quad B_T=-h_T. $

#bi([令 $X=(1+zeta r)e^(-"i" theta)$。由守恒的场归一化，$theta'=n[1-zeta(A+2r)]$ 至一阶。消去相位，余下一个实振子。],[Put $X=(1+zeta r)e^(-"i" theta)$. Conservation of the mode norm gives $theta'=n[1-zeta(A+2r)]$ at first order. Eliminating phase leaves a real oscillator.])
#panel[$ r''+4n^2 r=J_r=-B+(u^2+K-2n^2)A+cal(H) A', quad
 r_s=frac(J_(r,s),4n^2). $]

#bi([不同能级的受迫波也存在。此处只需上式，因为一阶场修正与零阶场相乘再做空间积分，$k'!=k$ 的项正交。梯度项分部积分后同样正交。横向移位在壳内是反对称的输运矩阵，随时间旋转基底可将它消去。法向时间导数里的移位同时消失，向量通道的场能积分改变量为零。],[Other shells are also driven. For the volume integral the first correction contracts with an unperturbed field. Terms with $k'!=k$ vanish by orthogonality, also for gradients after integration by parts. A transverse shift gives skew transport within the shell, removable by a time-dependent basis rotation. The same rotation removes the shift from the normal derivative, leaving zero integrated vector correction to the field energy.])
#proof([矩阵形式只在一阶作线性化。过去的静态频率偏移放进相位，不能把它展开成随时间无界的振幅。体积迹里同壳相位的对易子没有贡献。若同时激发多条不对易线，这个二次型本身没有构造出它们共同的静态初态。],[The matrix problem is linearised only at first order. Include stationary frequency shifts in phases to avoid spurious secular amplitudes. Same-shell phase commutators drop out of the volume trace. The quadratic form by itself does not construct a joint static initial state for multiple noncommuting lines.])

#sub("从作用量到振子的中间一步","From the action to the oscillator")

#bi([令 $a_1=1+zeta A$，$b_1=K+u^2+zeta B$。分部积分得到],[For $a_1=1+zeta A$ and $b_1=K+u^2+zeta B$, integration by parts gives])
$ X''+frac(a_1',a_1) X'+(frac(b_1,a_1)-frac(u'',u)-cal(H)frac(a_1',a_1))X=0. $

#bi([取实部时，$-(theta')^2$ 贡献 $2n^2(A+2r)$。这就是驱动式里出现 $-2n^2 A$ 以及振子频率为 $2n$ 的原因。],[In the real equation $-(theta')^2$ contributes $2n^2(A+2r)$ to the variation. This explains both the term $-2n^2 A$ in the source and the oscillator frequency $2n$.])

#sec(15,III,"让辐射也守恒，合计才有意义","Radiation and the conserved sum")

#bi([把法向动能、空间梯度和质量项的变化依次记为 $T,U,V$。用上一节的相位条件，连同体积元的扰动，得到],[Write $T,U,V$ for the changes in normal kinetic, spatial gradient and mass terms. Using the phase constraint and the perturbed volume element gives])
$ T&=2(cal(H)^2-n^2)r-2cal(H)r'+(cal(H)^2-n^2)A-(cal(H)^2+n^2)phi, \
 U&=2K r-psi(K-L/2)-h_T, quad V=u^2(2r-3psi), \
 (E_phi,P_phi)&=frac(2,n u^4)(T+U+V, T-U/3-V). $

#bi([每行只用本通道的变量。辐射静止系密度写作背景乘 $1+delta$，流速的洛伦兹因子记为 $Gamma$。在固定体积上先保持总熵不变，故 $⟨(1+delta)^(3/4)Gamma⟩=1$。二阶展开并换到法向能量，得到],[Use only variables present in each channel. Write the rest-frame radiation density as its background times $1+delta$, with fluid Lorentz factor $Gamma$. First hold entropy fixed at equal volume, so $⟨(1+delta)^(3/4)Gamma⟩=1$. Expand to second order and convert to normal-frame energy. This gives])
$ frac(Delta⟨rho_(r,"normal")⟩,rho_(r,0))=1/8⟨delta_1^2⟩+2/3 ⟨v_1^2⟩, quad
 E_r=frac(2 f^2/3+2 L v^2,u^4), quad P_r=E_r/3. $

#sub("起点需要一笔单列的补偿","Keep the initial adjustment separate")

#bi([设 $E_∗=E_g+E_phi+E_r$。指定同一均匀一阶背景时，非均匀扰动没有一阶体积移动。静态双根要求其二阶膨胀差在原点为零。于是两解的辐射总量必须相差],[Set $E_∗=E_g+E_phi+E_r$. At matched first-order homogeneous data the nonuniform perturbation has no first-order volume shift. The static double root requires its quadratic expansion difference to vanish at the original endpoint. Thus the radiation constants must differ by the contribution])
$ E_c=-E_∗(1)/u^4, quad P_c=E_c/3, quad E=E_∗+E_c. $

#bi([二阶平衡半径的移动由加速度方程确定。这一步与紧致静态背景的整体约束有关。已有文献在单一流体假设下研究了相关障碍。这里另有占据场并容许辐射总量改变。#refc(9)],[The acceleration equation fixes the second-order equilibrium shift. Related global constraints have been studied for a single fluid on a compact static background. Here we include an occupied field and allow the radiation constant to change.#refc(9)])
#panel[#bi([把 #j(12)–#j(15) 代入，每一条都严格有 $E'+3cal(H)(E+P)=0$。程序用符号代数验证，压强先由第二条爱因斯坦方程和应力独立给出。],[Substitution of §§12–15 yields $E'+3cal(H)(E+P)=0$ for every line. Symbolic algebra verifies this after computing pressure independently from the second Einstein equation and the stress.])]
#proof([具体地，$Gamma=1+v_1^2/2+…$，因此 $⟨delta⟩=⟨delta_1^2⟩/8-2⟨v_1^2⟩/3$。法向观测再加 $4⟨v_1^2⟩/3$。真实体积平均已包含体积元改变，无须另补同一项。若改变两支间的熵匹配，只影响 $u^(-4)$ 项，不能直接改写 $C_2$ 或 $C_3$。],[Indeed $Gamma=1+v_1^2/2+…$, giving $⟨delta⟩=⟨delta_1^2⟩/8-2⟨v_1^2⟩/3$. Normal observers add $4⟨v_1^2⟩/3$. The perturbed measure is already included. A change of entropy matching alone alters $u^(-4)$, leaving $C_2$ and $C_3$ unchanged.])

#sec(16,III,"同样的起点，补齐后会怎样？","What happens at the original tuning?")

#bi([取 #j(11) 的三粒子态。原来被调到 $w_g=-1$ 的几何密度为 $11.18630$。场、辐射和初值补偿分别为 $-31.56051$、$13.72916$ 和 $6.64505$。四项之和在起点严格为零，压强为 $-13.58281$。*原先的比值在这里失去了分母。*],[For the three-particle state in #j(11), the geometric density tuned to $w_g=-1$ was $11.18630$. Field, radiation and compensation contribute $-31.56051$, $13.72916$ and $6.64505$. The sum vanishes exactly at the endpoint while pressure is $-13.58281$. *The ratio has lost its denominator.*])
#chart("balance")
#caption(bi([左图四个有符号的分量和总和。右图虚线仅保留 $C_2/u^2+C_4/u^4$。两条曲线在第二次过零附近几乎重合。],[Left, four signed components and their sum. Right, the dashed curve keeps only $C_2/u^2+C_4/u^4$. It nearly coincides with the full result near the second zero.]))

#bi([半径加倍时，$e=0.879028$，$p_e=0.157941$，$w=+0.179677$。仅几何项给 $-0.08805$。若作另一比较，把同一条补偿曲线单独扣除，则 $w$ 约为 $0.042$。后一种拆分不再满足我们给两支共同设定的静态匹配。],[At double radius $e=0.879028$, $p_e=0.157941$ and $w=+0.179677$. Geometry alone gave $-0.08805$. Removing the compensating curve from the comparison gives about $0.042$. That split no longer enforces the specified common static matching.])

#sub("像尘埃，能像多久","How long does the dust resemblance last?")

#bi([取人为的宽容带 $abs(w)<0.05$。全部满足区间为 $(1.57272,1.69718)$ 与 $(31.28731,42.24096)$，端点取近似值。后者只相当于尺度因子增长 35%。$abs(w+1)<0.05$ 则只出现在 $(1.21340,1.22758)$。这些界限由 #j(31) 对整段演化的检验得到。],[Adopt the illustrative band $abs(w)<0.05$. Its only intervals are approximately $(1.57272,1.69718)$ and $(31.28731,42.24096)$. Even the longer one spans only 35% growth in scale factor. The band $abs(w+1)<0.05$ occurs only in $(1.21340,1.22758)$. Section 31 checks the entire range.])
#tbl((.8fr,1.2fr,1fr,1fr,1fr),[$u$],[$e$],[$w_g$],[$w$],[#bi("含均值","With mean") $w$],
[1.25],[3.0263],[−0.680],[−0.8150],[−0.8177],
[2],[0.87903],[−0.088],[+0.1797],[+0.1749],
[4],[0.06198],[+0.226],[+0.3170],[+0.3184],
[8],[0.00401],[+0.157],[+0.3064],[+0.3232])
#caption(bi([最后一列仅恢复同一非均匀投影的均值平方。],[The final column restores the mean square in the same nonuniform projection only.]))

#sec(17,III,"逐项找出藏在下面的尘埃标度","Search below the leading power for dust")

#bi([令 $s=1/u$，$D=partial_eta/sqrt(2)$，$p_s=phi/s$。#j(29) 的正则方程给出 $f,v,p_s,r,D r$ 在 $s=0$ 有界且解析，$h_T=h_infinity+O(s^2)$。把 #j(13) 和 #j(15) 展开。下式右边都取未来端点。],[Set $s=1/u$, $D=partial_eta/sqrt(2)$ and $p_s=phi/s$. The regular system in #j(29) makes $f,v,p_s,r,D r$ bounded and analytic at $s=0$, with $h_T=h_infinity+O(s^2)$. Expand §§13 and 15. Right sides below use endpoint values.])
$ e=C_2 s^2+C_3 s^3+C_4 s^4+O(s^5), quad
 p_e=-C_2/3 s^2+C_4/3 s^4+O(s^5). $
#tbl((.95fr,1.8fr,1.75fr),[#bi("逐条计","Per line")],[$C_2$],[$C_3$],
[#bi("标量","Scalar")],[$6r/n$],[$-(16 D r+8p_s)/n$],
[#bi("向量","Vector")],[0],[0],
[#bi("张量","Tensor")],[$L h_infinity^2/4+6r/n$],[$-16 D r/n$])

#bi([乘 #j(11) 的权重并加完。总密度的 $C_2$ 从几何单独的 0.01176087418 变为 0.01176103924，增加约百万分之十四。$C_3$ 则是两个不同符号的数相加。],[Apply the weights in #j(11). The total $C_2$ rises from 0.01176087418 for geometry alone to 0.01176103924, about 14 parts per million. The two contributions to $C_3$ have opposite signs.])
#panel[$ C_3=(-1.9675424+0.1170221)times 10^(-12)
  approx -1.8505203 times 10^(-12), quad C_4 approx 15.389487. $]

#bi([零压强的次项是负的。把它完全拿掉，二项近似的 $p_e=0$ 仍在 $u=sqrt(C_4/C_2) approx 36.17$。严格算出的第二个零点是 $36.34859$。正的辐射压强和负的曲率型压强足以解释这个现象。],[The pressureless term is negative. Remove it entirely and the two-power approximation still crosses zero at $u=sqrt(C_4/C_2) approx 36.17$. The full second zero is $36.34859$. Positive radiation-like pressure and negative curvature-like pressure explain this feature.])

#bi([主动引力组合 $e+3p_e$ 的领头项变成 $C_3 s^3$。它在 $u approx 1.66 times 10^13$ 后极微弱地为负。此处只谈已提取的二阶系数。没有可以外推到这样远的全量子误差界。],[The active combination $e+3p_e$ now starts at $C_3 s^3$. It becomes very slightly negative beyond $u approx 1.66 times 10^13$. This concerns the extracted quadratic coefficient. We have no full quantum error bound at such radii.])

#sub("正号能否靠调整权重消掉","Can a reweighting cancel the leading term?")

#bi([在 $k=2,4,1024$ 逐条作区间检验，所有标量和张量单线的 $C_2$ 都严格为正。在 $k=1024$ 两类最小值分别大于 $8.49 times 10^(-13)$ 和 $5.25 times 10^(-26)$。所以在这些壳层里，任意非负权重只要给其中一条正权，都会留下 $C_2>0$ 的主项。],[Interval evaluation for $k=2,4,1024$ gives strictly positive individual $C_2$ for all scalar and tensor lines. For $k=1024$ the two minima exceed $8.49 times 10^(-13)$ and $5.25 times 10^(-26)$ respectively. Any nonnegative weighting on these shells with one such positive weight retains a positive inverse-square term.])

#bi([只有向量时例外。初值匹配后单线为 $8(u^(-6)-u^(-4))/d$。还要注意收敛速度变了。原来几何量的 $w_g+1/3=O(s^2)$，现在有 $w+1/3=C_3 s/(3C_2)+O(s^2)$。],[Vectors alone are different. A matched vector line gives $8(u^(-6)-u^(-4))/d$. Even where the limit persists, the approach changes from $w_g+1/3=O(s^2)$ to $w+1/3=C_3 s/(3C_2)+O(s^2)$.])

#sec(18,IV,"把平均拿掉，真的解一次有波节的宇宙","Remove the average and solve a wave with nodes")

#bi([把一个量子放进有明确南北极的驻波，取 $k=2$，再以 $k=4$ 重算。这个例子用正占据的应力差，保留占据本身的一阶均匀能量。它检验 #j(13) 的积分化简，与三粒子连通权重的物理解释相互独立。],[Put one quantum in a standing wave with a definite polar axis. Use $k=2$ and repeat for $k=4$. This is a positive occupation with its homogeneous first-order energy retained. The calculation tests the reduction in #j(13) independently of the interpretation of three-particle connected weights.])
$ x=cos chi, quad U_j(x)=frac(sin((j+1)chi),sin chi), quad
 nabla^2 U_j=-j(j+2)U_j. $

#bi([它们按 $2sin^2 chi dif chi /pi$ 正交归一。取 $W=U_k$，$U_k^2=sum_(a=0)^k U_(2a)$。所以第一次引力响应有均匀项和 $2,4,…,2k$ 阶。第二次形变最高到 $4k$ 阶。场乘一次度量扰动最高到 $3k$ 阶，再乘一次到 $5k$ 阶。这个截止来自多项式乘法。],[These polynomials are orthonormal with measure $2sin^2 chi dif chi/pi$. Set $W=U_k$. Since $U_k^2=sum_(a=0)^k U_(2a)$, the first metric response contains a uniform piece and degrees $2,4,…,2k$. The second reaches $4k$. Multiplying the field by one and then two metric perturbations takes it to $3k$ and $5k$. Polynomial multiplication fixes this cutoff.])

#sub("固定切片和时钟","Fixing slices and clocks")

#bi([用球对称、零移位的空间共形坐标，记实际体积半径为 $bar(u)$，背景半径仍写 $u$。全部函数依赖 $eta$，两种势还依赖 $x$。],[Use spherical, spatially conformal coordinates with zero shift. Write $bar(u)$ for the actual volume radius and $u$ for its background value. All functions depend on $eta$, with both potentials also depending on $x$.])
$ frac(dif s^2,R^2)=bar(u)^2[-e^(2Phi)dif eta^2+e^(-2Psi)gamma], $
$ ln(bar(u)/u)=zeta c+zeta^2 d, quad
 Psi=zeta psi+zeta^2 p, quad Phi=zeta phi+zeta^2 q. $

#bi([这里 $p,q,d$ 是新的二阶函数。体积和平均钟速要求 $⟨e^(-3Psi)⟩_0=⟨e^(Phi-3Psi)⟩_0=1$，因而],[Here $p,q,d$ are second-order functions. Volume and mean lapse require $⟨e^(-3Psi)⟩_0=⟨e^(Phi-3Psi)⟩_0=1$, hence])
#panel[$ p_0=3/2⟨psi^2⟩_0, quad q_0=3⟨phi psi⟩_0-1/2⟨phi^2⟩_0. $]

#bi([下标 0 代表圆球平均。直接把两种二阶势的均值设成零，会改掉正在比较的体积和时间。],[The subscript zero denotes the round average. Setting both second-order means to zero would change the volume and time used for comparison.])

#sub("一支驻波在什么地方为零","Locating a node")

#bi([对 $k=2$，$W=4x^2-1$。在 $chi=pi/3$ 和 $2pi/3$ 上，场值为零，但 $abs(nabla W)^2=(1-x^2)(8x)^2=12$。所以单看场的平方会把波节错认成没有能量的位置。这个梯度能还会通过无迹空间方程影响两种势之差。],[For $k=2$ one has $W=4x^2-1$. At $chi=pi/3$ and $2pi/3$ the field vanishes, yet $abs(nabla W)^2=(1-x^2)(8x)^2=12$. Looking only at the squared field would falsely assign zero energy to the node. Gradient energy also affects the difference of potentials through the trace-free equation.])

#sec(19,IV,"一条波动方程和四条局部引力方程","One wave equation and four local gravity equations")

#bi([本页写未展开的方程，方便独立复核。令 $H=bar(u)'/bar(u)$，$N=e^Phi$，$J=(H-Psi')/N$。$X$ 是场乘 $bar(u)$ 后的复振幅，$Pi=(X'-H X)/N$。梯度和拉普拉斯取圆球度量。],[Here are the unexpanded equations for independent checks. Set $H=bar(u)'/bar(u)$, $N=e^Phi$, $J=(H-Psi')/N$. The complex amplitude $X$ includes a factor $bar(u)$, with $Pi=(X'-H X)/N$. Gradients and Laplacians refer to the unit sphere.])
#small[$ 0 &= X''-frac(bar(u)'',bar(u)) X + N^2 bar(u)^2 X -(3Psi'+Phi')(X'-H X) \
 & quad - N^2 e^(2Psi) [nabla^2 X+nabla(Phi-Psi) dot nabla X]. $]

#bi([把能量密度、压强和空间应力迹乘 $8pi G R^2 bar(u)^2$，记作 $cal(E),cal(P),cal(S)$。协变动量密度乘 $8pi G R bar(u)$。下标 $r$ 表示辐射，$cal(P)_r$ 为其静止系压强。设],[Scale energy density, pressure and stress trace by $8pi G R^2 bar(u)^2$ and call them $cal(E),cal(P),cal(S)$. Multiply covariant momentum density by $8pi G R bar(u)$. Subscript $r$ denotes radiation and $cal(P)_r$ its rest pressure. Define])
$ l=frac(zeta,n bar(u)^2), quad G_3=e^(2Psi)(3+2nabla^2 Psi-abs(nabla Psi)^2), $
$ T=abs(Pi)^2, quad U=e^(2Psi)abs(nabla X)^2, quad V=bar(u)^2 abs(X)^2. $

#bi([两个约束直接给出辐射的法向密度及动量分量。],[The two constraints directly give the normal radiation energy and radial momentum.])
$ cal(E)_r &= G_3+3J^2-3/2 bar(u)^2-l(T+U+V), \
 j_(r,x) &= 2J_x+2l op("Re")(Pi^∗ X_x). $

#bi([辐射的四维迹为零。取空间演化方程的迹与无迹部分，得到],[Radiation has zero spacetime trace. The trace and trace-free parts of spatial evolution are])
#small[$ 0 &= 3(J'-H J)/N-e^(2Psi) [nabla^2 Phi+nabla Phi dot nabla(Phi-Psi)] \
 & quad +6J^2+G_3-3bar(u)^2+l(T-U-2V), \
 (Psi-Phi)_(x x) &+ Psi_x^2-Phi_x^2-2Psi_x Phi_x
 =2l abs(X_x)^2+frac(j_(r,x)^2,cal(E)_r+cal(P)_r). $]

#bi([末式取出 $dif x ⊗ dif x$ 的无迹系数。因为 $nabla_i nabla_j x=-x gamma_(i j)$，只有对 $x$ 的二次导数贡献 Hessian 的无迹部分。两极由光滑极限给出。],[The last equation takes the trace-free coefficient of $dif x ⊗ dif x$. Since $nabla_i nabla_j x=-x gamma_(i j)$, only second derivatives with respect to $x$ contribute to the trace-free Hessian. The poles follow by continuity.])
#proof([迹方程中的物质组合可以直接检查。辐射恒有 $cal(S)_r=cal(E)_r$。场的空间迹为 $l(3T-U-3V)$，故 $(cal(S)-cal(E))/2=l(T-U-2V)$。把占据、空间起伏和流速都置零，迹方程还原成 $3(u''/u+1-u^2)=0$。],[The trace source follows directly. Radiation gives $cal(S)_r=cal(E)_r$ and the field contributes $l(3T-U-3V)$ to the stress trace. Hence $(cal(S)-cal(E))/2=l(T-U-2V)$. With occupation, spatial potentials and velocity set to zero, the trace equation reduces to $3(u''/u+1-u^2)=0$.])

#sec(20,IV,"怎样让第二轮引力方程闭合","Closing the second round of field equations")

#bi([一阶非均匀解用 #j(12)。均匀部分有简便的解析解 $c=-u^(-2)/(6n)$，其时间原点选择消去了一个自由平移。直接可验],[The nonuniform first variation is given by #j(12). A choice of time origin removes a free translation, giving the simple homogeneous solution $c=-u^(-2)/(6n)$. It obeys])
$ c''+2cal(H)c'-2u^2 c=(3-u^(-4))/(6n). $

#bi([把过去静态的频率改正纳入相位，不把它展开成越长越大的多项式。记],[Keep past stationary frequency shifts inside the phase to avoid secular Taylor terms. Write])
$ X=e^(-"i"(n+zeta delta_1+zeta^2 delta_2)eta)(W+zeta R_1+zeta^2 R_2). $

#bi([先用波动方程的一阶部分解 $R_1$。再令 $sigma=p-q$。#j(19) 最后一式的二阶部分只有 $sigma_(x x)$ 还未知。令 $V_f=sum v_ell U_ell$，则],[First solve the wave equation at first order for $R_1$. Next set $sigma=p-q$. In the quadratic part of the last equation in #j(19), only $sigma_(x x)$ is unknown. Let $V_f=sum v_ell U_ell$. Then])
#small[$ sigma_(x x)=frac(4alpha,n)(W_x op("Re") R_(1,x)-c W_x^2)+2alpha(V_(f,x))^2
 -psi_x^2+phi_x^2+2psi_x phi_x. $]

#bi([对 $x$ 积两次，常数项由体积与钟速固定，奇函数项由对称性去掉。将迹方程左边只填一阶解后，取 $zeta^2$ 系数的第 $ell$ 阶为 $T_ell$。其余项是线性的。],[Integrate twice in $x$. Volume and lapse determine the constant and symmetry removes the odd integration term. Substitute only first-order quantities in the trace equation and call the degree-$ell$ coefficient of $zeta^2$ on its left $T_ell$. The other terms are linear.])
#panel[$ p_ell''+4cal(H)p_ell'+(L/3+2u^2-4)p_ell =
 T_ell/3+cal(H)sigma_ell'+(2(u^2-1)-L/3)sigma_ell. $]

#bi([这条式子逐个解出所有 $ell>=2$ 的 $p_ell$。取迹的均匀部分解 $d$，继而解 $R_2$。两个约束恢复所有辐射变量。附录 #j(32)–#j(33) 给出起点和复算细节。],[This determines $p_ell$ for each $ell>=2$. The trace monopole yields $d$. Solve for $R_2$ next and recover all fluid variables from the constraints. Sections 32–33 specify initial data and reconstruction.])
#proof([此处的 $R_2$ 在二阶引力源中尚未出现，因为场应力前已有一个 $zeta$。把它也算出，才能检验波动方程本身是否满足到二阶。],[The stress already carries one factor of $zeta$, so $R_2$ first affects gravity at third order. Computing it permits a second-order test of the wave equation itself.])

#sub("为什么没有遗漏一个独立的流体方程","Why this does not drop a fluid equation")

#bi([在小扰动下，正的辐射背景让能量和动量到静止系密度与速度的变换局部可逆。无迹空间方程已包含速度平方带来的应力。四个引力方程和场方程满足后，收缩 Bianchi 恒等式便要求辐射应力守恒。数值上仍将两条流体守恒方程当作独立的检查。],[Near a positive radiation background, energy and momentum can be inverted locally for rest density and velocity. The trace-free equation already includes the stress from squared velocity. Once the four gravity equations and the wave equation hold, the contracted Bianchi identity requires radiation stress conservation. We still test both fluid equations separately.])

#sec(21,IV,"在每个位置算完，刚好能合回去吗？","Do the local profiles integrate back correctly?")

#bi([图中选 $k=2$ 的正占据态。左边是 $Psi$ 的二阶系数，右边是静止系辐射密度相对实际体积半径对应背景的二阶系数。两者还要乘 $zeta^2$ 才是物理改变量。],[The figure uses a positive $k=2$ occupation. Left is the quadratic coefficient of $Psi$. Right is that of rest-frame radiation contrast relative to the background at the actual volume radius. Multiply both by $zeta^2$ to obtain the physical changes.])
#chart("profiles")

#bi([在背景 $u=2$ 处，空间势还含 $ell=8$ 分量 $-0.00128826$，场的 $ell=10$ 分量约为 $0.001987-0.007176"i"$。积分法没有显式计算它们。],[At background $u=2$ the spatial potential contains a degree-eight component $-0.00128826$. The degree-ten mode of the field is about $0.001987-0.007176"i"$. The volume method never explicitly computed these modes.])

#sub("回到固定体积半径，扣掉一阶响应","Return to fixed volume and subtract first order")

#bi([本表把局部解的 $h^2$ 与纯辐射背景之差展开，列出 $zeta^2$ 的系数。这里包括均匀能量的二阶自身响应，归一化不同于 #j(16)。],[Expand the difference in $h^2$ between the local solution and the radiation background. The table gives coefficients of $zeta^2$, including the quadratic self-response of the uniform energy. The normalisation differs from #j(16).])
#tbl((.75fr,1.15fr,1.15fr,1.18fr),[$u$],[#bi("局部再平均","Local to volume")],[#bi("直接积分","Integral method")],[#bi("压强系数","Pressure")],
[1.25],[1.89111645],[1.89111645],[−1.52172922],
[2],[0.54580396],[0.54580396],[+0.09907361],
[4],[0.03834111],[0.03834111],[+0.01225458],
[8],[0.00245577],[0.00245577],[+0.00077179])

#bi([加上 $u=1.01$，并在 $k=4$ 重复，两种算法的密度系数最大绝对差小于 $5 times 10^(-12)$。这是数值一致性检验，误差界的另一套计算只用于标明的量。],[Including $u=1.01$ and repeating at $k=4$, the largest absolute density discrepancy between the two methods is below $5 times 10^(-12)$. This is a numerical agreement test. Rigorous bounds are reserved for the stated quantities.])

#sec(22,IV,"不许正负误差靠积分抵消","Check without allowing cancellation across space")

#bi([把二阶解代回 #j(19) 的未展开方程。分别检查哈密顿、动量、迹、无迹、场，以及独立的辐射熵流与 Euler 方程。对 $u=1.25,2,4$ 和各空间点取绝对值的最大值。],[Insert the quadratic solution into the unexpanded equations of #j(19). Check Hamiltonian, momentum, trace, trace-free and wave equations, plus independent radiation entropy and Euler equations. Take maxima in absolute value over the spatial samples at $u=1.25,2,4$.])
#chart("validation")
#caption(bi([左图是 #j(7) 的非线性检验。右图每条局部残差都先除以最大试验振幅处的值。七条线和三次幂预测几乎重叠。],[Left, the nonlinear test in #j(7). At right each local residual is divided by its value at the largest trial amplitude. All seven lines nearly coincide with the cubic prediction.]))

#bi([取 $k=2$。把 $zeta$ 从 $10^(-3)$ 减半，若只解到一阶，主误差应变成四分之一。二阶解预言八分之一。下面是其中三条的绝对残差。],[For $k=2$ halve $zeta$ from $10^(-3)$. Solving only to first order would predict a factor of four. Second order predicts a factor of eight. Three absolute residuals are shown below.])
#tbl((1.1fr,1fr,1fr,1fr),[$zeta$],[#bi("哈密顿","Hamiltonian")],[#bi("场","Field")],[#bi("熵流","Entropy flux")],
[$10^(-3)$],[$4.992 times 10^(-5)$],[$4.320 times 10^(-4)$],[$3.765 times 10^(-6)$],
[$5 times 10^(-4)$],[$6.196 times 10^(-6)$],[$5.400 times 10^(-5)$],[$4.667 times 10^(-7)$],
[$2.5 times 10^(-4)$],[$7.717 times 10^(-7)$],[$6.749 times 10^(-6)$],[$5.809 times 10^(-8)$])

#bi([空间残差测试使用不同于求解投影的网格。场和引力取含两极的 41 点，流体差分取 31 个内点。沿另五个半径检查两组 $k$ 的场归一化，最大的系数偏差低于 $2 times 10^(-10)$。],[Spatial checks use grids distinct from projection nodes. Field and gravity use 41 points including the poles. Fluid differences use 31 interior points. Across five sampled radii for both $k$ values, the maximum deviation in the mode normalisation coefficients is below $2 times 10^(-10)$.])
#proof([流体检查采用四阶中心差分，步长分别为 $Delta eta=0.0006$、$Delta x=0.0002$。在 $k=4$ 将五个试验振幅同时除以 8。两组数据最后一次减半时，七个残差的实测收敛阶都在 2.98 到 3.02 之间。],[The fluid check uses fourth-order centred differences with $Delta eta=0.0006$ and $Delta x=0.0002$. For $k=4$ divide all five trial amplitudes by eight. On the final halving in both tests, the seven observed convergence orders lie between 2.98 and 3.02.])

#sec(23,V,"如果只改场的质量呢？","What if only the mass changes?")

#bi([前面反复出现 $-1/3$。有两个候选原因。一个来自空间曲率本身的量纲，另一个藏在原来恰好取了 $m R=1$ 的场里。要分辨它们，回到 #j(5) 能够精确封闭的轴对称模型，固定 $k=2$，让 $mu=m R$ 改变。],[The recurring $-1/3$ has two possible origins. Curvature has the right dimensions, but the original field also had the special value $m R=1$. To separate them, return to the exactly closed axial system in #j(5), hold $k=2$ fixed and vary $mu=m R$.])

#bi([仍取相同占据的轴向支减各向同性支。令 $n^2=K+mu^2$。场在背景的模长 $A=abs(u y_0)$ 现在会变化。$B$ 和 $Z$ 仍定义为 #j(6) 的一阶差。直接变分得到],[Keep the axial-minus-isotropic comparison at equal occupation. Now $n^2=K+mu^2$ and the background modulus $A=abs(u y_0)$ evolves. Define $B,Z$ by the first variations in #j(6). Direct variation gives])
$ Omega^2=n^2+(mu^2-1)(u^2-1), quad A''+Omega^2 A=n^2/A^3, $
$ B''+2cal(H) B'+8B=-frac(K A^2,n^2u^2), $
$ Z''+(Omega^2+3n^2/A^4) Z=-K B A. $

#bi([过去 $A=1$，$B=-c_b$，$Z=2c_b^2$，三个导数为零。静态半径的共同首阶移动改为 $-epsilon mu^2/(4n^2)$，辐射常数的二阶差仍是 $4epsilon^2 c_b^2$。除去 $epsilon^2$，令],[In the past $A=1$, $B=-c_b$, $Z=2c_b^2$ with vanishing derivatives. The common radius shift becomes $-epsilon mu^2/(4n^2)$ while the difference in radiation constants is still $4epsilon^2 c_b^2$ at quadratic order. Remove $epsilon^2$ and set])
$ T=(A'-cal(H)A)(Z'-cal(H)Z)-n^2 Z/A^3, $
$ U=K(A Z+B A^2/2), quad V=mu^2 u^2 A Z. $
#panel[$ (F_(2,phi),P_(2,phi))=frac(1,n^2u^4)(T+U+V,T-U/3-V). $]

#bi([曲率和剪切仍按 #j(6) 加入。因为 $epsilon$ 本身含 $n$，不同质量之间比较的是提出该因子后的响应系数。表中还将它与每个质量自己的直接场能比较。],[Add geometry and shear as in #j(6). Since $epsilon$ itself contains $n$, the cross-mass comparison uses the indicated response coefficients. We also compare each coefficient with the direct field energy at its own mass.])

#sec(24,V,"一个由质量决定的分界","A threshold set by the mass")

#bi([晚期 $h_0 -> 1/sqrt(2)$。令 $t=ln u$。物理场 $y$ 的方程趋于 $y_(t t)+3y_t+2mu^2 y=0$。场的梯度在这里多带一个 $u^(-2)$。二阶响应中的场改变量也具有相同的齐次指数，因为额外的角本征值驱动同样多带 $u^(-2)$。#refc(10)],[At late times $h_0 -> 1/sqrt(2)$. With $t=ln u$ the physical field approaches $y_(t t)+3y_t+2mu^2 y=0$. Gradients carry an extra $u^(-2)$. The induced field variation has the same homogeneous exponents because its additional eigenvalue forcing also carries $u^(-2)$.#refc(10)])
$ p_±=3/2 ± sqrt(9/4-2mu^2), quad y ∝ u^(-p_±). $

#sub("轻场的慢解","The slow branch of a light field")

#bi([当 $0<mu<3/sqrt(8)$，记 $p=p_-$。若场模方的慢项系数在两个分支间发生改变，记改变量除以 $epsilon$ 的极限为 $J$。用 $mu^2=p(3-p)/2$，得到],[For $0<mu<3/sqrt(8)$ put $p=p_-$. Let $J$ be the first variation of the coefficient of the slow term in the squared field modulus between branches. Using $mu^2=p(3-p)/2$ gives])
$ F_(2,phi) tilde frac(3p J,4n^2) u^(-2p), quad
 w_phi -> -1+2p/3 quad (J!=0). $

#bi([形状渐趋常数 $B_infinity$，几何部分为 $2B_infinity^2/u^2+O(u^(-4))$。所以 $mu<1$ 时场能衰减更慢，$mu=1$ 时两项同阶。若 $mu>1$ 且形变留下非零常数，则曲率型主项占优。],[The shape freezes at $B_infinity$ and geometry contributes $2B_infinity^2/u^2+O(u^(-4))$. For $mu<1$ the material term decays more slowly. At $mu=1$ both have the same power. For $mu>1$ a nonzero frozen shape gives a dominant curvature-like term.])

#sub("重场的周期平均","A cycle average for a heavier field")

#bi([当 $mu>3/sqrt(8)$，置 $omega=sqrt(2mu^2-9/4)$。场乘 $u^(3/2)$ 后渐趋频率为 $omega$ 的振子。令横线表示在 $t$ 中对二次量取整周期 $pi/omega$ 的平均。动能与势能的振荡平均相等，于是],[For $mu>3/sqrt(8)$ put $omega=sqrt(2mu^2-9/4)$. Multiplication by $u^(3/2)$ leaves an asymptotic oscillator of frequency $omega$. The bar averages quadratic terms over $pi/omega$ in $t$. Averaged kinetic and potential contributions agree, giving])
$ overline(u^3 F_(2,phi)) -> mu^2 J/n^2, quad overline(u^3 P_(2,phi)) -> 0. $
#proof([这里 $J$ 取缩放模方的周期均值的变分。临界质量有重根，允许 $u^(-3)ln^2 u$。零质量时慢解的常数不带质量能，不能把上面的非零质量公式直接外推。],[Here $J$ is the variation of the cycle mean of the rescaled squared modulus. At the repeated root a term $u^(-3)ln^2 u$ is possible. At zero mass a constant field has no mass energy, so a nonzero-mass result cannot simply be extrapolated.])

#sub("为什么平均系数可以变号","Why the cycle mean can change sign")

#bi([重场的 $u^(3/2)y$ 趋于 $A_+ e^("i"omega t)+A_- e^(-"i"omega t)$。场归一化只固定 $omega(abs(A_-)^2-abs(A_+)^2)/sqrt(2)=n$。周期均值取的却是两者的和。因此 $J$ 等于 $abs(A_+)^2$ 变分的两倍。即使每支的场能都为正，这个差仍然可以有两种符号。],[For a heavy field $u^(3/2)y$ approaches $A_+ e^("i"omega t)+A_- e^(-"i"omega t)$. The normalisation fixes only $omega(abs(A_-)^2-abs(A_+)^2)/sqrt(2)=n$. The cycle mean uses the sum. Hence $J$ is twice the variation of $abs(A_+)^2$. Even positive field energies on both branches allow a difference of either sign.])

#sec(25,V,"正例确实有，量级也要算","Positive examples and their actual size")

#bi([表中 $D_2$ 是上一页的场响应系数，$G_2=2B_infinity^2$ 是几何系数。$D_1$ 是同一场原有的一阶密度系数。最后一列 $r=D_2/D_1$，物理比值还要乘 $epsilon$。带星号的是先乘 $u^3$ 再取周期平均。],[Here $D_2$ denotes the field coefficient on the previous page, $G_2=2B_infinity^2$ the geometric coefficient and $D_1$ the direct first-order field coefficient. The physical ratio is $epsilon$ times the last column $r=D_2/D_1$. Stars indicate cycle means after multiplication by $u^3$.])
#tbl((.65fr,1fr,1fr,1fr,1fr,1.05fr),[$mu$],[#bi("场的幂","Power")],[$w_phi$],[$D_2$],[$G_2$],[$r$],
[0.10],[0.01336],[−0.99555],[$1.523 dot 10^(-6)$],[$9.907 dot 10^(-4)$],[0.04104],
[0.50],[0.35425],[−0.88192],[$3.635 dot 10^(-5)$],[$7.716 dot 10^(-4)$],[0.02960],
[1.00],[2],[−1/3],[$3.907 dot 10^(-4)$],[$4.028 dot 10^(-4)$],[0.00469],
[1.05],[2.57574],[−0.14142],[$1.569 dot 10^(-3)$],[$3.729 dot 10^(-4)$],[0.00161],
[1.20],[$3^∗$],[$0^∗$],[$-6.155 dot 10^(-6)$],[$2.938 dot 10^(-4)$],[$-7.27 dot 10^(-6)$],
[1.60],[$3^∗$],[$0^∗$],[$1.954 dot 10^(-8)$],[$1.516 dot 10^(-4)$],[$2.97 dot 10^(-8)$])
#chart("mass",w:97%)
#caption(bi([左图是两支之差的总压强比，右图仅取场的二阶响应。右图的密度振荡半幅约为 $4.75 times 10^(-5)$，比正的平均值大两千多倍。],[Left, total pressure ratio of the contrast. Right, only its material part. The density oscillation has a semi-amplitude around $4.75 times 10^(-5)$, over two thousand times the positive mean.]))

#bi([在 $mu=0.1$ 的例子中，若 $epsilon=0.01$，晚期二阶场反馈仅为直接场能的约 $0.041%$。那一份近似常密度的能量，绝大部分是轻场本来就有的。$mu=1.6$ 时，一个振荡周期已经横跨半径增长约 6.39 倍。这样的平均不能当成任意短时刻的冷尘埃。],[At $mu=0.1$ and $epsilon=0.01$ the late field feedback is about $0.041%$ of the direct field energy. The light field already supplied nearly all of the slowly varying density. At $mu=1.6$ one cycle spans a radius factor of about 6.39. Its cycle mean cannot describe cold dust over arbitrarily short intervals.])
#panel[#bi([还能夹住一次变号。在 $1.509732<mu<1.509734$ 内至少有一个 $D_2=0$ 的点。#j(36) 给出两端的误差界。这里跨过零的是场的周期平均修正。形变造成的主项仍在。],[At least one zero of $D_2$ lies between $mu=1.509732$ and $1.509734$. Section 36 gives bounds at both ends. Only the cycle-averaged field correction is being bracketed. The leading geometric term remains.])]

#sec(26,V,"真空、平均方法和初态，哪些会改答案？","Vacuum, averaging and the choice of state")

#sub("一个有限的消去结论","A limited cancellation result")

#bi([考虑在 #j(3) 的两条解中同时加上 $zeta cal(V)[g]$，其中 $cal(V)$ 在圆背景上齐次各向同性，对度量可微，并且其初态规则和演化都与空间等距变换相容。它可以是共同的非局域响应。比较总占据相同、均匀一阶源相同的两支。],[Add the same $zeta cal(V)[g]$ to both equations in #j(3). Suppose it is homogeneous and isotropic on the round background, differentiable in the metric and equivariant under spatial isometries, including its initial-state rule. It may be nonlocal. Compare states with equal occupation and the same uniform first-order source.])

#bi([两支的一阶差 $X$ 不含均匀标量。若 $Pi$ 表示投到体积标量的操作，$dif g$ 是等距群的归一化 Haar 测度，则],[The first-order difference $X$ contains no invariant scalar. Write $Pi$ for projection to the volume scalar and $dif g$ for normalised Haar measure on the isometry group. Then])
$ Pi cal(V)' X = Pi cal(V)' integral g X dif g=0. $

#bi([同样地，任何共同一阶均匀解与 $X$ 的二次交叉项投影为零。因而在相同对称性、边界与计阶下，*这两支之差的二阶体积系数* 不需要共同真空响应的线性非均匀部分。即使真空非局域，只要保留上述对称性，论证也成立。],[Likewise the volume projection of a cross term between a common invariant solution and $X$ vanishes. Under these symmetry, boundary and order assumptions, the *quadratic volume contrast* needs no linear nonuniform contribution from that common vacuum response. Nonlocality alone does not spoil the argument.])
#panel(warn:true)[#bi([这个消去只保护特定的差。单一激发态与空背景相比的局部度量、共同的均匀能量、独立的真空涨落、随分支改变的初态，都不由这个论证固定。不能据此省略完整量子理论的重整化。],[Only a particular difference is protected. The local metric relative to an empty background, common homogeneous energy, independent vacuum fluctuations or branch-dependent initial data are not fixed by this argument. It cannot dispense with renormalisation in a full quantum theory.])]

#sub("换切片也会改变题目","A change of slicing changes the observable")

#bi([我们始终比较等体积切片，首阶标量取纵向规范。若改用局部密度相等的切片，体积、膨胀率和法向能量要一起变换。#j(9) 的光子则用发射与接收事件定义。两种量可以相互检验，但各有测量条件。],[Our slices use the longitudinal scalar gauge at first order and comparisons at equal volume. On uniform-density slices the volume, expansion and normal energy all have to be transformed together. Photons in #j(9) are specified by emission and reception events. Both tests have explicit, distinct measurement conditions.])
#proof([更具体地，在同一理论中比较 $M=M_0+delta M$ 与均匀 $M_0$。对共同的均匀度量变化，$delta M$ 的源变分仍无均匀标量投影。对 $delta M$ 造成的非均匀度量变化，共同的 $M_0$ 源变分也没有投影。保留下来的是非均匀量之间的二次型。若新增项在零阶就改变背景传播算子，这个计阶条件失效。],[More explicitly, compare $M=M_0+delta M$ with uniform $M_0$. Varying the source of $delta M$ along a common homogeneous metric perturbation produces no invariant scalar. Varying the common $M_0$ source along a nonuniform metric direction has no such projection either. Only the quadratic form in nonuniform perturbations survives. A new term modifying zeroth-order propagation violates the order assumption.])
#sec("26A",V,"如果真像尘埃，光束也该认得它","Would light recognise it as dust?")

#bi([回到 #j(5) 的轴向支与均匀支。把额外的膨胀解释成同一正曲率背景上的一份均匀流体，那么由 $F,P$ 推算的光束聚焦应当与真实的聚焦一致。先做最短距离的检验。],[Return to the axial and uniform branches in #j(5). A homogeneous fluid added at fixed spatial curvature to account for the change in expansion would predict a particular focusing of light. Begin with an infinitesimal beam.])

#bi([令 $k^a$ 是在观测点归一到单位能量的光线切向量。对观测者的固体角均匀平均，记 $cal(Q)=R^2 Delta⟨R_(a b)k^a k^b⟩/3$。这里 $R_(a b)$ 为四维 Ricci 张量。光束的角直径距离沿从观测点起算的正仿射长度 $l$ 展开为],[Let $k^a$ be a null tangent of unit energy at the observer. Average uniformly over observed solid angle and put $cal(Q)=R^2 Delta⟨R_(a b)k^a k^b⟩/3$, using the spacetime Ricci tensor. At small positive affine distance $l$ from the observer, the angular diameter distance is])
$ D_A(l)=l-frac(l^3,12)R_(a b) k^a k^b+O(l^4). $

#bi([对 #out("https://arxiv.org/pdf/1410.8473#page=3",[Fleury、Pitrou 与 Uzan 的式 (3.7)–(3.11)]) 在顶点作 Taylor 展开即得。这里仅用通用光学方程，后文光路在三球面模型中另算。],[Taylor-expand the Jacobi map at its vertex using #out("https://arxiv.org/pdf/1410.8473#page=3",[Fleury, Pitrou and Uzan, Eqs. (3.7)–(3.11)]). We use their general optical equations here and compute the paths separately on our three-sphere.])

#sub("一个不需要小扰动的等式","An identity at finite deformation")

#bi([在局部正交标架中 $⟨n_i n_j⟩=delta_(i j)/3$。所以爱因斯坦方程给 $cal(Q)=epsilon Delta(D+J)+2 Delta cal(R)/(3u^4)$。再把 #j(5) 的前两式相减。],[In a local orthonormal frame $⟨n_i n_j⟩=delta_(i j)/3$. Einstein's equation gives $cal(Q)=epsilon Delta(D+J)+2 Delta cal(R)/(3u^4)$. Combining the first two equations in #j(5) then yields])
#panel[$ F+P-cal(Q)=frac(dot(b)^2,2)+frac(2[1-cal(K)(b)],3u^2)>=0. $]

#bi([两项同时为零恰在 $b=dot(b)=0$。若用圆空间上的附加均匀流体复制 $F,P$，其预测是 $cal(Q)=F+P$。故只要形状或剪切有一项非零，就不能同时复制这两个测量。这里固定空间曲率。#j("26D") 再试一次允许重调曲率的比较。],[Equality requires $b=dot(b)=0$. An extra homogeneous fluid on the round space reproducing $F,P$ predicts $cal(Q)=F+P$. Nonzero shape or shear therefore prevents a simultaneous match. This test fixes the reference curvature. Section 26D allows a curvature refit.])
#tbl((1fr,1.4fr,1.1fr,1.45fr),[$u$],[$F_2$],[$P_2/F_2$],[$cal(Q)_2/F_2$],
[2.033774],[0.00168282],[0],[0.493616],
[6.501950],[0.00003980],[0],[0.613657])
#caption(bi([轴向例 $k=2,mu=1$ 的二阶压强两次过零。零点取舍入值。若是同等密度的均匀尘埃，末列应为 1。注意这里的初态不同于 #j(16)。],[Two quadratic pressure zeros for the axial example $k=2,mu=1$, rounded. A homogeneous dust increment of the same density would give 1 in the last column. The state differs from #j(16).]))
#proof([程序用 #j(31) 的方法隔离这两个零点，紧致坐标区间宽度小于 $2^(-72)$。按 #j(37) 归一化，再从 $F_2+P_2$ 中扣去 $(B'^2/2+4B^2/3)/u^2$。],[The algorithm of #j(31) isolates both roots to a compact-coordinate width below $2^(-72)$. Use the normalisation of #j(37) and subtract $(B'^2/2+4B^2/3)/u^2$ from $F_2+P_2$.])
#sec("26B",V,"再让这束光走一段真实的距离","A beam over a finite distance")

#bi([局部聚焦只给距离展开的第一项修正。现在固定接收端 $u_o=2$，将光源放在同一观测红移 $z$。发射半径随方向变。我们平均的是角直径距离本身，按接收者固体角赋权。],[Local focusing gives only the first correction in a distance expansion. Now fix $u_o=2$ and place the sources at the same observed redshift $z$. The emission radius depends on direction. We average the angular diameter distance itself with uniform observer solid-angle weight.])

#bi([沿用 #j(9) 的观测方向余弦 $xi$。设 $c$ 为守恒的 $p_3/norm(p)$，其中 $p$ 是左不变标架的协动量。定义],[Keep the observed direction cosine $xi$ of #j(9). The conserved momentum cosine is $c=p_3/norm(p)$ in the left-invariant frame. Define])
$ alpha=e^b, quad j=e^(-2b)-e^b, quad d=sqrt(alpha+j c^2), $
$ c=frac(e^(b_o) xi,sqrt(e^(-b_o)(1-xi^2)+e^(2b_o)xi^2)), quad
 1+z=frac(u_o d_e,u_e d_o). $

#bi([确定 $u_e$ 后，只须做两个沿光路的积分。],[After solving for $u_e$, two path integrals suffice.])
$ Theta=integral_(eta_e)^(eta_o) frac(alpha,d)dif eta, quad
 L=integral_(eta_e)^(eta_o) frac(alpha j,d^3)dif eta. $
#panel[$ frac(D_A^2,(R u_e)^2)=d_e d_o^3 abs(sin Theta [sin Theta+(1-c^2)L cos Theta]). $]

#bi([在圆球上 $d=1,L=0$，得到熟悉的 $D_A=R u_e sin(eta_o-eta_e)$，限于第一个焦点以前。右边没有把空间轨迹假定成直线。#j("37A") 给出四元数推导。],[On the round sphere $d=1,L=0$, giving $D_A=R u_e sin(eta_o-eta_e)$ before the first caustic. The formula does not assume a straight spatial path. See #j("37A") for the quaternion derivation.])

#sub("用三个宇宙做一次对照","Three geometries for comparison")

#bi([取相同的 $k=2,mu=1$ 与总占据数。$D_r$ 是均匀参考支的距离。$D_h$ 是让空间保持圆球、强行采用轴向支完整膨胀史 $h(u)$ 时得到的距离。$D_s$ 是轴向支真实的全天平均。三者都在同一实测红移比较。],[Use $k=2,mu=1$ and equal occupation. $D_r$ is the uniform reference distance. $D_h$ is a round model forced to copy the entire axial expansion history $h(u)$. $D_s$ is the actual axial sky mean. All comparisons use the same observed redshift.])
$ C_h=lim_(epsilon -> 0)frac(D_h-D_r,epsilon^2 D_r), quad
 C_s=lim_(epsilon -> 0)frac(D_s-D_r,epsilon^2 D_r), quad C_b=C_s-C_h. $

#bi([最后一项保留单靠体积膨胀史无法预言的部分。它包含发射时刻的改变和光束几何。不能把它单独解释成额外质量。],[The last difference keeps what the volume expansion misses, including the changed emission time and beam geometry. It cannot be read directly as extra mass.])
#sec("26C",V,"平均距离有一个盲点，天空仍有方向差","The mean can agree while the sky differs")

#bi([若只给一条膨胀史，角直径距离能算准吗？下表前三个系数见 #j("26B")。末列 $sigma_1$ 是方向间距离的标准差除以 $epsilon D_r$ 在弱耦合下的极限。],[How well can expansion alone predict angular size? The first three coefficients are defined in #j("26B"). The last column $sigma_1$ is the limiting directional standard deviation divided by $epsilon D_r$.])
#tbl((.75fr,1.25fr,1.25fr,1.25fr,1.2fr),[$z$],[$C_h$],[$C_s$],[$C_b$],[$sigma_1$],
[0.30],[−0.006126],[−0.005170],[+0.000956],[0.031457],
[0.60],[−0.011950],[−0.011380],[+0.000569],[0.035213],
[0.70],[−0.014062],[−0.016463],[−0.002401],[0.027410])
#chart("optics",w:98%)
#caption(bi([左图的量是平均距离差的二阶系数。右图的量是一阶的，两个纵轴都乘了一千。橙线标出左图的过零处。],[The left panel shows the quadratic mean difference and the right the linear scatter, both scaled by a thousand. Orange marks a zero of the mean difference.]))

#bi([在 $0.6343710917118<z<0.6343710917119$ 内，$C_b$ 至少一次为零，而 $sigma_1>0.03376$。这个例子里，即使红移和平均距离都与按膨胀率匹配的圆球吻合到二阶，天空的方向差仍然从一阶就能看出来。],[There is at least one zero of $C_b$ in $0.6343710917118<z<0.6343710917119$, throughout which $sigma_1>0.03376$. At such a redshift the mean agrees with the expansion-matched round model through second order, while direction dependence is already present at first order.])

#bi([#j("37B")–#j("37C") 用显式积分检验变号。另用九条相邻光线直接量光束面积，取 $epsilon=0.04$，三个红移、每个五个方向。与 #j("26B") 的距离公式最大相差 $1.2 times 10^(-13)R$。],[Sections 37B–37C check the sign change by explicit integration. An independent nine-ray beam at $epsilon=0.04$ tests three redshifts and five directions each, agreeing with #j("26B") to a maximum distance difference of $1.2 times 10^(-13)R$.])
#proof([这里的红移值属于指定背景上的二阶系数。有限耦合可以移动零点。改变源的选取、把距离平均换成通量平均，结论也要重算。],[The redshift bracket concerns a quadratic coefficient on this background. Finite coupling may shift the zero. A different source selection or a flux average requires a fresh calculation.])
#sec("26D",V,"给均匀宇宙一次重调曲率的机会","Can refitting the curvature remove the discrepancy?")

#bi([#j("26A") 固定了曲率。现在把条件放宽，允许任何均匀各向同性模型，物质成分任取，只要求它在同一半径标度上复制完整的 $h(u)$。参考支、时钟和单位 $R$ 不变，拟合支的空间截面曲率写成 $kappa/(R u)^2$。这里只用局部关系，甚至不要求拟合支有相同总体积。],[Relax the curvature assumption of #j("26A"). Allow any homogeneous isotropic model with arbitrary matter and identical $h(u)$ on the same scale-factor normalisation. Keep the reference branch, clocks and $R$ fixed, with fitted sectional curvature $kappa/(R u)^2$. We use local relations only, without imposing equal global volume on the fit.])

#bi([在均匀各向同性时空中，单位能量的光线满足 $R^2 R_(a b) k^a k^b=2(kappa/u^2-dot(h))$。从中扣去曲率参数为 1 的参考支，用 #j(2) 得],[In this geometry a unit-energy ray has $R^2 R_(a b) k^a k^b=2(kappa/u^2-dot(h))$. Subtract the reference with curvature parameter one and use #j(2) to obtain])
$ cal(Q)_"fit"=F+P+frac(2(kappa-1),3u^2), quad
 kappa_"required"=cal(K)(b)-3/4 b'^2. $

#bi([第二式来自 #j("26A")，$b'$ 是共形时间导数。只测一次，总能选到一个曲率值。两次测量要求同一个常数。],[The second identity follows by matching #j("26A"), with a conformal derivative $b'$. One observation always admits a curvature fit. Two require the same constant.])

#sub("最好的折中还差多少","The best compromise")

#bi([设 $kappa=1-epsilon^2 gamma$。在 #j("26A") 的两个二阶零压强时刻，置 $gamma_i=3u_i^2(F_(2,i)-cal(Q)_(2,i))/2$，$W_i=3u_i^2 cal(Q)_(2,i)/2$。两次相对误差分别为 $abs(gamma-gamma_i)/W_i$。],[Write $kappa=1-epsilon^2 gamma$. At the two quadratic pressure zeros of #j("26A") set $gamma_i=3u_i^2(F_(2,i)-cal(Q)_(2,i))/2$ and $W_i=3u_i^2 cal(Q)_(2,i)/2$. The relative errors are $abs(gamma-gamma_i)/W_i$.])
#tbl((1fr,1.5fr,1.5fr),[$u_i$],[$gamma_i$],[$W_i$],
[2.033774],[0.005287064],[0.005153755],
[6.501950],[0.000975022],[0.001548702])

#bi([若两次误差都不超过 $r$，以 $gamma_i$ 为中心、半宽 $r W_i$ 的两个区间必须相交。刚好相切时最优。],[For both errors to be at most $r$, the two intervals centred at $gamma_i$ with half-width $r W_i$ must intersect. They first touch at the optimum.])
#panel[$ r_"min"=frac(gamma_1-gamma_2,W_1+W_2) approx 0.64335244, quad
 gamma_"best"=frac(W_2 gamma_1+W_1 gamma_2,W_1+W_2). $]

#bi([分母是各自微小的*聚焦增量*。这里没有预言总聚焦会错六成。也没有允许同时改变膨胀史、参考辐射或光源权重。],[Each denominator uses a tiny *increment in focusing*. The bound does not apply to total focusing. It keeps the expansion history, reference radiation and angular weighting fixed.])
#proof([将 #j("26A") 的区间代入上式得 $0.64335<r_"min"<0.64336$。再从非线性解重新定位各自的两个零点。取 $epsilon=0.04,0.02,0.01,0.005$，最小最大误差依次约为 $0.65259,0.64793,0.64563,0.64449$。],[Using the enclosures of #j("26A") gives $0.64335<r_"min"<0.64336$. Relocating both zeros in the nonlinear solutions at $epsilon=0.04,0.02,0.01,0.005$ gives minimax errors of about $0.65259,0.64793,0.64563,0.64449$.])

#sub("相对于总量有多小","How small is this compared with the background?")

#bi([把 #j(2) 的 $h_0$ 代回本页的 Ricci 公式，零阶背景的归一化聚焦是 $2/(3u^4)$。因而二阶增量相对背景为 $epsilon^2 u_i^2 W_i$。取 $epsilon=0.01$，两处仅为百万分之 2.13 和 6.55。取最优曲率，两处残余误差的绝对值相对背景约为百万分之 1.37 和 4.21。这里比较理论系数，没有代入任何观测误差。],[Insert $h_0$ from #j(2) into the Ricci formula to get the normalised background focusing $2/(3u^4)$. The relative quadratic increment is thus $epsilon^2 u_i^2 W_i$. For $epsilon=0.01$ the two increments are just 2.13 and 6.55 parts per million of the background. At the optimum the absolute residuals are about 1.37 and 4.21 parts per million on that scale. This compares theoretical coefficients without any observational error model.])

#sec(27,V,"“万一”的边界在哪里？","What remains of the possibility?")

#sub("原来的答案有一半经受住了检验","The part of the original answer that survives")

#bi([在原来的质量、静态过去和等能投影下，整体修正的主导幂次经受住了物质反馈。它依然像空间曲率。改变的是早期压强、收敛速度，以及主项下方那份小得多的引力。裸几何在起点的 $w_g=-1$ 已经不能移植给合计。],[With the original mass, static past and equal-energy projection, the dominant power survives matter feedback. It still resembles curvature. The early pressure, the rate of approach and the much smaller gravitational term beneath it have changed. The initial geometric value $w_g=-1$ cannot be assigned to the sum.])

#sub("给这个差值配一个物理单位","Putting a physical scale on the contrast")

#bi([取一个示范半径 $R=10^6 ell_P$，$ell_P=sqrt(G)$。原三粒子算例有 $zeta=6.37 times 10^(-13)$。按 #j(11) 的约定，二阶连通项对 $h^2$ 的贡献为 $zeta^2 N n^2 e/6$。半径加倍时，它只有背景 $Lambda$ 项的约 $3.74 times 10^(-19)$。],[As an illustration take $R=10^6 ell_P$ with $ell_P=sqrt(G)$. Then $zeta=6.37 times 10^(-13)$. For the three-particle example the connected quadratic contribution to $h^2$ is $zeta^2 N n^2 e/6$. At double radius this is about $3.74 times 10^(-19)$ of the background $Lambda$ term.])

#bi([若拿未补偿的一阶粒子能量作分母，其 $h^2$ 项为 $epsilon(cal(H)^2+2n^2+u^2-1)/(2n^2 u^4)$。二阶连通项与它之比在 $u=2$ 约为 $2.29 times 10^(-9)$，晚期趋向 $zeta n^3 C_2/3 approx 2.69 times 10^(-6)$。这不是实测的宇宙丰度。],[For comparison the direct uncompensated occupation contributes $epsilon(cal(H)^2+2n^2+u^2-1)/(2n^2 u^4)$. The connected correction divided by this term is about $2.29 times 10^(-9)$ at $u=2$ and tends to $zeta n^3 C_2/3 approx 2.69 times 10^(-6)$. These are illustrative ratios, not measured cosmic abundances.])

#sub("暗物质和暗能量各缺什么","What the two dark-sector interpretations still need")

#bi([*暗物质。* 确实有系数为正、按 $u^(-3)$ 衰减的项。它必须足够大，还要在适当尺度上增长和聚集，并同时符合透镜与动力学。振荡场可以有压强支持的尺度，背景平均不足以证明聚集。#refc(11)],[*Dark matter.* Positive inverse-cube terms do occur. They must also have enough amplitude, grow and cluster on the right scales and agree with both lensing and dynamics. An oscillating field may have a pressure-supported scale. Background averaging cannot establish clustering.#refc(11)])

#bi([*暗能量。* 轻场可以带来非常接近 $-1$ 的正密度修正。这依赖场的质量，也依赖已经存在的正 $Lambda$。若要解释加速的来源，需要在不预放同样加速背景的模型里求出量级合适的解。本篇没有做到这一步。],[*Dark energy.* A light field gives a positive correction with a ratio close to $-1$. This depends on the field mass and a pre-existing positive $Lambda$. Explaining acceleration would require the right amplitude in a calculation without that acceleration already supplied. This model does not establish that.])
#panel[#bi([一句话概括这次计算。波留下的平均引力确实可以包含我们在找的幂次，有时连符号也对。但在这几个能算清楚的例子里，负压主要由原有的轻场提供，能像尘埃一样稀释的那部分又远远太小。],[The averaged response can contain the desired power of radius and sometimes even the desired sign. In these solvable examples the original light field supplies most of the negative pressure, and the dust-scaling correction is far too small.])]

#bi([本篇已检验理想光束。下一步可以在同一套初始数据上加一支长波密度扰动，同时检验物质增长和带有源选择的透镜统计。如果推算出的额外质量不能同时解释两者，即使背景的幂次完全吻合，也不足以把它当作暗物质。],[Having tested ideal beams, one could add a long density wave to the same initial data and compare structure growth with lensing including source selection. Even a perfect match of the background power would be insufficient if the inferred extra mass failed to explain both observables.])
#sec("27A",V,"会不会有一段时间，额外的引力突然很大？","Could feedback become large between the samples?")

#bi([回到 #j(11) 的三粒子例子。以普朗克能量 $1/ell_P$ 为单位，记过去单粒子能量为 $X=n ell_P/R$。设 $F_"conn"=zeta^2 N n^2 e/6$，$F_d$ 是上一页未补偿的一阶粒子能量。以 $F_d$ 作分母，问的是原有的一份粒子能量额外引出了多少平均引力。],[Return to the three-particle example of #j(11). Let $X=n ell_P/R$ denote the past energy per particle in Planck units. Set $F_"conn"=zeta^2 N n^2 e/6$ and let $F_d$ be the uncompensated first-order occupation term on the previous page. Dividing by $F_d$ measures how much extra mean gravity is produced per unit of direct particle energy.])
#panel[#bi([*整个未来的上界。* 在规定的二阶处方下，$F_"conn"/F_d$ 对 $u>1$ 严格递增，最大极限是 $2n C_2 X^2/(3pi)$。只看具有指定压强比的时段，能达到的上限更低。证明见 #j("31A")。],[*Bound over the whole future.* In the specified quadratic prescription $F_"conn"/F_d$ increases strictly for $u>1$, with supremum $2n C_2 X^2/(3pi)$. Restricting the pressure ratio gives much tighter bounds. See #j("31A") for the proof.])]
#tbl((1.6fr,1.2fr,1.4fr),[#bi("时段","Epoch")],[$op("sup") F_"conn"/(F_d X^2)$],[$R=10^6 ell_P$ #bi("时","") $op("sup") F_"conn"/F_d$],
[#bi("全部","All radii")],[2.558164],[$2.69 times 10^(-6)$],
[$abs(w)<0.05$],[0.00565104],[$5.94 times 10^(-9)$],
[$abs(w+1)<0.05$],[0.00107406],[$1.13 times 10^(-9)$])
#caption(bi([表中近似值取自同一条轨道，最右列用了 $X=0.001025$。最后两行是压强筛选，没有加入聚集条件。],[Rounded suprema along the same trajectory. The final column uses $X=0.001025$. The last two rows impose pressure tests only, with no clustering requirement.]))

#bi([若形式上让整个未来的上限达到 1，至少要 $X approx 0.6252$。这已经把单粒子能量推向普朗克尺度，不能据此预言真实的质量倍增。更重要的是，比例的最大值出现在 $w$ 已经趋近 $-1/3$ 的时候。],[Formally raising the all-time supremum to unity takes $X approx 0.6252$. A particle energy so near the Planck scale is poor grounds for a physical prediction of mass enhancement. Moreover, the largest ratios occur as $w$ tends to $-1/3$.])

#sub("再与宇宙学常数比较","Comparison with the cosmological constant")

#bi([背景中 $Lambda$ 给 $h^2$ 和 $dot.double(u)/u$ 各贡献 $1/2$。给压强乘上与 $F_"conn"$ 一样的因子，记为 $P_"conn"$。对所有 $u>1$，有],[The background $Lambda$ contributes $1/2$ to both $h^2$ and $dot.double(u)/u$. Let $P_"conn"$ be the pressure scaled in the same way as $F_"conn"$. For all $u>1$,])
$ frac(F_"conn",1/2)<1.176 times 10^(-6) X^4, quad
frac(abs(-(F_"conn"+3P_"conn")/2),1/2)<7.860 times 10^(-6) X^4. $
#proof([这些上界针对连通修正本身。不能把这里的分母换成 $h_0^2$。静态过去 $h_0^2$ 有二重零点，$F_"conn"$ 只有一重零点，相除会放大起点位移的影响。],[These bounds concern the connected correction. Replacing the denominator by $h_0^2$ is unsafe. It has a double zero in the static past while $F_"conn"$ has a simple zero, so their ratio magnifies the displacement of the starting radius.])

#sub("一个容易造成“放大”的分母","A denominator that can mimic amplification")

#bi([为了保持过去静态，添加粒子时还要减少辐射。若用两者抵消后净剩的一阶项 $F_m=F_d-epsilon/u^4$ 作分母，则 $F_"conn"/F_m$ 的上确界变为 $6647.44499X^2$，取在 $u -> 1^+$。同一示例在 $u=2$ 时，这个比值是 $0.001169$，而相对于原粒子能量只有 $2.29 times 10^(-9)$。],[Keeping the past static requires a reduction of radiation as particles are added. Dividing by the net first-order change $F_m=F_d-epsilon/u^4$ gives a supremum of $6647.44499X^2$ as $u -> 1^+$. At $u=2$ in the same example this ratio is $0.001169$, compared with $2.29 times 10^(-9)$ relative to the direct particle energy.])

#bi([在 $X approx 0.01227$，二阶连通项甚至可与这个净值同量级。此时应重新检验整个微扰展开。两笔大数相减，剩下的很小，粒子本身并未因此变重。],[At $X approx 0.01227$ the quadratic connected term can rival this residue. One would then need to reassess the perturbation series. A small difference between two large terms does not imply heavier particles.])

#sec(28,App,"有限耦合的晚期边界","The late boundary at finite coupling")

#bi([本节只取 #j(5) 的 $mu=1$。设 $s=1/u$，$Y=u y$ 为复数，$P=Y'$，$V=b'/s$。有 $s'=-h$。把 $h$ 当成约束确定的正根，得到],[For #j(5) at $mu=1$ only, put $s=1/u$, complex $Y=u y$, $P=Y'$ and $V=b'/s$. Then $s'=-h$. Taking the positive root of the constraint for $h$ gives])
$ D=frac(s^2,2n^2)[abs(s P-h Y)^2+(1+lambda s^2)abs(Y)^2], $
$ J=frac(s^2,2n^2)[abs(s P-h Y)^2-(1+lambda s^2/3)abs(Y)^2], $
$ Y_s=-P/h, quad P_s=frac(Y,h)[cal(K)+lambda+s^2V^2/4-frac(epsilon,2s^2)(D-3J)], $
$ b_s=-s V/h, quad s V_s=V-f, quad
 f=frac(2cal(K)_b-epsilon lambda_b s^2 abs(Y)^2/n^2,h). $

#bi([本页下标 $s$ 是导数。到 $u=2$ 后 $h^2>=1/2-s^2>=1/4$，因 $cal(K)<=1$ 且能量非负。最后一式的积分形式为],[Here a subscript $s$ is a derivative. Once $u=2$ is reached, $h^2>=1/2-s^2>=1/4$ since $cal(K)<=1$ and the energies are nonnegative. The last equation integrates to])
$ V(s)=frac(s,s_0)V(s_0)+s integral_s^(s_0) f(t) frac(dif t,t^2). $

#bi([积分核的总权不超过 1。在零耦合解附近，约束正根光滑，$f$ 对 $V$ 的依赖由 $s^4 V^2$ 带入。取充分小的终段，$f$ 对 $V$ 的 Lipschitz 常数小于 $1/2$。其余三个常微分方程的积分算子随段长缩小。于是可先消去 $V$，再作压缩迭代。由此在充分小耦合下，终点解对入口数据光滑。],[The integral kernel has mass at most one. Near zero coupling the positive root is smooth and $f$ depends on $V$ through $s^4 V^2$. On a short final interval the Lipschitz constant of $f$ in $V$ is below $1/2$. The remaining three integral operators shrink with interval length. Eliminate $V$ first, then iterate by contraction. This gives smooth dependence on entrance data down to the endpoint for sufficiently small coupling.])

#bi([令 $Y=A+s B+O(s^2)$，$b=b_infinity+O(s^2)$。由于 $h^2=1/2+O(s^2)$，两支之差为],[Write $Y=A+s B+O(s^2)$ and $b=b_infinity+O(s^2)$. Since $h^2=1/2+O(s^2)$, the difference is])
#small[$ F=[1-cal(K)(b_infinity)+frac(3epsilon,4n^2)Delta abs(A)^2] s^2
 +frac(2epsilon,n^2)Delta op("Re")(A^∗ B) s^3+O(s^4). $]
#proof([程序从 $u=2$ 接续，积分到 $s=10^(-7)$ 后用端点一阶 Taylor 修正。较大耦合的表格是数值结果，小耦合论证不提供它们的严格误差界。],[The code continues from $u=2$ to $s=10^(-7)$ and applies a first-order endpoint Taylor correction. Larger-coupling rows are numerical results. The local small-coupling argument supplies no certified error bound for them.])

#sub("场归一化为什么管不住三次项","Why normalisation leaves the cubic term free")

#bi([由 #j(5)，$op("Im")(Y^∗ P)=-n$。在 $s=0$ 有 $P=-B/sqrt(2)$，于是 $op("Im")(A^∗ B)=sqrt(2)n$。而上式的三次项取的是实部。即使每支都严格保持这个归一化，两支的三次项之差也可以非零。],[Section 5 gives $op("Im")(Y^∗ P)=-n$. At $s=0$, $P=-B/sqrt(2)$, so $op("Im")(A^∗ B)=sqrt(2)n$. The cubic term involves the real part. Two perfectly normalised solutions can therefore have different cubic coefficients.])

#sec(29,App,"把整个未来放进单位区间","Mapping the entire future to a unit interval")

#bi([为复算 #j(11)–#j(17)，用 $s=1/u$，$z=1-s$，$D=partial_eta/sqrt(2)=(z-z^2/2)partial_z$。设 $a=s^2$，$b=s(1-a)$，$c=(1-a)^2$，$w=sqrt(2)v$。本页的 $w$ 是速度变量。令 $q=Q_0+(1-a)/(2n)$。],[For §§11–17 take $s=1/u$, $z=1-s$ and $D=partial_eta/sqrt(2)=(z-z^2/2)partial_z$. Write $a=s^2$, $b=s(1-a)$, $c=(1-a)^2$ and $w=sqrt(2)v$. Here $w$ is a velocity variable. Set $q=Q_0+(1-a)/(2n)$.])
#small[$ D f &=frac(3b,2d) f + (L/2-3a/2-frac(9c,4d)) w +3b/2 (q/d-1/(2n)), \
 D w &= (a/d-1/3) f -frac(3b,2d) w + frac(a q,d), \
 p_s &= phi/s= [-s(q+f)+3/2 (1-a)w]/d, quad psi=s p_s+a S_0 . $]

#bi([将 #j(14) 的源化简，不再保留任何在未来端点发散的单项。],[Simplify the source in #j(14) to avoid any individually divergent late terms.])
$ J_r=(4n^2+2a)psi+2b w+c/n+[-1+(4-L/2)a-3a^2] S_0. $

#sub("消去张量方程表面上的奇点","Removing the apparent tensor singularity")

#bi([取 $Z=(partial_eta-u/sqrt(2))(u h_T)/sqrt(2)$。用 $u'=(u^2-1)/sqrt(2)$ 对其求导，两次代入张量方程，得到],[Set $Z=(partial_eta-u/sqrt(2))(u h_T)/sqrt(2)$. Differentiate using $u'=(u^2-1)/sqrt(2)$ and substitute the tensor equation twice to obtain])
$ D^2 Z+L/2 Z=(a-2)/n, quad h_T=frac(4a/n-2s D Z-Z,L+1/2), $
$ h_T'=s(2Z+h_T)/sqrt(2), quad D^2 r+2n^2 r=J_r/2. $

#bi([张量取 $J_r=h_T$。这说明 $h_T'=O(s)$，而 $D s -> -1/2$。对任一个二元系统 $D X=M(z)X+q(z)$ 作幂级数，系数递推为],[For tensors $J_r=h_T$. Thus $h_T'=O(s)$ while $D s -> -1/2$. For any two-component system $D X=M(z)X+q(z)$, series coefficients obey])
#panel[$ (j I-M_0)X_j=frac(j-1,2)X_(j-1)+sum_(m>=1) M_m X_(j-m)+q_j. $]

#bi([负下标作零。静态振子的非零纯虚本征值使每个 $j>=0$ 都可解。没有加入自由振荡，因而得到过去正则的那一支。],[Negative subscripts give zero. Nonzero imaginary eigenvalues at rest make every $j>=0$ solvable. This selects the regular past solution without free oscillations.])

#sec(30,App,"给 3,070 组角模式的截断误差设界","Bounding the angular-series truncation")

#bi([用 Arb 的实数球运算，448 位二进制精度。令 $J=288$，保留 $0<=j<J$。加权系数范数为 $norm(X)_R=sum_j norm(X_j)_2 R^j$，取 $R=1.05$。本页的 $R$ 是收敛估计用的权数。#refc(12)],[Use Arb real balls at 448-bit precision. Keep $0<=j<J=288$. The weighted coefficient norm is $norm(X)_R=sum_j norm(X_j)_2 R^j$ at $R=1.05$, a convergence weight here.#refc(12)])

#bi([声学变量缩放为 $(f,d w/(2 Omega))$，$Omega^2=(L-6)/6$。两个受迫振子用 $(omega y,D y)$，$omega$ 取各自的频率。这样 $M_0$ 为实反对称，$norm((j I-M_0)^(-1))_2<=1/j$。由 #j(29) 对各项取绝对值便有],[Scale the acoustic pair to $(f,d w/(2 Omega))$ where $Omega^2=(L-6)/6$. For each forced oscillator use $(omega y,D y)$ with its own frequency. Then $M_0$ is skew and $norm((j I-M_0)^(-1))_2<=1/j$. Taking absolute coefficients in #j(29) gives])
$ sum_(m>=1) norm(M_m)_2 R^m < 14, quad
 beta=R/2+14/J<0.574. $

#bi([例如声学矩阵的两项对角线之和至多 $3norm(b)_R/d$。另两项之和至多 $[(3/2)(2R+R^2)+9norm(c)_R/(4d)]2 Omega/d+(2R+R^2)/(2 Omega)$。取 $d>=5$ 即足够。],[For example the two acoustic diagonal entries together cost at most $3norm(b)_R/d$. The other entries cost at most $[(3/2)(2R+R^2)+9norm(c)_R/(4d)]2 Omega/d+(2R+R^2)/(2 Omega)$. Use $d>=5$.])

#bi([记尾和为 $T$，最后八项的加权和为 $L_8$。先在任意有限上限求和，再放开上限。负幂移位至多四位，故],[Let $T$ be the tail and $L_8$ the weighted sum in the last eight retained degrees. Sum first to an arbitrary finite cutoff and then let it grow. The recurrence shifts by at most four powers. Thus])
$ (1-beta) T <= beta L_8+frac(1,J)sum_(j>=J) norm(q_j)_2 R^j. $

#bi([程序逐项检验最后八个原始系数的绝对值都小于 $10^(-80)$。缩放因子小于 3000，$R^J<2 times 10^6$，所以 $L_8<6 times 10^(-70)$。首层强迫是低次多项式，尾和小于 $10^(-69)$。],[The code checks each of the last eight raw coefficients below $10^(-80)$ in magnitude. Scale factors are below 3000 with $R^J<2 times 10^6$, giving $L_8<6 times 10^(-70)$. First-level forcing is polynomial and the resulting tail is below $10^(-69)$.])

#bi([第二层 $J_r/2$ 从第一层取至多六位移位，乘子加权范数之和小于 $10^8$。代回不等式，所有进入密度的变量尾误差均小于 $10^(-61)$。这也保证了解在端点的解析性。],[Second-level forcing $J_r/2$ shifts at most six places with multiplier norm sum below $10^8$. Substitution bounds every profile tail entering the energy by $10^(-61)$. This also establishes analyticity at the endpoint.])

#sub("最高频率在哪里被消掉了","Where the large frequency went")

#bi([对 $(omega y,D y)$，常矩阵恰为 $omega$ 乘一个直角旋转矩阵。第 $j$ 项求逆时，两个奇异值都是 $1/sqrt(j^2+omega^2)$。若先把振荡器两式的右端各自取绝对值，大的频率会被误当作指数放大率。],[For $(omega y,D y)$ the constant matrix is $omega$ times a quarter-turn. Both singular values of the inverse at step $j$ are $1/sqrt(j^2+omega^2)$. Taking absolute values in the two equations before inversion would count rapid oscillation as exponential growth.])
#panel[#bi([用上面的数字可再验一步。$norm(b)_R<=2R+3R^2+R^3$，$norm(c)_R<=(2R+R^2)^2$。最小 $L=8$ 时，按元素绝对值求和已小于 14。随 $L$ 增大，$Omega/d$ 和 $1/Omega$ 都减小。],[As a check, $norm(b)_R<=2R+3R^2+R^3$ and $norm(c)_R<=(2R+R^2)^2$. Even the entrywise sum is below 14 at the minimum $L=8$. Both $Omega/d$ and $1/Omega$ decrease for larger $L$.])]

#sec(31,App,"如何确认没有第三次零压强","How to exclude a third zero")

#bi([记 $Y(z)=u^2 e$。对保留的多项式做完整乘法，不再截短乘积。由守恒式直接得到],[Let $Y(z)=u^2 e$. Multiply retained polynomials without truncating the products again. Conservation gives])
$ u^2 p_e=-(Y+s Y')/3, quad u^2(e+3p_e)=-s Y', quad
 (C_2,C_3,C_4)=(Y(1),-Y'(1),Y''(1)/2). $

#bi([本页撇对 $z$ 求导。对每个原始变量，程序另验保留部分的加权范数小于 $10^6$。用 $d,L<5 times 10^6$，$n<=1025$，$norm(s)_R=2.05$ 代入 #j(13) 和 #j(15)，每条 $u^2 E$ 对变量的加权 Lipschitz 常数可保守取 $10^15$。],[Here primes refer to $z$. Each retained profile is also checked to have weighted norm below $10^6$. With $d,L<5 times 10^6$, $n<=1025$ and $norm(s)_R=2.05$, substitution into §§13 and 15 bounds the weighted Lipschitz constant for one $u^2 E$ by $10^15$.])

#bi([例如将 $g$ 写为 $-(a w+b/(2n))/sqrt(2)$，把 $cal(H)phi$ 写成 $(1-a)p_s/sqrt(2)$。最高的系数来自 $2d psi^2$ 和 $a L w^2$。各项用 $norm(x y)<=norm(x)norm(y)$ 即可。权重绝对值之和小于 $10^13$，故 $Y$ 的尾误差低于 $10^(-33)$。],[For example write $g=-(a w+b/(2n))/sqrt(2)$ and $cal(H)phi=(1-a)p_s/sqrt(2)$. Large factors occur in $2d psi^2$ and $a L w^2$. Use $norm(x y)<=norm(x)norm(y)$ term by term. Total absolute weight is below $10^13$, leaving a tail below $10^(-33)$ for $Y$.])

#bi([由 Cauchy 估计，前三阶导数的误差分别乘不超过 $j!/(0.05)^j$。对实际用到的多项式和导数，额外加 $10^(-28)$ 的半径。$Y(0)=0$ 已知，除去一个 $z$ 只使加权系数范数减小。],[Cauchy estimates multiply derivative errors through order three by at most $j!/(0.05)^j$. Enlarge the required polynomial values and derivatives by radius $10^(-28)$. Removing the known zero at $z=0$ by division by $z$ only decreases the weighted norm.])

#sub("穷尽闭区间","Exhaust the closed interval")

#bi([先证 $Y/z>0$，再求 $u^2 p_e-w_∗ Y$ 的根。对区间 $I$ 和中点 $m$，测试 $f(m)+f'(I)(I-m)$。若不含零，排除该段。若 $f'(I)$ 定号，用两端符号判定零点个数。否则二分。单根夹到 $z$ 宽度 $2^(-84)$ 以内。],[First establish $Y/z>0$, then isolate the roots of $u^2 p_e-w_∗ Y$. For interval $I$ with centre $m$, test $f(m)+f'(I)(I-m)$. If zero is excluded, discard the interval. A signed derivative allows an endpoint sign test. Otherwise bisect. Each simple root is bracketed to width $2^(-84)$ in $z$.])
#proof([端点符号不确定、出现未分离的重根或尾界失败都会使程序终止报错。数值区间只保护所写方程的解，不能替代对物理假设的检验。],[Unresolved endpoint signs, unseparated multiple roots or failed tail bounds raise an error. These intervals enclose solutions of the stated equations. They do not quantify uncertainty in the modelling assumptions.])

#sub("两个可直接复核的区间","Two intervals to check")

#bi([把证书中的 $z$ 区间转回 $u=1/(1-z)$，再主动把两端向外舍入，得到],[Converting the certified brackets to $u=1/(1-z)$ and rounding outwards gives])
$ 1.62825131399 < u_1 < 1.62825131400, quad
36.34858657697 < u_2 < 36.34858657699. $

#bi([对 $e+3p_e$ 应先消去端点因子 $s$，即解 $Y'=0$。靠近 $s=0$ 时两项平衡给出 $u approx -2 C_4/C_3$。这解释了为什么那个极晚的根远在固定步长画图的范围之外。],[For $e+3p_e$ remove the endpoint factor $s$ before solving $Y'=0$. Balancing the first two surviving terms near $s=0$ gives $u approx -2 C_4/C_3$. This explains the extremely late root well beyond the range of a fixed plot.])
#sec("31A",App,"全程振幅上界的算法与证明","Proof of the bounds over all radii")

#bi([沿用 #j(31) 的 $Y=u^2e$，撇仍对 $z$ 求导。令 $s=1-z$，$n=1025$。把 #j(27) 中 $cal(H)$ 写成 $(1-s^2)/(sqrt(2)s)$，未扣辐射补偿的粒子能量就有],[Keep $Y=u^2 e$ and primes with respect to $z$ as in #j(31). Put $s=1-z$, $n=1025$. Substituting $cal(H)=(1-s^2)/(sqrt(2)s)$ into #j(27) gives the uncompensated one-body term])
$ F_d=epsilon s^2 W, quad W=frac(3+4(n^2-1)s^2+s^4,4n^2), quad
frac(F_"conn",F_d X^2)=frac(Y,2pi n W). $

#bi([因为 $W>0$，求比值的单调性只需检验 $M=W Y'-W' Y$。对 $M$ 进行上一页的全区间符号检验。两端都为正，内部没有根。未来端点很小，约为 $1.32 times 10^(-18)$，由 $-3C_3/(4n^2)$ 给出。],[Since $W>0$, monotonicity reduces to the sign of $M=W Y'-W' Y$. The previous interval algorithm applied to $M$ gives positive endpoint values and no interior roots. The future value is very small, about $1.32 times 10^(-18)$, given by $-3C_3/(4n^2)$.])

#bi([所以每个压强筛选的上确界只需在最右端取极限。两个端点分别为 $u approx 42.2409591$ 和 $1.2275800$。这一步没有对不等距的采样点插值。],[For each pressure band take the limit at its rightmost endpoint. These occur at $u approx 42.2409591$ and $1.2275800$, respectively. This requires no interpolation of the sampled trajectory.])

#sub("密度与加速度的极值","Extrema of density and acceleration")
$ e'=s(s Y'-2Y), quad A=e+3p_e=-s^3 Y', quad A'=s^2(3Y'-s Y''). $

#bi([在开区间内，密度导数只有一个根，正好是 $w=-1$ 那一点。峰值 $e=3.0474003073…$。$A'$ 除以 $s^2$ 有两个零点。把端点也列入比较，得到],[The density has a single interior stationary point at $w=-1$, a maximum of $3.0474003073…$. After division by $s^2$ the derivative of $A$ has two zeros. Including the endpoints gives])
#tbl((1.2fr,1fr,1fr,1.3fr,.75fr),[$u$],[1],[1.67809],[$2.218 times 10^13$],[$infinity$],
[$A$],[−40.74842],[+1.75979],[$-4.24 times 10^(-53)$],[0])

#bi([于是 $F_"conn"/(1/2)=4N X^4 e/(3pi^2 n^2)$，加速度的对应绝对比值为 $2N X^4 abs(A)/(3pi^2 n^2)$。代入极值得 #j("27A") 的上界。],[Thus $F_"conn"/(1/2)=4N X^4 e/(3pi^2 n^2)$ and the absolute acceleration ratio is $2N X^4 abs(A)/(3pi^2 n^2)$. Substitution gives #j("27A").])
#proof([在 $0<=z<=1$，$W,abs(W'),abs(W'')$ 分别不超过 1、2、3。$M'=W Y''-W'' Y$，而 $(3Y'-s Y'')'=4Y''-s Y'''$。由 #j(31) 的 Cauchy 估计，原来的 $10^(-28)$ 误差半径也覆盖这些检验。],[On $0<=z<=1$ the bounds on $W,abs(W'),abs(W'')$ are 1, 2 and 3. We have $M'=W Y''-W'' Y$ and $(3Y'-s Y'')'=4Y''-s Y'''$. The Cauchy estimates of #j(31) keep these tests within the original $10^(-28)$ radius.])

#sub("初始条件抵消之后","After first-order compensation")

#bi([静态匹配留下 $W-s^2=(1-s^2)(3-s^2)/(4n^2)$。分子分母都有一个 $z$，先约去它再计算。记 $U=Y/z$ 与 $V=(1+s)(3-s^2)$。],[Static matching leaves $W-s^2=(1-s^2)(3-s^2)/(4n^2)$. Cancel the common zero at the origin before computing the ratio. Write $U=Y/z$ and $V=(1+s)(3-s^2)$.])
$ frac(F_"conn",F_m X^2)=frac(2n,pi)frac(U,V), quad
lim_(z -> 0^+)frac(F_"conn",F_m X^2)=-frac(3n p_e(1),2pi). $

#bi([此处 $p_e(1)$ 取 $u=1$。$V U'-V' U$ 从负变正，全区间仅有一个零点，在 $u approx 1.665 times 10^13$。故最大极限取两端中较大者，即上式的起点值。$V$ 及其前两阶导数的绝对值至多 8，仍适用相同误差半径。],[Here $p_e(1)$ refers to $u=1$. The sign of $V U'-V' U$ changes from negative to positive at its only root, $u approx 1.665 times 10^13$. Compare the two endpoints to obtain the initial supremum above. The absolute values of $V$ and its first two derivatives are at most 8, so the same error radius suffices.])

#sec(32,App,"逐点解的相位与静态初值","Phases and stationary data for the local solution")

#bi([本节给出 #j(20) 的场递推。用 $[zeta^j]$ 取幂级数系数，$[F]_l=⟨U_l F⟩_0$ 取空间模式。将 #j(19) 的第一式左端去掉整体相位，记为 $cal(L)$。对 $j=1,2$ 依次作下列操作。],[Here is the field recursion for #j(20). Let $[zeta^j]$ extract a series coefficient and $[F]_l=⟨U_l F⟩_0$ a spatial mode. Strip the overall phase off the first left side of #j(19) and denote the result by $cal(L)$. For $j=1,2$ in order, set])
$ S_j=-[zeta^j] cal(L)|_(R_j=delta_j=0), quad K=k(k+2), $
$ R_(j,l)''-2"i"n R_(j,l)'+(l(l+2)-K)R_(j,l)=[S_j]_l+2n delta_j delta_(l k). $

#bi([例如代入 $M=c''+2cal(H)c'-2u^2 c$ 可得],[For example, with $M=c''+2cal(H)c'-2u^2 c$, the first source is])
#small[$ S_1 &=[M-2u^2 phi-2K(psi+phi)]W+nabla(phi-psi) dot nabla W \
 & quad -(3psi'+phi')("i"n+cal(H))W . $]

#bi([静态过去取 $delta_j=-[S_j]_(k,s)/(2n)$。这消除了同壳共振。对 $l!=k$，静态初值就是源除以 $l(l+2)-K$。令各模式初始导数为零。共振方向剩余的实常数由归一化固定，虚常数用共同相位固定。],[Choose $delta_j=-[S_j]_(k,s)/(2n)$ in the static past to remove same-shell resonance. For $l!=k$ the stationary value is the source divided by $l(l+2)-K$. Take zero initial derivatives. The resonant real constant is fixed by normalisation and its imaginary part by a common phase.])
#panel[$ -op("Im")⟨e^(-3Psi-Phi) X^∗ X'⟩_0=n. $]

#bi([例如 $R_(1,k,s)=[⟨(3psi+phi)W^2⟩_(0,s)-delta_1/n]/2$。在二阶用同一个公式抽取系数。空间势的一切偶数非均匀阶都有静态逆算子，因为 #j(20) 左边静态的系数 $L/3-2>0$。],[For instance $R_(1,k,s)=[⟨(3psi+phi)W^2⟩_(0,s)-delta_1/n]/2$. At second order extract a coefficient of the same norm identity. Every nonuniform even spatial potential has a stationary inverse since the static coefficient $L/3-2$ in #j(20) is positive.])
#tbl((.7fr,1.4fr,1.4fr,1.3fr),[$k$],[$delta_1$],[$delta_2$],[$cal(R)_2$],
[2],[−14.5987654],[−457.522146],[9.73251029],
[4],[−47.6667267],[−2574.15191],[31.7778178])
#caption(bi([最后一列为 $cal(R)=1-(4n/3)zeta+cal(R)_2 zeta^2+…$ 的系数。],[The final column is defined by $cal(R)=1-(4n/3)zeta+cal(R)_2 zeta^2+…$.]))

#sub("展开归一化，再做一次检查","Expanding the norm as a check")

#bi([令 $A=3psi+phi$，下式中各量取静态值，$R_1,R_2$ 已选为实。定义 $D_1=delta_1 W^2+2n W R_1$，直接展开积分可得],[At the stationary endpoint let $A=3psi+phi$ and choose real $R_1,R_2$. With $D_1=delta_1 W^2+2n W R_1$, expansion of the integral gives])
#small[$ 2n R_(2,k,s) = -⟨delta_2 W^2+2delta_1 W R_1+n R_1^2-A D_1+(A^2/2-3p-q)n W^2⟩_0. $]

#bi([传播到任意时刻，重新代入含导数的原积分。漏掉相位改正、体积因子或势的均匀项都会破坏这个检验。],[At a later time use the original charge including derivatives. This is sensitive to the frequency shifts, the proper volume and the invariant parts of the potentials.])

#sec(33,App,"体积时间、辐射与独立积分","Volume time, radiation and the independent integral")

#bi([沿用 #j(20) 中 $T_ell$ 的定义。令 $H=cal(H)$ 只表示背景共形膨胀率。取迹方程的均匀部分，得到],[Use the $T_ell$ of #j(20) and let $H=cal(H)$ denote just the background conformal rate. The trace monopole is])
$ d''+2H d'-2u^2 d=S_d=-T_0/3+p_0''+3H p_0'-2p_0+H q_0'+2(u^2-1)q_0. $

#bi([因为 $H$ 是齐次解，取 $J=H d'-H'd$ 就有 $J'+2H J=H S_d$。静态端取 $J_s=0$，$d_s=-S_(d,s)/2$。用 $(d/H)'=J/H^2$ 恢复 $d$，约定 $d(2)=0$ 只确定共同时间平移。],[Since $H$ solves the homogeneous equation, $J=H d'-H'd$ obeys $J'+2H J=H S_d$. Take $J_s=0$ and $d_s=-S_(d,s)/2$. Recover $d$ from $(d/H)'=J/H^2$. Choosing $d(2)=0$ only fixes a time translation.])

#bi([将局部 $h^2$ 与背景 $h_0^2$ 和一阶改正都换到相同的 $bar(u)$。记 $a=u^(-2)$，二阶差除以 $zeta^2$ 为],[Re-express the local $h^2$, background $h_0^2$ and first correction at a common $bar(u)$. Writing $a=u^(-2)$, the second difference divided by $zeta^2$ is])
#small[$ a[2J+(c')^2-4H c'c+2H^2c^2]-(4a^2-2a)c^2+frac(6a-16a^2+6a^3,6n)c. $]

#sub("再用积分法，不使用局部二阶解","Integrated route with no local second-order profiles")

#bi([令 $Y$ 是均匀支上 $abs(u y)$ 对 $epsilon$ 的一阶变化，$F_1$ 是同支 $h^2$ 的一阶系数。由 #j(5) 在 $b=0$ 直接得到],[Let $Y$ be the first variation of $abs(u y)$ on the isotropic branch in $epsilon$, with $F_1$ the corresponding first coefficient of $h^2$. From #j(5) at $b=0$,])
$ Y''+4n^2 Y=(3-a^2)/(4n^2), quad Y_s=1/(8n^4), quad
 F_1=frac(3a-4a^2+a^3,4n^2), $
$ F_(2,0)=frac(a^2,8n^4)+frac(a^2,2n^2)[-2H Y'+2(H^2+u^2-1)Y+u^2 F_1]. $

#bi([加上非均匀部分得到 $(2n/3)^2 F_(2,0)+sum_(ell=2,4,…,2k) E_ell/6$，与上面的局部结果比较。这里每个 $U_ell$ 的重叠都是 1。均匀辐射常数的二阶项 $epsilon^2/(4n^4)$ 已在 $F_(2,0)$ 中。],[Compare the local answer to $(2n/3)^2 F_(2,0)+sum_(ell=2,4,…,2k) E_ell/6$. Each $U_ell$ overlap is one. The homogeneous radiation adjustment $epsilon^2/(4n^4)$ is included in $F_(2,0)$.])
#proof([约束给的是辐射的法向量。以 $Gamma^2=(1-v^2)^(-1)$ 代入 $cal(E)_r=(4Gamma^2-1)cal(P)_r$、$j_i=4cal(P)_r Gamma^2 v_i$，按阶反解即可。程序还检验 $nabla_a(rho_r^(3/4) U^a)=0$ 和 $rho_r^(1/4)U_a$ 的旋度为零。],[The constraints give normal radiation variables. Invert $cal(E)_r=(4Gamma^2-1)cal(P)_r$ and $j_i=4cal(P)_r Gamma^2 v_i$ order by order. The code also checks $nabla_a(rho_r^(3/4) U^a)=0$ and zero curl of $rho_r^(1/4)U_a$.])

#sub("不使用微扰也能反解辐射","An exact algebraic inversion for radiation")

#bi([令 $j^2=e^(2Psi)(1-x^2) j_(r,x)^2$。由 $j^2=(cal(E)_r+cal(P)_r)(cal(E)_r-3cal(P)_r)$，取连续接到静止流体的那一根。],[Put $j^2=e^(2Psi)(1-x^2) j_(r,x)^2$. The identity $j^2=(cal(E)_r+cal(P)_r)(cal(E)_r-3cal(P)_r)$ gives the branch continuous at rest,])
$ cal(P)_r=frac(sqrt(4cal(E)_r^2-3j^2)-cal(E)_r,3), quad v_x=frac(j_(r,x),cal(E)_r+cal(P)_r). $

#bi([静止系密度的同单位读数为 $cal(E)_r-3 j^2/(4cal(E)_r)+O(j^4)$。这一步解释了为什么约束给出的能量不能直接代入熵。],[In the same units the rest density is $cal(E)_r-3j^2/(4cal(E)_r)+O(j^4)$. This accounts for the velocity correction before computing entropy.])

#sec(34,App,"不跟踪相位，重新算质量实验","Recompute the mass test without following phases")

#bi([为独立检验 #j(25) 的符号，改用场的实二次矩。限于 $k=2,K=8$。记复振幅 $Y=u y_0$，$s=1/u$，$a=s^2$，$D=partial_eta/sqrt(2)$，$D_s=s D$。定义],[Check the signs in #j(25) independently using real quadratic moments. Take $k=2,K=8$, complex $Y=u y_0$, $s=1/u$, $a=s^2$, $D=partial_eta/sqrt(2)$ and $D_s=s D$. Define])
$ (A,P,Q)=(abs(Y)^2,op("Re")(Y^∗ D_s Y),abs(D_s Y)^2), quad V=D_s B, $
$ beta=(1-a)/2, quad L=(mu^2-1+9a)/2. $

#bi([以 $(C,U,W)$ 表示因角本征值变化所产生的 $(A,P,Q)$ 一阶差，除以 $epsilon$。恒等式 $D_s^2 Y=-beta D_s Y-L Y$ 给出三组按顺序可解的方程。],[Let $(C,U,W)$ be the first difference of $(A,P,Q)$ induced by the eigenvalue perturbation, divided by $epsilon$. The identity $D_s^2 Y=-beta D_s Y-L Y$ yields three successively solvable blocks.])
#small[$ M(A,P,Q)&=(2P,Q-beta P-L A,-2beta Q-2L P), \
 D_s(A,P,Q)&=M(A,P,Q), \
 D_s(B,V)&=(V,-3beta V-4a B-frac(K a^2 A,2n^2)), \
 D_s(C,U,W)&=M(C,U,W)-K a B(0,A/2,P). $]

#bi([过去初值依次为 $(1,0,n^2/2)$、$(-c_b,0)$ 和 $(4c_b^2,0,-2n^2 c_b^2)$。在每一步令 $s=s_0(1-w)$，所以 $D_s=beta(1-w)partial_w$。系数都是低次多项式。全程使用 896 位实数球运算。],[The respective past values are $(1,0,n^2/2)$, $(-c_b,0)$ and $(4c_b^2,0,-2n^2 c_b^2)$. Within a step set $s=s_0(1-w)$, so $D_s=beta(1-w)partial_w$ with polynomial coefficients. Use 896-bit ball arithmetic throughout.])

#sub("第一步从奇点出发","The initial singular step")

#bi([从 $s_0=1$ 到 $s=1/2$。对三元组作缩放 $(n^2 A/2,n P,Q)$，另取 $(2B,V)$。在 $w=0$ 各自的生成矩阵反对称。除去 $(1-w)(1-w/2)$ 后左侧是 $w partial_w$。第 $j>=1$ 项的逆算子范数至多 $1/j$。],[Go from $s_0=1$ to $s=1/2$. Rescale each triple as $(n^2 A/2,n P,Q)$ and the pair as $(2B,V)$. Each diagonal generator is skew at $w=0$. Divide by $(1-w)(1-w/2)$ to obtain $w partial_w$ on the left. The inverse at degree $j>=1$ has norm at most $1/j$.])
#proof([这些矩是复解的经典二次积。此处的二次矩与 #j(10) 的量子数协方差有不同的定义。],[These moments are classical bilinear products of a complex solution. They are distinct from the number covariance in #j(10).])

#sub("不跟踪相位，仍有相位的约束","Phase information that survives the change of variables")

#bi([将三元组的第二行乘 $-2P$，与其余两行按乘积法则相加。$L$ 完全消去，得到 $D_s(A Q-P^2)=-2beta(A Q-P^2)$。由于 $D_s s=-beta s$，有],[Differentiate the determinant of the moment matrix. The $L$ terms cancel to give $D_s(A Q-P^2)=-2beta(A Q-P^2)$. As $D_s s=-beta s$, this implies])
$ A Q-P^2=n^2 s^2/2, quad C Q+A W-2P U=0. $

#bi([第二式取相同归一化下的变分。这是从实矩重新读出的场守恒量。它还检查了源中 $A/2$ 的因子。],[The second identity varies the first at fixed normalisation. This recovery of the field charge from real moments also checks the factor of one half in the forcing.])

#sec(35,App,"控制从过去到极晚期的数值传播","Controlling propagation from the past")

#bi([沿用 #j(30) 加权范数，改取半径 $4/5$。$norm(a)<=3.24$，$norm(beta)<=1.12$，$norm(L)<=15.36$，除法因子倒数范数至多 $25/3$。用 #j(34) 的缩放，三块的非常数矩阵范数和分别小于 $300,110,300$。从第一块到第二块的强迫乘子小于 12，最后的双线性乘子小于 100。],[Use the #j(30) norm at radius $4/5$. Then $norm(a)<=3.24$, $norm(beta)<=1.12$, $norm(L)<=15.36$ and the reciprocal division factor has norm at most $25/3$. With the scaling of #j(34), the nonconstant matrix norms are below $300,110,300$ respectively. The second-block forcing multiplier is below 12 and the last bilinear multiplier below 100.])

#bi([程序核对每个原始分量前 768 项的范数小于 $10^5$，故每个缩放块的前缀小于 $10^6$。令三块总范数为 $A_∗,B_∗,C_∗$。逐块求和，得到],[The first 768 terms in each raw component have checked norm below $10^5$, so each scaled prefix is below $10^6$. For the full block norms $A_∗,B_∗,C_∗$ sum the recurrences successively.])
$ 768(A_∗-10^6)&<=300 A_∗, \
 768(B_∗-10^6)&<=110 B_∗+12 A_∗, \
 768(C_∗-10^6)&<=300 C_∗+100 A_∗ B_∗. $

#bi([先用于有限部分和再取上限。全部小于 $10^16$，在 $w=1/2$ 遗漏部分至多 $10^16(5/8)^768$。],[Apply these bounds to finite sums first. All norms are below $10^16$, so the omitted tail at $w=1/2$ is at most $10^16(5/8)^768$.])

#sub("后续的常规步","Regular steps after the singular start")

#bi([每步 $w$ 从 0 到 $1/4$，在复圆盘 $abs(w)<=r=1/2$ 上估计。置 $a_m=s_0^2 (1+r)^2$，$b_m=(1+a_m)/2$，$l_m=(abs(mu^2-1)+9a_m)/2$，$q=2/[(1-a_m)(1-r)]$。矩阵无穷范数界为],[Step from zero to $w=1/4$, bounding the complex disc $abs(w)<=r=1/2$. Put $a_m=s_0^2 (1+r)^2$, $b_m=(1+a_m)/2$, $l_m=(abs(mu^2-1)+9a_m)/2$ and $q=2/[(1-a_m)(1-r)]$. Bounds in maximum norm are])
$ m_A=q(2+2b_m+2l_m), quad m_B=q(1+3b_m+4a_m). $
#small[$ A_m &= A_0 e^(m_A r), quad B_m=(B_0+r q K a_m^2 A_m/(2n^2)) e^(m_B r), \
 C_m &=(C_0+r q K a_m A_m B_m)e^(m_A r). $]

#bi([这里下标 0 是入口最大绝对值。沿半径积分的增长界给出上述三个上界。取最大值 $M$，保留 $N$ 项后的误差至多 $2M 2^(-N)$。前三步用 688 项，随后每步 480 项。],[Subscript zero gives entrance maxima. Integration along each radius gives the three bounds. With $M$ their maximum, retaining $N$ terms leaves error at most $2M 2^(-N)$. Use 688 terms in each of the first three steps and 480 thereafter.])
#panel[#bi([第一步的理论截断误差小于 $1.73 times 10^(-141)$。这只是一步的局部误差。程序把每一步的余项直接加进下一步的入口区间。主表用 112 个常规步，变号检验用 116 个。],[The first truncation error is below $1.73 times 10^(-141)$. This is a local bound for one step. At every step the remainder enters the interval data of the following step. We use 112 regular steps for the main table and 116 for the sign test.])]

#bi([步长减半常用来查错，但两个积分可能都没有跨过一个极慢的过渡区。下一页处理的是从最后一个步点到无穷远的遗漏量。],[Step refinement can detect integration errors while still missing a long transient beyond both endpoints. The next section controls the entire remaining interval.])

#sec(36,App,"用有限终点夹住无限远的答案","Bounding infinity from a finite endpoint")

#bi([剩下的是 $t=ln u>=t_0$，其中 $e^(-t_0)=(3/4)^N/2$。$N$ 为常规步数。令 $p$ 为 #j(24) 中的慢指数，重场取 $3/2$。用 $X=u^p y_0$ 和 $partial_t X$ 重新构造 #j(34) 的三元组及其一阶变化，另取 $(B,partial_t B)$。],[It remains to enclose $t=ln u>=t_0$ with $e^(-t_0)=(3/4)^N/2$. Here $N$ counts regular steps. Use the slow exponent $p$ of #j(24), or $3/2$ for heavy fields. Rebuild both moment triples in #j(34) with $X=u^p y_0$ and $partial_t X$, adjoining $(B,partial_t B)$.])
$ X=u^(p-1)Y, quad partial_t X=u^(p-1)[(p-1)Y+2 D_s Y/(1-a)]. $

#bi([记 $D=3-2p$，$omega^2=max(0,2mu^2-9/4)$。极限场方程是 $X_(t t)+D X_t+omega^2 X=0$。精确阻尼多出 $j=2a/(1-a)$，频率平方多出 $-p j+[K a+mu^2 a(2-a)]/h_0^2$。形变强迫含 $K a B/h_0^2$。],[Set $D=3-2p$ and $omega^2=max(0,2mu^2-9/4)$. The limiting field equation is $X_(t t)+D X_t+omega^2 X=0$. The exact damping adds $j=2a/(1-a)$ and the frequency squared adds $-p j+[K a+mu^2 a(2-a)]/h_0^2$. The shape forcing contains $K a B/h_0^2$.])

#bi([对表内质量，设八个分量的绝对值和 1 中最大者为 $M$。由这些系数与形变方程，常系数系统外的余项至多 $256 e^(-2t)M^2$。极限系统的传播范数可取],[For the masses in the table take $M$ to be the maximum of one and all eight absolute components. These coefficients and the shape equation bound the nonlinear remainder by $256 e^(-2t) M^2$. The limiting evolution has norm bounded by])
$ k_∗=max(2, cases((1+1/D)^2 & D>0, (1+max(omega,1/omega))^2 & omega>0)). $

#bi([设 $M_0=M(t_0)$。若 $M<=2k_∗ M_0$，变常数积分至多给出 $delta=512 k_∗^3 M_0^2 e^(-2t_0)$。程序验证 $delta<k_∗ M_0$，因此连续性使原来的界一直成立。],[Let $M_0=M(t_0)$. Assuming $M<=2k_∗ M_0$, variation of constants bounds the accumulated error by $delta=512 k_∗^3 M_0^2 e^(-2t_0)$. The code checks $delta<k_∗ M_0$, closing the estimate by continuity.])
#panel[#bi([对新三元组 $(A,P,Q)$，轻场的极限是 $A+2P/D+Q/D^2$，重场的周期均值是 $(A+Q/omega^2)/2$。对其变分同样处理。形状则取 $B+B_t/3$。三类结果都加上半径 $delta$。],[For either rescaled triple $(A,P,Q)$, the light limit is $A+2P/D+Q/D^2$ and the heavy cycle mean is $(A+Q/omega^2)/2$. Use $B+B_t/3$ for the shape. Enlarge each result by $delta$.])]
#proof([这些都是有界极限传播的分量或其周期平均。余项可积，故可以先截断 Duhamel 积分，对有限部分取极限或整周期平均，再用上界压住剩余部分。],[These are components or cycle means of the bounded limiting flow. The forcing is integrable. Truncate the Duhamel integral first, take limits or cycle averages on the finite part and bound the rest.])

#sub("变号的区间能缩到多小","Bracketing a change of sign")

#bi([取 $N=116$。两端的 $D_2$ 依次落在 $(-4.279,-4.278)times 10^(-13)$ 与 $(6.420,6.421)times 10^(-13)$。故重场周期平均的二阶系数至少有一个零点满足],[With $N=116$ the two endpoint values of $D_2$ lie in $(-4.279,-4.278)times 10^(-13)$ and $(6.420,6.421)times 10^(-13)$ respectively. The heavy-field cycle mean has at least one zero in])
$ 1.509732<mu_∗<1.509734. $

#bi([在此闭段 $omega$ 远离零。有限时间解连续依赖质量。依次对场、形变和场变分使用有界传播子与可积余项，三组解在此段上一致有界。故周期平均的极限也连续。不能由此推出零点唯一，或总引力变号。],[Here $omega$ stays away from zero. Finite-time solutions depend continuously on mass. Bounded propagators and integrable corrections give uniform bounds successively for the field, shape and field variation. Thus the limiting mean is continuous. Neither uniqueness nor a sign change of total gravity follows.])

#sec(37,App,"两套归一化怎样对上","Matching the two normalisations")

#bi([文中有两种容易混淆的“二阶”。一个是微扰参数的平方，另一个是谐波的角阶数 $ell=2$。本页把 #j(6) 的轴向响应与 #j(12) 的单条二阶张量谐波对在一起，全部用 $mu=1$。],[Two uses of order can cause confusion. A quadratic perturbation is second order in coupling. A degree-two tensor harmonic carries angular label $ell=2$. Here we match the axial variation of #j(6) to one degree-two harmonic in #j(12), with $mu=1$.])

#bi([令 $K=k(k+2)$，$n=k+1$。把两个引力驱动和两个场驱动逐个比较。与 #j(6) 同符号的 $B,Z$ 分别满足],[Set $K=k(k+2)$ and $n=k+1$. Comparing the two gravitational forcings and then the two material forcings gives, for the $B,Z$ of #j(6),])
$ B=-frac(K,4n) h_T, quad Z=frac(K^2,4n) r. $

#bi([第一式来自 $4/n$ 与 $-K/n^2$ 的比值。把它代入 $Z''+4n^2 Z=-K B$ 立刻得到第二式。代回能量及初值，可得],[The first relation is the ratio of the sources $-K/n^2$ and $4/n$. Insert it in $Z''+4n^2 Z=-K B$ to get the second. Both energies and their static data now give])
#panel[$ (F_2,P_2)_"axis"=frac(K^2,16n^2)(E,P)_(T,ell=2). $]

#bi([对 $k=2$，乘数为 $4/9$。在晚期，每单位 $epsilon^2$ 的轴向系数可拆为],[At $k=2$ the factor is $4/9$. At late times the axial coefficient per $epsilon^2$ splits into])
$ C_(2,g)=0.000402795962, quad C_(2,phi)=0.000390653939, $
$ C_3=0.0001243944. $

#bi([即使同为 $-1/3$，这里的场反应和几何项量级相当。在原高频叠加里，场的晚期改变量小得多。只报告一个压强比会把这一差别完全抹掉。],[Here the field and geometric terms have comparable magnitude despite sharing the same ratio $-1/3$. The original high-frequency superposition has a much smaller material correction at late times. Reporting only a pressure ratio hides that difference.])

#sub("再改一次相位，检验协方差","A separate phase test of the covariance")

#bi([回到上篇 §22A 的两粒子态。按其记号，四条线在除以 $N x=18$ 之前的权重为],[Returning to the distinct two-particle state of §22A in the previous note, the four weights before division by $N x=18$ are])
$ (6,52/5,40,320/3)+cos theta (1/2,11/10,-14/3,32/3). $

#bi([依次为标量 2、标量 4、向量 3、张量 2。相位取 $pi$ 与 0，合计 $C_2$ 分别为 0.02088849 与 0.02546329。两者的 $C_3$ 都为负。该态的构造和 #j(8) 不同。],[In order these are scalar 2, scalar 4, vector 3 and tensor 2. At phases $pi$ and zero, total $C_2$ is 0.02088849 and 0.02546329 respectively. Both have negative $C_3$. This state is different from the one in #j(8).])
#sec("37A",App,"光束面积的四元数推导","Beam area from the group-valued light path")

#bi([用 #j("26B") 的记号，另记 $n=p_o/norm(p_o)$，$c=n dot i_3$。取观测点为单位四元数。设 $Z=c integral_(eta_e)^(eta_o) j/d dif eta$。反向积分的发射位置为],[Keep the notation of #j("26B") and write $n=p_o/norm(p_o)$, $c=n dot i_3$. Place the observer at the quaternion identity. Put $Z=c integral_(eta_e)^(eta_o) j/d dif eta$. The emission position is])
$ g_e= exp(-n Theta) exp(-i_3 Z). $

#bi([对积分下限求导，在左不变标架中，第一个因子的方向绕第三轴旋转，第三分量为 $c$ 不变。所得速度为 $M^(-1)p/E$，动量满足 #j("9D") 的转动方程，接收端条件也相同。这里 $Z$ 表示旋转角。],[Differentiate in the lower limit. In the body frame the direction from the first factor rotates about axis three with third component $c$ fixed. The velocity is $M^(-1)p/E$ and the momentum satisfies the rotation equation in #j("9D") with the same reception data. Here $Z$ denotes a rotation angle.])

#sub("先在固定发射时刻取方向导数","Differentiate at fixed emission time")
$ partial_c Z=L, quad partial_c Theta=-c L. $

#bi([令 $n$ 的球坐标为 $theta,phi$，$c=cos theta$，$w=sin theta$。对 $g_1=exp(-n Theta)$，有],[Let $theta,phi$ be polar angles of $n$, $c=cos theta$, $w=sin theta$. For $g_1=exp(-n Theta)$,])
$ g_1^(-1)dif g_1=-n dif Theta-sin Theta cos Theta dif n-sin^2 Theta n times dif n. $

#bi([在两个方向导数中同时撤销绕三轴的转动。第二因子再减去 $i_3 dif Z$。令 $s=sin Theta,C=cos Theta$，两条变化向量沿 $n$ 的分量消失，其余部分为],[Undo the same axial rotation in both derivatives. The second factor subtracts $i_3 dif Z$. With $s=sin Theta,C=cos Theta$, the two variations lose their components along $n$ and reduce to])
$ U_theta=-(s C+w^2 L)e_theta-s^2 e_phi, quad
 U_phi=w(s^2 e_theta-s C e_phi). $

#bi([叉乘给出 $w s(s+w^2 L C)n$。因为 $det M=1$，源屏幕上的面积要与单位光速做三重积。单位光速沿 $n$ 的分量为 $d_e$。还需要把动量方向换成真正的观测方向。],[The cross product is $w s(s+w^2 L C)n$. As $det M=1$, the screen area uses the triple product with the unit ray velocity. Its component along $n$ is $d_e$. It remains to convert momentum directions to observed directions.])

#sub("为什么接收端有三次方","Why the observer contributes a cube")

#bi([记 $W^2=e^(-b_o)(1-xi^2)+e^(2b_o)xi^2$。由 #j("26B")，$c=e^(b_o)xi/W$，代回 $d_o$ 得 $d_o W=1$。方位角不变，因此],[Put $W^2=e^(-b_o)(1-xi^2)+e^(2b_o)xi^2$. From #j("26B") we have $c=e^(b_o)xi/W$ and substitution gives $d_o W=1$. The azimuth is unchanged, hence])
$ frac(abs(dif c) dif phi,abs(dif xi) dif phi)=frac(e^(b_o)e^(-b_o),W^3)=d_o^3. $

#bi([把源面积乘回 $(R u_e)^2$、除以观测立体角就得到距离平方。极点处用连续极限。],[Restore the area factor $(R u_e)^2$ at the source and divide by observed solid angle to obtain the squared distance. Take the continuous limit at either pole.])
#proof([若邻近光线到达同一红移的时刻不同，连接向量多出沿光线的分量，投到源屏幕后为零。中心光线仍须在各自方向对应的发射时刻求值。数值复核取中心光线和两个正交天空方向上各 $±h,±2h$ 的邻线，$h=0.001$ 弧度。],[Changing the neighbouring emission time to keep redshift fixed adds a tangent component removed by screen projection. The central ray must still end at its own emission time. Numerically we use a central ray and neighbours at $±h,±2h$ along two orthogonal sky directions with $h=0.001$ radian.])
#sec("37B",App,"把红移选源也展开到二阶","Expanding the redshift-selected beam")

#bi([令 $u_∗=u_o/(1+z)$，$chi=integral_(u_∗)^(u_o)dif u/(u^2 h_0)$。圆球参考距离为 $R u_∗ sin chi$ 加上共同的一阶改正。先只改变膨胀史。],[Put $u_∗=u_o/(1+z)$ and $chi=integral_(u_∗)^(u_o)dif u/(u^2 h_0)$. The reference starts at $R u_∗ sin chi$ with a common first-order shift. Varying only the expansion gives])
$ C_h=-frac(cot chi,2) integral_(u_∗)^(u_o) frac(F_2,u^2 h_0^3) dif u. $

#bi([对任意给定的膨胀史，圆球上的天空标量对无迹形变的线性响应为零。因而 $C_b$ 只需在背景上取 $b=epsilon B$。任何二阶形变以及共同一阶体积与一阶形变的交叉项都没有天空单极。],[At any given expansion history the sky monopole at the round metric has zero linear response to a traceless shape. Thus $C_b$ requires only $b=epsilon B$ on the background. A second-order shape or the product of a common first-order volume change with a linear shape gives no monopole.])

#bi([置 $E=B(u_∗)$，$O=B(u_o)$，$E_1=dif E/dif ln u_∗$，$G=1/cal(H)_∗$，$G_1=dif G/dif ln u_∗$。$I_j=integral_(eta_∗)^(eta_o) B^j dif eta$。记 $t=xi^2$，$q=(1-3t)/2$，$a=1-q$，$f=9t(1-t)/4$。],[Define $E=B(u_∗)$, $O=B(u_o)$, $E_1=dif E/dif ln u_∗$, $G=1/cal(H)_∗$, $G_1=dif G/dif ln u_∗$ and $I_j=integral_(eta_∗)^(eta_o) B^j dif eta$. Put $t=xi^2$, $q=(1-3t)/2$, $a=1-q$, $f=9t(1-t)/4$.])

#sub("移动积分下限","Move the lower limit")

#bi([下标 1、2 依次表示一次和二次系数。由 #j(9) 可得 $V=ln(u_e/u_∗)$ 的两项，另记 $c_1$ 为 $c^2$ 的一次系数。],[Subscripts 1 and 2 indicate linear and quadratic coefficients. From #j(9) obtain the two coefficients of $V=ln(u_e/u_∗)$. Write $c_1$ for the linear coefficient of $c^2$.])
$ V_1=q(E-O), quad V_2=q E_1 V_1+f(E-O)^2, quad c_1=3O t(1-t). $

#bi([设 $J=(1-c^2)L$。把 #j("26B") 的被积式展开，并将发射时刻的偏移一并计入。],[Let $J=(1-c^2)L$. Expand the integrands in #j("26B") and include the shift of the emission time.])
#small[$ Theta_1 &=a I_1-G V_1, quad J_1=-3(1-t)I_1, \
 Theta_2 &=(a^2/2-f) I_2+3c_1 I_1/2-a G E V_1-G V_2-G_1 V_1^2/2, \
 J_2 &=(1-t)[(3-27t/2)I_2+3G E V_1]+3c_1 I_1. $]

#bi([令 $C=cot chi$，$l$ 为只含形变时的对数距离差。由 $d_e/d_o=e^V$，有],[Set $C=cot chi$ and let $l$ be the shape-only log distance change. Since $d_e/d_o=e^V$,])
#small[$ l_1 &=3 V_1/2+2q O+C(Theta_1+J_1/2), \
 l_2 &=3 V_2/2-2f O^2+C(Theta_2+J_2/2) \
 & quad -(1+C^2)(Theta_1^2+J_1 Theta_1)/2-C^2 J_1^2/4. $]
#panel[$ C_b=⟨l_2+l_1^2/2⟩, quad sigma_1=sqrt(⟨l_1^2⟩), quad ⟨l_1⟩=0. $]
#proof([因为至多出现 $t^2$，只要在 $t=0,1/2,1$ 取值，乘 $6/15,8/15,1/15$ 相加就能精确平均。],[The polynomials have degree at most two in $t$. Values at $0,1/2,1$ with weights $6/15,8/15,1/15$ give the exact angular average.])
#sec("37C",App,"怎样复核光路的变号","How to check the optical sign change")

#bi([程序采用三条路线。第一条在有限耦合下解 #j(5)，沿实际轨道计算 #j("26B") 的积分。第二条对角距离公式做截到二阶的多项式运算，下限随红移条件移动。第三条直接计算 #j("37B")，对无穷尾项和舍入用区间估计。],[Three routes are used. The first solves #j(5) at finite coupling and integrates #j("26B") along the trajectory. The second evaluates the distance formula in quadratic Taylor arithmetic with the redshift-dependent moving endpoint. The third evaluates #j("37B") directly with enclosures for rounding and truncation.])
#tbl((1fr,1fr,1fr,1.25fr),[$epsilon$],[$C_h$],[$C_s$],[$C_b$],
[0.040],[−0.0120694],[−0.0114564],[0.00061296],
[0.020],[−0.0120091],[−0.0114181],[0.00059101],
[0.010],[−0.0119794],[−0.0113992],[0.00058014],
[0.005],[−0.0119646],[−0.0113898],[0.00057473],
[#bi("二阶极限","Limit")],[−0.0119498],[−0.0113805],[0.00056934])
#caption(bi([固定 $z=0.6$。前四行是取极限以前的差商。],[At $z=0.6$. The first four rows give the finite-coupling quotients.]))

#sub("用多项式和对数做积分","Polynomial and logarithmic primitives")

#bi([改记 #j(29) 的紧致坐标为 $x=1-1/u$，避免和观测红移混淆。所有表中积分都化为 $0.149<x<=0.5$ 上的],[Rename the compact coordinate in #j(29) as $x=1-1/u$ to distinguish it from observed redshift. Every integral in the table reduces on $0.149<x<=0.5$ to])
$ integral P(x) (frac(sqrt(2),x(2-x)))^j dif x, quad
 (P,j)=(B,1), (B^2,1), (F_2,3). $

#bi([将 $(2-x)^(-j)$ 展开，保留 96 项。系数为 $binom(m+j-1,j-1)/2^(m+j)$，尾和不超过第一个遗漏项的两倍。因 $x<=1/2$，与分子相乘后的尾界程序检验小于 $10^(-36)$。负幂至多三次，其中 $x^(-1)$ 取对数原函数。],[Keep 96 terms of $(2-x)^(-j)$ with coefficients $binom(m+j-1,j-1)/2^(m+j)$. The tail is bounded by twice its first term. For $x<=1/2$ the code verifies a bound below $10^(-36)$ after multiplication by the numerator. Negative powers extend to $x^(-3)$ with a log primitive for $x^(-1)$.])

#bi([由 #j(30)–#j(31)，三个分子的误差均可按 $10^(-28)$ 放入积分。取 #j("26C") 所给两端，$C_b$ 分别约为 $+1.581 times 10^(-15)$ 与 $-5.545 times 10^(-16)$，两个区间半径都小于 $10^(-26)$。连续性只保证至少一根。],[Sections 30–31 allow an error radius of $10^(-28)$ on all three numerators. At the two redshifts of #j("26C"), $C_b$ is about $+1.581 times 10^(-15)$ and $-5.545 times 10^(-16)$ with radii below $10^(-26)$. Continuity guarantees at least one zero.])
#proof([近处另有核对。方向膨胀率 $h+dot(b)(3xi^2-1)/2$ 的倒数给小红移距离。展开两阶得 $lim_(z -> 0^+) C_b=sigma_1(0)^2=dot(B)_o^2/(5h_(0,o)^2)$。],[For a short-distance check, invert the directional expansion $h+dot(b)(3xi^2-1)/2$ in the low-redshift law. This gives $lim_(z -> 0^+) C_b=sigma_1(0)^2=dot(B)_o^2/(5h_(0,o)^2)$.])

#sec(38,App,"从代码复算整篇文章","Reproduce the calculations")

#bi([进入 #out(repo,[本篇目录])。所有输入来自方程和合成例子。下列命令在独立 Python 环境中运行。完整依赖版本见 `requirements.txt`，复算环境为 Python 3.13。],[Work in the #out(repo,[companion directory]). All inputs come from equations and synthetic examples. Run in an isolated Python environment. The exact dependencies are in `requirements.txt`. The verification environment used Python 3.13.])
#block(fill:sky,width:100%,inset:10pt)[```text
python -m pip install -r requirements.txt
python experiment.py
python enclosure.py
python mass_bounds.py
python light_bounds.py
python checks.py
python figures.py
python build.py
```]

#bi([第一条实验命令重算双精度结果。另三条独立重建区间，不读浮点曲线。图中的线由数据表生成。所有文件可以离线阅读。],[The first experiment command regenerates double-precision results. The next three independently rebuild the numerical enclosures without reading those curves. Figures are generated from tabulated data. The finished material can be read offline.])
#tbl((1.3fr,2.1fr),
[#bi("入口","Entry point")],[#bi("可核对内容","What to check")],
[closed.py  ·  infinity.py],[#bi("非线性轨道和晚期系数","Nonlinear branches and late coefficients")],
[pair.py  ·  observation.py  ·  ruler.py],[#bi("相位、十字测量和方向红移","Phase, crosses and directional redshift")],
[response.py  ·  identities.py],[#bi("逐条响应与符号守恒","Line responses and symbolic conservation")],
[radial.py  ·  local_check.py],[#bi("局部解与逐点残差","Local solution and pointwise residuals")],
[isotropic.py  ·  masses.py],[#bi("均匀项与质量变化","Homogeneous terms and mass dependence")],
[optics.py  ·  optical_series.py],[#bi("有限光束和距离的二阶展开","Finite beams and the distance expansion")],
[light_bounds.py],[#bi("光路矩与红移变号区间","Path moments and the redshift bracket")],
[enclosure.py  ·  mass_bounds.py],[#bi("两套舍入和截断控制","Two sets of rounding and truncation bounds")])

#bi([复算先看三处。表中 $u=2$ 的旧几何项能否恢复。改进后的 $w$ 是否换了符号。减小耦合后局部残差是否按三次幂下降。程序内的 25 项测试还包含天空平均、静态约束和两种晚期算法的比较。],[Three useful checks are recovery of the old geometric value at $u=2$, the sign change in the corrected pressure ratio and cubic decay of the local residual. The 25 tests also cover sky averages, static constraints and the independent late-time algorithms.])
#proof([误差界明确区分三类证据。符号消去是所列方程的恒等式。区间计算还依赖附录给出的解析上界。非线性与局部积分的实测误差是有限采样结果。欢迎就其中任一处提交反例或更好的核对。],[Symbolic cancellations are identities of the stated equations. Validated numerics additionally rely on the analytic bounds in these appendices. Reported nonlinear and local integration errors are sampled tests. Counterexamples or stronger checks are welcome.])

#bi([最后一条命令从数据表更新离线实验，并编译两个语言版本。配图使用已转为路径的矢量文件。中文字体的设置方法见目录中的读我文件。],[The final command refreshes the offline experiment from the tables and compiles both editions. Text in the supplied vector figures is outlined. The accompanying guide explains font settings.])

#sec(39,Ref,"背景、场与引力","Background, fields and gravitation")
#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([01     V. Faraoni, S. Jose & S. Dussault],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/2107.12488#page=37",[Multi-fluid cosmology in Einstein gravity: analytical solutions])] \
  #text(size:10.25pt,fill:soft)[§6.1    ·    #bi([含辐射、曲率和宇宙学常数的解族。本文直接代回双根分支。],[Radiation, curvature and Λ. We check the double-root branch directly.])]
] <r1>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([02     C. J. Fewster],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/gr-qc/9910060#page=8",[A general worldline quantum inequality])] \
  #text(size:10.25pt,fill:soft)[pp. 8, 13    ·    #bi([两个 Hadamard 态二点函数之差的光滑性。本文使用有限模式差。],[Smooth differences of Hadamard two-point functions. We use a finite mode difference.])]
] <r2>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([03     R. Martín & E. Verdaguer],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/gr-qc/9904021#page=2",[Stochastic semiclassical gravity])] \
  #text(size:10.25pt,fill:soft)[§§ I–II    ·    #bi([应力涨落与诱导几何的随机描述。本文第 10 节另行定义了截取处方。],[Stress fluctuations and induced geometry. Section 10 defines a separate restricted prescription.])]
] <r3>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([04     S. Calogero & J. M. Heinzle],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/1002.1913#page=2",[On closed cosmological models that satisfy the strong energy condition but do not recollapse])] \
  #text(size:10.25pt,fill:soft)[p. 2    ·    #bi([局部旋转对称的 Bianchi IX 约束。本文另用体积半径与形变参数。],[Locally rotationally symmetric Bianchi IX constraints. Here we use volume and shape variables.])]
] <r4>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([05     T. S. Pereira & C. Pitrou],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/1909.13688#page=32",[Bianchi spacetimes as super-curvature modes around isotropic cosmologies])] \
  #text(size:10.25pt,fill:soft)[App. E, (E.18)    ·    #bi([封闭情形下 Bianchi IX 扰动与张量谐波、手征的对应。],[Tensor harmonics and chirality of Bianchi IX perturbations in the closed case.])]
] <r5>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([06     É. Gourgoulhon],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/gr-qc/0703035#page=60",[3+1 formalism and bases of numerical relativity])] \
  #text(size:10.25pt,fill:soft)[(4.63)–(4.66)    ·    #bi([外曲率符号、哈密顿约束、动量约束与空间演化。],[Extrinsic curvature, Hamiltonian and momentum constraints and spatial evolution.])]
] <r6>

#v(1fr)
#caption(bi([链接指向核对过的原文。本文使用的记号与归一化见 §§2–3。前文的双语版本可在这里查阅 #out(old,[《从驻波到曲率，量子涨落能留下多少引力？》])。],[For the earlier definitions, angular sums and numerical benchmarks, see #out(old,[From standing waves to curvature and gravitational backreaction]).]))

#sec(40,Ref,"谐波、约束与数值证据","Harmonics, constraints and numerical evidence")
#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([07     L. Lindblom, N. W. Taylor & F. Zhang],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/1709.08020#page=5",[Scalar, vector and tensor harmonics on the three-sphere])] \
  #text(size:10.25pt,fill:soft)[(16)–(17), (39)–(47)    ·    #bi([向量与张量本征值、散度及迹。角重叠权重来自上篇。],[Vector and tensor eigenvalues, divergence and trace. The angular weights are from the earlier note.])]
] <r7>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([08     T. Buchert, P. Mourier & X. Roy],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/1912.04213#page=16",[On average properties of inhomogeneous fluids in general relativity III: general fluid cosmologies])] \
  #text(size:10.25pt,fill:soft)[(3.17)–(3.19)    ·    #bi([流体平均和切片条件。体积方程的分组采用上篇的定义。],[Fluid averages and slicing. The volume split follows the definitions in the earlier note.])]
] <r8>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([09     B. Losic & W. G. Unruh],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/gr-qc/0408011#page=2",[On the initial value problem for second order scalar fluctuations in Einstein static])] \
  #text(size:10.25pt,fill:soft)[pp. 1–2    ·    #bi([二阶整体约束与可线性化问题。本文有不同的物质源和初值条件。],[Global constraints and linearisation. The matter and initial data here differ.])]
] <r9>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([10     G. Şengör & C. Skordis],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/2205.11550#page=5",[Principal and complementary series representations at the late-time boundary of de Sitter])] \
  #text(size:10.25pt,fill:soft)[(11)–(12)    ·    #bi([轻重场的渐近指数。本文的差值系数来自独立演化。],[Light and heavy field exponents. The contrast coefficients are computed here.])]
] <r10>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([11     W. Hu, R. Barkana & A. Gruzinov],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/astro-ph/0003365#page=1",[Cold and Fuzzy Dark Matter])] \
  #text(size:10.25pt,fill:soft)[pp. 1–2    ·    #bi([波动暗物质的 Jeans 尺度与小尺度压强支持。],[Jeans scale and small-scale pressure support for wave dark matter.])]
] <r11>

#block(width:100%,above:14.5pt,below:1.5pt,inset:(y:4pt))[
  #set par(leading:.69em,justify:false,spacing:.45em)
  #labeltext([12     F. Johansson],sz:10.7pt,c:blue,bold:true) \
  #text(size:11.6pt)[#out("https://arxiv.org/pdf/1611.02831#page=1",[Arb: Efficient Arbitrary-Precision Midpoint-Radius Interval Arithmetic])] \
  #text(size:10.25pt,fill:soft)[§§ I–II    ·    #bi([实数球运算的舍入控制。无穷级数与演化余项另作估计。],[Rounding in ball arithmetic. Infinite-series and evolution tails are bounded separately.])]
] <r12>

#v(1fr)
#caption(bi([关于上篇定义、各阶重叠和数值基准，参见 #out(old,[《从驻波到曲率，量子涨落能留下多少引力？》])。],[For the earlier definitions, angular sums and numerical benchmarks, see #out(old,[From standing waves to curvature and gravitational backreaction]).]))
