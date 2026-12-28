#import "theme.typ": *
#let name=bi("只知道三种误差，能看见盒子里面吗？","Can three error rates reveal what is inside a box?")
#show: layout.with(name,bi("三种误差    /    盒子的维数","THREE ERRORS    /    MEMORY DIMENSION"),bi("二进制随机存取、三种最优错误率、维数与有限轮检验","Binary random access, error triples, dimension and a finite test"))
#let start=bi("从经验反推条件","INFERRING THE CONDITIONS")
#let group=bi("三种误差","THREE ERRORS")
#let joint=bi("同时答两题","BOTH ANSWERS AT ONCE")
#let shape=bi("等号迫使盒子做什么","WHEN EQUALITY FORCES STRUCTURE")
#let robust=bi("误差也有误差","UNCERTAINTY ABOUT THE ERRORS")
#let trial=bi("换成能直接计数的实验","A TEST BY COUNTING")
#let game=bi("最少做多少次","THE NUMBER OF TRIALS")
#let tr=math.op("Tr")
#let E=math.bb("E")
#let book1=url(files+"paper-"+bi("zh","en")+".pdf","《给我无穷多次经验，能推出先验吗？》","Can unlimited experience reveal a prior?")
#let book3=url(files+"world-"+bi("zh","en")+".pdf","《世界自洽吗？》","Is the world consistent?")
#txt(bi("物理随笔     /     不确定性的下界     Ⅱ","PHYSICS NOTES     /     LIMITS TO KNOWLEDGE     II"),c:teal,b:true,sz:10pt)
#v(14pt)
#title("只知道三种误差，\n能看见盒子里面吗？","Can three error rates reveal\nwhat is inside a box?")
#v(7pt)
#bi[两张纸条，各写一个随机正负号，放进盒子。封好以后才问一题。实验员告诉我，三种题目的最低错误率如下。][Two slips carry random signs. The box is sealed before I choose a question. A technician tells me the least possible error on each of three questions.]
#pic("questions",bi("分别问第一个符号、第二个符号、两者的乘积。每轮只问一个问题。","Ask for the first sign, the second sign or their product. Only one question per round."))
#bi[猜两个符号都很准，连猜错的概率加起来也才 15%。为什么猜乘积反而能错到 25%？这个盒子至少得有多大？][The first two errors add up to just 15%. How could the best answer about their product still be wrong 25% of the time? How large must this box be?]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("理论与实验设计   ·   未经同行评议","THEORY AND TEST DESIGN   ·   NOT PEER REVIEWED"))

#sec(1,start,"一句“最低”，值多少信息？","What does the word minimum buy us?")
#bi[假如实验员只是报出三次测试的成绩，盒子可以原封不动地保存纸条，再按规定比例故意答错。即便测试做了无穷多轮，只看这三项成绩，也发现不了它多知道了什么。][If these are simply three measured scores, the box can store perfect copies and deliberately spoil its replies. Even infinitely precise scores on those tests need not reveal what else it knows.]

#bi[现在实验员保证，*换任何允许的读法都不能再好*。这才是我想要的不确定性下界。分三步追问。][Now suppose the technician guarantees that *no allowed readout can improve any score*. These are operational lower bounds on uncertainty. We can ask three different questions.]
#sub("能实现吗？","Are they attainable?")
#bi[给出所有三元组的判据和一个实现，见 #to(3) 至 #to(8)。][A criterion for every triple and an explicit realisation appear in §§3–8.]
#sub("什么是非有不可的？","Which structure is forced?")
#bi[在一条边界上，反推必有的六个维度，见 #to(16) 至 #to(24)。][On a boundary, six dimensions are forced. See §§16–24.]
#sub("只给实际计数呢？","What if all we get are counts?")
#bi[换成校准过的输入源，算出一次检验最少要做几轮。从 #to(25) 可独立读起。][Calibrate the source and count trials instead. Start at #to(25) for this independent experiment.]

#sec(2,start,"同一个盒子，三种问法","One box and three possible readings")
#bi[两符号 $U,V$ 独立且等概率，各轮重新准备。盒子接到 $u,v$ 时留下一个有限维量子态 $rho_(u v)$，所有可用来回答的记录都要算进去。经典情形则留下一份能反复读取的随机记录。][The signs $U,V$ are independent and fair, redrawn each round. For $u,v$ the box retains a finite-dimensional state $rho_(u v)$, including every record the reader can use. A classical box retains a readable random record.]

#bi[问题独立于输入，在封存后给出。每题都允许最优测量，只有一份盒子可用。记猜 $U,V,U V$ 的最小错误率为 $a,b,c$，相应偏置为][Choose the question independently after encoding. Optimise each measurement separately on one copy. Write $a,b,c$ for minimum errors on $U,V,U V$ and define the biases]
$ x=1-2a, quad y=1-2b, quad z=1-2c. $
#bi[三者任取两个都是独立公平符号，乘起来就是第三个。故研究三项相容性时可重排成 $0<=a<=b<=c<=1/2$。讨论指定的两题时保留原标签。][Any two signs are independent and fair and multiply to the third. For compatibility we can relabel so $0<=a<=b<=c<=1/2$. For a specified pair of questions keep the original labels.]
#fine[#bi[这和上一篇 $theta=0$ 的签相同。现在要猜签里的内容，上一篇要估抽签规律。][These are the tickets of Part I at $theta=0$. Here we want their contents. There we wanted the source law.]]

#sec(3,group,"一条直线，一段圆弧","A line and an arc")
#pic("region",bi("固定乘积错误率 c = 0.25，让 a 和 b 在 0 到 c 之间变化。红点是封面的例子。","Fix the product error c at 0.25 and vary a and b from 0 to c. The dot marks the cover example."))
#bi[只要 $c$ 最大，三种最低错误率来自同一盒子的充要条件如下。][When $c$ is the largest error, the necessary and sufficient conditions are]
#tab((1fr,1.37fr),bi("盒子","Box"),bi("条件","Condition"),bi("共同经典记录","Classical record"),[$c<=a+b$],bi("量子态，维数不限","Any finite dimension"),[$c<=a+b+sqrt(2a b)$])
#bi[经典必要性立刻可见。在同一记录上各猜一次，再相乘，乘积错必有至少一项错。][For a classical record use both optimal guesses and multiply. A wrong product requires at least one mistake.]

#sec(4,group,"照着误差做一个盒子","Build the box from its errors")
#bi[若 $c=0$，直接保存两符号。否则以概率 $z=1-2c$ 发出四种可完全区分的标记之一，告诉读者两个符号。另以概率 $2c$，在与这四个方向正交的二维空间内发出][If $c=0$ store both signs. Otherwise with probability $z=1-2c$ send one of four perfectly distinguishable tags revealing both signs. With probability $2c$ send a state in an orthogonal two-dimensional space]
$ rho_(u v)^0=(I+u r X+v s Z)/2, \
 r=1-a/c, quad s=1-b/c. $
#bi[这里 $X,Z$ 是泡利矩阵。测对应轴即可最优读取，偏置为 $r,s$。固定乘积后平均两态都是 $I/2$，所以乘积完全看不见。合上标记部分，正好还原三项误差。][Here $X,Z$ are Pauli matrices. Reading the matching axis is optimal with biases $r,s$. Both product classes average to $I/2$, hiding parity completely. Combining the branches gives the specified three errors.]

