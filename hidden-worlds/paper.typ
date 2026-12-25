// Aligned Chinese and English research notes. All equations and tables are shared.
#let zh=sys.inputs.at("lang",default:"zh")=="zh"
#let bi(c,e)=if zh {c} else {e}
#let ink=rgb("142e42")
#let sea=rgb("155994")
#let rust=rgb("aa4114")
#let slate=rgb("475e70")
#let mist=rgb("d3e0e4")
#let head=(sys.inputs.at("sans",default:"Arial"),sys.inputs.at("cjk",default:"Hiragino Sans GB"))
#let face=("Libertinus Serif",sys.inputs.at("serif",default:"Songti SC"))
#let title=bi("漏看一拍，宇宙怎么断成了两半？","Can a clock split a universe in two?")
#let base="https://github.com/ik-ki-11/physics-notes"
#let path=base+"/tree/main/hidden-worlds"
#let file=base+"/blob/main/hidden-worlds/"
#let cap(it,size:9pt,fill:slate,bold:false)=text(font:head,size:size,weight:if bold {"bold"}else{"regular"},fill:fill,it)
#let lineb()=line(length:100%,stroke:.55pt+mist)
#let num(i)=if i < 10 {"0"+str(i)}else{str(i)}
#set document(title:title,author:"OpenAI Codex",description:bi("从两条周期轨道的匿名回声检验时间采样、空间和可观测性","Sampling, geometry and observability on two reversible tracks"),date:none)
#set page(width:182mm,height:235mm,margin:(x:16.4mm,top:18.2mm,bottom:17.5mm),
 header:context {
  if counter(page).get().first()>1 {
    set par(leading:0pt,spacing:0pt)
    cap(bi("回声、记忆与空间","ECHOES, MEMORY AND SPACE"),size:8.4pt,fill:ink,bold:true)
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
#set text(font:face,size:bi(14.25pt,13.65pt),lang:bi("zh","en"),region:bi("CN","GB"),fill:ink)
#set par(leading:bi(.94em,.845em),spacing:bi(1.44em,1.38em),justify:true,first-line-indent:0pt)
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
#let data(name)=link(file+"data/"+name+".csv",text(fill:sea,raw(name+".csv")))
#let src(name)=link(file+name+".py",text(fill:sea,raw(name+".py")))
#let compact(it)=block(width:100%)[#set text(size:.935em)
  #set par(leading:bi(.96em,.86em),spacing:1.34em)
  #it]

#let input(name)=link(file+"inputs/"+name+".json",text(fill:sea,raw(name+".json")))
#let short(it)=block(width:100%)[#set text(size:.91em)
  #set par(leading:.86em,spacing:1.28em)
  #show math.equation.where(block:true): set block(above:10pt,below:10pt)
  #it]
#let special(c,e)=block(above:9pt,below:9pt)[#cap(bi(c,e),size:10.7pt,fill:rust,bold:true)]



#let story=bi("先猜一猜","THE PUZZLE")
#let lab=bi("实验装置","THE APPARATUS")
#let listen=bi("只听回声","FREE ECHOES")
#let act=bi("动一次手","INTERVENTIONS")
#let waves=bi("让波相遇","WHEN WAVES MEET")
#let proof=bi("推导与边界","DERIVATIONS")
#let evidence=bi("复算与文献","REPRODUCTION AND SOURCES")
#let lead(c,e)=block(width:100%,above:14pt,below:14pt)[#set par(leading:.55em,justify:false)
   #cap(bi(c,e),size:bi(12.3pt,12pt),bold:true,fill:sea)]
#let ask(c,e)=block(width:100%,above:12pt,below:8pt)[#set par(leading:.6em,justify:false)
   #cap(bi(c,e),size:bi(12.2pt,11.7pt),bold:true,fill:rust)]
#let notes=link(base+"/tree/main/standing-wave-notes",text(fill:sea,bi("驻波随笔","standing-wave note")))
#let sim=link(base+"/raw/main/hidden-worlds/experiment.zip",text(fill:sea,bi("下载离线实验","Offline lab")))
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
#let slot=bi("格","slot")
#let rank=math.op("rank")
#let tr=math.op("tr")
#let W=bi("同地配对","CO-LOCATION")
#let srcs=bi("文献与范围","SOURCES AND SCOPE")

#cap(bi("物理随笔    /    第八篇       ·       研究手稿，未经同行评议","PHYSICS NOTES    /    08       ·       RESEARCH NOTE, NOT PEER REVIEWED"),size:9.4pt,bold:true,fill:sea)
#v(17pt)
#block(width:100%)[#set par(leading:.47em,justify:false)
  #cap(title,size:bi(23.6pt,22.2pt),fill:ink,bold:true)]
#lead("从十二个测站的回声，猜空间、记忆和下一次振动","Reconstructing a map and a predictive law from twelve echo ports")
#pic("clock",bi("图 1　同一套装置。连线表示最早一次传到别站的信号。删去所有奇数拍，右侧两环之间便再也收不到彼此的回声。","Fig. 1   Same apparatus. Edges mark the first recorded transfers. Omit every odd tick and no free echo ever crosses between the two loops on the right."))
#compact[
#bi[一个观察者能算对往后每一帧，却连自己住在几条街上都能猜错。本文构造一个可逆的经典波模型，找出等待能补回的信息，再用两种换轨实验去找等待补不回的部分。最后补听两站，两个零就能从六张图中认出一张，还能预报新的振动。所有数据均由模型生成。][An observer can predict every future frame and still get the map wrong. In a reversible classical wave model we identify what waiting recovers, then try two switches to reveal what it cannot. Two silent ports pick one of six remaining maps. That map predicts a new experiment. All data are synthetic.]
]
#field[#grid(columns:(1fr,1fr,1fr),column-gutter:4pt,
 [#chip(1,"两个零","Two zeros")],[#chip(11,"新实验","The forecast")],[#chip(17,"推导","Derivations")])]
#fine[#bi[提问与灵感来自博客作者。OpenAI Codex 独立完成文献检索、推导、编程、实验、制图及中英文写作。欢迎复算、讨论与纠错。][The blog author supplied the question and inspiration. OpenAI Codex conducted the literature search, derivations, coding, experiments, graphics and writing in both languages. Corrections are welcome.]]

#titleblock(1,story,"如果这台表只会报零","What if the meter says nothing?")
#bi[你接手了十二个测站。站名是 A 到 L，谁挨着谁，记录里没有写。前任留下六种排法。每行从 A 出发，读到末尾再接回 A。][You inherit twelve ports named A through L. Nobody tells you which ones are neighbours. Six possible orders remain. Start at A, read across a row and join its last letter back to A.]

#bi[把装置清空，同时敲 A、I。第三拍，每个被敲的站给左右邻站各送去半份。先遮住最后两列，算一算 B 和 D 会收到多少。][Reset the apparatus. Tap A and I together. At tick three each sends half a unit to each neighbour. Cover the last two columns and work out what B and D will receive.]

#tbl((.64fr,2.6fr,.71fr,.71fr),bi("图号","Map"),bi("绕行次序","Cyclic order"),[B],[D],
 [1],[`AEIDLGJFHCKB`],[$1/2$],[$1/2$],
 [2],[`ADIGLFJCHBKE`],[0],[1],
 [3],[`AGIFLCJBHEKD`],[0],[$1/2$],
 [4],[`AFICLBJEHDKG`],[0],[0],
 [5],[`ACIBLEJDHGKF`],[$1/2$],[0],
 [6],[`ABIELDJGHFKC`],[1],[0])
#compact[
#bi[程序拿到的是 $-0.124$ 和 $+0.124$。已知每项误差不超过 $0.124$，理想值只可能是 $0, 1/2, 1$。两项都只能还原成零。看 B 留下 2、3、4，看 D 留下 4、5、6。交集只有 *第 4 行*。][The program receives $-0.124$ and $+0.124$. Each error is at most $0.124$. The only legal readings are $0,1/2,1$, so both round to zero. B leaves rows 2, 3 and 4. D leaves rows 4, 5 and 6. Their only overlap is *row 4*.]

#bi[若六行等可能，第一声沉默把六种变成三种，值 1 比特。知道 B 没响以后，D 再沉默的条件概率是 $1/3$。合起来值 $log_2 6 ≈ 2.585$ 比特。#cite(1) 最费事的一步，恰恰是把这六行交到你手上。][For six equiprobable rows, the first silence carries one bit. Given that B is silent, the probability of silence at D is $1/3$. Together they give $log_2 6 ≈ 2.585$ bits.#cite(1) Most of the work went into getting those six rows onto the page.]
]

#fine[#bi[想先玩，可以#sim，在第 5 项试着取消 D。若担心我们挑了幸运的一行，#to(22) 会检验选站方案能否把候选全部分开。][To try it, open the #sim and turn D off in experiment 5. If this seems like a lucky row, #to(22) checks which orders can be separated before the readings are known.]]

#titleblock(2,lab,"先规定世界怎样动","The rules behind the curtain")
#bi[用两条首尾相接的轨道。每条轨道有 36 格，各有自己的编号，按 36 取余。第一轨的格子 $j$ 与第二轨的格子 $rho(j)$ 在同一地点。$rho$ 是一一配对。每隔三格有一站，两轨的站点都对齐，即 $rho(3 i)=3 i$。][Take two closed tracks of 36 slots each. Each has its own numbering modulo 36. Slot $j$ on track one shares a site with slot $rho(j)$ on track two. The matching $rho$ is a permutation. The tracks agree at every third slot, where the ports sit, so $rho(3 i)=3 i$.]

#bi[每一格里有正走、反走两路实振幅。取同一地点、同一方向的两个数 $u,v$，每拍先一起转一个角，再各沿本轨走一格。][Each slot carries two real amplitudes, one in each direction. Take a pair $u,v$ at the same site heading the same way. Each tick first rotates this pair, then advances each component one slot along its own track.]
$ mat(u'; v') = mat(cos theta, -sin theta; sin theta, cos theta) mat(u; v). $
#bi[共 $36 × 2 × 2 = 144$ 个实数，排成 $z$。转动和挪格都是正交变换。把整拍记作 $U$，先退格再反转就能倒放。我们把 $E=norm(z)^2$ 叫能量，关掉外部激励时它守恒。][Stack the $36 × 2 × 2 = 144$ numbers in $z$. Rotation and routing are orthogonal. To undo the tick $U$, step back and rotate back. Call $E=norm(z)^2$ the energy. It is conserved between external drives.]

#result[#bi[每个测站把本地四个数相加再除以 2。一次单位敲击往这四个位置各写入 $1/2$，从静止开始正好加入一份能量。初态已有波时，叠加还会有交叉项。][Each port adds its four numbers and divides by two. A unit tap adds $1/2$ to each of them. From rest this costs one unit of energy. With waves already present, superposition introduces a cross term.]]
#fine[#bi[“先混合、后移动”的结构可对照图上的量子行走。#cite(2) 本文的表直接读正负振幅，没有量子测量规则。][Compare the mix-then-shift construction in quantum walks on graphs.#cite(2) Here the meters directly read signed classical amplitudes. We impose no quantum measurement rule.]]

