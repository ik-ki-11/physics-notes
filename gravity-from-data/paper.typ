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
#let repo = "https://github.com/ik-ki-11/physics-notes/tree/main/gravity-from-data"
#let intro = "https://github.com/ik-ki-11/physics-notes/tree/main/geometry-matter"
#let title = bi("只凭有限观测，能反推出引力方程吗？","Can finite observations recover gravity?")
#set document(title:title,author:"OpenAI Codex",description:bi("从十三条宇宙距离、四个时钟到局部观察者的换算关系","Thirteen distances, four clocks and the consistency of local observers"),date:none)
#let labeltext(it,sz:9pt,c:soft,bold:false) = text(font:head,size:sz,fill:c,weight:if bold {"bold"}else{"regular"},it)
#let rule() = line(length:100%,stroke:.55pt+gray)
#let padzero(n) = if type(n)==str {n} else if n < 10 {"0"+str(n)}else{str(n)}
#set page(paper:"jis-b5",margin:(x:16.8mm,top:18.5mm,bottom:17.5mm),
  header:context {
    let p = counter(page).get().first()
    if p > 1 {
      set par(leading:0pt,spacing:0pt)
      labeltext(bi("从有限观测到引力方程","FINITE OBSERVATIONS AND GRAVITY"),sz:8.3pt,c:blue,bold:true)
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
#set text(font:body,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(14pt,13.45pt),fill:ink)
#set par(justify:true,leading:bi(1.07em,.96em),spacing:bi(1.33em,1.29em),first-line-indent:0pt)
#show math.equation: set text(font:"New Computer Modern Math",size:1.03em)
#show math.equation.where(block:true): set block(above:1.14em,below:1.14em)
#show heading.where(level:1): it => block(above:0pt,below:19pt,width:100%)[#labeltext(it.body,sz:bi(18.2pt,17.5pt),bold:true,c:blue)]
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
  #set text(size:11.65pt)
  #set par(leading:.52em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
    fill:(x,y)=>if y==0 {sky}else if calc.odd(y) {none}else{rgb("f5f8f9")},
    stroke:none,inset:(x:5.1pt,y:5.6pt),..cells)
]
#let proof(cn,en) = block(above:9pt,below:10pt)[#set par(leading:.62em)
  #text(size:.94em,fill:soft,bi(cn,en))]
#let I = bi("Ⅰ  三个时刻","I   THREE EPOCHS")
#let II = bi("Ⅱ  寻找膨胀规律","II   A LAW FOR EXPANSION")
#let III = bi("Ⅲ  读数相同的宇宙","III   INDISTINGUISHABLE HISTORIES")
#let IV = bi("Ⅳ  从曲率到引力","IV   FROM CURVATURE TO GRAVITY")
#let V = bi("Ⅴ  换一个方向检验","V   CHANGING DIRECTION")
#let VI = bi("Ⅵ  有限读数","VI   A FINITE TABLE")
#let App = bi("附录   推导与复算","APPENDICES   DERIVATIONS AND CHECKS")
#let Ref = bi("证据与文献","SOURCES")
#let small(body) = block(above:6pt,below:7pt)[#set text(size:.93em)
  #set par(leading:bi(.74em,.64em),spacing:.8em)
  #body]
#let mathhint(it) = block(above:5pt,below:4pt,inset:(x:7pt,y:5pt),width:100%,fill:sky)[#set text(size:.95em)
  #it]
#let j(n)=link(label("s"+str(n)),text(fill:teal)[§#str(n)])

