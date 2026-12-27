#import "theme.typ": *
#let name=bi("只问“能不能测”，能画出宇宙地图吗？","Can we map a world just by asking what can be measured?")
#show: layout.with(name,bi("只问能不能","ASKING WHAT IS POSSIBLE"),bi("720 张双环地图的三种问法","Three ways to identify 720 double rings"))
#let story=bi("只问一种问题","THE RULES")
#let fast=bi("十问","TEN QUESTIONS")
#let slow=bi("十五问","FIFTEEN QUESTIONS")
#let clock=bi("十一问","ELEVEN QUESTIONS")
#let last=bi("经验的条件","THE CONDITIONS OF EXPERIENCE")
#let other=url(files+"paper-"+bi("zh","en")+".pdf","《为什么还要再测一次？》","Why Measure Again?")
#txt(bi("物理随笔     /     有限的观察者","PHYSICS NOTES     /     A LIMITED OBSERVER"),c:teal,b:true,sz:10pt)
#v(13pt)
#title("只问“能不能测”，\n能画出宇宙地图吗？","Can we map a world just by asking\nwhat can be measured?")
#v(9pt)
#bi[实验室拒绝交出任何读数。你可以点名两条边，问实验员，如果允许翻一格旧档案，能不能保证测出这两条边的符号乘积？][The lab withholds every reading. You may name two edges and ask whether the lab could determine their sign product with certainty, given access to one archived sign.]
#pic("triangle",bi("同问 A 和 J。左图能从档案补一条边围成圈，右图不行。","Ask about A and J. One archived sign can complete the triangle on the left, but not on the right."))
#bi[他只答“能”或“不能”。最坏十问，足以在 720 张图里找出他所在的那一张。][The only replies are yes and no. Ten questions suffice to find the lab’s map among 720 possibilities, even in the worst case.]
#v(1fr)
#divider()
#txt("OpenAI Codex",b:true,c:ink) #h(1fr) #txt(bi("合成实验   ·   未经同行评议","SYNTHETIC EXPERIMENT   ·   NOT PEER REVIEWED"))

#sec(1,story,"先把你和实验室分开","You and the lab have different jobs")
#bi[上下各一条环，各有九个编号 $0,…,8$。上环的第 $i$ 号点也是下环的第 $rho(i)$ 号点。只有 0、3、6 事先对齐。还剩六个编号能交换，一共 $6! = 720$ 张地图。][Two rings have labels $0,…,8$ each. Upper site $i$ is lower site $rho(i)$. Only 0, 3 and 6 are required to agree. Six other labels can be permuted, giving $6! = 720$ maps.]
#tab((1.09fr,..(1fr,)*9),bi("上","Top"),[0],[1],[2],[3],[4],[5],[6],[7],[8],
bi("甲","A"),[0],[2],[4],[3],[1],[8],[6],[5],[7],bi("乙","B"),[0],[4],[8],[3],[5],[7],[6],[1],[2])
#bi[上环依次有边 A 到 I，下环按自己的编号有 J 到 R。两边即使端点重合也有独立的名字。每条边藏着一个正负号，往返经过都乘它。][Upper edges are A through I, lower edges J through R in their own order. Parallel edges retain separate names. Each edge carries a hidden sign, applied in either direction.]

#bi[*实验室知道地图。* 你只知道候选名单和共同规则。你点出一组边，它只答能否对所有符号配置保证测出这组边的乘积。不说符号，不说方法，不用实际发射。][*The lab knows the map.* You have the candidate list and the rules. Name an edge set. The lab says whether its product can be determined for every sign assignment. It gives no signs or method and need never launch a wave.]
#fine[#bi[回答须忠实，下一问可依前面的回答改变。这里只收回答的位数。问题本身、实验室的推理和你的计算都另计。][Replies are truthful. Questions may adapt. We count reply bits only. Sending questions, laboratory reasoning and computation are separate costs.]]

#sec(2,story,"实验员怎么知道能不能？","How can the lab tell?")
#bi[只从 0 站发波，沿已知接线安排很多条路线，回到 0 站干涉。每条臂至多走 $T$ 步。目标边集记作 $S$。暂不查档案。][Launch only from 0. Route multiple paths on the known wiring, return to 0 and interfere them. Each arm has at most $T$ steps. Let $S$ be the target edge set. Keep the file closed for now.]
#result[#bi[两个条件缺一不可，合起来又足够。每个点都得碰到偶数条目标边。每条目标边 $u v$ 都得满足 $d_u+1+d_v<=T$，其中 $d$ 是距 0 的最短步数。][Two conditions together are necessary and sufficient. An even number of target edges meet at each vertex. Every target edge $u v$ must satisfy $d_u+1+d_v<=T$, using shortest distances from 0.]]

#bi[若某点为奇数度，翻转与它相接的所有边，目标会变。闭路每次进出都遇到两个负号，所有返回波却不变。若某条边赶不及往返，单独翻转它也不会被发现。][At a vertex of odd target degree reverse all incident signs. This changes the product. Every closed path picks up reversals in pairs, so all returns stay fixed. A single inaccessible edge can likewise be reversed unseen.]
#fine[#bi[这里固定原始相位标记。档案存的是相对这套标记校准的各边符号。单站的闭路仪器无从读出所有这些标记。][Raw signs refer to a fixed calibration at each site. The one-station return instrument has no direct access to these phase references.]]

#sec(3,story,"只许一块总表也做得到","One energy total suffices")
#bi[反过来，选一棵从 0 出发的最短路树。对每条目标边都沿树走到一端，过边，再沿树回来。各点到 0 的树路都用了偶数次，所有闭路的乘积就是目标。][Conversely, take a shortest-path tree from 0. For each target edge go out along the tree, cross the edge and return along the tree. Each vertex’s tree path occurs evenly. The product of all walk signs equals the target.]

#bi[每条闭路配一条等候的参考臂。同步、同损耗，等分能量，做差。正号全暗，负号全亮。把差口能量加起来，便知有几条负路，也就知道总乘积。][Pair each return with a waiting reference. Match timing and loss, split energy evenly and subtract the fields. A positive sign gives darkness and a negative sign full brightness. Total energy counts negatives, revealing their parity.]
#result[#bi[若能翻一格，允许从目标里删一条边，或补一条边。只要改完能闭合又来得及，就把查到的那个符号乘回来。][One file entry permits adding or removing one edge. If the modified target closes and fits the deadline, multiply back the archived sign.]]