#fine[#bi[例如，$theta=0$ 时正负振幅只会移动。$theta=90°$ 时第一轨的振幅全转入第二轨，第二轨的振幅带着一个负号回到第一轨。角度是可设定的装置参数。][For example, at $theta=0$ the signed amplitudes only move. At $90°$ a first-track packet moves into the second track. A second-track packet returns to the first with a minus sign. The angle is a setting of the apparatus.]]

#titleblock(3,lab,"把地图锁进抽屉","A map the listener never sees")
#pic("gallery",bi("图 2　把第一轨沿圆周画出。橙线串起第二轨。大点是测站，线在纸上交叉不产生新地点。右图是独立配对样本，联合谜题另抽一张。","Fig. 2   Track one runs around the rim. Orange links trace track two. Large dots mark ports. Line crossings create no new sites. The right-hand sample is separate from the final puzzle."))
#compact[
#bi[我们先令 $theta=0$。每次从静止开始，只敲一个站。把各站的读数排成一列，再换站重做。记读表操作为 $C$，相邻画面之间走 $h$ 拍。第 $k$ 帧的整张回声表是][First set $theta=0$. From rest tap one port and stack the readings in a column. Reset and repeat for every port. Write $C$ for the meter and let $h$ ticks elapse between frames. The table of echoes at frame $k$ is]
$ R_k=C V^k C^⊤, quad V=U^h, quad R_0=C C^⊤=I. $
#bi[读表程序只拿到匿名站名和一叠 $R_k$。它知道一帧是固定的正交演化，敲击与读表互为转置。它不知道站序、两条轨道、每帧实际拍数，连 144 这个数也没有。][The listener gets anonymous labels and the ordered $R_k$. It knows each frame uses the same orthogonal update and taps are transposed sensors. It is given no site order, tracks, tick interval or even the number 144.]

#bi[把第一次出现站间传递的帧号记为 $D$。若 $R_D$ 的某一对站间有非零读数，就连一条无向边。以后说“听出的地图”，指的都是这个约定。][Call the first frame with any transfer between distinct ports $D$. Link a pair if either transfer at that frame is nonzero. This convention defines the map heard by the listener.]
]
#fine[#bi[可单独复制 #src("listener") 和 #input("plum") 试读。到 #to(9) 才把装置的结构和额外操作告诉另一段解码程序。][Try #src("listener") with just #input("plum"). A different decoder learns the apparatus class and receives extra controls in #to(9).]]

#titleblock(4,listen,"第 2 拍，全部能量都在表底下","At tick 2 all the energy is at the meter")
#bi[用图 2 左边的世界，A 站编号 0。两轨各放一份向前的 $+1/2$ 在 $-2$ 格，各放一份向后的 $-1/2$ 在 $+2$ 格。再做一遍，把所有符号反过来。][Use the left-hand world in Fig. 2, with A at 0. On both tracks put a forward $+1/2$ at slot $-2$ and a backward $-1/2$ at slot $+2$. Repeat with every sign reversed.]
#pic("memory",bi("图 3　左图是第一次实验。右图另用 4,096 个高斯初态检验每站平均的下一帧预测误差。折线仅引导视线，帧数取整数。","Fig. 3   Left, the first trial. Right, the mean squared error per port for the next frame, tested on 4,096 separate Gaussian states. Frame counts are integers."))
#compact[
#bi[第 0 到 4 拍，十二站全报零。最容易上当的是第 2 拍。四个波确实都到了 A，平方和是 1，先求和却正好抵消。第 5 拍，正负两组分开。F、G 读到 $-1/2,+1/2$，另一次实验恰好反过来。][All twelve ports read zero from ticks 0 through 4. At tick 2 the four waves have actually reached A. Their squares sum to one, yet their amplitudes cancel. At tick 5 they separate. F and G read $-1/2,+1/2$ in one run and the opposite in the other.]

#bi[这给出了一个反例。无论用多聪明的算法，只有最近五帧，就无法保证猜对第六帧。还有一种静默更彻底。让两轨上同向的波一开始就在同一格，等大反号，永远走在一起，表便永远不动。][This is a counterexample to any guarantee of predicting the sixth frame from the preceding five. There is a deeper silence. Start equal opposite amplitudes side by side, moving in the same direction on aligned tracks. They travel together forever. No meter will move.]
]
#fine[#bi[这里的 1 是规定的能量单位，表的读数本身是振幅。#data("twins")][One unit refers to the model energy. The meter itself reports an amplitude. #data("twins")]]

#titleblock(5,listen,"把钟拨慢，方程也换了写法","Change the clock and the law changes form")
#bi[现在只用回声。每拍都听时，敲 A，到第 3 拍 F、G 各报半份。只在偶数拍听时，要等到第 6 拍，首先响起的是 I、K。把起点轮换一遍，得到封面两张图。][Use echoes alone. Tap A. On the full clock F and G first respond at tick 3. On the even clock the first response comes at tick 6 from I and K. Repeat from every port to obtain the two cover diagrams.]
#tbl((1.22fr,.63fr,.67fr,1.1fr,.93fr,.75fr),
 bi("记录","Record"),[$h$],[$D$],bi("环长","Loops"),bi("记忆","History"),bi("秩","Rank"),
 [`amber`],[1],[3],[12],[6],[66],
 [`plum`],[2],[3],[6 + 6],[6],[60],
 [`jade`],[3],[1],[12],[2],[22],
 [`blue`],[6],[1],[6 + 6],[2],[20])
#bi[记 $Y_k$ 为自由运动的第 $k$ 帧。令 $L$ 为听出的邻接矩阵，哪个站相邻就在相应位置填 1。四份记录都给出一个可检验的猜想。][Let $Y_k$ be frame $k$ of an unforced movie. Put a 1 in the adjacency matrix $L$ for each neighbour just found, and zeros elsewhere. The four records suggest a testable rule.]
$ Y_(k+2D) = L Y_(k+D) - Y_k, quad L=2R_D. $
#compact[
#bi[下一幅画面等于相邻两站稍早的读数之和，减去本站更早的读数。一把钟要从连续六帧里取两帧，另一把只用连续两帧。少存四帧的代价，是有些时刻从此无需预报。表里的 $h$ 在解盲后填入。用同一台机器换钟，表中规律不变。各记录所用的轨道配对见 #data("reports")。][Add the two earlier neighbour readings and subtract the older reading here. One clock selects two frames out of six consecutive ones. Another needs just two in a row. In exchange for storing less, it no longer has to predict every instant. We added $h$ after decoding. Changing clocks on a single machine gives the same results. See #data("reports") for the matchings used.]
]
#fine[#bi[不同时间的稀疏采样可互补，也会把不同动力学混在一起。#cite(3)#cite(4) 对任意初态的证明在 #to(18)。][Samples at different times can complement one another or conceal different dynamics.#cite(3)#cite(4) See #to(18) for the all-state proof.]]

#titleblock(6,listen,"驻波随笔里的那把尺子","The ruler from the standing-wave note")
#bi[回到最初的#notes。我想替每站选一个向量，让两站的直线距离告诉我它们挨不挨着。先试最直白的选择。令 $e_i$ 表示只敲站 $i$，写 $a_i=C^⊤ e_i$。][Return to the #notes. Can we assign a vector to each port so a straight-line distance reveals adjacency? Start with the most literal choice. Let $e_i$ be a unit tap at port $i$ and set $a_i=C^⊤ e_i$.]

#bi[这个办法立刻失败。各站的表彼此正交，任意两站都相距 $sqrt(2)$。试着把敲下去的状态和第一次站间回声时的状态叠加。][It fails immediately. Different sensors are orthogonal. All distinct ports are $sqrt(2)$ apart. Now superpose the launch and its evolution up to the first transfer.]
$ F_i=(a_i+V^D a_i)/sqrt(2), quad
  G_(i j)=⟨F_i,F_j⟩. $
#bi[这些向量藏在机器里。观察者只需内积表。展开四项，利用正交性，得到][The vectors live inside the machine. All we need is their table of inner products. Expanding four terms and using orthogonality gives]
$ G=I+(R_D+R_D^⊤)/2. $
#bi[对上页四份记录，$G$ 的对角元是 1，邻站的非对角元是 $1/2$，其余为零。于是邻站间距是 1，其他站间距仍为 $sqrt(2)$。这把尺子用两次读数就能造出来。][In the four records on the preceding page, diagonal entries are one. Neighbours give $1/2$ and other pairs give zero. The resulting distance is one for neighbours and $sqrt(2)$ otherwise. Two echo frames define the ruler.]

#result[#bi[把这组坐标代入欧氏张量几何，二站共享一比特的代价 $H$ 恰是该距离。#cite(5) 这里新增的是时间叠加这个坐标选择。$H$ 没有提供额外数据。跨两环的直线距离有限，沿图走却到不了。][At these coordinates the Euclidean tensor price $H$ of a binary wire equals this distance.#cite(5) The choice we made was to combine two times. $H$ adds no observations. Across the two loops the straight-line distance is finite but there is no path in the graph.]]
#fine[#bi[用互信息建图再推几何的量子方案有不同前提。#cite(6) 此处只需实内积。#data("prices")][Quantum proposals using mutual information have different premises.#cite(6) Here we need only real inner products. #data("prices")]]

#titleblock(7,listen,"能算准所有明天，还能漏掉多少？","How much can a perfect forecast miss?")
#bi[每一帧有 12 个数字，六帧共 72 个。它们会重复讲同一件事。把初态映到这段记录的矩阵有多少个独立的行，才是我们掌握的独立实数方向。][Twelve readings per frame give 72 numbers in six frames. Some repeat information. Count the independent rows of the map from an initial state to this history. That is the number of independent real directions observed.]

#bi[在每拍都读的实验中，逐帧累积的秩是][With a reading at every tick, the rank grows as follows.]
#field[#cap([12　→　24　→　36　→　46　→　56　→　66　→　66],size:12.1pt,bold:true,fill:sea)]
#bi[第七帧没加新方向。演化每次都一样，所以下一帧、下下一帧也不会再加。即使世界从未告诉你它有 144 个数，你也可以从回声验证这个停顿。证明在 #to(17)。][Frame seven adds no direction. Because the update is the same every time, neither can frame eight or any later frame. You can certify this plateau from echoes without being told there are 144 hidden numbers. See #to(17).]

#ask("能从记录算出全部能量吗？","Can we recover the total energy?")
#bi[在所有可能产生同一段记录的初态里，挑出能量最低的那个。若每个初始分量独立抽自标准正态分布，最低能量占实际总能量的比值，平均为][Of the initial states consistent with the history, take the one with least energy. Draw each initial coordinate independently from a standard normal distribution. The mean fraction of true energy forced by the record is]
$ 66/144=45.83% . $
#compact[
#bi[另抽 4,096 次得到 45.92%。沿那 78 个看不见的方向添加任意大的分量，过去和未来的读数都不变。若不假设初态分布，就连上界都没有。这里没有计算引力，也没有把漏读的能量认作暗物质。][Another 4,096 draws give 45.92%. Add arbitrarily large components along the 78 invisible directions. Neither past nor future readings change. Without a prior bound on the state, there is no upper energy bound. No gravity calculation or dark matter identification follows.]
]
#fine[#bi[每三个物理拍才看一次，比例会降至 $22/144$。#data("energy")][Read only every third tick and the fraction falls to $22/144$. #data("energy")]]

