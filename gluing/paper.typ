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
#let name = bi("每个人看到的宇宙都是真的，为什么拼不成一个宇宙？","Can three true reports describe an impossible world?")
#let repo = "https://github.com/ik-ki-11/physics-notes"
#let home = repo+"/tree/main/gluing"
#let files = repo+"/blob/main/gluing/"
#let txt(body,sz:9.1pt,c:muted,b:false) = text(font:head,size:sz,fill:c,weight:if b {"bold"} else {"regular"},body)
#let num(n) = if n < 10 {"0"+str(n)} else {str(n)}
#let divider() = line(length:100%,stroke:.5pt+rule)
#set document(title:name, author:"OpenAI Codex",date:none,
  description:bi("三站相容性、整数计数与最小通信量","Three sensors, integer histograms and the price of lost trial labels"))
#set page(width:182mm,height:235mm,margin:(x:16.4mm,top:18.2mm,bottom:17.8mm),
  header:context {
    if counter(page).get().first()>1 {
      set par(leading:0pt,spacing:0pt)
      txt(bi("三份记录","THREE REPORTS"),sz:8.6pt,c:ink,b:true)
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
#set text(font:face,fill:ink,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(15.35pt,14.65pt))
#set par(justify:true,leading:bi(.96em,.85em),spacing:bi(1.55em,1.43em))
#show strong: it=>text(font:head,weight:"bold",fill:ink,size:.93em,it.body)
#show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.82em,fill:blue)
#show math.equation: set text(font:"New Computer Modern Math",size:.994em)
#show math.equation.where(block:true): set block(above:16pt,below:16pt)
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
#let eight = url(repo+"/tree/main/hidden-worlds","《漏看一拍》","Hidden Worlds")
#let nine = url(repo+"/tree/main/quiet-sky","《宇宙只演一次》","Quiet Sky")
#let src(n) = link(files+n+".py",raw(n+".py"))
#let data(n) = link(files+"tables/"+n+".csv",raw(n+".csv"))
#let readme = url(files+"DATA.md","复算说明","reproduction guide")
#let lab = url(repo+"/raw/main/gluing/experiment.zip","下载离线实验","download the lab")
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
#let story=bi("一张地图","ONE MAP")
#let ensemble=bi("丢掉试次编号","LOST TRIAL NUMBERS")
#let bits=bi("最少补多少","HOW MUCH TO SEND")
#let wave=bi("同一片初始波","ONE INITIAL WAVE")
#let deep=bi("推导与证书","PROOFS AND CERTIFICATES")
#let last=bi("阅读与复算","READING AND REPRODUCTION")
#let title(c,e) = block(width:100%,below:8pt)[#set par(leading:.5em,justify:false)
    #txt(bi(c,e),sz:bi(27.6pt,26.3pt),b:true,c:ink)]
#let refs=bi("阅读与复算","READING AND REPRODUCTION")
#let ref(i,who,t,url,note)=block(width:100%,above:12pt,below:13pt)[
  #grid(columns:(24pt,1fr),column-gutter:3pt,
    [#txt("["+str(i)+"]",c:blue,b:true,sz:9.8pt)#label("r"+str(i))],
    [#set text(size:14.42pt)
     #set par(leading:.61em,spacing:.57em,justify:false)
     #strong(who) #link(url,text(fill:blue,t)) #linebreak() #text(fill:muted,note)])]

#txt(bi("物理随笔     /     双环实验","PHYSICS NOTES     /     TWO RINGS"),c:teal,b:true,sz:10pt)
#v(13pt)
#title("每个人看到的宇宙都是真的，\n为什么拼不成一个宇宙？","Can three true reports describe\nan impossible world?")
#v(8pt)
#bi[三座测站各寄来一个数。任挑两封信，我都能画出一张地图，按它造好仪器，真的测到这两个数。拆开第三封信，所有地图却都被淘汰了。][Three stations send one number each. Pick any two letters and I can draw a map, build the apparatus and reproduce both readings. Open the third letter and every map fails.]
#pic("cycle",bi("圆里是读数。每条边旁写着一张能重现那一对读数的地图。相同或相反指隐藏的选择。","Each circle shows a reading. Each edge names one map reproducing that pair. Equal or opposite refers to a hidden choice at each end."))
#bi[要是三封信都来自真实实验，只是丢了试次编号，最少补多少信息，才能把它们拼回去？][Suppose all the letters came from real trials and only the trial numbers were lost. How much information would put the counts back together?]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("合成实验   ·   未经同行评议","SYNTHETIC EXPERIMENT   ·   NOT PEER REVIEWED"))
#sec(1,story,"先拆开三封信","Open the letters")
#bi[用 $X,Y,Z$ 记三站读数。先看下面三次实验。每一行都是真实可做的，粗体是收信人拿到的两个数。][Call the readings $X,Y,Z$. Each row below is a feasible experiment. Only the two numbers in bold reach a particular reader.]
#tab((1.6fr,1fr,1fr,1fr),bi("地图","Map"),[$X$],[$Y$],[$Z$],
[`012345687`],[*40*],[*0*],[−40],
[`021354687`],[120],[*0*],[*40*],
[`012354687`],[*40*],[40],[*40*])
#bi[三位收信人对账，重叠的数字完全相同。把它们抄到一行，就是 $(40,0,40)$。猜猜丢掉的是哪条物理信息？][The readers agree on every shared number. Copy them onto one line and you get $(40,0,40)$. What physical constraint went missing?]
#result[#bi[同一张地图必须让三对测站同时成立。把“每一对都存在一张图”写成“存在一张图适合每一对”，交换了两个量词。][A single map must work for all three pairs. The statements “for each pair there is a map” and “there is a map for every pair” exchange two quantifiers.]]

#bi[接下来我想弄清三件事。能不能省去逐张核对，直接看出矛盾？把单次读数换成许多次的计数，究竟漏了多少？允许初始波形随意改变，这种矛盾还在吗？][Can we see the contradiction without checking every map? How much is lost if we keep counts over many trials? Does the obstruction survive if the initial wave can vary freely?]
#fine[#way(4,"纸笔反证","Pencil proof")　#way(12,"丢掉编号","Lost labels")　#way(16,"最小计数器","Smallest counter")　#way(25,"初态自由","Free waves")]

#sec(2,story,"先接线，再让波走两步","Wire the rings before launching a wave")
#bi[沿上环把九个位置编号 $0,…,8$。同一位置 $x$ 在下环的编号是 $rho(x)$。地图就是把这九个数顺次写下来。两环都按模 9 前进。三座有名字的站 $P_i$ 固定在两环的 $3i$ 号，所以还有 $6! = 720$ 种接法。][Label the upper ring $0,…,8$. At the same site $x$, the lower ring reads $rho(x)$. A map lists those nine lower labels in order. Each named station $P_i$ sits at $3i$ on both rings, leaving $6! = 720$ wirings. All steps are modulo nine.]

#bi[每处有两个方向 $d=±1$，各有上下两条实振幅。每拍先在每个方向转动这对振幅，再各沿自己的环走一格，最后乘 $r=0.97$。][Each direction $d=±1$ carries two real amplitudes at every site. Each tick rotates the pair, shifts each component along its ring and multiplies both by $r=0.97$.]
$ R=mat(c,-s;s,c), quad (c,s)=frac(1,101)(99,20). $
$ x_"upper"'= x+d, quad x_"lower"'=rho^(-1)(rho(x)+d). $
#bi[听筒 $C_i$ 把本站四个数相加再除以 2。三行正交归一。由静止发射 $C^top u$，每站四个通道各得 $u_i/2$。前两场实验只在第 2 拍改用 $R^2$，第 0 拍是刚发射的时刻。][Microphone $C_i$ adds the four local entries and divides by two. The rows are orthonormal. Starting at rest, launch $C^top u$, placing $u_i/2$ in each local channel. In the first two experiments only tick 2 uses $R^2$. Tick 0 is the launch.]
#fine[#bi[延续 #eight、#nine 和 #url(repo+"/tree/main/one-knock","《只敲一次》","One Knock") 的仪器。只比较同一套标记、时钟和实验设置下的预报。][The apparatus follows #eight, #nine and #url(repo+"/tree/main/one-knock","《只敲一次》","One Knock"). Compare predictions only with the same labels, clock and protocol.]]

#sec(3,story,"一个负号不能丢","Keep the minus sign")
#bi[发射 $u=(1,-2,-1)^top$，只读第 2 拍。一直沿同一环走两格到不了测站，只剩换环的路。令 $M_(i j)$ 数一数从 $i$ 先走上环、再走下环到 $j$ 有几个方向。][Launch $u=(1,-2,-1)^top$ and read tick 2 only. Two steps on the same ring miss every station. Let $M_(i j)$ count directions taking $i$ to $j$ by going upper first, lower second.]
$ M_(i j)=sum_(d=±1) bold(1){rho(3i+d)=3j-d}. $
#pic("paths",bi("虚线表示第二次转动时换环。反向走同一条路，会交换上下环的先后。","Dotted lines mark a switch on the second rotation. Reversing a route exchanges the order of the rings."),width:90%)
#bi[第一次转动后，上下振幅的系数为 $c-s,c+s$。第二次换环各乘 $+2s c,-2s c$。提出公共因子，三个听筒就只需记整数了。][The first rotation gives factors $c-s,c+s$. Switching next contributes $+2s c,-2s c$, respectively. Factor out the common scale to get integer readings.]
$ y=(79M^top-119M)u, quad y_"phys"=kappa y, $
$ kappa=frac(r^2 dot 3960,4 dot 101^3) approx 0.000904096. $
#fine[#bi[这里 $M$ 的行是起点，听筒按终点收数。符号和转置可以用第一张图核对。][Rows of $M$ label origins. Microphones collect arrivals. Check the signs and transpose on the first map.]]

#sec(4,story,"不用翻完 720 张图","A contradiction by hand")
#bi[每一行、每一列至多用掉两个方向。记 $a=M^top u,b=M u$，各分量都是 $[-4,2]$ 内的整数。知道 $79a_i-119b_i$ 就能分别读出两项，因为两组解之差须为 $(119t,79t)$。][Each row and column uses at most two directions. Entries of $a=M^top u,b=M u$ are integers in $[-4,2]$. The number $79a_i-119b_i$ fixes both entries since any two solutions differ by $(119t,79t)$ for integer $t$.]

#bi[于是 40 要求 $a_i=b_i=-1$，0 要求两项都为零。把与 $u$ 点乘的三元组列出来，行和列都只有以下选项。][Thus 40 forces $a_i=b_i=-1$ and 0 forces both entries to vanish. Listing possible dot products with $u$ gives exactly two options per row or column.]
$ A(t)=(t,t,1-t), quad B(t)=(t,0,t), quad t in {0,1}. $
#bi[第 0、2 站用 $A$，第 1 站用 $B$。第 0 站的行和列共用对角元，故用同一个 $x_0$。第 2 站同理。再看 $M_(0 1)$ 和 $M_(1 0)$，两者都是 $x_0$，迫使第 1 站的列和行也都选 $x_1=x_0$。][Stations 0 and 2 use $A$, station 1 uses $B$. At station 0 the diagonal forces the row and column to use the same bit $x_0$. Likewise at station 2. Since $M_(0 1)=M_(1 0)=x_0$, both bits at station 1 equal $x_0$.]
#result[$ x_0=x_1, quad x_1=x_2, quad x_2=1-x_0. $]

#bi[第二条对第 1、2 站重复刚才的推理，最后一条只要对一下第 2 行与第 0 列的交点。矛盾已经出现，连矩阵都填不完。][Repeat the argument for stations 1 and 2. The last equation compares row 2 with column 0 at their intersection. We cannot even finish the matrix.]

#sec(5,story,"绕一圈，名字换回来了么？","Do the labels come back unchanged?")
#bi[把“相同”写成 0，“相反”写成 1，得到边上的数 $e_(i j)$。它记录的是两端选择的差，运算模 2。][Write 0 for equal and 1 for opposite. Edge labels $e_(i j)$ should be differences between endpoint choices, computed modulo two.]
$ e_(i j)=x_j-x_i quad ==> quad e_(0 1)+e_(1 2)+e_(2 0)=0. $
#bi[反过来，若和为零，任选一个起点，沿边依次填数，最后也能闭合。我们的和是 1。即使把某站两种选项的名字互换，也只会翻动两条邻边，不会改变这个和。][Conversely, a zero sum lets us choose a starting bit and propagate it consistently. Our sum is one. Swapping names at any station flips two incident edges, preserving the sum.]
#sub("这就是一次上同调计算","A first cohomology calculation")
#bi[图上任意边标记构成三维空间。由顶点作差产生的只有两维，常数选择在作差时消失。取商后还剩一位。这里三角形只画边，不填面。][The graph has a three-dimensional space of edge labels. Vertex differences span two dimensions since constant choices disappear. One bit remains in the quotient. The triangle here has edges but no filled face.]
$ H^1(C_3,bb(F)_2)=frac(bb(F)_2^3, "im" d^0) ≃ bb(F)_2. $
#bi[它量出三份约束间的冲突。这个圈画在收信人的纸上。拿它推断宇宙本身有几个洞，就把两种空间混在一起了。][This detects a conflict among reports. The loop lives on the readers’ page. Counting holes in the physical universe from this number would conflate two different spaces.]

#sec(6,story,"还差一条全局守恒条件","One more global constraint")
#bi[什么样的非负整数矩阵真的能接出来？除了每行每列的和至多为 2，还要所有元素的和为偶数。这两条也足够。][Which nonnegative integer matrices are physically wireable? Every row and column sum must be at most two, and the total must be even. Together these conditions suffice.]

#bi[把六个自由编号按模 3 分成正一、负一两组，每组三个。$M$ 数跨组接线。置换从正到负和从负到正的数目相同，故总数为偶。][The six free labels form two residue classes, $+1$ and $-1$ modulo three, each of size three. The matrix counts crossings. A permutation sends equally many in the two directions, so the total is even.]
#sub("从矩阵造回地图","Build the map back")
#bi[在行与列之间画 $M_(i j)$ 条边。度至多二，连通块只能是路径、偶圈或孤点，包括两条平行边围成的小圈。沿每一块交替涂两色。奇数条边的路径有偶数条，配对后让它们从不同颜色开始。][Draw $M_(i j)$ edges from row $i$ to column $j$. Degree at most two leaves paths, even cycles and isolated points, including two-edge cycles. Alternate two colours. There are an even number of odd-length paths. Pair them and start each pair with opposite colours.]

#bi[两色各自是部分匹配，且条数相同。用一种色接正到负，另一种接负到正。剩余位置在同组内一一补齐，不会给 $M$ 增添新边。][Each colour is a partial matching and their sizes agree. Wire one from positive to negative and the other in reverse. Match the unused positions within each residue class. No new crossing is added.]
#fine[#bi[这是存在性证明。相同的 $M$ 可以有许多张实现它的地图。][This proves existence. Many maps can realize the same $M$.]]

#sec(7,story,"348 份假记录，只有一份走到最后","Only one of 348 survives to the last test")
#bi[把 720 张图产生的不同三元组记作 $Y$。把三对投影各自允许的数拼回三元组，得到 $J$。$J$ 有 573 项，$Y$ 只有 225 项。逐一检查差集。][Let $Y$ contain the distinct triples from 720 maps. Join the three pair projections to form $J$. There are 573 triples in $J$ and only 225 in $Y$. Test their difference in the following order.]
#tab((2.8fr,1fr),bi("首次失败之处","First failure"),bi("份数","Count"),
bi("交点处没有支持，删到空集","Pruning empties a domain"),[241],
bi("能填完，但只能填出奇数总和","Matrices exist, all totals odd"),[106],
bi("局部选项都活着，却没有矩阵","Pruning stalls, no matrix exists"),[1])
#bi[剪枝时，行选项在某格填 2，若那一列的所有选项都不填 2，就划掉该行选项。列也一样，反复做。最后对余下选项逐一拼接，检验偶数条件。比如 $(278,159,0)$ 只能拼出总和 5。][If a row puts 2 in a cell and no column option can match it, delete the row option. Repeat symmetrically to a fixed point. Then enumerate remaining matrices and check parity. For instance $(278,159,0)$ forces total five.]

#bi[用最大分量误差量距离。开篇那份离最近真记录 $(79,0,79)$ 差 $39 kappa$。若两边都能受扰，它们的闭误差盒在 $frac(39 kappa,2)$ 首次相交。最远两份的距离是 $118 kappa$，另有 42 份只差一格。][In maximum norm our opening report is $39 kappa$ away from the nearest true triple $(79,0,79)$. Closed boxes around both first touch at $frac(39 kappa,2)$. Two reports are as far as $118 kappa$, while 42 are just one unit away.]
#fine[#src("matching")　#data("ghosts")　#data("cycle")]


#sec(8,deep,"给听筒加一个乘法器","Put a multiplier behind the sensor")
#bi[如果不许查整张表，只许把三个整数加、乘，再检验等式，要乘到几次才能抓住所有假记录？把 $(1,X,Y,Z)$ 与自己做 $d$ 次张量积，相同单项式只留一份，记成 $v_d$。它有 $binom(d+3,3)$ 个坐标。][Suppose we can add and multiply the three integers and test equations, with no lookup of triples. How high a degree is needed? Tensor $(1,X,Y,Z)$ with itself $d$ times and keep one copy of each monomial. Call the $binom(d+3,3)$ coordinates $v_d$.]
#pic("degrees",bi("每种测试都要让全部 225 个真点通过。纵轴数仍能通过这类全部测试的假点。","All 225 realisable points must pass each test. The vertical axis counts false points passing every test in the class."))
#bi[实系数多项式要求在所有真点上等于零。到九次，真点排成的矩阵有 220 列，秩也是 220，连一条非零等式也没有。十次有 286 列，行秩 225；每个假点单独添一行都升到 226。][For real polynomials we require zero at every true point. At degree nine the matrix of true rows has 220 columns and rank 220. There is no nontrivial equation. At degree ten it has 286 columns and rank 225. Appending any one false row raises the rank to 226.]
#fine[#bi[这些秩模素数 1 000 003 已经达到行列数给出的上限，故在实数上也成立。][The ranks already reach the size bounds modulo the prime 1 000 003. Hence they hold over the reals.]]

#sec(9,deep,"同一批乘积，保留余数能早一步","Remainders save one degree")
#bi[只改最后一步。允许整数系数的多项式对某个正整数取余。最简单的一条检验来自 $u^top M^top u=u^top M u$。][Change the last step. Allow any integer polynomial to be checked modulo a positive integer. The identity $u^top M^top u=u^top M u$ immediately gives one such check.]
$ X-2Y-Z equiv 0 quad ("mod" 40). $
#bi[它一次排除 210 份。开头的 $(40,0,40)$ 却能过关。怎样保证已经用完了某次以下的所有同余，连任意大的模数也没漏？][This eliminates 210 reports but misses $(40,0,40)$. How can we cover all congruences up to a given degree, even with arbitrarily large moduli?]
$ L_d=sum_(y in Y) bb(Z) v_d(y). $
#bi[把真点生成的整数格记作 $L_d$。在格内就一定通过，整数线性组合会保留每条同余。在格外，整数矩阵的标准形把商群分成循环群和自由部分，挑一个非零分量就能给出有限模数的反证。][An integer combination of true rows passes every congruence. Conversely, outside their lattice $L_d$, Smith normal form splits the quotient into cyclic and free parts. A nonzero component can be detected in a finite cyclic quotient.]
#result[#bi[八次还剩三份，分别为 $(40,0,40)$、$(80,0,0)$、$(120,-40,40)$。九次逐层模 2 检验就能抓住最后三份，换回原坐标对应模 2 的幂。][Three survive degree eight, namely $(40,0,40)$, $(80,0,0)$ and $(120,-40,40)$. Successive binary tests at degree nine catch all three, using powers of two on the original coordinates.]]
#fine[#bi[这里比较原始整数坐标上的最高次数。测试条数、存储、运算量另算。逐项误差小于 $kappa/2$ 可先舍入，刻度失准时不能直接套用。][This prices degree on the raw integer alphabet. Test count, storage and runtime are separate. Round first for errors below $kappa/2$ with correct calibration.]]

#sec(10,deep,"怎样把无限多个模数查完","How to finish checking all moduli")
#bi[对满列秩的真点矩阵 $T$，取素数 $p$。若 $T w=0$ 模 $p$，假行 $v$ 却有 $v w eq.not 0$ 模 $p$，就得到了证据。真行与幸存行的点积都能被 $p$ 整除，可以继续向下查。][Take a prime $p$ and a true matrix $T$ of full column rank. If $T w=0$ modulo $p$ but a false row has $v w eq.not 0$ modulo $p$, we have a certificate. On every surviving row the product is divisible by $p$.]

#bi[把模 $p$ 的核基化成行最简形，有 $k$ 个主元。用对应的点积除以 $p$ 替换这 $k$ 列，保留其他列。变换可逆，逆变换有整数系数。真行和幸存者同时变换，格成员关系不变，格指数除以 $p^k$。][Reduce a basis of the modular nullspace to echelon form with an identity on $k$ pivots. Replace the pivot columns by their corresponding dot products divided by $p$. Leave other columns alone. This has an integer inverse. Applying it to all surviving rows preserves membership and divides the lattice index by $p^k$.]

#bi[反复做直到模 $p$ 满列秩。这个素因子就清完了，其他素因子的指数未变。把先前的分母乘回去，每次拒绝都等价于原坐标的一条同余。][Repeat to full rank modulo $p$. Its index factor is exhausted and other primes are unaffected. Clearing earlier denominators turns each rejection into a congruence on the original coordinates.]

#bi[指数整除任一非零最大子式。到八次为止，程序取若干子式的最大公因数，除去已查清的素因子，余数须为 1。九次已无幸存者，提前停止。][The index divides every nonzero maximal minor. Through degree eight the program strips verified primes from a gcd of minors and requires remainder one. At degree nine there are no survivors to certify.]
#fine[#src("lifts")　#data("places")　#data("first_test")]

#sec(11,ensemble,"换一场实验，丢掉试次编号","A new experiment loses its trial numbers")
#bi[这回只从 $P_0$ 发射，$u=(1,0,0)^top$，只听第 3 拍。第 2 拍仍转双倍角。以 $eta=r^3/(2 dot 101^4)$ 为一格。720 张图给出 404 种整数三元组。][Now launch only at $P_0$, with $u=(1,0,0)^top$, and listen only at tick 3. The second turn is still doubled. Use $eta=r^3/(2 dot 101^4)$ as the unit. There are 404 distinct integer triples from 720 maps.]

#bi[每次重置，可以换地图。三部记录器各存一对读数，分别给出 $X Y,X Z,Y Z$ 的计数表。它们来自同一批试次，试次号却被擦掉了。想恢复的是 404 格的三站联合计数，不要求顺序，更不要求倒推各次地图。][Reset before each trial. The map may change. Three recorders retain pair tables for $X Y,X Z,Y Z$ from the same trials, with trial labels erased. Recover the 404-cell joint histogram. Neither the order of trials nor the individual maps are targets.]
#result[#bi[如果每次用同一张图、激励不变且没有噪声，重复再多次也只会占一格。接下来的计数问题需要允许不同试次用不同图。][With one fixed map, identical pulses and zero noise, repetition fills only one cell. The counting problem needs a family of trials that can use different maps.]]

#bi[令 $B$ 的每一列代表一个真三元组，在它的三个配对格各写 1，别处写 0。联合计数 $h$ 留给我们的是 $B h$。两种解释之差一定落在 $ker B$。][For each true triple write a column of $B$ with a one in its three pair cells and zeros elsewhere. We keep $B h$ from a histogram $h$. Two explanations must differ by a vector in $ker B$.]

#sec(12,ensemble,"两个立方体恰好藏住全部歧义","Two cubes hide all the ambiguity")
#bi[一条配对如果只在一个三元组里出现，这个三元组的计数就定了。把它从三张表扣掉，继续做。四轮依次剥掉 329、51、7、2 格。剩下 15 格。][A pair appearing in just one triple fixes that triple’s count. Subtract it from all three tables and continue. Four rounds peel off 329, 51, 7 and 2 cells. Fifteen remain.]
#tab((.55fr,1.45fr,1.7fr),bi("箱","Box"),[$(X_0,X_1)$],bi("Y 与 Z 各用一对","Each of Y and Z"),
[1],[(−31799180, 0)],[(80952011, 92139201)],
[2],[(8596780, 0)],[(99565991, 92139201)])
#bi[每箱把三对数自由组合，八个角都能做出来。两箱只共用 111 角。把下标和为偶数的角加一，奇数的减一。任意一对坐标固定后，第三个坐标有两种取值，恰好一加一减。][Each box contains all eight combinations of its three pairs. They share only corner 111. Add one at even-parity corners and subtract one at odd corners. Fix two coordinates and the two values of the third give opposite changes.]
$ h_j=(e_(X_0)-e_(X_1)) ⊗ (e_(Y_0)-e_(Y_1)) ⊗ (e_(Z_0)-e_(Z_1)). $
#bi[这两个秩一张量 $h_1,h_2$ 就是全部自由度。各自删去 000 角，剩余格能全部剥完。于是任何核向量减去这两个角所定的倍数便是零。整数输入给出整数系数。][These rank-one tensors $h_1,h_2$ exhaust the freedom. Remove both 000 corners and every remaining cell peels away. Subtracting the multiples fixed by those two entries kills any kernel vector. Integer entries give integer multiples.]
#fine[#src("population")　#data("cubes")　#data("population")]

#sec(13,ensemble,"七个角和八个角差在哪儿","Seven corners or eight?")
#pic("boxes",bi("左图用七个真角的带符号组合复制缺角的三对读数。右图八个角一起改变，三张表丝毫不变。","Left, seven signed corners reproduce the missing corner’s pairs. Right, eight corners can change without altering any pair table."))
#bi[把每种带站名的读数画成点，同现的配对画成边，真三元组才填面。有 189 个点、801 条边、404 个面，整体连通。定向边界为 $Y Z-X Z+X Y$，把 $X Z$ 那组行反号就得到 $B$。][Make a vertex for each reading with its station label, an edge for each observed pair and a face for each true triple. The connected complex has 189 vertices, 801 edges and 404 faces. Its oriented boundary is $Y Z-X Z+X Y$. Negating the middle block gives $B$.]

#bi[因此二阶同调就是两个箱子的整数核，秩 2。一阶同调的秩是 $801-189+1-402=211$。前者问改动哪些面不留痕迹，后者问哪些闭边拼不出带符号的面。][Second homology is the integer kernel from the two boxes, of rank two. The first homology rank is $801-189+1-402=211$. The former describes invisible changes of faces. The latter probes closed edge chains that cannot be filled with signed faces.]
#fine[#bi[这里填了真面，系数是整数。第 5 节在三站约束图上模 2 运算。两处的空间和系数都不同。][Here true faces are filled and coefficients are integers. Section 5 used a graph of constraints and binary coefficients.]]

#sec(14,ensemble,"有负号的解释，能当概率吗？","Can a signed explanation be a probability?")
#bi[三对投影放行 924 份，其中 520 份是假记录。固定一项 $X=x$，把它出现时的每一对 $Y,Z$ 连边。若目标的 $y,z$ 落在不同连通块，设 $S$ 是含 $y$ 的那块。][Of 924 joined triples, 520 are false. Fix $X=x$ and join $Y,Z$ whenever they occur with that value. If the proposed $y,z$ lie in different components, take the component $S$ containing $y$.]
$ bold(1){X=x,Y in S} - bold(1){X=x,Z in S}. $
#bi[上式对每个真点为零，对目标为 1。轮换三站，共抓到 501 份。余下 19 份各有一个缺 000 的七角箱。用 $b$ 表示三对配对列，逐对消去即得][This vanishes on every true point and equals one at the target. Cycling through the three stations detects 501. Each of the other 19 has a seven-corner box missing 000. Write $b$ for a column of pair indicators. Cancellation gives]
$ b_(000)=b_(001)+b_(010)+b_(100)+b_(111)-b_(011)-b_(101)-b_(110). $
#bi[所以这 19 个边界连整数系数都能补好。可是要单独重现缺角的三张点质量表，非负性迫使每项坐标都等于指定值，只能用缺角自己，仍然无解。][Thus these boundaries admit even integer fillings. Yet to reproduce three point-mass tables with nonnegative weights, every coordinate must take its specified value. This would require the missing corner itself.]
#fine[#bi[上式的三位数字是下标。闭边能填与能否填成非负概率是两道检验。][The three digits are subscripts. A signed filling and a nonnegative probability answer separate questions.]]

#sec(15,ensemble,"掺进去多少才露馅？","How much contamination is detectable?")
#bi[从 720 张图等概率得到基准三张表。把比例 $alpha$ 换成第 168 号假记录的三张表。它的箱子取 $X=(-11601200,0)$，$Y,Z$ 都取 $(72697201,84298401)$。缺的是 000。][Start with the pair laws from uniform sampling of the 720 maps. Replace a fraction $alpha$ by the pair laws of false report 168. Its box uses $X=(-11601200,0)$ and $(72697201,84298401)$ for both $Y,Z$. Corner 000 is missing.]

#bi[查全表，真图中 $X_0 Y_0$ 一出现就必有 $Y_0 Z_1$。前者有 1 张，后者有 2 张。掺入的假记录只给前者加量。于是][Across the entire atlas $X_0 Y_0$ implies $Y_0 Z_1$. The events occur on one and two maps, respectively. The false record increases only the first. Hence]
$ (1-alpha)/720+alpha <= frac(2(1-alpha),720). $
#bi[反向用七角公式。要扣量的 011、101、110 原来各有 2、1、1 张图的份额，恰好够扣到等号。][Conversely, the seven-corner formula draws on corners 011, 101 and 110 with multiplicities two, one and one. They suffice right up to equality.]
#result[$ alpha_"max" = 1/721. $]

#bi[对每个缺角，允许沿两个完整箱子重分配，消去两个系数。520 个上限依次为 0、$1/721$、$1/181$、$1/145$，各占 501、1、10、8 份。这里给的是精确概率表。][Allow redistribution along both complete boxes and eliminate their two coefficients. The 520 caps are 0, $1/721$, $1/181$ and $1/145$ with counts 501, 1, 10 and 8. This calculation assumes exact probability tables.]
#fine[#data("holes")　#data("boxes")]


#sec(16,bits,"400 次实验，为什么差一位？","Why does one extra bit matter?")
#bi[先定价。三张双站计数表已经免费交到解码者手里。站与站之间如何同步不计价。另有一台看得到完整三元组的仪器，只算最后交出去的定长消息。要求每一批 400 次实验都解对。][Fix the price first. The decoder has all three exact pair tables for free. Synchronisation is free. Another device sees complete triples. Charge only the fixed-length message it sends at the end. Require zero error on every batch of 400.]
#tab((2.5fr,1fr,1fr),bi("仪器允许做什么","Encoder rule"),bi("符号数","Symbols"),bi("位数","Bits"),
bi("可按双站表重新编号","Index within each fibre"),[2 678],[12],
bi("每次加一个固定群元素","Add a fixed group element"),[5 430],[13])
#bi[第二行只需认出两个事件。第 12 节第一个箱子出现 000 就加 3，第二个箱子出现 000 就减 1600。其余事件不动。初值为零，始终模 5430。][The second row needs only two events. Add 3 at corner 000 of the first box in §12 and subtract 1600 at corner 000 of the second. Ignore everything else. Start at zero and reduce modulo 5430.]
#result[#bi[不必存整批记录，就能在计数过程里补上两个自由度。代价是计数器的取值范围得稍大一些。][A running sum can recover both missing degrees of freedom without storing the batch. It needs a slightly larger alphabet.]]
#fine[#bi[直接发送预定有限交换群中的和，按整个群的大小计价。末端不另行编码。一般有状态机器的内存另算。][Send the group sum directly, charging for the entire fixed finite abelian group. No final recoding. General state machines are a different problem.]　#lab]

