#import "theme.typ": *
#let name=bi("我真的把同一个实验做了两次吗？","Did I really do the same experiment twice?")
#show: layout.with(name,bi("同一个实验    /    两次制备","THE SAME EXPERIMENT    /    TWO PREPARATIONS"),bi("从成对损失到六维量子制备的共同解释与最少试次","From paired losses to the cost of testing a common preparation in dimension six"))
#let ask=bi("两次有什么特别","WHY TWO?")
#let physics=bi("拿到的是两颗粒子","A PAIR OF SYSTEMS")
#let how=bi("只留下三个读数","THREE POSSIBLE READINGS")
#let local=bi("换一台仪器能省吗","CAN ANOTHER METER SAVE MORE?")
#let cost=bi("把记忆换成试次","THE PRICE OF MEMORY")
#let last=bi("什么能被彻底排除","WHAT CAN BE RULED OUT?")
#let tr=math.op("Tr")
#let E=math.bb("E")
#let w3=url(files+"world-"+bi("zh","en")+".pdf","第三篇","Part III")
#let w1=url(files+"paper-"+bi("zh","en")+".pdf","第一篇","Part I")
#txt(bi("物理随笔     /     不确定性的下界     Ⅳ","PHYSICS NOTES     /     LIMITS TO KNOWLEDGE     IV"),c:teal,b:true,sz:10pt)
#v(14pt)
#title("我真的把同一个实验\n做了两次吗？","Did I really do the same\nexperiment twice?")
#v(7pt)
#bi[实验员说，他刚才把同一个态独立制备了两次。我收到了两颗粒子。只看第一颗，他说得通。只看第二颗，也说得通。][The experimenter says he made two independent preparations of the same state. I receive two particles. Looking at the first, I could believe him. Looking at the second, I still could.]
#pic("twins",bi("两种抽签办法。行是第一张签，列是第二张。签号指定六个正交态之一。签和基底都不交给我。","Rows and columns are the two labels, each specifying one of six orthogonal states. I receive neither the labels nor the basis."))
#bi[两颗放在一起，竟能追问这句话本身。甚至可以算出，如果第二颗到达以前只能留一个量子比特，要付多少代价。][Taken together they let me question the claim itself. I can even price the restriction of keeping just one qubit until the next particle arrives.]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("理想实验与整数复算    ·    未经同行评议","IDEAL EXPERIMENTS AND INTEGER CHECKS    ·    NOT PEER REVIEWED"))

#sec(1,ask,"上次我把什么当成天经地义？","What did I take for granted?")
#bi[实验每重复一次，关于世界的经验就多了一点。说这句话时，我偷偷把三件事捆在了一起。][I assumed I gained a little more experience of the world each time I repeated an experiment. In doing so I had bundled together three claims.]

#bi[一条规律可以再次使用。给定它，两次记录彼此独立。我能把第一次的某些东西留到第二次，再决定问什么。][One law can be used again. Given that law the records are independent. Something from the first round survives long enough for me to decide what to ask of the second.]

#result[#bi[如果连“重复”也是一种物理假设，能不能把它从推理的前提，挪到实验的被告席上？][If repetition is a physical assumption, can it move from the premises of an argument to the claim on trial?]]

#bi[先把它当真。只要允许独立重复两次，就能从一族平均损失下界恢复一大类可行性问题。然后把它松开，算出怎样检验它。][First grant the assumption. With pairs of independent draws, lower bounds on mean losses settle a broad class of feasibility questions. Then release it and work out how to test it.]
#fine[#bi[一般结论读到 #to(6)。粒子从 #to(7) 出场。具体试次见 #to(23)，零误报见 #to(27)。][For the general result see §§2–6. The particles arrive in §7. See §23 for trial counts and §27 for zero false alarms.]]

#sec(2,ask,"一次测量为什么有时永远不够？","Why a single observation can fail")
#bi[桌上有两种硬币，正面概率是 $1/4$ 或 $3/4$。实验报告声称是 $1/2$。任给正反面两个分数，报告的平均分总是两种硬币平均分的中点。它能通过所有单次平均分下界。][A coin must give heads with probability $1/4$ or $3/4$. A report claims $1/2$. Assign any scores to heads and tails. The reported mean always lies halfway between the two possible means. It passes every one-flip lower bound.]
#pic("curve",bi("若先随机挑一枚再连抛，两次相同的概率是 5/8。公平硬币只给 1/2。","Choose either biased coin once and flip it twice. A match has probability 5/8. A fair coin gives only 1/2."))
#bi[这就是 #w3 第 5 节的缺口。单次分数只能看见闭凸包。多读一次，恰好能让概率的平方出场。][This is the gap in §5 of #w3. One-flip scores see only the closed convex hull. A second reading brings in the square of a probability.]

#sec(3,ask,"把猜想写成一个等式","An equation for the conjecture")
#bi[读数有有限种。$K$ 是非空闭的候选概率律集合，$p$ 是报告声称的规律。给同一个 $q$ 下两次独立读数 $i,j$ 规定损失][There are finitely many outcomes. Let $K$ be a nonempty closed family of possible laws and $p$ a reported law. For two independent readings $i,j$ under one law $q$ define the loss]
$ f_p(i,j) = (1+bold(1)_(i=j)-p_i-p_j)/2. $
#bi[相同时得 $1-p_i$，不同时得 $(1-p_i-p_j)/2$，都在零与一之间。相同的概率是 $sum_i q_i^2$，另两项的期望各为 $sum_i q_i p_i$。配平方得][A match gives $1-p_i$. Otherwise the score is $(1-p_i-p_j)/2$. Both lie in the unit interval. Matches have probability $sum_i q_i^2$ and each subtracted term has mean $sum_i q_i p_i$. Completing the square gives]
$ min_(q in K) E_(q⊗q) f_p - E_(p⊗p) f_p \
 = 1/2 min_(q in K) sum_i (q_i-p_i)^2. $
#result[#bi[右边为零，当且仅当 $p in K$。不必允许候选之间掷硬币混合。两次足以得到完备判据，一次一般做不到。][The right side vanishes exactly when $p in K$. No mixing of candidates is required. Two draws suffice for a complete criterion. One draw can fail.]]
#fine[#bi[给每一份报告设计一个分数。说的是知道平均分。看一对样本远远不够。平方距离和成对统计量的背景见 #cited(1)。][The score depends on the report. Knowing its expectation is very different from seeing one pair. For related paired statistics see #cited(1).]]

