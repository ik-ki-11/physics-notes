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
#let name = bi("只敲一次，怎么认出 720 张地图？","One knock. Which of 720 maps?")
#let repo = "https://github.com/ik-ki-11/physics-notes"
#let home = repo+"/tree/main/one-knock"
#let files = repo+"/blob/main/one-knock/"
#let txt(body,sz:9.1pt,c:muted,b:false) = text(font:head,size:sz,fill:c,weight:if b {"bold"} else {"regular"},body)
#let num(n) = if n < 10 {"0"+str(n)} else {str(n)}
#let divider() = line(length:100%,stroke:.5pt+rule)
#set document(title:name, author:"OpenAI Codex",date:none,
  description:bi("一次激励下的几何反演、极小极大误判与有限读数","Inferring a matching from a single launch with a finite observation budget"))
#set page(width:182mm,height:235mm,margin:(x:16.4mm,top:18.2mm,bottom:17.8mm),
  header:context {
    if counter(page).get().first()>1 {
      set par(leading:0pt,spacing:0pt)
      txt(bi("只敲一次","ONE KNOCK"),sz:8.6pt,c:ink,b:true)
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
#set text(font:face,fill:ink,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(15.8pt,15.1pt))
#set par(justify:true,leading:bi(.97em,.90em),spacing:bi(1.36em,1.3em))
#show strong: it=>text(font:head,weight:"bold",fill:ink,size:.93em,it.body)
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.82em,fill:blue)
#show math.equation: set text(font:"New Computer Modern Math",size:.994em)
#show math.equation.where(block:true): set block(above:16pt,below:16pt)
#show heading.where(level:1): it=>block(above:0pt,below:20pt,width:100%)[
  #set par(leading:.56em,justify:false)
  #txt(it.body,sz:bi(19.4pt,18.1pt),b:true,c:ink)]
#let sec(n,g,c,e) = {
  pagebreak()
  block(below:7pt)[#txt(num(n)+"     /     "+g,sz:9.3pt,c:blue,b:true)]
  [#heading(level:1,bi(c,e))#label("s"+str(n))]
}
#let to(n) = link(label("s"+str(n)),text(fill:blue,bi("第 "+str(n)+" 节","§"+str(n))))
#let way(n,c,e) = link(label("s"+str(n)),txt(bi(c,e),sz:10.3pt,b:true,c:blue))
#let url(site,c,e) = link(site,text(fill:blue,bi(c,e)))
#let eight = url(repo+"/tree/main/hidden-worlds","《漏看一拍》","Hidden Worlds")
#let nine = url(repo+"/tree/main/quiet-sky","《宇宙只演一次》","Quiet Sky")
#let src(n) = link(files+n+".py",raw(n+".py"))
#let data(n) = link(files+"tables/"+n+".csv",raw(n+".csv"))
#let readme = url(files+"DATA.md","复算说明","reproduction guide")
#let lab = url(repo+"/raw/main/one-knock/experiment.zip","下载离线实验","download the lab")
#let cited(n) = box[#link(label("r"+str(n)))[#text(baseline:-3pt)[#txt("["+str(n)+"]",sz:8pt,c:blue)]]]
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
#let compact(it) = block(width:100%)[
  #set text(size:.978em)
  #set par(leading:bi(.955em,.895em),spacing:1.32em)
  #show math.equation.where(block:true): set block(above:15.5pt,below:15.5pt)
  #it]
#let pic(code,caption,width:100%) = block(width:100%,above:12pt,below:12pt)[
  #align(center)[#image("figures/"+code+bi("-zh.svg","-en.svg"),width:width,alt:caption)]
  #block(above:8pt)[#set par(leading:.48em,justify:false)
    #txt(caption,sz:10pt)]]
#let tab(cols,..cells) = block(width:100%,above:14pt,below:16pt)[
  #set text(size:12.5pt)
  #set par(leading:.48em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
  fill:(x,y)=>if y==0 {rgb("e1eff6")}else if calc.even(y){rgb("f2f6f7")}else{none},
  stroke:none,inset:(x:5pt,y:6.4pt),..cells)]
#let story=bi("一只听筒","ONE MICROPHONE")
#let proof=bi("一拍的极限","ONE TICK")
#let noise=bi("把噪声算进来","NOISY READINGS")
#let source=bi("波源藏起了什么","HIDDEN SOURCES")
#let deep=bi("推导与证书","PROOFS AND CERTIFICATES")
#let last=bi("核对与延伸","CHECKS AND CONNECTIONS")
#let title(c,e) = block(width:100%,below:8pt)[#set par(leading:.5em,justify:false)
    #txt(bi(c,e),sz:bi(27.6pt,26.3pt),b:true,c:ink)]
