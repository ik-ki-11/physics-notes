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
      "mathtext.fontset":"dejavusans","svg.fonttype":"path","svg.hashsalt":"scattering6",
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


def axes(a,b):
    for ax in (a,b):
        base(ax)
        ax.tick_params(labelsize=8.55)


def dotline(ax,x,y,c,style="o-",**kw):
    ax.plot(x,y,style,lw=1.55,ms=4.8,color=c,mew=1,mec="white",**kw)


def label(ax,x,y,s,c,align="left",size=8.5):
    ax.text(x,y,s,fontsize=size,color=c,va="center",ha=align)


def crossbars(ax,tab):
    x=np.arange(10)*.2-.9
    v=arr(tab,"obs")
    ax.errorbar(x,v,yerr=[v-arr(tab,"lower"),arr(tab,"upper")-v],fmt="o",
                capsize=2.3,ms=4.1,color=INK,mew=.95,lw=1.05,zorder=6,label="OPAL")
    angles(ax)


def twins():
    r=read("interference")
    m=read("matched")
    rows=[v for v in m if .4<=float(v["z"])<=.60]
    x=arr(rows,"z")
    f,a,b=duo(3.14,left=.061,right=.975,gap=.122,bottom=.208,top=.806)
    axes(a,b)
    panel(a,"A","十格平均截面相同","Ten identical bin averages")
    panel(b,"B","把第八格再分开","Split the eighth bin")
    a.axvspan(.4,.6,color="#FBE4D4",zorder=-2)
    crossbars(a,r)
    a.stairs(arr(r,"minimiser"),np.arange(11)/5-1,color=SEA,lw=2.1,label=say("两模型","Both models"))
    a.set_ylim(0,4.7)
    a.set_yticks([0,1,2,3,4])
    a.text(.018,.96,"pb",va="top",transform=a.transAxes,color=MUTE,fontsize=8.4)
    a.legend(loc="upper left",bbox_to_anchor=(0,.862),handlelength=1.4,borderaxespad=0,labelspacing=.3)
    b.axvspan(.52,.6,color="#FBE4D4",zorder=-3)
    b.axvline(.52,lw=1,ls=":",color=MUTE)
    line(b,x,arr(rows,"mixture"),SEA,lw=2.1)
    line(b,x,arr(rows,"coherent"),SUN,"--",2.1)
    b.set_xlim(.396,.604)
    b.set_ylim(0,6.45)
    b.set_yticks([0,2,4,6])
    b.set_xticks([.4,.46,.52,.6])
    b.set_xticklabels(["0.40","0.46","0.52","0.60"])
    b.set_xlabel(r"$z=\cos\theta$")
    label(b,.403,5.58,say("相干   83.6%","Coherent   83.6%"),SUN)
    label(b,.403,4.54,say("混合   41.6%","Mixture   41.6%"),SEA)
    save(f,"twins")


def split():
    from math import comb
    r=read("splits")
    f,a,b=duo(3.24,left=.075,right=.983,top=.804,bottom=.216,gap=.123)
    axes(a,b)
    panel(a,"A","每格最有用的一刀","Best split in each bin")
    panel(b,"B","九个事件的两种预测","Nine new events")
    v=[max(abs(float(row["mixture_left"])-float(row["coherent_left"]))
           for row in r if int(row["bin"])==i) for i in range(1,11)]
    a.bar(range(1,11),100*np.array(v),color=[SUN if i==7 else SKY for i in range(10)],width=.72)
    a.set_ylim(0,50)
    a.set_xticks(range(1,11))
    a.set_xlabel(say("角区编号","Angular bin"))
    label(a,1,46,say("概率差（百分点）","Gap in percentage points"),MUTE,size=8.2)
    b.axvspan(6.5,9.5,color="#FBE4D4",zorder=-1)
    for p,c,offset,title in [(.4159388108347,SEA,-.19,say("混合","Mixture")),
                             (.8364065,SUN,.19,say("相干","Coherent"))]:
        v=[comb(9,i)*p**i*(1-p)**(9-i) for i in range(10)]
        b.bar(np.arange(10)+offset,v,width=.375,color=c,label=title)
    b.set_xticks(np.arange(10))
    b.set_ylim(0,.415)
    b.set_yticks([0,.1,.2,.3,.4])
    b.set_xlim(-.52,9.57)
    b.set_xlabel(say("落在分界线右侧的个数","Number to the right"))
    b.legend(loc="upper left",borderaxespad=0,handlelength=1.2)
    save(f,"split")