#sec(17,bits,"把同一张表的所有答案画出来","Draw every answer to one set of tables")
#bi[给定三份双站表，所有相容的三站表叫作一个纤维。沿 $h_1,h_2$ 两个方向，把各箱四个独享正角中的最小数都退到零。这样只会增加负角，不会出现负数。以此为原点。][All joint tables with the same pair counts form a fibre. Move backwards along both $h_1,h_2$ until each box has minimum positive-sign count zero. This only increases the negative-sign counts. Use that table as origin.]

#bi[两箱各有三个独享负角，最小数分别记 $M,K$。共享的负角有 $D$ 个。回加 $m h_1+n h_2$ 后所有格非负，恰好要求][Let $M,K$ be the minima on the three private negative corners of each box. Write $D$ for the shared count. Adding $m h_1+n h_2$ keeps every cell nonnegative exactly when]
$ 0<=m<=M, quad 0<=n<=K, quad m+n<=D. $
#bi[原点至少花掉 $3(M+K)+D$ 次。这个下界能做到，让每个独享负角取本箱的最小数，其余只留共享角。多余试次填在箱外。可把 $M,K$ 都截到 $D$，再把余量给 $D$。][The origin costs at least $3(M+K)+D$ trials. Equality is attained by setting every private negative corner to its box minimum, leaving only the shared cell otherwise. Pad outside the boxes if needed. We may clip $M,K$ at $D$ and then spend the slack on $D$.]