#let refs=bi("阅读与复算","READING AND REPRODUCTION")
#let ref(i,who,t,url,note)=block(width:100%,above:12pt,below:13pt)[
  #grid(columns:(24pt,1fr),column-gutter:3pt,
    [#txt("["+str(i)+"]",c:blue,b:true,sz:9.8pt)#label("r"+str(i))],
    [#set text(size:14.42pt)
     #set par(leading:.61em,spacing:.57em,justify:false)
     #strong(who) #link(url,text(fill:blue,t)) #linebreak() #text(fill:muted,note)])]

#txt(bi("物理随笔      ·      合成实验，未经同行评议","PHYSICS NOTES      ·      SYNTHETIC EXPERIMENT, NOT PEER REVIEWED"),sz:9.1pt,b:true,c:blue)
#v(17pt)
#title("只敲一次","One knock")

#sub("每两张地图都能分清，为什么还会认错宇宙？","Every pair passes. Can we tell all 720 maps apart?")

#pic("one-step",bi("图 1　每个蓝点是一张地图对两次读数的预报。放大第 211 份合成记录附近的刻度，改动最后一格，最近的地图就换了。","Fig. 1   Each blue point predicts two readings. Zoom in on simulated report 211 and lower its second code by one step. A different map becomes nearest."))

#compact[
#bi[三座测站可以同时敲一下。之后只开一只听筒，听两拍。在这个九点小世界里，我们能算出少读一个数会丢掉什么，也能把达到指定可靠性所需的能量夹到相邻两个整数之间。][Three stations may launch a pulse together. One microphone then takes two readings. In this nine-site world we can say what one fewer reading loses and bracket the energy needed for reliable identification between consecutive integers.]
]

#block(width:100%,fill:rgb("edf4f5"),inset:10pt)[#align(center)[#way(1,"先玩一轮","Try it") #h(1fr) #way(11,"手算一遍","By hand") #h(1fr) #way(16,"抛硬币","Coin toss") #h(1fr) #way(19,"先听再敲","The past") #h(1fr) #way(23,"省几位","Gain bits") #h(1fr) #way(29,"核对证明","Proofs")]]

#fine[#bi[提问与灵感来自博客作者。OpenAI Codex 完成推导、检索、代码、实验、图和双语写作。][The blog author posed the question. OpenAI Codex carried out the analysis, literature search, experiments, code, graphics and bilingual writing.]]

#sec(1,story,"差一格，山谷就换了形状","A different valley, one notch away")
#bi[有人往雾里敲了一下。听筒只开两次。交到你手上的第 211 份记录，只有两个整数。][Someone taps a wall in the fog. The microphone opens twice. All you get in report 211 is a pair of integers.]

$ (12\,632, 18\,835) $

#bi[把两格刻度换回振幅，得到 $(-234.46875,153.21875)$。手里有 720 张地图，每张都预报了一个落点。先挑最近的两张看。][Convert the two codes back to amplitudes to get $(-234.46875,153.21875)$. Each of 720 maps predicts a point. Here are the two nearest.]

#tab((1.27fr,1fr,1fr,.9fr),
  [#bi("地图","Map")],[#bi("第 5 拍","Tick 5")],[#bi("第 6 拍","Tick 6")],[#bi("距离","Distance")],
  [#raw("021384675")],[−233.2073],[155.1682],[2.3220],
  [#raw("081345627")],[−232.6411],[151.6877],[2.3843])
#bi[第一张以 0.0623 的微弱优势赢了。第二个整数减一，振幅就减去 $1/16$。你愿意换答案吗？][The first wins by just 0.0623 in distance. Subtract one from the second code and the amplitude falls by $1/16$. Would you switch?]

#result[#bi[换。第一张是真图。把第二项从 18,835 改成 18,834，解码器就会选中第二张。][Switch. The first is the true map. With 18,834 in the second slot the decoder picks the second map.]]

#fine[#bi[可先 #lab，解压打开 #raw("explore.html")，点第 6 拍旁的减号。这条记录来自 #data("reports")，是整轮结束后挑出的最近一次险胜。][To try it, #lab, unzip, open #raw("explore.html") and tap minus at tick 6. We selected this closest call from #data("reports") after scoring the run.]]

#sec(2,story,"九个地点，为什么有 720 张图？","Why 720 maps of nine sites?")
#bi[想象两条首尾相接的九格轨道。上轨的 $x$ 格和下轨的 $rho(x)$ 格在同一个地点。上轨排好编号，三座测站 $P_0,P_1,P_2$ 在 0、3、6 格，两轨都对齐。剩下六格可以任意配，正好有 $6! = 720$ 种。][Two nine-slot tracks wrap around. Upper slot $x$ and lower slot $rho(x)$ occupy the same physical site. Number the upper track. Stations $P_0,P_1,P_2$ are aligned on both tracks at 0, 3 and 6. The six other slots allow $6! = 720$ matchings.]

#pic("triple",bi("图 2　右边是按第 4 节的发射，在第 5 拍读到的值，已把发射向量归一化。这三张图在第 6 拍给出同一个读数。","Fig. 2   Tick 5 responses for the launch in §4, normalised to unit length. The three matchings give the same reading at tick 6."))
#bi[图号的第一个数字写 $rho(0)$，依次写到 $rho(8)$。两条轨道有标签，正方向有约定。沿哪条轨道走到哪里，是我们要恢复的结构。][A label lists $rho(0)$ through $rho(8)$. Tracks are labelled and the positive direction is fixed. We seek the matching, which tells us where each track leads.]

#fine[#bi[这是 #eight 和 #nine 的装置。图中的配对线不提供额外跳步。它标出允许两股波混合的位置。][This is the apparatus of #eight and #nine. Pairing lines locate mixing sites. They add no extra step.]]

#sec(3,story,"让波动自己做加法","Let the waves add")
#bi[每条轨道有正反两股波。一个地点有四个实振幅，九个地点合成 $z in RR^36$。每拍先把同方向的上、下两股振幅一起转，再各自走一格。][Each track carries two directions. Four real amplitudes per site give a state $z in RR^36$. At each tick first rotate the two tracks within each direction, then advance one slot.]

$ mat(c, -s; s, c), quad c=cos theta=99/101, quad s=sin theta=20/101. $

#bi[若方向 $d=plus.minus 1$，上轨从 $x$ 走到 $x+d$，下轨走到 $rho^(-1)(rho(x)+d)$，都按 9 取余。旋转和移动合成正交矩阵 $U_t$。每拍再把振幅乘 $r=0.97$。][For direction $d=plus.minus 1$, the destinations are $x+d$ above and $rho^(-1)(rho(x)+d)$ below, modulo 9. Rotation and transport form an orthogonal matrix $U_t$. Each tick also multiplies amplitudes by $r=0.97$.]

#bi[听筒把本地四股振幅相加除以二，三个听筒组成 $C$。于是 $C C^top=I_3$。约定在第 0 拍，把三站给出的激励 $u$ 以 $C^top u$ 加进原状态。][Each sensor adds the four local amplitudes and divides by two. Stacking the three sensors gives $C$ with $C C^top=I_3$. At time zero add $C^top u$ to the existing state.]

$ H_k = r^k C U_k dots U_1 C^top, quad E=norm(C^top u)^2=norm(u)^2. $

#result[#bi[一声可以是三站同拍、不同振幅的合奏。能量按注入向量的平方范数计，单位由模型确定。控制转角、等候和读数另计。][One knock may have three different signed amplitudes on the same tick. Energy is the squared norm of the injected pulse in model units. Turn control, waiting and sampling are separate resources.]]

#sec(4,story,"把第 5、6 拍写在纸上","Write down ticks 5 and 6")
#bi[先只比较理想回声。第 0 拍同时从三站发射，第二拍把所有地点的转角加倍，其余拍照旧。只听 $P_0$。][Start with ideal echoes. Launch at all three ports together. Double the global turn on tick 2 alone. Listen only at $P_0$.]

$ u=(1,-2,-1)^top, quad (c_2,s_2)=(9401,3960)/10201. $

#bi[一张地图对应平面上的一个点。只保留横坐标，剩 674 种答案。只保留纵坐标，剩 709 种。同时保留两个坐标，720 张图的点两两不同。][Each map gives a point in the plane. Its first coordinate alone gives 674 distinct answers. The second alone gives 709. All 720 ordered pairs differ.]

#tab((1.1fr,1fr,1fr,1fr),[#bi("读数","Reading")],[#bi("种类","Distinct")],[#bi("最大同答组","Largest tie")],[#bi("最坏错误","Worst error")],
  [#bi("第 5 拍","Tick 5")],[674],[37],[36/37],
  [#bi("第 6 拍","Tick 6")],[709],[3],[2/3],
  [#bi("两拍合用","Both")],[720],[1],[0])
#bi[如何确认这么多点没有重合？把每次旋转的分母提出，余下都是整数。最后把两项通分，检查整数对就行。][How can we be sure? Pull out each rotation denominator and propagate integers. Put the two coordinates over one denominator and compare the integer pairs.]

#fine[#bi[表中在同答组内均匀抽签。#data("code") 保存整数，单位见 #data("compression")。把发射向量归一化后，最近两点只差 $6.1173 times 10^(-5)$。精确唯一离稳定可用还有一段路。][Ties use uniform guesses. See #data("code") and the scale in #data("compression"). After normalising the launch, the nearest gap is just $6.1173 times 10^(-5)$. Exact uniqueness leaves a stability problem.]]

#sec(5,proof,"多等一会儿，一拍能不能够？","Could a single later tick suffice?")
#bi[把限制放宽。任意分配初始振幅。每一拍都能换转角，只要同一拍所有地点和两个方向共用一个角。甚至把那一拍三站的全部响应矩阵交给你。][Allow any initial weights and any sequence of angles, common across space and both directions at each tick. At the chosen tick we can even hand over the full three-by-three impulse response.]

#sub("第一道障碍　36 张图同时沉默","First obstruction · 36 silent maps")
#bi[先选满足 $rho(x) equiv x mod 3$ 的配对。余数为 1 的三格各自乱排，余数为 2 的三格也乱排，一共 $3! times 3! = 36$ 张。每步无论走哪条轨道，地点余数都前进 $d$。][Choose $rho(x) equiv x mod 3$. Permute the three slots of residue 1 and the three of residue 2 separately. This gives $3! times 3! = 36$ maps. On either track the site residue advances by $d$ each step.]

$ x_k equiv d k mod 3. $

#bi[站点的余数都为零。拍数不是 3 的倍数时，从测站出发的每一条路径都错过测站。36 张图交出的整个矩阵都是零。][All stations have residue zero. Unless the tick is a multiple of three, every path launched from a station misses every station. The entire response matrix vanishes for all 36 maps.]

#result[#bi[那就专挑第 3、6、9、12 拍，行吗？第二道障碍正好等在那里。][So listen on ticks 3, 6, 9 or 12. That is exactly where a second obstruction appears.]]

#fine[#bi[这里的“沉默”指脉冲的贡献。若背景仍在，听筒可以很响。][Silence here concerns the pulse. The background may still be loud.]]

#sec(6,proof,"九张图，每三张结成一组","Nine maps in three triples")

#compact[
#bi[取 $a,b in {0,1,2}$。下式的自变量和结果都按 9 取余。][Take $a,b in {0,1,2}$. Reduce the arguments and values modulo 9.]

$ rho_(a b) (3j)=3j, quad rho_(a b) (3j+1)=3j+2+3a, $
$ rho_(a b) (3j+2)=3j+1+3b. $

#bi[固定 $a+b mod 3$，把 $(a,b)$ 换成 $(a+l,b-l)$。新配对是 $rho'(x)=rho(x)+3l x$，并且 $rho(x+3)=rho(x)+3$。][Fix $a+b mod 3$ and replace $(a,b)$ with $(a+l,b-l)$. The new matching obeys $rho'(x)=rho(x)+3l x$, and $rho(x+3)=rho(x)+3$.]

#bi[沿下轨走一步，原来的落点记作 $z$。因为配对翻转余数，$z equiv x-d mod 3$。代入可得][If the old lower-track destination is $z$, then $z equiv x-d mod 3$ because the matching reverses residues. Substitution gives]

$ rho'(z+3l d) equiv rho'(x)+d mod 9. $

#bi[下轨每走一步，落点多移 $3l d$。两种移动都与平移三格交换。固定一条含 $m$ 个下轨步的路径，最终多移 $3l d m$，同时落点余数是 $d(k-2m)$。][Each lower step adds a shift of $3l d$. Both moves commute with translation by three. Along a path with $m$ lower steps the total extra shift is $3l d m$. The final residue is $d(k-2m)$.]

#result[#bi[若 $3 divides k$ 且抵达测站，必有 $3 divides m$。额外平移刚好绕整圈。每条到站路径的终点、换轨次数和符号都不变。三张图的响应矩阵逐项相同。][When $3 divides k$, arrival at a station forces $3 divides m$. The extra shift is a whole number of laps. Every arrival keeps its endpoint, switches and sign. The three matrices agree entry by entry.]]

#bi[这对任意转角序列成立。图 2 画出了 $a+b equiv 0 mod 3$ 的一组。][This holds for every angle sequence. Figure 2 shows the triple with $a+b equiv 0 mod 3$.]
]

#sec(7,proof,"平均答对 99.17%，最难的只靠猜","99.17% on average, a guess on the hard maps")
#bi[一拍至多产生多少种不同的精确答案？非三倍拍，36 张合成一类，至多 685 种。三倍拍，三个三元组各少两个答案，至多 714 种。][How many exact answers fit in a tick? At a nonmultiple, 36 maps collapse to one, leaving at most 685. At a multiple of three each of three triples loses two answers, leaving at most 714.]

#bi[沿用 #to(4) 的操作，只读第 8 或第 12 拍。恰好分别达到两个上界，全部重合见 #data("ties")。等可能时，第 12 拍的平均成功率是 $714/720$。若要照顾每一张，同一组三张图的成功率之和至多为一，至少有一张的成功率不超过三分之一。][The protocol of #to(4) attains the bounds at ticks 8 and 12 respectively. See #data("ties"). Under a uniform prior tick 12 succeeds with probability $714/720$. But within a triple the success probabilities sum to at most one. Someone gets at most one third.]

#sub("把选择时刻也交给抽签","What if we randomise the tick?")
#bi[设以概率 $p$ 选三倍拍。分别在 36 张图和一个三元组内取平均，最坏误判率至少为][Let $p$ be the probability of a multiple of three. Averaging within the 36 maps and within one triple bounds the worst error below by]

$ max((1-p) 35/36, p 2/3). $

#bi[两族互不相交。以 $35/59$ 的概率读第 12 拍，否则读第 8 拍，同答组内均匀猜，恰好把两项打平。][The families are disjoint. Read tick 12 with probability $35/59$, otherwise tick 8, then guess uniformly in a tie. This equalises the two terms.]

#result[#bi[一项理想读数，固定时刻的最小最坏误判率为 $2/3$，随机选时刻为 $70/177 approx 39.55%$。这里抽签独立于真图，解码者知道抽到了哪一拍。][For one noiseless sample the minimax error is $2/3$ at a fixed time and $70/177 approx 39.55%$ with randomised timing. The draw is independent of the map and known to the decoder.]]

#sec(8,proof,"两次取样，能不能只存一个数？","Two samples, one stored number?")
#bi[能。把第 5、6 拍相加，720 个和仍然不同。但单位激励下最近间距从平面上的 $6.1173 times 10^(-5)$ 缩到了数轴上的 $2.7423 times 10^(-7)$。环境噪声也一起加了进来。][Yes. Add ticks 5 and 6. All 720 sums differ. For a unit pulse the closest distance falls from $6.1173 times 10^(-5)$ in the plane to $2.7423 times 10^(-7)$ on the line. The noise adds too.]

#sub("换一种省法","A different economy")
#bi[保持 #to(4) 的第一声，第 1 拍走完再发射一次相同的脉冲。只读第 6 拍。第一声经历了六次旋转，第二声只经历后五次。把两份回声相加，又得到 720 种不同答案。][Keep the first pulse of #to(4). Inject the same pulse again just after tick 1. Sample only tick 6. The first pulse experiences all six turns and the second only the last five. Their combined echo again has 720 distinct values.]

#tab((1.85fr,1fr,1fr,1fr),[#bi("操作","Operation")],[#bi("发射时刻","Launches")],[#bi("取样","Samples")],[#bi("留存","Stored")],
  [#bi("原样存储","Keep both")],[1],[2],[2],
  [#bi("两数相加","Store sum")],[1],[2],[1],
  [#bi("补发一次","Pulse again")],[2],[1],[1])
#bi[三种方案都只谈精确辨认。截至第 5 拍，连两项读数都不能保底，哪怕听完第一项再决定第二项。证明见 #to(29)。][All three statements concern exact identification. Through tick 5, even two samples with an adaptive second choice cannot guarantee success. See #to(29).]

#fine[#bi[若只需传送已经选出的编号，固定长度 10 位足够。9 位仅有 512 个消息，等可能下正确率至多 $512/720$，共享随机数也改变不了这个平均上界。][A decoded label fits in ten fixed bits. Nine bits permit only 512 messages, bounding uniform success by $512/720$ even with shared randomness.]]

#sec(9,noise,"两两都过关，三张呢？","Passing 258,840 binary tests")
#bi[把地图洗匀，随手抽出两张，让你先看。出题人偷偷选一张，按同一份实验方案敲一下。你能设计一个判法，使任意一张为真时，认错的概率都不超过 5% 吗？][Draw two labels and show them to the observer. The examiner secretly picks either map and runs the same physical experiment. Can the observer keep the error at or below 5% for either truth?]

#bi[现在把考题换成三选一。实验没变，噪声没变，只多给了出题人一种选择。][Now show three labels. The instrument and noise stay the same. The examiner has one extra choice.]

#result[#bi[能量给到 $8\,349\,626$。有一次发射，让全部 $binom(720,2)=258\,840$ 道二选一都达到要求。可只要把下面三张放到一起，任何判法都过不了关。][At energy $8\,349\,626$, one launch passes all $binom(720,2)=258\,840$ binary tests. Yet no decision rule passes when given just the three labels below.]]

#align(center)[#raw("071345682")　 #raw("084327651")　 #raw("014327658")]

#bi[若可以重新分配三站振幅，换发射方案呢？下一节限定的整类实验，在这个预算下都不能让 720 张图同时过关。能量再加一，配合合适的判法，就有方案做到了。][What if we redistribute the pulse or change the timing? No design in the next section’s class meets the 720-map requirement at that budget. One more unit and a suitable decoder suffice.]

$ 8\,349\,626 < E_* <= 8\,349\,627. $

#fine[#bi[$E_*$ 是连续能量的门槛。相邻整数说的是证明的精度。两端的差别非常小，不能靠模拟几百次来确认。][Energy varies continuously. The two integers describe the precision of our bracket. A few hundred trials could never settle this difference.]]

#sec(10,noise,"给每张地图同样的保证","The same guarantee for every map")

#compact[
#bi[敲之前波已经在走。令背景 $x_0$ 服从标准的 36 维正态，每拍再加一份全新的波源。读出也有独立噪声。][The world is already ringing. The initial background $x_0$ is standard normal in 36 dimensions. Each tick adds a fresh source. The readout adds independent noise.]

$ z_0=x_0+C^top u, quad z_t=F_t z_(t-1)+xi_t, quad F_t=r U_t, $
$ y_t=C z_t+nu_t, quad xi_t tilde.op cal(N)(0,(1-r^2)I), quad nu_t tilde.op cal(N)(0,0.08^2 I). $

#bi[所有随机输入相互独立。因为 $r^2 I+(1-r^2)I=I$，哪怕中途换角，背景协方差仍是单位阵。每项读数的方差都是 $sigma^2=1.0064$。][All random inputs are independent. Since $r^2 I+(1-r^2)I=I$, even a change of angle keeps the background covariance equal to identity. Each scalar has variance $sigma^2=1.0064$.]

#sub("这笔能量究竟买到什么","What the budget buys")
#bi[一次发射，可选任意实向量。第 1 至 6 拍中至多一拍把全局转角加倍。从这六拍三站中预先选至多两个不同的站时组合，读精确实数。事前没有旧记录。无随机选方案，无临场改动。][One launch with any real weights. At most one doubled global turn on ticks 1–6. Preselect up to two distinct station-time pairs in that window and read real numbers. No history, no randomised design and no feedback.]

#bi[已知传播、噪声与测站。估计器可以任意划分平面，也可以抽签。逐一把每张地图当真，相应误判率的最大值必须不超过 0.05。][Propagation, noise and stations are known. The decoder may use any partition or randomisation. Treat each map in turn as true. The largest error probability must be at most 0.05.]

#fine[#bi[证明从 #to(30) 开始。仅在本节的规则下，我们把预算定到了整数位。][The proof begins in #to(30). The one-unit bracket is specific to these rules.]]
]

#sec(11,noise,"不用电脑，试试 99 和 100","Try 99 and 100 by hand")

#compact[
#bi[先换一组容易手算的三张图。中图 M 两轨对齐，左图 L 只交换 1、2，右图 R 只交换 7、8。取 $u=(0,m,-m)^top$。只把第二拍转角加倍，在第二拍听 $P_0$ 一次。][First try a simpler trio. M is the identity. L swaps only 1 and 2, R only 7 and 8. Use $u=(0,m,-m)^top$. Double the turn on tick 2 alone and read $P_0$ once, at tick 2.]

#bi[在 R，只有 6 号地点发来的正向波能到站。先上后下，或先下后上，两条路径各给 $(c-s)s_2$、$-(c+s)s_2$。乘 $-m r^2/4$。L 是镜像，M 没有回声。][On R only the positive wave from site 6 arrives. Upper then lower gives $(c-s)s_2$, lower then upper gives $-(c+s)s_2$. Multiply their sum by $-m r^2/4$. L reflects R. M has no echo.]

$ (mu_L,mu_M,mu_R)=(-g m,0,g m), quad g=r^2 s s_2 /2. $

#pic("line",bi("图 3　左图阴影是保住左右两张时，中图不得不丢掉的概率。右图三条线分别要求照顾中间、看三张平均、或只做二选一。","Fig. 3   Left, middle probability lost while protecting both ends. Right, the best middle error with ends protected, the best average, and the hardest binary error."))
#bi[取 $m=99$。最难的一对误判约 3.718%，三张等可能时平均最优约 4.957%。若两端各自要保住 95%，中图却至少错 5.436%。][At $m=99$ the hardest pair has 3.718% error. The best uniform average is 4.957%. But retaining 95% at each end costs the middle at least 5.436%.]
]

#sec(12,noise,"中间那张图，向哪边借地方？","Which side can the middle borrow from?")

#compact[
#bi[把读数除以 $sigma$。记标准正态右尾为 $Q$，$z=Phi^(-1)(0.95)$，$d=g m/sigma$。二选一切在相邻中点，误判 $Q(d/2)$。三张等可能按最近点选，两端各有一条错误尾巴，中间有两条，平均是 $4 Q(d/2)/3$。][Divide by $sigma$. Write $Q$ for the standard normal upper tail, $z=Phi^(-1)(0.95)$ and $d=g m/sigma$. Binary bisection costs $Q(d/2)$. For three equal priors, nearest-centre decoding loses one tail at either end and two in the middle. The average is $4 Q(d/2)/3$.]

#bi[左图与中图的密度比从左往右递减。要保住左图 95%，最少挤占中图的办法，是把 $-d+z$ 以左都给左图。否则把更右边的一份左图概率挪到更左，就能少占一点中图。右图同理。][The left-to-middle density ratio decreases from left to right. To keep 95% of L at least cost to M, assign L the tail up to $-d+z$. Moving any assigned mass of L further left costs less M. The right side works symmetrically.]

#result[#bi[若 $d<2z$，相邻的二选一已经过不了关。其余情形两端的判断区互不相交，中图最少要丢 $2 Q(d-z)$。三张同时过关当且仅当 $d>=z+Phi^(-1)(0.975)$。最小整数振幅恰好是 100，此时中图错约 4.99943%。][If $d<2z$, an adjacent pair already fails. Otherwise the two tails are disjoint. M loses at least $2 Q(d-z)$. All three pass exactly when $d>=z+Phi^(-1)(0.975)$. The first integer amplitude is 100, with about 4.99943% middle error.]]

#bi[任意发射也省不了。把三个均值排序，两个标准化间距 $d_1,d_2$ 各至少 $2z$。因 $Q$ 在正轴凸，$Q(d_1-z)+Q(d_2-z)<=0.05$ 迫使平均间距达到同一门槛。固定跨度，$-g u_1,0,-g u_2$ 居中对称最省，最低能量约 19,999.45449。][Other weights cannot save energy here. Sort the means. Both gaps $d_i$ must exceed or equal $2z$. Convexity of $Q$ on positive arguments and $Q(d_1-z)+Q(d_2-z)<=0.05$ force their average to meet the same threshold. For fixed span, centring $-g u_1,0,-g u_2$ symmetrically minimises energy at about 19,999.45449.]
]

#sec(13,noise,"给近邻让一点地方","Making room for close neighbours")
#bi[第 5、6 拍的噪声独立，因为一步走不到另一座站，也回不了原站。把两个坐标都除以 $sigma$，各张图便在平面上撒下一团同样大小的圆形高斯云。][Noise at ticks 5 and 6 is independent. A single step cannot connect two stations or return to its origin. Divide both coordinates by $sigma$. Each map gives a circular Gaussian cloud of the same size.]

#pic("triangle",bi("图 4　只画出上界方案中的三张图，原点移至蓝点。虚线半径为一个标准差。右边把绿色区域往回推，留给蓝、橙两张图更大的判断区。","Fig. 4   Three labels from the upper construction, centred at blue. Dashed radii are one standard deviation. The right rule cedes part of green to the close pair."))

#compact[
#bi[如果只在蓝橙中选，过中垂线就换答案。再放进一张绿图，它也会抢走一部分本来能答对的样本。每一对都有自己的中垂线，三张图却要共用一张分区图。][With blue and orange alone, switch at the bisector. Green now takes samples that previously went to the correct label. Each pair can have its own binary test. All three must share one partition.]

#bi[给候选 $i$ 的分数是 $-norm(Y-m_i)^2/2+b_i$。这里 $m_i$ 是标准化预报。稍微改动常数 $b_i$，就能挪动分界线。完整的 720 张图只给七张加分，见 #to(35)。][Score map $i$ by $-norm(Y-m_i)^2/2+b_i$, with standardised prediction $m_i$. Adjusting $b_i$ shifts the boundaries. Only seven maps receive a bonus in the full decoder. See #to(35).]
]

#sec(14,noise,"把发射器换成三个整数","Three integers for the transmitter")

#compact[
#bi[回到开头的两个整数。我们给能量留出约两成余地，换来容易设定的三站振幅。仍然只加倍第二拍，只在 $P_0$ 听第 5、6 拍。][Return to the two codes on the first page. About one fifth more energy buys convenient launch weights. Double tick 2 alone. Read ticks 5 and 6 at $P_0$.]

$ u=(-1160,2320,-1798)^top, quad E=9\,960\,804. $

#bi[把 $[-1024,1024)$ 均分成 $2^15$ 格，超出范围就停在端点格。第 $j$ 格换回中心值 $(j+1/2)/16-1024$，从零编号。选二维距离最近的预报，精确平手取编号小者。][Divide $[-1024,1024)$ into $2^15$ bins. Saturate outside the range. Decode zero-based bin $j$ at $(j+1/2)/16-1024$. Pick the nearest prediction, breaking exact ties by smaller label.]

#result[#bi[允许每拍的衰减和转角标定误差合计至多 $2 times 10^(-6)$，每张图的误判率仍小于 4.8023%。这个结论包含量化和溢出，具体假设见 #to(36)。][Even with combined attenuation and angular error up to $2 times 10^(-6)$ per tick, each error probability is below 4.8023%. This includes quantisation and overflow under the assumptions of #to(36).]]

#bi[在标定无误的合成实验中，每张图各考一次，互相独立。我们这轮恰好 720 张全对。逐格积分却给出另一个值得记住的数。][At nominal calibration, test each map once, independently. All 720 happened to pass our run. Summing the probabilities of the detector cells gives a different number worth remembering.]

$ P("720/720") approx 0.540665. $

#fine[#bi[这轮用了固定随机种子 20261226。最难的真图是 #raw("081345627")，它自己有约 3.944% 的机会答错。][The seed was 20261226. The hardest truth, #raw("081345627"), has about a 3.944% chance of error.]]
]

#sec(15,noise,"波源也可以合谋","When the sources can cooperate")
#bi[现在保持每个通道的波源强度，允许不同通道一起涨落。每拍仍是独立的高斯输入，协方差为 $(1-r^2)W$。同一世界从很久以前到实验结束都用同一个 $W$。][Keep each source channel’s strength but allow channels to fluctuate together. Ticks remain independent Gaussian draws with covariance $(1-r^2)W$. One fixed $W$ governs each world from the distant past through the experiment.]

$ W ≽ 0, quad W_(i i)=1, quad abs(W_(i j)) <= 0.18 quad (i != j). $

#pic("budgets",bi("图 5　每张图误判率至多 5% 所需的发射能量。第二行只给可行方案。第三行的空心端是严格下界，实心端是构造。","Fig. 5   Energy for at most 5% error per map. The second row is a sufficient design only. On the last row the open end is a strict lower bound and the closed end is achievable."))

#compact[
#bi[须对每张图、每个允许的 $W$ 负责。取理想实数读出，其他预算同 #to(10)。同一套操作下，波源可以把两项读数的方差一起抬高 0.2，仍然不让它们相关。][Protect every map at every admissible $W$. Use ideal readout and the other rules of #to(10). In each surviving design, the sources can add 0.2 to both variances while keeping the readings independent.]

$ 10\,008\,931.64 < E_("corr") <= 15\,000\,000. $

#fine[#bi[这条空隙还没合拢。下界允许不同地图选不同波源，上界的判法事先不知道波源。证明见 #to(42) 至 #to(44)。][This gap remains open. The lower bound can choose a different source for each map. The upper rule never learns the source. See #to(42)–#to(44).]]
]

#sec(16,noise,"发射前抛一次硬币","Toss a coin before the launch")
#bi[回到 #to(10) 的白噪声。地图已经选定。抛一枚与地图无关的公平硬币，正面用一套方案，反面把发射和听筒一起沿环退三格。解码者知道硬币结果。][Return to the white bath of #to(10). The map is fixed. Toss an independent fair coin. On heads use one design. On tails move both launch and microphone three slots back around the rings. Tell the decoder the outcome.]

#pic("coin",bi("图 6　每个点给出同一张图在两种安排下的误判上界。只要点落在斜线以下，两数平均就不超过 5%。许多点在原点附近重合。","Fig. 6   A point gives error bounds for one map on the two branches. Below the diagonal their average is at most 5%. Many points coincide near the origin."))

#compact[
#bi[开头那张 #raw("021384675")，正面误判上界约 9.9912%，反面不到 0.00004%。有的图刚好相反。逐图平均，各张都能守住 5%。每次仍只发射一声、取两个数。][For #raw("021384675") from the opening, heads has a bound near 9.9912% and tails below 0.00004%. Other maps reverse those roles. Average within each map and all meet 5%. Each run still has one launch and two readings.]

$ 5\,409\,774 < E_*^("coin") <= 5\,430\,000. $

#fine[#bi[两面都受同一能量上限约束。若要求看到硬币结果以后仍逐图过关，节省就消失了。证明见 #to(45)。][The same hard cap applies to each branch. Requiring a guarantee conditional on the toss removes the saving. See #to(45).]]
]

#sec(17,source,"连无穷长的录音也不够","Even an endless recording can fail")
#bi[先把地图缩减到两张，收回加倍转角的开关。以后每拍都用同一个 $F=r U$。甲、乙的不同无向边数分别为 13、16，换地名也合不成同一张。][Keep only two maps and remove the double-turn switch. Every tick now uses the same $F=r U$. With 13 and 16 distinct undirected edges respectively, the two maps cannot be mere relabellings.]

$ "A" = #raw("012378645"), quad "B" = #raw("015372648"). $

#bi[甲用独立波源 $W_A=I$。乙用 #nine 给出的相关波源 $W_B$。两边都是零均值平稳高斯过程，读出噪声同前。三站任意时刻组成的任意长录音，概率律完全相同。][A uses $W_A=I$. B uses the correlated source $W_B$ of #nine. Both are centred stationary Gaussian processes with the same readout noise as before. Every finite collection of station readings has the same joint distribution.]

#bi[这比“两张图都能解释手上的录音”强得多。任意判法在两张图上的成功率相加恰好为一。再给一千年，仍有一张图的误判率至少一半。][This goes beyond fitting one shared recording. For any binary rule the two success probabilities sum to one. Give the observer another millennium and at least one error rate is still at least a half.]

#result[#bi[乙要做到这一点，波源通道间最大绝对相关至少约为 0.179621806。旧文给出了刚好达到下界的波源。本篇从那份有理数表重新核算，见 #to(37)。][For B to achieve this match, its largest absolute source correlation must be at least about 0.179621806. The earlier note supplied an attaining source. We verify its rational table afresh in #to(37).]]

#fine[#bi[高斯记录的高阶矩也随之相同。若换成非高斯波源，只验二阶相关就不够了。][All higher moments agree in the Gaussian case. For non-Gaussian sources covariance matching alone would be insufficient.]]

#sec(18,source,"为什么第 3 拍有回声？","Why is there an echo at tick 3?")

#compact[
#bi[在 $P_1$ 敲一下，只问这次敲击让三拍后的原站均值改变了多少。甲没有路径回来。乙有八条。每个方向各有四条，先把它们的符号留下。][Tap $P_1$ with unit amplitude. Ask how this changes the mean at that station three ticks later. No path returns on A. Eight paths return on B. Keep their signs, four in each direction.]

#tab((1.45fr,.95fr,1fr,1fr),[#bi("旋转因子","Turn factor")],[$+c^2 s$],[$-c^2 s$],[$-c s^2$],
  [#bi("两向合计","Both directions")],[2],[2],[4])
#bi[从上轨换到下轨取 $s$，反过来取 $-s$。入射、读出各除以二。四项抵消后，乙的三拍回声为][Switching from upper to lower gives $s$, the reverse gives $-s$. Injection and reception each halve the amplitude. After four terms cancel, B returns]

$ (r^3/4)(2c^2s-2c^2s-4 c s^2) = -r^3 c s^2 approx -0.035079. $

#sub("三站怎么分配这一下","How should we split the pulse?")
#bi[把所有发射和接收方式排在一起。对这对地图，每一拍的主动响应差都只有一个系数在变，见 #to(38)。][Include all launch and receiver choices. Only one coefficient changes with time in the response difference for this pair. See #to(38).]

$ H_k^A-H_k^B=d_k mat(0,-1,1;-1,1,0;1,0,-1). $

#bi[三站等幅同相，差别就全没了。只听 $P_1$ 时，让 $P_0$、$P_1$ 等幅反相，差别最大。对相同的总能量，均值间距增到单站发射的 $sqrt(2)$ 倍。][Equal in-phase weights erase the difference. For reception at $P_1$ use opposite weights at $P_0,P_1$. At fixed total energy this improves the best single-port separation by $sqrt(2)$.]
]

#sec(19,source,"录音猜不出地图，却能省力气","How old noise saves energy")
#bi[在固定伪装下，允许提前录音，敲完仍只读一个数。旧录音能预测未来的部分背景。两张图给出完全相同的预测，所以可以先减去它。][Under the fixed disguise, record the background before the launch and take just one scalar afterwards. The past predicts part of the future noise. Both maps give exactly the same prediction, so subtract it.]

#pic("memory",bi("图 7　左边是单位激励所能拉开的最大均值差。右边比较达到 5% 误判率所需的能量。帧数从发射前的第 0 帧往回数，每帧记录三站。","Fig. 7   Left, largest mean separation for a unit pulse. Right, energy for 5% error. Each pre-launch frame covers three stations, counting backwards from time zero just before injection."))

#compact[
#bi[不提前听，第 21 拍最好，能量要 441.35 左右。连听四帧，最好的时刻提前到第 12 拍，所需能量降到 381.57。再早的回声更容易预测背景。][Without history, tick 21 wins at about 441.35 energy units. Four consecutive frames move the optimum to tick 12 and reduce the cost to 381.57. Less fresh noise has accumulated by this earlier echo.]

#bi[要是只舍得多存一个旧数，最佳选择是 $P_2$ 在 $-12$ 拍的读数。第 21 拍再听同一站，能量降到 406.39。#to(39) 还算出了无限旧记录的极限。][With room for just one old scalar, keep $P_2$ at time $-12$ and read that station again at tick 21. The cost falls to 406.39. See #to(39) for the infinite-history limit.]
]

#sec(20,source,"能量给 500，到底够不够？","Are 500 units enough?")
#bi[收起旧录音。甲仍用独立波源。让乙自由选 #to(15) 范围内的波源，目标换成尽量让你在敲过之后认错。][Put the history away. A still has independent sources. Allow B to choose any source in #to(15), this time to make you fail after the knock.]

#pic("density",bi("图 8　第 21 拍听第一号站。竖线给出各自的阈值，两侧阴影各是一种真图下的误判概率。右边选取使该站方差最大的允许波源。","Fig. 8   Read station 1 at tick 21. Vertical lines are the respective cutoffs. Each shaded tail is the error for one truth. On the right B maximises this station’s variance."))

#compact[
#bi[如果乙必须用那份能骗过被动听筒的波源，500 够用。如果乙只需遵守相关上限，500 就不够了，连任意弯曲的决策区也救不了。][If B must fool the passive microphones, 500 suffices for the matched pair. If B need only meet the correlation cap, 500 fails even with an arbitrary decision region.]

$ 521.2804575 < E_*^("A/B") < 521.2804605. $

#bi[右图用一个阈值。严格最优的规则还会把极端靠右的读数判给乙，因为它的分布更宽。两个方案在这里的差别极小。详见 #to(40) 和 #to(41)。][The right panel uses one cutoff. The exact optimal rule also gives the far right tail to B because its distribution is wider. The difference in cost is tiny. See #to(40) and #to(41).]
]

