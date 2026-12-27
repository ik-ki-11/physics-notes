#import "theme.typ": *
#let name = bi("宇宙已经告诉了你答案，为什么还要再测一次？","Why measure again when the answer is already in the archive?")
#show: layout.with(name,bi("为什么再测","MEASURE AGAIN"),bi("有限观察者、干涉与一次读数的代价","Limited observers, interference and the price of a single reading"))
#let story=bi("档案已经齐了","THE COMPLETE ARCHIVE")
#let device=bi("一块总表","ONE ENERGY METER")
#let price=bi("能量与时间","ENERGY AND TIME")
#let maps=bi("同样多的路","COUNTING ROUTES")
#let echo=bi("只听自然回声","AN UNROUTED ECHO")
#let drift=bi("刻度与校准","SCALE AND CALIBRATION")
#let noise=bi("允许猜错","ALLOWING ERRORS")
#let proof=bi("为什么省不下去","PROOF OF THE LOWER BOUND")
#let close=bi("经验的条件","CONDITIONS OF KNOWING")
#let chiword = $chi_S (x)=product_(i in S) x_i$
#txt(bi("物理随笔     /     有限的观察者","PHYSICS NOTES     /     A LIMITED OBSERVER"),c:teal,b:true,sz:10pt)
#v(12pt)
#title("宇宙已经告诉了你答案，\n为什么还要再测一次？","Why measure again when the answer\nis already in the archive?")
#v(7pt)
#bi[有九个接头，每个接头都可能把波翻个面。昨天全量过了。今天只问绕一圈回来，波会不会倒过来。偏偏只来得及翻一格档案。][Nine contacts can each reverse a wave. Yesterday we measured them all. Today we want to know if the wave returns upside down after one circuit. There is time to inspect just one entry.]
#pic("nine",bi("旧档案里的九个符号。两对波各走两步，只交出一个总数。","The nine archived signs. Two pairs of waves take two steps and report just one total."),width:93%)
#bi[若各格独立，正负等可能。只给表或只给最后一格，你都只能猜对一半。两件一起给你，每次都能答对。][For independent fair signs, you have even odds with the meter alone or the last entry alone. With both you are always right.]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("合成实验   ·   未经同行评议","SYNTHETIC EXPERIMENT   ·   NOT PEER REVIEWED"))

#sec(1,story,"先算这九个符号","Work the nine signs by hand")
#bi[把封面前八格切成四段，每段两格。穿过一段的波，振幅的符号就是两格的乘积。][Cut the first eight entries on the cover into four stretches of two. The wave picks up the product of the signs on each stretch.]
$ underbrace((+,-) thin (+,-), "I") quad underbrace((+,+) thin (-,+), "II") quad (-). $
#bi[第一对波都变负。把两路振幅相减，差口全暗。第二对一正一负，差口全亮。每对分得一半能量，总表读到满量程的一半。][Both waves in pair I turn negative. Subtract the fields and its difference port goes dark. In pair II the signs disagree, so the port is fully bright. Each pair gets half the energy. The meter reads half scale.]

#bi[每亮一对，这四格的乘积就贡献一个负号。记亮的对数为 $J$，从档案里翻出第九格。][Each bright port contributes one minus sign from its four entries. Count the bright pairs $J$ and look up the ninth sign.]
#result[$ F=(-1)^J x_9=(-1)^1 (-1)=+1. $]
#bi[所以波正着回来。这里不必知道亮的是哪一对。若第九格改成正号，整块表纹丝不动，答案却反了。][The wave returns upright. Which pair was bright is immaterial. Reverse just the ninth sign and the entire meter stays put while the answer reverses.]
#fine[#bi[自己改一格试试。#lab 。全部 $2^9=512$ 种档案见 #data("nine")。][Try changing one entry in the #lab. All $2^9=512$ cases are in #data("nine").]]

#sec(2,story,"哪一种信息等于零？","Which information is zero?")
#bi[令 $X$ 是全部旧档案，$F$ 是所有符号的乘积，$Y$ 是新表的报告。只要旧档案无误，对任何先验分布、任何新表都有][Let $X$ be the entire archive, $F$ the product, and $Y$ a fresh report. For any prior and any meter, an error-free archive gives]
$ H(F|X)=0, quad I(F;Y|X)=0. $
#bi[如果各格独立且正负等可能，封面的表还有第二件事可说。固定前八格，翻转末格，表不动而答案翻转。因此只看表也得不到关于答案的信息。][For independent fair signs the cover experiment says more. Fix the first eight and flip the last entry. The meter stays still and the target flips. Thus the meter alone also carries zero information about the answer.]
$ I(F;Y)=I(F;x_9)=0, quad I(F;Y|x_9)=1 " bit". $
#tab((1.4fr,1fr,1fr,1fr),bi("档案份数","Files"),[$J=0$],[$J=1$],[$J=2$],[$F=+1$],[64],[128],[64],[$F=-1$],[64],[128],[64])
#bi[第一行公式把整份档案交给你。最后一行公式只交一格。把这两个条件混在一起，才会觉得仪表凭空造出了一位。][The first formula hands you the whole archive. The last conditions on a single entry. Mixing up these two conditions gives an illusion of creating a bit from nothing.]

#sec(3,story,"每一对都好认，合起来却认不出","Every pair is easy")
#bi[把九格换成 $n$ 格。你可以先挑一格，读完再决定下一格。只准读原始符号，档案员没替你存乘积。][Now take $n$ entries. Pick any cell, read it, then choose the next one. The archivist stored individual signs only. No product has been cached.]

#bi[任给两份答案相反的档案，指出它们不同的一格即可。可只要 $k<n$，任何一棵读 $k$ 格的决策树都会留下一格没碰。把那格翻转，整条问答记录不变。][For any two files with opposite answers, a single differing cell separates them. Yet every branch of every tree of $k<n$ queries leaves a cell untouched. Flip it and the whole transcript stays the same.]
#result[#bi[先知晓对手是哪两份，再挑一格，与先选一套对所有档案都管用的读法，代价相差 $n$ 倍。][Knowing the competing pair before picking a cell and designing one protocol for the whole collection differ by a factor of $n$.]]

#bi[即使准你掷硬币，每次固定硬币后，在均匀档案上也恰好错一半。最坏错误率至少一半，瞎猜就能达到。允许逐格读完，$n$ 步足够。][Even with private coins, fixing the coins leaves error exactly one half on uniform files. Worst-case error is at least one half. Guessing attains it. Reading all $n$ cells suffices in linear time.]
#fine[#bi[先看 #way(9,"精确代价","Exact price")　#way(16,"会翻盘的地图","Maps")　#way(23,"一次回声","One echo")　#way(34,"下界证明","Proof")。][Jump to #way(9,"代价","exact cost"), #way(16,"地图","two maps"), #way(23,"一次回声","one echo") or #way(34,"证明","the proof").]]

#sec(4,story,"把旧实验做成一个接头","Turn the old experiment into one contact")
#bi[还记得 #eight 和 #nine 的两条九格环吗？上环位置 $v$ 同时是下环的 $rho(v)$。两环的 $0,3,6$ 对齐，记作三站 $P_i$。其余六个位置有 $6! = 720$ 种接法。][Recall the two nine-site rings of #eight and #nine. Upper site $v$ is lower site $rho(v)$. The rings agree at $0,3,6$, our stations $P_i$. This leaves $6! = 720$ wirings.]

#bi[每个位置、每个方向 $d=±1$ 各有上下两路实振幅。每拍先在各处把两路旋转 $theta$，再各沿自己的环走一格，振幅乘 $r=0.97$，记整步为 $A(theta)$。][At every site each direction $d=±1$ has two real fields. A tick $A(theta)$ rotates the two fields, shifts each along its own track, then attenuates by $r=0.97$.]
$ R(theta)=mat(c,-s;s,c), quad (c,s)=(cos theta,sin theta). $
$ v'_U=v+d, quad v'_L=rho^(-1)(rho(v)+d). $
#bi[所有位置按模 9 算。听筒 $C$ 把本站四路相加除以 2，发射用 $C^top$。这次从 720 张中只挑两张，按上环顺序写出下环编号。][Take positions modulo nine. A microphone $C$ adds the four fields at a station and divides by two. Launch with $C^top$. Choose just two maps, listing lower labels in upper order.]
#tab((1fr,1.3fr,1.5fr),bi("符号","Sign"),bi("接法","Map"),bi("站的置换","Permutation"),[$+1$],[`084327651`],bi("原样","Identity"),[$-1$],[`087354621`],bi("交换第 1、2 站","Swap 1 and 2"))

#sec(5,story,"两拍里，一个负号从哪里来","Where the minus sign comes from")
#bi[记上页的站置换为 $P$，也用它表示置换矩阵。这两图恰好满足 $rho(3i+d)=3P(i)-d$。两步都走同一环碰不到站。先上后下抵达 $P(i)$，先下后上抵达 $P^(-1)(i)=P(i)$。][Write $P$ for the station permutation and its matrix. Both maps satisfy $rho(3i+d)=3P(i)-d$. Two steps along one track miss all stations. Upper then lower reaches $P(i)$. Lower then upper reaches $P^(-1)(i)=P(i)$.]

#bi[每个方向，两条换轨路的系数相加。发射、接收各除以 2，再把两个方向相加。][Add the two switching coefficients in each direction. Launch and collection each divide by two. Sum over both directions.]
$ frac(2,4) [(c_1-s_1)s_2-(c_1+s_1)s_2]=-s_1 s_2. $
$ C A(theta_2) A(theta_1) C^top=-r^2 s_1 s_2 P. $
#bi[补偿已知的负号，送入 $u=(0,1,-1)^top \/sqrt(2)$。因 $P u=x u$，一个接头就把这个模式乘以 $a x$。旧的双倍角日程给 $a approx 0.072328$，须滤掉其余模式。][Compensate the known minus sign and launch $u=(0,1,-1)^top \/sqrt(2)$. Since $P u=x u$, one contact multiplies this mode by $a x$. The old double-angle schedule gives $a approx 0.072328$, with other modes filtered out.]
#result[#bi[两拍都改转直角，$a=r^2=0.9409$。端口收回全部未耗散能量。#src("ring") 逐路用分数核对。][Two quarter turns give $a=r^2=0.9409$. The ports collect all surviving energy. #src("ring") checks each channel in rational arithmetic.]]

#sec(6,device,"给实验划一条边界","Draw the experimental boundary")
#bi[把接头接成圈。局部若把正相反相对调，左右两个接头的符号一起变。绕圈一周积累的相位 $F$ 则不变。档案的每一格与参考臂都按同一套相位标记校准。][Join the contacts into a circuit. Reversing the local phase convention flips both incident signs. The round-trip sign $F$, called the holonomy, stays fixed. Archive entries and reference arms use a shared phase convention.]

#bi[现在另加可编程的无源线性分束、转向、延迟和收束。每条臂走 $T$ 层，等候同样衰减。能量预算 $E$ 包括参考臂。选定的端口只报一个能量之和。][Add programmable passive linear splitters, switches, delays and combiners. Every arm lasts $T$ layers. Waiting has the same attenuation. Energy $E$ includes references. Selected ports report just one sum of energies.]
$ 0 <= Z <= M=E a^(2T). $
#bi[准许事前翻档设仪器，看到读数后也可按需再翻，两次合计至多 $k$ 格。曝光中途不能改线。没有分路读数、到达时刻或别的消息。][You may inspect entries before setting the apparatus and again adaptively after seeing its report, at most $k$ in all. No rewiring during exposure. No port labels, arrival times or other messages.]
#fine[#bi[计时从发射开始。分束器、独立通道、锁相、布线和汇总另列，不设硬件数量上限。这些条件决定下界的适用范围。][Time starts at launch. Hardware, phase locking, separate lanes, wiring and collection are distinct resources. We impose no hardware count limit.]]

