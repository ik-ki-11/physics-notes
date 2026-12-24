"""Regenerate the figures from CSV. Use --language en without a CJK typeface."""
from pathlib import Path
import argparse
import os
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
from matplotlib import pyplot as plt
from matplotlib import font_manager
from matplotlib.ticker import FixedLocator, FuncFormatter

HERE = Path(__file__).resolve().parent
OUT = HERE/"figures"
NAVY, TEAL, RUST = "#17364B", "#006F69", "#C14D25"
INDIGO, GREY, GRID = "#505AA3", "#506373", "#DAE4E7"
DARK = "#1E2F41"
ZH = False


def tr(cn,en):
    return cn if ZH else en


def load(name):
    return np.genfromtxt(HERE/"data"/(name+".csv"),delimiter=",",names=True,dtype=None,encoding="utf-8")


def setup(language):
    global ZH
    ZH = language == "zh"
    fonts = ["DejaVu Sans"]
    if ZH:
        custom = os.getenv("NOTES_CJK")
        if custom:
            font_manager.fontManager.addfont(custom)
            family = font_manager.FontProperties(fname=custom).get_name()
        else:
            available = {f.name for f in font_manager.fontManager.ttflist}
            family = next((f for f in ["Hiragino Sans GB","Noto Sans CJK SC","Source Han Sans SC",
                                       "Microsoft YaHei","WenQuanYi Micro Hei"] if f in available),None)
        if not family:
            raise RuntimeError("Set NOTES_CJK to a CJK .ttf, .otf or .ttc, or choose --language en.")
        fonts.append(family)
    mpl.rcParams.update({
        "font.family":fonts,"font.size":9.0,"text.color":DARK,"axes.labelcolor":DARK,
        "axes.labelsize":9.1,"axes.titlesize":9.8,"axes.titleweight":"bold",
        "axes.titlepad":10,"axes.spines.top":False,"axes.spines.right":False,
        "axes.edgecolor":"#8799A1","axes.linewidth":.68,"mathtext.fontset":"dejavusans",
        "axes.axisbelow":True,"axes.grid":True,"grid.color":GRID,"grid.linewidth":.6,
        "xtick.color":GREY,"ytick.color":GREY,"xtick.labelsize":8,"ytick.labelsize":8,
        "xtick.major.size":3,"ytick.major.size":3,"lines.linewidth":1.8,"xtick.minor.visible":False,
        "legend.fontsize":8.,"legend.frameon":False,"svg.hashsalt":"finite-observations",
        "svg.fonttype":"path","savefig.facecolor":"white","figure.facecolor":"white",
    })


def save(fig,name,preview=False):
    base = OUT/(name+"-"+tr("zh","en"))
    fig.savefig(str(base)+".svg",metadata={"Date":None,"Creator":"OpenAI Codex / Matplotlib"})
    # Matplotlib splits long paths into lines, some ending with whitespace.
    path = base.with_suffix(".svg")
    path.write_text("\n".join(line.rstrip() for line in path.read_text(encoding="utf-8").splitlines())+"\n",
                    encoding="utf-8")
    if preview:
        fig.savefig(str(base)+".png",dpi=230,metadata={"Software":"Matplotlib"})
    plt.close(fig)


def canvas(height=3.15):
    fig,ax = plt.subplots(figsize=(7.15,height))
    fig.subplots_adjust(left=.102,right=.971,bottom=.185,top=.884)
    return fig,ax


def split(height=3.04):
    fig,axes = plt.subplots(1,2,figsize=(7.15,height))
    fig.subplots_adjust(left=.084,right=.975,bottom=.188,top=.848,wspace=.31)
    return fig,*axes



def logaxis(ax,ticks):
    ax.set_xscale('log')
    ax.set_xticks(ticks,[f'{v:g}' for v in ticks])
    ax.tick_params(which='minor',bottom=False)


def label(ax,x,y,s,c=NAVY,ha='left',sz=8.7):
    ax.text(x,y,s,color=c,ha=ha,va='center',size=sz)


def select(table,**where):
    good=np.ones(len(table),dtype=bool)
    for k,v in where.items():
        good &= table[k]==v
    return table[good]