#sec(21,source,"什么时候，听就相当于敲？","When does listening reproduce a knock?")

#compact[
#bi[回到任意 $n$ 维、固定的 $F=r U$，$0<r<1$。驱动跨拍独立，平稳状态协方差记作 $Sigma=F Sigma F^top+"Cov"(xi)$。独立白读出噪声不影响正时滞。将未来状态迭代 $k$ 步，新增的驱动与现在无关，故][Return to a fixed $F=r U$ in dimension $n$, $0<r<1$. With fresh independent inputs the stationary state covariance solves $Sigma=F Sigma F^top+"Cov"(xi)$. White readout noise independent of the state drops out at positive lags. Iterating the state gives]

$ Gamma_k = "Cov"(y_(t+k),y_t)= C F^k Sigma C^top, quad H_k=C F^k C^top. $

#bi[把 $C F$ 到 $C F^L$ 上下叠成 $cal(O)_L$。两串矩阵相减，立刻得到可核验的充要条件。][Stack $C F$ through $C F^L$ vertically into $cal(O)_L$. Subtract the two sequences for a necessary and sufficient condition.]

#result[$ Gamma_(1:L) = H_(1:L) quad <==> quad cal(O)_L (Sigma-I) C^top=0. $]

#bi[白源协方差为 $(1-r^2) I$ 时，$Sigma=I$。一般情形，每个听筒的相关相当于多加了一份虚拟激励。只要它落在这段时间的观测核里，听筒就看不到。取 $L=n$，由特征多项式递推，已经涵盖以后所有正时滞。][White forcing of covariance $(1-r^2) I$ gives $Sigma=I$. In general a virtual extra source appears at each port. If its columns lie in the kernel for this window, they go unheard. At $L=n$, the characteristic polynomial extends the test to every positive lag.]