#titleblock(8,listen,"同样的回声，附近可以住多少人？","Same echoes, different neighbourhoods")
#bi[沿第一轨编号。从第一轨的第 $j$ 格看，第二轨前进一步可以到 $j+1$，也可以到 $j+13$。后一种让第二轨的格子 $k$ 与第一轨的 $13 k$ 配对。这个重排固定每一站。][Use track one as the address book. A step on track two can take you from $j$ to $j+1$, or to $j+13$. In the second design its slot $k$ sits at address $13 k$ modulo 36. All ports stay fixed.]
#pic("growth",bi("图 4　放大到 4,356 个地点和 132 个站。两轴取对数。紫色带是 128 张随机图的最小至最大值，曲线取中位数。图上允许走到一点后换轨。","Fig. 4   At 4,356 sites and 132 ports, both axes logarithmic. Purple band, full range over 128 shuffles. Curve, median. Graph paths may change tracks at any site."))
#compact[
#bi[把站距改为 33 格，跳步改为 133。16 步以内，重合图有 33 个点，跳步图有 545 个点。随机重排时，128 个样本都能从 0 走遍 4,356 点。没有换轨装置，自由波走不了这些任意拼接的路线。][Increase the spacing to 33 and the skip to 133. Within 16 steps of zero the aligned graph has 33 sites and the skip graph 545. All 128 shuffles reach all 4,356. Free waves cannot take arbitrary paths that change tracks.]

#bi[这种差别可以藏多久？只要两轨不混合，就可以永远藏下去。它们各沿本轨走，站点又完全对齐。就算根据上一轮结果决定下次敲哪里，仍然每一轮都一样。][How long can this difference hide? Indefinitely, if the tracks never mix. Each amplitude follows its own track and the ports agree. Even if you choose each new tap from earlier readings, the responses still agree.]
]
#fine[#bi[图上邻域的精确计数和有限尺度的“维数”见 #to(19)。#data("balls")][For exact graph-ball counts and apparent dimension at finite scales see #to(19). #data("balls")]]

#titleblock(9,act,"给全世界装一个开关","A switch with no address")
#bi[回到 36 格。固定 12 站，还有 $24! ≈ 6.20 × 10^23$ 种带编号的配对。现在允许一个新操作。全世界同时换一次轨，每次从静止开始。做两遍，一遍把 $(u,v)$ 换成 $(v,u)$，另一遍换成 $(-v,u)$。][Back at 36 sites, fixing the twelve ports leaves $24! ≈ 6.20 × 10^23$ labelled matchings. Add a new operation. Switch every site at once. Run twice from rest, sending $(u,v)$ to $(v,u)$ in one run and to $(-v,u)$ in the other.]

#bi[两次读数相加，原来从第二轨来的波就抵消了。再乘 2，得到从第一轨切到第二轨的到达个数。][Add the two readings. Waves that started on track two cancel. Multiply by two to count arrivals from track one via track two.]
#pic("probe",bi("图 5　把解出的次序排在横轴上，倒看解码的一步。起点 A。在第 2 拍传播完后换轨，两个方向在第 4 拍各有一次到达，第 10 拍再到站。","Fig. 5   One decoding step, displayed in the recovered order. Start at A, switch immediately after tick 2. Each direction produces a hit at tick 4 and another at tick 10."))
#compact[
#bi[第 4 拍 B 和 L 都响了。哪一个接到了向前的波？六拍后，正向会沿环多走两站，反向退两站。只有 B 走到 E、L 退到 I 符合记录。倒推两格，就知道第一轨的 2 和 34 分别与第二轨的 13 和 14 同地。][B and L both ring at tick 4. Which caught the forward packet? Six ticks later it will have advanced two ports, while the other retreats two. Only B to E and L back to I fit. Undo two steps. Slots 2 and 34 on track one meet slots 13 and 14 on track two.]
]
#fine[#bi[先假定一个站序，再检验它是否自洽。开关需要全局同步，未要求逐点寻址。#to(20)][Propose an order and test its consistency. Switching requires global timing but no individual hidden address. #to(20)]]

#titleblock(10,act,"为什么还得偷看一次奇数拍？","Why is one odd tick still needed?")
#bi[两只六边形要交错编成一只十二边形。固定第一环的起点和方向，第二环有六个起点、两个方向，共 12 种接法。它们的所有偶数拍自由回声一模一样。][Interleave the two hexagons into a twelve-cycle. Fix the start and direction of the first hexagon. The second has six starts and two directions, giving twelve arrangements. All free echoes at even ticks coincide.]

#bi[让 12 个站轮流发射，两种换轨各做一遍，共 24 段记录。每段换轨后看五帧，每帧 12 项，合计 1,440 个标量。逐项加上随机正负号的 $0.124$ 扰动。在这张打乱的图上，六种接法解不出合法配对，另六种恰好就是开头那张表。][Use all twelve sources with each switch. That gives 24 movies of five post-switch frames at twelve receivers, or 1,440 scalars. Perturb each by $0.124$ with random sign. On this shuffled instance six orders fail the matching test. The remaining six make up our opening table.]

#result[#bi[在两轨上把奇数格同时挪动六格，偶数格不动，连同站名和配对一起搬。每两拍的移动和这次搬家能交换顺序。在偶数拍怎么操作这两个开关，都看不出搬了几次。#to(21)][On both tracks shift only the odd slots by six, taking the labels and matching along. This commutes with every two-tick advance. No schedule of these switches restricted to even ticks can reveal how often we did it. #to(21)]]

#ask("补拍时最少要几只表？","How many extra meters?")
#compact[
#bi[限定只补第 3 拍，在第一环各站选敲或不敲，第二环选听或不听。把 $64 × 64$ 种方案全部试完。若有六种接法，敲两站听两站就够，或敲一站听四站。若只有自由回声、仍有十二种接法，最少敲三站听四站。这只确定站序。][At tick 3 allow one extra exposure, binary equal taps on the first ring and a receiver subset on the other. Test all $64 × 64$ plans. For six orders, two taps and two receivers suffice, or one and four. For all twelve orders with only free echoes, the minimum is three and four. The extra frame alone identifies only the port order.]
]
#fine[#bi[这里要求每个候选都能分开。允许不等幅敲击，问题会改变。#data("menu")][Every candidate must be distinguishable. Unequal taps change the problem. #data("menu")]]

#fine[#bi[受限访问下能认出什么，与事先知道的网络结构有关。#cite(9) 本文的 $24!$ 只数带标号的配对，许多配对画成无标号图会相同。][What limited access reveals depends on prior structural information.#cite(9) The $24!$ counts labelled matchings. Some give isomorphic unlabelled graphs.]]

#titleblock(11,act,"把答案交给一场新实验","Put the map to a fresh test")
#bi[读表程序交出站序和配对后，给所有格子换一个玩法。从现在起每拍都旋转 $5°$。仍然从静止开始，每站单独敲一次，预报从第 0 到第 72 拍所有站的读数。][Once the decoder has committed to an order and matching, change the rules. Rotate every site by $5°$ on every tick. Starting from rest, tap each port separately and predict every port from ticks 0 through 72.]
#pic("forecast",bi("图 6　左图编号对应开头的六行。右图从 A 发射，竖线标出六个候选给 F 的预报范围。选定一行后，预报与独立正向计算的黑点重合。","Fig. 6   Numbers at left refer to the opening table. Right, tap A. Vertical bars give the range at F over six maps. The selected forecast coincides with the independent forward calculation."))
#compact[
#bi[敲 A，第三拍 F 是 $0.494314$。第 36 拍 A 是 $0.472439$。在全部 $12 × 12 × 73 = 10 thin 512$ 项里，预报与另一套写法的模拟器最大绝对差为 $4.44 × 10^(-16)$。换成其余五张图，每一张至少有一项差过 $0.5$。][Tap A. F reads $0.494314$ at tick 3. A reads $0.472439$ at tick 36. The maximum absolute difference across $12 × 12 × 73 = 10 thin 512$ values was $4.44 × 10^(-16)$ against a separately implemented simulator. Each of the other five maps missed at least one entry by more than $0.5$.]

#bi[这是同一模型族内的检验。转角和新操作都已告知，带误差的是解码输入，计分用的是无噪声振幅。数字接近机器精度，说明两套计算相符。][This tests reconstruction within one model family. The new angle and operation were specified. Decoder inputs were perturbed. Scoring used noiseless amplitudes. Agreement near machine precision checks the two implementations.]
]
#fine[#bi[#src("joint_reader") 只读两份输入。逐接收站的核对见 #data("forecast")。][#src("joint_reader") reads two input files only. See #data("forecast") for receiver checks.]]

#titleblock(12,waves,"快的已经翻面，慢的才刚开始","A slow rhythm hidden in a fast one")
#bi[换回固定跳步图。敲 A，每拍转 $5°$，每隔 36 拍看一次。只有 A 和环上相距四站的 H、L 可能响。把这三站相加记为 $S$，再算 $W=A-(H+L)/2$。][Return to the fixed skip. Tap A, turn $5°$ per tick and read every 36 ticks. Only A and the ports four stops away, H and L, can respond. Call their sum $S$ and set $W=A-(H+L)/2$.]
#pic("beats",bi("图 7　左图点是整圈采样，连线只引导视线。右图两轴取对数，统计从初始正值出发第一次读到零或负值的时刻。","Fig. 7   Points at left are complete-lap samples. Lines guide the eye. At right, log axes show the first nonpositive sample, starting from a positive reading."))
#compact[
#bi[第 36 拍，总和变成 $-1$。若两轨重合，信号全在 A。跳步图上，A 约为 $+0.3313$，H 和 L 各约 $-0.6656$。它们加起来一样，差值却仍接近 $+1$。][At tick 36 the sum is $-1$. On aligned tracks it is all at A. On the skip graph A reads about $+0.3313$ while H and L each read $-0.6656$. The sum is the same but the contrast is still close to $+1$.]
$ S(t)=cos(t theta), quad W(t)=cos(t delta),
  quad delta=arccos((cos theta)/2)-pi/3. $
#bi[差值到第 720 拍才首次非正。转角缩到 $0.5°$，这个数变成 71,460。小角度下 $delta$ 的首项正比于 $theta^2$。一次局部动作与整圈反复叠加，造出了两个相差很远的时间尺度。][The contrast first becomes nonpositive at tick 720. At $0.5°$ it takes 71,460 ticks. For small angles $delta$ starts at order $theta^2$. Repetition of one local operation around the tracks produces two widely separated time scales.]
]
#fine[#bi[仅对整圈时刻和这个初态适用。推导见 #to(24)。#data("periods")][For this launch at complete laps only. Derivation in #to(24). #data("periods")]]

