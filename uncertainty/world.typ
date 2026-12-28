#import "theme.typ": *
#let name=bi("世界自洽吗？两张胜率都是八成的表","Is the world consistent? Two tables with an 80% win rate")
#show: layout.with(name,bi("世界自洽吗    /    两张表","IS THE WORLD CONSISTENT?    /    TWO TABLES"),bi("从不确定性下界到共同模型、抽题自由与自适应检验","From uncertainty bounds to common models, setting dependence and adaptive tests"))
#let ask=bi("把猜想写清楚","MAKING THE QUESTION PRECISE")
#let two=bi("两张表","TWO TABLES")
#let input=bi("抽题与因果","SETTINGS AND CAUSALITY")
#let real=bi("把真实计数代进去","DATA FROM DELFT")
#let score=bi("该去看哪一格","CHOOSING THE NEXT CELL")
#let fixed=bi("固定轮数的最优检验","OPTIMAL FIXED HORIZON")
#let beyond=bi("实验以外","BEYOND THE EXPERIMENT")
#let E=math.bb("E")
#let cpp=link(files+"bell.cpp",raw("bell.cpp"))
#let book4=url(files+"repeat-"+bi("zh","en")+".pdf","第四篇","Part IV")
#let book1=url(files+"paper-"+bi("zh","en")+".pdf","《给我无穷多次经验，能推出先验吗？》","Can unlimited experience reveal a prior?")
#let book2=url(files+"box-"+bi("zh","en")+".pdf","《只知道三种误差，能看见盒子里面吗？》","Inside the box")
#txt(bi("物理随笔     /     不确定性的下界     Ⅲ","PHYSICS NOTES     /     LIMITS TO KNOWLEDGE     III"),c:teal,b:true,sz:10pt)
#v(14pt)
#title("世界自洽吗？\n两张胜率都是八成的表","Is the world consistent?\nTwo tables with an 80% win rate")
#v(7pt)
#bi[我曾以为，只要问清一个实验的极限，就能拿实际结果去对照。下面这场游戏，量子力学容许赢到约 85.36%。两份报告都只赢了 80%。][I thought I could test an experiment by checking its ultimate limit. Quantum theory permits about 85.36% wins in the game below. Both reports give just 80%.]
#pic("profiles",bi("格内数字是各题的失败概率。左甲右乙，四题等概率。两张都是人为构造的精确概率表。","Each cell gives its loss probability. The four questions are equally likely. A on the left and B on the right are synthetic, exact laws."))
#bi[甲表能用一对自旋实现。乙表就算给无穷多维也不行。那条完全正确的总分上界漏掉了什么？][One pair of spins can realise A. Even unlimited dimension cannot realise B. What did a perfectly valid score bound miss?]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("含公开实验汇总计数    ·    未经同行评议","INCLUDES PUBLISHED COUNTS    ·    NOT PEER REVIEWED"))

#sec(1,ask,"我一直默认，世界是一致的","I had taken consistency for granted")
#bi[今天拿到一份记录，明天拿到另一份。我会去找同一套规律解释它们。假如找不到，我先怀疑仪器、样本、计算，最后才问，两份经验真的属于同一个世界吗？][I get one record today and another tomorrow. I look for one set of laws to explain both. If I fail I suspect my instrument, sample or calculation long before questioning whether the records belong to one world.]

#bi[但只说“同一个世界”还没有做出任何承诺。我能编一本册子，写清每种场合应该掷哪枚骰子。若每次不合都允许添一个新场合，什么记录都不会和这本册子冲突。][Yet saying “one world” need commit me to very little. I can keep a book specifying a fresh die for every circumstance. If every discrepancy licenses another circumstance, nothing conflicts with the book.]

#result[#bi[有内容的问题得指明两次经验之间，*哪些东西不许跟着换*。同一方向？同一制备？同一条局域因果律？同一种抽题自由？][A testable question must say *what has to stay fixed across experiences*. A direction? A preparation? Local causality? The way settings are chosen?]]
#fine[#bi[先读到 #to(11) 可看清两张表的差别。实测计数从 #to(20) 开始。想看最少测几次，跳到 #to(26)。][Read through §11 for the two tables, §20 for published counts and §26 for the price of a test.]]

#sec(2,ask,"先别急着选海森堡","Which kind of uncertainty?")
#bi[一束粒子的制备分散、两台仪器共同测量时的误差、有限记录对模型的分辨能力，是不同的问题。位置动量的关系不能直接搬到一张骰子表上。#cited(1)][Spread in a prepared state, errors in a joint measurement and our ability to distinguish models using finite records are different questions. A position–momentum relation cannot simply be applied to a table of dice.#cited(1)]
#bi[拿第一篇的单颗自旋。泡利矩阵满足 $Delta X Delta Z >= |⟨Y⟩|$。每个旋钮都给 $I/2$，左边恒为 1，右边恒为 0。它不告诉我换签能省几颗。][For the Pauli matrices of the first essay, $Delta X Delta Z >= |⟨Y⟩|$. Every dial setting gives $I/2$, so the two sides stay at 1 and 0. This tells me little about the value of a redraw.]
#sub("换一个可以拿实验核对的量","A quantity we can test")
#bi[先定实验、允许的物理模型和一个计分办法。每个结果损失 $f$ 在 0 和 1 之间。模型族 $K$ 能达到的最低平均损失是][Fix an experiment, permitted models and a scoring rule. Each outcome has loss $f$ between 0 and 1. For a family $K$ of record laws the lowest achievable mean loss is]
$ L_K(f)=inf_(q in K) E_q f. $
#bi[例如输一局算 1，赢一局算 0。下界约束的是概率律。一次也没输，可能只是运气好。][For example, count a loss as 1 and a win as 0. The bound concerns a probability law. Even an unbroken run of wins can be lucky.]

#sec(3,ask,"如果知道所有下界呢？","What if we know all the lower bounds?")
#bi[记录只取有限种值。$p$ 是待检验的整条概率律。$K$ 非空、闭且凸，例如允许先随机挑模型，再按该模型做完整实验。则][Take a finite record alphabet and a candidate law $p$. Suppose $K$ is nonempty, closed and convex, for example when one may randomise over complete experiments. Then]
$ min_(q in K) 1/2 sum_i |p_i-q_i| \
 =max_(0<=f<=1) (L_K(f)-E_p f). $
#bi[左边是总变差距离。固定 $q$，把 $q_i>p_i$ 的各格罚 1，别处罚 0，就得到距离。对双方混合策略，有限维双线性极小极大定理允许交换最小和最大。若 $K$ 是多面体，也可对左边的线性规划取对偶。][The left is total variation distance. For fixed $q$, charge 1 wherever $q_i>p_i$ and 0 elsewhere. The best gap equals that distance. Finite-dimensional bilinear minimax interchanges minimum and maximum. For a polytope one can also use linear programming duality.]

#result[#bi[一个下界可以否决一个模型族。一整族线性损失下界在这些条件下还能决定相容性，连至少要把概率改动多少也一并给出。][One bound can rule out a model family. Under these conditions the full collection determines compatibility and even the minimum change in probabilities needed to restore it.]]
#fine[#bi[所有 $f$ 要用同一份联合记录。若手里只有互不同时测的边缘律，先把设置标签及其抽取概率也放进记录。][Use a common record space. For separate settings include the setting label and its sampling probability.]]

#sec(4,ask,"要从经验推出必要条件，还差哪一步？","From experience to a necessary condition")
#bi[设 $H$ 是一句关于世界的话。例如“存储器至少六维”。把满足它和不满足它的模型各自能给的记录律列出来，记作 $K_H,K_(¬ H)$。][Let $H$ be a claim about the world, such as a memory having dimension at least six. Collect the record laws possible with and without it in $K_H,K_(¬ H)$.]
$ p in K_H union K_(¬ H), quad p in.not K_(¬ H). $
#bi[两项同时成立，才能说经验在这个类里迫使 $H$ 成立。若数据跟全部模型都冲突，就不能把它当作任何一条具体物理主张的胜利。][Only together do these imply that the experience forces $H$ in the stated class. If no model fits, that is no victory for any one physical claim.]

#bi[有限数据可以先给一个覆盖真实规律的置信集合。整个集合避开反例一侧，便能按覆盖保证排除该侧。与另一侧有交集只说明尚有相容候选。][With finite data one may use a confidence set for the law. If the whole set excludes counterexamples, its coverage guarantee controls false exclusion. Overlap with the other side leaves candidates in play.]
#fine[#bi[这里的必要性相对于模型、仪器和协议。若某种结构能被换掉而记录律不变，任何只读这些记录的算法都无从认出它。][Necessity is relative to the models, instruments and protocol. A change preserving every record law is invisible to any procedure using those records.]]

#sec(5,ask,"一整族下界也有看不见的东西","Even all linear bounds can be blind")
#bi[候选世界只有两种硬币，正面概率为 $1/4$ 或 $3/4$，买定以后不许换。单次读数的每一个线性下界，公平硬币都能通过。因为它就在两个分布的中点。][Suppose a coin has heads probability $1/4$ or $3/4$ and must be kept once selected. A fair coin passes every linear bound on one flip. It lies at the midpoint of the two laws.]

#bi[让同一枚硬币独立掷两次，改罚“两次相同”。两种候选都给 $10/16$，公平硬币却只给 $1/2$。][Flip the same coin twice independently and charge for equality. Both candidates give $10/16$. The fair coin gives only $1/2$.]
$ (1/4)^2+(3/4)^2=10/16>1/2. $
#bi[混合发生在哪一层，改变了哪些经验能共存。非凸的候选集合只靠线性下界至多恢复它的闭凸包。把重复实验组成一条更长的记录，可能把反例从凸包里赶出去。][The level at which mixing occurs changes which experiences fit together. Linear bounds recover only the closed convex hull of a nonconvex family. A longer record can move a counterexample outside that hull.]
#fine[#bi[独立重复是一条有内容的前提。#book4 第 3 节把这个例子推到任意非空闭集，再检验重复本身。][Independent repetition is a substantive assumption. Section 3 of #book4 treats any nonempty closed family and then puts repetition itself to the test.]]