#sec(7,device,"给一对波记一笔账","What a pair of paths can carry")
#bi[一个接头经过偶数次，负号会自行抵消。给一条路 $p$ 只记经过奇数次的边集 $S_p$。写 #chiword，乘法就变成取对称差 $⊕$。][A sign picked up twice cancels. For a path $p$, keep the set $S_p$ of edges used an odd number of times. With #chiword, multiplication becomes symmetric difference $⊕$.]
$ chi_S chi_D=chi_(S ⊕ D). $
#bi[强度是振幅的平方。两条能在同一端口相干叠加的路贡献的交叉项，带着 $d=S_p ⊕ S_q$ 的符号。把所有这样的 $d$ 收进集合 $cal(D)$，包括空集。][Intensity is quadratic in the fields. The cross term of two paths that can interfere at a port carries the sign of $d=S_p ⊕ S_q$. Collect all such $d$ in $cal(D)$, including the empty set.]
#result[#bi[目标是 $F=chi_c$。拿掉至多 $k$ 个档案符号后，还要拼多少个交叉项？把最小个数叫作 $b$。][Our target is $F=chi_c$. After using at most $k$ archive signs, how many cross terms do we need to multiply? Call the minimum $b$.]]
$ b=min {j: c=K ⊕ d_1 ⊕ dots.c ⊕ d_j}, $
$ abs(K)<=k, quad d_i in cal(D). $
#bi[拼不出来就记 $b=infinity$。这里假设允许把任意有限组可行的路对排在不同通道里，同时做实验。若某些路彼此抢占硬件，须另算上界。][Set $b=infinity$ if no representation exists. Any finite list of allowed pairs must be runnable in parallel on separate lanes. Hardware conflicts would require a new upper bound.]

#sec(8,device,"只收一个总数就够了","A single total suffices")
#bi[取一个最短表示，先设 $0<b<infinity$。给每一对分 $E/b$，两臂再平分。用正交合束器取差口。记两臂的符号为 $v,w$，差口能量是][Take a shortest representation with $0<b<infinity$. Give each pair $E/b$ and split it equally. Keep the difference port of an orthogonal combiner. For path signs $v,w$ this port receives]
$ (frac(1,sqrt(2)) sqrt(frac(M,2b)) (v-w))^2
  =frac(M,2b)(1-v w). $
#bi[两臂同相贡献零，反相贡献 $M/b$。各对的差口保持可区分，仪表把它们的能量相加。][Equal signs give zero, opposite signs give $M/b$. Difference ports stay in distinct modes, and the meter adds their energies.]
$ Z=frac(M,b)J, quad F=(-1)^J chi_K, quad J=0,…,b. $
#bi[把阈值放在相邻两数正中。读出误差的绝对值至多 $epsilon$，只要 $2b epsilon < M$ 就能保底。恰好相等，相邻两档能撞在同一个中点。][Place thresholds halfway between adjacent levels. For readout error bounded in magnitude by $epsilon$, this works whenever $2b epsilon < M$. At equality adjacent readings can meet at the same midpoint.]
#fine[#bi[波已经遍历过许多接头。只交出一个数，绝不意味着只用过一次接头。][The waves have visited many contacts. Reporting one number does not limit the apparatus to a single contact use.]]

#sec(9,device,"还能把表做得更粗吗？","Could a coarser meter work?")
#bi[一档是数轴上的一个连续区间。电子学可以任意划分区间，读档后可以继续查档案。要求每份档案、每个容许误差都答对。][A bin is a contiguous interval on the line. Thresholds are free to place. After seeing the bin, further file queries are allowed within budget. Demand success on every file and every allowed error.]
#result[#bi[*一次能量读数的精确代价*　若 $0<b<infinity$，至少且只需 $b+1$ 档，并且必须严格满足][*Exact cost of one energy reading.* For $0<b<infinity$, at least $b+1$ bins are necessary and sufficient, subject to the strict condition]
$ E a^(2T)>2 b epsilon. $]
#bi[若 $b=0$，不用开表。若 $b=infinity$，交出精确实数也无济于事。连“先看表，后决定翻哪格”都绕不过这个下界。证明放在 #to(34) 起。][For $b=0$ leave the meter off. For $b=infinity$ even an exact real number cannot help. Choosing file entries after reading the meter cannot evade the bound. The proof starts in #to(34).]

#bi[传出档号需 $ceil(log_2 (b+1))$ 位定长消息。若允许仪器先把相隔的档染成同一种颜色，再报奇偶，只用一位。区别在于谁承担了分辨这些档的工作。][A fixed-length bin index costs $ceil(log_2 (b+1))$ bits. If the instrument first colours alternating bins and reports parity, one bit suffices. The cost of resolving the levels has moved into the instrument.]
#fine[#bi[封面的 $b=2$。满量程取 1，绝对误差必须严格小于 $1/4$。][On the cover $b=2$. At unit full scale the error must be strictly below $1/4$.]]

#sec(10,price,"一道能拿铅笔算的预算题","A budget you can solve by hand")
#bi[先让每条臂能选至多 $T$ 个接头，有参考臂可用。$n$ 个接头全在目标里，旧档案能翻 $k<n$ 格。写 $m=n-k$。][First let each arm use up to $T$ contacts of our choice. A reference arm is available. All $n$ contacts enter the target and we can read $k<n$ entries. Put $m=n-k$.]

#bi[一对臂至多碰到 $2T$ 个符号，拼出剩下的 $m$ 个至少需要下式这么多对。反过来，将剩余接头按顺序每 $2T$ 个分一组，每组切成两半，就做到了。][One pair can touch at most $2T$ signs, giving the lower bound below. Conversely, partition the remaining contacts in order into groups of at most $2T$. Divide each group between two arms.]
$ b=ceil(frac(m,2T)), quad frac(E,epsilon)>2 ceil(frac(m,2T))a^(-2T). $
#bi[在圈上也能实现。留下连续的 $m$ 个接头，沿每组两端同时发射，向中间走并合束，短臂等候。需要分布式发射、同步和汇总。][The arrangement also works on a ring. Leave $m$ consecutive contacts to the waves. Launch from both ends of each group towards a meeting point. Short arms wait. Distributed launch, synchronisation and collection are required.]
#fine[#bi[若剩余个数为奇数，组内两臂长度可以差一层。能耗按最长时间一起付。公式中取 $epsilon>0$。][An odd group may have unequal arms. All pay the full delay. Here $epsilon>0$.]]

#sec(11,price,"只报一位，为什么反而更费电？","Why can one bit cost more energy?")
#bi[取 65 个两拍接头，翻一格。每层振幅乘 $0.97^2$。延长路线能少分几束，却让每一束走得更暗。][Take 65 two-tick contacts, read one entry, and retain $0.97^2$ of the field per layer. Longer paths allow fewer pairs but leave every beam dimmer.]
#pic("energy",bi("每个点对应一种共同等待时间。折线只为引导视线。","Each point uses a common deadline. Segments guide the eye."))
#bi[第 8 层，四对波、五档，能量门槛最低。压到三档，最优是 16 层。再压到两档，非走满 32 层不可，门槛升到原来的 4.65 倍。][At eight layers, four pairs and five bins give the lowest threshold. With three bins, sixteen layers are best. Two bins force at least 32 layers, raising the threshold by a factor of 4.65.]
#fine[#bi[每层只衰减一次则最优为 16 层。换回旧转角并逐层滤波则只宜走 1 层。精确分数见 #data("energy")。][With one attenuation per layer the optimum is 16. With the old filtered rotations it is 1. Exact values in #data("energy").]]

#sec(12,price,"把接头加到一百万个","What if there are a million contacts?")
#bi[设档号只给 $w>=1$ 位，记 $B=2^w-1$。对 $m>0$，把所有允许的等待时间都比过，能量的下确界是][With $w>=1$ bits for the bin number, put $B=2^w-1$. For $m>0$, minimising over all deadlines gives the energy infimum]
$ frac(E_"inf",2epsilon) = min_(1<=j<=B) j a^(-2 ceil(m/(2j))). $
#bi[固定 $j$ 对，最短用 $ceil(m/(2j))$ 层。若这时能少用一对，右边自会选更便宜的项。固定 $0<a<1$、$epsilon>0$，让 $m$ 增大。][With $j$ pairs the shortest depth is $ceil(m/(2j))$. If fewer pairs suffice there, the minimum already includes that saving. Fix $0<a<1$ and $epsilon>0$ as $m$ grows.]
#result[#bi[能量可以控制在多项式内，当且仅当 $m/B=O(log m)$。能量可以控制在线性量级，当且仅当 $m/B=O(1)$。][Polynomial energy is possible exactly when $m/B=O(log m)$. Linear energy is possible exactly when $m/B=O(1)$.]]

#bi[令 $u=m/j$，把右边除以 $m$，每项在常数倍内等于 $a^(-u)/u$，而 $u>=m/B$。这个函数在远处指数增长。反向取 $j=min(B,ceil(m/2))$ 即可。][Set $u=m/j$ and divide by $m$. Each term is within a fixed factor of $a^(-u)/u$, with $u>=m/B$. This grows exponentially at large $u$. For sufficiency take $j=min(B,ceil(m/2))$.]
#fine[#bi[固定一位，所需能量随长度指数增长。这里的精度按绝对能量计。][With one bit held fixed, energy grows exponentially. The error is in absolute energy units.]]

#sec(13,price,"只准在原地收发，时钟会怎样？","What if launch is local too?")
#bi[只留一个接收地点。若可以事先沿圈布置相干源，$T$ 层内能到达这里的波只碰得到附近至多 $2T$ 个接头。旧档案能翻一格，65 个接头就要等至少 32 层。两端向内发射达到下界。][Keep one receiver. If coherent sources are staged around the ring, a wave reaching it in $T$ layers can touch at most $2T$ nearby contacts in total. With one entry available, 65 contacts need at least 32 layers. Inward launch from both ends attains this bound.]

#bi[再收紧条件。起初只有接收站有波，沿途只能被动转发。少于一圈长度的闭路，每条边都走偶数次。所有返回波都与符号无关。走满一圈，和原地等候的参考臂相干就够了。][Now start all waves at the receiver. Elsewhere only passive routing is allowed. Every closed walk shorter than the circumference uses every edge an even number of times. All returns are sign blind. One full trip interfering with a waiting reference suffices.]
#tab((2.1fr,1fr,1fr,1.25fr),bi("布置","Launch"),bi("翻格","Cells"),bi("层数","Layers"),[$E/epsilon$],
bi("两端发射","Staged ends"),[1],[32],[$>98.684…$],bi("本站发射","Local only"),[0],[65],[$>5500.207…$])
#fine[#bi[圈长 65。比较第二行时哪怕也准翻一格，结果不变。两行都只用两档。预先布置源的时间没算进第一行。#data("depth")][Both use two bins. Allowing a file entry in row two changes nothing. Staging time is excluded from row one. #data("depth")]]

#sec(14,maps,"把路径选择权交给观察者","Give the observer control of routes")
#bi[接下来保留九点双环的接线，换一条传播规则。地图已知。两环的每条无向边各藏一个独立可变的符号，正走反走都乘它。即使端点相同，上下环的两条边仍能分开走。][Keep the nine-site wiring and change the propagation law. The map is known. Each undirected edge of either ring now has its own freely varying sign, the same in both directions. Parallel edges on different rings can be routed separately.]

#bi[上环从 $i$ 到 $i+1$ 的边依次叫 A 至 I，下环按自己的编号叫 J 至 R。目标是全部 18 个符号的乘积。每个点碰四条边，所以局部换相位不会改变它。][Upper edges from $i$ to $i+1$ are A through I. The corresponding lower edges in lower coordinates are J through R. We seek the product of all 18 signs. Four edges meet at each vertex, so local phase reversals preserve the product.]