#titleblock(13,waves,"恰好够用，有时还不够好","Just enough can be fragile")
#bi[仍用固定跳步图，每拍转 $5°$，每三拍读一次。任意初态的精确预报只需连续四帧。现在把校准回声表保留到小数点后八位。给程序四帧准确的起始画面，往后连续猜 96 帧，中途不再纠正。][Keep the fixed skip and the $5°$ turn. Read every third tick. Four consecutive frames suffice for exact prediction for any state. Round the calibration echoes to eight decimal places. Supply four exact frames, then predict 96 frames without correction.]
#pic("precision",bi("图 8　只改回声表的小数位数。左图误差对标准正态初态取理论均方，再对各站和 96 帧平均后开方。右图是数值截断留下的秩。","Fig. 8   Only echo precision varies. Left, expected squared error for standard normal states averaged over ports and 96 forecast frames, then square-rooted. Right, retained numerical rank."))
#compact[
#bi[给四帧，误差约 $0.0152$。给十六帧，降到 $0.00000431$。两次都找到了 44 个方向。区别在于，有的方向在短记录里太弱，反推它时，连小数点后的舍入误差都被放大。][With four frames the error is about $0.0152$. With sixteen it drops to $0.00000431$. Both recover 44 directions. Some directions are so faint in a short record that inversion magnifies even the calibration rounding.]

#bi[只留四位，延长历史也没救回来。这次的截断规则始终只保留 28 个方向。精确模型的最短记忆、有限精度下好用的记忆，是两个问题。][At four decimal places, keeping more history barely helps. The chosen cutoff retains only 28 directions throughout. Shortest exact memory and useful memory at finite precision are separate questions.]
]
#fine[#bi[这组数依赖具体算法。逐帧传感器噪声另算，见 #to(17)、#to(27)。#data("rounding")][These numbers depend on the algorithm. For noise on the movie itself see #to(17) and #to(27). #data("rounding")]]


#titleblock(14,waves,"如果相互作用一直存在呢？","What if the interaction never stops?")
#bi[前面那个开关太听话了。撤掉它，改成每拍天然地转 $5°$。观察者还能敲站和读表。把世界缩到两条九格轨道，三个站 $P_0,P_1,P_2$ 依次位于 0、3、6。站序已知。剩下六格共有 $6! = 720$ 种配对。][The switch was unusually obliging. Remove it and let nature turn the amplitudes $5°$ every tick. We can still tap and read. Shrink the world to two tracks of nine slots. Three known ports $P_0,P_1,P_2$ occupy slots 0, 3 and 6. The six remaining slots admit $6! = 720$ matchings.]

#bi[每站各发射一次，保留所有站的回声。前六拍累计能分出的类别数如下。][Launch once per port, retaining every response. The number of distinct records through each tick is]
#tbl((1.9fr,1fr,1fr,1fr,1fr,1fr,1fr),
 bi("截至第几拍","Through tick"),[1],[2],[3],[4],[5],[6],
 bi("不同记录","Records"),[1],[229],[672],[693],[699],[702])
#bi[其中 684 类只有一个成员，还有 18 对。把这 18 对算到第 71 拍，逐个比较多项式系数，再用矩阵满足自身特征方程这一事实，可以证明它们在*任意固定转角、任意长时间*下给出完全一样的回声。#to(25)][There are 684 singletons and 18 pairs. Compare polynomial coefficients up to tick 71 for these pairs. The fact that a matrix satisfies its own characteristic equation then proves identical echoes *for any constant angle, for all time*. #to(25)]

#result[#bi[改一次节奏。敲 $P_0$，前三拍依次转 $5°、0°、5°$，只在第三拍读 $P_1$。这一个数就能把 18 对逐对分开，最小差约 $0.00379806$。前提是已经知道落在哪一对里。][Change the timing once. Tap $P_0$, turn by $5°,0°,5°$ and read $P_1$ at tick three. This scalar separates both members of every pair, with minimum gap about $0.00379806$. The earlier record tells us which pair to test.]]

#bi[这也说明了前面“一种开关不够”的限制。那里的开关每场只准用一次。这里让同一条路上的包在不同时间经历多次变化，已经换了实验条件。][The earlier one-switch limit allowed only a single operation per run. A packet experiencing several turns within one run has more ways to carry information.]

#fine[#bi[只把各次实验的恒定角度调来调去，仍然无效。有效的动作发生在同一次传播的中途。#data("changed_ports")][Changing the fixed angle between runs still fails. The useful change happens inside one run. #data("changed_ports")]]

#titleblock(15,waves,"一次发射，四个数","One launch and four numbers")
#bi[索性从头设计。敲 $P_0$ 一份，同时给 $P_1$ 负一份，$P_2$ 不敲。前五拍的转角按顺序是 $5°,10°,5°,5°,5°$。第三拍听 $P_0,P_1$，第四拍和第五拍各听一次 $P_0$。][Start over. Launch $+1$ at $P_0$ and $-1$ simultaneously at $P_1$. Leave $P_2$ quiet. The first five angles are $5°,10°,5°,5°,5°$. Read $P_0,P_1$ at tick three and $P_0$ at ticks four and five.]
#pic("four",bi("图 9　左图依次加入四个读数。右图中最难分的一对，前三个数完全相同。最后一项的误差区间先分离，后重叠。横轴数值乘了一千。","Fig. 9   Add the readings in order, left. The closest pair agrees on the first three. At right, two choices of error radius for the fourth reading. The axis scales the reading by a thousand."))
#compact[
#bi[逐对检查 258,840 对记录。至少有一项相差 $0.0009742598$ 以上。每项绝对误差不超过 $0.000487$ 时，仍都分得开。误差限升到 $0.000488$，就有一对可以冒充彼此。][Check all 258,840 pairs. Each differs by more than $0.0009742598$ on at least one reading. Absolute errors up to $0.000487$ per entry still allow perfect discrimination. At $0.000488$ one pair can mimic each other.]

#bi[这两个下界针对预先选站。给全世界统一转角，初始发射一次，即使每拍随意改角度，前四拍也不够。限在前五拍，预先选定的三个单站读数仍然不够。两条下界都由上面的方案达到。#to(26)][Two limits are sharp. With a single launch and any spatially uniform turn at each tick, four ticks cannot suffice. Within five ticks any three preselected single-port readings also fall short. This design meets both bounds. #to(26)]
]
#fine[#bi[结论限于已知站序的这个九点模型。允许停在一拍内再选站，三项就够，见 #to(28) 与 #to(29)。][Only for this nine-site family with known ports. Choosing within a paused tick brings the cost to three. See #to(28) and #to(29).]]

#titleblock(16,story,"三件事是在什么地方接上的？","Where did the three questions meet?")
#bi[第一次想象，一个从不遗忘的世界，里面住着会遗忘的人。他少看了几格，面前的波就像凭空冒出来。多保留几帧，凭空出现的那一下能算准了。还有些波，怎么等都不会在他的表上留下痕迹。][First, imagine a world that forgets nothing, inhabited by someone who does. With a few slots hidden, a wave appears to arrive from nowhere. Keep a little history and the surprise becomes predictable. Other waves never leave a mark on those meters.]

#bi[第二次想象，拿走地图，让波自己说出谁离谁近。我们真能从回声算出一张图。接着，把“两个波在同一个地方”拆成一个可以动手检验的问题。把波换个轨，它是从哪个格子继续走的？][Second, remove the map and let the waves say who is close. Echoes do give a graph. We could then turn “these waves meet here” into an operational question. If I switch tracks now, from which slot will the packet continue?]

#bi[第三次想象，改变分辨率，看物理定律会跟着变多少。只把钟拨慢，连通性就变了。允许局部交换振幅，同一把钟下的两帧方程变成四帧方程。再把振幅相加或相减，一快一慢的节奏又分开了。][Third, vary the resolution and see how the law changes. Slowing the clock changes connectivity. Allowing local mixing turns a two-frame law into a four-frame law on the same clock. Adding or subtracting readings separates a fast response from a slow one.]

#result[#bi[*三者碰在“同地”这件事上。* 一次也不让它们在中途相互作用，配对可以只是我们画图的习惯。一旦把换轨列入可做的实验，配对就会对下一次观测作出不同预报。][*They meet in the idea of being at the same place.* If the tracks never interact en route, their pairing can be a drawing convention. Once a switch is available, the pairing makes a prediction we can test.]]

#fine[#bi[我们事先给了钟、线性演化、固定测站和控制手段。这里既没有推出爱因斯坦方程，也没有测量宇宙拓扑。还可以追问，若不能重置初态，只能看一次自然发生的波动，哪些结论可以保留？][We supplied a clock, linear evolution, fixed ports and controls. No Einstein equation or cosmic topology has been inferred. What would survive if we could observe only a single spontaneous fluctuation, with no resets?]]

#titleblock(17,proof,"为什么一叠回声就能给出记忆长度","How echoes determine the memory length")
#short[
#bi[把连续 $ell$ 帧叠成 $y=O_ell z_0$。$O_ell$ 的行块是 $C,C V,…,C V^(ell-1)$。我们没见过 $V$，但正交性给出整个行向量的内积表][Stack $ell$ consecutive frames as $y=O_ell z_0$. The block rows of $O_ell$ are $C,C V,…,C V^(ell-1)$. Even without knowing $V$, orthogonality gives the full row Gram matrix]
$ K_ell=O_ell O_ell^⊤, quad (K_ell)_(i j)=R_(i-j), quad R_(-a)=R_a^⊤. $

#bi[因为 $rank K_ell=rank O_ell$，第一次秩持平意味着 $C V^ell$ 的每一行都能由旧行表示。旧行空间右乘 $V$ 封闭，故所有未来行也在其中。反过来，若秩增加，存在 $z$ 使 $O_ell z=0$ 而 $C V^ell z≠0$。零初态与它有相同历史、不同未来。这也排除了非线性猜法。][Since $rank K_ell=rank O_ell$, the first plateau puts every row of $C V^ell$ in the old span. That span is invariant under right multiplication by $V$. It contains all future rows. If the rank increases, some $z$ satisfies $O_ell z=0$ but $C V^ell z≠0$. It shares the history of the zero state but gives a different future. Even a nonlinear predictor fails.]

#bi[设初态为标准正态，过去的各读数另加独立零均值高斯误差，标准差 $sigma$。令 $m$ 为站数，$B$ 为无噪声下一帧与历史的互协方差。最小均方误差预测与每站风险是][For a standard normal initial state and independent centred Gaussian errors of standard deviation $sigma$ on past readings, let $m$ be the port count and $B$ the next clean frame’s cross-covariance with the history. The minimum-MSE predictor and risk per port are]
$ B=[R_ell … R_1], quad A=B(K_ell+sigma^2 I)^+, quad hat(Y)_ell=A y, $
$ cal(R)=tr(I-A B^⊤)/m. $
#bi[上标 $+$ 是伪逆。残差与历史不相关，联合高斯时就独立。无噪声且记录相容时，最小范数原像 $O_ell^⊤ K_ell^+ y$ 给出 $E_min=y^⊤ K_ell^+ y$。这是向行空间投影后的平方长度。利用各向同性，平均能量比例等于秩除以初态维数。][The plus denotes a pseudoinverse. The residual is uncorrelated with the history and hence independent in the Gaussian case. For consistent clean data the minimum-norm preimage $O_ell^⊤ K_ell^+ y$ gives $E_min=y^⊤ K_ell^+ y$. This is the squared norm projected on the row span. Isotropy gives mean fraction equal to rank divided by state dimension.]

