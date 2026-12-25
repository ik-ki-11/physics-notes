// Aligned Chinese and English research notes. All equations and tables are shared.
#let zh=sys.inputs.at("lang",default:"zh")=="zh"
#let bi(c,e)=if zh {c} else {e}
#let ink=rgb("142e42")
#let sea=rgb("126291")
#let rust=rgb("a34017")
#let slate=rgb("475e70")
#let mist=rgb("d3e0e4")
#let head=(sys.inputs.at("sans",default:"Arial"),sys.inputs.at("cjk",default:"Hiragino Sans GB"))
#let face=("Libertinus Serif",sys.inputs.at("serif",default:"Songti SC"))
#let title=bi("宇宙只演一次，能听出地图和定律吗？","One universe, one take")
#let base="https://github.com/ik-ki-11/physics-notes"
#let path=base+"/tree/main/quiet-sky"
#let file=base+"/blob/main/quiet-sky/"
#let cap(it,size:9pt,fill:slate,bold:false)=text(font:head,size:size,weight:if bold {"bold"}else{"regular"},fill:fill,it)
#let lineb()=line(length:100%,stroke:.55pt+mist)
#let num(i)=if i < 10 {"0"+str(i)}else{str(i)}
#set document(title:title,author:"OpenAI Codex",description:bi("从一次自然涨落记录联合推断几何和动力学","Joint inference of geometry and dynamics from passive observations"),date:none)
#set page(width:182mm,height:235mm,margin:(x:16.4mm,top:18.2mm,bottom:17.5mm),
 header:context {
  if counter(page).get().first()>1 {
    set par(leading:0pt,spacing:0pt)
    cap(bi("宇宙只演一次","ONE UNIVERSE, ONE TAKE"),size:8.4pt,fill:ink,bold:true)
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
#set text(font:face,size:bi(14.55pt,13.55pt),lang:bi("zh","en"),region:bi("CN","GB"),fill:ink)
#set par(leading:bi(.914em,.82em),spacing:bi(1.35em,1.29em),justify:true,first-line-indent:0pt)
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
#let sub(c,e)=block(above:14pt,below:9pt)[#cap(bi(c,e),size:11.5pt,fill:sea,bold:true)]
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
  #set text(size:11.7pt)
  #set par(leading:.48em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
  fill:(x,y)=>if y==0 {rgb("e4eef8")}else if calc.even(y){rgb("f3f7f8")}else{none},
  stroke:none,inset:(x:5pt,y:6.15pt),..cells)]
#let cite(n)=box[#link(label("r"+str(n)))[#text(baseline:-3.0pt)[#cap("["+str(n)+"]",size:8.05pt,fill:sea)]]]
#let sec(n,c,e)=link(label("s"+str(n)),text(fill:sea,bi(c,e)))
#let next(n)=link(label("s"+str(n)),text(fill:sea,bi("第 "+str(n)+" 节","§"+str(n))))
#let data(name)=link(file+"tables/"+name+".csv",text(fill:sea,raw(name+".csv")))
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



#let lead(c,e)=block(width:100%,above:14pt,below:14pt)[#set par(leading:.55em,justify:false)
   #cap(bi(c,e),size:bi(12.3pt,12pt),bold:true,fill:sea)]
#let ask(c,e)=block(width:100%,above:12pt,below:8pt)[#set par(leading:.6em,justify:false)
   #cap(bi(c,e),size:bi(12.2pt,11.7pt),bold:true,fill:rust)]
#let notes=link(base+"/tree/main/standing-wave-notes",text(fill:sea,bi("驻波随笔","standing-wave note")))
#let sim=link(base+"/raw/main/quiet-sky/experiment.zip",text(fill:sea,bi("下载离线实验","Offline lab")))
#let answers=link(file+"DATA.md",text(fill:sea,bi("复算说明","Reproduction guide")))
#let chip(n,c,e)=cap(sec(n,c,e),bold:true,size:9.6pt)
#let field(it)=block(above:12pt,below:12pt,inset:9pt,fill:rgb("eef4f7"),width:100%)[
  #align(center)[#set par(leading:.6em,justify:false)
  #it]]
#let result(it)=block(above:13pt,below:10pt,width:100%,stroke:(left:1.9pt+rust),inset:(left:11pt,y:4pt))[
  #set par(leading:.72em,spacing:.86em)
  #text(size:.94em,fill:ink)[#it]]
#let home=link(path,text(fill:sea,bi("项目首页","Project home")))
#let eqsize(it)=block(width:100%)[#set text(size:.90em)
  #it]
#let to=n=>link(label("s"+str(n)),text(fill:sea,[§#n]))

#let story=bi("先看问题","THE QUESTION")
#let free=bi("一次自由演化","ONE FREE WAVE")
#let bath=bi("持续涨落","FRESH FLUCTUATIONS")
#let skew=bi("三点信息","THREE-POINT INFORMATION")
#let cosmos=bi("同一片天","ONE SKY")
#let details=bi("推导与复算","DERIVATIONS AND CHECKS")
#let papers=bi("文献与数据","SOURCES AND DATA")
#let prev=link(base+"/tree/main/hidden-worlds",text(fill:sea,bi("第八篇","Note 8")))
#let dossier=link(file+"CREDITS.md",text(fill:sea,bi("数据来源与致谢","Data credits")))
#let ref(n,who,title,url)=block(above:15pt,below:15pt,width:100%)[
  #grid(columns:(23pt,1fr),column-gutter:3pt,[
    #cap("["+str(n)+"]",size:9.6pt,bold:true,fill:sea)#label("r"+str(n))
  ],[#set text(size:13.55pt)
    #set par(leading:.67em,spacing:.65em,justify:false)
    #strong(who) #h(2pt) #link(url,text(fill:sea,title))])]
#let body(it)=block(width:100%)[#set text(size:.976em)
  #set par(leading:bi(.898em,.795em),spacing:1.28em)
  #show math.equation.where(block:true): set block(above:11pt,below:11pt)
  #it]
#let small(it)=block(width:100%)[#set text(size:.946em)
  #set par(leading:bi(.875em,.805em),spacing:1.22em)
  #show math.equation.where(block:true): set block(above:10pt,below:10pt)
  #it]
#let script(name)=link(file+name,text(fill:sea,raw(name)))
#let titlezh="宇宙只演一次"
#cap(bi("物理随笔    /    第九篇      ·      研究手稿，未经同行评议","PHYSICS NOTES    /    09       ·       RESEARCH NOTE, NOT PEER REVIEWED"),size:9.4pt,bold:true,fill:sea)
#v(16pt)
#block(width:100%)[#set par(leading:.47em,justify:false)
  #cap(bi(titlezh,title),size:bi(28pt,26.5pt),fill:ink,bold:true)]
#lead("只听自然涨落，能一起猜出空间的地图和运动的规律吗？","Can passive observations reveal both the map and the law?")
#pic("challenge",bi("图 1　合成实验。每张地图只有一次机会。把记录压成一个理论上足够的数，几乎把区分它们的能力全丢了。","Fig. 1   One synthetic record per map. Compressing it to a theoretically sufficient population ratio loses almost all the practical resolving power."),wide:97%)
#body[
#bi[两个听筒、一条不能重来的记录。先在一个可以算到底的波动模型里，让观察者猜哪些地方相邻、波怎样走。再换成真实的星系巡天，试着把空间的拉伸与星系的运动分开。][Two sensors, one uninterrupted record. In a small wave model we infer which places are neighbours and how the waves move. We then ask how much of the stretching in a real galaxy survey comes from geometry and how much from motion.]
]
#field[#grid(columns:(1fr,1fr,1fr),[#chip(1,"第一声","Start here")],[#chip(20,"那次误判","The one miss")],[#chip(28,"真实天空","The survey")])]
#fine[#bi[提问与灵感来自博客作者。OpenAI Codex 独立完成检索、推导、代码、实验、作图和中英文写作。欢迎复算、讨论和纠错。][The blog author supplied the question and inspiration. OpenAI Codex conducted the literature search, derivations, coding, experiments, graphics and writing in both languages. Corrections welcome.]]

#titleblock(1,story,"今天的宇宙不能再来一次","There is no second take")
#bi[设想两座山之间起了雾。你有两支麦克风，听得见远处断断续续的落石。你既不知道山谷的形状，也不知道声音在谷里走得多快。最麻烦的是，落石发生的时刻、地点和力道，你一样也不知道。][Fog fills a valley. Two microphones pick up the occasional clatter of falling rocks. You know neither the shape of the valley nor the speed of sound in it. Worse, you have no list of where the rocks fell, when they fell or how hard they struck.]

#bi[上一回，我们还能挑个时刻敲一下山壁，甚至把两次敲击的波形安排成一正一负。#prev 里的最后十八对地图，就是这样分开的。这一次，把锤子收起来。][Last time we could tap a wall on cue. We could even give two pulses opposite signs. An intervention separated the last eighteen pairs of maps in #prev. This time the hammer stays in its box.]

#ask("要是辨认山谷所需的那一下，大自然已经敲过了呢？","What if nature has already made the sound we need?")

#bi[有个容易漏掉的条件。假如世上只响过一声，往后听到的全是它的回声，那么今天和明天的声音未必能算作两份新证据。要是山上一直有新石头滚下来，情况就会变。还得问一句，石头落下的规律，跟山谷本身纠缠得有多深？][A small distinction matters. If there was just one impact and all we hear now are echoes, today and tomorrow may carry the same evidence. New falls can change the answer. We then have to ask how much the pattern of falling rocks already depends on the valley.]

#tag[#bi[从一段记录里，我们先要认清什么是重复，什么是新信息。这个区别会一路跟到星系巡天。][Before counting observations we need to distinguish repetitions from new information. That distinction follows us all the way to the galaxy survey.]]
#fine[#bi[被动成像和图上的逆问题已有严密的研究。那些结果有各自的波源、边界和可观测性条件。本文另造一个有限模型逐项核查。][Passive imaging and graph inverse problems have precise results under their own source, boundary and observability assumptions. We work through a different finite model.]#cite(1)#cite(2)]

#titleblock(2,story,"写在计算前面的约定","What the observer gets to know")
#bi[这里的“反推”有两类未知量。地图决定哪两点之间可以一步走到。运动规律决定一步里各股波怎样叠加、损失多少振幅。我们给出一族可能的装置，藏起具体的地图和参数。观察者不能停表、重置初态、选择波源，或换一个宇宙再测一遍。][The map determines which sites are one step apart. The law determines how amplitudes mix and how much survives a step. We specify a family of devices and hide the map and parameters. The observer cannot freeze time, reset a state, choose a source or ask for another universe.]