#bi[写 $s=M+K$，取 $D=N-3s$，切掉的右上小三角边长 $t=max(0,s-D)$。格点数为][Write $s=M+K$, take $D=N-3s$ and set $t=max(0,s-D)$. Removing the upper triangle leaves]
$ (M+1)(K+1)-frac(t(t+1),2). $

#sec(18,bits,"编号器和加法器看见不同的图","An index and a sum see different sets")
#bi[固定 $s$ 后，$M,K$ 越接近越好。查 $ceil(s/2)<=400-3s$ 的整数 $s$，最大值在 $M=52,K=51,D=91$ 取得。][For fixed $s$, balance $M,K$ as evenly as possible. Check integers with $ceil(s/2)<=400-3s$. The maximum is attained at $M=52,K=51,D=91$.]
$ 53 dot 52 - (12 dot 13)/2 = 2678. $
#bi[只要收发双方约好排序规则，就可以从零开始发序号。反过来，抽屉原理禁止用更少的符号。][Agree on a sorting rule and send the zero-based index. Conversely the pigeonhole principle forbids any smaller alphabet.]
#pic("fibre",bi("左边是同一组表的 2 678 种填法。右图浅色是所有可能差值，深色的 5 423 个点必须分配不同的群元素。红点是最优加法器的几个零值，刚好在浅色边界外。","Left, 2,678 fillings of one fibre. Right, all feasible differences in pale blue. The 5,423 dark points need distinct group labels. Red dots show some zeros of the optimal sum just outside the pale boundary."))
#fine[#bi[右图的坐标是有正负的变化量。下一节推导这块六边形的形状。][The right panel uses signed differences. The next section derives this hexagon.]　#data("fibres")]

