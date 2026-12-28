#import "theme.typ": *
#let name=bi("给我无穷多次经验，能推出先验吗？","Can unlimited experience reveal a prior?")
#show: layout.with(name,bi("经验与先验    /    六颗自旋","EXPERIENCE AND PRIORS    /    SIX SPINS"),bi("同一个制备器的三种重复实验，以及六颗自旋的最小最坏均方误差","Three ways to repeat one experiment and the minimax risk for six spins"))
#let story=bi("抽签的物理学","THE PHYSICS OF A DRAW")
#let paired=bi("两颗一起测","READING A PAIR")
#let one=bi("一批与两批","ONE OR TWO DRAWS")
#let six=bi("六颗怎么分","SPENDING SIX SPINS")
#let why=bi("决定何时重抽","WHEN TO START OVER")
#let proof=bi("下界证明","THE LOWER BOUND")
#let further=bi("经验能保证什么","WHAT EXPERIENCE CAN GUARANTEE")
#let book2=url(files+"box-"+bi("zh","en")+".pdf","《只知道三种误差，能看见盒子里面吗？》","Inside the box")
#let book3=url(files+"world-"+bi("zh","en")+".pdf","《世界自洽吗？》","Is the world consistent?")
#let tr=math.op("Tr")
#let ket(i)=$|#i⟩$
#let E=math.bb("E")
#txt(bi("物理随笔     /     不确定性的下界     Ⅰ","PHYSICS NOTES     /     LIMITS TO KNOWLEDGE     I"),c:teal,b:true,sz:10pt)
#v(14pt)
#title("给我无穷多次经验，\n能推出先验吗？","Can unlimited experience\nreveal a prior?")
#v(7pt)
#bi[我借到一台自旋源。它有个不起眼的按钮，上面写着“重抽”。实验员只收每颗粒子的钱，按按钮免费。][I borrowed a spin source with a button marked “draw again”. The lab charges per particle. Using the button is free.]
#pic("draws",bi("六颗粒子，四种预先排好的按法。末列是每种排法在最优测量下的最坏均方误差。","Six particles and four schedules. Each number is the best worst-case mean squared error for that schedule."))
#bi[每次都按，无穷多颗也白费。一次都不按，还是学不准。每两颗按一次，误差却可以趋于零。][Press it every time and even infinitely many spins are useless. Never press it and an error remains. Press it every two spins and the error can vanish.]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("合成实验   ·   未经同行评议","SYNTHETIC EXPERIMENT   ·   NOT PEER REVIEWED"))

#sec(1,story,"我要知道的是哪一层规律？","Which law do I want to learn?")
#bi[假如能完整记下一个人毕生的经验，能不能倒推出使这些经验成为可能的条件？我先把问题缩到一台机器上，免得在“先验”两个字里偷换问题。][Given a complete account of someone’s experience, could I infer what made it possible? I will start with a machine. The word “prior” can hide several distinct questions.]

#bi[第一层是*下一颗朝哪儿*。第二层是*机器按什么比例挑选方向*。第三层是*怎样才算再做一次同样的实验*。学到第二层的概率律，不等于从经验里证明了第三层的前提。][First, which way will the next spin point? Second, with what probabilities does the machine select directions? Third, what counts as repeating the same experiment? Learning the probabilities need not establish the conditions of repetition.]

#result[#bi[这里的“先验”先取一个窄义，指测量前确实执行的随机制备规律。估计者对参数的信念可以完全不同。至于康德的先天条件，把它留到最后再问。#cited(1)][For now “prior” means a physical distribution used before measurement. An observer’s beliefs about its parameter can be quite different. We will return to Kant’s question about the a priori at the end.#cited(1)]]
#fine[#bi[只看物理图景可读前七节，再跳到 #to(17)。从头验算需要线性代数、概率和一点量子测量。][For the physical picture read the first seven sections, then jump to #to(17). The proofs use linear algebra, probability and quantum measurements.]]

#sec(2,story,"按一次按钮，机器做了两次选择","Two choices behind one button")
#bi[机器先抽轴向 $Z=+1$ 或 $-1$，再独立抽等概率的正负号 $R$。竖轴用 $ket(0),ket(1)$，横轴用 $ket(+),ket(-)$，其中 $ket(±)=(ket(0)±ket(1))/sqrt(2)$。][Draw an axis $Z=+1$ or $-1$, then an independent fair sign $R$. Use $ket(0),ket(1)$ along the vertical axis and $ket(+),ket(-)$ along the horizontal, with $ket(±)=(ket(0)±ket(1))/sqrt(2)$.]
$ Pr(Z=z)=(1+z theta)/2, quad -1<=theta<=1. $
#pic("spin",bi("点的面积代表概率。三种抽法的平均自旋都在圆心。","Dot area gives probability. The mean spin is at the centre in all three cases."))
#bi[目标是旋钮 $theta$。只要不按按钮，机器就照着手里的签重新制备。它知道自己抽了什么，无须克隆未知量子态。][The unknown is the dial $theta$. Until I press the button the machine prepares the same state afresh from its private ticket. It never has to clone an unknown state.]

#sec(3,story,"什么时候算又有了一次经验？","What counts as another experience?")
#bi[每一批从一张独立的新签开始。源不接受测量反馈，只服从“沿用”或“重抽”这两个经典命令。发射总数 $N$ 有限，仪器可存量子态，可带辅助系统，最后给出 $hat(theta)$。][Each group starts with an independent ticket. The only messages to the source are classical commands to keep or redraw. With a budget of $N$ emissions I may use quantum memory and ancillas. I report $hat(theta)$ at the end.]
$ R(theta)=E_theta (hat(theta)-theta)^2, quad R_N^* = inf_pi sup_theta R_pi(theta). $
#bi[策略 $pi$ 包括怎么按、怎么测、怎么算。猜错一倍，损失就乘四。把猜值截到 $[-1,1]$ 永远不吃亏。各节改变的是允许的按法。记忆、运算、能量和等待时间暂时不收费。][A policy $pi$ sets the schedule, measurements and estimate. Double the error and the loss quadruples. Clipping to $[-1,1]$ never hurts. We will vary the allowed schedules. Memory, computation, energy and time are free.]

#result[#bi[同一种粒子数预算，可以对应三种实验。每次用新签，整场只用一签，或者由我决定一签用到什么时候。][One budget permits several experiments. Each emission could use a new ticket, all could use the same one, or I could decide when to change.]]

#sec(4,story,"同一个密度矩阵，能藏多少事？","How much can one density matrix hide?")
#bi[任意一条轴的两端等概率混合，都是单位阵的一半。每颗重抽的 $N$ 体态于是等于 $(I/2)^(⊗ N)$。所有允许测量的整条记录都同分布，包括根据前面读数选下一步的实验。][The equal mixture of opposite spins is half the identity on either axis. Drawing afresh every time gives $(I/2)^(⊗ N)$. Every allowed measurement has the same record law at all dial settings, including adaptive measurements.]
$ (R(1)+R(-1))/2=1+E hat(theta)^2 >=1. $
#bi[恒猜零达到 1。即使拿到无穷长的记录，各有限前缀同分布，整条序列在通常的乘积事件上也同分布。仪器外的签确实不同。][Always guessing zero attains 1. Even for an infinite sequence, equality of all finite prefix laws fixes the same law on the product sigma algebra. The private tickets still differ.]

#result[#bi[反过来，只抽一签，即便有人把 $Z$ 直接交给我，也只有一个样本。猜 $Z/2$ 的风险恒为 $1/4$。在 $theta=±1/sqrt(2)$ 等权下它是后验均值，所以无法再降。][With just one ticket, even being told $Z$ gives only one sample. Guessing $Z/2$ has constant risk $1/4$. It is the posterior mean for equally likely $theta=±1/sqrt(2)$, proving optimality.]]