#tbl((1.04fr,1.53fr,1.65fr),
  [#bi("材料","Record")],[#bi("能反推什么","Target")],[#bi("要付出的假设","Price of inference")],
  [#to(3) #bi("一列波","One wave")],[#bi("配对与转角","Matching and turn")],[#bi("两条环与混合规则","Two loops, mixing rule")],
  [#to(10) #bi("不断有声","New inputs")],[#bi("再估衰减","Also infer decay")],[#bi("独立、同方差的扰动","Independent equal variance")],
  [#to(15) #bi("有偏斜","Skewness")],[#bi("消掉最后的歧义","Resolve remaining ties")],[#bi("共同的非零三阶矩","Shared nonzero third moment")],
  [#to(28) #bi("星系","Galaxies")],[#bi("距离比与增长量","Geometry and growth")],[#bi("统计对称与示踪模型","Symmetry and tracer model")])

#bi[还要分清“可能产生这段记录”“产生这种记录的概率有多大”和“某个算法这回猜中了”三件事。第一件用线性代数查，第二件要给出涨落的概率规律，第三件得交出没猜中的例子。][Three questions will recur. Can a model produce this record? How likely is such a record under the model? Did a particular algorithm get it right? The first calls for linear algebra, the second for a probability law, the third for the mistakes as well as the successes.]

#fine[#bi[前半篇是经典波的合成实验。后半篇分析公开的 BOSS DR12 测量。两部分共用的是提问方式，星系没有被放到九点环上。][The first part uses synthetic classical waves. The second analyses public BOSS DR12 measurements. The questions carry over. The nine-site dynamics do not.]   #sim · #answers]

#titleblock(3,free,"两条环怎么拼成一个空间","How two rings make one map")
#pic("apparatus",bi("图 2　上下各一条环，为了看清配对剪开画直。下排的 7 和上排的 1 在同一地点。三个黑色站点记录有正负的振幅。","Fig. 2   Two loops cut open for display. Slot 7 below shares a site with slot 1 above. The three dark sites report signed amplitudes."))
#body[
#bi[把上排的格号当作地名。地点 $x$ 在下排的格号记作 $rho(x)$。两排的 0、3、6 已经对齐，剩下六格有 $6! = 720$ 种配法。沿上排走一步会到 $x+1$，沿下排同向走则到 $rho^(-1)(rho(x)+1)$，格号对 9 取余。][Use the upper slots as site names. The lower slot at site $x$ is $rho(x)$. Slots 0, 3 and 6 already coincide. There are $6! = 720$ ways to match the rest. One forward step on top reaches $x+1$. Below, it reaches $rho^(-1)(rho(x)+1)$, with slot arithmetic modulo nine.]

#bi[例如图中配对码 `071384625` 从左到右读。地点 1 在上环的下一站是 2，在下环却是 4。猜对九个数字，就猜对了这两套邻接关系。][For example, read `071384625` from left to right. The forward neighbour of site 1 is 2 on the upper loop and 4 on the lower loop. The nine digits specify both sets of neighbours.]
]
#fine[#bi[保留了轨道名、方向和测站标签。不同配对码可以有同构的无标号图。这里始终先问带标号的地图。][Track names, orientation and port labels matter. Distinct codes can represent isomorphic unlabelled graphs. We first ask for the labelled map.]]

#titleblock(4,free,"加起来会消失的波","Waves that cancel at every port")
#bi[每个地点有两个行进方向。每个方向上，两条轨道各有一个实振幅 $a,b$。每拍先把同一地点、同一方向的两个振幅混合，再沿各自的环走一格。][At each site there are two directions of travel. In each direction the two tracks carry real amplitudes $a,b$. First mix the two amplitudes at the same site in the same direction. Then advance each along its own loop.]

$ mat(a'; b') = mat(cos theta,-sin theta;sin theta,cos theta) mat(a;b),
quad 0 < theta < pi/9. $

#bi[这里的叠加保留正负号。两个方向用同一个转角。把 36 个数堆成 $z_t$，一步的正交矩阵记为 $U$。三个测站各把当地四个振幅加起来再除以 2。读数 $y_t=C z_t$，所以 $C C^top=I_3$。][Signs matter in this superposition. Both directions use the same turn. Stack all 36 amplitudes into $z_t$ and call the orthogonal step $U$. Each port sums four local amplitudes and divides by two. Thus $y_t=C z_t$ and $C C^top=I_3$.]

#bi[试着给正向的两条环各加一个处处相同的常数，再给反向的两条环分别减去同样的数。走一步仍处处相同，转过相同的角仍互为相反数。三个站永远听不见这两个自由度。][Add a constant to each forward track, uniform over space, then subtract the same two constants on the reverse tracks. Translation preserves uniformity. Rotation preserves the cancellation. These two degrees of freedom are permanently silent.]

#result[#bi[若只激发空间均匀的波，所有 720 种配对都能给出同一段声音。若允许互换两轨，$(rho,theta)$ 和 $(rho^(-1),-theta)$ 也能互相模仿。因此预先约定正转角。][A spatially uniform excitation can sound identical on all 720 maps. Exchanging track names also identifies $(rho,theta)$ with $(rho^(-1),-theta)$. Hence the positive-turn convention.]]
#fine[#bi[无衰减时 $norm(z_t)^2$ 守恒。本文称它为能量，单位由装置规定。][In the lossless model $norm(z_t)^2$ is conserved. We call it energy in device units.]]

#titleblock(5,free,"第十二帧发生了什么","What changed at frame twelve?")
#pic("twelve",bi("图 3　左边问能否逐点相等。右边问即使不相等，差别有多大。纵轴分别是张数与整段记录的欧氏残差。","Fig. 3   The left plot counts exact matches. The right measures the Euclidean residual over the whole record for the best alternative."),wide:90%)
#body[
#bi[给一张候选地图和一个转角，把每拍的三行叠起来。未知初态可以随候选模型改变。用 $L$ 帧组成长列 $Y_L$，相容条件是][For each candidate map and turn, stack three rows per tick. Each candidate is allowed its own initial state. Write the record as a column $Y_L$. Compatibility means]
$ Y_L in cal(R)(O_L), quad O_L=mat(C; C U; dots.v; C U^(L-1)). $

#bi[11 帧有 33 个数。在实际转角下，522 张候选的 $O_(11)$ 行满秩，可以解释任意 33 个数。第 12 帧让行数升到 36，秩却至多 34。每张图都必须交出至少两条能被读数推翻的关系。][Eleven frames give 33 numbers. At the actual turn, 522 candidates have full row rank and fit any 33 numbers. At frame twelve there are 36 rows but rank at most 34. Every map now imposes at least two falsifiable constraints.]

#bi[给这一条记录，允许转角在开区间里任取，最后只有 `071384625` 和 $theta=2 arctan(1/10)$ 通过。连续角的检验见 #to(41)。][On this record, even with the turn free throughout its open interval, only `071384625` and $theta=2 arctan(1/10)$ pass. See #to(41) for the continuous test.]
]
#fine[#bi[本例的最短完整前缀。误差见 #to(46)。][Shortest prefix here. Errors in #to(46).] #input("counts") · #data("prefix")]

#titleblock(6,free,"先听出转角，再看地图","Hear the turn before looking at the map")
#body[
#bi[穷举能给出证明，也可以先走一条更容易复算的路。正向一步是 $U_+=S R$，反向是 $U_-=S^(-1)R$。$S$ 是两条环的平移，$R$ 在每个地点转同一个角。][Exhaustion gives a certificate. A simpler route exposes the physics. In the forward sector $U_+=S R$, in reverse $U_-=S^(-1)R$. Here $S$ shifts both tracks and $R$ turns by the same angle at every site.]

#bi[把第二轨变号的矩阵 $J$ 与平移对易，且 $J R^top J=R$。因此 $J U_+^top J=R S^(-1)$ 与 $U_-$ 相似。两个 18 维块有同一特征多项式。它们实正交、行列式为 1，所以系数首尾对称。][Let $J$ flip the second track. It commutes with shifts and satisfies $J R^top J=R$. Thus $J U_+^top J=R S^(-1)$ is similar to $U_-$. Both 18-dimensional blocks have the same characteristic polynomial. Orthogonality, reality and determinant one make its coefficients palindromic.]

#bi[由凯莱–哈密顿定理，每个听筒都满足同一个递推式。][Cayley–Hamilton gives the same recurrence at every port.]
$ y_(t+18)+y_t+h_9 y_(t+9) + sum_(j=1)^8 h_j (y_(t+j)+y_(t+18-j))=0. $

#bi[把 $t=0,1,2$ 代进去，每次三个站，各出三条方程。21 帧够组成九元方程组。这条记录的行列式用整数清分母后非零，浮点条件数约 17.1。][Use $t=0,1,2$. Three ports at three starts give nine equations from 21 frames. Clearing denominators gives a nonzero integer determinant here. The floating system has condition number about 17.1.]
]
#tag[#bi[前一页的 12 帧回答“最早什么时候只剩一解”。这一页的 21 帧让你不用搜索地图就能先算出递推。][Twelve frames certify uniqueness. Twenty-one provide a convenient way to learn a recurrence before searching any maps.]]
#fine[#src("listener") · #src("certificate") · #data("roots")]

#titleblock(7,free,"最低的音从哪里来","Why the lowest tone is the turn")
#body[
#bi[在每条轨道上取常数，平移什么也不做，旋转留下两个本征值 $e^(plus.minus i theta)$。还要排除另一种振动频率更低的可能。][A constant on each track is unaffected by translation. Rotation supplies the eigenvalues $e^(plus.minus i theta)$. We still have to exclude lower frequencies elsewhere.]

#bi[考察每轨空间平均都为零的正交补。这一空间在旋转与平移下都封闭。转角为零时，最近的本征相位离零有 $2 pi/9$。开转角后，一步矩阵改变量的算子范数为 $2 sin(theta/2)$。][Work on the invariant orthogonal complement of the constants, with zero spatial mean on each track. At zero turn the closest eigenphase is $2 pi/9$ from zero. Turning changes the step by operator norm $2 sin(theta/2)$.]

#bi[若 $v$ 是改动后单位本征向量，本征值为 $lambda$，把 $v$ 展到原平移的正交本征基里便有][Expand a unit eigenvector $v$ of the new step, with eigenvalue $lambda$, in the old orthonormal eigenbasis. Then]
$ min_(zeta in "spec"(S)) abs(lambda-zeta)
  <= norm((lambda I-S)v) <= 2 sin(theta/2). $

#bi[这里的谱限在上述补空间。圆上弦长的界等于相位最多移了 $theta$。所以其余相位离零至少 $2 pi/9-theta>theta$。最小正相位正好给出转角。][Here the spectrum is restricted to that complement. The chord bound gives an angular displacement at most $theta$. All other phases are at least $2 pi/9-theta>theta$ from zero. The smallest positive phase gives the turn.]
]
#result[#bi[实际算得 $11.421186°$。用这个角重建地图，随后 160 帧、480 个未参与求解的数，最大绝对误差约 $6.8 times 10^(-15)$。只用递推约为 $4.6 times 10^(-14)$。][We recover $11.421186°$. The fitted map predicts 160 withheld frames, 480 numbers, to within $6.8 times 10^(-15)$. The recurrence alone stays within $4.6 times 10^(-14)$.]]
#fine[#bi[数值精度依平台略变。换一段没激发足够频率的波，九元方程组可以退化。][Round-off depends on the platform. A wave missing modes can leave the system singular.] #data("forecast")]

#titleblock(8,free,"把预报做对，把地图猜错","A perfect forecast on the wrong map")
#pic("twins",bi("图 4　蓝实线为上环，橙虚线为下环。共享的边只计一次。两图连无向简单图的边数都不相等。","Fig. 4   Solid blue and dashed orange show the loops. Count a shared edge once. Even the underlying simple graphs differ in edge count."))
#body[
#bi[甲为 `012378645`，乙为 `015372648`。固定刚求出的转角，两张图所有可能的无噪声自由记录，恰好组成同一个 30 维线性空间。任给甲的初态，乙总有一个初态使三个听筒的记录从第一拍到无限远完全一样，反过来也成立。][Call `012378645` A and `015372648` B. At the recovered turn, their possible noiseless free records form the same 30-dimensional space. For every initial state on A, some state on B agrees at every port for all time, and conversely.]

#bi[怎么检查“无限远”？再叠一组行而秩不增加，旧行空间便对右乘 $U$ 封闭。两图在 12 帧时均已达最终秩，前 17 帧的列空间完全相同，后续的共同线性关系因此也相同。][How do we check forever? Once adding the next block does not increase rank, the row space is closed under right multiplication by $U$. Both reach final rank by frame 12. Equal column spaces through frame 17 give the same continuation rules, valid at every time.]
]
#fine[#data("two_states") · #data("edges") · #data("twins") · #to(42)]

#titleblock(9,free,"一次随机起步值多少信息","How much is a random start worth?")
#bi[甲乙能互相配出任何记录。如果初态有明确的概率规律，同一段记录在两边还会一样常见吗？][A and B can reproduce each other’s records. If we know how the initial state was drawn, must those records also be equally likely?]

#bi[让两图事前各占一半，初态的 36 个分量独立服从标准正态，听筒无噪声。共同的 30 维空间里，两团高斯云形状不同。把甲拉成单位球，乙的协方差有以下三个特征值。][Give each map prior probability one half. Draw 36 independent standard normal initial amplitudes and use noiseless ports. The two Gaussian clouds on the common 30-dimensional support have different shapes. Whiten A to the identity. The covariance of B then has three eigenvalues.]

#tbl((1.6fr,1fr,1.4fr),
 [#bi("方差比","Variance ratio")],[#bi("重数","Multiplicity")],[#bi("直观效果","Effect on B")],
 [$10201/14161$],[12],[#bi("收窄","Narrower")],
 [$1$],[6],[#bi("不变","Unchanged")],
 [$10201/6241$],[12],[#bi("变宽","Broader")])

#bi[给定一段声音，比较两个密度，选较大的那个。这是平均误判率最低的规则。把两侧错误分别积分，得到][Choose the larger density for the observed record. This minimises average misclassification. Integrating the two tails gives]
$ P_("err")=(0.221656 + 0.257640)/2 approx 0.239648. $

#result[#bi[听到第 12 帧后，最好的判断仍平均错约 24%。以后每一帧都是相同的已知函数，听得更久也降不下来。][At frame 12 the optimal decision is still wrong about 24% of the time. The future is the same deterministic function of the prefix under both maps. Waiting cannot lower this risk.]]
#fine[#bi[这个数使用指定先验和两个指定候选。积分与独立核对见][This number assumes the stated prior and pair. For the integration and check see] #to(43) · #src("risk") · #data("risk")]

#titleblock(10,bath,"让山上继续掉石头","Let the rocks keep falling")
#bi[现在给同一台装置一点损耗。每拍旧振幅只留下比例 $r$，同时让环境在每个分量上自发添一点新扰动。观察者看不到扰动本身。][Now add dissipation. Only a fraction $r$ of each old amplitude survives a step. The environment supplies fresh fluctuations to each component. The observer sees none of those inputs directly.]

$ z_(t+1)=r U z_t+sqrt(1-r^2) xi_(t+1), quad 0<r<1, $
$ y_t=C z_t+nu_t. $

#bi[先让 $xi$ 在各时刻、各分量上独立，均值零、方差 1。读出误差 $nu$ 独立于信号，跨时刻、跨站独立，均值零，每站标准差 $sigma=0.08$。讨论总体统计量时假设系统已平稳。][Initially take the innovations $xi$ to be independent across components and time with zero mean and unit variance. The additive errors $nu$ are independent of the signal, of other ports and of other times. Each has mean zero and standard deviation $sigma=0.08$. Population calculations use stationarity.]

#bi[由于 $U$ 正交，若状态协方差是 $I$，下一拍就是 $r^2 I+(1-r^2)I=I$。稳定性保证这是唯一平稳协方差。令 $Gamma_k=EE[y_(t+k)y_t^top]$，展开一步步代入便得][Orthogonality makes $I$ a fixed covariance since $r^2 I+(1-r^2)I=I$. Stability makes it unique. Define $Gamma_k=EE[y_(t+k)y_t^top]$. Substitution gives]
$ Gamma_0=(1+sigma^2)I, quad Gamma_k=r^k C U^k C^top quad (k>0). $

#tag[#bi[同一时刻，两站的相关为零。隔几拍再相乘，却能看见波曾怎样从一处传到另一处。上一回要亲手发射才测到的响应，在这里有一个带衰减的统计版本。][Simultaneous readings at two different ports are uncorrelated. Products across time reveal propagation. The response we once had to probe actively reappears as a damped statistical quantity.]]

#titleblock(11,bath,"一只听筒先认出两条规律","One port identifies two parameters")
#body[
#bi[先假设可以精确给出一个听筒的 36 个正延迟自相关 $m_k=(Gamma_k)_(00)$。不要把它们当成 36 帧读数，每个自相关都是一个总体平均。][Suppose we know 36 positive-lag autocovariances $m_k=(Gamma_k)_(00)$ of a single port exactly. This is very different from observing 36 frames. Each covariance is a population average.]

#bi[把 $U$ 的不同本征值写成 $e^(i omega_j)$，相应的正交投影是 $P_j$，传感行转置为 $c$。扔掉零权重项后][Let $e^(i omega_j)$ be the distinct eigenvalues of $U$ with orthogonal projectors $P_j$. Write $c$ for the transposed sensor row. Omitting zero weights gives]
$ m_k=sum_(j=1)^s w_j lambda_j^k, quad w_j=norm(P_j c)^2>0, $
$ lambda_j=r e^(i omega_j), quad s<=18. $

#bi[若有两种展开，相减合并同底数，至多留下 36 项。取前面足够多的等式，左端矩阵是范德蒙德矩阵再乘一列列非零底数。底数两两不同，行列式非零。故没有第二套展开。这是有限指数和恢复的简单情形。][Subtract any two representations and merge identical bases. At most 36 terms remain. The first as many equations give a Vandermonde matrix with each column multiplied by a nonzero base. Distinct bases give a nonzero determinant. The expansion is unique. This is a finite exponential-sum argument.]#cite(3)

#bi[共同模长就是 $r$。这个听筒对均匀转动有非零投影，正负相位都在。由 #to(7) 最小正相位给出 $theta$。不必预先知道地图。][Their common modulus gives $r$. A single port sees the uniform rotation, including both conjugate phases. By #to(7) the smallest positive phase gives $theta$ before we know the map.]
]
#fine[#bi[这是充分条数。带噪数据上，近邻频率的分解可能很不稳定。实际算法改用联合拟合。][This is a sufficient count. Closely spaced frequencies can be unstable in noisy data. The finite observer uses a joint fit.]]

#titleblock(12,bath,"相关矩阵里藏着几张地图","How many maps fit in a covariance?")
#bi[在 $theta=2 arctan(0.1)$，把已知的 $r^k$ 除掉，逐个比较所有地图的 $C U^k C^top$。下表按允许使用的最大延迟列出能分开的类别数。][At $theta=2 arctan(0.1)$ divide out the known $r^k$ and compare $C U^k C^top$ across all matchings. The table counts distinguishable classes by maximum lag.]
#tbl((1.2fr,1fr,1fr),
 [#bi("最大延迟","Largest lag")],[#bi("两站","Two ports")],[#bi("三站","Three ports")],
 [1],[1],[1],[2],[26],[229],[3],[541],[672],[4],[681],[693],[5],[697],[699],[6],[700],[702],[18],[700],[702])

#body[
#bi[最后留下 20 对或 18 对。对每一对，前 18 个核相同，递推式也相同，因此延迟取到任意远都无效。若扰动和读出误差都是高斯，所有时刻组成的联合分布已经被均值和协方差确定。任意长的记录也无从分辨一对中的两张。][Twenty pairs remain with two ports, eighteen with three. Within each pair the first 18 kernels and their recurrences agree. No later lag helps. With Gaussian inputs and readout errors, means and covariances fix every finite joint law. No record length can resolve a pair.]

#bi[三站还有一个压缩小题。只取 $(Gamma_6)_(00), (Gamma_6)_(01), (Gamma_7)_(02)$ 就能标出 702 类。在延迟 1 至 18 的 162 个单独条目中，任取两个都做不到。允许自行构造线性组合，问题会变。][With three ports just $(Gamma_6)_(00), (Gamma_6)_(01), (Gamma_7)_(02)$ label the 702 classes. No two individual entries among the 162 at lags 1 through 18 do so. Allowing arbitrary linear combinations would change the question.]
]
#fine[#src("lag_certificate") · #data("three_lags") · #data("two_ties") · #to(42)]

#titleblock(13,bath,"只交给它一条有噪声的记录","Give the observer one noisy record")
#body[
#bi[取甲图，$r=0.97$，高斯涨落，连续记录 40,960 帧。观察者不知道地图、转角和衰减。它把前 $N$ 帧内所有相差 $k$ 拍的两列相乘取平均，再求最小值。][Use map A, $r=0.97$ and Gaussian fluctuations for 40,960 consecutive frames. The observer knows none of the three unknowns. For the first $N$ frames it averages products separated by $k$ ticks, then minimises]
$ hat(Gamma)_k=1/(N-k) sum_(t=0)^(N-k-1) y_(t+k) y_t^top, $
$ L=sum_(k=1)^18 norm(hat(Gamma)_k-r^k C U^k C^top)_F^2. $

#tbl((1fr,1.38fr,1fr,1fr),
 [#bi("帧数","Frames")],[#bi("第一名","Top map")],[#bi("转角","Turn")],[$r$],
 [128],[`047318625`],[$14.00°$],[0.954],
 [256],[`012378645`],[$11.35°$],[0.980],
 [2,048],[`012378645`],[$11.53°$],[0.975],
 [32,768],[`012378645`],[$11.37°$],[0.969])

#bi[锁住最后一次拟合，再打开接下来的 8,192 帧。对拟合未用的延迟 19 至 36，162 个相关条目的均方根误差为 0.0156，第二名乙图为 0.0355。这里预报的是声音之间的关系。明天哪一秒有落石仍然不知道。][Freeze the final fit and open the next 8,192 frames. At unused lags 19 through 36 the root mean squared error over 162 covariance entries is 0.0156. Runner-up B gives 0.0355. We predict relations between sounds. We cannot predict the time of tomorrow’s rockfall.]

#bi[另抽 96 个地图编号，各拿一条记录。只计能辨认的类别，128、512、2,048 帧分别答对 38、84、96 次。每次解题都只看本次前缀。][On 96 additional map draws, one record each, the observer gets the correct class 38, 84 and 96 times at 128, 512 and 2,048 frames. Every trial sees only its own prefix.]
]
#fine[#bi[连续段落间可以有关联。损失没有按协方差加权，未作为似然。][Contiguous segments can correlate. The unweighted loss is not a likelihood.] #data("rain_test") · #to(44)]

#titleblock(14,bath,"把相关的帧当成独立样本会怎样","What if we count every frame as independent?")
#pic("rain",bi("图 5　甲图上，用同一个统计量听两种环境。红线停在约 0.326，蓝线一直下降。","Fig. 5   Same statistic on map A in two environments. The upper curve levels off near 0.326. The lower one keeps falling."))
#body[
#bi[指定甲乙二选一，并给出真实转角与衰减。每次配对取][Consider just A and B with the true turn and retention known. Average the products]
$ X_t=y_(0,t+12)(y_(2,t)-y_(1,t)). $

#bi[在 $r=0.97$ 下，甲乙的期望分别为 0.20437 和 0。用中点作阈值，实测平均 0.20377。32,768 帧下，甲的标准差为 0.01157。假装乘积相互独立会算出 0.00794。][At $r=0.97$ the expectations are 0.20437 and zero. Use their midpoint as threshold. The record gives 0.20377. At 32,768 frames the actual standard deviation on A is 0.01157. Pretending the products are independent gives 0.00794.]

#bi[把各个延迟的相关全部计入，等先验的平均误判率可以界在 1.27% 以下。这个上界只针对指定的一对、已知参数和这条规则。][Accounting for every lag bounds the mean error under equal priors by 1.27%. This upper bound applies only to this pair, these known parameters and this rule.]
]
#fine[#bi[图中 $r=1$ 仍有读出噪声。#to(9) 的无噪声最优判别是另一项计算。][Here even $r=1$ includes readout noise. The optimal noiseless decision in #to(9) is a separate calculation.] #to(43) · #data("contrast")]

