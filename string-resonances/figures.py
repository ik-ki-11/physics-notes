"""Rebuild all figures from the CSV release. No external images or network."""
import csv
from fractions import Fraction
from pathlib import Path
import os
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager as fm

ROOT=Path(__file__).resolve().parent
OUT=ROOT/"figures"
OUT.mkdir(exist_ok=True)
INK="#132E40"
MUTE="#455F72"
SUN="#AF4815"
SEA="#00766E"
SKY="#185F9F"
PURPLE="#645993"
GRID="#DDE6EB"
MILK="#FFFFFF"
LITE="#EDF6F4"


def read(name):
    with (ROOT/"data"/(name+".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def arr(rows,field):
    return np.array([float(Fraction(r[field])) for r in rows])


def language(lang):
    global zh
    zh=lang=="zh"
    choices=[os.getenv("NOTES_CJK_SANS"),"Hiragino Sans GB","Noto Sans CJK SC",
             "Source Han Sans SC","Microsoft YaHei","WenQuanYi Zen Hei"]
    known={f.name for f in fm.fontManager.ttflist}
    cjk=next((x for x in choices if x and x in known),None)
    if zh and not cjk:
        raise ValueError("Set NOTES_CJK_SANS to the family name of a Chinese font.")
    fonts=["DejaVu Sans"]+([cjk] if zh else [])
    mpl.rcParams.update({"font.family":fonts,"font.size":9.3,"text.color":INK,
      "axes.spines.right":False,"axes.spines.top":False,"axes.spines.left":False,
      "axes.spines.bottom":False,"xtick.color":MUTE,"ytick.color":MUTE,
      "xtick.major.size":0,"ytick.major.size":0,"xtick.major.pad":4.5,"ytick.major.pad":4.5,
      "axes.labelcolor":MUTE,"axes.labelpad":6,"axes.axisbelow":True,
      "grid.color":GRID,"grid.linewidth":.65,"legend.frameon":False,"legend.fontsize":8.6,
      "mathtext.fontset":"dejavusans","svg.fonttype":"path","svg.hashsalt":"resonances5",
      "savefig.facecolor":"white","figure.facecolor":"white","axes.facecolor":"white"})


def say(cn,en):
    return cn if zh else en


def save(fig,name):
    for ext in ("png","svg"):
        file=OUT/(name+("-zh." if zh else "-en.")+ext)
        fig.savefig(file,dpi=340,metadata={"Date":None,"Creator":"OpenAI Codex"}
                    if ext=="svg" else {"Software":"OpenAI Codex"})
        if ext=="svg":
            lines=file.read_bytes().splitlines()
            file.write_bytes(b"\n".join(line.rstrip() for line in lines)+b"\n")
    plt.close(fig)


def panel(ax,label,cn,en,y=1.085,size=10.1):
    ax.text(0,y,label,transform=ax.transAxes,va="bottom",weight=700,color=SEA,fontsize=10.8)
    ax.text(.092,y,say(cn,en),transform=ax.transAxes,va="bottom",fontsize=size,
            color=INK,weight=500)


def duo(height=3.15,left=.075,right=.978,bottom=.205,top=.815,gap=.117,share=.5):
    f=plt.figure(figsize=(6.55,height))
    w=right-left-gap
    a=f.add_axes([left,bottom,w*share,top-bottom])
    b=f.add_axes([left+w*share+gap,bottom,w*(1-share),top-bottom])
    return f,a,b


def line(ax,x,y,c,style="-",lw=1.85,**kwargs):
    ax.plot(x,y,linestyle=style,color=c,lw=lw,solid_capstyle="round",**kwargs)


def base(ax):
    ax.grid(axis="y")
    ax.axhline(0,color="#91A8B6",lw=.8,zorder=0)


def angles(ax):
    ax.set_xlim(-1.035,1.035)
    ax.set_xticks([-1,-.5,0,.5,1],["−1","−0.5","0","0.5","1"])
    ax.set_xlabel(r"$z=\cos\theta$")


def abstract():
    f=plt.figure(figsize=(6.55,3.42))
    a=f.add_axes([.066,.255,.418,.54])
    b=f.add_axes([.592,.255,.382,.54])
    panel(a,"A","第六层的五个零点","Five zeros at level six",.125+1)
    panel(b,"B","相反螺旋度的自旋权重","Opposite helicities",.125+1)
    rows=read("curves")
    x=(arr(rows,"z")+1)/2
    y=arr(rows,"disk6")[::-1]
    a.set_xlim(-.02,1.02)
    a.set_ylim(-1.08,1.08)
    a.set_yticks([-1,0,1])
    a.set_xticks([0,1/6,1/3,.5,2/3,5/6,1],["0","1/6","1/3","1/2","2/3","5/6","1"])
    a.tick_params(axis="x",labelsize=8)
    base(a)
    line(a,x,y,INK,lw=1.65)
    a.scatter([1/6,5/6],[0,0],s=37,color=SUN,edgecolors=MILK,lw=.75,zorder=4)
    a.scatter([1/3,.5,2/3],[0]*3,s=33,marker="s",facecolors=MILK,edgecolors=SKY,lw=1.4,zorder=4)
    a.annotate(say("首次出现","First seen"),xy=(1/6,.06),xytext=(.22,.69),ha="left",
               fontsize=8.6,color=SUN,arrowprops=dict(arrowstyle="-",color=SUN,lw=.85))
    a.annotate(say("从低层继承","Inherited"),xy=(.50,-.10),xytext=(.68,-.79),ha="right",
               fontsize=8.6,color=SKY,arrowprops=dict(arrowstyle="-",color=SKY,lw=.85))
    a.set_xlabel(r"$x=(1-\cos\theta)/2$")
    w=[r for r in read("weights") if r["channel"]=="open22" and r["n"]=="6"]
    js,ss=arr(w,"J"),arr(w,"decimal")
    b.bar(js,ss,width=.61,color=[SKY]*5+[SUN])
    b.set_xticks(js)
    b.set_ylim(0,.295)
    b.set_yticks([0,.1,.2],["0","10%","20%"])
    b.set_xlabel(say("自旋 J","Spin J"))
    base(b)
    b.annotate("162 / 5005",xy=(7,ss[-1]+.006),xytext=(7.23,.148),ha="right",
               fontsize=8.6,color=SUN,arrowprops=dict(arrowstyle="-",color=SUN,lw=.9))
    f.text(.51,.027,say("同一组角度，结合偏振信息，可以算出自旋 7 态的相对耦合。",
                        "The zeros and the helicities together fix the spin-7 weight."),
           fontsize=9.25,color=MUTE,ha="center")
    save(f,"resonance")


def nodes():
    f=plt.figure(figsize=(6.55,4.0))
    a=f.add_axes([.095,.18,.852,.685])
    data=[r for r in read("nodes") if int(r["n"])<=12]
    a.set_yticks(range(2,13))
    a.set_ylim(12.65,1.25)
    a.set_xlim(-.01,1.01)
    a.set_xticks([0,1/6,1/3,.5,2/3,5/6,1],["0","1/6","1/3","1/2","2/3","5/6","1"])
    a.grid(axis="y")
    a.set_xlabel(r"$x=(1-\cos\theta)/2$")
    a.set_ylabel(say("共振层 n","Resonance level n"))
    a.axvspan(1/3-.0135,1/3+.0135,color=LITE)
    a.axvline(1/3,ls="--",color=SEA,lw=.9)
    for is_new in (True,False):
        subset=[r for r in data if int(r["primitive"])==int(is_new)]
        label=(say("新零点","New zero") if is_new else say("继承的零点","Inherited zero"))
        a.scatter(arr(subset,"x"),arr(subset,"n"),s=31 if is_new else 26,
                  marker="o" if is_new else "s",c=SUN if is_new else MILK,
                  edgecolors=SUN if is_new else SKY,linewidths=1.2,label=label,zorder=3)
    a.annotate(say("第三层与第六层重合","Levels 3 and 6 coincide"),xy=(1/3,3.04),xytext=(.017,3.28),
               arrowprops=dict(arrowstyle="->",color=SEA),fontsize=8.2,color=SEA,
               bbox=dict(facecolor=MILK,edgecolor="none",pad=1))
    a.legend(loc="lower center",ncol=2,bbox_to_anchor=(.54,1.01),handletextpad=.25)
    save(f,"nodes")


def crossing():
    f=plt.figure(figsize=(6.55,3.16))
    a=f.add_axes([.105,.213,.858,.669])
    rows=read("overlap")
    h=arr(rows,"h")
    line(a,h,arr(rows,"x31"),SKY,label=r"$x_{3,1}=1/(2+h)$")
    line(a,h,arr(rows,"x62"),SUN,"--",label=r"$x_{6,2}=(1+h)/(2+4h)$")
    a.grid(axis="y")
    a.set_xticks([0,.2,.5,1,1.5,2])
    a.set_xlim(-.012,2.025)
    a.set_ylim(.235,.519)
    a.set_yticks([.25,.3,.35,.4,.45,.5])
    a.set_ylabel(say("零点的位置 x","Zero location x"))
    a.set_xlabel(say("以第一个截断点为单位的间隔 h","Spacing h in units of the first truncation point"))
    a.axvline(1,c=MUTE,ls=":",lw=1)
    a.scatter([1],[1/3],s=49,c=SEA,edgecolors=MILK,lw=.9,zorder=4)
    a.annotate(say("唯一的正解","Only positive solution"),xy=(1,1/3),xytext=(1.08,.382),
               color=SEA,fontsize=9,arrowprops=dict(arrowstyle="-",color=SEA))
    a.scatter([.2,.2],[1/2.2,1.2/2.8],s=28,c=[SKY,SUN],marker="s",zorder=5)
    a.text(.17,.386,"h = 0.2",ha="center",color=MUTE,fontsize=8.7)
    a.legend(loc="upper right",handlelength=2.4,fontsize=9)
    save(f,"crossing")


def states():
    f,a,b=duo(3.2,left=.083,gap=.124,top=.81,bottom=.21)
    panel(a,"A","每种自旋有多少份","Spin copies at n = 6")
    panel(b,"B","同螺旋度的相对权重","Equal helicities")
    rows=[r for r in read("multiplicity") if r["n"]=="6"]
    j=arr(rows,"J")
    a.set_yscale("log")
    a.minorticks_off()
    a.vlines(j,1,arr(rows,"copies"),color=SKY,lw=1.45)
    a.scatter(j,arr(rows,"copies"),s=30,color=SKY,zorder=3)
    a.set_ylim(.6,6e5)
    a.set_yticks([1,100,10000,100000],["1","100","10⁴","10⁵"])
    a.set_xticks(j)
    a.grid(axis="y")
    a.text(.67,.10,say("只有一份","One copy"),transform=a.transAxes,ha="right",color=SKY,fontsize=8.7)
    a.annotate("",xy=(6.9,1.15),xytext=(5.0,2.5),arrowprops=dict(arrowstyle="->",color=MUTE,lw=.8))
    a.set_xlabel(say("自旋 J","Spin J"))
    b.bar(j,arr(rows,"weight_00"),width=.59,color=SEA)
    b.set_ylim(0,.55)
    b.set_yticks([0,.2,.4],["0","20%","40%"])
    b.set_xticks(j)
    b.set_xlabel(say("自旋 J","Spin J"))
    base(b)
    for k in [1,3,5]:
        b.text(k,arr(rows,"weight_00")[k]+.024,rows[k]["weight_00"],ha="center",
               color=INK,fontsize=8.0)
    save(f,"states")


def sign():
    f,a,b=duo(height=3.26,gap=.122)
    panel(a,"A","只保留新零点","Only the new zeros")
    panel(b,"B","自旋投影的系数","Spin coefficients")
    xx=np.linspace(-1,1,401)
    base(a)
    line(a,xx,(9*xx*xx-4)/5,SUN)
    a.scatter([-2/3,2/3],[0,0],s=36,c=SUN,zorder=3,edgecolors=MILK,lw=.8)
    line(a,[-1,1],[-.5,-.5],SKY,"--",lw=1.25)
    a.text(.0,-.401,say("三方向给出的下限","Three-axis bound"),color=SKY,ha="center",fontsize=8.3)
    a.scatter([0],[-.8],s=32,color=SUN)
    a.text(.0,-1.035,"−0.8",ha="center",color=SUN)
    a.set_ylim(-1.11,1.13)
    angles(a)
    b.bar([0,2],[-.2,1.2],color=[SUN,SKY],width=.86)
    b.set_ylim(-.39,1.4)
    b.set_xlim(-.975,2.975)
    b.set_yticks([0,.5,1])
    b.set_xticks([0,2])
    base(b)
    b.set_xlabel(say("自旋 J","Spin J"))
    b.text(0,-.33,"−1/5",color=SUN,ha="center")
    b.text(2,1.25,"6/5",color=SKY,ha="center")
    save(f,"sign")


def family():
    f,a,b=duo(3.24,gap=.124,share=.52)
    panel(a,"A","两条新零点约束","Same new zeros")
    panel(b,"B","再读一个旧零点","One more reading")
    rows=read("curves")
    z=arr(rows,"z")
    low=arr(rows,"low_vertex")
    high=arr(rows,"high_vertex")
    for ax in [a,b]:
        ax.fill_between(z,low,high,color="#E4EBF0")
        line(ax,z,low,SKY,"--",lw=1.22)
        line(ax,z,high,PURPLE,":",lw=1.55)
        line(ax,z,arr(rows,"disk6"),INK,lw=1.65)
        base(ax)
    a.set_xlim(-1,1)
    a.set_ylim(-1.14,1.14)
    a.set_xticks([-1,-.667,0,.667,1],["−1","−2/3","0","2/3","1"])
    a.scatter([-2/3,2/3],[0,0],c=SUN,edgecolors=MILK,lw=.65,zorder=4)
    a.set_xlabel(r"$z=\cos\theta$")
    a.text(0,.82,say("实线为弦论结果","Solid curve from disk"),fontsize=8.1,ha="center",color=INK)
    b.set_xlim(0,2/3)
    b.set_ylim(-.27,.43)
    b.set_xticks([0,1/3,2/3],["0","1/3","2/3"])
    b.set_yticks([-.2,0,.2,.4])
    b.axvline(1/3,c=MUTE,lw=.9,ls="--")
    b.scatter([1/3]*3,[-1/5,0,1/3],c=[SKY,SEA,PURPLE],s=34,zorder=5,edgecolors=MILK,lw=.8)
    for y,dy,t,c in [(-.2,-.050,"−1/5",SKY),(0,.056,"0",SEA),(1/3,.023,"1/3",PURPLE)]:
        b.text(.365,y+dy,t,color=c,ha="left",fontsize=9.1)
    b.set_xlabel(r"$z=\cos\theta$")
    save(f,"family")


def mass_scan():
    f,a,b=duo(3.22,gap=.132,share=.515,left=.077)
    panel(a,"A","第六次扫描","Scan for pole six")
    panel(b,"B","两个估计之差","Difference")
    data=[r for r in read("scan") if r["n"]=="6"]
    q=arr(data,"transfer")
    left,right=arr(data,"mu_left"),arr(data,"mu_right")
    base(b)
    a.grid(axis="y")
    line(a,q,left,SKY,label=say("前两点","Left pair"))
    line(a,q,right,SUN,"--",label=say("后两点","Right pair"))
    a.legend(loc="upper right",borderaxespad=.2,handlelength=2.3)
    a.set_ylim(9.9,13.92)
    a.set_yticks([10,11,12,13])
    a.scatter([10.38],[10.38],c=SEA,s=41,zorder=4,edgecolors=MILK,lw=.7)
    a.text(10.276,10.24,"10.38",color=SEA,ha="right",fontsize=9.25)
    line(b,q,right-left,SEA)
    b.set_ylim(-.080,.71)
    b.set_yticks([0,.2,.4,.6])
    b.scatter([10.38],[0],c=SEA,s=41,zorder=4,edgecolors=MILK,lw=.7)
    b.annotate(say("第一次过零","First crossing"),xy=(10.38,0),xytext=(10.44,.35),
               color=SEA,ha="right",fontsize=8.7,arrowprops=dict(arrowstyle="->",color=SEA))
    for ax in [a,b]:
        ax.set_xlim(8.62,10.525)
        ax.set_xticks([8.8,9.5,10.38],["8.80","9.50","10.38"])
        ax.set_xlabel(say("转移量 q / U","Transfer q / U"))
    f.text(.52,.983,say("纵轴为质量平方的估计及其差值，单位均为 U。",
                      "The two vertical scales show squared-mass estimates and their gap in units of U."),
           ha="center",va="top",fontsize=8.3,color=MUTE)
    save(f,"scan")


def transfer():
    f,a,b=duo(3.48,left=.092,top=.824,bottom=.22,gap=.144)
    panel(a,"A","超弦合成读数","Superstring input")
    panel(b,"B","人为打乱间距","Unequal spacings")
    for tag,ax in [("rescale",a),("nonlinear",b)]:
        rows=[r for r in read("controls") if r["kind"]==tag]
        q=arr(rows,"q_found")
        mu=arr(rows,"mu_found")
        line(ax,[0,16],[0,16],MUTE,"--",lw=1.25)
        ax.scatter(q,mu,s=34,c=SEA if ax is a else SUN,zorder=3,edgecolors=MILK,lw=.7)
        ax.grid(axis="both")
        ax.set_ylim(0,16.5)
        ax.set_xlim(0,16.5)
        ax.set_yticks([0,4,8,12,16])
        ax.set_xticks([0,4,8,12,16])
        ax.set_xlabel(say("转移量 q / U","Transfer q / U"))
    a.set_ylabel(say("反推质量平方 / U","Recovered mass squared / U"))
    b.annotate("(6.18, 7.63)",xy=(6.18,7.63),xytext=(.38,12.43),
               color=SUN,fontsize=8.6,arrowprops=dict(arrowstyle="-",color=SUN))
    a.text(.83,12.6,say("虚线为相等线","Dashed line"),fontsize=8.5,color=MUTE)
    a.text(.83,11.18,r"$\mu=q$",color=MUTE)
    save(f,"control")


def sensitivity():
    f,a,b=duo(3.33,left=.09,top=.8,bottom=.234,gap=.122)
    panel(a,"A","误差放大系数","Error amplification")
    panel(b,"B","连续找准的层数","Successive levels")
    for kind,color,style,label in (("main",SKY,"-",r"$b_{\max}=24\,U$"),("wide",SUN,"--",r"$b_{\max}=100\,U$")):
        records=[r for r in read("condition") if r["nodes"]==kind]
        line(a,arr(records,"n"),arr(records,"k_den"),color,style,label=label)
    a.set_yscale("log")
    a.set_xlim(1,16)
    a.set_yticks([1,1e4,1e8,1e12])
    a.set_xticks([1,4,8,12,16])
    a.grid(axis="y")
    a.set_xlabel(say("已知截断点的层号 n","Level n at a known truncation"))
    a.legend(loc="upper left",fontsize=8.1,handlelength=2.1,borderaxespad=0)
    rows=[r for r in read("stress") if r["kind"]=="ripple"]
    for i,e in enumerate(["1e-3","1e-6","1e-10","1e-14"]):
        values=[sum(r["status"]=="pass" for r in rows if r["phase_index"]==str(j) and r["epsilon"]==e)
                for j in range(8)]
        b.scatter(i+np.linspace(-.23,.23,8),values,s=13,c=SEA,zorder=2,lw=0)
    b.grid(axis="y")
    b.set_xlim(-.52,3.52)
    b.set_xticks(range(4),[r"$10^{-3}$",r"$10^{-6}$",r"$10^{-10}$",r"$10^{-14}$"])
    b.set_yticks([0,3,6,9,12])
    b.set_ylim(0,12.96)
    b.set_xlabel(say("相对扰动上限","Relative error cap"))
    b.text(.055,.91,say("每组 8 个相位","8 phases per set"),transform=b.transAxes,fontsize=8.35,color=MUTE)
    f.text(.52,.02,say("左图使用端点在内的切比雪夫节点。右图扫描到第 12 层为止。",
                "Chebyshev extrema on the left. The stress test on the right stops at level 12."),
           ha="center",va="bottom",fontsize=8.15,color=MUTE)
    save(f,"stability")


def square():
    f,a,b=duo(3.2,left=.082,gap=.125)
    panel(a,"A","同样的位置","Same zero locations")
    panel(b,"B","不同的自旋权重","Different spin weights")
    rows=read("curves")
    z=arr(rows,"z")
    y=arr(rows,"disk5")
    line(a,z,y,SKY,label=say("开弦","Open"))
    line(a,z,y*y,SUN,"--",label=say("闭弦","Closed"))
    a.set_ylim(-.25,1.07)
    a.scatter([-.6,-.2,.2,.6],[0]*4,c=INK,s=23,zorder=4)
    a.legend(loc="upper center",handlelength=2.5)
    angles(a)
    base(a)
    for tag,offset,c,hat in (("open00",-.32,SKY,""),("closed00",.32,SUN,"///")):
        ww=[r for r in read("weights") if r["channel"]==tag and r["n"]=="5"]
        b.bar(arr(ww,"J")+offset,arr(ww,"decimal"),width=.61,color=c,hatch=hat,edgecolor=MILK,lw=.3)
    b.set_xticks([0,2,4,6,8])
    b.set_yticks([0,.2,.4],["0","20%","40%"])
    b.set_ylim(0,.56)
    base(b)
    b.set_xlabel(say("自旋 J","Spin J"))
    save(f,"square")


def reach():
    f,a,b=duo(height=3.18,left=.061,right=.957,bottom=.209,top=.817,gap=.169,share=.457)
    panel(a,"A","21 个独立方向","21 directions")
    panel(b,"B","能激发多少个玻色态","Reach at level six",size=9.8)
    sites=[(i,j) for j in range(6) for i in range(6-j)]
    for i in range(6):
        a.plot([i,i],[0,5-i],color=GRID,lw=.95)
        a.plot([0,5-i],[i,i],color=GRID,lw=.95)
    a.plot([0,5],[5,0],color=SKY,ls="--",lw=.95)
    a.scatter(*zip(*sites),s=23,c=SEA,lw=0,zorder=3)
    a.set_xlim(-.4,5.45)
    a.set_ylim(-.4,5.45)
    a.set_xticks(range(6))
    a.set_yticks(range(6))
    a.set_xlabel(r"$i$")
    a.text(-.07,.99,r"$j$",transform=a.transAxes,ha="right",va="top",color=MUTE)
    a.text(.98,.88,r"$(i,j,1)$",transform=a.transAxes,ha="right",color=INK,fontsize=10.2)
    a.text(.98,.75,r"$i+j\leq5$",transform=a.transAxes,ha="right",color=MUTE)
    row=next(r for r in read("reach") if r["n"]=="6")
    labels=[say("全谱","Free"),say("超多重态","Full multiplet"),say("规范场","Gauge pair")]
    vals=[int(row[k]) for k in ("free_bosons","multiplet_bosons","gauge_states")]
    b.set_xscale("log")
    b.set_xlim(1,1.2e6)
    b.set_ylim(-.18,2.78)
    b.set_xticks([1,1e2,1e4,1e6])
    b.set_yticks([])
    b.grid(axis="x")
    for i,(label,val,c) in enumerate(zip(labels,vals,(MUTE,SEA,SUN))):
        y=2-i
        b.plot([1,val],[y,y],color=c,lw=2.65,solid_capstyle="round",clip_on=False)
        b.scatter([val],[y],c=c,s=20,zorder=3,clip_on=False)
        b.text(.005,y+.17,label,ha="left",va="bottom",color=c,fontsize=8.9,
               transform=b.get_yaxis_transform())
        b.text(.996,y+.17,f"{val:,}",ha="right",va="bottom",color=c,fontsize=9.3,
               weight=700,transform=b.get_yaxis_transform())
    b.set_xlabel(say("偏振态数（对数）","Polarisations (log scale)"))
    save(f,"reach")


def directions():
    f=plt.figure(figsize=(6.62,2.75))
    a=f.add_axes([.018,.207,.247,.625])
    b=f.add_axes([.299,.207,.247,.625])
    c=f.add_axes([.662,.215,.314,.590])
    panel(a,"A","三角网格","Grid",y=1.085,size=9.55)
    panel(b,"B","正二十面体","Icosahedron",y=1.085,size=9.55)
    panel(c,"C","内积矩阵特征值","Gram spectrum",y=1.09,size=9.55)
    sites=read("axes")
    eigen=read("eigenvalues")
    for ax,key,co,style,mark in ((a,"grid",SUN,"--","s"),(b,"icosahedron",SEA,"-","o")):
        rows=[r for r in sites if r["design"]==key]
        x,y,z=[arr(rows,k) for k in "xyz"]
        sign=np.where(z<0,-1,1)
        ax.add_patch(plt.Circle((0,0),1,fc="#F5F8FA",ec="#9EAFB8",lw=.9))
        ax.add_patch(plt.Circle((0,0),.707107,fc="none",ec=GRID,lw=.75))
        ax.plot([-1,1],[0,0],color=GRID,lw=.8)
        ax.plot([0,0],[-1,1],color=GRID,lw=.8)
        ax.scatter(x*sign/np.sqrt(1+abs(z)),y*sign/np.sqrt(1+abs(z)),s=14,
                   c=co,marker=mark,zorder=3,edgecolors="white",linewidths=.35)
        ax.set(xlim=(-1.09,1.09),ylim=(-1.09,1.09),aspect="equal")
        ax.axis("off")
        vals=arr([r for r in eigen if r["design"]==key],"lambda")
        line(c,np.arange(1,22),vals,co,style,lw=1.66)
        c.scatter(np.arange(1,22),vals,marker=mark,c=co,s=7,lw=0)
    c.set_yscale("log")
    c.set_ylim(.8e-7,15)
    c.set_yticks([1e-6,1e-4,1e-2,1])
    c.set_xticks([1,6,11,16,21])
    c.grid(axis="y")
    c.set_xlabel(say("从小到大排列","Ordered index"))
    for x,co,title in ((.14,SUN,"22,771,638"),(.423,SEA,"7.36")):
        f.text(x,.095,say("条件数","Condition"),ha="center",va="bottom",color=MUTE,fontsize=8.1)
        f.text(x,.021,title,ha="center",va="bottom",color=co,fontsize=10.1,weight=700)
    save(f,"directions")


if __name__=="__main__":
    for language_key in ["zh","en"]:
        language(language_key)
        plots=(abstract,nodes,crossing,states,sign,family,mass_scan,transfer,sensitivity,square,reach,directions)
        for fn in plots:
            fn()
        print(language_key,len(plots),"figures")