#sec(5,paired,"两颗一起读，丢掉一半也划算","Two at a time, even with half erased")
#bi[同一签发两颗，测贝尔基。令 $Phi^±=(ket(00)±ket(11))/sqrt(2)$，$Psi^±=(ket(01)±ket(10))/sqrt(2)$。竖轴两态都是 $Phi^+$ 和 $Phi^-$ 的等幅叠加，横轴则换成 $Phi^+$ 和 $Psi^+$。][Read two spins from one draw in the Bell basis. Write $Phi^±=(ket(00)±ket(11))/sqrt(2)$ and $Psi^±=(ket(01)±ket(10))/sqrt(2)$. Both vertical states are equal-weight superpositions of the two $Phi$ states. The horizontal pair uses $Phi^+$ and $Psi^+$.]
#pic("pairs",bi("第四种结果永不出现。抽中的正负号恰好把贝尔基里的干涉项平均掉了。","The fourth outcome never occurs. Averaging over the fair sign cancels all off-diagonal terms in this basis."))
#bi[每一批的密度矩阵都在同一基底对角化。因此任何跨批联合测量都可以从这些经典结果再随机模拟。][The density matrices are diagonal in this common basis. Even a collective measurement over many pairs can be simulated by randomising the classical results.]

#sec(6,paired,"一个不需要知道旋钮的估计式","An estimator that needs no dial setting")
#bi[取 $n$ 批各两颗。读出轴向就记下它的符号，空白记零。有效个数 $K$ 服从二项分布 $cal(B)(n,1/2)$，其分布与旋钮无关。给定 $K$，有效符号独立，均值都是 $theta$。][Use $n$ pairs. Record a revealed axis as its sign and a blank as zero. The number $K$ of revealed axes is binomial with parameters $n,1/2$ for every setting. Conditional on $K$, the revealed signs are independent with mean $theta$.]

#bi[记所有符号之和为 $S$。每个有效符号的方差不超过 1。若连空白也算进去，每批的二次矩为 $1/2$，一阶矩为 $theta/2$。所以][Let $S$ be their sum. Each nonblank sign has variance at most 1. Counting blanks too gives second moment $1/2$ and mean $theta/2$ per pair. Thus]
$ E_theta (2S/n-theta)^2=(2-theta^2)/n<=4/N, quad N=2n. $
#result[#bi[每颗单独的分布，从始至终都没变过。能把误差压到任意小的，是我有权让两颗共用一次抽签，然后再独立重来。][No one-spin distribution has changed. Arbitrary precision comes from the right to share a ticket across two spins and then start over independently.]]

#sec(7,paired,"把实验做久，三条线各去哪儿？","Where do the three curves go?")
#pic("scaling",bi("横纵轴均为对数。三条曲线是各自按法的最小最坏风险，取自 source.csv。","Both axes are logarithmic. Each curve is the minimax risk for that schedule, from source.csv."))
#bi[红线恒为 1，蓝线只降到四分之一，绿线趋向零。要看出蓝线和绿线的差别，不能只问两颗有没有相关。还得问有没有第二次、第三次独立抽签。][Red stays at 1. Blue stops at one quarter. Green tends to zero. Distinguishing blue from green takes more than knowing whether two spins are correlated. Will there be a second independent ticket? A third?]
#fine[#bi[这是源的特殊约定。若删去重抽间的独立性，估计式的方差就得加上跨批协方差。][Independence between draws is part of the mechanism. Dropping it adds cross-group covariances to the variance calculation.]]

#sec(8,paired,"六颗两两配，怎样才算没浪费？","The exact price of three pairs")
#bi[空白多的时候我不敢猜太远。把 $S$ 除以 $K+lambda$ 而非 $K$。给定 $K$，方差贡献 $K(1-theta^2)$，偏差平方贡献 $lambda^2 theta^2$，两项都除以 $(K+lambda)^2$。于是][When many pairs are blank I shrink the answer towards zero. Divide $S$ by $K+lambda$. Conditional variance contributes $K(1-theta^2)$ and squared bias contributes $lambda^2 theta^2$, both divided by $(K+lambda)^2$. Thus]
$ R(theta)=E frac(K,(K+lambda)^2)+theta^2 E frac(lambda^2-K,(K+lambda)^2). $
#bi[第二个期望随 $lambda>0$ 严格递增，只要有机会收到非空白。若 $n>=2$，从负到正，取唯一零点。各位置一样难。三对时 $lambda approx 0.8056776874$，风险约 $0.2361826053$。][The second expectation is strictly increasing for $lambda>0$ whenever nonblanks are possible. For $n>=2$ it crosses zero. Use that root. All settings are equally hard. Three pairs give $lambda approx 0.8056776874$ and risk $0.2361826053$.]

#bi[为什么不能再低？给 $(1+theta)/2$ 暂放一个两参数都等于 $lambda/2$ 的贝塔分布。后验均值换回 $theta$ 恰好就是这条规则。任何方法的最坏风险至少是它的平均风险。][Why optimal? Put a beta distribution with both parameters $lambda/2$ on $(1+theta)/2$. Its posterior mean, transformed back, gives this rule. Worst-case risk dominates average risk for every competitor.]
#fine[#bi[一对时空白猜零，命中照报，端点等权给下界 $1/2$。这类用来证明下界的分布，叫最不利先验。][For one pair return zero on blanks and the sign otherwise. Equal mass at the endpoints proves the lower bound $1/2$. An adversary’s distribution attaining such a bound is a least favourable prior.]]

#sec(9,one,"第三颗带来了什么？","What does a third spin buy?")
#bi[每批取 $m$ 颗。固定轴向时，密度矩阵是两个正交纯态投影的平均。列出竖轴两态与横轴两态的内积。每多取一颗，各内积就再乘一次单颗内积。][Take $m$ spins per draw. At fixed axis the state is the mean of two orthogonal pure projectors. List the overlaps between the two vertical and the two horizontal states. Adding a spin multiplies each entry by its one-spin overlap.]
$ G_m=2^(-m/2) mat(1,1;1,(-1)^m). $
#bi[分别在两轴张成的子空间里换正交基，把 $G_m$ 做成奇异值对角阵。不同编号的两组向量彼此正交，可以先无损读出编号 $j$。两个编号各占一半，与轴向、旋钮都无关。][Rotate the bases within the two spans to diagonalise $G_m$ by a singular value decomposition. Different indices now occupy orthogonal sectors. Read $j$ without loss. Each occurs with probability one half, independent of axis and dial.]
$ (c_1,c_2)=cases((2^((1-m)/2),2^((1-m)/2)) & m=2k+1, (2^(1-m/2),0) & m=2k+2). $
#fine[#bi[例如三颗时，两个编号都剩下一对内积为 $1/2$ 的纯态。已经比一对的空白更好，却还不能次次认出轴向。][With three spins both sectors contain a pair of pure states with overlap $1/2$. Neither sector is blank and neither perfectly identifies the axis.]]

#sec(10,one,"只剩两个不正交的方向","Two nonorthogonal possibilities")
#bi[取一个编号，略去下标。令 $X$ 和 $Z_0$ 为泡利矩阵，$d=sqrt(1-c^2)$。在合适的基底中，两纯态的布洛赫向量是 $(±d,0,c)$。把轴向按真实比例混合，就有][Fix a sector and drop its index. Write $X,Z_0$ for Pauli matrices and $d=sqrt(1-c^2)$. In suitable coordinates the two pure states have Bloch vectors $(±d,0,c)$. Mixing over the axis gives]
$ rho_theta=(I+c Z_0+theta d X)/2. $
#bi[以下常用一个数。它正好是两个编号的 $d^2$ 的平均。][The following number will recur. It is the average of $d^2$ over sectors.]
$ s_m=1-frac(c_1^2+c_2^2,2)=1-2^(1-m). $
#pic("efficiency",bi("每颗分到的 s 在两颗和三颗处并列最高。第 15 节把它换算成费舍尔信息。","The largest s per particle occurs at both two and three spins. Section 15 relates it to Fisher information."))