#titleblock(15,skew,"两两独立，三个一起呢？","What can a third reading add?")
#bi[抛两枚公平硬币，把结果写成正负一。第三个数取前两个的积。任意两个都像独立的公平硬币，三个数相乘却永远是正一。若真抛第三枚硬币，三者乘积的平均值就成了零。][Toss two fair coins and write the outcomes as signs. Take their product as a third sign. Every pair looks like independent fair coins, but the product of all three is always positive. Toss a real third coin instead and the mean triple product vanishes.]

#bi[把这点搬回山谷。允许每个隐变量上偶尔出现一个大的正脉冲，平时只有小的负偏移。不同分量、不同时间独立，所有分量共用同一个未知的非零三阶矩 $kappa$。模拟里令][Back in the valley, allow a rare large positive kick against a small negative offset. Components and times are independent. Their unknown nonzero third moment $kappa$ is common. In simulations we use]
$ xi=(B-p)/sqrt(p(1-p)), quad B tilde "Bernoulli"(p). $

#bi[这个变量均值为零，方差仍为一。上一节的两点相关完全不变。读出噪声仍为独立零均值高斯。把平稳状态向过去展开，每个读数都是过去所有脉冲的叠加。][This variable has zero mean and unit variance. Every second moment from before is unchanged. Readout errors remain independent centred Gaussians. Expand the stationary state backwards. Each reading superposes every past kick.]
$ z_t=sqrt(1-r^2) sum_(j=0)^infinity r^j U^j xi_(t-j). $

#result[#bi[把三列这样的和相乘取平均，凡有一个脉冲只出现一次，该项就消失。留下的是同一脉冲沿三条路径抵达三次观测的贡献。][Multiply three such sums and average. Any kick occurring only once kills its term. What survives is one kick reaching three observations along three paths.]]
#fine[#bi[利用非高斯输入的高阶统计辨认线性过程，有成熟的先例。][Higher-order identification of linear processes under non-Gaussian input has a long history.]#cite(4)]

#titleblock(16,skew,"两只听筒，一道短算式","Two ports and a short formula")
#body[
#bi[只留地点 0 和 3 的读数，分别叫 $X_t$ 和 $Y_t$。以下是从多种短延迟乘积中搜索、再独立验算的一种选择。分子只有一处相减。][Keep just the readings at sites 0 and 3, named $X_t$ and $Y_t$. We searched short-lag products and then independently checked the following choice. The numerator contains one subtraction.]
#tag[
$ Q=(EE[X_t^2 Y_(t+1)]-EE[X_t X_(t+3) Y_(t+3)])/EE[X_t^3]. $
]

#bi[记 $h_(a,j)$ 为 $C U^j$ 第 $a$ 行。对三个向量定义 $[u,v,w]=sum_i u_i v_i w_i$。共同因子 $kappa(1-r^2)^(3/2)$ 约掉后，每个三点平均由同一条公式给出。][Let $h_(a,j)$ be row $a$ of $C U^j$. Define $[u,v,w]=sum_i u_i v_i w_i$. After cancelling the common factor $kappa(1-r^2)^(3/2)$, each third moment is represented by]
#eqsize[
$ T_(a b c)(l,m)=sum_(j=0)^infinity r^(3j+l+m)
 [h_(a,j),h_(b,j+l),h_(c,j+m)]. $]
$ Q=(T_(0 0 1)(0,1)-T_(0 0 1)(3,3))/(T_(0 0 0)(0,0)). $

#bi[不用知道大脉冲有多罕见，也不用知道偏斜的正负号。代价是所有隐通道都得有相同的非零三阶矩，且要知道传感器的相对增益和符号。][No need to know the rarity of large kicks or even the sign of the skew. We do require the same nonzero third moment in every hidden channel, and known relative sensor gains and signs.]

#bi[在高斯例子里分子分母都是零。不能把那种环境里的样本比值拿来认图。][With Gaussian driving both numerator and denominator vanish. The sample ratio has no such interpretation in that environment.]
]
#fine[#bi[这三个期望允许重复时空位置。它们是总体的三阶矩，不能拿三个样本顶替。][The three factors may repeat a location and time. These are population moments. Three samples will not do.] #src("two_ports")]

#titleblock(17,skew,"把无限求和关进小区间","Enclosing an infinite sum")
#pic("atlas",bi("图 6　用两站三点比值给所有配对排序。下图只放大最近的一对。这个比值是从候选式里找出的见证，未优化有限样本精度。","Fig. 6   All matchings ordered by the two-port ratio. Zoom on the closest two. We selected the formula for separation, without optimising sampling precision."))
#body[
#bi[取 $r=97/100$ 和 $(cos theta,sin theta)=(99,20)/101$。每行 $h$ 都是单位向量，故 $abs([u,v,w])<=norm(u) norm(v) norm(w)=1$。保留 $j=0,…,239$ 后，任一项尾和的绝对值不超过][Set $r=97/100$ and $(cos theta,sin theta)=(99,20)/101$. All rows $h$ are unit vectors, so $abs([u,v,w])<=norm(u) norm(v) norm(w)=1$. After $j=0,…,239$ the absolute tail of each series is bounded by]
$ r^(720+l+m)/(1-r^3). $

#bi[前三个有限和全用有理数算。给分母减去上界，它仍为正。分子、分母各取上下限，四个商包住真值。把区间排序，检验每对相邻区间的缝隙，最小仍大于 $3.5 times 10^(-6)$。][Compute the three finite sums in rational arithmetic. Even the lower bound for the scaled denominator is positive. Four endpoint quotients enclose the result. Sort and compare consecutive intervals. Their smallest gap exceeds $3.5 times 10^(-6)$.]
]
#fine[#bi[公开的十进制端点向外取整。证明直接比较有理数。][Published endpoints round outwards. The proof compares rationals.] #data("two_ports")]

#titleblock(18,skew,"一个不够，两个何时够","Why one fails and when two suffice")
#body[
#bi[让单个测站在 $a in {0,3,6}$。把每条环沿它反射，令 $s(x)=2a-x$，并交换正反方向。配对改成 $s rho s$，转角不变。反射使前进变成后退，换向刚好抵消。测站固定，四个分量的总和也固定。][Place one port at $a in {0,3,6}$. Reflect each loop about it via $s(x)=2a-x$ and exchange travel directions. The matching becomes $s rho s$ at the same turn. Exchanging directions compensates the reversal of translation. The port and its four-term sum are fixed.]

#bi[独立同分布的扰动经置换仍然同分布。所以哪怕能看见全部高阶统计，一个站也不能区分所有带标号的地图。只问无标号图时，这个下界不适用。][The permutation preserves identically distributed independent innovations. Even all higher moments at one port cannot resolve every labelled map. This lower bound need not apply to an unlabelled graph.]
]
#tag[#bi[*两站结论。* 在上述参数点，给地点 0 的 36 个精确正延迟自相关，以及地点 0、3 的三个三阶矩，就能在模型族内共同确定 $theta,r,rho$。先由 #to(11) 认出两个连续参数，再用 #to(17) 认图。][*Two-port result.* At the parameter point above, 36 exact positive-lag autocovariances at site 0 and three third moments from sites 0 and 3 identify $theta,r,rho$ within the family. Use #to(11) for the continuous parameters and #to(17) for the map.]]
#body[
#bi[这还说明了“一般情形”。令 $u=tan(theta/2)$。三重乘积的无穷和可以写成 $(I-r^3 U^(⊗3))^(-1)$ 的收缩，对 $u,r$ 为有理函数。上页证明了每个分母、每对交叉相乘的差都不恒为零。故除有限条代数零集的并以外，这个识别方法仍成立。靠近零集，稳定性没有保证。][There is a generic extension. Put $u=tan(theta/2)$. Each infinite contraction uses $(I-r^3 U^(⊗3))^(-1)$, rational in $u,r$. The certificate proves that no scaled denominator or cross-multiplied pair difference vanishes identically. Thus the method works off a finite union of algebraic zero sets. Conditioning near them is uncontrolled.]
]

#titleblock(19,skew,"十三张，还是七百一十九张","Thirteen maps or seven hundred and nineteen?")
#body[
#bi[给每张地图生成一条全新的连续记录，共 720 次。大正脉冲的概率 $p=0.01$，读出噪声标准差 0.08。每次只用两个站。两种算法拿到相同的读数。][Generate one fresh continuous record on each of 720 maps. Large positive kicks have probability $p=0.01$ and readout noise has standard deviation 0.08. Both methods see the same two ports.]

#bi[*短公式* 额外得到真转角、真衰减下的精确比值表。把三个期望换成时间平均，在表中选最近的值。][*The short formula* even gets the catalogue at the true turn and retention. Replace each expectation by its time average and look up the nearest value.]

#bi[*联合拟合* 先用延迟 1 到 18 的两点矩阵找地图、转角和衰减。出现协方差相同的候选，再比较多组三点平均，偏斜强度随候选重新拟合。][*The joint fit* uses two-point matrices at lags 1 through 18 to estimate map, turn and retention. If candidate covariances coincide, it fits many third moments, allowing a separate unknown skew for each candidate.]
]
#tbl((1.1fr,1fr,1.45fr,1fr),
 [#bi("帧数","Frames")],[#bi("比值","Ratio")],[#bi("两点类别答对","Correct class")],[#bi("最终答对","Final")],
 [4,096],[2],[697],[686],
 [65,536],[13],[719],[719])
#body[
#bi[长记录中，比值绝对误差的中位数为 0.0143，而相邻理论比值间距中位数只有 0.000346。联合拟合的转角绝对误差中位数为 $0.0286°$，振幅保留率的绝对误差中位数为 0.000794。][For long records the median absolute ratio error is 0.0143, against a median catalogue spacing of 0.000346. The joint fit gives median absolute errors of $0.0286°$ in turn and 0.000794 in retention.]
]
#result[#bi[“知道精确平均值就够”与“用一段记录估得准”相隔很远。这里每张图只抽了一次初态和后续扰动，719/720 是战绩，不能当成可靠性保证。][Exact population sufficiency is a poor guide to sampling precision. One draw per map makes 719/720 a test score, with no guarantee on another record.]]
#fine[#src("challenge") · #data("two_trials") · #to(44)]