def frontier():
    v=read("frontier")
    s=read("sparse")
    f,a,b=duo(3.06,left=.078,right=.981,bottom=.205,top=.814,gap=.12)
    axes(a,b)
    panel(a,"A","只保留部分角区","Keep fewer bins")
    panel(b,"B","允许模型有偏差","Allow a shape mismatch")
    n=arr(s,"number")
    m=arr(s,"best")*100
    dotline(a,n,m,SEA)
    a.scatter(n[[2,6]],m[[2,6]],s=56,facecolor=SUN,ec="white",zorder=4)
    a.set_xticks(n)
    a.set_ylim(-3,73)
    a.set_yticks([0,20,40,60],["0","20%","40%","60%"])
    a.set_xlabel(say("保留的格数","Bins retained"))
    label(a,3.23,34,"43.85%",SUN)
    label(a,7,66.3,"58.62%",SUN,"center")
    x=arr(v,"delta")*100
    y=arr(v,"minimum")*100
    b.fill_between(x,y,0,color="#DDEEEB",zorder=-1)
    line(b,np.r_[x,20],np.r_[y,0],SEA,lw=2.0)
    b.scatter([10,x[-1]],[24.669183981,0],s=37,facecolor=SUN,ec="white",zorder=4)
    label(b,10.7,30,"24.67%",SUN)
    label(b,19.6,10,"18.21%",SUN,"right")
    b.set(ylim=(-3,73),xlim=(-.25,20.2))
    b.set_yticks([0,20,40,60],["0","20%","40%","60%"])
    b.set_xticks([0,5,10,15,20])
    b.set_xlabel(say("总变差距离（%）","Total variation distance (%)"))
    save(f,"frontier")


def certificate():
    r=read("interference")
    f,a,b=duo(3.04,left=.069,right=.981,bottom=.205,top=.802,gap=.112)
    axes(a,b)
    panel(a,"A","十格各乘多少","Weights for all ten bins")
    panel(b,"B","实现下限的一组混合","A mixture on the bound",size=9.4)
    x=np.arange(1,11)
    w=arr(r,"contrast")
    a.bar(x,w,color=[SUN if v<0 else SEA for v in w],width=.69)
    a.set_xticks(x)
    a.set_ylim(-3,3)
    a.set_xlabel(say("角区编号","Angular bin"))
    s=[row for row in read("witnesses") if row["index"]=="0" and "_" in row["key"]]
    y=[sum(100*float(row["value"]) for row in s if int(row["key"].split("_")[0])==j) for j in range(7)]
    b.bar(range(7),y,color=[SUN if j==1 else SKY for j in range(7)],width=.7)
    b.set_ylim(0,70)
    b.set_xticks(range(7))
    b.set_yticks([0,20,40,60],["0","20%","40%","60%"])
    b.set_xlabel(say("角动量 J","Angular momentum J"))
    label(b,1.63,57.7,"58.62%",SUN)
    save(f,"certificate")


def spin():
    r=read("shape")
    x=arr(r,"z")
    f,a,b=duo(3.12,left=.067,right=.98,bottom=.213,top=.803,gap=.132)
    axes(a,b)
    panel(a,"A","两种自旋，同一偶分布","Two spins, one even law",size=9.7)
    panel(b,"B","只读前后的差别","A signed angular weight")
    for ax in a,b:
        angles(ax)
    a.fill_between(x,0,.4*arr(r,"tensor01"),color="#F5CEB7",label=say("自旋 2，01","Spin 2, 01"))
    a.fill_between(x,.4*arr(r,"tensor01"),arr(r,"vector_even"),color="#B2DCD5",label=say("自旋 2，±","Spin 2, ±"))
    line(a,x,arr(r,"vector_even"),INK,"--",1.9,label=say("自旋 1","Spin 1"))
    a.legend(loc="upper center",ncol=2,handlelength=1.3,columnspacing=.9,borderaxespad=0,fontsize=8.05)
    a.set_ylim(0,1.07)
    line(b,x,arr(r,"W1"),SEA)
    line(b,x,np.where(x<=0,-1,1),MUTE,"--",1.0)
    label(b,-.94,.6,say("实线   W₁","Solid   W₁"),SEA)
    label(b,.12,-.64,say("虚线   前后计数","Dashed   F/B"),MUTE,size=8.2)
    b.set(ylim=(-1.13,1.13),yticks=[-1,-.5,0,.5,1])
    save(f,"angular")