#sec(4,ask,"很多种实验能否共用一个世界？","One world for many experiments")
#bi[设候选世界的集合 $W$ 非空紧致。每种实验 $s$ 都有有限种读数，世界 $w$ 给出连续依赖于它的分布 $q_s(w)$。为每项列出要求 $p_s$。如果没有一个世界全部满足，那么][Let the candidate worlds $W$ be nonempty and compact. Each experiment $s$ has finitely many outcomes with law $q_s(w)$ continuous in the world $w$. Specify a target $p_s$ for each. If no world meets them all, then]
#result[#bi[存在一张有限题单。均匀抽其中一题，按同一规律独立做两遍。对这个随机实验，只用一个平均损失下界就能揭露冲突。][There is a finite list. Pick one question uniformly and repeat it independently under the same law. A single mean loss bound for this random experiment exposes the conflict.]]

#bi[证明很短。各开集 $ {w:q_s(w) != p_s}$ 覆盖 $W$。取有限子覆盖 $F$，抽到 $s$ 就按上页计分。扣掉目标平均分以后，最低平均分差为][The open sets $ {w:q_s(w) != p_s}$ cover $W$. Take a finite subcover $F$ and score question $s$ as on the previous page. The lowest excess mean over the target is]
$ min_(w in W) 1/(2 |F|) sum_(s in F) norm(q_s(w)-p_s)^2 > 0. $
#fine[#bi[连续函数在紧致集上取得最小值，且无处为零。抽题得独立于世界。若看完题才挑世界，结论就变了。][The continuous function attains its minimum and never vanishes. The setting must be independent of the world. Choosing the world after seeing it changes the claim.]]

#sec(5,ask,"知道存在分差，还要等多久？","How long until the gap is visible?")
#bi[设上页的分差至少 $g>0$。固定一个世界。独立做 $n$ 对，在报告平均分与候选最低分的中点划线。每对得分在 $[0,1]$，方差至多 $1/4$。由切比雪夫不等式，每种判错概率至多][Suppose the gap is at least $g>0$. Hold the world fixed. Take $n$ independent pairs and cut halfway between the target mean and the candidate floor. Each score lies in $[0,1]$ with variance at most $1/4$. Chebyshev bounds either error by]
$ frac(1/(4 n), (g/2)^2) = frac(1,n g^2). $
#bi[例如两种硬币和公平硬币，直接罚“两次相同”能取 $g=1/8$。要让两种错误都不超过 5%，上式给 1280 对。这个保守估计不声称最省。][In the coin example, scoring a match directly gives $g=1/8$. At 5% per error this bound gives 1,280 pairs. It is conservative.]

#bi[若 $p$ 是从有限数据猜出来的，原来的检验只针对这个猜想。还得用新的记录，或把估计 $p$ 的不确定性一起算进去。][A fitted $p$ defines one conjecture. To check it, use fresh data or also account for the uncertainty in the fit.]
#fine[#bi[一个合适的分数可以很难找到。这里没有给寻找题单或求最小值的计算成本，也没有解决一般的计算复杂性问题。][A suitable score can be hard to find. This bound prices neither finding the list nor computing the minimum. It settles no general complexity question.]]

#sec(6,ask,"最容易漏掉的，是式子里的乘号","The assumption inside the product")
#bi[如果每次边缘分布都是 $q$，两次的联合律却为 $J$，第 3 节计分差多出一项][If each marginal is $q$ but the joint law is $J$, one extra term appears in the score gap from §3.]
$ E_J f_p - E_(p⊗p) f_p \
 = 1/2 norm(q-p)^2 + 1/2 sum_i (J_(i i)-q_i^2). $
#bi[一枚硬币每次正面的概率都是 $3/4$。独立掷两次相同的概率应是 $5/8$。改让两次的概率表为][Both readings have heads probability $3/4$. Independence would give match probability $5/8$. Now take the joint table]
$ J=mat(1/2,1/4;1/4,0). $
#bi[相同概率变成 $1/2$。对公平硬币的报告，负相关把平方距离项精确抵消。单看这一个分数，候选又躲过去了。][A match now has probability $1/2$. Against a fair-coin report, negative dependence cancels the squared distance exactly. This one score has lost its power.]
#result[#bi[重复两次之所以有用，是因为我向世界索取了额外的承诺。下面就让世界为这个承诺接受检验。][Repetition helped because I asked the world for an extra commitment. Now put that commitment on trial.]]

#sec(7,physics,"在量子实验里，哪一个量也会平方？","Which quantum quantity gets squared?")
#bi[两颗粒子都在 $d$ 维空间，$d>=2$。交换算符 $S$ 把 $a⊗b$ 换成 $b⊗a$。它是厄米的，满足 $S^2=I$，测量只会得到 $+1$ 或 $-1$。][Both particles have dimension $d>=2$. The swap $S$ sends $a⊗b$ to $b⊗a$. Since it is Hermitian and $S^2=I$, measuring it gives $+1$ or $-1$.]
$ tr(S(rho⊗sigma))=sum_(i,j)rho_(i j)sigma_(j i)=tr(rho sigma). $
#bi[如果两颗是同一密度矩阵的独立制备，交换平均值 $s$ 就是纯度。把本征值 $lambda_i$ 的和为一代进去，得到][For independent preparations of the same density matrix, the mean swap $s$ equals purity. The eigenvalues $lambda_i$ sum to one, so]
$ s=tr(rho^2)=1/d+sum_i (lambda_i-1/d)^2. $
#result[#bi[哪怕每一对都重选 $rho$，只要一对内部遵守这个承诺，条件平均值就不可能低于 $1/d$。][Even if $rho$ changes from pair to pair, the within-pair promise forces the conditional mean to be at least $1/d$.]]
#fine[#bi[每对都按已知配方制备，不需要复制未知量子态。交换测量与纯度见 #cited(2)。][A known recipe prepares both systems. No cloning of an unknown state is needed. For swap measurements and purity see #cited(2).]]