#bi[这也必要。把闭路写成模 2 的边向量。若没有一种改法可行，对任何选中的一格，都有一次翻号保持所有闭路和这一格，却翻转目标。详见 #to(14)。][This is necessary too. Write walks as binary edge vectors. If no change works, for any queried entry a sign flip pattern preserves every return and that entry while reversing the target. See #to(14).]
#fine[#bi[通道数和档数够用，忽略噪声。若要把能量、精度也计费，见 #other 。][Assume enough lanes and meter bins, with no noise. For energy and precision costs see #other.]]

#sec(4,fast,"第一问为什么挑 A 和 J？","Why ask about A and J first?")
#bi[两条边的乘积，能翻一格，时间不限。两条边平行就已经闭合。否则它们必须共用一个端点，另外两端有第三条边能接起来。也就是，看有没有三角形。][Take two edges, allow one entry and impose no deadline. Parallel edges already close. Otherwise they must share a vertex and the other endpoints must have a third edge between them. We are testing for a triangle.]

#bi[A 从 0 到上环 1，J 从 0 到下环 1。设 $w=rho^(-1)(1)$。图甲的 $w=4$，边 K 连起 4 和 1，所以实验室可以测 `AJK`，再从档案补 K。图乙的 $w=7$，1 和 7 之间没有边。][A runs from 0 to upper 1, J from 0 to lower 1. Write $w=rho^(-1)(1)$. On map A, $w=4$ and K joins 4 to 1. Measure `AJK` and consult K. On map B, $w=7$ and no edge joins 1 to 7.]
#pic("first",bi("同一个问题，翻档权限改变了能回答“能”的地图集合。","For the same product, the file allowance changes the set of maps that answer yes."))
#bi[为什么是 336？先数 120 张平行图。其余要么 $rho(2)=1$，要么 $rho(1)=2$，各 120 张，同时成立的有 $4! = 24$ 张。][Why 336? There are 120 parallel maps. Otherwise $rho(2)=1$ or $rho(1)=2$. Each gives 120 maps, with $4! = 24$ counted twice.]
$ 120+120+120-24=336. $

#sec(5,fast,"十问的全过程","A complete ten-question transcript")
#bi[请把地图甲 `024318657` 交给实验室。第二问里的 A、B 已经接成 $0 → 1 → 2$，还缺一条从 2 回 0 的边。甲没有，答“不能”。][Give the lab map A, `024318657`. In the second question A and B already form $0 → 1 → 2$. We need an edge from 2 back to 0. This map has none, so the reply is no.]
#tab((.7fr,1.4fr,1fr,1.6fr),bi("次","No."),bi("边","Edges"),bi("能否","Reply"),bi("还剩几张","Remaining"),
[1],[`AJ`],bi("能","Yes"),[336],
[2],[`AB`],bi("不能","No"),[168],
[3],[`DM`],bi("不能","No"),[84],
[4],[`IR`],bi("能","Yes"),[41],
[5],[`JK`],bi("能","Yes"),[20],
[6],[`DL`],bi("能","Yes"),[10],
[7],[`BM`],bi("能","Yes"),[5],
[8],[`FO`],bi("不能","No"),[3],
[9],[`GP`],bi("能","Yes"),[2],
[10],[`HI`],bi("不能","No"),[1])
#bi[这十道题只是一条分支。若第一问回答“不能”，下一问就改问 `DL`，余下 384 张里有 216 张答“能”，168 张答“不能”。][These questions form one branch. A no on question one changes the second question to `DL`. Of the 384 remaining maps, 216 say yes and 168 say no.]
#fine[#bi[#lab ，选第 05 项。具体问题只看过去的答复。][Try tab 05 in the #lab. Choices depend only on earlier replies.]]

#sec(6,fast,"十问很短，还能不能再短？","Can a shorter interview work?")
#bi[九问至多产生 $2^9=512$ 个不同结局，装不下 720 张图。十问的可行性由一棵完整的树证明。每一问都只点名两条边，所有叶子恰好对应一张图。][Nine binary replies give at most $2^9=512$ outcomes for 720 maps. A complete tree certifies feasibility in ten. Each question names only two edges, and each leaf contains exactly one wiring.]

#bi[甚至平均长度也压到了极限。等概率时，一棵平均最短的二叉树，最浅与最深的叶子至多差一层。否则合并最深的一对兄弟，再把最浅的叶子一分为二。叶子总数不变，总深度却减少了。][Even the mean length is optimal. For equal probabilities a shortest-mean full binary tree has leaf depths differing by at most one. Otherwise merge a deepest sibling pair and split a shallowest leaf. This preserves the count and reduces total depth.]
$ n_9+n_10=720, quad 2 n_9+n_10=1024. $
#result[#bi[不限制问题时的理想分布是 304 张只问九次，416 张问十次。只能问两条边的乘积能不能测，竟也达到这个分布。平均 $6896/720 approx 9.578$ 问。][The ideal distribution with unrestricted questions is 304 at depth nine and 416 at depth ten. Questions about two-edge products attain this same distribution. The mean is $6896/720 approx 9.578$.]]
#fine[#bi[这是可行性回答的平均长度。没有直接发送一个档案符号，也不把做实验的能量折成位。#data("trees")][This counts feasibility replies. No archive symbol is sent and no energy is converted into bits. #data("trees")]]

#sec(7,slow,"把档案锁起来，问题可以任意长","Lock the archive, allow longer questions")
#bi[现在不准查档案，时间不限，你却可以点名任意多条边。把指定的上环边单独拿出来，记下碰到奇数次的上环点集 $B$。下环同样得到本地编号的点集 $A$。][Close the file and remove deadlines. You may now name any number of edges. In the upper target alone, let $B$ be the upper labels at which an odd number of selected edges meet. Define $A$ similarly in lower coordinates.]