#sec(6,two,"把两张表放回实验里","What the four cells mean")
#bi[两座测站各接到一个开关值 $u,v in {0,1}$，各报一个正负号 $A,B$。每站只看自己的题目，选好以后两站不能通信。若][Two distant stations receive switches $u,v in {0,1}$ and return signs $A,B$. Each sees only its own setting. No messages between them after settings are chosen. Win when]
$ A B=(-1)^(u v). $
#bi[把每格失败概率记作 $ell_(u v)$，相关数为 $C_(u v)=(-1)^(u v)(1-2ell_(u v))$。四题等概率时，这是 CHSH 游戏。#cited(2)][Let $ell_(u v)$ be the conditional loss probability. The correlator is $C_(u v)=(-1)^(u v)(1-2ell_(u v))$. With uniform inputs this is the CHSH game.#cited(2)]
$ S=C_(00)+C_(01)+C_(10)-C_(11)=4-2 sum ell_(u v). $
#bi[此处只保留乘积的统计。需要两边各自看起来完全随机时，同时用一枚共享公平硬币翻转两个输出即可。若另外给定单站偏置，下面的相关数判据就不一定够。][We retain only product statistics. A shared fair sign multiplying both outputs makes the individual signs unbiased. If specific local biases are also required, the correlator tests below need no longer suffice.]
#fine[#bi[甲表各输 $1/5$。乙表对角两格从不输，另两格各输 $2/5$。二者都是 $S=2.4$。][Table A loses $1/5$ everywhere. B never loses on the diagonal and loses $2/5$ in the other cells. Both have $S=2.4$.]]

#sec(7,two,"如果四个答案事先就能填好","If four answers can be filled in advance")
#bi[先要求一个局域解释。共享变量 $lambda$ 与抽题无关。给定它，两站可各自按本地题目作答。把私有随机数也预抽进 $lambda$，就得到 $A_0,A_1,B_0,B_1$ 四个固定符号。][First require a local explanation. A shared variable $lambda$ is independent of the settings. Given it each side answers its local question. Draw private random seeds in advance too, leaving four fixed signs $A_0,A_1,B_0,B_1$.]
$ (A_0 B_0)(A_0 B_1)(A_1 B_0)(A_1 B_1)=1. $
#bi[目标符号全乘是 $-1$，故一定输奇数格。反过来，指定输任意一格或三格后，所需乘积全乘是正的。先定 $A_0=1$，沿前三格依次解 $B_0,B_1,A_1$，最后一格自动对。][The targets multiply to $-1$, so an odd number of cells must lose. Conversely specify any one or three losses. The required products multiply to $+1$. Set $A_0=1$ and solve the first three cells for $B_0,B_1,A_1$. The last follows.]

#result[#bi[因此局域平均至少输 $1/4$。要修正任一封面表，记录律的总变差至少 $0.05$。给每格失败率加 $0.05$，按新失败率混合四个只输一格的策略，恰好用足。][The local mean loss is at least $1/4$. Repairing either cover law costs at least $0.05$ in total variation. Add $0.05$ to each loss and mix the four one-loss plans with the resulting probabilities. This attains the bound.]]

#sec(8,two,"同一道实验，换一个共同条件","A different common structure")
#bi[现在让两站共享同一量子态，按本地题目测两个二元观测量。把态纯化为 $psi$。将 $A_u ⊗ I$ 和 $I ⊗ B_v$ 分别作用到它上面，取实内积，就有][Instead share a quantum state and measure local binary observables. Purify to $psi$. Apply $A_u ⊗ I$ and $I ⊗ B_v$ separately to it. With real inner products we obtain]
$ C_(u v)=a_u dot b_v, quad norm(a_u)=norm(b_v)=1. $
#bi[若观测量是压缩算符，向量长度至多为 1，可在各自独立的新方向补足。这个必要条件在这里只给四个相关数时也充分。#cited(3)][For contractions the vectors have norm at most one. Complete them to unit length with distinct extra directions. For the four correlators alone this necessary condition is also sufficient.#cited(3)]

#bi[只须在三维中保留两个 $b$ 方向。每个 $a$ 保留在它们张成空间的投影，剩余长度补在同一垂直方向，因为从不问两个 $a$ 的内积。共享自旋单态，左测 $-a_u$、右测 $b_v$ 就能实现。][Keep the two $b$ directions in three dimensions. Preserve the projection of each $a$ onto their span and put the remaining length on a common perpendicular. No inner product of the two $a$ vectors is asked for. A spin singlet measured along $-a_u$ and $b_v$ realises the table.]
#fine[#bi[单态沿方向 $a,b$ 的乘积期望是 $-a dot b$。这一步让几何解变成实验装置。][The singlet product mean on $a,b$ is $-a dot b$. This turns the geometry into an apparatus.]]

#sec(9,two,"两行得共用同一把量角器","The two rows must share an angle")
#bi[右站两个方向的内积记作 $r$。固定左站的一行，令 $x=C_(u 0),y=C_(u 1)$。把两根 $b$ 向量拆成沿 $a_u$ 的分量和垂直分量。剩下那两个分量的夹角可任选，故恰有][Write $r$ for the inner product between the two right directions. Fix one row $x=C_(u 0),y=C_(u 1)$. Split the two $b$ vectors along $a_u$ and perpendicular to it. The angle of the perpendicular components is free. Exactly the following interval is possible.]
$ |r-x y|<=sqrt((1-x^2)(1-y^2)). $
#pic("overlap",bi("甲的两个区间有交集。乙的两行各把内积钉死在一个不同的点。","The intervals intersect for A. In B each row fixes the inner product at a different point."))
#bi[两行各自能画出来。只要区间相交，就能把右边两根向量对齐。即使 $r=±1$，这个拼法也成立。][Both rows work separately. A common $r$ allows the two right vectors to be aligned, including the collinear cases.]

#sec(10,two,"乙表的矛盾只用两行算术","Two lines disqualify B")
#bi[乙表第一行相关数是 $1,0.2$。第一项为 1 迫使 $a_0=b_0$，因此 $r=0.2$。第二行是 $0.2,-1$。末项迫使 $a_1=-b_1$，因此 $r=-0.2$。][B has first row $1,0.2$. The 1 forces $a_0=b_0$, so $r=0.2$. Its second row is $0.2,-1$. The last entry forces $a_1=-b_1$, so $r=-0.2$.]
#result[#bi[同一对右站方向不能既成锐角又成钝角。失败的是“同一量子制备配同一对读法”这组假设。][The same two directions cannot make both an acute and an obtuse angle. The shared state and shared readouts fail as a joint explanation.]]

#bi[甲表可取 $b_0,b_1$ 为前两个坐标轴。令 $a_0=(0.6,0.6,sqrt(0.28))$，$a_1=(0.6,-0.6,sqrt(0.28))$，两者长度都是 1。][For A take $b_0,b_1$ to be the first two coordinate axes. Set $a_0=(0.6,0.6,sqrt(0.28))$ and $a_1=(0.6,-0.6,sqrt(0.28))$. Both have unit length.]

#bi[乙表仍是一张合法的无信号概率表。每格先按规定概率抽出乘积，再随机生成一对具有这个乘积的符号。单站边缘完全公平。这样的全局抽样没有给出分站实现。][B still defines a no-signalling law. In each cell draw the product and choose uniformly between sign pairs with that product. The individual signs are fair. This global sampler supplies no implementation by separated quantum stations.]

#sec(11,two,"丢掉一列标签，矛盾就消失","Discard one label and the conflict vanishes")
#bi[把左站结果写成两个符号 $U=A,V=(-1)^u A$。乘积恰好是 $(-1)^u$。右站接到 $v=0$ 时猜第一位，接到 $v=1$ 时猜第二位。这就是上一篇的两道题。][Write $U=A,V=(-1)^u A$. The product is $(-1)^u$. On setting $v=0$ the right station guesses the first sign and on $v=1$ the second. These are the questions of Part II.]

#bi[用共享翻号使输入符号均匀。量子情形下，忘掉左站结果后，右站状态与 $u$ 无关，故乘积隐藏。两个实际读法的偏置是][Use a shared sign flip for uniform input signs. In the quantum case, forgetting the left outcome leaves the right state independent of $u$, hiding parity. The observed biases are]
$ x=1-ell_(00)-ell_(10), quad y=1-ell_(01)-ell_(11). $
#bi[两表都给 $(0.6,0.6)$，都在 $x^2+y^2<=1$ 内。由此还能推出总胜率至多 $1/2+sqrt(2)/4$。可一旦对 $u$ 作了平均，就再也看不出第二行和第一行是否要求不同的角度。][Both give $(0.6,0.6)$, inside $x^2+y^2<=1$. The disk implies the overall win bound $1/2+sqrt(2)/4$. Averaging over $u$ has erased the disagreement between the two rows about the angle.]
#fine[#bi[偏置为负可以反转该读法。乘积隐藏时的圆盘证明见 #book2 第 3 至 8 节。][A negative bias can be reversed. The parity-hidden disk is derived in #book2, §§3–8.]]

#sec(12,input,"若连问题也是世界生成的呢？","What if the world also chooses the questions?")
#bi[前面把开关当作离实验装置独立的新选择。一个内部观察者可以追问，出题的随机数发生器也在宇宙里。若它和实验装置有共同的过去，结论会怎么变？][So far the settings were fresh choices independent of the devices. An observer inside the universe might object that the randomisers live in it too. What if source and devices have a common past?]