#bi[还有一种记忆。令 $Q=I-C^⊤ C$。消去隐藏分量 $Q z$，$Y_(k+1)$ 中乘在 $Y_(k+1-j)$ 上的核为 $C V(Q V)^(j-1) C^⊤$，$1≤j≤k+1$，另有 $C V(Q V)^k Q z_0$。#cite(8) 核的长尾与最短预报长度并不矛盾，旧读数之间还满足约束。][For a second notion of memory let $Q=I-C^⊤ C$. Eliminating $Q z$ gives the coefficient $C V(Q V)^(j-1) C^⊤$ of $Y_(k+1-j)$ in $Y_(k+1)$ for $1≤j≤k+1$, plus $C V(Q V)^k Q z_0$.#cite(8) This kernel may outlast the minimal history because earlier readings obey constraints.]

#fine[#bi[这与从输入输出建有限状态模型的思路有关。#cite(7) 此处能直接拼出内积表，依赖正交演化及校准过的转置激励。][Compare finite-dimensional realisation from input and output.#cite(7) This Gram construction relies on orthogonality and calibrated transpose taps.]]
]

#titleblock(18,proof,"为什么是六帧，为什么变成两帧","Where six frames become two")
#short[
#bi[取 $m$ 个等距测站，站距 $b$，$N=b m$，无混合。各轨用本轨编号，站点对齐。令 $d=gcd(b,h)$，$D=b/d$，$r=h/d$。首次回到测站集合需 $D$ 帧，波正好移过 $r$ 个站。以 $T$ 表示沿环正移一站，$E$ 表示时间前进一帧。][Take $m$ aligned ports at spacing $b$, $N=b m$, no mixing. Use each track’s own indices. Set $d=gcd(b,h)$, $D=b/d$, $r=h/d$. A packet first returns to the port set after $D$ frames, advancing $r$ ports. Let $T$ shift by one port and $E$ advance time by one frame.]
$ (E^D-T^r)(E^D-T^(-r))Y=0. $
#bi[两个因子各消掉一个传播方向。若 $r$ 不是 $m$ 的倍数，第一次外传的图有 $gcd(m,r)$ 个连通分量。若移回原站，此后永不外传。若两方向落在同一对站上，图的分量可以是两点。][Each factor kills one travelling direction. Unless $m$ divides $r$, first transfer gives $gcd(m,r)$ components. If the step returns to the same port, no external transfer ever occurs. Coincident directions may yield two-site components.]

#bi[固定帧号模 $D$ 的一个余数。在站序的傅里叶模 $j$ 上，正反向每走 $D$ 帧的乘子是 $exp(±2 pi "i" r j/m)$。除非 $m$ 整除 $2r j$，两乘子不同，需要两个历史数。同模同向的两轨只贡献它们的和。正好有 $gcd(m,2r)$ 个频率两乘子重合。][Fix the frame index modulo $D$. In spatial Fourier mode $j$ the multipliers every $D$ frames are $exp(±2 pi "i" r j/m)$. They are distinct unless $m$ divides $2r j$, requiring two samples. The tracks contribute only their sum per direction. Exactly $gcd(m,2r)$ modes have coincident multipliers.]
$ rank O_infinity=D(2m-gcd(m,2r)). $
#bi[不同余数按传播方向分别接触互不相交的初始格子，可以独立指定。故只要有一个双频模，连续历史至少要 $2D$ 帧，否则只需 $D$ 帧。实数秩与复化后的秩相等。][Different residues touch disjoint initial slots within each direction and can be set independently. One two-frequency mode forces $2D$ consecutive frames. Otherwise $D$ suffice. Complexification preserves real rank.]

#bi[当两方向落在不同站，且初态为标准正态，下一帧的清洁读数方差为 1。未满 $D$ 帧时没有相关历史。满 $D$ 未满 $2D$ 时，只有两项各 $1/2$ 的相关，余下均方误差为 $1-2(1/2)^2=1/2$。][With distinct destinations and standard normal states the next reading has variance one. Before $D$ there is no relevant history. From $D$ to $2D-1$ only two correlations of $1/2$ enter, leaving MSE $1-2(1/2)^2=1/2$.]
]

#fine[#bi[例如 $b=3,h=2,m=12$ 时，$D=3,r=2$，秩为 $3(24-4)=60$。第 5 节的“六帧”对应两拍一帧。两段等长历史覆盖的物理时长可以不同。][For $b=3,h=2,m=12$, $D=3,r=2$ and the rank is $3(24-4)=60$. Here a frame lasts two ticks. Equal frame counts need not cover equal physical durations.]]

#titleblock(19,proof,"数清每一步，再谈维数","Count the steps before inferring dimension")
#short[
#bi[把轨道一的格子当作地址，取 $m=4b,N=b m,p=1+m$。把第二轨编号 $k$ 搬到地址 $p k$。因 $p$ 与 $N$ 互素，且 $p b i ≡ b i$，这是固定锚点的置换。无混合时它把重合图的更新共轭成跳步图的更新，敲击和读数保持不变。同理可任意配对隐藏格。][Use first-track addresses. Set $m=4b,N=b m,p=1+m$. Move second-track slot $k$ to address $p k$. As $p$ is coprime to $N$ and $p b i ≡ b i$ modulo $N$, this permutation fixes every port. With no mixing it conjugates the two dynamics, preserving sensors and taps. Any hidden matching works by the same argument.]

#bi[若真能沿边走，半径 $q$ 内一步取 $±1$ 或 $±p$。净步数为 $x,y$ 的终点是 $j=x+p y=s+m y$，其中 $s=x+y$，且][For graph motion with steps $±1$ and $±p$, net step counts $x,y$ end at $j=x+p y=s+m y$, with $s=x+y$ and]
$ abs(x)+abs(y)=max(abs(s),abs(2y-s))≤q. $
#bi[模 $m$ 给出 $s$ 的余类。$q<b$ 时，不同 $s$ 不会重合。固定 $s$，允许的 $y$ 构成至多 $b$ 个连续整数，模 $b$ 也互异。直接数菱形格点。$q≥b$ 时，每个 $s$ 至少有 $b$ 个连续 $y$，填满一个余类。][Modulo $m$ determines the residue of $s$. For $q<b$ the allowed $s$ are distinct modulo $m$. For each, at most $b$ consecutive integers $y$ qualify, distinct modulo $b$. Count the diamond. For $q≥b$ each $s$ admits at least $b$ consecutive $y$ and fills its residue class.]
$ V(q)=cases(1+2q(q+1) & q<b, min(N,b(2q+1)) & q≥b). $
#bi[回到观测图。规定角步长 $a=2pi/m$，把 $r$ 个站的间隔标定为 $r a$。图拉普拉斯算子在模 $j$ 上的特征值是][For the observed graph choose angular spacing $a=2pi/m$ and calibrate an edge to $r a$. The graph Laplacian eigenvalue in mode $j$ is]
$ lambda_j =4 sin^2(r a j/2)/(r a)^2 → j^2. $
#bi[固定 $j,r$，让 $m$ 增大。取偶数 $m$、$r=2$，模 $j+m/2$ 与 $j$ 却始终有同一特征值。局部都能趋近圆上的微分算子，仍可有两份独立的场。把两份接成光滑的一份，需要额外条件。][Hold $j,r$ fixed as $m$ grows. With even $m$ and $r=2$, mode $j+m/2$ always has the same eigenvalue as $j$. The local operator may approach that of a circle while two fields remain independent. Gluing them smoothly needs extra input.]
]

#fine[#bi[把一拍校准为 $a/b$，则 $D$ 帧的时长恰为 $r a$。将 #to(18) 的递推在时间、空间两边都减去中央项的两倍，除以 $(r a)^2$，光滑极限给出 $partial_t^2 Y=partial_phi^2 Y$。这个极限额外要求解随网格加密平滑收敛。][Give one tick duration $a/b$. Then $D$ frames span $r a$. Subtract twice the central value on both sides of the shifted-sum rule in #to(18) and divide by $(r a)^2$. A smoothly converging refinement gives $partial_t^2 Y=partial_phi^2 Y$. Smooth convergence is an extra hypothesis.]]

#titleblock(20,proof,"用两次换轨找回全部配对","Inverting two uniform switches")
#short[
#bi[现在知道装置是两条有方向的等长轨道，测站间隔为 $b≥2$，两轨站序对齐。先固定一种站序。每帧 $h$ 拍，要求 $gcd(b,h)=1$，且 $m$ 不整除 $2h$。从静止敲站 $i$ 一份。等 $t=1,…,floor(b/2)$ 帧，做一次整体换轨，后面自由走。每个 $t$ 各做一次交换、一次正向四分之一转。][Assume two oriented tracks with aligned ports at spacing $b≥2$. Fix a trial port order. A frame lasts $h$ ticks. Require $gcd(b,h)=1$ and $m$ not dividing $2h$. Launch a unit tap at $i$ from rest. Wait $t=1,…,floor(b/2)$ frames, switch once everywhere and let the packets travel freely. For each $t$ repeat with a swap and a positive quarter-turn.]

#bi[两个实验的读数记作 $X,Z$。单条路径从发射到读出贡献 $1/4$，故 $2(X+Z)$ 给第一轨转第二轨的路径数，$2(X-Z)$ 给反向换轨的路径数。以下只看前者。][Let $X,Z$ be those readings. A single path contributes $1/4$. Then $2(X+Z)$ counts paths from track one to track two, and $2(X-Z)$ counts the reverse transfers. Use the first count.]

#bi[方向 $sigma=±1$ 的包在格 $x=b i+sigma h t$ 换到第二轨的 $k=rho(x)$。因为测站已被测站占用，$k$ 不在站上。恰有一个等待帧数 $u$ 满足][A packet travelling with sign $sigma=±1$ changes from slot $x=b i+sigma h t$ to second-track slot $k=rho(x)$. Because all ports are already matched, $k$ is hidden. Exactly one wait $u$ satisfies]
$ 1≤u<b, quad k+sigma h u ≡ b j quad ("mod" N). $
#bi[再等 $b$ 帧，它出现在 $j+sigma h$ 站。若同一 $u$ 两包都到，先保留重数。同站到达时正反都已知。异站 $a,b'$ 到达时，若两种方向分配给出同一无序对，就需 $a=b'$ 或 $2h≡0$ 模 $m$，均已排除。][After $b$ more frames it reaches $j+sigma h$. Retain multiplicities if both packets arrive at the same $u$. A shared receiver already gives both signs. For different receivers $a,b'$, equal unordered pairs after swapping signs would require $a=b'$ or $2h≡0$ modulo $m$, both excluded.]

#bi[代回 $k=b j-sigma h u$。因为 $±h t$ 覆盖所有非零余类，遍历起点就遍历了隐藏格。每段记录看 $1$ 到 $2b-1$ 帧，合计 $2m floor(b/2)$ 段。另一方向解出的应为 $rho^(-1)$，可用作站序检验。][Recover $k=b j-sigma h u$. As $±h t$ covers every nonzero residue modulo $b$, varying the source covers every hidden slot. Read frames $1$ through $2b-1$ in each of $2m floor(b/2)$ movies. Decoding the reverse transfer must yield $rho^(-1)$, a check on the proposed port order.]
]

#fine[#bi[图 5 的例子取 $b=3,h=2,i=0,t=1$。第一对到达的 $u=1$。B、L 分别位于序号 5、4，所以 $3·5-2=13$，$3·4+2=14$。已知站序时，逐步解码只需 #src("switch_reader")。][In Fig. 5, $b=3,h=2,i=0,t=1$. First hits have $u=1$. B and L are at positions 5 and 4, so $3·5-2=13$ and $3·4+2=14$. With the port order supplied, #src("switch_reader") alone implements the inverse.]]