#sec(19,bits,"一次固定的加法得管住所有表","One fixed sum must work across fibres")
#bi[两份双站表完全相同的联合计数，相减只能得到 $v=m h_1+n h_2$。每个箱子有七个独享格，共享格的差是 $-m-n$。正负质量相等。因此实现这个差最少要做][The difference between two joint histograms with identical pair tables is $v=m h_1+n h_2$. Each box has seven private cells. The shared difference is $-m-n$. Positive and negative masses agree. The smallest batch realising this difference has size]
$ L(m,n)=frac(7(abs(m)+abs(n))+abs(m+n),2). $
#bi[取 $v$ 的正部和负部就是两份实例。少于 $N$ 次时给两边添加相同的试次。因而 $L<=N$ 的每个整数点都真的要防。][Take the positive and negative parts of $v$ as the two examples. Pad both equally to reach $N$. Thus every lattice point with $L<=N$ must be considered.]

#bi[固定加法器在这个差上的输出必形如 $m a+n b$，其中 $a,b$ 是两种箱子改动的净效果。所有 $L<=200$ 的点，任意两点之差都满足 $L<=400$，所以必须两两给不同结果。逐行数得 5423 点。][A fixed sum changes by $m a+n b$ for two group elements $a,b$. Any two points satisfying $L<=200$ differ by a point with $L<=400$, by the triangle inequality. Their labels must all be distinct. Counting rows gives 5423 points.]
#result[#bi[关键在于，这些差可以来自不同的双站表。一台加法器却得同时避免所有冲突。][Different differences may arise in different fibres. A single additive device must avoid all those collisions at once.]]