#bi[从第 7 节的局域表出发，让隐藏变量 $lambda$ 同时影响两端的抽题。给定 $lambda$，仍要求两台出题器相互独立，每台两项的概率都至少为 $t$。外面看四题仍各占四分之一。#cited(4)][Return to §7 and allow $lambda$ to influence the settings at both ends. Conditional on $lambda$ the two setting generators remain independent, with both choices at each site at least $t$ likely. The observed four cells remain uniform.#cited(4)]
$ Pr(u,v|lambda)=Pr(u|lambda)Pr(v|lambda), \
 0<=t<=1/2. $
#bi[每张局域表都得输至少一格，所以总体失败率至少 $t^2$。看到八成胜率，只知道 $t<=sqrt(0.2)$。这是对出题不确定程度的限制。][Each local table loses at least one cell, so total loss is at least $t^2$. An 80% score tells us only $t<=sqrt(0.2)$. This constrains unpredictability in the questions.]
#fine[#bi[模型改变了。以下数字与量子模型对角度的要求回答不同的问题。][The model has changed. The numbers below address a different question from quantum angle compatibility.]]

#sec(13,input,"一个假设漏写，整个实验都能被模拟","Omit one assumption and every table fits")
#bi[若只要求给定 $lambda$ 后每个开关都严格公平，取消两开关的条件独立，会怎样？][Suppose each switch is exactly fair given $lambda$, yet the two need not be conditionally independent.]

#bi[让 $lambda$ 先知道 $u$ 与 $v$ 是否相同。如果相同，等概率出 00、11。如果不同，等概率出 01、10。两类各半，单看任何一个开关仍是十足公平。][Let $lambda$ reveal whether the settings agree. For agreement choose 00 or 11 fairly. For disagreement choose 01 or 10 fairly. Give both classes equal weights. Either switch alone remains completely fair.]

#bi[每类只用到两格，而且两格不共用任何一个本地问题。预先按各格要求抽好两对输出，分别填进本地答案表。题目真正抽到哪格都行。][Each class needs only two cells, with no shared local question between them. Predraw an output pair for each cell from its desired law and fill the local response tables. Either selected cell will work.]

#result[#bi[连一张任意指定的两站输出表都能这样模拟。两台机器各自的不确定性已经最大，合起来却泄露了一整位。][This simulates any prescribed two-station output table. Each switch has maximal individual uncertainty while the pair reveals a whole bit.]]
#fine[#bi[预抽的答案也放进 $lambda$，只需让选哪一格的那枚硬币独立于它们。][Include the predrawn answers in $lambda$ and keep the within-class coin independent of them.]]

#sec(14,input,"把所有偏心硬币缩成四种","Reducing biased coins to four cases")
#bi[恢复条件独立。先设 $0<t<1/2$。每台硬币都是概率 $t$ 与 $1-t$ 两种端点的混合。给定 $lambda$，两端各自选一个端点，选法也收入隐藏变量。][Restore conditional independence and take $0<t<1/2$. Each coin is a mixture of the endpoints $t$ and $1-t$. Choose these endpoints independently given $lambda$ and include the choices in the hidden variable.]

#bi[此时只须记最不容易出的那格 $z$。用 $i$ 表示题目，$d(i,z)$ 数它和 $z$ 不同的开关个数。写 $r=(1-t)/t$，则][Index the resulting cases by the least likely cell $z$. Write $d(i,z)$ for the number of differing switches between question $i$ and $z$. With $r=(1-t)/t$, we have]
$ D_z(i)=t^2 r^(d(i,z)). $
#bi[从 $z$ 到题目的四阶矩阵是 $mat(t,1-t;1-t,t)$ 与自身的张量积，可逆且每行每列和均为 1。既然题目均匀，$z$ 也只能均匀。][The four-by-four channel from $z$ to questions is the tensor square of $mat(t,1-t;1-t,t)$. It is invertible, with row and column sums one. Uniform settings force uniform $z$.]
#fine[#bi[同一 $z$ 内可混合多张局域表。设它们在格 $i$ 上的平均失败指示为 $a_(z i)$，则 $ell_i=sum_z D_z(i)a_(z i)$。][Within a given $z$ mix local response plans. If $a_(z i)$ is their mean loss indicator at cell $i$, then $ell_i=sum_z D_z(i)a_(z i)$.]]

#sec(15,input,"用四格的失败分别计分","Price the four failures separately")
#bi[拿四个非负权 $w_i$。给定 $z$，最便宜的局域表会挑一格输，挑加权以后最不痛的一格。于是][Take nonnegative weights $w_i$. At fixed $z$ the cheapest local plan loses just the least costly cell. Hence]
$ sum_i w_i ell_i >= t^2 sum_z min_i w_i r^(d(i,z)). $
#bi[每个权重方向都能取等。带负号的权重怎么办？如果负号有奇数个，恰好只输负号那几格就是合法策略，界限不会比 $0<=ell_i<=1$ 更强。][Each weighted bound is attainable. What about signed weights? For an odd number of negatives, losing exactly those cells is a valid plan. It gives no stronger bound than $0<=ell_i<=1$.]

#bi[若负号有偶数个，就把那些格改记为 $1-ell_i$，权重改取绝对值。翻偶数格只是在所有奇数失败模式之间重排。][For an even number of negatives replace those losses by $1-ell_i$ and take absolute weights. Flipping an even number permutes the odd loss patterns.]

#result[#bi[所有方向都查过就够，因为允许的表是有限个选择的凸包。剩下的问题是，非负权有无穷多组，真得全查吗？][All directions suffice because the feasible set is a finite convex hull. Do we really have to check infinitely many nonnegative weights?]]

#sec(16,input,"无限种计分，只留下六种","Six weight patterns suffice")
#bi[令 $w'_z=min_i w_i r^(d(i,z))$。它不大于原权。相邻格权重彼此最多相差 $r$ 倍，这是距离三角不等式。再做一次这样的替换不会再变。][Put $w'_z=min_i w_i r^(d(i,z))$. The new weights never increase. Adjacent weight ratios are bounded by $r$ by the triangle inequality. Repeating the operation changes nothing.]

#bi[因此只查相邻比值在 $[1/r,r]$ 内且总和为 1 的权就够。此时第 15 节右侧为 $t^2$。若权非零，每格都严格正。][It suffices to check weights summing to 1 with adjacent ratios in $[1/r,r]$. The right side of §15 becomes $t^2$. A nonzero weight vector of this type is positive everywhere.]

#bi[画出取等的边。在顶点，这些边必连通四格。否则可把一块整体调大、另一块调小，保总和，反过来也行。沿四边形三条连续边走，$log_r w$ 每步变 $±1$，第四边也须变 $±1$ 才不超限。][Draw edges at tight ratios. At a vertex these must connect all cells. Otherwise scale two components in opposite directions while preserving the sum. Along three successive tight edges, $log_r w$ takes steps of $±1$. The last change is odd and bounded by 1, hence also $±1$.]
#fine[#bi[绕一圈两次上升两次下降，共 $binom(4,2)=6$ 种。][Two rises and two falls around the square give $binom(4,2)=6$ patterns.]]

#sec(17,input,"写得下来的全部判据","The complete list of inequalities")
#bi[令 $q=1-t$。按 00、01、10、11 排列。四种角上的权由下面第一行把最大权移到任一角得到。另外两种是棋盘格。][Let $q=1-t$. Use cell order 00, 01, 10, 11. The first row gives four corner weights by moving the largest entry to any corner. Two checkerboards complete the list.]
$ (q^2,q t,q t,t^2), \
 (q,t,t,q)/2, quad (t,q,q,t)/2. $
#bi[取任意偶数格，将其失败率改为 $1-ell_i$，其余不动，记作 $ell'_i$。八种翻法各查六种权。][Complement the losses in any even subset of cells, leaving the rest alone. Write the result as $ell'_i$. Check six weights for each of eight flips.]
#result[$ sum_i w_i ell'_i >= t^2. $
#bi[连同各格在 0 与 1 之间，这 48 个检验是充要的。][Together with the unit interval for each cell, the 48 tests are necessary and sufficient.]]

#bi[在 $t=0$ 时任何表都行。$t=1/2$ 时权全等，直接回到奇数失败模式的凸包。此时第 15 节的非负权只需用最小权乘总失败率。][At zero any table works. At $t=1/2$ all weights coincide and the odd-pattern hull returns. In §15 the smallest weight times total loss suffices in this case.]
#fine[#bi[这里没有说 48 条在每个端点都互不冗余。若原表各格都不超过一半，甚至只需查不翻的六条。][No irredundancy is claimed at the endpoints. When all losses are at most half, the six unflipped tests suffice.]]

#sec(18,input,"同样赢八成，出题能有多自由？","Same score, different freedom of settings")
#bi[甲表每格都输 $1/5$。让每个 $z$ 只输它自己，恰在 $t=sqrt(1/5)$ 实现。乙表用第一个棋盘格得到 $0.4t>=t^2$，所以 $t<=0.4$。][A loses $1/5$ in each cell. Each $z$ can lose just itself at $t=sqrt(1/5)$. For B the first checkerboard gives $0.4t>=t^2$, hence $t<=0.4$.]
#pic("floor",bi("每条曲线取所有归一化判据的最小余量。曲线低于零表示排除。","Smallest slack among the normalised tests. A negative value rules the model out."))
#bi[乙表在 $t=0.4$ 也能取到。若 $z$ 是非对角格，只输自己。若是对角格，抛公平硬币只输一个非对角格。每个非对角格就输 $t^2+t(1-t)=0.4$。][For B at $t=0.4$, lose just $z$ when it is off diagonal. For a diagonal $z$ lose one fair random off-diagonal cell. Each off-diagonal loss becomes $t^2+t(1-t)=0.4$.]

