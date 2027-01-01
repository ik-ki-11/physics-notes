// Physics notes. Chinese and English editions share all equations.
#let zh = sys.inputs.at("lang",default:"zh") == "zh"
#let bi(c,e) = if zh {c} else {e}
#let ink = rgb("112f43")
#let blue = rgb("155f91")
#let rust = rgb("a43d1b")
#let muted = rgb("445e72")
#let teal = rgb("006e66")
#let rule = rgb("c9dadf")
#let head = (sys.inputs.at("sans", default:"Arial"), sys.inputs.at("cjk", default:"Hiragino Sans GB"))
#let face = ("Libertinus Serif", sys.inputs.at("serif",default:"Songti SC"))
#let name = bi("未来有了，概率从哪儿来？","Where do the odds come from?")
#let repo = "https://github.com/ik-ki-11/physics-notes"
#let home = repo+"/tree/main/future-weights"
#let files = repo+"/blob/main/future-weights/"
#let txt(body,sz:9.1pt,c:muted,b:false) = text(font:head,size:sz,fill:c,weight:if b {"bold"} else {"regular"},body)
#let num(n) = if n < 10 {"0"+str(n)} else {str(n)}
#let divider() = line(length:100%,stroke:.5pt+rule)
#set document(title:name, author:"OpenAI Codex",date:none,
  description:bi("从时空延拓到四路干涉","From spacetime extensions to a four-path interference test"))
#set page(width:182mm,height:235mm,margin:(x:16.4mm,top:18.2mm,bottom:17.8mm),
  header:context {
    if counter(page).get().first()>1 {
      set par(leading:0pt,spacing:0pt)
      txt(bi("未来的权重","WEIGHTING FUTURES"),sz:8.6pt,c:ink,b:true)
      h(1fr)
      txt(bi("物理随笔      ·      未经同行评议","PHYSICS NOTES      ·      NOT PEER REVIEWED"),sz:8.1pt)
      v(5pt)
      divider()
    }
  },
  footer:context {
    set par(leading:0pt,spacing:0pt)
    divider()
    v(6pt)
    txt(link(home)[OpenAI Codex　·　#bi("代码与复算","Code and data")],sz:8.3pt)
    h(1fr)
    txt(num(counter(page).get().first())+"   /   "+str(counter(page).final().first()),c:blue,sz:8.7pt,b:true)
  })
#set text(font:face,fill:ink,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(15.6pt,14.8pt))
#set par(justify:true,leading:bi(.98em,.84em),spacing:bi(1.55em,1.42em))
#show strong: it=>text(font:head,weight:"bold",fill:ink,size:.93em,it.body)
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.82em,fill:blue)
#show math.equation: set text(font:"New Computer Modern Math",size:.994em)
#show math.equation.where(block:true): set block(above:15pt,below:15pt)
#show heading.where(level:1): it=>block(above:0pt,below:20pt,width:100%)[
  #set par(leading:.56em,justify:false)
  #txt(it.body,sz:bi(18.4pt,17.0pt),b:true,c:ink)]