#bi[只在 0 站发射和接收。允许安排每条臂的路线、同时发多条臂、补齐等候、成对相干。$T$ 现在数走边的步数，每步振幅乘同一个 $a$。][Launch and collect only at station 0. We can route independent arms simultaneously, pad with waits and interfere them in pairs. Now $T$ counts edge steps with common field retention $a$.]
#fine[#bi[例如甲图 `024318657`，下环 1 在上环 4。走 `AKJ` 的行程是 $0 → 1 → 4 → 0$。#data("returns") 列出两图各 22 个例子。][On map A, `024318657`, lower 1 sits at upper 4. The word `AKJ` follows $0 → 1 → 4 → 0$. See #data("returns") for 22 examples on each map.]]

#sec(15,maps,"不翻档，几步以后才有希望？","When is success first possible?")
#bi[记 $l_v$ 是从 0 到 $v$ 的最短距离。任一经过边 $u v$ 的返回臂都要付出去和回来的路费。若一条边连碰都碰不到，把它翻转就能骗过整台仪器。][Let $l_v$ denote the shortest distance from 0 to $v$. Any returning arm that touches edge $u v$ must also pay to get out and back. Flip an unreachable sign to fool the whole apparatus.]
#result[$ T_0=max_(u v in "edges") (l_u+1+l_v). $]
#bi[这个显然的下界恰好够用。选一棵最短路树。对每条边，沿树到一端，过这条边，再沿树回来。把这些闭路的符号全部相乘。][This obvious lower bound suffices. Choose a shortest-path tree. For each edge follow the tree to one endpoint, cross the edge, and return by the tree. Multiply the signs of all these walks.]

#bi[每个点的树路径恰好用了该点度数次，都是偶数，全部抵消。剩下的每条指定边正好一次。把闭路两两配对即可。][The tree path to each vertex occurs as many times as its degree. All degrees are even, so these paths cancel. Every specified edge remains exactly once. Pair up the closed walks.]
#tab((1.7fr,1fr,1fr,1fr,1fr,1fr),[$T_0$],[5],[6],[7],[8],[9],bi("地图数","Maps"),[408],[208],[88],[8],[8])
#fine[#bi[一般连通无向图中，目标边集每点度数为偶数时，同一证明成立。只对目标边取最大值。][The same argument works for any nonempty even-degree target subgraph of a connected undirected graph. Maximise over target edges.]]

#sec(16,maps,"两张地图，谁更容易量？","Which map is easier?")
#bi[看甲 `024318657` 和乙 `048357612`。两图都要等到第 5 步。不光如此，到前五个时限为止，返回臂能带回的不同符号乘积个数完全一样。][Take A, `024318657`, and B, `048357612`. Both first become accessible at step 5. Even the numbers of distinct sign products carried by returning arms agree at every one of the first five deadlines.]
$ 1, quad 1, quad 4, quad 8, quad 22. $
#pic("reversal",bi("固定 5 步，含空参考臂。每个数字是保底所需的连续档数，假设能量充足。","Five steps, including an empty reference. Each count is the minimum number of ordered bins at sufficient energy."))
#bi[不翻档，选甲。能翻三格，就选乙。同样是 22 种返回符号，丢进乘法里，能拼出的东西很不一样。][With no file access, choose A. With three queries, choose B. What matters is which products of the 22 available signs can be assembled.]
#fine[#bi[这里分别给两张已知图设计仪器。任务始终是判总符号。#data("frontier")][We design the apparatus for each given map. The target remains the total sign. #data("frontier")]]

#sec(17,maps,"把离家一样远的点摆成两排","Group the sites by distance")
#bi[两图中，离 0 一步的点和两步的点各四个。只画同一层内部的边。另有四条从 0 到近层，六条从近层到远层。][Each map has four sites one step from 0 and four two steps away. Draw only edges inside a layer. Four other edges join 0 to the near layer and six join the two layers.]
#pic("layers",bi("圆内是上环位置，字母是边名。右下的 E、O、P 构成三角形。曲线与直线的每条边都只需一步。","Circles show upper coordinates. Letters label edges. E, O and P form a triangle at bottom right. Curved and straight edges each cost one step."))
#result[#bi[经过一条远层内部边，出去两步，横走一步，回家两步。五步用尽，这条臂再也带不回任何近层内部边。][Using one far-layer edge costs two steps out, one across, two back. All five steps are spent. This arm cannot carry a near-layer edge as well.]]
#bi[于是五条远边要五条专用臂。接下来要看，剩下的臂能否一次串起三条近边。][The five far edges demand five dedicated arms. Can one more arm string together all three near edges?]

#sec(18,maps,"先不翻档，亲手配一次波路","Route the waves without the file")
#bi[甲的三条近边恰好连成一条链。乙的三条分成两块。要走齐三条近边，五步里扣掉从 0 出发和回到 0 的两步，没空再从一块穿去另一块。][A’s three near edges form a chain. B’s split into two components. To use all three in five steps, subtract the first and last steps at 0. There is no spare step to move between components.]
$ b_"A" >= ceil((5+1)/2)=3, quad b_"B">=ceil((5+2)/2)=4. $
#bi[下面每格是一对臂，句点代表原地等候。把同字母成对划掉，两列分别留下 A 到 R 各一次。][Each cell below gives a pair of arms. A dot means waiting at 0. Cancel equal letters in pairs within a column. Each column leaves A through R exactly once.]
#tab((.76fr,1.5fr,1.5fr),bi("对","Pair"),bi("甲","A"),bi("乙","B"),
[1],[`ABCDJ ABMLA`],[`IHKI ABCLI`],
[2],[`ABNHI IHGPI`],[`AMDNA ANOGJ`],
[3],[`AKEQI IHOFR`],[`JGFQR ANEQR`],
[4],[—],[`JGPQR .`])
#bi[所以两个下界都取到。即使把全部波臂混成很复杂的叠加，#to(9) 也限制了表的档数。][Both bounds are attained. Even a much more elaborate superposition must respect the bin bound of #to(9).]
#fine[#bi[表中只给出一种可行布线。没有声称任意实现的物理光路数恰好等于 $2b$。][The table gives one wiring. We make no claim that every physical implementation requires exactly $2b$ optical paths.]]

#sec(19,maps,"三格档案买下一个三角形","Three entries buy a triangle")
#bi[乙只走 `IHKI`、`ABCLI`、`AMDNA`、`JGFQR`，缺的恰好是 `EOP`。一对臂至多碰十条边，另翻三格仍不足十八，所以 $b_"B"=2$。][Use `IHKI`, `ABCLI`, `AMDNA` and `JGFQR` on B. Precisely `EOP` is missing. A single pair can touch at most ten edges, so even three queries cannot reduce $b_"B"$ below two.]

#bi[甲若也只用四臂，抵消后余下的边在每点必须有偶数度，因为目标和每条返回路都如此。至多三条余边，只能是空集、两条平行边或一个三角形。][If four arms sufficed on A, the residue after cancellation would have even degree everywhere, as do the target and every return. At most three edges remain. They form the empty set, a parallel pair or a triangle.]

#bi[若四臂都走远边，至少漏一条远边和三条近边。否则至少漏两条远边。含两条远边的三角形必须整个在远层，甲没有。只剩平行对 `CM` 或 `GO`。][Four arms using far edges miss at least one far and all three near edges. Otherwise at least two far edges are missed. A triangle containing two far edges must lie entirely in the far layer. A has none. Only `CM` or `GO` remains.]

#bi[漏 `CM` 时，三臂得走另外三条远边，第四臂包办三条近边。谁都到不了点 3，漏掉 `DL`。漏 `GO` 时点 6 同理。故 $b_"A"=3$。][If `CM` is missing, three arms must take the other far edges and the fourth all three near edges. None reaches 3, losing `DL` too. Missing `GO` similarly isolates 6. Thus $b_"A"=3$.]

#sec(20,maps,"把纸笔答案放回 720 张图","Return to all 720 maps")
#bi[时限固定五步，表内填地图张数。横向相加都是 720。两个时限相同的实验，只改翻档额度。][Hold the deadline at five steps. Entries count maps. Each row sums to 720. Only the allowance for file queries changes.]
#tab((1.3fr,1fr,1fr,1fr,1.3fr),bi("翻几格","Cells"),bi("3 档","3 bins"),bi("4 档","4 bins"),bi("5 档","5 bins"),bi("不可能","Impossible"),
[0],[0],[264],[144],[312],[3],[196],[212],[0],[312])
#bi[第一种核算从 0 出发，记住当前位置和已走奇数次的边。相同状态只留最短路，短路可以等。把所有返回路的边集逐次取对称差，每加两臂就数一数最少还缺几条边。][The first calculation records position and the set of edges traversed an odd number of times. Keep only the shortest route per state, since shorter routes can wait. Combine returning sets by successive symmetric differences. After every two arms, count the fewest missing edges.]

#bi[第二种核算没有追踪任何一条路。它让普通波自己散开，再把回声拆开，见 #to(42)。两法对 $720 times 9 times 19=123120$ 组结果全同。整张预算表恰有 124 种。][The second calculation tracks no individual route. It lets ordinary waves spread and then decomposes their echoes, as in #to(42). The results agree on all $720 times 9 times 19=123120$ cases. There are 124 distinct full budget profiles.]
#fine[#bi[时限 1 至 9，翻档 0 至 18。#data("plans") 给出每次成本下降时的一套可行布线。][Deadlines 1–9, queries 0–18. #data("plans") gives a wiring at every drop in cost.]]

#sec(21,echo,"如果波只能自己散开","Let the waves spread on their own")
#bi[拆掉路线开关，不查档案。沿用 18 条带符号边，从 0 发单位脉冲，只在 0 站相干读取有正负的实振幅。上、下环的带符号邻接矩阵为 $U,L$，边权的正整数比为 $alpha:beta$。][Remove the switches and close the archive. Keep the 18 signed edges. Launch a unit impulse at 0 and measure signed real amplitude coherently at 0. Write $U,L$ for the two signed adjacency matrices. Use positive integer weights $alpha:beta$.]
$ W=alpha U+beta L, quad y_t=frac((W^t)_(0 0),[2(alpha+beta)]^t). $
#bi[归一化后是实对称压缩算子，每行绝对值之和至多为 1。不同路线的振幅在每个点上相加，可以相消。没有额外的 $0.97$ 衰减。][The normalised matrix is real symmetric with absolute row sums at most one, hence contractive. Fields arriving at a site add and may cancel. There is no extra factor of $0.97$.]

#bi[这里没有让全波场交一份能量报告。只听原点，却多给了相位参考。仪器改变，不能直接拿刚才的档数下界来套。][This apparatus keeps phase at the origin and discards the rest of the field. The energy-bin theorem concerns a different observable. Its price cannot be carried over.]
#fine[#bi[以下 $Z_t=(W^t)_(0 0)$ 只表示整数分子。形式上是离散格林函数在源点的一个矩阵元。][Below $Z_t=(W^t)_(0 0)$ is just the integer numerator, a source-site matrix element of the discrete Green function.]]

#sec(22,echo,"有些回声，听多久都没有用","Echoes that never tell the signs apart")
#bi[先取 $1:1$。在 `012357684` 上，令 J、L 为负，其余为正。再把 K 也反过来。J 抵消 A，L 抵消 C，点 1 和 2 与外界断开。翻转 K 改了总符号，却永远传不出这件事。][Start with $1:1$ on `012357684`. Make J and L negative and all other signs positive. Now reverse K as well. J cancels A, L cancels C. Sites 1 and 2 are cut off. The change of total sign cannot escape.]