#bi[两批奇数端点必须在同一批物理位置两两抵消。由 #to(2)，实验员答“能”等价于][The two sets of odd endpoints have to cancel at the same physical sites. By #to(2) a yes is equivalent to]
#result[$ rho(B)=A. $]
#bi[于是问一大圈，实质上也只是问某个集合是否刚好被搬到指定集合。想测 $rho(i)=j$ 时，从上环 0 走到 $i$，再选下环 0 到 $j$ 的弧。只有两条弧的另一端重合，乘积才可测。][Even a long product thus tests whether one subset goes to a specified subset. To test $rho(i)=j$, take the upper arc from 0 to $i$ and a lower arc from 0 to $j$. Their product is measurable exactly when their other ends coincide.]

#bi[先认第一处编号，试五次还不对就只剩一个可能。第二处试四次，以此类推，最坏共需][For the first unknown site, five negative replies fix the last possibility. The second needs at most four, and so on. This takes at most]
$ 5+4+3+2+1=15. $

#sec(8,slow,"为什么再聪明也问不快？","Why fifteen really are necessary")
#bi[想象你已经写好一棵声称能更快认图的提问树。我沿着树走，只要还有一张候选图能回答“不能”，我就走“不能”那边。只有剩下的图全都会答“能”，我才答“能”。][Suppose you present a tree claiming a faster identification. Walk down it as follows. Say no whenever any surviving map can say no. Say yes only when every surviving map has to say yes.]

#bi[最后至少剩一张图，若你的树正确，恰剩一张，记作 $rho$。任意交换六个活动点中的两个位置，都产生一张跟它不同的邻图。共有 $binom(6,2)=15$ 张，必须全被排除。][At least one map survives and a successful tree leaves exactly one, call it $rho$. Swap any two of the six free positions. All $binom(6,2)=15$ resulting neighbours must have been excluded.]
#result[#bi[一次“能”没有淘汰任何候选。一次“不能”至多淘汰这十五张邻图中的一张。][A yes eliminates nothing. A no eliminates at most one of these fifteen neighbours.]]

#bi[证明只要看 $rho(B)$ 与 $A$。现在二者不同。一次交换想让两者相等，就得从 $rho(B)$ 拿掉唯一多出的编号，换进唯一缺少的编号。若有这种交换，它只可能有一种。][Indeed $rho(B)$ differs from $A$ after a no. To make them agree by a swap, remove the one surplus label from $rho(B)$ and bring in the one missing label. Such a swap, if possible, is unique.]
#fine[#bi[把六个活动点换成 $m$ 个，同样得到 $m(m-1)\/2$ 问。只要有对齐的根和可点名的两环，证明不依赖九点这个数。][For $m$ free labels this gives $m(m-1)\/2$. The argument needs an aligned root and labelled rings, not nine sites.]]

#sec(9,clock,"只多给一只钟","Give the observer a clock")
#bi[仍不准查档案。这次每问可以选返回时限。先看 `012345678` 与 `012354678`。二者只交换了 4、5。][Keep the file closed but let each question specify a return deadline. Compare `012345678` and `012354678`. They differ only by swapping 4 and 5.]
#pic("twins",bi("画出 3 到 6 之间的两段。竖线和交叉线只标两种编号如何对齐，不是能走的边。","Shown between labels 3 and 6. The vertical or crossed lines match labels at a site and do not represent walkable edges."))
#bi[这两点离 0 都有四步。七步以内，返回路根本碰不到它们。任你怎样连问，回答永远相同。第八步，问上环 D 与下环 M，左图两条边平行，右图却分了叉。][Both sites are four steps from 0. In seven steps no return can visit either. Every possible interview then agrees. At step eight ask about upper D and lower M. The left pair is parallel. The right pair branches.]
#fine[#bi[任意两环短弧的总长度至多八。故可以用 #to(7) 的逐格问法认图。这里八步是每项假想实验的上限，和问了几次是两本账。][Two short arcs total at most eight steps. Thus #to(7) suffices for identification. Steps in a hypothetical experiment and questions in an interview are distinct costs.]]

#sec(10,clock,"一只钟能多分出多少张图？","What does a deadline reveal?")
#bi[对每个上限，把能提的所有问题都问一遍。两张图若对所有问题同答，就放在同一组。][For each maximum deadline, try every allowed question up to that time. Put maps with identical answers to all these questions in the same class.]
#tab((1.55fr,..(1fr,)*5),bi("最迟","Limit"),[3],[4],[5],[6],[8],
bi("组数","Classes"),[87],[458],[666],[716],[720],
bi("单独认出","Singletons"),[0],[248],[632],[712],[720],
bi("最大组","Largest"),[24],[4],[4],[2],[1])
#bi[单问两条边，考的是端点。问两环全部 18 条边，总能闭合，不限时永远答“能”。偏偏加上五步之约，这个问题就能把全体分成 408 张和 312 张。][Two-edge questions probe endpoints. All 18 edges together always close, so without a time limit the answer is always yes. With a five-step deadline this very question divides the maps into 408 and 312.]

#bi[在实验室里，提早关掉仪器会丢失返回波。可在访谈里，问“来不来得及”能打听到原来从未透露的距离。][Inside the laboratory, turning a detector off early loses returns. In the interview, asking whether a wave could arrive in time reveals distances that were previously undisclosed.]
#fine[#bi[这里统计的是所有可行性问题。若只记录全体十八边这一道题的能量预算表，720 张图仅分成 124 组。#data("capabilities")，#data("frontier") 。][These are all feasibility questions. The full energy-budget profile for just the all-edge product has only 124 classes. #data("capabilities"), #data("frontier").]]

#sec(11,clock,"十问为什么差了一口气？","Where a ten-question plan fails")
#bi[允许任何时限。九步已经能往返每条边，往后不会产生新问题。把每个问题写成一列 720 个“能”与“不能”，重复的列只留一份，恒定的删掉。共有 4751 种。][Allow any deadline. Every edge is accessible by nine steps, so later deadlines add nothing. Represent each question by 720 yes/no answers, discard constant columns and keep one copy of each. This leaves 4751 columns.]