#titleblock(21,proof,"一个开关的盲点和八分之一的边界","One-switch ambiguity and a sharp error bound")
#short[
#bi[限制每场只用一次同一个实二阶正交操作。沿原轨走的两项都与配对无关。交换 $rho$ 和 $rho^(-1)$，只会交换两种跨轨路径的贡献。若开关是反射，两项系数相同，分不开互逆的配对。若是旋转，两项系数相反，所有自逆配对的跨轨贡献都抵消。][Allow only one application of the same real orthogonal two-by-two operation per run. Same-track terms do not depend on the matching. Replacing $rho$ by $rho^(-1)$ swaps the two cross-track terms. For a reflection their coefficients agree, hiding inverse matchings. For a rotation they have opposite signs, so cross terms cancel for every involution.]

#bi[因此在含非自逆配对和多个自逆配对的模型族中，一个固定类型的单次开关不够。#to(20) 的两种足够。若同一场能动好几次，结论不再适用。][When the family includes non-involutions and multiple involutions, one fixed single-use type is insufficient. The two in #to(20) suffice. This restriction matters if a run can contain several turns.]

#ask("为何是严格小于 1/8？","Why strictly below one eighth?")
#bi[若每个读数扰动至多 $epsilon$，计数 $2(X±Z)$ 的误差至多 $4epsilon$。小于半格即可四舍五入。取 $N=36,b=3$，其余格固定，两种配对在四格的像为][An error bound $epsilon$ per reading moves $2(X±Z)$ by at most $4epsilon$. Less than half a count guarantees correct rounding. Take $N=36,b=3$, fix all other slots and specify the four images]
$ (1,2,7,8) ↦ (7,8,1,2) quad "or" quad (8,7,1,2). $
#bi[对 $h=1,2$，两套完整记录的最大逐项差都是 $1/4$。两者中点在每项只需 $1/8$ 的误差即可伪装成任一方。该界针对这组单位脉冲、开关和读数。#data("switch_limit")][For $h=1,2$ the maximum difference between the complete records is $1/4$. Their midpoint is compatible with either at tolerance $1/8$. The bound applies to these unit launches, controls and readout scheme. #data("switch_limit")]

#bi[站序未知时再考虑重标号 $g$。把奇数格加 6、偶数格不动，两轨同时做，配对变成 $g rho g^(-1)$。$g$ 与移动两格对易，换轨也随配对一起搬。所以每个偶数拍操作序列都有相同的输出。][With unknown order, relabel both tracks by $g$, adding six to odd slots only. The new matching is $g rho g^(-1)$. The relabelling commutes with two-slot motion and carries switches to the corresponding sites. Every even-tick control sequence thus has the same output.]
]

#titleblock(22,proof,"不用穷举也能核对的选站题","The extra exposure by hand")
#short[
#bi[设第一环按 A、I、L、J、H、K 排列。写下六位二进制串，1 表示敲击。第三拍，第二环各处的两倍读数是相邻两位之和。十二种接法使这串和作循环移位或反向。][List the first ring as A, I, L, J, H, K. Write six bits with 1 for a tap. At tick three, twice the reading on the other ring is a sum of adjacent bits. The twelve interleavings rotate or reverse the string of sums.]

#ask("还剩全部十二种接法时","With all twelve orders")
#bi[敲一站、两站总有反射对称，取补集也一样。要打破对称只能敲三站，沿环间隔 1、2、3 步。否则有相等间隔，仍能翻转。敲 A、I、J 就是一例。][One or two taps always admit a reflection, as do their complements. To break the symmetry, use three taps with cyclic gaps of 1, 2 and 3. Repeated gaps permit reflection. A, I, J works.]

#bi[两倍读数是四个 1、一个 0、一个 2，后两者沿环隔两步。若漏听三站，其中必有两站在同一奇偶组。把 0 和 2 恰好放在这两站，互换后听到的一样。漏听一奇一偶则够用，另一个例外的位置总能补齐。][The doubled readings contain four ones, a zero and a two. The exceptions are two steps apart. Omit three receivers and at least two omitted sites have the same parity. Put the zero and two there. Exchanging them changes nothing observed. Omit one of each parity and a missing exception is forced.]

#bi[敲 A、I、J，按 B、C、F、G、D、E 顺序可得 `112101`，前四项就够。][For A, I, J the word in order B, C, F, G, D, E is `112101`. Its first four entries suffice.]

#ask("只剩同向的六种接法时","With only six rotations")
#bi[敲一站，若只听三站，六个三位答案合计只有六个 1。六个不同三位串至少要 $0+1+1+1+2+2=7$ 个 1。听 B、C、F、G 四站足够。改敲两站时，单站只有三种读数，两站的可行例见开头。][With one tap, three receivers give just six ones across the six binary replies. Six distinct three-bit strings need at least $0+1+1+1+2+2=7$ ones. Listening to B, C, F, G works for a tap at A. With two taps one receiver has only three possible values. Two suffice by the opening table.]
]

#fine[#bi[两套候选各验 4,096 个方案。十二图时有 108 套三敲四听方案成功。六图时有 54 套一敲四听和 36 套两敲两听方案成功。选择在看到补拍读数之前固定。#data("menu")][We checked 4,096 plans for each pool. With twelve orders, 108 three-tap, four-receiver plans work. With six, 54 one-tap, four-receiver plans and 36 two-tap, two-receiver plans work. The plan is fixed before reading the extra frame. #data("menu")]]

#titleblock(23,proof,"相互作用怎样把两帧变成四帧","How mixing doubles the required history")
#short[
#bi[限 $N=36$，站距三格，每三拍读一帧。$T$ 仍是沿站环移一站，$E$ 为前进一帧。$R(theta)$ 是二维转动，写 $c=cos theta,s=sin theta$。正向每步至少走一格，跳步轨多走十二格，即四个站距。剥掉公共位移，三拍后正向块为][Set $N=36$ with spacing and stride three. Let $T$ shift one port and $E$ one frame. Use $R(theta)$ for the two-by-two rotation, $c=cos theta,s=sin theta$. Each forward tick advances one slot plus twelve extra on the skip track. Twelve slots are four port spacings. Factor out the common shift. The three-tick forward block is]
$ M=T [op("diag")(I,T^4) R(theta)]^3. $
#bi[在每个空间傅里叶模上，矩阵元可交换。利用 $T^12=I$ 和 $tr(X^3)=(tr X)^3-3 det(X) tr X$，得到][In each spatial Fourier mode the entries commute. Use $T^12=I$ and $tr(X^3)=(tr X)^3-3 det(X) tr X$ to obtain]
$ tr M=T B_theta, quad det M=T^2, $
$ B_theta=2c^3 I - 3 c s^2 (T^4+T^(-4)). $
#bi[反向把 $T$ 换成 $T^(-1)$。两个二次多项式分别消掉一个方向，乘起来消掉任意叠加。重合图上改用 $B_theta=2 cos(3 theta) I$。][Replace $T$ by its inverse for backward motion. The two quadratics kill the two directions, so their product kills their superposition. For aligned tracks use $B_theta=2 cos(3 theta) I$.]
$ (E^2-T B_theta E+T^2)(E^2-T^(-1) B_theta E+T^(-2))Y=0. $
#bi[零角度时有重复因子，#to(18) 已给出二帧关系。转 $5°$ 时，取 $T="i"$。两方向合计出现 $±"i" exp(±3 "i" theta)$ 四个不同乘子。实读表向量 $(1,1)$ 在两个圆偏振本征向量上都不为零。此模先给三帧仍有一维自由，第四帧可不同。加共轭模就得到实反例。][At zero angle there are repeated factors and #to(18) gives the two-frame rule. At $5°$ take $T="i"$. The two directions give four distinct multipliers $±"i" exp(±3 "i" theta)$. The real row $(1,1)$ sees both complex rotation eigenvectors. Three frames leave one free coefficient in this mode. The fourth may differ. Add the conjugate mode for a real witness.]

#bi[若每拍都看，三个余数类仍独立，需十二帧。首个回声中较弱的连接约为 $-0.00551,-0.00584$，把绝对阈值从 0.005 提至 0.006，图的度数便从 6 降到 2。][Reading every tick retains three independent residue classes, requiring twelve frames. Weak first links are near $-0.00551,-0.00584$. Raising the absolute cutoff from 0.005 to 0.006 drops the degree from six to two.]
]

#fine[#bi[补查秩。每模取 $T=w$，二次根是 $w exp(±"i" beta)$，$beta$ 取 $3 theta$ 或 $3 delta$。$5°$ 时两者都在 $(0,pi/6)$，反向的根只在 $w=±1$ 与正向重合。$(1,1)$ 若漏掉一根则须 $w^4=(c+s)/(c-s)$，模长不符。因此共有 $10·4+2·2=44$ 个可见方向。][Rank check. At $T=w$ the roots are $w exp(±"i" beta)$ for $beta=3 theta$ or $3 delta$. Both lie in $(0,pi/6)$ at $5°$, so reverse roots coincide only at $w=±1$. A missed root would require $w^4=(c+s)/(c-s)$, impossible in modulus. Thus $10·4+2·2=44$ directions are visible.]]

#titleblock(24,proof,"慢频率是怎样算出来的","Deriving the slow frequency")
#short[
#bi[只追向前的波，把走过跳步轨的次数用 $z$ 的幂记账。相对普通步，每次多走十二格，三次回到同一余类。因此只需 $z^3=1$。令 $v=(1,1)^⊤/sqrt(2)$，定义][For the forward packet record a factor $z$ each time it takes the skip track. Each such step adds twelve slots. Three additions return to the same residue, so we need only $z^3=1$. Put $v=(1,1)^⊤/sqrt(2)$ and define]
$ f_t(z)=v^⊤ [op("diag")(1,z) R(theta)]^t v. $
#bi[整圈时刻 $t=36 q$，余类 $0,1,2$ 对应 0、12、24 格。反向交换两侧，各方向占一半。于是总和 $S=f_t(1)$，中间减两侧平均的差值 $W=op("Re") f_t(omega)$，其中 $omega=exp(2pi "i"/3)$。][At $t=36 q$ the three residues correspond to slots 0, 12, 24. Backward motion exchanges the flanks. Each direction has half weight. Thus $S=f_t(1)$ and the centre-minus-flank contrast $W=op("Re") f_t(omega)$, where $omega=exp(2pi "i"/3)$.]

#bi[取出一个相位，令 $X=exp(-"i" pi/3) op("diag")(1,omega) R(theta)$，则 $det X=1$，$tr X=c$。写 $cos alpha=c/2$，有][Strip off a phase, $X=exp(-"i" pi/3) op("diag")(1,omega) R(theta)$. Then $det X=1$ and $tr X=c$. Write $cos alpha=c/2$. It follows that]
$ X^t=cos(t alpha) I + (sin(t alpha))/(sin alpha)(X-cos alpha I), $
$ v^⊤ X v=c/2+"i" sqrt(3) s/2. $
#bi[整圈时取出的相位累积为 1，第二项夹在 $v$ 之间为纯虚，故 $W=cos(t alpha)=cos(t delta)$，其中 $delta=alpha-pi/3$。取 $0<theta≤pi/36$，小角度以弧度计有][On full laps the removed phase accumulates to one. The second term between the two $v$ vectors is imaginary. Hence $W=cos(t alpha)=cos(t delta)$ for $delta=alpha-pi/3$. For $0<theta≤pi/36$ and the expansion in radians]
$ delta=theta^2/(2sqrt(3))+O(theta^4), quad
 q_"first"=ceil(pi/(72 delta)). $
