"""Draw every chart from the released data. The SVGs have outlined fonts."""
import os
from pathlib import Path
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
from matplotlib import pyplot as plt,font_manager as fm
from matplotlib.patches import Rectangle
from matplotlib.ticker import MaxNLocator
from scipy.stats import binom
from study import ROOT, read,col,rates,ls
from response import energy_weights

OUT=ROOT/"figures"
INK="#132D42"
SLATE="#496174"
BLUE="#1556A1"
ORANGE="#B64B17"
JADE="#007767"
PLUM="#674986"
GOLD="#F2C476"
GRID="#DBE6EE"
SKY="#E8F1F9"
SAND="#FCEEDD"


def lang(tag):
    global zh,suffix
    zh=tag=="zh"
    suffix="-"+tag
    known={x.name for x in fm.fontManager.ttflist}
    cjk=next((x for x in [os.getenv("NOTES_CJK_SANS"),"Hiragino Sans GB",
              "Noto Sans CJK SC","Microsoft YaHei","Source Han Sans SC"] if x in known),None)
    if zh and not cjk:
        raise RuntimeError("Set NOTES_CJK_SANS to the family name of a Chinese font.")
    mpl.rcParams.update({
        "font.family":["DejaVu Sans"]+([cjk] if zh else []),
        "font.size":9.35,"text.color":INK,"axes.spines.top":False,
        "axes.spines.right":False,"axes.spines.left":False,"axes.spines.bottom":False,
        "axes.labelpad":5.6,"axes.axisbelow":True,"axes.labelcolor":SLATE,
        "xtick.major.size":0,"ytick.major.size":0,"xtick.major.pad":4.6,
        "ytick.major.pad":4.2,"xtick.color":SLATE,"ytick.color":SLATE,
        "grid.color":GRID,"grid.linewidth":.7,
        "legend.frameon":False,"legend.fontsize":8.4,"legend.handlelength":1.8,
        "legend.handletextpad":.55,"legend.labelspacing":.4,
        "mathtext.fontset":"dejavusans","svg.fonttype":"path","svg.hashsalt":"common7",
        "lines.solid_capstyle":"round","savefig.facecolor":"white","figure.facecolor":"white",
        "axes.facecolor":"white"})


def say(c,e):
    return c if zh else e


def sample(name,**keys):
    return [r for r in read(name) if all(r[k]==str(v) for k,v in keys.items())]


def finish(f,name):
    for ext in ["png","svg"]:
        tgt=OUT/(name+suffix+"."+ext)
        md={"Date":None,"Creator":"OpenAI Codex"} if ext=="svg" else {"Software":"OpenAI Codex"}
        f.savefig(tgt,dpi=310,metadata=md)
        if ext=="svg":
            tgt.write_bytes(b"\n".join(l.rstrip() for l in tgt.read_bytes().splitlines())+b"\n")
    plt.close(f)


def panels(height=3.2,left=.07,right=.981,gap=.115,share=.50,bottom=.19,top=.816):
    f=plt.figure(figsize=(6.85,height))
    w=right-left-gap
    a=f.add_axes([left,bottom,w*share,top-bottom])
    b=f.add_axes([left+w*share+gap,bottom,w*(1-share),top-bottom])
    for ax in [a,b]:
        ax.grid(axis="y")
    return f,a,b


def title(a,key,cn,en,y=1.115):
    a.text(.0,y,key,weight=700,color=JADE,va="center",fontsize=10.3,transform=a.transAxes)
    a.text(.094,y,say(cn,en),color=INK,va="center",fontsize=9.8,transform=a.transAxes)


def line(a,x,y,c,style="-",width=1.9,**kw):
    a.plot(x,y,color=c,lw=width,linestyle=style,**kw)


def hline(a,y,c=SLATE,style="--",**kw):
    a.axhline(y,lw=1.1,color=c,ls=style,**kw)


def error(a,x,y,e,c=INK,marker="o",label="",**kw):
    a.errorbar(x,y,yerr=e,color=c,ecolor=c,fmt=marker,ms=3.5,capsize=2,
               elinewidth=1.,capthick=1.,label=label,zorder=6,**kw)


def tag(a,x,y,s,c,align="left",size=8.65,**kw):
    a.text(x,y,s,ha=align,va="center",color=c,fontsize=size,**kw)


def sweep(a,xlab=None):
    a.set_xlim(-1.02,1.02)
    a.set_xticks([-1,-.5,0,.5,1],["−1","−0.5","0","0.5","1"])
    a.set_xlabel(xlab or say("方向  z = cos θ",r"Direction  $z=\cos\theta$"))


def steps(a,r,v,c,ls="-",label="",lw=1.9):
    edges=np.r_[col(r,"low"),float(r[-1]["high"])]
    a.stairs(col(r,v),edges,baseline=None,ls=ls,color=c,label=label,lw=lw)