#bi[有这样的量子态当且仅当 $r^2+s^2<=1$。代入化简就是第 3 节的圆。若 $r+s<=1$，第二部分只需以概率 $r,s$ 各透露一位，余下什么也不说，经典也行。][The qubit exists exactly when $r^2+s^2<=1$. Substitution gives the arc in §3. For $r+s<=1$ the second branch can simply reveal the first or second sign with probabilities $r,s$, otherwise neither. This works classically.]

#sec(5,group,"猜乘积之前，先试着两题一起答","Try to read both signs at once")
#bi[记 $g$ 为一次测量报出两个符号且都对的最大概率，$j=1-g$。若两题都对，乘积必对，所以 $c<=j$。下面证明对任意有限维盒子还有][Let $g$ be the best probability of reporting both signs correctly in one measurement and put $j=1-g$. Both correct implies a correct product, hence $c<=j$. For any finite-dimensional box we will show]
$ c <= j <= F(a,b)=a+b+sqrt(2a b). $
#bi[封面的 $F=0.05+0.10+0.10=0.25$，两边恰好相等。连没问过的第四题，成功率也被钉在 $75%$。第 4 节的两条轴系数正是 $0.8,0.6$。][On the cover $F=0.05+0.10+0.10=0.25$. Both bounds coincide. Even the unasked fourth question has a fixed answer, a joint success of $75%$. The two axis coefficients in §4 are $0.8,0.6$.]

#result[#bi[若改报 $10%,10%,40%$，三个数各自都正常，合起来却要求 $0.4<=0.2+sqrt(0.02)$。维数再大也没用。][For errors $10%,10%,40%$, each number looks reasonable in isolation. Together they demand $0.4<=0.2+sqrt(0.02)$. Extra dimensions cannot help.]]
#fine[#bi[等权问题与已有的乘积信息代价有关。#cited(1)#cited(2) 这里连不同权重和同时作答也一起推。][Earlier work addresses equal-weight parity costs.#cited(1)#cited(2) We also derive unequal weights and a joint readout.]]

#sec(6,group,"两种最佳读法，怎样拼成四个按钮？","Combining two binary measurements")
#bi[设分别猜 $U,V$ 的最优读法是两个反射 $M,N$，即本征值只能是 $±1$ 的厄米矩阵。理由是对每道题，把正负两类的密度矩阵之差按正、负谱分开读就最优。零特征值任分。][Use reflections $M,N$ for the optimal binary readouts. These are Hermitian with eigenvalues equal to $+1$ or $-1$. Indeed the optimal binary decision separates the positive and negative eigenspaces of the difference between the two class states. Decide arbitrarily at zero.]

#bi[给两题非负权 $l,m$，记 $h=sqrt(l^2+m^2)$，$q=l+m$，$k=2h-q$，以及][Assign nonnegative weights $l,m$. Let $h=sqrt(l^2+m^2)$, $q=l+m$, $k=2h-q$ and]
$ D_(u v)=u l M+v m N, quad T=(M N+N M)/2. $
#bi[$T$ 同时与 $M,N$ 对易，谱在 $[-1,1]$。到它的特征值 $t$ 的空间内看，$D_(u v)^2=(h^2+2u v l m t)I$。设][The spectrum of $T$ lies in $[-1,1]$. It commutes with $M,N$. On the eigenspace of $t$, $D_(u v)^2=(h^2+2u v l m t)I$. Put]
$ f_±(t)=sqrt(h^2±2l m t). $
#fine[#bi[在 $T$ 的分块内，四个候选答案变成两个相反数对。][In each block the four candidate operators form two opposite pairs.]]

#sec(7,group,"只留超过门槛的谱","Keep only the part above a threshold")
#bi[下标 $+$ 表示把负特征值改成零。相反的两项合并，在每个 $t$ 上有][The subscript $+$ replaces negative eigenvalues by zero. Pair opposite signs. On each block]
$ sum_(u,v) (D_(u v)-k I)_+ \
 = ((f_+-k)_+ +(f_- -k)_+) I <= 2(q-h) I. $
#bi[若只剩一项，用 $f_±<=q$。若两项都剩，用 $(f_++f_-)/2<=h$。两种估计因 $k=2h-q$ 恰好相等。][If only one term remains, use $f_±<=q$. If both remain, use $(f_++f_-)/2<=h$. The two bounds agree by the choice $k=2h-q$.]

#bi[取 $l,m>0$。把四个正算符除以 $2(q-h)$，再将余下的正算符任意补到四个答案里，得到合法联合测量。对四个输入平均，因 $D<=k I+(D-k I)_+$，得到][Take $l,m>0$. Divide the four positive operators by $2(q-h)$ and distribute the remaining positive effect among the answers. This is a valid measurement. Average $D<=k I+(D-k I)_+$ over inputs to obtain]
$ l x + m y <= k+2(q-h)g. $
#fine[#bi[右侧可以用最优的 $g$，因为刚构造出的读法成功率至多是 $g$。][The constructed readout succeeds with probability at most $g$.]]

#sec(8,group,"把两个权重调到合适的比例","Choosing the weights")
#bi[上一页等价于][The last inequality says]
$ (q-h)j<=l a +m b. $
#bi[若 $a b>0$，取 $l=F-a,m=F-b$。因为 $(F-a)^2+(F-b)^2=F^2$，所以 $h=F$，右侧等于 $(q-h) F$。这就证明 $j<=F$。一项误差为零时，取正数趋零的极限，或直接先无损读出那一项。][For $a b>0$ take $l=F-a,m=F-b$. Since $(F-a)^2+(F-b)^2=F^2$, we have $h=F$ and the right side equals $(q-h) F$. Thus $j<=F$. At zero error on a sign take the limit from above or read that sign without disturbance first.]

#result[#bi[下界与构造现在合上了。给三个最低错误率，只用一次开方就能判断这个世界能不能存在。这里的世界指遵守第 2 节条件的一台存储器。][The obstruction and construction now meet. One square root decides whether three error floors can coexist in a memory of the kind specified in §2.]]

#bi[下一问把乘积的成绩收回来。只给 $a,b$，能把 $g$ 逼到多窄？][Now take away the product score. How far do $a,b$ alone pin down $g$?]

#sec(9,joint,"乘积不告诉你，能保底猜对多少？","Joint success without a parity score")
#bi[规定 $g<=G$。我们问哪些偏置 $x,y$ 还能做到。记 $a_+=max(a,0)$。在单位正方形里，答案是一族从左下角向外长的区域。][Impose $g<=G$. Which biases $x,y$ are possible? With $a_+=max(a,0)$, the answer in the unit square is a growing family of regions.]
$ (x-b_0)_+^2 + (y-b_0)_+^2 <= R^2. $
#tab((1.65fr,1fr,1fr),[$G$],[$b_0$],[$R$],
[$1/4<=G<=1/3$],[$4G-1$],[0],
[$1/3<=G<=1/2$],[$1-2G$],[$6G-2$],
[$1/2<=G<=1$],[$2G-1$],[$2(1-G)$])
#bi[找最先碰到 $(x,y)$ 的 $G$ 就是最小可能的联合成功率。经典情形把左侧两项改为一次方，右侧改为 $R$。#cited(3)][The first $G$ that reaches $(x,y)$ gives the least possible joint success. For a classical record replace both squares on the left by first powers and the right side by $R$.#cited(3)]