#sec(11,one,"不用猜最佳测量，直接配方","Find the best measurement by squaring")
#bi[暂让对手等概率选 $theta=±sqrt(v)$，$0<v<1$。对这两点平均，写 $A=E rho_theta$，$B=E theta rho_theta$。在 $A$ 的支撑上解厄米矩阵方程#cited(2)#cited(3)][For a lower bound take $theta=±sqrt(v)$ with equal probability, $0<v<1$. Write $A=E rho_theta$ and $B=E theta rho_theta$. Solve for a Hermitian $T$ on the support of $A$.#cited(2)#cited(3)]
$ (A T+T A)/2=B. $
#bi[任意测量连同报数写作正算符 $M_t$，和为单位阵，读到它就报 $t$。展开右端可核对][Write the measurement and the reported values as positive operators $M_t$ summing to the identity. Outcome $M_t$ reports $t$. Expansion gives]
$ E R=v-tr(B T)+sum_t tr(M_t(t I-T) A (t I-T)). $
#bi[末项非负。测 $T$ 的谱、报相应本征值，就把末项做成零。连续报数时把和换成积分即可。][The sum is nonnegative. Measuring the spectral projections of $T$ and reporting the eigenvalues makes it zero. An integral handles continuous outcomes.]
#fine[#bi[这一页的平均分布由证明者选，跟机器按什么比例抽轴无关。对手一次选好旋钮，整场不再改变。][The proof chooses this averaging law. It is distinct from the machine’s draw. The adversary chooses the dial just once for the whole experiment.]]

#sec(12,one,"一张签用到老，也只有一张","One ticket is still just one ticket")
#bi[在第 10 节的坐标中，$A=(I+c Z_0)/2$，$B=v d X/2$。因 $X Z_0+Z_0 X=0$，解就是 $T=v d X$。所以测 $X$，把正负读数乘以 $v d$。][In the coordinates of §10, $A=(I+c Z_0)/2$ and $B=v d X/2$. Since $X Z_0+Z_0 X=0$, the solution is $T=v d X$. Measure $X$ and multiply the sign by $v d$.]
$ R(theta)=v^2 s_m+(1-2v s_m) theta^2. $
#bi[当 $m>=2$，取 $v=1/(2s_m)$。风险变平，和第 11 节的平均下界相等。$m=2$ 的端点由连续性或直接测贝尔基得到。][For $m>=2$, choose $v=1/(2s_m)$. The risk is constant and equals the average lower bound. The endpoint at $m=2$ follows by continuity or the Bell measurement.]
$ R^*_("one",m)=1/(4s_m) arrow.r.long 1/4. $
#result[#bi[六颗全投给一张签，最好的结果是 $8/31$。把轴向认得越来越准，只解决了看清这一张签的问题。][All six spins on one ticket cost $8/31$. Improving axis discrimination eventually solves just the problem of reading that single ticket.]]

#sec(13,one,"两张签为什么不能各算各的？","Two draws can call for a joint readout")
#bi[固定两批各自的编号。以下下标 1、2 指两批。把两份 $rho_theta$ 张量相乘，再对同一个旋钮平均。$A$ 中会留下 $v d_1 d_2 X ⊗ X/4$。直接代入可验][Fix the sectors of two draws. Indices 1 and 2 now label draws. Tensor their states and average over a common dial. The term $v d_1 d_2 X ⊗ X/4$ survives in $A$. Direct substitution verifies]
$ T= v/(1+v) (d_1 X ⊗ (I+v c_2 Z_0) + d_2 (I+v c_1 Z_0) ⊗ X). $
#bi[例如第一项与 $A$ 配对，$X ⊗ I$ 的系数里出现 $1+v c_2^2$，另一项与上面的关联项又添 $v d_2^2$，刚好凑成 $1+v$。][In the coefficient of $X ⊗ I$, the first summand gives a factor $1+v c_2^2$. The second, paired with the correlation term above, adds $v d_2^2$ to make $1+v$.]

#bi[用第 11 节的迹公式，再平均编号。两批的 $d^2$ 均值为 $s,t$，就得到最小平均风险][Use the trace formula and average over sectors. With $s,t$ the two means of $d^2$, minimum average risk is]
$ f_v(s,t)=v-(s+t)v^2+frac(2s t v^3,1+v). $
#fine[#bi[只有一批就令 $t=0$。不同批的编号须独立，给定旋钮后抽签也独立。][Set $t=0$ for one draw. The two sector labels are independent, as are the two tickets given the dial.]]

#sec(14,one,"怎样从平均风险得到最坏风险？","From average to worst case")
#bi[测量按 $v$ 调好，先固定不动。$rho_theta^(1) ⊗ rho_theta^(2)$ 至多二次。两个 $Z_0$ 同时共轭把 $theta$ 变号，也把 $T$ 变号。因此 $E_theta T$ 是奇的一次式，$E_theta T^2$ 是偶的二次式。][Fix the measurement calibrated at $v$. The product $rho_theta^(1) ⊗ rho_theta^(2)$ has degree at most two. Conjugation by both $Z_0$ operators reverses $theta$ and $T$. Thus $E_theta T$ is odd and linear, and $E_theta T^2$ even and at most quadratic.]
$ R_v(theta)=f_v(s,t)+(theta^2-v) partial_v f_v(s,t). $
#bi[为什么斜率就是这个导数？用同一测量去应付 $±sqrt(w)$，平均风险是 $w$ 的直线。它处处不低于重新优化的 $f_w$，在 $w=v$ 相切。][Why this derivative? Apply the same rule to $±sqrt(w)$. Its average risk is a line in $w$, above the reoptimised $f_w$ everywhere and touching it at $w=v$.]
#result[#bi[代入 $s=t=3/4$，$v=1/2$。导数为零，得到两组三颗的精确最坏风险 $7/32$。][Set $s=t=3/4$ and $v=1/2$. The derivative vanishes. Two triples have exact minimax risk $7/32$.]]

#sec(15,six,"为什么两颗和三颗打平？","Why the tie between two and three?")
#bi[若各批长度事先固定，可给出适用于任意 $N$ 的下界。对第 10 节的一块，解 $(rho L+L rho)/2=partial_theta rho$，得到][For predetermined group lengths there is a bound for every $N$. In one sector solve $(rho L+L rho)/2=partial_theta rho$. This gives]
$ L=(d X+theta c Z_0-theta I)/(1-theta^2), quad tr(rho L^2)=d^2/(1-theta^2). $
#bi[给定任一测量项 $M$，写 $p=tr(M rho)$。由迹内积的柯西不等式，$(p')^2<=p tr(M L rho L)$。求和给出费舍尔信息上界。在指定的 $|theta|<1$ 处按 $L$ 的谱测量，因 $M L$ 正比于 $M$，可取等号。][For a measurement effect $M$, put $p=tr(M rho)$. Cauchy–Schwarz in the trace inner product gives $(p')^2<=p tr(M L rho L)$. Summing bounds Fisher information. At a specified $|theta|<1$ the spectral measurement of $L$ attains equality since $M L$ is proportional to $M$.]

#bi[编号独立于旋钮。相乘的各批把 $L$ 相加，因各自均值为零，平方后的交叉项消失。][Sector weights are independent of the dial. Product states add the $L$ operators, whose zero means remove all cross terms.]
$ cal(I)_theta <= S/(1-theta^2), quad S=sum_i s_(m_i)<=N/4. $
#fine[#bi[因为 $s_2/2=s_3/3=1/4$，$m>=4$ 时 $s_m<1<=m/4$。此处 $S$ 改记信息系数。][Here $S$ denotes information weight. We have $s_2/2=s_3/3=1/4$ and $s_m<1<=m/4$ for $m>=4$.]]