def tag(ax,x,y,dx,dy,s,color):
    ax.annotate(s,(x,y),(dx,dy),ha='center',va='center',color=color,size=8.6,
                arrowprops=dict(arrowstyle='-',color=color,lw=.8,shrinkB=4))



def clock():
    t=load("clock")
    fig,a,b=split(3.0)
    fig.subplots_adjust(left=.066,right=.979,wspace=.29,top=.85,bottom=.193)
    a.set_title(tr("一把尺，七个时刻","One ruler at seven redshifts"),loc="left")
    a.set_xlabel(tr("红移 z","Redshift z"))
    a.set_xlim(.15,2.5)
    a.set_ylim(27.15,35.9)
    a.set_xticks([.3,.7,1.1,1.5,1.9,2.3])
    a.axhline(t["mean"][0],color=GREY,ls=(0,(3,3)),lw=1)
    a.axhspan(t["mean"][0]-t["sigma"][0],t["mean"][0]+t["sigma"][0],color="#FCECE4")
    for sl,col,ma in [(slice(1,None),TEAL,'o'),(0,RUST,'D')]:
        a.errorbar(t["z"][sl],t["mean"][sl],yerr=t["sigma"][sl],color=col,
                   marker=ma,ms=5,lw=1.2,ls='none',capsize=3)
    label(a,.24,28.55,tr("菱形为 V","Diamond    V"),RUST)
    label(a,.24,27.62,tr("圆点为 g","Circles         g"),TEAL)
    label(a,1.15,34.93,"34.12",TEAL)
    label(a,1.82,28.12,"28.74",TEAL)
    label(a,1.89,32.81,"32.04",RUST)
    b.set_title(tr("尺度因子增长速度的下界","Lower bounds on expansion speed"),loc='left')
    b.grid(axis="y",visible=False)
    b.set_xlabel(tr("相对 z = 0.934 的增幅（%）","Gain over z = 0.934  (%)"))
    b.set_xlim(0,15.4)
    b.set_ylim(-.15,2.25)
    b.set_xticks([0,3,6,9,12,15])
    b.set_yticks([])
    r=select(load("robustness"),input="release")[0]
    for i,(h,color,nd) in enumerate([(r["min_accel"],RUST,tr("后来某时   z ≤ 0.295","Some later time    z ≤ 0.295")),
                                     (r["min_decel"],TEAL,tr("更早   z = 2.33","Earlier    z = 2.33"))]):
        y=.48+i
        g=100*np.expm1(h)
        b.barh(y,g,height=.24,color=color)
        label(b,.04,y+.31,nd,NAVY)
        label(b,g+.23 if i==0 else g-.35,y,f"≥ {np.floor(g*100)/100:.2f}%",
              color if i==0 else 'white','left' if i==0 else 'right',8.5)
    label(b,.05,.015,tr("95% 同时界，允许空间曲率","Simultaneous 95% bounds with curvature"),GREY,sz=8)
    save(fig,"clock",True)


def quartet():
    t=load('quartets')
    fig,a=canvas(3.1)
    fig.subplots_adjust(left=.078,right=.97,top=.815,bottom=.17)
    a.set_title(tr("同六个读数，十五次反推","Six radial readings, fifteen inversions"),loc="left")
    a.grid(axis="x", visible=False)
    for i,r in enumerate(t):
        if r["status"]=="unique":
            color=RUST if r["p"]<0 else TEAL
            a.vlines(i,0,r['p'],lw=1.4,color=color)
            a.scatter(i,r["p"],s=25,color=color,zorder=5)
            label(a,i,r['p']+(-1.6 if r['p']<0 else 1.7),f"{r['p']:.2f}",color,"center",7.9)
        else:
            a.scatter(i,0,marker="x",s=30,lw=1.3,color=GREY,zorder=4)
    a.axhline(0,color=GREY,lw=.7)
    a.set_ylim(-14.7,15.8)
    a.set_yticks([-12,-8,-4,0,4,8,12])
    a.set_xticks(range(len(t)),[str(v) for v in t["nodes"]],fontsize=7.8)
    a.set_xlim(-.62,len(t)-.38)
    a.set_xlabel(tr("径向读数编号（按红移递增）","Radial reading IDs in increasing redshift order"))
    label(a,-.35,13.7,tr("纵轴为指数 p     ×  表示无精确解",
                          "Exponent p     ×  no exact solution"),GREY)
    save(fig,'quartets')