def edge():
    f,a,b=panels(height=3.28,share=.518,gap=.115)
    r=sample("aperture_bins",block="lep",row=2)
    title(a,"A","188.6 GeV 的十格截面 · pb","188.6 GeV in ten bins · pb")
    a.axvspan(-1,-.8,color=SAND,zorder=-5)
    sweep(a,say("实验室方向   cos θ","Laboratory angle   cos θ"))
    a.set_ylim(0,.899)
    a.set_yticks([0,.2,.4,.6,.8])
    steps(a,r,"vector",BLUE)
    steps(a,r,"alternate",ORANGE,"--")
    error(a,col(r,"low")+.1,col(r,"measured"),col(r,"error"))
    tag(a,-.76,.782,say("中央八格","Middle eight bins"),INK,size=9.3)
    tag(a,-.76,.678,say("两套预测重合","Predictions coincide"),JADE,size=9.0)
    a.annotate("",xy=(-.15,.21),xytext=(-.38,.6),arrowprops={"arrowstyle":"->",
        "color":JADE,"lw":1.25,"connectionstyle":"arc3,rad=-.18"})
    title(b,"B","单看最后向一格 · pb","The backward bin · pb")
    b.set_ylim(-.49,2.75)
    b.set_xlim(0,.52)
    b.set_xticks([0,.1,.2,.3,.4,.5],["0","0.1","0.2","0.3","0.4","0.5"])
    b.grid(False)
    b.grid(axis="x")
    b.set_yticks([])
    b.set_xlabel(say("积分截面   /   pb","Integrated cross section   /   pb"))
    v=col(r,"measured")[0]
    sd=col(r,"error")[0]
    b.axvspan(v-sd,v+sd,color="#D8E3E9",alpha=.8,zorder=-2)
    vals=[v,float(r[0]["vector"]),float(r[0]["alternate"])]
    for j,(x,c,desc,m) in enumerate(zip(vals,[INK,BLUE,ORANGE],
            [say("LEP 合并","LEP combined"),say("含自旋 1","Spin 1 pole"),say("高阶波极点","Higher waves")],["o","s","D"])):
        y=1.94-j*.984
        tag(b,.01,y+.39,desc,c,size=8.9)
        tag(b,.51,y+.39,f"{x:.4f}"+(" ± 0.0160" if not j else ""),c,"right",8.6)
        b.hlines(y,0,x,color=c,lw=2)
        if j==0:
            b.errorbar(x,y,xerr=sd,fmt="o",color=c,capsize=4,ms=5.2,lw=1.65)
        else:
            b.plot(x,y,m,ms=5.5,color=c)
    finish(f,"edge")


def observed():
    f,a,b=panels(3.26,gap=.117)
    title(a,"A","SLD 的七个方向带 · %","Seven SLD angle bands · %")
    title(b,"B","两个浅色带的合计 · %","Both shaded bands · %")
    r=sample("folded",sample="9495")
    for x in (.1,.4):
        a.axvspan(x,x+.1,color=SAND,zorder=-2)
    for name,c,ls,label in [("mix",BLUE,"-",say("概率混合","Mixture")),
                            ("wave",ORANGE,"--",say("振幅叠加","Coherent"))]:
        a.stairs(100*col(r,name),np.arange(8)/10,baseline=None,color=c,lw=1.8,ls=ls,label=label)
    for sample_id,c,m,d in [("9495",INK,"o",-.01),("9798",JADE,"s",.01)]:
        v=sample("folded",sample=sample_id)
        error(a,col(v,"low")+.05+d,100*col(v,"fraction"),100*col(v,"sd"),c,m)
    a.set(xlim=(0,.7),ylim=(0,34))
    a.set_xticks([0,.2,.4,.6,.7],["0","0.2","0.4","0.6","0.7"])
    a.set_xlabel(say("推力轴角度   |cos θ|","Thrust axis   |cos θ|"))
    a.legend(loc="upper center",ncol=2,columnspacing=1.,borderaxespad=.1)
    v=read("central")
    x=[float(v[0]["fraction"]),float(v[2]["fraction"]),float(v[0]["model_fraction"]),
       float(v[1]["model_fraction"])]
    b.set_xlim(0,35)
    b.set_ylim(-.5,3.91)
    b.grid(False)
    b.grid(axis="x")
    b.set_yticks([])
    b.set_xticks([0,10,20,30])
    for i,(u,c,label) in enumerate(zip(x,[INK,JADE,BLUE,ORANGE],["1994–95","1997–98",
            say("概率混合","Mixture"),say("振幅叠加","Coherent")])):
        y=3-i
        b.barh(y,100*u,height=.28,color=c)
        tag(b,.1,y+.37,label,c)
        tag(b,34.8,y+.37,f"{u*100:.2f}%",c,"right")
        if i<2:
            b.errorbar(u*100,y,xerr=100*float(v[2*i]["sd"]),color=c,fmt="none",capsize=4,lw=1.3)
    b.set_xlabel(say("占中央样本的比例   /   %","Share of the central sample   /   %"))
    finish(f,"bands")