#sec(19,input,"究竟排除了哪一个世界？","Which world was ruled out?")
#tab((1.9fr,.66fr,.66fr),bi("共同条件","Shared assumptions"),bi("甲","A"),bi("乙","B"),
bi("独立抽题的局域表","Local, free settings"),bi("否","No"),bi("否","No"),
bi("独立抽题的量子表","Quantum, free settings"),bi("是","Yes"),bi("否","No"),
bi("无信号表","No signalling"),bi("是","Yes"),bi("是","Yes"),
bi("局域，条件独立，t = 0.42","Local, conditional product, t = 0.42"),bi("是","Yes"),bi("否","No"),
bi("局域，条件独立，t = 0.40","Local, conditional product, t = 0.40"),bi("是","Yes"),bi("是","Yes"))
#bi[同一句“乙表不自洽”，缺了最重要的宾语。让两站真正共用一对量子方向，它做不到。让它们和出题器有特定形式的共同过去，局域表也能做到。][The claim that B is inconsistent leaves out a crucial qualifier. It cannot use a common quantum geometry with free settings. A particular shared past with the settings can make even a local explanation possible.]

#bi[后两行是允许怎样依赖的反事实问题。它们没有测出实际发生器的偏差，也没有给自由意志标价。][The last two rows ask what dependence would suffice. They do not measure a real generator’s bias or place a price on free will.]
#fine[#bi[第 14 至 18 节只投影到乘积失败率。一般的带抽题依赖的联合分布问题，见 #cited(4)。][Sections 14–18 keep only product losses. For general setting-dependent distributions see #cited(4).]]

#sec(20,real,"真正的实验只寄来一堆整数","A real experiment sends integers")
#bi[代尔夫特两次电子自旋实验的论文图里，按题目列出了两端读数相同与相反的次数。下表每格是按游戏目标换算后的胜场数除以试次。#cited(5)#cited(6)][Published figures from two Delft electron-spin experiments list same and opposite outcomes by setting. Here are wins over trials after applying the game targets.#cited(5)#cited(6)]
#tab((1.21fr,1fr,1fr,1fr,1fr),bi("组别","Group"),[00],[01],[10],[11],
[2015 $-$],[46/53],[63/79],[46/62],[41/51],
[2016 $-$],[42/52],[48/54],[42/59],[47/63],
[2016 $+$],[14/17],[12/15],[17/19],[15/21])
#bi[负号组要求 11 的结果相反，其余相同。正号组要求 10 相反。正号组在 $u=1$ 时将左站符号翻转，就能用统一目标。负号组的符号约定已按论文计数图处理。][The minus groups require opposite outcomes at 11 and equal outcomes elsewhere. The plus group requires opposite at 10. Reversing the left sign on $u=1$ in that group gives the common target. We use the outcome conventions of the figures.]

#bi[直接加总，第一次 245 场赢 196 场。第二次负号组赢 179 场，正号组赢 58 场，共 300 场赢 237 场。][By direct addition the first test won 196 of 245. The second won 179 in the minus group and 58 in the plus group, totalling 237 of 300.]
#fine[#bi[使用论文图中的 12 组汇总数，保留在 #link(files+"readings.csv")[`readings.csv`]。没有逐事件顺序，无法审计时序、选择窗口或随机数发生器。][The 12 published aggregate cells are in #link(files+"readings.csv")[`readings.csv`]. Without event order we cannot audit timing, selection windows or randomisers.]]

#sec(21,real,"先把频率暂当精确概率","First treat the frequencies as exact laws")
#bi[故意先做一个理想化。对每组，把每格的失败频率直接当作概率，再让四个设置等概率出现。第 9 节给出的允许内积区间如下。][Start with a deliberate idealisation. In each group use each observed conditional loss frequency as an exact probability and standardise the setting distribution to uniform. Section 9 gives these allowed inner products.]
#tab((1fr,1.4fr,1.4fr),bi("组别","Group"),[$u=0$],[$u=1$],
[2015 $-$],[$[-0.1065,0.9821]$],[$[-0.9890,0.4008]$],
[2016 $-$],[$[-0.0168,0.9741]$],[$[-0.9970,0.5800]$],
[2016 $+$],[$[-0.2217,0.9982]$],[$[-0.8929,0.2162]$])
#bi[三组都允许 $r=0$。令右站方向取前两个坐标轴，每行相关数为 $x,y$，左站就用下式与单态配合。][All three permit $r=0$. Set the right directions to the first two axes. For row correlations $x,y$, use the singlet with left direction]
$ (-x,-y,sqrt(1-x^2-y^2)). $
#bi[例如第一组第一行给 $(-0.73585,-0.59494,0.32338)$。这只是给每组找一个可行实现。它没有重建实验室真正的轴、读出误差或共享态。][For example, the first row gives $(-0.73585,-0.59494,0.32338)$. This is one possible fit per group. It does not reconstruct the physical directions, readout errors or state in the lab.]
#fine[#data("losses") #h(1fr) #data("singlet")]

#sec(22,real,"若换一种共同过去呢？","An alternative shared past")
#bi[仍在频率当概率的理想化里，问一个不同的问题。若允许局域表和出题器相关，但给定隐藏变量后出题器独立，保持这四格失败率的最大概率下限 $t$ 是多少？][Stay with the idealisation and ask a different question. For a local plan correlated with conditionally independent setting devices, what is the greatest setting floor $t$ compatible with these four loss probabilities?]
#tab((1.18fr,1.19fr,1fr,1.05fr),bi("组别","Group"),bi("仅看均分","Mean only"),bi("四格全用","All cells"),bi("最紧角","Tight corner"),
[2015 $-$],[0.444058],[0.439087],[00],
[2016 $-$],[0.459762],[0.449877],[01],
[2016 $+$],[0.438021],[0.429410],[10])
#bi[以第一组为例，把 $ell=(7/53,16/79,8/31,10/51)$ 代入第 17 节，先碰到零的是 $w=((1-t)^2,t(1-t),t(1-t),t^2)$ 的余量。][For the first group insert $ell=(7/53,16/79,8/31,10/51)$ into §17. The first slack to hit zero uses $w=((1-t)^2,t(1-t),t(1-t),t^2)$.]

#bi[每个组除了有不等式上界，还有一份逐个 $z$ 选择输哪格的构造，写在 #data("sources")。这列 $t$ 没有置信水平。][Each inequality bound comes with a construction choosing which cell to lose for each $z$, in #data("sources"). These $t$ values carry no confidence level.]
#fine[#bi[四格频率重加权后，第一组 $S=2.4225$。实际总胜率 0.8 代入 $8P-4$ 给 2.4。题目次数不等造成差别。][Standardising cells gives $S=2.4225$ for the first group. The raw win fraction gives $8P-4=2.4$ because setting counts differ.]]

#sec(23,real,"回到只有一次记录的实验室","Back to a single finite record")
#bi[现在放下频率等于概率的假设。预先定好 $n$。即使装置记得全部过去，只要每次给定过去和隐藏变量后，仍是第 12 节的条件独立抽题和局域作答，赢的条件概率至多 $1-t^2$。][Drop the assumption that frequencies are probabilities. Fix $n$ in advance. Even with memory, if each trial conditional on the past and hidden variable obeys the setting bounds, conditional independence and locality in §12, its win probability is at most $1-t^2$.]
$ Pr(K>=k)<= sum_(j=k)^n binom(n,j)(1-t^2)^j (t^2)^(n-j). $
#bi[证明只需倒推。已赢 $s$ 场时，若赢下眼前这局，余下要赢的场数少一。两种后果中，成功那支达到目标的概率不会更小。每步把成功概率换成允许的最大值，就得到上式。][Work backwards. From $s$ wins, winning the next round reduces the remaining target by one. That continuation has at least as high a chance of reaching the target. Replace each conditional success probability by its maximum to obtain the bound.]
#result[#bi[这里不用各场独立，也不用每格实际出现一样多。若按当前成绩随意改截止时刻，就不能直接用这条固定轮数的式子。][Trials need not be independent or cells equally frequent. Choosing the stopping time after seeing scores can invalidate this fixed-horizon tail.]]

#sec(24,real,"同一份计数，换一条前提会怎样？","One change of assumption")
#pic("tails",bi("每条线保持试次数和胜场不变。往右走，要求给定过去以后每个选择更难预测。水平虚线为 5%。","Each curve holds trial and win counts fixed. Moving right demands less predictability conditional on the past. The dashed line marks 5%."))
#tab((1.04fr,1.06fr,1fr,1fr),bi("试验","Run"),bi("赢 / 总","Wins"),[$t=0.5$],bi("95% 上限","95% limit"),
[2015],[196/245],[0.03908],[0.49670],
[2016],[237/300],[0.06057],[0.50000],
bi("合并","Pooled"),[433/545],[0.00841],[0.48585])
#bi[第三列是理想条件下的右尾上界。末列把 5% 检验反过来，取尚不排除的最大 $t$。它与第 22 节那列回答的是不同的问题。][Column three gives the ideal upper tail. The last inverts the 5% test for the greatest $t$ not rejected. It answers a different question from §22.]

#sec(25,real,"0.039 说的是哪种概率？","What a tail probability does not say")
#bi[第一次实验若能满足理想局域假设，达到或超过 196 场胜利的概率至多约 3.91%。这句话的条件和结论不能掉头。只凭这几个整数，算不出哪条物理规律为真的后验概率。][Under the ideal local assumptions, the chance of at least 196 wins in the first test is at most about 3.91%. Swapping the condition and conclusion is unjustified. Those integers do not give a posterior probability for a physical law.]

#bi[两次实验分开看，第二次在 5% 水平未排除 $t=1/2$。合并列把两次当一场固定试次实验，是用来比较的算例。作者也讨论了独立检验后按费舍尔法合并的读法，给约 0.017，与当成一场的约 0.008 有别。#cited(6)][The second run alone does not reject $t=1/2$ at 5%. The pooled row illustrates treating both as one fixed test. The authors also discuss combining independent tests by Fisher’s method, giving about 0.017, versus about 0.008 for a single pooled test.#cited(6)]