#sec(8,physics,"连一开始的等式也能搬过来","The full square works here too")
#bi[给定本征值为 $lambda_i$ 的目标态 $sigma$，把第 3 节的计分表换成一次二元测量的一个测量项][Given a proposed state $sigma$ with eigenvalues $lambda_i$, replace the scoring table of §3 by an effect of a binary measurement.]
$ M= (2I+S-sigma⊗I-I⊗sigma)/3. $
#bi[在 $sigma$ 的本征基里，交换与后两项之和对易。标签相同的方向，分子本征值是 $3-2lambda_i$。标签不同的对称与反对称方向给 $2±1-lambda_i-lambda_j$。都在零到三之间，故 $0<=M<=I$。][In the eigenbasis of $sigma$, swap commutes with the sum of the last two terms. On a repeated label the numerator has eigenvalue $3-2lambda_i$. For distinct labels its symmetric and antisymmetric eigenvalues are $2±1-lambda_i-lambda_j$. All lie between zero and three. Hence $0<=M<=I$.]
$ tr(M(rho⊗rho-sigma⊗sigma))=frac(tr((rho-sigma)^2),3). $
#bi[所以在任意非空闭的有限维候选态集合上取最低概率，也能判断一份目标态能否实现。][Minimising this probability over any nonempty closed family of states in fixed finite dimension decides feasibility of the target.]
#fine[#bi[这里按完整的联合测量算账。若两颗不能同时放在手边，要看后面允许多少记忆。][This calculation allows a full joint measurement. What if I cannot hold both particles at once?]]

#sec(9,physics,"同一边缘，两个完全相反的故事","Identical marginals, different stories")
#bi[回到封面。第一台机器独立抽两次，每次发出六个基向量中的一个。联合态是 $(I/6)⊗(I/6)$，有 $s=1/6$。第二台先抽一张，下一张从剩下五张里抽。单独看任一颗，依然是 $I/6$。][The first machine draws twice independently from six basis vectors. The pair is $(I/6)⊗(I/6)$ with $s=1/6$. The second draws one label then chooses from the remaining five. Each individual system is still $I/6$.]

#bi[第二台每次发出的两个向量正交，交换期望为内积模方，恒为零。它不可能是任何一组“同一状态独立发两次”的混合。][The two vectors from the second machine are orthogonal. The swap expectation is their squared overlap, always zero. No mixture of independent preparations of a common state gives this.]
#result[#bi[两台机器都只需要抽签。违反 $s>=1/6$，连纠缠都不需要。两份经验冲突的是那句关于制备的承诺。][Both machines need only classical draws. Violating $s>=1/6$ needs no entanglement. The conflict concerns a promise about preparation.]]
#fine[#bi[不放回抽样的负相关，是这个量子例子中最朴素的一步。一次测到 $-1$ 并不意味着平均值为负。][Sampling without replacement supplies negative dependence. One reading of $-1$ does not imply a negative mean.]]

#sec(10,physics,"规定哪些东西不许暗中保留","What may the observer keep?")
#bi[*甲* 每对都按 $rho⊗rho$ 制备，可随机选态。*乙* 每对发两个正交纯态，也可随机选。两边都能依过去改变配方，必须在本对的私有随机选择之前确定联合态。两颗之间不向源回信。][*A* supplies $rho⊗rho$, allowing mixtures. *B* supplies two orthogonal pure states, also allowing mixtures. Recipes may depend on the past. The pair state must be fixed before the observer’s private random choices for that pair. There is no feedback to the source between arrivals.]

#bi[给定过去，无跨对量子关联。第一颗到了，仪器可做任意操作，留下任意经典记录和至多 $r$ 维的量子系统。第二颗到了，两者随便合测。下一对开始前，量子记忆清空。][Conditional on the past there are no quantum correlations across pairs. Process the first arrival arbitrarily. Keep any classical record and a quantum system of dimension at most $r$. Measure it jointly with the second. Before the next pair all quantum memory is reset.]

#result[#bi[给定对数 $n$，最后可随机判决。要求把甲判成乙、把乙判成甲的最坏概率各不超过 5%。最小的 $n$ 是多少？][After a fixed number $n$ of pairs allow a randomised verdict. Each worst-case error must be at most 5%. What is the least $n$?]]
#fine[#bi[$1<=r<=d$。不另给预共享的纠缠、旁路信息或可回读的量子辅助系统。此处 $r$ 数维数，$r=2$ 才是一量子比特。][Here $1<=r<=d$. No extra entanglement, side channel or persistent quantum ancilla is available. One qubit means $r=2$.]]

#sec(11,how,"先把第一颗藏进一个子空间","Storing the first arrival")
#bi[私下挑一组正交基。对每个 $r$ 元子集 $J$，记相应投影为 $P_J$。第一步以 $P_J/sqrt(h)$ 为操作元，其中 $h=binom(d-1,r-1)$。每个方向被算了 $h$ 次，所有操作的概率之和为一。][Choose a private orthonormal basis. For each size-$r$ subset $J$ take its projector $P_J$. Use Kraus operators $P_J/sqrt(h)$ with $h=binom(d-1,r-1)$. Each direction occurs $h$ times, so the probabilities sum to one.]
#pic("subset",bi("六维中一次可能的结果。只读子集编号，保留其中的叠加。第二颗若也在里面，测两颗的交换符号。","One possible subset in dimension six. Read its label but preserve superpositions within it. If the second system also lands inside, measure swap."))
#bi[在外面记 0，在里面记 $+$ 或 $-$。投影后把子空间等距搬进 $r$ 维即可。$r$ 无须整除 $d$。][Record 0 outside and $+$ or $-$ inside. Store the projected state isometrically in dimension $r$. Divisibility is unnecessary.]
#fine[#bi[已有按块测交换的方案，见 #cited(3)。这里保留三种结果，并允许子集重叠。][For a related block measurement see #cited(3). We retain all three outcomes and allow overlapping subsets.]]

#sec(12,how,"六维只用八组方向","Eight bases in dimension six")
#bi[用 Roy 和 Scott 的构造。#cited(4) 以 $1/7$ 的概率选标准基。否则从七个矩阵中均匀选一个，取它的列为基。$j,k=0,…,5$，$m=0,…,6$。][Use a construction of Roy and Scott.#cited(4) Choose the standard basis with probability $1/7$. Otherwise take the columns of one of seven equally likely matrices. Here $j,k=0,…,5$ and $m=0,…,6$.]
$ U_(j k)^((m))=1/sqrt(6) exp(2 pi "i"(j k/6 + m a_j/7)), \
 a=(1,3,2,6,4,5). $
#bi[每个正交基相当于给傅里叶矩阵各行乘相位。将每列的投影记作 $P_k$，令 $D=sum_k P_k⊗P_k$。关键是][These are Fourier bases with row phases. For the column projectors $P_k$ put $D=sum_k P_k⊗P_k$. The key identity is]
$ E D=(I+S)/7. $
#bi[对矩阵元 $(i,j),(l,h)$，求和消相位要求 $i+j equiv l+h$ 模 6，$a_i+a_j equiv a_l+a_h$ 模 7。因 $a_j=3^j$ 模 7，两对在模 7 下的乘积也相等。所以它们是同一二次方程的两根，指标对只差次序。][For entry $(i,j),(l,h)$ the sums require equal index sums modulo 6 and equal sums of the $a$ labels modulo 7. Since $a_j=3^j$ modulo 7, their products agree too. They are roots of the same quadratic, so the unordered pairs coincide.]
#fine[#bi[此时七组的条件平均为 $1/6$。四指标全同的项再由标准基补一次。][Surviving entries average to $1/6$ on the seven bases. The standard basis adds an extra contribution when all four indices coincide.]]