#bi[原点可没静音。两份记录的整数分子都这样开始。][The origin is hardly silent. Both numerator sequences start with]
$ 1,0,2,2,10,28,106,374,1378,5040,… $
#bi[固定一张已知图，把上环 A 至 H 的符号用逐点换相位化成正号。余下十位自由变化，编号 0 到 1023，最低位对应 I，置 1 表示负。][On each given map use local phase reversals to make A through H positive. Ten free signs remain. Number them 0 to 1023, bit 0 for I, with set bits indicating negative signs.]
#result[#bi[720 张中，有 248 张存在这样一对异号同声的配置。其余 472 张保留整段前缀，最迟第 14 拍能判定。若只留第 9 拍，只有 8 张能行。][Of 720 maps, 248 admit opposite targets with identical echoes forever. For the remaining 472 the full prefix suffices by tick 14. Tick 9 alone suffices on only eight maps.]]
#fine[#bi[任意两条记录之差来自两个九维系统的直和。由凯莱–哈密顿定理，第 0 至 17 拍全同便永远相同。#data("echoes")][Differences come from an 18-dimensional direct sum. By Cayley–Hamilton, agreement from tick 0 through 17 implies agreement forever. #data("echoes")]]

#sec(23,echo,"把旋钮拨到三比四","Set the dial to three to four")
#bi[这次连地图也不告诉你。仍然只取一拍，$t=9$。令 $q_U,q_L$ 分别是两环的符号乘积，$F=q_U q_L$。把所有九步返回路按是否换过环来分。][Hide even the map. Take just one sample, $t=9$. Let the two ring products be $q_U,q_L$, so $F=q_U q_L$. Classify the nine-step returns according to whether they switch rings.]

#bi[只走上环，九步回原点恰有两条路，顺走一圈或倒走一圈。下环也一样。混合路每条都含因子 $3 times 4$，且与逆路成对。奇数步没有与逆路相同的路。][On the upper ring alone, nine steps give exactly two returns, one circuit in either direction. Likewise below. Each mixed walk has a factor $3 times 4$ and a distinct reverse. Odd length precludes a self-reversing walk.]
$ V=Z_9/2=3^9 q_U+4^9 q_L+12m, quad m in ZZ. $
#tab((1.15fr,1fr,1fr,1fr,1fr),[$V "mod" 12$],[1],[5],[7],[11],
[$(q_U,q_L)$],[$(-,+)$],[$(-,-)$],[$(+,+)$],[$(+,-)$],
[$F$],[$-$],[$+$],[$+$],[$-$])
#bi[九步里成千上万条混合路，照样有正有负。只要知道分子除以 2 之后余几，所有这些路都退出了判决。][The mixed paths may have either sign. The remainder of half the numerator eliminates every single mixed contribution from the decision.]
#fine[#bi[例如全正、两环重合时 $V=7^9$，除以 12 余 7。][For aligned all-positive rings, $V=7^9$, which leaves remainder 7.]]

#sec(24,echo,"把九格换成任意长度","Two cycles of any length")
#bi[取同一批 $n>=3$ 个点上的两条无向圈，每条恰好经过每点一次。仍用 $3:4$。只走一条圈，走 $n$ 步回来，净位移是 $±n$ 或 0。净位移为零的走法每条边都经过偶数次。写][Take two undirected cycles on the same $n>=3$ vertices, each visiting every vertex once. Keep $3:4$. On either ring an $n$-step return has displacement $±n$ or zero. In the latter case all edges are used evenly. Write]
$ C_n=cases(binom(n,n/2) & n " even", 0 & n " odd"), $
$ V=frac(Z_n-C_n (3^n+4^n),2). $
#bi[偶数步多了一类自反的混合路。前半路走出去，后半路原样退回，每种权重至少出现两次。即使除以 2，仍是 12 的倍数。其余路照旧配对。][For even length, a mixed walk equal to its reverse goes out and retraces every step. Both weights occur at least twice. Even after division by two the weight is a multiple of 12. Pair all other mixed walks as before.]
$ V equiv 3^n q_U quad ("mod" 4), quad V equiv 4^n q_L quad ("mod" 3). $
#bi[两个余数各给出一个符号。时限也不能普遍提前。两环重合时，挑一条两端到原点的距离之和为 $n-1$ 的边。少于 $n$ 步，返回路碰不到它。只翻其中上环的符号，目标就变了。][Both residues reveal their signs. For a uniform time bound, align the rings and pick an edge whose endpoint distances sum to $n-1$. No shorter return touches it. Flipping only its upper sign changes the target.]

#sec(25,echo,"知道地图，二比三就行","With a map, two to three suffices")
#bi[已知接线，先在纸上算出全正时的 $Z_n^+$。实际波只发一次。作差后，只有乘积为负的返回路留下，每条贡献两倍无符号权重。这些路必与逆路成对，因为自反路的符号全正。][For a known wiring compute $Z_n^+$ with all signs positive on paper. Launch only once. Subtraction keeps only negative walks, twice their unsigned weights. Each has a distinct reverse, since a retraced walk is positive.]
$ D=frac(Z_n^+ - Z_n,4)
 =alpha^n bold(1)_(q_U<0)+beta^n bold(1)_(q_L<0)+alpha beta m. $
#bi[只要权重互素且都大于 1，分别取模 $beta$ 和 $alpha$，看余数是否为零即可。这一次连模 2 都能用，因为只需分辨 0 和 1。][For coprime weights both exceeding one, reduce modulo $beta$ and $alpha$ and test for zero. Even modulus two now works since the alternatives are zero and one.]
#result[#bi[九点上用 $2:3$，已知图的最小异号间距是 $8/10^9$。把地图拿走，`018357642` 的 745 号与 `048357621` 的 539 号都给出分子 $-64619806$，总符号却相反。][At $2:3$ the minimum opposite-target gap for given nine-site maps is $8/10^9$. Without the map, state 745 on `018357642` and 539 on `048357621` both give numerator $-64619806$ with opposite targets.]]
#fine[#bi[按互素正整数之和由小到大枚举到 7，已知图最早成功的是 $2:3$，未知图是 $3:4$，交换上下环等价。见 #data("ratios")。][Among coprime pairs by increasing sum through 7, the first successes are $2:3$ and $3:4$ respectively, up to track exchange. #data("ratios")]]

#sec(26,drift,"那一位藏在第几位？","Where is the one bit hiding?")
#bi[九点，地图未知，$3:4$。记 $N=14^9=20661046784$。余数表中相反答案的 $V$ 至少差 4，故分子至少差 8。这对证人达到下界。][Nine sites, unknown map, $3:4$. Let $N=14^9=20661046784$. Opposite targets in the residue table have $V$ at least four apart, hence numerator gap at least eight. This pair attains it.]
#tab((1.3fr,.7fr,.6fr,1.55fr),bi("地图","Map"),bi("编号","ID"),[$F$],[$Z_9$],
[`025348671`],[300],[$+$],[$-919021258$],[`012354687`],[560],[$-$],[$-919021250$])
$ abs("error") <= epsilon, quad epsilon < frac(4,N) approx 1.9360 times 10^(-10). $
#bi[把 $[-1,1)$ 等分为 $2^w$ 个左闭右开区间。上面两数归一化后，在 32 位时同落入从 0 数起的第 2051961715 档。33 位的档宽已小于最小间距。][Divide $[-1,1)$ into $2^w$ equal left-closed, right-open intervals. At 32 bits both normalised values land in bin 2051961715, numbering from zero. At 33 bits the width is below the minimum gap.]

#bi[若能自由放阈值，把所有可达值排序，连续同号的合并，恰剩 171947 段，档号需 18 位。若仪器内部做完判决，对外只报 1 位。][With arbitrary thresholds, sort all possible values and merge adjacent equal labels. Exactly 171947 runs remain. Sending a bin costs 18 bits. A device performing the decision internally need report just one.]
#fine[#bi[两种分档均按无额外读出误差计。#data("adc")，#data("ratios")。][Both bin counts assume no extra readout noise. #data("adc"), #data("ratios").]]

#sec(27,drift,"把旋钮调到最佳，能省多少位？","How many bits can tuning save?")
#bi[两环重合，重环全正、轻环全负。两环份额之差是 $s in [0,1]$，每条合成边重 $s/2$。在最远点把相邻两条轻环边依次变正，合成边各变成 $1/2$。三次配置的目标交替翻号。][Align the rings. The heavier ring is positive and the lighter negative. Their shares differ by $s in [0,1]$, so each effective edge weighs $s/2$. At a farthest vertex turn the two incident light edges positive one at a time, raising their effective weights to $1/2$. The target alternates.]

#bi[只听第 $n$ 拍。奇数圈只可绕行两向。偶数圈要碰到这个点，只能去、回各选一条半圈。略去不变项，三次读数分别是][At tick $n$, odd cycles allow only two windings. For even cycles, reaching that vertex and returning requires two independently chosen half-circuits. Drop terms common to all three readings.]
$ frac(s^(n-2),2^n) times cases((2s^2, 2s, 2) quad & n " odd", (4s^2, (1+s)^2, 4) quad & n " even"). $

#bi[总跨度至多 $2^(-n) 4 s^(n-2)(1-s^2) <= 8/(n 2^n)$，后一步取极大点 $s^2=1-2/n$。跨度内得放两道分界。上页的均匀档宽 $2^(1-w)$ 必须更窄。反向，#to(24) 的不同整数至少相隔一，按 $3:4$ 归一化后仍隔 $2/14^n$。][The span is at most $2^(-n) 4 s^(n-2)(1-s^2) <= 8/(n 2^n)$, maximised at $s^2=1-2/n$. Two cuts must fit, forcing the uniform width $2^(1-w)$ below this span. Conversely the integers in #to(24) differ by at least one for opposite targets. At $3:4$ the gap is at least $2/14^n$.]
#result[$ n+log_2 n-2 < w_"min" <= ceil(n log_2 14). $]
#fine[#bi[这里 $w_"min"$ 是未知地图、可选比例时保证判对的最少均匀量化位数，$n>=3$。若 $s=0$ 或 $1$，三数重合。奇数圈用 $a:(a+1)$ 时，前两个分子差 $4a$。已知图、整数 $a>=2$ 时这就达到 #to(25) 的下界。][Here $w_"min"$ is the fewest uniform bits guaranteeing success for an unknown map, $n>=3$, with a free choice of ratio. At $s=0$ or 1 all three coincide. For odd $n$ at $a:(a+1)$ the first two numerators differ by $4a$, sharp for a known map by #to(25) when $a>=2$ is integral.]]

#sec(28,drift,"若旋钮本身也不准","When the dial itself is uncertain")
#bi[上环份额是 $p=3/7+u$，$abs(u)<=h$，一次实验内不变。下环份额是 $1-p$。观察者既不知道真图，也不知道实际偏了多少。两个候选世界可以有不同的偏差。][Let the upper share be $p=3/7+u$ with $abs(u)<=h$, constant during one experiment. The lower share is $1-p$. Neither map nor actual drift is known. Competing worlds may have different drifts.]
#pic("calibration",bi("九点、第九拍、单次振幅。阴影内严格可分，斜边上可以相撞。曲线是九次多项式，在这个尺度上几乎笔直。","Nine sites, one signed sample at tick 9. Separation holds below the boundary. The ninth-degree polynomial looks straight at this scale."))
#bi[把读出做得任意精细也有尽头。只要 $h$ 达到约 $2.52981853 times 10^(-9)$，已有两个世界可以交出一模一样的精确实数。][Even a perfect amplitude meter has a limit. At drift about $2.52981853 times 10^(-9)$ two worlds can deliver the same exact real number.]
#fine[#bi[控制误差是份额的绝对偏差。若另用标准样本校准旋钮，或能同时读其他拍，须重新算。#data("calibration")][Drift is absolute share error. A separate calibration sample or additional ticks change the question. #data("calibration")]]