#sec(16,six,"偏一点猜，能躲过下界吗？","Can bias evade the bound?")
#bi[记 $mu(theta)=E_theta hat(theta)$。对估计值与对数似然导数用柯西不等式，得到 $mu'^2<="Var"(hat(theta)) cal(I)_theta$。于是当 $S>0$][Let $mu(theta)=E_theta hat(theta)$. Cauchy–Schwarz for the estimate and the score gives $mu'^2<="Var"(hat(theta)) cal(I)_theta$. Thus for $S>0$]
$ R(theta)>=(mu-theta)^2+(1-theta^2)mu'^2/S. $
#bi[置 $h=sqrt(S)$，令权重密度 $w ∝ (1-theta^2)^(h/2-1)$。将 $mu=h theta/(1+h)+g$ 代入右端，对 $w$ 积分。线性项抵消，因 $[w(1-theta^2)]'=-h theta w$ 且端点边界项为零。剩下常数和两个平方。][Set $h=sqrt(S)$ and weight by a density $w ∝ (1-theta^2)^(h/2-1)$. Substitute $mu=h theta/(1+h)+g$ and integrate. The linear terms cancel since $[w(1-theta^2)]'=-h theta w$ and boundary terms vanish. A constant and two squares remain.]
$ sup_theta R(theta)>=1/(1+sqrt(S))^2 >= 1/(1+sqrt(N)/2)^2. $
#bi[与第 6 节搭配，预定分批的最优最坏风险渐近等于 $4/N$。奇数时舍去末颗。$S=0$ 时回到第 4 节。][Together with §6 this gives asymptotic minimax risk $4/N$ for fixed schedules. Discard a final odd spin. If $S=0$, use §4.]
#fine[#bi[可先把报数截断。有限维下有界估计的期望对旋钮是多项式，求导无碍。][Clip the estimate first. In finite dimension the mean of a bounded estimate is a polynomial here.]]

#sec(17,six,"能在两批之间改主意吗？","What if we choose the next group later?")
#bi[只剩六颗。每次重抽前必须说好本批取几颗。下一批可看先前测量再定。新签只取一颗是独立的 $I/2$，能用辅助系统代替，把名额补给另一批。][We have six spins. Group length must be set before each new draw, but it can depend on earlier measurements. A fresh singleton is an independent $I/2$. Simulate it with an ancilla and give its slot to another group.]

#bi[用 $v=1/2$ 给所有方法同一次考试。下表列各开局最好的平均风险。][Test all rules against the same two points with $v=1/2$. Here are the best average risks for each opening.]
#tab((1.05fr,1.9fr,1fr),bi("第一批","First"),bi("余下可用","Then"),bi("平均风险","Bayes risk"),
[6],bi("无","None"),[$33/128$],[4],[2],[$11/48$],[3],[3],[$7/32$],[2],bi("4 或 2 + 2","4 or 2 + 2"),[$217/960$])
#bi[前三行直接用 $f_v$。开局五颗由六颗支配。最后一行要多算一步。若它也大于 $7/32$，第 14 节就已经把这场比赛赢了。][The first three rows use $f_v$. Starting with five is dominated by six. The last row takes another step. If it too exceeds $7/32$, §14 wins the game.]

#sec(18,six,"为什么第一批取两颗也追不上？","Why a pair cannot catch up")
#bi[第一对在贝尔基对角，尽管把结果全部交给决策者。空白和命中各半。余下四颗要么全给一张新签，要么给两对。][The first pair is diagonal in the Bell basis, so we can give the full reading to the decision maker. Blank and hit each occur half the time. Spend the remaining four on one new draw or two new pairs.]
#tab((1.27fr,1fr,1fr),bi("首对","First pair"),[4],[2 + 2],bi("空白","Blank"),[$9/32$],[$7/24$],bi("命中","Hit"),[$17/96$],[$41/240$])
#bi[右栏可用后验方差验算。见到 $k=0,1,2,3$ 个完整符号后，平均剩余方差依次为 $1/2,1/4,1/6,1/10$。两对再添 $0,1,2$ 个的概率为 $1/4,1/2,1/4$。][For the right column, the mean posterior variances after $k=0,1,2,3$ complete signs are $1/2,1/4,1/6,1/10$. Two new pairs add $0,1,2$ signs with probabilities $1/4,1/2,1/4$.]

#bi[中栏首格用 $f_v(7/8,0)$，两格平均是 $f_v(7/8,1/2)$。逐行取小再平均。][The centre column starts at $f_v(7/8,0)$ and averages to $f_v(7/8,1/2)$. Average the row minima.]
$ (9/32+41/240)/2=217/960>7/32. $

#sec(19,why,"如果换成两张纸条呢？","Try the same problem with paper slips")
#bi[签上写 $U=R$ 和 $V=R Z$。于是 $U V=Z$，且][Write $U=R$ and $V=R Z$ on the ticket. Then $U V=Z$ and]
$ Pr(U=u,V=w)=(1+u w theta)/4. $
#bi[现在每次发射改为独立抛公平硬币，给我其中一格，连格名一起给。两格都见过就能相乘，只有一格则对旋钮一无所知。$m$ 次后读全的概率恰好是 $s_m=1-2^(1-m)$。][Each emission now reveals one named coordinate chosen by a fresh fair coin. Seeing both reveals the product. One coordinate alone says nothing about the dial. The chance of completing a ticket in $m$ steps is exactly $s_m=1-2^(1-m)$.]

#bi[给定读全，是完美符号；否则是空白。代入 $d=1$ 或 0，前面一批、两批的公式全部沿用，六颗预先分批的答案也相同。每批的费舍尔信息更是逐个 $theta$ 一样。][Conditional on completion we have a perfect sign, otherwise a blank. Put $d=1$ or 0. The one- and two-group formulae carry over, as does the six-slot optimum before each draw. The Fisher information agrees at every interior $theta$.]
#result[#bi[可是给三次机会，让我在 $theta=0$ 时猜这张签的 $Z$，纸条只有 $7/8$，自旋却有 $(1+sqrt(3)/2)/2$。后者测第 10 节的 $X$ 即达最优。][Yet with three emissions at $theta=0$, axis prediction succeeds with $7/8$ on slips and $(1+sqrt(3)/2)/2$ on spins. Measuring $X$ in §10 optimally distinguishes the latter pair.]]

#sec(20,why,"纸条会告诉我何时该停","The slips tell me when to stop")
#bi[若可以随时重抽，见齐两格就换签，否则接着取。每次拿到第一格后，下一次都有一半机会补齐。六次独立抛币的 64 种结果，给出如下分布。][Allow changes at any time. Stay until both coordinates appear and then redraw. After the first coordinate each attempt has a fair chance of finishing. The 64 coin sequences give]
#tab((1.6fr,1fr,1fr,1fr,1fr),bi("完整符号数","Signs"),[0],[1],[2],[3],bi("序列个数","Sequences"),[2],[18],[36],[8])
#bi[为什么这条规则最好？为第 $j$ 张待完成的签预排一串独立的“补齐或重复”硬币。中途放弃一格得重新花一次拿首格，旧首格可以用独立公平符号模拟。已齐再取也能模拟。][Why optimal? For the $j$th completion, couple all attempts using a stream of independent match-or-repeat coins. Abandoning a half-ticket costs another first coordinate. The discarded coordinate can be simulated by a fair sign. Redundant reads after completion are also simulable.]