#let price = "https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf"
#let code(name) = link("https://github.com/ik-ki-11/physics-notes/blob/main/gravity-from-data/"+name)[#text(font:sys.inputs.at("mono",default:"Menlo"),size:.80em,fill:teal,name)]
#let data(name) = code("data/"+name)
#let pin = "https://raw.githubusercontent.com/CobayaSampler/bao_data/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2/desi_gaussian_bao_ALL_GCcomb_"
#let src(n,url,entry,zhwhy,enwhy) = block(above:18pt,below:18pt)[
  #set par(leading:bi(.85em,.68em),spacing:.42em,justify:false)
  #set text(size:12.5pt)
  #grid(columns:(25pt,1fr),column-gutter:6pt,
    [#labeltext("["+str(n)+"]",sz:10.5pt,bold:true,c:teal)#label("r"+str(n))],
    [#out(url,entry) \ #text(size:11.7pt,fill:soft,bi(zhwhy,enwhy))])
]

#labeltext(bi("自学物理与天文    /    引力研究随笔    04","PHYSICS AND ASTRONOMY    /    GRAVITY NOTES    04"),sz:10pt,c:teal,bold:true)
#v(9pt)
#rule()
#v(10pt)
#labeltext(bi([只凭有限观测，\ 能反推出引力方程吗？],[Can finite observations \ recover gravity?]),sz:bi(26pt,27pt),bold:true,c:blue)
#v(8pt)
#labeltext(bi("十三条宇宙距离、四个时钟和一次方向检验","Thirteen distances, four clocks and a test with unequal directions"),sz:bi(12pt,12pt),c:teal)
#v(8pt)

#bi([如果只给你一把宇宙中的标准尺，却不给你引力课本，你能从宇宙的读数里认出哪条方程？我们先把爱因斯坦方程留在书架上。],[Suppose you have a ruler and a table of cosmic distances. How much of the equation that governs expansion can you reconstruct before opening a textbook on gravity?])
#chart("twins",w:98%)
#caption(bi([两条曲线对现有十三项距离给出完全一样的预测。在已经测过的红移 0.706，一条正在加速，另一条却在减速。构造见 #j(21)。],[Two histories agree on all thirteen distance predictions. At a measured redshift of 0.706 one speeds up and the other slows down. The construction begins in #j(21).]))

#bi([在给定的误差模型下，距离读数支持宇宙曾经加速。在一个受限制的模型族里，四个精确时钟还能选出一条演化方程。要进一步得到四维引力方程，我们需要对所有局部观察者能读到什么作出强假设。每向前走一步，都要问一句，这一步用了哪条新信息？],[The readings constrain the sign of acceleration over an interval. Four perfect clocks can select an evolution law in a restricted family. A four-dimensional field equation requires a strong assumption about what every local observer can measure. At each step we identify the extra information that makes the inference possible.])
#v(1fr)
#rule()
#v(7pt)
#labeltext(bi("博客作者提出问题与灵感    ·    OpenAI Codex 研究与写作    ·    未经同行评议","Question by the blog author    ·    Research and writing by OpenAI Codex    ·    Not peer reviewed"),sz:8.1pt,c:soft)

#sec(1,I,"先从哪一页读起？","Where to begin")

#bi([有些物理问题可以倒着问。先看两种说法能否让仪器报出不同的数，再问哪种说法比较好。这个次序在引力问题上格外有用。把能量叫作空间密度，很容易把打算检验的方程预先藏进定义里。],[A useful way to work backwards is to ask whether the instrument can even tell two proposed explanations apart. This matters for gravity. Defining energy as a density of space can quietly assume the equation we wanted to test.])

#sub("三条阅读路线","Three routes through this note")

#bi([*想先看天空。* 从 #j(2) 读到 #j(7)。取出宇宙尺在三个时刻的读数，比较尺度因子的增长速度。#j(8) 和 #j(9) 解释为何换一种统计检验会给出不同的证据强度。],[*For the sky,* read #j(2)–#j(7). Use a cosmic ruler at three epochs to compare rates of change of the scale factor. Sections #j(8)–#j(9) explain why different statistical tests report different strengths of evidence.])

#bi([*想亲手找方程。* #j(10)–#j(20) 从差值的比出发。可以遮住 #j(14) 的最后一个数，试着预测它。#j(21)–#j(27) 再问两条不一样的规律如何骗过完全相同的测量。],[*To infer an equation,* follow the ratios of differences in #j(10)–#j(20). Cover the last reading in #j(14) and try to predict it. Then try to tell two distinct laws apart using the same measurements in #j(21)–#j(27).])

#bi([*想直接看引力。* #j(28) 从黎曼曲率开始。#j(30)–#j(34) 是条件推导的核心。#j(35)–#j(41) 用反例和有限次代数检验拆开这些条件。#j(42)–#j(46) 只给二十个空格，试着让观察者自己填出引力规律。],[*For gravity,* start with Riemann curvature in #j(28). Sections #j(30)–#j(34) give the conditional derivation. Sections #j(35)–#j(41) probe the assumptions with counterexamples and finite algebraic tests. In #j(42)–#j(46) let observers fill a blank twenty-cell table.])
#panel[#bi([本文可单独阅读。#out(intro,[上一篇]) 从选定的引力模型预言结构增长和透镜。这一篇只把公开的距离摘要带到起点。探测器、几何和物质模型的责任分开记账。],[This note stands on its own. The #out(intro,[previous study]) predicted growth and lensing with a specified gravity model. Here the observational input is a public distance summary. We keep the roles of the instrument, geometry and matter separate.])]

#sub("把问题摆在桌上","A question to keep open")

#bi([读到每一个“唯一”时，先试着删掉一条前提。如果仍然唯一，原来的前提可以省下。如果答案变了，那条前提就携带了信息。],[Whenever a claim says “unique”, remove one assumption. If uniqueness survives, the assumption may be dispensable. If the answer changes, the assumption carried information.])
#proof([博客作者提出问题与灵感。OpenAI Codex 完成检索、原文核对、推导、编程、计算、制图和中英文写作。本文是研究随笔，未经同行评议，不主张优先权。欢迎讨论与纠错。],[The blog author proposed the question and inspiration. OpenAI Codex conducted the literature search, source checks, derivations, programming, calculations, figures and writing in both languages. This research note has not been peer reviewed. No priority is claimed. Discussion and corrections are welcome.])

#sec(2,I,"读出速度，先不用引力方程","A speed without a field equation")

#bi([设宇宙在大尺度上均匀、各向同性。用随物质一起运动的时钟计时，今天的尺度因子为 $a_0=1$。只研究正在膨胀的一段。点表示对宇宙时求导，$c$ 是光速。],[Assume large-scale homogeneity and isotropy. Comoving clocks measure cosmic time. Set today's scale factor to $a_0=1$ and restrict attention to an expanding interval. Dots denote cosmic-time derivatives and $c$ is the speed of light.])
$ x=ln(1+z)=-ln a, quad H=dot(a)/a>0, quad dot(x)=-H. $

#bi([重子声学振荡（BAO）在星系分布里留下一把共动标准尺。把尺长 $r_d$ 当成未知常数。我们用它比较不同红移 $z$ 的径向和横向距离。#refc(1)],[Baryon acoustic oscillations (BAO) leave a comoving ruler in the distribution of matter. Treat its length $r_d$ as an unknown constant. We compare radial and transverse distances in units of this ruler.#refc(1)])
$ u(z)=D_H/r_d=c/(r_d H), quad d(z)=D_M/r_d, quad g(x)=e^x u(z)=c/(r_d dot(a)). $
#panel[#bi([*把最后一个等号记住。* $g$ 越大，尺度因子长得越慢。这里比较的是 $dot(a)$。即使 $H$ 随宇宙时下降，$dot(a)$ 仍然可以上升。],[*Keep the last equality in mind.* A larger $g$ means slower growth of the scale factor. We are comparing $dot(a)$. Even while $H$ falls with cosmic time, $dot(a)$ can rise.])]

#bi([减速参数 $q$ 告诉我们这个速度在增大还是减小。令撇号表示对式中所写自变量求导。],[The deceleration parameter $q$ records the change of this speed. Primes refer to the argument displayed.])
$ q=- (a dot.double(a))/dot(a)^2 = -1 -frac((1+z)u'(z),u(z)) = - (dif ln g)/(dif x). $

#bi([加速对应 $q<0$。沿着表格向更大的红移走，时间反而越早。上式只用了几何红移和时钟定义，还没有说明是什么在推动膨胀。],[Acceleration means $q<0$. Increasing redshift takes us towards earlier times. We used metric redshift and clock definitions alone. What drives the expansion remains open.])

#sub("一个不需要尺长的例子","A ratio that needs no calibration")

#bi([假如两个时刻的 $g$ 分别为 30 和 33，后一个时刻的增长速度就是前者的 $30/33$。换一把两倍长的尺，两项读数同时减半，答案不动。$u$ 的比值也能消掉尺长，它比较的是 $H$ 的倒数。],[Suppose $g$ equals 30 at one epoch and 33 at another. The second expansion speed is $30/33$ of the first. Doubling the ruler halves both readings and leaves the answer unchanged. Ratios of $u$ also cancel the calibration, but compare inverse Hubble rates.])

#sec(3,I,"望远镜留下的十三个数","The thirteen reported distances")

#bi([在弗里德曼–勒梅特–罗伯逊–沃尔克（FLRW）几何里，径向光线给出共动路程 $chi$。空间曲率再把它变成横向距离。这里长度都除以 $r_d$。#refc(4)],[In a Friedmann–Lemaître–Robertson–Walker (FLRW) geometry, radial light propagation gives the comoving path $chi$. Spatial curvature converts it to the transverse distance. Lengths here are in units of $r_d$.#refc(4)])
$ chi(z)=integral_0^z u(y) dif y=integral_0^x g(s) dif s, quad d=S(chi), quad v=D_V/r_d=(z d^2 u)^(1/3). $

#bi([平直空间 $S(chi)=chi$。正曲率空间用 $R sin(chi/R)$，负曲率用 $R sinh(chi/R)$，$R$ 为今天的曲率半径除以尺长。$v$ 是体积距离比。],[Use $S(chi)=chi$ for flat space, $R sin(chi/R)$ for positive curvature and $R sinh(chi/R)$ for negative curvature. Here $R$ is today's curvature radius in ruler units. The volume distance ratio is $v$.])
#tbl((1fr,1.55fr,1.55fr,1.4fr),[$z$],[$d$],[$u$],[$v$],
[0.295],[—],[—],[7.942 ± 0.076],
[0.510],[13.588 ± 0.168],[21.863 ± 0.429],[—],
[0.706],[17.351 ± 0.180],[19.455 ± 0.334],[—],
[0.934],[21.576 ± 0.162],[17.641 ± 0.201],[—],
[1.321],[27.601 ± 0.325],[14.176 ± 0.225],[—],
[1.484],[30.512 ± 0.764],[12.817 ± 0.518],[—],
[2.330],[38.989 ± 0.532],[8.632 ± 0.101],[—])
#caption(bi([DESI DR2 公开高斯距离摘要的均值和边缘标准差。计算保留完整的同箱协方差。最后一箱在文件里先列径向量，程序按名称配对。#refc(2)#refc(3)],[DESI DR2 Gaussian distance summary. Entries show means and marginal standard deviations. We keep the full within-bin covariance and match observables by name because the final pair is stored in reverse order.#refc(2)#refc(3)]))

#bi([这些数经历了参考宇宙学、星系分布重建和模板拟合。这里把每一箱当成有效红移处的一次读数。后面说“完全相同”时，比较的是这个压缩后的观测模型。#refc(1)],[A fiducial cosmology, reconstruction and template fitting enter these numbers. We evaluate each bin at its effective redshift. Exact agreement below refers to this compressed observation model.#refc(1)])
#panel[#bi([*复算提示。* 同箱的径向和横向误差相关。在 $z=0.934$，发布文件给出的 $u$ 的标准差为 0.201，论文表 4 给出 0.193。主计算使用前者。用表 4 的均值、标准差与相关系数重算的结果见 #j(7)。],[*Input check.* Radial and transverse errors in a bin are correlated. At $z=0.934$ the file gives a standard deviation of 0.201 for $u$, compared with 0.193 in Table 4. The file is primary. Section #j(7) repeats the calculation with the printed means, deviations and correlations.])]

#sec(4,I,"三个时刻，一次先慢后快","Slower, then faster")

#bi([先看最早的两个时刻。$z=2.33$ 的径向读数乘上 3.33，得到 $g=28.74$。到 $z=0.934$，同样的换算得到 34.12。钟表往前走，$g$ 增大，膨胀速度下降。],[Start with the two earliest epochs in the comparison. At $z=2.33$ multiply the radial reading by 3.33 to get $g=28.74$. By $z=0.934$ it has reached 34.12. As cosmic time advances, $g$ rises and expansion slows.])

#bi([最后一把尺比较特别。最近的星系箱只有体积距离。给它一个下标 B，令 $t=ln(1+z_B)$。把这个读数换成与 $g$ 可比较的量。],[The most recent galaxy bin, labelled B, gives only a volume distance. Put $t=ln(1+z_B)$. Convert this reading into a quantity comparable with $g$.])
$ V=((1+z_B)/(z_B t^2))^(1/3) v_B
  = ((d_B/t)^2 g(t))^(1/3) = 32.04 plus.minus 0.31. $
#chart("clock")
#caption(bi([左图误差棒为一个边缘标准差，横带是最近那把尺的误差。右图用 #j(5)–#j(7) 的同时下界。右图的参照时刻固定在红移 0.934。],[Left, marginal standard errors with a band for the nearest measurement. Right, simultaneous lower limits from #j(5)–#j(7), relative to the epoch at redshift 0.934.]))

#bi([平直空间里 $d_B/t$ 是从今天到 B 的 $g$ 的平均值。它与端点值 $g(t)$ 都不会小于区间最小值。于是这段时间内至少有一次 $g$ 不大于 $V$。这解释了为什么一个体积读数能证明后来又快了。#refc(5)#refc(6)],[In flat space $d_B/t$ averages $g$ between today and B. Both the average and the endpoint $g(t)$ are at least the interval minimum. At some time in this recent interval, $g$ must therefore be at most $V$. This is how a volume measurement can reveal a later gain in speed.#refc(5)#refc(6)])

#sec(5,I,"用最远的一把尺限制空间弯曲","The farthest ruler constrains curvature")

#bi([*几何引理。* 记 $h=min_(0 lt.eq x lt.eq t) g(x)$，最远横向距离为 $D=d(2.33)$。假设膨胀史连续，$r=t V slash D < 1$。若空间正曲率，要求最远光源之前的径向光线还没绕到第一个对跖点，$chi_"last"<pi R$。则任意曲率符号下都有],[*Geometric lemma.* Define $h=min_(0 lt.eq x lt.eq t) g(x)$ and let $D=d(2.33)$ be the farthest transverse distance. Assume continuous expansion with $r=t V slash D < 1$. In positively curved space require $chi_"last"<pi R$, before the first antipode. For any curvature sign,])
$ h lt.eq V ((arcsin r)/r)^(2/3). $

#bi([*证明。* 平直或负曲率时 $d_B gt.eq chi_B gt.eq t h$，已经有 $V gt.eq h$。正曲率时只需处理 $h gt.eq V$ 的情形。由 $V$ 的定义，],[*Proof.* For flat or open space $d_B gt.eq chi_B gt.eq t h$, so $V gt.eq h$. With positive curvature it suffices to consider $h gt.eq V$. By definition,])
$ d_B=t V sqrt(frac(V,g(t))) lt.eq t V < D lt.eq R. $

#bi([设 $phi=chi_B/R$。因为在第一个对跖点以前，更远的光源还有更大的横向距离，B 只能落在正弦曲线的上升段。于是],[Write $phi=chi_B/R$. Before the first antipode, a more distant source with a larger transverse distance puts B on the rising branch of the sine. Hence])
$ 0<phi<pi/2, quad sin phi=d_B/R lt.eq r, quad
 d_B/t gt.eq h (sin phi)/phi. $

#bi([把最后一项代回 $V$，用 $sin phi slash phi$ 在此区间递减，即得所需的界。我们没有为哈勃常数、尺长或曲率密度指定数值。],[Insert the last bound into $V$ and use the decrease of $sin phi slash phi$ on this interval. No numerical Hubble constant, ruler length or curvature density was required.])

#bi([这里的修正有多大？当 $r$ 很小时，$arcsin r=r+r^3 slash 6+O(r^5)$，所以对数惩罚从 $r^2 slash 9$ 开始。它和曲率密度的外部先验无关。],[How large is the correction? At small $r$, $arcsin r=r+r^3 slash 6+O(r^5)$. The logarithmic penalty therefore begins at $r^2 slash 9$. It is independent of any external prior on the curvature density.])
#panel[#bi([这一步用到了远方天体的横向读数。只要其下界够大，正曲率就不能把最近那把尺缩短到足以伪造全部信号。],[The distant transverse reading matters. If its lower bound is large enough, positive curvature cannot shorten the nearby ruler enough to mimic the entire signal.])]

#sec(6,I,"从带误差的数到同时下界","From noisy readings to simultaneous limits")

#bi([把公布的读数向量记为 $Y$，未知的真均值为 $mu$。本节假设 $Y tilde.op cal(N)(mu,C)$，给定协方差 $C$。先用一个无需近似展开的比值方法。],[Write $Y$ for the reported vector and $mu$ for its unknown mean. Use the summary model $Y tilde.op cal(N)(mu,C)$ with known covariance $C$. A ratio can be bounded without linearizing it.])

#bi([令 $A=a^top Y$、$B=b^top Y$，其期望均为正。对于真比值 $r_0=bb(E) A slash bb(E) B$，差 $A-r_0 B$ 具有零均值。反解下面的标准正态检验即可。],[Take $A=a^top Y$ and $B=b^top Y$ with positive expectations. At the true ratio $r_0=bb(E) A slash bb(E) B$, the contrast $A-r_0 B$ has zero mean. Invert the standard normal test])
$ Z(r)=(A-r B)/sqrt((a-r b)^top C(a-r b)), quad Z(r_"lo")=c_*. $

#bi([这里每一对取自不同箱，协方差为零，实测 $A,B>0$。因此 $Z$ 在正半轴严格下降。只要 $Z(r_0) lt.eq c_*$，解出的 $r_"lo"$ 就不超过真值。一般情形应保留整个未拒绝集合。],[Each pair here uses independent bins and observed $A,B>0$, so $Z$ decreases strictly for positive ratios. If $Z(r_0) lt.eq c_*$, the solution $r_"lo"$ cannot exceed the truth. In general keep the full set of unrejected ratios.])

#sub("为什么是 23 次？","Why 23 comparisons?")

#bi([六个 $g_i/V$，按红移从小到大排列的十五个 $g_i/g_j$，再加 $V$ 的上界和 $D$ 的下界。让每个单侧界的漏失概率为 $0.05/23$。用并集上界，不用假定各次检验互相独立。],[Take six $g_i/V$ ratios and fifteen $g_i/g_j$ ratios ordered by increasing redshift, plus an upper bound on $V$ and a lower one on $D$. Assign a one-sided error probability of $0.05/23$ to each. The union bound needs no independence between tests.])
$ c_*=Phi^(-1)(1-0.05/23)=2.85176. $
#proof([校正覆盖这 23 项指定比较。它没有为所有可能的模型、分箱方式和分析选择提供同时保证。#code("order.py") 与 #code("sensitivity.py") 保留各步。],[The guarantee covers the stated 23 comparisons. It does not extend to every conceivable model, binning or analysis choice. See #code("order.py") and #code("sensitivity.py").])
#panel[#bi([*用一对数核算。* 取 $A=g(0.934)$、$B=V$，这里用红移标记 $g$。均值为 34.119 和 32.044，标准差为 0.389 和 0.307。将 $r=1.02032$ 代入上式，分子约 1.424，分母约 0.499。],[*Check one pair.* Use $A=g(0.934)$, labelling $g$ by redshift, and $B=V$. Observed values are 34.119 and 32.044 with standard deviations 0.389 and 0.307. At $r=1.02032$ the numerator is about 1.424 and the denominator about 0.499.])]

#sec(7,I,"至少快了多少？","How much faster?")

#bi([把 $z_i=0.934$ 作为参照。所有比值下界和距离界在同一个至少有 95% 覆盖率的事件上同时成立。取 #j(5) 引理中最不利的曲率修正。],[Use $z_i=0.934$ as the reference. All ratio and distance bounds hold on a single event of at least 95% coverage. Take the least favourable curvature correction in #j(5).])
$ V lt.eq 32.9193, quad D gt.eq 37.4727, quad r lt.eq 0.22710, $
$ g_i/V gt.eq 1.02031, quad (2/3) ln ((arcsin r)/r) lt.eq 0.00585. $

#bi([在最近区间取到 $h$ 的时刻记作 $x_h$。用未取整的数算得两个速度比的下界。],[Let $x_h$ be the recent epoch where $g=h$. Using unrounded inputs gives the following lower limits on two speed ratios.])
$ (dot(a)(x_h))/(dot(a)(x_i))=g_i/h gt.eq e^(0.01427) approx 1.0144, $
$ (dot(a)(2.33))/(dot(a)(0.934))=g_i/g_"last" gt.eq 1.13299. $

#bi([第二行用红移标时。若 $q$ 连续，因 $dif ln g slash dif x=-q$，在低、高两个红移区间各有一个时刻满足],[The second line labels times by redshift. Since $dif ln g slash dif x=-q$, continuity gives at least one time in each interval with])
$ min_(0 lt.eq z lt.eq 0.934) q lt.eq -0.0216, quad
 max_(0.934 lt.eq z lt.eq 2.33) q gt.eq 0.2297. $
#panel[#bi([这只是存在性。速度达到近期最大值的时刻未必就是加速度为负或为正的时刻。不能据此断言今天仍在加速，也不能读出唯一的转折红移。],[These are existence statements. The recent speed maximum need not occur at an instant of positive or negative acceleration. Neither today's sign nor a unique transition redshift follows.])]
#proof([把输入换为论文表 4 的舍入数，低红移速度增幅的对数下界从 0.01427 变成 0.01548。两个版本共享观测。#data("robustness.csv")],[With rounded Table 4 inputs the log lower bound on the recent speed gain changes from 0.01427 to 0.01548. The two versions use the same sky. #data("robustness.csv")])

#bi([要核对第一个极值界，把 $ln(g_i/h)$ 写成 $-integral_(x_h)^(x_i) q dif x$。区间长度至多为 $ln(1.934)$。另一个积分区间的长度恰好是 $ln(3.33/1.934)$。],[For the first extremum write $ln(g_i/h)=-integral_(x_h)^(x_i) q dif x$. The interval length is at most $ln(1.934)$. The other interval has length exactly $ln(3.33/1.934)$.])

#sec(8,I,"如果从来没有加速过","A universe that never sped up")

#bi([另一种问法把整张表放在一起。为便于使用距离的线性组合，本节与下一节取平直空间。按红移从小到大，把六对横向和径向读数记成 $d_i,g_i$，设 $x_0=d_0=0$。],[A second question uses the whole table. To work with linear combinations of distances, take flat space in this section and the next. Order the six transverse and radial pairs as $d_i,g_i$ in increasing redshift. Set $x_0=d_0=0$.])
$ m_i=(d_i-d_(i-1))/(x_i-x_(i-1)) . $

#bi([若从没有加速过，$q gt.eq 0$，则 $g$ 随 $x$ 不增。两点间的均值一定夹在两端之间。即使不知道今天的 $g$，仍有],[If expansion never accelerated, $q gt.eq 0$ and $g$ is nonincreasing in $x$. Every interval average lies between its endpoints. Even without today's $g$,])
$ m_1 gt.eq g_1 gt.eq m_2 gt.eq g_2 gt.eq dots.c gt.eq m_6 gt.eq g_6. $

#bi([对于正的序列，这也是十二个真均值在取极限意义下可实现的条件。每段从左端值跳到右端值，调整跳点就能匹配平均值。把跳跃换成越来越短的光滑过渡即可。第一段的左端值可以自由选。],[For positive sequences this also characterizes the closure of realizable twelve-entry means. In each interval switch once from the left value to the right and move the switch to match the average. Approximate each jump by a smooth monotone transition. The first left value is free.])

#sub("把最近的体积读数放回来","Reinserting the nearest volume measurement")

#bi([令 $w=(d_1-(x_1-t)g_1)/t$。第二小段 $[t,x_1]$ 的积分至少是 $(x_1-t)g_1$。又因为 $d_B/t gt.eq g(t)$，所以],[Set $w=(d_1-(x_1-t)g_1)/t$. The integral on $[t,x_1]$ is at least $(x_1-t)g_1$. Since $d_B/t gt.eq g(t)$,])
$ w gt.eq d_B/t gt.eq V gt.eq g(t) gt.eq g_1. $

#bi([把 $m_1$ 换成 $w,V$ 就有十三项必要条件。只检验这些线性不等式，允许原模型之外的均值也通过。若假定从未减速，上述不等式全部反向。],[Replace $m_1$ by $w,V$ to get thirteen ordered entries. These linear conditions are necessary and may admit additional means. Under no deceleration all inequalities reverse.])

#sec(9,I,"为什么两种检验的结果不同？","Why two tests give different results")

#bi([把上页的不等式写成 $A Y$ 按顺序排列。得到的集合 $cal(K)$ 是闭凸锥，保留所有常数序列。误差矩阵变成 $Sigma=A C A^top$。用协方差加权，找最接近观测的有序序列。],[The previous inequalities order the entries of $A Y$. The allowed set $cal(K)$ is a closed convex cone containing all constant sequences. With $Sigma=A C A^top$, find the nearest ordered sequence in covariance-weighted distance.])
$ T_"ord"= min_(m in cal(K)) (A Y-m)^top Sigma^(-1)(A Y-m). $

#bi([*最不利的均值。* 若真序列为 $m$，把同一份噪声投影到锥上，再加回 $m$，结果仍在锥里。因此真均值只会减小到锥的距离。常数序列使这个界恰好取到。常速膨胀给出的正是常数序列。],[*Least favourable mean.* Project the noise alone onto the cone, then add the allowed mean $m$. The result is still in the cone, so the distance for the shifted noise cannot be larger. A constant shift attains equality. Coasting gives a constant sequence.])
#tbl((1.7fr,1fr,1.25fr,1.42fr),[ #bi("原假设","Null") ],[ #bi("读数","Data") ],[$T_"ord"$],[$p$],
[#bi("从未加速","No acceleration")],[12],[11.47],[0.3095],
[#bi("从未加速","No acceleration")],[13],[20.01],[0.0394],
[#bi("从未减速","No deceleration")],[13],[187.09],[$lt.eq 1.50 times 10^(-33)$])
#caption(bi([前两行分别用十万份高斯噪声校准，模拟误差的 95% 二项区间分别为 0.3066–0.3124、0.0382–0.0406。最后一行仅拟合常数所得残差服从 $chi^2_(12)$，给出尾概率上界。#data("order.csv")],[First two rows, 100,000 Gaussian draws each. Binomial 95% Monte Carlo intervals are 0.3066–0.3124 and 0.0382–0.0406. The last bound uses the residual from fitting a constant alone, distributed as $chi^2_(12)$ under coasting. #data("order.csv")]))

#bi([顺序检验要防备每个位置的违规。前面的比值检验专门寻找速度先降后升。两者对同一信号的灵敏度不同。去掉 B 后，顺序检验不能排除从未加速。],[The order test must be sensitive to violations at many locations. The earlier ratios target a fall and rise in speed. Their sensitivities differ. Without bin B the order test fails to reject no acceleration.])
#panel[#bi([*对照。* 若只检验平直宇宙中前述 21 个比值，$z=0.934$ 的 $g-V$ 给出单侧 $Z=4.188$，乘 21 后的概率上界为 0.000296。第 #j(5) 节允许曲率，反解 23 个界给出 0.00179 的上界。不要把这些相关的概率相乘。],[*For comparison,* in flat space the $g-V$ contrast at 0.934 gives a one-sided $Z=4.188$. Multiplying the tail by 21 bounds the probability by 0.000296. Inverting the 23 curvature-safe bounds gives an upper bound of 0.00179. Do not multiply these correlated probabilities.])]

#sec(10,II,"先规定哪些比较有意义","Which comparisons should be invariant?")

#bi([前面只有不等式。为了反推一条等式，试着寻找一个连续、严格递增的钟表刻度 $W(H)$。拿任意三个互异的膨胀率，比较中间读数在整段里占多少。],[So far we have inequalities. To recover an equation, look for a continuous, strictly increasing clock scale $W(H)$. Compare the position of one reading between two others.])
$ R_W(A,B,C)=(W(B)-W(A))/(W(C)-W(A)). $

#bi([*第一条假设。* 把三个正数同时乘以任意 $k>0$，这个比例不变。这里固定同一个刻度函数，不能让它带着一个随单位一起改变的物理转折尺度。这个限制比量纲一致强得多。],[*First assumption.* Multiply all three positive numbers by any $k>0$ and keep the ratio fixed. We hold the same numerical function throughout. It cannot carry a physical crossover scale that changes with the units. This is stronger than dimensional consistency.])

#bi([固定两枚锚点，解出第三项。必有 $W(k H)=a(k) W(H)+b(k)$，其中 $a>0$。两次缩放可以合成一次，所以 $a(k l)=a(k)a(l)$。连续性给出 $a(k)=k^p$。],[Fix two anchor points and solve for the third. Then $W(k H)=a(k)W(H)+b(k)$ with $a>0$. Two scalings compose, hence $a(k l)=a(k)a(l)$. Continuity gives $a(k)=k^p$.])

#bi([调整刻度零点使 $W(1)=0$。交换 $k,H$ 可得 $(k^p-1) W(H)=(H^p-1)W(k)$。若 $p=0$，则 $W(k H)=W(k)+W(H)$。选好刻度单位，就只剩],[Shift the origin so $W(1)=0$. Exchange $k,H$ to get $(k^p-1) W(H)=(H^p-1)W(k)$. When $p=0$, $W(k H)=W(k)+W(H)$. Normalizing the scale leaves])
$ W_p(H)= E_p(ln H), quad E_a(y)=cases((e^(a y)-1)/a & a != 0, y & a=0). $
#proof([这里 $H$ 表示选定单位下的正数。幂和对数的刻度分类是经典结果。可对照 Pasteczka 的准算术平均研究。#refc(7)],[Here $H$ is a positive numerical value in fixed units. Power and logarithmic scales are classical. Compare Pasteczka on quasi-arithmetic means.#refc(7)])

#sec(11,II,"由差值的比得到一条动力学方程","From ratios to an evolution equation")

#bi([*第二条假设。* 沿一条膨胀史，设 $y(x)=W_p(H(x)/H_0)$ 连续且严格递增。把三个 $x$ 同时平移，只要移前移后都在区间内，三个 $y$ 的差值比不变。],[*Second assumption.* Along one history let $y(x)=W_p(H(x)/H_0)$ be continuous and strictly increasing. Translating three $x$ values together preserves the ratio of differences of their $y$ values whenever the points remain in range.])

#bi([固定两点又得到 $y(x+h)=A(h)y(x)+B(h)$。小平移的合成给 $A(h)=e^(n h)$。令 $y(0)=0$，交换小量 $h$ 与 $x$，再把小步拼起来，得到 $y(x)=b E_n(x)$。$n=0$ 时取线性极限。],[Two anchors again give $y(x+h)=A(h)y(x)+B(h)$. Composition for small shifts gives $A(h)=e^(n h)$. Take $y(0)=0$, exchange small $h$ and $x$, then concatenate steps to get $y(x)=b E_n(x)$. For $n=0$ take the linear limit.])
$ ell(x)=ln(H/H_0)=cases(frac(ln(1+p b E_n(x)),p) & p != 0,b E_n(x) & p=0). $

#bi([要求 $b>0$ 且对数的自变量为正。对方程求导，记 $s=dif ell slash dif x$，即可写成初值问题。],[Require $b>0$ and a positive logarithm argument. Differentiation with $s=dif ell slash dif x$ gives an initial-value problem.])
#panel[$ s(0)=b, quad s'=n s-p s^2, quad dot(H)=-s H^2, quad q=s-1. $]

#bi([两个初值 $H_0,b$ 和两个待找的数 $p,n$ 决定一条历史。若 $p,n$ 都非零，可写成 $H^p=A+B(1+z)^n$。这里没有指定平方，也没有规定物质如何稀释。],[Two initial values $H_0,b$ and two unknown numbers $p,n$ specify a history. For nonzero exponents this reads $H^p=A+B(1+z)^n$. No square power or dilution law has been fixed.])
#proof([第二条假设排除了许多可能性。若三个相邻区间的物理过程不同，平移后比例可能改变。选择一个单独的刻度就已经限制了答案。],[The second assumption excludes many histories. Different processes in neighbouring intervals can break translation invariance. Choosing a single scale already restricts the answer.])

#sub("检验一种退化","Check a degeneracy")

#bi([若 $n=p b$，则 $s=b$ 恒定，$H=H_0 e^(b x)$。无穷多组指数落在同一条直线上。即使有无穷多次完美的观测，也区分不出这些写法。],[If $n=p b$, then $s=b$ throughout and $H=H_0 e^(b x)$. Infinitely many exponent pairs trace precisely the same line in log coordinates. Even perfect continuous observations cannot separate these parameterizations.])

#sec(12,II,"四个完美时钟能认出什么？","What four perfect clocks can identify")

#bi([取四个时刻 $x_0<x_1<x_2<x_3$，相邻间隔任意。四个 $H_i$ 为正且严格递增。只要求方程在这四点之间有效。记 $l_i=ln(H_i/H_0)$，这里 $H_0$ 是第一枚钟。算出三条割线的斜率。],[Choose arbitrary $x_0<x_1<x_2<x_3$ and strictly increasing positive readings $H_i$. Require the law only between the four nodes. Write $l_i=ln(H_i/H_0)$ with $H_0$ the first clock here. Compute three secant slopes.])
$ r_i=(l_(i+1)-l_i)/(x_(i+1)-x_i), quad i=0,1,2. $
#panel[#bi([*四点判据。* 在 #j(11) 的方程族内，三条斜率严格递增或严格递减，当且仅当有唯一一对实数 $p,n$ 可以通过四点。三条都相等时有无穷多组指数。其余情形无解。],[*Four-point criterion.* In the family of #j(11) there is a unique real pair $p,n$ through the four points exactly when the slopes are strictly increasing or strictly decreasing. Equal slopes give infinitely many pairs. All other configurations have no solution.])]

#bi([*必要性。* $s'=s(n-p s)$ 的正解要么是常数，要么严格单调。它不会穿过平衡点。相邻区间内的平均斜率必然继承这种次序。],[*Necessity.* A positive solution of $s'=s(n-p s)$ is constant or strictly monotone. It cannot cross an equilibrium. Averages over successive intervals inherit that ordering.])

#bi([*唯一性。* 若两条对数曲线在四点相交，罗尔定理要求两条斜率曲线至少相交三次。令 $y=1/s$，则],[*Uniqueness.* If two log histories agree four times, Rolle's theorem makes their slopes agree at least three times. For $y=1/s$ we have])
$ y'=p-n y, quad y'(x)=y'(x_0)e^(-n(x-x_0)). $

#bi([两条 $y$ 之差的导数是两支指数函数之差，除非恒为零，至多有一个零点。再用一次罗尔定理就迫使 $y$ 完全相同。非常数的 $y$ 又唯一确定直线 $y'=p-n y$ 的截距与斜率。],[The derivative of the difference of two $y$ curves is a difference of two exponentials. Unless identically zero it has at most one zero. A second application of Rolle forces identical $y$. A nonconstant $y$ determines both intercept and slope of the line $y'=p-n y$.])

#sec(13,II,"把存在性证明变成求根程序","An existence proof that doubles as a solver")

#bi([对任意递增的四元组 $v$，把每段的正增量写成积分。下面的定义在 $k=0$ 仍然成立。],[For an increasing quartet $v$, express each positive increment as an integral. The definition includes $k=0$.])
$ I_i(k,v)=integral_(v_i)^(v_(i+1)) e^(k t) dif t,
 quad R_i(k,v)=ln (frac(I_(i+1)(k,v),I_i(k,v))). $

#bi([令 $t_i=x_i-x_0$。要求三个 $I_i(p,l)$ 同比于 $I_i(n,t)$。固定 $p$，先解 $R_0(n,t)=R_0(p,l)$。左端对 $n$ 的导数是右段与左段的两个加权平均位置之差，严格为正。两端的极限分别为正负无穷。故有唯一连续的 $n(p)$。],[Set $t_i=x_i-x_0$. We want the three $I_i(p,l)$ proportional to $I_i(n,t)$. For fixed $p$, solve $R_0(n,t)=R_0(p,l)$. The derivative on the left is the weighted mean position in the right interval minus that in the left. It is positive and the function ranges over the real line. Thus $n(p)$ exists, is unique and is continuous.])
$ J(p)=R_1(p,l)-R_1(n(p),t). $

#bi([正无穷处由各段右端控制，负无穷处由左端控制。例如 $p$ 趋于正无穷时，$R_0(p,l) slash p$ 趋于 $l_2-l_1$，故 $n(p) slash p$ 趋于 $r_1$。负无穷时则趋于 $r_0$。写 $Delta t_i=t_(i+1)-t_i$，分别得到],[Right endpoints dominate at positive infinity, left endpoints at negative infinity. For example, as $p$ increases without bound, $R_0(p,l) slash p$ tends to $l_2-l_1$, so $n(p) slash p$ tends to $r_1$. At the negative end it tends to $r_0$. With $Delta t_i=t_(i+1)-t_i$,])
$ lim_(p->+infinity) frac(J(p),p)=Delta t_2 (r_2-r_1), quad
  lim_(p->-infinity) frac(J(p),p)=Delta t_1 (r_1-r_0). $

#bi([斜率严格有序时两个极限同号，故 $J$ 的两端异号，必有根。由 $b=frac(I_0(p,l),I_0(n,t))$ 即可复原整条曲线。对数的自变量在两端为正且单调，区间内也为正。],[For strictly ordered slopes the limits have the same sign, so $J$ has opposite signs at the ends. A root exists. Set $b=frac(I_0(p,l),I_0(n,t))$ to recover the curve. The logarithm argument is monotone and positive at both ends, hence positive throughout.])
#proof([给三点时只需解第一步，任意 $p$ 都能通过。四点才有机会打破这种自由。实现见 #code("quartets.py")。],[Three readings require only the first step. Every $p$ then fits. The fourth can remove this freedom. See #code("quartets.py").])

#sec(14,II,"把第五个数先遮住","Cover the fifth number")

#bi([先用可控的合成时钟，所有 $H$ 取同一任意单位。给出四个输入，用求根程序恢复 $p,n,b$，然后看它会怎样预言第五项。],[Start with synthetic clocks in a common arbitrary unit. Give the solver four readings, recover $p,n,b$, then check its prediction at a fifth epoch.])
#tbl((1fr,1.5fr,1.9fr),[$i$],[$1+z_i$],[$H_i$],
[0],[1],[68.000000],
[1],[1.3],[79.274702],
[2],[1.69],[99.662177],
[3],[2.197],[133.967763],
[4],[2.8561],[#bi("暂时遮住","Hidden for now")])

#bi([此例 $x$ 等间隔，所以变换后的三个增量应当为等比数列。令 $D_i=I_i(p,l)$，求 $D_1^2=D_0 D_2$。若直接用 $H_(i+1)^p-H_i^p$，会因 $p=0$ 时全为零而多出一个假根。],[Here $x$ is equally spaced, so the three transformed increments form a geometric progression. With $D_i=I_i(p,l)$ solve $D_1^2=D_0 D_2$. Directly using $H_(i+1)^p-H_i^p$ would introduce a spurious zero at $p=0$.])
#panel[#bi([*揭晓。* 用未舍入的数找回 $(p,n,b)=(2,3,0.45)$，预言 $H_4=188.562731$。发题时使用的公式为 $H_i=68 sqrt(0.7+0.3 times 1.3^(3i))$。读者可逐项复算。],[*Reveal.* The unrounded data give $(p,n,b)=(2,3,0.45)$ and predict $H_4=188.562731$. The hidden generator used $H_i=68 sqrt(0.7+0.3 times 1.3^(3i))$. Each entry can be checked by hand.])]

#bi([再换成不等距的时间，分别输入 $(1.3,2.2)$、$(0,0.62)$、$(-0.7,0)$。程序也找回这些指数，另外识别出一组无法唯一反演的纯幂律。全部时钟同时乘 9.37，结果不动。],[At unequal intervals the same solver recovers $(1.3,2.2)$, $(0,0.62)$ and $(-0.7,0)$. It flags a pure power as nonidentifiable. Multiplying all clocks by 9.37 leaves the result unchanged.])
#caption(bi([合成实验并未使用天文数据。原始精度和第五项的相对误差见 #data("synthetic.csv")。],[This synthetic experiment uses no sky data. Full-precision calculations and fifth-reading errors are summarized in #data("synthetic.csv").]))

#sec(15,II,"把四点判据拿到天空下","Taking the four-point rule to the sky")

#bi([BAO 的六个径向读数给出六个与 $H$ 成正比的数 $1/u$。不用知道 $r_d$ 就能代入四点判据。六选四共有十五种组合。这里故意把中心值当成完全精确，观察会出什么问题。],[The six radial BAO readings supply six numbers $1/u$ proportional to $H$. No ruler calibration is needed. There are fifteen ways to choose four. Deliberately treating the central values as exact exposes a problem.])
#chart("quartets")
#caption(bi([编号 1–6 对应红移 0.510、0.706、0.934、1.321、1.484、2.330。图中每个点用的都是自己的四个数，结果彼此相关。#data("quartets.csv")],[IDs 1–6 correspond to redshifts 0.510, 0.706, 0.934, 1.321, 1.484 and 2.330. Each estimate uses its own quartet. The estimates are correlated. #data("quartets.csv")]))

#bi([第一组 1234 的割线斜率约为 0.956、0.780、1.199。先降后升，判据立即拒绝。换成 1346，就得到 $p=3.84$、$n=5.54$。再把第二个点换回去，1246 给出 $p=-2.95$。],[Quartet 1234 has slopes of about 0.956, 0.780 and 1.199. They fall and rise. The criterion rejects an exact solution. Quartet 1346 gives $p=3.84$, $n=5.54$. Change just one reading to obtain 1246 and $p=-2.95$.])
#panel(warn:true)[#bi([六组无解，九组各有唯一解。九个 $p$ 从 −11.14 一直到 12.11。这个跨度不是误差棒。精确数据上的唯一性没有保证带噪数据上的稳定性。],[Six fail, nine have unique solutions, and the nine values of $p$ range from −11.14 to 12.11. This range has no confidence interpretation. Uniqueness for exact inputs provides no guarantee of stability under noise.])]

#sec(16,II,"在原来的测量单位里比较","Fit in the measured coordinates")

#bi([真实数据有噪声。取倒数、取对数、再做差，误差分布会跟着变。我们回到 #j(3) 的十三个数，每次把候选曲线沿光路积分，再与原读数比较。],[Noise changes shape under inversion, logarithms and differencing. Return to the thirteen numbers in #j(3). Integrate each candidate history along a light ray and compare in the measured coordinates.])
$ X=ln 3.33, quad T=ell(X)>0, quad
 b=frac(E_p(T),E_n(X)), quad L=c/(H_0 r_d). $
$ J(x)=integral_0^x e^(t-ell(t)) dif t, quad
 u=L e^(-ell), quad d=L S_k(J). $

#bi([这里 $k=K(c/H_0)^2$，$K$ 是今天的空间截面曲率。$S_k$ 用 #j(3) 的三种函数，把半径换成 $1/sqrt(abs(k))$。把 $T$ 当作参数能让整段曲线保持正且有限。],[Here $k=K(c/H_0)^2$ for present spatial sectional curvature $K$. Use the three functions of #j(3) with radius $1/sqrt(abs(k))$ for $S_k$. Using $T$ as a parameter keeps the history positive and finite over the fitted range.])

#bi([设 $m$ 为 $L=1$ 时的十三项预测。体积距离也随 $L$ 一次缩放，最优标定有解析解。],[Let $m$ be the predictions at $L=1$. The volume distance also scales linearly in $L$, so the optimal calibration is analytic.])
$ Q=(Y-L m)^top C^(-1)(Y-L m), quad
 hat(L)=frac(m^top C^(-1)Y,m^top C^(-1)m). $
#panel[#bi([主拟合取 $k=0$。另作曲率检验，范围 $-9 lt.eq k J(X)^2 lt.eq (pi/2)^2$。取 $0.08 lt.eq T lt.eq 3$ 和 $abs(p),abs(n) lt.eq 50$，多起点搜索，另探到 $abs(p)=160$。边界是数值选择，更远处另作解析检查。],[Main fit $k=0$. The curvature check uses $-9 lt.eq k J(X)^2 lt.eq (pi/2)^2$. We use $0.08 lt.eq T lt.eq 3$ and $abs(p),abs(n) lt.eq 50$ with multiple starts, then probe to $abs(p)=160$. These are numerical bounds. We also analyse a tail beyond them.])]
#proof([64 点高斯积分与 160 点复算的主表 $Q$ 相差小于 $2 times 10^(-8)$。搜索结果为找到的最小值，不保证全局最优。],[The main-table losses agree within $2 times 10^(-8)$ between 64- and 160-point Gaussian quadrature. Reported minima are numerical, with no guarantee of global optimality.])

#sec(17,II,"平方是怎样出现的？","Where does the square come from?")

#bi([先让红移指数 $n$ 分别等于 1、2、3 和 4。每次只换这个条件，仍然拟合同样的十三项数据。最后两行给出同时固定两个指数的参照，以及两个都放开的结果。],[Fix the redshift exponent $n$ at 1, 2, 3 and 4 in turn. Each fit uses the same thirteen readings. The last rows give a benchmark with both exponents fixed, then a fit with both free.])
#tbl((1.55fr,1fr,1fr,1fr,1fr,1fr),[#bi("条件","Constraint")],[$n$],[$p$],[$b$],[$L$],[$Q$],
[$n=1$],[1],[0.283],[0.650],[30.51],[6.75],
[$n=2$],[2],[1.172],[0.560],[30.11],[8.00],
[$n=3$],[3],[2.049],[0.467],[29.71],[9.83],
[$n=4$],[4],[2.916],[0.379],[29.33],[12.03],
[#bi("基准","Reference")],[3],[2],[0.446],[29.52],[10.27],
[#bi("自由","Free")],[−0.242],[−0.844],[0.750],[30.99],[6.19])

#bi([在 $n=3$ 的条件下，$p$ 的确接近 2。若物质由质量不变、总数守恒、压强可忽略的粒子组成，其密度随 $a^(-3)$ 变化。还要假设某个钟表刻度对这份密度呈线性响应，才能将这个 3 搬进方程。],[Conditional on $n=3$, the fitted $p$ is close to 2. Conserved particles of fixed mass and negligible pressure have density proportional to $a^(-3)$. To transfer this 3 into the law one must also assume an affine response of a clock scale to that density.])

#bi([取 $(p,n)=(2,3)$，则 $[(H/H_0)^2-1] slash [(1+z)^3-1]$ 应为常数。这正是经典 $O m$ 诊断的形式。#refc(8) 自由拟合把 $Q$ 降低了 4.08，代价是多两个自由度。],[For $(p,n)=(2,3)$, the ratio $[(H/H_0)^2-1] slash [(1+z)^3-1]$ is constant. This is the familiar $O m$ diagnostic.#refc(8) The free fit lowers $Q$ by 4.08 at the cost of two additional parameters.])
#panel(warn:true)[#bi([不能把表格第三行单独摘出来当作“从距离推出平方律”。把 3 改成 2，答案随即改成 1.172。],[The third row alone cannot establish a square law from distances. Replacing the 3 by a 2 moves the exponent to 1.172.])]

#bi([把自由拟合写成可直接积分的形式（$0 lt.eq z lt.eq 2.33$），得到],[For direct integration, the free fit on $0 lt.eq z lt.eq 2.33$ reads])
$ s' approx -0.24186 s+0.84350 s^2, quad s(0) approx 0.74953, quad dot(H)=-s H^2. $

#sec(18,II,"固定一个数会让另一个显得很准","How one fixed exponent sharpens the other")

#bi([沿每个给定的 $n$ 拟合其余参数，可以得到一条狭长的低损失区域。沿它走很远，拟合只变坏一点。横着切一刀，读数就显得很精确。],[Fitting the remaining parameters at each $n$ reveals a long narrow region of low loss. Travelling along it costs little. A transverse slice can make the inferred exponent look remarkably precise.])
#chart("powers")
#caption(bi([左图色带相对每个切片自己的最小值增加 $Delta Q lt.eq 3.84$。右图让 $n$ 跟随 $p$ 重新优化，分别减去各数据集自己的最小值。虚线阈值用来比较宽度，不赋予精确的置信水平。],[Left, the band uses $Delta Q lt.eq 3.84$ above each slice's own minimum. Right, refit $n$ at each $p$ and subtract the minimum for that dataset. The threshold compares widths without assigning exact coverage.]))
#tbl((1.9fr,1fr,1.7fr),[#bi("输入与条件","Data and condition")],[$hat(p)$],[#bi("同一损失阈值","Same loss threshold")],
[#bi("十三条，","All 13, ")$n=3$],[2.049],[1.905 – 2.196],
[#bi("十三条，放开","All 13, free ")$n$],[−0.844],[−4.972 – 2.136],
[#bi("六条径向，放开","Radial 6, free ")$n$],[2.404],[−7.078 – 10.556])

#bi([允许空间曲率也不能消除这种依赖。重新拟合得 $k=0.0110$、$p=-0.908$、$n=-0.311$、$Q=6.15$。固定 $n=3$ 后又得到 $p=2.049$。],[Allowing curvature leaves this dependence intact. Refitting gives $k=0.0110$, $p=-0.908$, $n=-0.311$ and $Q=6.15$. Fixing $n=3$ again gives $p=2.049$.])
#proof([表中列出从最小值向两侧找到的最近交点。完整扫描见 #data("profiles.csv") 与 #data("slices.csv")。],[Entries use the nearest crossings on either side of the minimum. See #data("profiles.csv") and #data("slices.csv").])

#sec(19,II,"拿模拟和留出数据考一遍","Simulations and a held-out epoch")

#bi([用拟合好的 $(2,3)$ 模型生成 4,096 份同协方差高斯数据。实测与各次模拟用相同流程重做基准与自由拟合，自由模型每次用五个起点。590 份的改善达到或超过观测的 4.0816。加一修正后为 0.144，二项模拟区间约 0.133–0.155。],[Generate 4,096 Gaussian catalogues at the fitted $(2,3)$ benchmark with the same covariance. Refit both laws to the observations and every draw by the same procedure, with five starts for each free fit. In 590 cases the improvement reaches the observed 4.0816 or more. The plus-one estimate is 0.144 with a binomial simulation interval of about 0.133–0.155.])
#chart("checks")
#caption(bi([左图是改善幅度分布的主体，尾部计入数字。右图拿掉 $z=2.33$ 的一对读数，在固定 $T$ 下只用其余 11 条优化。右图纵轴是对数刻度。],[Left, the main part of the simulated distribution. Counts include the tail. Right, fit the other eleven readings at fixed $T$ after removing the pair at 2.33. The loss axis is logarithmic.]))

#bi([看右图，$T$ 从 1.30 改为 3，训练损失仅从 6.10 降到 5.67，藏起来的两条读数的损失却从 4.21 增至约 6,187。$T=3$ 正是数值上限。基准模型在同一轮留出检验上的损失为 0.154。],[Moving $T$ from 1.30 to 3 lowers training loss from 6.10 to 5.67, while loss on the hidden pair rises from 4.21 to about 6,187. The endpoint 3 is a numerical cap. The benchmark scores 0.154 on the same held-out pair.])
#panel(warn:true)[#bi([模拟在指定的标定和初值上进行。它不能替整个复合假设给出严格概率。留出损失按训练集最优点计算，没有积分掉参数不确定性。它暴露的是外推风险。],[Simulation uses fitted nuisance parameters. It gives no uniform test over the composite null. Held-out loss uses a training optimum without marginalizing parameter uncertainty. It exposes extrapolation risk.])]

#sec(20,II,"在搜索边界之外给一个反例","A counterexample beyond the search box")

#bi([在十三维均值空间画一个保守的 95% 区域。若协方差已知且高斯模型成立，真均值以 95% 的概率落入 $Q lt.eq chi^2_(13,0.95)=22.362$。再把所有符合这个条件的历史投影到 $p$ 轴。投影的左端有界吗？],[Take a 95% region in the thirteen-dimensional mean space. Under the Gaussian model with known covariance, the true mean lies in $Q lt.eq chi^2_(13,0.95)=22.362$ with 95% probability. Project all compatible histories onto the $p$ axis. Is the lower end finite?])
$ p=-m, quad n=-0.96m, quad T=1.328, quad L=32.31, quad m>0. $

#bi([取平直空间，令 $r=0.96$。用首尾两点写出同一方程族中的曲线。],[Use flat space and put $r=0.96$. Interpolate the endpoints within the same family.])
$ e^(-m ell(x))=1-F+F e^(-m T), quad
 F=frac(1-e^(-m r x),1-e^(-m r X)). $

#bi([当 $m$ 增大，任一固定 $x<X$ 处有 $ell(x) -> r x$，因为 $1-F$ 的主项为 $e^(-m r x)$ 且 $T>r X$。末端一直是 $T$。光路积分的被积函数以 $e^x$ 为上界，极限可以移入积分。],[As $m$ grows, $ell(x) -> r x$ at each fixed $x<X$, since $1-F$ is asymptotic to $e^(-m r x)$ and $T>r X$. The last value stays at $T$. The light-path integrand is bounded by $e^x$, so the limit passes through integration.])
$ J(x) -> E_(1-r)(x), quad Q -> 16.39462 < 22.362. $
#panel[#bi([这个投影没有有限下界。即使每一条候选都光滑，末端仍可越转越急。若要求曲线能延伸到更早的宇宙，答案会变。自由拟合那条曲线本身在外推到 $z approx 6.34$ 时就发散了。],[This projection has no finite lower bound. Each candidate is smooth yet can turn increasingly sharply at the endpoint. Requiring extension to earlier epochs changes the problem. The unconstrained best fit itself diverges when extrapolated to $z approx 6.34$.])]
#proof([这是投影区域的性质，与前页的损失差阈值不同。#data("unbounded.csv")],[This is a property of a projected region, distinct from a threshold on loss differences. #data("unbounded.csv")])

#sec(21,III,"让同一个测点给出相反的加速度","Opposite accelerations at a measured point")

#bi([暂时放下两个刻度假设。取 #j(17) 的平直自由拟合作为起点 $u_0$，测点 $z_*=0.706$，半宽 $w=0.09$，$s=(z-z_*) slash w$。在 $abs(s)<1$ 定义下列函数，区间外令它们为零。],[Set aside the two scale assumptions. Take the flat free fit of #j(17) as $u_0$, with $z_*=0.706$, half-width $w=0.09$ and $s=(z-z_*) slash w$. Define these functions for $abs(s)<1$ and set them to zero outside.])
$ P(s)=1/2 s^2(1-s^2)^5(1-5s^2), quad f(s)=P'(s), $
$ u_lambda(z)=u_0(z)+lambda frac(w u_0(z_*),1+z_*) f(s). $

#bi([把 $f$ 展开可得 $f(0)=0$、$f'(0)=1$，并且 $P(-1)=P(0)=P(1)=0$。于是改动在中心的数值为零，左右两半的面积也各为零。],[Expansion gives $f(0)=0$, $f'(0)=1$ and $P(-1)=P(0)=P(1)=0$. The disturbance vanishes at the centre and has zero area on each side separately.])
$ u_lambda(z_*)=u_0(z_*), quad q_lambda(z_*)=q_0(z_*)-lambda. $
#chart("twins")
#caption(bi([左图画相对起点的加性变化，右图画实际 $q$。实线取 $lambda=0.16413$，虚线取 $lambda=-0.23587$，显示值已舍入。#data("hidden.csv")],[Left, additive changes from the baseline. Right, actual $q$. Solid and dashed use $lambda=0.16413$ and $lambda=-0.23587$, respectively, rounded for display. #data("hidden.csv")]))

#bi([其他有效红移都在改动区域外。所有测点的 $u$ 与 $chi$ 原封不动，故 $d$ 与 $v$ 同样不变。任意固定曲率都保留这个结论。],[Every other effective redshift is outside the disturbance. All sampled $u$ and $chi$ are unchanged, so $d$ and $v$ are unchanged too. This works at any fixed curvature.])

#sec(22,III,"这些曲线在物理上允许吗？","Are the two histories admissible?")

#bi([两条历史都保持膨胀，且 $H$ 随红移严格增加。为了避免在绘图采样点之间漏掉一次翻转，直接对多项式求界。],[Both histories keep expanding and $H$ increases strictly with redshift. To exclude a reversal between plotting nodes, bound the polynomials directly.])
$ f=s(1-s^2)^4 (1-16s^2+35s^4), $
$ f'=(1-s^2)^3 (1-5s^2)(91s^4-52s^2+1). $

#bi([在 $[-1,1]$ 内，$abs(f)<0.147$、$abs(f')<1.25$。程序用有理区间隔离全部驻点，再用区间运算验界。原曲线在改动区的 $-u'_0>8.5$，两次改动的导数绝对值均小于 4，数值变化小于 0.05。端点处 $f$ 到三阶导数都接得上。],[On $[-1,1]$, $abs(f)<0.147$ and $abs(f')<1.25$. The code isolates all stationary points in rational intervals and bounds the values there. On the support, $-u'_0>8.5$, while either derivative change is below 4 and the value changes by less than 0.05. The join is $C^3$.])

#sub("把每个红移箱当作一段宽度","A finite width for the central bin")

#bi([平直时 $d$ 的改变量正比于 $P$。直接积分可得 $integral_0^1 P(s) dif s=0$。因此连 $0.6<z<0.8$ 上均匀加权的两个箱平均也完全相同，分别为],[In flat space the change of $d$ is proportional to $P$ with $integral_0^1 P(s) dif s=0$. Even the uniform averages over $0.6<z<0.8$ agree exactly for both histories, giving])
$ overline(u)=19.80767, quad overline(d)=17.28049. $
#panel(warn:true)[#bi([真实的星系配对和窗口函数更复杂。这里的均匀平均是一项附加实验。我们没有向原始星系目录注入这样的变化再重跑巡天分析。],[Real galaxy pairs and survey windows have more structure. The uniform average is an additional experiment. These features have not been injected into raw catalogues and passed through the survey pipeline.])]
#caption(bi([独立积分与基准预测的最大差约为 $4.3 times 10^(-14)$。#code("twins.py") 及 #data("twins.csv")],[Independent integration differs from the baseline by at most about $4.3 times 10^(-14)$. #code("twins.py") and #data("twins.csv")]))

#bi([若希望改动在边界处有无穷多阶导数，可以把 $P$ 换成 $s^2(1-c s^2) B(s)/2$，其中 $B$ 是正的偶光滑鼓包，支撑在本区间，$B(0)=1$。取 $c=integral_0^1 s^2 B(s) dif s slash (integral_0^1 s^4 B(s) dif s)$ 仍能抵消箱平均。],[For an infinitely smooth join replace $P$ by $s^2(1-c s^2) B(s)/2$ with an even smooth bump positive inside, supported on this interval and $B(0)=1$. Taking $c$ as the ratio of its second to fourth moments also cancels the bin mean.])

#sec(23,III,"若观测窗口更复杂呢？","What if the windows are more complicated?")

#bi([把测量写成一个映射 $cal(M)$，输入是一段连续的正函数 $u$，输出是有限个实数。我们现在给一个条件结论，避免把对十三个点的证明直接搬到真实巡天。],[Let a measurement map $cal(M)$ take a continuous positive function $u$ on a compact interval to a finite list of real numbers. A conditional extension avoids assuming that a real survey is a set of thirteen point samples.])
#panel[#bi([*命题。* 若 $cal(M)$ 在光滑基准曲线附近对一致范数连续可微，且其导数满射，那么任给内部点的有限目标 $q_*$，都有任意接近基准的光滑正函数，所有输出完全不变，而该点的 $q=q_*$。],[*Proposition.* Suppose $cal(M)$ is continuously Fréchet differentiable in the uniform norm near a smooth baseline, with surjective derivative there. For any finite target $q_*$ at an interior point, arbitrarily close smooth positive histories preserve every output and realize that target.])]
$ A(v)=(1+z_*)v'(z_*)+(1+q_*)v(z_*). $

#bi([*证明。* 取光滑紧支撑小波包 $b_w(z)=w psi((z-z_*) slash w)$，其中 $psi(0)=0$、$psi'(0)=1$。它在一致范数下趋于零，$A(b_w)=1+z_*$ 却固定。由此能把任何光滑函数以任意小的改动送进 $A=0$ 的子空间。],[*Proof.* Choose a smooth compact bump $b_w(z)=w psi((z-z_*) slash w)$ with $psi(0)=0$ and $psi'(0)=1$. It tends uniformly to zero yet $A(b_w)=1+z_*$. Thus any smooth function can be moved into the kernel of $A$ by an arbitrarily small uniform change.])

#bi([光滑函数稠密，故可在该核内选与输出同数的方向 $v_i$，使各列 $D cal(M) v_i$ 组成可逆矩阵。先沿 $b_w$ 把基准修到 $A=0$，再沿 $sum c_i v_i$ 用隐函数定理把输出精确修回。系数趋于零，正性保留。],[By density choose as many smooth directions $v_i$ in this kernel as outputs so that the columns $D cal(M) v_i$ are invertible. First correct the baseline along $b_w$ to satisfy $A=0$. Then the implicit function theorem restores the outputs along $sum c_i v_i$. The coefficients tend to zero and positivity survives.])
#proof([直接测斜率的仪器不满足一致范数连续性。此命题也没有保证任意导数界或任意物质稳定条件。],[Direct derivative measurements violate uniform-norm continuity. The proposition gives no arbitrary derivative bounds or matter stability guarantees.])

#bi([这里隐函数定理的参数是整条小改动 $d$。对 $cal(M)(u_0+d+sum c_i v_i)-cal(M)(u_0)$ 在 $(d,c)=(0,0)$ 处求解，关于 $c$ 的导数就是上述矩阵。最后再取 $d=-A(u_0)b_w slash (1+z_*)$。],[The small function $d$ itself is the parameter of the implicit function theorem. Solve $cal(M)(u_0+d+sum c_i v_i)-cal(M)(u_0)=0$ near $(d,c)=(0,0)$. Its derivative in $c$ is the matrix above. Finally put $d=-A(u_0)b_w slash (1+z_*)$.])

#sec(24,III,"下一次观测应该放在哪里？","Where should one more reading go?")

#bi([假定只剩 #j(21) 的两条曲线，先验各占一半。新增一条独立径向读数，误差服从已知标准差 $sigma$ 的高斯分布。两种预测差 $Delta u$ 越大，越容易分开。最好的判别阈值在两者中点。],[Suppose only the two histories of #j(21) remain, with equal prior weights. Add one independent radial reading with Gaussian noise of known standard deviation $sigma$. A larger separation $Delta u$ helps. The optimal decision boundary is the midpoint.])
$ P_"err"=Phi(-frac(abs(Delta u),2 sigma)). $
#chart("design")
#caption(bi([左图显示两模型预测差的绝对值。右图为每种半宽都选在最佳红移时的平均误判率。横轴取对数。#data("design.csv")],[Left, absolute separation of the two predictions. Right, mean error at the best redshift for each half-width, on a logarithmic noise axis. #data("design.csv")]))

#bi([用 #j(22) 的 $f'$ 找到 $abs(f)$ 最大的两个点，$s=plus.minus 1/sqrt(5)$。对应红移为 0.66575、0.74625。在此处 $abs(Delta u)=0.06100$。欲把误判率压到 5%，需要 $sigma lt.eq 0.01854$，约为读数的千分之一。],[Using $f'$ in #j(22), the largest $abs(f)$ occurs at $s=plus.minus 1/sqrt(5)$. These redshifts are 0.66575 and 0.74625. There $abs(Delta u)=0.06100$. To reach a 5% error rate, $sigma lt.eq 0.01854$ is needed, about one part in a thousand of the reading.])
#panel[#bi([在正中间重复量距离，两种模型始终打平。这个实验只为这两个已知对手优化。改变半宽，最值得测的地方也会移动。],[Repeated distance measurements at the centre leave the models tied. This design is optimized for two known alternatives. Change the width and the best locations move.])]

#sec(25,III,"多测几次就够了吗？","Will more measurements settle it?")

#bi([允许实验者看完上一个径向读数再挑下一个红移。每次都有独立的高斯误差，标准差至少为 $sigma$。对这两条历史，任何位置的均值差都不超过 $C w$，其中 $C$ 不随半宽改变。],[Allow the next redshift to depend on all previous radial readings. Each measurement has independent Gaussian noise with common standard deviation at least $sigma$. At every location the mean difference between the two histories is at most $C w$ for a fixed $C$.])

#bi([在同一段过往记录下，策略选同一个位置。把整段记录的似然写成各次条件密度的乘积，取两模型之比的对数再求平均。每项至多贡献 $C^2 w^2 slash (2 sigma^2)$。],[For any shared transcript the policy chooses the same location. Factor the joint likelihood into conditional densities. Average the log likelihood ratio between the two models. Each term contributes at most $C^2 w^2 slash (2 sigma^2)$.])
$ D_"KL"(P_N parallel Q_N) lt.eq frac(N C^2 w^2,2 sigma^2). $

#bi([任意固定预算 $N$，总能把 $w$ 缩到几乎猜硬币。理由很直接，若存在一个决策事件在两模型中的概率相差固定正数，按该事件分组后，二元相对熵就有正下界，和上式矛盾。],[For any fixed budget $N$, a narrow enough feature brings us arbitrarily close to guessing. Otherwise a decision event would have probabilities separated by a fixed amount. Grouping by that event would give a positive lower bound on binary relative entropy, contradicting the inequality.])

#sub("加一条能改变答案的先验","An assumption that changes the answer")

#bi([若另知 $abs(u'') lt.eq M$，且每次误差绝对值至多 $epsilon$，两侧间距为 $h$ 的中心差分估计满足],[If instead $abs(u'') lt.eq M$ is known and each absolute error is at most $epsilon$, a centred difference at offsets $plus.minus h$ satisfies])
$ abs(hat(u)' - u') lt.eq M h/2 + epsilon/h. $

#bi([第一项来自平均斜率，第二项来自噪声。取可行的 $h=sqrt(2 epsilon/M)$ 可得 $sqrt(2M epsilon)$。现在可以给 $q$ 的符号一个可核查的误差界。],[The terms bound slope variation and noise. If feasible, $h=sqrt(2 epsilon/M)$ gives $sqrt(2M epsilon)$. The sign of $q$ can now be certified with a margin.])
#panel[#bi([实际判据是 $abs(hat(u)+(1+z)hat(u)')>epsilon+(1+z)sqrt(2 M epsilon)$。通过时，括号里估计量的符号与 $q$ 正好相反。],[Apply $abs(hat(u)+(1+z)hat(u)')>epsilon+(1+z)sqrt(2 M epsilon)$. When it holds, the estimated combination has sign opposite to $q$.])]

#sec(26,III,"把信息量放回欧氏张量几何","A Euclidean price for distinguishability")

#bi([回到最初的灵感。把一套理论在十三个位置的预测排成向量 $mu$，写协方差为 $C=L_C L_C^top$。把相关误差换成独立、方差为一的坐标，将站点放在 $P=L_C^(-1) mu$。],[Return to the original inspiration. Stack a theory's thirteen predictions into a vector $mu$. Factor $C=L_C L_C^top$. Transform to independent unit-variance noise coordinates and place a site at $P=L_C^(-1) mu$.])

#bi([OpenAI 的欧氏张量几何定理允许给两站共享的一比特赋予等于站点距离的代价 $cal(H)$。这里的站点由观测模型指定。#refc(14) 两个固定预测的代价有直接的统计解释。],[The Euclidean tensor geometry theorem of OpenAI assigns a shared binary wire the distance between its sites as a price $cal(H)$. Our observation model specifies the sites.#refc(14) For two fixed predictions the price has an immediate statistical interpretation.])
$ cal(H) = norm(P_A-P_B), quad
 D_"KL"(A parallel B)=cal(H)^2/2, quad P_"err"=Phi(-cal(H)/2). $

#bi([白化后两团噪声都是球形。沿两中心的连线投影就足够了。对数似然比是这个投影的线性函数，在 A 下取平均得到上式的相对熵，单位为纳特。等先验分类用中点切分。],[Whitened Gaussian clouds are spherical. Projection onto the line of centres suffices. The log likelihood ratio is affine in this projection. Its mean under A gives relative entropy in nats. Equal prior weights put the decision boundary at the midpoint.])
#tbl((2.1fr,.85fr,.94fr,1fr),[#bi("冻结的两种预测","Frozen predictions")],[$cal(H)$],[$D_"KL"$],[#bi("误判率","Error")],
[#bi("自由与基准","Free vs reference")],[1.931],[1.865],[16.7%],
[$n=3$ #bi("与基准","vs reference")],[0.675],[0.228],[36.8%],
[#bi("正负加速度","Opposite signs")],[0],[0],[50%])
#panel(warn:true)[#bi([问的是冻结预测后，再取得一份独立数据的假想实验。选模型用过的数据不能再当作独立检验。这里也没有把张量代价等同于时空距离、热力学熵或引力。],[This is a hypothetical independent repeat after freezing the predictions. The training sky cannot double as an independent test. Tensor price here has no assumed identity with spacetime distance, thermodynamic entropy or gravity.])]

#bi([如果关心的是两个参数能否互相抵消，沿这个欧氏空间里的预测曲面求导即可。#j(50) 给出对应的黎曼度量，#j(51) 把区分任务写成十三项带正负号的和。],[Can two parameters cancel each other? Differentiate along the surface of predictions. Section #j(50) gives its Riemannian metric and #j(51) reduces one local question to a signed sum of thirteen terms.])

#sec(27,III,"两种变化相加，读数也相加吗？","Do the readings obey superposition?")

#bi([让四个站点 A、B、C、D 分别代表基准、只加第一种变化、两种都加、只加第二种变化。用上一页的距离，四边的长度平方和减去两条对角线的长度平方和为#refc(14)],[Place the baseline at A, the first change at B, both changes at C and the second change at D. In the preceding metric, the sum of squared sides minus the sum of squared diagonals is#refc(14)])
$ G_4=norm(P_A+P_C-P_B-P_D)^2 gt.eq 0. $
#chart("mix")
#caption(bi([左图为线性叠加示意。右图纵轴为 $sqrt(G_4)$，单位为测量标准差。变化施加于 $u$，两种改动严格相加。#code("information.py")],[Left, schematic linear superposition. Right, $sqrt(G_4)$ in measurement standard deviations. The two perturbations to $u$ add exactly. #code("information.py")]))

#bi([在平直空间，$u$ 与 $d$ 对改动都是线性的。设计第一种变化使最近一箱的 $d$ 增加比例 $a$，保持 $u$ 不动。第二种只使该箱 $u$ 增加比例 $b$。体积距离 $v$ 把两者相乘再开方，因而],[In flat space the changes in $u$ and $d$ are linear. Let the first change raise the nearest bin's $d$ by fraction $a$ while keeping its $u$ fixed. The other raises only its $u$ by fraction $b$ there. The volume reading multiplies the two and takes a root, giving])
$ sqrt(G_4)=frac(v_0,sigma_v) abs(((1+a)^(2/3)-1)((1+b)^(1/3)-1)). $

#bi([取自由拟合值 $v_0=7.97190$。此项与其余各项不相关，$sigma_v=0.07609$。当 $a=b=0.1$，十二项线性读数使 $G_4=0$，加入第十三项得到 $sqrt(G_4)=0.222$。这个偏离完全可以由输出公式产生。],[The free fit gives $v_0=7.97190$. This row is uncorrelated with the other twelve and $sigma_v=0.07609$. For $a=b=0.1$ the twelve linear readings give $G_4=0$. Adding the thirteenth gives $sqrt(G_4)=0.222$. The reporting formula alone creates the discrepancy.])

#sec(28,IV,"膨胀曲线怎样变成引力规律？","When does a history become a gravity law?")

#bi([现在把几何与物质放在同一张纸上。取 $c=1$，四维时空度规号差 $(-,+,+,+)$。空间切片用黎曼几何，完整时空用洛伦兹几何。令 $K$ 为 $a=1$ 时的空间截面曲率，定义],[Now put geometry and matter side by side. Use $c=1$ with signature $(-,+,+,+)$. Spatial slices carry Riemannian geometry. Spacetime is Lorentzian. With $K$ the spatial sectional curvature at $a=1$, define])
$ cal(X)=H^2+K/a^2, quad cal(A)=dot.double(a)/a, quad
 dot(cal(X))=2H(cal(A)-cal(X)). $

#bi([前两项是 FLRW 时空中空间截面曲率和相对加速度的读数。最后一式由求导得到。设物质密度 $rho$ 和压强 $P$ 是这两项的可微函数，并要求对每一条光滑历史都有],[The first two quantities describe spatial sections of the spacetime curvature and relative acceleration in FLRW. The last equation is an identity. Assume density $rho$ and pressure $P$ are differentiable functions of those two quantities and require the following for every smooth history.])
$ dot(rho)+3H(rho+P)=0. $

#bi([在一个时刻固定 $a,dot(a),dot.double(a)$，改变三阶导数。只有 $dot(rho)$ 内的 $partial_(cal(A)) rho dot(cal(A))$ 会变，所以 $rho$ 不能依赖 $cal(A)$。代回即得全部解。],[Fix $a,dot(a),dot.double(a)$ at one instant and vary the third derivative. Only $partial_(cal(A)) rho dot(cal(A))$ inside $dot(rho)$ changes. Density is independent of $cal(A)$. Substitution gives the entire family.])
#panel[$ rho=F(cal(X)), quad P=-F(cal(X))+2/3 (cal(X)-cal(A)) F'(cal(X)). $]

#bi([任意足够光滑的 $F$ 都满足要求。守恒本身没有选出平方律。这一步对所有候选历史施加恒等式的要求，比只在某条真实轨道上观测到守恒更强。],[Every sufficiently smooth $F$ works. Conservation alone has not selected the square law. Demanding an identity on all candidate histories is stronger than observing conservation on a single realized trajectory.])
#proof([在 $H != 0$ 时推导。若包含孤立的转向点，用连续性延拓。这里没有引入新场、记忆效应或更高时间导数。],[The calculation assumes $H != 0$ with extension by continuity at isolated turning points. No extra fields, memory or higher time derivatives have been admitted.])

#sec(29,IV,"两条轨道，真的有两条方程吗？","Can the two histories obey different laws?")

#bi([取同一种事先标定的无压尘埃，$rho=rho_0(1+z)^3$。在平直空间里，#j(21) 的两条曲线都使 $cal(X)=H^2$ 随红移严格增加。分别求逆得 $z_-(cal(X))$ 和 $z_+(cal(X))$。],[Use the same independently calibrated dust with $rho=rho_0(1+z)^3$. Both histories in #j(21) make $cal(X)=H^2$ strictly increasing with redshift in flat space. Invert each to obtain $z_-(cal(X))$ and $z_+(cal(X))$.])
$ F_(plus.minus)(cal(X))=rho_0 (1+z_(plus.minus)(cal(X)))^3. $

#bi([这给出两条不同的密度与曲率关系。在 $P=0$ 下，各自还有一条加速度方程。若初始 $rho$ 和 $H$ 相同，轨道可在到达改动区域后分开。],[These are different density–curvature relations. Setting $P=0$ also gives an acceleration equation for each. The same initial $rho$ and $H$ can evolve along histories that separate once they reach the disturbed interval.])
$ cal(A)=cal(X)-frac(3 F_(plus.minus)(cal(X)),2 F_(plus.minus)'(cal(X))). $

#bi([在 $z_*$，连两个模型的 $rho$ 和 $H$ 也相同，区别全在响应斜率。把上式除以 $H^2$ 可直接求出],[At $z_*$ even $rho$ and $H$ agree. The response slopes differ. Divide by $H^2$ to get])
$ frac(cal(X) F',F)=frac(3,2(1+q))=cases(1.875 quad & q=-0.2,1.250 quad & q=+0.2). $
#panel[#bi([这是在已观测区间上反向构造的两条自洽背景方程。它们共享同一种物质、相同初值和十三项预测。我们还没有给出任意非均匀时空中的场方程，也没有证明扰动稳定。],[This reverse engineering gives two self-consistent background equations on the observed interval. They share matter, initial conditions and thirteen predictions. A field equation on arbitrary inhomogeneous spacetimes and perturbative stability remain open.])]
#proof([相反，若指定引力而允许改变物质状态方程，也能产生相同的背景历史。参见 #j(39) 和 Kunz 对暗成分简并的讨论。#refc(10)],[Conversely, one can fix gravity and vary the matter equation of state. See #j(39) and Kunz on the dark-sector degeneracy.#refc(10)])

#bi([可以把两张 $F$ 表交给同一个演化程序，完全拿走预先给定的 $H(z)$。#j(47) 做了这次检验。若想用同一天体二十年内的红移变化来区分，#j(48) 给出信号大小。],[Feed the two $F$ tables to the same integrator without supplying $H(z)$, as in #j(47). Section #j(48) calculates the separating signal from twenty years of redshift drift.])

#sec(30,IV,"给局部观察者一份什么信息？","What may a local observer use?")

#bi([在同一事件选单位类时观察者 $u$。让 $e_1,e_2,e_3$ 构成他静止空间的正交单位基。我们现在允许他比较三个平面上的弯曲，以及这些平面之间的混合项。],[At one event choose a unit timelike observer $u$ and an orthonormal rest triad $e_1,e_2,e_3$. Allow the observer to compare curvature in three planes, including their mixed components.])
$ B_u=(R_(i j k l))_((i j),(k l) in {12,13,23}). $

#bi([这是四维黎曼张量限制到空间双向量后的实对称矩阵。三维中，空间旋转能实现这个三维平面空间的任意正旋转。因此旋转不变的标量只依赖三个无序特征值 $a,b,c$。本节的 $a$ 是特征值。],[This real symmetric matrix restricts the four-dimensional Riemann tensor to spatial bivectors. In three spatial dimensions rotations induce every proper rotation of the bivector space. A rotational scalar therefore depends only on the unordered eigenvalues $a,b,c$. Here $a$ is an eigenvalue.])

#sub("三条额外前提","Three additional premises")

#bi([*能量换算。* 在一点，所有观察者的局部能量密度都由同一个对称双线性型 $T$ 给出，读数为 $T(u,u)$。它可由独立的物质模型或实验定义。],[*Energy transformation.* At a point all observer energy densities are given by one symmetric bilinear form $T$, as $T(u,u)$. Matter models or measurements may define it independently.])

#bi([*空间曲率足够。* 这个读数只用 $B_u$ 就能决定。存在同一个对称函数 $f$，使 $T(u,u)=f(a,b,c)$。不再读取含时间指标的曲率块、曲率导数和额外场。],[*Sufficiency of spatial curvature.* The block $B_u$ alone determines that reading, through a common symmetric function $T(u,u)=f(a,b,c)$. Temporal curvature components, derivatives and extra fields are unavailable.])

#bi([*普适范围。* 对每个代数黎曼张量，都存在一个 $T$ 使所有观察者同时满足上式。不同曲率可以配不同的 $T$。],[*Universality.* For every algebraic Riemann tensor there exists a $T$ making the rule hold for all observers together. Different curvatures may have different $T$.])
#panel(warn:true)[#bi([这三条是物理假设。十三条宇宙距离没有验证它们。特别是，第三条允许我们比较许多个不同的假想局部世界。],[These are physical assumptions. The thirteen distances do not establish them. The third explicitly lets us compare many hypothetical local worlds.])]
#proof([特别注意空间块的含义。共动空间切片自身的截面曲率只是 $K/a^2$。在四维中对同一空间平面取截面，膨胀贡献 $H^2$，得到 $cal(X)$。在平直膨胀宇宙中，前者为零，后者为正。],[The observer's block is not just the curvature of a comoving slice. Its intrinsic sectional curvature is $K/a^2$. In the four-dimensional geometry the same spatial plane gains a term $H^2$, yielding $cal(X)$. Even a flat expanding universe has a positive value for the latter.])

#sec(31,IV,"向同一方向跑两次","Two boosts along one axis")

#bi([先挑一类局部几何。取正交标架，$e_0$ 为静止观察者。令 $R_(1212)=a$、$R_(1313)=b$、$R_(2323)=c$，另有 $R_(0202)=r$、$R_(0303)=s$。所有不同平面之间的分量均为零。这样的张量满足曲率对称性和第一比安基恒等式。],[Choose a local orthonormal frame with rest observer $e_0$. Set $R_(1212)=a$, $R_(1313)=b$, $R_(2323)=c$, $R_(0202)=r$ and $R_(0303)=s$. Set cross-plane entries to zero. These tensors obey the curvature symmetries and the algebraic Bianchi identity.])

#bi([让两名观察者沿第一根轴向相反方向运动。设 $t=sinh^2 eta gt.eq 0$，$eta$ 为快度。各自的时间轴与第一根空间轴为],[Send two observers in opposite directions along axis 1. For rapidity $eta$, write $t=sinh^2 eta gt.eq 0$. Their time axes and first spatial axes are])
$ u_(plus.minus)=sqrt(1+t)e_0 plus.minus sqrt(t)e_1, quad
 e'_1=sqrt(1+t)e_1 plus.minus sqrt(t)e_0. $

#bi([例如第一个新空间截面为 $R(e'_1,e_2,e'_1,e_2)=(1+t)a+t r$。两名观察者得到相同的三个特征值。记 $U=a+r$、$V=b+s$，则],[For example, $R(e'_1,e_2,e'_1,e_2)=(1+t)a+t r$. Both observers get the same three eigenvalues. Write $U=a+r$, $V=b+s$. Then])
$ (a',b',c')=(a+t U,b+t V,c). $

#bi([能量读数取平均时，正反方向的能流项相消。与曲率读数比较得到],[Average the two energies. The terms odd in the velocity cancel. Comparing the two descriptions gives])
#panel[$ f(a+t U,b+t V,c)=T_(00)+t(T_(00)+T_(11)). $]

#bi([一次比较中 $T$ 固定。换一个假想局部几何，可以任意指定 $U,V$。因此固定第三个变量时，函数在前两个变量组成的平面里沿每条线段都是仿射的。],[Within one comparison $T$ stays fixed. Across hypothetical geometries the slopes $U,V$ are arbitrary. At fixed third argument the function is therefore affine along every segment in the first two variables.])
#proof([若要构造这些几何，可在原点附近用 $g_(i j)=eta_(i j)-R_(i k j l)x^k x^l slash 3$。一阶导数在原点消失，二阶导数给出指定曲率。这里只要求局部度规存在，没有假设这些构造能由实验室物质实现。],[A local realization uses $g_(i j)=eta_(i j)-R_(i k j l)x^k x^l slash 3$ near the origin. First derivatives vanish there and second derivatives give the prescribed curvature. Local metric realizability does not imply laboratory realizability with physical matter.])

#sec(32,IV,"五次线段比较就能核对一个目标","Five segment checks for one target")

#bi([*条件定理。* 在 #j(30) 的前提下，存在两个普适常数 $alpha,B$，对任意三个特征值都有],[*Conditional theorem.* Under #j(30) two universal constants $alpha,B$ suffice for all triples,])
$ f(a,b,c)=B+alpha(a+b+c). $

#bi([*有限证明。* 先比较 $(a,b,c)$ 与 $(b,a,c)$。对称性使端点值相等。由 #j(31)，中点值也相等。再取另一对端点 $(a+b,0,c)$ 与 $(0,a+b,c)$。它们有同一个中点。],[*Finite proof.* Compare $(a,b,c)$ and $(b,a,c)$. Symmetry equates the endpoint values. By #j(31) their midpoint has that value too. Take a second pair, $(a+b,0,c)$ and $(0,a+b,c)$. They have the same midpoint.])
$ f(a,b,c)=f((a+b)/2,(a+b)/2,c)=f(a+b,0,c). $

#bi([重复这两步合并余下的两项。令 $S=a+b+c$，$h(S)=f(S,0,0)$。指定一个正的曲率单位 $k_*$，由 $h(0)$ 和 $h(k_*)$ 标定一条直线。把 $0,k_*,S$ 排序，第五次比较要求中间值按线段比例插值。],[Repeat the two steps to combine the remaining entries. Write $S=a+b+c$ and $h(S)=f(S,0,0)$. Fix a positive curvature unit $k_*$. Calibrate a line with $h(0)$ and $h(k_*)$. Order $0,k_*,S$. The fifth comparison interpolates the middle value between the outer two.])
$ B=h(0), quad alpha=frac(h(k_*)-h(0),k_*). $
#panel[#bi([不需要先假定 $f$ 连续、可微或为多项式。每个给定目标最多用五条线段关系。有资格对任意目标都做这个比较，来自普适性前提。有限次观测没有自行证明普适性。],[No continuity, differentiability or polynomial ansatz for $f$ was used. Each given target requires at most five segment relations. Permission to repeat the argument for every target comes from universality. Finite measurements alone have not established it.])]
#proof([这里只计线段关系的条数。每条关系需要多位观察者，换一条线段也可能需要换一套局部曲率。],[The count refers to segment relations. Each requires several observers and changing the segment may require a different local geometry.])

#sec(33,IV,"把三个平面的和认出来","Recognizing the sum of three sections")

#bi([回到任意曲率，包括不为零的混合项。取 $u=e_0$，空间块的迹 $S$ 等于三个空间截面曲率之和。记 $E=sum_i R_(0 i 0 i)$。按 $(-,+,+,+)$ 收缩即可得到],[Return to arbitrary curvature, including nonzero mixed entries. Take $u=e_0$. The trace $S$ of the spatial block is the sum of the three spatial sectional curvatures. Write $E=sum_i R_(0 i 0 i)$. Contraction in signature $(-,+,+,+)$ gives])
$ "Ric"_(00)=E, quad cal(R)=2(S-E). $

#bi([这一步才给那个熟悉的张量命名。令 $G="Ric"-cal(R) g slash 2$，其中 $g$ 现在表示度规。则有几何恒等式#refc(11)],[Only now introduce the familiar tensor. Set $G="Ric"-cal(R)g slash 2$, where $g$ now denotes the metric. The geometric identity is#refc(11)])
$ G(u,u)=E+cal(R)/2=S. $

#bi([由 #j(32)，所有单位类时观察者都读到 $T(u,u)=B+alpha G(u,u)$。又因为 $g(u,u)=-1$，对称张量 $T-alpha G+B g$ 的二次型在整个类时开锥上消失。因此],[By #j(32) every unit timelike observer reads $T(u,u)=B+alpha G(u,u)$. Since $g(u,u)=-1$, the quadratic form of $T-alpha G+B g$ vanishes on the open timelike cone. Consequently])
#panel[$ T=alpha G-B g, quad
  G+Lambda g=kappa T, quad
  kappa=1/alpha, quad Lambda=-B/alpha. $]

#bi([最后三式要求 $alpha != 0$。若 $alpha=0$，只要求 $T=-B g$，几何不受这个关系约束。即使非零，耦合的数值和符号也要测量。引力吸引的方向没有从信息比较中自动产生。],[The last three equations require $alpha != 0$. For $alpha=0$, only $T=-B g$ is required and the relation leaves geometry unconstrained. Even for a nonzero response its magnitude and sign require calibration. Attraction does not follow from the information comparison.])
#proof([收缩的比安基恒等式此时自动给出 $nabla^a T_(a b)=0$。本段独立于 #j(28) 的守恒假设，且没有调用 Lovelock 定理来选张量。#refc(12)],[The contracted Bianchi identity now gives $nabla^a T_(a b)=0$. This argument is independent of the conservation premise in #j(28). It does not invoke Lovelock's theorem to select a tensor.#refc(12)])

#sec(34,IV,"需要多少位观察者？","How many observers suffice?")

#bi([在一个给定事件上，若只想核对两个对称张量是否相等，十个合适的速度就够了。令差张量为 $D$。速度 $v$ 的观察者四速度为 $u=gamma(1,v)$，其中 $gamma=1 slash sqrt(1-norm(v)^2)$。定义],[At one event ten well-chosen velocities suffice to compare two symmetric tensors. Call their difference $D$. An observer with velocity $v$ has four-velocity $u=gamma(1,v)$ with $gamma=1 slash sqrt(1-norm(v)^2)$. Define])
$ M(v)=gamma^(-2) D(u,u)=D_(00)+2 v_i D_(0i)+v_i v_j D_(i j). $

#bi([取任意 $0<r<1$。先测静止，再沿三根轴分别测正反方向，最后测三个面对角方向。重复的空间指标在上式求和。],[Choose any $0<r<1$. Measure at rest, in both directions on each of three axes and along the three face diagonals. Repeated spatial indices above are summed.])
$ D_(00)=M(0), quad
 D_(0i)=frac(M(r e_i)-M(-r e_i),4r), $
$ D_(i i)=frac(M(r e_i)+M(-r e_i)-2M(0),2r^2). $

#bi([对 $v=r(e_i+e_j) slash sqrt(2)$，减掉已知项，余下 $r^2 D_(i j)$。十次独立标量读数也是无其他约束时的下限，因为对称 $4 times 4$ 矩阵有十个分量。],[At $v=r(e_i+e_j) slash sqrt(2)$ subtract the known terms to leave $r^2 D_(i j)$. Ten independent scalar readings are minimal without other restrictions because a symmetric four-by-four matrix has ten components.])
#panel[#bi([速度很小时，压强和剪切分量的反演误差会按 $1/r^2$ 放大。可识别与能精确测量是两件事。代码在 $r=3/5$ 时以精确代数核对了秩为 10。],[At low speeds errors in stresses and shear are amplified like $1/r^2$. Identifiability and precision are distinct. The code checks rank 10 by exact algebra at $r=3/5$.])]
#proof([这是在同一事件核对张量。它不能代替 #j(32) 跨不同曲率的比较。#code("directions.py") 还生成 128 个带混合项的代数曲率张量，逐一检查运动观察者的截面和。],[This checks tensors at one event. It cannot replace the comparisons across geometries in #j(32). #code("directions.py") also tests the sectional sum for moving observers in 128 algebraic curvatures with mixed components.])

#sec(35,V,"所有方向看起来一样，会漏掉什么？","What isotropy hides")

#bi([回到 FLRW 几何。在随物质运动的标架中，三个空间截面都是 $cal(X)$，三个含时间截面都是 $-cal(A)$。观察者随便朝哪个方向运动，都只会读到如下的三元组，次序可以交换。],[In the comoving FLRW frame all spatial sections are $cal(X)$ and all temporal curvature entries are $-cal(A)$. Motion in any direction gives the following triple up to permutation.])
$ (X,Y,Y), quad X=cal(X), quad Y=X+t(X-cal(A)). $

#bi([构造一个对称的二次响应，其中 $beta$ 可以任意指定。],[Consider a symmetric quadratic response with an arbitrary coefficient $beta$.])
$ J(a,b,c)=2(a b+b c+c a)-(a^2+b^2+c^2), $
$ f=B+alpha(a+b+c)+beta J(a,b,c). $

#bi([代入发现 $J(X,Y,Y)=4X Y-X^2$。对 $Y$ 是一次式，因而对 $t$ 也是一次式。令 $F(X)=B+3alpha X+3 beta X^2$，则],[Substitution gives $J(X,Y,Y)=4X Y-X^2$. It is affine in $Y$ and therefore in $t$. For $F(X)=B+3alpha X+3 beta X^2$,])
$ f(X,Y,Y)=F(X)+2/3 (Y-X) F'(X)=rho+t(rho+P). $

#bi([最后一个等号正好用到 #j(28) 的压力。任何运动观察者都能把这个非线性背景规律解释成同一个能量动量张量。若能独立测量密度和曲率，当然仍可直接检验 $F$。这里只检查换系时是否自洽。],[The last equality uses the pressure in #j(28). Every moving observer can interpret this nonlinear background law using a common stress tensor. Independent density and curvature measurements could still test $F$ directly. We are testing frame consistency alone.])
#panel(warn:true)[#bi([所有 FLRW 数据甚至看不见 $[(a-b)(b-c)(c-a)]^2$。任意倍地加上这一项，共动和运动观察者的全部读数都不变。],[Even the complete FLRW family misses $[(a-b)(b-c)(c-a)]^2$. Adding any multiple leaves all comoving and boosted readings unchanged.])]

#sec(36,V,"让两个方向弯得不同","Let two directions bend differently")

#bi([在 #j(31) 的局部几何里取不同的斜率 $U,V$。沿着运动参数 $t$ 展开二次响应，$t^2$ 的系数恰好是 $-beta(U-V)^2$。用三个运动状态就能消去未知的常数和一次项。],[Return to #j(31) with unequal slopes $U,V$. The coefficient of $t^2$ is exactly $-beta(U-V)^2$. Three motion settings cancel the unknown constant and linear terms.])
$ f(0)-2 f(1)+f(2)=-2 beta(U-V)^2. $
#chart("frame")
#caption(bi([左图在 $beta=1$ 时减去两端点连线，比较 $U=V$ 与 $U=-V=1$。右图为独立系数的维数。到八次时，依次为 41、13 和 2。#data("ranks.csv")],[Left, the deviation from the endpoint chord for $beta=1$, comparing $U=V$ and $U=-V=1$. Right, dimensions of the surviving coefficient spaces. At degree eight they are 41, 13 and 2. #data("ranks.csv")]))

#bi([这里 $f(t)$ 是沿该线的读数。$t=1,2$ 分别对应速度 $1/sqrt(2)$ 和 $sqrt(2/3)$，每处各用一正一反两位观察者。加上静止者，一共五个能量读数。],[Here $f(t)$ denotes the reading on this line. At $t=1,2$ the speeds are $1/sqrt(2)$ and $sqrt(2/3)$. Use both directions at each speed and one resting observer, for five energy readings.])

#bi([若能量读数的独立误差标准差均为 $sigma$，曲率和换系精确，则二阶差的标准差为 $sqrt(1+4/2+1/2) sigma$。方向差翻倍，理想信号变成四倍。],[With independent energy errors of standard deviation $sigma$ and exact geometry and boosts, the second difference has standard deviation $sqrt(1+4/2+1/2) sigma$. Doubling the slope contrast quadruples the ideal signal.])

#sec(37,V,"为什么八次时剩下十三个自由度？","Why thirteen freedoms at degree eight?")

#bi([令 $cal(P)_d$ 是总次数不超过 $d$ 的对称多项式空间，维数 $N_d$。三个基本对称式 $e_1,e_2,e_3$ 的次数分别为 1、2、3。数出所有 $i+2j+3k lt.eq d$ 的非负整数解，就得到 $N_d$。],[Let $cal(P)_d$ be symmetric polynomials of total degree at most $d$, of dimension $N_d$. The elementary symmetric polynomials $e_1,e_2,e_3$ have degrees 1, 2 and 3. Count nonnegative integer solutions of $i+2j+3k lt.eq d$ to get $N_d$.])

#bi([要求对每个 FLRW 世界，$f(X,Y,Y)$ 关于 $Y$ 为仿射。记 $F(X)=f(X,X,X)$，对称性给出 $f(X,Y,Y)=F(X)+2/3 (Y-X) F'(X)$。这一限制在对角线上可留下全部 $d+1$ 个系数。证明如下。],[Require $f(X,Y,Y)$ to be affine in $Y$ in every FLRW world. Put $F(X)=f(X,X,X)$. Symmetry gives $f(X,Y,Y)=F(X)+2/3 (Y-X) F'(X)$. All $d+1$ coefficients on the diagonal are possible. To see this put])
$ m=(a+b+c)/3, quad V=a^2+b^2+c^2-3m^2, $
$ U=(a-m)(b-m)(c-m). $

#bi([在 $(X,Y,Y)$ 上令 $delta=X-Y$。此时 $delta^2=3V/2$，$delta^3=27U/2$。把 $F(X)-(X-m)F'(X)$ 在 $m$ 展开，得],[On $(X,Y,Y)$ put $delta=X-Y$. Then $delta^2=3V/2$ and $delta^3=27U/2$. Expand $F(X)-(X-m)F'(X)$ at $m$ to obtain])
$ F(m)-sum_(j=2)^d frac(j-1,j!) F^((j))(m) (2delta/3)^j. $

#bi([缺少一次项，所以所有幂都能用 $V,U$ 表示，给出一个对称延拓。另一方面，任何在重复根上消失的对称多项式都含因子 $Delta=(a-b)^2(b-c)^2(c-a)^2$。交换两变量使差的奇次幂消失，故每个差至少出现两次。],[With no linear term, all powers can be written using $V,U$, giving a symmetric extension. Any symmetric polynomial vanishing at repeated roots is divisible by $Delta=(a-b)^2(b-c)^2(c-a)^2$. Exchanging two variables eliminates odd powers of their difference, so each difference occurs at least twice.])
#panel[$ dim cal(K)_"iso"=(d+1)+N_(d-6), quad N_(j<0)=0. $

#bi([八次时是 $9+4=13$。#code("directions.py") 逐项检查这个延拓。],[At degree eight this is $9+4=13$. #code("directions.py") verifies the extension on monomials.])]

#sec(38,V,"一张可以精确复核的整数表","An integer certificate you can check")

#bi([把未知的 $f$ 写成 $e_1^i e_2^j e_3^k$ 的线性组合。选三个整数 $x,y,z$，把三个运动状态的特征值排成一行。],[Expand the unknown $f$ in monomials $e_1^i e_2^j e_3^k$. Choose integers $x,y,z$ and list the triples at three motion settings.])
$ (2x,2x,2x) quad (x+y,x+z,2x) quad (2y,2z,2x). $

#bi([在每个单项式上取首项减两倍中项再加末项。得到一行整数系数，与未知系数向量的内积必须为零。$y=z$ 对应各向同性，$y != z$ 则让两个方向有不同斜率。],[For every monomial take the first value minus twice the middle value plus the last. The resulting integer row must annihilate the unknown coefficient vector. Setting $y=z$ gives isotropic probes, while $y != z$ gives unequal slopes.])
#tbl((.95fr,1.12fr,1.4fr,1.35fr,1fr),[#bi("次数","Degree")],[$N_d$],[#bi("各向同性秩","Isotropic rank")],[#bi("新增独立行","Added rank")],[#bi("剩余维数","Free")],
[2],[4],[1],[1],[2],
[4],[11],[6],[3],[2],
[6],[23],[15],[6],[2],
[8],[41],[28],[11],[2],
[10],[67],[45],[20],[2])

#bi([八次时删去恒为零的两列 $1,e_1$，余下 $39 times 39$ 的行列式对素数 1,000,003 取余为 858,038。故行列式在整数上不为零。39 条标量约束恰好独立，只有常数与截面和两列保留下来。],[At degree eight drop the zero columns for $1,e_1$. The $39 times 39$ determinant is 858,038 modulo the prime 1,000,003. It is nonzero over the integers. The 39 scalar constraints are independent and leave precisely the constant and sectional sum.])
#panel(warn:true)[#bi([这是给定次数上限时的精确结论。高次单项式在噪声下可能非常病态。39 行代表 39 条代数条件，绝不代表 39 个真实的天体或巡天数据点。],[The result is exact for this degree cap. High powers may be very ill-conditioned with noise. The 39 rows count algebraic constraints. They are hypothetical tests with no claim of 39 observed objects.])]
#caption(bi([矩阵见 #data("certificate.csv")。每行给出几何参数与单项式的二阶差。],[See #data("certificate.csv") for geometry parameters and the monomial second differences in each row.]))

#sec(39,V,"把推出来的形式送回宇宙","Returning the derived form to the sky")

#bi([若接受 #j(30) 的前提且 $alpha != 0$，现在可将 $F(cal(X))=B+3alpha cal(X)$ 代回 #j(28)。能量读数、加速度和速度变化同时确定。],[Accept #j(30) with $alpha != 0$. Insert $F(cal(X))=B+3alpha cal(X)$ in #j(28). The density reading, acceleration and change in Hubble rate now obey])
$ 3(H^2+K/a^2)=frac(rho-B,alpha), quad
 frac(dot.double(a),a)=-frac(rho+3P+2B,6alpha), $
$ dot(H)-K/a^2=-frac(rho+P,2alpha). $

#bi([再加平直空间和单一守恒尘埃，背景恰好成为 #j(17) 的基准。设 $Omega=rho_0 slash (3alpha H_0^2)$，拟合得到],[Add flatness and a single conserved dust component. This gives exactly the benchmark of #j(17). Put $Omega=rho_0 slash (3alpha H_0^2)$. The fit gives])
$ (H/H_0)^2=1+Omega[(1+z)^3-1], quad Omega=2b/3 approx 0.2975. $

#bi([13 个距离只给出 $L approx 29.52$ 和这个比例。若没有外部密度与尺度标定，$alpha$ 仍未知。把常量真空能加进 $rho$，同时往 $B$ 加相同常数，观测也不变。],[The thirteen distances give $L approx 29.52$ and this ratio. Without absolute density and ruler calibration $alpha$ remains unknown. Adding constant vacuum density to $rho$ and shifting $B$ by the same amount leaves observations unchanged.])

#sub("换一种物质，也能写出同一族曲线","The same histories from another substance")

#bi([反过来，取平直、$B=0$，令 $P=A rho-D rho^(-nu)$。守恒给出 $rho^(1+nu)=D slash (1+A)+C a^(-3(1+A)(1+nu))$，于是 $p=2(1+nu)$、$n=3(1+A)(1+nu)$。这是修正 Chaplygin 气体的背景形式。#refc(9)],[Conversely take flat space, $B=0$, and $P=A rho-D rho^(-nu)$. Conservation gives $rho^(1+nu)=D slash (1+A)+C a^(-3(1+A)(1+nu))$, hence $p=2(1+nu)$, $n=3(1+A)(1+nu)$. This is the modified Chaplygin gas background form.#refc(9)])
#proof([要求 $A,nu != -1$ 并取正密度分支。代数对应既不能保证声速合理、扰动稳定，也不能保证与早期宇宙兼容。],[Use $A,nu != -1$ and positive density. The algebraic correspondence guarantees no viable sound speed, stability or early history.])

#sec(40,V,"即使知道全部膨胀史","Even a complete expansion history")

#bi([考虑一个更难排除的对手。给某个协变引力作用量加一项，其中 $C_(a b c d)$ 是外尔张量，记录黎曼曲率中去掉里奇收缩后剩下的部分。],[Consider a harder alternative. Add a term to a covariant gravitational action using the Weyl tensor $C_(a b c d)$, the trace-free part of Riemann curvature.])
$ I_C=gamma integral dif^4 x sqrt(-det g) W, quad W=C_(a b c d) C^(a b c d). $

#bi([FLRW 时空中外尔张量为零。对这项做一次变分，每一项都至少带一个未变分的外尔张量。于是附加的场方程在整个 FLRW 家族上为零。无论背景测得多准，完全相同的物质都能给出完全相同的背景解。#refc(13)],[In FLRW the Weyl tensor vanishes. Every term in the first variation contains at least one unvaried Weyl tensor. The extra field equation therefore vanishes on every FLRW geometry. The same matter gives exactly the same background solutions, at arbitrary background precision.#refc(13)])

#bi([这个响应满足协变守恒。对紧支撑的无穷小坐标变化 $delta g_(a b)=nabla_a xi_b+nabla_b xi_a$，作用量不变。把变分中的导数分部积分移到响应张量，任意 $xi$ 的系数必须为零。],[The response is covariantly conserved. Under a compactly supported infinitesimal diffeomorphism $delta g_(a b)=nabla_a xi_b+nabla_b xi_a$ the action is unchanged. Integrate by parts. The coefficient of each arbitrary $xi$ forces the divergence of the response to vanish.])

#sub("还能藏过有限阶的扰动计算","Hiding from finite perturbation orders")

#bi([若改用 $W^m$，在共形平坦背景上 $g=g_0+epsilon h$，外尔张量从一阶起，作用量附加项从 $2m$ 阶起。场方程的附加项最早在 $2m-1$ 阶出现。只要允许任意高次项，总能让有限阶计算漏掉某个响应。],[For $W^m$ around a conformally flat background $g=g_0+epsilon h$, Weyl curvature starts at first order. The added action starts at order $2m$ or later, and its field equation at $2m-1$ or later. With unbounded degree, some response always escapes a finite perturbative truncation.])
#panel(warn:true)[#bi([这是数学上的区分能力检验。高阶导数可能带来额外自由度与稳定性问题。本文不把这种改动当作可靠的基本理论。],[This is a test of distinguishability. Higher derivatives can introduce extra degrees of freedom and stability problems. No fundamental viability is assumed.])]

#sec(41,V,"给看不见的项一次现身机会","Making the hidden term visible")

#bi([让两根空间轴一伸一缩，第三根不动。选体积保持不变的度规，用 $w(t)$ 控制剪切。此处 $t$ 又是物理时间。],[Stretch one spatial axis and compress a second, keeping the third fixed. Choose a volume-preserving metric with shear described by $w(t)$. Here $t$ is physical time again.])
$ dif s^2=-dif t^2+e^(2w) dif x^2+e^(-2w) dif y^2+dif z^2. $

#bi([从这个度规直接构造联络和曲率。$sqrt(-det g)=1$。用四维恒等式 $W="Riem"^2-2"Ric"^2+cal(R)^2 slash 3$ 收缩，得到],[Compute the connection and curvature directly from the metric. With $sqrt(-det g)=1$ and the four-dimensional identity $W="Riem"^2-2"Ric"^2+cal(R)^2 slash 3$, contraction gives])
$ cal(R)=2 dot(w)^2, quad W=4 dot.double(w)^2+16/3 dot(w)^4. $

#bi([按单位坐标体积考虑作用量，取紧支撑的剪切变化。分别计算两项的欧拉–拉格朗日导数。],[Work per unit coordinate volume and vary the shear with compact support in time. The two Euler–Lagrange derivatives are])
$ frac(delta integral cal(R) dif t,delta w)=-4 dot.double(w), quad
 frac(delta integral W dif t,delta w)=8 w^((4))-64 dot(w)^2 dot.double(w). $
#panel[#bi([取局部曲线 $w=epsilon t^4 slash 24$。在 $t=0$，连黎曼张量都为零。第一项响应为零，第二项却为 $8 epsilon$。只给观察者这一点的曲率，无法恢复第二项。],[Choose $w=epsilon t^4 slash 24$ locally. At $t=0$ even the Riemann tensor vanishes. The first response is zero while the second is $8 epsilon$. The curvature at the event is insufficient to recover the latter.])]

#bi([这一条变化方向足以证明两个作用量给出的方程不同。它没有求出整套非均匀宇宙解。#j(30) 的空间块前提恰好排除了这条高阶导数通道。],[A single variation suffices to distinguish the equations. It does not solve the full inhomogeneous problem. The spatial-block premise in #j(30) excludes precisely this higher-derivative channel.])
#caption(bi([#code("curvature.py") 从度规分量计算，结果在 #data("weyl.csv")。],[#code("curvature.py") starts from metric components. Results in #data("weyl.csv").]))

#sec(42,VI,"八位观察者，同一速率","Eight observers at one speed")

#bi([八次多项式的上限是谁定的？把它去掉。现在给每组三个曲率特征值一格，格子里可以填任意能量密度。只检验一件事。不同方向的观察者查表后，读数能否来自同一个张量？],[Who imposed degree eight? Drop that ceiling. Give each unordered triple of curvature eigenvalues one cell that may contain any energy density. Ask one question. Can observers moving in different directions read this table and agree on a common tensor?])

#bi([沿用 #j(30) 的对称函数 $f$。曲率以固定单位表示。选一组没有平面间混合项的局部几何，按下面的顺序记六个分量。令 $0 lt.eq r lt.eq 1$，以下两处正负号独立。],[Keep the symmetric function $f$ of #j(30). Measure curvature in a fixed unit. Choose local geometries with no cross-plane entries and name their six components as follows. For $0 lt.eq r lt.eq 1$, take the two signs independently.])
$ (A,B,C,D,E,F)=(R_(1212),R_(1313),R_(2323),R_(0101),R_(0202),R_(0303)), $
$ n=(plus.minus sqrt(r),plus.minus sqrt(1-r),0), quad u=sqrt(3)e_0+sqrt(2)n. $

#bi([速率都是 $sqrt(2/3)$。同一组 $r$ 内，把不同符号的能量读数平均。能流项和交叉项全部抵消。],[All speeds are $sqrt(2/3)$. Average the energies over the sign choices at a fixed $r$. Energy flux and cross terms cancel.])
$ overline(rho)(r)=3 T_(00)+2r T_(11)+2(1-r) T_(22). $
#panel[#bi([取 $r=0,1/2,1$，分别要两人、四人、两人。中间四人的平均值必须正好等于两端平均值的中点。这个要求没有用到任何引力方程。],[At $r=0,1/2,1$ we need two, four and two observers. The mean of the middle four must be the midpoint of the two endpoint means. No field equation has entered.])]

#bi([接下来要算的是八个人各自查的是哪一格。令 $m=(-n_2,n_1,0)$。每个人用自己的正交空间标架],[Which cell does each observer read? Put $m=(-n_2,n_1,0)$. Use the orthonormal rest triad])
$ h=sqrt(2)e_0+sqrt(3)n, quad m, quad e_3. $
#proof([每次比较在一个事件完成。换一行检验可以换局部几何。同一张表适用于这些几何是额外假设。],[Each comparison is at one event. Different rows can use different geometries. Sharing a table across them is an additional hypothesis.])

#sec(43,VI,"为什么只换方向就能做插值？","Interpolation by turning")

#bi([在平面 $h ∧ m,h ∧ e_3,m ∧ e_3$ 的基底中，曲率块分成一个数 $s$ 和一个二阶方阵 $Q$。把上一页的标架直接代入黎曼张量，得到],[In the plane basis $h ∧ m,h ∧ e_3,m ∧ e_3$ the curvature block splits into one scalar $s$ and a two-by-two matrix $Q$. Substitute the preceding triad in the Riemann tensor to obtain])
$ s=3 A+2((1-r)D+r E), $
$ Q=mat(3(r B+(1-r)C)+2F,sqrt(3)(C-B)n_1 n_2;
 sqrt(3)(C-B)n_1 n_2,(1-r)B+r C). $

#bi([例如 $h ∧ m=sqrt(2)e_0 ∧ m+sqrt(3)e_1 ∧ e_2$。符号只影响 $Q$ 的非对角项，特征值不动。同组观察者都查同一格，能量平均也就等于这格的值。],[For example, $h ∧ m=sqrt(2)e_0 ∧ m+sqrt(3)e_1 ∧ e_2$. Sign choices can flip the off-diagonal entries of $Q$ but leave its spectrum unchanged. Every observer in the group reads the same cell, which therefore equals the average.])

#sub("只让一个数变化","Moving one argument")

#bi([取 $A=B=C=c$，令 $2D=x-3c$、$2E=y-3c$、$2F=b-3c$。得到三个特征值 $((1-r)x+r y,b,c)$。由 #j(42) 的能量平均公式，],[Take $A=B=C=c$, $2D=x-3c$, $2E=y-3c$ and $2F=b-3c$. The eigenvalues are $((1-r)x+r y,b,c)$. The energy average in #j(42) now gives])
#panel[$ f((1-r)x+r y,b,c)=(1-r) f(x,b,c)+r f(y,b,c). $]

#bi([若允许任意端点和角度，固定任意两项后，第三项的响应必为仿射。即使只准四个数 $0,1,2,3$，在每条坐标线上对相邻三项各做一次中点检验，也能保证这四个值排在一条直线上。],[With all endpoints and angles allowed, the response is affine in each argument separately. Even if the only levels are $0,1,2,3$, two midpoint checks on adjacent triples on each coordinate line put its four values on a straight line.])

#bi([沿三根轴逐次插值，由对称性，只有四个角点值需要独立指定。记 $e_1=a+b+c$、$e_2=a b+b c+c a$、$e_3=a b c$。],[Interpolate successively along the three axes. Symmetry leaves four independent corner values. Write $e_1=a+b+c$, $e_2=a b+b c+c a$ and $e_3=a b c$. Then])
$ f=b_0+b_1 e_1+b_2 e_2+b_3 e_3. $

#sec(44,VI,"二十个空格，最后只剩两个数","From twenty blank cells to two numbers")

#bi([给三个特征值各选四个刻度 $0,1,2,3$，允许重复，不看顺序，正好有 20 格。记 $f_(i j k)=f(i,j,k)$。固定另两项有十种选择，每种做两次中点检验。20 行的秩为 16。现在多查两行。],[From levels $0,1,2,3$ choose three values with repetition, ignoring order. There are 20 cells. Write $f_(i j k)=f(i,j,k)$. For each of ten pairs of fixed arguments run two midpoint checks. The resulting 20 rows have rank 16. Now add two rows.])
#tbl((2.15fr,1fr,1fr,1fr),[$(A,B,C,D,E,F)$],[$r=0$],[$r=1/2$],[$r=1$],
[$(0,1,0,1,0,0)$],[$f_(012)$],[$f_(012)$],[$f_(003)$],
[$(0,3,2,3/2,1/2,-3)$],[$f_(033)$],[$f_(123)$],[$f_(123)$])

#bi([第一行 $s=2-2r$，$Q$ 的特征值是 $0,1+2r$。第二行 $s=3-2r$，特征值是 $3,2r$。这两行各有一个重复读数。中点条件迫使另外一格与它相等。],[In the first row $s=2-2r$ and $Q$ has eigenvalues $0,1+2r$. In the second $s=3-2r$ and the eigenvalues are $3,2r$. Each row visits one cell twice. The midpoint rule forces the remaining cell to match it.])
$ f_(003)-f_(012)=-2 b_2=0, quad
 f_(033)-f_(123)=-2 b_2-6 b_3=0. $
#panel[#bi([现在只能填 $f_(i j k)=b_0+b_1(i+j+k)$。剩下一个零点和一把标尺。这个四级实验没有预设多项式，也没有使用第二种速率。],[The table must read $f_(i j k)=b_0+b_1(i+j+k)$. An offset and a scale remain. No polynomial degree or second speed was assumed.])]

#bi([若 #j(43) 的插值允许任意实数，取 0 和 3 作锚点，区间外用同一等式反解。上述两个方向检验便能在整个实数域选出 #j(32) 的形式。要把它提升为实际事件上的张量等式，仍须核对那里的观察者。],[With all real arguments in #j(43), anchor at 0 and 3 and solve the same relation backwards outside the interval. These two tests then select the form in #j(32) everywhere. Lifting it to a tensor identity at an actual event still requires observers there.])
#proof([再用 #j(34) 的差张量 $D$。这个速率只看见 $3D_(00)+2 D(n,n)$。取 $D_(00)=2$、空间块为 $-3I$、能流为零就能漏过所有方向。多用一位静止者就能发现它。],[For the tensor difference $D$ of #j(34) this speed probes only $3D_(00)+2D(n,n)$. Taking $D_(00)=2$, spatial block $-3I$ and zero flux fools every direction. A rest observer detects it.])

#sec(45,VI,"多做六次，秩没变，误差呢？","Six more tests without a rank increase")

#bi([以 $M$ 表示方向检验的矩阵。每行按 $1,-2,1$ 把三格相加，重复格合并。设每行的偏差绝对值至多是 $delta$。用表内的两格标定一条直线，记 $S=i+j+k$。],[Each row of $M$ combines three cells with weights $1,-2,1$. Let $norm(M f)_infinity lt.eq delta$. Use two anchors to subtract a line, with $S=i+j+k$.])
$ w_(i j k)=f_(i j k)-(1-S/9) f_(000)-(S/9) f_(333). $

#bi([保留上一页 22 行。另一个设计还用 #data("angular.csv") 中标为 `extra` 的六行。每行还是同一速率、同一组方向。计算能保证的最小常数 $K$，使 $norm(w)_infinity lt.eq K delta$。],[Add the six `extra` rows in #data("angular.csv") to the initial 22, keeping all speeds and angles. Find the smallest $K$ such that $norm(w)_infinity lt.eq K delta$.])
#chart("angular",w:94%)
#caption(bi([两个设计的秩都为 18。最大偏差以 $delta$ 为单位。第 013、023 格的最坏放大倍数从 $29 slash 2$ 降为 $13 slash 2$。],[Both ranks are 18. In units of $delta$ the worst error, at cells 013 and 023, falls from $29 slash 2$ to $13 slash 2$.]))

#bi([*最优性证明。* 删去两列锚点，得矩阵 $A$，剩余偏差为向量 $v$。对每一格 $i$，寻找一组权重 $lambda$ 使 $A^top lambda=e_i$，这里 $e_i$ 是单位向量。于是],[*Certifying optimality.* Delete the anchor columns to get $A$ and collect the remaining deviations in $v$. For cell $i$ find weights $lambda$ with $A^top lambda=e_i$, the coordinate vector. Then])
$ abs(v_i)=abs(lambda^top A v) lt.eq norm(lambda)_1 delta. $

#bi([再找一张表满足 $norm(A v)_infinity=1$ 且 $v_i=norm(lambda)_1$，即证明上界能达到。#code("angular.py") 用线性规划寻找候选，再以有理数精确验算全部 36 对解。#data("stability.csv")],[Exhibit a table with $norm(A v)_infinity=1$ and $v_i=norm(lambda)_1$ to attain the bound. #code("angular.py") uses linear programming for candidates and exact rational arithmetic for all 36 pairs. #data("stability.csv")])
#panel(warn:true)[#bi([误差按二阶差计。若三组均值的误差各不超过 $epsilon$，一行最多误差 $4epsilon$。曲率分错格的风险另算。],[The tolerance applies to a second difference. Errors up to $epsilon$ per mean cost up to $4epsilon$ per row, assuming exact curvature labels.])]

#sec(46,VI,"用有限的表追近连续的律","Approaching a continuum with finite tables")

#bi([把每个单位区间等分为 $m$ 份，得到 $3m+1$ 个刻度和 $N$ 格。误差会随表格一起长大吗？],[Divide each unit interval into $m$ pieces. There are now $3m+1$ levels. How many more relations are needed? Must the error bound grow with the table?])
$ N=binom(3m+3,3), quad "rank"=N-2. $

#bi([从 28 行开始。对每个新格，选一项非整数坐标 $a=k+r$，其中 $k$ 是整数，$0<r<1$。用 #j(43) 以 $k,k+1$ 为端点，按这个 $r$ 选方向。每个新格只加一行。],[Start with 28 rows. In each new cell choose one noninteger argument $a=k+r$ with integer $k$ and $0<r<1$. Use #j(43) with endpoints $k,k+1$ and the angle specified by $r$. Add one row per new cell.])
$ abs(2 f(a,b,c)-2(1-r) f(k,b,c)-2r f(k+1,b,c)) lt.eq delta. $

#bi([两端都少一个非整数坐标。按非整数坐标数排序，新行各自多一个主元，总行数 $N+8$。直线满足精确插值，偏差则至多是两端偏差的较大值加 $delta/2$。最多走三步就回到原来的表。],[Both endpoints have one fewer fractional entry. Order by that count. Each new row has a fresh pivot, giving $N+8$ rows. A line interpolates exactly, so the error grows by at most $delta/2$ beyond the larger endpoint error. In at most three steps we reach the original table.])
#panel[$ norm(w)_infinity lt.eq (13/2+3/2) delta=8 delta. $

#bi([这个保证与表格大小无关。加密时需要更精细的角度和曲率控制。每行仍只用同一种速率。],[This guarantee is uniform in grid size. Refinement demands finer angular and curvature control. Each row still uses a single speed.])]

#bi([例如 $m=16$ 时，49 个刻度给出 20,825 格，20,833 行。若所有二进加密层共用一张连续的表和同一误差界，则由稠密性，整个立方体也满足这个界。],[For $m=16$ there are 49 levels, 20,825 cells and 20,833 rows. If every dyadic refinement uses the same continuous function and bound, density extends the estimate to the entire cube.])

#bi([*只测一层也能给界吗？* 若 $f$ 对最大范数的利普希茨常数为 $L$，直线斜率满足 $3 abs(b_1) lt.eq L$。任一点到最近格点至多 $1 slash (2m)$。用三角不等式，整个立方体的偏差至多 $8 delta+L slash m$。],[*One grid only?* If $f$ is $L$-Lipschitz in the max norm, the calibrated line has $3 abs(b_1) lt.eq L$. Every point is within $1 slash (2m)$ of a grid point. The triangle inequality bounds the error on the entire cube by $8 delta+L slash m$.])
#proof([没有已知的变化率上界时，#j(49) 的反例能躲在格点之间。复核见 #data("refinement.csv")。],[Without a regularity bound, one finite grid cannot do that. Zeros at all tested sums still leave room between samples, as #j(49) demonstrates. Grid checks appear in #data("refinement.csv").])

#sec(47,App,"反推以后，从头演化一次","Integrating the reconstructed laws")

#bi([由一条曲线定义另一条曲线，可能显得过于轻巧。做一次数值闭合检验。先把 #j(29) 的每个响应单独存成函数表，然后从今日向大红移求解方程，检验能否找回同一批读数。],[Defining one curve from another can seem too easy. Run a numerical closure check. Tabulate the two responses in #j(29) separately, then integrate from today towards increasing redshift and see whether the original readings return.])

#bi([将 $H^2$ 除以 $H_0^2$ 得 $X$，把密度除以今日密度得 $F$。只交给积分器 $F(X)$ 的三次埃尔米特插值与标定 $L$。无压守恒和光线传播给出],[Scale $H^2$ by $H_0^2$ to give $X$ and density by today's density to give $F$. Pass only the cubic Hermite interpolant of $F(X)$ and the calibration $L$ to the integrator. Dust conservation and light propagation give])
$ frac(dif X,dif x)=frac(3F,F'), quad frac(dif chi,dif x)=frac(L e^x,sqrt(X)), quad X(0)=1, quad chi(0)=0. $

#bi([两套方程用完全相同的初值。积分时不再调用原来的膨胀率或局部改动函数。表中是两次演化、十三个距离中最大的绝对误差，以及相对尘埃守恒误差的最大值。],[The initial conditions are identical. The solver never calls the original expansion or bump functions. The table reports the maximum absolute distance error across both runs and all thirteen readings, plus the largest relative dust residual.])
#tbl((1fr,1fr,1.3fr,1.4fr),[#bi("分段数","Intervals")],[$Delta x_"max"$],[#bi("距离误差","Distance")],[#bi("守恒误差","Dust residual")],
[2,500],[0.002],[$1.32 times 10^(-7)$],[$1.55 times 10^(-8)$],
[10,000],[0.001],[$9.15 times 10^(-9)$],[$1.03 times 10^(-9)$],
[40,000],[0.0005],[$1.33 times 10^(-9)$],[$1.55 times 10^(-10)$])
#panel[#bi([最细网格重新得到的两个 $q$ 与 $plus.minus 0.2$ 相差都小于 $2 times 10^(-11)$。这检验了构造与演化能否闭合，没有向数据集添加独立观测。],[On the finest grid both reconstructed $q$ values agree with $plus.minus 0.2$ to within $2 times 10^(-11)$. This tests the dynamics and construction together. It adds no independent observation.])]
#caption(bi([每张表另加改动区的两端与中心。#code("dynamics.py") · #data("evolution.csv")],[Each grid also includes both support endpoints and the centre. #code("dynamics.py") · #data("evolution.csv")]))

#sec(48,App,"等二十年再看同一个天体呢？","What if we wait twenty years?")

#bi([盯住 $z_*=0.706$ 的同一个共动光源。两次收到的光之间有 $dif t_e slash dif t_0=1/(1+z)$，下标 e 表示发射，0 表示接收。对 $1+z=a_0 slash a_e$ 连求两次接收时间导数，记 $E=H_e slash H_0$。#refc(16)],[Follow the same comoving source at $z_*=0.706$. Neighbouring rays give $dif t_e slash dif t_0=1/(1+z)$ with e for emission and 0 for reception. Differentiate $1+z=a_0 slash a_e$ twice in reception time. Put $E=H_e slash H_0$.#refc(16)])
$ frac(dot(z),H_0)=1+z-E, quad
 frac(dot.double(z),H_0^2)=frac((1+q_e) E^2,1+z)-E-q_0(1+z). $

#bi([两条历史具有同样的 $H_0,q_0,E$。因此连一阶红移漂移也相同。二阶导数却能区分它们，差值为 $0.4 E^2 slash (1+z_*) approx 0.57861$，单位是 $H_0^2$。],[The two histories agree on $H_0,q_0,E$. Even their first redshift drifts agree. The second derivatives differ by $0.4 E^2 slash (1+z_*) approx 0.57861$ in units of $H_0^2$.])

#sub("差别有多大？","How large is the difference?")

#bi([仅为换算单位，取 $H_0=70$ km/s/Mpc，同时调整 $r_d$ 保持 $L$ 不变。二十年后，共同的一阶速度漂移约 3.40 厘米每秒。真正能区分它们的差别为],[For illustration set $H_0=70$ km/s/Mpc and change $r_d$ to keep $L$ fixed. After twenty years the shared first-order shift is about 3.40 cm/s. The distinguishing contribution is])
$ Delta z approx 5.93 times 10^(-19), quad
 frac(c Delta z,1+z_*) approx 1.04 times 10^(-10) "m/s". $
#panel[#bi([差别只有共同信号的约三亿分之一。这是两条特定曲线的理想计算，忽略了本动加速度和所有仪器效应。一个量在数学上可辨，实测仍可能极难。],[The difference is roughly three billionths of the common signal. This ideal calculation for two particular histories ignores peculiar accelerations and all instrument effects. Mathematical distinguishability can coexist with an extremely demanding measurement.])]
#proof([用 72 位十进制精度积分相邻光线发射、接收时的两个尺度因子。二十年差值与二阶近似的相对偏差约 $2.64 times 10^(-9)$。#data("drift.csv")],[A 72-digit calculation evolves both scale factors for neighbouring rays. At twenty years the relative correction to the quadratic prediction is about $2.64 times 10^(-9)$. #data("drift.csv")])

#sec(49,App,"把精确的证明改成带误差的界","Putting errors into the segment argument")

#bi([#j(32) 沿一条线段比较两个端点和一个内点。设每次比较都允许误差 $delta$。具体说，对于在一个坐标上固定的任意线段 $P Q$ 和指定的 $t in [0,1]$，要求],[In #j(32) a segment check compares two endpoints and an interior point. Allow a tolerance $delta$ per check. For a segment $P Q$ with one coordinate fixed and the required $t in [0,1]$, suppose])
$ abs(f((1-t)P+t Q)-(1-t)f(P)-t f(Q)) lt.eq delta. $

#bi([假定置换对称仍然精确。每一步合并要做两次中点比较，故两步的总误差至多 $4delta$。令 $r=S slash k_*$。若 $0 lt.eq r lt.eq 1$，最后插值只加一个 $delta$。若 $r>1$，$k_*$ 是内点，解回 $h(S)$ 要放大 $r$ 倍。若 $r<0$，内点是零，放大因子为 $1-r$。],[Assume exact permutation symmetry. Each merge takes two midpoint checks, so the two merges cost at most $4delta$. Put $r=S slash k_*$. For $0 lt.eq r lt.eq 1$, final interpolation adds one $delta$. For $r>1$, the interior point is $k_*$ and solving for $h(S)$ multiplies its error by $r$. For $r<0$, zero is inside and the factor is $1-r$.])
$ abs(f(a,b,c)-B-alpha S) lt.eq (4+max(1,r,1-r)) delta. $

#bi([这里 $B,alpha$ 按两个真实锚点定义。锚点各另有 $epsilon$ 的读数误差时，右侧再加 $(abs(1-r)+abs(r))epsilon$。允许曲率坐标也有误差就需要更多正则性。],[The line uses two true anchors. If each is measured to absolute precision $epsilon$, add $(abs(1-r)+abs(r))epsilon$. Errors in the curvature coordinates would require additional regularity.])

#sub("只做有限次，怎样骗过它？","How to fool a fixed list of tests")

#bi([若只查了有限个输入，其截面和为 $S_i$，在仿射解上加 $lambda product_i(S-S_i)^2$ 即可骗过所有已查位置。它在未查处一般不满足换系规则。解析性本身没有堵住这个缺口。],[Given a finite list with sectional sums $S_i$, add $lambda product_i(S-S_i)^2$ to the affine solution. It passes every sampled value but generally fails the boost rule elsewhere. Analyticity alone does not close the gap.])

#sec(50,App,"从欧氏读数到黎曼度量","From Euclidean readings to a Riemannian metric")

#bi([#j(26) 把每个预测送到同一个欧氏空间。现在让参数连续变化，读数就在其中扫出一个曲面。取 $theta=(p,n,T,ln L)$，$C=L_C L_C^top$，定义],[Section #j(26) placed every prediction in the same Euclidean space. As parameters change, the predictions trace a surface. With $theta=(p,n,T,ln L)$ and $C=L_C L_C^top$, define])
$ J=L_C^(-1) frac(partial mu,partial theta), quad
 dif s_"obs"^2 = dif theta^top J^top J dif theta. $

#bi([固定协方差的高斯模型里，这就是费舍尔信息。$J$ 满列秩时，它给参数空间一个黎曼度量。纯幂律上沿 $delta n=(T slash X)delta p$ 走，所有读数不动，这里会退化。],[With Gaussian errors of fixed covariance this is Fisher information. Full column rank gives a Riemannian metric on parameter space. At a pure power, motion along $delta n=(T slash X)delta p$ leaves all readings fixed and the metric degenerates.])

#bi([在基准解附近，让 $T,ln L$ 自由调整。把 $J$ 的前两列投影到后两列张成空间的正交补，记为 $v_p,v_n$。它们的内积矩阵为],[Near the benchmark allow $T,ln L$ to adjust. Project the first two columns of $J$ orthogonally away from the last two. The resulting vectors $v_p,v_n$ have Gram matrix])
$ G_"obs" approx mat(190.500,-163.786;-163.786,141.119), quad
 cos angle(v_p,v_n) approx -0.998935. $

#bi([两个方向几乎正好相反。若 $n$ 固定，$p$ 的单位噪声尺度为 $1 slash norm(v_p)=0.07245$。若 $n$ 也能调，取 $(G_"obs"^(-1))_(p p)$ 的平方根得 1.5702。相差 21.67 倍。],[The directions almost oppose each other. With $n$ fixed, the unit-noise scale of $p$ is $1 slash norm(v_p)=0.07245$. If $n$ can vary, the square root of $(G_"obs"^(-1))_(p p)$ gives 1.5702, a factor of 21.67 larger.])
#panel[#bi([这是局部线性误差尺度。这里的曲面描述预测能不能被区分，它与四维物理时空具有不同的点、方向和度规。],[These are local linear noise scales. The surface describes distinguishability of predictions. Its points, directions and metric are distinct from those of physical spacetime.])]
#caption(bi([#code("metric.py") 用复步长求导，并以五点差分复核。#data("metric.csv")],[#code("metric.py") uses complex-step derivatives checked by five-point differences. #data("metric.csv")]))

#sec(51,App,"能否只用一串加减号？","Can we just add and subtract?")

#bi([先把理论固定在基准附近。希望只用一个数检验 $p$ 发生的微小变化，还要求它对 $n,T,ln L$ 的微小误差一阶不敏感。这个要求能唯一选出最灵敏的线性组合，差一个整体正负号。#refc(17)],[Work locally at the reference law. Seek one number sensitive to a small change in $p$ but insensitive to first-order errors in $n,T,ln L$. This picks a most sensitive linear combination, unique up to sign.#refc(17)])

#bi([令 $P$ 投影到这三个干扰方向的正交补，$j_p$ 是白化后的 $p$ 导数，$mu_*$ 为基准预测。取],[Let $P$ project onto the orthogonal complement of those three nuisance directions. Let $j_p$ be the whitened derivative in $p$ and $mu_*$ the reference prediction. Take])
$ v=frac(P j_p,norm(P j_p)), quad w=L_C^(-top) v, quad Z=w^top (Y-mu_*). $

#bi([有 $w^top C w=1$。在所有单位噪声且消去干扰方向的线性组合中，柯西不等式给出 $abs(v^top j_p) lt.eq norm(P j_p)$，上述选择正好取等。把十三个距离残差按原文件顺序乘以下列权重再相加。],[Then $w^top C w=1$. Among unit-noise contrasts orthogonal to the nuisance directions, Cauchy's inequality gives $abs(v^top j_p) lt.eq norm(P j_p)$. The stated choice attains equality. Multiply the thirteen residuals in file order by these weights and add.])
#tbl((.8fr,1fr,1fr,1fr,1fr,1fr,1fr,1fr),
[$i$],[1],[2],[3],[4],[5],[6],[7],
[$w_i$],[−4.889],[0.542],[1.189],[1.199],[1.278],[0.773],[0.013],
[$i$],[8],[9],[10],[11],[12],[13],[],
[$w_i$],[−0.828],[−2.721],[−0.255],[−0.623],[2.421],[−0.071],[])

#bi([结果为 $Z approx -1.966$。若只让 $T,ln L$ 调整，重新选权重，结果变成 $+0.650$。连变化指向哪一边都会因允许变化的物理量而改变。],[This gives $Z approx -1.966$. If only $T,ln L$ may adjust, the optimal weights change and the result is $+0.650$. Even the inferred direction depends on which quantities are allowed to vary.])
#panel(warn:true)[#bi([基准的两个连续参数也是从这一份数据拟合的。这两个数描述局部敏感性，没有给出新的独立显著性。逐项贡献见 #data("contrasts.csv")。],[Two continuous reference parameters were fitted on this same sky. The numbers describe local sensitivity and provide no independent significance claim. See #data("contrasts.csv") for the individual contributions.])]

#sec(52,App,"下一步最值得新增哪种信息？","Which information would help next?")

#bi([如果明天再给一笔观测时间，我会先问希望排除哪两个对手。三种常被混在一起的问题，需要的实验完全不同。],[Given more observing time, I would first ask which two alternatives we want to separate. Three often conflated questions call for different experiments.])

#sub("两个指定的膨胀史","Two specified expansion histories")

#bi([在 #j(24) 的窄区间例子里，测点应避开中心。实际设计要用仪器的红移权重函数对两条曲线卷积，再以预测差与误差之比选择位置。新测量与旧读数若相关，就要比较扣除旧信息后的条件分布。],[For the narrow features in #j(24) avoid the centre. Convolve both histories with the instrument's redshift weights before comparing the separation to noise. If the new measurement correlates with earlier ones, use the conditional distributions given the old data.])

#sub("引力和物质，究竟哪边变了？","Did gravity change, or the source?")

#bi([独立测量物质的稀释规律，比继续把同一条膨胀曲线描细更有针对性。结构增长、速度和透镜可以联合检验候选方程在非均匀情形下的不同预测。还须给出物质扰动、偏差和光传播模型，才能把这些读数组合起来。],[An independent measurement of matter dilution addresses the ambiguity directly. Growth, velocities and lensing can test different inhomogeneous predictions. This requires models of matter perturbations, bias and light propagation before combining readings.])

#sub("二阶与更高阶的引力方程","Second-order versus higher-order equations")

#bi([#j(41) 给了一个明确的设计方向，去找有潮汐形变且随时间变化的过程。需要先为两个具体理论指定初态、源和仪器响应，才能把剪切算例变成观测预测。],[Section #j(41) points to time-dependent tidal distortions. Turning that shear calculation into a prediction requires initial data, sources and an instrumental response for two specific theories.])
#panel(warn:true)[#bi([本文没有用这些额外观测来挑选引力理论。它们是还没有完成的检验。],[These further observations have not been used here to select a gravity theory. They are open tests.])]

#sec(53,App,"结果能复算到哪一步？","What can be reproduced?")

#bi([主程序、数据说明和这份手稿的源文件放在同一个公开目录。#out(repo,[打开本篇目录])。仓库附有逐项无损的输入，完整计算可在本机离线进行。另有一个选项重新下载两个固定版本的纯文本文件，校验原文和数值。],[The programs, data notes and manuscript source are in the #out(repo,[public study folder]). Bundled numerical inputs allow a full offline run. An optional mode retrieves two pinned plain-text files and checks both file and numerical digests.])
#tbl((1.33fr,1.8fr),[#bi("问题","Question")],[#bi("入口","Entry point")],
[#bi("十三个原始读数","Reported measurements")],[#code("observations.py")],
[#bi("速度界、曲率与顺序","Speed, curvature and order")],[#code("sensitivity.py") · #code("order.py")],
[#bi("精确反演","Exact inversion")],[#code("quartets.py")],
[#bi("曲线与统计拟合","Histories and statistics")],[#code("histories.py") · #code("inference.py")],
[#bi("反例与可辨性","Histories and distance")],[#code("twins.py") · #code("information.py")],
[#bi("局部信息度量","Local information")],[#code("metric.py")],
[#bi("演化与漂移","Evolution and drift")],[#code("dynamics.py")],
[#bi("方向与外尔项","Direction and Weyl term")],[#code("directions.py") · #code("curvature.py")],
[#bi("单速方向检验","Single-speed tests")],[#code("angular.py")],
[#bi("复算与独立校验","Reproduce and check")],[#code("reproduce.py") · #code("verify.py")])

#sub("核对时请留意三件事","Three checks when reproducing")

#bi([第一，$r_d$ 在整段历史保持不变。这里没有用早期宇宙的演化模型计算它。第二，拟合用发布文件中的完整协方差，删箱时把同箱读数成对删掉。第三，数值优化的初值范围、积分精度和模拟种子都列在程序中。],[First, $r_d$ is constant over the interval. No early-universe evolution is used to compute it. Second, fits use the release covariance. Both measurements in a held-out pair are removed together. Third, optimization starts, integration orders and simulation seeds are in the programs.])
#panel[#bi([不装 Python 也可以试试。将 #code("explore.html") 下载后用浏览器打开，改变历史的宽度、指数假设、方向差或二十格表中的任意非锚点读数，看看哪些读数跟着改变。],[To explore without Python, download #code("explore.html") and open it locally. Change a feature width, an exponent, a directional contrast or any unanchored cell in the table. Watch which readings move.])]
#caption(bi([详见 #code("DATA.md")。图表保留主要有效位数，结论用未舍入的计算值。],[See #code("DATA.md"). Charts use rounded displays. Calculations use unrounded values.]))

#sec(54,App,"回到一开始那个问题","Returning to the original question")

#bi([我觉得最值得留下的是两种很不一样的“足够”。],[The word “enough” has two quite different meanings here.])

#bi([在约定的观测假设和同时置信界内，光凭几项距离就能判断宇宙曾经减速，又曾经加速。这很强。可是把手指按在表格上一行，问“偏偏在这里呢”，两条读数完全相同的历史就能给出相反答案。],[A handful of distances is enough to constrain every admissible expansion history in the observation model. Within the stated statistical bounds, expansion slowed and later sped up. Yet point to a single row and ask “what about right here?” and two histories agreeing on every reading can answer in opposite ways.])

#bi([同样，四个时钟足以在一族方程中认出两个指数。有能力认出它们的根源，是事先规定了哪些差值比在换单位和换时间原点后必须保留。删掉这两个条件，反例立刻回来。],[Four clocks can identify two exponents in one family because we specified which ratios must survive a change of units or a shift of origin. Remove those conditions and the counterexamples return.])

#bi([最后，用能量读数的换算关系加上空间曲率足够的前提，确实会得到爱因斯坦张量和常数项。最重的一条假设是每个局部观察者都能只看自己的空间曲率块，而且这一点在所有局部世界都成立。若它失效，连整个膨胀史都可能漏掉一条引力响应。],[Finally, the energy transformation law combined with spatial-curvature sufficiency yields the Einstein tensor and a constant term. The strongest step is allowing every local observer in every local geometry to use the spatial block alone. Without it even the complete expansion history can miss a gravitational response.])

#bi([我最喜欢的是那张二十格的表。多问六个问题，代数上没有排除任何新答案，带误差的结论却精确了一倍多。重复与冗余能带来什么信息，取决于我们容许多大的误差。],[The twenty-cell table is my favourite example. Six extra questions eliminate no further exact answers, yet more than halve the worst error. What redundancy buys depends on how accurately we can ask a question.])
#panel[#bi([*留给下一次散步的问题。* 给定任何两个都能解释现有读数的理论，能否在出发前写下一个它们必然回答得不一样、而仪器又确实能问的问题？],[*A question for the next walk.* Given two theories that explain the existing readings, can we write down in advance one question that they must answer differently and that an instrument can actually ask?])]
#proof([本文沿用信息的统计可辨性。用局部视界的熵和热流关系导出场方程是另一条有自身物理前提的路线。#refc(15) 本文没有推导量子引力，也没有就暗物质或暗能量的微观来源作出判定。],[Information here means statistical distinguishability. Entropy and heat flow at local horizons offer a distinct route with its own physical assumptions.#refc(15) This note derives no quantum gravity or microscopic account of the dark components.])

#sec(55,Ref,"观测与几何读数","Observations and geometry")

#bi([下列条目均可点击。各项推导用本文符号重写。],[Entries are clickable. The derivations use the conventions of this note.])
#src(1,"https://arxiv.org/html/2503.14738v3",[DESI Collaboration (2025). DESI DR2 Results II. Measurements of Baryon Acoustic Oscillations and Cosmological Constraints.],
[表 4、第二至三节。红移箱、模板、系统误差和体积距离。使用合并的 LRG3+ELG1 一行。],[Table 4 and Sections II–III. Bins, templates, systematics and volume distance. We use the combined LRG3+ELG1 row.])
#src(2,pin+"mean.txt",[CobayaSampler, bao_data. DESI DR2 ALL GCcomb · mean.],
[固定版本 bb0c1c9。原始文件含有效红移、比值和观测量名称。六个径向读数是四点实验唯一的天文输入。],[Revision bb0c1c9. Effective redshifts, ratios and observable names. The six radial readings alone enter the sky quartets.])
#src(3,pin+"cov.txt",[CobayaSampler, bao_data. DESI DR2 ALL GCcomb · covariance.],
[与上条同一版本。按原文件顺序使用完整的 13 行和 13 列。主表中的误差由对角线开方得到。],[Same revision. Full 13 by 13 matrix in the release ordering. Marginal errors come from its diagonal.])
#src(4,"https://arxiv.org/pdf/0712.3457#page=2",[C. Clarkson, B. Bassett and T. H.-C. Lu. A general test of the Copernican Principle.],
[式（1）和（2）的 FLRW 距离关系。本文 $k$ 的正号表示闭空间，与论文的曲率密度符号相反。],[FLRW distances in equations (1) and (2). Our positive $k$ denotes closed space, opposite to the paper's density convention.])
#src(5,"https://arxiv.org/pdf/1105.3838#page=3",[W. Sutherland. A cosmic speed-trap.],
[第三节。用不同红移的体积和径向标准尺检验加速的早期推导，包含曲率讨论。],[Section 3. An early derivation of the acceleration test using volume and radial rulers at different redshifts, including curvature.])

#sec(56,Ref,"加速检验、刻度与物质","Acceleration, scales and matter")
#src(6,"https://arxiv.org/pdf/2610.40785#page=4",[L. Herold, G. E. Addison and A. G. Riess (2026). Model-independent and reconstruction-free evidence for cosmic acceleration from DESI baryon acoustic oscillations.],
[预印本式（15）的线性比较与平直情形的 $g-V$ 相差正因子。该文已有 DESI DR2 多重比较分析。这里采用另一套同时界与曲率修正。],[Their preprint's equation (15) is proportional to our flat $g-V$ contrast. It already treats multiple comparisons in DESI DR2. Our joint bounds and curvature penalty are worked out separately.])
#src(7,"https://arxiv.org/pdf/1406.0064#page=10",[P. Pasteczka. Scales of quasi-arithmetic means determined by invariance property.],
[命题 2、3。平移不变与齐次准算术平均。本文的锚点证明直接处理读数的差值比。],[Propositions 2 and 3 on translation invariance and homogeneous quasi-arithmetic means. We reason directly with anchored ratios.])
#src(8,"https://arxiv.org/pdf/0807.3548#page=3",[V. Sahni, A. Shafieloo and A. A. Starobinsky. Two new diagnostics of dark energy.],
[式（2.5）及（2.8）。平方与立方组合的 $O m$ 诊断。本文把两个指数都作为未知量。],[Equations (2.5) and (2.8) for the $O m$ diagnostic. We allow both exponents to vary.])
#src(9,"https://arxiv.org/pdf/gr-qc/0411015#page=3",[U. Debnath, A. Banerjee and S. Chakraborty. Role of Modified Chaplygin Gas in Accelerated Universe.],
[式（7）、（8）。由守恒积分得到密度与尺度因子的关系。],[Equations (7) and (8). Integrating conservation yields density as a function of scale factor.])
#src(10,"https://arxiv.org/pdf/astro-ph/0702615#page=1",[M. Kunz. The dark degeneracy.],
[关于引力读数与暗成分分拆的简并。本文还允许改变背景引力响应。],[Degeneracy in decomposing the dark sector using gravity. Here the background gravitational response may vary too.])

#sec(57,Ref,"场方程、信息和适用范围","Field equations and information")
#src(11,"https://arxiv.org/pdf/1505.01403#page=5",[D. Giulini. Dynamical and Hamiltonian formulation of General Relativity.],
[式（9）及其下方的解释。爱因斯坦张量的观察者分量等于空间截面曲率之和。这个几何恒等式先于场方程。],[Equation (9) and discussion. The observer component is a sum of sectional curvatures. This geometric identity precedes any field equation.])
#src(12,"https://arxiv.org/pdf/1306.4354#page=20",[J. Navarro. On second-order, divergence-free tensors.],
[定理 5.3。只依赖度规及其前两阶导数的自然、无散度二指标张量由 Lovelock 张量张成。本文空间曲率足够的假设走的是另一条路，未证明两组假设等价。],[Theorem 5.3 classifies second-order divergence-free natural two-tensors by a Lovelock basis. Our spatial sufficiency assumptions have not been shown equivalent to these hypotheses.])
#src(13,"https://arxiv.org/pdf/1012.5202#page=2",[N. Deruelle, M. Sasaki, Y. Sendouda and A. Youssef. Inflation with a Weyl term, or ghosts at work.],
[式（2.1）附近及后续线性扰动分析。外尔项不改变共形平坦背景，却能改变扰动，并带来稳定性问题。],[Discussion around equation (2.1) and subsequent perturbations. The Weyl term leaves the conformally flat background untouched but can alter perturbations, with stability concerns.])
#src(14,price,[OpenAI (2026). Euclidean geometry in the asymptotic spectrum of tensors.],
[定理 1.1 与式（4.5）。两站共享一比特的代价与四点不等式。白化坐标和高斯统计解释由本文指定。],[Theorem 1.1 and equation (4.5). Binary wire price and four-point inequality. We specify the whitened sites and the statistical interpretation.])
#src(15,"https://arxiv.org/pdf/gr-qc/9504004#page=1",[T. Jacobson. Thermodynamics of Spacetime. The Einstein Equation of State.],
[局部视界、热和熵的推导路线。本文没有使用面积熵关系。],[A route using local horizons, heat and entropy. No entropy–area relation is used in the present argument.])
#src(16,"https://arxiv.org/pdf/1606.07261#page=2",[C. J. A. P. Martins et al. Real-time cosmography with redshift derivatives.],
[式（9）。红移二阶漂移的表达式。二十年的数值专用于本文构造的两条历史。],[Equation (9) for the second redshift derivative. The twenty-year values apply to the two histories constructed here.])
#src(17,"https://arxiv.org/pdf/1903.01473#page=4",[J. Alsing and B. Wandelt. Nuisance hardened data compression for fast likelihood-free inference.],
[式（11）。投影掉干扰参数的得分。本文给出固定协方差高斯模型下的具体线性组合。],[Equation (11) for nuisance projection of scores. We specialize to an explicit contrast with fixed Gaussian covariance.])