def bit():
    f,a,b=panels(3.20,left=.079)
    title(a,"A","27 次里有几次落入浅色带","Hits in 27 events")
    title(b,"B","允许误判 5% 时的检出率","Power at 5% false positives")
    r=read("bit_cost")[1]
    p,q=map(float,(r["p0"],r["p1"]))
    a.axvspan(-.5,3.5,color=SAND)
    x=np.arange(17)
    a.bar(x-.19,binom.pmf(x,27,1-p),color=BLUE,width=.36,label=say("混合","Mixture"))
    a.bar(x+.19,binom.pmf(x,27,1-q),color=ORANGE,width=.36,label=say("叠加","Coherent"))
    a.set(xlim=(-.5,15.5),ylim=(0,.34),xticks=[0,3,6,9,12,15])
    a.legend(loc="upper right")
    a.set_xlabel(say("带内事件数","Events inside the bands"))
    n=np.arange(10,47)
    for u,v,c,ls,name in [(p,q,ORANGE,"-",say("含误差","With errors")),
                          (float(read("bit_cost")[0]["p0"]),float(read("bit_cost")[0]["p1"]),
                           BLUE,"--",say("理想","Ideal"))]:
        t=binom.isf(.05,n,u)
        prob=binom.sf(t,n,v)+(.05-binom.sf(t,n,u))*binom.pmf(t,n,v)/binom.pmf(t,n,u)
        line(b,n,prob,c,ls,label=name)
        i=np.argmax(prob>=.8)
        b.scatter(n[i],prob[i],s=20,color=c,zorder=3)
        tag(b,n[i],prob[i]-.10,str(n[i]),c,"center",9.)
    hline(b,.8)
    b.set(xlim=(10,46),ylim=(.28,1.04),xticks=[10,20,30,40],yticks=[.4,.6,.8,1])
    b.legend(loc="lower right")
    b.set_xlabel(say("有效事件总数","Usable events"))
    finish(f,"bit")


def data():
    f,a,b=panels(3.26,left=.077,gap=.12)
    title(a,"A","OPAL 峰区扫描 · nb","OPAL scan · nb")
    title(b,"B","LEP 高能截面 · pb","LEP at high energy · pb")
    p=read("fit")[0]
    m,g,r,ae,am=[float(p[k]) for k in ("M","G","r","Ae","Amu")]
    from study import chirality
    t=np.linspace(88.25,93.94,140)
    d=read("scan")
    fold=ls.Fold(t,np.full_like(t,.05))
    v=fold([m,g,ls.GAMMA_TERM*r,ls.GAMMA_TERM*chirality(r,ae,am).sum()])
    line(a,t,v,BLUE,label=say("共同拟合","Common fit"))
    error(a,col(d,"E"),col(d,"y"),col(d,"sd"),label="OPAL")
    a.set(ylim=(0,1.72),xlim=(88.2,94),xticks=[89,90,91,92,93,94],yticks=[0,.4,.8,1.2,1.6])
    a.legend(loc="upper left",borderaxespad=.1)
    h=read("holdout")
    d=rates("lep")
    x=col(h,"E")
    error(b,x,col(h,"sigma"),col(h,"d_sigma"),JADE,"D",say("留出","Held out"))
    error(b,d.energies,d.y.sum(1),np.linalg.norm(d.sd,axis=1),INK,"o",say("参与拟合","Used in fit"))
    y=col(sample("angular",J=1,source="lep"),"fit").reshape(8,10).sum(1)
    line(b,np.r_[x,d.energies],np.r_[col(h,"fit_sigma"),y],BLUE,marker=".",ms=4,zorder=4)
    b.legend(loc="upper right")
    b.set(xlim=(124,213),ylim=(1.45,10),xticks=[130,160,190,210])
    for ax in (a,b):
        ax.set_xlabel(say("质心能量   /   GeV","Collision energy   /   GeV"))
    finish(f,"scan")


def sld():
    f,a,b=panels(3.16,left=.078,gap=.118)
    for ax,key,src,name in [(a,"A","9495","1994–95"),(b,"B","9798","1997–98")]:
        title(ax,key,"SLD  "+name+" · 图中读数","SLD  "+name+" · plotted yields")
        for i,c,m,s in [(1,BLUE,"o","-"),(2,ORANGE,"s","--")]:
            r=sample("angular",J=1,source=src,row=i)
            x=col(r,"low")+.05
            error(ax,x,col(r,"measured"),col(r,"sd"),c,m,label=["L","R"][i-1])
            steps(ax,r,"fit",c,s,lw=1.5)
        sweep(ax,say("带符号的推力轴   cos θ","Signed thrust axis   cos θ"))
        ax.set_xlim(-.72 if ax is a else -.92,.72 if ax is a else .92)
        ax.set_xticks([-.6,-.3,0,.3,.6],["−0.6","−0.3","0","0.3","0.6"])
        ax.set_ylim(0,166 if ax is a else 682)
        ax.legend(loc="lower center",ncol=2,columnspacing=.9)
    finish(f,"polar")