#sec(20,bits,"把最后七种可能也排掉","Rule out the last seven sizes")
#bi[所有输出为零的差构成二维整数子格。指数就是能得到的差值符号数。取最小水平步长 $a$，再取最小正纵步长 $c$，把对应横坐标化到 $0<=b<a$，就得到一组基][Differences mapped to zero form a sublattice. Its index is the number of attainable difference symbols. Choose the shortest positive horizontal step $a$ and the smallest positive vertical displacement $c$. Reduce the latter’s horizontal component to $0<=b<a$. This gives a basis]
$ (a,0), quad (b,c), quad "index"=a c. $
#bi[对指数 5423 到 5429，逐一分解 $a c$。若 $a<=100$，第一根向量已失败。否则逐个试 $b$，在 $n=0,c,2c,…,100$ 查 $m equiv b (n/c)$ 模 $a$。每个格都找到非零短向量。][Factor each index from 5423 through 5429. For $a<=100$ the first vector already fails. Otherwise try each $b$ and scan $n=0,c,2c,…$ up to 100 for $m equiv b (n/c)$ modulo $a$. Every lattice has a short nonzero vector.]

#bi[最后检查 $3m-1600n$ 模 5430。$L<=400$ 的 21559 个点中，只有原点取零。但 $(-80,27)$ 也取零，且 $L=401$。多做一次实验，这台计数器就有反例。][Now evaluate $3m-1600n$ modulo 5430. Of the 21559 points with $L<=400$, only the origin gives zero. Yet $(-80,27)$ also gives zero and has $L=401$. One extra trial already breaks this counter.]
#fine[#bi[可忽略 $n<0$，取相反向量即可。每个失败格的短向量都存入表中。][Negation covers $n<0$. A short vector for every rejected lattice is tabulated.]　#src("bits")　#data("short_vectors")]

#sec(21,bits,"多花一位只是 400 的巧合吗？","Is the extra bit a coincidence at 400?")
#bi[设 $F(N)$ 是最大纤维大小，$C(N)$ 是 $L<=N/2$ 的整数点数。由第 17 节，放松为实数并完成平方得到][Let $F(N)$ be the largest fibre and $C(N)$ the point count for $L<=N/2$. Relaxing §17 to real variables and completing the square gives]
$ F(N)<=max_(s>=0) ((s+2)^2/4-max(0,4s-N)^2/2)
  =(N+8)^2/62. $
#bi[单位六边形在第一象限的截距是 $1/4$，第二象限还多一个顶点 $(-1/7,1/7)$。连同中心对称的另一半，面积为 $1/16+1/14=15/112$。][The unit hexagon meets the positive axes at $1/4$ and has an extra vertex $(-1/7,1/7)$ in the second quadrant. Including the centrally symmetric half, its area is $1/16+1/14=15/112$.]

#bi[坐标舍入到最近整数，$L$ 最多增加 4。半径 $N/2-4$ 的实六边形可由所数格点的单位方块盖住。因此 $N>=8$ 时][Rounding coordinates increases $L$ by at most four. Unit squares around the counted lattice points cover the real hexagon of radius $N/2-4$. Thus for $N>=8$]
$ C(N)>=frac(15(N-8)^2,448). $
#result[#bi[从 $N=860$ 起，这已严格超过 $2 F(N)$。逐行补算 464 到 859，结论一直成立。于是每个 $N>=464$，固定加法都至少多花一位。][From $N=860$ this strictly exceeds $2 F(N)$. Direct counting covers 464 through 859 as well. For every $N>=464$ fixed addition costs at least one more bit.]]
#fine[#data("budgets")　#bi[这里只证明至少多一位。][This gives a lower bound on the bit premium.]]

#sec(22,bits,"如果传的是概率，还要几个数？","What if the tables contain probabilities?")
#bi[若已知三份精确双站概率表，允许再报若干个期望值。两个箱子给出二维实核，在每格都为正的分布附近，两维都能小幅移动。一个线性统计量必然遗漏一维。][Suppose exact pair laws are given and extra messages are expectations. Around a distribution positive on every cell, both kernel directions allow small perturbations. A single linear statistic necessarily misses a direction.]

#bi[总次数至多三的矩里，只有 $X Y Z$ 同时涉及三站。它在箱 $j$ 的改变量是三个刻度差的乘积 $d_j$。再要 $X^2 Y Z$，改变量就多乘了该箱两个 $X$ 值的和 $x_j$。][Up to degree three, only $X Y Z$ uses all stations. Its response to box $j$ is the product $d_j$ of three level differences. For $X^2 Y Z$ this gains the sum $x_j$ of that box’s two $X$ levels.]
$ det mat(d_1,d_2;x_1 d_1,x_2 d_2)=(x_2-x_1)d_1 d_2 eq.not 0. $
#bi[若改为三站各发固定符号，并给出其精确联合分布，报 $X$ 的正负零三类，$Y,Z$ 各报是否等于 92139201，四位足够。三位各一位时，二元立方体只剩一个纯三阶方向。任一站恒定则两维全丢。][Alternatively give the exact joint law of three local messages. Send the sign of $X$ including zero and flags for $Y,Z$ equalling 92139201. Four local bits suffice. One bit each leaves only one pure interaction on a binary cube. A constant station loses both directions.]
#fine[#bi[确定性连续分箱须让各站中间值与两端都分开，每站两位。这里计每次输出位宽，取得精确分布所需的试次另计。][Ordered deterministic bins must separate the middle value from both extremes at each site. That costs six bits per trial. Learning an exact law is a different expense.]　#data("coding")]