#bi[按完成次序共用同一列 $Z$，这条规则总能更早或同时交出第 $j$ 个。故能模拟别的策略，包括根据已知符号决定是否放弃。用第 8 节得到][Share the latent signs in order of completion. This rule produces each at least as early, so it can simulate policies that depend even on revealed signs. Section 8 gives]
$ R_("slips",6)^* approx 0.1961310739. $

#sec(21,why,"自旋也能在半路试探一下","Can we peek without reading everything?")
#bi[要是测完第一对，才发现本想用三颗，那次测量已经毁了以后要用的相干性。我只试探 $Phi^+$ 这一个方向，且只试探一点点。令它的投影为 $E_0'$。][A full Bell readout on the first pair destroys coherence that might help a triple. I test only the $Phi^+$ direction and only weakly. Denote its projector by $E_0'$.]
$ W=2(1-p)E_0', quad 1/2<=p<=1. $
#bi[触发时重抽，它只说明这对是空白。未触发则施加 $sqrt(I-W)$，保留原物，再从同一签添一颗。][On a trigger I redraw. The first ticket was a blank. Otherwise I apply $sqrt(I-W)$, keep the pair and add one spin from the same ticket.]
#pic("tree",bi("右端是最优策略走到各条路径的概率。换签与否用经典信号控制。","The right column gives path probabilities at the optimum. Keep or redraw is a classical signal."))

#sec(22,why,"另一次试探，反过来做","Turn the second test around")
#bi[首对未触发的概率是 $p$，与轴和符号无关。滤过后再添第三颗，不同轴的重叠矩阵为原单颗内积矩阵乘 $r$。这是因为两颗原先的跨轴内积是 $1/2$，扣去 $1-p$ 再除以 $p$。][No trigger occurs with probability $p$ for every label. After adding the third spin the cross-axis matrix is the one-spin overlap matrix times $r$. From each two-spin overlap $1/2$ subtract $1-p$ and divide by $p$.]
$ r=1-1/(2p), quad s=1-r^2. $
#bi[若首对触发，还剩四颗。先换签取两颗。这次分别试探 $Phi^-$、$Psi^+$ 的投影，各乘 $2(1-q)$。任一触发都得到 $Z$，最后再换一对。若都不触发，乘余项的正平方根，接着同签添两颗。][If the first test triggers, start the remaining four with a fresh pair. Now test the separate projectors onto $Phi^-$ and $Psi^+$, each scaled by $2(1-q)$. A trigger reveals $Z$. Finish with a fresh pair. Otherwise apply the positive square root of the remainder and add two on the same ticket.]
#fine[#bi[不触发概率为 $q$。这次跨轴内积没有扣减，添完后的四个元素都是 $1/(4q)$，故 $s=1-1/(8q^2)$。][The no-trigger probability is $q$. Cross-axis overlaps suffer no subtraction. After the last two spins all four entries are $1/(4q)$, so $s=1-1/(8q^2)$.]]

#sec(23,why,"只算分数就能验出优势","A strict gain using fractions alone")
#bi[分别对三条路径用第 13 节的最优读法。得到完整符号的一批可用 $s=1$，另一批与它联合估计。按路径概率加权，记 $f=f_v$。][Use §13 at each leaf. A revealed sign counts as a group with $s=1$ and can be used jointly with the other group. With $f=f_v$, average over paths.]
$ cal(B) &= p f(1-r^2,3/4) + (1-p) Q, \
  Q &= q f(1-1/(8q^2),0) + (1-q) f(1,1/2). $
#bi[用 $D_v=partial_v cal(B)$，求导时固定 $p,q$。第 14 节说明最坏风险只须查两个端点。][Let $D_v=partial_v cal(B)$ holding $p,q$ fixed. By §14 only two endpoints matter for worst-case risk.]
$ max{cal(B)-v D_v,cal(B)+(1-v)D_v}. $
#bi[取 $p=89/90$，$q=13/15$，$v=2199/4400$，两项都严格小于 $218747/10^6 < 7/32$。只用整数乘法就能比较，分数见 #data("certificate")。][Set $p=89/90$, $q=13/15$, $v=2199/4400$. Both values are strictly below $218747/10^6 < 7/32$. Compare integers directly in #data("certificate").]
#fine[#bi[这就证明了中途试探有用。离证明谁都不能再便宜一点还差一半。][This proves a benefit from looking mid-group. We still need a lower bound against every strategy.]]

#sec(24,why,"百万分之四值得追吗？","Why chase four millionths?")
#pic("gain",bi("固定第二道试探，在每个横坐标重新调 v 使风险变平。纵轴减去 7/32，再乘一百万。","Hold the second filter fixed and retune v for constant risk at each point. Subtract 7/32 and multiply by a million."))
#bi[预定三加三已非常接近极限。下面证明，在允许任意量子记忆、任意中间测量、随时用经典命令重抽的规则下，最优值严格夹在][A fixed pair of triples is very close. With arbitrary quantum memory, intermediate measurements and classical redraw decisions at every step, we will prove]
$ 0.21874561808330774107 < R_6^* \
 < 0.21874561808330774108. $
#fine[#bi[这个差距检验的是两类实验的数学边界。真实装置若没有同等级的误差控制，不能据此推荐增加操作。可跳到 #to(37) 读结论。][The gap distinguishes the mathematical limits of two experiments. It offers no hardware recommendation without comparable control of errors. Skip to #to(37) for the interpretation.]]

#sec(25,proof,"把所有中间测量装进一棵树","A tree that allows every measurement")
#bi[在每个“沿用、重抽”的历史 $h$ 下，用正算符 $F_h$ 表示走到这里的事件。它作用在已经发射的各颗上。对固定的签串，把假想的未测乘积态与它取迹，得到路径概率。#cited(4)][For each history $h$ of keep and redraw decisions, represent arrival by a positive effect $F_h$ on the emitted spins. For fixed tickets its trace against the hypothetical unmeasured product state gives the path probability.#cited(4)]
$ sum_j F_(h j)=F_h ⊗ I. $
#bi[这里先添一颗，再按下一次命令分叉。根是 1。叶子还可按最终报数细分。把内部读数合并时，所有将来用到这些读数的选择都已经算在子树里。][Append one spin, then branch by the next command. Start with 1 and refine leaves by final estimates. When internal readings are merged, their influence on later decisions is already included in the descendants.]

#bi[反过来，保留 $sqrt(F_h)$ 滤过的量子态。令 $A=F_h ⊗ I$，对分支 $j$ 施加 $sqrt(F_(h j)) A^(-1/2)$。逆只取支撑，算符模平方和在其上为单位阵，输出恰为所需的平方根滤波。][Conversely retain the state filtered by $sqrt(F_h)$. With $A=F_h ⊗ I$, use operators $sqrt(F_(h j)) A^(-1/2)$ on its support. Their squared moduli sum to the support identity and the output realises the desired square-root filter.]

#sec(26,proof,"利用对称性，删去只取一颗的分支","Symmetry removes singletons")
#bi[只求两点先验的平均下界。每一签可独立随机共轭泡利 $X,Z_0$，同签各颗用同一个。它们只换号，不换轴。全场再共同随机施加哈达玛变换，交换两轴时反转最终报数。][We need a lower bound under a symmetric two-point prior. For each ticket independently randomise by Pauli $X,Z_0$, identically on its spins. This permutes signs within axes. Also average over a global Hadamard, reversing the estimate when it swaps axes.]

#bi[树的加法条件和平均代价都不变。每批第一颗后的分叉算符同时与这颗上的 $X,Z_0$ 对易，必为 $B ⊗ I$。所以决定只用这一颗的分支，可在发射前先按前面各颗分出。][Tree constraints and average cost are preserved. Each split after a first spin commutes with both Pauli matrices on it, so has form $B ⊗ I$. The decision to use a singleton can therefore be made on the earlier spins before emission.]