def binning():
    r=read("angular_bins")
    s=read("acceptance")
    f,a,b=duo(3.08,left=.071,right=.977,bottom=.216,top=.803,gap=.14)
    axes(a,b)
    panel(a,"A","分十格后怎样加权","Weights after binning")
    panel(b,"B","视野不全时的假信号","Lost angular coverage")
    edges=np.linspace(-1,1,11)
    a.stairs(arr(r,"K1"),edges,color=SUN,lw=1.55,baseline=None,label=r"$K_1$")
    x=read("shape")
    line(a,arr(x,"z"),arr(x,"W1"),SEA,label=r"$W_1$")
    a.set_ylim(-1.3,1.3)
    a.legend(loc="upper left",borderaxespad=0,handlelength=1.5,labelspacing=.3)
    angles(a)
    for key,c,j,st in [("pure_2",SEA,2,"o-"),("pure_3",SUN,3,"s--")]:
        dotline(b,arr(s,"cut"),arr(s,key),c,st,label=f"J = {j}")
    b.legend(loc="upper left",bbox_to_anchor=(0,.94),borderaxespad=0,handlelength=1.5)
    b.set_xticks([.7,.8,.9,1])
    b.set_xlabel(say("最大 |z|","Maximum |z|"))
    b.set_ylim(-.42,.035)
    save(f,"bins")


def count():
    f,a,b=duo(3.1,left=.078,right=.98,bottom=.22,top=.807,gap=.137)
    axes(a,b)
    panel(a,"A","一比特检验的检出率","Power of the bit test")
    panel(b,"B","背景没有已知形状时","Unspecified background")
    rr=read("power")
    x=arr(rr,"n")/1000
    y=arr(rr,"power")
    line(a,x,100*y,SEA)
    a.axhline(80,color=SUN,lw=1,linestyle="--")
    a.scatter([45.867],[80],c=SUN,ec="white",s=40,zorder=4)
    label(a,46.1,66,"45,867",SUN,"right")
    a.set_xticks([0,10,20,30,40,50])
    a.set_xlim(-1,51)
    a.set_ylim(0,94)
    a.set_yticks([0,20,40,60,80],["0","20%","40%","60%","80%"])
    a.set_xlabel(say("事件数（千）","Events (thousands)"))
    r=[q for q in read("events") if q["flips"]=="0" and q["A"]=="0.0159" and float(q["n"])>0]
    x=arr(r,"background")*100
    y=arr(r,"n")/1000
    dotline(b,x,y,SKY)
    b.axvspan(.65006746,.71,color="#F5CEB7")
    b.set(xlim=(-.02,.704),ylim=(-15,1000),xticks=[0,.2,.4,.6],yticks=[0,250,500,750,1000])
    label(b,.48,889,"860 k",SKY,"right")
    b.set_xlabel(say("背景上限（%）","Contamination cap (%)"))
    label(b,.02,655,say("事件数（千）","Events (thousands)"),MUTE,size=8.05)
    save(f,"count")