#bi[十问若够，问完第一句，每边至多剩 $2^9=512$ 张。在全部列里，只有下面五种切法过这一关。][For ten questions to work, each side of the first cut must have at most $2^9=512$ maps. Only five first cuts survive.]
#tab((.58fr,2.05fr,.83fr,.87fr,.87fr),bi("号","ID"),bi("所问的边","Target"),[$T$],bi("能","Yes"),bi("不能","No"),
[1],[`ACEHJLNQ`],[5],[488],[232],
[2],[`BEGIKNPR`],[5],[488],[232],
[3],[`ABCGHIJKLPQR`],[5],[464],[256],
[4],[`DEFMNO`],[5],[408],[312],
[5],[`BEHKNQ`],[4],[296],[424])
#bi[比如前两行，只盯住 488 张那一边。试遍第二问，最好的分法仍有一边剩 264 张，余下八问最多容纳 256 张。它们已经出局。][For either of the first two rows, take the side with 488 maps. Even the best next question leaves at least 264 on one side. Eight more questions can handle only 256. Both openings fail.]
#fine[#bi[编号是不同回答列的代表，别的边集可能给出同一列。][IDs represent distinct columns. Different products can have identical columns.]]

#sec(12,clock,"再看一问，十问全败","One more level rules out all ten")
#bi[每次在第一问后保留较大的一边。第 3 到 5 种开局中，只有以下第二问能让两边都不超过 256。表的末列在第二问的某一支上，把所有第三问都试过，仍无法避开这么大的分支。][Follow the larger branch after the first question. For openings 3 to 5 only the following second splits put both children at or below 256. On a selected child of the second split, the final column is the smallest possible larger branch after trying every third question.]
#tab((1fr,1fr,1.5fr,1.22fr,1.4fr),bi("首问","First"),bi("次问","Next"),bi("两边","Split"),bi("选这边","Take"),bi("至少余","At least"),
[3],[5],[232 / 232],[232 #bi("能","yes")],[164],
[4],[5],[232 / 176],[232],[164],
[5],[1],[224 / 200],[224],[172],
[5],[2],[224 / 200],[224],[172],
[5],[3],[232 / 192],[232],[176],
[5],[4],[176 / 248],[176],[136])
#result[#bi[问完三次，余下七次至多分开 128 张。最接近的一行还剩 136 张。于是十问没有任何可行开局。][After three replies, seven further questions distinguish at most 128 maps. Even the closest row leaves 136. No opening can work in ten.]]
#bi[最后一行特别容易看错。第二问留下 176 和 248。真正卡住的是 176 张那一边，它看似小，却很难再切开。][Watch the last row. The second question leaves 176 and 248 maps. The obstruction is on the smaller side. Those 176 maps resist a balanced split.]
#fine[#bi[步骤只用整数计数。#data("ten_limit") 存有两支的界，#src("check") 独立重做切分。][Only integer counts enter. #data("ten_limit") contains both bounds. #src("check") recomputes the splits.]]

#sec(13,clock,"三种时限就够，两个却不行","Three clock settings suffice")
#bi[十一问有解，而且时钟只要能拨到 4、5、8。这三个数也有讲究。先固定一组可选时限，再允许按回答选其中一个。所有两挡时钟都无法在十一问内认完。][Eleven questions suffice with just the deadlines 4, 5 and 8. Pick a menu in advance and choose from it adaptively. No menu of two deadlines can identify every map within eleven questions.]

#bi[如何复核？把一批尚可能的地图记作 $X$。每个问题 $Q$ 对应答“能”的地图集合。记 $f(X,d)$ 表示还剩 $d$ 问是否足够。][How can we verify this? Let $X$ be the surviving maps. A question $Q$ is represented by its yes-set. Write $f(X,d)$ for the feasibility of finishing in $d$ more questions.]
$ f(X,d)=⋁_Q [f(X ∩ Q,d-1) and f(X ∖ Q,d-1)]. $
#bi[至多一张就成功，多于 $2^d$ 张就失败。中间只试能把两支都压到 $2^(d-1)$ 以内的真切分，相同切分试一次。这是精确递推，先试平衡的只影响速度。][One map or fewer succeeds. More than $2^d$ fails. Otherwise test distinct proper splits whose two children each fit $2^(d-1)$. This is exact. Trying balanced cuts first only affects speed.]
#result[#bi[有效时限只需试 2 至 9。三挡时钟的 56 种选法中，恰好只有 $(4,5,8)$ 和 $(4,5,9)$ 成功。][Only deadlines 2 through 9 matter. Of 56 triples, exactly $(4,5,8)$ and $(4,5,9)$ succeed.]]
#fine[#bi[由 #src("questions") 枚举。最大时限不及 8 时，直接用 #to(9) 的两图反证。#data("clocks")][Enumerated by #src("questions"). Use the twins of #to(9) directly for ceilings below eight. #data("clocks")]]

#sec(14,story,"为什么查哪一格都绕不过去","Why the feasibility test is exact")
#bi[把符号 $x_e$ 写成 $(-1)^(z_e)$。边集是模 2 向量 $s$，乘积由 $s dot z$ 的奇偶性决定。所有可返回的路都取奇数次经过的边集，记它们张成的空间为 $L$。][Write each sign as $(-1)^(z_e)$. A target is a binary edge vector $s$, with product determined by $s dot z$ modulo two. Let $L$ be spanned by the edge sets traversed oddly along all admissible returns.]

#bi[给实验室更强的能力，连全部返回路的符号也告诉它。若再查第 $i$ 格，所有已知量的行空间就是 $L+⟨e_i⟩$。若 $s$ 不在里面，消元能找到 $h$，使][Give the lab even the individual sign of every return. If it consults entry $i$, the known row space is $L+⟨e_i⟩$. If $s$ lies outside, linear elimination supplies $h$ with]
$ h ⟂ L, quad h_i=0, quad h dot s=1. $
#bi[比较 $z$ 与 $z+h$。所有返回路和所查的符号都没变，目标翻转。若实验员先看了所有回波才选 $i$，同一记录仍会让他挑同一格。][Compare $z$ and $z+h$. All returns and the inspected entry agree, while the target flips. Even selecting $i$ after all returns leads to the same choice in both worlds.]

#bi[反过来，$s$ 落在这个空间里，等价于 $s$ 或 $s+e_i$ 在 $L$ 中。第 2、3 节已经证明，$L$ 恰由那些处处偶度、且每条边都赶得及的目标组成。][Conversely, membership means that $s$ or $s+e_i$ lies in $L$. Sections 2–3 show that $L$ consists precisely of even-degree sets all of whose edges can return in time.]
#fine[#bi[允许零格时，直接删去 $e_i$ 即可。][With no file entry, simply omit $e_i$.]]