#bi[反过来，设 $x>=y$。最高可能值是 $(1+y)/2$。分别以概率 $y,x-y,1-x$ 告诉我两位、仅第一位、仅乘积，就能让猜对较难一题时也同时猜对两题。][In the other direction suppose $x>=y$. The highest possible value is $(1+y)/2$. Reveal both, only the first, or only parity with probabilities $y,x-y,1-x$. This matches the harder single-question success.]

#sec(10,joint,"门槛向下移，还能读出一个界","A second threshold, a second bound")
#bi[最好的一题照答，另一题乱猜，就有 $max(x,y)<=4g-1$。再把第 7 节的 $k$ 换成 $-k$。四个 $D$ 成对互为相反数，且 $A_+=A+(-A)_+$，所以][Read the better sign and guess the other blindly to get $max(x,y)<=4g-1$. Then replace $k$ by $-k$ in §7. The four $D$ operators come in opposite pairs and $A_+=A+(-A)_+$, so]
$ sum_(u,v)(D_(u v)+k I)_+ <= (4k+2(q-h)) I. $
#bi[两种门槛给出两条不等式。][The two thresholds now give]
$ l x+m y &<= (2G-1)q+2(1-G)h, \
 l x+m y &<= (1-2G)q+(6G-2)h. $
#bi[按第 9 节三段依次用乱猜、第二行、第一行。对后两段取 $(l,m)=((x-b_0)_+,(y-b_0)_+)$，正好得到圆的条件。][For the three ranges in §9 use blind guessing, the second line and the first line, respectively. In the last two take $(l,m)=((x-b_0)_+,(y-b_0)_+)$ to get the disk condition.]
#fine[#bi[经典的额外限制是 $g>=1-a-b$。配合乱猜，化简即得一次方的条件。][Classically $g>=1-a-b$ by the union bound. Together with blind guessing this gives the linear condition.]]

#sec(11,joint,"给这些圆上的每个点造一个盒子","Attaining the whole region")
#bi[只须四种材料。阅读者可以分辨用了哪种材料，所以各项最优值按材料比例平均。][Four ingredients suffice. The reader can see which was used, so the separate optima average with the mixing weights.]
#tab((1.6fr,1.09fr,.63fr),bi("材料","Ingredient"),[$(x,y)$],[$g$],
bi("什么都不说","Nothing"),[$(0,0)$],[$1/4$],
bi("排除一个错答案","Exclude one false pair"),[$(1/3,1/3)$],[$1/3$],
bi("纯量子比特","Pure qubit"),[$(cos t,sin t)$],[$1/2$],
bi("全说","Everything"),[$(1,1)$],[1])
#bi[第二行从三个错答案里等概率排除一个，留下三个等可能候选。第三行用第 4 节的无标记版本，$0<=t<=pi/2$。乘积隐藏使 $g<=1/2$，四个纯态投影各除以二就取到。][Row two excludes a uniformly random wrong answer, leaving three equiprobable candidates. Row three uses §4 without tags, $0<=t<=pi/2$. Hidden parity gives $g<=1/2$, attained by the four pure projectors divided by two.]

#bi[相邻两行混合扫出三段外边缘。再独立随机翻转输入符号即可分别降低两个偏置，且不会增加联合成功率。经典版把圆弧换成随机透露一位的线段。][Mix adjacent rows to trace the three frontiers. Randomly flipping input signs independently can reduce either bias without increasing joint success. In the classical version replace the arc by random disclosure of one sign.]

#sec(12,joint,"只报一个平均分会丢掉什么？","What an average can still tell us")
#bi[令 $P=(2+x+y)/4$ 为随机抽一个符号问的最优平均成功率。两权相等时第 10 节给出下界。由对称构造可达，令 $k=2sqrt(2)-2$。][Let $P=(2+x+y)/4$ be optimal mean success on a fair choice of one sign. Taking equal weights in §10 gives an attainable bound by symmetry. Set $k=2sqrt(2)-2$.]
$ g>=max(P/2,frac(4P-2+k,6sqrt(2)-4),frac(4P-2-k,4-2sqrt(2))). $
#pic("joint",bi("横轴是单题平均成功率，纵轴是联合成功率。蓝线是量子下界，绿线是经典下界。","Mean single-question success versus joint success. Blue and green are the quantum and classical minima."))
#bi[上界是 $g<=P$，取 $x=y$ 用第 9 节即可。知道两项各自的成绩后，允许范围通常更小。][The upper bound $g<=P$ follows from §9 with equality possible at $x=y$. Separate scores can narrow the range.]

#sec(13,joint,"把一项公开实验的数字放进去","Putting published numbers into the bound")
#bi[Spekkens 等人的偏振光实验在两比特任务中报告 $P_"obs"=0.851929±0.000030$。考虑多光子贡献后，他们在所检验的各种乘积中，估出的最高猜对概率为 $0.504±0.002$。#cited(1)][In a two-bit optical task Spekkens and colleagues report $P_"obs"=0.851929±0.000030$. Including multiphoton contributions, the largest estimated parity success across the parities they examined was $0.504±0.002$.#cited(1)]

#bi[做一个有条件的代入。把前一个中心值当成可实现的单题成绩，把后一个当成这个盒子的乘积成功率上限。由于第 12 节下界递增，读者即使还没找到最优单题测量也能用它。][For a conditional calculation take the first central value as attainable and the second as a cap on parity success for this box. The bound in §12 increases with $P$, so the single-sign measurements need not be optimal.]
$ 0.49855… <=g<=0.504, quad g_"classical">=0.703858. $
#bi[上界来自猜对两位必猜对乘积。经典下界为 $2P-1$。这段窄区间里，实验并未直接去测 $g$。][The upper limit follows from parity. The classical lower limit is $2P-1$. This narrow interval concerns a quantity not directly measured in that calculation.]
#fine[#bi[这是中心值的敏感性示例。论文中的估计量、误差和光源模型不能直接变成联合置信区间。][This plug-in exercise gives no joint confidence interval. The estimates have uncertainties and depend on a source model.]]

#sec(14,joint,"乘积完全看不见，能看见多少细节？","When parity is perfectly hidden")
#bi[若 $c=1/2$，两类乘积的平均态相同。此时 $x^2+y^2<=1$，且联合成功率的完整范围是][For $c=1/2$ both parity classes have the same mean state. Now $x^2+y^2<=1$, and the exact range of joint success is]
$ frac(1+sqrt(x^2+y^2),4)<= g <=min(1/2,(1+x+y)/4). $
#bi[证明下界，取 $l^2+m^2=1$，用四个正算符 $(I+D_(u v))^2/8$ 测量。展开可见和为 $I$。成功率里的 $u v$ 交叉项因乘积隐藏而消失，留下 $(1+l x+m y)/4$。朝 $(x,y)$ 取权即可。][For the lower bound take $l^2+m^2=1$. The four effects $(I+D_(u v))^2/8$ sum to $I$. The cross term in the success probability is proportional to parity and vanishes. What remains is $(1+l x+m y)/4$. Align the weights with $(x,y)$.]