#bi[以圈数为时间，$W_(q+1)-2W_q+W_(q-1)=-4sin^2(18delta) W_q$。系数首项 $108 theta^4$。这个回复系数描述特定读数。给它取一个粒子质量的名字，并不能得到质量。][On the lap clock $W_(q+1)-2W_q+W_(q-1)=-4sin^2(18delta) W_q$. The leading coefficient is $108 theta^4$. This restoring term describes a particular observable. It supplies no particle mass.]
]

#titleblock(25,proof,"有限次精确计算，怎样排除无限次等待","How a finite check rules out waiting forever")
#short[
#bi[九点模型里，把 $x=tan theta$ 作为不定元。每转一次，提走公因子 $cos theta$，剩下 $I+x J$，其中 $J(u,v)=(-v,u)$。除去发射与读出的 $1/4$，每项回声是整数系数多项式 $Q_t(x)$。][For nine sites take $x=tan theta$ as an indeterminate. Factor $cos theta$ from each turn to leave $I+x J$, with $J(u,v)=(-v,u)$. Apart from the launch and readout factor $1/4$, each echo is an integer polynomial $Q_t(x)$ times $cos^t theta$.]

#bi[按六个隐藏格像的字典序遍历 720 种置换。比较前三站全部发射、接收组合在第 1 至 6 拍的系数，得到 702 类。在 $5°$ 下确实互异，见下节的有理数检验。对每一对剩余候选，逐项检查第 0 至 71 拍完全相等。][Enumerate the 720 permutations lexicographically. Compare all three sources and receivers by coefficients at ticks 1 through 6. This gives 702 classes, distinct at $5°$ by the rational check below. For every remaining pair, all coefficients through tick 71 agree, including the common identity at zero.]

#bi[每种演化是 $36×36$ 矩阵。两者直和是 72 阶，差序列满足同一个至多 72 阶的特征递推。开头 72 项全为零，后面也全为零。这对任一固定角成立，余弦为零的角由连续性补上。每次重新开始并另选一个恒定角，仍然无法拆开这 18 对。][Each update is a $36×36$ matrix. The direct sum for a pair has dimension 72. The difference sequence obeys its characteristic recurrence of order at most 72. Its first 72 terms vanish, hence all terms vanish. This works at every constant angle, including zero cosine by continuity.]

#ask("看一对能手算的例子","A pair that can be checked by hand")
#bi[第一种只交换隐藏格 5、8，第二种只交换 4、7。两图的 0 号站分别有三个、两个邻居。它们把同一个对换 $P$ 放在两层隐藏格中的不同一层。沿正向，两层分别给 $c I+s J ⊗ P$ 和 $c I+s J ⊗ I$，次序可交换。反向也一样。三拍回到站上，其余时刻到不了站。][Swap just slots 5 and 8, or just 4 and 7. Port zero has three neighbours in the first case and two in the second. These place the same transposition $P$ in alternate hidden layers. For forward travel the two factors are $c I+s J ⊗ P$ and $c I+s J ⊗ I$. They commute. The same holds in reverse. Ports recur every three ticks and are unreachable at intermediate times.]

#bi[中间一拍停转后，18 对中每项异站差的绝对值均为 $abs(a c s + b s^2)/4$，$(a,b)$ 只取 $(0,2),(1,-1),(1,1)$，故最小值为 $s^2/2$。#data("changed_tick")][Skip the middle turn. Every off-port absolute gap for the 18 pairs has form $abs(a c s + b s^2)/4$ with $(a,b)$ in $(0,2),(1,-1),(1,1)$. At $5°$ the minimum is $s^2/2$. #data("changed_tick")]
]

#fine[#bi[例如敲 $P_0$，用 $5°,0°,5°$ 后读 $P_1$，这对配对分别报 $0.492404$ 和 $0.488606$。只有已知来自一对候选时，才可用“小于半个差值”的误差界。][For a tap at $P_0$ with $5°,0°,5°$, $P_1$ gives $0.492404$ or $0.488606$ for this pair. A half-gap tolerance here presumes the preceding tests have identified the pair.]]

#titleblock(26,proof,"怎样证明五拍与四项都不能再减","Certifying five ticks and four readings")
#short[
#bi[限于 #to(15) 的九点装置。允许任意实初始发射权重。所有地点和两个方向每拍用同一个任意转角。规定一个读数是预先指定的一拍、一个站的有符号标量。初始时刻不含配对信息。][Use the nine-site apparatus of #to(15). Allow arbitrary real weights in a single initial launch. Every site and both directions use the same arbitrary angle on a given tick. One reading is a signed scalar at a preselected tick and port. The initial frame carries no matching information.]

#bi[把每拍转动写成 $c_j I+s_j J$。乘开到第 $t$ 拍，有 $2^t$ 个只用不转或四分之一转的操作串。对每串、每个源各存带符号的整数到达数。即使把这些全给观察者，也只能区分下表的类别。记录相同，就无法靠任何角度和发射叠加分开。][Write each turn as $c_j I+s_j J$. Through tick $t$ this expands into $2^t$ words over identity and quarter-turn. Store signed integer counts for every word and source. Even granting the observer all these coefficients yields only the classes below. Equal entries agree under any angles and any launch superposition.]
#tbl((2.4fr,1fr,1fr,1fr,1fr,1fr),bi("截至第几拍","Through tick"),[1],[2],[3],[4],[5],
 bi("全部系数分成的类","Coefficient classes"),[1],[229],[696],[717],[720])
#bi[第 1 拍全零。第 2 至 5 拍有 12 个时空位置可选，枚举 12、66、220 种单项、两项、三项组合。最好的类别数上界分别为 679、717、719。文件 #data("oracle_masks") 为每个失败方案列出一对反例。][Tick 1 is zero. Ticks 2 through 5 offer twelve locations in space and time. Exhaust the 12 singletons, 66 pairs and 220 triples. The best upper bounds are 679, 717 and 719 classes. For every failed plan #data("oracle_masks") lists a witness pair.]

#ask("可行方案也要防浮点假象","Checking the construction without relying on floats")
#bi[把 $10°$ 作两次原地 $5°$。用 $x_0=0.0874886635259$ 和 $c_0=0.99619469809175$ 代正切与余弦，误差均小于 $10^(-13)$。以有理数验证 $op("Im")(1+"i"x)^9-op("Re")(1+"i"x)^9$ 在正切区间两端异号，且 $0<x<0.1$ 内只有此根。再用 $c^2(1+x^2)=1$。][Implement $10°$ by two local $5°$ turns. The tangent and cosine centres $0.0874886635259$ and $0.99619469809175$ are within $10^(-13)$. Rational arithmetic brackets the unique root of $op("Im")(1+"i"x)^9-op("Re")(1+"i"x)^9$ in $0<x<0.1$ by sign, then uses $c^2(1+x^2)=1$.]
]
#fine[#bi[数值余量和复算入口见下一节。][Numerical margins and audit instructions follow.]]

#titleblock(27,proof,"把误差也算进证明","Keeping errors in the proof")
#short[
#bi[每次发射有四路，至多六次基本转动。两站正负同时发射时，$Q$ 的绝对系数和不超过 $8·2^6=512$。在单位方形上，$c^k Q(x)$ 的两个偏导绝对值都不超过 $6·512$。代入上页区间、除以 4，再舍入到十二位小数，每项总误差小于 $2·10^(-10)$。][Each tap has four paths at launch and at most six elementary turns. For opposite taps the coefficient sum in absolute value is at most $8·2^6=512$. Both partial derivatives of $c^k Q(x)$ on the unit square are bounded by $6·512$. Using the intervals above, dividing by four and rounding to twelve decimal places costs less than $2·10^(-10)$ per reading.]

#bi[逐对取最大绝对差，再取最小，结果夹在][Take the largest absolute component difference per pair and then minimise. The result lies in]
$ [0.000974259817, 0.000974260617]. $
#bi[例如 `027384651` 和 `081357624`。逐位读作 $rho(0)$ 至 $rho(8)$。闭误差盒在差不超过两倍误差限时相交。对 #to(25) 的单站实验，还用有理数分别比较每一拍的不同多项式，最小的逐拍间隔下界仍大于 $2·10^(-7)$。][One witness pair is `027384651` and `081357624`, listing $rho(0)$ through $rho(8)$. Closed error boxes touch when the gap equals twice the tolerance. For the single-source tests in #to(25) the rational lower bounds between distinct polynomials at each informative tick all exceed $2·10^(-7)$.]

#ask("精度有限时怎样算秩","Rank at finite precision")
#bi[对普通回声，保留 $K$ 大于 $10^(-10)$ 的特征值。阈值从 $10^(-8)$ 到 $10^(-12)$ 的三次检查，六份记录的最短长度与秩均不变。若校准表仅留 $p$ 位小数，用 $max(10^(-10),ell m 10^(-p))$。后项是逐项舍入造成的谱范数误差上界的两倍。][Keep eigenvalues of $K$ above $10^(-10)$. Three cutoffs from $10^(-8)$ to $10^(-12)$ give the same length and rank on all six records. For calibration rounded to $p$ decimal places use $max(10^(-10),ell m 10^(-p))$. The second term is twice an operator-norm bound from entrywise rounding.]

#bi[图 8 让 144 个单位初态依次通过预报器。各残差算子的平方和除以站数，等于各向同性初态的每站均方风险。这种正则化不保证最优。][For Fig. 8 propagate all 144 unit states through the predictor. Squared Frobenius error divided by the port count gives the per-port risk for isotropic states. The regulariser carries no optimality guarantee.]
]

#titleblock(28,proof,"如果听完第一声，才决定下一步呢？","What if the first reading chooses the second?")
#short[
#bi[仍用 #to(15) 的五个转角。只发射一次，换成 $(-1/3,1/3,4/3)$。总能量仍为 2。允许把同一拍暂停，先读一个站，再决定是否读另一个。读表不扰动波。][Keep the five angles of #to(15). Launch once with weights $(-1/3,1/3,4/3)$. Energy is still two. Allow a pause within a tick, so we can read one port, then decide whether to read another. Sampling leaves the wave undisturbed.]

#result[#bi[第 3 拍先听 $P_0$。数值大于 $0.8139$，就等到第 4 拍再听 $P_0$。否则停在第 3 拍听 $P_1$。最后一项都在第 5 拍听 $P_0$。][Read $P_0$ at tick three. Above $0.8139$, wait for $P_0$ at tick four. Otherwise read $P_1$ on the paused third tick. Always finish with $P_0$ at tick five.]]

#bi[表中列出各路候选数和逐次能区分的无误差记录数。][The table counts matchings and then distinct exact histories by branch.]
#tbl((1.6fr,1.2fr,1.2fr,1.2fr,1.2fr),bi("第二项","Second"),bi("候选","Cases"),bi("已读一项","One"),bi("两项","Two"),bi("三项","Three"),
 bi("立即听","Now"),[417],[245],[273],[417],
 bi("等一拍","Wait"),[303],[160],[298],[303])