#titleblock(20,skew,"把唯一的错题留下来","Keep the one wrong answer")
#pic("mistake",bi("图 7　真图 012348657 与错图 012374658。横轴等距列出不同前缀。增加延迟的范围也没修好第 65,536 帧的判断。","Fig. 7   Truth 012348657 versus rival 012374658. Equally spaced checkpoints. Adding more lags did not fix the 65,536-frame decision."))
#body[
#bi[这次能怪搜索太粗吗？让全部 720 张地图都做连续优化。真图损失 0.002313，另一张 0.002029。真图在初筛和复拟合时都排第二，两者都无需用三点统计打破平局。][Did screening discard the truth? Refine all 720 maps continuously. The true loss is 0.002313, the rival’s 0.002029. Truth places second both before and after refinement. There is no covariance tie to trigger the third-moment step.]

#bi[把这两套拟合锁住。接下来 65,536 帧，新段的前 18 个延迟给真图损失 0.001681，错图 0.002283。若从开头重新累计，98,304 帧时名次就已经换回来了。][Freeze both fits. On the next 65,536 frames the original 18 lags score 0.001681 for truth and 0.002283 for the rival. Accumulating from the beginning instead, the ranking has already reversed by 98,304 frames.]

#bi[这是看见错误之后的诊断。原成绩保持不变。][This diagnosis was designed after seeing the failure. The original score stands.]
]
#fine[#data("mistake") · #data("mistake_test") · #src("failure")]

#titleblock(21,skew,"把装置的参数也打乱","What if the parameters change?")
#body[
#bi[前面的 720 张图都用同一转角和保留率。算法不知道它们，可那两个数会不会恰好很好认？看完原成绩后，我们另做一轮。算法保持原样，每张图换一条记录。][All 720 maps used a common turn and retention. We hid them from the observer, but perhaps they were unusually easy to learn. After seeing the first score we kept the algorithm fixed and generated a new record per map.]

#bi[打乱地图分到九格，每格 80 张。格内两参数独立均匀抽取，保持 $p=0.01$ 和 $sigma=0.08$。表中每格为 65,536 帧时认对的张数。][Shuffle maps into nine cells of 80. Draw both parameters independently and uniformly within each cell, keeping $p=0.01$ and $sigma=0.08$. The table counts correct maps at 65,536 frames.]
]
#tbl((1.08fr,1fr,1fr,1fr),
 [$theta$ #bi("与","and") $r$],[0.81–0.87],[0.87–0.93],[0.93–0.99],
 [1°–7°],[48],[62],[51],
 [7°–13°],[78],[77],[79],
 [13°–19°],[79],[80],[80])
#body[
#bi[4,096 帧时认对 468 张，长记录认对 634 张。转角和保留率的绝对误差中位数为 $0.0726°$ 和 0.00111。86 次误判中，79 次在第一行。每格分到的地图不同，不能把列间差值都归给衰减。][The score rises from 468 at 4,096 frames to 634 at full length. Median absolute errors are $0.0726°$ and 0.00111. The first row holds 79 of 86 mistakes. Map sets differ across cells, so retention alone need not explain column differences.]

#bi[转角为零时两环互不换波，测站又刚好对齐，所有图的相关都一样。对正交矩阵的幂逐项作差，结合 #to(7)，任意两图在同一 $theta,r$ 下满足][At zero turn the two loops decouple and the aligned ports give the same covariances on all maps. Telescoping powers of orthogonal steps as in #to(7) gives, at common $theta,r$,]
$ norm(Gamma_k^rho-Gamma_k^(rho'))_"op" <= 4 k r^k sin(theta/2). $
]
#fine[#bi[差别随弱混合而缩小。上界不预报误判率。][The bound explains vanishing contrast, without predicting error rates.] #src("vary") · #data("vary_score")]

#titleblock(22,skew,"把早先的几何接回来","Recovering the geometry of the readings")
#body[
#bi[回到 #notes。把一列长度 $m$ 的读数除以 $sqrt(m)$，当作欧氏空间里的一个点。两点的距离平方就是这两列逐项差的均方。OpenAI 的欧氏张量几何定理 1.1 允许这样放置指标，让连接两点的一条二元共享线的价格 $H$ 等于该距离。][Return to the #notes. Divide a column of $m$ observations by $sqrt(m)$ and use it as a point in Euclidean space. Squared distance is the mean squared difference. Theorem 1.1 in OpenAI’s tensor geometry manuscript permits such index placements, pricing a binary wire by the distance $H$ between them.]#cite(6)

#bi[若只有原始列和原点的距离，极化恒等式还原的是两点乘积平均。记 $H(u,v)$ 为上述两点价格。][With only the original columns and the origin, polarisation recovers pair products. Write $H(u,v)$ for this two-point price.]
$ overline(u v)=(H(u,0)^2+H(v,0)^2-H(u,v)^2)/2. $

#bi[现在保留逐行对齐的原始记录，添入由它们相乘得到的列。在 #to(19) 的公开样例中取 $u=X_t^2$ 和 $v=Y_(t+1)$，三个距离约为 1.99176、1.01168、2.23168。用未舍入的数还原出 0.00510348。][Now retain row alignment and add columns formed by multiplication. In the public example from #to(19) take $u=X_t^2$ and $v=Y_(t+1)$. The three distances are about 1.99176, 1.01168 and 2.23168. The unrounded distances recover 0.00510348.]

#bi[对 $(X_t,X_(t+3)Y_(t+3))$ 与 $(X_t^2,X_t)$ 再做两次，得到 $-0.01836559$ 和 0.37774458。于是样本比值为 0.06212947。][Repeat with $(X_t,X_(t+3)Y_(t+3))$ and $(X_t^2,X_t)$ to obtain $-0.01836559$ and 0.37774458. The sample ratio is 0.06212947.]
]
#result[#bi[新信息来自还没有丢掉的逐行配对。若只保存原来那张两点距离表，高斯下打平的两张图不会因换个距离名字就分开。][The crucial resource is row alignment. If only the original distance table survives, renaming that distance cannot split a Gaussian tie.]]
#fine[#bi[有限样本即可计算。在总体的平方可积空间中使用平方列，另需有限四阶矩。][Squared columns in a population Hilbert space additionally need fourth moments.] #data("lift")]

#titleblock(23,skew,"让十六条边听起来像十三条","When thirteen edges sound like sixteen")
#body[
#bi[回到 #to(8) 的甲和乙。原先，持续而独立的落石让这两个山谷可以分辨。现在仍每拍下新石头，各处落石的强弱分布也一样，只改同一拍里哪些石头会一起落。][Return to A and B in #to(8). Continuing independent falls let us distinguish the two valleys. Keep fresh falls at every tick, with the same strength distribution at each channel. Change only which rocks tend to fall together.]

#bi[被动地震成像也遇到过波源变化与地下结构变化互相补偿的问题。下面算的是这两张图的精确例子。][Ambient-noise seismology also encounters trade-offs between sources and Earth structure. Here we construct an exact example for our two maps.]#cite(7)

#bi[甲用独立标准高斯。乙用同样逐拍独立的高斯向量，各分量均值零、方差一，但同拍协方差为][A uses independent standard Gaussians. B uses independent Gaussian vectors across ticks, again with zero means and unit variances, but with same-tick covariance]
$ M=I+lambda H_*, quad lambda=sin theta cos theta. $

#bi[用 $H_*$ 表示一张固定符号表，以区别于前页的距离。36 个通道，每个只与另外三个相关，相关系数为正负 $lambda$。在本文转角下，绝对值约 0.1941。][Here $H_*$ is a fixed sign matrix, separate from the distance on the previous page. Each of the 36 channels correlates with just three others, at $plus.minus lambda$. At our turn the magnitude is about 0.1941.]

#bi[这张表使 $M$ 在乙的一步演化下不变，因而也是乙的平稳状态协方差。#to(47) 逐项证明了对所有转角、所有非负延迟都有][This particular $M$ is invariant under B’s step and hence is its stationary state covariance. For every allowed turn and every nonnegative lag, #to(47) verifies]
$ C U_B^k M C^top = C U_A^k C^top. $
]
#tag[#bi[两边乘同一 $r^k$，加同样的读出噪声。所有时刻的联合高斯分布完全相同。给三只听筒无限长的记录也分不开甲乙。][Multiply by the same $r^k$ and add identical readout noise laws. All finite-dimensional Gaussian distributions agree. Even unlimited listening at three ports cannot distinguish A from B.]]
#fine[#bi[转角趋零，所需的相关也趋零。固定转角下的条件性最小值见][The required correlations vanish with the turn. For a conditional minimum at fixed turn see] #to(47) · #data("couplings")]

#titleblock(24,skew,"要把波源量得多准？","How well must we know the source?")
#body[
#bi[设有人做了另一种观测，没看见每一块落石，却能保证任意两个不同通道，同一时刻的相关系数绝对值都在某个上限以内。这个上限得有多小，才能拆穿上一页的伪装？][Suppose an independent measurement cannot see every falling rock but can cap the absolute correlation of any two distinct input channels at a common tick. How tight must this cap be to rule out the mimic on the previous page?]

#bi[甲仍用独立标准高斯。转角仍为 $2 arctan(0.1)$，保留率 0.97，读出误差相同。乙每拍取新的独立高斯向量，单位方差，其余空间协方差随意。只要求三站平稳观测同分布。][Keep A’s independent standard Gaussians. Fix $theta=2 arctan(0.1)$, retention 0.97 and the same readout errors. B draws fresh independent Gaussian vectors across ticks, with unit variances and arbitrary spatial covariance. Require the same stationary law at the three ports.]

#bi[为每个可行的乙图输入写下最大绝对相关，再取这些数中最小的一个。允许输入协方差经过传播后改变，这个最小值还能往下降。][For each admissible B source record its largest absolute correlation, then minimise that number. Allowing the input covariance to change under propagation lowers the minimum.]
]
#tag[
$ t_* = min_M max_(i!=j) abs(M_(i j)) approx 0.179621806028. $
#bi[上限 0.18 仍容得下一个完美替身。上限 0.17 就能排除乙图的所有这类替身。][A cap of 0.18 still allows a perfect mimic. A cap of 0.17 rules out every such mimic on B.]]
#body[
#bi[一个方向要造出合法的波源。另一个方向要证明每个替身至少都需要这么大的关联。两边各算出一个分数，恰好相等。][One direction calls for a feasible source. The other needs a lower bound for every mimic. The two calculations give exactly the same fraction.]
]
#fine[#bi[这里只讨论一个指定对手。有限数据还要另算，见下一页。][This concerns one specified rival. Next we turn to finite data.] #to(48) · #src("minimax")]

#titleblock(25,skew,"知道它们不同，还要听多久？","How long must we listen?")
#pic("watch",bi("图 8　同拍相关上限为 0.17。甲乙各一段合成观测，颜色表示真实来源。虚线上方选甲，下方选乙。","Fig. 8   Correlation cap 0.17. One simulated path per source. Colour identifies the true source. Above the dashed line choose A, below choose B."),wide:95%)
#body[
#bi[要求甲被错判的概率和每一种允许的乙被错判的概率都不超过 5%。观测总长预先固定。用三个站的延迟乘积加权，得到图中曲线。][Fix the record length in advance. Require at most 5% error on A and on every allowed B. The curves use weighted lag products from three ports.]
]
#tbl((1fr,1.25fr,1.37fr),
 [#bi("相关上限","Cap")],[#bi("至少要多少帧","Necessary ticks")],[#bi("多少帧保证够","Sufficient ticks")],
 [0],[19],[12,706],[0.10],[73],[152,323],[0.17],[3,965],[16,145,095])
#body[
#bi[左界对任何判别法都成立。右界给一个保守的具体办法。中间的空白还很大。相关上限 $c$ 从下方接近 $t_*$ 时，两界都按 $(t_*-c)^(-2)$ 的量级增长。][The lower bound applies to any decision rule. The upper bound is constructive and conservative. A large gap remains. As the cap $c$ approaches $t_*$ from below, both bounds grow on the scale $(t_*-c)^(-2)$.]

#bi[图中乙用恰好达到 0.17 的一种波源。两段到 262,144 帧时都判对了。两次成功测不出误判率。][This B source attains the 0.17 cap. Both decisions are correct at 262,144 ticks. Two successes cannot measure an error rate.]
]
#fine[#to(49) · #to(50) · #data("length") · #data("watch") · #src("finite")]

#titleblock(26,skew,"两两不相关，就安全了吗？","What if every pair is uncorrelated?")
#small[
#bi[把同一拍的协方差重新锁成 $I$。每拍独立抽一个 36 维标准高斯 $g$，再独立抽一个均值零、方差一、有偏斜的标量 $s$。取单位向量 $e=(1,…,1)^top/6$。][Restore identity covariance. Each tick draw a fresh standard Gaussian 36-vector $g$ and an independent skew scalar $s$ of mean zero and variance one. Set $e=(1,…,1)^top/6$ and take]
$ xi=(I-e e^top) g+e s. $

#bi[每个分量都和 $(sqrt(35) Z+s)/6$ 同分布，$Z$ 为独立标准高斯。独立复制这个边缘分布也能得到完全相同的单通道统计。但在上式中，任意三个分量的乘积平均都是 $EE[s^3]/216$，哪怕三个下标全不同。][Every component has the law of $(sqrt(35) Z+s)/6$ for independent standard normal $Z$. Independent copies would have the same one-channel statistics. Here every triple product has mean $EE[s^3]/216$, even at three distinct indices.]

#bi[偏斜全在空间均匀的方向。任一站看见 $C U^j e$ 的对应分量都是 $cos(j theta)/3$。高斯部分的三阶矩为零。于是 #to(16) 的比值对所有地图都相同。令][All skew lives in one uniform direction. Every entry of $C U^j e$ is $cos(j theta)/3$. The Gaussian part has zero third moments. Thus #to(16) gives the same ratio for every map. Define]
#eqsize[$ L_(l m)=sum_(j=0)^infinity r^(3j+l+m) cos(j theta) cos((j+l)theta) cos((j+m)theta). $]
$ Q=(L_(0 1)-L_(3 3))/(L_(0 0)) approx 0.74459924. $

#bi[用原来的转角和衰减，独立输入表中最大值还不到 0.304。若总体值真落在表外，应先质疑波源模型。][At the original turn and retention the independent catalogue ends below 0.304. A population value outside it is evidence against the source model.]
]
#result[#bi[两点打平的 20 对在两站仍同分布。扣掉共同均匀模的协方差，剩余高斯部分仍打平。再加回同分布且独立的均匀模，整个过程依旧打平。][All 20 two-port ties persist in law. Subtracting the common uniform covariance leaves equal Gaussian laws within a pair. Restore the independent uniform component and the whole processes still agree.]]
#fine[#src("dependence") · #data("common_mode")]

#titleblock(27,skew,"若波源还记得过去","When a source has memory")
#bi[到这里为止，我们只改了同一拍里各处的关系。现在再放开时间上的约束，允许波源有记忆。哪怕交出每一拍的完整状态，传播规律也可能定不下来。][So far we varied spatial dependence within a tick. Now allow the source to have memory. Even a complete state movie can fail to identify the propagation law.]