def lineshape():
    f,a,b=duo(3.1,left=.069,right=.977,bottom=.211,top=.805,gap=.123)
    axes(a,b)
    panel(a,"A","Z 峰附近的截面（nb）","Near the Z peak (nb)")
    panel(b,"B","最佳干涉系数随质量改变","Mass and interference")
    samples=read("points")
    err=np.sqrt(sum(arr(samples,k)**2 for k in ("stat","energy","spread","lumi","selection")))
    c=read("curves")
    a.errorbar(arr(samples,"E"),arr(samples,"observed"),yerr=err,fmt="o",ms=3.9,mec="white",
               mew=.45,color=INK,lw=.8,zorder=5)
    line(a,arr(c,"E"),arr(c,"kf"),SEA,label=say("含辐射","With ISR"))
    line(a,arr(c,"E"),arr(c,"bare"),SUN,"--",1.55,label=say("无辐射","No ISR"))
    a.set(xlim=(87.8,94.7),ylim=(0,1.86),xticks=[88,90,92,94],yticks=[0,.5,1,1.5])
    a.set_xlabel(say("质心能量（GeV）","Energy (GeV)"))
    a.legend(loc="upper left",bbox_to_anchor=(-.035,1.01),borderaxespad=0,fontsize=8.15,
             handlelength=1.6,handletextpad=.47)
    v=read("valley")
    p=read("profiles")[0]
    b.axvspan(float(p["low"]),float(p["high"]),color="#DDEEEB")
    line(b,arr(v,"M"),arr(v,"j"),SKY)
    y=read("fits")[0]
    b.scatter([float(y["M"])],[float(y["j"])],s=45,c=SUN,ec="white",zorder=6)
    b.set(xlim=(90.925,91.435),ylim=(-.8,.8),xticks=[91,91.2,91.4],yticks=[-.6,-.3,0,.3,.6])
    b.set_xlabel(say("固定的质量（GeV）","Fixed mass (GeV)"))
    label(b,91.403,.602,r"$j$",SKY,"right",size=10)
    label(b,90.94,-.634,r"$\rho=-0.982$",MUTE)
    for ax in a,b:
        ax.ticklabel_format(useOffset=False,axis="x")
    save(f,"peak")


def radiation():
    r=read("holdout")
    f,a,b=duo(3.05,left=.056,right=.979,bottom=.21,top=.806,gap=.093)
    for ax in a,b:
        ax.grid(axis="y")
        ax.set(xlim=(187,208),ylim=(1.75,9.4),xticks=[189,196,202,207],yticks=[2,4,6,8])
        ax.tick_params(labelsize=8.6)
        ax.set_xlabel(say("质心能量（GeV）","Energy (GeV)"))
    panel(a,"A","宽选区（pb）","Inclusive selection (pb)")
    panel(b,"B","严选区（pb）","Tight selection (pb)")
    x=arr(r,"E")
    for ax,key in zip((a,b),("incl","tight")):
        ax.errorbar(x,arr(r,key),yerr=arr(r,key+"_err"),fmt="o",color=INK,
                    ms=4.2,capsize=2,lw=.9,zorder=5,label="OPAL")
        line(ax,x,arr(r,"kf_"+key),SEA,label=say("含辐射","With ISR"))
        line(ax,x,arr(r,"bare_both"),SUN,"--",1.6,label=say("无辐射","No ISR"))
    label(a,188,2.75,r"$s^\prime/s>0.01$",MUTE,size=9)
    label(b,188,6.03,r"$s^\prime/s>0.7225$",MUTE,size=9)
    b.legend(loc="upper right",borderaxespad=0,fontsize=8.2,handlelength=1.65,labelspacing=.19)
    save(f,"radiation")


def design():
    s=read("subsets")
    x=arr(s,"k")
    f,a,b=duo(3.15,left=.077,right=.977,bottom=.218,top=.807,gap=.123)
    axes(a,b)
    panel(a,"A","最弱方向保留的信息","Least information kept")
    panel(b,"B","模拟中的质量误差（MeV）","Mass errors in toys (MeV)",size=9.2)
    a.fill_between(x,100*arr(s,"p10"),100*arr(s,"p90"),color="#D0E6EA",alpha=.9)
    line(a,x,100*arr(s,"median"),SKY,"--",1.4)
    dotline(a,x,100*arr(s,"best"),SEA)
    a.axhline(90,ls=":",lw=1.04,color=SUN)
    a.scatter(12,92.765,s=54,color=SUN,edgecolors="white",zorder=5)
    a.set(xlim=(3.6,18.4),ylim=(-5,107),xticks=np.arange(4,19,2))
    a.set_yticks([0,25,50,75,100],["0","25%","50%","75%","100%"])
    a.set_xlabel(say("保留的扫描点数","Scan rows retained"))
    sims=read("sim_fits")
    p=float(read("fits")[0]["M"])
    limits=np.arange(-350,351,25)
    for k,c,style in [("18",SEA,"-"),("4",SUN,"--")]:
        z=1000*(arr([r for r in sims if r["points"]==k],"M")-p)
        hist,_=np.histogram(z,limits)
        b.stairs(hist/len(z)*100,limits,color=c,lw=1.65,linestyle=style,
                 label=k+say(" 点"," rows"))
    b.set(ylim=(0,20),xlim=(-350,350),xticks=[-300,-150,0,150,300])
    b.set_yticks([0,5,10,15,20],["0","5%","10%","15%","20%"])
    b.set_xlabel(say("拟合值减输入值","Fitted minus input"))
    b.legend(loc="upper left",borderaxespad=0,fontsize=8,handlelength=1.4,handletextpad=.35)
    save(f,"design")