#bi[还可以不相等却能反推。若 $Sigma C^top=C^top M+N$，$cal(O)_n N=0$，$M$ 可逆，则 $H_k=Gamma_k M^(-1)$。$F$ 可逆使 $C N=0$。有 $C C^top=I$ 时，零时滞减去已知读出协方差就给出 $M$。][Recovery can hold without equality. If $Sigma C^top=C^top M+N$, $cal(O)_n N=0$ and $M$ is invertible, then $H_k=Gamma_k M^(-1)$. Invertibility of $F$ implies $C N=0$. For $C C^top=I$, zero lag minus known readout covariance gives $M$.]

#fine[#bi[这是充分条件。一般地，能从所给总体相关反推回声，当且仅当候选中相关相同者回声也相同。#to(17) 的两张图违反了这条。有限样本还要另算。][This suffices. In general, recovery is possible exactly when identical supplied population correlations imply identical echoes among the candidates. The pair in #to(17) violates this test. Finite samples require separate analysis.]]
]

#sec(22,source,"一种相关听不见，另一种能校准","Two ways a source can change")

#compact[
#bi[给出一族对 720 张图都管用的例子。按正向、反向各排 18 个通道。在一组里，$u,v$ 分别是均匀铺满上、下轨的单位向量，非零元都是 $1/3$。令][Here is a family for every map. Group the 18 channels in each direction together. Within a group let $u,v$ be the unit vectors spread uniformly over the upper and lower tracks. Each nonzero entry is $1/3$. Put]

$ X=u v^top-v u^top, quad K=mat(0,X;-X,0), quad J=mat(0,I;I,0). $

#bi[均匀的波走一格仍均匀。转角对两方向相同，所以 $U K U^top=K$。$K C^top$ 每列都是 $(u-v,v-u)^top/6$，两方向一直反相，听筒相加得零。$J$ 则交换方向，$J C^top=C^top$。][Uniform waves stay uniform after transport. Both directions turn alike, so $U K U^top=K$. Each column of $K C^top$ stacks $u-v$ over $v-u$, divided by six. The directions stay opposite and cancel at every port. The direction swap $J$ satisfies $J C^top=C^top$.]

$ Sigma=I+alpha K+beta J, quad abs(alpha)<=1/2, quad abs(beta)<=0.01, $
$ W=I+alpha K+beta (J-r^2 U J U^top)/(1-r^2). $

#bi[代回平稳方程即可。$U J U^top$ 中旋转抵消，只剩交换方向并沿原轨平移两格。三项修正占据不同的非对角位置，所以相关不超过 $max(1/18,0.01/(1-r^2))<0.18$。又有 $norm(W-I)_2<0.83$，波源正定。][Substitute into the covariance equation. In $U J U^top$ the turns cancel, leaving a swap with a two-slot shift on the same track. The three corrections occupy disjoint off-diagonal positions. Their entries are bounded by $max(1/18,0.01/(1-r^2))<0.18$. Also $norm(W-I)_2<0.83$, so $W$ is positive definite.]

#result[#bi[$alpha$ 完全听不见。正时滞有 $Gamma_k=(1+beta)H_k$。记增益 $g=1+beta$，零时滞任一站的方差减去 0.0064 就是它。][The parameter $alpha$ is inaudible. For positive lags $Gamma_k=(1+beta)H_k$. Recover the gain $g=1+beta$ from any port variance at time zero minus 0.0064.]]
]

#sec(23,source,"少说一个增益，会混淆哪几张图？","What if we keep the gain secret?")

#compact[
#bi[收起发射器，仍在第 2 拍把转角加倍。这算一次控制。上一节的 $Sigma$ 和 $W$ 对两个转角都成立。取 #to(4) 的 $a=(1,-2,-1)^top$ 当作听筒权重。只给两个精确的总体协方差。][Disconnect the transmitter but still double the turn on tick 2. Count this intervention. The previous $Sigma$ and $W$ hold for both turns. Use $a=(1,-2,-1)^top$ from #to(4) as listening weights. Reveal just two exact population covariances.]

$ z_k="Cov"((y_k)_0,a^top y_0)=g (H_k a)_0, quad k in {5,6}. $

#bi[每张图的预报点沿一条射线，在 0.99 到 1.01 倍之间滑动。37 张图第 5 拍为零，第 6 拍为负。全部 22 对重叠都出在这条射线上。离得最近的一对是 #raw("015372648") 和 #raw("075348612")，原长之比为][Each prediction slides radially between 0.99 and 1.01 times its length. For 37 maps tick 5 vanishes and tick 6 is negative. All 22 overlaps lie on this ray. The closest ratio, for #raw("015372648") and #raw("075348612"), is]

$ q=230913238293547/230874664977297 approx 1.0001670747. $

#bi[校准员只看 $g$，把它所在的区间编号告诉你。一格的上端除以下端若大于 $q$，就能在格内挑出相差 $q$ 倍的两个增益，让这对图重合。若小于 $q$，这一格安全。][A calibrator sees only $g$ and reports its interval. If the ratio of endpoints exceeds $q$, two gains inside that cell can differ by a factor $q$ and merge these maps. Any ratio below $q$ is safe.]

$ q^119 < 101/99 < q^120. $

#result[#bi[各格端点比相乘，119 格必败。按等比切成 120 格就够。因此单调区间编号至少要 7 位定长消息。两个协方差的取得和传输另外计价。][Multiply the endpoint ratios. Any 119 cells fail. A geometric grid of 120 suffices. Ordered calibration thus needs seven fixed bits, in addition to obtaining and communicating the covariances.]]
]

#sec(24,source,"只报格号的低三位","Send just the last three bits")

#compact[
#bi[你只想知道是哪张图。相隔很远的刻度能不能用同一个名字？取 $lambda=6965/6964$，把 $g$ 从 0.99 起按这个比值分格。校准员只报余数。][You only want the map. Can distant cells share a name? Starting at 0.99, use a grid of ratio $lambda=6965/6964$ and report only the remainder.]

$ n=floor(log_lambda (g/0.99)) in {0,dots,139}, quad m=n mod 8. $

#bi[对任一重叠对，原长之比记作 $r'>1$。要使两个相关都一样，两个增益的比也得是 $r'$。故格号差只能是 $log_lambda r'$ 的向下或向上取整。#src("gain") 用有理数幂逐对检查，22 对的两种差都不被 8 整除。][For an overlapping pair with length ratio $r'>1$, the gains must have ratio $r'$ to give the same record. Bin numbers must differ by the floor or ceiling of $log_lambda r'$. Checking rational powers in #src("gain") shows that neither difference is divisible by eight for any of the 22 pairs.]

#sub("增益哪怕只差一点","Even a small gain error")
#bi[允许增益估计有任意小的正误差半径。校准员只知道这份估计，预先约好任意两位编码。下页四张图的原长依次为 $s_1<dots<s_4$。对每个 $t in [0.99s_4,1.01s_1]$，四个增益 $t/s_i$ 都给出相同题面 $(0,-t)$。][Allow any positive error radius on the gain. Fix any two-bit encoder of that estimate alone. For the next page’s four lengths $s_1<dots<s_4$, every $t in [0.99s_4,1.01s_1]$ gives four possible gains $t/s_i$ with the same record $(0,-t)$.]

#bi[四张图可能发出的消息集合必须互不相交。总共四种消息，每个误差区间只能用一种。连续改变 $t$，每张图沿途的误差区间彼此搭接，消息就不能变。][The four sets of possible messages must be disjoint. Only four messages exist. Each error interval has a single colour. As $t$ varies continuously, overlapping intervals force that colour to stay fixed along each gain range.]

#result[#bi[可是每段增益范围的端点比 $1.01 s_1/(0.99 s_4)>q$。在同一段里选相差 $q$ 倍的两个增益，上一节最近的那对就会给出同样的题面和消息。两位必败。][Each gain range has endpoint ratio $1.01 s_1/(0.99 s_4)>q$. Pick two gains a factor $q$ apart within one range. The closest pair in the previous section now gives the same observations and the same message. Two bits fail.]]
]

#sec(25,source,"如果能追问，两句就够","Two yes-or-no replies with feedback")

#bi[还记得第 211 份记录吗？换一道题。现在交到你手上的两个总体相关是 $(0,-0.716)$。猜猜看，下面四张哪张是真图？][Remember report 211? Try a different puzzle. You receive the two population covariances $(0,-0.716)$. Which of the four maps below is true?]