def spins():
    f,a,b=panels(3.26,left=.09)
    title(a,"A","单一自旋的拟合代价","Fits with one spin")
    r=read("spins")
    x,y=col(r,"J"),col(r,"chi2")
    a.bar(x,y,color=[BLUE,ORANGE]+["#A0B8C9"]*10,width=.68)
    a.set(xlim=(.35,12.65),ylim=(0,8300),xticks=[1,2,4,6,8,10,12],yticks=[0,2000,4000,6000,8000])
    tag(a,1,705,"184",BLUE,"center")
    tag(a,1.78,3180,"2651",ORANGE,"center")
    a.set_xlabel(say("极点自旋  J","Pole spin  J"))
    title(b,"B","固定电子耦合后重拟合","Refit at fixed electron coupling")
    for key,c,style,name in [("both",BLUE,"-",say("共用曝光","Common scale")),
                              ("split",ORANGE,"--",say("左右分开","Separate L/R")),
                              ("unpolarized",JADE,":",say("无 SLD","No SLD"))]:
        r=sample("profile",case=key)
        x=col(r,"Ae")
        y=col(r,"chi2")
        line(b,x,y-min(y),c,style,label=name)
    b.set_ylim(-.6,17)
    b.set_xlim(.06,.401)
    b.set_xticks([.1,.2,.3,.4])
    b.set_xlabel(say("电子不对称参数  Ae",r"Electron asymmetry  $A_e$"))
    b.legend(loc="upper right")
    tag(b,.065,15.85,r"$\Delta\chi^2$",SLATE)
    finish(f,"spin")


def aperture():
    f,a,b=panels(3.22)
    title(a,"A","硬散射的角分布 · pb","Hard angular density · pb")
    r=sample("cap_curve",E="188.6")
    z=col(r,"z")
    a.axvspan(-.89,.89,color=SKY,zorder=-2)
    line(a,z,col(r,"vector"),BLUE,label=say("自旋 1 极点","Spin 1 pole"))
    line(a,z,col(r,"alternate"),ORANGE,"--",label=say("高阶波极点","Higher waves"))
    a.legend(loc="upper center")
    sweep(a,say("硬散射方向   z","Hard angle   z"))
    a.set_ylim(0,5.1)
    tag(a,-.68,2.29,say("各点完全重合","Equal pointwise"),JADE)
    title(b,"B","余量乘以 100","Spare power × 100")
    d=read("threshold")
    x=col(d,"a")
    y=100*col(d,"spare")
    b.fill_between(x,y,0,where=y>=0,color=SKY)
    b.fill_between(x,y,0,where=y<=0,color=SAND)
    line(b,x,y,INK)
    hline(b,0)
    b.axvline(.89749186,lw=1.,ls=":",color=JADE)
    b.scatter(.89749186,0,s=30,color=JADE,zorder=4)
    tag(b,.902,2.5,"0.89749",JADE)
    tag(b,.808,-2.87,say("能匹配","Feasible"),BLUE)
    tag(b,.934,-6.65,say("不足","Deficit"),ORANGE,"center")
    b.set(xlim=(.8,.97),ylim=(-16.8,4.3),xticks=[.80,.85,.90,.95],yticks=[-16,-12,-8,-4,0,4])
    b.set_xlabel(say("可见范围   |z| ≤ a","Visible range   |z| ≤ a"))
    finish(f,"aperture")


def truncation():
    f,a,b=panels(3.16)
    title(a,"A","高阶波用掉的强度 · %","Share of pole power · %")
    u=read("partial_waves")
    p=col(u,"norm2")/.1242029860971*100
    a.bar(np.arange(1,17),p[:16],color=BLUE,width=.7)
    a.set_xlim(.25,16.75)
    a.set_xticks([1,2,4,8,12,16])
    tag(a,1.,3.0,"0",ORANGE,"center")
    tag(a,15.9,.91*max(p),say("只画前 16 阶","First 16 only"),SLATE,"right")
    a.set_xlabel(say("分波  J","Partial wave  J"))
    title(b,"B","中央格最大的预报差","Largest central discrepancy")
    for key,c,style,label in [("lep",BLUE,"-","LEP"),("9495",JADE,":","SLD 94–95"),("9798",ORANGE,"--","SLD 97–98")]:
        r=sample("truncation",source=key)
        line(b,col(r,"maxJ"),col(r,"largest"),c,style,marker=".",ms=5,label=label)
    b.set_yscale("log")
    b.set_ylim(.006,14.)
    b.set_yticks([.01,.03,.1,.3,1,3,10],["0.01","0.03","0.1","0.3","1","3","10"])
    b.set_xscale("log",base=2)
    b.set_xticks([8,16,32,64,128],["8","16","32","64","128"])
    hline(b,1)
    b.set_xlabel(say("保留到的最高阶","Highest retained spin"))
    b.legend(loc="upper right",borderaxespad=.05)
    finish(f,"truncation")