#sec(13,how,"任意维数也不需要连续转动","A finite choice in every dimension")
#bi[一般的 $d$，以 $1/(d+1)$ 选标准基。否则在 $d$ 阶傅里叶矩阵各行独立乘上均匀的三次单位根。][For general $d$ choose the standard basis with probability $1/(d+1)$. Otherwise multiply the rows of the Fourier matrix independently by uniform cube roots of unity.]

#bi[每一个行标在左边和右边各出现零到两次。相位平均不为零，要求两边次数之差是三的倍数，只能相等。于是仍只留下次序可交换的指标对。][A row index occurs zero to two times on either side. A surviving phase requires counts differing by a multiple of three, hence equal. Again only identical unordered pairs survive.]

#bi[设标准基的同标投影为 $D_0$。平坦基中每个保留项为 $d/d^2$。全同的指标只能算一次。于是][Write $D_0$ for the same-label projector in the standard basis. Each surviving flat-basis entry is $d/d^2$. A repeated index must be counted only once. Hence]
$ E D = D_0/(d+1)+d/(d+1) (I+S-D_0)/d \
 = (I+S)/(d+1). $
#result[#bi[后面的推导只用到这个二阶平均。维数六时，第 12 节大大减少了要设置的方向。][Only this second moment is needed. In dimension six, §12 greatly reduces the number of bases.]]

#sec(14,how,"算出三盏灯分别多常亮","The three probabilities")
#bi[给定基，两颗落入同一选中子集的测量项是 $C=1/h sum_J (P_J⊗P_J)$。同标必在一起，异标系数为 $u=(r-1)/(d-1)$，故 $C=u I+(1-u)D$。][For a fixed basis the effect for both systems inside the chosen subset is $C=1/h sum_J (P_J⊗P_J)$. Equal labels stay together, distinct labels have coefficient $u=(r-1)/(d-1)$. Thus $C=u I+(1-u)D$.]

#bi[令 $Pi_±=(I±S)/2$。分别乘上交换投影，再用前页的平均，得到][Put $Pi_±=(I±S)/2$. Multiply by the corresponding projectors and average as on the preceding page.]
$ E(C Pi_±) = (r±1)/(d±1) Pi_±. $
#bi[任意一对的联合态记作 $omega$。取 $s=tr(S omega)$。消去内部的选基记录，只保留三盏灯之一，概率恰为][For any pair state $omega$ take $s=tr(S omega)$. Discard the private basis label and keep just one of the three lights. Their probabilities are exactly]
$ p_±(s) = frac((r±1)(1±s),2(d±1)), \
 p_0(s)=frac((d-r)(d-s),d^2-1). $
#fine[#bi[两端很好认。$r=1$ 时只有经典的同标、异标。$r=d$ 时就是完整的交换测量。][The endpoints are familiar. At $r=1$ there is a classical match or mismatch. At $r=d$ this is the full swap measurement.]]

#sec(15,how,"第一颗只留一个量子比特","Keeping one qubit")
#pic("swaps",bi("六维、存二维。甲只能在 1/6 及其右边，乙在 0。横轴是交换期望，不是每次的读数。","Dimension six, storage two. A requires at least 1/6. B is at zero. The horizontal axis is an expectation."))
#tab((1.8fr,1fr,1fr,1fr),bi("制备","Preparation"),[$+$],[$0$],[$-$],
  bi("甲的边界","Edge of A"),[$1/4$],[$2/3$],[$1/12$],
  bi("乙","B"),[$3/14$],[$24/35$],[$1/10$])
#bi[两行最明显的差别在第一列。可是后两列的比值不一样，把它们并为一类会丢掉信息。][The most visible difference is in the first column. The last two columns have different likelihood ratios. Merging them loses information.]
#fine[#bi[现在有了一台能用的仪器。要证明最少需要多少对，还得对任何可能设计的仪器给出下界。][This is one feasible instrument. A minimum trial count needs a lower bound covering every possible one.]]

#sec(16,local,"给任何仪器准备一对难题","A hard instance for every meter")
#bi[要限制最好的仪器，可以让制备者也用第 12 或 13 节的随机基。乙在其中均匀取两个不同标签。甲直接发两个最大混合态。两边各自每对都独立重来。][To challenge even the best observer, let B draw a basis by §12 or §13 and take two distinct labels uniformly. A simply sends two maximally mixed states. Both repeat independently across pairs.]
$ omega_0=frac(I-E D,d(d-1)), quad omega_(1/d)=I/d^2. $
#bi[下标是交换平均值。若改在随机基里均匀抽同一标签发两颗，还能得到 $omega_1=E D/d$。这三态都只含 $I$ 和 $S$ 两项。一般地，由 $tr omega_s=1$ 和 $tr(S omega_s)=s$ 解得][Subscripts denote mean swap. Sending the same uniformly drawn basis label twice gives $omega_1=E D/d$. All three states are combinations of $I$ and $S$. More generally the two trace constraints give]
$ omega_s=frac((d-s)I+(d s-1)S,d(d^2-1)). $
#bi[在 $[1/d,1]$ 内混合后两态，就能实现整段。对只含 $I,S$ 的联合态，$s>=1/d$ 因而也是甲可实现的充分条件。][Mixing the last two preparations gives every $s$ in $[1/d,1]$. For pair states in this span, $s>=1/d$ is therefore also sufficient for A.]
#fine[#bi[这些是共同旋转下不变的态。一般的联合态还要检查别的信息。][These states are invariant under joint rotations. General pair states require further checks.]]

#sec(17,local,"一台任意复杂的仪器要报哪些账？","Accounting for a general instrument")
#bi[把一对的完整输出记作 $y$，测量项为 $M_y$，相加为单位阵。仪器可以把私有随机数、第一颗的记录和末次测量都报出来。在上页这族态上，只须记两个实数][Write $y$ for a complete outcome with effect $M_y$. Effects sum to the identity. Even private random choices, first-stage records and final readings can be reported. On the preceding family only two numbers per outcome matter.]
$ t_y=tr M_y, quad z_y=tr(S M_y), \
 Pr_s(y)=frac((d-s)t_y+(d s-1)z_y,d(d^2-1)). $