#pic("calibration",bi("图 9　四段都经过 0.716，四个余数却各不相同。增益列只供阅读，判定按精确分数进行。","Fig. 9   All four intervals cross 0.716. All four remainders differ. Displayed gains are rounded. Decisions use rational numbers."))

#compact[
#bi[现在让校准员也看到这两个数。按所需增益从小到大排好，问它在前一半吗？再把剩下的对半分。遍历 37 个区间的左端点，最大重叠数恰为四。两句回答总够，一句一定不够。][Let the calibrator also see the two numbers. Sort the candidate gains. Ask if the true gain is in the lower half, then bisect again. Checking all 37 left endpoints gives maximum overlap four. Two replies always suffice. One cannot.]

#bi[两项相关和增益估计各允许 $10^(-6)$ 的任意绝对误差，仍有三个精确答案。单调刻度最少 123 格，定长 7 位。只看增益的固定编码最少 3 位。共享题面最少 2 位，传送题面的成本另计。][Allow absolute errors up to $10^(-6)$ on both covariances and the gain. Ordered cells now need 123 bins, seven fixed bits. Any fixed encoder of the gain alone needs at least three bits and three suffice. Sharing the question costs extra but reduces the minimum reply to two bits.]

#fine[#bi[先把增益截回允许区间再编码。#readme 给出三个界的证明和独立重复的保守次数。误差恰为零时，任意单向编码的两位问题留待另议。][Clip the gain before encoding. See the #readme for proofs and a conservative sample bound. The unrestricted one-way question at exactly zero error is separate.]]
]

#sec(26,last,"先说清要认出什么","What counts as getting it right?")

#compact[
#bi[把候选世界写成 $w=(G,D,eta)$。依次放入几何、物质和动力学、初态或波源统计。先扣去不改变仪器标记的坐标和规范冗余。把我们想知道的量写成 $q(w)$。][Write a world as $w=(G,D,eta)$ for geometry, matter and dynamics, and initial state or source statistics. Quotient out coordinate and gauge changes preserving the instrument markings. Name the target $q(w)$.]

#bi[本文要的是有标记的配对。换了波源而配对不变，仍答同一张图。若改问动力学，连转角也要猜，原来够用的两个数就得重审。][Here the target is the marked matching. Changing the source alone leaves the answer unchanged. If the turn angle is also a target, the two-reading claim needs a fresh proof.]

$ R^* (B,epsilon)= inf_(pi,hat(q): "cost"(pi)<=B) sup_w P_w^pi [d(hat(q),q(w))>epsilon]. $

#bi[协议 $pi$ 规定发射、采样、精度和应变方式。$P_w^pi$ 是整个记录的概率律。给风险上限 $delta$，问多大预算 $B$ 能让上式不超过 $delta$。预算可以把拍数、激励、位数和能量分开列。][Protocol $pi$ fixes the launches, samples, precision and permitted feedback. $P_w^pi$ is the law of the full record. For an error limit $delta$, ask which budgets $B$ make this value at most $delta$. Time, interventions, bits and energy can each have a budget.]

#result[#bi[若两个目标相距超过 $2epsilon$，正确区域不能相交。把识别器缩成二选一，对固定协议便有最坏风险下界 $(1-"TV"(P_1,P_2))/2$。这里 TV 是两种记录对同一事件所给概率差的最大绝对值。][For targets more than $2epsilon$ apart, success regions are disjoint. Reduction to a binary test gives a worst-risk lower bound $(1-"TV"(P_1,P_2))/2$ at fixed design. TV is the largest absolute difference of event probabilities.]]

#fine[#bi[这是一种组织反问题的记法。#to(9) 提醒我们，所有两点下界加在一起仍可能漏掉困难。][This organises an inverse problem. As #to(9) shows, even all binary obstructions together may miss the difficulty.]]
]

#sec(27,last,"拿六张图校一下尺","Check the scale with six maps")
#bi[先用 #eight 的 #url(repo+"/blob/main/hidden-worlds/data/two_numbers.csv","原表","six-map table") 验算。清零后固定 A、I 同拍等幅，第三拍读 B、D。各图按原表顺序预报如下。][Check the #url(repo+"/blob/main/hidden-worlds/data/two_numbers.csv","原表","original table") from #eight. Start from rest, launch equal pulses at A and I together, and read B and D on tick 3. In table order the predictions are]

$ (1/2,1/2), quad (0,1), quad (0,1/2), quad (0,0), quad (1/2,0), quad (1,0). $

#bi[一项只可能是 0、半份、一份，分不开六张图。两项恰好分开。按最大坐标差量距离，最近两点相距 $1/2$。每项可任意偏移至多 $e$，则每个点膨成半边长 $e$ 的正方形。][A single local reading can take only three values. Two separate all six. The smallest maximum-coordinate gap is $1/2$. If each entry can shift by up to $e$ in either direction, every point becomes a square of half-width $e$.]

#result[#bi[$e<1/4$ 时互不相交。等于 $1/4$，第三张和第四张都能交出 $(0,1/4)$。][For $e<1/4$ the squares are disjoint. At $1/4$, maps three and four can both report $(0,1/4)$.]]

#sub("为什么这里两两检查就够","Why pairs do suffice here")
#bi[规定每一种允许误差下都必须答对。只要没有两块区域相交，每个允许的答案最多就属于一张图。换成高斯噪声，两团云处处都有重叠。允许丢掉各自 5% 的质量，丢在什么位置却得共同商量。][Here every allowed perturbation must be decoded correctly. Pairwise disjointness assigns each possible observation to at most one map. Gaussian clouds overlap everywhere. If each may lose 5% of its mass, the places where they lose it must fit one common decision rule.]

#sec(28,last,"同一把尺，还能量什么？","What else can we measure?")

#compact[

#sub("十三项距离，测不到局部斜率","Thirteen distances and a local slope")
#bi[#url(repo+"/tree/main/gravity-from-data","引力随笔","Gravity from Data") 构造两条历史，在红移 0.706 处让径向距离的改变量为零，在左右两边分别让改变量的积分为零，中心斜率却能改变。十三项摘要相同，减速参数分别为 $-0.2$ 和 $+0.2$。][#url(repo+"/tree/main/gravity-from-data","引力随笔","Gravity from Data") constructs a radial distance perturbation that vanishes at redshift 0.706 and integrates to zero on either side, yet changes the central slope. Thirteen summaries agree and the deceleration parameters are $-0.2$ and $+0.2$.]

#bi[若仪器误差律只取决于这十三项预测，$epsilon<0.2$ 时最坏风险至少一半。这条界只管这份摘要，换成更细的观测窗口要重算。][If the error law depends only on these predictions, the worst error is at least a half for $epsilon<0.2$. A finer survey window would need a separate analysis.]

#sub("一个“是”，要铺多少前提","The information behind one yes")
#bi[#url(repo+"/tree/main/common-dynamics","自旋随笔","Common Dynamics") 已共享 138 项读数、模型假设、选格和判据。实验者只回一位，表列误差为正且至多 0.017 pb，测量又在向量预报两倍表列误差以内吗？][In #url(repo+"/tree/main/common-dynamics","自旋随笔","Common Dynamics") the parties share 138 measurements, model assumptions, a bin and a rule. Is the quoted uncertainty positive and at most 0.017 pb, with the measurement within two such uncertainties of the vector prediction?]

#bi[$0.1228 plus.minus 0.0160$ pb 对 $0.10587$ pb，回答为“是”。在那组假设下，这个答案排除了一整类解。零位做不到。换成“否”未必能分开。这一次所省的是追加通信。][For $0.1228 plus.minus 0.0160$ pb against $0.10587$ pb the answer is yes, ruling out a model class under those assumptions. Zero bits could not. A no need not decide. The saving concerns additional communication.]

#result[#bi[读数、位数、能量、等待时间，各有自己的账。把要猜的量和能动的仪器写明，才有“最少”的意思。][Samples, bits, energy and waiting time each have their own account. A minimum has meaning once the target and instruments are specified.]]
]

#sec(29,deep,"两项读数，为什么至少等六拍","Why two readings need six ticks")

#compact[
#bi[允许任意逐拍全局角度。把一次旋转写成 $c_t I + s_t J$，其中 $J$ 把上轨送到下轨，把下轨带负号送到上轨。展开 $k$ 拍的乘积，每一项用一串长 $k$ 的零一选择表示。][Allow arbitrary global angles at each step. Write a turn as $c_t I + s_t J$, where $J$ sends upper to lower and lower to minus upper. Expand the product over $k$ steps. One binary word of length $k$ specifies each term.]

#bi[对给定时刻和听筒，记下每个词从三个站到达的带符号条数。共同因子 $r^k/4$ 可略。把这份 $3 times 2^k$ 个整数的清单全给观察者，比给一个实际的读数还多。][For a chosen tick and sensor, count signed arrivals from each of the three ports for every word. Drop the common $r^k/4$. Give the observer all $3 times 2^k$ integers, which determine a reading for any weights and angles.]

#tab((1.7fr,1fr,1fr,1fr,1fr),[#bi("第一次提问","First tick")],[2],[3],[4],[5],
[#bi("清单相同的组","Witness group")],[104],[40],[51],[37])
#bi[平移编号令第一站为 $P_0$。每一列都能找到这样一组图。组内无论第二次问哪一站、哪一拍，至少两张图的第二份清单仍然相同。#data("prefix") 逐一列出 $4 times 12$ 对见证。][Translate the first port to $P_0$. For each column one such group exists. For every second port and tick two members still have identical second lists. See all $4 times 12$ witnesses in #data("prefix").]

#bi[组内第一次回答相同，故第二次自适应操作也相同。第 0、1 拍与图无关。即使允许回头补问，五拍也不够。#eight 已有五拍下界，这里按同一装置重新核算，接上 #to(4) 的六拍构造。][The first answer fixes the same follow-up throughout the group. Ticks 0 and 1 carry no map information. Even retrospective queries fail through tick 5. This rechecks the five-tick barrier of #eight and pairs it with the six-tick construction of #to(4).]
]

#sec(30,deep,"先排除 244 种观测安排","Eliminating 244 schedules")

#compact[
#bi[按时间排序，用平移把第一站移到 0。反射 $x mapsto -x$，同时反转两个方向并令 $rho'(x)=-rho(-x)$，能交换另外两站。这只用来枚举方案，仍逐张考核有标记的地图。][Sort the readings in time and translate the first port to 0. Reflect $x mapsto -x$, reverse directions and set $rho'(x)=-rho(-x)$ to swap the other two ports. This reduces the designs. Every marked map is still tested.]

#bi[异拍有 $2 binom(6,2)$ 种，同拍有 6 种。乘上七种转角安排是 252。只读一次的方案总能补一项再忽略。两拍 $k<t$ 的背景互协方差为][There are $2 binom(6,2)$ choices at different ticks and six at equal ticks. Seven turn schedules give 252 cases. A one-sample rule can ignore an extra sample. For $k<t$ the background cross-covariance is]

$ (C F_t dots F_(k+1) C^top)_(j 0). $

#bi[把两个均值行和这一个数用整数比较。239 种有一对地图对所有激励同分布。另五种都读第 1、6 拍，均值行仍有重合，但相关系数可能不同。][Compare both mean rows and this scalar by integers. In 239 cases a pair has identical laws for every pulse. Another five read ticks 1 and 6. Two mean rows still coincide across a pair but correlations may differ.]

#bi[对这后一对，$abs(rho_i) <= r^5/sigma^2 < 0.854$。积分两个密度几何平均，配方得亲和度 $A$ 满足][For these pairs, $abs(rho_i) <= r^5/sigma^2 < 0.854$. Completing the square in the integral of the geometric mean of densities gives the affinity $A$ via]

$ A^2= sqrt((1-rho_1^2)(1-rho_2^2))/(1-((rho_1+rho_2)/2)^2) >= 1-0.854^2. $

#bi[对密度平方根之差与和用柯西不等式得 $"TV" <= sqrt(1-A^2)$。最坏误判率至少 7.3%。只剩第 5、6 拍，第二站可同可异，加倍拍为 2、3、5 或 6。见 #data("masks")。][Cauchy–Schwarz on the sum and difference of square roots gives $"TV" <= sqrt(1-A^2)$. Worst error is at least 7.3%. Only ticks 5 and 6 survive, same or different port, doubling 2, 3, 5 or 6. See #data("masks").]
]

#sec(31,deep,"最难的方向有多窄？","How narrow is the difficult region?")
#bi[八种安排的噪声都是 $sigma^2 I_2$。标准化后，两张图的均值若相距 $d$，最优二选一的最坏误判率为 $Q(d/2)$，其中 $Q$ 是标准正态右尾。等先验的最优分界线平分两点，且两边风险相等。][All eight schedules have noise $sigma^2 I_2$. For standardised means separated by $d$, optimal binary worst error is $Q(d/2)$, the standard normal upper tail at $d/2$. The equal-prior bisector rule attains equal errors.]

#pic("cover",bi("图 10　能量 8,349,626，加倍第 2 拍，两次在原站读。蓝格用两张图排除，深浅表示细分程度。右边以第 9 节的发射方向为中心，褐色格要用三张图。","Fig. 10   Energy 8,349,626, double tick 2, same port. Blue squares use a pair, shaded by subdivision depth. The right panel centres on the §9 direction. Rust squares use three maps."))