#let sec(n,g,c,e) = {
  pagebreak()
  block(below:7pt)[#txt(num(n)+"     /     "+g,sz:9.3pt,c:blue,b:true)]
  [#heading(level:1,bi(c,e))#label("s"+str(n))]
}
#let to(n) = link(label("s"+str(n)),text(fill:blue,bi("第 "+str(n)+" 节","§"+str(n))))
#let way(n,c,e) = link(label("s"+str(n)),txt(bi(c,e),sz:10.3pt,b:true,c:blue))
#let url(site,c,e) = link(site,text(fill:blue,bi(c,e)))
#let src(n) = link(files+n+".py",raw(n+".py"))
#let data(n) = link(files+"tables/"+n+".csv",raw(n+".csv"))
#let readme = url(files+"DATA.md","复算说明","reproduction guide")
#let lab = url(repo+"/raw/main/future-weights/experiment.zip","下载离线实验","download the lab")
#let sub(c,e) = block(above:16pt,below:9pt)[#set par(leading:.6em,justify:false)
  #txt(bi(c,e),sz:bi(12.6pt,12.1pt),b:true,c:blue)]
#let result(it) = block(width:100%,above:17pt,below:15pt,inset:(left:11pt,y:3.5pt),
   stroke:(left:2pt+rust))[
   #set text(size:.965em)
   #set par(leading:.8em,spacing:.91em)
   #it]
#let fine(it) = block(width:100%,above:15pt,below:6pt)[#set text(size:.87em,fill:muted)
  #set par(leading:bi(.8em,.7em),spacing:.7em,justify:false)
  #it]
#let pic(code,caption,width:100%) = block(width:100%,above:12pt,below:12pt)[
  #align(center)[#image("figures/"+code+bi("-zh.png","-en.png"),width:width,alt:caption)]
  #block(above:8pt)[#set par(leading:.48em,justify:false)
    #txt(caption,sz:10pt)]]

#let one = bi("时空","SPACETIME")
#let two = bi("干涉","INTERFERENCE")
#let three = bi("四路","FOUR PATHS")
#let four = bi("代价","COST")
#let five = bi("回程","RETURN")
#let gh = "https://github.com/openai/math/blob/main/"
#let gr = gh+"preprints/Vacuum-gravitational-collapse-I-Failure-of-weak-and-strong-cosmic-censorship-in-vacuum-December-30-2026/build/main.tex"
#let ar(id,p) = "https://arxiv.org/pdf/"+id+"#page="+str(p)
#let art = gh+"preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L34-L75"
#let sac = gh+"CONTENTS.md#family-387"
#let schur = "https://cs.uwaterloo.ca/~watrous/Papers/MixedUnitaryRank.pdf#page=19"

#txt(bi("物理随笔     /     广义相对论与量子概率","PHYSICS NOTES     /     RELATIVITY AND QUANTUM PROBABILITY"),sz:9.8pt,b:true,c:teal)
#v(13pt)
#block[#set par(leading:.42em,justify:false)
#txt(name,sz:bi(26pt,25pt),b:true,c:ink)]
#v(5pt)
#bi[我把宇宙的过去一字不漏地抄了四遍。到某一行，四份笔记终于分开了。我在页边写下四个四分之一。][I copied the entire past of a universe into four notebooks. The accounts agreed down to the last detail, until one line where they parted ways. In the margin I wrote four quarters.]

#bi[写完就想擦掉。谁说四份笔记得一样重？][I reached for the eraser. Who said the four notebooks should carry equal weight?]
#pic("tails",bi("一条波动方程的四个解在一只钟上的读数。图中还没有概率。","Four solutions of a wave equation, read at one clock. So far there are no probabilities."),width:100%)
#bi[我想试一个猜想。量子测量的随机性，会不会和经典时空容许多种未来出自同一件事？我把这个猜想交给一台四路仪器。它能排除一种随机机制，也能算出把这种机制救回来要付多少代价。][Could the randomness of a quantum measurement and the many futures of a classical spacetime share an origin? I put a four-path instrument to work. It rules out one kind of randomness and tells me exactly what it costs to rescue it.]
#fine[#bi[思想实验与精确推导　·　未经同行评议　·　#lab][Thought experiments and finite calculations   ·   Not peer reviewed   ·   #lab]]

#sec(1,one,"先把问题交给两个人","Two observers, two questions")
#bi[甲带一盏信号灯，乙带一只潮汐计。两人都在自由落体。甲的手表只能再走有限长的一段时间。越接近尽头，沿途的曲率可以越大。甲还能把信号传给乙。][One observer carries a lamp, another a tidal meter. Both fall freely. The sender has only a finite time left on her watch. She encounters arbitrarily large curvature on the way down. She can still signal the receiver.]

#bi[我原先担心的是甲。读完真空坍缩手稿的开头，我担心起了乙。乙穿过一个平滑的地方，仪器工作如常。恰恰在那里，过去能替他决定的事情到了尽头。][I was worried about the sender. After the first page of the vacuum collapse manuscript, I started worrying about the receiver. He crosses a smooth patch with a working meter. Right there he runs out of predictions from the past.]

#result[#bi[甲的问题是光能传到哪里。乙的问题是下一段记录由什么决定。本篇追的是乙。][The sender asks how far a signal can travel. The receiver asks what fixes his next reading. I follow the receiver.]]
#sub("可以跳读","Ways through the essay")
#way(2,"初值究竟缺了什么","What initial data fix")  #h(1fr) #way(5,"一条已有的数学联系","A known mathematical link") \
#way(8,"回到三站拼图","Return to the triangle") #h(1fr) #way(12,"四条路怎样难住抽签","The four-path test") \
#way(16,"一批究竟要做几次","Counting trials") #h(1fr) #way(19,"放开等亮的代价","A price for unequal light") \
#way(22,"接回引力","Back to gravity") #h(1fr) #way(28,"出处与复算","Sources and checks")
#fine[#bi[场景取自 #url(gr+"#L139-L209","《真空引力坍缩 I》图 1","Fig. 1")。信号、潮汐计都按理想探针理解。][The scene comes from #url(gr+"#L139-L209","图 1","Fig. 1 of Vacuum gravitational collapse I"). The lamp and meter stand for ideal probes.]]

#sec(2,one,"把全部过去写成一个限制映射","What it means to keep the past fixed")
#bi[固定一份满足约束的真空初值 $(h,k)$。在等距同构的意义下，它决定唯一的最大全局双曲发展 $M$。如果一直要求原来的初始面是柯西面，故事到此为止。][Fix vacuum initial data $(h,k)$ satisfying the constraints. They determine a unique maximal globally hyperbolic development $M$ up to isometry. If the initial surface must remain Cauchy, the story ends here.]

#bi[现在准许更大的光滑真空时空 $X$，保留 $M$ 嵌进去的方式。把新增部分遮住，记这个操作为 $R$。我要收集的未来是][Now allow larger smooth vacuum spacetimes $X$ with a specified embedding of $M$. Let $R$ hide the added region. I collect futures in the fibre]
$ cal(F)_M = {X : R(X)=M} \/ approx . $
#bi[这里按保持过去标记的等距同构归类。越过未来柯西视界后，有些向过去追的因果路径碰不到初始面。初值唯一性定理依然有效。][Equivalence means an isometry respecting the marked past. Beyond a future Cauchy horizon some past-directed causal paths miss the original slice. The uniqueness theorem keeps all its force.]

#bi[手稿定理 A 对一片光滑渐近平坦真空数据声称有连续统多个延拓，甚至忘掉标记仍两两共形不等价。乙过界时潮汐读数的各阶导数相同，稍后的一小段记录却能分清它们。奇异尖端本身不能这样穿越。][For an open set of smooth asymptotically flat vacuum data, Theorem A reports a continuum of extensions, conformally inequivalent even without the markings. The tidal readings agree to all orders at crossing and separate the futures on any sufficiently short interval afterwards. The singular tip itself admits no such passage.]
#fine[#url(gr+"#L210-L293","定理 A 与初值拓扑","Theorem A and topology") · #url(gr+"#L340-L354","延拓的限制","Restrictions") · #url(gr+"#L522-L533","尖端与视界","Tip and horizon")]

#sec(3,one,"把手表换成一条波","A wave small enough to solve")
#bi[我想亲手做出一段读数，哪怕给我它在零时刻的每一阶导数也不够。令波速为一，写][I wanted a trace whose entire list of derivatives at zero leaves me short of a prediction. Take wave speed one and set]
$ f(s)=cases(0 & s<=0, exp(-1/s^2) & s>0), quad u_c(t,x)=c f(t-x). $
#bi[在正半轴，每次求导都会留下一个关于 $1/s$ 的多项式乘原来的指数。指数压得过每一个多项式，所以零点右边各阶导数都趋于零。左右光滑地接上了。][On the positive half-line every derivative is a polynomial in $1/s$ times the exponential. The exponential beats every polynomial. All right derivatives tend to zero and the pieces join smoothly.]
$ (partial_t^2 - partial_x^2)u_c = c(f''-f'')=0. $
#bi[封面取 $x=0$，$c=-3,-1,1,3$。等到 $t=1$，把读数乘以 $e$，就能读出 $c$。给我整片 $t<=x$ 的数据，仍然读不出来。][The cover uses $x=0$ and $c=-3,-1,1,3$. At $t=1$, multiply the reading by $e$ to recover $c$. Even the whole half-plane $t<=x$ cannot tell us $c$.]
#result[#bi[这个例子有意留了个口子。直线 $t-x=1$ 从未进入已知区域。若给全体 $x$ 上的 $t=0$ 初值，左半轴已经写着答案。这里演示特征边界，没有制造引力奇点。][There is a deliberate gap. The ray $t-x=1$ never visits the known region. On a full initial line at $t=0$ the answer is already written at negative $x$. This illustrates a characteristic boundary, with no gravitational singularity.]]

#sec(4,one,"重抄一遍，概率会变吗？","Can a photocopier change the odds?")
#bi[把未来暂分为甲、乙两类。如果凭页数给权重，各占一半。明天我能把乙分成乙一和乙二，又按页数均分。现在甲只占三分之一。][Suppose I file the futures under A and B. Counting folders gives half to each. Tomorrow I learn to split B into B1 and B2. Equal weights on the new folders leave A with one third.]
$ (1/2,1/2) quad "vs." quad (1/3,2/3). $
#bi[如果只是把记录写细了，旧仪器读到甲的概率应当不变。写 $pi$ 表示合并标签。两次分配至少要满足][If all I changed was the resolution of my records, the old instrument should see A just as often. Write $pi$ for merging labels. The assignments need at least]
$ p_i = sum_(j:pi(j)=i) q_j . $
#bi[可这条规则容得下任意 $(p,1-p)$。只要把第二格随意拆成两个非负数，和为 $1-p$ 就行。连续多个未来更要先说明哪些集合算事件，再给出测度。][Every pair $(p,1-p)$ passes. Split the second entry into any two nonnegative parts totalling $1-p$. For a continuum of futures one must first specify measurable events and then a measure.]
#result[#bi[“上帝掷骰子”这句话需要收回半句。方程容许几种接法，连有没有抽签都还没告诉我。][I owe the dice metaphor a correction. Knowing how many continuations the equations admit leaves open whether there is a lottery at all.]]
#fine[#bi[若另加一个真正交换两类且保持制备不变的对称性，它才会迫使这两类等权。][A physical symmetry exchanging A and B while preserving the preparation would supply a reason for equal weights.]]

#sec(5,one,"一条确实有人走通过的路","One bridge that really has been crossed")
#bi[有一个地方，量子演化真的给不唯一的经典运动留下了权重。Athanassoulis 和 Paul 研究二维非光滑势。把一族相空间初始剖面越压越窄，极限只剩一个点。][There is a setting where quantum evolution really does leave weights on nonunique classical motions. Athanassoulis and Paul study a nonsmooth potential in two dimensions. A family of initial phase-space profiles concentrates to a point.]
#bi[在他们的势、正则性、时间窗和缩放条件下，分开后的 Wigner 极限可写成][For their potential, regularity, time interval and scaling, the outgoing Wigner limit has the form]
$ W^0(t)=c_+ delta_(Z_+(t)) + c_- delta_(Z_-(t)), quad c_± = integral_(±x_1>0) w(x,k) "d"x "d"k . $
#bi[这里 $Z_±$ 是两条经典轨迹，$w$ 是放大初始小斑点才看得清的归一化剖面。取左右对称剖面，得到各半。保持总量，把一小团质量从左挪到右，宏观初始点不动，出射权重变了。][The two $Z_±$ are classical trajectories. Zoom into the initial speck to see the normalised profile $w$. Left-right symmetry gives halves. Shift a little mass from left to right within the allowed profiles. The macroscopic point stays put. The weights change.]
#result[#bi[不同的微观初始族，压成同一个经典初值。这给出了一个具体可能性。取极限时，我们连同微观细节一起丢掉了决定权重的信息。][Different microscopic families collapse to the same classical datum. Here the information that selects the weights disappears along with the fine detail in the initial limit.]]
#fine[#url(ar("1201.5622",4),"原文定理 2.1、推论 2.2，式 (2.4)","Theorem 2.1 and Corollary 2.2, Eq. (2.4)") · #bi[这是特定半经典极限，没有用到爱因斯坦方程。][This particular semiclassical limit uses no Einstein equations.]]


#sec(6,two,"在一条路上多走半个波长","Add half a wavelength")
#bi[如果每次只抽一条路，能不能解释量子测量？我请实验员先把两条路分别送进同一台分束器。每条路单独送进去，右边的灯都亮一半的次数。只要单路响应不变，无论怎样抽签都有][Suppose a single path wins a lottery. I first send each path through the same beam splitter on its own. The right lamp flashes half the time for either input. As long as these single-path responses persist, any lottery gives]
$ p/2+(1-p)/2=1/2. $
#bi[现在加一条假设。两路能相干地合回来。我把记录哪条路的装置也带上，让它留下两个归一化状态 $E_0,E_1$。输入态和右灯概率分别是][Now add an assumption. The paths can recombine coherently. Include a path recorder with normalised states $E_0,E_1$. The input and the probability of the plus port are]
$ sqrt(p) |0 ⟩ E_0 + e^(i phi) sqrt(1-p) |1 ⟩ E_1, $
$ p_+ = 1/2 + sqrt(p(1-p)) "Re"(e^(i phi) ⟨ E_0,E_1 ⟩). $
#bi[这一步把两个记录向量相加后取模方。令 $p=1/2$，记录完全一样。相位从零变到 $pi$，右灯从每次都亮变到一次不亮。若记录正交，条纹消失。][I added the record vectors and took the squared norm. With equal weights and identical records, a phase shift from zero to $pi$ turns a lamp that always flashes into one that never does. Orthogonal records erase this fringe.]
#fine[#bi[这里用了叠加、内积和玻恩规则。引力延拓清单没有提供这三样东西。经典波也能产生同样的强度条纹。][Superposition, an inner product and the Born rule enter here. A list of extensions supplies none of them. Classical waves can give the same intensity fringes.]]

#sec(7,two,"你可以给每一条路偷偷转一个角","Let the lottery choose all the phases")
#bi[实验员说我赢得太容易。何必让光只走一条路？每次把波送进四条路，让她随便转动每一路的相位。四个角甚至可以串通。][The experimentalist says I made it too easy. Why make the light pick a path? Send waves down all four. Let her turn the phase on each path, even coordinating the four choices.]
$ z_j=e^(i alpha_j), quad x=z/2, quad C=bb(E)[z z^†], quad rho=C/4. $
#bi[每次总强度为一，每路占四分之一。矩阵 $rho$ 记下所有复相关。任一归一化读出方向 $b$ 上的平均强度为 $b^† rho b$。两路合束并扫描相位，能读出相应非对角元的实部与虚部。][Each trial has unit intensity, one quarter per path. The matrix $rho$ stores all complex correlations. A unit output mode $b$ sees mean intensity $b^† rho b$. Pairwise interference with a scanned phase reads both quadratures of an off-diagonal entry.]
#bi[若只看平均亮度，更宽的候选表是所有对角为一的半正定厄米矩阵 $C$。每张都可以写成单位向量的格拉姆矩阵 $C_(i j)=v_i^† v_j$。][If we fix only mean intensities, we can consider every positive semidefinite Hermitian $C$ with unit diagonal. Each is a Gram matrix $C_(i j)=v_i^† v_j$ of unit vectors.]
#result[#bi[每一次都等亮，比平均等亮多花了什么？给定 $C$，能否找到一套共同的相位抽签，让所有仪器读数都对？][What does equality on every trial cost beyond equality on average? Can one lottery over phases account for every readout of a given $C$?]]
#fine[#bi[本篇四路是人为加上的实验自由度。没有把四个时空当成已经能操作的光路。][The four modes are extra laboratory degrees of freedom. No operation on four spacetimes is presumed.]]

#sec(8,two,"三条边上的钟为什么对不上","Three clocks around a loop")
#bi[沿用三站拼图的办法。在每条有向边上记 $C_(i j)$ 的相位 $a_(i j)$，反向取负。只用非零边。把第 $j$ 个基准转过 $b_j$，边上增加 $b_j-b_i$。于是][As in the three-station puzzle, record the phase $a_(i j)$ of each nonzero oriented entry $C_(i j)$, reversing its sign on reversal. Change local references by $b_j$. Each edge gains $b_j-b_i$, leaving]
$ Phi=a_12+a_23+a_31 quad ("mod" 2 pi) $
#bi[不变。在没有填入面片的比较图上，边记录模掉顶点差，就是 $H^1(Γ, RR \/ (2 pi ZZ))$，这里 $Γ$ 是比较图。先选一棵树把树边全调成零，余下每条边读出一个独立环和。四站六条边，留下三项。][unchanged. On the comparison graph with no filled faces, edge records modulo vertex differences form $H^1(Γ, RR \/ (2 pi ZZ))$ for that graph $Γ$. Rephase along a spanning tree to zero its edges. Each remaining edge measures one independent cycle. Six edges on four vertices leave three.]
#bi[三条边等模 $r$ 时，展开三阶行列式得到][For three edges of modulus $r$, the determinant expands to]
$ det C = 1-3r^2+2r^3 cos Phi. $
#bi[令 $Phi=pi$，右边变成 $(1-2r)(1+r)^2$。取 $r=3/4$，每一对都行，三站合起来却连一套向量也没有。取 $r=1/2$，同一个环相位恰好合法，所有主子式都非负。][At $Phi=pi$ this factors as $(1-2r)(1+r)^2$. For $r=3/4$ each pair works but no joint vectors exist. At $r=1/2$ the very same loop phase is legal. Every principal minor is nonnegative.]
#fine[#bi[单次纯相位的环和必为零。对复数先平均再取角，环和可以变。非零环和本身抓不住随机相位。][Single-shot phases telescope. Averaging complex numbers before taking their arguments can change the loop sum. A nonzero sum alone cannot rule out random phases.]]

#sec(9,three,"四个小箭头，六条一样长的边","Four vectors, six equal edges")
#bi[用两行数字装下四个单位向量。令 $a=1/sqrt(3)$，$omega=exp(2 pi i/3)$。][Four unit columns fit in two rows. Put $a=1/sqrt(3)$ and $omega=exp(2 pi i/3)$.]
$ V=mat(1,a,a,a;0,sqrt(2)a,sqrt(2)a omega,sqrt(2)a omega^2). $
#bi[由 $1+omega+omega^2=0$，两行正交，长度都是 $sqrt(2)$。用列做内积表，得到][Since $1+omega+omega^2=0$, the rows are orthogonal with length $sqrt(2)$. Their columns give]
$ G=V^† V=I+a R, quad R=mat(0,1,1,1;1,0,i,-i;1,-i,0,i;1,i,-i,0). $
#bi[直接相乘可得 $R^2=3I$，所以 $G^2=2G$。读者可以先圈出 $G_12 G_23 G_31=i a^3$，这个环转了四分之一圈。][Multiply to find $R^2=3I$ and $G^2=2G$. Circle $G_12 G_23 G_31=i a^3$. That loop makes a quarter turn.]
#bi[如何制备？四路和一个两维记录器一起处于下式。把记录器放在一边，路径部分的密度矩阵恰为 $G/4$。这里的复共轭是为了让指标顺序对上。][For a preparation, entangle the paths with a two-dimensional recorder as below. Ignoring the recorder gives the path state $G/4$. Complex conjugation fixes the index convention.]
$ |Psi ⟩=1/2 sum_(j=1)^4 |j ⟩ ⊗ overline(v_j). $
#fine[#bi[四面体模型有先例。见 ][For the earlier tetrahedral model see ]#url(ar("1508.04027",3),"Kayser 等，式 (4)","Kayser et al., Eq. (4)").]

#sec(10,three,"张量的价目表漏掉了什么","A price list that misses a turn")
#bi[造一张对照表 $H=(1-a)I+a bold(1) bold(1)^†$，非对角元全是正的 $a$。以概率 $a$ 让四路同相，其余时候独立抽正负号，就能做出 $H$。][Build a control $H=(1-a)I+a bold(1) bold(1)^†$ with positive off-diagonal entries $a$. Align all phases with probability $a$. Otherwise toss four independent signs. This makes $H$.]
#bi[给每张表取分解 $C=W^† W$，把 $W$ 的单位列 $w_j$ 换成站点 $X_j=w_j w_j^†/sqrt(2)$。把投影矩阵放进同一个实欧氏空间，必要时补零。][Factor each table as $C=W^† W$. Use unit columns $w_j$ of $W$ to form sites $X_j=w_j w_j^†/sqrt(2)$. Pad with zeros to put both sets of Hermitian matrices in one real Euclidean space.]
$ norm(X_i-X_j)_F^2=1-abs(w_i^† w_j)^2=2/3 quad (i!=j). $
#pic("loops",bi("箭头只标单位相位。交叉处没有测站。所有六条距离在两图中逐项相同。","Arrows show unit phases. Crossings are not sites. All six distances agree across the two drawings."),width:83%)
#bi[按 #url(art,"欧氏张量几何手稿定理 1.1","the Euclidean tensor manuscript, Theorem 1.1") 的定价，每根二元线花 $sqrt(2/3)$，三站共享一位花 $3 sqrt(2/3)/2$。固定任意非零张量，这套价目仍分不开两图。][Under #url(art,"定理 1.1","the Euclidean pricing rule in Theorem 1.1"), a wire costs $sqrt(2/3)$ and one bit shared by three sites costs $3 sqrt(2/3)/2$. Even changing to another fixed nonzero tensor leaves the two placements tied.]

#sec(11,three,"拆掉任意一路，她都有办法","Remove any path and the lottery works")
#bi[假设遮住第 $k$ 路。把记录空间的坐标轴转一下，第一根轴对准 $v_k$，另一根取它的单位正交向量 $u$。对剩下的三路写][Block path $k$. In the record space take $v_k$ as the first axis and a unit perpendicular $u$ as the second. For the three remaining paths write]
$ v_j = a e^(i alpha_j)v_k + sqrt(2/3)e^(i beta_j) u . $
#bi[因为任意不同两列的内积模都是 $a$，这两个系数的大小与列号无关。取内积就有][Every distinct pair overlaps by $a$ in modulus, so the two magnitudes are independent of the column. Taking inner products gives]
$ G_(i j)=1/3 e^(i(alpha_j-alpha_i))+2/3 e^(i(beta_j-beta_i)). $
#bi[给第一组负角度三分之一的抽取机会，给第二组负角度三分之二。每次三路仍然等亮，就能配出整张三阶子表。负号来自我们用 $z_i overline(z_j)$ 记相位。][Use the negated first set of phases one third of the time and the negated second set two thirds. All three paths are equally bright on every trial. This reproduces the whole principal submatrix. The minus sign comes from writing $z_i overline(z_j)$.]
#result[#bi[我还不能说赢了。每拿掉一条路，我都换了坐标轴，等于准许她换一次抽签方案。四套方案能不能合成同一套？][There is a catch. Every time I blocked a path I changed axes, letting her change the lottery. Can all four recipes come from one common lottery?]]
#fine[#url(schur,"Girard 等，命题 12–13","Girard et al., Propositions 12–13") · #bi[三阶复相关矩阵总能这样混合。上面给了本例的两项配方。][Every order-three complex correlation matrix admits such a mixture. Here we have an explicit two-term recipe.]]


#sec(12,three,"我把四个输出口并成两组","Wire the four outputs into two banks")
#bi[仪器的前两行用 $V/sqrt(2)$，后两行用任意正交补足成酉矩阵。探测器只报光子有没有落进前两口。也可以送进单位能量的经典波，记下这两口的能量之和。][Take $V/sqrt(2)$ as the first two rows of an interferometer. Complete those rows to a unitary. Report whether a photon reaches the first two outputs. Or send a classical wave of unit energy and sum the energies there.]
$ P=G/2, quad S(rho)="Tr"(P rho), quad S(G/4)=1. $
#bi[四路每次等亮时，输入为 $z/2$。我怕漏掉某种聪明的随机策略。其实先找单次最大值就够了。任何随机策略都得把这些单次值拿去平均。][An equal-intensity trial has input $z/2$. I worried about missing a clever random strategy. It suffices to optimise one shot. Every lottery averages its individual scores.]
$ S=norm(V z)^2/8, quad max_z norm(V z) = max_(norm(y)=1) sum_j abs(y^† v_j). $
#bi[等式来自给输出找一根最顺的方向 $y$。固定 $y$ 时，四个相位可以各自抵消 $y^† v_j$ 的相角，使四项同向。两个最大值的顺序可以交换。][For any output choose its best aligned unit direction $y$. With $y$ fixed, each phase can cancel the argument of $y^† v_j$. That puts all four terms in step. The two maxima commute.]
#result[#bi[现在只剩一个几何问题。一根两维复向量，能同时多接近四根指定方向？][One geometry problem remains. How close can a single complex two-vector come to four prescribed directions at once?]]

#sec(13,three,"为什么两个矩就够了","Why two moments suffice")
#bi[写 $t_j=abs(y^† v_j)$。每个数都在零和一之间。先算出两个与方向无关的量。][Set $t_j=abs(y^† v_j)$. All four lie in the unit interval. Two sums stay put as the direction changes.]
$ sum_j t_j^2=2, quad sum_j t_j^4=4/3 . $
#bi[第一式由 $V V^†=2I$ 得到。第二式可以直接算。令 $y=(b,c)^⊤$，$u=abs(b)^2$。第一项 $t_1^2=u$，另三项分别是][The first identity follows from $V V^†=2I$. To check the second, write $y=(b,c)^⊤$ and $u=abs(b)^2$. The first square is $u$. The other three are]
$ t_(k+2)^2=(2-u+2sqrt(2) "Re"(b overline(c) omega^k))/3, quad k=0,1,2. $
#bi[三个实部的和为零，平方和为 $3u(1-u)/2$。把括号平方再合并，得到][The three real parts sum to zero. Their squares sum to $3u(1-u)/2$. Squaring the brackets and adding gives]
$ u^2+ (2-u)^2/3 + 4/3 u(1-u) = 4/3 . $
#bi[只用第一个矩，柯西不等式给 $sum t_j <= sqrt(8)$，通过率上界仍是百分之百。要是四个影子真的一样长，四次方之和就只有一。第二式正好拦住它。][Using only the first sum, Cauchy gives $sum t_j <= sqrt(8)$, still permitting a perfect score. But four equal shadows would have fourth powers summing to one. The second moment of the squares rules that out.]
#fine[#bi[这也是一个张量计算。$t_j^4$ 是把 $y ⊗ y$ 投到 $v_j ⊗ v_j$ 的模方。][This also has a tensor reading. Each fourth power is a squared overlap of $y ⊗ y$ with $v_j ⊗ v_j$.]]

#sec(14,three,"一条只在两处着地的上界","A bound that touches twice")
#bi[试着取 $y=v_1$。四个数恰为 $(1,a,a,a)$。我要一条压住直线 $t$ 的曲线，正好在这两个数上碰到它，求和还只用常数、平方和四次方。][Try $y=v_1$. The four numbers are $(1,a,a,a)$. I want a curve above the line $t$ that touches at just these two values. Its sum should need only constants, squares and fourth powers.]
$ Q(t)= t+ ((1-t)(t-a)^2(t+1+2a))/(2a(1+a)^2). $
#bi[最后一个因子消去三次项。分母让一次项也消掉。分子在单位区间非负，所以 $sum Q(t_j)$ 恒定，代入刚才那组数即得][The last factor kills the cubic. The denominator cancels the linear term. The numerator is nonnegative on the unit interval. The sum of the majorant is constant, so evaluate it at the trial direction.]
$ sum_j t_j <= 1+sqrt(3), quad S <= s_* = (2+sqrt(3))/4 approx 0.933013. $
#bi[取等时每个 $t_j$ 只能是一或 $a$，平方和逼出恰好一个一。这会把 $y$ 钉在某一列上。要让四项同向，整体相位以外，$z$ 就只能是下式的某一列。][At equality every $t_j$ is one or $a$. The sum of squares forces exactly one unit entry, pinning $y$ to one column. Alignment fixes $z$ up to a common phase to one of the columns of]
$ Z=I+R=sqrt(3) G+(1-sqrt(3)) I. $
#fine[#bi[此极值也可从 ][The same extremum follows from ]#url(ar("1701.01139",5),"Szymusiak 定理 2、注 2","Szymusiak, Theorem 2 and Remark 2")#bi[ 得到。把 $t_j^2/2$ 当成四面体测量概率，取 Rényi 阶 $1/2$。][ by taking Rényi order $1/2$ for the tetrahedral probabilities $t_j^2/2$.]]

#sec(15,three,"把噪声一点点加回去","Mix the noise back in")
#bi[用可见度 $v$ 调低所有非对角元，令信号占 $v$，完全去相位的部分占 $1-v$。平均每路始终四分之一。][Scale the off-diagonal entries by visibility $v$. A fraction $1-v$ of the signal is fully dephased. Every path keeps mean intensity one quarter.]
$ rho_v=(v G+(1-v)I)/4, quad S(rho_v)=(1+v)/2. $
#pic("threshold",bi("线上每一点都能用平均等亮实现。用标量纯波模拟橙色段，有些试次必须不等亮。","All points have equal mean intensities. Scalar wave mixtures need unequal intensities on some trials in orange."),width:94%)
#bi[等亮抽签要求 $v<=v_* =sqrt(3)/2$。反过来，在临界点等概率抽 $Z$ 的四列，振幅除以二。直接平方得][A flat lottery needs $v<=v_* =sqrt(3)/2$. Conversely, at this boundary draw the four columns of $Z$ uniformly and halve their amplitudes. Squaring gives]
$ Z Z^† / 16 = (4I+2R)/16 = rho_(v_*). $
#bi[再以概率 $1-v/v_*$ 换成四个独立随机正负号即可往左走。整张表都配得上，故这条线上的界正好。][Switch to independent fair signs with probability $1-v/v_*$ to move left. The recipe matches the entire matrix, proving sufficiency along this line.]

#sec(16,four,"三次做不完的四分之一","Four quarters in three trials")
#bi[我想把临界表交给一台老机器。它按预先写好的顺序走 $N$ 次，每次同样长。要整个批次的平均表精确等于目标。相位可以连续调，能不能省掉第四次？][My old sequencer plays $N$ settings for equal durations. I want its batch average to match the threshold matrix exactly. Could continuous phase knobs save the fourth trial?]
#bi[平均数已顶到上限，每次都得取等。写 $f_k=Z e_k /2$，$T_k=f_k f_k^†$。四个旋钮方案的相位以四分之一圈为单位。][The average hits the ceiling, so every shot must attain it. Put $f_k=Z e_k /2$ and $T_k=f_k f_k^†$. Here are the settings in quarter turns, one recipe per row.]
$ mat(0,0,0,0;0,0,3,1;0,1,0,3;0,3,1,0). $
#bi[由 $Z^†Z=4I+2R$ 可知不同 $T_j,T_k$ 的内积为 $1/4$，自身为一。将次数 $n_k$ 换成偏差 $d_k=n_k/N-1/4$，其和为零。于是][Since $Z^†Z=4I+2R$, distinct projectors have inner product $1/4$ and self-product one. The deviations $d_k=n_k/N-1/4$ sum to zero. Hence]
$ norm(sum_k d_k T_k)_F^2=3/4 sum_k d_k^2. $
#result[#bi[只有四个次数完全相等才行。连续旋钮也绕不开 $4 ∣ N$。若只要求概率分布的期望等于目标，做一次抽样就能有正确期望。][The four counts must coincide. Even continuous controls require $4 ∣ N$. A single random draw can already have the correct expectation if exact batch equality is dropped.]]

#sec(17,four,"余数留下多大的一道缝","The gap left by a remainder")
#bi[继续要求每次都拿最高分，允许平均矩阵稍有偏差。若两个次数相差至少二，从多的一边挪一次到少的一边会减小平方和。写 $N=4q+r$，最优次数里有 $r$ 个 $q+1$，其余为 $q$。][Keep each shot at the maximum score, but tolerate a small matrix error. If counts differ by at least two, moving one unit from the larger to the smaller lowers the sum of squares. For $N=4q+r$ use $r$ counts of $q+1$ and the rest $q$.]
$ min norm(hat(rho)-rho_(v_*))_F^2= (3r(4-r))/(16N^2). $
#bi[三次时误差平方为 $1/16$，四次为零，五次回到 $9/400$。若只抄总通过率，三个批次全拿同一个高分。差别藏在表的其他方向里。没有要求每次满分时，上式不提供全局最小误差。][Three shots give $1/16$, four give zero and five give $9/400$. A meter that saves only the pass rate ties all three batches. The discrepancy lives elsewhere in the table. Without saturation this formula makes no claim to minimise the error.]
#sub("算术在哪里","Where the arithmetic enters")
#bi[把均匀次数向量减去 $N$ 次全选第一行的向量，得到 $N(-3,1,1,1)/4$。允许的整数改动组成零和格。单步目标在实零和空间模这个格后的阶正好是四。][Subtract the vector for $N$ copies of row one from the desired counts. The difference is $N(-3,1,1,1)/4$. Integer moves form the zero-sum lattice. In the real zero-sum space modulo this lattice, the one-step target has order exactly four.]
#fine[#bi[这一步借用合成算术上同调随笔里的提问方法。保留整数结构后，连续可行性还欠什么？此处用的是初等格运算。][A question carried over from the arithmetic essays. What survives real feasibility when the integral structure is restored? Here elementary lattice arithmetic suffices.]]

#sec(18,four,"把每一盏灯的亮度记下来","Read all four light levels")
#bi[实验员终于打开她的记录本。第一行亮度是 $1/2,1/6,1/6,1/6$，往下三行把最亮的位置依次换掉。每路平均都占四分之一。][The experimentalist opens her log. Its first row reads $1/2,1/6,1/6,1/6$. The next three rows move the brightest spot to the other paths. Every column averages to one quarter.]
#bi[她用的是 $A=G/sqrt(2)$ 的四个列向量，各抽四分之一。每列模方正是上面那组亮度。相位沿用刚才的四套，平均后却有][She samples the four columns of $A=G/sqrt(2)$ uniformly. Their squared moduli are those entries. She keeps exactly the four phase settings we used earlier. Now the average is]
$ A A^†/4 = G^2/8 = G/4. $
#bi[百分之百通过。连全部四路相关都对，换任何线性合束器再量平均强度也分不开。这个模拟器只需普通复波。][Perfect transmission. Every correlation agrees. Even a different linear mixer followed by a mean intensity measurement will give the same result. Ordinary complex waves can run this simulation.]
#result[#bi[上一页把四分之一看得很严。原来它也有两种意思。每次都分四份，和许多次以后各分到四分之一，能支持两种不同的物理解释。][The innocent quarter had two meanings. A quarter on every trial and a quarter in the long run support different physical accounts.]]
#fine[#bi[此处只复制指定输入的一阶相干表。没有模拟通道对所有输入的行为、光子计数的高阶统计，或记录器与路径的联合测量。][This matches the first-order coherence table for one preparation. It gives no simulation of a full channel, higher counting statistics or joint measurements with the recorder.]]


#sec(19,four,"要偏离等亮多少，才救得回来？","How far from equal must the light go?")
#bi[我想给实验员留一点操作误差。对每一列单位振幅 $x$，找与它最接近的等亮列 $f$。让每项同相就能做到。用下式衡量偏离。][Allow the experimentalist some play. For each unit amplitude column $x$ find its closest flat column $f$ by matching phases. Measure departure by]
$ D(x)=1-max_f abs(f^† x)^2=1-(sum_j abs(x_j)/2)^2. $
#bi[这是两条复射线之间的弦距平方，等于两个纯态投影之差的弗罗贝尼乌斯范数平方的一半。它只用四个亮度的平方根，零恰好对应逐路等亮。][This squared chordal distance between rays is half the squared Frobenius distance of their projectors. It needs only the square roots of four intensities and vanishes exactly for equal light.]
#bi[记 $s=norm(P x)^2$，$t=norm(P f)^2<=s_*$。沿通过和未通过两个子空间分别使用柯西不等式，得][Write $s=norm(P x)^2$ and $t=norm(P f)^2<=s_*$. Split into transmitted and rejected components and apply Cauchy in each.]
$ abs(f^† x)<=sqrt(s t)+sqrt((1-s)(1-t)). $
#bi[右边是两个单位向量的点积。若 $s>s_*$，最接近的允许值是 $t=s_*$。于是 $D(x)>=L(s)$，其中][The right side is a dot product of unit vectors. For $s>s_*$ the nearest allowed value is $t=s_*$. Therefore $D(x)>=L(s)$ with]
$ L(s)=cases(0 & s<=s_*, (sqrt(s(1-s_*))-sqrt((1-s)s_*))^2 & s>s_* .) $
#fine[#bi[这里限制的是隐藏配方里每次纯波的形状。直接把平均亮度塞进公式会算成零。][The cost concerns individual waves in an underlying recipe. Substituting the mean intensities would return zero.]]

#sec(20,four,"整张表的最低代价","The least cost for the entire table")
#bi[上式第二段展开后是一条直线减去正常数倍的 $sqrt(s(1-s))$，在连接点斜率为零。因此 $L$ 凸。对任何纯波混合，詹森不等式给出][The second piece is affine minus a positive multiple of $sqrt(s(1-s))$ and has zero slope at the join. So $L$ is convex. For any mixture of pure waves, Jensen gives]
$ bb(E) D(x) >= L(bb(E) s) = L(S). $
#bi[给我 $v>=v_*$，令 $s=(1+v)/2$。用两个互相正交的子空间写出四个配方，仍等概率抽列。][For $v>=v_*$ put $s=(1+v)/2$. Use the two orthogonal subspaces to build four recipes and draw their columns uniformly.]
$ A=sqrt(2)P, quad B=-sqrt(2)(I-P), $
$ X_s=sqrt(s) A+sqrt(1-s) B. $
#bi[两矩阵对应列各自归一且正交，故每列能量都是一。又因 $A B^†=0$，平均矩阵为][Corresponding columns of $A,B$ are orthogonal unit vectors, giving unit energy per trial. Since $A B^†=0$, the mean matrix is]
$ X_s X_s^† /4=(s P+(1-s)(I-P))/2=rho_v. $
#bi[在 $s=s_*$，$X_s=Z/2$。任意 $s>=s_*$ 的第 $k$ 列与这张等亮表第 $k$ 列的内积正好达到上一页的上界。下界取到。较低可见度用第 15 节的零代价配方。][At $s=s_*$, $X_s=Z/2$. For any larger $s$, each column has exactly the overlap in the previous bound with the corresponding flat column. This attains the lower bound. Lower visibilities use the zero-cost recipe of §15.]
#result[#bi[只看一个通过率推得的下界，在这条噪声线上恰好够重建整个矩阵。][Along this noise line the lower bound from a single score is tight for the entire matrix.]]

#sec(21,four,"百分之九十五，要紧吗？","How much does 95 percent mean?")
#bi[假如精确通过率为 $95%$，最少平均偏离约为 $0.001316$。这台仪器对“每次都一样亮”很敏感。只检查平均亮度，很容易把解释说过头。][At an exact pass rate of $95%$, the minimum mean departure is about $0.001316$. This test is sensitive to what equal means. A check of average brightness alone invites an overclaim.]
#pic("departure",bi("横轴从九成开始。纵轴是弦距平方的平均，按百分数显示。","The horizontal axis starts at 90%. The vertical scale shows the mean squared chordal distance as a percentage."),width:90%)
#bi[若每次只有通过或失败，事先约好只在连续 $N$ 次全过时拒绝逐次等亮的纯相位模型。只要给定整个过去，每次通过的条件概率都不超过 $s_*$，连乘就够了。][For binary outcomes, precommit to reject the flat phase model only if all $N$ trials pass. It suffices that each conditional pass probability given the past is at most $s_*$. Multiply the bounds.]
$ s_*^(44) < 0.05 < s_*^(43) . $
#bi[固定做 44 次全过才够这个检验。没有声称这是最优实验。反复等一串好运、丢掉没响的轮次，都会改掉检验。][This rule needs 44 straight passes in a fixed run. It makes no optimality claim. Waiting for a lucky streak or discarding silent trials changes the test.]

#sec(22,five,"把四根线接回那只钟","Reconnect the clock")
#bi[把第 3 节的波多加一项，仍准确解波动方程。记 $s=t-x$。四个候选波形写成][Add a second pulse to §3. With $s=t-x$, the four alternatives below still solve the wave equation exactly.]
$ u_j=b_j f(s)+c_j f(s-1). $
#bi[在原点的钟走到一和二时分别要读到 $alpha_j,beta_j$。只须取][To read $alpha_j,beta_j$ at the origin at times one and two, simply take]
$ b_j=e alpha_j, quad c_j=e(beta_j-b_j e^(-1/4)). $
#bi[现在额外给一只两态探针。第一下把初态 $(1,0)^⊤$ 在实平面转过 $alpha_j$，第二下只给第二分量加相角 $beta_j$。输出为][Now add a two-state probe. At the first reading rotate $(1,0)^⊤$ in the real plane by $alpha_j$. At the second shift just the lower component by phase $beta_j$. The output is]
$ E_j=(cos alpha_j, e^(i beta_j) sin alpha_j)^⊤ . $
#bi[取 $(alpha_1,beta_1)=(0,0)$。其余三路分别取 $(arccos a,-2pi k/3)$，$k=0,1,2$。于是 $E_j=overline(v_j)$，正是第 9 节的记录器。这两个脉冲已把目标角度编进波形。][Use $(alpha_1,beta_1)=(0,0)$ and $(arccos a,-2pi k/3)$ for $k=0,1,2$ on the other paths. Then $E_j=overline(v_j)$, precisely the recorder of §9. These pulses encode the target angles by design.]
#result[#bi[若只抽一条，探针只留下一份记录。在这个方案里要得到 $G/4$，还须把路径标签等幅相干地保留到合束时。那是我亲手装上去的。][Sampling one history leaves one probe record. To obtain $G/4$ I also kept an equal coherent superposition of labels until recombination. I installed that part myself.]]

#sec(23,five,"如果探针只会拨同一根针","What if both readings turn the same dial?")
#bi[把刚才的探针拆开。假若每条路给它的操作 $U_j$ 都在同一组基上对角，初态为 $sum_l h_l |l⟩$，操作只给第 $l$ 项加相位 $phi_(j l)$，那么][Take apart the probe. Suppose all path operations $U_j$ are diagonal in one common basis. Start with $sum_l h_l |l⟩$ and let each operation add a phase $phi_(j l)$ to term $l$. Then]
$ C_(i j)=⟨ E_j,E_i ⟩=sum_l abs(h_l)^2 e^(i(phi_(i l)-phi_(j l))). $
#bi[这恰好是相位抽签。每次按 $abs(h_l)^2$ 抽出一个 $l$，让所有路都看同一列相位。反过来，每套有限相位抽签都能这么做，给每种配方分配一根基向量就行。][This is a phase lottery. Draw one $l$ with probability $abs(h_l)^2$ and use the same column of phases for every path. Conversely, any finite phase lottery admits such a probe, with a basis vector for each recipe.]
#bi[所以哪怕历史有无穷多，只要选出四类、等幅制备，探针只在共同基里拨相位，就到不了四面体表。上一节先混两分量再只转一个相位，这两步一般不能交换。光有不交换也未必超界。][Even with infinitely many possible histories, four equally weighted coherent labels and a common diagonal probe cannot reach the tetrahedral table. The mixing and selective phase shift of §22 generally fail to commute. Noncommutation alone gives no guarantee of crossing the bound.]
#result[#bi[我找到的共同问题，是不同历史怎样在一台仪器里留下可比较的记录。单凭历史的多少，回答不了它。][The joint question is how distinct histories leave comparable records in one instrument. Their number alone has no answer to give.]]

#sec(24,five,"回到时空，还欠一项预测","Back in spacetime, a prediction is missing")
#bi[回到乙手上。给每种延拓选同一个初始事件、速度和随身平行移动的轴 $e$，用固有时读潮汐 $W(v,e,v,e)$。这是手稿给我的比较办法。按过界后某段读数分组，就有了历史标签。][Back at the receiver, fix one launch, velocity and parallel-transported axis $e$. Read the tide $W(v,e,v,e)$ in proper time. This comparison comes from the manuscript. Grouping the traces over a later interval supplies history labels.]
#bi[若想给这些组量子权重，至少要说明怎样比较组间的振幅。譬如在历史框架里指定退相干泛函 $D$。对不相交的两组，合并记录时出现][Quantum weights require a rule for comparing amplitudes across groups. For instance, supply a decoherence functional $D$ in a histories framework. Two disjoint groups then obey]
$ D(A union B,A union B)= D(A,A)+D(B,B)+2 "Re" D(A,B). $
#bi[交叉项实部消失时才恢复这两格的普通加法。这里的 $D$ 与第 19 节的代价无关。路径密度矩阵也不能直接拿来当归一化的历史泛函。][Ordinary addition for this pair requires the real cross term to vanish. This $D$ is unrelated to the cost in §19. A path density matrix does not automatically define a normalised histories functional.]
#bi[我需要一条由引力理论给出的规则，独立算出制备、可实施的读出和这个交叉项，再去和仪器比。若我自己把四个向量填进去，算得再准也只是在检验自己的填法。][I would need a gravitational rule that independently predicts a preparation, an accessible readout and this cross term. Filling in four vectors myself tests only my own choice.]
#fine[#url(ar("gr-qc/9304006",43),"Hartle，第四节式 (4.1) 至 (4.6)","Hartle, §IV, Eqs. (4.1)–(4.6)") · #bi[可见的经典信号不保证可相干操纵的历史。][Visible classical signals do not guarantee coherent control of histories.]]


#sec(25,five,"能立刻分辨，就能立刻读到吗？","How soon can a finite probe tell?")
#bi[乙知道两种潮汐读数 $w_j(t)$ 过界以后会分开。假定同一只有限维探针从同一单位态出发，取 $ℏ=1$，只经一项有界厄米耦合接收这个信号。][The receiver knows two tidal traces $w_j(t)$ separate after crossing. Suppose the same finite probe starts in the same unit state and senses the trace only via a bounded linear coupling. Put $ℏ=1$ and use Hermitian generators.]
$ i dot(E)_j=(H_0(t)+w_j(t) K(t)) E_j, quad norm(K(t))_"op" <= g . $
#bi[两式相减。将差向量乘第一套演化的逆，剩下的驱动仅为读数差乘 $K E_2$，再左乘一个酉矩阵。积分取范数得][Subtract the equations. Undo the first evolution on the difference vector. Its remaining drive is the signal difference times $K E_2$, up to a unitary and a phase. Integrate and take norms.]
$ norm(E_1(T)-E_2(T)) <= g integral_0^T abs(w_1-w_2) "d"t . $
#bi[要写出四面体中任一对记录，左边至少为 $sqrt(2-2/sqrt(3)) approx 0.9194$。可对任意固定一对光滑延拓，读数差在零点各阶导数都为零。泰勒余项使右边对每个正整数 $n$ 都是 $o(T^n)$。][To produce any pair of tetrahedral records the left side must reach at least $sqrt(2-2/sqrt(3)) approx 0.9194$. For a fixed pair of smooth extensions the difference of the traces vanishes to every order at zero. Taylor's remainder makes the right side $o(T^n)$ for every positive integer $n$.]
#result[#bi[理想曲线任意早就有区别。这一类固定增益的探针，却无法在任意短的时间内把它放大到指定角度。这里没有假定真实仪器能跨时空合束。][Ideal curves differ arbitrarily early. This fixed-gain probe cannot turn the difference into a prescribed angle arbitrarily early. No interference between real spacetimes is assumed.]]

#sec(26,four,"四这个余数，住在哪个群里？","Which group remembers the remainder?")
#bi[回去看第 16 节。给四套最优方案轮流换名字，记这个置换为 $g$，生成四阶循环群 $C_4$。在整数次数向量里取零和格 $L$。][Return to §16. Cycle the names of the four optimal recipes by $g$, generating the cyclic group $C_4$. Let $L$ be the zero-sum lattice of integer counts.]
$ 0 arrow.r L arrow.r ZZ^4 arrow.r^(sum) ZZ arrow.r 0. $
#bi[总次数 $N$ 自身不动。任选总和为 $N$ 的整数向量 $m$，换名后与原来相差 $d=g m-m in L$。换另一个提升 $m+l$，差值增加 $(g-I)l$。][The total $N$ stays fixed. Lift it to any integer vector $m$ of that sum. Its defect is $d=g m-m in L$. Choosing $m+l$ changes the defect by $(g-I)l$.]
#bi[一阶余循环由生成元上的值决定。绕四圈的条件为 $(I+g+g^2+g^3)d=0$，在 $L$ 上自动成立。故][A 1-cocycle is fixed by its value on the generator. The relation $(I+g+g^2+g^3)d=0$ holds throughout $L$. Hence]
$ H^1(C_4,L)= L \/ ((g-I)L) ≅ ZZ \/ (4 ZZ) . $
#bi[验证最后一步。相邻基向量的差生成 $L$，所以每个 $d$ 都是某个 $(g-I)m$。类为零，恰好意味着 $m$ 减去一个零和整数向量后能变成常数列。条件就是 $4 ∣ N$。故从 $N$ 到类的映射是满射，核为 $4 ZZ$。][For the last step, adjacent basis differences generate $L$, so every $d$ is some $(g-I)m$. Its class vanishes precisely when subtracting a zero-sum integer vector makes $m$ constant, exactly when $4 ∣ N$. Thus the map from totals onto classes has kernel $4 ZZ$.]
#fine[#bi[这是群上同调。第 8 节用的是图上同调。两次计算都没有假定时空本身有洞。][This uses group cohomology. Section 8 uses graph cohomology. Neither group infers a hole in spacetime.]]

#sec(27,five,"把页边的四分之一擦掉","What I left in the margin")
#bi[我又翻开那四本笔记。最初我以为，只要找到足够多份自洽的未来，量子概率就会自己出现。现在我能指出写下四分之一时，究竟偷带了什么。][I opened my four notebooks again. I had hoped that enough consistent futures would somehow yield quantum probabilities. Now I can name the extra assumptions I brought to the margin.]
#bi[要抽签，需要一套权重。要合束，需要一套比较相位和记录的办法。连把“每次一样亮”换成“平均一样亮”，都足以让同一个反例掉头。][A lottery needs weights. Recombination needs a way to compare phases and records. Even changing equality on each trial to equality on average reverses the verdict of the same experiment.]
#bi[我愿意保留一个更窄的猜想。也许有一个更细的动力学，留下几何时，我们看见多个延拓，留下仪器记录时，我们看见概率。第 5 节的例子说明，压掉细节能同时丢掉轨迹的唯一性和选轨的权重。它还解释不了玻恩规则。][I would keep a narrower conjecture. Perhaps a finer dynamics leaves several continuations when we retain geometry, and probabilities when we retain instrument records. In §5 discarding detail loses both a unique trajectory and the information selecting its weights. That example leaves the Born rule unexplained.]
#result[#bi[我在页边留下一道题。给定同一份过去，能否从一个具体的引力模型算出两段潮汐记录的干涉项，再找出一个只抽签的模型做不到的读数？][I left a question in the margin. Given one past, can a specific theory of gravity predict an interference term between two tidal records and a reading beyond a specified lottery?]]
#bi[我把页边那四个四分之一擦掉了。只有算出配方、证明了等权的那一页，我没舍得擦。][I erased the four quarters from the margin. On the page where I could prove the weights had to be equal, I let them stand.]

#sec(28,five,"出处、边界与复算","Sources, limits and checks")
#set text(size:bi(12.9pt,12.35pt))
#set par(leading:.75em,spacing:1.07em,justify:false)
#sub("物理问题","Physical question")
#url(gr+"#L240-L348","OpenAI，《真空引力坍缩 I》，定理 A、B","OpenAI, Vacuum gravitational collapse I, Theorems A and B") · #url(gh+"lean/docs/390.md","形式化范围","Formalisation scope") \
#bi[按作者陈述有条件地讨论。未重跑 Lean。没有采用所有版本宇宙监督都已解决的说法。第 3、22 节的波只依赖一维波动方程。][I take the reported theorem conditionally. I have not rerun Lean or assumed all formulations of censorship are settled. The waves in §§3 and 22 use only the one-dimensional wave equation.]
#url(ar("1201.5622",4),"Athanassoulis 与 Paul，推论 2.2","Athanassoulis and Paul, Corollary 2.2") · #url(ar("gr-qc/9304006",43),"Hartle，历史的概率","Hartle on probabilities of histories")
#sub("已有数学与本文的计算","Mathematical precedents and calculations")
#url(ar("1508.04027",3),"Kayser、Luoma 与 Strunz，式 (4)、第四节","Kayser, Luoma and Strunz, Eq. (4) and §IV") · #url(ar("1701.01139",5),"Szymusiak，定理 2","Szymusiak, Theorem 2") · #url(schur,"Girard 等，命题 12、13","Girard et al., Props. 12–13") \
#bi[已有四面体矩阵、噪声线和等价极值。这里把极值与显式配方接起来，追问整批次数、最小平均偏离与探针读出，不主张首创。][The tetrahedral matrix, noise line and equivalent extremum have precedents. I combine the bound with explicit mixtures and ask about batch sizes, least mean departure and probe response. No priority claim.]
#url(art,"欧氏张量几何","Euclidean tensor geometry") · #url(sac,"合成算术上同调 I–IV","Synthetic arithmetic cohomology I–IV") · #url(repo+"/tree/main/gluing","三站随笔","Three stations") \
#bi[第 10 节引用定价性质。第 26 节只借保留整结构的思路。有限模型不依赖这些预印本的证明。][§10 quotes the pricing property. §26 borrows the question about integral structure. The finite model is independent of those manuscripts.]
#sub("动手","Try it")
#lab · #src("model") · #src("check") · #readme \
#bi[先调出四套最高分，再把可见度拨到 0.9。所有曲线来自公式，没有采用天文观测数据。][Try the four optimal settings, then set visibility to 0.9. All curves are synthetic. No astronomical observations enter.]