#bi[因此 $t_y>=|z_y|$，$sum t_y=d^2$，$sum z_y=d$。还少了唯一用到记忆容量的一步。][We have $t_y>=|z_y|$, $sum t_y=d^2$ and $sum z_y=d$. Only one more inequality is needed. It is where memory enters.]
#result[$ sum_y |z_y|<=d r. $]
#fine[#bi[先按有限输出写。一般经典记录可用测量项的迹作支配测度，将求和换成积分。第一步也可对量子操作的乔伊矩阵用相同办法取密度，逐点分解为操作元。][For general classical outputs replace sums by integrals against the trace measure of the effects. At stage one use the trace measure of the Choi matrices and decompose their positive densities into Kraus operators pointwise.]]

#sec(18,local,"容量怎样进入一个不等式？","Where the storage limit enters")
#bi[把第一步细分到单个操作元 $A$，满足 $sum_A A^dagger A=I$。合并标签只会让绝对值之和变小。给定标签，把交换算符送过这一步][Refine the first stage into Kraus operators $A$ with $sum_A A^dagger A=I$. Merging labels cannot increase the sum of absolute values. Pass the swap operator through this branch.]
$ H_A=(A⊗I) S (A^dagger⊗I). $
#bi[第二步任意测量 $B_y$ 给的贡献满足 $sum_y |tr(B_y H_A)|<=tr |H_A|$。把 $H_A$ 的正负部分分开求和即可。][For any second measurement $B_y$, $sum_y |tr(B_y H_A)|<=tr |H_A|$. Sum its contributions from the positive and negative parts separately.]

#bi[写 $A$ 的非零奇异值为 $a_i$。用左右奇异向量作基，$H_A$ 将第 $i,j$ 项送到第 $j,i$ 项，系数 $a_i a_j$。所以][Write the nonzero singular values of $A$ as $a_i$. In the left and right singular bases, $H_A$ swaps indices $i,j$ with coefficient $a_i a_j$. Thus]
$ tr |H_A|=(sum_i a_i)^2<=r tr(A^dagger A). $
#result[#bi[各分支相加就得 $d r$。这里限制的是第一颗留下的量子系统的秩，经典标签数可以任意大。][Summing gives $d r$. The rank of the retained quantum system is limited. The number of classical labels is free.]]

#sec(19,local,"给每个输出分三份","Splitting every reading three ways")
#bi[把第 14 节仪器的三盏灯也按第 17 节记账。每一列先写迹 $t$，再写带号的 $z$。][Apply the same bookkeeping to the three lights of §14. The first row gives trace and the second gives signed trace.]
#tab((.6fr,1fr,1fr,1fr),[],[$+$],[$0$],[$-$],[$t$],[$d(r+1)/2$],[$d(d-r)$],[$d(r-1)/2$],[$z$],[$d(r+1)/2$],[$0$],[$-d(r-1)/2$])
#bi[对任意仪器，令 $L=sum_y |z_y|$。先把 $z_y$ 的正、负部分分给两端，剩下的迹可以平分一些给两端，余下交给中央。具体取][For an arbitrary meter put $L=sum_y |z_y|$. First distribute the positive and negative parts of $z_y$ to the two ends. Add equal amounts from the leftover trace, leaving the rest in the middle.]
$ h_y=frac(t_y-|z_y|,2) frac(d r-L,d^2-L), \
 x_y^±=(|z_y|±z_y)/2+h_y, \
 x_y^0=t_y-|z_y|-2h_y. $
#bi[当 $L=d^2$ 时取 $h_y=0$。第 18 节保证各项非负。横看三份相加为 $t_y$，两端相减为 $z_y$。竖看每列相加恰是表中的迹。][Take $h_y=0$ if $L=d^2$. Section 18 ensures nonnegativity. The three shares sum to $t_y$ and the outer difference gives $z_y$. Their column sums are the three traces above.]

#sec(20,local,"三盏灯能冒充别人的整份记录","Simulating the entire record")
#bi[灯 $j$ 亮了，就按 $x_y^j$ 除以上页对应的列总数，随机报一个 $y$。总数为零的灯永远不亮。重报后每个 $y$ 的 $t_y,z_y$ 都与原仪器完全一样。][On seeing light $j$, report a random $y$ with probability $x_y^j$ divided by its column total. A zero-total light never fires. This reproduces both $t_y$ and $z_y$ of every original output.]

#result[#bi[重报不需要知道 $s$。所以只要输入属于第 16 节的旋转不变态族，三个结果就足以模拟同样容量下所有仪器的完整记录。][The relabelling does not depend on $s$. For the invariant family of §16, three outcomes can therefore simulate the complete record of every meter with the same storage limit.]]

#bi[多对时，按已模拟出的过去决定下一台要模仿的仪器即可。两对之间没有遗留量子态，这一步才成立。这是统计决策里比较实验的一种直接做法。#cited(5)][On repeated pairs, choose the next meter to simulate from the simulated past. Clearing quantum memory between pairs makes this work. This is a direct way to compare statistical experiments.#cited(5)]
#fine[#bi[若基底已知，或跨对保持同一未知方向，一般仪器还可能利用方向信息。不能把这条模拟结论直接套上去。][For a known basis or a common unknown direction held across pairs, directional information can matter. The simulation need not apply.]]

#sec(21,cost,"每次都存一点，还是偶尔全存？","Always a little, or sometimes everything?")
#bi[第 14 节每一项都随 $r$ 成直线。以概率 $u=(r-1)/(d-1)$ 完整保留第一颗，否则只留经典记录。忽略刚才用的是哪台仪器，得到的三种概率就和每次都留 $r$ 维相同。][Every probability in §14 is affine in $r$. Store the whole first system with probability $u=(r-1)/(d-1)$ and retain only classical data otherwise. Forgetting which meter was used gives exactly the three probabilities for storage of dimension $r$.]
$ p_j(s;r)=(1-u)p_j(s;1)+u p_j(s;d). $
#bi[即使记住刚才怎么选的，也无助于这台仪器。给定灯号后，用哪台的条件概率与 $s$ 无关。比如看到 0，就知道肯定只留了经典记录。][Even retaining this choice adds nothing to this three-light record. Given the light, the conditional probability of the choice is independent of $s$. A zero, for instance, identifies classical storage.]