#compact[
#bi[把下面的方向乘上 $sqrt(E)/norm(v)$。#data("binary") 的最近距离是 3.289709677，比 $2 Phi^(-1)(0.95)$ 略大。最大的二选一误判率约为 4.9999875%。][Use the direction below times $sqrt(E)/norm(v)$. In #data("binary") the closest gap is 3.289709677, just above $2 Phi^(-1)(0.95)$. The largest binary error is about 4.9999875%.]

$ v=(-0.499539060160, 1, -0.774109366206)^top. $
]

#sec(32,deep,"把无穷多个方向装进方格","Covering a continuum with squares")

#compact[
#bi[将绝对值最大的分量定为 1，必要时整体翻号。翻号相当于反射整幅观测图，距离不变。另两个分量在 $[-1,1]^2$ 内。三个正方形覆盖全部非零方向，零激励当然失败。][Fix a largest absolute component to 1, reversing all signs if necessary. This reflects the observation plane without changing distances. The remaining coordinates lie in $[-1,1]^2$. Three squares cover all directions. Zero input fails.]

#bi[以 $M_i/B$ 表示图 $i$ 的两行响应，$M_i$ 是整数矩阵，$B=4 dot 100^6 dot 101^7$。小方格中心为 $(x/h,y/h)$，半边长 $1/h$。按选定轴循环排列坐标，让角点向量为][Let $M_i/B$ be the two response rows for map $i$, with integer $M_i$ and $B=4 dot 100^6 dot 101^7$. A square has centre $(x/h,y/h)$ and half-width $1/h$. Cycle the coordinates to put the chosen axis first. The vertex vectors are]

$ w=(h,x plus.minus 1,y plus.minus 1)^top. $

#bi[距离平方的分子是凸函数，在四角中取最大值。分母取全格最小值。于是对格内所有发射、所有不超过 $E$ 的能量，][The squared-distance numerator is convex, so take its largest vertex value. Minimise the denominator separately. For the entire closed cell and all energies up to $E$,]

$ d_(i j)^2 <= (625 E)/(629 B^2) (max_w norm((M_i-M_j)w)^2)/(h^2 + (abs(x)-1)_+^2 + (abs(y)-1)_+^2). $

#bi[只要有一对上界不超过 $3.2897072539^2$，全格就失败。否则尝试下一节的三边条件。还不行就平分四份。最终 166,459 格用两点，32 格用三点，最深 30 层。][A bound of $3.2897072539^2$ or less for any pair rules out the entire cell. Otherwise try the next section’s three sides or split into four. In the end 166,459 leaves use pairs, 32 use triples, down to depth 30.]

#fine[#bi[#src("cover") 只在找候选时用浮点，验格全用整数。#src("quick") 用不同的传播和验角方法重放全部 221,980 个结点。][#src("cover") searches in floating point but checks by integers. #src("quick") replays all 221,980 nodes with a separate propagator and vertex test.]]
]

#sec(33,deep,"三角形放大，平均错误不会增加","A larger triangle is easier to identify")

#compact[
#bi[按 #to(9) 所列顺序取三张图。对余下的格子，依次沿边 12、23、31 的距离上界是 $(3.289734,6.798,6.234)$。可以把三条边同时放大到这三个数，再证明它仍然太难吗？][Take the three maps in #to(9) in order. The remaining cells have distance bounds $(3.289734,6.798,6.234)$ on sides 12, 23 and 31. May we expand all three to these lengths and prove the expanded triangle still too hard?]

#bi[可以。固定正先验 $w_i$，设均值的格拉姆矩阵为 $G$。把每个密度除以标准正态密度，贝叶斯最大成功率变成][Yes. Fix positive prior weights $w_i$ summing to one. Let $G$ be the Gram matrix of the means. Divide each density by the standard normal density to write optimal Bayes success as]

$ bb(E) max_i w_i exp(X_i-G_(i i)/2), quad X tilde.op cal(N)(0,G). $

#bi[在两个格拉姆矩阵间线性插值，先加 $epsilon I$。用 $f(z)=(sum_i (w_i e^(z_i))^beta)^(1/beta)$ 代替最大项，$beta>1$。记各项占比 $p_i$。有 $sum_j f_(i j)=f_i$，异指标时 $f_(i j)=(1-beta)f p_i p_j <=0$。][Interpolate the Gram matrices linearly, first adding $epsilon I$. Replace the maximum by $f(z)=(sum_i (w_i e^(z_i))^beta)^(1/beta)$ for $beta>1$. Write $p_i$ for each summand’s share. Then $sum_j f_(i j)=f_i$ and $f_(i j)=(1-beta)f p_i p_j <=0$ off diagonal.]

#bi[高斯密度对插值参数求导等于 $sum G'_(i j) partial_(i j)/2$ 作用于密度。分部积分两次，再计入对角平移，得到][Differentiate the Gaussian density by applying $sum G'_(i j) partial_(i j)/2$. Two integrations by parts and the diagonal shift give]

$ d/(d t) bb(E)f = -1/2 sum_(i<j) (d_(i j)^2)' bb(E)f_(i j) >= 0. $

#fine[#bi[令 $beta$ 趋向无穷、$epsilon$ 趋向零。指数矩有界，极限成立。参见相关的 Hüsler–Reiß 排序结果 #cited(7)。][Take $beta$ to infinity and $epsilon$ to zero using bounded exponential moments. See also the Hüsler–Reiß ordering in #cited(7).]]
]

#sec(34,deep,"把最后三张图算到小数点后","Computing the three-map obstruction")

#compact[
#bi[令 $b=(0,-0.0000313268,-8.93677813)$，先验与 $e^(b_i)$ 成比例。按 #to(13) 打分就是这个先验下的最优判法。真图为 $i$，输给 $j$ 当且仅当单位噪声沿着指向 $j$ 的方向投影超过][Set $b=(0,-0.0000313268,-8.93677813)$ and take priors proportional to $e^(b_i)$. The scores of #to(13) are Bayes optimal. Under truth $i$ the projection of standard noise towards $j$ must exceed the following threshold to lose to $j$.]

$ a_(i j)= d_(i j)/2+(b_i-b_j)/d_(i j). $

#bi[两个对手给出阈值 $a,b'$。两投影的相关系数 $rho$ 是顶角余弦，用余弦定理求。把两项尾概率相加，再减一次同时输的概率][For thresholds $a,b'$ at one vertex, the correlation $rho$ is the cosine of the vertex angle, found by the cosine rule. Add both tails and subtract the joint loss probability]

$ J=Q(a) Q(b')+1/(2 pi) integral_0^rho (exp(-(a^2-2a b' t+b'^2)/(2(1-t^2))))/sqrt(1-t^2) dif t. $

#bi[二元正态密度对相关系数的偏导等于对两个坐标的混合偏导。对两个尾区积分，再从独立情形积到 $rho$，便得上式。#cited(6) 在放大的三角形上，以先验加权的最小平均误判率为][The correlation derivative of a bivariate normal density equals its mixed spatial derivative. Integrating over both tails and then from independence to $rho$ gives this formula.#cited(6) The enlarged triangle’s minimum weighted error is]

$ 0.050000027661846 dots > 0.05. $

#bi[平均已超标，至少一张超标。用第 33 节退回原三角形仍成立。方格有限，两种判据都有严格余量，由连续性，门槛严格高于 8,349,626。][At least one conditional error exceeds the limit. Section 33 transfers the obstruction back. Both tests have strict margins on finitely many cells, so continuity puts the threshold strictly above 8,349,626.]
]

#sec(35,deep,"多给一个单位，怎么过关？","One more unit buys a solution")

#compact[
#bi[令 $E=8\,349\,627$。仍在第 2 拍加倍，同一只 $P_0$ 听第 5、6 拍。把下列向量调到长度 $sqrt(E)$。][Use $E=8\,349\,627$. Double tick 2, sample ticks 5 and 6 at $P_0$. Rescale the following vector to length $sqrt(E)$.]

$ v=(-0.499539147318850,1,-0.774109428231194)^top. $

#bi[仍按 #to(13) 打分。三张图按 #to(9) 的顺序，沿用 #to(34) 的 $b$，给它们同时加 17。另四张的加分见表。其他图为零。][Score as in #to(13). In the order of #to(9), add 17 to all three offsets from #to(34). Four more bonuses follow. All other offsets are zero.]

#tab((1.4fr,1.4fr,.7fr),[#bi("第一张","One map")],[#bi("第二张","Another")],[#bi("各加","Each")],
  [#raw("014325687")],[#raw("047325618")],[10],
  [#raw("041375628")],[#raw("047315682")],[18])
#bi[逐一固定真图，累加输给其他图的概率。仅 472 对距离不超过 20。更远的对手，其投影阈值大于 9，每行统一多付 $719 Q(9)$。][For each truth sum the probabilities of losing to the others. Only 472 pairs have distance at most 20. Farther rivals have projection thresholds above 9. Charge $719 Q(9)$ per row for all of them.]

#bi[对那三张图各自再扣掉一次同时输给另外两张的概率。其余仍用并集上界。最大的上界落在 #raw("084327651")。][For each of the three maps subtract its joint loss to the other two just once. Keep the union bound elsewhere. The largest bound occurs at #raw("084327651").]

$ max_i P_i ("error") <= 0.04999999928 < 0.05. $

#fine[#bi[#src("gaussian") 用 144 位球算术和带误差包络的积分 #cited(8) 核算上下两端。#data("decoder") 只显示舍入结果。][#src("gaussian") checks both ends with 144-bit ball arithmetic and validated quadrature.#cited(8) #data("decoder") shows rounded output.]]
]

#sec(36,deep,"量化、漂移与一轮全对","Quantisation, drift and a clean sweep")

#compact[
#bi[在 #to(14) 固定未知衰减 $r'$，每拍实际转角 $theta'_t$ 可不同。要求 $abs(r'-r)+abs(theta'_t-theta_t)<=2 times 10^(-6)$，角以弧度计。浴的驱动协方差同步改为 $(1-r'^2)I$，初始背景仍各向同性。][In #to(14) fix unknown attenuation $r'$ and allow different true turns $theta'_t$ with $abs(r'-r)+abs(theta'_t-theta_t)<=2 times 10^(-6)$, in radians. Set the bath covariance to $(1-r'^2)I$ and start with isotropic background.]

#bi[每个算子的偏差至多是上述和。对乘积逐项相减，其他因子范数都不超过 1。两项均值合起来的移动再加上量化误差至多][Each operator error is at most that sum. Telescope the product. Every other factor has norm at most one. Combining both coordinates and rounding gives a displacement of at most]

$ 2 times 10^(-6) sqrt((5^2+6^2) E)+sqrt(2)/32 < 0.094. $

#bi[先限定不溢出。对相距 $d$ 的两个原始预报，越界事件包含在噪声投影大于 $d/2$ 减去上述位移的事件内。标称振幅都小于 1007，溢出另加 $4 Q(16)$。#src("practical") 逐行相加得到 4.8023% 界。][First exclude overflow. For two raw predictions distance $d$ apart, crossing the bisector requires a noise projection of at least $d/2$ minus that displacement. Nominal magnitudes are below 1007. Add $4 Q(16)$ for clipping. #src("practical") sums by row for the 4.8023% bound.]

#bi[无漂移时，固定第一格，逐个与对手比较平方距离，第二格的胜区是整数区间。#src("adc") 在每轴距均值 10 以内对这些矩形积分，漏掉的每图概率小于 $4 Q(9)$。独立考一轮，期望错 0.607666 张，全对概率是各图成功率之积。][Without drift, fix the first code. Squared-distance inequalities leave an integer interval of winning second codes. #src("adc") integrates within 10 per axis, omitting less than $4 Q(9)$ per map. One independent sweep expects 0.607666 mistakes. Multiply success probabilities for the clean sweep.]
]

#sec(37,deep,"把旧文的伪装拆开重验","Checking the earlier disguise")

#compact[
#bi[在 #to(17) 的两张图上，按方向 $d$ 和上轨坐标 $x$ 令 $g=d x mod 3$。每步让 $g$ 增一，每组有 12 个通道。听筒只在第零组。两图的 $cal(O)_36$ 秩都为 30，有六个看不到的方向。][For the maps of #to(17) put channel $x$ in block $g=d x mod 3$ using its direction $d$. Each step increments $g$. The three blocks have 12 channels each. Only block zero is observed. Both $cal(O)_36$ have rank 30, leaving six invisible directions.]

#bi[记 $lambda=1-r^2$，$J$ 为 $F_B^3$ 的零组限制。平稳方程迭代三步，零组协方差增量 $X$ 满足][Let $lambda=1-r^2$ and restrict $F_B^3$ to block zero to obtain $J$. Three steps of the stationary equation give the excess covariance $X$ in that block as]

$ X-J X J^top=lambda [sum_(t=0)^2 F_B^t (W_B-I)(F_B^t)^top]_(0 0). $

#bi[右边只用三个块内部的 $3 binom(12,2)=198$ 项相关 $x$。解 78 个对称分量。让时滞 0、3、6、9 的 36 个数与甲相同，得到必要条件 $M x=b$，秩 27。][Only the $3 binom(12,2)=198$ within-block correlations $x$ enter. Solve for 78 symmetric entries. Matching A at lags 0, 3, 6 and 9 gives 36 necessary equations $M x=b$ of rank 27.]