def powers():
    fig,a,b=split(3.2)
    fig.subplots_adjust(left=.072,bottom=.19,wspace=.26,top=.86)
    a.set_title(tr("给定 n，哪个 p 拟合最好？","Which p fits best at fixed n?"),loc="left")
    t=load("slices")
    a.fill_between(t["n"],t["lower384"],t["upper384"],color="#B0D6CE")
    a.plot(t["n"],t["p"],lw=1.15,color=TEAL)
    a.set(xlim=(-2.1,4.52),ylim=(-2.55,3.63),xticks=range(-2,5),yticks=range(-2,4))
    a.set_xlabel(tr("红移指数 n","Redshift exponent n"))
    a.set_ylabel("p",rotation=0,labelpad=6)
    a.scatter([3],[2],marker='*',s=105,color=RUST,zorder=6)
    f=select(load('models'),sample='all',model='free')[0]
    a.scatter([f['n']],[f['p']],s=32,color=NAVY,zorder=5)
    tag(a,f['n'],f['p'],1.67,-1.9,tr("两个指数都自由","Free exponents"),NAVY)
    tag(a,3,2,.6,2.88,tr("基准 (2, 3)","Reference  (2, 3)"),RUST)
    label(a,-1.85,1.86,tr("色带按各切片单独计算","Band computed in each slice"),GREY,sz=7.9)
    b.set_title(tr("放开 n，谷底变宽","With n free the trough widens"),loc="left")
    b.set(xlim=(-8,10),ylim=(-.3,10),xticks=range(-8,11,3),yticks=[0,2,4,6,8,10])
    b.set_xlabel(tr("膨胀率指数 p","Expansion exponent p"))
    b.set_ylabel("ΔQ",rotation=0,labelpad=11)
    for name,c,ls,lk in [('all',TEAL,'-',tr('全部 13 条','All 13')),
                         ('radial',INDIGO,'--',tr('径向 6 条','Radial 6'))]:
        fl=select(load("profiles"),sample=name)
        b.plot(fl['p'],fl['delta'],color=c,ls=ls,label=lk)
    b.axhline(3.84146,color=GREY,ls=(0,(2,2)),lw=.9)
    label(b,8.85,4.59,'3.84',GREY,'right',8)
    b.legend(loc='upper left',bbox_to_anchor=(.205,.985),borderaxespad=0)
    save(fig,"powers",True)


def check():
    fig,a,b=split(3.12)
    fig.subplots_adjust(left=.078,bottom=.2,wspace=.33,top=.855)
    a.set_title(tr("基准模型也会给出改善","Gains under the reference law"),loc="left")
    t=load('null_draws')
    h=t['Q23']-t['Qfree']
    value=load("null_check")[0]['delta']
    edges=np.r_[np.arange(0,4,.4),value,np.arange(4.4,14.01,.4)]
    counts,_=np.histogram(h,bins=edges)
    for x,y,n in zip(edges[:-1],edges[1:],counts):
        a.bar(x,n,width=y-x,align="edge",color=TEAL if x<value else RUST,ec='white',lw=.6)
    a.axvline(value,ls='--',lw=1,color=RUST)
    a.set_xlim(-.15,12.2)
    a.set_ylim(0,max(counts)*1.12)
    a.set_xlabel(tr("放开两个指数后的 Q 降幅","Drop in Q with both exponents free"))
    label(a,5.03,max(counts)*.87,'590 / 4,096',RUST)
    label(a,5.03,max(counts)*.7,tr("改善至少这么大","at least as large"),RUST)
    label(a,5.03,max(counts)*.53,tr("观测值  4.08","Observed   4.08"),NAVY)
    b.set_title(tr("拿掉最远的红移箱","Holding out the last redshift bin"),loc="left")
    t=load('extrapolation')
    b.set_yscale('log')
    b.set(xlim=(1.14,3.1),ylim=(1.4,19000),xticks=[1.2,1.5,2,2.5,3])
    b.set_xlabel(tr("至最远点的对数增幅 T","Log rise T to the last point"))
    b.plot(t['T'],t['Q_train'],color=TEAL,marker='o',ms=3.5,lw=1.4)
    b.plot(t['T'],t['Q_test'],color=RUST,marker='D',ms=3.5,lw=1.4)
    label(b,1.32,6100,tr("留出两条的损失","Test loss, 2 readings"),RUST,sz=8.)
    label(b,2.03,12.3,tr("训练 11 条","Training loss, 11"),TEAL,sz=8.)
    save(fig,"checks")