#sec(29,drift,"怎样证明中间没有漏掉一次碰撞？","Certifying the first collision")
#bi[令 $P_i (u)=N y_9$，下标表示一张图和一个编号。取 $i=$ `024318657`/260，$j=$ `012378645`/146。它们的间距函数为][Write $P_i (u)=N y_9$, indexed by map and state. Take $i=$ `024318657`/260 and $j=$ `012378645`/146. Their closing gap is]
$ G(h)=P_j (-h)-P_i (h)=8-S h+112935004h^2+…, $
$ S=3162282158, quad H=2.53 times 10^(-9). $
#bi[在 $[0,H]$ 上这两支单调靠拢。记 $h_*$ 为 $G$ 的首个正根。恰可保证判对的条件是][These two branches approach monotonically on $[0,H]$. If $h_*$ is the first positive root of $G$, the precise guarantee is]
#result[$ 0<=h<h_*, quad 2N epsilon<G(h). $]
#bi[为什么这个例子最先相撞？归一化单步矩阵和导数的范数至多是 1 和 2。九个因子中选两个求导，有 $9 dot 8$ 种顺序，故二阶导数有统一界。][Why does this pair collide first? The normalised step and its derivative have norms at most 1 and 2. Differentiating twice chooses two of nine factors in $9 dot 8$ orders, giving the uniform bound]
$ abs(P_i''(u)) <= C=288N. $
#fine[#bi[根用有理数二分夹至 $10^(-32)$ 以内。#data("gap_polynomial")，#data("calibration_root")。证书的余下步骤在 #to(43)。][The root is bracketed within $10^(-32)$ by rational bisection. #data("gap_polynomial"), #data("calibration_root"). The proof continues in #to(43).]]

#sec(30,noise,"回到能量表，允许它偶尔猜错","Back to the energy meter")
#bi[回到 #to(6) 的仪器。现在只有一份带噪的实读数 $Z+sigma G$，$G$ 为独立标准正态量，不裁掉负读数。档案仍可在前后共翻 $k$ 格。设 $s=M/sigma$。][Return to the energy meter in #to(6). Now we get one noisy real $Z+sigma G$, where $G$ is independently standard normal. Keep negative values. The shared query budget remains $k$. Write $s=M/sigma$.]

#bi[真世界先固定。给最短表示中的每一对独立掷一枚公平硬币 $r_i=±1$，决定是否在一条臂上加半波相移。记下硬币，解码时乘回去。][Fix the world first. For each pair in a shortest representation, toss an independent fair coin $r_i=±1$ to insert a possible phase reversal in one arm. Keep the coins and undo their product when decoding.]
$ J ∼ "Binomial"(b,1/2), quad F=chi_K (-1)^J product_i r_i. $
#bi[任何真世界都得到同一种亮灯数分布。因此只要判亮灯数的奇偶，每个世界承受的错误率都相同。这次额外允许的资源是记得住的随机设置。][Every world now has the same distribution of bright counts. We need only classify their parity. This gives equal error in every world and explicitly uses remembered random settings.]
#fine[#bi[定义 $R^*$ 为这些协议在最坏世界下错误率的下确界。优势 $1-2R^*$ 从 0 到 1，分别代表瞎猜和全对。][Let $R^*$ be the infimum worst-world error over these protocols. Advantage $1-2R^*$ ranges from zero for guessing to one for certainty.]]

#sec(31,noise,"读到负数，反而该信它","A negative reading can be informative")
#bi[取封面两对波，$s=2$。三个无噪声读数以标准差为单位是 0、1、2，权重为 $1/4,1/2,1/4$。要分奇偶，须把两端的概率密度先加起来。][Use the two pairs on the cover with $s=2$. The three centres are 0, 1 and 2 in noise units, with weights $1/4,1/2,1/4$. For parity, combine the densities of both outer states first.]
#pic("gaussian",bi("两条曲线各积成一半。中间判奇，两侧判偶。两道分界全落在仪表理想量程之外。","Each curve integrates to one half. Choose odd in the middle and even outside. Both cuts lie beyond the noiseless range."))
#bi[交点满足 $cosh(y-1)=exp(1/2)$。照最近刻度判，错约 42.94%。改用交点，错约 39.66%。若先把读数裁回 $[0,2]$，这条判法就没法照搬。][The crossings solve $cosh(y-1)=exp(1/2)$. Nearest-level decoding errs about 42.94% of the time. The crossings reduce that to 39.66%. Clipping to $[0,2]$ first destroys this rule.]
#fine[#bi[四对波、同样的 $s$，最近刻度错 50.18%，比掷硬币还糟。按两类密度判，错 49.53%。#data("gaussian")][At four pairs and the same $s$, nearest-level error is 50.18%, worse than guessing. Comparing the mixtures gives 49.53%. #data("gaussian")]]

#sec(32,noise,"同一个整数，又管了弱信号","The same integer controls weak signals")
#bi[用 $phi$ 表示标准正态密度。把两种奇偶的加权密度相减，取绝对值积分，得到上一构造的优势。][Let $phi$ be the standard normal density. Integrating the absolute difference of the weighted parity densities gives the advantage of our construction.]
$ A_b (s)=2^(-b) integral_RR abs(sum_(j=0)^b (-1)^j binom(b,j) phi(y-j s/b)) dif y. $
#pic("gains",bi("同样的满量程，低信噪比一端，曲线从上到下依次是一至四对波。两轴均取对数。","From one to four pairs, top to bottom at low signal. Both axes use logarithmic scales."),width:92%)
#result[#bi[固定 $0<b<infinity$，$s$ 趋近零时，全部容许仪器的最优优势 $1-2R^*=Theta(s^b)$。恰好是保底档数减一。][For fixed $0<b<infinity$ and $s$ tending to zero, the best advantage among all allowed instruments is $1-2R^*=Theta(s^b)$. The exponent is the minimum guaranteed bin count minus one.]]
#fine[#bi[这是阶数结论。图中的构造在每个噪声水平上是否全局最优，需要另证。见 #to(40) 和 #to(41)。][This is an exponent statement. Optimality of the plotted construction at every noise level would require more. See #to(40) and #to(41).]]

#sec(33,noise,"换成数光子，指数还在吗？","What if the detector counts photons?")
#bi[把加性噪声换成理想计数器。给定能量比例 $z=Z/M$，只看一个均值为 $lambda z$ 的泊松计数 $N$。没有暗计数，$lambda$ 是满量程平均计数。][Replace additive noise with ideal counting. Conditional on the energy fraction $z=Z/M$, observe one Poisson count $N$ with mean $lambda z$. Assume no dark counts. Here $lambda$ is the expected full-scale count.]

#bi[仍按 #to(30) 随机翻相位。干脆用 $(-1)^N$ 猜 $(-1)^J$。条件期望为 $exp(-2lambda J/b)$，二项展开立刻给出这个猜法的优势。][Keep the random phases of #to(30). Estimate $(-1)^J$ by $(-1)^N$. Its conditional mean is $exp(-2lambda J/b)$. The binomial theorem gives this rule’s advantage.]
$ 2^(-b)(1-exp(-2lambda/b))^b ∼ (lambda/b)^b. $
#bi[反向看，计数分布可写成卷积级数。$delta_j$ 表示集中在 $j$ 的单位质量。][Conversely, write the count law as a convolution series, with $delta_j$ a unit mass at $j$.]
$ sum_(ell>=0) frac((lambda z)^ell,ell!) (delta_1-delta_0)^(∗ ell). $
#bi[第 $ell$ 项的绝对质量至多 $(2lambda)^ell / ell!$。#to(35) 会消去前 $b$ 项，即使看完计数再查档也一样。余项是 $O(lambda^b)$，上下界同阶。][Term $ell$ has absolute mass at most $(2lambda)^ell / ell!$. The identity in #to(35) cancels the first $b$ terms even with queries after the count. The tail is $O(lambda^b)$, matching the exponent.]

#sec(34,proof,"为什么一根指针也要这么多档","Why one pointer needs so many bins")
#bi[先不许读表以后再查档。固定好已经翻出的符号，试着给所有可能的仪表读数涂两种颜色，代表正负答案。沿数轴从左往右扫，每次换色，在两次读数之间插一个根。][First forbid file queries after the reading. Fix the signs already inspected and colour every possible reading according to the answer. Sweep from left to right and put a root between consecutive readings whenever the colour changes.]
$ L(z)=± product_j (z-t_j). $
#bi[选择最前面的符号，让 $L(Z)$ 与答案始终同号。如果只有 $b$ 档，至多换色 $b-1$ 次，多项式的次数就不到 $b$。][Choose the initial sign so $L(Z)$ always has the sign of the answer. With only $b$ bins there are at most $b-1$ changes, so the polynomial has degree below $b$.]
#result[#bi[这里用均匀档案来反驳一个要求对所有档案都成功的方案。既然 $F L(Z)>0$，平均也该为正。下一页却会算出零。][Use uniform files to test a protocol claiming success for every file. Since $F L(Z)>0$, its average must be positive. On the next page the average comes out zero.]]

#bi[允许事后翻档，麻烦随之而来。同一格读数的两份档案可以有相反答案，因为仪器还没问完。于是不能直接给档涂颜色。][With later queries, two files in the same bin may have opposite answers because questioning is unfinished. We can no longer colour the bins directly.]
#fine[#bi[关键是下页的平均值等式和 #to(37) 的换色论证。读主线可以跳到 #to(44)。][The key steps are the identity on the next page and the sign argument in #to(37). For the discussion, jump to #to(44).]]

#sec(35,proof,"相消到第几阶？","Which moments must cancel?")
#bi[给所有原始符号独立公平的分布，固定仪器的随机种子以及事前查询树的一条可达分支。分支上读过 $s_0$ 格，其余仍独立公平。以下期望都在这条分支上取。][Give the raw signs independent fair laws. Fix the random seed and a reachable branch of the pre-exposure tree. If $s_0$ entries were inspected, all others remain independent and fair. Expectations below condition on this branch.]

#bi[每个端口的场都是路径符号的线性组合。平方求和后，$Z$ 的每一项都是一个常数乘 $chi_d$，$d in cal(D)$。现在固定一份可能的表报告，令 $g$ 是随后查询树的最终正负回答。走不到的分支可以提前停下，任填一个正负号。][A port field is a linear combination of path signs. Squaring and summing writes $Z$ as a linear combination of $chi_d$ for $d in cal(D)$. Fix a possible meter report and let $g$ be the final sign from its subsequent query tree. Stop unreachable branches early and give them either sign.]

#bi[每片叶子的指示函数是至多 $k-s_0$ 个 $(1±x_i)/2$ 的乘积。故 $g$ 展开后每项至多含这些个符号。][Each leaf indicator multiplies at most $k-s_0$ factors $(1±x_i)/2$. Every term of the expanded $g$ uses at most this many signs.]
#result[$ bb(E)[F g Z^ell]=0, quad 0<=ell<b. $]
#bi[若某项平均非零，未翻出的每个符号都得出现偶数次。补回事前至多 $s_0$ 个符号，就能用 $ell$ 个交叉项和至多 $k$ 格拼成 $c$，与最短性矛盾。][A surviving term uses every uninspected sign evenly. Restoring at most $s_0$ pre-read signs would then express $c$ with $ell$ cross terms and at most $k$ entries, contradicting minimality.]
#fine[#bi[若 $b=infinity$，所有阶都消失。在有限个 $Z$ 值上用多项式插出单点指示函数，即排除精确读数成功的可能。][For $b=infinity$ all orders vanish. Interpolating each point indicator on the finite support of $Z$ rules out success even with exact readings.]]

#sec(36,proof,"先给数轴找一套标准颜色","Build a reference colouring")
#bi[假设 $0<b<infinity$。将档界稍移到相邻可达值的空隙内，给 $Z$ 加独立、足够小的均匀扰动，得到连续量 $U$，不改变分档。二项展开说明上页的消去式对 $U$ 仍成立。记其分布为 $mu$。][Assume $0<b<infinity$. Move bin boundaries into gaps without reassigning readings. Add tiny independent uniform jitter to $Z$ to obtain a continuous $U$ with the same bins. The binomial theorem preserves the moment identity. Let $mu$ be its law.]