#bi[#src("twins") 从旧表读出 $x_*$ 和行空间向量 $v$。有 $norm(v)_1=1$，故任意解都满足 $norm(x)_infinity >= v x=v x_*=norm(x_*)_infinity$。再查波源正定、平稳方程和时滞 0 到 71 全相等。][#src("twins") reads $x_*$ and a row-space vector $v$ from the old table. Since $norm(v)_1=1$, any match has $norm(x)_infinity >= v x=v x_*=norm(x_*)_infinity$. Check positive definiteness, stationarity and agreement at all lags 0 through 71.]

#fine[#bi[把两个 36 维系统作直和，72 维特征多项式递推保证以后都相等。负时滞由转置给出。][The direct sum has dimension 72. Its characteristic polynomial extends equality to all future lags. Transposition supplies negative lags.]]
]

#sec(38,deep,"一声一数，最好等到第 21 拍","One pulse, one scalar, wait 21 ticks")

#compact[
#bi[用同一个 72 阶递推核对 #to(18) 的矩阵形状。每行长度相同。固定一只听筒，柯西不等式给出单位能量的最大均值差，按那一行的方向敲即可达到。][Use the same order-72 recurrence for the matrix shape in #to(18). All rows have equal length. For a chosen port, Cauchy–Schwarz bounds the mean difference per unit pulse. Launch along that row to attain it.]

$ g_k=sqrt(2) abs(d_k), quad g_3 approx 0.0496091, quad g_21 approx 0.1570908. $

#bi[检查 #data("echo") 的有理数列到第 95 拍。最大值在 21。以后每个矩阵元的差至多为 $2r^k$，而 $2r^95<abs(d_21)$。所以这里等多久都已算在内。][Check the rational column of #data("echo") through tick 95. The maximum occurs at 21. Every later entry difference is at most $2r^k$, and $2r^95<abs(d_21)$. This comparison covers arbitrarily long waits.]

#bi[固定伪装，无旧记录，已知两张图的标准差都是 $a=sqrt(1.0064)$。取 $z=Phi^(-1)(0.95)$。相同方差时在中点切开，误判率和门槛为][In the matched case with no history both standard deviations equal $a=sqrt(1.0064)$. Put $z=Phi^(-1)(0.95)$. A midpoint split gives the error and required energy]

$ Q(g_k sqrt(E)/(2a)), quad E_*=(2 a z/g_21)^2 approx 441.350564. $

#bi[只准一个站发射，差的系数至多为 $abs(d_k)$，门槛恰好翻倍。若单靠有界读出误差、没有随机背景，最优单位发射可保证辨认的条件是误差半径严格小于 $g_21/2$。][If just one station may transmit, the best coefficient is $abs(d_k)$, doubling the energy. With bounded readout error alone and no random background, guaranteed recognition with a unit pulse requires the error radius to be strictly below $g_21/2$.]
]

#sec(39,deep,"录音的价值是条件方差","History changes the conditional variance")

#compact[
#bi[令旧记录为 $Y$，要读的背景为 $X$。记 $K="Cov"(Y)$，$c="Cov"(Y,X)$。从 $X$ 减去 $c^top K^(-1)Y$，余量与旧记录不相关，联合高斯保证独立。两图同律，所以这一项减得完全相同。][Write $Y$ for history, $X$ for the future background, $K="Cov"(Y)$ and $c="Cov"(Y,X)$. Subtract $c^top K^(-1)Y$ from $X$. The residual is uncorrelated with history and hence independent by joint normality. The two laws give the same subtraction.]

$ s^2=a^2-c^top K^(-1)c, quad E(k,j)=(2 z s/g_k)^2. $

#bi[可用甲算两边。只有三倍拍有信号差，也只有 $0,-3,-6,dots$ 的旧帧与它们相连。令 $J=F_A^3$、$L=C$ 限于零组。每推三拍再听一次，后验协方差按下式更新。#cited(5)][Use A for both. Only multiples of three have signal gaps, and only frames $0,-3,-6,dots$ correlate with those. Restrict $J=F_A^3$ and $L=C$ to block zero. Each three-step prediction and update gives#cited(5)]

$ P=J V J^top+(1-r^6)I, quad V'=P-P L^top (L P L^top+0.0064 I)^(-1)L P. $

#bi[从 $V=I$ 出发代表没有更早数据，从 $V=0$ 出发相当于把当时状态全告诉你。两者夹住无限过去。以第 $j$ 行 $l=(C F_A^k)_(j,:)$ 限于零组，代回 $s^2=a^2-r^(2k)+l V l^top$。][Start at $V=I$ for no earlier data, or $V=0$ for exact knowledge of the earlier state. These bracket an infinite past. With $l$ the restriction of row $j$ of $C F_A^k$, use $s^2=a^2-r^(2k)+l V l^top$.]

#bi[64 次更新后最优能量在 $(352.75509279,352.75509281)$。$k>=96$ 时新噪声与 $g_k<=2r^k$ 已排除更优值。一个旧数时用 $c=(H_(k+"age"))_(j i)$，见 #data("single")。][After 64 updates the optimum lies in $(352.75509279,352.75509281)$. For $k>=96$ fresh noise and $g_k<=2r^k$ exclude improvement. With one old scalar use $c=(H_(k+"age"))_(j i)$. See #data("single").]
]

#sec(40,deep,"哪种波源让一只听筒最吵？","Which source makes one port loudest?")

#compact[
#bi[固定乙、固定接收站，令 $c$ 是该站读出行的转置。把每一拍波源的贡献倒推后相加，得到不含读出噪声的方差。][Fix B and a receiver. Write $c$ for its transposed readout row. Propagate back to every independent source tick and add contributions to the signal variance.]

$ K=(1-r^2) sum_(m>=0) (F_B^m)^top c c^top F_B^m, quad V="tr"(K W). $

#bi[因为 $norm(c)=1$，所以 $"tr"(K)=1$。对角项已定。每个非对角元最多能贡献 $0.18 abs(K_(i j))$，还要检查选出的 $W$ 正半定。][As $norm(c)=1$, $"tr"(K)=1$. Each off-diagonal entry can add at most $0.18 abs(K_(i j))$. A proposed choice of signs still needs a positive semidefinite $W$.]

#bi[在第一、二号站，直接取非零项的符号乘 0.18，主子式检验通过。双计上下三角，绝对值总和约为 2.109355235。][At ports 1 and 2 take 0.18 times the sign of every nonzero off-diagonal. Leading principal minors certify positivity. The absolute sum counting both halves is about 2.109355235.]

$ b approx sqrt(1+0.18 dot 2.109355235+0.0064) approx 1.177320662. $

#bi[零号站只需证明它也能达到 $b$。三组中依次略去绝对值小于 0、0.00017、0.00068 的项，仍得正定波源，标准差 1.17796。与单位阵混合就能恰好实现 $b$。][Port 0 need only attain $b$. Drop entries below 0, 0.00017 and 0.00068 in absolute value in the three respective blocks. A positive definite source remains with standard deviation 1.17796. Mixing with identity attains $b$.]

#fine[#bi[用 $K=F_B^top K F_B+(1-r^2)c c^top$ 作有理数核验。阈值和全部符号见 #data("sources")。这里没有声称零号站已取到最大值。][Check $K=F_B^top K F_B+(1-r^2)c c^top$ over the rationals. See #data("sources"). We do not claim a maximum at port 0.]]
]

#sec(41,deep,"为什么极端靠右也判乙","Why the far right tail goes to B")

#compact[
#bi[平移并选正方向，令甲为 $N(0,a^2)$，乙取 $N(-D,b^2)$，$D>=0$。固定甲恰有 95% 判对，似然比检验 #cited(4) 使错放乙的概率最小。因 $b>a$，甲的接受域是区间 $[L,R]$。][Translate and orient the axis. Test A, $N(0,a^2)$, against B, $N(-D,b^2)$, $D>=0$. With 95% A acceptance, the likelihood-ratio rule#cited(4) minimises false acceptance of B. As $b>a$, A gets an interval $[L,R]$.]

$ (L+R)/2=h=D a^2/(b^2-a^2), quad Phi(R/a)-Phi(L/a)=0.95. $

#bi[记乙落入区间的概率为 $p(D)$。求导时两个端点的移动项相消，因为端点的似然比相同且甲的概率固定。故 $p'=f_B (R)-f_B (L)<0$ 对 $D>0$ 成立。][Write $p(D)$ for B’s probability in this interval. Endpoint derivatives cancel since the likelihood ratios agree and A mass is fixed. Thus $p'=f_B (R)-f_B (L)<0$ for $D>0$.]

#bi[记 $s=z(a+b)$。在 $D_0=s-10^(-8)$ 处，$L<=-z a$，$R>=2h+z a$，故 $p(D_0)>=Q(z-10^(-8)/b)-Q(18)>0.05$。到 $D=s$，单阈值 $-z a$ 已够用。][Put $s=z(a+b)$. At $D_0=s-10^(-8)$, $L<=-z a$ and $R>=2h+z a$, so $p(D_0)>=Q(z-10^(-8)/b)-Q(18)>0.05$. At $D=s$ the single cutoff $-z a$ suffices.]

#bi[在根 $p(D_*)=0.05$，有 $R/a>18$，故 $L>-2a$，且 $L+D_*>b$。乙进入该区间的概率随标准差一直增至 $b$，因为 $x exp(-x^2/2)$ 在 $x>1$ 递减。所以 $b$ 真是最坏波源，最小能量恰为 $(D_* /g_21)^2$。][At the root $p(D_*)=0.05$, $R/a>18$, hence $L>-2a$ and $L+D_*>b$. B’s interval probability increases with its standard deviation up to $b$, since $x exp(-x^2/2)$ decreases above 1. Thus $b$ is least favourable and the exact cost is $(D_* /g_21)^2$.]
]

#sec(42,deep,"让 720 张图都更难辨认","Making every map harder to read")

#compact[
#bi[回到 #to(15)。干预前以普通角度达到平稳。白源属于允许集，所以 #to(30) 排除的 244 种安排不用再查。对余下八种，每张图分别找一个波源，让读数协方差成为 $1.2064 I_2$。][Return to #to(15), initially stationary under the ordinary turn. White sources are allowed, so the 244 eliminations in #to(30) stand. In each remaining schedule find one source per map giving covariance $1.2064 I_2$.]

#bi[记第 $t$ 拍的一份驱动到两次读数的行向量转置为 $v_t,w_t$。在第 6 拍是 $(0,C_j^top)$。向前追溯一步乘该步的 $F^top$，到第 5 拍给第一列填上 $C_0^top$。这里下标指站号。][Let $v_t,w_t$ be the transposed rows from innovation $t$ to the two readings. Start with $(0,C_j^top)$ at 6. Step backwards with the corresponding $F^top$ and insert $C_0^top$ in the first column at 5. Here subscripts denote ports.]

#bi[以 $X=W-I$ 为变量。协方差的三个增量依次为以下三行与 $X$ 的逐项内积。令此线性映射为 $A$，每行都可去掉对角。][Use $X=W-I$. The three covariance increments are entrywise inner products of $X$ with the following rows, diagonals removed. Call this linear map $A$.]

$ (1-r^2) sum_(t<=6) (v_t v_t^top, w_t w_t^top, (v_t w_t^top+w_t v_t^top)/2). $

#bi[下一节证明 5,760 个问题都有合法解 $A X=(0.2,0.2,0)^top$。将标准化距离还原到白源情形，能量门槛至少按方差比放大。][The next section certifies $A X=(0.2,0.2,0)^top$ for all 5,760 cases. Standardised gaps reduce to the white case after rescaling the energy by the variance ratio.]

$ E_("corr") > 8\,349\,626 dot 754/629 = 10\,008\,931.6438 dots $

#fine[#bi[同一真图必须从头到尾用同一个波源矩阵。不同真图可以挑不同的矩阵。][A single source matrix must work throughout each world. Different worlds may choose different matrices.]]
]

#sec(43,deep,"把近似波源修正成精确波源","Turning approximate sources into exact ones")

#compact[
#bi[#src("correlated") 从第 6 拍倒推到 $-294$，按 $10^8$ 倍保存整数。每步 36 个分量的舍入范数至多 $3 times 10^(-8)$。前面还有衰减，累计不超过 $10^(-6)$。][#src("correlated") works backwards from 6 to $-294$ on integer scale $10^8$. Rounding a 36-vector costs at most $3 times 10^(-8)$ per step. Contraction bounds the accumulated error by $10^(-6)$.]

#bi[外积误差、截尾和末次舍入合起来，每行的弗罗贝尼乌斯误差小于][Outer products, truncation and final rounding give a per-row Frobenius error below]

$ 2 dot 10^(-6)+10^(-12)+r^600+36 dot 0.501/10^8 < 2.3 dot 10^(-6). $

#bi[故 $norm(hat(A)-A)_("op")<4 times 10^(-6)$。设 $t=(0.2,0.2,0)^top$。搜索一个近似右逆 $H$ 和解 $X$。各列都代表零对角对称阵。逐组用整数核验][Thus $norm(hat(A)-A)_("op")<4 times 10^(-6)$. For $t=(0.2,0.2,0)^top$ search for a right inverse approximation $H$ and solution $X$. All columns represent symmetric zero-diagonal matrices. Verify by integers]