def twins():
    t=load("hidden")
    fig,a,b=split(3.18)
    fig.subplots_adjust(left=.085,right=.968,bottom=.19,wspace=.33,top=.836)
    for ax in (a,b):
        ax.axvspan(.616,.796,color="#F2F6F6")
        ax.axvline(.706,color=GREY,ls=(0,(3,2)),lw=1,zorder=1)
        ax.axhline(0,color=GREY,lw=.78)
        ax.set_xticks([.60,.65,.706,.76,.81],["0.60","0.65","0.706","0.76","0.81"])
        ax.set_xlim(.587,.825)
        ax.set_xlabel(tr("红移 z","Redshift z"))
    a.set_title(tr("径向读数的改变量","Change in radial distance ratio"),loc='left')
    b.set_title(tr("同一红移，加速还是减速？","At the same z, which sign of q?"),loc="left")
    a.set_ylim(-.043,.052)
    a.set_yticks([-.04,-.02,0,.02,.04])
    b.set_ylim(-.43,.415)
    b.set_yticks([-.3,-.2,-.1,0,.1,.2,.3])
    for cur,col,sty in [('minus',TEAL,'-'),('plus',RUST,(0,(4,1.5)))]:
        a.plot(t['z'],t['u_'+cur]-t['u_base'],color=col,ls=sty,lw=1.6)
        b.plot(t['z'],t['q_'+cur],color=col,ls=sty,lw=1.65)
    a.scatter([.706],[0],s=35,color=NAVY,zorder=5,ec='white',lw=.8)
    tag(a,.706,0,.647,.044,tr("两条曲线在这里相交","Same reading here"),NAVY)
    for y,col,ax,ay,txt in [(-.2,TEAL,.766,-.375,tr("加速   −0.2","−0.2   speeding up")),
                           (.2,RUST,.647,.354,tr("减速   +0.2","+0.2   slowing down"))]:
        b.scatter([.706],[y],s=30,color=col,zorder=5,ec='white',lw=.75)
        tag(b,.706,y,ax,ay,txt,col)
    save(fig,'twins',True)


def precision():
    from math import erfc
    fig,a,b=split(3.1)
    fig.subplots_adjust(left=.074,bottom=.195,wspace=.295,top=.85)
    t=load("hidden")
    a.set_title(tr("该把下一把尺放在哪里？","Where should a new reading go?"),loc="left")
    b.set_title(tr("只允许再测一次","One additional observation"),loc='left')
    z=t['z']
    y=np.abs(t["u_minus"]-t["u_plus"])
    a.fill_between(z,0,y,color="#DAF0EB")
    a.plot(z,y,color=TEAL,lw=1.8)
    a.set(xlim=(.60,.815),ylim=(0,.084),xticks=[.62,.66,.706,.75,.79])
    for i,ctr in enumerate([.706-.09/np.sqrt(5),.706+.09/np.sqrt(5)]):
        a.scatter([ctr],[.06099752],s=30,color=RUST,zorder=5)
        label(a,ctr,.073,format(ctr,".5f"),RUST,'center')
    a.axvline(.706,color=GREY,lw=1,ls='--')
    a.set_xlabel(tr("红移 z","Redshift z"))
    label(a,.706,.058,tr("盲点","No gain"),GREY,"center",sz=7.2)
    z=np.geomspace(.003,.6,301)
    for w,c,ls in [(.09,TEAL,'-'),(.045,INDIGO,'--'),(.0225,RUST,':')]:
        delta=.0609975245834*w/.09
        y=[50*erfc(delta/(2*s*np.sqrt(2))) for s in z]
        b.plot(z,y,ls=ls,color=c,label=f"w = {w:.4f}".rstrip('0'))
    b.axhline(5,color=GREY,lw=.9,ls=(0,(2,2)))
    b.scatter([.01854193],[5],marker='o',s=24,color=TEAL,zorder=5)
    b.set_xlabel(tr("新读数的标准差 σ","New measurement noise σ"))
    b.set(xlim=(.003,.6),ylim=(-1.5,56))
    b.legend(loc='upper left',bbox_to_anchor=(-.025,1.037))
    b.set_yticks([0,10,20,30,40,50],["0","10%","20%","30%","40%","50%"])
    logaxis(b,[.005,.02,.1,.5])
    save(fig,"design")