#bi[任取另一张图、另一种转角和衰减，写成 $A'=r' U'$。对于同一条实际轨迹定义新的驱动][Pick another map, turn and retention, with step $A'=r' U'$. For the original trajectory define a new drive]
$ eta_t=z_t-A' z_(t-1). $
#bi[那么 $z_t=A' z_(t-1)+eta_t$ 逐帧成立。这也可以预先写成一个平稳随机源。记 $A=r U$，$L$ 把序列后移一拍，就有][Then $z_t=A' z_(t-1)+eta_t$ holds at every frame. We can even prescribe a stationary source in advance. Let $A=r U$ and let $L$ be the lag operator. Then]
$ eta=(I-A' L)(I-A L)^(-1) sqrt(1-r^2) xi. $

#bi[因为 $r<1$，逆矩阵对应一个收敛的因果滤波器。新源通常带时间记忆和空间关联，会同过去的状态相关。允许这样任意选择源，两台装置能产生完全相同的观测过程。][Since $r<1$, the inverse defines a convergent causal filter. The new source generally has temporal and spatial correlations, including correlations with past states. If such sources are unrestricted, the two devices generate exactly the same observed process.]

#tag[#bi[我们从自然涨落中认出一个世界，需要一份关于涨落怎样产生的、能被独立检查的约束。到这里，玩具模型才真正碰到天文学。][To identify a world from natural fluctuations, we need independently testable restrictions on how those fluctuations arise. This is where the little model meets astronomy.]]

#titleblock(28,cosmos,"望远镜没有下一帧","The telescope has no next frame")
#bi[一张红移巡天给出星系在天上的方向和光谱红移。远处的光出发得早，近处的光出发得晚。两个红移箱并没有拍到同一团星系先后长了两次。上文的时间序列不能原样搬过来。][A redshift survey records sky directions and spectroscopic redshifts. Distant light left earlier than nearby light. Two redshift bins do not photograph the same growing structure twice. A time-series analysis cannot simply be transplanted here.]

#bi[改问一个可以从许多星系对提取的问题。假如把一团统计上没有偏爱方向的起伏画成长椭圆，是因为径向和横向的尺子比例不对，还是星系正沿视线朝某些地方聚集？][Consider instead many galaxy pairs. If apparently elongated features emerge from fluctuations with no preferred direction, are our radial and transverse rulers out of proportion, or are galaxies moving coherently along our lines of sight?]

#body[
#bi[小角、窄红移近似下，对应的共动间距是][Locally, the comoving separations in the absence of peculiar velocities obey]
$ s_(⊥) approx D_M Delta phi, quad s_(∥) approx (c Delta z)/(H(z)). $
#bi[几何量取 $F_"AP"=D_M H/c$。它比较横向和径向的尺，整体长度单位消掉。速度项用线性增长因子 $D(a_"cos")$ 定义 $f=(d ln D)/(d ln a_"cos")$。把物质涨落的幅度也乘上去，拟合的是 $F=f sigma_8$。][Use $F_"AP"=D_M H/c$ to compare transverse and radial rulers without an absolute length unit. Define $f=(d ln D)/(d ln a_"cos")$ through the linear growth factor at cosmic scale factor $a_"cos"$. Including the fluctuation amplitude gives the fitted combination $F=f sigma_8$.]#cite(8)#cite(9)#cite(10)
]
#result[#bi[这两个量只描述空间换算与增长的一小部分。我们没有让它们服从同一条预设的红移演化曲线，也没有从两个点反推出完整的引力方程。][These quantities describe limited aspects of geometry and growth. We fit them independently in each slice. Two points cannot determine a full gravitational field equation.]]

#titleblock(29,cosmos,"一条看起来像速度的尺子","A ruler that looks like motion")
#pic("angular",bi("图 9　纵轴为相对横向的功率。左图两条曲线处处重合。换一个斜率，同样的参数就不再能互相模仿。","Fig. 9   Power relative to the transverse direction. The curves agree everywhere on the left. A different slope separates the same parameters."))
#body[
#bi[先假想真实空间的功率谱在所用频段是 $P(k) ∝ k^n$。令 $mu$ 是波矢和视线夹角的余弦，$g=F_"AP"/F_"AP"^"fid"$，$beta=f/b$，其中 $b$ 是常量星系偏置。暂时忽略噪声和小尺度速度弥散。由下一节的坐标换算与线性速度项可得][Take real-space power $P(k) ∝ k^n$ across the band in question. Let $mu$ be the cosine to the line of sight, $g=F_"AP"/F_"AP"^"fid"$, and $beta=f/b$ for constant galaxy bias $b$. Ignore noise and small-scale velocity dispersion. The remapping and linear velocity factor give]#cite(8)#cite(9)
#eqsize[
$ (P(k,mu))/(P(k,0))=
  [1+(g^2-1)mu^2]^(n/2-2) [1+((1+beta)g^2-1)mu^2]^2. $]

#bi[若 $n=4$，只剩 $(1+beta)g^2$ 有效。取 $(g,beta)=(1,0.44)$ 或 $(1.2,0)$，所有角度的相对功率都一样。自由幅度还能配平总量。这里的四次幂是一个特意挑的反例。][At $n=4$ only $(1+beta)g^2$ matters. Either $(g,beta)=(1,0.44)$ or $(1.2,0)$ gives identical relative power at all angles. A free amplitude absorbs the overall scale. The fourth power is a deliberate counterexample.]
]
#fine[#bi[几何与速度的混淆早已有系统研究，见 Ballinger 等的附录 A，式 A8、A9。][See the established geometry–velocity degeneracy in Ballinger et al., Appendix A, equations A8 and A9.]#cite(9)]

#titleblock(30,cosmos,"给它两段不同斜率","Two slopes break the tie")
#body[
#bi[设距离膨胀系数为 $alpha_(⊥)$ 和 $alpha_(∥)$，等于真值与参考距离尺度之比。若两轴都按同一标准尺归一，公共因子会相消。定义 $a$ 为体积尺度的立方根。][Let $alpha_(⊥)$ and $alpha_(∥)$ be the true to fiducial distance dilations. Any common ruler normalisation cancels from the ratio. Define $a$ by the volume dilation.]
$ g=alpha_(⊥)/alpha_(∥), quad a=(alpha_(⊥)^2 alpha_(∥))^(1/3). $
#bi[波数与距离成反比。把横向和径向分别相除，平方相加就得到][Divide wavevector components by their respective dilations and add their squares. Then]
$ q=1+(g^2-1)mu^2, quad k'=(k sqrt(q))/(a g^(1/3)), quad m=mu'^2=(g^2 mu^2)/q. $

#bi[对第 $i$ 个理想幂律段，沿视线与横向的功率比为 $R_i=g^(n_i)(1+beta)^2$。若两个频段的斜率已知且不同，$g>0,beta>=0$，联立可解][In an ideal power-law band $i$ the radial to transverse power ratio is $R_i=g^(n_i)(1+beta)^2$. With two different known slopes and $g>0,beta>=0$, solve]
$ g=(R_1/R_2)^(1/(n_1-n_2)), quad beta=sqrt(R_1/g^(n_1))-1. $

#bi[例如 $n_1=-1,n_2=-2$，$R_1=1.65682,R_2=1.50620$，得 $g approx 1.10,beta approx 0.35$。若各段的横向功率再各量一个波数，斜率也可用对数差求出。][For $n_1=-1,n_2=-2$ and $R_1=1.65682,R_2=1.50620$ we get $g approx 1.10,beta approx 0.35$. One additional transverse power per band determines its slope by log differences.]
]
#result[#bi[条件是换算前后都落在对应的幂律段内，而且两段的 $beta$ 相同。斜率越接近，对数误差被 $1/abs(n_1-n_2)$ 放大得越厉害。][Both remapped modes must stay in their power-law bands, with the same $beta$. The log-error amplification grows as $1/abs(n_1-n_2)$.]]
#fine[#bi[这是期望功率的算例。下面换用巡天实际发布的多极矩。][These are ideal expectation values. We now use published survey multipoles.] #src("quick")]

#titleblock(31,cosmos,"手里究竟有什么数据","What the galaxy survey delivers")
#bi[实际巡天用角向的勒让德多项式分解功率。零阶是平均强度，二阶首先反映沿视线与横向的差别，四阶再问角分布有没有更细的弯曲。我们用 BOSS DR12 重建前的三个偶多极矩。][A survey expands power in Legendre polynomials of the viewing angle. The monopole gives the average. The quadrupole captures a radial versus transverse contrast. The hexadecapole probes finer angular structure. We use the three pre-reconstruction even multipoles from BOSS DR12.]#cite(12)#cite(13)#cite(15)

#tbl((1.42fr,1fr,1fr,1fr),
 [#bi("红移区间","Redshift")],[$z_"eff"$],[#bi("北天区","North")],[#bi("南天区","South")],
 [0.20–0.50],[0.38],[429,182],[174,820],
 [0.50–0.75],[0.61],[435,742],[158,262])
#body[
#bi[表中为星系数，取自数据论文表 1。正文拟合的是压缩后的统计量。按模式数把十个宽 0.001 的波数格合成一格。取 $0.02 <= k < 0.12$，单位 $h\/"Mpc"$。每片天空十格，乘三个多极矩和两个天区，每个有效红移共 60 项。][Counts are from Table 1 of the data paper. We fit compressed statistics. Ten bins of width 0.001 are averaged with mode-count weights. Use $0.02 <= k < 0.12$ in $h\/"Mpc"$. Ten bins, three multipoles and two caps give 60 entries per effective redshift.]#cite(15)

#bi[天空有遮挡，也有边界。理论先在每阶的 400 个细格上计算，再乘宽角矩阵 $M$ 和窗口矩阵 $W$，最后选出对应行。协方差取自 2,048 份模拟目录。南北各用一个协方差块，两个红移段分别拟合。][The sky has a mask and edges. Compute theory at 400 fine bins per multipole, apply wide-angle matrix $M$ and window $W$, then select rows. Covariances come from 2,048 mocks. We use a block per cap and fit the redshift slices separately.]#cite(14)#cite(15)#cite(16)
]
#fine[#link("https://fbeutler.github.io/hub/deconv_paper.html",text(fill:sea,bi("原始数据页","Release page"))) · #src("survey_input") · #input("multipoles") · #dossier]

#titleblock(32,cosmos,"第一次，给它一条参考谱","First, supply a reference spectrum")
#body[
#bi[把 $z=0$ 的线性物质功率除以 $sigma_8(0)^2$，得到单位归一化的 $P_*$。这里 $sigma_8$ 是半径 $8 h^(-1)$ Mpc 球内线性密度对比度的均方根。用 CAMB 预先算出谱形。这一步已经输入早期宇宙物理。][Divide the linear matter spectrum at $z=0$ by $sigma_8(0)^2$ to obtain $P_*$ at unit normalisation. Here $sigma_8$ is the rms linear density contrast smoothed in spheres of radius $8 h^(-1)$ Mpc. Computing the shape with CAMB imports early-universe physics.]#cite(18)

#bi[南北天区 $i$ 各有自己的偏置幅度 $B_i=b_i sigma_8$ 和剩余常数噪声 $1000 N_i$。共享的四个参数是 $a,g,F$ 和速度弥散的有效系数 $d$。用 #to(30) 的 $k',m$ 写出][Each cap $i$ gets a bias amplitude $B_i=b_i sigma_8$ and residual constant noise $1000 N_i$. Both caps share $a,g,F$ and effective damping coefficient $d$. With the remapped $k',m$ from #to(30), use]
$ P_i(k,mu)=( (B_i+F m)^2 P_*(k') exp(-100d k'^2 m) )/(a^3)+1000N_i. $
$ P_(i,l)(k)=(2l+1) integral_0^1 P_i(k,mu) cal(L)_l(mu) dif mu. $

#bi[取 $l=0,2,4$，用 20 点高斯求积。每个天区预测为 $W M P$ 的所选行，按模拟协方差逆加权，乘有限模拟修正 $(2048-30-2)/2047$。每段用 60 个数拟合 8 个参数。][Use $l=0,2,4$ and 20-point Gaussian quadrature. Weight residuals from the selected rows of $W M P$ by the inverse mock covariance, scaled by $(2048-30-2)/2047$ for finite mocks. Each fit has 60 entries and eight parameters.]#cite(17)
]
#result[#bi[线性相干速度、常数偏置和一个阻尼项是本文的简化。非线性、随尺度变化的偏置和窗口外的高阶角项都可能改变结果。][Linear coherent velocities, constant bias and one damping term are approximations. Nonlinearities, scale-dependent bias and omitted higher angular moments can all change the answer.]]
#fine[#src("sky") · #src("spectrum") · #to(45)]

#titleblock(33,cosmos,"先看看拟合碰到的每个点","Look at every point in the fit")
#pic("sky",bi("图 10　BOSS DR12 两个红移段，各 60 项。横向微移让两天区的点不互相遮挡。各行纵轴不同，拟合使用完整的天区内协方差。","Fig. 10   Sixty entries per BOSS DR12 slice. Cap markers are offset slightly. Rows have different scales. The fits use full within-cap covariances."))
#body[
#bi[最上面一排很容易让人放心。可一旦目光往下移，第四阶就有不少点落在零以下。多极矩是带正负权重的角向积分，负值并不意味着功率本身为负。][The top row looks reassuring. Then the fourth multipole drops below zero in several bins. These moments use signed angular weights. A negative multipole need not imply negative power.]

#bi[想知道几何和运动的分离靠不靠谱，要看下面两排究竟能限制上面那条曲线多少。][To judge the separation of geometry from motion we need to know how strongly the lower rows constrain the first.]
]
#fine[#data("survey_pred") · #data("survey_cov") · #cite(15)#cite(16)]

#titleblock(34,cosmos,"两把尺子，一起读","Reading geometry and growth together")
#pic("fit",bi("图 11　两轴都无量纲。椭圆取局部二次近似下的 Δχ² 等于 2.30 和 5.99。每个点来自一次人工加噪重拟合。","Fig. 11   Both axes are dimensionless. Local quadratic contours at Δχ² of 2.30 and 5.99. Each small point is a Gaussian refit."))
#tbl((.63fr,1.6fr,1.6fr,1fr),
 [$z$],[$F_"AP"$],[$f sigma_8$],[$chi^2$ / #bi("自由度","dof")],
 [0.38],[$0.4214 plus.minus 0.0193$],[$0.4385 plus.minus 0.0518$],[58.42 / 52],
 [0.61],[$0.7250 plus.minus 0.0325$],[$0.3909 plus.minus 0.0463$],[52.79 / 52])
#body[
#bi[几何量与增长量的局部相关系数约 0.49 和 0.53。沿椭圆的长轴挪一小步，两种效应能抵消一部分。沿短轴挪，观测变化更快。][The local correlations are about 0.49 and 0.53. Along the long axis, changes in the two effects partly compensate. Along the short axis, the predictions change faster.]