def one():
    f,a,b=panels(3.30,gap=.135,share=.51)
    title(a,"A","选一格补回 · 预期差距","Restore one bin · expected gap")
    title(b,"B","同一格 · 实测差距","Same bin · observed gap")
    for ax,key in [(a,"template_gap"),(b,"data_gap")]:
        for side,c,m,off in [(1,BLUE,"o",-.12),(10,ORANGE,"s",.12)]:
            r=sample("restore",bin=side)
            x=np.arange(8)+off
            y=col(r,key)
            ax.vlines(x,0,y,color=c,lw=1.65,alpha=.74)
            ax.scatter(x,y,marker=m,s=23,color=c,label=(
                say("后向","Backward") if side==1 else say("前向","Forward")),zorder=4)
            if side==1:
                ax.scatter(x[1],y[1],s=111,marker="o",edgecolor=BLUE,lw=1.3,
                           facecolor="none",zorder=5)
                tag(ax,x[1]+.46,y[1]+.05,f"{y[1]:.2f}",BLUE)
        ax.set_xlim(-.55,7.55)
        ax.set_ylim(0,8.9)
        ax.set_yticks([0,2,4,6,8])
        hline(ax,4,SLATE,":")
        ax.set_xticks(np.arange(8),[183,189,192,196,200,202,205,207],rotation=45,fontsize=8.)
        ax.set_xlabel(say("标称能量   /   GeV","Nominal energy   /   GeV"))
        ax.legend(loc="upper center",ncol=2,columnspacing=.94,borderaxespad=-.03)
    finish(f,"restore")


def cover():
    f,a,b=panels(3.32,left=.09,right=.964,gap=.155,share=.49,bottom=.20)
    title(a,"A","连续参数的覆盖","Covering a continuum")
    title(b,"B","放大未被扫描排除的区域","Near the allowed scan region")
    data=read("hardware_cover")
    for ax in (a,b):
        for r in data:
            x,y,v,w=[float(r[k]) for k in ("u0","u1","v0","v1")]
            c=SKY if r["test"]=="shape" else "#F7C582"
            ax.add_patch(Rectangle((x,v),y-x,w-v,facecolor=c,edgecolor="white",
                                   lw=.36 if ax is a else .64))
        ax.grid(False)
        ax.set_xlabel(say("极点参数  u  /  GeV²",r"Pole parameter  $u$  /  GeV²"))
    a.set(xlim=(8080,8470),ylim=(160,310),xticks=[8100,8250,8400],yticks=[180,220,260,300])
    a.add_patch(Rectangle((8278,205),58,40,fill=False,ec=BLUE,lw=1.25))
    tag(a,8095,291,say("峰形不合","Scan fails"),BLUE)
    tag(a,8095,176,r"$v$ / GeV²",SLATE)
    b.set(xlim=(8278,8336),ylim=(205,245),xticks=[8280,8305,8330],yticks=[210,225,240])
    tag(b,8307,225,say("角分布检验","Angular test"),INK,"center",9.1)
    tag(b,8280,208.5,r"$v$ / GeV²",SLATE)
    finish(f,"cover")


def cross():
    f,a,b=panels(3.22,left=.079,gap=.123)
    for ax,lab,key,title1,cap in [(a,"A","aleph","ALEPH","0.95"),(b,"B","delphi","DELPHI","0.97")]:
        title(ax,lab,title1+" 后向格 · pb",title1+" backward bin · pb")
        v=sample("restricted",source=key,bin=1)
        x=col(v,"E")
        error(ax,x,col(v,"measured"),col(v,"error"),INK,"o",say("测量","Data"))
        for k,c,s,l in [("vector",BLUE,"-",say("自旋 1","Spin 1")),
                        ("alternate",ORANGE,"--",say("高阶波","Higher waves"))]:
            line(ax,x,col(v,k),c,s,label=l)
        ax.set(ylim=(-.08,.46),xlim=(180,209),xticks=[183,189,195,201,207],
               yticks=[0,.1,.2,.3,.4])
        ax.set_xlabel(say("质心能量   /   GeV","Collision energy   /   GeV"))
        tag(ax,194.5,.426,"−"+cap+" ≤ cos θ < −0.80",SLATE,"center")
        hline(ax,0,SLATE,":")
    finish(f,"fiducial")


def pooling():
    f,a,b=panels(3.2,left=.075,gap=.135)
    title(a,"A","给后向格更大权重","Give backward bins more weight")
    r=read("filter")
    a.bar(np.arange(1,11),col(r,"k"),color=[BLUE if i<5 else "#68A8A0" for i in range(10)])
    a.set(xticks=[1,2,4,6,8,10],ylim=(0,2.86))
    a.set_xlabel(say("从后向到前向的格号","Bin number, backward to forward"))
    title(b,"B","距下界有几个误差","Distance to the bound")
    v=read("groups")
    r=[t for t in v if t["scope"]=="any" or int(t["levels"])==10][1:]
    x=col(r,"levels")
    line(b,x,col(r,"best_high"),ORANGE,"--",label=say("看过数据后最优","Best on data"),marker="s",ms=3.4)
    line(b,x,col(r,"observed_z"),BLUE,label=say("用参考谱选权重","Template weights"),marker='o',ms=3.5)
    hline(b,2,SLATE,":")
    hline(b,3,SLATE,":")
    b.set(xlim=(1.72,10.38),xticks=[2,4,6,8,10],ylim=(-.41,3.91),yticks=[0,1,2,3])
    b.legend(loc="lower right")
    b.set_xlabel(say("合并后保留的组数","Number of groups retained"))
    finish(f,"groups")