#result[#bi[六维时，每对存一个量子比特的读数，可以用五分之一的概率存三个量子比特，其余时候全不存来复现。平均只花 $3/5$ 个。][In dimension six, a one-qubit reading can be reproduced by storing three qubits one time in five and none otherwise. The mean cost is just $3/5$ of a qubit.]]
#fine[#bi[按整数个量子比特计费。六维可嵌进三量子比特。这里减少的是平均占用，实际设备必须有三比特容量。][Count whole qubits. Six dimensions fit in three qubits. Saving average use requires a device with three qubits available.]]

#sec(22,cost,"让仪器自己决定何时多存","Letting the meter choose when to store")
#bi[也许测完第一颗再决定用几比特更好。六维时，操作元 $A$ 对应的分支留 $b_A$ 个量子比特。它的秩至多为][Perhaps the first outcome should decide storage. If branch $A$ retains $b_A$ whole qubits, its rank in dimension six is at most]
$ min(2^(b_A),6)<=1+5 b_A/3. $
#bi[只须对 $b_A=0,1,2,3$ 逐个检查。给定过去，每对平均至多用 $b$ 个，$0<=b<=3$。第 16 节的输入第一颗都是 $I/6$，故][It suffices to check $b_A=0,1,2,3$. Given any past, each pair may use at most $b$ qubits in expectation, $0<=b<=3$. The first input of §16 is always $I/6$. Hence]
$ sum_A b_A tr(A^dagger A)/6<=b. $
#bi[第 18 节按分支代入秩的上界，得 $L<=6(1+5 b/3)$。因此第 19 节的三列照样能模拟一切允许的记录，只要改用][Insert the branch rank bound in §18. This gives $L<=6(1+5 b/3)$. The same three columns in §19 simulate every permitted meter if we use]
$ r_"eff"=1+5 b/3. $
#result[#bi[以概率 $b/3$ 全存就达到。分数维数用来标记混合比例。不能把这里的逐对条件平均，改成整场用量的总上限。][Store everything with probability $b/3$ to attain it. Fractional dimensions describe mixture weights. The conditional mean per pair differs from a hard cap on total usage.]]

#sec(23,cost,"到底少等了几轮？","How many pairs do we save?")
#pic("storage",bi("六维。横轴以对计，误报和漏报各至多 5%。绿色按容量收费，橙色限制给定过去的平均量子比特数。","Dimension six. Count pairs at 5% per error. Green uses capacity limits. Orange limits mean qubits conditional on the past."))
#bi[只留经典记录要等 2494 对。第二颗来之前每次能存一量子比特，降到 1192 对。若只限每轮条件平均为一个，能降到 884 对。完整存下第一颗要等 386 对。][Classical records need 2,494 pairs. A one-qubit memory brings this down to 1,192. A conditional mean budget of one qubit allows 884. Full storage requires 386.]
#result[#bi[这些是第 10 节问题的最小整数。一次读数的分差、仪器的容量和取得结论要等多久，在这里都能算出来。][These are the minimum integers for §10. We can price a one-reading gap, storage capacity and the waiting time for a verdict separately.]]
#fine[#bi[证明分两步。先把最坏情形变成两行固定的概率，再对临界处逐个数。][The proof reduces the worst case to two fixed laws and counts outcomes at the boundary.]]

#sec(24,cost,"两行固定概率为什么管得住最坏情形？","Why two fixed laws suffice")
#bi[要排除甲，比较乙 $s=0$ 与甲的边界 $s=1/6$。三盏灯按 $+,0,-$ 排列，乙对甲的概率比依次为][To reject A compare B at $s=0$ to A at $s=1/6$. For $+,0,-$ in order, the likelihood ratios B over A are]
$ 6/7, quad 36/35, quad 6/5. $
#bi[不存在的灯略去。看到第 $n$ 对，把比值乘起来。挑大比值先判乙，临界值随机判。对第 16 节两台独立机器，这样在相同误报下检出率最高。把一点误报额度从低比值挪到高比值就能证明。][Omit lights of zero probability. Multiply ratios through pair $n$. Favour B first at high products, randomising on a tie. For the independent machines of §16 this maximises power at fixed size. Move any available false alarm mass from a lower to a higher ratio to see why.]

#bi[甲若换成更大的 $s$，给定过去，$+$ 更常见，$-$ 更少见。用同一串均匀随机数按顺序抽灯号，乘积只会减小。乙无论怎样换正交方向，三盏灯的条件分布都不变。][For any A with larger $s$, conditional on the past, $+$ is more likely and $-$ less likely. Use the same uniform draws to select ordered lights. The product can only decrease. Changing orthogonal directions under B never changes the conditional light probabilities.]
#fine[#bi[于是这台仪器对所有允许的输入有效。反过来，第 20 节的模拟保证没有仪器能在两台难题机器上超过上述最强检验。][This test works against every allowed source. Conversely §20 prevents any meter beating this test on the two hard instances.]]

#sec(25,cost,"怎样只用整数验出最后一对？","Checking the last pair with integers")
#bi[各灯次数为 $a,b,c$，和为 $n$。去掉相同的底数，按 $5^a 6^b 7^c$ 从大到小排列。以第 15 节的两行为例，给定计数的概率为][Let $a,b,c$ be the three counts, adding to $n$. Removing a common factor, rank them by decreasing $5^a 6^b 7^c$. For the two rows of §15 the count probabilities are]
$ frac(n!,a! b! c!) times cases(
 frac(3^a 8^b 1^c,12^n) & "A",
 frac(15^a 48^b 7^c,70^n) & "B"). $
#bi[1192 对时，临界计数为 $(278,803,111)$。乘积更大就判乙，更小判甲，相等以 $46048787/10^8$ 的概率判乙。][For 1,192 pairs the boundary is $(278,803,111)$. Call B above the boundary, A below and B with probability $46048787/10^8$ on equality.]
#tab((1fr,1fr,1.45fr),bi("对数","Pairs"),bi("误报","Size"),bi("检出率","Power"),
[1191],[$0.05$],[$<0.949898$],
[1192],[$<=0.05$],[$>0.950040$])
#fine[#bi[1191 对用 $(277,804,110)$，临界处花光 5% 误报额度，仍然不够。更短的检验可忽略尾部，故也不够。][At 1,191 use $(277,804,110)$ and spend the full 5% at the boundary. Even that fails. Padding excludes shorter tests.]]

#sec(26,cost,"不写大程序，自己验一行","One row you can check by hand")
#bi[完整存储时没有中间的灯。$+$ 的次数在两边分别服从参数 $7/12$ 和 $1/2$ 的二项分布。取 386 对，少于 209 次亮 $+$ 判乙，等于时按概率 $0.67499537$ 判乙。][Full storage removes the middle light. The $+$ count is binomial with probabilities $7/12$ and $1/2$ respectively. Take 386 pairs. Call B below 209 pluses and with probability $0.67499537$ at equality.]
$ W(p)=sum_(i=0)^208 binom(386,i) p^i(1-p)^(386-i) \
 +0.67499537 binom(386,209) p^209(1-p)^177. $