#bi[误差来自最优点附近的雅可比矩阵，只涵盖这套模型的局部统计不确定性。这里给出的是本文的重拟合。正式巡天分析使用了更完整的非线性模型与系统误差检验。][The errors come from the local Jacobian. They cover only statistical uncertainty within this fit. These are our refits. Published analyses include more detailed nonlinear physics and systematic tests.]#cite(10)
]
#fine[#data("survey_fits") · #data("survey_draws") · #to(45)]

#titleblock(35,cosmos,"遮住二十个数","Hide twenty measurements")
#pic("heldout",bi("图 12　每段只用零阶、二阶的 40 个数拟合，再看四阶的 20 个数。蓝带表示单点的一个预测标准差。","Fig. 12   Fit 40 monopole and quadrupole entries per slice. Predict 20 fourth-multipole entries. Blue bands show one marginal predictive standard deviation."))
#body[
#bi[这些量出自同一群星系，噪声彼此有关。先拟合训练部分 $T$，把已见的残差中可以预报隐藏部分 $H$ 的那一块也加进去。这里 $V$ 表示数据协方差。][All moments use the same galaxies, so their noise is correlated. After fitting training entries $T$, add the predictable part of their residual to the hidden entries $H$. Write $V$ for the data covariance.]
$ K=V_(H T) V_(T T)^(-1), quad hat(y)_H=mu_H+K(y_T-mu_T). $

#bi[按条件协方差再加局部参数误差计算，20 维残差的二次型分别是 19.26 与 30.15。高红移组有 12 项落在一个预测标准差内。把四阶加回去，几何量从 0.774 移到 0.725。][With conditional covariance plus local parameter uncertainty, the 20-dimensional residual scores are 19.26 and 30.15. In the higher slice, 12 entries lie within one predictive standard deviation. Restoring the fourth multipole moves the geometry estimate from 0.774 to 0.725.]

#bi[这是看过全数据之后做的内部检验。没有把同一片天算作两次独立的成功。][This internal check was designed after seeing the full data. The same sky counts only once.]
]
#fine[#data("p4") · #data("p4_points") · #to(45)]

#titleblock(36,cosmos,"撤掉预先画好的谱形","Take away the reference curve")
#body[
#bi[现在让两天区共用一条未知的正函数 $S$。不再用外部幅度标定。把整体横向长度吸收到函数的横坐标里，把北天区的偏置与体积因子吸收到纵坐标里。令 $b_N'=1$，$b_S'=b_S/b_N$，$beta=f/b_N$。][Let both caps share an unknown positive function $S$. Drop the external amplitude calibration. Absorb the transverse length scale into its argument and north bias and the volume prefactor into its amplitude. Define $b_N'=1$, $b_S'=b_S/b_N$ and $beta=f/b_N$.]
#eqsize[$ P_i(k,mu)=S(k sqrt(q))(b_i'+beta m)^2 exp(-100d' k^2 mu^2)+1000N_i. $]

#bi[用六个等间隔波数节点，从 0.015 到 0.155，自由拟合它们的对数功率。在对数波数上用三次样条连接，两端固定斜率为 $+1$ 和 $-2$ 并向外延伸。另有六个参数。下表列出五个初值中损失最小的解。][Fit log powers at six evenly spaced wavenumbers from 0.015 to 0.155. Join them with a cubic spline in log wavenumber, clamped and extended with slopes $+1$ and $-2$. Six further parameters remain. The table shows the best of five starting points.]

#tbl((.7fr,1fr,1fr,1.4fr),
 [$z$],[$F_"AP"$],[$beta$],[$chi^2$ / #bi("自由度","dof")],
 [0.38],[0.4301],[0.3685],[57.03 / 48],
 [0.61],[0.7036],[0.3242],[49.07 / 48])

#bi[两组阻尼都碰到零边界。可看见的是相对于北天区偏置的速度比。若同时重标度 $b_i,f$，再反向调整未知谱的幅度，角向功率可以不动。这里没有足够的信息再单独报告 $f sigma_8$。][Both damping estimates reach zero. The visible velocity factor is relative to north bias. Rescale $b_i,f$ together and compensate with the unknown amplitude. The angular power can stay fixed. We cannot quote a calibrated $f sigma_8$ from this exercise alone.]
]
#fine[#bi[自由谱研究已有更完整的 FreePower 方法。本文只做小型敏感性检验。][FreePower develops a more complete approach. This is a small sensitivity test.]#cite(11) #src("free_shape")]

#titleblock(37,cosmos,"当“已知”的东西越来越少","What changes when we assume less?")
#pic("free",bi("图 13　同样的波数范围和星系，改的是允许谱形怎样弯曲。点的漂移反映拟合假设与局部极小值，不能直接读成误差条。","Fig. 13   Same wavenumber range and galaxies, different shape flexibility. Movement reflects assumptions and local minima. It is not an error bar."))
#body[
#bi[高红移一组，六节点和十二节点分别给出 0.704 和 0.592。同一个十二节点模型还会收敛到别处。改变节点范围和常数噪声界限，十二节点结果又到 0.681。最灵活的几条曲线值得怀疑，它们也可能在追着噪声跑。][In the higher slice six and twelve knots give 0.704 and 0.592. The same twelve-knot fit also has other minima. Change knot range and residual-noise bounds and it gives 0.681. The most flexible curves may be following noise.]

#bi[甚至固定参考谱，只把拟合上限从 0.12 降到 0.10，高红移几何量就从 0.725 降到 0.661。不能因局部椭圆画得很窄，就认定整套推断也同样精确。][Even with the fixed reference, lowering the upper cut from 0.12 to 0.10 moves the high-redshift geometry from 0.725 to 0.661. A narrow local ellipse understates this broader sensitivity.]
]
#fine[#bi[上述拟合共享同一批数据，不能把两个局部误差当作相互独立。][These refits share galaxies and do not have independent errors.] #data("free_starts") · #data("free_fits")]

#titleblock(38,cosmos,"天空里也有三点乘积","Three-point products in the sky")
#body[
#bi[模型里，两两相乘漏掉了一些信息。星系场也能取三个数相乘。选三个首尾闭合的波矢，取它们的密度涨落傅里叶分量的乘积平均，便进入双谱。这里的三角形位于波数空间。][Pair products missed information in our model. A galaxy field also allows a triple product. Choose three wavevectors that close, and average the product of their Fourier density fluctuations. This gives the bispectrum, with triangles in wavevector space.]#cite(19)#cite(20)

#bi[我另取一份窗口效应已在估计阶段处理的 BOSS DR12 数据。每组有 62 个三角形的双谱零阶，边长格中心从 0.015 到 0.075。现在只问，能否把每个三角形的平均信号写成三个单边贡献之和？][We use a separate BOSS DR12 product with survey-window effects handled in the estimator. Each region has 62 bispectrum monopoles, with side-bin centres 0.015 through 0.075. Can the expected signal be written as a sum of single-side contributions?]

$ B(k_1,k_2,k_3)=u(k_1)+u(k_2)+u(k_3). $

#bi[七种边长，对应七个任意数。设计矩阵 $D$ 的一行记录各边长出现几次，等边三角形在同一格写 3。放宽问题，让短、中、长三边各有一张表，矩阵秩由 7 变到 19。][Seven lengths give seven arbitrary numbers. Each row of design matrix $D$ counts the sides of each length. An equilateral triangle puts a 3 in one bin. Allow separate tables for short, middle and long sides and the rank rises from 7 to 19.]
]
#tag[#bi[想一个办法让所有单边贡献在加权后相消。只要 $D^top w=0$，每一种允许的单边模型都预言 $w^top B=0$。下页用模拟目录选择一个特别敏感的方向。][Choose weights that cancel every allowed side contribution. If $D^top w=0$, every such additive mean predicts $w^top B=0$. We use mocks to select one sensitive direction.]]
#fine[#bi[两份产品来自重叠星系，以下检验单列。][The catalogues overlap. We keep the tests separate.] #input("triangles") · #src("tri_input")]

#titleblock(39,cosmos,"减掉单边贡献，还剩多少","Subtract the sides. What remains?")
#pic("triangles",bi("图 14　四组天空近似合并。每个方向由 1,024 份模拟选出，用另 1,024 份估计散布。两种颜色使用相同的实测数据。","Fig. 14   Approximate four-region combination. Choose weights on 1,024 mocks and estimate scatter on the other 1,024. Both colours use the same measured sky."))
#body[
#bi[取训练模拟的均值 $t$ 和协方差 $V$，用 $V^(-1)$ 加权最小二乘把 $t$ 投影到 $D$ 的列空间，残差叫 $e$。构造][Project the training mock mean $t$ on the columns of $D$ by least squares with inverse training covariance $V^(-1)$. Call the residual $e$. Use]
$ w=(V^(-1)e)/(e^top V^(-1)e), quad w^top t=1, quad w^top D=0. $

#bi[共用函数时，实测振幅 $0.558 plus.minus 0.205$，交换两半模拟得 $0.479 plus.minus 0.198$。按边长顺序分开后，变为 $0.287 plus.minus 0.313$ 和 $0.108 plus.minus 0.303$。每一行的单位模板也随投影改变。][For a common function the amplitude is $0.558 plus.minus 0.205$. Swap halves and obtain $0.479 plus.minus 0.198$. With ordered sides these become $0.287 plus.minus 0.313$ and $0.108 plus.minus 0.303$. The unit template itself changes with the projection.]
]
#fine[#bi[误差取验证模拟的散布。只查一个方向，未校准零假设下的发现概率。][Errors are validation mock scatter. One direction is tested. No null discovery probability is calibrated.] #data("tri_score") · #data("tri_weights")]

#titleblock(40,cosmos,"山谷，石头，和我们保存的那张表","The valley, the rocks and the table we keep")
#bi[最初的问题里有一份野心。既然人只能拿到信息，能不能让信息自己长成几何，再长成规律？][The original question had an ambition. If information is all we ever receive, can we start there and recover a geometry and a law?]

#bi[在九点模型里，确实有一条可走的路。从时间相关里读出转角和衰减，再从跨一拍、跨三拍的三点乘积里认出两地怎样相接。一个测站有镜像歧义，两个测站在给定条件下够用。我们还能指出是哪项观测、在哪个假设下消掉了歧义。][In the nine-site model there is a route. Read the turn and decay from time correlations. Then products at lags one and three reveal the matching. One port has a mirror ambiguity. Under stated conditions two suffice. We can point to the observation and assumption that remove each ambiguity.]

#bi[到了真实天空，这条路只走通了一段。有限的星系分布可以同时限制横向与径向距离的比例和相干速度。容许更多谱形或偏置，限制便会改变。三角形还有额外结构的迹象，但单边模型一放宽，这个方向就说不准了。][On the sky the route takes us partway. A finite galaxy sample constrains a distance ratio and coherent motion together. Shape and bias assumptions affect those constraints. A hint of extra triangle structure weakens under a more flexible additive model.]

#bi[星系三点信号可以来自后期引力演化、偏置和离散取样。它本身不能证明原初涨落有偏斜。正式联合分析还需要功率谱与双谱的交叉协方差以及一致的非线性动力学。][Galaxy three-point signals can arise from late gravitational evolution, bias and discrete sampling. They do not establish primordial skewness. A joint analysis also needs power–bispectrum cross-covariance and consistent nonlinear dynamics.]#cite(20)#cite(21)

#tag[#bi[如果宇宙只演一次，最让我惋惜的失败会是这样的。它已经把线索送来了，两只听筒也都收到了。后来我们各自算了平均数，没留下它们在什么时候一起响过。][If the universe plays only once, here is the loss I would most regret. The clue arrived. Both microphones recorded it. We kept separate averages and forgot when the two sounded together.]]

#titleblock(41,details,"怎样排除没扫到的转角","Ruling out angles between grid points")
#small[
#bi[把第 5 拍的 36 维状态当未知量，帧号从零数。设 $u=tan(theta/2),D=1+u^2$。$D U$ 是整数系数二次矩阵。向后用转置。把离第 5 拍 $abs(j)$ 步的观测方程连同右端乘 $D^abs(j)$，吸收传感器的公共系数，得多项式增广阵 $[A(u),Y(u)]$。][Take the 36-vector at tick 5 as unknown, numbering from zero. Set $u=tan(theta/2),D=1+u^2$. The matrix $D U$ has quadratic integer entries. Use its transpose backwards. Multiply every equation at offset $j$, including the data, by $D^abs(j)$ and absorb a common sensor factor. This gives a polynomial augmented matrix $[A(u),Y(u)]$.]

$ "degree" <= 2 dot 3 (5+4+3+2+1+0+1+2+3+4+5+6)=216. $

#bi[这是任一子式的次数界。用 $u=2$ 只选一组秩为 $r_0$ 的行列基。若 $r_0=34$，静默的两维给出上界。若更小，在 217 个整数点核对秩不超过 $r_0$。每个更大子式都只能恒为零。][This bounds every minor. Use $u=2$ only to pick independent rows and columns of rank $r_0$. When $r_0=34$, two silent dimensions give an upper bound. For smaller ranks check at 217 integers. Every larger minor then vanishes identically.]

#bi[加右端列和任一剩余行，得到必要为零的增广子式。用 $-108,…,108$ 上的整数行列式插值，取最大公因式再因式分解。在 720 图上一共 289 种不可约因子。][Append the data column and each unused row in turn. Compatibility requires every selected augmented minor to vanish. Interpolate integer determinants at $-108,…,108$, take their polynomial gcd and factor. The catalogue gives 289 distinct irreducible factors.]

#bi[用 $u=1/(5+v)$ 覆盖 $0<u<=1/5$，包含整个待检区间。清分母后，常数项非零且系数不混号便不可能在 $v>=0$ 取零。余 37 个因子、44 次整阵秩比较。对每个因子，在它的根处用不被它整除的主元消元。只剩 `071384625` 的 $10u-1$，原阵与增广阵均秩 34。][Substitute $u=1/(5+v)$ to cover $0<u<=1/5$, a superset of the search interval. After clearing denominators, one sign and a nonzero constant exclude roots for $v>=0$. There remain 37 factors and 44 full rank checks. At each factor use pivots nonzero modulo that factor. Only $10u-1$ on `071384625` survives, with both ranks 34.]
]
#fine[#src("joint12") · #src("exclude") · #data("minor_factors") · #data("exceptional")]

#titleblock(42,details,"为什么能把有限前缀推到永远","Why a finite check reaches all times")
#body[
#bi[固定转角下，用整数矩阵 $2 dot 101^t C U^t$ 代替每拍的三行。这是对所有候选相同的可逆行缩放。对 720 张图逐张检查，$O_(16)$ 和 $O_(17)$ 秩相同。第十七帧是前十六帧的线性组合。对任意起始时刻都能使用同样的组合。][At the chosen turn replace each block by $2 dot 101^t C U^t$. This invertible row scaling is common to all maps. Every candidate has equal rank at 16 and 17 frames. Frame 17 is a linear combination of the first 16. In physical units the same combination applies starting at any time.]