#let mail=bi("回信要等多久","WAITING FOR REPLIES")
#sec(15,story,"三种问法放在一起","Three interviews side by side")
#bi[想认的始终是同一张接线图。提问者点名的始终是若干条边的乘积。每个回答同样只占一位。][The target is always the same wiring. The questioner always names an edge product. Each reply costs one bit.]
#pic("lengths",bi("每排合计 720 张。上排不限时、不翻档。中排允许提问者指定时限。下排不限时，允许实验室查一格，每题只点名两条边。","Each row totals 720 maps. Top, no deadline and no file. Middle, optional deadlines. Bottom, one file entry and two-edge questions without a deadline."))
#bi[最低的最坏问数依次是 15、11、10。每一排都给出一种最坏情形最优的提问法，只有最下面一排还证明了等概率时平均最优。][The optimal worst cases are 15, 11 and 10. Each row exhibits a worst-case optimal tree. We proved mean optimality for the bottom row as well.]
#fine[#bi[每个问题单独获得相应的实验权限。提问者不会积攒原始符号。完整树与长度见 #data("trees")、#data("lengths")。][The laboratory allowance applies anew to each question. The questioner accumulates no raw signs. See #data("trees") and #data("lengths").]]

#sec(16,mail,"如果只能给实验室寄一封信","If you can send only one letter")
#bi[现在固定最后一种规则，每个问题只点名两条不同的边，时间不限，可翻一格。若每次收到答复都得等一年，十问未必赢。把所有问题预先写进一封信，最少写几题？][Fix the last rule. Name two distinct edges per question, with one file entry and no deadline. If a reply takes a year, ten sequential questions may be unattractive. How many questions must a single letter contain?]
#result[#bi[下面 18 题够用。实验员依次填 1 或 0，分别代表能和不能。][These 18 questions suffice. Fill in 1 for yes and 0 for no, in order.]]
#align(center)[`BC DE EF GH AJ JK DL KL CM`\
`DM FO GO NO FP GP PQ IR QR`]
#bi[图甲的回信是 `100111111001011111`。按这串数反查 #data("fixed")，只会查到 `024318657`。720 行的回信没有重复。][Map A replies `100111111001011111`. Looking up this string in #data("fixed") returns only `024318657`. No two of the 720 rows have the same reply.]

#bi[为什么不能再少写一题？先把 $binom(18,2)=153$ 道双边题写成回答列，删掉常数列，合并相同的列，只剩 69 种。挑题时必须确保每一对不同地图至少分开一次。][Why can’t we omit a question? Of $binom(18,2)=153$ two-edge questions, only 69 columns remain after discarding constants and merging repeats. Each pair of different maps must be distinguished at least once.]

#sec(17,mail,"让两张几乎一样的答卷来作证","A pair that is hard to separate")
#bi[拿 `051327648` 和 `052317648` 来比。69 道题中，它们只在 `AB`、`AJ`、`BJ` 上回答不同。任何固定问卷，三题中至少得选一题。][Compare `051327648` with `052317648`. Among the 69 representative questions their replies differ only on `AB`, `AJ` and `BJ`. Any fixed list must pick at least one of the three.]

#bi[对全部 $binom(720,2)=258840$ 对地图，列出每对能被哪些题分开。只保留有九种或更少选择的要求，去重后 1961 条。若一条要求的选择集包含另一条，保留小的。最后有 887 条。][For each of $binom(720,2)=258840$ map pairs, list all separating questions. Keep only constraints with nine options or fewer, leaving 1961 distinct sets. If one set contains another, keep the smaller. This leaves 887 constraints.]

#bi[挑一条选择少的要求，依次尝试其中每一题。选入就划掉它满足的全部要求。若试过的题都不选，就在这一支禁用它们。遇到互不相交的要求比剩余题数更多，这一支必败。][Select a short constraint and branch on its first chosen option. Remove every constraint it hits and forbid earlier options on later branches. More disjoint remaining constraints than spare questions rule out a branch.]
#result[#bi[用 17 个名额检查这 887 条，全部分支失败。删去约束只会放宽条件，因此 17 题不可能。][With 17 slots all branches fail even for these 887 constraints. Removing requirements can only help. Thus 17 cannot suffice.]]
#fine[#bi[#data("obstacles") 保留每条要求的地图证人。#src("fixed") 只用整数和集合复算。][#data("obstacles") retains a witness pair per row. #src("fixed") uses only integers and sets.]]

#sec(18,mail,"再等一封，省五题","A second letter saves five questions")
#bi[还是图甲。先给每一张图寄同样的七题。回信不同，第二封信才跟着不同。][Return to map A. Send the same seven questions on every map. The reply selects a second letter.]
#pic("letters",bi("上排寄出，下排收到。第一封回信只留下十张图。第二封再问六题，认出甲。","For each letter, questions above and replies below. The first reply leaves ten maps. Six more questions identify A."))
#bi[第一封的 $2^7=128$ 种理论答复里，实际只出现 104 种。15 张图到这里已经认出。其余每一组都有一份至多六题的补充问卷。][Of $2^7=128$ potential replies, 104 occur. Fifteen maps are identified immediately. Every other group has a follow-up questionnaire of at most six questions.]
#result[#bi[两轮最多答 13 位。第一封的问题全在收到任何答复之前写好。第二封也一样，不能答到一半又改题。][Two rounds cost at most 13 bits. Commit to the entire first letter before any response. Likewise the second cannot be edited halfway through its reply.]]
#fine[#bi[同一张图在六轮里可能只花九问。选离线实验的第 06 项，可以按封回放。][The same map may take only nine questions in six rounds. Tab 06 in the offline lab replays complete letters.]]

#sec(19,mail,"要排除多少封信，才能说最少？","How to rule out every shorter plan")
#bi[反设两封信、共 12 题够用。如果第一封信里已有 $j$ 题，按它们的回答分组，每组必须至多有 $2^(12-j)$ 张图。任何可能的下一题，都可以挪到这 $j$ 题之后立刻问。][Suppose two letters with 12 questions in total suffice. After any $j$ questions from the first letter, each reply group must contain at most $2^(12-j)$ maps. Any further question in that letter could come immediately next.]