def scores():
    r=read("compression")
    f=plt.figure(figsize=(6.55,2.7))
    a=f.add_axes([.135,.25,.824,.605])
    vals=np.array([arr(r,name) for name in ("wM","wG","wr","wj")])
    norm=vals/np.abs(vals).max(1)[:,None]
    from matplotlib.colors import LinearSegmentedColormap
    a.imshow(norm,cmap=LinearSegmentedColormap.from_list("scores",[SUN,"#F6F7F4",SKY]),
             vmin=-1,vmax=1,aspect="auto")
    a.set_xticks(range(18),np.arange(8,26))
    a.set_yticks(range(4),["1   M","2   Γ","3   r","4   j"])
    for y in [.5,1.5,2.5]:
        a.axhline(y,lw=3,color="white")
    for x in np.arange(.5,17,1):
        a.axvline(x,lw=1.5,color="white")
    a.set_xlabel(say("原表行号","Row in the source table"))
    a.text(0,1.08,say("负权重","Negative"),transform=a.transAxes,color=SUN)
    a.text(1,1.08,say("正权重","Positive"),transform=a.transAxes,color=SKY,ha="right")
    save(f,"scores")


def light():
    f,a,b=duo(3.12,left=.087,right=.976,bottom=.214,top=.804,gap=.157)
    panel(a,"A","同一前后不对称的解","Same pole asymmetry",size=9.7)
    panel(b,"B","两条途径的结果","Two determinations")
    a.grid(axis="y")
    b.grid(axis="x")
    x=np.linspace(.077,.275,200)
    y=4*.0159/3/x
    a.fill_between(x,4*.0136/3/x,4*.0182/3/x,color="#D4E5F2")
    line(a,x,y,SKY)
    a.axvspan(.15138-.00216,.15138+.00216,color=SUN,alpha=.5)
    a.scatter([.15138],[.140045],s=38,ec="white",c=SUN,zorder=3)
    a.set(xticks=[.1,.15,.2,.25],yticks=[.1,.15,.2,.25,.3],ylim=(.052,.328))
    a.set_xlabel(r"$A_e$")
    label(a,.25,.295,r"$A_\mu$",SKY,"center",size=10)
    r=read("effective")[6]
    for i,(v,d,c,lab) in enumerate([(float(r["value"]),float(r["sd"]),SEA,say("由电子与前后差反推","Inferred from OPAL + SLD")),
                                   (.142,.015,SUN,say("SLD 直接测量","SLD direct"))]):
        b.errorbar([v],[1-i],xerr=[d],color=c,capsize=4,lw=1.8,fmt="o")
        label(b,.105,1.36-i,lab,c,size=8.25)
    b.set(xlim=(.10,.18),xticks=[.1,.12,.14,.16,.18],ylim=(-.45,1.74),yticks=[])
    b.set_xlabel(r"$A_\mu$")
    for ax in a,b:
        ax.tick_params(labelsize=8.5)
    save(f,"chiral")


def phase():
    f,a,b=duo(3.05,left=.065,right=.978,bottom=.21,top=.805,gap=.121)
    axes(a,b)
    panel(a,"A","同一条截面曲线","Identical intensity")
    panel(b,"B","不同的复振幅","Different amplitudes")
    r=read("phase")
    for i,c,k in [("1",SEA,"-"),("2",SUN,"--")]:
        x,y=arr(r,"real"+i),arr(r,"imag"+i)
        line(a,arr(r,"s"),arr(r,"rate"+i),c,k,2.8 if i=="1" else 1.35)
        line(b,x,y,c,k,1.8,label=r"$d=0.1$" if i=="1" else r"$d=-0.7$")
        b.scatter(x[60],y[60],s=38,c=c,ec="white",zorder=5)
    a.set_xlabel(r"$s$")
    a.set(xlim=(.05,1.95),xticks=[.1,.5,1,1.5,1.9])
    a.text(.04,.88,r"$|A|^2$",transform=a.transAxes,color=MUTE)
    b.set_xlabel(r"$\mathrm{Re}\, A$")
    b.axvline(0,lw=.8,color=GRID,zorder=0)
    b.text(.045,.92,r"$\mathrm{Im}\, A$",transform=b.transAxes,color=MUTE)
    b.set_ylim(-2.05,1.25)
    b.legend(loc="upper right",borderaxespad=.02,handlelength=1.2,fontsize=7.9,labelspacing=.22)
    save(f,"phase")