#bi[要看另一侧，写 $rho_(u v)=A+u B+v C$。因为乘积隐藏，第四个系数恰为零。二元最优读法给 $norm(B)_1=x,norm(C)_1=y$，其中下标 1 表示迹范数。][For the other side write $rho_(u v)=A+u B+v C$. The fourth coefficient vanishes by hidden parity. Binary discrimination gives trace norms $norm(B)_1=x,norm(C)_1=y$.]
#fine[#bi[任意四项测量的带符号和算符范数不超过 1。展开猜中率，三项至多分别贡献 $1/4,x/4,y/4$。][Any signed sum of the measurement effects has operator norm at most 1. The three terms contribute at most $1/4,x/4,y/4$.]]

#sec(15,joint,"三项都知道，第四项仍可不确定","All three scores can leave a choice")
#bi[第 14 节的下端用无标记的 $r=x,s=y$ 量子比特。任一态的最大特征值为 $(1+sqrt(x^2+y^2))/2$，而测量的总迹为 2，故达下端。][For the lower endpoint use the untagged qubit with $r=x,s=y$. All states have largest eigenvalue $(1+sqrt(x^2+y^2))/2$ and the effects have total trace 2, giving equality.]

#bi[上端若 $x+y<=1$，分别以概率 $x,y$ 透露一位，余下保密。若 $x+y>=1$，点落在单位四分之一圆弧的凸包内，混合第 11 节第三行。两端再混合可取遍中间。][At the upper end for $x+y<=1$, reveal a sign with probabilities $x,y$, otherwise nothing. For $x+y>=1$, the point lies in the convex hull of the quarter-circle arc. Mix row three of §11. Mixing endpoints gives the interval.]

#result[#bi[例如 $a=b=1/4,c=1/2$，两盒子的三个单项最优记录完全相同。一个的联合成功率是 $(1+1/sqrt(2))/4$，另一个是 $1/2$。][At $a=b=1/4,c=1/2$ two boxes have identical optimal individual scores. One has joint success $(1+1/sqrt(2))/4$, the other $1/2$.]]
#fine[#bi[所以要问哪些性质对所有实现都成立。下面回到封面的等号。][We should ask which properties hold for every realisation. Return now to equality on the cover.]]

#sec(16,shape,"什么时候可以反推出内部结构？","When does the inside become visible?")
#bi[取 $0<a,b$，$c=F(a,b)<1/2$。第 4 节用四个标记和一个量子比特就实现了它。会不会有更省的造法？][Suppose $0<a,b$ and $c=F(a,b)<1/2$. Section 4 used four tags and a qubit. Could a smaller box work?]
#pic("sectors",bi("六个正交维度。左边画的是对称情形的布洛赫截面，四个箭头住在一个二维希尔伯特空间。","Six orthogonal dimensions. The symmetric example on the left is a Bloch section. Its four arrows live in a two-dimensional Hilbert space."))
#bi[*任何实现都至少六维。* 去掉与答案无关的附加自由度，都有同样的分工。概率 $z$ 完全读出，概率 $1-z$ 读一个纯量子比特。这个结论计入读者手中的所有标记。][*Every realisation needs at least six dimensions.* Up to auxiliary systems the same division of work is forced. A fraction $z$ is fully readable and the rest is a pure qubit. All flags held by the reader count.]
#fine[#bi[这里不追认物理材料、坐标方向或无关自由度的唯一性。相关的无乘积泄露情形见文献。#cited(4)][No uniqueness of hardware, coordinates or unused systems is asserted. See also work on zero parity leakage.#cited(4)]]

#sec(17,shape,"两堆分布能重叠多少？","How much can two distributions overlap?")
#bi[以 $sigma=u v$ 标记乘积，令 $omega_sigma=(rho_(+,sigma)+rho_(-,-sigma))/2$。用第 6 节 $T$ 的谱投影 $Pi_t$ 分块。][Let $sigma=u v$ denote parity and $omega_sigma=(rho_(+,sigma)+rho_(-,-sigma))/2$. Use the spectral projections $Pi_t$ of $T$ from §6.]
$ q_(sigma t)=tr(Pi_t omega_sigma), quad m_t=min(q_(+ t),q_(- t)), \
 e_(sigma t)=q_(sigma t)-m_t, quad b_0=1-sum_t m_t. $
#bi[$b_0$ 是两类在这台分块测量下的总变差。最优乘积测量能取得 $p=z=norm(omega_+-omega_-)_1/2$，所以 $b_0<=p$。此处 $b_0$ 只在本段证明中使用。][Here $b_0$ is the total variation of the block distributions. Optimal parity bias is $p=z=norm(omega_+-omega_-)_1/2$, so $b_0<=p$. This use of $b_0$ is local to this proof.]
$ l x+m y <=1/2 sum_(sigma,t) q_(sigma t) f_sigma(t) \
 <= (1-b_0)h+b_0 q <= (1-p)h+p q. $
#fine[#bi[重叠部分用两个 $f$ 平均不超过 $h$，多出的各用 $f_sigma<=q$。$q=l+m$。][For common mass average the two $f$ values to bound by $h$. Use $f_sigma<=q=l+m$ on the excess.]]

#sec(18,shape,"一道等式，把三个空间分开","Equality sorts the space into three parts")
#bi[取 $l=1-a/c,m=1-b/c$，都是正数。因 $c=F$，有 $h=1$。且 $x=p+(1-p)l,y=p+(1-p)m$。所以第 17 节从头到尾等号成立。][Take $l=1-a/c,m=1-b/c$, both positive. Equality $c=F$ implies $h=1$. Also $x=p+(1-p)l,y=p+(1-p)m$, so every step in §17 is tight.]

#bi[共同质量要求 $f_+=f_-$，只能在 $t=0$。单独多出的质量要求 $f_sigma=q$，只能在 $t=sigma$。每个有质量的输入还必须处在对应 $D_(u v)$ 的最高本征空间里。][Common mass requires $f_+=f_-$, possible only at $t=0$. Excess requires $f_sigma=q$, possible only at $t=sigma$. Each occupied input must saturate its corresponding $D_(u v)$ on the block.]

#bi[写 $C=Pi_0$，$P_±=Pi_(±1)$。令 $W=P_+-P_-$。现在 $tr(W(omega_+-omega_-))=2p$，恰是迹范数。把差的正部和负部分开，正部只能住在 $P_+$，负部只能住在 $P_-$。][Write $C=Pi_0$, $P_±=Pi_(±1)$ and $W=P_+-P_-$. Now $tr(W(omega_+-omega_-))=2p$, the trace norm. Its positive and negative parts must live on $P_+$ and $P_-$ respectively.]
#fine[#bi[所以 $C omega_+ C=C omega_- C$。一类不占对侧，故各 $omega_sigma$ 在中央与外侧之间也不能有交叉项。][Thus $C omega_+ C=C omega_- C$. Neither class occupies the opposite side, so each $omega_sigma$ also has zero central-to-outer cross block.]]