#bi[找一个首项为 $t^b$ 的多项式 $P$，让下式最小。有限维多项式空间内，积分给出一个范数，系数跑到无穷大时范数也跑到无穷大，故最小值能取到。][Find a monic polynomial $P$ of degree $b$ minimising the following integral. It defines a norm on this finite-dimensional polynomial space. The norm diverges when coefficients escape to infinity, so a minimum exists.]
$ integral abs(P(t)) dif mu(t). $
#bi[沿任意次数小于 $b$ 的 $Q$ 令 $P$ 变成 $P+u Q$，在 $u=0$ 求导。零点集没有质量，故颜色 $s(t)="sgn" P(t)$ 满足][Perturb by $P+u Q$ for any $Q$ of degree below $b$. Differentiate at zero. The roots carry no mass, so the colouring $s(t)="sgn" P(t)$ satisfies]
$ integral s(t) Q(t) dif mu(t)=0. $
#bi[它在有质量处恰换色 $b$ 次。少一次，就能像 #to(34) 那样插根，做出同号的低次 $Q$。多一次，$P$ 又没有那么多根。][On the occupied support it changes sign exactly $b$ times. Fewer changes would allow a matching low-degree $Q$ as in #to(34). More would require too many roots.]

#sec(37,proof,"事后挑格子也省不下一档","Later queries cannot save a bin")
#bi[标准颜色分成 $b+1$ 个交替的非空色段。若仪表至多有 $b+1$ 个非空档，至多切 $b$ 刀。至少有一个色段完全装在某档 $j$ 里。令 $g_j$ 是该档的事后查询树，定义][The reference has $b+1$ occupied runs of alternating sign. At most $b+1$ occupied bins make at most $b$ cuts. Some whole run lies inside a bin $j$. With $g_j$ the post-query tree for this bin, put]
$ h_j (t)=bb(E)[F g_j | U=t]. $
#bi[它在档内等于 1，处处绝对值不超过 1，且和 $s$ 一样消去前 $b$ 个矩。取 $s$ 或 $-s$，使这个色段为正，记作 $s_0'$。][This equals one in the bin, is bounded by one in magnitude and kills the same first $b$ moments as $s$. Choose $s$ or $-s$ positive on that run and call it $s_0'$.]

#bi[差 $s_0'-h_j$ 在这整段消失，别处非零时符号跟着 $s_0'$，故至多换色 $b-1$ 次。再用一次插根法，差只能几乎处处为零。于是档也不能伸进相邻的反色段。][The difference $s_0'-h_j$ vanishes on the entire run. Elsewhere its nonzero signs follow $s_0'$, with at most $b-1$ changes. The root argument forces it to vanish almost everywhere. The bin cannot extend into a neighbouring run of opposite sign.]

#bi[所有没切开的色段各占整整一档。拿走它们，若还剩 $r>0$ 段，每段内部都得切一刀，至少需 $r+1$ 档。矛盾。故恰需 $b+1$ 档，取等时档和色段逐一对应。][Each unsplit run thus occupies exactly one bin. Remove all these. If $r>0$ split runs remain, each needs an interior cut, requiring at least $r+1$ remaining bins. Impossible. Equality forces all $b+1$ bins to match the runs.]

#sec(38,proof,"把误差推到极限会发生什么","Push the meter to its noise limit")
#bi[允许任意绝对误差 $epsilon$。若 $M<=2b epsilon$，把 $[0,M]$ 均切为 $b$ 段，每段都交出同一个中点。这是合法的扰动，却只留下 $b$ 档，已证不够。][Allow arbitrary error of magnitude at most $epsilon$. If $M<=2b epsilon$, split $[0,M]$ into $b$ equal intervals and return each interval’s midpoint. This legal perturbation leaves only $b$ bins, which cannot suffice.]

#bi[更强的是，若一套固定的读表前装置能应付每个 $epsilon<M/(2b)$，哪怕各次判法可以改变，它的无噪声读数也必须落在同一把尺上。][More strongly, suppose one fixed front end works at every $epsilon<M/(2b)$, allowing different decoders. Its noiseless readings must lie on a particular grid.]

#bi[取 $w=2epsilon$ 接近 $M/b$，令 $h=M-b w$，满足 $0<h<w$。拿 $b$ 把刀切在][Take $w=2epsilon$ close to $M/b$, with $h=M-b w$ satisfying $0<h<w$. Make $b$ cuts at]
$ t,t+w,…,t+(b-1)w, quad h<t<w. $
#bi[每段宽至多 $w$，仍可交中点。任取两套切法，避开有限个读数，选同一小扰动和同一标准颜色。由上页，分档必须相同。因此刀扫过的开区间 $(j w+h,(j+1)w)$ 里没有读数。][Each piece has width at most $w$, so midpoints are legal. Take any two cuts of this kind avoiding the finite support. Use the same tiny jitter and reference colouring. By the preceding argument both partitions agree on the support. The swept intervals $(j w+h,(j+1)w)$ must be empty.]
#result[#bi[令 $w$ 增至 $M/b$，只剩 $Z in {0,M/b,…,M}$，而且每格都要出现。][Let $w$ increase to $M/b$. Only $Z in {0,M/b,…,M}$ remains, and every level must occur.]]

#sec(39,proof,"连柱状图都被迫长成这样","Even the histogram is forced")
#bi[固定事前分支，余下的符号独立公平。设 $p_j$ 是读到 $frac(j M,b)$ 的概率。#to(37) 取等时，首档的查询树 $g_0$ 放到任意一档 $j$，都有 $F g_0=(-1)^j$。条件均值已是 $±1$，每份档案只好都取该值。][On a fixed pre-query branch take remaining signs independently fair. Write $p_j$ for the mass at $frac(j M,b)$. Equality in #to(37) gives $F g_0=(-1)^j$ in every bin $j$ for the first bin’s tree $g_0$. A conditional mean of $±1$ forces that value on every file.]
$ sum_(j=0)^b (-1)^j p_j j^ell=0 quad (0<=ell<b). $
#bi[范德蒙德矩阵秩为 $b$，解只差一个公因子。二项式系数的交错和恰是 $b$ 阶差分，能消去所有低次幂。归一化得][The Vandermonde matrix has rank $b$, leaving one scale factor. Alternating binomial coefficients give a finite difference of order $b$ and kill every lower power. Normalising yields]
$ p_j=2^(-b) binom(b,j). $
#pic("grid",bi("以四对波为例。符号指乘上首档查询树答案后的目标。这里只固定前端和极限抗差能力，没规定波怎样分束。","Example for four pairs. Signs refer to the target times the first bin’s tree. The front end attains the noise limit. No splitter design was assumed."),width:87%)

#sec(40,proof,"为什么弱信号恰从这一阶冒出来","The first surviving order")
#bi[将无噪声读数放到标准差单位并居中，$v=(Z-M/2)/sigma$，所以 $abs(v)<=s/2$。给定带噪读数 $y$，令 $g_y$ 为随后查询树的回答。平均优势是][Centre the ideal reading in noise units, $v=(Z-M/2)/sigma$, so $abs(v)<=s/2$. At noisy reading $y$ let $g_y$ be the subsequent tree’s answer. Average advantage is]
$ integral_RR bb(E)[F g_y phi(y-v)] dif y. $
#bi[把密度对 $v$ 展开。对每个固定 $y$，#to(35) 逐项消掉低于 $b$ 次的部分。对泰勒积分余项取绝对值并积分，平移不改变积分范数。记 $D_b=integral abs(phi^((b)) (t)) dif t$，得到][Expand the density in $v$. For each fixed $y$, #to(35) kills every power below $b$. Bound the integral Taylor remainder in absolute value and integrate. Translation preserves the integral norm. With $D_b=integral abs(phi^((b)) (t)) dif t$, we obtain]
$ 1-2R^* <= frac(D_b,b!) (s/2)^b. $
#bi[因为最坏世界的优势不超过均匀平均，固定种子和事前分支得到的上界也能用于随机协议。][The worst-world advantage cannot exceed the uniform mean. The bound applies after averaging over seeds and pre-query branches.]

#bi[反向，#to(32) 的交错和是步长 $s/b$ 的 $b$ 阶差分。连续用 $b$ 次微积分基本定理，除以步长的 $b$ 次方后，就是平移过的 $b$ 阶导数的平均。在积分范数下收敛，故][Conversely, #to(32) uses a finite difference with step $s/b$. Repeated integration expresses the difference divided by the step to power $b$ as an average of translated derivatives. This converges in integral norm, giving]
$ A_b (s) ∼ D_b (frac(s,2b))^b. $

#sec(41,proof,"一套最耐误差的表，还能改判吗？","Can we improve the decoder?")
#bi[若前端固定且达到 #to(38) 的极限，$J=frac(b Z,M)$ 只有 $b+1$ 个值。对每个带噪报告 $y$ 定义][For a fixed front end attaining the limit of #to(38), $J=frac(b Z,M)$ has only $b+1$ values. For every noisy report $y$ set]
$ a_j (y)=bb(E)[F g_y bold(1)_(J=j)]. $
#bi[它和 #to(39) 的交错权重有相同的前 $b$ 个零矩。零空间只有一维，又有 $abs(a_j)<=p_j$，所以][The first $b$ moments vanish as in #to(39). The null space is one dimensional, and $abs(a_j)<=p_j$, so]
$ a_j (y)=c(y)(-1)^j p_j, quad abs(c(y))<=1. $
#bi[代回密度积分，优势至多是 $A_b (s)$。用 #to(30) 的随机翻相位加上两类密度比较，恰好每个世界都达到它。][Substitution in the density integral bounds the advantage by $A_b (s)$. Random phase reversals in #to(30) and comparison of the two mixture densities attain it for every world.]
#result[#bi[因此在这类追求绝对误差极限的前端中，允许根据噪声值再挑格子，连高斯错误率的常数也省不下来。若放弃极限抗差要求，结论只保留 #to(40) 的阶数界。][Among front ends attaining the bounded-error limit, even choosing archive entries after a noisy reading cannot improve this Gaussian risk. Without that robustness requirement we retain the exponent result of #to(40).]]
#fine[#bi[随机协议在此类中指每次随机设置本身都满足极限要求。][In this class each realised setting of a randomised front end must itself attain the robustness limit.]]

#sec(42,proof,"从回声反推所有可走的路","Recovering path products from echoes")
#bi[用第 22 节的十个自由符号 $x$，算等权回声整数分子 $Z_t (x)$。把矩阵乘法展开成路的和，再乘一个指定符号积 $chi_S$，对 1024 组符号取平均。][For the ten free signs $x$ of §22, compute the equal-weight echo numerator $Z_t (x)$. Expand the matrix product into a sum of walks. Multiply by a selected character $chi_S$ and average over all 1024 sign assignments.]
$ 2^(-10) sum_x Z_t (x) chi_S (x)=N_t (S). $
#bi[不同符号积正交，右边正好是给出 $S$ 的闭路条数。补回 A 至 H 也没歧义。两个候选若只差树上的边，差集在每点都有偶数度，可非空森林必有叶子。][Orthogonality leaves exactly the number of closed walks with support $S$. Restoring A through H is unambiguous. Two candidates would differ by an even-degree edge set in a tree, yet every nonempty forest has a leaf.]

#bi[把 0 至 $T$ 拍的分子相加再平方，做同样的变换，正系数标出全部路对。此后在边集上重复取对称差，每轮只保留可达与否，就能独立重算 $b$。][Sum the numerators from 0 to $T$, square, and transform again. Positive coefficients mark all path pairs. Iterate symmetric differences, retaining only reachability, to recompute $b$ independently.]
#fine[#bi[这是核对理论表格的计算。它轮流改动十个符号，绝非让内部观察者从一个未知世界测出 1024 个世界。#src("check")，#data("fourier")。][This verification varies all ten signs. An observer in one unknown world cannot access the other 1023 echoes. #src("check"), #data("fourier").]]