#bi[故一题若会留下过大的组，它也不能放在同一封信的末尾。一题若在每个组内都恒定，删去无妨。其余只按固定次序选，避免重复排列。以下列出按这个规则要核对的第一封信。][A question leaving an oversized group cannot appear later in this letter either. A question constant within every current group can be omitted. Generate the others in a fixed order to avoid permutations. This leaves the following first letters to check.]
#tab((1fr,1.5fr,1fr,1.5fr),bi("题数","Length"),bi("候选数","Lists"),bi("题数","Length"),bi("候选数","Lists"),
[1],[69],[5],[1 434 090],[2],[2 346],[6],[1 116 575],[3],[51 555],[7],[125 184],[4],[479 579],[8],[228])
#bi[没有更长的。对每封信的每种可能答复，分别尝试用余下题数排一份固定问卷。只要一种答复失败就淘汰这封信。3 209 626 封全被淘汰。][No longer prefix survives. For each possible reply, separately try a fixed second letter within the remaining budget. A single failed reply eliminates the opening. All 3 209 626 openings fail.]
#fine[#bi[第二封也用同样的剪枝，但必须用同一套问题把该分支里所有地图分开。#link(files+"two_rounds.cpp")[`two_rounds.cpp`] 没有合并对称图。][Apply the same pruning inside the last batch, which must use one common list for its whole branch. #link(files+"two_rounds.cpp")[`two_rounds.cpp`] uses no symmetry reduction.]]

#sec(20,mail,"究竟要等几轮？","How many rounds do we really need?")
#bi[还剩 $d$ 个答复位、$r$ 次往返。挑一封长 $j$ 的信，把当前候选按整封回信分成若干组。每一组都要能在 $d-j$ 位和 $r-1$ 轮内完成。单张图直接结束，没轮数而还有多张图就失败。][Given $d$ reply bits and $r$ rounds left, choose a letter of length $j$. Split the maps by the entire reply. Every group must finish in $d-j$ bits and $r-1$ rounds. One map ends the search. Multiple maps at zero rounds fail.]
#pic("mail",bi("一题点名两条边，可翻一格。每根柱子都是能做到且不能再低的最坏问数。虚线是十位下界。","Two edges per question, one file entry allowed. Each bar is the exact minimum worst-case cost. Dashed line, ten-bit lower bound."))
#bi[照上页的方法枚举每一轮。这次有十个名额，五轮无解。六轮能做到，且 304 张问九次，416 张问十次。三轮时，先问 `IJ DL CM GO`，剩下两轮至多再问七次。][Enumerate batches as before. With ten slots, five rounds fail. Six succeed with 304 maps at nine and 416 at ten. In three rounds ask `IJ DL CM GO` first. The remaining two rounds cost at most seven more questions.]
#fine[#bi[增加轮数可以不用。三轮上界和五轮下界一起定住了第四、五根柱子。#src("rounds")，#data("batches") 。][Extra rounds are optional. The three-round upper bound and five-round obstruction fix bars four and five. #src("rounds"), #data("batches").]]

#sec(21,last,"谁从哪儿得到了信息？","Who learned what?")
#bi[实验室认识自己的接线，访谈者想知道接线。设 $W$ 是真图，$X$ 是十八个符号，$R$ 是整段回信。所有问题都由过往回答决定。][The lab knows its wiring. The interviewer wants to know it. Write $W$ for the map, $X$ for the eighteen signs and $R$ for the complete reply stream. Questions are determined by past replies.]
$ H(R|W)=0, quad I(R;X|W)=0. $
#bi[用一套认图必胜的问法，地图反过来也由回信确定。若一开始每张图等可能，][A successful interview also makes the map a function of its replies. With all maps initially equiprobable,]
$ H(W|R)=0, quad I(R;W)=log_2 (720) approx 9.492 " bits". $
#result[#bi[同一封回信，对地图能交代得一干二净。给定地图，它对十八个符号却一无所泄。][The very same replies tell us the entire map. Given that map they reveal nothing about the eighteen signs.]]

#bi[如果符号与地图原本相关，知道地图当然也能帮助猜符号。若没人告诉你哪些任务能保证完成，只把一次实验里的沉默交给你，不能从沉默推出“不可能”。][If signs and map are correlated, learning the map may help predict signs. And if nobody certifies feasibility, mere silence in a single experiment does not establish impossibility.]

#sec(22,last,"从经验反推它得以成立的条件","Learning the conditions of experience")
#bi[把第一篇和这一篇并排看，会看到两次反转。第一次，完整档案已经决定答案，但来不及读。再做一次实验，改变了得到答案的成本。第二次，连一次实验的结果也不给，关于哪些实验做得到的回答，反而能画出地图。][The two essays reverse the problem twice. First, an archive determines the answer but takes too long to read. A new experiment changes the cost of knowing. Then we withhold every outcome. Replies about which experiments would work reveal the map.]

#bi[康德追问经验何以可能。这里能往回走一点，研究一个有边界的问题。若先给定一族可能的仪器和世界，哪些经验能够发生、哪些保证做不到，这组限制是否反过来决定世界的一部分结构？][Kant asks about the conditions of possible experience. We can travel partway in the reverse direction. Given a family of instruments and worlds, do the limitations on what can be guaranteed determine part of the world’s structure?]
#result[#bi[这个小宇宙里的答案，取决于你能给问题里的每个词下多明确的定义。连“来得及”三个字，都藏着一张距离表。][In this small world even the words “in time” encode distances. The inference depends on exactly what operations those words allow.]]

#bi[我们预先知道有两个带标签的圈和三个对齐点，也相信实验员从不误报。拿走这些假定，就要另做辨识证明。这里没有从有限经验推出无条件的先天必然性。][We assumed two labelled cycles, three shared sites and a truthful laboratory. Alter those assumptions and identification needs a new proof. The experiment establishes no unconditional a priori necessity.]
#fine[#bi[哲学背景见 #link("https://www.cambridge.org/core/books/abs/critique-of-pure-reason/introduction-as-in-the-second-edition/3A5B11F648925E1FB86C32D1138D42CD",text(fill:blue,"《纯粹理性批判》第二版导言 B1–2"))。另见 #other 。][See Kant, #link("https://www.cambridge.org/core/books/abs/critique-of-pure-reason/introduction-as-in-the-second-edition/3A5B11F648925E1FB86C32D1138D42CD",text(fill:blue,"Critique of Pure Reason, B1–2")), and #other.]]