#bi[在这种分支，自己补一颗 $I/2$ 即可，省下的名额最后添给一批。最后单取一颗也一样。逐次删去，必要时重新平均。][On that branch supply an independent $I/2$ locally and use the saved slot to extend a group at the end. A final singleton is equally redundant. Iterate and symmetrise again if necessary.]
#fine[#bi[也可从后往前删，每次在最后一个可能产生单颗批的地方改树。][Equivalently work backwards from the last place a singleton could occur.]]

#sec(27,proof,"第一对后，只须比较两种退路","Two ways to leave the first pair")
#bi[两颗上的 $X ⊗ X$ 和 $Z_0 ⊗ Z_0$ 有共同贝尔本征基。故第一对后的分叉对角，两个命中方向因全场交换而等权。若在此重抽，把首对完整读出来无损。][The operators $X ⊗ X$ and $Z_0 ⊗ Z_0$ share the Bell eigenbasis. The first split is diagonal in it. Global axis exchange makes the hit weights equal. On a redraw we may read the entire first pair without loss.]

#bi[于是先解一个四颗的子问题。对手仍只用 $±sqrt(v)$，但后验均值是 $mu$。空白给 $mu=0$，命中给 $mu=±v$。设剩余方差为 $V$，读一次完整轴向减少的平均方差为 $J$。][We first solve a four-spin problem. The dial still takes values $±sqrt(v)$ with posterior mean $mu$, either 0 on a blank or $±v$ on a hit. Let $V$ be remaining variance and $J$ the average reduction from learning one axis.]
$ V(mu)=v-mu^2, quad J(mu)=V(mu)^2/(1-mu^2). $
$ P_z=(1+z mu)/2, quad mu_z=(mu+z v)/(1+z mu). $
#fine[#bi[用贝叶斯公式直接得轴向概率 $P_z$ 与新均值 $mu_z$。$J=sum_z P_z (mu_z-mu)^2$。][Bayes’ rule gives the axis probability and updated mean. Then $J=sum_z P_z (mu_z-mu)^2$.]]

#sec(28,proof,"两态有重叠，恰好多花多少钱？","The exact cost of overlapping states")
#bi[设两个标签先验权重 $w,1-w$，携带纯态投影 $rho_+,rho_-$，向量内积模为 $c$。若标签已知，应报相应的条件均值 $m_+,m_-$。若只给量子态，额外的最小平方损失为][Two labels have weights $w,1-w$ and pure projectors $rho_+,rho_-$ with absolute vector overlap $c$. Knowing the label would give conditional means $m_+,m_-$. With only the quantum state, the minimum excess loss is]
$ w(1-w)c^2 (m_+-m_-)^2. $
#bi[先估标签 $±1$。令 $A=w rho_++(1-w)rho_-$，$B=w rho_+-(1-w)rho_-$。由投影的幂等性，$A B+B A=B+(2w-1)A$。故第 11 节的解为][First estimate the label $±1$. Set $A=w rho_++(1-w)rho_-$ and $B=w rho_+-(1-w)rho_-$. Idempotence gives $A B+B A=B+(2w-1)A$. Hence the solution from §11 is]
$ T=2B-(2w-1)I. $
#bi[代入 $1-tr(B T)$ 得 $4w(1-w)c^2$，再按两均值的半差缩放。标签内部的条件方差另加，因给定标签后量子态不再依赖旋钮。][The risk $1-tr(B T)$ is $4w(1-w)c^2$. Rescale by the half-difference of means. Within-label variance adds separately as the state carries no further dial information given the label.]

#sec(29,proof,"四颗的决策，缩成三个数","Four remaining spins, three variables")
#bi[余下四颗从一张新签开始。先发两颗。沿用这张签的滤波效应仍在贝尔基对角，空白保留比例为 $e$，命中保留比例为 $h_z$。设][Start the four remaining spins with a fresh pair. The effect for keeping this ticket is still Bell diagonal. Retain fractions $e$ of blanks and $h_z$ of hits. Put]
$ H_0=sum_z P_z h_z, quad q_z=(e+h_z)/2. $
#bi[沿用就补满四颗。轴 $z$ 的保留概率为 $q_z$。同轴两态恢复正交，跨轴四个内积未归一时都是 $e/4$。归一后的两个奇异值是 $e/(2 sqrt(q_+ q_-))$ 和 0。][On keeping, add two spins. Axis $z$ survives with probability $q_z$. The two signs on an axis are orthogonal again. All four unnormalised cross-axis overlaps are $e/4$. Normalised singular values are $e/(2 sqrt(q_+ q_-))$ and 0.]

#bi[将第 28 节用于两个编号，按保留后权重 $P_z q_z$ 归一再乘回总质量。沿用分支的总贡献为][Apply §28 in each sector with weights proportional to $P_z q_z$ and multiply back by the mass. The keep branch contributes]
$ sum_z P_z q_z V(mu_z)+frac(J(mu)e^2,4(e+H_0)). $
#fine[#bi[分母为零的无质量项一律按连续极限取零。][All zero-mass terms are defined by continuity.]]

#sec(30,proof,"把放弃这张签的代价加回来","Putting back the discarded branches")
#bi[剩下一对新签的风险为 $F(mu)=V(mu)-J(mu)/2$。若余下四颗固定为两对，总风险为][A last fresh pair costs $F(mu)=V(mu)-J(mu)/2$. Two fixed fresh pairs would cost]
$ R_(22)= (F(mu)+sum_z P_z F(mu_z))/2. $
#bi[给第 29 节末式加上空白重抽的 $(1-e) F(mu)/2$ 和各命中重抽的 $P_z(1-h_z) F(mu_z)/2$，化简为][Add $(1-e) F(mu)/2$ for discarded blanks and $P_z(1-h_z) F(mu_z)/2$ for each discarded hit to the keep cost of §29. This gives]
$ R_(22)+1/4 (sum_z P_z h_z J(mu_z)-J(mu) frac(e H_0,e+H_0)). $
#bi[取 $e=1$ 总不吃亏。给定 $H_0$，先把 $h_z$ 分给 $J(mu_z)$ 较小的轴。剩下一元凸函数。若 $mu=v$，在第 36 节的区间中有][Choose $e=1$. For fixed $H_0$, allocate first to the smaller $J(mu_z)$. The remaining function is convex in one variable. For $mu=v$ the interval of §36 satisfies]
$ J(mu_+)<J(v)/(1+P_+)^2<J(mu_-). $
#fine[#bi[所以 $h_+=1,h_-=0$ 最优，记其值为 $E_1$。$mu=-v$ 同值。][Hence $h_+=1,h_-=0$ is optimal. Call the value $E_1$. Symmetry covers $mu=-v$.]]

#sec(31,proof,"空白之后，第二道试探有多强？","How strong should the second test be?")
#bi[为省字记下几个费用和系数。][Abbreviate a few costs and coefficients.]
$ C=v-v^2, quad H=v^2/(1+v), quad B=f_v(1,1/2), \
 D=f_v(1,3/4), quad K=H(1-v/2). $
#bi[若 $mu=0$，两类命中等价。保留比例取相同值，令 $q=(1+H_0)/2$。第 30 节就变成][For $mu=0$ hits are equivalent. Give them the same retention and put $q=(1+H_0)/2$. The expression in §30 reduces to]
$ (1-q)B+q C+v^2/(8q). $
#bi[因 $C-B=H(1-v)/2$，在所用区间内，导数零点位于 $(1/2,1)$，正是第 22 节的第二道试探。][Since $C-B=H(1-v)/2$, the stationary point lies in $(1/2,1)$ on our interval. It gives the second test of §22.]
$ q=1/2 sqrt((1+v)/(1-v)), quad E_0=B+lambda, \
 lambda=sqrt((C-B)v^2/2). $