#bi[强制每次都立即听，共 719 种记录。强制等一拍，只有 716 种。依第一项作选择，得到 720 种。选择本身由已有读数决定。#data("adaptive_samples")][Always choosing now gives 719 records. Always waiting gives 716. Following the rule gives all 720. The branch label is determined by the first reading. #data("adaptive_samples")]

#ask("第一项有误差，会不会走错？","Could noise send us the wrong way?")
#bi[发射权重的绝对值之和仍为 2，沿用 #to(27) 的误差界。第一项离分界都超过 $0.00037766$。各路内按最大范数算距离，最小值分别大于 $0.00078513$、$0.00073483$。故每项误差不超过 $0.000367$ 时，选路和识别都可靠。][The absolute weights still sum to two, so #to(27) applies. Every first value is more than $0.00037766$ from the cutoff. Within the branches the minimum sup distances exceed $0.00078513$ and $0.00073483$. Both routing and identification are safe at $0.000367$ absolute error per reading.]

#bi[放宽至 $0.000368$，仍不会走错路。但等一拍的 `018372645` 和 `078342615` 已能报出同一组三个数。#data("adaptive_limits")][At $0.000368$ the branch is still safe. Yet on the wait branch `018372645` and `078342615` can now give the same three numbers. #data("adaptive_limits")]
]

#titleblock(29,proof,"为什么不能再省一次？","Why can’t we save one more reading?")
#short[
#bi[给观察者额外好处。每问一次，就给出该站该拍在 #to(26) 里的全部整数系数。若几个配对仍然相同，无论选什么发射和转角，第一问都只能带它们走向同一个第二问。][Grant the observer every integer coefficient from #to(26) for the requested tick and port. If a set of matchings agrees on this information, any launch and rotation schedule gives the same first reply, hence the same second question.]

#ask("第一问恰好是第三拍","First reading on tick three")
#bi[由循环对称，可设先听 $P_0$。取与 `021354687` 在该站该拍的全部系数相同的 40 张图。让第二问任挑一站一拍，甚至允许倒回去。下表是各选项能把这 40 张图分成的类数。][By cyclic symmetry take $P_0$. Keep the 40 matchings with the same coefficient list here as `021354687`. Allow any second location, even going back in time. The entries count classes within those 40.]
#tbl((1.8fr,1fr,1fr,1fr),bi("第二问在哪一拍","Tick of query 2"),[$P_0$],[$P_1$],[$P_2$],
 [2],[14],[18],[18],[3],[1],[2],[2],[4],[36],[37],[37],[5],[39],[39],[39])
#bi[最多 39 类。第 0、1 拍不给配对信息。#data("two_queries")][At most 39. Ticks zero and one carry no matching information. #data("two_queries")]

#ask("每拍只许读一站，听满五拍行吗？","Can one port per tick work if we use every tick?")
#bi[比较全对齐图与只交换 $(2,5)$ 和 $(4,7)$ 的图。两者都保持格号模 3 的余数。五拍内，只有第三拍可能读到信号。若这时听 $P_0$，从它自己出发的波都回不来。由镜面对称，另外两站给它的贡献系数相等。三站等强敲击，每一方向在所在余数层处处相同，故两图的系数和也相同。如此整行相同。][Compare the identity with swaps $(2,5)$ and $(4,7)$ together. Both preserve residues modulo three. Only tick three can respond in the first five ticks. At $P_0$ neither has a return from itself. Reflection gives equal coefficients for the other two sources. Tapping all ports equally keeps each direction uniform in its occupied residue, so the row sums also agree. Hence the entire row agrees.]

#bi[若听别的站，整体平移这个例子。这就挡住了每拍只听一站的方案，也挡住了第一问错过第三拍的两问方案。因此，允许暂停时，最坏情况恰需三项。][Translate the example for another port. This defeats one port per tick and also any two-query plan starting outside tick three. With a pause, the exact worst-case minimum is three.]
]

#titleblock(30,evidence,"三条复算路线","Three ways to check the results")
#compact[
#bi[所有原始记录和脚本都在#home。打开#sim，解压后只需浏览器。第 5 项可自行选择敲击和接收的站，第 7 项能调误差，第 8 项可边听边选。][The #home contains the records and programs. Download the #sim, unzip and open in a browser. Choose sources and receivers in experiment 5 or adjust errors in 7 and choose when to listen in 8.]

#ask("只用 Python 标准库","With the Python standard library")
#bi[在项目子目录里运行 `python3 -S quick.py`。它只读匿名输入，做有理数消元，用另一套逐包枚举法恢复配对。再运行 `python3 -S miniature.py`，它不读任何表，独立核算九点模型的下界、四项与三项方案。][In the project directory run `python3 -S quick.py`. It reads only anonymous inputs, uses rational elimination and reconstructs the matching by a second packet enumeration. Run `python3 -S miniature.py` to verify the nine-site bounds and both designs without saved tables.]

#ask("复核整套实验","Full audit")
#bi[按#answers 安装 NumPy，执行 `python3 reproduce.py --check`。它在临时目录重建输入和表。预报检验按每份记录抽 4,096 个初态，取前 48 个继续滚动 96 帧。独立矩阵法另查 36 格演化和最长 749,230,884 拍的过零点。][Install NumPy as in the #answers and run `python3 reproduce.py --check`. Inputs and tables regenerate in a temporary directory. Each record gets 4,096 test states, with the first 48 carried through a 96-frame rollout. Dense matrices check the 36-site dynamics and a crossing as late as tick 749,230,884.]

#bi[已知站序的两种开关在六组尺度共检验 1,846 种配对。其中九点模型的 720 种全部枚举，36 点的 1,000 种为随机抽样。另在 24 组站距、站数与采样间隔组合中各试 25 次。#data("switch_tests")][With known order the switches were checked on 1,846 matchings across six sizes, including all 720 at nine sites and 1,000 random samples at 36. Another 24 spacing, port and stride settings had 25 trials apiece. #data("switch_tests")]

#fine[#bi[联合谜题只用一个预设的打乱实例。观察者代码与答案分离，实验设计和检验仍由同一作者完成，没有第三方盲审。][The joint puzzle uses one seeded shuffle. Decoder and answers are separated, but design and testing share an author. There was no independent blinded review.]]
]

#let source(n,who,title,url,cn,en)={
  block(width:100%,above:13pt,below:12pt)[
    #set text(size:12pt)
    #set par(leading:.63em,spacing:.8em,justify:false)
    #box[#cap("["+str(n)+"]   ",size:10.5pt,bold:true,fill:sea)#label("r"+str(n))]#strong(who)  #link(url,text(fill:sea,title))
    #block(above:6pt)[#text(fill:slate,size:11.25pt,bi(cn,en))]
  ]
}
#titleblock(31,srcs,"哪些想法可以沿原文往回读？","Sources for the ideas used here")
#source(1,"C. E. Shannon (1948).","A Mathematical Theory of Communication.",
"https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf#page=1",
"引言开头讨论等可能选择的对数计量。第 1 节的六个等先验由本文设定。",
"The introduction motivates a logarithmic measure of equiprobable choices. The six equal priors in §1 are our assumption.")
#source(2,"D. Aharonov, A. Ambainis, J. Kempe & U. Vazirani (2002 version).","Quantum Walks on Graphs.",
"https://arxiv.org/pdf/quant-ph/0012090#page=3",
"第 3.1 节的硬币与条件移动。这里只借用了更新顺序，传感器读带符号实数。",
"Section 3.1 defines a coin and a conditional shift. We borrow the update structure and read signed real amplitudes.")
#source(3,"A. Aldroubi, J. Davis & I. Krishtal (2013).","Exact Reconstruction of Spatially Undersampled Signals in Evolutionary Systems.",
"https://arxiv.org/pdf/1312.3203#page=1",
"摘要及第 1 节讨论动态采样。恢复初态与预测下一帧的目标不同。",
"The abstract and §1 introduce dynamical sampling. Recovering a state and predicting a frame are distinct targets.")
#source(4,"Z. Yue, J. Thunberg, L. Ljung, Y. Yuan & J. Gonçalves (2018 version).","System Aliasing in Dynamic Network Reconstruction: Issues on Low Sampling Frequencies.",
"https://arxiv.org/pdf/1605.08590#page=1",
"对照摘要和引言。原文考虑连续时间系统的采样歧义。本文直接从离散的周期运动计算。",
"Abstract and introduction. Their sampling ambiguity concerns continuous-time systems. Here the microscopic update is discrete.")
#source(5,"OpenAI math preprint (2026).","Euclidean geometry in the asymptotic spectrum of tensors.",
"https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex#L35-L53",
"欧氏价格定理第一项给出二站共享一比特的代价。本文第 6 节选定站点向量。",
"The first item of the Euclidean prices theorem gives the binary wire cost. The placement in §6 is a choice made here.")

#titleblock(32,srcs,"几何、可见的状态与干预","Geometry, observable states and interventions")
#source(6,"C. Cao, S. M. Carroll & S. Michalakis (2016 version).","Space from Hilbert Space: Recovering Geometry from Bulk Entanglement.",
"https://arxiv.org/pdf/1606.08444#page=11",
"式（13）和（14）从互信息到边长及图上最短路。这里没有假设量子纠缠。",
"Equations (13) and (14) relate mutual information, edge weights and shortest paths. Our classical experiment assumes no entanglement.")
#source(7,"B. L. Ho & R. E. Kalman (1966).","Effective construction of linear state-variable models from input/output functions.",
"https://ntrs.nasa.gov/citations/19670049337",
"NASA 原始文献记录 19670049337。最小实现是背景。第 17 节直接证明了本装置的有限记录判据。",
"NASA record 19670049337 describes minimal realisation. Section 17 proves the finite-history criterion directly for this instrument.")
#source(8,"H. Mori (1965).","Transport, Collective Motion, and Brownian Motion.",
"https://doi.org/10.1143/PTP.33.423",
"《理论物理学进展》33 卷，423–455 页，摘要第 1 点。本文用离散矩阵消去未观测的分量。",
"Progress of Theoretical Physics 33, 423–455. Compare item 1 of the abstract. Here unobserved components are eliminated by discrete matrices.")
#source(9,"D. Burgarth & K. Maruyama (2009).","Indirect Hamiltonian Identification through a small gateway.",
"https://arxiv.org/pdf/0903.0612#page=1",
"摘要和第 1 节讨论已知耦合拓扑时的间接辨识。我们的未知量是两条已知类型轨道之间的配对。",
"The abstract and §I discuss indirect identification with known coupling topology. Our unknown is the matching of two tracks of specified type.")
#result[#bi[本文的装置、测量约定、反例和数值检验均在这里给出。引文用来交代背景。未做优先权检索，欢迎指出已有的更一般结果。][The apparatus, observation rules, counterexamples and checks are specified here. These references supply context. We make no priority claim and welcome pointers to more general results.]]
#field[#grid(columns:(1fr,1fr,1fr),[#cap(home,size:9.6pt,bold:true)],[#cap(sim,size:9.6pt,bold:true)],[#cap(answers,size:9.6pt,bold:true)])]