#sec(23,bits,"一个三阶数能管一千亿次？","One cubic sum for a hundred billion trials?")
#bi[再把概率换回整数计数。已知三份双站表，附送精确整数 $S=sum X Y Z$。第 22 节的两根方向在这个和上的改变量，约去最大公因子后是][Return to integer counts. Given all pair tables, also transmit the exact integer $S=sum X Y Z$. The two changes in this sum from §22 have a common factor. Write]
$ (d_1,d_2)=g(-A,B), quad g=176757602000, $
$ A=22515409399, quad B=2682625199. $
#bi[此处 $B$ 表示一个整数。用辗转相除法得到 $gcd(A,B)=1$。两份表连 $S$ 都相同，就要 $A m=B n$。实数上是一条直线，整数上只能走 $(m,n)=k(B,A)$。][Here $B$ denotes a number. Euclid’s algorithm gives $gcd(A,B)=1$. A collision with equal $S$ requires $A m=B n$. Over the reals this is a line. Over the integers every solution is $(m,n)=k(B,A)$.]

#bi[两系数同号，代入第 19 节的代价。第一对不同解释需要的最小批量恰为][These coefficients have the same sign. Substituting into the cost of §19 gives the very first possible collision size]
#result[$ N_★ = 4(A+B) = 100792138392. $]

#bi[取 $B h_1+A h_2$ 的正部和负部即达到它。小于这个数，三表和一项三阶和就够了。把这两份反例除以批量转成概率，却立即证明精确概率情形下一项不够。][Take the positive and negative parts of $B h_1+A h_2$. Below this size the pair counts and one cubic sum suffice. Divide the two witnesses by their size and we immediately see why one moment fails for real probability laws.]
#fine[#src("counts")　#data("collision")　#bi[一个精确大整数的传输费用可能很高。][An exact large integer can be expensive to send.]]

#sec(24,bits,"把刻度误差也计入账本","Price the precision as well")
#bi[固定 400 次。假定配对计数正确，只有物理三阶均值 $T=frac(eta^3 S,400)$ 的末次读数有任意有界误差。另外准确给出 $floor(S/g)$ 最低 $b$ 位。][Fix 400 trials. Pair counts are exact. Only the final reading of the physical cubic mean $T=frac(eta^3 S,400)$ has bounded error. Also send the low $b$ bits of $floor(S/g)$ exactly.]

#bi[同一纤维内，$g$ 整除每个 $S$ 的差。因此只需在 $0<L(m,n)<=400$ 中，保留 $-A m+B n$ 能被 $2^b$ 整除的点，找其最小绝对值 $D_b$。][Within a fibre $g$ divides every difference of sums. Among points with $0<L(m,n)<=400$, keep those for which $2^b$ divides $-A m+B n$. Minimise its absolute value $D_b$.]
#tab((.6fr,1.2fr,1fr,1.45fr),[$b$],[$D_b$],[$(m,n)$],bi("临界误差（约）","Approx. limit"),
[0],[93211363],[(5,42)],[$1.737 times 10^(-9)$],
[1],[186422726],[(10,84)],[$3.474 times 10^(-9)$],
[2],[667020948],[(7,59)],[$1.243 times 10^(-8)$],
[3],[1628217392],[(1,9)],[$3.034 times 10^(-8)$],
[4],[1628217392],[(1,9)],[$3.034 times 10^(-8)$])
#bi[保底要求误差严格小于 $frac(eta^3 g D_b,800)$。等号处两种解释可给同一中点。第四位恰好没用。只靠这串低位而不发均值，须留到 20 位。][Guarantees require error strictly below $frac(eta^3 g D_b,800)$. At equality the midpoint collides. The fourth bit buys nothing here. With these low bits alone and no mean, twenty bits are necessary and sufficient.]
#fine[#data("precision")　#bi[没有假定逐次乘积的误差也这么小。][This model applies to the final mean, with no per-trial product errors.]]

#sec(25,wave,"去掉已知发射，矛盾还在吗？","Remove the known pulse")
#bi[最后回到一个固定世界。没有后续驱动，不再转双倍角。允许第 0 拍是任意 36 维实向量 $x$，无能量上限。设普通一步无衰减矩阵为 $U$，每站从第 0 拍起连续听 $ell$ 拍。][Return to one fixed world. There is no driving and no doubled turn. Allow any real 36-vector $x$ at tick 0 with no energy limit. Write $U$ for the ordinary undamped step. Each station listens for $ell$ frames starting at zero.]
$ O_i=mat(C_i;C_i(r U);dots.v;C_i(r U)^(ell-1)), quad K_i=ker O_i. $
#bi[先给地图。若每站的记录 $y_i$ 单独可行，就各选一份初态 $x_i$ 使 $O_i x_i=y_i$。本站能接受的全部初态是平移空间 $x_i+K_i$。][First supply the map. If each record $y_i$ is individually feasible, choose an initial wave $x_i$ with $O_i x_i=y_i$. Every acceptable wave at that station lies in $x_i+K_i$.]
#result[#bi[两站能同听一片波，当且仅当 $x_j-x_i in K_i+K_j$。三站能同听一片波，则要求三个平移空间有公共点。][A pair can hear one wave exactly when $x_j-x_i in K_i+K_j$. All three must have a point common to the three affine spaces.]]

#bi[可见问题的困难从地图转到了波源。即使地图钉死，两站保证的也可能是三份互不相同的初态。][The difficulty has moved to the initial wave. Even with the map pinned down, the three pairwise witnesses may be three different initial states.]

#sec(26,wave,"给拼不拢的部分一个坐标","A coordinate for the obstruction")
#bi[这次给三角形填上面。顶点放 $K_i$，边放 $K_i+K_j$，面放 $K_0+K_1+K_2$，都用自然包含。沿边取差，沿面绕圈求和，连续两次操作恒为零。][Fill the triangle now. Put $K_i$ at each vertex, $K_i+K_j$ on edges and $K_0+K_1+K_2$ on the face, with inclusion maps. Take differences on edges and then sum around the face. The composition vanishes.]
$ d^0(k)_(i j)=k_j-k_i, quad d^1(z)=z_(0 1)+z_(1 2)+z_(2 0). $
#bi[两两相容时，$z_(i j)=x_j-x_i$ 在边空间里，且必闭合。换掉各站选的初态只会加上一个 $d^0(k)$。所以有一个不依赖这些选择的类][For pairwise compatible reports, $z_(i j)=x_j-x_i$ belongs to the edge spaces and closes. Changing local lifts adds $d^0(k)$. This gives a class independent of the choices]
$ [z] in H^1=frac(ker d^1, "im" d^0). $
#bi[若 $z=d^0(k)$，三个 $x_i-k_i$ 相同，就是要找的波。反过来，若有公共初态，选三次同一个就得到零。因此类为零当且仅当能拼。][If $z=d^0(k)$ then the three $x_i-k_i$ agree, giving our wave. Conversely a shared wave lets us choose it at every vertex and get zero. Vanishing is necessary and sufficient.]

#bi[每个类也都能出现。给定闭合的 $z$，取 $x_0=0$，沿边累加得到 $x_1,x_2$，再由 $O_i x_i$ 造出三份记录。][Every class occurs. Given a closed $z$, start at $x_0=0$, integrate the differences along the edges and report $O_i x_i$.]
#fine[#bi[这是一个有限胞腔层的上同调。填满的三角形本身没有洞，变化的是各处允许调整初态的空间。][This is cellular sheaf cohomology. The filled triangle has no hole. The spaces of allowed adjustments vary across it.]]

#sec(27,wave,"等到第几拍，分歧才出现？","When can the disagreement appear?")
#bi[写 $A,B,C$ 为三个站的观测矩阵。$d^1$ 满射，因为边空间之和就是面空间。$ker d^0$ 是三个核的交。用秩零化度定理逐项相减，得到][Let $A,B,C$ denote the three observation matrices. The edge spaces span the face space, so $d^1$ is onto. The kernel of $d^0$ is the common intersection. Rank–nullity gives]
$ dim H^1=sum_(i<j) r_(i j)-r_(0 1 2)-"rank" mat(A,A;B,0;0,C). $
#bi[这里 $r$ 是叠起所列站后的秩。最后一项等于三个单站秩之和减三行空间公共交的维数，在面空间取正交补就会遇到这个交。][Each $r$ is the stacked rank. The last term is the sum of individual ranks less the dimension of the common row-space intersection, the orthogonal complement of the face space.]
#pic("history",bi("圆面积随图数增加。最早第 5 帧，36 张图开始允许冲突。到第 12 帧，720 张图都允许。每帧从三站各取一个数。","Larger dots represent more maps. At frame five, 36 maps allow a conflict. By frame twelve all 720 do. Each frame samples all stations."))
#fine[#data("wave_ranks")　#bi[帧数从 1 数，拍号从 0 数。][Frame counts start at one, tick labels at zero.]]