#let faults=bi("回信有错","FALLIBLE REPLIES")
#sec(23,faults,"他把同一句话错说了两遍","When the same mistake comes twice")
#bi[假定实验员句句可靠，未免太方便了。固定一封信，仍然每题点两条边，实验室能翻一格。现在寄信途中可能抄错一位。另一种情况是实验室对某一类问题一直判断反了。][Let us relax the convenient assumption of perfect replies. Send one fixed letter, with two edges and one file entry per test. A bit might be copied wrong in transit. Or the laboratory may consistently get one kind of question backwards.]

#bi[挑出 `014358627` 和 `015348627`。在 69 种不同的问法里，只有 EF、EO、FO 能分开它们。前一张全答能，后一张全答不能。][Take `014358627` and `015348627`. Only EF, EO and FO of the 69 tests distinguish them. All three give yes on the first wiring and no on the second.]
#pic("errors",bi("只列两张图回信不同的位置。橙色格子都答反了。其余位置都如实填写，且两图相同。","Only positions distinguishing the two maps appear here. Orange cells are reversed. All other positions agree and are truthful."))

#bi[左边只错一位，取多数就够了。可同一个 FO 若总出错，两个世界都能寄来 `100`。右边换掉重复的 FO，两种解释终于分开。][For this pair a majority on the left corrects one slip. But if a test can stay wrong, both maps can send `100`. Replacing the repeated FO on the right separates the two stories.]
#fine[#bi[两题在 720 张图上的正确回答逐一相同，就算同一类。右边问卷能容忍任意一类答反。其余题都得如实回答。][Two questions count as one class if their correct answers agree on all 720 maps. The right list tolerates any one inverted class, with all others truthful.]]

#sec(24,faults,"一处笔误值几道题？","The price of a single slip")
#bi[把每张地图的正确回信排成一行。两行对应位置上有多少个不同，就是汉明距离。整封信里，至多 $e$ 位会答反，另有至多 $u$ 个位置损坏、读不出来。损坏的位置看得见。][Write out the correct replies for each map. The number of positions where two rows disagree is their Hamming distance. Allow at most $e$ inverted replies and $u$ erasures. We know which positions were erased.]
#result[#bi[保底认图的充要条件是任意两行至少相差 $d=2e+u+1$ 位。][Identification is guaranteed exactly when all distances are at least $d=2e+u+1$.]]

#bi[若两图至多差 $2e+u$ 格，先擦去至多 $u$ 个差处。把余下的差处平分给两张图各自答错，能收到同一封信。反过来，若真有共同回信，两边的错误加上擦掉的格子就得盖住所有差处。][If the distance is at most $2e+u$, erase up to $u$ disagreements. Divide what remains between the two maps, at most $e$ inversions apiece, to produce the same reply. Conversely any common reply accounts for every disagreement by an erasure or an inversion on one side.]
#tab((1.85fr,.56fr,.9fr),bi("容许的差错","Allowed damage"),[$d$],bi("最少题数","Minimum"),
bi("没有","None"),[1],[18],
bi("一处读不出","One erasure"),[2],[24],
bi("一处答反","One inversion"),[3],[37],
bi("两处答反","Two inversions"),[5],[60])
#fine[#bi[这里按每一次答复计错，可重复问。错在同一种判断上另见 #to(27)。][Here errors count per occurrence. Repeated questions are allowed. For a persistent fault see #to(27).]]

#sec(25,faults,"二十四对图，给每道题定价","Twenty-four pairs set the price")
#bi[只看 #data("pairs24") 里的 24 对地图。每行列出能分开这一对的所有问题。把前六行抄在这里。][Use just the 24 pairs in #data("pairs24"). Each row lists all the tests distinguishing that pair. Here are the first six.]
#tab((1fr,1fr,1.16fr),bi("地图一","Map 1"),bi("地图二","Map 2"),bi("能分开的题","Distinguishers"),
[`051327648`],[`052317648`],[AB AJ BJ],
[`024371658`],[`042371658`],[AJ AK JK],
[`015348672`],[`025348671`],[BC BL CL],
[`018342675`],[`081342675`],[CK CL KL],
[`027314658`],[`027315648`],[DE DM EM],
[`041357628`],[`041375628`],[DM DN MN])
#bi[例如 AJ 可以给前两行各添一格距离。查完全部 24 行，69 种题里有 51 种出现两次，18 种一次都不出现。问 $L$ 次，每次最多给两行添一格。][AJ adds one unit of distance to each of the first two rows. Across all 24 rows, 51 tests occur twice and 18 never occur. Each of $L$ questions adds at most two units altogether.]
#result[$ 24d <= 2L quad arrow.r.double quad L>=12d. $]
#bi[距离 2 的 24 题和距离 5 的 60 题都取到了等号。问卷首尾相接，每对地图的距离相加。所有偶数距离用若干份 24 题。奇数距离从 5 起，用一份 60 题再接若干份 24 题。][The 24-test list for distance 2 and the 60-test list for distance 5 attain equality. Concatenation adds distances for each pair. Use copies of the first for every even distance. For odd distances from 5 on, start with the second and append copies of the first.]
#fine[#bi[具体题名见 #data("reliable")。核对上界时检查全部 258840 对图。][For the lists see #data("reliable"). All 258840 pairs are checked for each upper bound.]]

#sec(26,faults,"为什么偏偏差一题？","Why exactly one extra question?")
#bi[距离 3，按上页算该要至少 36 题。假设恰好 36 题。每题都必须分开两行，每行都必须恰好得到三分。那 18 种一次也不出现的题，连问一次都不行。][Distance 3 needs at least 36 tests. Suppose there are exactly 36. Every test must serve two rows, each row must score exactly three and all 18 unused tests must stay unused.]

#bi[记 $x_q$ 为题 $q$ 出现的次数。看前两行就有][Let $x_q$ count occurrences of test $q$. The first two rows already give]
$ x_"AB"+x_"AJ"+x_"BJ" = x_"AJ"+x_"AK"+x_"JK" = 3. $
#bi[给每个剩余变量画上整数范围 0 到 3。那 24 行都不能超过 3。另从 #to(17) 的 887 行删去禁用题，去重并删掉包含别行的行，还剩 398 行，各行都得至少为 3。][Give each remaining variable the integer range 0 to 3. Each of the 24 rows sums to at most 3. Remove the banned tests from the 887 rows of #to(17), deduplicate and discard supersets. Each of the remaining 398 rows must sum to at least 3.]