#fine[#bi[这里 $E_0,E_1$ 是第一对决定重抽后，四颗所能做到的最小平均风险。$lambda$ 是此证明中的常数。][Here $E_0,E_1$ are the minimum four-spin average risks after leaving the first pair. The symbol $lambda$ is local to this proof.]]

#sec(32,proof,"若首对保留下来，怎样记账？","Keeping the opening pair")
#bi[回到第一签。设分支效应为 $F$，对四种单颗向量 $phi_i$ 写出矩阵 $G_(i j)=⟨phi_i^(⊗ m)|F|phi_j^(⊗ m)⟩$。按竖正、竖负、横正、横负排列。第 26 节的对称性让四个对角元相同，记 $a$。][Return to the opening ticket. For a branch effect $F$, let $G_(i j)=⟨phi_i^(⊗ m)|F|phi_j^(⊗ m)⟩$ in vertical then horizontal order, positive sign first. By §26 the diagonals are a common mass $a$.]

#bi[奇数颗时，一次泡利变换会翻转同轴非对角元的符号，所以它为零。跨轴小块是 $b mat(1,1;1,-1)$，记 $d=sqrt(2)b$。偶数颗时，同轴非对角元同为 $w$，跨轴四项同为 $b$，记 $d=2b$。交换两轴保证实数。][For odd length a Pauli operation negates each within-axis off-diagonal, so both vanish. The cross block is $b mat(1,1;1,-1)$ with $d=sqrt(2)b$. For even length within-axis off-diagonals equal $w$ and all cross entries equal $b$. Set $d=2b$. Axis exchange ensures reality.]
#result[#bi[同一位置分叉时各矩阵相加。继续添一颗则逐项乘单颗内积，恢复 $w=0$。奇到偶保持 $d$，偶到奇把 $d$ 减半。][At a split the matrices add. On appending a spin multiply entrywise by single-spin overlaps, clearing $w$. Odd to even preserves $d$. Even to odd halves it.]]
#fine[#bi[这里 $d$ 记带符号的重叠量，与第 10 节的长度不同。][Here $d$ is a signed overlap variable, distinct from the length in §10.]]

#sec(33,proof,"第三颗处的一条切线","A tangent at spin three")
#bi[先设定切点。选小根，使得 $L+M=E_0$。][Choose the smaller root below so that $L+M=E_0$.]
$ r=1-sqrt(1-(E_0-D)/K), quad L=D-K r^2, quad M=2K r. $
#bi[若取三颗后结束第一签，余下就是一批三颗。归一后的两个重叠奇异值都为 $|d|/a$。第 13 节给这条路径按概率加权的代价][If the first group ends at three, a fresh triple remains. Both normalised overlap singular values are $|d|/a$. By §13 the weighted cost is]
$ a f_v(1-d^2/a^2,3/4)=a D+K d^2/a >=L a+M d. $
#bi[差为 $K(d-r a)^2/a$。因此凡是能让留下来的三颗满足 $d/a=r$，都能在这一行取等。][The gap is $K(d-r a)^2/a$. Any retained triple with $d/a=r$ attains equality.]

#result[#bi[但可以不在三颗时停。要把这条线用到一切策略上，必须验证继续拿到四颗甚至六颗也压不穿它。][We could keep going. To use the tangent against all strategies we must show that four or even six spins cannot undercut it.]]

#sec(34,proof,"再取一颗，会不会穿过切线？","Can another spin beat the tangent?")
#bi[第三颗后继续的部分记为 $a,d$。添到四颗，二者不变，$w=0$。分为停下换新对和一直取到六颗，用下标 4、6。对各部分记 $U_i=(a_i+w_i)/2$，则][Call the continuing portion $a,d$. On adding a fourth spin both are unchanged and $w=0$. Split into stopping for a fresh pair or continuing to six. Index these by 4 and 6, and let $U_i=(a_i+w_i)/2$. Then]
$ a_4+a_6=a, quad d_4+d_6=d, quad U_4+U_6=a/2. $
#bi[在每条轴内取和、差两方向。和方向的 Gram 小块对角为 $2U_i$，非对角为 $d_i$，故 $|d_i|<=2U_i$。差方向互相正交。第 4 支的有效 $s=1-d_4^2/(4 a_4 U_4)$。][Use sum and difference directions within each axis. The sum sector has Gram diagonals $2U_i$ and off-diagonal $d_i$, so $|d_i|<=2U_i$. Difference directions are orthogonal. Branch 4 has $s=1-d_4^2/(4 a_4 U_4)$.]
$ R_4=B a_4 + H d_4^2/(4U_4). $
#bi[第 6 支再添两颗，$w$ 清零且 $d_6$ 减半，故][Branch 6 adds two spins, clearing $w$ and halving $d_6$. Thus]
$ R_6=C a_6+v^2 d_6^2/(8a_6)>=B a_6+lambda |d_6|. $

#sec(35,proof,"把所有路径加起来","Sum the whole tree")
#bi[由 $B-L=M-lambda>0$，$a-|d_6|>=2U_4$。用 $H d_4^2/(4U_4)-M d_4>=-M^2 U_4/H$ 即得][We have $B-L=M-lambda>0$ and $a-|d_6|>=2U_4$. Complete the square using $H d_4^2/(4U_4)-M d_4>=-M^2 U_4/H$. Then]
$ R_4+R_6-L a-M d >= (2(M-lambda)-M^2/H)U_4>=0. $
#bi[首对保留的空白、命中质量分别记作 $e,h in [0,1/2]$。添第三颗时 $a=e+h$，$d=e$，因为两轴之间只共用空白方向。总风险至少为][Let retained blank and hit masses of the first pair be $e,h in [0,1/2]$. At three spins $a=e+h$ and $d=e$ since only the blank direction is shared. The total risk is at least]
$ L(e+h)+M e+(1/2-e)E_0+(1/2-h)E_1 \
 = (L+E_0)/2+(1/2-h)(E_1-L). $
#bi[最后一项非负。取 $h=1/2$，$e=r/(2(1-r))$，于是 $p=e+h$。留下的全在三颗停，放弃的按第 31 节做。所有下界同时取到。][The last term is nonnegative. Take $h=1/2$, $e=r/(2(1-r))$, hence $p=e+h$. End all retained branches at three. On blanks leaving the pair use §31. Every bound is attained.]

#sec(36,proof,"用有理数封住最后一条缝","Closing the numerical gap rigorously")
#bi[取下列闭区间。各常数按第 30 至 33、35 节写成 $v$ 的函数。求斜率仍先固定两道试探，取完偏导再代回。][Use the closed interval below. Evaluate the constants from §§30–33 and 35 as functions of $v$. Differentiate with filters held fixed before substituting those functions.]
$ 0.4997637961954095273114132 <= v \
 <= 0.4997637961954095273114134. $
#bi[#src("intervals") 用有理数包住四则运算，以整数平方根给根号作宽 $10^(-52)$ 的端点包围。斜率 $D_v$ 左端为正，右端为负。连续性给出零点，无须假定唯一。][#src("intervals") encloses arithmetic by rationals and radicals by integer square roots with endpoint width $10^(-52)$. The slope $D_v$ is positive on the left and negative on the right. Continuity gives a zero. Uniqueness is unnecessary.]
#tab((2.05fr,1fr),bi("全区间内核查的量","Throughout the interval"),bi("严格下界","Strict lower bound"),[$E_1-L$],[0.0059],[$M-lambda$],[0.051],[$2(M-lambda)-M^2/H$],[0.011])
#bi[连同第 30 节的夹逼和 $1/2<p,q<1$，见 #data("enclosures")。在零点，达到下界的策略风险恒定。取该表对 $(L+E_0)/2$ 的外包围，即得第 24 节。][See #data("enclosures") for §30 and $1/2<p,q<1$ as well. At a zero the attaining strategy has constant risk. The enclosure of $(L+E_0)/2$ proves §24.]