def scale():
    f,a,b=panels(3.18,left=.072,gap=.118)
    title(a,"A","改变光子截面标定","Shift the photon calibration")
    title(b,"B","方向判反与角度模糊","Charge flip and angular blur")
    r=read("photon_summary")[0]
    x=np.linspace(.90,1.04,100)
    y=(x-float(r["score"]))/float(r["cap"])
    a.fill_between(x,y,0,where=y>0,color=SKY)
    line(a,x,y,BLUE)
    a.set(xlim=(.9,1.04),ylim=(-1,5.7),xticks=[.9,.95,1,1.04],yticks=[0,2,4])
    a.scatter(1.,float(r["gap_cap"]),color=BLUE,zorder=5)
    tag(a,.986,4.32,"3.47",BLUE)
    hline(a,0)
    a.set_xlabel(say("相对光子截面","Relative photon cross section"))
    values=["baseline","width_01","width_05","width_10","flip_005","flip_02","stress"]
    txt=[say("基准","Base"),"σ = .01","σ = .05","σ = .10",say("判反 0.5%","Flip 0.5%"),say("判反 2%","Flip 2%"),say("合并","Joint")]
    for i,(key,label) in enumerate(zip(values,txt)):
        v=float(sample("stress",case=key)[0]["gap_in_sd"])
        y=len(values)-i-1
        b.barh(y,v,color=BLUE if i<4 else ORANGE,height=.47)
        tag(b,-.14,y,label,SLATE,"right",8.4)
        tag(b,v+.11,y,f"{v:.2f}",INK,"left",8.2)
    b.set(ylim=(-.5,6.5),xlim=(-2.03,4.38),yticks=[],xticks=[0,1,2,3,4])
    b.grid(False)
    b.grid(axis="x")
    b.set_xlabel(say("距下界的标准误差数","Gap in standard errors"))
    finish(f,"scale")


def transverse():
    f,a,b=panels(3.29,left=.078,gap=.11)
    title(a,"A","对称化的方位角分布","Symmetrised azimuth")
    r=read("azimuth")[2]
    t=np.linspace(0,2*np.pi,501)
    for left,right in [(0,.25),(.75,1.25),(1.75,2)]:
        a.axvspan(left,right,color=SAND,zorder=-4)
    for key,c,s,lab in [("vector_cos",BLUE,"-",say("自旋 1","Spin 1")),
                        ("other_cos",ORANGE,"--",say("高阶波","Higher waves"))]:
        y=1+.48*np.exp(-.0018)*float(r[key])*np.cos(2*t)
        line(a,t/np.pi,y,c,s,label=lab)
    hline(a,1.,SLATE,":")
    a.set_xlim(0,2)
    a.set_ylim(.31,1.6)
    a.set_xticks([0,.5,1,1.5,2],["0","π/2","π","3π/2","2π"])
    a.set_yticks([.5,.75,1.,1.25,1.5])
    a.legend(loc="lower center",ncol=2,columnspacing=.7,borderaxespad=.04)
    a.set_xlabel(say("方位角   φ","Azimuth   φ"))
    title(b,"B","切得越窄，越省碰撞吗","Does a tighter cut save events?")
    r=read("azimuth_cuts")
    x=col(r,"n")
    y=col(r,"expected_central")
    b.scatter(x,y,s=24,color=SLATE,alpha=.72,linewidth=0)
    for i,c,off in [(x.argmin(),ORANGE,1.37),(y.argmin(),BLUE,1.25)]:
        b.scatter(x[i],y[i],s=35,color=c,zorder=4)
        b.annotate(f"{x[i]:.0f} → {y[i]:.0f}",xy=(x[i],y[i]),
                   xytext=(320,310 if c==ORANGE else 62),fontsize=8.65,
                   color=c,va="center",ha="left",
                   arrowprops={"arrowstyle":"-","color":c,"lw":.9})
    b.set_xscale("log")
    b.set_yscale("log")
    b.set_xlim(20,70000)
    b.set_ylim(31,5.e5)
    b.set_xticks([30,100,1000,10000],["30","100","1k","10k"])
    b.set_yticks([100,1000,10000,100000],["100","1k","10k","100k"])
    b.minorticks_off()
    b.set_xlabel(say("选中事件数 → 所需中央事件数","Selected → central events needed"))
    finish(f,"azimuth")