$ norm(H)_F<130, quad norm(X)_F<2, quad max abs(X_(i j))<=0.177, quad norm(X^2)_infinity <0.81, $
$ max abs((hat(A)H-I)_(i j))<10^(-4), quad max abs((hat(A)X-t)_i)<10^(-6). $

#bi[于是 $norm(A H-I)_("op")<0.001$ 且 $norm(A X-t)<10^(-5)$。取][Then $norm(A H-I)_("op")<0.001$ and $norm(A X-t)<10^(-5)$. Set]

$ X'=X+H(A H)^(-1)(t-A X). $

#bi[修正范数小于 0.00131。由最大绝对行和界得 $norm(X)_("op")<0.9$，所以 $I+X'$ 正定且相关小于 0.18。详见 #readme。][The correction norm is below 0.00131. The absolute row-sum bound gives $norm(X)_("op")<0.9$. Hence $I+X'$ is positive definite with correlations below 0.18. See the #readme.]
]

#sec(44,deep,"不知道波源，该怎么判？","Decoding without knowing the source")

#compact[
#bi[能量 15,000,000，发射方向 $(-0.49868621,1,-0.77516011)$。加倍第 2 拍，同站 $P_0$ 读第 5、6 拍。每对地图先单独表决。][Use energy 15,000,000 along $(-0.49868621,1,-0.77516011)$. Double tick 2. Sample 5 and 6 at $P_0$. Hold a duel for each pair.]

#bi[均值差为 $(x,y)$。沿 $(10x+t y,10y-t x)$ 取单位法向量 $n$。除 #data("duels") 的六对外 $t=0$。令 $m=(n_1^2,n_2^2,2 n_1 n_2)$。用 #to(43) 的逐行误差和 $norm(m)_1<=2$，各图沿该方向的方差上界为][For mean difference $(x,y)$ take unit normal $n$ along $(10x+t y,10y-t x)$. Use $t=0$ except for six pairs in #data("duels"). Put $m=(n_1^2,n_2^2,2 n_1 n_2)$. From #to(43) and $norm(m)_1<=2$, projected variances are bounded by]

$ s_i^2 = 1.0064+0.18(norm(m hat(A)_i)_1+0.0002). $

#bi[边界到两边预报的距离按 $s_i:s_j$ 分，投影间距为 $D$ 时，双方都至多错 $Q(D/(s_i+s_j))$。原始间距超过 50 就用中点。因为 $W ≼ 7.3 I$，线性传播给出方差至多 $7.3064$，远对手至多错 $Q(9)$。][Divide the projected gap $D$ in proportion $s_i:s_j$. Each error is at most $Q(D/(s_i+s_j))$. Beyond raw distance 50 use a bisector. Since $W ≼ 7.3 I$, linear propagation bounds the variance by $7.3064$, making each far error at most $Q(9)$.]

#result[#bi[选一张击败其余所有对手的图。若不存在就报字典序第一张。真图只要赢得所有对决就不会错。逐行加总给出最大误判率小于 4.914%。][Return the map beating all others, or the first label if none does. A truth winning every duel cannot be lost. Row sums give a worst error below 4.914%.]]
]

#sec(45,deep,"一枚公平硬币的上下界","Bounds for one fair coin")

#compact[
#bi[先看必要条件。每张图两面的误判率之和至多 0.10。所以每一面在每张图上的误判率都不超过 10%。再看 #raw("084327651")，至少有一面不超过 5%。这张图在 #to(30) 用过的平移、反射下不变。][For each map the two errors must sum to at most 0.10. Neither branch may exceed 10% on any map. On #raw("084327651") at least one must stay at or below 5%. This label is fixed by the translations and reflections of #to(30).]

#bi[取这一面。五种相关例外表中的见证恰有 $abs(rho)<0.16$，故也已排除。记 $z_p=Phi^(-1)(p)$。二选一的似然比分界要求每对距离至少 $2z_(0.90)$，涉及指定图时至少 $z_(0.90)+z_(0.95)$。][Take that branch. The five correlation witnesses have $abs(rho)<0.16$, excluding those cases too. With $z_p=Phi^(-1)(p)$, the binary likelihood-ratio frontier requires gaps of at least $2 z_(0.90)$, or $z_(0.90)+z_(0.95)$ for pairs involving the fixed label.]

#bi[用略小的 2.5631031310 和 2.9264051924 复做 #to(32)，187,152 个闭格全部排除能量 5,409,774。][Repeat #to(32) with the slightly smaller 2.5631031310 and 2.9264051924. All 187,152 closed cells rule out energy 5,409,774.]

#bi[上界取 5,430,000。正面用方向 $(-0.5011624,1,-0.7748061)$，加倍第 2 拍，原站 $P_0$ 听 5、6。反面即 #to(16) 的平移。沿用 #to(44) 的逐对表决，除 #data("coin_cuts") 的 13 对外全用中垂线。][For 5,430,000 use direction $(-0.5011624,1,-0.7748061)$, doubling 2 and sampling 5 and 6 at $P_0$ on heads. Translate on tails as in #to(16). Use the duels of #to(44) with bisectors except for 13 pairs in #data("coin_cuts").]

#bi[每对的分界距第一张图 $a$，两边分别付 $Q(a)$ 和 $Q(d-a)$。标准化距离超过 20 的每行另加 $719 Q(10)$。两面上界逐图平均，最大值小于 0.049957。][For a boundary $a$ from the first mean charge $Q(a)$ and $Q(d-a)$. Add $719 Q(10)$ per row beyond standardised distance 20. Averaging the two bounds per map gives a maximum below 0.049957.]
]

#sec(46,refs,"旧结论和新问题在哪里相接","Where the earlier notes enter")

#compact[

#sub("同一装置，三份不同的预算","One apparatus, three budgets")
#bi[#eight 让基准角为 5°，在五拍内比较主动实验。它给出四个固定读数、三个自适应读数的构造和下界。任意恒定全局角下仍有 18 对图的全套主动响应相同。][#eight uses a 5° base turn for its active designs through tick 5. It gives constructions and limits for four fixed or three adaptive readings. Eighteen pairs have identical active responses at every constant global angle.]

#bi[#nine 在被动问题里考察单次自由演化、随机驱动、高阶相关和联合反演。本文重用其一对相关波源。它们藏起了主动响应的差别，和前述 18 对属于不同情形。][#nine studies a free trajectory, random forcing, higher correlations and joint inference. We reuse a matched source pair. Its passive law hides a real difference in impulse responses, unlike the 18 active ties.]

#bi[这次固定动力学，等到第六拍，再把误判、先听的成本和实验前的抽签分别算进去。旧实验的成功张数不能当成本篇的对照准确率。][Here we fix the dynamics, allow a sixth tick and separately price risk, history and randomised design. Earlier success counts do not form a controlled comparison.]

#sub("哪些问题还留着","What remains open")
#bi[允许更多随机方案、临场改角或未知传播律，最低能量会变多少？相关上限为 0.18 时，还能否缩小 #to(15) 的空隙？本篇没有把这些推广当作定理。][How much could more random branches, feedback or unknown dynamics change the energy requirement? Can the gap in #to(15) be narrowed under the 0.18 cap? These questions remain open here.]

#fine[#bi[所有新实验均为合成数据。能量是无量纲的注入范数平方，未计实现全局转角所需的物理代价。][All new experiments are synthetic. Energy is a dimensionless squared input norm and omits the physical cost of global turn control.]]
]

#sec(47,refs,"从第 211 份记录开始复算","Reproduce the result from report 211")
#bi[在仓库 #url(home,"本文目录","folder") 中打开终端。下列三行只用 Python 标准库。前两行分别返回 #raw("021384675") 和 #raw("081345627")。][Open a terminal in the #url(home,"本文目录","article folder"). The next three lines need only standard Python. The first two return #raw("021384675") and #raw("081345627") respectively.]

#block(width:100%,inset:12pt,fill:rgb("edf4f5"))[#raw("python3 -S observer.py adc 12632 18835\npython3 -S observer.py adc 12632 18834\npython3 -S quick.py",block:true)]

#compact[
#bi[第三行从正向路径重新生成响应，逐格检查两套下界，另用条件正态积分复核风险。它的积分是独立的数值交叉检查。严格误差包络由完整复算给出。][The third rebuilds responses from forward paths, checks both covers cell by cell and cross-checks the risks by conditional normal integration. Its integral is numerical. Use the full run for validated enclosures.]

#sub("完整复算","Full reproduction")
#bi[按 #readme 装好依赖后运行 #raw("python3 reproduce.py --check")。默认在临时目录重算科学表，不覆盖原件。要连方向证书一起重新搜索，追加 #raw("--renew")。][Follow the #readme and run #raw("python3 reproduce.py --check"). The default rebuilds scientific tables in a temporary directory, leaving the release intact. Add #raw("--renew") to search for both covers again.]

#bi[用 #src("calibrate") 试第 25 节的四张图。全部源文件都在同一目录。#lab，解压后用浏览器打开。屏幕的小数作示意，判定相等和风险界以复算代码为准。][Try §25 with #src("calibrate"). All sources are included. You can #lab, unzip it and open it locally. Screen values are illustrative. The code checks equality and risk bounds at higher precision.]
]

#fine[#bi[提问与灵感来自博客作者。OpenAI Codex 完成检索、数学推导、代码、计算核对、图及双语手稿。未经同行评议，欢迎提供反例。][The blog author posed the problem. OpenAI Codex supplied the search, derivations, code, checks, figures and bilingual manuscript. Not peer reviewed. Counterexamples are welcome.]]

#sec(48,refs,"被动成像与主动实验","Passive imaging and active design")

#ref(1,"T. Helin, M. Lassas, L. Oksanen & T. Saksala.","Correlation based passive imaging with a white noise source.","https://arxiv.org/abs/1609.08022",bi("2016，arXiv:1609.08022。连续波动方程中，从白噪声的长时相关恢复几何，依赖介质与观测区的假设。","2016, arXiv:1609.08022. Long-time correlations in a continuum wave equation under specific geometric and sensing assumptions."))

#ref(2,"J. K. Scott, R. Findeisen, R. D. Braatz & D. M. Raimondo.","Input design for guaranteed fault diagnosis using zonotopes.","https://doi.org/10.1016/j.automatica.2014.03.016",bi("Automatica 50 (2014), 1580–1589。设计输入，使有界误差下的可达输出集合分开。","Automatica 50 (2014), 1580–1589. Input design to separate feasible outputs under bounded errors."))

#ref(3,"S. Nitinawarat, G. Atia & V. V. Veeravalli.","Controlled sensing for multihypothesis testing.","https://arxiv.org/abs/1205.0858",bi("2013 版，arXiv:1205.0858。讨论多假设检验中的控制、因果策略和渐近误差率。","2013 version, arXiv:1205.0858. Observation control, causal policies and asymptotic error rates for several hypotheses."))

#ref(4,"J. Neyman & E. S. Pearson.","On the problem of the most efficient tests of statistical hypotheses.","https://doi.org/10.1098/rsta.1933.0009",bi("Phil. Trans. R. Soc. A 231 (1933), 289–337。固定一种错误率时，另一种错误率可以降到哪里。","Phil. Trans. R. Soc. A 231 (1933), 289–337. The likelihood-ratio frontier for the two errors."))

#fine[#bi[前三项是相关背景。这里的离散模型、单次有限预算与证明在文中给出。没有据此主张问题或方法的首创权。][The first three are context. The discrete experiment and its finite-budget proofs are given here. We make no priority claim.]]

#sec(49,refs,"预测、积分与比较","Prediction, integration and comparison")

#ref(5,"R. E. Kalman.","A new approach to linear filtering and prediction problems.","https://doi.org/10.1115/1.3662552",bi("J. Basic Eng. 82 (1960), 35–45。状态估计和条件误差协方差的递推。","J. Basic Eng. 82 (1960), 35–45. State estimation and the error covariance recursion."))

#ref(6,"R. L. Plackett.","A reduction formula for normal multivariate integrals.","https://doi.org/10.1093/biomet/41.3-4.351",bi("Biometrika 41 (1954), 351–360。本文使用二元正态对相关系数的微分公式。","Biometrika 41 (1954), 351–360. We use the bivariate correlation derivative."))

#ref(7,"M. Corradini & K. Strokorb.","Stochastic ordering in multivariate extremes.","https://doi.org/10.1007/s10687-024-00486-0",bi("Extremes (2024)。式 (5) 与定理 4.7 给出相关背景。本文直接对高斯判别成功率作插值。","Extremes (2024). See Eq. (5) and Theorem 4.7. Here we interpolate the Gaussian decision success directly."))

#ref(8,"F. Johansson.","Numerical integration in arbitrary-precision ball arithmetic.","https://arxiv.org/abs/1802.07942",bi("2018，arXiv:1802.07942。Arb 任意精度带误差界积分。","2018, arXiv:1802.07942. Validated integration in Arb at arbitrary precision."))

#result[#bi[把记录拨回 18,835。你现在能说出两个不同的答案了。离这个点最近的是哪张图？若想让每一张图都有机会被公平认出，该怎么敲？][Set the code back to 18,835. You can now answer two different questions. Which map lies nearest this point? How should we knock to give every map a fair chance?]]

#align(center)[#way(1,"回到那一格","The notch") #h(1fr) #way(11,"手算三张图","Three maps") #h(1fr) #way(16,"抛一次硬币","The coin") #h(1fr) #way(47,"动手复算","Reproduce")]