#sec(43,proof,"校准证书的最后一步","Finishing the calibration certificate")
#bi[回到 #to(29)。按名义分子归并全部 737280 个配置。每个中心保留导数绝对值的最大值。对一对目标相反的中心，记初始距离 $d$，两项最大导数之和 $s$。][Return to #to(29). Group all 737280 configurations by nominal numerator. At each centre retain the largest absolute derivative. For two centres of opposite target let $d$ be the nominal distance and $s$ the sum of these two maxima.]
$ "gap" >= d-s h-C h^2, quad G(h)<=8-S h+C h^2. $
#bi[只须证 $d-8-(s-S)H>2 C H^2$。左边减右边写成 $h$ 的函数是凹的，在零点非负，故整个区间都不输。若 $d>=20$，代入全局最大单项导数 3268643084 就够。][It suffices to check $d-8-(s-S)H>2 C H^2$. The difference as a function of $h$ is concave and nonnegative at zero. For $d>=20$ the overall maximum derivative magnitude 3268643084 suffices.]

#bi[其余只可能差 8、12、16，共 1596 对。除两对镜像外，左端均至少 1.352，而 $2 C H^2<0.000077$。两个镜像对涉及的 20 个配置逐个展开全多项式，所得最坏间距恰是同一个 $G$。][Only gaps 8, 12 and 16 remain, giving 1596 pairs. Apart from two reflected pairs the left side is at least 1.352, while $2 C H^2<0.000077$. Expanding all 20 configurations at the exceptional centres gives the very same worst gap $G$.]
#fine[#bi[这些多项式的一阶项绝对值大于 $C H$，故方向不变。过根后允许的偏差集合只会扩大，间距保持零。#data("competitors")，#data("extremes")。][The initial slope magnitudes exceed $C H$, fixing their signs. Beyond the root the allowed sets grow, so separation remains zero. #data("competitors"), #data("extremes").]]

#sec(44,noise,"只剩两档，还值得开机吗？","Is a two-bin meter still useful?")
#bi[哪怕保底要一百档，只求比猜好一点，两档就能保住弱信号指数。按 #to(30) 随机翻相位，把未居中的读数除以 $sigma$，只报是否低于某个数 $u$。][Even if certainty needs a hundred bins, two retain the weak-signal exponent when a small advantage suffices. Randomise phases as in #to(30), divide the uncentred reading by $sigma$ and report only whether it falls below $u$.]

#bi[设 $Phi$ 是标准正态分布函数。选择较好的判决方向，照样乘回硬币和档案符号，所得优势为][Write $Phi$ for the standard normal cumulative distribution. Choose the better polarity and undo the coins and archive signs. The advantage is]
$ 2^(1-b) abs(sum_(j=0)^b (-1)^j binom(b,j) Phi(u-frac(j s,b))) $
$ ∼ 2^(1-b) (s/b)^b abs(phi^((b-1)) (u)). $
#bi[只要阈值不选在这个导数的零点，优势的阶就没掉。两对波时，取 $u=1$ 即可。][Any threshold off the zeros of this derivative keeps the exponent. For two pairs, $u=1$ works.]
#result[#bi[保底要解决最难分的两份档案。弱信号只要让成功率略微超过一半。两种要求给出不同的最低档数。][Certainty has to handle the closest two files. A weak advantage need only beat one half. These demands give different minimum bin counts.]]
#fine[#bi[若仅一档，读表没有任何作用。$b>0$ 意味着档案限额不足，均匀平均优势为零。][A single bin is useless. For $b>0$ the allowance alone is insufficient, giving zero uniform advantage.]]

#sec(45,noise,"封面实验的首项常数也能定下来","The leading constant for the cover")
#bi[回到 #to(40) 的证明。先多展开一阶。观察者即使可以设计任意容许的前端，在 $b=2$ 时也改变不了最优优势的首项。][Expand one term further in #to(40). At $b=2$, even freedom to design any permitted front end cannot change the optimal leading constant.]

#bi[因为 $bb(E)[F g_y]=0$，可以从 $v^2$ 里减去任意常数。取值范围 $0<=v^2<=s^2/4$，选正中间。][Since $bb(E)[F g_y]=0$, subtract any constant from $v^2$. Its range is $0<=v^2<=s^2/4$, so choose the midpoint.]
$ abs(bb(E)[F g_y v^2]) = abs(bb(E)[F g_y (v^2-s^2/8)]) <= s^2/8. $
#bi[二次项除以 $2!$，后面余项按 $frac(D_3,6)(s/2)^3$ 控制。因此 $1-2R^*<= frac(D_2,16) s^2 + O(s^3)$。而封面构造加上随机翻相位，首项刚好一样。][Divide the quadratic term by $2!$ and bound the remainder by $frac(D_3,6)(s/2)^3$. Thus $1-2R^*<= frac(D_2,16) s^2 + O(s^3)$. The construction on the cover with random phases has the same leading term.]
#result[$ 1-2R^* ∼ frac(phi(1),4) s^2 quad (b=2, s → 0). $]
#bi[最后一步只用 $phi''(y)=(y^2-1)phi(y)$，在 $±1$ 分段积分即得 $D_2=4phi(1)$。这里仍然没有断言有限信噪比下的全局最优性。][Indeed $phi''(y)=(y^2-1)phi(y)$, and integration split at $±1$ gives $D_2=4phi(1)$. Global optimality at finite signal strength remains open here.]

#sec(46,close,"九格档案的巧合会不会消失？","Was the nine-cell example a fluke?")
#bi[在 #to(8) 的最短表示中，把每个 $d_i$ 写成零一向量，按模 2 加。这些向量一定线性独立，否则删去一组和为零的向量，表示就更短了。][In a shortest representation from #to(8), view each $d_i$ as a binary vector under addition modulo two. They must be independent. Otherwise a zero-sum subset could be deleted.]

#bi[若实际用到非空的 $K$，目标向量 $c$ 还在它们张成的空间外。若能只用部分 $d_i$ 拼出，最短性就破了。若用全部，$K$ 就得为空。][If the actual $K$ is nonempty, the target $c$ lies outside their span. Using just a proper subset would beat minimality. Using all of them would force $K$ to be empty.]

#bi[公平独立的档案经过这些独立的二元线性函数，给出公平独立的答案。因此总符号与整组亮暗信号都独立，当然也与它们的和独立。][Independent fair entries give independent fair outputs under these independent binary linear forms. The target is independent of the entire vector of bright and dark ports, hence also of its sum.]
#result[$ I(F;J)=I(F;X_K)=0, quad I(F;J|X_K)=1 " bit". $]
#bi[给出全档案，这场实验对目标的条件信息仍为零。把档案换成允许读取的几格，条件信息可以从零跳到整整一位。][Given the entire file, the new experiment still contributes zero conditional information about the target. Condition only on allowed entries and the gain can jump to one full bit.]
#fine[#bi[这里用无噪声构造，$0<b<infinity$。换先验或让 $K$ 为空，不能照搬第二种零信息结论。][Here the construction is noiseless and $0<b<infinity$. The marginal independence need not survive a different prior or empty $K$.]]

#sec(47,close,"张量积在这里到底做了什么","What the tensor product does here")
#bi[把所有档案当成一个有限样本空间。在其函数空间里，记 $V$ 为单个干涉项 $chi_d$ 张成的空间，$R_k$ 为至多含 $k$ 个符号的单项式张成的空间。逐点相乘给出一个线性映射。][Take all files as a finite sample space. In its function space let $V$ be spanned by single interference characters $chi_d$, and $R_k$ by monomials involving at most $k$ entries. Pointwise multiplication gives a linear map.]
$ m_ell: R_k ⊗ V^(⊗ ell) → RR^Omega, $
$ f ⊗ v_1 ⊗ dots.c ⊗ v_ell arrow.r.bar f v_1 dots.c v_ell. $
#bi[不同符号积互相正交，因此 $b$ 恰是 $F$ 首次落入像空间的阶数。#to(35) 说明在这以前，任何仪器的低阶矩都无法捎带这个目标。#to(8) 则把一次分解做成了真实可计算的干涉方案。][Distinct sign products are orthogonal. Thus $b$ is the first order whose image contains $F$. By #to(35) lower moments of every allowed instrument miss the target. In #to(8) a decomposition actually supplies an implementable interference design in the model.]

#bi[这延续了 #url(repo+"/tree/main/gluing","上一篇","the preceding essay") 从四篇算术上同调手稿中提炼的做法。先保留整数结构和符号，再看归一化如何改变代价。第 23 节用余数选出绕圈项，第 26 节才把整数差换回仪器单位。][As in #url(repo+"/tree/main/gluing","上一篇","the preceding essay") on ideas from the four arithmetic cohomology manuscripts, retain signs and integral structure, then track normalisation. Residues in §23 isolate winding terms. Only in §26 do integer gaps become meter tolerances.]
#fine[#bi[这里的张量积只用有限维线性代数。没有从抽象张量范数直接推导物理能耗，结论也不依赖任何数论猜想。][This uses finite-dimensional tensor products. No abstract tensor norm is equated to energy, and the results depend on no number-theoretic conjecture.]]

#sec(48,close,"这和 P 与 NP 隔着什么？","What separates this from P versus NP?")
#bi[给我完整档案，我从左往右乘一遍就好。这里的判定问题本来就在 P 里。P 与 NP 问的是，给定输入，凡有多项式长度证书且能在多项式时间内验证的“是”，能否也在多项式时间内判定。#cited(7)][Give me the whole file and I can multiply from left to right. This decision problem is already in P. P versus NP asks whether every decision problem whose yes instances admit polynomial-length certificates verifiable in polynomial time is itself decidable in polynomial time.#cited(7)]

#bi[这里的时间是波在接头里走了几层，另收档案访问费。封面两层就走过八个符号，是四条臂并行。还得准备八次接触、锁相、分束和读表。若把总工作逐次收费，哪有省掉那八步？][Here time counts layers crossed, with a separate price for file access. On the cover four arms traverse eight signs in two layers. Preparing eight interactions, phase locking, splitting and collection still costs work. A sequential bill includes those eight interactions.]

#result[#bi[有价值的共同问题是，什么资源能把“答案已经确定”变成“我有办法得到它”？只写下香农信息量，分不出逐格读、并行干涉和预存乘积这三种处境。][A shared question is which resources turn a determined answer into one I can actually obtain. Shannon information alone cannot distinguish sequential inspection, parallel interference and a cached product.]]
#fine[#bi[可用信息见 #cited(1)。查询与奇偶性见 #cited(2) #cited(3) #cited(4)。本文没有给出 P 与 NP 的分离或相等证明。][For usable information see #cited(1). For parity and query models see #cited(2) #cited(3) #cited(4). Nothing here resolves P versus NP.]]

#sec(49,close,"从经验里能找出经验的条件吗？","Can experience reveal its own conditions?")
#bi[康德在《纯粹理性批判》第二版导言里，把认识在时间上始于经验，和认识的来源是否全在经验中分开。#cited(8) 我想把这两句话之间的距离，缩成一个可以拿反例检验的问题。][In the second-edition introduction to the Critique of Pure Reason, Kant distinguishes cognition beginning with experience from the question of whether it all arises from experience.#cited(8) I want a small question in that gap that admits a concrete counterexample.]

#bi[在九格实验里，波如何传播、怎样记录一格、允许做哪些比较，是读数获得意义的条件。换一套条件，昨天完整保存的资料，今天可能用不出来。它们可以通过校准改写，与康德所论的先天认识仍有距离。][In the nine-cell experiment the propagation rule, the meaning of a stored sign and the allowed comparisons condition the reading. Change those terms and yesterday’s full record may be unusable today. Such terms are revisable by calibration, unlike a claim to a priori necessity.]