#sec(19,shape,"为什么不能把四个标记挤成三个？","Why four tags cannot be squeezed into three")
#bi[中央有 $M N=-N M$。把 $M$ 的正本征基用 $N$ 搬到负本征空间，两边一一配对。选好坐标，可写作两个泡利矩阵张量同一个单位阵。][On the centre $M N=-N M$. Applying $N$ maps a positive eigenbasis of $M$ onto a negative one. Thus in suitable coordinates the pair is two Pauli matrices tensored with an identity.]

#bi[中央的每个输入只能形如 $rho_(u v)^0 ⊗ A_(u v)$，其中第一因子是第 4 节的纯态。将两类中央平均态相等的式子按 $I,X,Z$ 分别比较。因 $l,m$ 都非零，四个 $A_(u v)$ 完全相等，迹均为 $1-p$。][Each central input has form $rho_(u v)^0 ⊗ A_(u v)$ with the pure state of §4. Compare the equal central parity averages in the coefficients of $I,X,Z$. Since both $l,m$ are nonzero, all four $A_(u v)$ coincide, with trace $1-p$.]

#bi[每个输入还剩 $p>0$ 在外侧。那里 $M=sigma N$，同类两种符号占 $M$ 的相反本征空间，故有四个正交标记。上页平均交叉项为零，分别投到这两个正交空间可知每个输入的交叉项也为零。][Each input has mass $p>0$ left outside. There $M=sigma N$, and the two signs occupy opposite eigenspaces of $M$, giving four orthogonal tags. Projecting the vanishing average cross block onto each such space kills the individual cross blocks too.]
#result[#bi[中央至少两维，加外侧四维。第 4 节恰好够。][Two central dimensions plus four outer ones. Section 4 is optimal.]]

#sec(20,robust,"不可能精确读出等号，怎么办？","What survives imperfect scores?")
#bi[先给一个可以直接用的充分条件。量子实现须存在，三项指真正的最优误差。令][Here is a sufficient condition. Assume an actual quantum realisation and true optimal errors. Define]
$ p=1-2c, quad Delta=sqrt(2)+(2-sqrt(2))p-x-y. $
#result[#bi[若 $0.49<=p<=0.51$ 且 $Delta<=0.01$，维数仍至少是六。][If $0.49<=p<=0.51$ and $Delta<=0.01$, at least six dimensions are still required.]]

#bi[以 $c=1/4$，$a=b=(2-sqrt(2))/8$ 为中心。三项误差各自偏差不超过 $0.0019$，就有 $|p-1/2|<=0.0038$ 和 $Delta<0.01$。这里的精度是绝对误差，约 0.19 个百分点。][Take $c=1/4$, $a=b=(2-sqrt(2))/8$. Deviations up to $0.0019$ in each error imply $|p-1/2|<=0.0038$ and $Delta<0.01$. This means 0.19 percentage points of absolute tolerance.]

#bi[接下来四节证明它。若不想依赖“已知最优”这个前提，直接翻到 #to(25)。][The next four sections prove this. To avoid assuming known optimality, turn to #to(25).]
#fine[#bi[这里给的是保守的充分精度，没有断言刚超过就失效。见 #data("resolution")。][This tolerance is sufficient. It is not claimed sharp. See #data("resolution").]]