#result[#bi[以上只是一项对公开汇总数的复算。没有重做原实验的完整统计分析。接下来的所有样本量都回到合成的乙表。][This is a calculation from published counts, without redoing the full experimental analysis. All sample budgets that follow refer to synthetic B.]]
#fine[#data("trials") #h(1fr) #src("worlds")]

#sec(26,score,"回到乙表。下一轮该测哪里？","Back to B. Where should we look?")
#bi[从这里起另订规则。裁判可以根据公开历史，私下随机选任一格，给两边各自的开关。允许两开关彼此相关。给定历史，本轮选择独立于装置。只记录所选格和胜负。][Change the protocol. Based on the public past a referee privately randomises over cells and sends each station its setting. The settings may be correlated with each other. Given the past the choice is independent of the devices. Only cell and win or loss are recorded.]

#bi[零假设为每轮条件于过去仍有一张合法量子相关表。状态和两端测法都可以随过去改变，但在得知本轮选择前就须有四格共同解释。备择是假想的乙表，每轮条件概率固定。][Under the null each round given the past has a quantum correlator table. States and measurements may change with history. One table must still explain all four cells before learning the current choice. The alternative always uses the conditional law B.]

#result[#bi[量子装置被误报为乙表叫误报。乙表没被认出叫漏报。下文会分别计算单轮概率差、等到有证据要多久、两种错误都限 5% 要多少轮。][A false alarm rejects a quantum device. A miss fails to recognise B. We will distinguish one-round separation, time until evidence and the budget for both errors at most 5%.]]
#fine[#bi[这里另加了多轮试验条件。不能将第 12 节出题器依赖的上界直接搬过来。][These sequential conditions are additional. The source-dependent bounds of §12 do not transfer automatically.]]

#sec(27,score,"把四格压成两个数，这回不丢关键条件","A useful two-number projection")
#bi[先在对角两格中等概率抽题，或在另两格中等概率抽题。各组用胜率减败率。乙表给 $(D,E_0)=(1,1/5)$。本节以下用 $E_0$ 表示坐标。][Choose uniformly within either the diagonal pair or the off-diagonal pair. Use win minus loss as the bias of each group. B has $(D,E_0)=(1,1/5)$. We use $E_0$ for a coordinate.]
$ D=(C_(00)-C_(11))/2, quad E_0=(C_(01)+C_(10))/2. $
#bi[任取实数 $a,b$，第 8 节给出][For real $a,b$, §8 gives]
$ a D+b E_0 <= (norm(a b_0+b b_1)+norm(b b_0-a b_1))/2 \
 <= sqrt(a^2+b^2). $
#bi[第二步用平方平均，两项的交叉部分恰好相消。反过来，单位盘内任一点都能取两行 $(D,E_0)$ 与 $(E_0,-D)$，令右站两方向正交。][Take the quadratic mean. The cross terms cancel. Conversely any point in the disk works with rows $(D,E_0)$ and $(E_0,-D)$ and orthogonal right directions.]
#result[$ D^2+E_0^2<=1. $
#bi[这是两个组平均偏置的完整量子区域。还要复原每一格时，须回到第 9 节。][This is the full quantum region of the two group means. For the original four cells use §9.]]

#sec(28,score,"最少改动多少，乙才可能？","How little could we change to repair B?")
#bi[若每格失败概率最多改动 $epsilon$，两个组偏置各自最多变 $2epsilon$。要够到圆盘，最小值满足][If each loss probability can move by at most $epsilon$, each group bias moves by at most $2epsilon$. First contact with the disk requires]
$ (1-2epsilon)^2+(1/5-2epsilon)^2=1, \
 epsilon=(6-sqrt(34))/20 approx 0.0084524. $
#pic("distances",bi("只画出单位盘右侧的一小片。沿两坐标等量回退最先碰到蓝点。绿点服务于另一个目标。","A small part of the disk. Equal changes in both coordinates first reach the blue point. The green point serves a different purpose."))
#bi[第 27 节的两行构造在四格上同时达到这个改动量。虽只差不到一个百分点，精确的乙表仍在盘外。][The two-row construction of §27 attains that change in every cell. B misses by less than a percentage point, yet it is outside.]

#sec(29,score,"把最近点变成一次实验","Turn the closest point into a test")
#bi[令 $D_★=1-2epsilon$，$E_★=1/5-2epsilon$。按切线法向量的分量出题，对角组概率为][Let $D_★=1-2epsilon$ and $E_★=1/5-2epsilon$. Sample in proportion to the components of the tangent normal. Use diagonal probability]
$ w=D_★/(D_★+E_★)=1/2+2/sqrt(34) approx 0.8430. $
#bi[赢家记一分。量子最高期望分与乙表期望分相差恰好 $epsilon$，因为支撑点把每格胜率都降低了 $epsilon$。不可能更大。无论如何抽题，这张修好后的表在每格都只与乙差这么多。][Give one point per win. Maximum quantum success trails B by exactly $epsilon$, since the supporting table lowers every cell’s win rate by that amount. No design can do better. For any choice of settings this repaired law differs from B by only that much in each cell.]

#bi[甚至允许对“所选格、胜负”任意打 0 到 1 分，单轮优势也不可能更大。等先验做二选一，赢就报乙，平均错误率为 $(1-epsilon)/2$，达到最小。][Even a score anywhere in $[0,1]$ on the cell and result cannot enlarge the gap. With equal prior weights, declare B on a win for optimal worst average error $(1-epsilon)/2$.]
#fine[#bi[用这一分制做 10000 轮，至少赢 9331 次才报乙，误报小于 4.62%，检出率大于 95.53%。见 #data("tests")。][Use 10,000 rounds and declare B at 9,331 wins. False alarms are below 4.62% and power above 95.53%. See #data("tests").]]

#sec(30,score,"对角格的一次失败，胜过多少次成功？","One diagonal loss changes everything")
#bi[乙表对角组从不输。若我只数总分，就把这一条否决证据抹掉了。换一本账，起始余额为 1，组内等概率抽题。每轮按下表乘。][B never loses a diagonal trial. A total score discards that decisive event. Instead start with capital 1 and sample uniformly within each group. Multiply after each observation as follows.]
#pic("betting",bi("每轮先按第二列抽一组。末两列是依胜负选择的乘数，不是胜率。","Choose a group using the second column. The last two columns are multipliers, not win probabilities."))
#bi[为什么是这些分数？挑单位圆上的点 $(144/145,17/145)$ 作量子参照。每格的乘数都是乙表结果概率除以参照结果概率。][Why these fractions? Pick the quantum point $(144/145,17/145)$ on the circle. Each multiplier divides the outcome probability under B by its reference probability.]
#fine[#bi[例如另两格，参照胜率 $81/145$，乙表胜率 $3/5$，相除就是 $29/27$。][Off the diagonal the reference wins with probability $81/145$ and B with $3/5$. Their ratio is $29/27$.]]

#sec(31,score,"每天偷看成绩也不破坏的保证","A guarantee that survives repeated looks")
#bi[乘数的条件期望是 $D,E_0$ 的仿射函数，两个系数之比为][Conditional expected multiplier is affine in $D,E_0$. The ratio of its two coefficients is]
$ frac(17 dot (290/289),12 dot (29/27-29/32))=144/17. $
#bi[所以在整个量子盘上，最大值就在上页的参照点。按概率比定义，在该点期望为 1。任一量子表的余额因而都是非负超鞅。][On the entire quantum disk the maximum occurs at the reference point. The probability ratios give expectation 1 there. Capital is therefore a nonnegative supermartingale under every allowed quantum process.]

#bi[余额第一次达到 20 就冻结。任意有限时刻，冻结后的平均余额至多 1，已经冻结的轨迹至少有 20。因此截至该时刻误报的概率不超过 $1/20$。令时刻趋于无穷，保证仍在。#cited(7)][Freeze at the first capital of at least 20. At any finite time the frozen process has mean at most 1 and each stopped path holds at least 20. Thus false alarms by then have probability at most $1/20$. Let time tend to infinity.#cited(7)]
#result[#bi[即使不提前冻结，只在第 2000 轮检查一次，乙表下余额达标概率也超过 $0.95044$。这是整数求和，见 #to(35)。][Even checking only at round 2,000, B crosses the threshold at that time with probability above $0.95044$. See the integer sum in #to(35).]]

#sec(32,score,"一轮实验最多积累多少证据？","The most evidence per trial")
#bi[改问一件事。假如乙为真，要求最终一定报警，在任意量子表下误报概率都至多 $alpha$，平均最快几轮？这里不要求量子表为真时也停止。][Suppose B is true. Require eventual rejection with probability one under B and false alarm probability at most $alpha$ under any quantum law. How soon on average? Stopping under a quantum law is not required.]

#bi[选一张两行对称的量子参照表，$D=sqrt(1-E_0^2)$，$0<=E_0<=1/5$。在乙表下，两组各自的平均对数概率比是][Take a symmetric quantum reference with $D=sqrt(1-E_0^2)$ and $0<=E_0<=1/5$. Under B the two mean log likelihood ratios are]
$ J=ln(2/(1+D)), quad
 K=3/5 ln(frac(6/5,1+E_0))+2/5 ln(frac(4/5,1-E_0)). $
#pic("rates",bi("自然对数。上升与下降的曲线相交于 E 约 0.11756。","Natural logarithms. The increasing and decreasing curves meet near E = 0.11756."))
#fine[#bi[这是两个伯努利分布的相对熵。用它选择贝尔实验设置已有研究。#cited(8)][These are Bernoulli relative entropies. Related choices of Bell settings have been studied before.#cited(8)]]