#sec(37,further,"下界能不能替我选实验？","Can a lower bound choose an experiment?")
#bi[现在手里有四个都很精确的数。把它们混称为“六次经验的不确定性”会立刻出错。][We now have four precise numbers. Lumping them together as the uncertainty of six experiences would immediately mislead us.]
#tab((2.15fr,1fr),bi("六次发射，估同一旋钮","Same dial, six emissions"),bi("最坏风险","Minimax risk"),
bi("每次重抽","Fresh each time"),[1],
bi("每批开始前定好长度","Choose length before each draw"),[0.218750000],
bi("随时可重抽，自旋","Redraw anytime, spins"),[0.218745618],
bi("随时可重抽，纸条","Redraw anytime, slips"),[0.196131074])
#bi[假设要求风险不超过 $0.21$。单颗的平均自旋、预定分批的信息上界和原先六次的最优风险，都不足以告诉我该租哪台机器。加上能否识别该停的时刻，答案才分开。][Suppose the target is risk at most $0.21$. The one-emission law’s lack of dial dependence, the fixed-group information bound and the original six-slot optimum all fail to say which device to rent. The ability to recognise completion separates them.]

#result[#bi[一个下界足以否决不可能的要求。要肯定可行，要么拿出策略，要么证明这个界可以达到。][One lower bound can rule a task out. To establish feasibility we must exhibit a strategy or prove the bound attainable.]]

#sec(38,further,"把误差倒过来，数一数要几次","Invert the error to count the trials")
#bi[把最坏均方误差压到 $0.21$，两台设备各要付几次钱？都准随时换签。][For worst-case MSE at most $0.21$, how many emissions do we buy? Both devices may redraw at any time.]

#bi[*纸条要六次。* 五次时，第 20 节的规则读全 $0,1,2$ 张签的序列数依次为 $2,14,16$。取第 8 节 $lambda=1$ 的贝塔先验，$E theta^2=1/2$。最优平均风险为][*Six slips.* In five slots the completion counts $0,1,2$ occur on $2,14,16$ paths under §20. For the beta prior of §8 with $lambda=1$, $E theta^2=1/2$. The optimal average risk is]
$ E frac(1,2(K+1))=43/192>0.21. $
#bi[给六次，取 $lambda=23/20$，第 8 节公式在 $theta^2=0,1$ 两端都低于 $0.197$。][With six slots take $lambda=23/20$. Both endpoint risks of §8 are below $0.197$.]

#bi[*自旋要七颗。* 第 24 节已排除六颗。让第一签发三颗，第二签发四颗。取 $v=47/100$，第 14 节的直线在两端较大的值为][*Seven spins.* Section 24 rules out six. Use groups of three and four with $v=47/100$. The larger endpoint of the line from §14 is]
$ 6728461/32928000<0.205. $
#fine[#bi[给更多名额总能忽略尾项。这里只求跨过指定门槛的最小预算，不必先解出七颗的精确最优风险。][Extra emissions can be ignored. The minimum budget for this target does not require solving the exact seven-spin optimum.]]

#sec(39,further,"同一批数据里，有三种先后","Three senses of coming before")
#bi[机器的签在测量之前，因果上先发生。它的概率可以是我想从数据中估的对象。第 8 节和第 36 节用的先验是我给竞争者出的考卷。预算与按法一变，考卷也可以变。][The machine’s ticket comes before the measurement in time. Its law can be what I wish to estimate. By contrast, the priors in §§8 and 36 are tests set for every competing estimator. A new budget or control can change the test.]

#bi[还有一层更难。是什么让我把两次读数当成对同一旋钮的证据？这一步依赖仪器身份、抽样规则、计时顺序，以及读完以后还能怎样操作。康德区分知识从经验开始和知识源自经验。这个小实验只处理后一问里可以形式化的一部分。#cited(1)][A harder issue is what licenses treating two readings as evidence about the same dial. It takes apparatus identity, sampling rules, time order and specified interventions. Kant distinguishes knowledge beginning with experience from its arising out of experience. Our experiment formalises only part of the question.#cited(1)]

#bi[如果不把这些条件全写死，只知道盒子三种读法各能做到多准，能不能逼出盒子内部的必要结构？下一篇从 $U,V,U V$ 这三个问题出发。][If some conditions are left open, can three optimal reading errors force structure inside the device? The next essay asks about $U,V,U V$.]
#fine[#bi[续读 #book2 。问不同场合能否共用一个模型，见 #book3 。][Continue with #book2. For compatibility across experiments see #book3.]]

#sec(40,refs,"从哪一行开始复算？","Where to start checking")
#bi[先 #lab，改第一道试探，观察最坏风险在 $7/32$ 下方只停留很窄一段。若要自己算，先看 #data("six") 和 #data("certificate") 的分数，再看 #data("filters") 的参数。][First #lab and move the first filter. The risk stays below $7/32$ over a narrow range. For a pencil check use the fractions in #data("six") and #data("certificate"), then the parameters in #data("filters").]

#bi[#src("source") 从两种分组公式计算，#src("matrix_check") 另从四个原始态构造六颗的矩阵，在滤波后检验风险。#src("intervals") 核对所有用于夹逼的根号和符号。数值检查不能代替第 25 至 35 节对所有策略的论证。][#src("source") works from the group formulae. #src("matrix_check") independently builds six-spin matrices from the four input states and checks risks after filtering. #src("intervals") encloses the radicals and signs. No numerical check replaces the argument over all policies in §§25–35.]
#result[#bi[这里给的是限定源、限定经典控制和平方损失下的推导。没有假定任意 $N$ 的中途重抽也达到同一个渐近常数，没有讨论把“重抽”和“沿用”做相干叠加的另一台机器。][The derivation assumes this source, classical control and squared loss. We have not assumed the same asymptotic constant for adaptive redraws at general $N$, or allowed a coherent superposition of keeping and redrawing.]]
#fine[#readme #h(1fr) #src("check")]

#sec(41,refs,"哪些想法可以往前追？","Sources and scope")
#ref(1,"Immanuel Kant.","Critique of Pure Reason, B1–2.","https://www.cambridge.org/core/books/abs/critique-of-pure-reason/introduction-as-in-the-second-edition/3A5B11F648925E1FB86C32D1138D42CD",bi("第二版导言。借用问题的方向。本文的先验分布和可操作条件另有定义。","Introduction to the second edition. Our distributions and operational assumptions have their own definitions."))
#ref(2,"J. I. de Vicente et al.","Estimation of quantum finite mixtures.","https://arxiv.org/abs/0910.1525",bi("有限混合量子态的权重估计。这里一张签可以影响多次发射。","Estimation of mixing weights. Our ticket can govern several emissions."))
#ref(3,"M. Tsang.","Operational meanings of a generalized conditional expectation in quantum metrology.","https://arxiv.org/abs/2212.13162",bi("参看第 4 节的量子贝叶斯估计与 Personick 方程。本文第 11 节直接配方。","See §4 on quantum Bayesian estimation and Personick’s equation. Section 11 derives the square completion here."))
#ref(4,"G. Chiribella, G. M. D’Ariano & P. Perinotti.","Theoretical framework for quantum networks.","https://arxiv.org/abs/0904.4483",bi("有记忆的因果量子操作。本文只需要经典重抽树，另给了实现证明。","Causal operations with memory. Here the classical redraw tree has its own realisation proof."))
#fine[#bi[文中六颗的优化和纸条对照在这里逐步推导。没有做优先权认定。][The six-spin optimisation and the slip comparison are worked out here. No priority claim is intended.]]