#sec(21,robust,"把离等号的距离逐项拆开","Decomposing the deficit")
#bi[沿用第 17 节，取 $l=m=1$，$f_sigma=sqrt(2+2sigma t)$。简写 $rho_(r,sigma)'=rho_(r,r sigma)$。令 $R$ 为没有取到各块最大本征值的损失。][Use §17 with $l=m=1$ and $f_sigma=sqrt(2+2sigma t)$. Abbreviate $rho_(r,sigma)'=rho_(r,r sigma)$. Write $R$ for the shortfall from block maxima.]
$ R=1/4 sum_(r,sigma,t) tr(Pi_t rho'_(r,sigma)(f_sigma I-r(M+sigma N))). $
#bi[把第 17 节每个不等号两边相减。所有项非负。][Subtract successive terms in §17. All contributions are nonnegative.]
$ Delta &=(2-sqrt(2))(p-b_0)+R \
 &+sum_t m_t (sqrt(2)-(f_++f_-)/2) \
 &+1/2 sum_(sigma,t) e_(sigma t) (2-f_sigma). $
#bi[中央 $C$ 取 $|t|<2/3$，其余按正负分列两侧。记 $f_0=sqrt(2/3)$，$f_1=sqrt(10/3)$，$gamma=sqrt(2)-(f_0+f_1)/2$。外侧每单位共同质量至少耗掉 $gamma$。][Let $C$ project onto $|t|<2/3$ and split the rest by sign. Set $f_0=sqrt(2/3)$, $f_1=sqrt(10/3)$ and $gamma=sqrt(2)-(f_0+f_1)/2$. Outer common mass costs at least $gamma$ per unit.]
#fine[#bi[中央共同质量至少 $1-p-Delta/gamma>0$。中央的两个反射不能在一维实现 $|t|<1$。][Central common mass is at least $1-p-Delta/gamma>0$. Dimension one cannot realise $|t|<1$.]]

#sec(22,robust,"一个输入能全藏进中央吗？","How much of one input fits in the centre?")
#bi[设 $ell=1/2 sum_(sigma,t in C)e_(sigma t)$ 表示中央多出的平均质量，$mu_sigma=tr(C omega_sigma)$。保留外侧各块的区分能力，同时可在中央作最优乘积测量，所以][Let $ell=1/2 sum_(sigma,t in C)e_(sigma t)$ be mean central excess and $mu_sigma=tr(C omega_sigma)$. Retain all outer block distinctions and read parity optimally inside the centre. Then]
$ mu_sigma <=1-b_0+2ell, \
 norm(C(omega_+-omega_-) C)_1 <=2(p-b_0+ell). $
#bi[在中央逐块定义 $J_sigma=(M+sigma N)/f_sigma$。二者平方为 1，反对易。定义符号判错所损失的偏置][On each central block let $J_sigma=(M+sigma N)/f_sigma$. The two square to the identity and anticommute. Define the loss of sign bias]
$ B_sigma=1/2 sum_r tr(C rho'_(r,sigma)(I-r J_sigma))<=2 R_C/f_0. $
#bi[对另一类 $-sigma$，两种反对易期望值的平方和不超过质量平方。若该输入中央质量为 $a'$，而正确方向损失 $e'$，横向期望绝对值至多 $sqrt(2a' e')$。平均后][For the opposite class the squared expectations sum to at most squared mass. Given mass $a'$ and a deficit $e'$ along the signed direction, the transverse expectation has magnitude at most $sqrt(2a' e')$. Averaging gives]
$ |tr(C J_sigma omega_(-sigma))|<=sqrt(2B_(-sigma)). $

#sec(23,robust,"漏掉一个外侧符号会怎样？","Suppose one outer sign is absent")
#bi[同类两输入的中央质量之差的一半，绝对值至多 $|tr(C J_sigma omega_sigma)|+B_sigma$。这是展开 $B_sigma$ 后，对两项非负损失之差取绝对值。由上一页，每个输入的中央质量至多][Half the difference in central masses within one class has magnitude at most $|tr(C J_sigma omega_sigma)|+B_sigma$. Expand the two nonnegative losses in $B_sigma$ and bound their difference by their sum. Thus each central mass is at most]
$ 1-p+3(p-b_0)+4ell+B_sigma+sqrt(2B_(-sigma)). $
#bi[假设某输入 $(r,sigma)$ 在本侧，即 $sigma t>=2/3$，缺少 $J_sigma$ 的本征值 $r$。此处仍按上页公式定义 $J_sigma$。于是本侧每单位质量损失至少 $2f_1$，计入 $R$ 时乘 $1/4$。][Suppose for some input $(r,sigma)$ the side $sigma t>=2/3$ lacks eigenvalue $r$ of $J_sigma$, using the same normalisation there. Each unit of mass there loses at least $2f_1$, weighted by $1/4$ in $R$.]

#bi[对侧该输入的质量至多为该类总质量的两倍。两边合起来，这个输入的外侧质量就不超过][On the opposite side the individual mass is at most twice the class mass. Total outer mass for this input is bounded by]
$ 2 R_"out"/f_1+2 sum_("out") m_t+2 sum_(sigma t<=-2/3)e_(sigma t). $
#fine[#bi[$R_C,R_"out"$ 按第 21 节的 $t$ 分区求和。][Sum $R_C,R_"out"$ over the corresponding blocks in §21.]]

#sec(24,robust,"五维装不下的定量理由","A quantitative obstruction in dimension five")
#bi[把上页两个质量相加，左边是 1。抵消 $1-p$，用第 21 节里各项分别支付线性损失。下表是每项乘数的上界。][Add the masses from §23. The left side is 1. Cancel $1-p$ and charge each linear loss to its own term in §21. The coefficients are bounded as follows.]
#tab((1.7fr,1fr,1fr),bi("损失项","Contribution"),bi("系数","Factor"),bi("小于","Less than"),
bi("乘积","Parity"),[$3/(2-sqrt(2))$],[5.13],
bi("外侧重叠","Outer overlap"),[$2/gamma$],[21.49],
bi("中央多出","Central excess"),[$4/(2-f_1)$],[22.96],
bi("去了对侧","Wrong side"),[$4/(2-f_0)$],[3.38],
bi("中央、外侧符号","Signs in either region"),[$2/f_0,2/f_1$],[2.45])
#bi[根号项至多 $2sqrt(Delta/f_0)$。因此少一个外侧符号就要求][The square-root term is at most $2sqrt(Delta/f_0)$. A missing outer sign would therefore require]
$ p<=23 Delta+2.25sqrt(Delta)<=0.455<0.49. $
#result[#bi[矛盾。两侧均需两个正交符号方向。加上中央至少两维，仍然至少六维。][A contradiction. Each side needs two orthogonal sign directions. With the centre we still need at least six dimensions.]]
#fine[#data("stability") #h(1fr) #src("box")]

#sec(25,trial,"请把“最低”两个字拿掉","Take the word minimum away")
#bi[实验室能给我的常常只有一次次答对或答错。靠它们，能排除一切五维装置吗？如果输入只是两张纸条，四维装置就能把内容全记住，再故意答错。得控制从哪里往盒子送信息。][A lab may give me only correct and incorrect answers. Can I rule out every five-dimensional device? If it gets both slips directly, four dimensions suffice to remember them perfectly and spoil replies at will. We must control the source.#cited(5)]

#bi[另做一个实验。可信的源每轮抽两个独立公平符号 $u,v$。以概率 $p$ 发正交标记，直接写明两位。以概率 $1-p$ 发量子比特，沿两条正交轴之一，乘积选轴，第一个符号选方向。#cited(5)][Run a different experiment. A trusted source draws independent fair $u,v$. With probability $p$ it sends an orthogonal tag identifying the pair. Otherwise it sends a qubit on one of two perpendicular axes. The product selects the axis and the first sign selects its orientation.]
$ tau_(u v) = 1/2 (I+ (u+v)/2 Z + (u-v)/2 X). $
#bi[标记和量子比特占正交空间。盒子接到这个系统后，只能把一个 $d$ 维系统交给读者。交完，裁判才随机等概率问 $U$ 或 $V$。][Tag and qubit spaces are orthogonal. The encoder receives the system and may pass only a $d$-dimensional system to the reader. Only then does the referee fairly ask for $U$ or $V$.]
#fine[#bi[输入符号本身不交给编码器。读者也不会从别处得知本轮是标记还是量子比特。][The encoder does not receive the input labels separately. The reader has no external indication of the branch.]]

#sec(26,trial,"五维盒子最多答对多少次？","How well can five dimensions do?")
#pic("dimensions",bi("取 p = 1/2。柱顶是每轮可达的最高答对概率。纵轴从 83% 起。","At p = 1/2 the columns show sharp single-trial success limits. The vertical axis starts at 83%."))
#bi[允许任意量子编码与任意二元读法。两端可以事先共享独立的经典随机数。没有预共享纠缠、额外通信、漏报或根据结果筛选轮次。一维只等于瞎猜。][Allow any quantum encoding and binary readout. Encoder and reader can share independent classical randomness. No prior shared entanglement, side channel, missing replies or postselection. One dimension gives blind guessing.]
$ P_5=(11+sqrt(13))/16, quad P_6=(6+sqrt(2))/8. $
#bi[要区别它们，差距约 1.39 个百分点。下一步要证，这个差距拿再复杂的五维编码也抹不平。][The gap is about 1.39 percentage points. Can a more elaborate five-dimensional encoding close it?]

#sec(27,trial,"找出最适合读量子比特的那一块","Find the best block for reading the qubit")
#bi[固定随机数。给定编码，两种读法仍可取反射 $M,N$。把平均成功率 $P$ 换成 $S=4P-2$，则每对输入的贡献为 $u M+v N$ 的期望，四对等概率。][Fix shared randomness. For a fixed encoder both readouts can be reflections $M,N$. Write $S=4P-2$. Each pair contributes the expectation of $u M+v N$, averaged over the four pairs.]

#bi[对 $T=(M N+N M)/2$ 分块。取 $|t|$ 最小的一块。若 $|t|<1$，在其中 $(M+N)/f_+$ 与 $(M-N)/f_-$ 是反对易反射，按第 19 节可拆成二维块。只选其中一块。][Resolve $T=(M N+N M)/2$. Pick a sector with minimum $|t|$. If $|t|<1$, the reflections $(M+N)/f_+$ and $(M-N)/f_-$ anticommute and split into two-dimensional blocks as in §19. Choose one such block.]
$ A=sqrt(2+2|t|)=2cos phi, quad B=sqrt(2-2|t|)=2sin phi, \
 0<=phi<=pi/4. $
#bi[量子比特分支的两类乘积平均态相同，经过任何量子信道仍相同。由第 17 节共同质量的论证，该分支 $S$ 至多是各块 $(f_++f_-)/2$ 的最大值，即 $(A+B)/2$。][The two parity averages of the qubit coincide, even after any channel. By the common-mass argument of §17 its $S$ cannot exceed the largest block average $(f_++f_-)/2$, precisely $(A+B)/2$.]

#sec(28,trial,"其余每多一维，只能救一个答案","One extra direction helps at most one label")
#bi[标记分支可以为每个输入挑最有利的输出态。刚才选出的二维块给四个 $u M+v N$ 的最大本征值分别是 $A,A,B,B$，顺序可换。其余空间每改善一个数，至少花掉一个维度。][For each tag the encoder can select its best output state. On the chosen two-dimensional block the four operators $u M+v N$ have maximum eigenvalues $A,A,B,B$ in some order. Each improvement elsewhere costs at least one dimension.]

#bi[理由是其余非平凡二维块最多改善两项。它们的较小长度不超过 $B$，较大长度只对应同一乘积下的两种符号。对易的一维块最多为一个输入给出 2，其余得 0 或 $-2$。][Another nontrivial two-dimensional block can improve at most two entries. Its smaller length is at most $B$ and the larger serves just the two signs of a single parity. A commuting one-dimensional block offers 2 to only one input, and 0 or $-2$ to the others.]

#result[#bi[故 $d-2$ 个名额，至多把列表中最小的 $d-2$ 项换成 2。五维时，标记分支 $S$ 至多 $(6+A)/4$。][Thus $d-2$ extra dimensions can at best replace the $d-2$ smallest entries by 2. At dimension five the tag score is bounded by $(6+A)/4$.]]
#fine[#bi[若全对易，量子比特分支至多 1，标记分支至多 $min(2,d/2)$。对 $d>=2$，已包含在下页 $phi=0$ 的上界里。][For entirely commuting readouts the bounds are 1 and $min(2,d/2)$ respectively. For $d>=2$ these are covered by $phi=0$ on the next page.]]

#sec(29,trial,"把几何上限做成读出器","Build a reader attaining the limit")
#bi[把两分支按比例相加。下表给出的 $D,L,H$ 使 $S<=D+L cos phi+H sin phi$，最大为 $D+sqrt(L^2+H^2)$。][Weighting the branches gives $S<=D+L cos phi+H sin phi$ with the following coefficients. Its maximum is $D+sqrt(L^2+H^2)$.]
#tab((.55fr,1fr,1fr,1fr),[$d$],[$D$],[$L$],[$H$],[2],[0],[1],[1],[3],[$p/2$],[1],[$1-p/2$],[4],[$p$],[1],[$1-p$],[5],[$3p/2$],[$1-p/2$],[$1-p$],[6],[$2p$],[$1-p$],[$1-p$])
#bi[取 $(cos phi,sin phi)$ 沿 $(L,H)$，若两者皆零可任选。放一个二维块，原样交付量子比特。在这里读][Align $(cos phi,sin phi)$ with $(L,H)$, choosing freely if both vanish. Pass the qubit unchanged into a two-dimensional block and read]
$ M=cos phi Z+sin phi X, quad N=cos phi Z-sin phi X. $
#bi[依次为 $(+,-),(-,+),(+,+),(-,-)$ 添加单独方向，读数就是对应的两符号。每个标记送到对它最好的本征态。两条上界同时取到。][Add separate directions for $(+,-),(-,+),(+,+),(-,-)$ in order, with those signs as readouts. Map every tag to its best eigenstate. Both branch bounds are attained.]
#fine[#bi[第 26 节代 $p=1/2$。维数大于六无进一步收益，见 #data("memory")。][Section 26 sets $p=1/2$. No further gain is possible beyond six. See #data("memory").]]

#sec(30,game,"怎样把维数变成一次统计检验？","Turning dimension into a statistical test")
#bi[固定 $p=1/2$。公开记录是每轮的 $u,v$、问题和二元回答。源的分支、编码器和读者共用的随机数对裁判保密。比较两种假设。][Fix $p=1/2$. The public transcript is each pair $u,v$, the question and the binary reply. The source branch and shared random seed are private. Compare two hypotheses.]
#sub("小盒子","Small box")
#bi[每轮至多五维。可按过去的经典历史改策略。条件于过去，仍用第 25、26 节的新输入和通信规则，不能跨轮积存纠缠。][Dimension at most five in each round. Strategies may depend on classical history. Given the past, the fresh inputs and communication rules of §§25–26 still hold. No stored entanglement across rounds.]
#sub("指定的大盒子","Specified large box")
#bi[第 29 节的理想六维方案，独立重复。六维盒子也能故意答错，因此不能保证识别任意六维装置。][Independent repeats of the ideal six-dimensional scheme of §29. An arbitrary large box could deliberately underperform, so it cannot be the promised alternative.]
#result[#bi[预先固定轮数，允许随机裁决。误把小盒子认成大的概率至多 5%，漏掉指定大盒子的概率也至多 5%。最少须做 *4106 轮*。][Fix the horizon in advance and allow randomised decisions. Require at most 5% false alarms and at most 5% misses for the specified alternative. The exact minimum is *4,106 rounds*.]]

#sec(31,game,"4106 轮的裁决规则","A rule for 4,106 rounds")
#bi[记猜对次数为 $K$。超过 3778 次就判大，少于就不判大。刚好 3778 次时，再独立以 $171/200$ 的概率判大。][Let $K$ count correct replies. Declare large above 3,778 and decline below. On exactly 3,778, independently declare large with probability $171/200$.]
#pic("power",bi("两条曲线分别是最难分的一对五维和六维装置的得分分布。阴影标出会出错的两侧，临界格按正文分配。","Score laws of a least distinguishable pair. Shading indicates the error tails. Split the boundary point by the rule in the text."))
#bi[小盒子每轮在给定历史下的成功概率至多 $P_5$。从末轮往回算，判大的概率随已有成功数单调不减，故每轮都用 $P_5$ 就给出上界。][Given the past the small box succeeds with probability at most $P_5$. The chance of declaring large increases with the current score. Working backwards, replace each success probability by $P_5$ for an upper bound.]
#fine[#bi[等价地，把各轮成败和独立伯努利试验用同一串均匀随机数耦合。][Equivalently couple the wins to independent Bernoulli trials using common uniform random numbers.]]

#sec(32,game,"为什么看完整记录也不能少做一轮？","Why the full transcript cannot save a trial")
#bi[找一台特别难分的五维盒子。每轮独立随机交换两题，并分别随机翻转两个符号，读者用同一个随机种子把答案换回来。四个量子比特方向组成正方形，上述置换可用空间旋转实现，标记只须换名。][Construct a hard five-dimensional box. Independently swap the questions and flip the two signs at random. The reader undoes the relabelling with the shared seed. The qubit directions form a square. Spatial rotations implement these permutations and tags can be relabelled.]

#bi[这群变换在所有“输入、问题”上可互相到达。将第 29 节的五维最优方案这样平均，每个公开题目的答对概率都是 $P_5$。理想六维方案本来就处处为 $P_6$。][This group acts transitively on input-question triples. Averaging the optimal five-dimensional scheme makes every public case have success probability $P_5$. The ideal six-dimensional one already gives $P_6$ everywhere.]

#bi[整份记录的大对小似然比只剩][For a whole transcript the large-to-small likelihood ratio reduces to]
$ (P_6/P_5)^K ((1-P_6)/(1-P_5))^(n-K). $
#fine[#bi[它随 $K$ 严格递增。把同样的误报额度从小比值移给大比值，检出率只会提高。这就是这里的最强检验原理。#cited(6)][It increases strictly with $K$. Moving a fixed false-positive allowance towards a larger ratio only improves power. This is the testing principle needed here.#cited(6)]]

#sec(33,game,"4105 和 4106 之间的最后一步","The last step from 4,105 to 4,106")
#bi[记 $T_i=Pr_i(K>k)$，$m_i=Pr_i(K=k)$，用参数 $P_i$ 的二项分布。4105 轮在 $k=3777$ 处，最强检验把临界格按 $(0.05-T_5)/m_5$ 分给大盒子。检出率仍不足。][Use binomial probabilities $T_i=Pr_i(K>k)$ and $m_i=Pr_i(K=k)$ at $P_i$. With 4,105 rounds set $k=3777$. The most powerful test gives a fraction $(0.05-T_5)/m_5$ of the tie to the large box. It still falls short.]
#tab((1fr,1fr,1fr,1.29fr),bi("轮数","Rounds"),bi("临界格","Tie"),bi("误报","Size"),bi("检出率","Power"),
[4105],[3777],[0.05],[$<0.949935$],[4106],[3778],[$<0.049996$],[$>0.950001$])
#bi[少轮的检验总能靠忽略末轮补到 4105，所以全部排除。#src("memory") 先用分母 $10^16$ 的有理数包住两个成功率，再从全胜项向下用整数递推，向对证明不利的方向取界。][Any shorter test could ignore later rounds up to 4,105. That rules out all shorter tests too. #src("memory") brackets both probabilities with denominator $10^16$ and recurs down from all wins using integers with conservative bounds.]
#fine[#bi[下界用稍低的五维概率和稍高的六维概率，让单调检验更容易成功。上界核验第 31 节时相反。见 #data("horizon")。][For impossibility, lower the small probability and raise the large one to help a monotone test. Reverse this for §31. See #data("horizon").]]