#sec(33,score,"让每种题目都一样难","A reference equally hard in every cell")
#bi[取 $J=K=kappa$。这张参照表让每格的条件平均对数比相同，约 $0.00347293838$。无论怎样按历史选题，选择概率在似然比里约去，看到第 $n$ 步或报警即停的两种记录律之间的相对熵为][Take $J=K=kappa$. This reference gives the same conditional mean log ratio in each cell, about $0.00347293838$. Regardless of adaptation, setting probabilities cancel. The relative entropy of the transcripts stopped on rejection or at $n$ is]
$ kappa E_"B" min(tau,n). $
#bi[逐步将对数比相加，每轮只在还未停时取条件期望即可。把整条记录压成“到这时有没有报警”，对数和不等式保证相对熵不会增加。令 $n$ 趋于无穷，乙表一侧的报警概率趋于 1，参照一侧至多 $alpha$。][Add log ratios, taking conditional expectations only on rounds still played. Keeping just the event of rejection by then cannot increase relative entropy, by the log-sum inequality. Let $n$ grow. Rejection tends to probability 1 under B and at most $alpha$ under the reference.]
$ E_"B" tau>=ln(1/alpha)/kappa. $
#fine[#bi[若是固定 $n$，两种错误都至多 5%，同理 $n kappa>=0.9 ln 19$，先得到 $n>=764$。后面会收紧到 1281。][At a fixed horizon with both errors at most 5%, the same argument gives $n kappa>=0.9 ln 19$, hence $n>=764$. We will improve this to 1,281.]]

#sec(34,score,"换一个目标，最好的抽题比例就变了","The best setting mix changes with the goal")
#bi[用交点的参照表做概率比。调对角组比例 $w$，使条件期望的系数与 $(D,E_0)$ 平行，解得][Use probability ratios against the reference at the crossing. Choose diagonal weight $w$ to align the coefficients of expected gain with $(D,E_0)$. This gives]
$ frac(w,1-w)=frac((1+D)(1/5-E_0),D E_0), quad w approx 0.58463. $
#bi[第 31 节的证明仍适用。乙表下平均每步对数增长为 $kappa$。取门槛 $1/alpha$，任何截断时刻的对数余额至多是门槛对数加最大一步正跳幅 $b$。因此][The proof of §31 still applies. Under B mean log growth is $kappa$. At threshold $1/alpha$, the stopped log capital at any truncation is at most the log threshold plus the largest upward step $b$. Hence]
$ kappa E_"B" min(tau,n)<=ln(1/alpha)+b. $
#bi[令 $n$ 增大，期望有限也就保证乙表下必停。上下界相差至多一个常数。$alpha$ 趋零时，首项系数精确。][Let $n$ grow. Finite expectation implies eventual stopping under B. The bounds differ by at most a constant, giving the exact leading coefficient as $alpha$ decreases to zero.]
#fine[#bi[第 29 节的 84.3% 最大化单次分差。本节的 58.5% 最大化长期有保证的对数证据增长。][The 84.3% in §29 maximises a one-step gap. The 58.5% here maximises guaranteed long-run log evidence growth.]]

#sec(35,score,"不靠模拟，直接加出概率","An integer calculation, without simulation")
#bi[用第 30 节的分数，乙表下每步平均对数增长 $g=(17J+12K)/29$，其中 $J,K$ 在 $E_0=17/145$ 处计算。最大正跳幅为 $ln(29/27)$。取 $alpha=0.05$ 得][For the fractions of §30, mean log growth on B is $g=(17J+12K)/29$ evaluated at $E_0=17/145$. The largest positive jump is $ln(29/27)$. At $alpha=0.05$]
$ 862.59 < ln(20)/kappa <= inf E_"B" tau \
 <=(ln(20)+ln(29/27))/g < 883.18. $
#bi[再看只在 $n=2000$ 轮末读一次。若有 $m$ 题不在对角组，其中赢 $j$ 场，概率分子为下式，分母是 $145^n$。][Now check just once at $n=2000$. For $m$ off-diagonal questions and $j$ wins among them, the probability numerator below has denominator $145^n$.]
$ binom(n,m)85^(n-m) 12^m binom(m,j)3^j 2^(m-j). $
#bi[对每个 $m$，从余额至少 20 的最小 $j$ 起加。结果约为 $0.95044837$。提前达到门槛就停只会增加截至该轮的检出率。][For each $m$ sum from the smallest $j$ yielding capital at least 20. This gives about $0.95044837$. Freezing on first crossing can only increase power by this horizon.]
#fine[#bi[#src("bets") 还用有理数级数包围对数，见 #data("lograte")。][#src("bets") also encloses the logarithms by rational series. See #data("lograte").]]

#sec(36,fixed,"把裁判也放进实验","The referee is part of the experiment")
#bi[现在规定一条死线。第 $n$ 轮结束前，裁判必须决定是否排除量子模型。目标是把误报和漏报都压到 5% 以内。允许记住完整记录，下一格可随机挑，也可根据过去改主意。][Fix a deadline. By round $n$ the referee must decide whether to reject the quantum model. Require both false alarms and misses at most 5%. Allow full memory, private randomisation and adaptive choice of the next cell.]
#result[#bi[*在第 26 节的规则下，最少 1281 轮。* 下界对所有这类裁判成立。上界给的是一棵可执行的决策树。][*Under §26 the minimum is 1,281 rounds.* The lower bound holds for every such referee. A decision tree attains the upper bound.]]

#bi[这与上一节的平均八百多轮并不冲突。乙表偶尔会很久才露出破绽。把平均等待时间限制在九百轮，跟第九百轮就得给双方都可靠的答复，是两种不同的任务。][This is consistent with an expected wait below nine hundred. Some runs under B take much longer. A bound on the mean wait under B is different from a deadline requiring a reliable decision in both directions.]
#fine[#bi[以下是计算机辅助的有限证明。几何和递推在正文中推，最后的有理数比较由 #cpp 实施。不要求浮点优化器找到全局最优。][This is a finite computer-assisted proof. We derive the geometry and recursion below. #cpp checks rational inequalities. Global numerical optimisation is unnecessary.]]

#sec(37,fixed,"怎样给一切可能的裁判出难题？","A price for every possible referee")
#bi[记策略 $pi$ 在乙表下的漏报概率为 $a_pi$，在全部允许量子过程下的最坏误报为 $b_pi$。给误报标价 $t>=0$。此处 $t$ 与出题器的概率下限无关。][Let $a_pi$ be the miss probability under B and $b_pi$ the worst false alarm over all allowed quantum processes. Price a false alarm at $t>=0$, unrelated to the earlier setting floor.]
$ V_n(t)=inf_pi (a_pi+t b_pi), quad V_0(t)=min(1,t). $
#bi[$V_n$ 是一堆斜率非负的直线的下包络，故非减且凹。倘若存在两种错误都不超过 $1/20$ 的策略，就必须对每个价格都有][The lower envelope of lines with nonnegative slopes is nondecreasing and concave. A test meeting both targets would imply at every price]
$ V_n(t)<=(1+t)/20. $
#bi[要否决少做一轮，只须挑一个价格，把左边下界算到超过右边。关键是用一张量子表同时对付裁判可能选的四种题。][To disqualify one fewer trial, find just one price with a certified lower bound above the right side. The key is a single quantum table that challenges all four possible settings at once.]
#fine[#bi[给定公开历史，装置可按该历史换表。裁判的私有随机数不交给装置。][The device may change tables using the public history. It never sees the referee’s private random seed.]]

#sec(38,fixed,"剩一轮时，先手算一遍","Do the last round by hand")
#bi[选圆盘内对称的量子表，记对角、非对角两组胜率为 $u=(1+D)/2,v=(1+E_0)/2$。在乙表下，两组分别是 1 和 $3/5$。][Choose a symmetric quantum table with diagonal and off-diagonal win rates $u=(1+D)/2,v=(1+E_0)/2$. Under B these rates are 1 and $3/5$.]

#bi[只剩一轮，取 $t=1$。每个结果上选损失较小的判法，其加权错误就是两边概率的较小者。若 $0<=E_0<=1/5$，两组分别至少给][With one round left take $t=1$. For each possible result the smaller probability is the minimum weighted error. When $0<=E_0<=1/5$ the two groups give respectively]
$ min(1,u)=u, quad min(3/5,v)+min(2/5,1-v)=v+2/5. $
#bi[让 $u=v+2/5$，并且 $D^2+E_0^2=1$。这正是第 28 节的最近点。无论裁判随机挑哪一格，只对这一张表，他就付出至少 $1-epsilon$ 的两种错误之和。][Set $u=v+2/5$ on $D^2+E_0^2=1$. This is precisely the closest point of §28. Whatever cell the referee chooses, even at random, this table already forces a sum of errors at least $1-epsilon$.]
#fine[#bi[第 29 节的抽题策略达到该值。这是多轮计算的第一步。][The rule from §29 attains this value. This is the first step of the longer calculation.]]

#sec(39,fixed,"看到一个结果，价格就变一次","Each result changes the price")
#bi[还剩 $n$ 轮。若某结果在乙表下概率为 $p$，在这一轮挑的量子参照下为 $q$，以后策略的加权代价为 $p a+t q b$，至少是 $p V_(n-1)(t q/p)$。$p=0$ 时直接用下界零。][With $n$ rounds left take an outcome of probability $p$ under B and $q$ under the chosen quantum reference. Future weighted cost is $p a+t q b$, at least $p V_(n-1)(t q/p)$. If $p=0$ use zero.]

#bi[任意一张如上页的参照表给出一个共同下界。记 $V=V_(n-1)$。][Each reference in §38 gives a common lower bound. Write $V=V_(n-1)$.]
$ W=3/5 V(5t v/3)+2/5 V(5t(1-v)/2), \
 V_n(t)>=min(V(t u), W). $