def amplitudes():
    f,a,b=duo(3.14,left=.078,right=.977,bottom=.202,top=.806,gap=.132)
    a.grid(axis="y")
    for ax in a,b:
        ax.tick_params(labelsize=8.55)
    panel(a,"A","三格强度相同的解","Three identical rates")
    panel(b,"B","相对误差 10% 的事件数","Events for 10% precision",size=9.55)
    r=read("branches")
    x=np.linspace(.015,.82,321)
    def shape(row):
        f=sum(float(row["w"+str(l)])*np.polynomial.legendre.Legendre.basis(l)(x) for l in (1,3,5))
        return ((1+x)/2)**4*f*f
    for i,c,style,title in [(0,SEA,"-",say("第五篇","Note 5")),(1,SUN,"--",say("第二解","Second fit"))]:
        line(a,x,1000*shape(r[i]),c,style,1.75,label=title)
    a.set_yscale("log")
    a.set_ylim(.0002,240)
    a.set(xlim=(0,.81),xticks=[0,.2,.4,.6,.8])
    a.set_yticks([.001,.1,10],["0.001","0.1","10"])
    a.axvline(.5,ls=":",color=MUTE,lw=.8)
    a.legend(loc="upper left",bbox_to_anchor=(.01,.85),borderaxespad=0,fontsize=8,handlelength=1.3)
    a.set_xlabel(say("角度变量 z","Angular coordinate z"))
    label(a,.04,77,r"$10^3 I(z)$",MUTE)
    b.grid(False,axis="y")
    b.grid(axis="x")
    designs=read("level_design")
    names=["continuous","all10","wide5","wide3","front3"]
    titles=[say("连续","Full"),say("十格","10"),say("宽五格","5 wide"),say("宽三格","3 wide"),say("前三格","3 front")]
    for i,name in enumerate(names):
        v=float(next(t["n_10pct"] for t in designs if t["scheme"]==name))
        c=SUN if name=="wide3" else SKY
        b.plot([100,v],[i,i],color=c,lw=2.1)
        b.scatter([v],[i],c=c,ec="white",s=34,zorder=5)
        if name!="front3":
            label(b,v*1.58,i,f"{v:,.0f}",c)
        else:
            label(b,v*.70,i-.32,"1.95 M",c,"right")
    b.set_xscale("log")
    for ax in a,b:
        ax.minorticks_off()
    b.set_ylim(-.45,4.45)
    b.set_xlim(100,4e6)
    b.set_xticks([1e2,1e4,1e6])
    b.set_yticks(range(5),titles)
    b.set_xlabel(say("期望总数","Expected total"))
    save(f,"level")


def noise():
    f,a,b=duo(3.13,left=.071,right=.969,bottom=.22,top=.804,gap=.153)
    panel(a,"A","只知道十格的总量","Unknown shape in a bin")
    panel(b,"B","多取高阶项的代价","The price of deblurring")
    r=[row for row in read("envelopes") if row["nominal"]=="189"]
    x=arr(r,"radius")
    a.grid(axis="y")
    a.fill_between(x,arr(r,"min"),arr(r,"max"),color="#D6EBE9")
    dotline(a,x,arr(r,"min"),SEA)
    dotline(a,x,arr(r,"max"),SKY,"s--")
    a.set(ylim=(0,.74),xlim=(-.06,2.06),xticks=[0,.5,1,1.5,2])
    a.set_xlabel(say("误差范围倍数","Box scale"))
    a.text(.04,.91,r"$\langle W_1\rangle$",transform=a.transAxes,color=MUTE)
    b.grid(axis="y")
    v=[r for r in read("blur") if float(r["sigma"])==.15]
    x=arr(v,"K")
    dotline(b,x,arr(v,"uniform_bias"),SEA,label=say("偏差上界","Bias bound"))
    dotline(b,x,arr(v,"sd_45867"),SUN,"s--",label=say("标准差","Std. dev."))
    b.set_yscale("log")
    b.set_xticks([2,8,14,20,26])
    b.set_ylim(2e-7,2.e4)
    b.set_yticks([1.e-6,1.e-3,1,1000])
    b.set_xlabel(say("保留的项数","Terms retained"))
    b.legend(loc="upper left",borderaxespad=0,handlelength=1.4)
    save(f,"noise")