def frame():
    fig,a,b=split(3.1)
    fig.subplots_adjust(left=.069,right=.979,bottom=.19,wspace=.29,top=.838)
    a.set_title(tr("二次项能否通过换系检验？","Will a quadratic response pass?"),loc='left')
    t=np.linspace(0,2,121)
    a.axhline(0,color=TEAL,lw=2)
    a.plot(t,4*t*(2-t),color=RUST,lw=1.8)
    a.scatter([0,2],[0,0],s=32,color=NAVY,zorder=5)
    a.scatter([1],[4],s=32,color=RUST,zorder=5)
    a.set(xlim=(-.08,2.08),ylim=(-.59,5.3),xticks=[0,.5,1,1.5,2])
    a.set_xlabel(tr("观察者的运动参数 t","Observer motion parameter t"))
    label(a,1,4.67,tr("两方向斜率相反","Opposite slopes"),RUST,"center")
    label(a,1,.53,tr("两方向斜率相同","Equal slopes"),TEAL,"center")
    b.set_title(tr("还能自由选择多少个系数？","How many coefficients survive?"),loc='left')
    b.set_xlabel(tr("最高次数","Degree cap"))
    t=load("ranks")
    for k,c,ls,marker in [("columns",GREY,(0,(4,2)),'s'),("null_iso",INDIGO,'-','o'),
                           ("null_all",TEAL,'-','D')]:
        b.plot(t['degree'],t[k],color=c,ls=ls,lw=1.45,marker=marker,ms=3.2)
    b.set(xlim=(.7,10.6),ylim=(-3,72),xticks=range(1,11))
    b.axvline(8,color=GREY,ls=(0,(2,2)),lw=.8)
    for y,c in [(41,GREY),(13,INDIGO),(2,TEAL)]:
        label(b,7.35 if y==41 else 8.2,y+4.4,str(y),c)
    label(b,1.28,56,tr("全部候选系数","Starting set"),GREY)
    label(b,1.28,39,tr("只看各向同性","Isotropy only"),INDIGO)
    label(b,1.28,22,tr("再加方向差异","Add unequal slopes"),TEAL)
    save(fig,'frame',True)