#bi[两项分别对应两组。随机挑题也不会低于较小的一项。给定已经出现的公开结果，后续最难的量子表可以在不同分支分开选。][The two terms are the two groups. Randomising cannot beat their minimum. After each public result, future adversarial quantum choices can be made separately on each branch.]
#fine[#bi[更直接地，对固定裁判，给定公开历史的私有种子分布在两边相同。因为该历史的结果概率因子与种子无关，只有裁判选题的因子含种子。故子问题仍是一位随机化裁判。][Given the public history, private coins have the same conditional law on both sides. Only the referee’s setting factors depend on the coins. Each continuation is therefore still a randomised referee.]]

#sec(40,fixed,"怎样把连续的价格装进整数表？","A finite lower certificate")
#bi[取网格 $2^e(1+j/512)$，$e=-24,…,15$，$j=0,…,511$，再添 $0,2^16$。每格只存 $2^(-40)$ 的整数倍，向下取整。两点间作线性插值，因凹性仍是下界。最右端外沿用末值。][Use $2^e(1+j/512)$ for $e=-24,…,15$ and $j=0,…,511$, plus $0,2^16$. Store multiples of $2^(-40)$ rounded down. Chords remain lower bounds by concavity. Beyond the grid hold the final value.]

#bi[每步只需某个合法参照。用浮点数建议 $s$，取为 $2^(-24)$ 的整数倍，然后只用整数核算第 39 节，圆上的坐标用][Each step needs only a feasible reference. Use floating point to propose $s$ on a $2^(-24)$ grid. Check §39 by integer arithmetic alone with the circle coordinates]
$ (D,E_0)=((1-s^2)/(1+s^2), (2s)/(1+s^2)). $
#bi[从 $V_0$ 推 1280 层，一次复算在 $t=49/32$ 得][Starting at $V_0$, a run through 1,280 layers at $t=49/32$ gives]
$ V_(1280)(49/32) >= frac(139170394056,2^40)>frac(81,640). $
#result[#bi[所以两种错误中至少一项超过 $0.0500048$。更短的策略可以补空轮，也全部排除。][At least one error exceeds $0.0500048$. Padding shorter strategies rules them out too.]]

#sec(41,fixed,"反过来造一棵树","Building a test in the other direction")
#bi[对上界，手里只留真正做得到的策略。每条策略附两个保证 $(a,b)$，分别是漏报和误报的上限。零轮从 $(1,0),(0,1)$ 开始。][For the upper bound keep only actual strategies with two guarantees $(a,b)$, upper bounds on miss and false alarm respectively. At zero rounds start with $(1,0),(0,1)$.]
#pic("branch",bi("先抛一枚偏心硬币选组，再在组内等概率选一格。对角格若输，乙表已不可能。","Toss a biased coin for the group, then choose a fair cell within it. A diagonal loss is impossible under B."))
#bi[对角组概率 $p$。图中 $d,w,l$ 是三条已造好的短一轮策略。给定乙表，新策略漏报上界就是][Choose the diagonal group with probability $p$. In the diagram $d,w,l$ are available tests with one fewer round. Under B the new miss bound is]
$ a=p a_d+(1-p)(3a_w+2a_l)/5. $

#sec(42,fixed,"装置可以变，树上的保证仍然有效","Allowing devices to change at each step")
#bi[给定任意量子过程。它在这一步不必对称，但两组的平均偏置一定在第 27 节的盘内。从每条分支接下去，都已经防过最坏量子表。于是误报至多][The quantum process need not be symmetric. Its group biases must still lie in the disk of §27. Every continuation already handles the worst future quantum choices. The false alarm is at most]
$ 1/2 (p(1+D)b_d+(1-p)((1+E_0)b_w+(1-E_0)b_l)). $
#bi[对单位盘取最大，令 $X=p b_d$，$Y=(1-p)(b_w-b_l)$。可登记的上界为][Maximise over the disk and set $X=p b_d$, $Y=(1-p)(b_w-b_l)$. Record the bound]
$ b=1/2 (X+(1-p)(b_w+b_l)+sqrt(X^2+Y^2)). $
#bi[取 $p$ 为 $2^(-22)$ 的整数倍，两种代价向上取整到 $2^(-40)$ 的网格。检验 $b$ 时把根号移到另一边，先查非负，再平方，用整数比较。][Take $p$ in multiples of $2^(-22)$ and round costs up to multiples of $2^(-40)$. To verify $b$, isolate the radical, check nonnegativity, then square and compare integers.]
#fine[#bi[公式只用三个子策略的保证，历史依赖已包含在内。][Only the three continuation guarantees enter. Dependence on the previous history is already allowed.]]

#sec(43,fixed,"候选可以挑错，保证不能算错","A search can miss a good strategy")
#bi[每层从上一层收集一组候选。用较低的 $a+t b$ 找三条短策略。第 39 节两项接近相交的地方给一个参考方向，再让上页 $(X,Y)$ 尽量和它平行，挑 $p$。][At each layer select candidate continuations with low $a+t b$. Where the two terms in §39 nearly cross we get a trial direction. Choose $p$ to bring $(X,Y)$ in §42 close to that direction.]

#bi[这段搜索即便漏掉好策略也没有逻辑风险。每个留下的节点都从可行子节点产生。最后可以再随机混合两棵树，使两个代价接近。一次核验的两项上界为][Missing a better strategy cannot invalidate the proof. Every retained node comes from feasible children. Finally mix two trees at random to balance costs. A verified pair of upper bounds is]
$ (a,b)<= frac(1,2^40) (54903330168,54903330164). $
#result[#bi[二者均小于 $0.049935$。和第 40 节合起来，固定轮数的最少预算是 1281。没有声称精确求得 1281 轮的最小错误概率。][Both are below $0.049935$. Together with §40 this gives the exact minimum budget of 1,281. We do not claim the exact minimax error at that horizon.]]
#fine[#bi[#cpp 的 `trace` 模式保存整棵树并从叶子重新验算，再给一条合成路线。不同搜索舍入可能找到略不同的分数。][The `trace` mode of #cpp retains and rechecks the tree from its leaves and gives a synthetic path. Search rounding may find slightly different fractions.]]

#sec(44,fixed,"只赢了 75.1%，为什么还会被识破？","Caught with just 75.1% wins?")
#bi[我让乙表和刚才的裁判玩了一次。裁判最后排除了量子假设。可乙只赢了 962 场，离开篇说的八成还远。][I played B against this referee once. The referee rejected the quantum hypothesis. Yet B won just 962 games, well below the 80% we started with.]
#pic("trace",bi("一次合成实验。曲线是这一轮出题前的概率，取决于过去的记录。","One synthetic run. Each point is the probability before the next setting is drawn, based on past results."))
#bi[对角两格 452 场全赢。另外两格赢了 510 场，共 829 场。裁判后来把题目集中到乙最常失手的地方。八成是均匀抽题的期望，这里题目已经换了比例。][B won all 452 diagonals and 510 of the 829 other games. Late in the run the referee concentrated on B’s weakest cells. The 80% figure assumes equal sampling. Those weights have changed.]
#fine[#bi[可在离线实验逐轮回放 #link(files+"trace.csv")[这条记录]。一条路线只演示检验怎样工作，错误保证来自整棵树。][Replay #link(files+"trace.csv")[the record] in the offline lab. The error guarantees come from the full tree, never a single path.]]

#sec(45,beyond,"每次都能解释，能推出总有一个解释吗？","One explanation for every experiment?")
#bi[最后回到那个更大胆的问题。把愿意考虑的候选世界收进非空集合 $W$。每一种实验 $s$ 都有一个非负不合程度 $g_s(w)$，例如预测概率律到允许误差区间的距离。若 $W$ 紧致且每个 $g_s$ 连续，则][Return to the bolder question. Let $W$ be a nonempty set of candidate worlds. For each experiment $s$, let $g_s(w)$ be a nonnegative mismatch, such as the distance of predictions to an allowed band. If $W$ is compact and each $g_s$ continuous, then]
$ min_(w in W) sup_s g_s(w) = sup_(F " finite") min_(w in W) max_(s in F) g_s(w). $
#bi[右边显然不会大于左边。任取小于左边的 $a$。每个候选总有一项实验使 $g_s(w)>a$。这些开集覆盖 $W$，由紧致性只需有限个就盖全。它们的最大值连续且处处大于 $a$，其最小值仍大于 $a$。][The right side cannot exceed the left. Take any $a$ below the left side. Each world has some experiment with $g_s(w)>a$. These open sets cover $W$. Finitely many suffice. Their maximum is continuous and exceeds $a$ everywhere, including at its minimum.]
#result[#bi[所以，若每个有限实验集都有一个能同时解释其中一切的世界，就有一个世界同时解释整个实验族。这里不要求凸性。][If every finite collection admits a common world, one world fits the entire family. Convexity is unnecessary.]]
#fine[#bi[左边的上确界函数下半连续，在非空紧致集上取到最小值。][The supremum on the left is lower semicontinuous and attains its minimum on a nonempty compact set.]]

#sec(46,beyond,"要暴露一处全局矛盾，得做多少实验？","How many tests expose a global mismatch?")
#bi[若所有 $g_s$ 随世界参数的变化率都有同一上限 $L>0$，可把上一页定量化。假定每个候选都在某处错过 $epsilon>0$ 以上。][If all $g_s$ have a common Lipschitz bound $L>0$ with respect to a metric on worlds, the argument becomes quantitative. Suppose every world fails somewhere by more than $epsilon>0$.]