#result[#bi[试着更进一步。把所有实验结果捂住，实验室只肯告诉你一件事。你指定的量，它到底能不能测出来？只凭这些回答，能画出实验室所在的地图吗？][Go further. Withhold every outcome. The lab will tell you only whether it could measure a quantity of your choice. Can those replies alone reveal its map?]]
#bi[对这 720 张图，答案是能。允许实验室在假想实验里查一格旧档案，最坏十问就够。#url(files+"questions-"+bi("zh","en")+".pdf","姊妹篇有完整的提问法和下界。","The companion gives the questions and lower bounds.")][For these 720 maps, yes. Let the lab consult one archived sign in the hypothetical experiment and ten questions suffice in the worst case. See #url(files+"questions-en.pdf","姊妹篇","the companion essay") for the construction and limits.]
#fine[#bi[能测与否本身是关于接线的消息。这件事可以实验检验，无须把整个数学物理归到同一个哲学命题下。][Feasibility itself carries information about wiring. This operational question requires no thesis about all of mathematical physics.]]

#sec(50,close,"回到最初的内部观察者","Back to the observer inside")
#bi[把世界写成几何、动力学和初态或波源统计。先约去保持仪器标记的物理冗余。指定目标 $q$，选择计费方式 $B$。同一协议下整条记录的分布记为 $P_w^pi$。][Specify geometry, dynamics, and initial state or source statistics. Quotient physical redundancies preserving instrument labels. Pick a target $q$ and a resource budget $B$. Let $P_w^pi$ be the law of the entire record under a fixed protocol.]
$ R^*(B,epsilon)=inf_(pi,hat(q)) sup_w P_w^pi [d(hat(q),q(w))>epsilon]. $
#bi[这里的下确界只取付得起的协议和估计器。对二元目标可直接问犯错概率。若异号的两个世界给出同一整条概率律，至少一个世界的错率不低于一半。只说一份记录两边都可能出现，就弱得多。][Take the infimum over affordable protocols and estimators. For a binary target use error probability directly. If opposite targets give identical laws, at least one error is at least one half. A single record possible in both worlds says far less.]

#bi[#url(repo+"/tree/main/gravity-from-data","引力那篇","The gravity essay") 的两条历史有相同的十三项距离预报，当地加速度符号却相反。#url(repo+"/tree/main/common-dynamics","自旋那篇","The spin essay") 那一个字，要在双方已有 138 项资料并约定候选类以后才够用。封面的新表则让一份早已齐全的档案变得可用。][In #url(repo+"/tree/main/gravity-from-data","引力那篇","the gravity essay"), two histories share thirteen distance predictions but differ in local acceleration sign. The one bit in #url(repo+"/tree/main/common-dynamics","自旋那篇","the spin essay") presupposes 138 shared entries and an agreed model class. The cover experiment instead makes an already complete file usable.]
#fine[#bi[这是组织问题的方法。各实验的输入、观测量、损失函数和资源另行说明，不能共用一个数值预算。][This is a way to organise questions. Each experiment specifies its own inputs, observable, loss and resources. Budgets are not interchangeable.]]

#sec(51,close,"用老实验校准“最少”两个字","Calibrating the word minimum")
#bi[在 #eight 的六张环图里，清零后同拍等幅敲 A 和 I。第三拍，两站各向左右邻居送半份。固定这个问题，每站一个数，理想值至多有三种。单站显然不够。][In the six rings of #eight, reset and strike A and I equally together. On tick three each sends half a unit to each neighbour. With this fixed experiment each station has at most three possible values. One station cannot suffice.]
#tab((1.4fr,..(1fr,)*6),bi("图","Map"),[1],[2],[3],[4],[5],[6],
[B],[0.5],[0],[0],[0],[0.5],[1],
[D],[0.5],[1],[0.5],[0],[0],[0])
#bi[两站够了。任意两列的最大分量差至少是 $1/2$，而第 3、4 列恰好达到。若两站每项误差都可在 $[-e,e]$ 里任取，那么保证认对的条件恰好是][Two stations suffice. Every pair of columns differs by at least $1/2$ in maximum norm, with equality for columns 3 and 4. If either error can vary freely in $[-e,e]$, uniform success holds exactly when]
$ e<1/4. $
#bi[等号处 $(0,1/4)$ 已能由第 3、4 张同时送来。这个门槛和封面归一化的三档表一样，却属于两个不同的实验。一次读两个站与读一块总表有不同的接线费。][At equality, $(0,1/4)$ can come from map 3 or 4. This matches the normalised three-bin threshold on the cover, in a different experiment. Wiring two stations has a different cost from reading a single sum.]
#fine[#bi[原表见 #url(repo+"/blob/main/hidden-worlds/data/two_numbers.csv","六图的 B、D 读数","B and D readings")。没有允许任意改动发射幅度或选用别的拍。][See the original #url(repo+"/blob/main/hidden-worlds/data/two_numbers.csv","数据","B and D readings"). Launch amplitudes and the sampling tick stay fixed.]]

#sec(52,close,"被动听见的，等于主动敲出的吗？","Does passive listening give the impulse?")
#bi[回到 #nine 的固定传播律 $A=r U$，$U$ 正交，$0<r<1$，状态维数 $n$。以时间白噪声驱动，创新与过去独立，稳态协方差为 $Sigma$。读出噪声独立、跨时刻不相关。正延迟有][Return to the fixed step $A=r U$ of #nine with orthogonal $U$, $0<r<1$ and dimension $n$. Use temporally white innovations independent of the past, stationary covariance $Sigma$, and independent temporally uncorrelated readout noise. For positive lags,]
$ Gamma_k=C A^k Sigma C^top, quad H_k=C A^k C^top. $
#bi[旧文的驱动协方差 $(1-r^2)I$ 使 $Sigma=I$。一般情形，把 $C A,…,C A^n$ 竖着叠成 $O$。前 $n$ 个差值叠起来就是右边的矩阵。][The earlier driving covariance $(1-r^2)I$ gives $Sigma=I$. More generally, stack $C A,…,C A^n$ vertically into $O$. Stacking the first $n$ differences yields the matrix on the right.]
#result[$ (forall k>=1, Gamma_k=H_k) quad ⇔ quad O(Sigma-I) C^top=0. $]
#bi[必要性直接可见。充分性用凯莱–哈密顿定理把后续幂化回前 $n$ 个正次幂。差别若落在不可见的核里，整段相关就照旧。][Necessity is immediate. Cayley–Hamilton reduces every later power to the first $n$ positive powers. Changes in the observation kernel leave all these correlations intact.]
#fine[#bi[能反推还要弱一些。例如 $Sigma=g I$，取已知读出噪声方差和归一化听筒，可由零延迟求 $g>0$ 再除回去。这里说的是总体协方差。干预例见 #url(repo+"/tree/main/one-knock","《只敲一次》","One Knock")。][Recovery needs less. For $Sigma=g I$, normalised sensors with known readout variance calibrate $g>0$ at lag zero. Divide by it. These are population covariances. See #url(repo+"/tree/main/one-knock","干预例","One Knock") for an intervention.]]

#sec(53,refs,"信息、查询和多项式","Information, queries and polynomials")
#ref(1,"Y. Xu, S. Zhao, J. Song, R. Stewart & S. Ermon.","A Theory of Usable Information Under Computational Constraints (2020).","https://arxiv.org/abs/2002.10689",bi("以预测器类别限制信息的使用。这里用最坏错误率和实验资源计价，未把两种量等同。","Predictor classes constrain information use. Our worst-case experimental cost is a different quantity."))
#ref(2,"D. A. Meyer & J. Pommersheim.","On the Uselessness of Quantum Queries (2010).","https://arxiv.org/abs/1004.1434",bi("一批查询完全不给答案信息的情形。第 3 节的经典档案用翻转一格即可证明。","Queries yielding no information. The classical archive of §3 only needs a single-cell flip."))
#ref(3,"E. Farhi, J. Goldstone, S. Gutmann & M. Sipser.","A Limit on the Speed of Quantum Computation in Determining Parity (1998).","https://arxiv.org/abs/quant-ph/9802045",bi("奇偶性的量子查询下界。本篇使用经典波，额外计算连续分档和传播损耗。","Quantum parity query bounds. Our classical waves also incur ordered-bin and attenuation costs."))
#ref(4,"R. Beals, H. Buhrman, R. Cleve, M. Mosca & R. de Wolf.","Quantum Lower Bounds by Polynomials (1998).","https://arxiv.org/abs/quant-ph/9802049",bi("第 4 节从振幅到概率的次数变化。这里保留了各条路实际能碰到哪些符号。","Section 4 relates amplitude and probability degrees. We retain which signs can actually occur on a path."))
#fine[#bi[文献提供背景，不承担本文具体档数、噪声指数或地图数据的证明。未作首创性判断。][Background references do not certify the bin, noise or map results here. No priority claim is intended.]]

#sec(54,refs,"干涉、变号与认识的条件","Interference, signs and cognition")
#ref(5,"S. Horvat & B. Dakić.","Interference as an Information-Theoretic Game (2020, revised 2021).","https://arxiv.org/abs/2003.12114",bi("把干涉放进信息任务中。本文只用线性场、平方探测和一个能量总数。","Operational interference games. Here the model uses linear fields, quadratic detection and one total."))
#ref(6,"A. Pinkus.","A Simple Proof of the Hobby–Rice Theorem (1976).","https://pinkus.net.technion.ac.il/files/2021/02/hr.pdf",bi("让若干积分同时为零的交替符号。第 36 节对多项式用直接的最小化证明，第 37 节另处理事后查档。","Alternating signs simultaneously annihilating integrals. Section 36 uses direct minimisation for polynomials. Section 37 handles subsequent file queries."))
#ref(7,"Clay Mathematics Institute.","P vs NP.","https://www.claymath.org/millennium/p-vs-np/",bi("判定与验证的标准问题。这里只分析易于逐格计算的符号乘积。","The standard decision and verification question. The sign product here is easy to compute sequentially."))
#ref(8,"I. Kant.","Critique of Pure Reason, Introduction, second edition, B1–2.","https://www.cambridge.org/core/books/abs/critique-of-pure-reason/introduction-as-in-the-second-edition/3A5B11F648925E1FB86C32D1138D42CD",bi("区分认识的开端和来源。第 49 节的实验类比是本文的提问方式。","The beginning and source of cognition. Section 49 offers an experimental analogy."))
#fine[#bi[第 35 节与 #cited(4) 的次数法有关。第 36 节的交替符号与 #cited(6) 有关。两者在本模型中的用法已直接证明。][Sections 35 and 36 respectively connect to #cited(4) and #cited(6). Both arguments were derived directly for this model.]]

#sec(55,refs,"复算与可以推翻的地方","Checks and ways to challenge the results")
#bi[两篇共用一套实验和数据。#lab ，解压后打开 `index.html`。若从未写过程序，先取甲乙两图，设五步，来回切换零格和三格。][Both essays share an experiment and its tables. #lab, unzip and open `index.html`. Start with the two maps, set five steps and toggle between zero and three file entries.]
#tab((1.5fr,1.6fr),bi("核对对象","Test"),bi("入口","Start here"),
bi("两拍接头与能量","Relays and energy"),[#src("ring")],
bi("全部路对预算","Routing costs"),[#src("atlas")],
bi("有符号回声","Signed echoes"),[#src("station")],
bi("旋钮漂移证书","Drift certificate"),[#src("calibration")],
bi("高斯判决","Gaussian decisions"),[#src("noise")],
bi("反推接线图","Inferring the map"),[#src("questions")])
#bi[最想让读者挑错的有两处。若认为有更省的能量表，先看它有没有偷偷用了第二个读数。若认为只需保留一位，试着在加入读出误差以后，写出这位的分界究竟放在哪里。][Two challenges matter most. For a cheaper energy meter, check whether it quietly uses another reading. For a one-bit answer, try specifying exactly where the decision boundaries must go after readout noise is included.]
#fine[#bi[全部是合成模型，未经同行评议。#src("check") 可独立核对路径和判别树。环境、数据列名、精确量和近似量见 #readme 。][Synthetic models, not peer reviewed. #src("check") checks routes and decision trees. See the #readme for dependencies, column definitions and the distinction between exact and numerical values.]]