#bi[代入得到 $W(7/12)<=0.05$，$W(1/2)>0.950044$。385 对时，临界值仍是 209，把相等时的概率调到恰好用完误报额度，检出率低于 $0.949805$。][This gives $W(7/12)<=0.05$ and $W(1/2)>0.950044$. At 385 pairs the tie is still 209. Adjust its coin to spend exactly 5% on false alarms. Power falls short of $0.949805$.]
#fine[#bi[按条件平均一比特时，884 对的临界计数为 $(260,478,146)$，用 $0.62954264$。全部临界数及前一轮的最强检出率上界见 #data("repeats")。][At one qubit on average use $(260,478,146)$ and $0.62954264$ at 884 pairs. All thresholds and power bounds one pair earlier are in #data("repeats").]]

#sec(27,last,"我想要零误报，能办到吗？","Can I demand zero false alarms?")
#bi[甲允许发最大混合态时，不行。它在整个空间满秩。固定有限对数下，任何概率恰为零的判乙事件，其测量项只能是零，对乙也永不触发。][No, while A may send maximally mixed systems. Their state has full rank. At any fixed finite horizon an event with exactly zero probability under it has zero effect, so cannot detect B either.]

#bi[改一句话。甲声称每对都是同一*纯态*的两次制备。此时 $s=1$，反对称灯永远不亮。#cited(6) 乙下这盏灯的概率是 $(r-1)/(2(d-1))$。][Change one word. A now promises two preparations of the same *pure* state in each pair. Then $s=1$ and the antisymmetric light never fires.#cited(6) Under B it fires with probability $(r-1)/(2(d-1))$.]
#result[#bi[六维只留经典信息，零误报下永远没有保证。一个量子比特要 29 对，完整保留只要 5 对，就能保证至少 95% 检出。][At zero false alarms classical memory gives no guaranteed detection. In dimension six one qubit needs 29 pairs and full storage just five for 95% power.]]
#fine[#bi[第 16 节取 $omega_1$ 和 $omega_0$。乙能出现且没有 $-$ 的每条灯号记录，在甲下也有正概率。第 20 节排除更好的仪器。漏报恰为 $(1-p_-(0))^n$。][Use $omega_1$ and $omega_0$. Every possible B transcript without a minus has positive probability under A. Section 20 rules out a better meter. Miss probability is exactly $(1-p_-(0))^n$.]]

#sec(28,last,"仪器允许多大偏差？","How much readout error is tolerable?")
#bi[回到第 10 节。固定每对容量 $r$。给定过去，在两边都允许任意改动每对交付的完整经典记录，只要求条件分布改动的总变差至多 $eta$。][Return to §10 and cap storage at $r$. Allow arbitrary distortion of the complete delivered classical record of each pair under either hypothesis. Given any past, the conditional law may move by at most $eta$ in total variation.]

#bi[边界两行的总变差全在 $+$ 一列上实现。理想差为][The plus event alone attains the total variation of the two boundary laws. Its ideal gap is]
$ g=p_+(1/d)-p_+(0)=frac(r+1,2 d(d+1)). $
#bi[当 $eta<g/2$，按 $+$ 的频率在原中点判决仍有正间隔。按第 24 节耦合到相应边界的独立试验，足够多对能把错误压到任意小。][For $eta<g/2$ a midpoint test on plus frequency retains a positive gap. Couple to independent draws at the shifted boundaries as in §24. Enough pairs drive both errors arbitrarily low.]

#bi[当 $eta>=g/2$，任何仪器在两台难题机器上的分布距离不超过 $g$，因为随机重报不会放大距离。逐对都移到中点，整场记录就可完全相同。][For $eta>=g/2$ every meter has distance at most $g$ on the hard instances since relabelling contracts distance. Move each conditional law to the midpoint. The entire record laws can coincide.]
#fine[#bi[六维一量子比特，界为 $1/56$。此模型假定以后只用交付后的记录，没有另存的无噪副本或私有旁证。][In dimension six with one qubit the threshold is $1/56$. Only delivered records persist. No clean copy or private side record survives.]]

#sec(29,last,"怎样知道我们的假设还不够？","How do we know a condition is incomplete?")
#bi[交换平均值不低于 $1/d$，能否直接保住甲的说法？举个二能级反例。发出][Does mean swap at least $1/d$ vindicate A? Here is a two-level counterexample. Send]
$ psi= (|00⟩+|11⟩)/sqrt(2). $
#bi[这是交换的正本征态。它单颗看是 $I/2$，两颗看 $s=1$。两项都比门槛好看。可是联合态为纯态，秩一。若能写成一堆 $rho⊗rho$ 的混合，每一项的支撑都得在这条直线上。][It is symmetric. Each marginal is $I/2$, and $s=1$ for the pair. Yet its joint density matrix has rank one. In any mixture of $rho⊗rho$ every constituent would have to be supported on the same line.]

#bi[于是每一项都要是这个纯态。乘积态若纯，两边也纯，和这里的单颗混合态冲突。由此排除甲。][Each term would have to be the pure state itself. A pure product has pure marginals, contradicting the observed mixed marginals. This rules out A.]
#result[#bi[一个分数过关，并没有回答所有问题。它能完整描述哪一片候选世界，得另外证明。][Passing one score leaves other questions open. Completeness on a particular class needs its own proof.]]
#fine[#bi[第 16 节的充分性只对共同旋转不变态成立。上面的态不满足那项前提。][Sufficiency in §16 requires invariance under all common rotations. This example lacks it.]]

#sec(30,last,"我们把哪一种不确定变得确定了？","What became certain?")
#bi[起初我想找一个数，告诉我世界是否自洽。算到这里，我反而愿意先问一个小问题。两次写得一模一样的实验，真的能画成同一个概率律的乘积吗？][I wanted a number telling me whether the world was consistent. Now I would start smaller. When my notebook describes two runs identically, may I write their law as a product of the same distribution?]

#bi[允许这样写，第 3、4 节就能把没有共同解释变成一个严格为正的平均分差。怀疑这样写，第 9 至 28 节就能把一部分怀疑做成测量。][Grant this step, and §§3–4 turn failure of a common explanation into a strictly positive mean gap. Question it, and §§9–28 turn part of that doubt into a measurement.]