#bi[取半径 $epsilon/(2L)$ 的球盖住 $W$，球心在 $W$ 中。为每个球心挑一项使它错过 $epsilon$ 的实验。同一球内别的世界在这项上至少还错 $epsilon/2$。][Cover $W$ by balls of radius $epsilon/(2L)$ centred in $W$. At each centre pick one experiment that misses by more than $epsilon$. Every world in that ball still misses by at least $epsilon/2$.]
#result[#bi[只须不超过覆盖数 $N(W,epsilon/(2L))$ 种实验，就能让所有候选暴露至少一处不合。][At most $N(W,epsilon/(2L))$ different experiments suffice to expose at least one mismatch for every candidate.]]

#bi[这里才真的能把参数空间的几何换成实验种数。它用到了共同的连续性上限。找出这些球心和题目要算多久，每题要测多少次，仍未计入。][Here geometry really does buy a bound on the number of experiment types, via a shared continuity assumption. Finding those centres and tests, and the samples needed per test, are separate costs.]
#fine[#bi[这是存在上界，可能很松。它还假定能谈论各实验的目标规律，不能把单次随机失败直接当作 $g_s$。][This existence bound may be loose. It assumes target laws for the experiments. A single random loss is not $g_s$.]]

#sec(47,beyond,"少了紧致性，就能一直往后躲","An escape without compactness")
#bi[候选只允许有限维的完美存储器。第 $n$ 项实验要求无差错地区分 $n$ 个标签。任取有限项，造一台维数等于最大标签数的机器，总能全过。可是没有任何一台有限维机器能过完全部实验。][Allow only finite-dimensional perfect memories. Experiment $n$ asks for error-free discrimination of $n$ labels. For any finite collection use a memory as large as its largest label set. Yet no finite-dimensional memory passes every experiment.]

#bi[理由很短。无误读出要求各标签的支撑空间互相正交。对某标签报真的测量项在该支撑上是单位算符，在别的支撑上是零。所以 $n$ 个标签至少占 $n$ 维。][Perfect readout needs orthogonal supports. The effect for a label must be the identity on its support and zero on all others. Hence $n$ labels require at least $n$ dimensions.]

#result[#bi[“对任意有限实验，总有一台合适的机器”和“有一台机器，能过任意有限实验”，在这里正好相反。][“For every finite test suite there is a suitable machine” holds. “One machine works for every finite suite” fails.]]
#fine[#bi[若允许无限存储，这个反例就消失。改变候选类是在改变命题。][Admit unbounded memory and the counterexample disappears. Changing the class changes the proposition.]]

#sec(48,beyond,"一比特和一千多轮怎么放在一起？","One bit versus a thousand trials")
#bi[旧文 #url(repo+"/tree/main/gravity-from-data","《只凭有限观测，能反推出引力方程吗？》","on gravity from data") 造过两条膨胀历史。十三项预测相同，在红移 0.706 处的减速参数却为 $-0.2$ 和 $+0.2$。若记录律只通过这十三个预测进入，同样的测量无论重复多久都认不出符号。][Our earlier #url(repo+"/tree/main/gravity-from-data","引力随笔","gravity essay") constructs two expansion histories with the same thirteen predictions and deceleration parameters $-0.2$ and $+0.2$ at redshift 0.706. If the recording law depends only on those predictions, repetition cannot recover the sign.]

#bi[#url(repo+"/tree/main/common-dynamics","《多看一格，自旋 1 还藏得住吗？》","The spin essay") 则先共享 138 项资料、响应假设和题目。一个预先说清含义的“是”，足以排除那一类候选。用一比特答复的前提，是有人已经做过测量并能核对误差。][Our #url(repo+"/tree/main/common-dynamics","散射随笔","spin essay") shares 138 entries, a response model and a question first. A particular yes reply then eliminates the specified alternative class. That one bit presupposes somebody has measured the relevant bin and checked its uncertainty.]

#bi[本篇做完 1281 轮后，也可以只发一比特说“排除”或“不排除”。传话有多短，跟得到这句话有多难，不能混成一笔。][Here too a referee could send a single bit after 1,281 trials. The length of a message and the cost of earning it are separate quantities.]

#sec(49,beyond,"世界有没有证明过自己？","Has the world proved itself consistent?")
#bi[我愿意把最初的猜想保留成两个带条件的命题。对有限记录的闭凸模型族，全部线性损失下界等价于可实现范围。对紧致候选世界和连续的实验约束，每一组有限经验都可共同实现，就能推出一次全局实现。][I would keep two conditional versions of the initial conjecture. All linear loss floors determine a closed convex family on a finite record space. With compact worlds and continuous experimental constraints, joint feasibility for every finite collection gives a single global realisation.]

#bi[两条命题都没有从今天的读数推到一切尚未做的实验。我们也没有证明真实世界属于选定的候选族。说乙表不能来自量子模型，比说世界出了逻辑矛盾准确得多。][Neither result extends today’s readings to every experiment yet to be done. Nor have we proved the real world belongs to our chosen class. Incompatibility of B with a quantum model is a much more precise statement than a logical contradiction in reality.]

#result[#bi[不过我多知道了一件事。下一次把两份经验放在一起，我可以问，假如它们真受同一条规律约束，有哪一种失败是无论多聪明都躲不开的？然后把那一项做成实验。][I can now ask something concrete when two experiences are put together. If they really share a law, which failure is unavoidable however clever I am? Then I can build a test for it.]]
#fine[#bi[先验条件有时能在更大的实验里受检验。扩大实验时新用了哪些前提，仍要写明。][Some preconditions become testable in a larger experiment. Its own new assumptions must still be stated.]]

#sec(50,refs,"按问题复算，不必从第一页开始","How to check the results")
#sub("两张表与真实计数","The tables and the actual counts")
#bi[先 #lab 。把四项失败率都调到 20%，再把对角两项改成 0，另两项改成 40%。查看角度交集和允许的最大 $t$。所有分组都可在 #data("models") 找到。][First #lab. Set losses to 20% throughout. Then set the diagonal to zero and the other two to 40%. Inspect the common angle and the maximum $t$. See #data("models") for all groups.]
#sub("八百多轮与两千轮","Two meanings of trial count")
#bi[#src("bets") 对有理数乘数在第 2000 轮的检出率作整数求和，并用级数夹住第 33 至 35 节的常数。最小期望停止时间给的是区间。][#src("bets") sums integers for power at round 2,000 and brackets the constants of §§33–35 by series. The optimal mean stopping time is given as an interval.]
#sub("1281 轮","The 1,281-trial horizon")
#bi[另编译 #cpp 。`lower` 算通用下界，`upper` 构造策略，`trace` 再独立沿树向上核验，打印一条模拟路线。普通数据检查不替代这一步。][Compile #cpp separately. Use `lower` for the general lower bound, `upper` to construct a strategy and `trace` for a second bottom-up check and one synthetic path. Ordinary table checks are separate.]
#fine[#readme #h(1fr) #src("check")]

#sec(51,refs,"参照的物理问题","Physical background")
#ref(1,"P. Busch, P. Lahti & R. F. Werner.","Measurement uncertainty relations.","https://arxiv.org/abs/1312.4392",bi("制备与测量的不确定性需要各自的定义。第 2 节另外定义了记录损失。","Preparation and measurement uncertainty have distinct definitions. We separately define a loss on records."))
#ref(2,"J. F. Clauser et al.","Proposed Experiment to Test Local Hidden-Variable Theories.","https://doi.org/10.1103/PhysRevLett.23.880",bi("两端各二设置的贝尔不等式。本文统一采用胜负和乘积符号。","The two-setting Bell inequality. Here we use products and game outcomes."))
#ref(3,"Ll. Masanes.","Necessary and sufficient condition for quantum-generated correlations.","https://arxiv.org/abs/quant-ph/0309137",bi("二设置、二输出的量子相关数判据。第 8、9 节写成两个区间相交。","A quantum correlator criterion for two settings and binary outputs. Sections 8–9 give the interval form."))
#ref(4,"G. Pütz & N. Gisin.","Measurement dependent locality.","https://arxiv.org/abs/1510.09087",bi("第 V 节和附录 C 的独立源与多面体模型。第 12 至 18 节另对均匀题目和四个乘积统计量作消元。","Independent sources and polytope methods in §V and Appendix C. Here we eliminate variables for uniform settings and four product statistics."))
#fine[#bi[不把物理类比或推导方式的差别当作优先权证明。][No priority claim follows from an analogy or a different derivation.]]

#sec(52,refs,"实测数据和序贯检验","Counts and sequential tests")
#ref(5,"B. Hensen et al.","Experimental loophole-free violation of a Bell inequality using entangled electron spins separated by 1.3 km.","https://arxiv.org/pdf/1508.05949#page=6",bi("图 4a。第一次实验的四对相同、相反计数。","Figure 4a. Four same/opposite counts in the first run."))
#ref(6,"B. Hensen et al.","Loophole-free Bell test using electron spins in diamond, second experiment and additional analysis.","https://arxiv.org/pdf/1603.05705#page=3",bi("图 2 和第 4 页。第二次实验的两类预告信号，以及合并两次结果的不同解释。","Figure 2 and p. 4. Two herald classes and different treatments of the combined results."))
#ref(7,"Y. Zhang, S. Glancy & E. Knill.","Asymptotically optimal data analysis for rejecting local realism.","https://arxiv.org/abs/1108.2468",bi("用逐次预测比检验贝尔数据。本文第 30 节以后改用整个量子相关盘作零假设。","Prediction-based ratios for Bell tests. Our null from §30 uses the quantum disk."))
#ref(8,"W. van Dam, P. Grünwald & R. Gill.","The statistical strength of nonlocality proofs.","https://arxiv.org/abs/quant-ph/0307125",bi("用相对熵衡量实验区分力。第 32 至 43 节另给乙表的停止时间界和有限轮证书。","Relative entropy as statistical strength. Sections 32–43 work out a stopping bound and a finite certificate for B."))
#fine[#bi[本系列均为学习随笔，未经同行评议。前两篇为 #book1 与 #book2 。][These are unreviewed study notes. See also #book1 and #book2.]]