#sec(34,game,"真要动手，我会留点余量","A less delicate laboratory design")
#bi[4106 轮是理想规则的极限。假如能保证小盒子每轮即使给定过去也至多达到 $P_5+0.0005$，指定大盒子至少达到 $P_6-0.0005$，可以用一个方便的整数。][The 4,106-round result sits close to the boundary. Suppose the conditional success of a small box never exceeds $P_5+0.0005$, and that of the specified large box never falls below $P_6-0.0005$. We can use a simple integer.]
#result[#bi[预先约定做 5000 轮。至少答对 4600 次才判大。误报概率小于 $0.04851$，检出率大于 $0.95645$。][Fix 5,000 rounds. Declare large on at least 4,600 correct replies. False alarm probability is below $0.04851$ and power exceeds $0.95645$.]]

#bi[偏移量是一个另外要核准的假设。例如若只有制备偏差，对每个输入的实际全系统态与指定态的迹距离至多 $0.0005$，任何后续信道和二元读法的成功概率偏移都不超过它。][The drift bound requires its own calibration. For example, if only preparation is imperfect and each complete emitted state has trace distance at most $0.0005$ from its target, no subsequent channel and binary readout can change success by more.]
#fine[#bi[迹距离指差的迹范数的一半。泄露题目、偷传标记或条件不满足须重新建模。这里是实验设计，没有采集这 5000 次数据。][Trace distance is half the trace norm of the difference. Question leakage or extra channels require a new model. This is a design, with no 5,000-trial dataset collected.]]