def mix():
    fig,a,b=split(3.03)
    fig.subplots_adjust(left=.075,right=.977,bottom=.2,wspace=.29,top=.845)
    a.set_title(tr("读数可以叠加","Linear readings add"),loc="left")
    b.set_title(tr("复合读数会留下余项","A composite reading leaves a trace"),loc="left")
    a.grid(visible=False)
    a.set_xlim(-.26,1.68)
    a.set_ylim(-.29,1.35)
    a.set_xticks([])
    a.set_yticks([])
    for side in ('left','bottom'):
        a.spines[side].set_visible(False)
    P=np.array([[.01,0],[1.03,0],[1.41,1],[.39,1]])
    for j,col,ls in [(0,TEAL,'-'),(1,INDIGO,'-'),(2,TEAL,'-'),(3,INDIGO,'-')]:
        Q=P[[j,(j+1)%4]]
        a.plot(*Q.T,color=col,lw=2.25,ls=ls)
    for m,n in [(0,2),(1,3)]:
        a.plot(*P[[m,n]].T,color=GREY,ls='--',lw=.9)
    a.scatter(*P.T,color=NAVY,s=30,zorder=4)
    for (x,y),v,s in zip(P,[-.17,-.17,.17,.17],["A","B","C","D"]):
        label(a,x,y+v,s,NAVY,"center",9.8)
    label(a,.51,-.17,tr("改变横向距离","Change transverse"),TEAL,'center',7.9)
    label(a,.07,.53,tr("径向","Radial"),INDIGO,'right',7.9)
    a.set_xlabel(tr("两条对角线的中点重合","The diagonals share a midpoint"))
    t=load("superposition")
    C=select(t,sample=13)
    x=np.linspace(0,.2,300)
    y=C["DV_base"][0]/load("readings")["sigma"][0]*((1+x)**(2/3)-1)*((1+x)**(1/3)-1)
    b.plot(100*x,y,color=RUST)
    b.scatter(100*C['a'],C['gap_root'],s=22,color=RUST,zorder=5)
    b.axhline(0,color=TEAL,lw=1.7)
    b.set(xticks=[0,5,10,15,20],xlim=(-.4,20.6),ylim=(-.06,.99))
    b.set_xlabel(tr("两个分量各自的增幅（%）","Increase of each component  (%)"))
    label(b,.83,.81,tr("加上体积距离","Including volume distance"),RUST)
    label(b,9.65,.086,tr("只看线性读数","Linear readings only"),TEAL,sz=8.0)
    tag(b,10,.22186,6.2,.46,'0.222',RUST)
    save(fig,"mix")


def angular():
    """Exact, coordinatewise extremal deviations, reading the rational certificates."""
    import csv
    from fractions import Fraction
    with (HERE/"data"/"stability.csv").open(encoding="utf-8") as stream:
        rows = list(csv.DictReader(stream))
    labels = [name for name in rows[0] if name.startswith("f") and name[1:].isdigit()]
    x = np.arange(len(labels))
    fig, ax = canvas(2.63)
    fig.subplots_adjust(left=.064,right=.985,top=.81,bottom=.229)
    ax.grid(False,axis="x")
    ax.set_axisbelow(True)
    ax.set(xticks=x,xticklabels=[k[1:] for k in labels],
           yticks=[0,4,8,12,16],xlim=(-.66,19.66),ylim=(-1,17))
    ax.tick_params(axis="x",labelsize=7.65)
    ax.set_title(tr("每格允许的最大偏差","Largest allowed error per cell"),loc="left",color=NAVY)
    values = {}
    for count in ("22","28"):
        lut = {row["target"]:float(Fraction(row["factor"])) for row in rows if row["tests"]==count}
        values[count] = np.array([lut.get(k,0.) for k in labels])
    ax.vlines(x,values["28"],values["22"],colors="#aebfc7",lw=1.4)
    ax.scatter(x,values["22"],marker="o",s=23,lw=1.2,edgecolors=RUST,facecolors="white",
               label=tr("22 次检验","22 tests"),zorder=3)
    ax.scatter(x,values["28"],marker="d",s=20,color=TEAL,lw=.7,
               label=tr("28 次检验","28 tests"),zorder=4)
    ax.legend(loc="lower right",borderpad=0,handletextpad=.32,bbox_to_anchor=(1.,1.05),
              ncol=2,fontsize=8.75,columnspacing=1.15)
    label(ax,6,16.16,"14.5",RUST,"center",8.05)
    label(ax,8,4.70,"6.5",TEAL,"center",8.05)
    ax.set_xlabel(tr("三个特征值，按从小到大排列","Three eigenvalues in ascending order"))
    save(fig,"angular",preview=True)


def render(language):
    setup(language)
    OUT.mkdir(exist_ok=True)
    for f in (clock,quartet,powers,check,twins,precision,frame,mix,angular):
        f()


if __name__ == "__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("--language",choices=["zh","en","both"],default="both")
    lang=cli.parse_args().language
    for code in (["zh","en"] if lang=="both" else [lang]):
        render(code)