def tagger():
    f,a,b=panels(3.3,gap=.125)
    title(a,"A","末态螺旋度关联的上界","Helicity correlation ceiling")
    r=read("tag_curve")
    F,x=col(r,"photon_fraction"),col(r,"maximum")
    a.fill_between(F,0,x,color=SKY)
    line(a,F,x,BLUE)
    y=float(r[0]["vector"])
    hline(a,y,ORANGE)
    a.set(xlim=(.25,.80),ylim=(.30,1.08),xticks=[.3,.4,.5,.6,.7,.8])
    a.scatter(.727695,.545485,color=BLUE,s=25,zorder=4)
    a.vlines(.727695,.545485,y,lw=1.1,color=JADE,ls=':')
    tag(a,.696,.49,"0.545",BLUE,"right",9.3)
    tag(a,.787,.825,"0.760",ORANGE,"right",9.3)
    tag(a,.27,.407,say("无自旋 1 极点","No spin 1 pole"),BLUE)
    a.set_xlabel(say("光子事件接收比例   F","Photon acceptance   F"))
    title(b,"B","需要多少有效标签","How many useful tags?")
    labels=[say("理想","Ideal"),say("80% 束流","80% beam"),say("只用方向","Direction"),say("能量和方向","Energy + angle"),
            say("再加偏差","Add bias"),say("放宽强度","Wider bound")]
    d=read("tag_budget")
    b.grid(False)
    b.set_xscale("log")
    for j,(row,txt) in enumerate(zip(d,labels)):
        n=int(row["n"])
        y=5-j
        c=BLUE if j<2 else ORANGE if j<4 else PLUM
        b.hlines(y,10,n,color=c,lw=3)
        b.scatter(n,y,color=c,s=20,zorder=4)
        tag(b,10,y+.31,txt,SLATE,size=8.2)
        tag(b,57000,y+.31,f"{n:,}",c,"right",8.55)
    b.set(xlim=(8,72000),ylim=(-.49,5.81),yticks=[])
    b.set_xticks([10,100,1000,10000],["10","100","1k","10k"])
    b.minorticks_off()
    b.grid(axis="x")
    b.set_xlabel(say("标签数   /   对数刻度","Tags   /   log scale"))
    finish(f,"helicity")


def phase():
    f,a,b=panels(3.19,left=.075,gap=.114)
    title(a,"A","极点留数重新分配 · %","Redistributing the residue · %")
    r=read("phase_spectrum")[:10]
    y=100*col(r,"fraction")
    a.bar(col(r,"J"),y,width=.68,color=PLUM)
    tag(a,1,2.55,"0",ORANGE,"center",9.4)
    a.set(ylim=(0,39),xticks=[1,2,3,4,5,6,7,8,9,10],xlim=(.3,10.7))
    a.set_xlabel(say("分波  J","Partial wave  J"))
    title(b,"B","实能量上的自旋 1 份额","Spin 1 fraction at real energies")
    r=read("phase_path")
    x,y=col(r,"E"),col(r,"full_J1_ratio")
    line(b,x,y,PLUM,label=say("转相后","Rephased"))
    hline(b,1.,BLUE,"--",label=say("原振幅","Original"))
    b.set(xlim=(10,215),ylim=(-.08,1.15),xticks=[30,60,90,120,150,180,210],yticks=[0,.25,.5,.75,1.])
    b.set_xlabel(say("硬散射能量   /   GeV","Hard energy   /   GeV"))
    tag(b,192,.886,say("原振幅","Original"),BLUE,"center")
    tag(b,149,.22,say("转相后","Rephased"),PLUM,"center")
    finish(f,"phase")


def contrast():
    f,a,b=panels(3.12,left=.088,gap=.116,share=.57,bottom=.18,top=.80)
    title(a,"A","固定极点时，换掉数据","Change the observations")
    r=read("common")
    items=[("baseline",say("全部","Full")),("sum_beams",say("左右相加","Sum L/R")),
           ("without_SLD",say("无 SLD","No SLD")),("one_more",say("补一格","Add one")),
           ("DELPHI","DELPHI"),("ALEPH","ALEPH")]
    for j,(key,txt) in enumerate(items):
        y=len(items)-j-1
        x=float(next(t for t in r if t["case"]==key)["gap_min"])
        c=BLUE if j<3 else JADE if j==3 else ORANGE
        a.barh(y,x,height=.5,color=c)
        tag(a,-.3,y,txt,SLATE,"right")
        tag(a,x+.21,y,f"{x:.2f}",c,"left",8.25)
    a.grid(False)
    a.grid(axis="x")
    a.set(yticks=[],xlim=(-4,11.05),xticks=[0,2,4,6,8,10])
    a.set_xlabel(say("下界与读数相隔的误差数","Gap in estimated errors"))
    title(b,"B","固定权重，换探测器","Vary the detector")
    v=read("hardware")
    x=col(v,"min_gap")
    y=np.arange(1,len(x)+1)
    b.scatter(y,x,s=26,color=JADE)
    hline(b,4,SLATE,":")
    b.set(xlim=(.51,9.49),ylim=(3.6,7.65),xticks=[1,3,5,7,9],yticks=[4,5,6,7])
    tag(b,1,4.5,say("判据取 4","Cut at 4"),SLATE)
    b.set_xlabel(say("响应设定的编号","Response setting"))
    finish(f,"contrast")