#sec(35,refs,"经验在什么地方长出了必要性？","Where did necessity enter?")
#bi[第一种办法拿三项最小误差作输入。它们给出了让这个盒子在物理上成为可能的限制。落在边界上，四个可分辨标记和一个量子比特，一个都不能省。][The first approach takes three optimum errors as data. They constrain what can physically realise a box. At the interior of the curved boundary we need all four readable tags and the qubit.]

#bi[第二种办法只数实际答对多少次。为此，我把一部分信任移到了输入端，明确了两端能交换什么。代价也能算，五维和六维成绩只差一点点，要花几千次经验才能稳妥地区分。][The second counts actual successes. I had to put trust in the source and say what could travel between the devices. The price is measurable. Five and six dimensions differ only a little in score. Distinguishing them reliably takes thousands of trials.]

#result[#bi[这两种推理都有条件。把“装置一定诚实”悄悄换成“我问过很多次”，即使真问到无穷多次，也补不回少掉的前提。][Both arguments are conditional. Unlimited repetition cannot by itself justify trusting a device to reveal its best performance.]]
#fine[#bi[前篇 #book1 讨论重复的方式。下篇 #book3 让不同实验共用一个世界。][See #book1 for ways to repeat an experiment and #book3 for a common model across experiments.]]

#sec(36,refs,"这片边界以前画到哪里？","Related work on the boundary")
#ref(1,"R. W. Spekkens et al.","Preparation contextuality powers parity-oblivious multiplexing.","https://arxiv.org/abs/0805.1463",bi("见第 3 至 5 页的编码、两比特实验数据与多光子修正。这里未重做光学实验。","See pp. 3–5 on encoding, the two-bit experiment and multiphoton corrections. We did not repeat the optics."))
#ref(2,"A. Tavakoli, E. Zambrini Cruzeiro, R. Uola & A. A. Abbott.","Bounding and simulating contextual correlations in quantum theory.","https://arxiv.org/abs/2010.04751",bi("式 42–44 和附录 G 已研究等权单题成功率与乘积信息代价，并给出达到边界的混合构造。","Eqs. 42–44 and Appendix G study equal-weight single scores and parity information cost, with a saturating mixture."))
#ref(3,"A. Tavakoli, E. Zambrini Cruzeiro, E. Woodhead & S. Pironio.","Informationally restricted correlations.","https://arxiv.org/abs/2007.16145",bi("把猜中完整输入的概率作为信息限制。这里给两道单题偏置的显式区域。","Guessing the whole input as an information constraint. Here we derive an explicit two-bias region."))
#fine[#bi[本文用直接的算符不等式作推导。以上关联不表示有关曲线或构造首次出现于此。][We use elementary operator inequalities and make no claim that these curves or constructions first appear here.]]

#sec(37,refs,"怎样独立查账？","Independent checks")
#ref(4,"R. K. Singh et al.","Self-testing in a constrained prepare-measure scenario sans assuming quantum dimension.","https://arxiv.org/abs/2505.19581",bi("参看带制备约束的结构反推。本文第 16 节起允许部分乘积信息。","See the constrained prepare-and-measure setting. Our §16 onwards allows partial parity information."))
#ref(5,"R. Gallego et al.","Device-independent tests of classical and quantum dimensions.","https://arxiv.org/abs/1010.5064",bi("制备与测量中的维数见证。第 25 节另行假设输入源可信。","Dimension witnesses in prepare-and-measure experiments. Section 25 separately assumes a trusted source."))
#ref(6,"J. Neyman & E. S. Pearson.","On the problem of the most efficient tests of statistical hypotheses.","https://doi.org/10.1098/rsta.1933.0009",bi("对两个简单假设优先分配给高似然比记录的原理。","The likelihood-ratio ordering principle for two simple hypotheses."))
#fine[#bi[#src("check") 重算全部数据。#src("matrix_check") 独立搭出 505 组不同维数与混合比例的装置，另测随机复矩阵。#lab 或读 #readme 。][#src("check") regenerates the data. #src("matrix_check") independently constructs 505 devices at different dimensions and mixing weights and tests random complex ensembles. See the #readme or #lab.]]