#bi[两个候选若有相同的 17 帧列空间，就有相同的前缀集合和相同的延拓。把转置的行最简形归一为整数关系，得到三站自由记录的 645 类。][Equal 17-frame column spaces give equal prefix sets and identical continuation. Canonical integer relations from reduced transpose rows give 645 classes of free three-port records.]
#tbl((1.7fr,1fr,1fr,1fr,1fr,1fr),
 [#bi("每类地图数","Maps per class")],[1],[2],[3],[6],[12],
 [#bi("类别数","Classes")],[613],[19],[5],[7],[1])

#bi[对不同维的 47,952 对候选，代码还给出低维空间不包含在高维空间中的证据。以有密度的初态抽样时，落在其他类别子空间交集里的概率为零。只比较单方向的特征多项式，则只有 96 类。][For all 47,952 unequal-rank pairs we also check that the smaller space is not contained in the larger. With an initial density, accidental intersections between different classes have probability zero. The one-direction characteristic polynomial alone gives just 96 classes.]

#bi[协方差打平的候选另查。矩阵 $D U$ 的单方向特征多项式各系数对 $u$ 次数至多 36，前 18 个核的分子至多 34。每对在 37 个整数点相等，故该等式对所有转角成立。][Covariance ties get a separate check. Characteristic coefficients of a directional block of $D U$ have degree at most 36 in $u$. The first 18 kernel numerators have degree at most 34. Equality at 37 integers proves equality for every turn.]
]
#fine[#src("certificate") · #data("families") · #src("lag_certificate")]

#titleblock(43,details,"两个误判率怎样复算","Two error calculations")
#small[
#bi[*自由波。* 在公共像中选相同的 30 个独立坐标。记协方差为 $V_A,V_B$，对 $V_A^(-1)V_B$ 的特征多项式精确分解，得 #to(9) 的小、大根 $s,b$。取 $L=12 ln(s b)$。设 $X,Y$ 独立且各服从形状 6、尺度 1 的伽马分布，对应两组 12 个标准正态平方和的一半。][*Free wave.* Choose the same 30 independent coordinates on the common image. Factor the characteristic polynomial of $V_A^(-1)V_B$ for their covariances to get the small and large roots $s,b$ in #to(9). Set $L=12 ln(s b)$. Let $X,Y$ be independent unit-scale gamma variables of shape six, half the sums of squares of two groups of twelve standard normals.]

#bi[比较高斯密度，选乙当且仅当 $2p X-2q Y>L$。在甲下 $(p,q)=(1-1/b,1/s-1)$，在乙下为 $(b-1,1-s)$。写 $c=L/(2p),d=q/p$。将整数阶伽马尾概率对 $Y$ 积分得][The density rule chooses B when $2p X-2q Y>L$. Under A take $(p,q)=(1-1/b,1/s-1)$, under B take $(b-1,1-s)$. With $c=L/(2p),d=q/p$, integrate the gamma tail over $Y$ to obtain]
$ P(X>c+d Y)=e^(-c) sum_(i=0)^5 sum_(j=0)^i
 (binom(i,j)c^(i-j)d^j (5+j)!)/(5! i! (1+d)^(6+j)). $
#bi[甲取这个概率，乙取其补，再平均。][Average this probability under A and its complement under B.]

#bi[*持续涨落。* 取 $a=e_0,b=e_2-e_1$ 为测站权向量，$m=N-12$。令 $Gamma_(-h)=Gamma_h^top$。按高斯四阶矩配对，有][*Continuing fluctuations.* Take port weights $a=e_0,b=e_2-e_1$, $m=N-12$ and $Gamma_(-h)=Gamma_h^top$. Gaussian moment pairing gives]#cite(5)
#eqsize[
$ c_h=(a^top Gamma_h a)(b^top Gamma_h b)+(a^top Gamma_(h+12)b)(b^top Gamma_(h-12)a), $
$ V="Var"(overline(X))=(m c_0+2sum_(h=1)^(m-1)(m-h)c_h)/m^2. $]
#bi[每侧均值离阈值 $delta=0.1021855$。把中心化变量加上 $V/delta$ 后平方用马尔可夫不等式，对相应一侧得 $V/(V+delta^2)$。两侧平均为 0.012625。][Each mean sits $delta=0.1021855$ from threshold. For the relevant tail, shift the signed centred variable by $V/delta$ and apply Markov to its square. This gives $V/(V+delta^2)$ and an average bound of 0.012625.]
]
#fine[#src("risk") · #src("statistics9") · #data("contrast_trials")]

#titleblock(44,details,"实际让算法看了哪些东西","Exactly what the estimators see")
#body[
#bi[三站和两站的联合算法只读连续记录。用 $0.5°$ 至 $19.5°$ 的半度格，$0.800$ 至 $0.995$ 的 0.005 格筛完 720 图。一般取前 40 图，再在转角 $[10^(-7),pi/9]$ 弧度、保留率 $[0.8,0.99999]$ 内逐图做局部最小二乘。#to(13) 的首尾两个样本量改为全 720 图细化。][Both joint estimators see only a sequence. Screen 720 maps on turns 0.5° to 19.5° in half degrees and retention 0.800 to 0.995 in steps of 0.005. Usually refine the top 40 by local least squares on $[10^(-7),pi/9]$ radians and $[0.8,0.99999]$. The first and last sample sizes in #to(13) refine all 720.]

#bi[在胜者的参数下，若其他图的相关矩阵逐项相差小于 $10^(-9)$，再比较三点量。用最早读数及延迟取 $0,3,…,21$ 的另两个读数，遍历站号。把样本三点平均排成 $b$，把按 #to(16) 算到 224 项、含 $(1-r^2)^(3/2)$ 的单位偏斜模板排成 $v$。选 $abs(b^top v)/norm(v)$ 最大者，等价于让偏斜系数自由取实数。][Group maps at the winner’s parameters to an entrywise covariance tolerance of $10^(-9)$. For ties, compare triples over all port choices and two offsets in $0,3,…,21$. Stack empirical products as $b$ and the 224-term unit-skew template in #to(16), including $(1-r^2)^(3/2)$, as $v$. Maximise $abs(b^top v)/norm(v)$, fitting an unrestricted real skew.]

#bi[偏斜模拟从零状态预热 832 步。另取三站下打平的 36 张图，每种输入每图各一段，仍从 720 张里找。65,536 帧时，高斯输入答对 17 张。$p=0.01$ 与 $0.001$ 各答对 36 张。][The skew experiments discard 832 steps from zero. Also test all 36 maps in the three-port ties, one stream per input type per map, still searching all 720. At 65,536 frames Gaussian input yields 17 correct. Each of $p=0.01$ and $0.001$ yields 36.]
]

#bi[另用三站对每一对单独核查。以 #to(16) 的记号，取 $T_(0 2 2)(3,15)/(sum_(i=0)^2 T_(i i i)(0,0))$。用 224 项和严格尾界，18 对各自的比值间隔均大于 0.0022。][As a separate three-port check, use $T_(0 2 2)(3,15)/(sum_(i=0)^2 T_(i i i)(0,0))$ from #to(16). Enclosing the tail after 224 terms gives a gap above 0.0022 within each of the 18 pairs.] #data("skew_witness")
#fine[#bi[筛选、截断和局部优化都可能失误。未证明全局最优。][Screening, truncation and local refinement may all fail.] #src("third_reader") · #data("blind_score")]

#titleblock(45,details,"巡天误差与模型边界","Survey errors and modelling limits")
#small[
#bi[参考平直模型 $E(z)=sqrt(0.31(1+z)^3+0.69)$，$F_"AP"^"fid"=E(z) integral_0^z (dif x)/(E(x))$，两段为 0.42325 和 0.73272。参考谱取 $h=0.676$，$Omega_b h^2=0.022$，$n_s=0.97$，中微子质量置零。完整输入见 #input("template")。][Use flat reference $E(z)=sqrt(0.31(1+z)^3+0.69)$, giving $F_"AP"^"fid"=E(z) integral_0^z (dif x)/(E(x))$ of 0.42325 and 0.73272. The template uses $h=0.676$, $Omega_b h^2=0.022$, $n_s=0.97$ and zero neutrino masses. Full inputs are in #input("template").]

#bi[按 $a,g,F,B_i,d,N_i$ 排列，拟合界限分别是 $[0.75,1.25]$、$[0.65,1.35]$、$[0,1.7]$、$[0.3,3]$、$[0,1]$、$[-25,25]$。自由谱另设 $beta in [0,1.5]$，偏置比 $[0.5,1.5]$，节点功率 $[200,300000]$。][Bounds on $a,g,F,B_i,d,N_i$ are $[0.75,1.25]$, $[0.65,1.35]$, $[0,1.7]$, $[0.3,3]$, $[0,1]$, $[-25,25]$. For free shapes bound $beta$ in $[0,1.5]$, bias ratio in $[0.5,1.5]$ and knot powers in $[200,300000]$.]

#bi[基准解用 15 个起点核对。设白化并计入模拟修正的雅可比为 $J_w$，参数局部协方差 $V_p=(J_w^top J_w)^(-1)$。再从各自最优曲线按发布的协方差抽 256 组高斯扰动。阻尼贴零有 16 次和 36 次。][Check the baseline with 15 starts. For whitened, mock-corrected Jacobian $J_w$ use local parameter covariance $V_p=(J_w^top J_w)^(-1)$. Draw 256 Gaussian realisations around each best fit using the released covariance. Damping hits zero 16 and 36 times.]

#bi[留出检验用训练拟合的 $V_p$，$J_H,J_T$ 为未白化导数，$K$ 见 #to(35)。二次型使用下列近似预测协方差。][For the holdout use training-fit $V_p$, unwhitened derivatives $J_H,J_T$ and $K$ from #to(35). The residual score uses]
#eqsize[$ V_"pred"=V_(H H)-K V_(T H)+(J_H-K J_T)V_p(J_H-K J_T)^top. $]

#bi[三角形结果按验证方差的倒数加权，忽略区域间相关，校准依赖 Patchy 模拟。没有把两种巡天分析的分数相加。][Triangle amplitudes use inverse validation variances and ignore cross-region correlations. Calibration depends on Patchy mocks. The two survey scores are kept separate.]
]
#fine[#data("survey_starts") · #data("survey_scatter") · #data("profiles") · #data("tri_combined")]

#titleblock(46,details,"给第十二帧添一点点误差","A little uncertainty at frame twelve")
#body[
#bi[回头检查开篇的唯一性。先把转角固定在真值，对每张错误地图把 36 个读数正交投影到相容子空间。取残差最小者 `017358624`。真记录为 $y$，投影为 $y'$。][Revisit the first uniqueness claim. Fix the turn at its true value. For each wrong map project the 36 readings orthogonally onto its compatible subspace. The nearest is `017358624`. Call the true record $y$ and the projection $y'$.]

$ norm(y-y')_2 approx 0.00406413, quad m=(y+y')/2. $
$ norm(y-m)_infinity = norm(y'-m)_infinity approx 0.000878915. $

#bi[假如每个数都允许独立地在正负 0.000879 内偏移，交来 $m$，两边就都能解释。误差可以人为对齐，这里只证明这种情况可能发生。没有给出一般的噪声阈值。][Allow each scalar an arbitrary deviation up to 0.000879. If we receive $m$, either map can explain it. The deviations can align adversarially. This is an existence witness, with no general noise threshold.]

#bi[这张错图也有代价。它配出来的初态能量约 878.11，真初态只有 41.64。假如另有仪器给出能量上限，这个解释就可能先被淘汰。若把转角也放开，另一张图还可能更近。][The impostor pays a price. Its fitted initial energy is about 878.11 against an actual 41.64. A separate energy bound could exclude it. Conversely, freeing the turn may bring another map closer.]
]
#tag[#bi[只报“12 帧足够”会漏掉误差模型、动态范围和对初态的约束。那 36 个精确读数是有理数。把它们精确写下，所需的比特远多于 36。][A bare claim that 12 frames suffice hides the error model, dynamic range and assumptions about the initial state. Those 36 exact readings are rational numbers. Their representation takes far more than 36 bits.]]
#fine[#sim · #data("nearby") · #data("separation") · #src("lab")]

#titleblock(47,details,"多少空间相关足以藏起一张图","How much correlation can hide a map?")
#small[
#bi[用 #to(23) 的乙图。把 36 个坐标按正上、正下、反上、反下分四块，每块按地点排列。令 $[d divides z]$ 表示整除时为 1，否则为 0。][Use map B in #to(23). Order blocks by forward upper, forward lower, reverse upper and reverse lower, then site. Brackets indicate divisibility.]
$ K_(x y)=[3 divides x+rho_B(y)]-2[9 divides x+rho_B(y)]. $
#bi[置 $(H_*)_(1 4)=K, (H_*)_(2 3)=-K$，补上转置，其余块为零。直接验得 $(H_*^2-I)(H_*^2-4 I)=0$，故 $0<lambda<1/2$ 时 $M$ 正定。][Set blocks $(H_*)_(1 4)=K, (H_*)_(2 3)=-K$, add their transposes and zero the rest. Directly $(H_*^2-I)(H_*^2-4 I)=0$, so $M$ is positive definite for $0<lambda<1/2$.]

#bi[置 $u=tan(theta/2),d=1+u^2,T=d U$。在 $u=-19,…,19$ 用整数核对 $T_B H_*=H_* T_B$、两图单方向特征多项式相等，且对 $k=0,…,17$ 有][With $u=tan(theta/2),d=1+u^2,T=d U$, check at all integers $u=-19,…,19$ that $T_B H_*=H_* T_B$, the directional characteristic polynomials agree and, for $k=0,…,17$,]
#eqsize[$ d^2 C T_A^k C^top=C T_B^k (d^2 I+2u(1-u^2)H_*)C^top. $]
#bi[最高次数 $2 dot 17+4=38$，39 点足够。再用 #to(6) 延拓。][Degree is at most 38. These 39 checks suffice. Use #to(6) for all later lags.]

#bi[固定 $u=1/10$。令 $P$ 投影到乙的观测行空间，$D=P H_* P$。若另一单位对角协方差 $M'$ 也与 $U_B$ 对易并匹配全部延迟，则 $P(M'-I)P=lambda D$。因为对易，任意两拍夹出的块只取决于拍差。][Fix $u=1/10$. Project onto B’s observable row space by $P$. Put $D=P H_* P$. Any other unit-diagonal $M'$ commuting with $U_B$ and matching every lag has $P(M'-I)P=lambda D$. Commuting reduces every pair of observation blocks to a lag.]
$ 96 lambda=sum_(i,j) D_(i j) (M'-I)_(i j) <= 96 max_(i!=j) abs(M'_(i j)). $
#bi[有理数核算 $sum D_(i j)^2=sum abs(D_(i j))=96$。构造取等，仅在上述对易类内声称最小。][Exactly $sum D_(i j)^2=sum abs(D_(i j))=96$. Equality holds for our construction. Minimality is restricted to this commuting class.]
]
#fine[#src("dependence") · #data("couplings")]