def flag():
    from scipy.stats import poisson
    f,a,b=panels(3.1,left=.085,gap=.115,share=.51,bottom=.182,top=.806)
    title(a,"A","只收到一个“是”","A single “yes”")
    r=read("flag_curve")
    t=read("flag_reply")[0]
    x=col(r,"error")
    low,top,cap=[col(r,s) for s in ("low","high","ceiling")]
    valid=x<=.017
    a.fill_between(x[valid],low[valid],top[valid],color=SKY)
    line(a,x[valid],top[valid],BLUE,width=1.4)
    line(a,x[valid],low[valid],BLUE,width=1.4)
    line(a,x,cap,ORANGE,"--",1.6)
    a.axvline(.017,color=SLATE,ls=":",lw=.96)
    z,v=float(t["error"]),float(t["measurement"])
    a.scatter(z,v,s=21,color=INK,zorder=6)
    tag(a,.0151,v+.0005,"LEP",INK,"right")
    tag(a,.0087,.1005,say("回答“是”","Yes"),BLUE,"center")
    tag(a,.002,.188,say("排除界","Exclusion bound"),ORANGE)
    tag(a,.01775,.064,"0.017",SLATE,"left",8.25)
    a.set(xlim=(0,.025),ylim=(.05,.20),xticks=[0,.005,.010,.015,.020,.025],
          yticks=[.06,.09,.12,.15,.18])
    a.set_xlabel(say("表列误差  /  pb","Quoted error  /  pb"))
    a.set_ylabel(say("后向格截面  /  pb","Bin rate  /  pb"),labelpad=3)
    a.tick_params(axis="x",labelsize=8.25)
    title(b,"B","另做一次计数实验","A new counting experiment")
    d=read("count_reply")[0]
    j=np.arange(11,80)
    y1=poisson.pmf(j,float(d["mean_vector"]))
    y2=poisson.pmf(j,float(d["mean_null"]))
    b.axvspan(10,39.5,color=SKY)
    b.axvline(39.5,color=BLUE,lw=.95,ls=":")
    line(b,j,y1,BLUE)
    line(b,j,y2,ORANGE,"--")
    tag(b,32.5,.079,say("向量解","Vector"),BLUE,"center")
    tag(b,55.5,.069,say("高阶波","Higher waves"),ORANGE,"center")
    tag(b,22.4,.048,say("至多 39","≤ 39"),INK,"center",8.6)
    b.set(xlim=(10,77),ylim=(0,.087),xticks=[10,20,30,40,50,60,70],
          yticks=[0,.02,.04,.06,.08],yticklabels=["0","2%","4%","6%","8%"])
    b.set_xlabel(say("后向格中记录的事件数","Events in the backward bin"))
    finish(f,"flag")


def fraction():
    f,a,b=panels(3.16,left=.067,gap=.108,share=.464,bottom=.18,top=.80)
    title(a,"A","八支波的强度占比","Power in eight waves")
    w=sample("witness_waves",recipe="eight_162")
    X=col(w,"J")
    u=100*col(w,"power")/sum(col(w,"power"))
    a.bar(X,u,color=[ORANGE]+[JADE]*7,width=.66)
    tag(a,1,9,"1.88%",ORANGE,"center",8.2)
    tag(a,2,91,f"{u[1]:.1f}%",JADE,"center")
    tag(a,3,19,f"{u[2]:.1f}%",JADE,"center",8.25)
    a.set(xlim=(.15,8.55),ylim=(0,100),xticks=X,yticks=[0,25,50,75,100],
          yticklabels=["0","25%","50%","75%","100%"])
    a.set_xlabel(say("分波   J","Partial wave   J"))
    title(b,"B","最后向一格 · pb","Most backward bin · pb")
    rows=sample("aperture_bins",block="lep",bin=1)
    en=rates("lep").energies
    alt=sample("witness_bins",recipe="eight_162",block="lep")[::10]
    assert np.allclose(col(alt,"observed"),col(rows,"measured"))
    error(b,en,col(rows,"measured"),col(rows,"error"))
    line(b,en,col(rows,"vector"),BLUE)
    line(b,en,col(alt,"prediction"),JADE,"--")
    b.set(xlim=(181,208),xticks=[183,189,196,202,207],ylim=(0,.284),
          yticks=[0,.05,.10,.15,.20,.25])
    b.set_xlabel(say("碰撞能量   /   GeV","Collision energy   /   GeV"))
    tag(b,183.4,.218,say("八支波","Eight waves"),JADE)
    b.annotate("",xy=(189,.144),xytext=(188,.203),arrowprops=dict(arrowstyle="-",color=JADE,lw=.8))
    tag(b,195.8,.031,say("纯向量","Pure vector"),BLUE,"center")
    b.annotate("",xy=(198,.098),xytext=(197,.05),arrowprops=dict(arrowstyle="-",color=BLUE,lw=.8))
    finish(f,"fraction")


def main():
    OUT.mkdir(exist_ok=True)
    for t in ("zh","en"):
        lang(t)
        for fn in (edge,observed,bit,data,sld,spins,aperture,truncation,one,cover,
                   cross,pooling,scale,transverse,tagger,phase,contrast,flag,fraction):
            fn()
        print(t,"figures drawn.")


if __name__=="__main__":
    main()