#sec(28,wave,"第一处矛盾可以直接听出来","Hear the first conflict directly")
#bi[最早的 36 张图满足 $rho(x) equiv -x$ 模 3。令 $a_k$ 为三站第 $k$ 拍读数之和除以 $r^k$。对这 36 张图的任意初态，][The earliest 36 maps satisfy $rho(x) equiv -x$ modulo three. Let $a_k$ be the station sum at tick $k$ divided by $r^k$. For any initial wave on these maps,]
$ a_4-c a_3+2s^2 a_2-c a_1+a_0=0. $
#bi[按上环编号模 3 把振幅相加。上下环在三类中沿相反方向移位。对三类做离散傅里叶变换，每个波数 $q$ 的二阶传播矩阵是旋转再乘一对共轭相位。][Sum amplitudes by upper residue modulo three. The two rings advance oppositely among these classes. Fourier transform the three classes. At wave number $q$ the two-component step rotates and then applies conjugate phases.]
$ mat(e^(i q),0;0,e^(-i q)) R, quad q=0,±frac(2pi,3). $
#bi[行列式为 1，迹为 $2c cos q$。两种特征多项式乘起来是 $(T^2-2c T+1)(T^2+c T+1)$。展开就是上面的关系。反向通道只交换波数。][The determinant is one and the trace $2c cos q$. Multiply the two characteristic polynomials $(T^2-2c T+1)(T^2+c T+1)$ to recover the recurrence. Reversing direction just exchanges wave numbers.]

#bi[这 15 项只有这一条独立关系，且系数全非零。单点亮 1 就违反它，去掉任一项就能补。其他地图可能放行，所以还不能排除整个候选集。][This is the only independent relation on those fifteen entries. Every coefficient is nonzero. A lone one violates it, but deleting any entry permits a completion. Other maps may still fit.]

#sec(29,wave,"35 个数可以排除全部地图","Thirty-five numbers rule out every map")
#bi[限定时间窗为第 0 至 11 拍，三站共有 36 个位置。两站的 24 行在每张地图上都满秩。任给两站怎样的实数记录，每张图都能找到一份初态解释。][Restrict the window to ticks 0 through 11, giving 36 slots. Every pair has rank 24 on every map. Any real reports at any two stations have an initial wave on each map.]
#tab((1fr,1fr,1fr),bi("三站秩","Joint rank"),[$dim H^1$],bi("图数","Maps"),
[34],[2],[528],[30],[6],[156],[28],[8],[36])
#bi[更强的是，图 `012347685` 上任取 34 行都独立。可取左核的两根基，组成 $2 times 36$ 矩阵。任意两列的行列式都非零。若剩下的 34 行有关系，补两个零就与这件事矛盾。这样的图有 522 张。][Stronger still, any 34 rows are independent on map `012347685`. Place a basis of the left kernel in a $2 times 36$ matrix. Every pair of columns has nonzero determinant. A relation on the other rows would extend by two zeros, a contradiction. There are 522 maps like this.]
#result[#bi[现在删去 $P_0$ 第 3 拍，把第 4 拍写成 1，其余 34 项全写 0。这 35 项没有任何地图能接纳。再删掉任意一项，又可以了。][Omit tick 3 at $P_0$, set its tick 4 to one and all other 34 entries to zero. No map accepts these 35 entries. Delete any further entry and they fit.]]
#pic("pattern",bi("问号表示缺失。1 是收到的报告值，不是发射强度。","The question mark is missing. One is a reported value, not a launch amplitude."),width:88%)
#fine[#bi[34 项下界允许选择地图。时间窗之外不作此断言。下一节给出 35 项的定量反证。][The 34-entry bound allows the map to be chosen. It applies only inside this window. The next section certifies the 35-entry claim.]]

#sec(30,wave,"容许多大误差才拼得回去？","How much error repairs the record?")
#bi[删掉第 $i$ 项，令 $j$ 项为 1。任取剩余观测矩阵的一条左零关系 $w$，补零使 $w_i=0$。若真记录与报告逐项相差不超过 $e$，则][Drop slot $i$ and put a one at $j$. Take any left relation $w$ on the remaining observations, inserting zero at $i$. A true record differing by at most $e$ in each entry requires]
$ abs(w_j) <= e sum_k abs(w_k). $
#bi[若只剩一条独立关系，按各系数符号反向修正便取到等号。高余维时，先试一组基。若界还不够，向左核作正交投影 $P$，欧氏距离给出 $e>=sqrt(P_(j j)/35)$。][With a single independent relation, correct against the coefficient signs to attain equality. In higher codimension try basis rows first. Where necessary project orthogonally onto the left kernel with $P$. Euclidean distance gives $e>=sqrt(P_(j j)/35)$.]

#bi[把 720 张图都验过，再比 1260 种删一项、亮一项的选择。最抗误差的是同一站删第 3 拍、亮第 4 拍。以第 0 站为例，图 `051378642` 达到最近距离][Check all 720 maps and compare all 1260 deletion and pulse patterns. Dropping tick 3 and lighting tick 4 at the same station maximises the distance. For station zero map `051378642` attains]
$ e_★ approx 0.001476684286611323. $
#bi[固定报告时小于此值才保底排除，等于就有初态能解释。若两边都可先受扰，临界值减半。若同拍删亮不同站，72 种选择的距离全是零。][A fixed report excludes every map strictly below this threshold. Equality admits a wave. For perturbations on both sides halve it. All 72 same-tick cross-station choices have zero distance.]
#fine[#src("waves")　#data("wave_pulses")　#data("wave_witness")]

#sec(31,wave,"一直听下去能把矛盾消掉吗？","Does a longer recording remove the conflict?")
#bi[两个方向各 18 维。无衰减时设正向移位为 $S$，上下旋转为 $R$，下环反号矩阵为 $D$。则][Each direction has dimension 18. With damping stripped off let $S$ shift forward, $R$ rotate the lanes and $D$ flip the sign of the lower lane. Then]
$ U_+=S R, quad U_-=S^(-1) R, quad D U_+^top D=R S^(-1). $
#bi[最后一项与 $U_-$ 相似。所以两个方向共用一个 18 次特征多项式。由凯莱–哈密顿定理，第 18 拍及以后的每行都在本站前 18 行的张成空间里。][The last matrix is similar to $U_-$. Both directions share a degree-18 characteristic polynomial. By Cayley–Hamilton every later row lies in the span of the station’s first 18 rows.]
#tab((1fr,1fr,1fr,1fr,1fr),bi("图数","Maps"),bi("单站","One"),bi("两站","Pair"),bi("三站","All"),[$dim H^1$],
[648],[18],[34],[34],[16],[36],[18],[30],[30],[12],[36],[16],[28],[28],[12])
#bi[核空间不再变化。取任意非零障碍，用第 26 节的办法造三份局部初态，然后各自一直向前演化。任意一对都能由同一片波解释到无限远，三站合起来却从来没有一片共同的波。][The kernels stabilise. Take a nonzero class, produce three local waves as in §26 and evolve each indefinitely. Each pair has a common wave valid forever. No single wave explains the three complete histories.]
#fine[#bi[这里说的是存在这样的报告。真实同一次实验的三站记录当然有同一个初态。][This is an existence statement about reports. Readings from one real run necessarily share its initial wave.]]


#sec(32,deep,"把实数体积和整除条件对上","Match real volume to divisibility")
#bi[第 10 节还能给出一个独立于坐标选择的检查。取八次格的一组整数基，按行写成 $Q$。把外积的长度按普通正交坐标算，所得正是基本平行体的体积 $V=abs(det Q)$。][Section 10 offers a check independent of the chosen lattice basis. Write an integral basis of the degree-eight lattice as rows of $Q$. The norm of their exterior product in standard orthonormal coordinates is its covolume $V=abs(det Q)$.]