#titleblock(48,details,"给所有替身同一个下界","A lower bound for every mimic")
#small[
#bi[记乙的源协方差为 $I+W$，状态协方差为 $I+X$，$F=r U_B$。逐拍独立使平稳方程成为][Write B’s input and state covariances as $I+W$ and $I+X$. Put $F=r U_B$. Independence over time gives]
$ X=F X F^top+(1-r^2) W, quad W_(i i)=0. $
#bi[与 #to(47) 的已知替身比较。全部延迟相同当且仅当 $P(X-lambda H_*) C^top=0$，因为 $P$ 投影到所有 $C U_B^k$ 的行张成的空间。][Compare with the known mimic in #to(47). All lags agree exactly when $P(X-lambda H_*) C^top=0$, since $P$ projects onto the span of the rows of all $C U_B^k$.]

#bi[按行进方向的正负号乘地点编号、再对 3 取余，得三组各 12 个坐标。乙的一步令组号加一。测站只用第 0 组，$P$ 分块。平稳方程迭代三步后，$X_(0 0)$ 这个块只依赖于 $W$ 的三个对角块。][Group coordinates by signed site index modulo three, with sign set by travel direction. B advances the group by one. Each group has size 12. Sensors use only group 0 and $P$ is block diagonal. Iterate three steps. Block $X_(0 0)$ depends only on the three diagonal blocks of $W$.]

#bi[将三块中上三角的 198 项排为 $w$。消去 $X_(0 0)$ 的 78 个独立元素，得必要条件 $E w=f$，秩 27。跨组取零时也充分，另查 $I+W$ 正定。][Collect 198 strictly upper entries within groups in $w$. Eliminating 78 distinct entries of $X_(0 0)$ gives necessary equations $E w=f$ of rank 27. With cross-group entries zero they suffice for matching lags. Positivity is checked separately.]

#bi[程序给出可行 $w_*$，各块顺序主子式全正。另取行组合 $g=z E$，满足 $sum abs(g_i)=1$。任何替身均满足][The code exhibits a feasible $w_*$ with positive leading minors in each block. A row combination $g=z E$ has $sum abs(g_i)=1$. Thus any mimic satisfies]
$ norm(w)_infinity >= g w = z f = norm(w_*)_infinity . $
#bi[全部等式和不等式用有理数核对。数值优化只用来寻找候选。][Rational arithmetic checks the certificate. Numerical optimisation only proposes a candidate.]
]
#fine[#data("minimax") · #src("minimax") · #answers]

#titleblock(49,details,"听得太短，任何算法都不够","A lower bound on listening time")
#small[
#bi[沿用 #to(24)，取 $0<=c<t_*$，$p=c/t_*$。令乙用 $I+p W_*$。由线性性，$N$ 拍观测协方差是 $V_p=p V_A+(1-p)V_0$，其中 $V_0$ 是独立输入的乙。读出误差相同。][Use #to(24) with $0<=c<t_*$ and $p=c/t_*$. Give B input covariance $I+p W_*$. By linearity the covariance of $N$ observed ticks is $V_p=p V_A+(1-p)V_0$, where $V_0$ belongs to B with independent inputs. Readout noise is unchanged.]

#bi[由 #to(47) 的另一个替身，$V_A$ 也能由乙用 $I+lambda H_*$ 产生。其输入特征值在 $1 plus.minus 2lambda$ 之间。线性传播保留半正定序，公共读出误差也满足同一夹界。于是][The second mimic in #to(47) generates $V_A$ on B with input $I+lambda H_*$. Its input eigenvalues lie between $1 plus.minus 2lambda$. Linear propagation preserves covariance order. Common readout noise respects the same bounds. Hence]
$ (1-2lambda)V_0 ≼ V_A ≼ (1+2lambda)V_0. $

#bi[把甲白化，乙的每个特征值 $x$ 均落在端点 $p+(1-p)/(1 plus.minus 2lambda)$ 之间。令 $e$ 为两端 $abs((x-1)/(x+1))$ 的较大者。对两个密度定义亲和度 $h=integral sqrt(f g)$。逐维积分给出][Whiten A. Each relative eigenvalue $x$ lies between $p+(1-p)/(1 plus.minus 2lambda)$. Let $e$ be the larger endpoint value of $abs((x-1)/(x+1))$. For densities $f,g$ put $h=integral sqrt(f g)$. Integrate each Gaussian coordinate to get]
$ h^2 = product_(i=1)^(3N) (2sqrt(x_i))/(1+x_i) >= (1-e^2)^(3N/2). $

#bi[全变差距离是 $integral abs(f-g)/2$。对 $(sqrt(f)-sqrt(g))(sqrt(f)+sqrt(g))$ 用柯西不等式，得其上界 $sqrt(1-h^2)$。若两边错误都不超过 5%，选甲事件的概率差至少 0.90。故][In the total variation $integral abs(f-g)/2$, apply Cauchy–Schwarz to $(sqrt(f)-sqrt(g))(sqrt(f)+sqrt(g))$. This gives an upper bound $sqrt(1-h^2)$. If both errors are at most 5%, the probabilities of deciding A differ by at least 0.90. Therefore]
$ (1-e^2)^(3N) <= 0.19^2. $
#bi[在 0.17 时，$e approx 0.016711$，3,964 帧不满足。$e$ 随 $t_*-c$ 线性趋零，而 $-ln(1-e^2)$ 与 $e^2$ 等价。][At 0.17, $e approx 0.016711$ and 3,964 ticks fail. The parameter $e$ tends to zero linearly in $t_*-c$, while $-ln(1-e^2) tilde e^2$.]
]
#fine[#src("finite") · #data("length")]

#titleblock(50,details,"给一条确实够用的判别式","A test with a finite guarantee")
#small[
#bi[将 #to(48) 的行组合 $z$ 写成延迟权重 $A_j$。因 $P$ 的像由观测行张成，这只要解线性方程。用三站列向量和 $m$ 个重叠窗口，定义][Express the row combination $z$ in #to(48) as lag weights $A_j$. The observable rows span the image of $P$, so this takes a linear solve. For three-port vectors and $m$ overlapping windows set]
$ Z_i=sum_(j=0)^5 y_(3i+3j)^top A_j y_(3i), quad N=3m+13. $
#bi[从 $i=0$ 起取平均，超过 $q$ 选甲，否则选乙。甲的期望为 $t_*$，独立输入乙为零。一般乙的期望是 $g w<=c$。][Average from $i=0$. Choose A above $q$ and B otherwise. The means are $t_*$ on A, zero on independent B and $g w<=c$ on general B.]

#bi[独立输入下，按 #to(43) 的四阶配对算 $v_h="Cov"(Z_0,Z_h)$ 到 96。若 $h>5$，给定两窗相向端点的状态，过去和未来条件独立。两侧的条件均值仍为中心化二次式，方差不增。两个端点的互协方差是 $r^(3(h-5))$ 乘正交阵，配对两次，故 $abs(v_h)<=v_0 r^(6(h-5))$。][Under independent inputs compute $v_h="Cov"(Z_0,Z_h)$ to lag 96 by Gaussian pairing as in #to(43). For $h>5$, the windows are conditionally independent given their facing endpoint states. Conditional means are centred quadratics with no larger variance. Endpoint cross-covariance is orthogonal times $r^(3(h-5))$. Two pairings give $abs(v_h)<=v_0 r^(6(h-5))$.]

#bi[保留前 96 项正贡献，再加尾界，得平均值方差上界 $V_A/m,V_B/m$。两系数约为 1.89060、1.70342。每三拍只取同一组，某次扰动只用其 12 个通道。由行和界，乙的记录协方差至多放大 $b=1+11c$ 倍。][Keep positive contributions through 96 and bound the tail. Variance of the average is at most $V_A/m,V_B/m$ with coefficients 1.89060 and 1.70342 approximately. Sampling every third tick uses only 12 channels from any one innovation. By row sums B’s record covariance increases by at most a factor $b=1+11c$.]

#bi[高斯二次式方差为 $2 norm(Sigma^(1/2) D Sigma^(1/2))_F^2$，故至多放大 $b^2$。取阈值 $c<q<t_*$，用 #to(43) 的单侧界，只需][Gaussian quadratic variance $2 norm(Sigma^(1/2) D Sigma^(1/2))_F^2$ grows by at most $b^2$. Choose threshold $c<q<t_*$. The one-sided bound in #to(43) requires only]
$ m >= 19 max((V_A)/(t_*-q)^2,(b^2 V_B)/(q-c)^2). $
]
#fine[#bi[$c=0.17$ 时 $q approx 0.17703825$。取 $q$ 在两均值间的固定比例处即可得平方反比。][At $c=0.17$ use $q approx 0.17703825$. A fixed fractional split of the gap gives the inverse-square scaling.] #data("contrast_weights") · #answers]

#titleblock(51,details,"想自己把结果推翻，从哪儿下手","How to try to break these results")
#sub("只花一会儿","A short check")
#bi[打开 #sim，先遮住真图。看清一个比值如何选错地图，再把观测时长拖到那次误判。电脑上也可以直接运行下面的标准库脚本。][Open the #sim and hide the truth. Watch one ratio pick the wrong map and move the recording length to the failed decision. Or run the standard-library script below.]
#field[`python -S quick.py`]
#bi[它独立求出转角、逐项检查预报，从公开双谱和权重重新合成检验量。它只复核部分结论。][It independently infers the turn, checks the forecasts and reconstructs the triangle contrast from the released measurements and weights. This is a partial check.]

#sub("从头重算","From the beginning")
#field[`python reproduce.py --check --full --workers 3`]
#bi[安装 #script("requirements.txt") 后，在本篇目录运行。完整模式会重算多项式、720 张图的有理区间、不同扰动的模拟、盲测、巡天拟合和误差。核对原始下载和重新生成参考谱另见 #answers。][Install #script("requirements.txt") and run in this note’s folder. Full mode regenerates the polynomials, 720 rational enclosures, simulations, blind challenge, survey fits and error checks. See the #answers for original data downloads and reference-spectrum reconstruction.]

#result[#bi[在上限 0.17 下，3,965 与 16,145,095 之间还留着很宽的空白。可以试着构造更难区分的波源，或设计更省观测的判别式。][At cap 0.17 the gap between 3,965 and 16,145,095 remains wide. A more elusive source or a more efficient test could narrow it.]]
#fine[#home · #dossier · #link(base+"/issues",text(fill:sea,bi("讨论与纠错","Discussion and corrections")))]

#titleblock(52,papers,"被动观测、概率和几何","Passive imaging, probability and geometry")
#ref(1,"Helin, Lassas, Oksanen & Saksala","Correlation based passive imaging with a white noise source.", "https://arxiv.org/abs/1609.08022")
#ref(2,"Blåsten, Isozaki, Lassas & Lu","Inverse problems for discrete heat equations and random walks for a class of graphs.", "https://arxiv.org/abs/2107.00494")
#ref(3,"Potts & Tasche","Parameter estimation for exponential sums by approximate Prony method.", "https://www-user.tu-chemnitz.de/~potts/paper/prony.pdf")
#ref(4,"Rosenblatt (1980)","Linear processes and bispectra. J. Appl. Probab. 17, 265–270.", "https://doi.org/10.2307/3212945")
#ref(5,"Isserlis (1918)","Gaussian product moments. Biometrika 12, 134–139.", "https://doi.org/10.1093/biomet/12.1-2.134")
#ref(6,"OpenAI (2026)","Euclidean geometry in the asymptotic spectrum of tensors. Theorem 1.1, p. 2.", "https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/paper.pdf")

#ref(7,"Fichtner (2015)","Source-structure trade-offs in ambient noise correlations. GJI 202, 678–694.", "https://academic.oup.com/gji/article/202/1/678/594234")

#tag[#bi[文献给出相关领域的背景和工具。配对目录、两站比值、有限记录检验以及下文的简化巡天计算由本文构造。没有做优先权判断。][These sources provide background and tools. The catalogue, two-port ratio, finite tests and simplified survey calculations are worked out for this note. No priority claim is made.]]

#titleblock(53,papers,"几何与增长，星系和模拟目录","Geometry, growth and galaxy catalogues")
#ref(8,"Kaiser (1987)","Clustering in real space and in redshift space. MNRAS 227, 1–21.", "https://doi.org/10.1093/mnras/227.1.1")
#ref(9,"Ballinger, Peacock & Heavens (1996)","Measuring the cosmological constant with redshift surveys. Appendix A, equations A8 and A9.", "https://arxiv.org/pdf/astro-ph/9605017#page=11")
#ref(10,"Beutler et al. (2017)","BOSS DR12 anisotropic galaxy clustering in Fourier space. Table 3 gives their measurements.", "https://arxiv.org/pdf/1607.03150#page=15")
#ref(11,"Schirra, Quartin & Amendola","A model-independent measurement of the expansion and growth rates from BOSS using the FreePower method.", "https://arxiv.org/abs/2406.15347")
#ref(12,"Alam et al. (2015)","The Eleventh and Twelfth Data Releases of the Sloan Digital Sky Survey.", "https://arxiv.org/abs/1501.00963")
#ref(13,"Reid et al. (2016)","BOSS DR12 galaxy target selection and large scale structure catalogues.", "https://arxiv.org/abs/1509.06529")
#ref(14,"Kitaura et al. (2016)","Mock galaxy catalogues for the BOSS Final Data Release.", "https://arxiv.org/abs/1509.06400")

#fine[#bi[感谢 SDSS-III 合作组、经费提供者和参与机构公开这些数据。完整的署名、机构与来源记录在 #dossier。][We thank the SDSS-III collaboration, funders and participating institutions. See #dossier for attribution and provenance.]]

#titleblock(54,papers,"两份巡天产品及计算方法","Two survey products and computational methods")
#ref(15,"Beutler & McDonald (2021)","Unified galaxy power spectrum measurements from 6dFGS, BOSS, and eBOSS. Table 1 and Appendix A.", "https://arxiv.org/pdf/2106.06324#page=17")
#ref(16,"Beutler, Castorina & Zhang (2019)","Interpreting measurements of the anisotropic galaxy power spectrum.", "https://arxiv.org/abs/1810.05051")
#ref(17,"Hartlap, Simon & Schneider (2007)","Unbiased estimation of the inverse covariance matrix.", "https://arxiv.org/abs/astro-ph/0608064")
#ref(18,"Lewis, Challinor & Lasenby (2000)","Efficient computation of CMB anisotropies in closed FRW models. CAMB.", "https://arxiv.org/abs/astro-ph/9911177")
#ref(19,"Philcox (2021)","Cosmology Without Window Functions. Cubic estimators for the galaxy bispectrum.", "https://arxiv.org/abs/2107.06287")
#ref(20,"Ivanov et al.","Cosmology with the Galaxy Bispectrum Multipoles. BOSS measurements, §6.3.", "https://arxiv.org/pdf/2302.04414#page=19")
#ref(21,"Gil-Marín et al.","RSD measurement from the power spectrum and bispectrum of the DR12 BOSS galaxies.", "https://arxiv.org/abs/1606.00439")

#fine[#link("https://fbeutler.github.io/hub/deconv_paper.html",text(fill:sea,bi("功率谱发布页","Power spectra"))) · #link("https://github.com/oliverphilcox/Spectra-Without-Windows/tree/f42142b0c36bddc96ae270457016451e0429c0d4/bk/data",text(fill:sea,bi("双谱发布目录","Bispectra"))) · #dossier]