def real_angles():
    r=read("angular_results")
    markers=read("peak_markers")
    f,a,b=duo(3.15,left=.083,right=.982,bottom=.21,top=.807,gap=.155)
    axes(a,b)
    panel(a,"A","Z 峰附近的读图值","Digitised near the Z")
    panel(b,"B","高能数据的加权结果","Weighted high-energy bins",size=9.05)
    s=[v for v in markers if v["error_nb"]=="1e-05"]
    t=arr(s,"midpoint")
    a.errorbar([0,1,2],t,yerr=[t-arr(s,"shape_min"),arr(s,"shape_max")-t],fmt="o",
               color=SEA,capsize=4,lw=1.6)
    a.set(xticks=[0,1,2],xlim=(-.35,2.35))
    a.set_xticklabels([say("较低","Low"),say("峰顶","Peak"),say("较高","High")])
    a.set_xlabel(say("相对于峰的位置","Relative to the peak"))
    s=[v for v in r if v["weight"]=="avg"]
    x=arr(s,"nominal")
    b.errorbar(x,arr(s,"T"),yerr=[arr(s,"stat_down"),arr(s,"stat_up")],fmt="s",
               color=SKY,capsize=3,lw=1.4,ms=4)
    b.set(xticks=[189,196,202,207],ylim=(-.015,.595),xlim=(188,208))
    b.set_xlabel(say("标称能量（GeV）","Nominal energy (GeV)"))
    save(f,"moments")


def joint_spin():
    f,a,b=duo(3.06,left=.09,right=.975,bottom=.216,top=.795,gap=.152,share=.47)
    panel(a,"A","同一个平均值能落在哪","Where a mean can land",size=9.6)
    panel(b,"B","测准耦合要多少次","Precision costs events",size=9.6)
    a.grid(axis="x")
    r=read("joint_intervals")[:5]
    for i,v in enumerate(r):
        c=SEA if i==0 else SKY
        y=5-i
        lo,hi=arr([v],"lower")[0],arr([v],"upper")[0]
        a.hlines(y,lo,hi,lw=3.3,color=c)
        a.vlines([lo,hi],y-.116,y+.116,lw=1.25,color=c)
    a.scatter([.10053],[5],s=30,zorder=4,edgecolors="white",facecolors=SUN,lw=.9)
    a.set(xlim=(.061,.217),ylim=(.55,5.55),xticks=[.07,.11,.15,.19],
          yticks=range(1,6),yticklabels=[f"J = {i}" for i in range(5,0,-1)])
    a.set_xlabel(say("三次权重的平均值","Mean cubic weight"))
    b.grid(axis="x")
    raw=read("joint_cost")
    b.set_xscale("log")
    for i in range(3):
        pair=raw[2*i:2*i+2]
        x=arr(pair,"n_precision")
        b.hlines(3-i,x[1],x[0],color="#90A5AD",lw=1.35)
        b.scatter(x[0],3-i,color=SUN,s=33,marker="s",label=say("一个","One") if i==0 else None,zorder=3)
        b.scatter(x[1],3-i,color=SEA,s=40,marker="o",label=say("两个角均值","Two means") if i==0 else None,zorder=3)
    b.set(xlim=(2.5e3,2.5e8),ylim=(.07,3.47),yticks=[1,2,3],
          yticklabels=["100%","70%","0%"],xticks=[1e4,1e6,1e8])
    b.tick_params(which="minor",bottom=False)
    b.legend(loc="lower center",ncol=2,fontsize=8.1,handlelength=1.3,handletextpad=.5,
             borderaxespad=.15,columnspacing=1)
    b.set_xlabel(say("有效事件数，按电子偏振分组","Events by beam polarisation"))
    save(f,"joint_spin")


if __name__=="__main__":
    for lang in ("zh","en"):
        language(lang)
        for fn in (twins,split,frontier,certificate,spin,binning,count,
                   lineshape,radiation,design,scores,light,phase,amplitudes,noise,real_angles,joint_spin):
            fn()
        print("Figures ready",lang)
