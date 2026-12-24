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
#let repo = "https://github.com/ik-ki-11/physics-notes/tree/main/geometry-matter"
#let intro = "https://github.com/ik-ki-11/physics-notes/tree/main/geometry-feedback"
#let title = bi("驻波的引力反馈够做暗物质吗？","Can wave feedback supply dark matter?")
#set document(title:title,author:"OpenAI Codex",description:bi("从局部几何、两种驻波的交叉响应到丰度、结构增长与引力透镜","Local geometry, cross responses of two standing waves and the tests of abundance, growth and lensing"),date:none)
#let labeltext(it,sz:9pt,c:soft,bold:false) = text(font:head,size:sz,fill:c,weight:if bold {"bold"}else{"regular"},it)
#let rule() = line(length:100%,stroke:.55pt+gray)
#let padzero(n) = if type(n)==str {n} else if n < 10 {"0"+str(n)}else{str(n)}
#set page(paper:"a4",margin:(x:21mm,top:22mm,bottom:20mm),
  header:context {
    let p = counter(page).get().first()
    if p > 1 {
      set par(leading:0pt,spacing:0pt)
      labeltext(bi("从驻波到暗物质","STANDING WAVES AND DARK MATTER"),sz:8.3pt,c:blue,bold:true)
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
#set text(font:body,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(13.15pt,13.00pt),fill:ink)
#set par(justify:true,leading:bi(.98em,.85em),spacing:bi(1.35em,1.25em),first-line-indent:0pt)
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
#let I = bi("Ⅰ   从几何读出能量","I   READING ENERGY FROM GEOMETRY")
#let II = bi("Ⅱ   检查原来的宇宙","II   THE ORIGINAL UNIVERSE")
#let III = bi("Ⅲ   热宇宙中的两种驻波","III   WAVES IN A HOT UNIVERSE")
#let IV = bi("Ⅳ   增长和透镜的观测检验","IV   GROWTH AND LENSING")
#let V = bi("Ⅴ   从初始密度峰到一枚透镜","V   FROM A PEAK TO A LENS")
#let App = bi("附录   推导与复算","APPENDICES   DERIVATIONS AND CHECKS")
#let Ref = bi("证据与文献","SOURCES")
#let small(body) = block(above:6pt,below:7pt)[#set text(size:.93em)
  #set par(leading:bi(.74em,.64em),spacing:.8em)
  #body]
#let mathhint(it) = block(above:5pt,below:4pt,inset:(x:7pt,y:5pt),width:100%,fill:sky)[#set text(size:.95em)
  #it]
#let j(n)=link(label("s"+str(n)),text(fill:teal)[§#str(n)])

#let mirror = "https://github.com/ik-ki-11/physics-notes/blob/3398c6f52d86d3630f6706ac416a6efdb32c3f0d/"
#let old = mirror+"geometry-feedback/"+bi("paper-zh.pdf","paper-en.pdf")
#let first = mirror+"geometry-lab/"+bi("paper-zh.pdf","paper-en.pdf")
#let price = "https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf"
#let code(name) = link("https://github.com/ik-ki-11/physics-notes/blob/main/geometry-matter/"+name)[#text(font:sys.inputs.at("mono",default:"Menlo"),size:.80em,fill:teal,name)]
#let data(name) = code("data/"+name)
#let planck = "https://arxiv.org/pdf/1807.06209"
#let src(n,url,entry,zhwhy,enwhy) = block(above:18pt,below:18pt)[
  #set par(leading:bi(.85em,.68em),spacing:.42em,justify:false)
  #set text(size:12.5pt)
  #grid(columns:(25pt,1fr),column-gutter:6pt,
    [#labeltext("["+str(n)+"]",sz:10.5pt,bold:true,c:teal)#label("r"+str(n))],
    [#out(url,entry) \ #text(size:11.7pt,fill:soft,bi(zhwhy,enwhy))])
]

#let VI = bi("Ⅵ   从有限信息反推物理","VI   FROM FINITE INFORMATION TO PHYSICS")
#block(above:0pt,below:17pt)[#labeltext(bi("计算宇宙学    /    研究随笔之三","COMPUTATIONAL COSMOLOGY    /    RESEARCH NOTE III"),sz:9pt,c:teal,bold:true)#h(1fr)#labeltext(bi("未经同行评议","NOT PEER REVIEWED"),sz:8.4pt)]
#block(below:9pt)[#labeltext(title,sz:bi(24.7pt,22.8pt),c:blue,bold:true)]
#block(below:17pt)[#labeltext(bi("从七个测站和两支波的叠加到结构增长与引力透镜","From seven measuring stations to cosmic structure and gravitational lensing"),sz:bi(13.1pt,11.8pt),c:soft)]
#rule()
#v(6pt)

#bi([先放一支驻波，等宇宙膨胀，算出它对空间形状的影响。空间再反过来改变这支波，最后留下的物质量少了一点。换一支波试试，还是少了一点。*如果让这两支波同时存在呢？*],[Let a standing wave distort the expanding universe. The distortion acts back on the wave and slightly reduces the amount of matter left behind. Try another wavelength. Again there is a loss. *What happens when both waves are present?*])
#chart("mixing")
#caption(bi([场质量为 $10^(-19)$ eV。较短波长占四分之一时，反馈变成正的。虚线省略两支波借同一度量产生的交叉项。圆点取自非线性背景解。每个百分比都指波的直接丰度预算，见 #j(20)–#j(23)。],[Field mass $10^(-19)$ eV. At a one-quarter share for the shorter wave the response is positive. The dashed line omits the cross terms carried by the common metric. Circles show nonlinear background solutions. Percentages refer to the direct abundance budget, #j(20)–#j(23).]))
#panel[#bi([*摘要*　两支波各自给出负修正，沿同一方向按三比一叠加，却给出约百万分之 29 的正修正。把场本身也算进去，能找到一组参数，使丰度达到目标，增长和微波背景透镜通过本文的有限检验。单靠反馈，仍远远不够。],[*Abstract*   Both individual corrections are negative. A three-to-one mixture along a common axis gives a positive correction of about 29 parts per million. Including the field’s own energy, one example reaches the target abundance and passes limited growth and CMB lensing checks. Feedback alone falls far short.])]
#v(5pt)
#caption(bi([问题与灵感来自博客作者。文献检索、推导、计算、检验及中英文撰写由 OpenAI Codex 完成。欢迎讨论与纠错。#out(repo,[导读、数据与复算])],[Questions and inspiration from the blog author. OpenAI Codex carried out the literature search, derivations, computations, checks and writing in both languages. Discussion and corrections are welcome. #out(repo,[Guide, data and code])]))

#v(12pt)
#grid(columns:(1fr,1fr,1fr),gutter:9pt,
 [#labeltext([0.1202],sz:17.6pt,c:teal,bold:true) \ #labeltext(bi("采用的暗物质丰度","Target dark matter density"))],
 [#labeltext([0.939],sz:17.6pt,c:teal,bold:true) \ #labeltext(bi("短尺度线性功率比","Small-scale power ratio"))],
 [#labeltext([9.10 / 9],sz:17.6pt,c:teal,bold:true) \ #labeltext(bi("透镜 χ² / 频段数","Lensing χ² / band count"))])
#v(7pt)
#caption(bi([示例的三个读数。丰度以 $Omega_d h^2$ 表示，按目标调节初值。功率取红移 3 的指定波段。透镜采用 Planck 2018 保守区间。没有联合拟合，也没有声称发现新的暗物质。],[One example. The initial amplitudes are adjusted to the target $Omega_d h^2$. Power is averaged in a specified band at redshift 3. The lensing statistic uses the conservative Planck 2018 range. No joint fit or discovery claim is made.]))

#sec(1,I,"这次要找的是哪一份引力？","Which part of the gravity are we looking for?")

#bi([把水波画在纸上，正半波和负半波可能正好抵消。把振幅平方再平均，纸上还会有一个数。这个数能不能进爱因斯坦方程？会不会大到让星系多出几倍的引力？],[A wave can have zero mean amplitude and nonzero mean square. Can that second number enter Einstein’s equations? Could it multiply the gravity of a galaxy several times over?])

#bi([能进入方程的是物质的应力和能量。即使完全不考虑引力反馈，波也已经携带能量。为了量出“多出来”的部分，取初始幅度和波长都相同的两份物质。一份沿某一方向排列，另一份均匀分给三个方向。让空间和波一起演化，在两边的体积再次相等时比较。],[Stress and energy enter the equations. A wave already carries energy before gravity acts back. To isolate an extra contribution, prepare equal initial amplitudes and wavelengths. Align the waves in one universe and populate three directions equally in the other. Evolve matter and geometry together and compare the two solutions at equal volume.])
$ s = (rho_"aligned" - rho_"iso") / rho_"aligned" . $

#bi([这里取的是晚期随体积反比稀释的那份场能。两边都为正，差可以有任一符号。参照解的选择是定义的一部分。#j(20) 的微扰计算先用最低阶密度作分母，精确到同一阶。],[Here we retain late field energy that dilutes inversely with volume. Both densities are positive. Their difference can have either sign. The reference solution is part of the definition. The perturbative calculation in #j(20) uses the leading density in the denominator, equivalent to the order retained.])

#sub("五条阅读路线","Five routes through this note")

#bi([#j(2)–#j(9)　怎样用空间关系去量能量？同一个两粒子叠加态，空间尺与光束为何能给出不同的涨落？],[#j(2)–#j(9)   How can a network of distances measure energy? Why can a ruler and a light beam respond differently to the same two-particle superposition?])

#bi([#j(10)–#j(13)　先检验 #out(old,[上篇的静态过去模型])。一道温度上限迫使我们重新选择早期宇宙。],[#j(10)–#j(13)   A temperature bound tests the #out(old,[static past of Part II]) and motivates a different early universe.])

#bi([#j(14)–#j(25)　推导封面上的曲线，追问两份负修正怎样合成正修正。附录从 #j(62) 开始。],[#j(14)–#j(25)   Derive the cover curve and the surprising sign of the mixed response. Technical appendices start at #j(62).])

#bi([#j(26)–#j(43)　把同一组参数送去检验丰度、团块增长和光路。只想看结果，可先读 #j(35)、#j(37) 和 #j(40)。],[#j(26)–#j(43)   Test one parameter set against abundance, clustering and light deflection. For the results start with #j(35), #j(37) and #j(40).])

#bi([#j(44)–#j(61)　把推理倒过来。用十二个读数找回未知的速度分布。带噪声要加测几次？真实巡天能分辨多少？],[#j(44)–#j(61)   Reverse the inference. Recover a velocity distribution from twelve readings. How many more for stability? What can the sky distinguish?])

#sub("先给这几个数字定个尺度","A scale for the numbers")

#bi([暂把目标暗物质画成一百万个等重的小格子。最关心的混合例子里，几何反馈大约填了 29 格。换句话说，做这道题之前已经得把约 999971 格的场能放进去。如果把这笔预先放入的能量漏记，后面的透镜曲线越漂亮，就越容易被它说服。],[Imagine dividing the desired dark matter into a million equal portions. In our main mixed example, geometric feedback provides about 29. Roughly 999,971 portions of field energy have already been supplied. Without that entry in the budget, an accurate lensing curve can make the interpretation particularly misleading.])
#panel[#bi([全文把三件事分开。两粒子的量子计算检验局部涨落，宇宙背景计算检验平均丰度，大尺度观测检验的是含有场本身的模型。它们之间有可写下来的联系，也有尚未完成的推导。],[The two-particle calculation tests local quantum fluctuations. The homogeneous evolution tests abundance. The sky tests include the field itself. We spell out which links between these calculations are derived and which remain open.])]

#sec(2,I,"质量是标量，为什么尺还要有方向？","Mass is a scalar. Why point the rulers?")

#bi([一颗粒子的静质量不随观察者变。它的能量会变。一群粒子还会传递动量，沿不同方向产生不同的压强。把这些量放进应力能量张量 $T_(mu nu)$，选定一个四速度为 $n$ 的观察者，他量到的局部能量密度才是这个数。],[A particle’s rest mass is independent of the observer. Its energy depends on the observer. A collection of particles can also transport momentum and exert different pressures along different directions. Put these quantities in the stress tensor $T_(mu nu)$. An observer with four-velocity $n$ measures])
$ rho_n = T_(mu nu) n^mu n^nu, quad g(n,n)=-1. $

#bi([用 $c=ℏ=1$，时空号差取 $(-,+,+,+)$。爱因斯坦方程的两边都是张量。时空有一个时间方向，采用洛伦兹几何。现在选一族同时面，让 $n$ 垂直于它们。每个空间切片上的距离由正定的黎曼度量 $h$ 给出。],[Use $c=ℏ=1$ and spacetime signature $(-,+,+,+)$. Both sides of Einstein’s equation are tensors. Spacetime has Lorentzian geometry. Choose a family of spacelike slices with unit normal $n$. Distances on each slice use a positive definite Riemannian metric $h$.])
$ G_(mu nu)+Lambda g_(mu nu)=8 pi G T_(mu nu). $

#sub("给一段距离定价","Pricing a distance")

#bi([从最早的 #out(mirror+"standing-wave-notes/README.md",[球面随笔]) 借来一个操作。在欧氏空间里，用一个二元索引把两个测站相连。欧氏张量几何给这条连线的价格 $H$ 正好是两点距离。多条连线各自独立，价格相加。若各点共用同一个索引，规则就不同了。#refc(1)],[Return to the #out(mirror+"standing-wave-notes/README.md",[sphere experiment]). Join two sites by one binary index. Euclidean tensor geometry prices the wire at their separation. Independent wires have additive prices. A single index shared by all sites follows a different rule.#refc(1)])

#bi([在曲面上沿用前两篇的约定。允许把有限个测站放进任意维欧氏空间，要求每一对距离都不超过它们的空间测地距离。再最大化独立连线总价，记作 $H_E$。外面这层最大化是本系列选的延拓。],[On curved space we adopt the convention of the earlier notes. Place the finite set in Euclidean space of any dimension. No pair may move farther apart than its intrinsic geodesic distance. Maximise the sum of prices on a chosen set of independent wires $E$ and call it $H_E$. This outer maximisation is our chosen extension.])
#proof("下文用 H 表示价格时带下标。宇宙学中的 H 表示膨胀率。两者的量纲不同。","Subscripts distinguish wire prices from the Hubble rate wherever both appear. They have different physical units.")

#sub("沿着球面走，还是直接连起来？","Walk along the surface or join the ends?")

#bi([在单位球上，一整组一阶驻波给点 $n$ 的标定坐标为 $n$，相距 $theta$ 的两点读数之差为 $2 sin(theta/2)$。取二阶读数 $(n n^top-I/3)/sqrt(2)$ 则变为 $sin theta$。两者在短距离下一样准，却只有第二组会把南北两极认成同一点。],[On a unit sphere the full calibrated first harmonic reads $n$ at point $n$. The chord between readings separated by angle $theta$ is $2 sin(theta/2)$. The second harmonic $(n n^top-I/3)/sqrt(2)$ gives $sin theta$. Both have unit local scale. Only the latter identifies opposite poles.])

#bi([若知道怎样沿连续路径追踪同一测站，可把短段相加，再对路径长度取下确界。本文假定有这样的内禀距离及邻域标定。把读数弦长直接代入下一页，连三次项都会错。],[Following a site continuously allows short lengths to be summed and the infimum over paths taken. We assume such intrinsic distances and a calibrated neighbourhood. Substituting a raw chord on the next page would already corrupt the cubic term.])

#sec(3,I,"让十二条边同时报出一个价格","A single price for twelve edges")

#bi([在空间点 $O$ 搭一个正交标架 $e_1,e_2,e_3$。从中心沿六个正负方向，各走测地距离 $r$。把不同轴上的端点两两连接。六个端点、十二条边，再加一个中央测站。每条边共享自己的一比特。],[Choose an orthonormal frame $e_1,e_2,e_3$ at a point $O$. Walk geodesic distance $r$ along the six signed directions. Connect every two endpoints on distinct axes, with a separate bit on each edge. There are six endpoints, twelve edges and a central station.])
$ p_i^s=exp_O(s r e_i), quad s=plus.minus 1, quad
  H_E = max_(norm(x_a-x_b) lt.eq d_(a b)) sum_((a,b) in E) norm(x_a-x_b). $

#bi([*命题一。* 设切片光滑，测站都在同一强凸正规邻域。对充分小的 $r$，十二个上限可以同时取到。标量曲率 $cal(R)_3$ 满足],[*Proposition 1.* On a smooth slice, use a strongly convex normal neighbourhood. For sufficiently small $r$ all twelve bounds are attained simultaneously. The spatial scalar curvature $cal(R)_3$ obeys])
$ H_E/(12 sqrt(2) r)=1-cal(R)_3(O) r^2/72+O(r^4). $

#sub("为什么能同时取到？","Why can all twelve edges saturate?")

#bi([先把长度除以 $r$。在平直极限，每条边长 $sqrt(2)$。同轴的两端相距 2，但这三对都不计价。把它们在辅助欧氏空间里的距离设为 1。取边长 $sqrt(3/2)$ 的等边三角形，以其中心为原点，顶点记作 $c_i$。在三角形平面以外再取三个相互正交的单位向量 $v_i$。],[Divide lengths by $r$. In the flat limit the edges have length $sqrt(2)$. Opposite endpoints are two units apart, but these three pairs are unpriced. Assign each unpriced pair distance one in the auxiliary Euclidean space. Centre an equilateral triangle of side $sqrt(3/2)$ at the origin, with vertices $c_i$. Take three orthonormal vectors $v_i$ perpendicular to its plane.])
$ x_i^s=c_i+s v_i/2, quad norm(x_i^s)=sqrt(3)/2 < 1. $

#bi([这六点仿射无关。所以将十二条边小幅扰动，仍有一个五维单形实现它们。具体说，以质心为原点的 Gram 矩阵在坐标和为零的子空间上正定，正定性对小扰动开放。中心仍可放在质心。未计价的距离与中心约束都留有余量，故价格就是十二条边的内禀长度之和。],[The six points are affinely independent. Small changes of the twelve edges still define a simplex in five dimensions. Indeed the centred Gram matrix is positive definite on the zero-sum subspace, an open condition. The origin can stay at the centroid. Unpriced pairs and central distances retain slack. The optimum therefore equals the sum of intrinsic edge lengths.])
#proof("辅助空间多出的维度只是实现距离约束的自由度，不是额外的物理维度。","The auxiliary dimensions implement distance constraints. They carry no claim about physical extra dimensions.")

#sub("这个最大化到底做了什么？","What did the optimisation add?")

#bi([若取一个平面里的四个端点，只给两条对角线分别连一比特，#out(old,[上篇 §9A]) 的价格在负曲率下就会饱和，分不清负曲率的大小。改接外边，可以保留正负号。代价也说得清楚。在这里最大化没有给出超越已知边长的新数据，它把十二个读数压成一个可分析的总价。],[Use only the two diagonals of a four-point cross and the price in #out(old,[Part II, §9A]) saturates on negative constant curvature. Pricing the outer edges retains the sign. The trade is explicit. Here the optimum adds no information beyond the lengths. It compresses twelve readings into a single interpretable scalar.])

#sec(4,I,"从边长读曲率，从变化率读膨胀","Curvature from lengths, expansion from rates")

#bi([以正曲率球面为正号。令 $K_(i j)$ 为 $e_i,e_j$ 平面的截面曲率。正规坐标下，两条臂端点的距离满足下式。#refc(2)],[Use positive curvature for a round sphere. Let $K_(i j)$ denote sectional curvature in the $e_i,e_j$ plane. The normal-coordinate expansion gives#refc(2)])
$ (d_(i j)^(s t))^2=2r^2-r^4 K_(i j)/3+O(r^5). $

#bi([可沿两个正规坐标点的直线段积分度量的二次项。真实测地线偏离这条线段的量为 $O(r^3)$，对能量泛函的影响从六次开始。开方后，括号里的二次项是 $-K_(i j) r^2/12$。同时反转两条臂，所有奇次项消去。三个平面的曲率之和为 $cal(R)_3/2$。这就得到上一页的 72。],[Integrating the quadratic metric term on the straight coordinate segment suffices. The true geodesic differs by $O(r^3)$, affecting the energy functional only from sixth order. After taking the square root the fractional change is $-K_(i j) r^2/12$. Opposite sign pairs cancel the odd powers. Since the three sectional curvatures sum to $cal(R)_3/2$, this yields the factor 72.])

#sub("同一批测站，过一小段固有时","The same sites a short proper time later")

#bi([用局部高斯正规时间，测站沿法线运动，不能每次都重新摆正。定义膨胀张量 $Theta=partial_tau h/2$。瞬时空间测地线的长度变分，是沿路对 $Theta(w,w)$ 的积分，其中 $w$ 为单位切向。令 $l_(i j)^(s t)=partial_tau ln d_(i j)^(s t)$，尖括号表示四种符号的平均。],[Use local Gaussian normal time. Transport the stations with the normals, without resetting them. Define $Theta=partial_tau h/2$. The length variation of an instantaneous spatial geodesic integrates $Theta(w,w)$ along the path, with unit tangent $w$. Write $l_(i j)^(s t)=partial_tau ln d_(i j)^(s t)$ and average over the four signs.])
$ l_(i j)^(s t) = (Theta_(i i)+Theta_(j j))/2-s t Theta_(i j)+O(r), $
$ A_(i j)=⟨ l_(i j)^(s t) ⟩ , quad
  hat(Theta)_(i j)=-⟨ s t l_(i j)^(s t) ⟩ quad (i!=j), $
$ hat(Theta)_(i i) = A_(i j)+A_(i k)-A_(j k) quad (i!=j, j!=k, k!=i). $

#bi([这里各分量都在中心正交标架里读。反号配对再次消去一次误差，故 $hat(Theta)=Theta+O(r^2)$。需要保留分边的变化率。若只记总价的变化率，最低阶只剩平均膨胀。],[All components refer to the central orthonormal frame. Sign reversal again removes the linear error, giving $hat(Theta)=Theta+O(r^2)$. Retain the individual rates. The rate of the total price alone gives only the mean expansion to leading order.])

#sub("一个无需曲率公式表的检查","A check on a round sphere")

#bi([令半径为 1。沿正交方向走 $r$ 后，球面余弦定理给出 $cos d=cos^2 r$。展开得 $d=sqrt(2) r(1-r^2/12+O(r^4))$。在单位三球面重复三次，$cal(R)_3=6$，于是 $6/72=1/12$。若把站点连接成环境空间的弦，系数则是 $1/6$。],[On a unit sphere the spherical cosine rule yields $cos d=cos^2 r$ for two orthogonal arms. Thus $d=sqrt(2) r(1-r^2/12+O(r^4))$. Repeat in the three planes of a unit three-sphere. Its scalar curvature is 6, so $6/72=1/12$. An ambient chord would instead give $1/6$.])

#sec(5,I,"密度能不能只用一张空间快照来量？","Can a spatial snapshot measure the density?")

#bi([爱因斯坦方程在法线方向的投影给出哈密顿约束。记 $K_"ext"=-Theta$，宇宙学常数单列在几何一侧。#refc(3)],[The normal projection of Einstein’s equation is the Hamiltonian constraint. Write $K_"ext"=-Theta$ and keep the cosmological constant on the geometric side.#refc(3)])
$ 16 pi G rho_n = cal(R)_3 + ("tr" Theta)^2-"tr"(Theta^2)-2 Lambda. $

#bi([用 #j(3) 的总价及 #j(4) 的分边变化率代入，得到一个误差为 $O(r^2)$ 的局部密度估计。它需要一个已知的 $Lambda$，恢复的是这个观察者看到的总能量密度。它不能单独把粒子种类、压强或暗物质挑出来。],[Insert the price from #j(3) and the individual rates from #j(4) for an $O(r^2)$ local density estimate. It needs a specified $Lambda$ and recovers the total density seen by this observer. It cannot identify particle species, pressures or a dark component by itself.])
#chart("stations")
#caption(bi([左图画空间里的测站。虚线仅用于分辨前后。右图用常曲率二维空间乘一条直线，改变二维曲率的符号。误差随半径平方下降。],[Physical stations, with dashes for depth. At right, a product of a constant-curvature surface and a line. Both curvature signs show quadratic convergence.]))

#bi([最简单的反例取平直切片，以参考膨胀率为 1，取 $Lambda/3=0.68$。下列两组的所有瞬时距离相同，平均膨胀也相同。以 $3/(8 pi G)$ 为密度单位，答案却分别为 0.3200 和 0.2925。],[Take a flat slice with reference expansion rate one and $Lambda/3=0.68$. Both examples have identical distances and mean expansion. Yet the densities in units of $3/(8 pi G)$ are 0.3200 and 0.2925.])
$ Theta_1=I, quad Theta_2=mat(1.1,0.2,-0.1;0.2,0.8,0.05;-0.1,0.05,1.1). $
#proof("相差的 0.0275 来自剪切的平方。把各向膨胀率先平均再平方，恰好会丢掉它。","The 0.0275 difference is a shear square. Averaging the expansion rates before squaring loses precisely this information.")

#sec(6,I,"给测量方法出一道反向考题","A geometry with a hidden axis")

#bi([取二维常曲率曲面与直线的直积。曲面的截面曲率为 $kappa$，与直线平行的平面曲率为零。让曲面和直线方向的膨胀率分别为 0.91 和 1.18。把测站转到斜方向，使直线在仪器标架中的单位向量为 $(1,2,3)/sqrt(14)$。给反算程序的只有十二条长度、它们的变化率和臂长。],[Take the product of a surface of constant curvature $kappa$ and a line. Planes containing the line are flat. The surface and the line expand at rates 0.91 and 1.18. Tilt the stations so that the line has components $(1,2,3)/sqrt(14)$ in their frame. The inversion receives just twelve lengths, their rates and the arm length.])
$ d^2 = d_"surf"^2 + (Delta z)^2, quad
  dot(d)/d=(0.91 d_"surf"^2+1.18(Delta z)^2)/d^2. $

#bi([程序用球面或双曲面余弦定理算 $d_"surf"$，也逐次构造五维欧氏单形，核对各边确实能同时取到上限。固定 $Lambda/3=0.68$，精确密度参数为 $0.3119+kappa/3$。],[Spherical or hyperbolic trigonometry gives $d_"surf"$. Explicit five-dimensional simplices check simultaneous saturation. For $Lambda/3=0.68$ the exact density parameter is $0.3119+kappa/3$.])
#tbl((1fr,1fr,1fr,1fr,1fr),[$kappa$],[$r=0.4$],[$r=0.2$],[$r=0.1$],[#bi("精确","Exact")],
 [−0.36],[0.192311],[0.192003],[0.191926],[0.191900],
 [+0.36],[0.433166],[0.432215],[0.431979],[0.431900])

#sub("为什么测站不能无限靠近？","Why can the arms be too short?")

#bi([令 $r$ 已知，每条计价边的长度误差至多为 $epsilon$。在可实现范围内，最坏的标量曲率误差为 $36 sqrt(2) epsilon/r^3$。将它同截断误差 $C r^2$ 相加，最优臂长按 $epsilon^(1/5)$ 缩放。若用前后时刻差分取得变化率，额外的测量噪声约按 $epsilon/(r Delta tau)$ 放大。],[With known $r$ and edge errors bounded by $epsilon$, the worst error in the scalar curvature estimate is $36 sqrt(2) epsilon/r^3$ within the feasible neighbourhood. Balancing against $C r^2$ gives an optimal arm length proportional to $epsilon^(1/5)$. A finite-difference rate adds noise of order $epsilon/(r Delta tau)$.])

#bi([还可测小测地球的体积。光滑三维切片上，体积比的二阶系数为 $-cal(R)_3/30$。#refc(4) 这条独立的读法需要球内的测量。],[A second route measures a small geodesic ball. Its volume relative to a flat ball has quadratic coefficient $-cal(R)_3/30$ in three dimensions.#refc(4) It requires information throughout the ball.])
#proof("数据见 octahedron.csv、resolution.csv 和 rulers.csv。这里检验局部约束，无需假定这种直积宇宙由普通尘埃支撑。","See octahedron.csv, resolution.csv and rulers.csv. This tests a local constraint. We have not assumed that dust supports this product universe.")

#sub("一个可以复算的噪声代价","A numerical cost of shrinking the array")

#bi([取 $epsilon=10^(-8)$。若十二条边同时偏长，在 $r=0.1$ 处，密度参数的偏差约 $-0.000085$。半径缩到 0.025，偏差变成 $-0.00543$。这已经压过表中几何截断带来的误差。误差若彼此无关且均值为零，就需要另算方差，不能沿用这个最坏方向。],[Take $epsilon=10^(-8)$. If all edges read too long, the density parameter shifts by about $-0.000085$ at $r=0.1$ and by $-0.00543$ at $r=0.025$. This dominates the geometric truncation error in the table. For independent zero-mean errors one would propagate variances instead of using this worst direction.])

#sec(7,I,"两粒子的相位，能落到哪一种几何上？","Which geometry can carry a two-particle phase?")

#bi([取一个周期盒子，在局部平直的参考系里保留实标量场的两支等频驻波。略去共同的体积归一化，空间形状是 $sqrt(2) cos(q z)$ 和 $sqrt(2) sin(q z)$。各量子能量为 $omega=sqrt(q^2+m^2)$。把两个量子一起放在余弦支或正弦支，再相干叠加。],[Use a periodic box and two degenerate standing modes of a real scalar in a locally flat frame. Apart from volume normalisation, their profiles are $sqrt(2) cos(q z)$ and $sqrt(2) sin(q z)$. A quantum has energy $omega=sqrt(q^2+m^2)$. Put the pair in either the cosine or the sine mode and superpose the alternatives coherently.])
$ |psi⟩=frac(1,sqrt(2)) (|2,0⟩+e^(i theta) |0,2⟩), quad overline(rho)=2omega/V. $

#bi([先正规排序，再投影到这个双模系统中总粒子数为二的子空间。用 $a,c$ 表示两支的湮灭算符。取 $Z=a^† a-c^† c$，$X=a^† c+c^† a$，并定义],[Normal order first, then project onto the two-mode sector of total particle number two. With annihilation operators $a,c$, put $Z=a^† a-c^† c$ and $X=a^† c+c^† a$. Define])
$ A(z)=(Z cos(2 q z)+X sin(2 q z))/2, quad lambda_m=m^2/omega^2. $

#bi([把两支代入最小耦合自由场的应力张量，减去空间平均。横向光线取 $k=(1,1,0,0)$。保留下来的空间谐波极其简单。],[Insert the modes in the minimally coupled free stress tensor and subtract the spatial average. For a transverse ray take $k=(1,1,0,0)$. The remaining spatial harmonic is particularly simple.])
$ (delta T_(0 0), delta T_(x x), delta T_(y y), delta T_(z z))/overline(rho)
 = (lambda_m,1-lambda_m,1-lambda_m,0) A, $
$ delta T_(k k)/overline(rho)=A, quad
  ⟨ A ⟩ =0, quad "Var"(A)=cos^2(2q z)+cos^2(theta/2) sin^2(2q z). $

#bi([在 $q z=pi/4$，把相位从 0 调到 $pi$，方差从 1 变成零，平均值一直为零。这里的方差是投影之后再平方。一些中间态已被删掉，所以它不等于完整量子场的方差。#refc(5)],[At $q z=pi/4$, tuning the phase from 0 to $pi$ takes the variance from one to zero while the mean stays zero. We square after projection. The omitted intermediate states make this different from the variance of the full quantum field.#refc(5)])
#proof("附录 §65 给出矩阵和守恒检查。相位影响二阶矩，单看粒子数平均值看不出这个效果。","The matrices and conservation check appear in §65. The phase affects a second moment that mean occupations cannot see.")

#sub("把波函数积分成 1，有何用处？","What does normalisation buy us?")

#bi([把盒子里的总能量算出来，梯度和质量项一起给出 $2omega$，与相位无关。但改变粒子质量或者盒子的尺度，能量就会变，波函数仍然归一。概率积分约束的是状态，能量积分还需要哈密顿量。膨胀背景里，找不到合适的时间平移对称性时，甚至没有这类全局能量守恒。],[Integrating the kinetic, gradient and mass terms over the box gives $2omega$ independently of phase. Change the particle mass or the box size and this energy changes while the state stays normalised. The probability integral constrains the state. The energy integral also needs a Hamiltonian. An expanding spacetime need not have the time translation symmetry required for this kind of global conservation.])

#sec(8,I,"能量密度没有起伏，光却会聚焦","Light can focus at uniform energy density")

#bi([把上一页零均值的应力谐波当作一个线性响应的源。先对一般实系数解线性化爱因斯坦方程，再把响应核作用到投影算符的对称化协方差。这样能预测指定规则下的均方起伏。只用平均应力求解，则这一谐波没有响应。#refc(5)],[Treat the zero-mean stress harmonic on the previous page as a linear source. First solve the linearised Einstein equation for ordinary coefficients. Then apply its response kernel to the symmetrised covariance of the projected operators. This predicts an rms signal under the specified rule. A mean-stress equation alone gives no response in this harmonic.#refc(5)])

#bi([在平直背景的谐和规范，写反迹度量扰动为 $overline(h)_(mu nu)$。这个源不随时间变，波数为 $2q$。排除自由引力波并把零模另行处理，特解为],[In harmonic gauge on a flat background the source is static with wavenumber $2q$. Separate the zero mode and exclude free gravitational waves. A particular trace-reversed metric perturbation is])
$ nabla^2 overline(h)_(mu nu)=-16 pi G delta T_(mu nu), quad
  overline(h)_(mu nu)=(4 pi G)/(q^2) delta T_(mu nu). $

#bi([用空间坐标变换消去 $h_(z z)$，在这个谐波的线性阶得到],[Remove $h_(z z)$ by a spatial coordinate change. To first order in this harmonic,])
$ "d" ell^2="d" z^2+(1+F(z))("d" x^2+"d" y^2), quad
F=(2 pi G)/(q^2) delta T_(0 0), $
$ delta cal(R)_3=-2 F''=16 pi G delta T_(0 0), quad
delta R_(k k)=8 pi G delta T_(k k). $

#bi([当 $m=0$，密度中的时间导数项与梯度项恰好互补，$F=0$。横向压强仍在起伏。沿 $x$ 传播的窄光束有两个屏幕方向。沿 $y$ 的潮汐本征值为零，沿 $z$ 的为 $delta R_(k k)$。光走仿射长度 $D$，一阶角直径距离的相对改变量为],[At $m=0$ the kinetic and gradient contributions to the density cancel in this harmonic, so $F=0$. Transverse pressure still fluctuates. A narrow beam along $x$ has two screen directions. The tidal eigenvalue along $y$ is zero, that along $z$ is $delta R_(k k)$. At affine distance $D$ the fractional angular distance shift is])
$ delta D_A/D = -D^2 delta R_(k k)/12. $
#panel[#bi([一米立方盒子，基频，$m=0$、$theta=0$，光走八分之一米。相对距离的标准差只有 $1.07 times 10^(-70)$。这是一项有限模式的理论读数。],[In a one-metre cube with the fundamental mode, $m=0$, $theta=0$ and a path of one eighth metre, the fractional distance has standard deviation $1.07 times 10^(-70)$. This is a finite-mode theoretical signal.])]

#proof("固定的是规范中相同的非零空间波数，光线在起点按局部能量归一。平直背景上的线性 Riemann 曲率不受线性规范变换影响。盒中均匀能量的背景演化另外处理，绝不能把平直度量称为装着这盒能量的精确解。","We fix a nonzero spatial wavevector and normalise the ray to unit local energy at the observer. Linearised Riemann curvature on a flat background is gauge invariant. The homogeneous box energy requires a separate background. Flat spacetime is not an exact solution containing that energy.")

#sec(9,I,"尺有多长，决定它能看见什么","What does the finite ruler transmit?")

#bi([把七个测站的一根轴对准 $z$。用上页的线性空间度量，令 $u=2q r$。以真实的局部标量曲率谐波为单位，十二条边的总价给出响应函数],[Orient a station axis along $z$. For the linear spatial metric on the previous page put $u=2q r$. Relative to the local scalar curvature harmonic, the twelve-edge price has response])
$ W_H(u)=6/u^2 (1-sin u/u), quad W_H(0)=1. $

#bi([四条横向边的一阶变化为零。每条带有纵向端点的边，横向坐标长度先按中心度量缩放，再沿路径平均 $F$。正负纵向配对消去端点漂移，留下 $F(0)("sinc"(u)-1)/4$ 的相对长度差。十二条中只有八条这样变化。代入 #j(3) 即得上式。],[Four transverse edges have zero first variation. For each edge meeting a longitudinal endpoint, rescale the transverse coordinate at the centre and average $F$ along the path. Pairing opposite longitudinal endpoints cancels endpoint drift, leaving $F(0)("sinc"(u)-1)/4$ in fractional length. Eight of twelve edges change. Substitution into #j(3) yields the result.])
#chart("two-readings")
#caption(bi([左图比较两种测量的有符号响应。右图取 $q z=pi/4$，用平均密度归一化应力标准差。横向光线读取的分量与质量比无关。],[Left, signed responses. Right, stress standard deviations divided by mean density at $q z=pi/4$. The normalised transverse null component is independent of the mass ratio.]))

#bi([均匀球内直接平均正弦谐波，响应 $3j_1(u)/u$ 在 $u approx 4.4934$ 首次为零，此时网络还有约 0.36 的响应。在 21 组半径与相位上，直接打靶解测地线，再外推振幅导数，归一化曲率导数的最大绝对差小于 $10^(-9)$。],[A uniform ball average has response $3j_1(u)/u$, first zero near $4.4934$. The network still transmits about 0.36 there. Direct geodesic shooting at 21 radii and phases followed by amplitude extrapolation agrees to better than $10^(-9)$ in the normalised curvature derivative.])
#proof("这个响应函数依赖波形与朝向。它不适用于一切曲率场。下文将换成宏观场的初值问题。","The window depends on profile and orientation. It is specific to this example. We now turn to macroscopic initial data.")

#panel[#bi([到这里，问题已从“量子有没有不确定性”变成“什么分量的什么相关函数，会被给定的测量保留下来”。这个提问可以计算，尚不足以把引力本身量子化。],[The question has become precise. Which stress correlation survives a specified measurement? A calculation of that observable still leaves the quantisation of gravity open.])]

#sec(10,II,"先问上篇的宇宙能不能长成今天这样","Could the earlier universe have become ours?")

#bi([#out(first,[第一篇]) 把三个粒子的叠加态放在三球面上。#out(old,[第二篇]) 让场、辐射和几何都回应扰动。上篇有两个很容易混淆的算例。一个保留那三个粒子，计算等能级投影下的应力协方差。另一个选择很多等价的空间模式，让平均应力在各处相同，却允许一个方向特别。],[#out(first,[Part I]) placed a three-particle superposition on a three-sphere. #out(old,[Part II]) included the responses of matter, radiation and geometry. Two examples there are easy to conflate. One retained the three particles and an equal-energy projection of stress covariance. The other populated equivalent spatial modes to produce a homogeneous stress with one distinguished axis.])
#tbl((1.1fr,1fr,1.3fr),[#bi("前文算例","Earlier example")],[#bi("给定的量","Fixed input")],[#bi("本篇的检查","Test here")],
 [#bi("三个量子","Three quanta")],[$k=1024, m R=1$],[#bi("把单位还原","Restore physical units")],
 [#bi("轴对称三球面","Axial three-sphere")],[$k=2,4,…$],[#bi("静态约束和散射","Equilibrium and scattering")])

#sub("固定三个量子会怎样？","If we keep the three quanta")

#bi([上篇静态模型取 $Lambda R^2=3/2$。暂用 Planck 温度、偏振及低多极偏振的平直参考模型参数 $H_0=67.27$ km/s/Mpc、$Omega_Lambda=0.6834$ 定标。#refc(10) 这是一个条件检验，不能把闭模型的参数说成已经从数据拟合出来。],[The static model sets $Lambda R^2=3/2$. For a conditional test, use the flat Planck temperature and polarisation reference with $H_0=67.27$ km/s/Mpc and $Omega_Lambda=0.6834$.#refc(10) These numbers have not been fitted in the closed model.])
$ R^(-1)=H_0 sqrt(2 Omega_Lambda)=1.67760 times 10^(-33) "eV", quad R=3812 "Mpc". $

#bi([定义 $X=1025 ell_"P"/R=1.4084 times 10^(-58)$，其中 $ell_"P"$ 为普朗克长度。沿用上篇二阶界，在修正的压强比满足 $abs(w)<0.05$ 的两段，连通贡献相对于直接粒子能量的绝对值满足],[Let $X=1025 ell_"P"/R=1.4084 times 10^(-58)$ with Planck length $ell_"P"$. Apply the second-order bound of Part II in the two intervals where the correction has $abs(w)<0.05$. The connected term relative to the direct particle energy satisfies])
$ abs(F_"conn"/F_"direct") lt.eq 0.005652 X^2 < 1.13 times 10^(-118). $
#proof("只把长度单位换回来，固定粒子数和模式。这个界没有限制宇宙中所有可能的高占据态。","Only the physical length scale has changed. Occupations and modes are fixed. This bound does not cover arbitrary highly occupied states.")

#sub("为什么不能只看压强过零？","Why is a pressure zero insufficient?")

#bi([上篇还有一束光的检验。在轴对称模型的两次零压强时刻，局部光束的额外聚焦只有同密度均匀尘埃预测的约 49% 和 61%。这两个数比较的是*很小的增量*。要考察真实透镜，需要指定光源、光路和扰动谱，后半篇将逐一补上。],[Part II tested local light focusing at two pressure zeros of the axial model. The extra focusing was about 49% and 61% of the prediction for homogeneous dust of equal density. These percentages compare *small increments*. An observable lensing test also requires a source, propagation distances and a perturbation spectrum. The second half supplies them.])

#sec(11,II,"一道不需要扫描质量的温度上限","A temperature bound independent of mass")

#bi([改看轴对称闭宇宙。用 $u$ 表示体积半径与 $R$ 的比，$s$ 标记静态过去，$0$ 标记今天。设宇宙从最小半径单调膨胀，宏观场处于上篇的定态，辐射为随体积绝热演化的理想流体，宇宙学常数为正。],[Consider the closed axial universe. Write $u$ for the volume radius in units of $R$, with subscripts $s$ for its static past and $0$ for today. Assume monotone expansion from minimum radius, the stationary field occupations of Part II, adiabatic perfect radiation and a positive cosmological constant.])

#bi([在静止点，膨胀率、剪切和体积加速度都为零。加速度方程给出下式，其中 $p_phi$ 为三个主压强的平均。],[At equilibrium the expansion, shear and volume acceleration vanish. The acceleration equation gives, with $p_phi$ the mean principal pressure,])
$ rho_(r,s)=rho_Lambda-1/2(rho_(phi,s)+3p_(phi,s)) lt.eq rho_Lambda. $

#bi([不等式用到了定态的非负占据。设一个模式的物理动量为 $p$，能量为 $E$，它的动能和势能按定态平衡，平均压强与密度之比为 $p^2/(3E^2) gt.eq 0$。加多个这样的模式，也不会使可用的辐射增多。],[The inequality uses nonnegative stationary occupations. For physical momentum $p$ and energy $E$, stationary kinetic and potential terms balance, giving mean pressure divided by density $p^2/(3E^2) gt.eq 0$. Adding such modes cannot increase the available radiation.])
$ rho_(gamma,0) (u_0/u_s)^4 lt.eq rho_(r,s) lt.eq rho_Lambda, quad
 u_0/u_s lt.eq (Omega_Lambda/Omega_(gamma,0))^(1/4). $

#bi([只数光子，$T_0=2.7255$ K 给出 $Omega_(gamma,0)=5.4648 times 10^(-5)$。膨胀因子至多 10.575。若光子保持热分布并按同样规律稀释，最高温度是 *28.82 K*。按 $z_*=1089.95$ 换算的参考温度为 *2973 K*。只靠调质量或增加占据数，所需的辐射能量仍至少差 $1.13 times 10^8$ 倍。#refc(10)],[Photons alone at $T_0=2.7255$ K give $Omega_(gamma,0)=5.4648 times 10^(-5)$. The expansion factor is at most 10.575. For thermal photons obeying this scaling the maximum is *28.82 K*. The reference $z_*=1089.95$ corresponds to *2973 K*. Varying masses or occupations still leaves at least a factor $1.13 times 10^8$ missing in radiation energy.#refc(10)])
#panel[#bi([这是热史的矛盾。推导只用了能量随体积的稀释律，无需假定各方向的光都会有相同红移。若加入再加热或改动静态支撑物，必须重新做这道检验。],[The conflict is thermal. The argument uses dilution with volume and requires no direction-independent redshift. Reheating or different support for the static state would require a new test.])]

#sub("差一百倍的温度，为什么会差一亿倍的能量？","How a temperature gap becomes an energy gap")

#bi([热光子能量密度随温度的四次方增长。即使把静止点全部可用辐射都算成光子，温度也只到上面的上限。若保留其他相对论成分，可分给光子的份额还会减小。],[Thermal photon energy density grows as the fourth power of temperature. Even assigning all radiation at equilibrium to photons only reaches the stated bound. Other relativistic species would reduce the photon share.])

#sec(12,II,"既然热史失败，还能从它学到什么？","What can the failed thermal history teach us?")

#bi([上篇找到一项随体积反比稀释的正修正。增长质量，能让这项修正变大吗？这个问题仍可在原模型里独立回答。记 $mu=m R$，$K=k(k+2)$，$n^2=K+mu^2$。用上篇的共形时间 $eta<0$。无扰动半径和经缩放的复场模式 $Y=u y_0$ 满足],[Part II found a positive correction diluting inversely with volume. Can increasing the mass enlarge it? That question remains well defined in the original model. Write $mu=m R$, $K=k(k+2)$, $n^2=K+mu^2$. In the conformal time $eta<0$ of Part II the reference radius and rescaled complex field $Y=u y_0$ satisfy])
$ u=-coth(eta/sqrt(2)),quad Y''+Omega^2 Y=0,quad
 Omega^2=n^2+(mu^2-1)(u^2-1), $
$ Y tilde.op e^(-i n eta) quad (eta -> -infinity). $

#bi([对 $mu>3/sqrt(8)$，令 $w=sqrt(2mu^2-9/4)$。在很晚时有两支对数振荡。将方程化为超几何方程后，可以精确计算两支的幅度比，见 #j(62)。],[For $mu>3/sqrt(8)$ write $w=sqrt(2mu^2-9/4)$. Two logarithmic oscillations survive at late times. A hypergeometric reduction gives their exact amplitude ratio, #j(62).])
$ u^(1/2)Y=A_+ u^(i w)+A_- u^(-i w)+o(1), quad nu=sqrt(2)n, $
$ q=abs(A_+/A_-)=sqrt((cosh(pi(nu-w)))/(cosh(pi(nu+w)))) lt.eq sqrt(2)e^(-pi w). $

#bi([为什么要看这个很小的比值？守恒的 Wronskian 固定了两支强度的差。晚期场密度乘 $u^3$ 后作周期平均，读到的却是强度的和。若其中一支原本不存在，微小扰动可以在一阶产生它的振幅，但强度要到二阶才有。在原来就很弱的分支上，一阶强度变化也很小。],[Why care about the smaller branch? A conserved Wronskian fixes the difference of the two intensities. The cycle average of the field density after multiplication by $u^3$ reads their sum. If one branch is initially absent, its amplitude can appear at first order while its intensity only appears at second order. A weak initial branch likewise suppresses the first intensity variation.])

#bi([定标后，上篇的 $mu=1.6$ 仅为 $2.684 times 10^(-33)$ eV。一次二次量的完整平均要跨越约 6.39 倍半径。把这个周期平均值直接代进星系增长方程，没有时间尺度上的依据。],[With the above calibration, $mu=1.6$ means only $2.684 times 10^(-33)$ eV. One average of the quadratic terms spans a factor of roughly 6.39 in radius. Treating it as instantaneous dust for structure growth lacks a separation of timescales.])

#panel[#bi([这里的“弱支”指相反时间频率成分。它并没有被当成另一粒负质量粒子。两种频率的混合由初始态及膨胀史决定，改变早期历史就会改变混合。],[The weaker component has the opposite temporal frequency. Neither component is a negative-mass particle. Mixing depends on the incoming state and the expansion history, so changing that history changes the answer.])]

#sec(13,II,"能用更密的波纹救回这个效应吗？","Can shorter wavelengths rescue the response?")

#bi([仍用上篇的占据参数 $epsilon$。乘 $u^3$ 再平均，直接场项为 $epsilon D_1$，轴向减各向同性的场响应为 $epsilon^2 D_2$。对上篇的偶数 $k gt.eq 2$ 这一族，#j(63)–#j(64) 给出统一上界。],[Keep the occupation parameter $epsilon$ of Part II. After rescaling by $u^3$ and averaging, the direct field gives $epsilon D_1$ and the axial minus isotropic field response is $epsilon^2 D_2$. For all even $k gt.eq 2$ in that family, #j(63)–#j(64) yield a uniform bound.])
$ abs(D_2/D_1) lt.eq
 (2 ln 2+9/8+(9pi sqrt(mu^2-1))/(16 sqrt(2)))
 min(1,2 sqrt(2)e^(-pi w)). $
#chart("past")
#caption(bi([实线允许任意上述 $k$。虚线利用 $k=2$ 的额外信息。散点是直接积分得到的系数比绝对值。小质量端的深谷始于一次变号。],[Solid, all allowed $k$. Dashed, the sharper $k=2$ result. Points show the magnitude obtained by integration. A sign change accounts for the early dip.]))

#bi([在 $mu=1.6,k=2$，独立散射计算给出 $D_2=1.95379 times 10^(-8)$，$D_2/D_1=2.97081 times 10^(-8)$，与上篇相符。到 $m=10^(-28)$ eV 时，连对所有这些 $k$ 放宽的比值上界都小于 $10^(-115011)$。物理比值还要乘 $epsilon$。],[At $mu=1.6,k=2$ the independent scattering calculation gives $D_2=1.95379 times 10^(-8)$ and $D_2/D_1=2.97081 times 10^(-8)$, reproducing Part II. At $m=10^(-28)$ eV even the uniform bound falls below $10^(-115011)$. The physical ratio carries another factor $epsilon$.])
#proof("要点在于只界定场的特定周期平均。几何的主项仍可按半径负二次方稀释，对应上篇的 −1/3。上界也没有涵盖轻场慢支或另外制备的入射态。","The bound concerns only a specified cycle mean of the field. Geometry can still contribute the inverse-square term with the −1/3 scaling of Part II. Light slow branches and different incoming states lie outside this bound.")

#sub("换掉哪一条假设？","Which assumption changes next?")

#bi([静态过去提供了清楚的入射频率，却挡住了热宇宙。接下来放弃静态平衡和三球面，采用平直、早期由辐射主导的模型。保留同样的比较原则，让有方向的驻波和均匀分布的驻波以相同预算出发，再找回几何对物质的反作用。],[The static past supplied a clean incoming frequency but blocked a hot thermal history. We now drop static equilibrium and the three-sphere, using a flat model with early radiation domination. We keep the comparison between oriented and isotropically distributed waves at equal initial budget, then follow the action of geometry back on matter.])

#sec(14,III,"怎样叠加两支波而不暗中多放一份能量","How to superpose waves at fixed energy input")

#bi([把一支波放在膨胀、空间平直的宇宙里。波矢沿 $z$。最小的均匀例子用两种互相独立、质量相同的实标量场，分别承载余弦和正弦形状。也可看成一个复场的两个实分量。],[Take a wavevector along $z$ in an expanding, spatially flat universe. A minimal homogeneous construction uses two independent real scalar fields of equal mass for the cosine and sine profiles. Equivalently, they can be the two real components of a complex field.])
$ phi_c=phi(t) cos(q z), quad phi_s=phi(t) sin(q z). $

#bi([把两份应力相加，平方项里的 $cos^2+sin^2$ 消掉位置依赖，两个动量密度正好抵消。波的方向仍在压强里。多加一种波长，就再加一对这样的分量。波与波只通过共同的度量相互影响。],[Adding their stresses removes spatial dependence via $cos^2+sin^2=1$. The momentum densities cancel, leaving a direction in the pressure. Use another pair for another wavelength. The only interaction between pairs is through the common metric.])
$ "d"s^2=-"d"t^2+a^2 [e^(-b)("d"x^2+"d"y^2)+e^(2b)"d"z^2]. $

#bi([这是轴对称 Bianchi I 几何。$a^3$ 给出体积因子，$b$ 量出轴向相对于平均的拉伸。平直空间切片也能有这种形变。对每一对波，令 $p=q e^(-b)/a$，则],[This is an axisymmetric Bianchi I geometry. The volume factor is $a^3$ and $b$ is the logarithmic axial stretch relative to the mean. Flat spatial slices allow such evolution. For each pair let $p=q e^(-b)/a$. Then])
$ rho_phi=1/2[dot(phi)^2+(m^2+p^2)phi^2], quad
 P_z-P_x=p^2 phi^2. $

#bi([参照解把同一波长的初始平方幅度均分给 $x,y,z$，故 $b=0$。两边在初始各向同性的空间有相同总应力能量密度。对齐支的剪切由压强差动态产生。],[Split the initial squared amplitude for each wavelength equally among $x,y,z$ in the reference solution. It has $b=0$. The two preparations have equal initial energy density on the isotropic geometry. Pressure differences generate shear dynamically in the aligned preparation.])
#panel[#bi([这里是多个分量的经典场，可以代表高占据的条件分支。把同一实场的任意两种傅里叶模式直接相加，会多出空间干涉项。#j(7) 的两粒子态也不会自动生成这组宏观初值。],[These are classical components, possibly representing high-occupation conditional branches. Coherent Fourier modes of one real field generally introduce spatial interference. The state in #j(7) does not by itself prepare these macroscopic initial data.])]

#sub("怎样读这里的“叠加”","Two meanings of superposition")

#bi([两粒子态的相位能改变应力协方差。这里则让两组应力先相加，度量再作用回每一支。即使两组分量没有可观测的相对相位，第二种交叉效应也能存在。把后一种信号当成前一种量子相干的证据，会超出计算能说明的范围。],[In the two-particle example a phase changes the stress covariance. Here the stresses add and the resulting geometry acts on both waves. This second kind of cross term survives even without an observable relative phase. Detecting it would not, by itself, establish quantum coherence.])

#sec(15,III,"让空间、物质和辐射共同演化","Evolving shape, matter and radiation together")

#bi([以约化普朗克质量 $M=(8pi G)^(-1/2)$ 为单位，$H=dot(a)/a$。场分别满足 Klein–Gordon 方程。把几何代入爱因斯坦方程，取时间分量和纵横空间分量之差。点表示宇宙固有时导数。],[Use reduced Planck mass $M=(8pi G)^(-1/2)$ and $H=dot(a)/a$. Each field obeys a Klein–Gordon equation. Take the time component and the difference of longitudinal and transverse Einstein equations. Dots denote cosmic proper-time derivatives.])
$ H^2=(rho_r+rho_b+sum_j rho_j+rho_Lambda)/(3 M^2)+dot(b)^2/4, $
$ dot.double(b)+3H dot(b)=2/(3M^2) (sum_j p_j^2 phi_j^2+Pi_r), $
$ dot.double(phi)_j+3H dot(phi)_j+(m^2+p_j^2)phi_j=0. $

#bi([第一式中的 $rho_b$ 指重子，$Pi_r$ 是辐射的纵向减横向压强。由场方程可以单独核对 $dot(rho)_j+3H(rho_j+overline(P)_j)=-dot(b) p_j^2 phi_j^2$，其中 $overline(P)$ 是三个主压强的平均。形变会做功。],[Here $rho_b$ is baryonic and $Pi_r$ is the longitudinal minus transverse radiation pressure. With mean principal pressure $overline(P)$, each field obeys $dot(rho)_j+3H(rho_j+overline(P)_j)=-dot(b) p_j^2 phi_j^2$. Deformation does work.])

#sub("允许一部分辐射自由飞行","Let part of the radiation free-stream")

#bi([设辐射中有初始份额 $f_"fs"$ 的无质量粒子各向同性出发，随后无碰撞。沿测地线，三个协变空间动量守恒。对初始方向余弦 $v$ 平均单粒子的能量，得到],[Let an initial fraction $f_"fs"$ consist of massless particles released isotropically and then collisionless. Covariant spatial momenta are conserved. Average the energy over initial direction cosine $v$ to obtain])
$ U(b)=integral_0^1 sqrt(e^b (1-v^2)+e^(-2b)v^2) "d"v
   =1+2b^2/5+O(b^3). $
$ rho_r=rho_r^0 [1+f_"fs"(U-1)], quad
 Pi_r=-rho_r^0 f_"fs" U'(b), quad rho_r^0 ∝ a^(-4). $

#bi([小形变下它给出恢复力。这个机制在磁场引起的宇宙各向异性中已有研究。#refc(9) 这里换成驻波源。计算两种情况，$f_"fs"=0$ 和 $0.408744$。后者近似相对论性中微子所占的份额，忽略退耦的有限时长。],[This is a restoring force for small strains. The mechanism has been studied for magnetic anisotropy.#refc(9) We substitute standing-wave forcing. Use either $f_"fs"=0$ or $0.408744$, approximately the relativistic neutrino fraction. The duration of decoupling is neglected.])

#proof("这些方程的非线性积分与后面的微扰计算分别实现。第一式选取正的膨胀根，场无自相互作用。初始总动量和空间曲率为零，不能由此推出所有方向上的膨胀率永远相同。","The nonlinear evolution and perturbative treatment are implemented separately. Use the expanding root of the constraint and no scalar self-interaction. Vanishing total momentum and spatial curvature do not enforce equal directional expansion rates at later times.")

#sec(16,III,"把起振时刻定成一把尺","Use the onset of oscillations as a scale")

#bi([取今天 $a=1$，$H_(100)=100$ km/s/Mpc，$h=H_0/H_(100)$，$omega_i=Omega_i h^2$。假定辐射自由度固定，记 $H_r=H_(100) sqrt(omega_r)$。在纯辐射背景上 $H=H_r/a^2$。定义],[Set $a=1$ today, $H_(100)=100$ km/s/Mpc, $h=H_0/H_(100)$ and $omega_i=Omega_i h^2$. Hold the relativistic content fixed and put $H_r=H_(100) sqrt(omega_r)$. A radiation background has $H=H_r/a^2$. Define])
$ a_m=sqrt(H_r/m), quad x=a/a_m, quad beta=q/(m a_m), quad
 alpha=Phi_i^2/M^2. $

#bi([这里 $Phi_i$ 是一对场共同的初始径向幅度。$x=1$ 表示背景膨胀率等于场质量，$x=beta$ 表示物理动量等于质量。$beta$ 大的波长更短，可能在 $x=1$ 以前就开始振荡。],[Here $Phi_i$ is the initial radial amplitude of one pair. At $x=1$ the reference expansion rate equals the field mass. At $x=beta$ the undeformed physical momentum equals the mass. Shorter waves have larger $beta$ and may oscillate before $x=1$.])

#sub("先做一次不受形变影响的演化","First evolve without a shape response")

#bi([令 $v=x phi/Phi_i$。无量纲共形时间为 $tau=a_m m eta$，在纯辐射极限 $x=tau$。取正则冻结初值，舍弃随 $1/x$ 发散的分支。这里撇号表示对 $x$ 求导。],[Set $v=x phi/Phi_i$. Dimensionless conformal time is $tau=a_m m eta$ and $x=tau$ in the radiation limit. Select the regular frozen branch and discard the solution in which the field diverges as $1/x$. Primes here denote $x$ derivatives.])
$ v''+(x^2+beta^2)v=0, quad v(0)=0, quad v'(0)=1. $

#bi([把 $b=alpha B+O(alpha^2)$ 代入 #j(15)。$gamma$ 的来源是 $U''(0)=4/5$，正规解靠近原点时与 $x^2$ 成正比。],[Put $b=alpha B+O(alpha^2)$ in #j(15). The coefficient $gamma$ follows from $U''(0)=4/5$. The regular solution starts quadratically.])
$ (x^2 B')'+gamma B=(2/3)beta^2 v^2, quad
 gamma=8 f_"fs"/5, quad B tilde.op (2 beta^2 x^2)/(3(6+gamma)). $
#panel[#bi([这一步只求最早的激发系数。晚期会有重子、场本身和宇宙学常数。不把辐射主导的膨胀率一路延用到今天。],[This step extracts a production coefficient. Baryons, the field and vacuum energy matter later. The radiation expansion law is not extrapolated to today.])]

#sub("初值中的一个细节","A point about the initial condition")

#bi([虽然 $q/a$ 随 $a$ 变小而发散，辐射期的 $H$ 发散得更快。因而向过去追溯时，$q/(a H)$ 趋于零，冻结初值是自洽的。正则解为 $v=x-beta^2 x^3/6+O(x^5)$。若把一个已经处于高速振荡的粒子气体一直往前推，得到的早期应力会不同。],[Although $q/a$ diverges towards the past, the radiation-era $H$ grows still faster. Thus $q/(a H)$ tends to zero and a frozen initial field is consistent. The regular solution is $v=x-beta^2 x^3/6+O(x^5)$. A freely streaming gas extrapolated all the way back would have a different early stress.])

#sec(17,III,"丰度公式里，哪一项需要预先给定？","Which part of the abundance is an input?")

#bi([当 $x$ 足够大，场快速振荡。将振荡能量除以频率得到作用量。令 $Ω=sqrt(x^2+beta^2)$，可定义正的极限],[At large $x$ the field oscillates rapidly. Divide oscillator energy by frequency to obtain an action. For $Ω=sqrt(x^2+beta^2)$ the positive limit is])
$ I(beta)=lim_(x->infinity) (v'^2+Ω^2 v^2)/(2 Ω)
  = (pi e^(-pi beta^2/4))/(2 abs(Gamma(3/4+i beta^2/4))^2). $

#bi([一个复算方法是把 $v=x e^(-i x^2/2) M_K(3/4+i beta^2/4,3/2,i x^2)$ 代回方程。这里 $M_K$ 是 Kummer 函数。其大参数展开有一对共轭项，单项前因子模为 $Gamma(3/2)e^(-pi beta^2/8)/abs(Gamma(3/4+i beta^2/4))$，乘上 $x^(-1/2)$。作用量是前因子模平方的两倍。#refc(8)],[Substitute $v=x e^(-i x^2/2) M_K(3/4+i beta^2/4,3/2,i x^2)$, with Kummer function $M_K$. Its asymptotic expansion contains two conjugate terms proportional to $x^(-1/2)$, each with coefficient of magnitude $Gamma(3/2)e^(-pi beta^2/8)/abs(Gamma(3/4+i beta^2/4))$. Twice its square gives the action.#refc(8)])

#sub("恢复能量单位","Restore energy units")
$ rho_phi tilde.op M^2 m^2 alpha I / x^3, quad
 omega_"direct" = (omega_r alpha I)/(3 a_m). $

#bi([第一式可以直接从 #j(14) 代回。用 $a_m^4=H_r^2/m^2$ 并除以 $3M^2 H_(100)^2$，得到第二式。它假设起振后作用量绝热保存，且今天 $q/m ≪ 1$。在模型中，给定初始幅度就预测丰度。反过来指定丰度，得到的就是需要制备的幅度。],[The first expression follows from #j(14). Use $a_m^4=H_r^2/m^2$ and divide by $3M^2 H_(100)^2$ for the second. This assumes adiabatic conservation after production and $q/m ≪ 1$ today. A specified initial amplitude predicts an abundance. Specifying the abundance instead determines what must be prepared.])

#bi([例如 $beta=0$，$I=1.046050$。取 $omega_r=4.18258 times 10^(-5)$、$omega_d=0.1202$，在 $m=10^(-22)$ eV 需 $Phi_i/M approx 0.05533$。#j(27) 的独立求解给出 0.055315。这一例没有方向压强差，几何形变反馈严格为零。],[For $beta=0$ one gets $I=1.046050$. Take $omega_r=4.18258 times 10^(-5)$ and $omega_d=0.1202$. At $m=10^(-22)$ eV this requires $Phi_i/M approx 0.05533$. The independent solver in #j(27) gives 0.055315. There is no anisotropic pressure in this example and the shape feedback vanishes identically.])

#sub("同一丰度可以来自不同的初始振幅","Different initial amplitudes, equal abundance")

#bi([取 $m=10^(-19)$ eV。若只放一种波长并让它独占预算，需要的初值如下。两种波同时存在时，要按预算份额的平方根降低各自振幅。],[At $m=10^(-19)$ eV each row assumes the indicated mode takes the entire budget. With two wavelengths present, multiply each amplitude by the square root of its share.])
#tbl((1fr,1fr,1fr,1fr),[$beta$],[0],[1.2],[4],
 [$I$],[1.04605],[0.458095],[0.12512],
 [$Phi_i/M$],[0.009839],[0.01487],[0.02845])

#sec(18,III,"把波自己改变的几何代回去","Let the wave feel the geometry it changed")

#bi([先只放一种波。轴向和各向同性两边在一阶有相同的体积膨胀修正。两者相减，公共项消失。轴向波数平方带有 $e^(-2b)$，故 $Delta v=alpha Z+O(alpha^2)$ 满足],[Begin with one wavelength. At first order the aligned and isotropic backgrounds have identical volume responses. Subtraction cancels this common term. The axial squared momentum includes $e^(-2b)$, so $Delta v=alpha Z+O(alpha^2)$ obeys])
$ Z''+Omega^2 Z=2beta^2 B v, quad Z(0)=Z'(0)=0. $

#bi([将 #j(17) 的作用量对这条扰动求导。若只看有限时间，频率也要变。这里先写渐近结果，带有限截断修正的算法见 #j(70)。],[Vary the action of #j(17). The perturbed frequency matters at finite time. Here is the asymptotic expression. The finite-cut correction appears in #j(70).])
$ J=lim_(x->infinity)(v' Z'+Omega^2 v Z)/Omega, quad s=alpha J/I+O(alpha^2). $
#chart("sign")
#caption(bi([纵轴是 $1000 J/I$，尚未乘 $alpha$。竖线标的是理想辐射算例的一个零点区间。交叉检查采用不同截断和不同算法。],[Vertical scale, $1000 J/I$ before multiplication by $alpha$. The vertical line marks a bracket for one zero in perfect radiation. Independent algorithms and cutoffs are used.]))

#bi([理想辐射下，$beta=0.9$ 的 $J/I$ 在 $[0.00748916,0.00748957]$，$beta=1.2$ 的在 $[-0.00616297,-0.00616199]$。另外两个有界计算把一个零点夹在 1.11765 与 1.11770 之间。零点存在用到连续性，附录的尾界在这段紧区间上一致。没有证明唯一。],[For a perfect bath, $J/I$ lies in $[0.00748916,0.00748957]$ at $beta=0.9$ and $[-0.00616297,-0.00616199]$ at $beta=1.2$. Two further enclosures bracket a zero between 1.11765 and 1.11770. Continuity follows from the uniform tail bounds on this compact interval. Uniqueness is not assumed.])
#proof("虽然源项里的 B 可以始终为正，振子的速度会反向。最终改变的是作用量，符号不能只从形变的方向判断。","Even if B stays positive, oscillator velocity reverses. The sign of the late action change does not follow from the sign of the deformation.")

#sec(19,III,"一种波改变了另一种波的振荡","One wave changes another wave’s oscillation")

#bi([让两支波共用一个空间。长波记作 L，$beta_L=1.2$，短波记作 S，$beta_S=4$。初始平方幅度分别为 $alpha_i$。各自解出 $v_i$ 和 $B_i$ 后，线性阶的形变为 $sum_i alpha_i B_i$。把每一份形变分别代回每一支场。],[Let two waves share a metric. Call them L for the longer, $beta_L=1.2$, and S for the shorter, $beta_S=4$. Their squared amplitudes are $alpha_i$. After solving for $v_i$ and $B_i$ the linear strain is $sum_i alpha_i B_i$. Feed each strain into each field.])
$ Z_(i j)''+Omega_i^2 Z_(i j)=2beta_i^2 B_j v_i, quad
  Omega_i^2=x^2+beta_i^2. $

#bi([第一个下标是*接受影响的波*。令 $J_(i j)$ 为把 $Z_(i j)$ 代入上一页得到的第 $i$ 支作用量变化系数，初值均为零。由于先后顺序会影响结果，$J_(i j)$ 与 $J_(j i)$ 不必相等。],[The first index denotes the *receiving* wave. Define $J_(i j)$ by inserting the zero-initial-data variation $Z_(i j)$ in the preceding formula for wave $i$. Timing matters, so $J_(i j)$ need not equal $J_(j i)$.])
#chart("history")
#caption(bi([以 $m=10^(-19)$ eV、三比一预算及自由飞行辐射为例。两幅图横轴刻度不同。右图给一阶形变，各波形变已乘自己的 $alpha_i$。],[The three-to-one example at $10^(-19)$ eV with free-streaming radiation. The horizontal scales differ. Each first-order strain on the right includes its own $alpha_i$.]))

#bi([短波先起振。在长波还没走完第一个周期以前，短波已经改动了它感受到的物理波长。等长波建立起可观的形变，短波却已经振荡了多次。两个方向的交换就这样相差了两个数量级。],[The short wave oscillates first. Before the long wave completes its first cycle, its physical wavelength has already changed. By the time the long wave produces appreciable strain, the short wave has undergone many oscillations. The two responses differ by over two orders of magnitude.])

#proof("图中的“先”指同一宇宙中动力学的先后。两组场在同一时刻设初值。交换计算标签不会改变最后的总量。若数值上强行把两条非对角响应设为同一个值，必须取它们的算术平均，才能保留总量。","The ordering in the figure is dynamical. Both fields are prepared together. Relabelling cannot change the total. If the two off-diagonal responses are to be represented by one symmetric entry, the arithmetic mean is required to preserve that total.")

#sec(20,III,"两个负修正，为什么合计会是正的？","How can two losses produce a gain?")

#bi([把最低阶直接丰度固定为 $omega_d$。设短波所占份额为 $f$，向量 $d=(1-f,f)^top$。定义 $C=3 omega_d a_m/omega_r$，故 $alpha_i=C d_i/I_i$。同轴例子直接相加得到],[Fix the leading direct abundance at $omega_d$. Write $d=(1-f,f)^top$ for the shares, with $f$ the short-wave fraction. Set $C=3 omega_d a_m/omega_r$, so $alpha_i=C d_i/I_i$. Adding the aligned contributions gives])
$ s = (sum_(i,j) alpha_i alpha_j J_(i j))/(sum_i alpha_i I_i)+O(C^2)
    = C d^top A d+O(C^2), quad A_(i j)=J_(i j)/(I_i I_j). $

#bi([矩阵按长、短排序。下标 L 与 S 总是先写接收者，再写形变的来源。取 $f_"fs"=0.408744$ 对应的辐射极限，积分至 $x=64$，得到],[Order the matrix by L and S. Each entry names receiver first, then source. In the radiation limit with $f_"fs" approx 0.408744$, integration to $x=64$ gives])
$ A approx mat(-0.010878,1.834601;-0.010343,-0.765799). $

#bi([取 $f=1/4$ 和 $m=10^(-19)$ eV，则 $C=1.01263 times 10^(-4)$。把每一项乘 $10^6$，单位为百万分之一。],[Take $f=1/4$ and $m=10^(-19)$ eV, hence $C=1.01263 times 10^(-4)$. Multiply each term by $10^6$ to read it in parts per million.])
#tbl((1.65fr,1fr,1fr),[#bi("接收者","Receiver")],[#bi("长波引起","From L")],[#bi("短波引起","From S")],
 [#bi("长波 L","Long wave L")],[−0.620],[*+34.833*],
 [#bi("短波 S","Short wave S")],[−0.196],[−4.847])

#bi([把四格相加，约为 $+29.17$。如果遗漏交叉项，就只会看到 $-5.47$。沿同一条混合曲线取极值，短波份额约为 0.355 时达到约 $+32.1$。这只是在指定两个波数之间分配预算。],[The four entries sum to about $+29.17$. Dropping cross terms gives $-5.47$. The maximum on this mixing curve is about $+32.1$ at a short-wave share near 0.355. This optimises allocation only between the two chosen wavenumbers.])
#panel[#bi([*符号检查*　#j(68)–#j(71) 用区间算术和无穷尾界独立得到 $0.28535 < d^top A d < 0.29078$。两个对角元的上界都小于零。改用理想辐射，组合系数落在 0.29930 与 0.29933 之间。],[*Sign check*   Independent interval arithmetic and infinite tails in #j(68)–#j(71) give $0.28535 < d^top A d < 0.29078$. Both diagonal entries are bounded above by negative numbers. For a perfect bath the mixed coefficient lies between 0.29930 and 0.29933.])]

#sub("一个可以直接按计算器的判据","A test with a pocket calculator")

#bi([若两项自响应都为负，存在某种正份额组合给出正修正，当且仅当 $(A_(L S)+A_(S L))/2 > sqrt(A_(L L) A_(S S))$。把二次式除以 $f(1-f)$，再对正的比值 $f/(1-f)$ 用算术几何平均不等式即可。这里左边为 0.9121，右边只有约 0.0913。],[With negative diagonal entries some positive allocation yields a gain exactly when $(A_(L S)+A_(S L))/2 > sqrt(A_(L L) A_(S S))$. Divide by $f(1-f)$ and apply the arithmetic–geometric mean inequality to the positive odds $f/(1-f)$. The two sides here are 0.9121 and about 0.0913.])

#sec(21,III,"能不能再多叠几种波，把它堆大？","Can we keep stacking wavelengths?")

#bi([先换方向。用单位向量 $n$ 表示一支波的轴，定义去迹矩阵 $Q(n)=n n^top-I/3$。同一波长若有若干方向，取它们按初始平方幅度加权的平均 $Q_i$。一阶空间度量的形变为 $3 sum_j alpha_j B_j Q_j$。第 $i$ 组看到的方向因子为],[First vary the orientation. A wave axis $n$ has traceless matrix $Q(n)=n n^top-I/3$. Average over directions at each wavelength with initial squared-amplitude weights to get $Q_i$. The first-order spatial strain in the metric is $3 sum_j alpha_j B_j Q_j$. Contracting with the receiving direction gives])
$ P_(i j)=3/2 "tr"(Q_i Q_j), quad
 s=C sum_(i,j) d_i d_j P_(i j) A_(i j)+O(C^2). $

#bi([两个单一方向夹角为 $theta$ 时，$P_(i j)=(3cos^2 theta-1)/2$。垂直时交叉项变为原来的负一半。若三轴等分，则 $Q=0$。由于 $abs(P_(i j)) lt.eq 1$，增加波的种类并不能让每一项都免费获得一整份初始能量。],[For two individual axes separated by $theta$, $P_(i j)=(3cos^2 theta-1)/2$. Perpendicular axes give minus one half the aligned cross term. Equal population of three orthogonal axes gives $Q=0$. Since $abs(P_(i j)) lt.eq 1$, each extra term cannot also receive the full initial budget.])

#sub("覆盖连续波数的一条保守界","A conservative bound across wavenumbers")

#bi([记 $B_(j,0)^infinity$ 为把第 $j$ 支单独放入理想辐射所得的最终单位形变。定义 $S=sum_j alpha_j B_(j,0)^infinity$。#j(66)–#j(67) 证明，对本文两种辐射模型的最低阶响应，任意有限个同质量的波长都有],[Let $B_(j,0)^infinity$ be the final unit strain of wave $j$ alone in perfect radiation. Put $S=sum_j alpha_j B_(j,0)^infinity$. Sections #j(66)–#j(67) show that for the leading response in either bath, with any finite number of wavelengths of equal mass,])
$ abs(J_(i j)/I_i) lt.eq 11 B_(j,0)^infinity, quad
 abs(s_"leading") lt.eq 11 S. $

#bi([例如 $S lt.eq 0.01$ 时，修正至多为直接场的 11%。这个界很宽，优点是与波数选择无关。$S$ 按各份正的上界相加，即使方向相抵也不减小。它无法排除强场状态、相干空间条纹或有自相互作用的模型。],[For example, $S lt.eq 0.01$ limits the correction to 11% of the direct field. The bound is loose but independent of the choice of wavenumbers. It adds positive envelopes even when directions cancel. It does not exclude strong fields, coherent spatial interference or self-interacting models.])
#proof("数值上另扫了 15 个波数的所有 105 个不同组合，每组可连续调整份额。极值落在扫描边缘，不能当作全局最优。","The numerical scan also covers 105 distinct pairs from 15 wavenumbers with continuous allocation. Its maximum is at an edge of the scan and is not a global optimum.")

#sub("若方向处于叠加态呢？","What if orientations are superposed?")

#bi([设条件分支具有不同方向。先解每一支再平均，用的是 $⟨"tr"(Q_i Q_j)⟩$，先平均应力则用 $"tr"(⟨Q_i⟩⟨Q_j⟩)$。二者正好相差一个协方差。轴向在三轴间等概率切换时，前者仍有自响应，后者为零。条件分支规则是额外物理假设。],[If different orientations label conditional branches, averaging solutions uses $⟨"tr"(Q_i Q_j)⟩$, whereas sourcing the metric with mean stress uses $"tr"(⟨Q_i⟩⟨Q_j⟩)$. The difference is a covariance. An equiprobable choice among the three axes retains a self term under the first rule and loses it under the second. The conditional-branch rule is an extra assumption.])

#sec(22,III,"回到没有展开过的背景方程","Return to the nonlinear background")

#bi([微扰推导假定起振时由辐射主导。现在加入重子和场对膨胀的作用，保留剪切平方与动量的完整指数因子，暂时略去很小的真空能。把 $tau$ 作为时间，以下撇号专指 $tau$ 导数。各组取 $y_i=phi_i/Phi_(i,0)$，并定义],[The expansion assumed radiation domination near onset. Restore baryons and the field in the expansion rate, the shear square and the full exponential dependence of physical momentum. Neglect the tiny early vacuum term. In this section primes denote $tau$ derivatives. Set $y_i=phi_i/Phi_(i,0)$ and define])
$ P_i=x^2 y_i', quad T=x^2 b', quad g=x'>0, quad
 Q_i=beta_i^2 e^(-2c_i b). $

#bi([这里的 $Q_i$ 是标量。轴向取 $c_i=1$，在横向平面两个方向等分时取 $c_i=-1/2$。参照解各组都取 $c_i=0$，其 $b$ 恒等于零。#j(15) 的约束精确化为],[Here $Q_i$ is a scalar. Use $c_i=1$ for axial waves, $-1/2$ for equal populations of both transverse axes. In the isotropic reference all $c_i=0$ and $b$ vanishes identically. The constraint of #j(15) becomes])
$ g^2 = 1+ (omega_b a_m x)/omega_r + f_"fs"[U(b)-1]+ T^2/(4 x^2)
    +sum_i alpha_i/6 [P_i^2/x^2+x^2(x^2+Q_i)y_i^2]. $
$ P_i'=-x^2(x^2+Q_i)y_i, quad
 T'=2/3 sum_i alpha_i c_i Q_i x^2 y_i^2-2 f_"fs" U'(b). $

#bi([以 $x$ 作独立变量时，把右端除以 $g$。正则初值为 $y_i=1$，各动量和 $b$ 都为零。代码交替迭代两支的共同幅度因子，直到轴向解晚期的总丰度等于目标。随后固定振幅，把取向改为均匀分布，重解另一套背景。],[When integrating in $x$ divide each right-hand side by $g$. The regular initial state has $y_i=1$, zero momenta and $b=0$. Iterate a common amplitude factor for both waves until the late axial abundance matches the target. Hold those amplitudes fixed, redistribute directions isotropically and solve another background.])

#sub("截断在哪里？","Where do we stop?")

#bi([例子 $m=10^(-19)$ eV 中 $a_m=1.175 times 10^(-8)$。在 $x=48$ 截出绝热作用量时，$a/a_"eq" approx 0.00192$。改变截断到 24、32、40，三比一例子的 $s$ 与最终数值相差不到 $3 times 10^(-11)$。这是截断稳定性检验，不能代替真实热史的不确定度。],[At $10^(-19)$ eV, $a_m=1.175 times 10^(-8)$. At the action matching cut $x=48$, $a/a_"eq" approx 0.00192$. Moving the cut to 24, 32 or 40 changes the three-to-one value of $s$ by less than $3 times 10^(-11)$. Cut stability does not measure the uncertainty in the thermal history.])
#proof("无量纲化后的方程及截断后的演化见 §72。非线性指均匀背景的非线性，尚未涉及星系坍缩。","Details of matching and subsequent evolution appear in §72. Nonlinearity here concerns the homogeneous background. Gravitational collapse is treated separately.")

#bi([例如令轴向和参照解都从相同的有限幅度开始，取单波 $beta=0.9$、理想辐射、不含重子。$alpha$ 从 0.01 降至 0.0001 时，两支作用量差除以 $alpha$ 从 0.0046891 降到 0.0045912，逼近区间计算中的 0.0045902。],[For one wave at $beta=0.9$ in perfect radiation without baryons, lower the common $alpha$ from 0.01 to 0.0001. The action difference divided by $alpha$ falls from 0.0046891 to 0.0045912, approaching the interval result near 0.0045902.])

#sec(23,III,"同样的物质预算，五种不同的摆法","One budget, several preparations")

#bi([固定 $m=10^(-19)$ eV，目标 $omega_d=0.1202$。两种波的共动波数分别为 220.40 和 734.67 每兆秒差距。预算中的 3∶1 指最低阶的晚期物质量。初始振幅、初始能量和粒子数不必都按三比一排列。],[Fix $m=10^(-19)$ eV and target $omega_d=0.1202$. The comoving wavenumbers are 220.40 and 734.67 per Mpc. The three-to-one ratio refers to the leading late matter budget. Initial amplitudes, early energies and particle counts need not all have this ratio.])
#tbl((1.65fr,1fr,1fr,1fr),[#bi("摆法","Preparation")],[$f$],[$10^6 s$],[#bi("温差¹","Sky¹")],
 [#bi("只有长波","Long only")],[0],[−1.10],[0.284],
 [#bi("同轴，三比一","Aligned, 3 to 1")],[0.25],[*+29.17*],[0.673],
 [#bi("同轴，等分","Aligned, equal")],[0.50],[+26.52],[1.061],
 [#bi("只有短波","Short only")],[1],[−77.55],[1.838],
 [#bi("短波横向等分","Short in plane")],[0.25],[−19.15],[0.017])
#caption(bi([¹ 第四列为形变引起的温度四极矩的全天均方根，单位为微开尔文，见下一页。各行独立调节总振幅。每行的两个参照计算使用相同初值。],[¹ Sky rms of the strain-induced temperature quadrupole in microkelvin, next page. The overall amplitude is adjusted separately in each row. Each comparison within a row holds the initial amplitudes fixed.]))

#sub("把第二行完整拆开","An audit of the second row")
$ (Phi_L,Phi_S)/M=(0.01287533,0.01422349), $
$ omega_"iso"=0.12019649355, quad
 Delta omega=0.00000350645, quad omega_"aligned"=0.12020000000. $

#bi([长波多留下约百万分之 34.21，短波少留下约百万分之 5.04，分母都是总场的最终丰度。调到目标后，短波实际份额是 0.249980。后面算结构时采用这个数。],[The long component gains 34.21 parts per million and the short component loses 5.04, both in units of final total field abundance. The resulting short-wave fraction is 0.249980. We propagate this value in the structure calculation.])
#panel[#bi([横向等分那一行用的是两支等强度的横向波对，可保持轴对称。它和把一束波直接旋转九十度的情形有不同的自响应。],[The last row splits the short component equally across two transverse axes, preserving axial symmetry. Its self-response differs from that of a single wave turned through ninety degrees.])]

#proof("给横向的每一对波指定相同的负向形变系数，计算中的物理动量平方就乘上 exp(b)。因此交叉项变号，短波的自响应也变成原来的四分之一。这个区别能解释表中最后一行。","Each wave of the transverse pair picks up exp(b) in its squared physical momentum. Hence the cross term changes sign and the short-wave self term is reduced to one quarter. This accounts for the last row.")

#sec(24,III,"这份形变会在天空中留下花纹吗？","Does a preferred axis leave a sky pattern?")

#bi([让光子从一次瞬时的末次散射出发，假定当时在当地各方向上温度相同。把有方向的膨胀一直积到今天。沿途空间协变动量守恒。令 $v$ 为今天光线与轴的夹角余弦，$Delta b=b_0-b_*$，最后得到],[Release photons isotropically in the local frame at instantaneous last scattering. Integrate the directional expansion to today. Spatial covariant momenta are conserved. With $v$ the observed direction cosine to the axis and $Delta b=b_0-b_*$ one obtains])
$ T(v) ∝ [e^(-Delta b)(1-v^2)+e^(2 Delta b) v^2]^(-1/2), $
$ (T(v)-overline(T))/overline(T)=-Delta b (3v^2-1)/2 + O((Delta b)^2). $

#bi([只测最终形变会出错。一个从末次散射就固定的形变，可以重新标定坐标而消去。留下可观测四极矩的是*末次散射以后形变的改变*。这个事实也使温度信号不随质量简单单调变化。],[A final strain alone would give the wrong answer. A strain frozen since last scattering can be absorbed by recalibrating the coordinates. The observable quadrupole depends on the *change after last scattering*. Its magnitude need not vary monotonically with mass.])

#sub("从起振一直算到今天","From oscillation onset to today")

#bi([起振后采用周期平均应力，加入真空能。假设相对论粒子始终无质量，光子到 $z_*=1089.95$ 后才自由飞行。由 $U(b-b_*)$ 计算光子对形变的反馈。三比一算例中得到],[Use cycle-averaged stress after onset and include vacuum energy. The relativistic relics stay massless in this calculation. Photons start free streaming at $z_*=1089.95$, with their feedback given by $U(b-b_*)$. For the three-to-one example,])
$ b_*=-1.592 times 10^(-6), quad b_0=-1.040 times 10^(-6), $
$ T_0 abs(Delta b)/sqrt(5) approx 0.673 "μK". $

#bi([在 $10^(-22)$ eV 时同样的分配给出约 17.8 μK。这里没有拟合真实天空。有限宽度的末次散射、再电离、真实中微子质量、原初温度扰动和观测遮罩都可能改变比较。后文的透镜统计量也没有把这个温度四极矩计入。],[The same allocation at $10^(-22)$ eV gives about 17.8 μK. This is a scale estimate. A sky fit would require a finite visibility function, reionisation, realistic neutrino masses, primordial temperature fluctuations and a mask. The lensing statistic below does not include this temperature quadrupole.])
#proof("数值表中保留了四极矩系数的正负。表中称为 rms 的一列取绝对值才是通常的均方根。","The files retain the sign of the quadrupole coefficient. Take the absolute value of the signed rms column for an ordinary rms.")

#sec(25,III,"如果只靠修正，能不能把振幅再调高？","Could a larger amplitude make the correction enough?")

#bi([回到标题里的“够”。把三比一例子的全部初始场幅度乘以 $lambda$。把相同幅度的各向同性参照解丰度与目标值之比记作 $F$，其最低阶随 $lambda^2$ 变化。共同的膨胀修正也记在 $F$ 内。反馈是两个应力的乘积，随 $lambda^4$ 变化。以 $s_0$ 表示 $F=1$ 时的最低阶修正比。],[Return to the question of sufficiency. Multiply both initial field amplitudes by $lambda$. Use $F$ for the equal-amplitude isotropic reference density in units of the target. Its leading term scales as $lambda^2$. It includes common expansion corrections. The response couples two stresses and scales as $lambda^4$. Write $s_0$ for the leading fractional correction at $F=1$.])
$ omega_"total"/omega_d approx F+s_0 F^2, quad s_0 approx 2.92 times 10^(-5). $

#sub("第一种调法，让合计刚好够","First, match the sum to the target")
$ F=2/(1+sqrt(1+4s_0)) approx 0.999971. $

#bi([这正是非线性求解器所做的事情在最低阶的近似。场自身几乎已经够了。能否在自然的早期宇宙里产生这样的初始幅度，还没有解释。],[This is the leading approximation to the nonlinear shooting calculation. The field has already provided almost everything. We have not explained how the initial amplitudes would be produced in a natural early universe.])

#sub("第二种调法，要求反馈一项独自够","Second, demand that feedback alone fill the target")
$ F=s_0^(-1/2) approx 185, quad lambda=s_0^(-1/4) approx 13.6. $

#bi([这样算会先把相当于 185 份目标的物质放进去。原来的物质并没有被理论消掉。这个数字还是把微扰式往外推得到的，不能当成强场解。真正可靠的结论来自 #j(21) 的小形变界，以及 #j(23) 的直接非线性比较。],[That extrapolation first inserts about 185 times the desired density. The theory provides no subtraction of the original matter. The number extrapolates a perturbation series beyond its tested range. The controlled statements come from the small-strain bound in #j(21) and the nonlinear comparison in #j(23).])
#panel[#bi([这就给出了两个不同的研究问题。几何反馈能不能让少量物质变成全部暗物质？在这里不能。一个本来就有足够能量的驻波场，能否通过暗物质应当通过的观测检验？接下来才开始试。],[Two distinct questions emerge. Can geometric feedback turn a little matter into all the dark matter? The examples fail that test. Could a wave field that already carries sufficient energy pass the observational tests for dark matter? We now test that possibility.])]

#sec(26,IV,"不许给增长和透镜各调一次振幅","One primordial amplitude for both sky tests")

#bi([假设把一张早期宇宙的密度图交给两个观察者。一个追踪星系的运动，看团块如何长大。另一个看很远的光受到多少偏折。若这两个人可以各自放大原图，模型就容易蒙混过关。所以先锁住同一套宇宙参数和初始扰动。],[Give two observers the same early density map. One traces galaxy motions and the growth of structure. The other measures the deflection of distant light. Allowing independent rescalings of the map would weaken the test. We therefore fix the cosmology and primordial fluctuations together.])

#sub("参数的来历","Where the numbers come from")

#bi([取 Planck 2018 宇宙学参数论文表 2 的 TT, TE, EE + lowE 一列，采用平直基准模型的后验均值。#refc(10) 该列未显式加入四点透镜重建似然，但微波背景的二点谱本身已受透镜影响。这次检查不具备完全独立的盲检条件。],[Use the flat reference posterior means from the TT, TE, EE + lowE column of Planck 2018 VI, Table 2.#refc(10) The column omits the explicit four-point reconstruction likelihood. Its two-point spectra already contain lensing information. This is not a fully independent blind test.])
#tbl((1.1fr,1.3fr,1fr,1.35fr),[#bi("参数","Parameter")],[#bi("取值","Value")],[#bi("参数","Parameter")],[#bi("取值","Value")],
 [$h$],[0.6727],[$omega_b$],[0.02236],
 [$omega_d$],[0.1202],[$n_s$],[0.9649],
 [$ln(10^10 A_s)$],[3.045],[$tau_"reio"$],[0.0544],
 [$T_0$],[2.7255 K],[$Y_p$],[0.2454],
 [$N_"eff"$],[3.044],[$sum m_nu$],[0.06 eV])

#bi([取一支有质量的中微子。原初曲率谱为 $cal(P)_cal(R) = A_s (k/k_0)^(n_s-1)$，$k_0=0.05$ 每兆秒差距。这里是绝热增长初值，没有加入新的等曲率涨落。恒定真空能按平直条件补足。参数 $omega_d$ 在原表约有 0.0014 的一倍标准差，且依赖模型。],[Use one massive neutrino. The primordial curvature spectrum is $cal(P)_cal(R) = A_s (k/k_0)^(n_s-1)$ at pivot $k_0=0.05$ per Mpc. Start with adiabatic growing perturbations and no new isocurvature. A constant vacuum contribution supplies flatness. The reference uncertainty of about 0.0014 on $omega_d$ is model dependent.])
#panel[#bi([这套设置检验的是“在同一张底图上能否接近数据”。若要估计参数区间，需要让背景和初始条件一起自由变化，并重新计算完整似然。],[We ask how closely different models approach the data on common inputs. Parameter intervals would require a joint refit of the background, initial conditions and full likelihood.])]

#sec(27,IV,"先用没有方向的标量场校准实验","Calibrate with a scalar at zero momentum")

#bi([一步到位最容易把不同近似混起来。先取 $q=0$，场均匀地起振，再叠加宇宙学线性扰动。把通常的冷暗物质全部换成质量为 $m$ 的自由实标量。用 AxiECAMB 解耦合的引力、场、光子、重子和中微子方程，在高频阶段切换为平均流体。#refc(11)],[Begin at $q=0$. The homogeneous field oscillates and carries linear cosmological perturbations. Replace the entire cold component by a free real scalar of mass $m$. AxiECAMB evolves coupled gravity, the field, photons, baryons and neutrinos with a switch to a time-averaged effective fluid at high frequency.#refc(11)])

#bi([另用一份独立的 CAMB 发行版计算冷暗物质，并做一个极端检查，去掉暗物质，保留重子与中微子，用真空能补足平直性。#refc(12) 极端情况改变了背景和声学标尺，只用于检查代码能否识别巨大差别。],[A separate CAMB distribution supplies the cold control. An extreme check removes dark matter while retaining baryons and neutrinos, with vacuum energy adjusted to preserve flatness.#refc(12) The latter changes geometry and the acoustic ruler. It checks the response to a gross mismatch.])

#sub("用两种方法寻找所需的场幅度","Two ways to find the required displacement")
#tbl((1.15fr,1fr,1fr,1fr),[$m$ (eV)],[#bi("纯辐射","Radiation")],[#bi("非线性背景","Background")],[AxiECAMB],
 [$10^(-24)$],[0.174964],[0.174133],[0.174184],
 [$10^(-22)$],[0.055329],[0.055302],[0.055315],
 [$10^(-20)$],[0.017496],[0.017496],[0.017500],
 [$10^(-19)$],[0.009839],[0.009839],[0.009841])
#caption(bi([三列都是 $Phi_i/M$。左列是解析低阶估计，中列为直接积分，右列为玻尔兹曼求解器报告的初值。],[All three columns report $Phi_i/M$. Left to right, leading analytic estimate, direct integration and initial value reported by the Boltzmann solver.]))

#bi([中、右两列的相对差约为万分之二至三。它甚至超过我们最关心的百万分之 29。要提取那份微小反馈，必须在同一套方程、同一初值和同一数值精度下作差，不能用两种代码的输出相减来冒充。],[The two right columns differ by two to three parts in ten thousand. That exceeds the 29 ppm of greatest interest here. The small effect requires paired solutions of the same equations at identical initial amplitudes and precision. Subtracting different codes would swamp it.])
#proof("零动量模型用于校准丰度和传播。AxiECAMB 没有在这里求解带有限载波动量的轴对称宇宙。","The zero-momentum control calibrates abundance and propagation. AxiECAMB is not solving the finite-carrier axial cosmology.")

#sec(28,IV,"用星系速度检查结构增长","Growth from galaxy velocities")

#bi([把物质密度在半径 $8 h^(-1)$ Mpc 的球里平均。许多这样的球有的偏密、有的偏稀。密度对比度的均方根称为 $sigma_8$。在增长率与尺度无关的线性极限，速度给出这个量对 $ln a$ 的导数。],[Average matter density over spheres of radius $8 h^(-1)$ Mpc. Some are overdense, others underdense. The rms density contrast is $sigma_8$. In the linear, scale-independent limit the velocity statistic gives its derivative with respect to $ln a$.])
$ sigma_R^2(z)=integral "d"ln k (k^3 P_m(k,z))/(2pi^2) [3j_1(k R)/(k R)]^2, quad
 f sigma_8 approx ("d"sigma_8)/("d"ln a). $

#bi([采用 BOSS DR12 的 BAO 与全形状联合结果。#refc(13) 三个红移各有三项，依次为横向共动距离、膨胀率和增长。用 $r_d$ 表示重子拖曳时代的声学视界，$r_f=147.78$ Mpc。与公布数据比较的向量按下列次序排列。],[Use the BOSS DR12 final combined BAO and full-shape consensus.#refc(13) Each redshift supplies transverse comoving distance, expansion rate and growth. With drag sound horizon $r_d$ and reference $r_f=147.78$ Mpc, the public data vector uses the order])
$ (D_M r_f /r_d, quad H(z) r_d/r_f, quad f sigma_8)_z. $
#tbl((.77fr,1.5fr,1.35fr,1.5fr),[$z$],[$D_M r_f/r_d$],[$H r_d/r_f$],[$f sigma_8$],
 [0.38],[1518.4 ± 22.4],[81.51 ± 1.91],[0.4975 ± 0.0451],
 [0.51],[1977.4 ± 26.5],[90.45 ± 1.94],[0.4575 ± 0.0377],
 [0.61],[2283.2 ± 31.9],[97.26 ± 2.09],[0.4361 ± 0.0344])
#caption(bi([距离单位 Mpc，膨胀率单位 km/s/Mpc。表中只列对角误差。计算采用公开完整协方差。],[Distances in Mpc and rates in km/s/Mpc. Errors shown are diagonal. The calculation uses the full public covariance.]))

#bi([取九维协方差的第 3、6、9 行列，可单独边缘化检查增长。不能把这三项再与九项相加。若增长高度依赖波数或谱形严重改变，原分析使用的速度模板需要重建，文中分数只剩诊断意义。],[Selecting rows and columns 3, 6 and 9 gives a marginal growth check. Adding it to the nine entries would count growth twice. Strongly scale-dependent growth or a very different spectral shape would require rebuilding the velocity template. In such cases the score is only diagnostic.])

#sec(29,IV,"把理论透镜谱送进观测窗口","Pass the lensing spectrum through the windows")

#bi([微波背景从很远处一路传播，前景的引力势会把亮暗纹理挪开一点。重建这种位移所需的透镜势记作 $phi_"len"$。采用 Planck 2018 的保守范围 $8 lt.eq L lt.eq 400$，使用对原初微波背景谱不确定性做过边缘化的九个频段。#refc(14)#refc(15)],[CMB photons travel through foreground gravity, which slightly remaps the temperature and polarisation patterns. Write $phi_"len"$ for the reconstructed lensing potential. Use the conservative Planck 2018 range $8 lt.eq L lt.eq 400$ and its nine bands marginalised over uncertainties in the primary CMB spectra.#refc(14)#refc(15)])
$ D_L=[L(L+1)]^2 C_L^(phi phi)/(2pi), quad
 t_b=sum_(L=2)^2500 (W_(b L)+Delta W_(b L))D_L-c_b. $

#bi([每个 $W$ 都是公开数据给出的窗口。$Delta W$ 和 $c_b$ 修正重建的响应及其参考值。虽然用于计分的九段只到 400，修正却要用到 2500。把理论曲线直接在九个中心点采样，得到的是另一个量。],[The released windows $W$ bin the prediction. The terms $Delta W$ and $c_b$ implement reconstruction response and fiducial subtraction. Although the scored bands end at 400, the correction reaches 2500. Sampling nine central multipoles would give a different statistic.])

#sub("两套数据分别算分","Score the two data sets separately")
$ L_C L_C^top=C, quad chi^2=norm(L_C^(-1)(t-d))^2. $

#bi([这里 $C$ 是相应数据的协方差，采用 Cholesky 分解求解。若向量固定且误差确为高斯，3 维与 9 维的 95% 参照值分别是 7.815 和 16.919。下文把它们当作警示线。我们没有给扫描后选出的点分配显著性。],[Here $C$ denotes the corresponding covariance. Use a Cholesky solve. For fixed predictions with Gaussian errors, 95% reference values for three and nine entries are 7.815 and 16.919. We use these as flags. No significance is assigned to a point selected after scanning.])
#panel[#bi([每组直接拿预测振幅比较。另算一个把整条理论透镜谱乘以常数时最合适的倍率，只作诊断。没有拿这个倍率修正透镜分数，更没有把两套数据机械合并成发现概率。],[Each score uses the predicted amplitude. A separate diagnostic estimates a preferred overall lensing multiplier. It never rescales the predictions used in the scores. There is no combined discovery probability.])]
#proof("本地窗口运算和 Cobaya 发布的 CMBlikes 在三组基准谱和四组标量谱上逐一核对。","Local window operations were compared with the released Cobaya CMBlikes implementation for three reference spectra and four scalar spectra.")

#sec(30,IV,"丰度相同，天空可以完全不同","Equal abundance, different skies")

#bi([两组算例今天的暗物质密度相同。较轻的零动量场开始振荡得晚，梯度又阻止太短的波长增长。时间一过，速度和透镜都留下痕迹。图中的深色点来自观测。],[Two examples have the same dark density today. The light zero-momentum field starts oscillating late, and gradients oppose growth below a characteristic length. Both velocities and lensing retain a record of this history. Dark points are data.])
#chart("sky")
#caption(bi([方块为 #j(35) 的混合驻波，三角为 $10^(-26)$ eV 的零动量对照。左图模型点向右挪 0.008 以免重叠，计算用原红移。右图各段都除以冷模型预测，线只连接频段值。误差棒表示对角标准差。],[Squares, mixed waves from #j(35). Triangles, $10^(-26)$ eV zero-momentum control. Left model markers shift by 0.008 for clarity only. Right, ratios to cold bands with guides between values. Bars show marginal standard deviations.]))
#tbl((1.5fr,.88fr,.88fr,.88fr,.88fr),[#bi("模型","Model")],[$sigma_8$],[$chi^2_(3)$],[BOSS 9],[Planck 9],
 [#bi("移去暗物质","No dark matter")],[0.0721],[224.61],[545.01],[1259.08],
 [$10^(-26)$ eV],[0.3449],[79.21],[112.26],[92.84],
 [$10^(-24)$ eV],[0.8045],[1.26],[7.88],[9.22],
 [#bi("冷暗物质","Cold matter")],[0.8121],[1.47],[7.93],[9.10],
 [#bi("冷，同算法","Cold, matched")],[0.8121],[1.40],[7.90],[9.10],
 [#bi("混合驻波","Mixed waves")],[0.8121],[1.40],[7.90],[9.10])

#bi([前两行远离建模区间。表中大数只用来检查程序对失配是否敏感。第四行用 CAMB 的速度与密度互相关定义增长。把冷模型也改用总物质 $sigma_8$ 的数值导数，得到第五行。可见末两行几乎重合。],[The first two rows lie well outside the modelling range. Their large scores are stress tests. Row four uses the CAMB velocity–density cross statistic. Row five reruns the cold case with the same derivative of total-matter $sigma_8$ as for the waves. The last two rows are nearly identical.])
#panel[#bi([读第三行。这个场在两项观测中都很接近冷模型，下一页却能看到它几乎抹掉了指定波段的所有小尺度结构。],[Look at the third row. Both sky tests place this field close to the cold model. On the next page almost all the power in a chosen short band is gone.])]

#sec(31,IV,"把尺子从星系团缩到星系","Shrink the ruler from clusters to galaxies")

#bi([再看红移 3 的总物质线性功率。下图横轴向右，看的地方越来越小。取 $k$ 的单位为 $h$ 每兆秒差距，$R(k)=P_m(k)/P_"cold"(k)$。为减小恰好踩在振荡零点上的影响，再取一个对数平均。],[Inspect linear total-matter power at redshift 3. Moving right reveals smaller scales. In units of $h$ per Mpc write $R(k)=P_m(k)/P_"cold"(k)$. Use a log average to reduce sensitivity to individual nodes.])
$ R_"band"=1/ln(12/8) integral_8^12 R(k) "d"ln k. $
#chart("control-power")
#caption(bi([零动量场，曲线数字为质量，单位 eV。阴影是平均波段，点线是本文选的 0.90。],[Zero-momentum field. Curve labels are masses in eV. Shading marks the band and the dotted line our choice of 0.90.]))

#bi([要求 $R(0.2),R(1),R(5),R_"band"$ 全都至少为 0.90。另在每个 BOSS 红移上，取 $0.03$ 至 $0.20$ 之间的 101 个对数等距波数，检查增长率极差除以中位数的绝对值不超过 2%。两条阈值都是自选的检验。],[Require all four values $R(0.2),R(1),R(5),R_"band"$ to reach 0.90. At each BOSS redshift also require the range of growth rates divided by their absolute median to stay below 2% on 101 log-spaced nodes from 0.03 to 0.20. Both cuts are discretionary.])

#bi([加上 #j(29) 的三个分数，17 个零动量点中有 3 个过线，质量分别为 $10^(-21),10^(-20),10^(-19)$ eV，波段比为 0.941、0.999、0.9999。$10^(-22)$ eV 只剩 0.0167，$10^(-24)$ eV 低于 $10^(-11)$。],[With the three scores of #j(29), 3 of 17 zero-momentum points survive. Their masses are $10^(-21),10^(-20),10^(-19)$ eV, with band ratios 0.941, 0.999 and 0.9999. At $10^(-22)$ eV the ratio is 0.0167 and at $10^(-24)$ eV it falls below $10^(-11)$.])
#small[#bi([这里没有模拟中性氢吸收。Rogers 与 Peiris 在其全标量暗物质和热史假设下，用莱曼 α 森林得到约 2 × 10⁻²⁰ eV 的 95% 下限。我们的简便门槛宽松得多，也没有那样的统计含义。],[No neutral hydrogen absorption is simulated. Rogers and Peiris found a 95% lower limit near 2 × 10⁻²⁰ eV with their all-scalar and thermal-history assumptions. Our diagnostic is substantially looser and carries no comparable statistical meaning.])#refc(20)]

#sec(32,IV,"驻波的波节不动，动量去了哪里？","Stationary nodes still carry momenta")

#bi([在一张照片上，驻波像是静止的。把它拆成相反方向传播的波，两边各有动量。两股流的平均速度为零，速度平方却不为零。让一个小密度峰站在路上，两股流把它往相反方向带。这就是有限波数模型还要过的一关。],[A standing wave looks motionless in a snapshot. Decompose it into oppositely travelling components and each carries momentum. They have zero mean velocity but nonzero mean square velocity. A small density peak placed on their path is advected in opposite directions. This is an additional test for a finite carrier.])

#bi([令 $k$ 是结构扰动的共动波数，$q_i$ 是驻波自己的共动波数。取 $c=1$，把 $m,H,k,q_i$ 都换成每兆秒差距。$mu$ 为扰动波矢与共同轴的夹角余弦。非相对论、短于哈勃半径的极限下，定义],[Let $k$ be the comoving wavenumber of a structure perturbation and $q_i$ that of a carrier. With $c=1$, convert $m,H,k,q_i$ to inverse Mpc. Write $mu$ for the cosine to the common axis. In a nonrelativistic subhorizon approximation set])
$ q_i/m=beta_i a_m, quad
 lambda_i=(k mu beta_i a_m)/(a^2 H), quad W=k^2/(2 m a^2 H). $

#sub("两个不同的抹平机制","Two distinct smoothing mechanisms")

#bi([从慢变包络的薛定谔方程看，在载波两边加微小的 $plus.minus k$ 边带。动能差除以 $H$，给出平移相位 $plus.minus lambda_i$ 和相对色散 $W$。转成密度和速度后，前者进入随流导数，后者给出 $W^2$ 的恢复力。#refc(16)#refc(17)],[Add tiny sidebands at $plus.minus k$ to a carrier in the slowly varying Schrödinger envelope. The kinetic energy differences in Hubble units contain a drift phase $plus.minus lambda_i$ and a relative dispersion $W$. In density and velocity variables the former enters a convective derivative, the latter a restoring term $W^2$.#refc(16)#refc(17)])
$ (abs(bold(q)_i plus.minus bold(k))^2-q_i^2)/(2m a^2 H)= W plus.minus lambda_i. $

#bi([在 #j(35) 的重场例子，结构波数 $10 h$ 每兆秒差距，远低于两支载波的 220 和 735 每兆秒差距。较轻例子会失去这种分离。短波、起振与视界交叠时，下页算法只能估计趋势。],[For the heavy example in #j(35), a structure at $10 h$ per Mpc is well below the two carriers at 220 and 735 per Mpc. Lighter examples lose this separation. Where short scales overlap the onset or horizon transition, the algorithm on the next page can indicate trends only.])
#panel(warn:true)[#bi([以下近似把各分量的相干干涉细节作平均。背景保留形变和反馈，扰动计算却在各向同性的参考膨胀上推进。有限动量场的全套相对论扰动方程仍待求解。],[We average over fine coherent interference. The background calculation keeps strain and feedback, while structure evolves on an isotropic reference expansion. Relativistic perturbations of the finite-momentum fields remain to be solved.])]

#sec(33,IV,"把两股流放进同一个引力势","Counterstreams in a common potential")

#bi([用 $N=ln a$ 作时间，撇号改为 $N$ 导数。$D_c$ 是 CAMB 冷模型在同步规范中的冷物质传递函数。令 $D_i^+$ 为正向流的传递函数，反向流取其复共轭，使合计密度为实。演化相对于冷解的差。],[Use $N=ln a$ as time, with primes denoting its derivative. Let $D_c$ be the synchronous-gauge cold component transfer from CAMB. Give the positive stream transfer $D_i^+$ and the negative stream its complex conjugate, making the pair density real. Evolve differences from the cold solution.])
$ d_i=D_i^+-D_c, quad U_i=(partial_N+"i" lambda_i)D_i^+ - D_c', $
$ d_i'=U_i-"i" lambda_i (D_c+d_i), $
$ U_i'=-G U_i-"i" lambda_i (D_c'+U_i) + S - W^2 (D_c+d_i). $

#bi([令 $d_b$ 为重子响应差，$f_i$ 为今天各波的暗物质份额。取 $H_(100)=100$ km/s/Mpc 并换算成与 $H$ 相同的单位。共同的势源为],[Write $d_b$ for the baryon difference and $f_i$ for the present dark fractions. Convert $H_(100)=100$ km/s/Mpc to the same units as $H$. The common source is])
$ G=2+(ln H)', quad X=omega_d sum_i f_i op("Re") d_i +omega_b d_b, $
$ S=3/2 (H_(100)/H)^2 X/a^3, quad d_b''+G d_b'=S. $

#bi([拖曳结束前将 $d_b$ 固定为零，之后用上式。光子、中微子、早期重子对差量的反馈均略去，原有冷解中它们的影响仍在。令 $lambda_i=W=0$，所有差量永远为零，这是一个能逐点检验的极限。],[Hold $d_b$ at zero until drag ends, then use the last equation. Photon, neutrino and pre-drag baryon responses to the differences are omitted. Their effects in the cold baseline remain. When $lambda_i=W=0$ all differences stay zero, a pointwise check.])

#sub("从何时开始？","When does the approximation start?")

#bi([每个 $k$ 首次同时满足 $a/a_m gt.eq 8$ 和 $k gt.eq 3 a H$ 时，以零差量接入。把 3 改成 1 或 10，再把起振后的截断单独推至 16。早期缺失的物理不会因此自动补齐。这个变化给出匹配敏感度。],[Match each $k$ with zero differences when $a/a_m gt.eq 8$ and $k gt.eq 3 a H$ first hold together. Vary 3 to 1 or 10 and separately move the onset cut to 16. This measures sensitivity to matching. It cannot restore missing early physics.])
#proof("这里的 G 是阻尼系数。同步规范传递函数与牛顿近似只在短尺度上拼接。拖曳红移取 1059.93。","G here denotes friction. The synchronous transfer and Newtonian approximation are matched on subhorizon scales only. The drag redshift is 1059.93.")

#sec(34,IV,"先平方再平均，用同一个势算透镜","Square first, then project the same potential")

#bi([总物质冷基准为 $D_0$，$omega_M=omega_d+omega_b+omega_nu$。在每个方向把密度加完再平方，最后平均。记 $⟨F⟩=integral_0^1 F(mu) "d"mu$，用到模型的反射对称性。四极系数用勒让德多项式 $P_2$ 提取。],[Let $D_0$ be the cold total-matter baseline and $omega_M=omega_d+omega_b+omega_nu$. Sum density at each angle, square, then average. Reflection symmetry gives $⟨F⟩=integral_0^1 F(mu) "d"mu$. The Legendre polynomial $P_2$ extracts a quadrupole.])
$ T=D_0+X/omega_M, quad R_0=⟨T^2⟩/D_0^2, quad R_2=5 ⟨P_2 T^2⟩/D_0^2. $

#bi([对光线，取冷模型 Weyl 势传递函数 $W_c=k^2(Phi+Psi)/2$，用小尺度泊松关系补上同一密度差。按未偏折光路和 Limber 近似，只积分相对冷解的改变量。#refc(18)],[For light, take the cold Weyl transfer $W_c=k^2(Phi+Psi)/2$ and use the subhorizon Poisson relation for the same density difference. Integrate only the change along the undeflected ray using the Limber approximation.#refc(18)])
$ Delta W=-(3 H_(100)^2 X)/(2a), quad k=(L+1/2)/chi, $
$ frac(Delta D_L,4pi A_s [L(L+1)]^2) = integral_0^(chi_*) frac("d"chi,chi^4) (1-chi/chi_*)^2 (k/k_0)^(n_s-1)
 frac(⟨2 W_c Delta W+(Delta W)^2⟩,k^7). $

#bi([取 $chi_*=13869$ Mpc。加回 CAMB 冷基准的完整线性结果，再送入 #j(29) 的重建窗口。结构网格以外的增量设为零，上限为 $18h$ 每兆秒差距。重建窗口的修正与这里的 Weyl 势改变量恰巧都记作 $Delta W$，二者单位不同。],[Use $chi_*=13869$ Mpc. Restore the full linear CAMB baseline before applying the reconstruction windows of #j(29). Outside the grid, capped at $18h$ per Mpc, set the increment to zero. The reconstruction correction and this Weyl increment share the symbol $Delta W$ but have different units.])

#bi([把同一投影法单独用在冷模型，$L=8$ 时比 CAMB 低约 0.72%，41 至 400 的偏差小于 0.08%。重场的相对改变量只有百万分之几。相减能消去公共误差，但不能把这几百万分之一当成精确测量。],[Projecting the cold baseline alone gives about 0.72% less than CAMB at $L=8$ and errors below 0.08% for 41 to 400. The heavy-case relative increment is only a few parts per million. Differencing cancels common errors but does not establish ppm accuracy.])
#panel[#bi([只有角平均被送入各向同性的天空检验。保留的四极系数是供后续计算检验的新问题。],[Only the monopole enters the isotropic sky tests. The retained quadrupole poses a separate observational question.])]

#sec(35,IV,"找到一个有条件过关的例子","One conditional success")

#bi([取 #j(23) 的同轴三比一组合，固定 $beta_L=1.2$、$beta_S=4$。每次改变场质量，重新调共同初始幅度以满足 $omega_d=0.1202$，然后不再调参。],[Take the aligned three-to-one mixture of #j(23) with $beta_L=1.2$ and $beta_S=4$. At each mass adjust a common initial amplitude to $omega_d=0.1202$, then freeze the parameters.])
#chart("tradeoff")
#caption(bi([左图为轴向相对各向同性的场丰度之差，以轴向总丰度为单位。右图为红移 3 的线性功率比，空心方块为下一页的独立检验。连线只引导视线。],[Left, aligned minus isotropic field abundance relative to the aligned total. Right, linear power ratio at redshift 3. Open squares show the independent check on the next page. Lines guide the eye.]))
#tbl((1.16fr,.96fr,.94fr,.91fr,.91fr,.95fr),[$m$ (eV)],[$10^6 s$],[$R_"band"$],[$chi^2_3$],[BOSS 9],[Planck 9],
 [$10^(-22)$],[923.75],[0.0036],[1.34],[7.88],[9.14],
 [$10^(-21)$],[291.84],[0.2104],[1.39],[7.90],[9.11],
 [$10^(-20)$],[92.26],[0.6111],[1.40],[7.90],[9.10],
 [$10^(-19)$],[*29.17*],[*0.9391*],[1.40],[7.90],[9.10])

#bi([最后一行给出 $sigma_8=0.81212$，三个增长读数为 0.47636、0.47436、0.46899。透镜振幅诊断为 $1.0182 plus.minus 0.0265$。小尺度三个单点比为 1.0001、0.9997、0.9871，增长率随尺度的散布为 0.12%。],[The last row gives $sigma_8=0.81212$ and growth readings 0.47636, 0.47436 and 0.46899. The diagnostic lensing multiplier is $1.0182 plus.minus 0.0265$. Single-scale ratios are 1.0001, 0.9997 and 0.9871. The spread in growth rates is 0.12%.])
#panel[#bi([这是四个混合点里唯一满足所列条件的一个。要增加反馈占比，可以试着减轻场质量。但这也会增加给定结构尺度上的流动，让小团块更难留下来。],[Only this row passes the listed criteria among four mixtures. Reducing the mass can raise the feedback fraction. It also increases streaming on a fixed scale and erases more small structures.])]
#proof("四个点不能给出连续参数区间，也不能排除别的波谱或制备方式。","Four discrete points cannot define a continuous parameter interval or exclude other spectra and preparations.")

#sec(36,IV,"平均数掩盖了一个方向","What the average hides")

#bi([取 $10^(-19)$ eV，沿波轴看，物质可把密度峰带走。垂直于轴看，平移项为零。红移 3、$k=10h$ 每兆秒差距时，得到下列功率比。],[At $10^(-19)$ eV the flow can advect peaks along the wave axis. The drift term vanishes in the perpendicular direction. At redshift 3 and $k=10h$ per Mpc the power ratios are])
$ R_parallel=0.8221, quad R_perp=0.999995, quad R_0=0.9384, quad R_2=-0.1201. $
#chart("angles")
#caption(bi([左图是同一组波在不同方向上的功率。右图实线为 #j(33) 的角平均功率，虚线为 CLASS 的各向同性粒子模型。每条曲线都相对于本算法的冷基准。],[Left, the same waves viewed in different directions. Right, angle-averaged power from #j(33) in solid lines and an isotropic CLASS particle calculation dashed. Each uses its own cold reference.]))

#sub("换一套方程重算流动的量级","Estimate the streaming scale with another solver")

#bi([在 CLASS 中用两种无碰撞粒子替代波，匹配各自的丰度与均方根动量质量比 $beta_i a_m$。#refc(19) 用以 1 为中心、宽度 0.12 的高斯相空间分布，积分 36 个动量点，保留玻尔兹曼多极层级。重、轻两组波段比为 0.93379 和 0.56177。],[Replace the waves by two collisionless species in CLASS. Match the abundances and rms momentum-to-mass ratios $beta_i a_m$.#refc(19) Use a Gaussian phase-space distribution centred on 1 with width 0.12, 36 momentum nodes and the Boltzmann hierarchy. The heavy and lighter band ratios are 0.93379 and 0.56177.])

#bi([重场把宽度改为 0.075 并用 56 点，得到 0.93374。换成流体近似则为 0.94963。粒子模型涵盖相对论演化，却丢失了相干场起振和轴向信息。它能核对抹平的量级，不能证实上面的四极系数。],[For the heavy case, narrowing to 0.075 and using 56 nodes gives 0.93374. A fluid approximation gives 0.94963. The particle system includes relativistic evolution but loses coherent onset and directionality. It checks a smoothing scale and cannot verify the quadrupole.])
#panel(warn:true)[#bi([把方向平均改为“每个方向都保留九成功率”，这一组参数就过不了。各向同性测量没有替它通过方向检验。],[If every direction must preserve 90% of the power, this example fails. The isotropic measurements have not tested that requirement.])]

#sec(37,IV,"透镜能看见那百万分之二十九吗？","Can lensing see twenty-nine parts per million?")

#bi([先做一个有明确操作定义的对照。在普通冷模型中把今天的暗物质量微调一小点，保持 $h$、重子和原初谱不变，按平直条件重算真空能。每次都从头计算距离、结构和透镜。用 $t$ 表示任何一组预测。],[Define an operational comparison. Change the cold density slightly in the ordinary cold model, keeping $h$, baryons and the primordial spectrum fixed. Adjust vacuum energy for flatness. Recompute distances, structure and lensing each time. Write $t$ for a prediction vector.])
$ t' = (t(omega_d(1+d))-t(omega_d(1-d)))/(2d), quad
 cal(S) = abs(s) sqrt(t'^top C^(-1) t'). $

#bi([这里的撇号指相对丰度导数。$cal(S)$ 是沿这个方向挪动 $s$ 以后，在测量误差为单位的空间里移动了多远。对 $d=0.01$ 和 #j(35) 最后一行，得到],[The prime denotes a derivative with respect to fractional abundance. The distance $cal(S)$ measures a shift by $s$ in units set by the covariance. At $d=0.01$ and for the last row of #j(35) we find])
#tbl((1.9fr,1fr,1.15fr),[#bi("读数","Observable")],[#bi("单位改变量","Unit shift")],[#bi("乘上占比","At this share")],
 [$Delta sigma_8$],[0.51565],[$1.50 times 10^(-5)$],
 [#bi("三项增长","Three growth points")],[12.99],[0.000379],
 [#bi("BOSS 九项","Nine BOSS entries")],[17.16],[0.000501],
 [#bi("Planck 九段","Nine Planck bands")],[40.10],[0.001170])
#caption(bi([第一行是普通差值，后三行是协方差距离。把步长减半或加倍，最后一行的单位响应介于 40.04 至 40.11。],[First row, absolute shift. Last three, covariance distances. Halving or doubling the step gives a unit lensing response from 40.04 to 40.11.]))

#bi([只靠这笔额外物质量，透镜信号变化约为千分之一个误差单位。真正比较两支波时还会改变方向、波速和膨胀史。这个表隔离了丰度这一项。它给出的数不能用来给整个模型分配显著性。],[The extra mass budget by itself changes the lensing prediction by about one thousandth of an error unit. A physical change of wave preparation may also change directions, velocities and the expansion history. This table isolates abundance. Its entries assign no significance to the full model.])
#panel[#bi([一旦把总丰度调到 0.1202，响应已经计入其中。若把它再当一份独立流体加上去，就会重复计算。拿走原来的波却保留二阶修正，也不满足原来的场方程。],[After matching the total to 0.1202 the response is already included. Adding it again as an independent fluid would double count. Keeping the second-order term while removing its source would violate the field equations.])]

#sub("数值误差也要用同一把尺","Measure numerical differences on the same scale")

#bi([把重场例子与 #data("matched_cold.csv") 比，$sigma_8$ 只低约 $3.2 times 10^(-6)$。若改和原来的 CAMB 冷表比，差值会变成正的。由此可见，宣称这个例子改善了增长观测，精度上没有依据。],[Compared with #data("matched_cold.csv"), the heavy example lowers $sigma_8$ by only $3.2 times 10^(-6)$. Using the original CAMB cold table instead reverses the sign. There is no numerical basis here to claim an improvement in observed growth.])

#sec(38,V,"让三份相同的种子一起坍缩","Start with one common seed")

#bi([大尺度读数这么相近，能不能找一处地方让差异长大？造一个中心稍密、外围稍稀的球，周围的亏空正好补偿中心的多余质量。这使我们可以相对于均匀背景计算一枚有限的透镜。],[Can a local experiment magnify a difference that barely affects the large scales? Make a sphere with a dense core and a deficit around it. The deficit compensates the central excess and we can calculate a finite lens relative to a homogeneous background.])

#bi([初始红移取 49。以未扰动时包围同样质量的共动半径 $r_L$ 标记球壳，$R=0.4 h^(-1)$ Mpc。冷模型的*球内平均*线性密度对比度和相应的局部值为],[Start at redshift 49. Label shells by the unperturbed comoving radius $r_L$ enclosing the same mass. Set $R=0.4 h^(-1)$ Mpc. For the cold reference the *enclosed mean* linear contrast and the corresponding local contrast are])
$ overline(delta)_c(r_L)=A e^(-r_L^2/(2R^2)), quad
 delta_c=(1-r_L^2/(3R^2)) overline(delta)_c. $

#bi([对后者作球对称傅里叶变换，再乘球形窗平均。令 $u=k R$、$W_t(y)=3 j_1(y)/y$，得到一条便于核对的恒等式。],[Fourier transform the local contrast and smooth with a spherical top hat. With $u=k R$ and $W_t(y)=3 j_1(y)/y$, the normalisation can be checked from])
$ frac(overline(delta)_c,A) = sqrt(2/pi)/3 integral_0^infinity
 u^5 e^(-u^2/2) W_t(k r_L) "d"ln u . $

#sub("哪些初值可以跟着场一起变？","Which initial conditions can change?")

#bi([写 $C_c=omega_d D_c+omega_b D_b$，$D_b$ 为冷基准中的重子传递函数。把被积式乘上 $(C_c+⟨X⟩)/C_c$，就把同一原初滤波传给混合场。初始速度改乘 $(C_c'+⟨X⟩')/C_c$。这里平均的是振幅，不能拿平均功率开平方代替。],[Let $C_c=omega_d D_c+omega_b D_b$ where $D_b$ is the reference baryon transfer. Multiply the integrand by $(C_c+⟨X⟩)/C_c$ to apply the same primordial filter to the mixture. For its initial rate multiply by $(C_c'+⟨X⟩')/C_c$. Average amplitudes here. The square root of a mean power would give a different seed.])

#bi([把冷模型调到红移 0.51 时中心密度为背景的 200 倍，得到 $A=0.0538353$。重场与较轻场的初始中心分别为 0.0533768 和 0.0496708。没有给它们另调一个峰高。],[Choose $A=0.0538353$ to bring the cold centre to 200 times the mean at redshift 0.51. The initial central contrasts of the heavy and lighter mixtures are 0.0533768 and 0.0496708 without any separate height adjustment.])
#proof("这是挑选的一个原初扰动。没有给出它出现的概率。中心达到 200 倍不等于整颗天体已经维里化。","This selects one primordial perturbation. It assigns no occurrence probability. A central density of 200 times the mean does not imply virialisation.")

#sec(39,V,"逐层追踪质量，直到球壳相交以前","Follow the mass before shells cross")

#bi([从红移 49 起，把重子与所选场当作一团无压物质，背景膨胀仍由 CAMB 给出。中微子计入背景，局部不聚集。每一壳里面的总质量在相交前不变。令 $y=r_"phys"/(a r_L)$，则有#refc(21)],[From redshift 49 treat the baryons and the selected field as pressureless matter in the CAMB expansion. Neutrinos affect the background and remain smooth here. Each shell encloses a fixed mass before crossing. With $y=r_"phys"/(a r_L)$ we have#refc(21)])
$ M(<r)=4pi/3 rho_("cl",0) r_L^3, quad 1+overline(delta)=y^(-3), $
$ y''+[2+(ln H)']y'=-Omega_"cl"(a)/2 (y^(-2)-y), $
$ Omega_"cl"(a)=((omega_b+omega_d)H_(100)^2)/(a^3 H^2). $

#bi([第一项来自该壳内部的引力，减去均匀背景已经计入的加速度，便有括号内的第二项。撇号仍指 $ln a$ 导数。采用物质主导近似下的二阶增长初值，$d$ 为上页算出的初始线性球内平均对比度。],[The first force term is due to the mass inside. Subtracting the acceleration already included in the background gives the second. Primes still denote $ln a$ derivatives. Use matter-era growing initial conditions to second order, with $d$ the initial linear enclosed contrast of the preceding page.])
$ y_i=1-d/3-d^2/21, quad y_i'=-(1/3+2d/21)d'. $

#sub("这一步保留了什么？","What physics survives this step?")

#bi([波的作用保留在密度与速度的初值里。随后忽略方向、速度弥散、波压和重子气体物理。作为量级检查，初始时短波速度除以尺度 $a_i R$ 上的哈勃退行速度，重、轻两组分别为 0.0044 和 0.0139。趋向中心时分母变小，这个检查就不再保护我们。],[The initial density and rate retain the earlier wave evolution. From there we omit directionality, velocity dispersion, wave pressure and gas physics. At the initial scale $a_i R$ the fast component moves at 0.0044 and 0.0139 of the Hubble speed in the two cases. This comparison loses force near the shrinking centre.])
#panel[#bi([沿 801 层球壳取样至 $8R$，在 101 个时刻检查次序。三个主算例最小的相邻半径差与初始共动标记差之比，消去 $a$ 后都大于 0.17。计算在形成奇点前停止。],[Sample 801 shells to $8R$ and check ordering at 101 epochs. For the three main examples the smallest neighbouring radial spacing divided by label spacing, after removing $a$, exceeds 0.17. The experiment ends before a singularity.])]
#proof("半径 R 对应的背景质量为 3.48 × 10¹⁰ 个太阳质量。它是滤波尺度的质量，不能当作测得的暗晕质量。","The mass of an unperturbed sphere of radius R is 3.48 × 10¹⁰ solar masses. It is a filter mass, not a measured halo mass.")

#sec(40,V,"让一束光从三万秒差距外掠过","Send light past the peak at 30 kpc")

#bi([把透镜放在红移 0.51，光源放在红移 2。光线与中心的投影物理距离 $b$ 现在是冲量参数。在 $b=30$ kpc，光线距中心约 4.70 角秒。下面用背景扣除后的密度计算薄透镜。],[Place the lens at redshift 0.51 and the source at redshift 2. Here $b$ denotes physical impact parameter. At $b=30$ kpc the unperturbed ray lies about 4.70 arcseconds from the centre. Use a thin lens with background density subtracted.])
#chart("peak")
#caption(bi([左图的半径为三维物理半径，右图为投影距离。虚竖线处取表中的数。剪切为无量纲，偏折为约化偏折，单位毫角秒。],[Left, three-dimensional physical radius. Right, projected separation. The vertical line marks the tabulated ray. Shear is dimensionless and reduced deflection is in milliarcseconds.]))
#tbl((1.5fr,1fr,1fr,1fr,1fr),[#bi("模型","Model")],[#bi("中心倍数","Centre")],[$10^4 overline(kappa)$],[$10^5 gamma_t$],[$alpha_"red"$],
 [#bi("冷暗物质","Cold")],[200.0],[4.310],[9.453],[2.026],
 [$10^(-19)$ eV],[152.2],[4.097],[8.222],[1.926],
 [$10^(-20)$ eV],[38.69],[2.817],[2.706],[1.324])

#bi([只差约 0.85% 的初始中心扰动，最后变成约 24% 的中心密度差。投影把差距压回去，重场的偏折比冷模型小约 4.94%，剪切小约 13%。这个差异主要来自早期对小尺度的抹平。若把它归给百万分之 29 的丰度修正，就混淆了两种效应。],[An initial central contrast difference of about 0.85% becomes a roughly 24% difference in final central density. Projection reduces the discrepancy. Heavy-case deflection is about 4.94% lower than cold and shear about 13% lower. This comes chiefly from earlier small-scale smoothing. Attributing it to a 29 ppm abundance correction would conflate two effects.])
#panel(warn:true)[#bi([这是一个有意选在快速坍缩期的合成物体。单一峰高、单一观测时刻都会放大差别。这里只能说明摄动如何传到光路，没有用星系透镜数据验证这个数。],[This synthetic object is deliberately caught during rapid collapse. A selected height and epoch can amplify differences. The calculation propagates perturbations to light rays. No galaxy lens measurement validates this number.])]

#sec(41,V,"从三维密度到偏折角，自己验一遍","Check the projection from mass to deflection")

#bi([把所有半径换成透镜处的物理长度。设 $r^2=b^2+z^2$，$z$ 在此处是视线距离，$rho$ 表示当地时代能聚集的平均物质密度。球内平均对比度给出局部密度差，进而给出圆盘内平均面密度差。],[Use physical lengths at the lens. Set $r^2=b^2+z^2$, with $z$ now the line-of-sight coordinate. Let $rho$ denote mean clustering density at the lens epoch. The enclosed contrast gives a local density excess and then a mean excess surface density inside a disc.])
$ delta rho(r)=rho [overline(delta)(r)+r/3 partial_r overline(delta)(r)], quad
 overline(Sigma)(<b)=4rho/3 integral_0^infinity overline(delta)(r) "d"z . $

#bi([后一式可以直接验算。圆盘均值加 $b/2$ 倍它的导数，应当还原局部面密度。把右端代入，与 $2 integral_0^infinity delta rho "d"z$ 作差，只剩正比于 $[z overline(delta)]_0^infinity$ 的边界项。补偿使它消失。],[To verify the second relation add $b/2$ times its derivative to the disc mean. This should recover the local surface density. Subtract $2 integral_0^infinity delta rho "d"z$. The difference is proportional to the boundary term $[z overline(delta)]_0^infinity$, which vanishes for our compensated profile.])
$ Sigma_"crit"=c^2/(4pi G) D_s/(D_l D_(l s)), quad
 overline(kappa)=overline(Sigma)/Sigma_"crit", $
$ gamma_t=-b/2 partial_b overline(kappa), quad
 kappa=overline(kappa)-gamma_t, quad alpha_"red"=b/D_l overline(kappa). $

#bi([用角直径距离得到 $Sigma_"crit"=2.018 times 10^15$ 太阳质量每平方兆秒差距。#refc(22) 直接积分局部密度，再与上式的 $kappa$ 比较，所有列出的主计算与改变网格的复算，绝对差都小于 $1.7 times 10^(-11)$。],[Angular diameter distances give $Sigma_"crit"=2.018 times 10^15$ solar masses per square Mpc.#refc(22) Direct projection of the local density agrees with $kappa$ above to within $1.7 times 10^(-11)$ in absolute terms across the main and mesh tests.])

#sub("哪种改变最值得担心？","Which change matters most?")

#bi([重场把球壳增加至 1601 层，偏折角前三位不变。改用初始红移 29 或 99，得到 1.927 和 1.926 毫角秒。把视界匹配因子改成 1 或 10，则变成 1.915 和 1.963。模型误差远大于积分误差。],[With 1,601 shells the first three digits of heavy-case deflection are unchanged. Starting at redshift 29 or 99 gives 1.927 and 1.926 mas. Horizon matching factors of 1 and 10 give 1.915 and 1.963. Modelling uncertainty dominates the integration error.])
#proof("实现中将最外一成半径的平均密度差平滑降至零。外界从八倍扩大至十二倍滤波半径另作复算。","The outermost tenth of the mean excess profile tapers smoothly to zero. The outer boundary was varied from eight to twelve filter radii.")

#sec(42,V,"三次把波积起来，得到三个不同的数","Three integrals, three physical meanings")

#bi([最初的问题是，量子云看起来变来变去，把它积起来会不会有某种不变的东西，恰好能在时空里读出来？现在可以把这句话拆成三次计算。],[Could the changing shape of a quantum cloud leave something invariant when integrated, and could that invariant be read from spacetime? We can now separate three calculations hidden in this question.])

#sub("一　态的归一化","1   Normalising a state")

#bi([概率总和等于一。同一个总概率可以属于一粒低能量子，也可以属于许多高能量子。这一步不决定曲率。给定场和态后，应力的期望和协方差才告诉我们，局部能量怎样分布，光束在给定的引力响应规则下如何起伏。],[Probabilities sum to one for a single soft quantum and for many hard quanta alike. This does not determine curvature. Given the field and state, the stress expectation and covariance specify energy distribution and, with a response prescription, the fluctuations of a light beam.])

#sub("二　很快的振荡可以留下慢变量","2   A slow variable inside fast oscillations")

#bi([当振荡频率远大于膨胀率，且物理动量远低于质量，场的作用量趋于稳定。能量密度便近似按 $a^(-3)$ 稀释。这个近似守恒量最接近最初的猜想。它来自有质量场的动力学。直接放入的能量、振幅和相互作用都要记账。],[For oscillations fast compared with expansion and physical momenta small compared with mass, the field action stabilises. The energy then dilutes approximately as $a^(-3)$. This adiabatic invariant comes closest to the original guess. Its origin is massive-field dynamics. Initial energy, amplitude and interactions all count.])

#sub("三　几何再作用回物质","3   Geometry acts back on matter")

#bi([两支波借同一度量相互影响，会给作用量留下能变号的小改动。我们还没有从一个给定的微观量子态推导出那两组宏观振幅。把这种反馈叫作“量子真空生成暗物质”，中间少了一整段物理。],[The two waves change each other’s actions through their shared geometry. The correction can change sign. We have not derived the macroscopic amplitudes from a specified microscopic state. Interpreting this as dark matter from the quantum vacuum would skip a physical mechanism.])
#panel[#bi([若把某个幂律 $a^(-p)$ 形式上当作独立守恒的流体，$w=p/3-1$。上一篇的几何主项给出 $-1/3$，本篇的晚期物质项趋于 0。两者都没有提供持续加速所需的负压。数值模型中的真空能是输入。],[Assigning a separately conserved fluid to a scaling $a^(-p)$ gives $w=p/3-1$. The earlier geometric leading term gives $-1/3$ and the present late matter term approaches zero. Neither supplies the sustained negative pressure needed for acceleration. Vacuum energy is an input here.])]

#sec(43,V,"什么结果会让我们改口？","What would change the conclusion?")

#bi([把主算例写在一张卡片上，方便别人尝试推翻。],[Here is the main example in a form that can be challenged.])
#tbl((1.25fr,2.5fr),[#bi("输入及检验","Inputs and tests")],[#bi("同一份初始条件","Shared initial conditions")],
 [#bi("实场分量","Real components")],[#bi("两组正余弦对，共用一个轴","Two sine–cosine pairs on one axis")],
 [#bi("共同质量和波数","Mass and carriers")],[$10^(-19)$ eV, $(1.2,4) m a_m$],
 [#bi("初始幅度除以 M","Initial values / M")],[0.01287533, 0.01422349],
 [#bi("初始扰动","Primordial modes")],[#bi("绝热，参数固定于 §26","Adiabatic, fixed in §26")],
 [#bi("检验用尺度","Scales tested")],[$8 lt.eq L lt.eq 400$, $k lt.eq 12 h "Mpc"^(-1)$])

#sub("最容易推翻哪一部分？","The most exposed claim")

#bi([用这个均匀而有方向的背景，从超视界初值开始，同步推进标量扰动、辐射与度量的各个方向。对正余弦场保留边带间的相干项。若新的角平均波段比跌到 0.90 以下，这个候选点就失去本文的一个资格。若轴向效应保留，还要把它投影到天区和调查窗口中检验。],[Start outside the horizon and propagate perturbations of the fields, radiation and metric on the directional homogeneous background. Keep phase relations among the sidebands. If the new monopole band ratio falls below 0.90, this candidate fails one of our tests. Any surviving anisotropy must also be projected through the actual survey sky coverage.])

#bi([即使大尺度仍过关，也要用含波压和气体的模拟预测吸收谱、暗晕丰度和星系透镜，并联合拟合微波背景原初谱。给定初始场从何而来，是否带来过量等曲率扰动，是另一项独立的检验。],[Even if the large scales survive, simulations including wave pressure and gas must predict absorption spectra, halo counts and galaxy lensing, followed by a joint fit including primary CMB spectra. Generating the initial amplitudes without excessive isocurvature is a separate test.])
#panel[#bi([最值得带走的意外是，两支各自让物质减少的波，放在一起反而让物质增加。这个符号可以用区间计算守住。至于让少量物质多出几倍引力，眼下的账本还差得很远。],[The surprise worth keeping is that two waves which separately reduce the matter yield can increase it together. The sign survives interval checks. Multiplying the gravity of a small initial supply several times over remains far outside the demonstrated budget.])]
#proof("这是一篇可复算的研究随笔。未作优先权主张，未经同行评议。欢迎指出错误，尤其欢迎给出会改变结论的反例。","This is a reproducible research note, without a priority claim or peer review. Corrections and counterexamples that could change the conclusion are welcome.")

#bi([还有一种检验可以现在就做。把波长和份额从计算程序的输入里拿掉，改给它一组观测。它还能把这套解释找回来吗？见 #j(44)。],[Another test is possible now. Remove the wavelengths and weights from the inputs and supply observations instead. Can the calculation recover the explanation? See #j(44).])

#sec(44,VI,"倒过来，先问数据有权决定什么","Turn the question around")

#bi([博客作者又提出一个问题。既然我们只能得到有限信息，能不能先给信息比大小、作差，一步步把看不见的模型逼出来？写到这里时，最初那两支波已经算完。这个问题改变了接下来的实验。],[The blog author raised a further question. If information is finite, could we compare and subtract observations until they force a model into view? The original two-wave calculation was complete when this question changed the next experiment.])

#bi([给定一类可能世界，若任何两种世界只要在实验 A 上给出相同读数，就一定在实验 B 上给出相同读数，写 $A succ.eq B$。这意味着知道 A 后总能算出 B。在无噪声下，判断“多测一个量有没有用”有了精确定义。],[For a class of possible worlds, write $A succ.eq B$ if every pair that agrees on experiment A also agrees on B. Then B is a function of A. In the noiseless setting this gives a precise question about the value of an extra reading.])

#sub("怎样证明一批数据确实不够？","How can we prove that data are insufficient?")

#bi([设世界是一份未知的概率分布 $P$。已测量有限个有界函数 $f_i$ 的平均，想知道 $g$ 的平均。若允许所有概率分布，则对所有输入都能确定答案，当且仅当],[Let the world be an unknown probability distribution $P$. We have expectations of finitely many bounded functions $f_i$ and want the expectation of $g$. Allow all probability distributions. Identification for every possible input holds exactly when])
$ g in op("span") {1,f_1,...,f_n}. $

#bi([充分性由线性性得到。反过来，若 $g$ 增加了一个独立方向，就能取有限个点，使函数取值矩阵的秩也增加一。找一列带符号的权重，抵消常数和全部 $f_i$，却没抵消 $g$。把正负部分分开，各除以相同的总质量，就得到了两个无法用原实验分辨的世界。],[Sufficiency follows by linearity. Conversely, if $g$ adds an independent direction, select finitely many evaluation points on which it increases the matrix rank. A signed weight vector annihilates the constant and every $f_i$ but leaves $g$ nonzero. The positive and negative parts have equal mass. Normalise them to obtain two indistinguishable worlds with different answers.])
#panel[#bi([这里有一个很大的余地。要求对*所有*输入有效，和对*这一次实际看到的数*有效，完全不同。非负性有时能把一份特殊数据钉在边界上，使有限观测排除所有连续分布。],[There is a loophole worth exploring. Success for *every input* is a much stronger demand than success for *this particular record*. Positivity can pin special data to a boundary where a finite experiment excludes every continuous distribution.])]
#proof("这是确定性读数之间的顺序。比较加噪信道需要另外规定噪声、损失和先验。它与 §2 都使用可转换性，但本节的结论并不依赖张量谱定理。","This order compares deterministic readings. Noisy channels require additional statistical choices. Convertibility also appears in §2, but this argument does not use a tensor-spectrum theorem.")

#sub("从观测往回走，已有前例","Precedents for working backwards")

#bi([例如，可以平滑超新星的距离数据来重建膨胀史，也可以从一组选定函数中筛出能解释时间序列的少数几项。#refc(28)#refc(29) 两者都需要假设。一个较长的公式也可能只是把简短的对称性原则全部写开了。更可检验的问题是，删掉一项后，哪一次实验会给出不同的答案？],[Examples include smoothing supernova distances to reconstruct expansion and selecting a few functions from a dictionary to describe a time series.#refc(28)#refc(29) Both approaches require assumptions. A long formula can also be a short symmetry principle written out. A more testable question is which measurement would change if a particular term were removed.])

#small[#bi([还有一条理论路线。Chiribella、D’Ariano 和 Perinotti 从可区分性、压缩等操作原则和纯化公设重建量子理论。#refc(30) 我们也要说清允许的世界和测量规则。],[An alternative route reconstructs quantum theory from operational principles including distinguishability and compression, plus purification.#refc(30) Here too we must specify the allowed worlds and measurements.])]

#sec(45,VI,"两种波有一条藏不住的方向","Two carriers cannot hide every direction")

#bi([先设想有一台仪器，能读出所有方向的平均速度平方。以 $a_m/a$ 为速度单位，忽略高阶形变，则一支流的速度大小为 $beta_i$。由 #j(21)，二阶速度矩的去迹部分就是下面的 $U$。令 $⟨P,Q⟩=3 "tr"(P Q)/2$，使单一方向矩阵的范数为一。],[Imagine an instrument measuring mean squared velocity in every direction. Use $a_m/a$ as the velocity unit. To leading order in strain the speed of a stream is $beta_i$. From #j(21) the traceless second moment is $U$ below. Use $⟨P,Q⟩=3 "tr"(P Q)/2$ so a single axis has unit norm.])
$ x=d_L Q_L, quad y=d_S Q_S, quad u=beta_L^2, quad v=beta_S^2, quad U=u x+v y. $

#bi([取 #j(20) 的两支波，令 $a=-A_(L L)>0$，$e=-A_(S S)>0$，$c=(A_(L S)+A_(S L))/2>0$。方向不限。把 $y$ 消去，再配方，得到最低阶反馈除以 $C$ 的系数。],[For the pair from #j(20) put $a=-A_(L L)>0$, $e=-A_(S S)>0$ and $c=(A_(L S)+A_(S L))/2>0$. Directions are unrestricted. Eliminate $y$ and complete the square for the leading response divided by $C$.])
$ F=-a norm(x)^2+2c ⟨x,y⟩-e norm(y)^2, quad D=a v^2+2c u v+e u^2, $
$ F= frac(c^2-a e,D) norm(U)^2 - D/v^2 norm(x-frac(c v+e u,D)U)^2. $

#bi([所以把二阶方向性全部消掉，$U=0$，就只剩下非正的响应。若还要保住三比一方案的正收益，方向差异必须有多大？#code("balance.py") 用区间端点给出 $(c^2-a e)/D < 0.017976$。取 $F>0.28535$，且 $d_L u+d_S v=5.08$，可得],[Erasing the entire second-moment anisotropy, $U=0$, leaves a nonpositive response. How much anisotropy is needed to retain the three-to-one gain? Interval endpoints in #code("balance.py") give $(c^2-a e)/D < 0.017976$. Using $F>0.28535$ and $d_L u+d_S v=5.08$ yields])
$ frac(norm(U),d_L u+d_S v) > 0.784 . $
#panel[#bi([这是一条能被推翻的条件命题。若能量预算和这两种波数都给定，最低阶收益和速度矩不能任意指定。这个 0.784 衡量的是流的速度矩，不能拿去当作天空四极矩或功率差。],[This is a conditional prediction. Fix the budget and these two wavenumbers and the leading gain and velocity moment cannot be specified independently. The 0.784 measures a stream moment. It is neither a sky quadrupole nor a power difference.])]
#proof("方程也提示了一条逃路。引入第三个波数，消去一个线性约束后，仍留下两种可调的形变模式。","The equation suggests a test. With three wavenumbers, removing one linear constraint still leaves two adjustable strain modes.")

#sec(46,VI,"加第三种波，刚才的限制就能绕过","A third wavelength changes the answer")

#bi([从网格中寻找对角响应全为负的三种波。把方向矩阵限制为同一矩阵 $Q_z$ 的倍数。前两种沿 $z$，第三种均分给 $x,y$，所以乘数为 $c=(1,1,-1/2)$。选择下面一组可用整数检查的预算。],[Search the grid for triples with all diagonal responses negative. Use multiples of $Q_z$ for the orientation matrices. Put the first two waves along $z$ and split the last equally between $x,y$, giving $c=(1,1,-1/2)$. Choose weights with an integer check.])
$ beta=(1.2,8,12), quad d=(450,225,209)/884. $
$ 450 times 1.2^2+225 times 8^2=15048=209 times 12^2/2. $

#bi([因此三轴的速度平方平均完全相等，都为 $15048/884 approx 17.023$。给这台仪器看，分布和一团各向同性的物质没有区别。可让形变作用回场，得到的结果却不为零。],[The three mean squares are equal to $15048/884 approx 17.023$. This instrument cannot distinguish the distribution from isotropic matter with the same variance. Yet the geometric response need not vanish.])

#sub("先找例子，再独立检验符号","Search first, then verify the sign independently")

#bi([令 $p_i=c_i d_i$，系数为 $F=p^top A p$。重新用 #j(68)–#j(71) 的误差算法求出九个有向矩阵元，再按份额相乘相加。结果向外取整。],[Set $p_i=c_i d_i$, giving $F=p^top A p$. Recompute the nine ordered entries with the error bounds of #j(68)–#j(71), then form their weighted sum. Bounds here are rounded outwards.])
#tbl((1.25fr,1fr,1fr,1.15fr),[#bi("辐射模型","Bath")],[$F_"min"$],[$F_"max"$],[#bi("自响应","Self terms")],
 [#bi("理想流体","Perfect")],[0.045087],[0.045436],[#bi("均为负","All negative")],
 [#bi("含自由飞行","Free streaming")],[0.090980],[0.091119],[#bi("均为负","All negative")])

#bi([等式消去的是晚期非相对论速度矩。三个组起振的时间不同，早期压强差没有理由逐时抵消。几何的演化保存了历史，晚期快照只保留了其中一部分。],[The equality cancels a late nonrelativistic velocity moment. Onset occurs at different times in the three groups. The early pressure anisotropies need not cancel at every instant. The geometry evolves through that history and the late snapshot retains only part of it.])
#panel[#bi([再测四次方，$⟨v_x^4⟩=⟨v_y^4⟩ approx 2451.26$，$⟨v_z^4⟩ approx 1043.59$。这给出一个比“空间里有没有特别方向”更好的问题。哪一级读数才看得见它？],[Measure fourth powers instead. Then $⟨v_x^4⟩=⟨v_y^4⟩ approx 2451.26$ and $⟨v_z^4⟩ approx 1043.59$. A sharper question follows. Which order of measurement first reveals the preferred directions?])]

#sec(47,VI,"把电子和正电子的热史补进去","Allow for electron–positron annihilation")

#bi([第三种波起振更早。若电子和正电子还没有湮灭完，固定辐射自由度的近似有多大影响？用平衡费米分布做一项单独的检验。令 $z=m_e/T$、$u=p/T$、$E=sqrt(u^2+z^2)$，取零化学势。以光子能量密度作单位，电子与正电子的能量和压强为],[The third wave starts earlier. What if electrons and positrons are still annihilating? Test the fixed bath with a separate equilibrium Fermi gas. Put $z=m_e/T$, $u=p/T$ and $E=sqrt(u^2+z^2)$ at zero chemical potential. Pair energy and pressure in units of photon energy density are])
$ r=30/pi^4 integral_0^infinity (u^2 E)/(1+e^E) "d"u, quad
 p_e=10/pi^4 integral_0^infinity u^4/(E(1+e^E)) "d"u. $

#bi([令 $g=1+3(r+p_e)/4$，由电磁部分的共动熵不变，$a T/T_0=g^(-1/3)$。把 #j(22) 中光子一份乘 $(1+r)g^(-4/3)$。另让遗留粒子从 $T_d$ 起瞬时自由飞行，形变参考值重置为当时的 $b$。这粗略模拟退耦，没有解真实的中微子加热方程。#refc(25)],[Put $g=1+3(r+p_e)/4$. Conserved comoving electromagnetic entropy gives $a T/T_0=g^(-1/3)$. Multiply the photon term in #j(22) by $(1+r)g^(-4/3)$. Start free streaming instantaneously at $T_d$ and reset the relic strain reference to $b$ at that time. This approximates decoupling and omits kinetic neutrino heating.#refc(25)])
#tbl((1.5fr,1fr,1.2fr,1.2fr),[#bi("波数与质量","Cases, eV")],[#bi("固定","Fixed")],[2 MeV],[1–3 MeV],
 [#bi("两种","Two") $10^(-19)$],[29.172],[30.304],[30.29–30.38],
 [#bi("三种","Three") $10^(-19)$],[9.215],[7.863],[7.61–7.91],
 [#bi("三种","Three") $10^(-18)$],[2.915],[3.693],[3.18–3.82])
#caption(bi([各列为 $10^6 s$，最后一列是三个退耦温度的取值范围。使用 #code("thermal.py") 的非线性解，截断 $X=64$。],[Entries are $10^6 s$. The last column spans three decoupling temperatures. Nonlinear solutions from #code("thermal.py") at $X=64$.]))

#bi([两波仍保持初始振幅比。三波则迭代初值，使实际晚期份额 $f_i ∝ d_i e^(2 c_i b_0)$，这样物理动量里的红移因子会抵消。三个方向二阶矩之差相对总迹低于 $10^(-11)$。不同约定不能用来比较生产效率。],[For two waves keep the initial amplitude ratio. For three tune late fractions to $f_i ∝ d_i e^(2 c_i b_0)$, cancelling the strain factors in the physical momenta. The fractional second-moment difference relative to the trace falls below $10^(-11)$. These preparations cannot rank production efficiency.])
#proof("表中三种质量与组合都是单独调到 0.1202。计算保留固定的晚期有效辐射密度。电子动量积分至 50，另用更密网格与更紧容差复算。","Each entry is independently matched to 0.1202 with fixed late effective radiation density. The electron momentum integral ends at 50. A finer grid and tighter tolerances check the result.")

#sec(48,VI,"两条几乎重合的平均曲线","Two nearly coincident averages")

#bi([选 #j(35) 的两波点和 #j(46) 的三波方案。把后者质量增至 $10^(-18)$ eV，使两者的均方动量质量比接近。因为 $a_m^2 ∝ 1/m$，相应的 $sum d_i beta_i^2$ 从 5.08 变成 51.07 时，增加十倍质量刚好大致抵消。],[Compare the two-wave point in #j(35) with the triple from #j(46). Increase the latter mass to $10^(-18)$ eV to match the rms momentum per mass approximately. Since $a_m^2 ∝ 1/m$, raising the mass tenfold compensates the rise of $sum d_i beta_i^2$ from 5.08 to 51.07.])
#chart("balanced")
#caption(bi([红移 3。左图的轴向线与横向线明显分开。右图保留 $x,y,z$ 各方向的流，三条线在这个比例尺上几乎重合。阴影标出 8 至 12 的波段。],[Redshift 3. Along and across separate at left. At right, streams along all three axes nearly coincide on this scale. Shading marks the band from 8 to 12.]))

#bi([扩展 #j(33) 的方程，用波矢分别与 $x,y,z$ 的方向余弦。三波的第三组均分成两对。第一卦限内取 $6 times 4$ 个极角余弦与方位节点，另用 $9 times 6$ 个节点复查。因最大 $beta=12$，非相对论接入推迟至 $x gt.eq 36$，另试 60。],[Extend #j(33) with direction cosines to all three axes. Split the third group into two pairs. Integrate over one octant with $6 times 4$ nodes in polar cosine and azimuth, checking with $9 times 6$. Since the largest $beta$ is 12, delay nonrelativistic matching to $x gt.eq 36$ and test 60.])
#tbl((1.1fr,1fr,1fr,1fr,1fr),[#bi("例子","Case")],[$R_"band"$],[$R_x(10)$],[$R_z(10)$],[$R_2(10)$],
 [#bi("两波","Two")],[0.93905],[1.00000],[0.82211],[−0.12015],
 [#bi("三波","Three")],[0.93768],[0.93852],[0.93695],[−0.00090])

#bi([若三波仍取 $10^(-19)$ eV，波段比降至 0.55914，二阶矩仍然各向同性。只看一个速度矩不够。只看角平均也不够。下面试着不预设组数和波长，直接从一份有限记录找回这些流。],[Keeping the triple at $10^(-19)$ eV instead lowers the band ratio to 0.55914 even though the second moment is still isotropic. A velocity moment misses information. So does an angular average. Next infer the streams without supplying their number or wavelengths.])

#sec(49,VI,"只给探测器一排数字","Give the detector a row of numbers")

#bi([做一个能精确求逆的思想实验。把一条很浅的余弦密度纹加到每一股物质上，先让它们作相同时间的自由飞行。暂时忽略自引力和波的色散。速度为 $v$ 的粒子把条纹移动一段距离。重新测量与原条纹同相的分量，除以初值，就读到了],[Consider an exactly invertible thought experiment. Impose the same weak cosine density modulation on each stream. Allow a common period of free flight. Turn off self-gravity and wave dispersion for this experiment. Each velocity translates the pattern. Divide the final component in phase with the original pattern by the initial one to read])
$ G(s)=integral cos(s dot.op v) "d"P(v), quad G(0)=1. $

#bi([向量 $s$ 包含纹理的波矢、传播时间与速度单位。$P$ 为按质量加权的未知分布。只用余弦，至多能恢复 $P$ 与方向反转后的分布的平均。约定每个无量纲速度分量的绝对值都不超过 16。步距 $h=pi/16$。这里的 $h$ 与哈勃参数无关。],[The vector $s$ incorporates grating wavenumber, flight time and velocity units. The unknown $P$ is mass weighted. Cosines can at best recover its average under velocity reversal. Assume each absolute dimensionless component is at most 16. Use step $h=pi/16$, unrelated to the Hubble parameter.])

#sub("程序收到的全部轴向输入","All axial inputs available to the inversion")
#tbl((.62fr,1fr,1fr,1fr,1fr,1fr),[$n$],[1],[2],[3],[4],[5],
 [$G_x$],[0.798198],[0.881787],[0.965376],[—],[—],
 [$G_y$],[0.798198],[0.881787],[0.965376],[—],[—],
 [$G_z$],[0.731410],[0.435467],[0.623510],[0.790162],[0.431230])
#caption(bi([记 $G_i(n)=G(n h e_i)$。这里只显示六位小数，#data("probes.csv") 存较高精度的模拟读数。等式证明针对理想真值。],[Here $G_i(n)=G(n h e_i)$. Six decimals shown. Higher-precision synthetic records are in #data("probes.csv"). The equalities concern exact ideal values.]))

#bi([每个方向从 $n=1$ 开始测。下一页给出停止条件。模拟器知道真值，反算函数只读表格，没有输入波的组数。程序另选了四个斜方向。整个测量过程中都没有要求拟合暗物质的宇宙学参数。],[Start each axis at $n=1$ and apply the stopping test on the next page. The simulator knows the answer. The inversion receives only the readings and no count of components. Four oblique probes follow. No cosmological parameters are fitted.])
#panel(warn:true)[#bi([实际星系的功率谱混入了引力演化、选择效应和观测投影，不能当作这里的余弦读数。这个实验检验的是一条推理路线。],[A galaxy power spectrum also contains gravity, selection effects and projection. It cannot be substituted for these cosine readings. The experiment tests a route to inference.])]

#sec(50,VI,"把平方平均减到零，可能性就少了","When a nonnegative average vanishes")

#bi([只看一条轴，记 $g_n=G_i(n)$。把速度变成 $t=sin^2(h v_i/2) in [0,1]$。在规定范围内 $t$ 唯一决定 $abs(v_i)$。由二项式展开，已知前 $j$ 次读数就能用加减法得到 $m_j=⟨t^j⟩$。],[For one axis write $g_n=G_i(n)$. Set $t=sin^2(h v_i/2) in [0,1]$. Within the assumed range $t$ determines $abs(v_i)$. A binomial expansion obtains $m_j=⟨t^j⟩$ from the first $j$ readings.])
$ m_j=4^(-j) [binom(2j,j)+2 sum_(l=1)^j (-1)^l binom(2j,j-l) g_l]. $

#bi([设 $Q(t)=t^d+sum_(k=0)^(d-1) a_k t^k$。只用到第 $2d$ 阶，求出使 $⟨t Q(t)^2⟩$ 最小的系数。未知的 $m_(2d+1)$ 在目标中只加了一个常数。令梯度为零就得到],[Take $Q(t)=t^d+sum_(k=0)^(d-1) a_k t^k$. Through order $2d$ solve for the coefficients minimising $⟨t Q(t)^2⟩$. The unknown $m_(2d+1)$ contributes only an additive constant. Setting derivatives to zero gives])
$ sum_(k=0)^(d-1) m_(i+k+1) a_k = -m_(i+d+1), quad i=0,...,d-1. $

#bi([再测一次，求出这个非负量的平均。若为零，任何相容分布都只能落在 $0$ 和 $Q$ 的根上。用已知矩解 Vandermonde 方程，便得到每个点的份额。这是非负矩重建在端点存在时的一个例子。#refc(26)],[Take one more reading to evaluate this nonnegative mean. If zero, every compatible distribution must live on zero and the roots of $Q$. Solve a Vandermonde system for the weights. This is a positive moment reconstruction with an endpoint in the support.#refc(26)])

#sub("为什么第五次读数很特别？","Why is the fifth reading special?")

#bi([在 $z$ 轴，仅凭前四次，分别用 $t Q^2$ 与 $(1-t) Q^2$ 求上下界。两端都有非负权重的实现，混合它们得到整个区间。第五次读数必须满足],[For $z$, the first four readings give two bounds from $t Q^2$ and $(1-t) Q^2$. Positive weights realise both endpoints, and mixtures realise every intermediate value. Thus the fifth reading must satisfy])
$ 0.4273787157... lt.eq G_z(5) lt.eq 0.4312302540... . $

#bi([真值取上端，此时 $Q=(t-0.01381504…)(t-1/2)$，对应的绝对速度为 0、1.2、8。另一端的三个值约为 0.9797、7.995、16。$x,y$ 轴各在第三次就达到边界。],[The true value attains the upper endpoint with $Q=(t-0.01381504…)(t-1/2)$, giving absolute speeds 0, 1.2 and 8. The alternative has speeds near 0.9797, 7.995 and 16. Both $x$ and $y$ reach their boundaries at reading three.])
#proof("本例的矩阵均为正定。若见证量为正，只表示这次零值检验尚未成功，并非已证明一切算法都不能恢复。","These systems are positive definite. A positive test value is an inconclusive witness, not a proof that every recovery method must fail.")

#sec(51,VI,"三个方向都测完，为什么还会认错？","Three projections can still fool us")

#bi([轴向数据给出了 $abs(v_x),abs(v_y),abs(v_z)$ 的各自分布，却没有告诉我们哪些速度属于同一份物质。把占 5% 的 $x$ 向分量和占 5% 的快速 $z$ 向分量拿出来。换成占 5% 的斜向分量 $(12,0,8)$ 和占 5% 的静止分量，仍把正反方向各分一半。],[The marginal distributions of $abs(v_x),abs(v_y),abs(v_z)$ say nothing about which components belong to the same material. Remove 5% of the total mass from the $x$ stream and 5% from the fast $z$ stream. Substitute 5% in $(12,0,8)$ and 5% at rest, retaining equal weights for both signs.])
#chart("diagonal")
#caption(bi([前十一项重合，实心圆在空心圆内。横轴是测量序号。后四项测 $2h(1,plus.minus 1,plus.minus 1)$，让两个符号独立变化。],[Filled dots inside open circles mark agreement. The horizontal axis counts probes. The last four use $2h(1,plus.minus 1,plus.minus 1)$ with independent signs.]))

#bi([两套分布会在每一条轴上永远给出相同结果。即使增加任意多个轴向采样点也没有用。改成四条斜线，把结果平均记作 $D_n$，并写 $c_i=cos(n h v_i)$。余弦和角公式给出],[The two worlds agree on each axis at every possible lag. Any number of extra axial samples will leave them tied. Average four diagonals at lag $n$ to get $D_n$. With $c_i=cos(n h v_i)$, the cosine addition law gives])
$ D_n=⟨c_x c_y c_z⟩, quad
 L_n=2-G_x(n)-G_y(n)-G_z(n)+D_n, $
$ L_n=⟨(1-c_x)(1-c_y)+(1-c_z)(1-c_x c_y)⟩ gt.eq 0. $
#panel[#bi([前一种分布给出 $L_2=0$，后一种给出 $L_2=0.10$。同一个测量方向上的信息可以越来越精确，却永远缺少关于共同出现的那一条信息。],[The original gives $L_2=0$ and the alternative $L_2=0.10$. One can measure a marginal ever more accurately and still lack the information about co-occurrence.])]

#sec(52,VI,"从十五个读数推出一份分布","What fifteen readings determine")

#bi([在 #j(51) 的非负表达式中，可以交换三条轴。只要有两个 $c_i$ 小于 1，至少有一种排列的第一项为正。现在已知每条轴允许的绝对速度分别为 $\{0,12\}$、$\{0,12\}$、$\{0,1.2,8\}$。在 $n=2$，没有非零候选点使 $c_i=1$。因此 $L_2=0$ 排除了所有同时有两个非零分量的速度。],[Permute the three axes in the nonnegative expression in #j(51). Whenever two $c_i$ are below one, some permutation has a strictly positive first term. The axial supports are now known to be $\{0,12\}$, $\{0,12\}$ and $\{0,1.2,8\}$. At $n=2$ no nonzero candidate gives $c_i=1$. Thus $L_2=0$ rules out every velocity with two or more active coordinates.])

#bi([各轴的非零份额只好各自属于一股沿轴的流。它们的和正好是 1，因此原点也没有剩下的质量。反算所得的偶分布如下。每行平分给所列向量及其反向。],[Each nonzero marginal weight must now belong to its own axial stream. The weights sum to one, leaving no mass at rest. The recovered even measure divides each row equally between the indicated vector and its negative.])
#tbl((1.1fr,1.3fr,1.1fr,1.3fr),[#bi("方向与大小","Vector")],[#bi("份额","Weight")],[#bi("方向与大小","Vector")],[#bi("份额","Weight")],
 [$(0,0,1.2)$],[0.509050],[$(12,0,0)$],[0.118213],
 [$(0,0,8)$],[0.254525],[$(0,12,0)$],[0.118213])

#sub("怎样挑下一次测量？","Choosing the next measurement")

#bi([用已经测过的轴向步距 $n=1,2,3$，逐个枚举允许的斜向速度。若物质有一部分走斜线，单位斜向份额对 $L_n$ 的最小贡献分别为 0.0472、0.1090、0.0702。取三者中最大的第二项，才去要求斜向测量。],[For each available axial lag $n=1,2,3$ enumerate allowed velocities with multiple active axes. The smallest contribution per unit of such mass to $L_n$ is respectively 0.0472, 0.1090 and 0.0702. Choose the second lag, with the largest minimum, before requesting diagonal data.])
#panel[#bi([只用这十五个数和归一化条件就恢复了反向对称的分布。#code("inverse.py") 再预测四十个未参与反推、也不落在原网格上的读数，最大绝对误差小于 $2 times 10^(-12)$。],[Fifteen numbers plus normalisation recover the reversal-symmetric measure. Then #code("inverse.py") predicts forty withheld probes off the original grid. The maximum numerical discrepancy is below $2 times 10^(-12)$.])]
#proof("这里的择优只比较三个可用步距的同类方案。没有宣称十五次最少。代数证明使用精确读数，浮点检验只是演示。","This choice compares only three available lags in one design family. No minimality claim is made. The algebra assumes exact readings and the floating-point test illustrates it.")

#sec(53,VI,"把无限精度和速度上限拿走","Remove perfect precision and the speed bound")

#sub("第一种失败，微小误差允许连续的分布","Failure one. Small errors admit continuous distributions")

#bi([把每个速度点涂抹成半径 $delta$ 的小球。由余弦函数的导数界，每个读数变化至多为 $norm(s) delta$。无论仪器多精确，只要误差条有正宽度，就总能选足够小的球，使一份连续分布落进围绕理想数据的全部误差条。精确的点数无法在这里稳定地恢复。],[Smear each velocity point over a ball of radius $delta$. The derivative bound for cosine limits each change to $norm(s) delta$. For any positive error bars around the ideal data, sufficiently small balls put a continuous distribution inside every bar. Exact atom counts are unstable here.])

#bi([还能保住什么？假设每一个轴向与斜向读数的绝对误差都不超过 $epsilon$。四个斜向读数取平均，最坏误差仍为 $epsilon$，因此 $L_2$ 的误差至多 $4epsilon$。取事件 $A$ 为至少两个分量的绝对值落在 4 至 12。对应的余弦都非正。按 #j(51) 交换坐标，把这两项放在第一对，就得到],[What survives? Let every axial and diagonal reading have absolute error at most $epsilon$. Averaging four diagonal readings still permits an error $epsilon$, so the error in $L_2$ is at most $4epsilon$. Let $A$ mean at least two absolute components in the range 4 to 12. Both cosines are nonpositive. Put this pair first in #j(51) to get])
$ P(A) lt.eq L_2 lt.eq hat(L)_2+4epsilon . $

#bi([若仪器报零、$epsilon=10^(-5)$，这类斜向质量就不超过总量的十万分之四，即 $0.004%$。这一步不要求分布离散，也不要求所有速度都有上界。],[A zero report with $epsilon=10^(-5)$ limits this kind of oblique mass to $0.004%$ of the total. This step needs neither discreteness nor a global speed bound.])

#sub("第二种失败，采样混叠","Failure two. Sampling aliases")

#bi([所有测量向量都是 $h$ 乘整数向量。把 $x$ 轴上 12 的速度替换成 44，因 $32h=2pi$，所有读数一模一样。唯独补测 $s=(h/2,0,0)$，两个预测相差约 0.0905。一次改变步距，就能排除这个特定替身。],[Every probe vector is $h$ times integers. Replace the speed 12 along $x$ by 44. Since $32h=2pi$, every reading agrees. A new probe $s=(h/2,0,0)$ separates their predictions by about 0.0905. One changed spacing rules out this particular alias.])
#panel[#bi([恢复一份速度分布，仍没有恢复一部动力学。具有同样速度权重的非相干粒子，也能产生这些自由飞行读数。应再测相位相关、色散或时变引力响应。],[A velocity distribution is not yet a dynamical law. Incoherent particles with the same weights give the same free-flight records. Phase correlations, dispersion or time-dependent gravitational responses would add other information.])]

#sec(54,VI,"只添一个数，能不能认出它？","Can a single extra number identify it?")

#bi([保留最初的十一项读数，重新选第十二次测量。约定一次测量只报一个余弦平均 $G(h n)$，$n$ 有整数分量，绝对值分别不超过 $3,3,5$。反向算同一次。以后把这个读数简写为 $G[n]$。],[Keep the eleven axial readings and redesign the twelfth. One probe returns one cosine expectation $G(h n)$, where $n$ has integer components bounded in absolute value by $3,3,5$, respectively. Opposite probes count once. Write $G[n]$ for this reading.])

#bi([*命题二。* 对 #j(49) 的精确记录和速度上限，在这个框里，补测 $(1,1,5)$ 就能唯一恢复 #j(52) 的偶分布。除了各坐标反号以外，这是唯一能用一个数完成任务的方向。],[*Proposition 2.* For the exact record and speed bound in #j(49), the probe $(1,1,5)$ identifies the even distribution in #j(52). Up to independent sign flips, no other single probe in this box does so.])
$ J_n(v)=2-sum_i cos(n_i h v_i)+cos(h n dot.op v). $

#bi([这个量沿任一坐标轴恒为零。若只有两个分量活动，把它们的相位折回 $[0,pi]$，记作 $a,b$。允许速度反号后，最小值为],[This vanishes on every axis. If only two components are active, fold their phases to $[0,pi]$ and call them $a,b$. Minimising over signs gives])
$ 1-cos a-cos b+cos(a+b)=-4sin(a/2)sin(b/2)cos((a+b)/2). $

#bi([故每一对活动分量的折回相位之和都必须超过 $pi$。否则可把两股轴向质量各取一小份，换成一份静止、一份斜向。若最小值为负，混入另一种符号便能令平均为零，因为两种符号的均值是 $(1-cos a)(1-cos b) gt.eq 0$。],[Each active pair must therefore have a phase sum above $pi$. Otherwise replace equal small shares of two axial streams by rest and a joint stream. If the minimum is negative, mix the two signs to get zero. Their average is $(1-cos a)(1-cos b) gt.eq 0$.])

#bi([以 $pi$ 作单位，速度 12 的三个可用相位为 $3/4,1/2,1/4$。慢 $z$ 分量最多只有 $3/8$。所以 $abs(n_x)=abs(n_y)=1$，$abs(n_z) gt.eq 4$。取 4 会让快速 $z$ 的相位归零。只剩 5。],[In units of $pi$, speed 12 has folded phases $3/4,1/2,1/4$. Slow $z$ reaches at most $3/8$. Thus $abs(n_x)=abs(n_y)=1$ and $abs(n_z) gt.eq 4$. Four aliases fast $z$ to zero. Only five remains.])
#panel[#bi([此时所有双分量的最小值约为 0.40054。三个分量都活动时，前两项余弦均为 $-1/sqrt(2)$，故 $J_n gt.eq sqrt(2)$。第十二次读数约为 0.027627，精确值给出 $⟨J_n⟩=0$。它迫使全部物质沿轴运动。],[The minimum over all active pairs is about 0.40054. With all three active the first two cosines are $-1/sqrt(2)$, so $J_n gt.eq sqrt(2)$. The twelfth reading is about 0.027627. Its exact value gives $⟨J_n⟩=0$, forcing all mass onto the axes.])]
#proof("少一次不行，§51 已给出反例。这里固定前十一项，没有在任意测量方案中求最少次数。","One fewer fails by §51. The first eleven are fixed. This is no claim about arbitrary designs.")
#sec(55,VI,"第十二次读数可以怎样被骗？","How can the twelfth probe be fooled?")

#bi([为比较带误差的实验，令 $P_0$ 是原来的分布，$A$ 是 #j(53) 的事件，即至少两个速度分量的绝对值在 4 至 12 之间。测量集合 $S$ 包括原来十一项。定义能藏起来的最大份额],[To compare noisy experiments, take the original distribution $P_0$ and event $A$ from #j(53). At least two absolute components must be between 4 and 12, inclusive. A design $S$ includes the eleven axial probes. Define its largest hidden share])
$ B_S(epsilon)=sup { P(A) : max_(n in S) abs(G_P[n]-G_(P_0)[n]) lt.eq epsilon }. $

#bi([仍取分量上限 16。误差条围绕原来的理想读数。希望能藏起来的份额有一个正比于误差的上界，即 $B_S(epsilon)=O(epsilon)$。],[Keep the component bound of 16. Error bars are centred on the original ideal record. We seek a bound proportional to the error for small errors, $B_S(epsilon)=O(epsilon)$.])

#sub("用微小的转向抵消一股新物质","A small tilt cancels a new stream")

#bi([原本沿 $x$ 轴的份额 $a=209/1768$。照 #j(51) 的办法换出份额 $p$ 的 $(12,0,8)$ 和同量静止物质。第十二项恰好增加 $p$。再把余下的 $x$ 向流改成 $(12,t/h,0)$。令],[The original $x$ share is $a=209/1768$. Make the exchange in #j(51) with share $p$ in $(12,0,8)$ and the same at rest. Probe twelve gains exactly $p$. Tilt the remaining $x$ stream to $(12,t/h,0)$. Set])
$ d=cos(3pi/4)-cos(3pi/4+t), quad p=a d/(1+d). $

#bi([当 $t>0$ 很小，新增的 $p$ 恰被 $(a-p)d$ 抵消。只有原来的三项 $y$ 读数会变。最大变化和隐藏份额满足],[For small positive $t$, the gain $p$ cancels $(a-p)d$ exactly. Only the three axial $y$ probes change. Their largest change and the hidden share satisfy])
$ epsilon_t=(a-p)(1-cos 3t), quad lim_(t->0^+) p/sqrt(epsilon_t)=sqrt(a)/3. $
#tbl((1fr,1.65fr,1.65fr,1.2fr),[$t$],[$epsilon_t$],[$P(A)$],[$p/sqrt(epsilon_t)$],
 [0.004],[$8.487 times 10^(-6)$],[$3.327 times 10^(-4)$],[0.1142],
 [0.001],[$5.316 times 10^(-7)$],[$8.349 times 10^(-5)$],[0.1145])
#panel[#bi([上面的反例随 $t$ 连续变化。误差进入平方，藏起来的量却只进入一次。十二个完全准确的数可以锁定这份分布，十二个有小误差的数却给不出所需的线性保证。],[The family varies continuously with $t$. The error is quadratic and the hidden mass linear. Twelve perfect readings identify this distribution. The same twelve with small errors fail the proportional bound.])]

#sub("平方根也是上界的阶","The square-root rate also bounds it from above")

#bi([#j(50) 的每个非负多项式 $t Q(t)^2$ 都是轴向读数的线性组合加常数，故平均为 $O(epsilon)$。作为速度的函数，它在允许点有二次零点，别处为正。紧区间上，它控制到最近允许点的距离平方。把每个分量移到最近允许值，均方位移是 $O(epsilon)$。],[Each nonnegative $t Q(t)^2$ in #j(50) is affine in the axial readings, so its mean is $O(epsilon)$. As a function of velocity it has quadratic zeros at the allowed values and is positive elsewhere. On the compact interval it bounds squared distance to the nearest allowed value up to a constant. Snap each component to that value. Mean square displacement is $O(epsilon)$.])

#bi([#j(54) 的 $J_n$ 有界导数，所以移动后的均值是 $O(sqrt(epsilon))$，它控制网格上的斜向份额。事件 $A$ 中移到单轴的点至少移动 4，份额为 $O(epsilon)$。两者相加给出所需上界。此处 $t$ 在多项式中沿用 #j(50) 的变量。],[The bounded derivative of $J_n$ in #j(54) gives a snapped mean of order $O(sqrt(epsilon))$, controlling oblique mass on the grid. Points of $A$ snapped to an axis move at least 4 and weigh $O(epsilon)$. Add the two bounds. The polynomial variable $t$ here is that of #j(50).])

#sec(56,VI,"用三条新方向压掉一阶的误导","Three probes suppress first-order leakage")

#bi([改为补测三项。先选两项让 $z$ 的正弦部分抵消。最后一项留在平面内，专门用来抵消另外两轴上微小偏转的一阶效应。],[Replace the single extra probe by three. Two cancel the sine in $z$. The last stays in a plane to cancel first-order tilts of the other two streams.])
$ (1,1,2), quad (1,1,-2), quad (2,2,0). $

#bi([记 $a=h v_x, b=h v_y, d=2h v_z$，$u=1-cos a, v=1-cos b, w=1-cos d$。有下标的 $v_i$ 表示速度分量，单独的 $v$ 表示上面的标量。设],[Write $a=h v_x, b=h v_y, d=2h v_z$ and $u=1-cos a, v=1-cos b, w=1-cos d$. Here $v$ without a subscript is a scalar. Define])
$ T(a,b)=1-cos a-cos b+cos(a+b), quad C=1+1/sqrt(2), $
$ F(u)=u(u-C)^2, quad gamma=sqrt(2)/4, quad eta=sqrt(2)/C. $

#bi([把下式作为一个速度点的分数。原来四股流上的分数都为零。],[Assign the following score to a velocity. It vanishes on all four original streams.])
$ K=T(a,b)+gamma T(2a,2b)+w(1-cos(a+b))+2[F(u)+F(v)]. $

#bi([能测到的是它的平均。第一项和第三项相加后只需 $x,y,z$ 三个轴向余弦及前两次补测的平均。第二项用第三次补测。$F$ 是余弦的三次多项式，原来轴向的前三项就够。],[We can measure its mean. The first and third terms together need three axial cosines and the mean of the first two additions. The second term uses the third addition. The cubic $F$ needs only three old axial harmonics.])

#sub("关键是这条恒等式","The identity that makes it work")
$ 1+sqrt(2) cos a cos b=u v/C+eta (u-C)(v-C). $

#bi([展开两个 $T$，正弦交叉项为 $-sin a sin b$ 乘上式左侧。对右侧第一部分用 $abs(sin a sin b) lt.eq 1$，第二部分用 $abs(sin a sin b) lt.eq 2sqrt(u v)$，再用两倍乘积不超过平方和。丢掉非负的 $gamma (1-cos 2a)(1-cos 2b)$，利用 $eta<1$，得到],[In the two $T$ terms, the sine product is $-sin a sin b$ times the left side. Bound its magnitude by 1 for the first term on the right and by $2sqrt(u v)$ for the second. Apply twice-product ≤ sum of squares, drop $gamma (1-cos 2a)(1-cos 2b) gt.eq 0$ and use $eta<1$. Thus])
$ K gt.eq (sqrt(2)-1)u v+F(u)+F(v)+w(1-cos(a+b)) gt.eq 0. $
#panel[#bi([最后一行对任意速度都成立。即使真实的物质连续地分布在各个方向上，不同部分的贡献也无法在这个量的真实平均中相互抵消。],[The last line holds at every velocity. Even for a continuous distribution, different parcels cannot cancel one another in the true mean of this score.])]
#sec(57,VI,"把误差条变成物质份额的上限","From error bars to a bound on hidden mass")

#bi([证明事件 $A$ 里的每个点都给出 $K gt.eq 1/2$。若 $abs(v_x)$ 在 4 至 12 之间，则 $u gt.eq q=1-1/sqrt(2)$。$y$ 同理。若 $abs(v_z)$ 在这个范围，则 $w gt.eq 1$。以下记 $r=sqrt(2)-1$。],[Every point of event $A$ has $K gt.eq 1/2$. An absolute $x$ component in the interval 4 to 12 implies $u gt.eq q=1-1/sqrt(2)$. Likewise for $y$. The same interval for $z$ implies $w gt.eq 1$. Put $r=sqrt(2)-1$.])

#bi([*第一种情况。* $x,y$ 都在范围内。$F$ 在 $[q,1]$ 的最小值是 $1/2$，所以只需查 $u,v gt.eq 1$。若两者都超过 1.25，则 $r u v>0.64$。否则其中至少一个 $F$ 不小于 $F(1.25)>0.26$，再加 $r$ 即可。],[*First case.* Both $x$ and $y$ qualify. The minimum of $F$ on $[q,1]$ is $1/2$, leaving $u,v gt.eq 1$. If both exceed 1.25 then $r u v>0.64$. Otherwise at least one $F$ is at least $F(1.25)>0.26$. Add $r$ to finish.])

#bi([*第二种情况。* $x,z$ 在范围内，或互换 $x,y$。用单位圆上弦长的三角不等式，$1-cos(a+b) gt.eq (sqrt(u)-sqrt(v))^2$。把 $sqrt(v)$ 配方消去，得到],[*Second case.* Both $x$ and $z$ qualify, or swap $x,y$. Triangle inequality for chords gives $1-cos(a+b) gt.eq (sqrt(u)-sqrt(v))^2$. Complete the square in $sqrt(v)$ to get])
$ K gt.eq F(u)+r u^2/(1+r u). $

#bi([仍只需查 $u gt.eq 1$。第二项递增。把 $[1,2]$ 在 1.25 和 1.4 处分段，每段的两项下界相加，依次超过 0.55、0.55 和 0.51。],[Again only $u gt.eq 1$ remains. The second term increases. Split $[1,2]$ at 1.25 and 1.4. The separate lower bounds add to more than 0.55, 0.55 and 0.51 respectively.])

#sub("读数各有多大的权重？","What weights go on the readings?")
$ F(1-cos a)= q+(sqrt(2)-5/4)cos a+(1-sqrt(2))/2 cos 2a-1/4 cos 3a. $

#bi([代入 #j(56)，合并同类项。所有非常数系数绝对值之和为 6.23224 以内。设 $hat(K)$ 为用实际读数计算的平均，每项误差至多为 $epsilon$。由上面的点态界可知],[Insert this into #j(56) and collect terms. Absolute nonconstant coefficients sum to less than 6.23224. Write $hat(K)$ for the estimated mean from readings with errors at most $epsilon$. The pointwise bound gives])
$ P(A) lt.eq 2 ⟨K⟩ lt.eq 2 hat(K)+12.465 epsilon. $
#panel[#bi([若读到原来的理想记录，$hat(K)=0$。误差 $10^(-5)$ 时，十四次测量保证这类斜向质量不超过 $0.0125%$。十五次的方案给 $0.004%$。这里只比较两条可证明的界，常数未必最优。],[For the original record, $hat(K)=0$. With error $10^(-5)$ the fourteen readings bound this mass by $0.0125%$. Fifteen gave $0.004%$. These are guaranteed bounds, with no claim to optimal constants.])]
#sec(58,VI,"为什么再少一次就不够？","Why one fewer fails")

#bi([*命题三。* 固定 #j(54) 的整数框和十一项轴向读数。要让 #j(55) 的 $B_S(epsilon)=O(epsilon)$，最少补三项。若规定每一项都要同时含有 $x,y,z$ 三个非零坐标，则最少补四项。],[*Proposition 3.* Fix the integer box and eleven axial readings in #j(54). The least number of extra probes for $B_S(epsilon)=O(epsilon)$ from #j(55) is three. If each addition must have all three coordinates nonzero, the minimum is four.])

#bi([上界分别来自 #j(57) 和 #j(53)。先证明任何两次都不足。只需考虑不同的非轴向测量。若两项同在一个坐标面，选一股在面内、一股在面外，照 #j(51) 重排，取速度 12 或 8。它们的共同出现完全看不见。],[Sections #j(57) and #j(53) give the upper bounds. Consider two distinct nonaxial additions. If both lie in one coordinate plane, make the exchange of #j(51) between an axis in that plane and the omitted axis, using speeds 12 or 8. Their co-occurrence is invisible.])

#sub("让原来四股流各自偏转一点","Tilt each of the four original streams")

#bi([每股有两个横向偏移量，共八个。任何轴向读数对这八个变量的一阶导数都为零。额外方向 $n$ 的导数行去掉每列的非零因子 $-h$ 乘原始份额后，变成],[There are eight transverse displacement variables, two for each stream. All axial readings have zero derivatives in these variables. Removing the nonzero column factors of $-h$ times each original weight gives the following derivative row for probe $n$,])
$ R_(n,(i,s,j))=n_j sin(n_i h s), quad
 (i,s) in {(x,12),(y,12),(z,1.2),(z,8)}, quad j!=i. $

#bi([不同坐标面、或一面一体，行的非零位置不同。若两行都三维且成比例，看 $x$ 与 $y$ 流的偏转列，便知 $n_y/n_z$、$n_x/n_z$ 相同。取 $n_x>0$，两向量正比。若 $n_x$ 不同，1 和 3 对应的正弦相同，2 则反号。慢 $z$ 的正弦绝对值却严格递增，符号固定。无法成比例。],[Distinct planes, or a plane and a full probe, have different nonzero patterns. Two proportional full rows would agree in $n_y/n_z$ and $n_x/n_z$ by the tilt columns of the $x,y$ streams. Choose $n_x>0$. The probes are then positive multiples. For distinct $n_x$, indices 1 and 3 have the same sine and 2 the opposite sign. The slow $z$ sine has fixed sign and strictly increasing magnitude with $abs(n_z)$. Proportionality is impossible.])
#panel[#bi([行满秩时，先交换份额 $p$ 到 $(12,0,8)$ 和静止点，再用大小 $O(p)$ 的偏转抵消所有补测的一阶变化。全部读数只变 $O(p^2)$，而 $P(A) gt.eq p$。这是有限维线性方程加泰勒余项。原来的份额为正，速度离上限还有余量。],[With full row rank, exchange share $p$ into $(12,0,8)$ and rest. Choose tilts of order $p$ to cancel every first-order change in the additions. All readings change by $O(p^2)$ while $P(A) gt.eq p$. This uses a linear solve and a Taylor remainder. All initial weights are positive and speeds strictly inside the box.])]

#chart("stability",w:95%)
#caption(bi([横轴越向左，仪器越精确。圆点是 #j(55) 确实藏住的份额，连线仅引导视线。另外两条线分别是 #j(57) 和 #j(53) 保证藏不住更多的上限。三个实验都从同样的十一项读数出发。],[More precise instruments lie to the left. Dots are realised hidden shares from #j(55), joined only as a guide. The other curves are guaranteed ceilings from #j(57) and #j(53). All experiments begin with the same eleven axial readings.]))

#sec(59,VI,"把近百万种组合逐个排除","Ruling out nearly a million triples")

#bi([还剩一个问题。若三个方向都必须跨三条轴，能否也抵消这种偏转？固定 $n_x>0$，三维候选共有 $3 times 6 times 10=180$ 项。把每三个不同的候选放在一起，逐组检查上一页的三行满秩。],[It remains to test three additions with no zero coordinate. Fix $n_x>0$. There are $3 times 6 times 10=180$ full probes. For every distinct triple we test the three rows on the preceding page for full rank.])

#sub("把决定性的一步做成整数比较","An integer comparison decides each triple")

#bi([取 $S=10^5$。用实球算术包住每个 $S sin(n_i h s)$，验证它离某个整数小于 $1/2$。#refc(24) 以该整数代替它，再乘 $n_j$，得到 $S R$ 的整数近似。每项误差至多 2.5，真值和整数的绝对值都至多 $5S$。],[Set $S=10^5$. Real ball arithmetic encloses every $S sin(n_i h s)$ and verifies a distance below $1/2$ from an integer.#refc(24) Multiply that integer by $n_j$ to approximate $S R$. Each entry errs by at most 2.5. Both the exact and rounded magnitudes are at most $5S$.])

#bi([取任意三列。行列式有六项，每项逐个替换三个因子，绝对误差至多],[For any three columns, telescope each of the six determinant products over its three factors. The absolute error is bounded by])
$ 6 times 3 times 2.5 times (5S)^2=11250000000000. $

#bi([只要有一个整数子式的绝对值超过这个数，就把该组三行移出待检列表。整数运算中间值的上界 $6(5S)^3$ 小于有符号 64 位上限。],[Remove a triple once any integer minor exceeds this threshold in absolute value. Even intermediate values are bounded by $6(5S)^3$, inside signed 64-bit range.])
#tbl((1.7fr,1fr,1.2fr,1.05fr),[#bi("行的组合","Rows")],[#bi("总数","Cases")],[#bi("已证满秩","Full rank")],[#bi("未决","Unresolved")],
 [#bi("覆盖三轴的两项","Pairs covering all axes")],[32 130],[32 130],[0],
 [#bi("三项各跨三轴","Three full probes")],[955 860],[955 860],[0])

#bi([三行仍然满秩，故 #j(58) 的偏转构造仍可实施。四条对角线有一份特殊的平均能消掉所有一阶偏转，三条做不到。这就完成命题三。],[All triples have full row rank, so the tilt construction of #j(58) still works. The four diagonals have an average cancelling all first-order tilts. No three full probes can do that. This completes Proposition 3.])
#panel[#bi([同一份记录，问精确识别需要 11 加 1。问特定份额的线性误差界，需要 11 加 3。若每次还要跨三轴，则需要 11 加 4。改变任务或测量规则，信息的价格就变了。],[Exact identification costs 11 plus 1. A linear error bound for a particular share costs 11 plus 3. Requiring full probes raises it to 11 plus 4. What counts as enough information depends on the task and the allowed measurements.])]
#proof("复算见 design.py 和 data/rank.json。两项的其余 1 023 个组合同在一个坐标面。结果限于这里的记录、误差定义和整数框。","See design.py and data/rank.json. The other 1,023 pairs share a coordinate plane. The result is specific to the record, error convention and integer box.")
#sec(60,VI,"真实的天空究竟给了多少信息？","What information did the real sky supply?")

#bi([先放下暗物质模型，只问 BOSS 的两个增长读数是否相同。记 $g=(f sigma_8)_(z=0.38,0.51,0.61)$，取 $w=(1,0,-1)$。用公开的边缘协方差 $C$，直接相减得#refc(13)],[Set dark matter models aside and compare two BOSS growth readings. Write $g=(f sigma_8)_(z=0.38,0.51,0.61)$ and take $w=(1,0,-1)$. With the published marginal covariance $C$, direct subtraction gives#refc(13)])
$ w^top g = 0.06134, quad sqrt(w^top C w)=0.05187. $

#bi([这份对比只有约 1.18 个标准差。若把三点都用一个常数表示，最小方差共同估计为 $0.4566 plus.minus 0.0290$，剩余 $chi^2=1.41$，有两个自由度。这里依赖巡天团队提取读数的模板，尚未从原始光子重新开始。],[The contrast is about 1.18 standard deviations. Fitting a common value to all three gives $0.4566 plus.minus 0.0290$ with residual $chi^2=1.41$ for two degrees of freedom. This starts at the survey’s template-based summaries, downstream of the original photons.])

#sub("再问一个需要候选模型的问题","A second question that needs alternatives")

#bi([取固定的冷模型和两波模型，在同一份摘要的同一高斯协方差下，预测差为 $Delta$。任何线性读数的信号与噪声之比都不超过 $D$，等号在权重正比于 $C^(-1) Delta$ 时达到。这是 Cauchy 不等式。#refc(27)],[Fix the matched cold and two-wave predictions. Let $Delta$ be their difference in one summary with a common Gaussian covariance. No linear contrast can exceed signal-to-noise $D$. Equality holds for weights proportional to $C^(-1) Delta$ by Cauchy’s inequality.#refc(27)])
$ D^2=Delta^top C^(-1) Delta, quad
 D_"KL"= D^2/(2 ln 2) "bits", quad P_"correct"=Phi_"N"(D/2). $

#bi([后一式假定两种世界事前等可能。最优判别法在白化后的中点取分界，$Phi_"N"$ 是标准正态分布函数。这里 KL 是平均对数似然比。结果只说明这两套近似预测在这些噪声下相隔多远。],[The last formula assumes equal prior probabilities. The optimal classifier splits at the whitened midpoint and $Phi_"N"$ is the standard normal CDF. KL measures expected log likelihood ratio. The calculation concerns the separation of these two approximate predictions at the stated noise level.])
#tbl((1.6fr,1.3fr,1.35fr,1.35fr),[#bi("九维摘要","Nine entries")],[$D$],[$D_"KL"$ (bit)],[#bi("正确率","Success")],
 [BOSS],[$7.03 times 10^(-5)$],[$3.56 times 10^(-9)$],[50.0014%],
 [Planck],[$3.50 times 10^(-5)$],[$8.81 times 10^(-10)$],[50.0007%])
#proof("最后几位只用来复算程序。传递近似不支持这种物理精度。不能把表中的量说成巡天的总信息量，或任一模型为真的后验概率。","Trailing digits support code checks only. The transfer approximation does not earn such physical precision. The table compares these two fixed means only. It gives no posterior model probabilities.")
#panel[#bi([从信息出发，第一步可以是找两个现在分不清的世界。第二步才是设计一个能让它们给出不同答案的测量。],[One can start from information by finding two worlds the present record cannot distinguish. Then design a measurement on which their answers diverge.])]

#sec(61,VI,"测遍所有光线，仍会漏掉哪份能量？","What would even all light rays miss?")

#bi([最后把信息问题带回引力。在一个事件的局部正交标架中，给每一束光同样的初始能量。假设能测出极窄光束的局部 Ricci 聚焦项。方向为单位向量 $u$，取 $k=(1,u)$，按爱因斯坦方程有#refc(31)],[Return to gravity. In a local orthonormal frame at one event, give each ray the same initial energy. Suppose we can measure local Ricci focusing of an infinitesimal beam. For unit direction $u$ let $k=(1,u)$. Einstein’s equation gives#refc(31)])
$ Q(u)=frac(R_(mu nu) k^mu k^nu,8pi G)
 = T_(0 0)+2 sum_i T_(0 i)u_i+sum_(i,j)T_(i j)u_i u_j. $
$ D_A(ell)/ell=1-(ell^2 R_(mu nu)k^mu k^nu)/12 + O(ell^3). $

#bi([这里沿用 #j(8) 的顶点光束，$ell$ 是仿射长度。可从上式的二次系数读出聚焦。一共取九个方向。先沿三条轴各量正反两次。相加和相减，分别读到压强加密度与带符号的能流分量。],[For the vertex beam of #j(8), the quadratic coefficient in affine distance $ell$ gives the focusing. Take nine directions. First use both signs of all three axes. Sums and differences measure density plus pressure and the signed mixed components.])
$ D_i=frac(Q(e_i)+Q(-e_i),2)=T_(0 0)+T_(i i), quad
 T_(0 i)=frac(Q(e_i)-Q(-e_i),4). $

#bi([再取三条面对角线，$i<j$。扣掉前六次已经知道的贡献，留下三个非对角应力。],[Use the three face diagonals, $i<j$. Subtract what the first six probes already tell us to get the off-diagonal stresses.])
$ T_(i j)=Q((e_i+e_j)/sqrt(2))-(D_i+D_j)/2-sqrt(2)(T_(0 i)+T_(0 j)). $

#bi([这就恢复了九个独立组合。剩下的变化只能是 $T -> T-lambda g$，因为 $g(k,k)=0$，任何方向都测不出它。反过来，用 #j(5) 的七个测站和已知的 $Lambda$ 补上 $rho_n=T_(0 0)$，三个对角应力就由 $D_i-rho_n$ 给出。],[These are nine independent combinations. The sole ambiguity is $T -> T-lambda g$. Every null contraction misses it since $g(k,k)=0$. Supply $rho_n=T_(0 0)$ using the seven stations of #j(5) with known $Lambda$. The diagonal stresses now follow from $D_i-rho_n$.])

#sub("一个读数完全一样的反例","An exactly invisible change")

#bi([#code("tomography.py") 把四股尘埃的应力相加，得密度 0.32。再加真空形式的应力 $-0.07 g$，密度变成 0.39。九项聚焦读数完全一样。若十项输入各有绝对误差 $epsilon$，逐行加总逆公式的系数绝对值，分量误差至多 $(1+sqrt(2))epsilon$。],[In #code("tomography.py") four dust streams give density 0.32. Add vacuum stress $-0.07 g$ to reach 0.39. All nine focusing values agree. Given ten inputs with absolute error at most $epsilon$ each, the largest absolute row sum of the inverse gives a component error at most $(1+sqrt(2))epsilon$.])
#panel[#bi([若 $Lambda$ 也未知，加上 $-lambda g$ 的同时令 $Lambda -> Lambda-8pi G lambda$，整套几何都不变。真空能仍然影响宇宙膨胀和距离。这里的盲点只涉及局部零向收缩。巡天的九个透镜频段也没有提供这里的九条局部光线。],[If $Lambda$ is unknown too, adding $-lambda g$ and taking $Lambda -> Lambda-8pi G lambda$ preserves the geometry. Vacuum energy still affects expansion and distances. The blind spot concerns direct local null contractions. The nine survey bands do not supply these nine local rays.])]
#proof("测站给的是能量密度估计，实际使用还须计入有限半径误差。这里读出应力分量，仍未确定微观物质种类。","A station estimate also incurs a finite-radius error. Even the full stress tensor need not identify the microscopic species.")
#sec(62,App,"静态过去模型的两个晚期系数","Two late coefficients in the static-past model")

#bi([沿用 #out(old,[第二篇 §§24–25]) 的背景和无量纲共形时间，记号见 #j(12)。用 $z=e^(sqrt(2) eta)$ 把两个时间端点变到 0 与 1。令 $a=-"i"n/sqrt(2)$，$b=1/2-"i"w$。本页的 $a,b$ 是复参数。],[Retain the background and dimensionless conformal time of #out(old,[Part II, §§24–25]) and the notation of #j(12). Put $z=e^(sqrt(2) eta)$, mapping the two ends of time to 0 and 1. Write $a=-"i"n/sqrt(2)$ and $b=1/2-"i"w$. Here $a,b$ are complex parameters.])
$ u=(1+z)/(1-z), quad u^2-1=4z/(1-z)^2, $
$ z^2 Y_(z z)+z Y_z + [n^2/2 + (2(mu^2-1)z)/(1-z)^2]Y=0. $

#bi([提出 $z^a(1-z)^b$。因为 $a^2=-n^2/2$ 且 $b(b-1)=-2(mu^2-1)$，剩下的是 Gauss 超几何方程。在 $z=0$ 选取正则且值为 1 的解。],[Factor out $z^a(1-z)^b$. Since $a^2=-n^2/2$ and $b(b-1)=-2(mu^2-1)$ the remaining equation is Gauss’s hypergeometric equation. Choose the branch regular and equal to one at $z=0$.])
$ Y=z^a(1-z)^b F(b,b+2a;1+2a;z). $

#bi([这里 $F$ 表示通常的高斯超几何函数。用 $z$ 与 $1-z$ 的连接式，两个指数是 $b$ 和 $1-b$。注意 $1-z=2/(u+1)$。对 $beta=1/2 minus.plus "i" w$，分别得到#refc(6)],[Here $F$ is the ordinary Gauss hypergeometric function. The connection formula between $z$ and $1-z$ produces powers $b$ and $1-b$. Since $1-z=2/(u+1)$, the choice $beta=1/2 minus.plus "i"w$ gives respectively#refc(6)])
$ A_(plus.minus) = 2^beta frac(Gamma(1+2a) Gamma(1-2beta),Gamma(1+2a-beta) Gamma(1-beta)). $

#bi([同模的因子全部消掉。用 $abs(Gamma(1/2+"i" t))^2=pi/cosh(pi t)$，即得 #j(12) 的 $q$。#refc(7) 由于 $nu>w$，把大指数提出后还可稳定地求对数。],[Equal magnitudes cancel. Use $abs(Gamma(1/2+"i" t))^2=pi/cosh(pi t)$ for $q$ in #j(12).#refc(7) Because $nu>w$, factoring the large exponentials gives a stable log ratio.])
$ ln q=-pi w+1/2 ln frac(1+e^(-2pi(nu-w)),1+e^(-2pi(nu+w))). $
#proof("计算 ν−w 时用平方差除以和。系数在临界点合并，那里要另取对数解。全文的散射界只适用于开区间 μ > 3/√8。","Compute ν−w as a difference of squares divided by their sum. The two exponents merge at threshold and require a logarithmic solution there. The scattering bounds assume μ > 3/√8.")

#sec(63,App,"固定入射归一化，再让形变作用回来","Fix the incident normalisation before varying")

#bi([沿用上篇的轴向群轨道和占据归一化。轴向与各向同性解作差后，公共体积响应抵消。形变为 $epsilon B$，令 $r=K/n^2$。静态端没有自由形变振荡。],[Keep the axial orbit and occupation normalisation of Part II. Subtracting the isotropic solution cancels the common volume response. Write the shape as $epsilon B$ and put $r=K/n^2$. No free shape oscillation enters from the static end.])
$ B''+2u'/u B'+8B=-r abs(Y)^2/u^2, quad B_s=-r/8, quad B_s'=0. $

#bi([频率平方的变化是 $epsilon K B$。用 $Y,Y^*$ 作解基，Wronskian 为 $2"i"n$。将一阶场变化写作 $a Y+b Y^*$，取 $a'Y+b'Y^*=0$。变参数法给出],[The squared frequency changes by $epsilon K B$. Use $Y,Y^*$ as basis with Wronskian $2"i"n$. Write the first variation as $a Y+b Y^*$ subject to $a'Y+b'Y^*=0$. Variation of parameters gives])
$ b' = ("i" K)/(2n) B Y^2, quad
 b(0)=("i" K)/(2n) cal(I), quad cal(I)=integral_(-infinity)^0 B Y^2 "d"eta. $

#bi([过去的积分按 Abel 意义取极限，即先乘 $e^(delta eta)$，最后令 $delta$ 从正侧趋于零。在静态端 $n_s^2=n^2+epsilon K B_s$，入射波为 $sqrt(n/n_s) e^(-"i" n_s eta)$。展开这一波，得 $b tilde.op -K B_s e^(-2"i"n eta)/(4n^2)$，与 Abel 处方一致。$a$ 是纯虚相位项。],[Use an Abel limit in the past, multiplying by $e^(delta eta)$ before taking $delta$ to zero from above. With $n_s^2=n^2+epsilon K B_s$, the incident wave is $sqrt(n/n_s) e^(-"i" n_s eta)$. Its expansion gives $b tilde.op -K B_s e^(-2"i"n eta)/(4n^2)$, exactly the Abel term. The coefficient $a$ contributes only an imaginary phase.])

#sub("从振幅变化到周期平均的物质量","From amplitudes to cycle-averaged matter")
$ D_1=mu^2/n^2 (abs(A_+)^2+abs(A_-)^2), quad
 D_2/D_1=frac(4 op("Re")[b(0)(A_+ A_-)^*],abs(A_+)^2+abs(A_-)^2). $

#bi([这是因为共轭解交换两支，$delta A_+=a A_+ + b A_-^*$，另一支同理。振幅平方相加时，相位项消失。数值积分在 $u=2$ 改用 $ln u$，避免在 $eta=0$ 附近积分奇异系数。],[Conjugation exchanges the two branches, so $delta A_+=a A_+ + b A_-^*$ and similarly for the other branch. Adding the intensities removes the phase term. Numerical integration switches at $u=2$ to $ln u$, avoiding singular coefficients near $eta=0$.])
#proof("选择哪一种入射量保持不变很重要。若固定裸振幅而让 Wronskian 改变，会把入射能量的变化一起记到账上。","What is fixed matters. Holding the bare amplitude fixed while changing the Wronskian would also count a change of incident energy.")

#sec(64,App,"对所有允许波数同时成立的界","One bound for every allowed mode")

#bi([对任意固定相位，令 $y=op("Re")(e^("i" theta)Y)$。$y^2+y'^2/Omega^2$ 单调不增，初值为 1。对相位取最大值，再用 Wronskian，得到],[For any fixed phase set $y=op("Re")(e^("i" theta)Y)$. The quantity $y^2+y'^2/Omega^2$ is nonincreasing from one. Maximise over phase and use the Wronskian to obtain])
$ n/Omega lt.eq abs(Y) lt.eq 1, quad abs(Y') lt.eq Omega, quad
 0 lt.eq 1-abs(Y)^2/u^2 lt.eq 2(1-u^(-2)). $

#bi([最后一步用 $Omega lt.eq n u$。令 $F=2r op("sech")^2(eta/sqrt(2))$。从 $B-B_s$ 的受迫阻尼方程，把能量范数 $sqrt(B'^2+8(B-B_s)^2)$ 的导数界为 $F$。一次积分和二次积分分别给出],[Use $Omega lt.eq n u$ in the last step. Put $F=2r op("sech")^2(eta/sqrt(2))$. The forced damped equation for $B-B_s$ bounds the derivative of $sqrt(B'^2+8(B-B_s)^2)$ by $F$. One and two integrations give])
$ norm(B)_infinity lt.eq r/8 + 1/sqrt(8) integral F =9r/8, quad
 integral abs(B') lt.eq integral (-eta)F=4r ln 2 . $

#bi([以下均在 $(-infinity,0)$ 积分。$C=Y'^2+Omega^2 Y^2$ 从零出发，$C'=(Omega^2)'Y^2$，故 $abs(C) lt.eq Omega^2-n^2$。将 $2Omega^2Y^2=C-(Y Y')'$ 代入 #j(63) 并分部积分。未来边界因 $1/Omega$ 消失，过去的调节项由振荡消失。],[All integrals run over $(-infinity,0)$. Starting at zero, $C=Y'^2+Omega^2 Y^2$ has $C'=(Omega^2)'Y^2$, hence $abs(C) lt.eq Omega^2-n^2$. Insert $2Omega^2Y^2=C-(Y Y')'$ in #j(63) and integrate by parts. The future boundary vanishes as $1/Omega$ and the past regulator term vanishes by oscillation.])
$ abs(cal(I)) lt.eq frac(norm(B)_infinity,2) integral (1-n^2/Omega^2)
 + frac(integral abs(B'),2n)+ frac(norm(B)_infinity,n). $

#bi([设 $lambda=sqrt(mu^2-1)/n$。换元 $t=tanh(-eta/sqrt(2))$ 后，剩下的积分等于 $sqrt(2)lambda arccos(lambda)/sqrt(1-lambda^2) lt.eq pi lambda/sqrt(2)$。合并即可。],[With $lambda=sqrt(mu^2-1)/n$ substitute $t=tanh(-eta/sqrt(2))$. The remaining integral equals $sqrt(2)lambda arccos(lambda)/sqrt(1-lambda^2) lt.eq pi lambda/sqrt(2)$. Thus])
$ abs(cal(I)) lt.eq r/n F_mu, quad F_mu=2 ln 2+9/8+(9pi sqrt(mu^2-1))/(16 sqrt(2)), $
$ abs(D_2/D_1) lt.eq r^2 F_mu (2q)/(1+q^2) lt.eq F_mu min(1,2sqrt(2)e^(-pi w)). $
#proof("最后一行才去掉波数依赖。先对 Y² 取绝对值再积分，在静态过去会发散。","The dependence on wavenumber is dropped only in the last step. An absolute integral of Y² would diverge in the static past.")

#sec(65,App,"有限量子态和光学读数的核对","Finite quantum state and optical checks")

#bi([把 #j(7) 的湮灭算符排成列向量 $bold(a)=(a,c)^top$。用列向量 $W=sqrt(2)(cos(q z),sin(q z))^top$、$G=sqrt(2)(-sin(q z),cos(q z))^top$ 表示形状和归一化梯度。两个投影算符为],[Collect the annihilation operators of #j(7) into a column $bold(a)=(a,c)^top$. Use $W=sqrt(2)(cos(q z),sin(q z))^top$ and $G=sqrt(2)(-sin(q z),cos(q z))^top$ for the mode profiles and normalised gradients. The projected operators are])
$ T_(0 0)/overline(rho)=1/2 bold(a)^† frac((omega^2+m^2)W W^top+q^2 G G^top,2omega^2) bold(a), quad
 T_(k k)/overline(rho)=1/2 bold(a)^† W W^top bold(a). $

#bi([在顺序 $|2,0⟩, |1,1⟩, |0,2⟩$ 中，$Z$ 是对角阵，对角元为 $2,0,-2$。$X$ 连接相邻的态。直接相乘得到],[In the basis $|2,0⟩, |1,1⟩, |0,2⟩$, $Z$ is diagonal with entries $2,0,-2$. The operator $X$ links adjacent states. Multiplication gives])
$ X=sqrt(2) mat(0,1,0;1,0,1;0,1,0), quad
 ⟨X^2⟩=4cos^2(theta/2), quad ⟨X Z+Z X⟩=0. $

#bi([动量密度只含 $W G^top-G W^top$ 的常数反对称项，纵向压强也为常数。非零谐波时间不变，且不含带 $z$ 指标的应力，所以满足线性守恒。对横向光线，屏幕坐标 $a,b$ 取 $y,z$。],[The momentum density contains only the constant antisymmetric combination $W G^top-G W^top$. The longitudinal pressure is constant as well. The nonzero harmonic is static with no stress carrying a $z$ index and satisfies linear conservation. For a transverse ray the screen indices $a,b$ take values $y,z$.])
$ delta R_(a k b k)=-1/2 partial_a partial_b h_(k k), quad
 h_(k k)=overline(h)_(k k)=(4pi G_N)/(q^2) delta T_(k k). $

#bi([在有潮汐的屏幕方向解 $l''=-delta R_(k k) l$，$l(0)=0,l'(0)=1$。另一方向为 $D$，所以 $D_A=sqrt(D l(D))$。#code("beam.py") 直接积分，再对曲率作中心差分，验证相对系数 $-1/12$。],[Solve $l''=-delta R_(k k) l$ in the active screen direction with $l(0)=0,l'(0)=1$. The other length is $D$, so $D_A=sqrt(D l(D))$. Direct integration in #code("beam.py") and a centred difference in curvature recover the fractional coefficient $-1/12$.])
#panel[#bi([把取样相位固定在 $q z=pi/4$。非相干等权混合的 $⟨X^2⟩$ 为 2，相干叠加可在 0 至 4 之间变化。即使平均应力相同，二阶读数仍有区别。],[At $q z=pi/4$ the incoherent equal mixture has $⟨X^2⟩=2$. The coherent state spans 0 to 4. Identical mean stress can hide distinct second moments.])]

#sec(66,App,"把形变的大小和持续时间一起控制","Control the amplitude and variation of strain")

#bi([证明 #j(21) 的界。令 $beta$ 为接收者波数，$b$ 为源波数，本节 $b$ 不表示形变。写 $B$ 为源波的单位形变。取 $s=ln x$，其方程变成常系数方程，源为 $F(s)=2 b^2 v_b^2/3 gt.eq 0$。令 $B_0=integral F(s) "d"s$，这就是理想辐射的最终形变。],[For the bound of #j(21) let $beta$ denote the receiver and $b$ the source wavenumber. Here $b$ is not strain. Write $B$ for the source unit strain. In $s=ln x$ its equation has constant coefficients and source $F(s)=2 b^2 v_b^2/3 gt.eq 0$. Put $B_0=integral F(s) "d"s$, the limiting strain for a perfect bath.])
$ B_(s s)+B_s+gamma B=F, quad B(s)=integral_(-infinity)^s G(s-t)F(t) "d"t. $

#bi([对 $t gt.eq 0$，理想辐射的核为 $G_0=1-e^(-t)$。自由飞行算例中 $nu=sqrt(gamma-1/4) approx 0.6356$，有 $G=e^(-t/2) sin(nu t)/nu$。因 $abs(sin(nu t))/nu lt.eq t lt.eq 2sinh(t/2)$，有 $abs(G) lt.eq G_0$。后一核的极值绝对值是公比为 $e^(-pi/(2nu))$ 的等比数列。],[For $t gt.eq 0$ the perfect kernel is $G_0=1-e^(-t)$. In our free-streaming case $nu=sqrt(gamma-1/4) approx 0.6356$ and $G=e^(-t/2) sin(nu t)/nu$. Since $abs(sin(nu t))/nu lt.eq t lt.eq 2sinh(t/2)$, $abs(G) lt.eq G_0$. Absolute extrema of the oscillating kernel form a geometric series with ratio $e^(-pi/(2nu))$.])
$ M_G=e^(-arctan(2nu)/(2nu))/sqrt(gamma), quad
 norm(G)_infinity + op("TV")(G) = M_G + frac(2 M_G,1-e^(-pi/(2nu))) < 1.934 . $

#bi([TV 表示总变差。理想核的同一和为 2，故两者都满足 $norm(B)_infinity + op("TV")(B) lt.eq 2 B_0$。作 Liouville 变换，设 $omega=sqrt(x^2+beta^2)$、$"d"t=omega "d"x$，$y=sqrt(omega) v$、$z=sqrt(omega) Z$。点为 $t$ 导数。],[TV denotes total variation. The perfect kernel gives exactly 2, hence $norm(B)_infinity + op("TV")(B) lt.eq 2 B_0$ for both. Use a Liouville transformation with $omega=sqrt(x^2+beta^2)$, $"d"t=omega "d"x$, $y=sqrt(omega) v$ and $z=sqrt(omega) Z$. Dots denote derivatives in $t$.])
$ dot.double(y)+(1+r)y=0, quad dot.double(z)+(1+r)z=V y, $
$ r=frac(3x^2-2beta^2,4omega^6), quad V=frac(2beta^2 B,omega^2). $

#bi([令 $Y=(y,dot(y))$、$D=(z,dot(z))$。有 $2I=lim norm(Y)^2$、$J=lim Y dot.op D$。换元产生的混合修正按 $O(x^(-2) ln x)$ 消失，下一页给出 $D$ 至多对数增长的理由。],[Put $Y=(y,dot(y))$ and $D=(z,dot(z))$. Then $2I=lim norm(Y)^2$ and $J=lim Y dot.op D$. Mixed corrections from the change of variables vanish as $O(x^(-2) ln x)$. The next page shows that $D$ grows at most logarithmically.])

#sec(67,App,"为什么可以用一个与波数无关的 11","Why a uniform constant of eleven suffices")

#bi([从 $x=X$ 起，写 $R=integral abs(r) "d"t$，$R_t$ 表示从当前时刻到无穷的积分。令 $d=norm(D_X)/norm(Y_X)$。齐次演化的范数放大至多为 $exp(integral abs(r) "d"t/2)$，因为 $abs(partial_t norm(Y)^2) lt.eq abs(r) norm(Y)^2$。将 $D$ 拆为齐次解与零初值的受迫解 $D_f$。],[Start at $x=X$. Write $R=integral abs(r) "d"t$ and $R_t$ for the integral from the current time to infinity. Let $d=norm(D_X)/norm(Y_X)$. Homogeneous propagation amplifies norms by at most $exp(integral abs(r) "d"t/2)$ since $abs(partial_t norm(Y)^2) lt.eq abs(r) norm(Y)^2$. Split $D$ into a homogeneous part and a forced part $D_f$ with zero initial data.])
$ norm(Y) lt.eq sqrt(2I)e^(R_t/2), quad
 norm(D_f) lt.eq sqrt(2I)e^(R-R_t/2) integral_(t_X)^t abs(V) "d"u . $

#bi([第二式由变参数得到，积分至多对数增长。对 $Y dot.op D_f$ 求导得到 $-r(y dot(z)_f+dot(y)z_f)+V y dot(y)$。最后一项分部积分，$V$ 趋零且总变差有限，因此极限存在。齐次部分另界为 $2I e^R d$。],[Variation of parameters gives the second line with at most logarithmic growth. Differentiating $Y dot.op D_f$ gives $-r(y dot(z)_f+dot(y)z_f)+V y dot(y)$. Integrate the last term by parts. The potential vanishes with finite total variation, so the limit exists. Bound the homogeneous term separately by $2I e^R d$.])
$ abs(J/I) lt.eq e^R (2d+abs(V_X)+op("TV")_(X,infinity)(V)+2 integral abs(r) integral_(t_X)^t abs(V) "d"u "d"t). $

#bi([由 #j(66)，中间两项至多为 $4beta^2 B_0/(X^2+beta^2)$。因为 $B(0)=0$，$abs(B_X)$ 可计入截断前的变差。若 $beta gt.eq 1$，取 $X=0$，$d=0$。令 $p=x/omega$。],[By #j(66) the two middle terms are at most $4beta^2 B_0/(X^2+beta^2)$. Charge $abs(B_X)$ to the variation before the cut since $B(0)=0$. For $beta gt.eq 1$ take $X=0$, $d=0$ and put $p=x/omega$.])
$ abs(r) "d"t=frac(abs(5p^2-2),4 beta^2) "d"p, quad R<0.34/beta^2, quad
 integral_(t_X)^t abs(V) "d"u lt.eq 2 beta^2 B_0 op("artanh")(p). $

#bi([双重项至多为 $3 ln(2) B_0$。若 $0<beta<1$，取 $X=1$，则 $R lt.eq 3/8$。双重项至多为 $3 beta^2 B_0 integral_1^infinity x^(-3) ln(x) "d"x=3beta^2 B_0/4$。],[The double term is at most $3 ln(2) B_0$. For $0<beta<1$ take $X=1$ so $R lt.eq 3/8$. The double term is bounded by $3 beta^2 B_0 integral_1^infinity x^(-3) ln(x) "d"x=3beta^2 B_0/4$.])
#small[#bi([早段 $E=v'^2+omega^2 v^2$ 单调增长，$abs(v) lt.eq x sqrt(E)$，所以 $E'/E lt.eq 2x^3$。同理，从任意早段时刻释放的单位速度脉冲，到 1 时能量范数至多 $e^(1/4)$。积分 $2beta^2 B v$，再乘换元剪切矩阵的条件数 $<1.641$，得到 $d lt.eq 2.11 beta^2 B_0$。于是两段均小于 $11 B_0$。$beta=0$ 无响应。],[Before the cut $E=v'^2+omega^2 v^2$ increases, $abs(v) lt.eq x sqrt(E)$ and $E'/E lt.eq 2x^3$. Any unit velocity impulse during this interval similarly reaches 1 with energy norm at most $e^(1/4)$. Integrate $2beta^2 B v$ and allow a shear condition number below 1.641 in the transformation, giving $d lt.eq 2.11 beta^2 B_0$. Both regimes give less than $11 B_0$. The zero mode has zero response.])]

#mathhint(bi([在 $X=1$，换元将 $(omega v,v')$ 乘 $omega^(-1/2)$，再左乘 $mat(1,0;h,1)$，$h=1/(2omega^3) lt.eq 1/2$。其条件数为 $(sqrt(4+h^2)+h)^2/4$。最后的两个数值界分别是 $e^(0.34) (4+3 ln 2)$ 和 $e^(3/8)(4.22+2+0.75)$。],[At $X=1$, multiply $(omega v,v')$ by $omega^(-1/2)$ and apply $mat(1,0;h,1)$ with $h=1/(2omega^3) lt.eq 1/2$. Its condition number is $(sqrt(4+h^2)+h)^2/4$. The two numerical bounds are $e^(0.34) (4+3 ln 2)$ and $e^(3/8)(4.22+2+0.75)$.]))

#sec(68,App,"有限区间怎样保证符号可信？","Enclosing a sign on a finite interval")

#bi([为检查一个正负号，减小两次步长仍可能同时偏向同一侧。我们还构造一条分段多项式，并在每个小区间的*所有点*上界定它不满足微分方程的程度。由残差推得的解误差与无穷尾误差分开计算。],[Two smaller time steps can still err in the same direction. Construct a piecewise polynomial and bound its failure to solve the equations *at every point* of each short interval. Propagate the resulting error separately from the infinite tail.])

#bi([仍用 $beta,b$ 表示接收者和源波数，均取正值。令 $v$ 和 $p$ 为接收者及源的模式，$U=x B$，$c=2 b^2/3$，$omega_i^2=x^2+i^2$。下式的撇号是 $x$ 导数。],[Keep $beta,b>0$ for receiver and source. Let $v,p$ be the receiver and source modes, $U=x B$, $c=2 b^2/3$, and $omega_i^2=x^2+i^2$. Primes denote differentiation in $x$.])
$ v''+omega_beta^2 v=0, quad p''+omega_b^2 p=0, $
$ U''+gamma U/x^2=c p^2/x, quad Z''+omega_beta^2 Z=2beta^2 U v/x. $

#bi([初始位置全为零，速度按 $v,p,U,Z$ 的顺序为 $1,1,0,0$。#code("certify.py") 在 260 位二进制精度下用 Arb 球算术计算至 $X=64$，步长 $h=1/32$，多项式为 42 次。以 $t=(x-a)/h$ 为每步变量，按幂次让微分方程两端的低阶系数相等。#refc(24)],[All initial positions vanish. Initial velocities in order $v,p,U,Z$ are $1,1,0,0$. The routine in #code("certify.py") uses Arb ball arithmetic at 260 bits to $X=64$ with step $h=1/32$ and degree 42. At each step, use $t=(x-a)/h$ and equate low-order coefficients of the equations.#refc(24)])

#sub("为什么不需要一个未知的高阶导数上界？","How to avoid an unknown high derivative")

#bi([把多项式代回完整方程。前两式取残差多项式系数绝对值之和。后两式先乘 $x^2$ 和 $x$，在首步检验低阶项精确为零后约去 $t^2$ 和 $t$，除以 $h^2$ 和 $h$。以后各步用左端点作分母下界。所得四个非负数记为 $r_v,r_p,r_U,r_Z$。],[Insert the polynomial in the complete equations. For the first pair sum absolute coefficient bounds. Multiply the last two residuals by $x^2$ and $x$. At the first step verify exact zeros, cancel $t^2$ and $t$, then divide by $h^2$ and $h$. Later steps use the left endpoint as a denominator bound. Call the four resulting bounds $r_v,r_p,r_U,r_Z$.])
#proof("每一步都把端点球重置为中点，产生的跳跃另计入误差。证明只依赖实际多项式及其残差，无须假定舍去的泰勒项具有某种符号。","Each new step starts at midpoint values. Reset jumps are charged explicitly to the error. The proof needs only the constructed polynomial and its residual, with no sign assumption about discarded Taylor terms.")

#sec(69,App,"用单调能量传递每一步的误差","Propagate defects using monotone energies")

#bi([对 $e''+omega^2 e=R$，频率不减时用 $N_e=sqrt(e^2+e'^2/omega^2)$，频率不增时用 $L_e=sqrt(e'^2+omega^2 e^2)$。直接微分，在对应条件下有],[For $e''+omega^2 e=R$ use $N_e=sqrt(e^2+e'^2/omega^2)$ with nondecreasing frequency and $L_e=sqrt(e'^2+omega^2 e^2)$ with nonincreasing frequency. Differentiating in the respective cases yields])
$ N_e' lt.eq abs(R)/omega, quad L_e' lt.eq abs(R). $

#bi([对 $v,p,Z$ 用第一种，对 $U$ 用第二种，频率为 $sqrt(gamma)/x$。另记 $U$ 的位置误差上界 $e_U$。每步先给 $N_v,N_p$ 各加上步长乘残差除以步初频率。记得到的步内界为 $e_v,e_p$，本步右端点为 $l$。],[Use the first for $v,p,Z$ and the second for $U$ with frequency $sqrt(gamma)/x$. Maintain a separate position bound $e_U$. First increment $N_v,N_p$ by step length times defect over initial frequency. Denote these within-step bounds by $e_v,e_p$ and the right endpoint by $l$.])

#bi([精确解满足 $abs(p) lt.eq 1/b$，且 $abs(p)/x lt.eq omega_b(l)/b$。若左端点为 $a>0$，则对 $U$ 用下式。首步把 $e_p/a$ 换为 $omega_b(l)e_p$，因为位置误差从零开始。],[The exact solution has $abs(p) lt.eq 1/b$ and $abs(p)/x lt.eq omega_b(l)/b$. For left endpoint $a>0$ the forcing bound for $U$ is as follows. On the first step replace $e_p/a$ by $omega_b(l)e_p$ since the initial position error vanishes.])
$ R_U=r_U+c e_p (2omega_b(l)/b+e_p/a), quad
 L_U arrow.r L_U+h R_U, quad e_U arrow.r e_U+h L_U. $

#bi([由 #j(66) 的核界和 $abs(p) lt.eq x omega_b(l)/b$ 得 $abs(B) lt.eq l^2 omega_b(l)^2/9$。故 $Z$ 的总残差可取],[The kernel bound of #j(66) with $abs(p) lt.eq x omega_b(l)/b$ gives $abs(B) lt.eq l^2 omega_b(l)^2/9$. Thus the total defect used for $Z$ is])
$ R_Z=r_Z+2beta^2 [l^2 omega_b(l)^2 e_v/9+(1/beta+e_v) e_U/a]. $

#bi([首步以 $L_U$ 代 $e_U/a$。算完 $N_Z$ 的增加，再把端点的位置和速度跳跃按对应范数用三角不等式加上。最后将四套误差范围转回位置和导数球。],[Use $L_U$ for $e_U/a$ on the first step. Increment $N_Z$ and add endpoint jumps of position and speed in the appropriate norms by the triangle inequality. Translate all four bounds back into position and derivative balls.])
#panel[#bi([两波的八个矩阵元算例，在 $X=64$ 处最大的分量误差上界小于 $1.3 times 10^(-27)$。最后的不确定性几乎都来自尚未积分的无穷区间。],[For the eight two-wave entries the largest component bound at $X=64$ is below $1.3 times 10^(-27)$. Nearly all the remaining uncertainty is in the infinite tail.])]

#sec(70,App,"有限时间的作用量还不是答案","The finite-time action still has a tail")

#bi([沿用 #j(66) 的 Liouville 坐标。截断点满足 $X>1$、$X^2>3beta^2/2$，于是 $r$ 正且递减。下式把一个不可绝对积分的慢项换成导数。],[Use the Liouville coordinates of #j(66) and cut at $X>1$ with $X^2>3beta^2/2$. Then $r$ is positive and decreasing. The following identity trades a term lacking absolute integrability for derivatives.])
$ H_*=(1+r)y z+dot(y) dot(z)-V y^2/2, quad
 dot(H)_*=dot(r)y z-dot(V)y^2/2. $

#bi([无穷远 $H_*$ 趋于 $J$。把最后的 $y^2$ 写成 $I+(y^2-I)$，常数项可以积掉。代码使用的中心值与余项是],[At infinity $H_*$ tends to $J$. Write $y^2=I+(y^2-I)$ and integrate the constant. The estimate and its remainder are])
$ J_X=H_*(X)+I V_X/2, quad
 J-J_X=integral_(t_X)^infinity (dot(r)y z-dot(V)(y^2-I)/2) "d"t . $

#sub("第一项的绝对估计","Absolute bound on the first term")

#bi([取 $R=3/(8X^2)$ 为 #j(67) 尾积分的上界，$E=e^R$。若截断后 $abs(B) lt.eq B_"max"$，则 #j(67) 的齐次与受迫界给出],[Put $R=3/(8X^2)$ as an upper bound for the tail in #j(67) and $E=e^R$. If $abs(B) lt.eq B_"max"$ beyond the cut, the homogeneous and forced bounds from #j(67) yield])
$ abs(integral dot(r) y z "d"t)
 lt.eq r_X sqrt(2I E) norm(D_X) + 2 I E frac(3beta^2 B_"max",8 X^4). $

#bi([受迫项中交换两次积分的次序，得到 $integral r abs(V) "d"t$。用 $r lt.eq 3/(4x^4)$、$abs(V) "d"t lt.eq 2 beta^2 B_"max" "d"x/x$ 即可。对于源波，用自己的作用量 $I_b$ 给出尾源总量的上界。],[Interchange integrals in the driven term to obtain $integral r abs(V) "d"t$. Use $r lt.eq 3/(4x^4)$ and $abs(V) "d"t lt.eq 2 beta^2 B_"max" "d"x/x$. For the source mode its own action $I_b$ bounds the remaining drive.])
$ integral_X^infinity 2b^2 v_b^2/3 "d"ln x lt.eq cal(T)=frac(4 b^2 I_b E,3 X). $

#bi([这里每个实际算例也满足 $X^2>3b^2/2$。因为 $v_b^2 lt.eq 2I_b E/x$，最后一式直接成立。第二项需要形变的变差，见下一页。],[Every implemented case also has $X^2>3b^2/2$. The last estimate follows from $v_b^2 lt.eq 2I_b E/x$. The second remainder requires variation bounds on the strain.])

#sec(71,App,"控制无穷远的第二项","Bounding the second infinite remainder")

#bi([以下 TV 只取尾段。令 $P=x^2 B'$，$L=P/x$，而撇号为 $x$ 导数。自由飞行时，齐次尾解在 $s=ln(x/X)$ 上是衰减正弦，初始包络为 $A$。由 #j(66) 的核对各个新脉冲叠加可得],[All variations are on the tail. Put $P=x^2 B'$ and $L=P/x$ with primes in $x$. For free streaming the homogeneous tail is a damped sinusoid in $s=ln(x/X)$ with initial envelope $A$. Superposing later impulses using #j(66) gives])
$ A^2=B_X^2+(L_X+B_X/2)^2/nu^2, quad H=A+cal(T)/nu, $
$ B_"max"=A+cal(T), quad op("TV")(B) lt.eq 2 sqrt(gamma) H, quad
 op("TV")(V) lt.eq frac(2 beta^2,omega_X^2) (op("TV")(B)+B_"max"). $

#bi([由于 $0 lt.eq y^2 lt.eq 2I E$，用 $I(E-1/2)op("TV")(V)$ 即可检验两波的符号。更紧的版本令 $E_*=((1+r)y^2+dot(y)^2)/2$。因 $dot(E)_*=dot(r)y^2/2$，有 $0 lt.eq E_*-I lt.eq I E r$。],[Since $0 lt.eq y^2 lt.eq 2I E$, the bound $I(E-1/2)op("TV")(V)$ suffices for the two-wave signs. For a sharper version put $E_*=((1+r)y^2+dot(y)^2)/2$. Then $dot(E)_*=dot(r)y^2/2$ gives $0 lt.eq E_*-I lt.eq I E r$.])
$ y^2-I=-(partial_t(y dot(y)))/2-r y^2 + E_*-I . $

#bi([再分部积分，第二项的误差至多为 $I E[(abs(dot(V)_X)+op("TV")(dot(V)))/4 + r_X op("TV")(V)]$。将 $dot(V)=2beta^2(L f-B g)$，其中 $f=1/(x omega^3)$、$g=2x/omega^5$ 都递减。],[A further integration by parts bounds the second error by $I E[(abs(dot(V)_X)+op("TV")(dot(V)))/4+r_X op("TV")(V)]$. Write $dot(V)=2beta^2(L f-B g)$ with decreasing $f=1/(x omega^3)$ and $g=2x/omega^5$.])
#small[#bi([自由飞行时 $norm(L)_infinity lt.eq sqrt(gamma) H$，$op("TV")(L) lt.eq cal(T)+2(sqrt(gamma)+gamma)H$。对 $Q f$ 用 $abs(Q_X f_X)+op("TV")(Q f) lt.eq f_X(2 norm(Q)_infinity+op("TV")(Q))$，可复得三波的加强界。],[For free streaming $norm(L)_infinity lt.eq sqrt(gamma) H$ and $op("TV")(L) lt.eq cal(T)+2(sqrt(gamma)+gamma)H$. Applying $abs(Q_X f_X)+op("TV")(Q f) lt.eq f_X(2 norm(Q)_infinity+op("TV")(Q))$ recovers the sharper three-wave bound.])]
#small[#bi([理想辐射中 $B_"max"=B_X+L_X+cal(T)<2B_X$ 在每例都经检查。因 $B+L$ 递增且有同一上界，故 $V$ 递减，变差为 $V_X$。对 $P/(x^2 omega^3)$ 用 $P' lt.eq 4 b^2 I_b E/(3x)$ 控制正变差，对 $B g$ 利用 $B$ 递增，得到],[For a perfect bath we check $B_"max"=B_X+L_X+cal(T)<2B_X$ in every case. As $B+L$ increases to at most that bound, $V$ decreases and its variation is $V_X$. Control positive variation of $P/(x^2 omega^3)$ by $P' lt.eq 4 b^2 I_b E/(3x)$ and use monotonicity of $B$ for $B g$. Thus])]
$ abs(dot(V)_X)+op("TV")(dot(V)) lt.eq
 2 beta^2 [2(P_X/(X^2 omega_X^3)+(4 b^2 I_b E)/(15 X^5)) + 2 B_"max" g_X]. $

#sec(72,App,"非线性积分与晚期匹配","Matching the nonlinear evolution to late times")

#bi([从 #j(22) 在 $x=X$ 处取得 $y_i,P_i,b,T,g$。下面各组省略下标，撇号又指 $tau$ 导数，记方向系数为 $c$。用真实的频率及其一阶导数作主变换。],[At $x=X$ retain $y_i,P_i,b,T,g$ from #j(22). Suppress the component index and restore primes in $tau$. Use $c$ for the orientation coefficient. The leading transform uses the actual frequency and its derivative.])
$ omega^2=x^2+Q, quad omega'=(x g-c Q T/x^2)/omega, quad
 v=x y, quad v'=g y+P/x , $
$ I_X=1/2 [(1+r_"ad") omega v^2 + (v'+omega' v/(2 omega))^2/omega], quad
 r_"ad"=frac((3x^2-2Q)g^2,4omega^6). $

#bi([这里 $r_"ad"$ 只保留局部线性膨胀、动量近似不变时的高阶项。完全非线性时还有 $x''/x$、$Q'$ 和 $Q''$ 的修正。区间证明只适用于纯辐射的变分系数，不能套用到这个有限截断。],[Here $r_"ad"$ retains only the higher-order term for locally linear expansion and frozen $Q$. A full nonlinear transform has additional contributions involving $x''/x$, $Q'$ and $Q''$. The interval proof concerns the radiation-limit variation and does not extend to this finite cut.])

#sub("截断后继续演化形变","Continue the strain after the cut")

#bi([固定每支 $I_i=I_(i,X)$，以 $N=ln x$ 为时间。用 $f_gamma=1-f_nu$ 表示标准光子份额，$U_nu=U(b)$，$U_gamma=U(b-b_*)$。光子解耦前 $U_gamma=1$，导数为零。这里 $U'$ 表示对自身形变变量求导。],[Hold each $I_i=I_(i,X)$ fixed and use $N=ln x$. With standard photon fraction $f_gamma=1-f_nu$, take $U_nu=U(b)$ and $U_gamma=U(b-b_*)$. Before photon decoupling $U_gamma=1$ with zero derivative. Here $U'$ differentiates the strain argument.])
$ g^2=1+sum_(j=nu,gamma) f_j (U_j-1)+(omega_b a)/omega_r
 +1/3 sum_i alpha_i I_i omega_i+T^2/(4x^2)+(omega_Lambda a^4)/omega_r, $
$ frac("d"b,"d"N)=T/(x g), quad
 frac("d"T,"d"N)=x/g [sum_i frac(2alpha_i c_i Q_i I_i,3omega_i)-2 sum_(j=nu,gamma) f_j U_j']. $

#bi([末期真空能按 $omega_Lambda=h^2-omega_b-omega_d-omega_r$ 设定，忽略今天的微小剩余剪切与动能修正。光子温差用 32 点 Gauss–Legendre 积分。],[Set $omega_Lambda=h^2-omega_b-omega_d-omega_r$ neglecting tiny residual shear and kinetic terms today. Project photon temperatures with 32-point Gauss–Legendre quadrature.])
#proof("在检验忽略自由飞行反馈的理想支时，原中微子份额改为各向同性理想流体。","For the perfect-bath test the relic fraction is instead an isotropic perfect fluid.")

#sec(73,App,"数值误差、模型误差与数据误差","Numerical, modelling and observational errors")

#bi([不让小数点后的位数替我们回答物理问题。将最关心的几项变化并排列出，便能看出哪些数值只适合检查代码。],[Digits alone cannot settle the physics. Comparing changes produced by different approximations shows which numbers are useful mainly as regression tests.])
#tbl((1.82fr,1.15fr,1.13fr),[#bi("改变的环节","Change")],[#bi("比较的量","Diagnostic")],[#bi("数值","Values")],
 [#bi("增长差分二阶与四阶","Growth, 2nd vs 4th")],[$max abs(Delta f sigma_8)$],[$2.07 times 10^(-5)$ #bi("以内","or less")],
 [#bi("改用聚集物质¹","Clustering species¹")],[$max abs(Delta f sigma_8)$],[0.00195],
 [#bi("提高求解器精度¹","Raise accuracy¹")],[#bi("透镜分数","Lens score")],[9.109 → 9.104],
 [#bi("加密波数和时间网格²","Refine grid²")],[$R_"band"$],[0.93905 → 0.93905],
 [#bi("视界匹配从 1 到 10²","Horizon cuts 1 to 10²")],[$R_"band"$],[0.933–0.960],
 [#bi("借用冷模型非线性比²","Cold nonlinear ratio²")],[#bi("透镜分数","Lens score")],[9.104 → 8.950])
#caption(bi([首行取 17 个零动量对照的最大值。¹ 零动量 $10^(-19)$ eV。² 同质量的两波主算例。],[First row, maximum over 17 zero-momentum controls. ¹ Zero momentum at $10^(-19)$ eV. ² Main pair at the same mass.]))

#bi([增长取 $ln a$ 等距步长 0.012。主网格用了 720 个对数时间步、426 个结构波数、10 个方向节点和 480 个视线距离。复算分别取 1440 步、约 640 个波数、16 个方向和 720 个距离。短波段取 201 个对数等距点。],[Use spacing 0.012 in $ln a$ for growth differencing. The main grid uses 720 log-time steps, 426 structure wavenumbers, ten directions and 480 distances. A refined run uses 1,440 steps, about 640 wavenumbers, 16 directions and 720 distances. The short band uses 201 logarithmic nodes.])

#bi([将冷模型 HMcode-2020 透镜谱除以其线性结果，再把这个比例乘到波模型上，只为检验敏感度。#refc(23) 若只取前四个透镜频段和相应协方差，主算例的 $chi^2$ 为 2.657。另用极慢的粒子校验 CLASS，波段比仍有 0.99764 与 1 的差别。],[The ratio of cold HMcode-2020 to cold linear lensing is borrowed only for sensitivity.#refc(23) Restricting to the first four lensing bands and their marginal covariance gives $chi^2=2.657$ for the main pair. Even a very slow CLASS particle control gives 0.99764 rather than unity in the short band.])
#panel[#bi([因此可以比较数量级，不能据此断言哪一个重场比冷模型更符合天空。观测压缩、方向平均和视界拼接造成的限制会先到来。],[Orders of magnitude can be compared. Ranking a heavy field above cold matter on these scores would outrun the limits of data compression, angular averaging and horizon matching.])]

#sec(74,App,"一条可以独立复算的路线","A route to independent reproduction")

#bi([从 #out(repo,[第三篇的目录]) 下载文件。两种语言共用一份 #code("paper.typ") 和数据目录。建议先读 #code(bi("README.md","README.en.md"))，再从下面任选一笔自己验算。],[Download the #out(repo,[Part III directory]). Both editions share #code("paper.typ") and the same numerical tables. Start with #code(bi("README.md","README.en.md")) and check any line below.])

#sub("从一行能量账开始","Begin with a single budget")

#bi([在 #data("combined.csv") 中，固定质量 $10^(-19)$ eV、份额 0.25、两种方向系数均为一、自由飞行份额非零、截断 48。把两种物质丰度相加，再减去参照解，除以总数。拿这行的实际短波占比核对 #data("mixed_streams.csv")。],[In #data("combined.csv") select $10^(-19)$ eV, fraction 0.25, both alignment factors one, positive free-streaming fraction and cut 48. Sum the two densities, subtract the reference and divide by the total. Compare the actual short-wave weight with #data("mixed_streams.csv").])

#sub("从一个已经压缩的观测值开始","Start with a compressed observation")

#bi([将 #data("residuals.csv") 中 B1 至 B9 各项平方后相加，得到 BOSS 九项分数。L1 至 L9 同理。先把两行减掉再平方相加，得到 #j(60) 中 $D^2$。它一般不等于两行分数之差。],[Square and sum columns B1 through B9 in #data("residuals.csv") for the BOSS score. Do the same for L1 through L9. Subtract two rows first, then square and sum to get $D^2$ in #j(60). This generally differs from subtracting the two scores.])

#sub("从一组不知来源的数字开始","Start with an anonymous record")

#bi([只把 #data("probes.csv") 交给 #code("inverse.py") 中的反算函数。把其中四个对角读数改成 #data("comparison.csv") 的另一列，它就必须拒绝沿轴分布。#code("checks.py") 包含这项反向测试。],[Give only #data("probes.csv") to the inversion in #code("inverse.py"). Replace the four diagonal readings by the alternative column in #data("comparison.csv"). The routine must reject axial support. This negative test is part of #code("checks.py").])

#bi([#code("design.py") 还会重算 #j(59) 的整数子式。检验 #j(61) 则只需翻开 #data("tomography.json")，比较两组能量不同的张量和各自的读数。],[Run #code("design.py") for the integer minors of #j(59). For #j(61), compare the two tensors with different energy densities and their readings in #data("tomography.json").])
#panel[#bi([只核对已有表格，可断网运行 #raw("python reproduce.py check")。从原始公开输入重算需要额外的编译器和依赖。#code("inputs.py") 记录下载来源、版本和摘要值。],[For a local table check run #raw("python reproduce.py check") offline. Regeneration from public inputs requires additional tools. #code("inputs.py") records the sources, revisions and archive digests.])]
#proof("本文是一组个人兴趣驱动的计算研究。博客作者提出问题和灵感。OpenAI Codex 负责检索与核对原文、推导、程序、数值实验、图表和中英文稿。没有把第三方求解器或数据的贡献算作本文的发明。","A curiosity-driven study. The blog author supplied questions and ideas. OpenAI Codex retrieved and checked sources, derived the results, wrote the code, performed the experiments and prepared both editions. The solvers and observational products belong to their respective authors.")

#sec(75,Ref,"测站、曲率与应力涨落","Stations, curvature and stress fluctuations")

#bi([标题可点击。文献给出工具及其适用范围。测站的放置、两种辐射算例的交叉响应和有限读数的设计在本稿中推演，不把它们归给原作者。],[Titles are links. Sources supply tools and their domains. The station layout, radiation-era cross calculations and finite probe design are developed in this note, without attributing them to the cited authors.])
#src(1,price+"#page=2",[OpenAI (2026). Euclidean geometry in the asymptotic spectrum of tensors.],"定理 1.1 与图 1 给出一比特的价格及三角形的两个例子。第 22 页式 (4.5) 是欧氏四点约束。曲面上的外层最大化是本文沿用的约定。","Theorem 1.1 and Fig. 1 give the bit price and two triangle examples. Eq. (4.5) on p. 22 is a four-point inequality. The curved-space optimisation is a convention of this series.")
#src(2,"https://arxiv.org/pdf/0903.2087#page=11",[L. Brewin (2009, rev. 2022). Riemann Normal Coordinate expansions using Cadabra.],"第 9 节给出两点短测地线的弧长展开。§4 只需要平方距离的四次项。","Section 9 expands the short geodesic arc. Only the quartic term in squared distance is needed in §4.")
#src(3,"https://arxiv.org/pdf/gr-qc/0703035#page=60",[É. Gourgoulhon (2007). 3+1 Formalism and Bases of Numerical Relativity.],"第 60 页式 (4.65) 为切片的哈密顿约束。本文显式移出宇宙学常数。","Equation (4.65) on p. 60 gives the Hamiltonian constraint. Here the cosmological constant is separated explicitly.")
#src(4,"https://archive.ymsc.tsinghua.edu.cn/pacm_download/117/6254-11511_2006_Article_BF02395060.pdf#page=16",[A. Gray and L. Vanhecke (1979). Riemannian geometry as determined by the volumes of small geodesic balls.],"第 16 个 PDF 页面给出三维系数 −τ/30。该处 τ 表示标量曲率。","PDF p. 16 gives the three-dimensional coefficient −τ/30, with τ denoting scalar curvature.")
#src(5,"https://arxiv.org/pdf/gr-qc/9904021#page=4",[R. Martín and E. Verdaguer (1999). Stochastic semiclassical gravity.],"式 (2.9) 的对称应力相关函数与后续的引力响应。本文只计算有限投影并指定线性响应，没有计算完整重整化噪声核。","Equation (2.9) and following discussion give the symmetrised stress correlation and its gravitational role. Our finite projection with linear response omits the full renormalised noise kernel.")
#panel[#bi([回到 #j(3) 的十二条边、#j(5) 的密度约束，或 #j(7) 的两粒子态。],[Return to the edges in #j(3), density in #j(5) or the two-particle state in #j(7).])]

#sec(76,Ref,"连接公式与有方向的膨胀","Connection formulae and anisotropic expansion")
#src(6,"https://dlmf.nist.gov/15.8#E4",[NIST Digital Library of Mathematical Functions. §15.8, Eq. 15.8.4.],"从 z 连接到 1−z。该式用 Olver 的正则化超几何函数，换回通常的 F 需乘 Γ(c)。","The connection from z to 1−z uses Olver’s regularised function. Restore the ordinary F by multiplying by Γ(c).")
#src(7,"https://dlmf.nist.gov/5.4#E4",[NIST Digital Library of Mathematical Functions. §5.4, Eq. 5.4.4.],"半整数实部上的 Γ 函数模平方，见 §62。","Squared gamma modulus on the half-integer line, used in §62.")
#src(8,"https://dlmf.nist.gov/13.7#E2",[NIST Digital Library of Mathematical Functions. §13.7, Eq. 13.7.2.],"§17 用 Kummer 函数的两个渐近项。此处同样要恢复第二参数的 Γ 因子，取上半平面的符号。","Both terms in the large-argument Kummer expansion enter §17. Restore the gamma factor of the second parameter and take the upper-half-plane sign.")
#src(9,"https://arxiv.org/pdf/1102.5235#page=10",[J. Adamek, R. Durrer, E. Fenu and M. Vonlanthen (2011). A large scale coherent magnetic field. Interactions with free streaming particles and limits from the CMB.],"式 (3.2) 是自由飞行粒子补偿有方向的应力的先例。本文 §15 的应力源为标量驻波。","Equation (3.2) gives a precedent for compensation by free-streaming particles. The source in §15 is scalar standing waves.")

#sub("与前两篇对照","Earlier calculations in this series")

#bi([#out(first,[第一篇的固定版本])　有限量子态和几何涨落。原来三粒子的数值界怎样恢复成物理单位，见 #j(10)。],[#out(first,[Fixed version of Part I])   Finite quantum states and geometry. Physical units for the three-quanta bound are discussed in #j(10).])

#bi([#out(old,[第二篇的固定版本])　轴对称闭模型、二阶反馈与晚期幂律。本稿 #j(62)–#j(64) 的散射论重新计算了该模型中最接近尘埃的一项。],[#out(old,[Fixed version of Part II])   The axial closed model, second-order feedback and late scalings. Scattering in #j(62)–#j(64) independently recalculates the dust-like part.])
#proof("这些链接固定在第三篇加入以前的提交上，便于逐式核对。","The earlier texts are pinned to the repository revision before Part III.")

#sec(77,Ref,"参数、星系与标量场求解器","Parameters, galaxies and scalar solvers")
#src(10,planck+"#page=16",[Planck Collaboration (2020). Planck 2018 results. VI. Cosmological parameters.],"表 2 中未另加透镜重建的 TT,TE,EE + lowE 一栏。§26 标出本文采用的基准数值。","Table 2, TT,TE,EE + lowE without the extra lens reconstruction. Section 26 lists adopted reference values.")
#src(11,"https://arxiv.org/pdf/2412.15192#page=5",[R. Liu, W. Hu and D. Grin. Accurate method for ultralight axion CMB and matter power spectra.],"第 5 页说明如何在场与有效流体之间切换，并为目标丰度确定初值。这里只用于零动量对照。","Page 5 describes switching to the fluid and determining initial amplitudes for a target abundance. Used only for the zero-momentum control.")
#src(12,"https://arxiv.org/pdf/astro-ph/9911177",[A. Lewis, A. Challinor and A. Lasenby (2000). Efficient computation of CMB anisotropies in closed FRW models.],"CAMB 的方法来源。当前实现见下方程序链接，本稿基准采用平直空间。","Origins of CAMB. The implementation is linked below. Our reference model has flat spatial sections.")
#src(13,"https://arxiv.org/pdf/1607.03155#page=20",[S. Alam et al. (2017). The clustering of galaxies in the completed SDSS-III Baryon Oscillation Spectroscopic Survey. Cosmological analysis of the DR12 galaxy sample.],"表 7 的最终共识结果。数值采用下方公开文件的精度及共同协方差，保留三个红移的相关性。","Final consensus of Table 7. The files below supply unrounded values and joint covariance including correlations between redshifts.")

#sub("实际使用的程序与数据","Code and input records")

#bi([#out("https://github.com/Ra-yne/AxiECAMB/tree/9f9a9a077c644081f804214b60456040b4681214",[AxiECAMB 固定版本]) 与 #out("https://github.com/cmbant/CAMB",[CAMB])。两套程序分别由 #code("waves.py") 与 #code("standard.py") 调用。],[#out("https://github.com/Ra-yne/AxiECAMB/tree/9f9a9a077c644081f804214b60456040b4681214",[Pinned AxiECAMB]) and #out("https://github.com/cmbant/CAMB",[CAMB]) are called by #code("waves.py") and #code("standard.py").])

#bi([#out("https://github.com/CobayaSampler/bao_data/tree/bb0c1c9009dc76d1391300e169e8df38fd1096db",[BOSS 数据与协方差])　所用文件为 \ #raw("sdss_DR12Consensus_final.dat") 与 \ #raw("final_consensus_covtot_dM_Hz_fsig.txt")。],[#out("https://github.com/CobayaSampler/bao_data/tree/bb0c1c9009dc76d1391300e169e8df38fd1096db",[BOSS data and covariance])   We use \ #raw("sdss_DR12Consensus_final.dat") and \ #raw("final_consensus_covtot_dM_Hz_fsig.txt").])

#sec(78,Ref,"透镜重建与速度效应","Lensing reconstruction and streaming")
#src(14,"https://arxiv.org/pdf/1807.06210#page=9",[Planck Collaboration (2020). Planck 2018 results. VIII. Gravitational lensing.],"保守的多极范围与透镜似然。本文使用对原初谱做边缘化的版本。","Conservative multipole selection and lensing likelihood. We use the primary-spectrum marginalised version.")
#src(15,"https://github.com/CobayaSampler/planck_supp_data_and_covmats/tree/621f4c5db33b08f4d28527e3459a922476f49618/lensing/2018",[CobayaSampler. Planck PR3 likelihood support data, lensing/2018.],"9 个频段、协方差、窗口、响应修正和基准偏置。选择 consext8 与 CMBmarged 文件，具体前缀见 inputs.py。","Nine bands, covariance, windows, response and offset. Use the consext8 and CMBmarged files with the exact prefix in inputs.py.")
#src(16,"https://arxiv.org/pdf/astro-ph/0003365#page=1",[W. Hu, R. Barkana and A. Gruzinov (2000). Cold and Fuzzy Dark Matter.],"第 1 页的 Jeans 尺度分析说明了波色散的恢复力。手稿中的 W² 项保留同一非相对论极限。","The Jeans-scale analysis on p. 1 gives the restoring effect of wave dispersion. The W² term keeps the same nonrelativistic limit.")
#src(17,"https://arxiv.org/pdf/1005.2416#page=4",[D. Tseliakhovich and C. Hirata (2010). Relative velocity of dark matter and baryonic fluids and the formation of the first structures.],"式 (11) 讨论不同流体背景速度差导致的平移项。本稿借用随流导数的结构。该文没有求解我们的驻波。","Equation (11) shows advection by a relative bulk velocity. We use the convective derivative structure in a different system.")
#src(18,"https://arxiv.org/pdf/astro-ph/0601594#page=29",[A. Lewis and A. Challinor (2006). Weak gravitational lensing of the CMB.],"式 (3.14) 为 Limber 投影。§34 使用 CAMB 的 k² 加权 Weyl 变量，故波数幂次看起来不同。","Equation (3.14) gives the Limber projection. Section 34 uses CAMB’s k²-weighted Weyl variable, hence a different apparent power of wavenumber.")
#panel[#bi([窗口计算见 #code("observations.py")。带上复核开关时，另调 #out("https://github.com/CobayaSampler/cobaya/blob/master/cobaya/likelihoods/base_classes/cmblikes.py",[Cobaya 的 CMBlikes]) 复算七条谱。],[Window calculations are in #code("observations.py"). Verification calls #out("https://github.com/CobayaSampler/cobaya/blob/master/cobaya/likelihoods/base_classes/cmblikes.py",[Cobaya CMBlikes]) for seven spectra.])]

#sec(79,Ref,"粒子对照、坍缩和小尺度限制","Particle controls, collapse and short scales")
#src(19,"https://arxiv.org/pdf/1104.2935",[J. Lesgourgues and T. Tram (2011). The Cosmic Linear Anisotropy Solving System (CLASS) IV. Efficient implementation of non-cold relics.],"动量分布、多极层级与流体近似。§36 中质量参数只用于匹配速度，不能当作玻色场质量。","Momentum distribution, hierarchy and fluid approximation. In §36 proxy masses set velocities and cannot be read as scalar masses.")
#src(20,"https://arxiv.org/pdf/2007.12705#page=3",[K. K. Rogers and H. V. Peiris (2021). Strong bound on canonical ultra-light axion dark matter from the Lyman-alpha forest.],"第 3 页的贝叶斯下限依赖全标量模型与气体热史。§31 的功率条件没有重做这项分析。","The Bayesian limit on p. 3 depends on an all-scalar model and the gas history. The power cut in §31 does not replicate that analysis.")
#src(21,"https://arxiv.org/pdf/1304.6395#page=5",[L. Lombriser, B. Li, K. Koyama and G.-B. Zhao (2013). Modeling halo mass functions in chameleon f(R) gravity.],"仅用式 (32) 的普通引力极限核对球壳方程。§39 按实际背景膨胀保留阻尼，并采用二阶初值。","Only the ordinary-gravity limit in Eq. (32) is used as a shell check. Section 39 keeps the actual background damping and second-order initial data.")
#src(22,"https://arxiv.org/pdf/astro-ph/9908213#page=4",[C. O. Wright and T. G. Brainerd (2000). Gravitational lensing by NFW halos.],"式 (8)–(10)、(12) 的面密度、临界值与圆对称剪切。§41 直接投影补偿峰，不套用 NFW 轮廓。","Equations (8)–(10) and (12) for surface density, critical density and circular shear. We directly project the compensated peak without an NFW profile.")
#src(23,"https://arxiv.org/pdf/2009.01858",[A. J. Mead et al. (2021). HMcode-2020. Improved modelling of non-linear cosmological power spectra with baryonic feedback.],"§73 仅把冷基准的非线性修正当作敏感度测试。该方法没有为本文的轴向相干场做过标定。","Section 73 borrows a nonlinear correction from the cold reference for sensitivity. There is no calibration for the axial coherent field.")
#proof("程序入口为 particles.py、mixrelic.py、collapse.py 和 standard.py。CLASS 的冷基准独立计算，未与 CAMB 的功率分母交叉混用。","Entry points are particles.py, mixrelic.py, collapse.py and standard.py. CLASS uses its own cold power denominator.")

#sec(80,Ref,"区间计算与信息反推","Intervals and inference from information")
#src(24,"https://arxiv.org/pdf/1611.02831",[F. Johansson (2016). Arb. Efficient arbitrary-precision midpoint-radius interval arithmetic.],"实球、复球和多项式运算。§68–§71 的微分方程残差传播与尾界另行推导。","Real balls, complex balls and polynomial arithmetic. Residual propagation and tail estimates in §§68–71 are derived separately.")
#src(25,"https://arxiv.org/pdf/hep-ph/0506164",[G. Mangano et al. (2005). Relic neutrino decoupling including flavour oscillations.],"中微子加热与电子、正电子湮灭的物理背景。§47 只做平衡气体和瞬时退耦检验。","Kinetic treatment of neutrino heating during pair annihilation. Section 47 tests an equilibrium gas with instantaneous decoupling.")
#src(26,"https://arxiv.org/pdf/1103.4951#page=9",[Y. de Castro and F. Gamboa (2012). Exact reconstruction using Beurling minimal extrapolation.],"定理 2.1 与 §2.2.1 的非负插值。本文给出端点情形的直接证明，并用斜向读数处理联合分布。","Theorem 2.1 and §2.2.1 on nonnegative interpolation. The endpoint proof and oblique test for a joint law are given here directly.")
#src(27,"https://arxiv.org/pdf/astro-ph/9911102#page=2",[A. F. Heavens, R. Jimenez and O. Lahav (2000). Massive lossless data compression and multiple parameter estimation from galaxy spectra.],"固定噪声下的线性压缩。§60 只比较两个固定均值，直接由高斯密度比推得判别式。","Linear compression with fixed noise. Section 60 compares just two fixed means and uses their Gaussian density ratio.")
#src(28,"https://arxiv.org/pdf/astro-ph/0505329#page=4",[A. Shafieloo et al. (2006). Smoothing supernova data to reconstruct the expansion history of the Universe and its age.],"第 4 页的迭代重建。它需要平滑选择与初始猜测，提供了反推思想的天文学例子。","Page 4 illustrates iterative reconstruction with smoothing choices and a starting guess.")
#src(29,"https://arxiv.org/pdf/1509.03580#page=6",[S. L. Brunton, J. L. Proctor and J. N. Kutz (2016). Discovering governing equations from data. Sparse identification of nonlinear dynamical systems.],"候选函数库与稀疏性是假设。本文没有用它来拟合爱因斯坦方程。","Candidate functions and sparsity are assumptions. This note does not fit Einstein’s equations with this method.")
#src(30,"https://arxiv.org/pdf/1011.6451#page=8",[G. Chiribella, G. M. D’Ariano and P. Perinotti (2011). Informational derivation of quantum theory.],"第 III 节的五条操作公理和纯化公设。本文借用的是从测量能力出发的提问方式。","Section III sets out five axioms and purification. It motivates the operational question, without entering our proofs.")
#src(31,"https://arxiv.org/pdf/gr-qc/9504004#page=5",[T. Jacobson (1995). Thermodynamics of spacetime. The Einstein equation of state.],"第 5 页式 (4)、(5) 及下文说明光束聚焦和零向投影留下的度规项。§61 直接假定爱因斯坦方程，另给有限方向的逆公式。","Page 5, Eqs. (4)–(5) and the metric ambiguity after null contraction. Section 61 assumes Einstein’s equation and gives a finite-direction inverse.")
#panel[#bi([#out(repo,[打开全部代码与表格])　·　#j(1) 阅读路线　·　#j(35) 主算例　·　#j(49) 有限信息实验],[#out(repo,[Code and tables])   ·   #j(1) Reading guide   ·   #j(35) Main case   ·   #j(49) Inverse experiment])]