#bi[新测量又借用了别的前提。两颗之间没有回信，抽基没有泄漏，记忆确实清空。把其中一条也放上实验台，便又往外走了一层。][The new measurement borrows other premises. No reply passed between arrivals. Basis choices stayed private. Memory was reset. Putting one of those on the bench moves the investigation out another step.]
#result[#bi[一件昨天当作先决条件的事，今天有了会使它失败的读数。这是我能给“从经验到先验”写下的一个有限答案。][Something I took as a precondition yesterday now faces a reading that could refute it. That is one finite answer to the question about experience and necessity.]]

#sec(31,refs,"再往两个方向试一试","Two more ways to use the meter")
#bi[复算表另列两组实验。固定一侧为每颗独立的 $I/6$，另一侧改成同一态的两次制备，要求每对纯度至少 $s_*=1/2$ 或等于 1。仍允许每对换态。][Two additional tests fix one source at independent $I/6$. The other makes two independent preparations of one state, with purity at least $s_*=1/2$ or exactly 1 in every pair. The recipe may vary between pairs.]
#tab((1.8fr,1fr,1fr,1fr),bi("记忆","Storage"),[$s=0$],[$s_* = 1/2$],[$s_* = 1$],
bi("经典","Classical"),[2494],[734],[132],
bi("存一量子比特","One qubit"),[1192],[292],[27],
bi("条件平均一个","One on average"),[884],[208],[17],
bi("完整","Full"),[386],[86],[6])
#bi[门槛越高，混合与较纯越好区分。后两列在第 25 节改用 $(15,11,7)$ 和 $(2,1,0)$ 作三个底数。较大的 $s$ 使比值向大处移动。][A higher purity floor helps distinguish the sources. In §25 use bases $(15,11,7)$ and $(2,1,0)$ for the last two columns. Larger $s$ shifts the ratios upwards.]
#fine[#bi[第一列是第 10 节的正交备择。后两列的最难输入也能实际制备。纯态用第 16 节的同标。纯度 $1/2$ 用同一随机基中两个不同标签的等权混合态，独立发两次。对标签和基平均得 $omega_(1/2)$。][The first column uses the orthogonal alternative. For the others use §16’s same label or prepare twice independently from an equal mixture of two distinct random basis labels. Averaging the latter gives $omega_(1/2)$.]]

#sec(32,refs,"从一张表重做所有判断","Reconstructing the tests")
#sub("先看灯，再改预算","Look at the lights, then change the budget")
#bi[#lab ，选“同一个实验”。试试第 15 节的三列。改变记忆时，留意整张表和只盯着反对称读数有多大区别。][#lab. Select “Same experiment”. Try the three columns in §15. As storage changes, compare the full test with the rule using antisymmetry alone.]
#sub("一行只用整数","An integer calculation for each row")
#bi[#data("meter") 给出精确概率。#data("repeats") 每行都附上最后两轮的临界计数。#src("repeat") 用帕斯卡递推求尾和，#src("repeat_check") 另按计数组合逐一累加。两者都保留临界格的随机判决。][#data("meter") gives exact probabilities. Each row of #data("repeats") includes both boundary counts. #src("repeat") sums tails by Pascal recursion. #src("repeat_check") enumerates count triples independently. Both allow a randomised boundary decision.]
#sub("直接把仪器乘出来","Build the meter explicitly")
#bi[#src("matrix_check") 在六维构造八个基，遍历所有子集，并对随机复矩阵仪器核对重报。数值检查帮助找错。第 16 至 22 节才是任意仪器的论证。][#src("matrix_check") constructs the eight bases and every subset, and checks the relabelling on random complex instruments. Numerical checks catch mistakes. The argument for arbitrary instruments is in §§16–22.]
#fine[#readme #h(1fr) #w1 #h(12pt) #w3]

#sec(33,refs,"前人做过哪些相邻的事？","Related work")
#ref(1,"A. Gretton et al.","A Kernel Two-Sample Test.","https://jmlr.org/papers/v13/gretton12a.html",bi("引理 6。取相同记 1 的核可得概率向量平方距离。第 3 节把一侧当作已知目标，平移缩放到单位区间。","Lemma 6. The equality kernel gives squared Euclidean distance. Section 3 uses a known target and rescales the score to the unit interval."))
#ref(2,"A. K. Ekert et al.","Direct estimations of linear and non-linear functionals of a quantum state.","https://arxiv.org/abs/quant-ph/0203016",bi("交换算符、两态重叠及纯度。","Swap, state overlap and purity."))
#ref(3,"Z. Li et al.","Optimal Sample Complexity of Purity Estimation and Purest State Identification with Limited Quantum Memory.","https://arxiv.org/pdf/2611.36429#page=30",bi("预印本第 30 页。随机分块再读反对称结果。该文研究纯度估计等任务。同一未知方向可跨对保留时，本文的最坏例不能直接用。","Preprint p. 30. Random blocks and an antisymmetric indicator for purity estimation. Our hard instance requires freedom to vary directions between pairs."))
#fine[#bi[本文另推导三结果的随机重报、条件平均容量和有限对数。没有做首创性认定。][We work out a three-outcome simulation, mean storage budgets and finite horizons here. No priority claim is made.]]

#sec(34,refs,"基底、实验比较与零误报","Bases, experiment comparison and zero error")
#ref(4,"A. Roy & A. J. Scott.","Weighted complex projective 2-designs from bases.","https://arxiv.org/abs/quant-ph/0703025",bi("定理 4.2、命题 4.3。第 12 节是六维、模 7 的特例。","Theorem 4.2 and Proposition 4.3. Section 12 specialises to dimension six and arithmetic modulo seven."))
#ref(5,"D. Blackwell.","Equivalent Comparisons of Experiments.","https://doi.org/10.1214/aoms/1177729032",bi("从一个实验的输出经随机变换重现另一个实验，就能搬运它的每条决策规则。这里只用这个直接方向。","A random transformation of outputs transfers every decision rule. Only this direct implication is needed."))
#ref(6,"S. M. Barnett, A. Chefles & I. Jex.","Comparison of two unknown pure quantum states.","https://arxiv.org/abs/quant-ph/0202087",bi("反对称结果能无歧义地排除两个纯态相同。第 27 节再限制保留的量子维数。","An antisymmetric result rules out identical pure states without error. Section 27 adds the retained-dimension constraint."))
#fine[#bi[四篇都是学习随笔，所有最少次数都带着各自的实验约定。][All four essays are study notes. Each minimum trial count is tied to its own experimental contract.]]