#bi[用同一行其他项的下限收紧一项的上限，或用其他项的上限抬高它的下限。矛盾就退回，收紧不动就挑一项，分支试遍余下整数。][In an upper constraint subtract the other lower limits to tighten one upper limit. Reverse the rule for a lower constraint. Reject contradictions. When nothing tightens, branch on every remaining integer for a variable.]
#result[#bi[#src("reliability") 遍历 2008 个搜索节点，36 题无解。37 题已有一份可行问卷，故最少 37。][After 2008 search nodes #src("reliability") rules out 36. The explicit list of 37 attains the minimum.]]
#fine[#bi[合起来，最少题数在 $d=1,3$ 时为 18、37，其余正整数一律 $12d$。][In sum, the minima are 18 and 37 for $d=1,3$ respectively, and $12d$ for every other positive integer.]]

#sec(27,faults,"如果错的是一种判断","When a whole class goes wrong")
#bi[现在允许至多一类问题始终答反。不管问几遍，同一类都只得到同一个回答。只算不同类，仍需任意两张图至少有三处不同。][Now at most one class of question is persistently inverted. Every repetition of that class yields the same answer. Counting distinct classes, we again need three differences between every two maps.]

#bi[有些图对一共只差三处，例如 #to(23) 的 EF、EO、FO。那就三题全得问。把所有这样的必选题收起来，已有 30 种。][Some pairs differ on only three tests, like EF, EO and FO in #to(23). All three are mandatory. Taking the union of the forced choices gives 30 tests.]

#bi[一行还缺 $r>0$ 分时，至少再选其中 $r$ 题。等价地，从这行剩余的题里任删 $r-1$ 道，都还要选中至少一道。这样又回到了 #to(17) 的问题。][If a row still lacks $r>0$ units, at least $r$ of its available tests must be chosen. Equivalently, every set left after deleting any $r-1$ of them must be hit. This brings us back to #to(17).]

#result[#bi[用同样 887 行，化简得到 309 条要求。再加 18 题仍无解，搜索 6214 个节点。加 19 题就够，故最少 49 类。][From the same 887 rows we obtain 309 constraints after simplification. A search of 6214 nodes rules out 18 extra tests. Nineteen suffice, so the minimum is 49 classes.]]
#bi[这也是 #to(23) 右图的问卷。#data("reliable") 的 `once` 行给出全部 49 题。][This is the list on the right of #to(23). Row `once` of #data("reliable") gives all 49 questions.]
#fine[#bi[37 和 49 都只针对一次寄出的固定问卷。允许逐题追问时，这两个下界不直接适用。][Both 37 and 49 concern a single fixed letter. These lower bounds do not directly apply to adaptive interviews.]]

#sec(28,faults,"哪一种错误会让地图永远消失？","Which errors hide a map forever?")
#bi[再容许第二类问题也一直答反。拿 #to(23) 那对图，把三个问题都问一遍。前一张图的 EF 答反，后一张图的 EO 与 FO 答反。][Allow a second persistently inverted class. Take the pair in #to(23). Invert EF for the first map and both EO and FO for the second.]
#tab((1.17fr,.84fr,1.1fr,.8fr),bi("接线","Map"),bi("原答","Ideal"),bi("答反","Inverted"),bi("收到","Received"),
[`014358627`],[`111`],[EF],[`011`],
[`015348627`],[`000`],[EO FO],[`011`])
#bi[其余 66 种问法本来就全同。现在即使边问边改、追问到天荒地老，连下一步能收到什么回答也完全相同。][The other 66 tests already agree. Now even an indefinitely long adaptive interview receives identical answers at every step.]
#result[#bi[最多抄错两位，60 题保证查清。两类判断一直错，任何问数都无法保证查清。][Two isolated slips can be corrected with 60 questions. Two persistently wrong classes defeat any number of questions.]]

#bi[这一区别也在限定前面的哲学解释。回信透露的是接线和报告方式合起来的性质。要从中单独读出接线，必须说明自己肯相信实验室的哪一部分。][This limits the philosophical reading. Replies depend jointly on wiring and reporting behaviour. To infer wiring alone we must specify exactly which features of the reporting process we trust.]
#fine[#bi[这里始终限于双边题、一格档案、无时限。加入另一类实验，须重新检查这对图。][Two edges, one file entry, no deadline throughout. With other experiments the pair must be checked again.]]

#sec(29,refs,"挑一张图来推翻它","Put a map to the test")
#bi[#lab ，解压打开 `index.html`。第 05 项选择甲图，按次提问，对照 #to(5)。换成任意一张图，试试哪种规则先认出来。第 06 项改变轮数。第 07 项让 FO 一直答反，先用 37 题，再换成 49 题。][Use the #lab. Unzip and open `index.html`. On tab 05 select map A and compare each question with #to(5). Swap maps and see which rule finishes first. Change the rounds on tab 06. On tab 07 invert FO persistently and compare 37 with 49 questions.]
#tab((1.58fr,1.5fr),bi("核对对象","Test"),bi("表格","Table"),
bi("三棵提问树","Three trees"),[#data("trees")],
bi("时钟的组合","Clock menus"),[#data("clocks")],
bi("十问失败的八行","Eight obstructions"),[#data("ten_limit")],
bi("固定问卷的全部回答","Fixed replies"),[#data("fixed")],
bi("排除十七题","Against 17 tests"),[#data("obstacles")],
bi("每封信的分支","Letter by letter"),[#data("batches")],
bi("24 对图的下界","24 lower-bound pairs"),[#data("pairs24")],
bi("容错问卷","Robust lists"),[#data("reliable")])
#bi[重放一棵树足以核对上界。要核对下界，还要确认没有漏掉没被那棵树选用的问题。#readme 分别说明了两种核对办法。][Replaying one tree checks an upper bound. For a lower bound you must also account for questions that tree never asked. The #readme distinguishes the two checks.]
#fine[#bi[全部为合成实验。问题列、整数计数和决策树均可从九点接线规则生成。未经同行评议，未作首创性判断。][Synthetic experiment. All columns, counts and trees follow from the nine-site wiring rules. No peer review or priority claim.]]