#bi[每次模 $p$ 消去 $k$ 个主元，就把体积除以 $p^k$。最后子式证明确认格已经填满，体积为 1。倒推得到][Each modular step with $k$ pivots divides the volume by $p^k$. The minor certificate proves that the final lattice fills the ambient integer lattice, of volume one. Reversing the steps gives]
$ V=2^1584 dot 3^310 dot 5^390 dot 7^26 dot 11^66 dot 17^22 dot 79^22. $
#bi[若把 $p$ 进绝对值定义为 $abs(p)_p=p^(-1)$，上式等价于 $V product_p abs(det Q)_p=1$。这一步很初等，却迫使我们检查剩余素因子。只在几个常用素数上过关，推不出在整数格里。][Normalise the $p$-adic absolute value by $abs(p)_p=p^(-1)$. The identity reads $V product_p abs(det Q)_p=1$. The elementary point matters. Checking a few favourite primes cannot establish membership in an integer lattice.]
#result[#bi[这体积没有直接换算成发射能量或通信位数。第 20 节之所以能给格指数标价，是因为加法器的不同余类恰好要占据不同的输出符号。][We give this volume no direct price in launch energy or communication bits. The index in §20 has a price because distinct cosets there require distinct output symbols.]]

#sec(33,deep,"从四篇算术手稿借了哪几步","What the four arithmetic manuscripts suggested")
#bi[读《合成算术上同调》系列时，我最感兴趣的是作者怎样选择能测到缺失量的对象。这里把问题缩到能逐格核对的尺度。][What interested me in the Synthetic Arithmetic Cohomology series was the choice of objects that expose a missing quantity. Here we can check the resulting questions cell by cell.]

#bi[*I　设计探针。* 第一篇用设计好的除子读出零点信息。这里给定仪器，反过来挑三阶和四阶矩，使它们在两条不可见方向上恰好满秩。][*I　Design probes.* The first manuscript uses chosen divisors to read off information about zeros. Here we choose cubic and quartic moments to have full rank on two invisible directions.]

#bi[*II　把局部条件变成证书。* 第二篇讨论局部化比较与生成性证书。这里先按素数检验，再拿子式封住没有检查到的可能。这一步给出了九次门槛。][*II　Certify local tests.* The second discusses localisation and spanning certificates. We test prime by prime and use minors to close the remaining possibilities. That gives the degree-nine threshold.]

#bi[*III　用同一组基跟踪体积。* 第三篇比较周期、高度和整结构。这里保留两只箱子的原始整数基，才能从实数的二维盲区算出首次整数碰撞。][*III　Keep the basis.* The third compares periods, heights and integral structures. Keeping the primitive box basis turns a real two-dimensional ambiguity into a first integer collision.]

#bi[*IV　补足归一化。* 第四篇用乘积公式处理剩余常数。这里体积的归一化落在实际整数刻度上，最后还要证明它与计数器的关系。][*IV　Fix normalisation.* The fourth uses a product formula to address residual constants. Here we anchor volume to an integer scale, then separately prove its relation to the counter.]
#fine[#bi[这是方法灵感。本文证明只用有限维代数与枚举，不以这些预印本的正确性为前提，也没有验证 BSD 猜想。][These are methodological prompts. The finite proofs here are independent of the manuscripts’ correctness and do not verify BSD.]]

#sec(34,deep,"回到内部观察者","Back to the internal observer")
#bi[先约定哪些坐标改写没有物理意义，固定仪器标记。对一个实验协议 $pi$，若两个候选世界给出完全相同的记录概率律，任何只看该记录的判别法对这对世界至少有一边误判率不低于一半。][Remove physically redundant descriptions while retaining instrument labels. Under protocol $pi$, if two candidate worlds give identical record laws, any binary decision based on the record has error at least one half on one of them.]

#bi[这与两种世界偶然都能产生一份记录不同。本篇的确定性计数实验里，同一个消息恰好就是相同的点质量概率律。要求零误差，就必须把每个纤维中目标不同的答案分开。][That is stronger than both worlds being able to produce a particular record. In the deterministic counting experiment, identical messages give identical point masses. Zero error requires separating distinct targets within every fibre.]

#bi[#url(repo+"/tree/main/gravity-from-data","引力那篇","The gravity essay") 保持十三项距离预报不变，却能让红移 0.706 处的减速参数取 $±0.2$。在相同观测误差律下，距离留下的自由度会改变目标。][In #url(repo+"/tree/main/gravity-from-data","引力那篇","the gravity essay"), thirteen distance predictions remain fixed while the deceleration parameter at redshift 0.706 takes either sign, $±0.2$. Under the same observation noise law the residual freedom changes the target.]

#bi[#url(repo+"/tree/main/common-dynamics","自旋那篇","The spin essay") 事先给定 138 项、候选模型和判据，额外一个“是”字就能排掉一类解释。这里多出的 12 位也有前提。拿掉那三张免费给出的双站表，问题就变了。][In #url(repo+"/tree/main/common-dynamics","自旋那篇","the spin essay"), with 138 entries, a model class and a test already agreed, an extra “yes” excludes one class. Our twelve bits are conditional too. Remove the three free pair tables and the question changes.]
#result[#bi[下一次想知道还要测什么，先找两份能骗过现有仪器的答案。再设计一项让它们必须回答得不同的实验。][To decide what to measure next, first find two answers that fool the apparatus. Then design a test on which they have to disagree.]]

#sec(35,last,"从哪儿可以接着读","Further reading")
#ref(1,"C. Beeri, R. Fagin, D. Maier & M. Yannakakis.","On the Desirability of Acyclic Database Schemes (1983).","https://research.ibm.com/publications/on-the-desirability-of-acyclic-database-schemes",bi("关系的投影与连接。第 7 节的假记录可当作一次有损分解的产物。","Projections and joins. The false triples in §7 illustrate a lossy decomposition."))
#ref(2,"S. Abramsky & A. Brandenburger.","The Sheaf-Theoretic Structure of Non-Locality and Contextuality (2011).","https://arxiv.org/abs/1102.0264",bi("局部与整体、带符号与非负分布。这里额外限定了经典地图支持集，不能据此声称量子非定域。","Local and global sections, signed and positive distributions. Our restricted classical support gives no claim of quantum nonlocality."))
#ref(3,"P. Diaconis & B. Sturmfels.","Algebraic Algorithms for Sampling from Conditional Distributions (1998).","https://www.math.ucdavis.edu/~deloera/MISC/LA-BIBLIO/trunk/Diaconis/Diaconis8.pdf",bi("固定边缘计数下的整数移动。本篇的两根核基由具体支持集上剥离得到。","Integer moves with fixed margins. Here peeling the specific support yields the two basis vectors."))
#ref(4,"J. Hansen & R. Ghrist.","Toward a Spectral Theory of Cellular Sheaves (2019 version).","https://arxiv.org/abs/1808.01513",bi("第 26 节的胞腔层和上链复形背景。","Background for the cellular sheaf and cochain complex of §26."))
#fine[#bi[文献给出方法背景。双环的数值、集合和界由随附程序重算。本文不主张这些一般方法的首创权。][These works supply background. The accompanying programs compute the two-ring numbers, sets and bounds. No priority claim is made for the general methods.]]

#sec(36,last,"原稿和复算入口","Manuscripts and reproducibility")
#let maths="https://github.com/openai/math/tree/main/preprints/Synthetic-arithmetic-cohomology-"
#let sac(i,t,path) = block(above:10pt,below:10pt)[#set par(justify:false,leading:.45em)
#txt(i,sz:10.6pt,b:true,c:ink) #link(maths+path+"-December-25-2026",text(fill:blue,t))]

#bi[第 33 节所说的四篇指 OpenAI 数学手稿库中的同一系列。下列为原稿目录。][The four works in §33 are the Synthetic Arithmetic Cohomology series in OpenAI’s manuscript collection. These links lead to the source directories.]
#sac("I","Construction and Riemann–Roch","I-Construction-and-Riemann-Roch")
#sac("II","Comparison to Galois cohomology","II-Comparison-to-Galois-cohomology")
#sac("III","Periods, heights and regulators","III-Periods-heights-and-regulators")
#sac("IV","L-functions of abelian varieties","IV-L-functions-of-abelian-varieties")
#fine[#url("https://github.com/openai/math","原库的核验状态说明","Verification notes from the collection")　#url("https://github.com/openai/math/blob/main/CONTENTS.md","作者摘要目录","Manuscript catalogue")]
#sub("自己动手","Try it")
#bi[先 #lab。拖动两只箱子的计数，看看双站表上哪些值跟着动。再输入 2916，用计数器反查。应得到 $m=52,n=39$，共享格恰好清空。][First #lab. Change the counts in the two boxes and watch the pair tables. Enter 2916 in the checksum decoder. You should find $m=52,n=39$ with an empty shared corner.]

#bi[从 #readme 开始，可以独立正向传播，重建全部表格，再编译两种语言的手稿。想从一个最小反例开始，可先查 #data("cycle") 的 26 行。][The #readme explains independent forward propagation, rebuilding the tables and compiling both editions. For a small counterexample begin with the 26 rows of #data("cycle").]
