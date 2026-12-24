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
NAVY, TEAL, RUST = "#17364B", "#007B73", "#C64E28"
INDIGO, GREY, GRID = "#505AA3", "#506373", "#DAE4E7"
DARK = "#1E2F41"
ZH = False


def tr(cn,en):
    return cn if ZH else en


def load(name):
    return np.genfromtxt(HERE/"data"/(name+".csv"),delimiter=",",names=True)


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
        "legend.fontsize":8.,"legend.frameon":False,"svg.hashsalt":"selfconsistent-second-order",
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


def logu(ax,ticks):
    ax.set_xscale("log")
    ax.xaxis.set_major_locator(FixedLocator(ticks))
    ax.xaxis.set_major_formatter(FuncFormatter(lambda x,p:f"{x:g}"))
    ax.xaxis.set_minor_locator(FixedLocator([]))
    ax.set_xlabel(tr("体积半径比  u","Volume radius  $u$"))


def crossing():
    data = load("expansion")
    u = data['u']
    f,ax = canvas(3.47)
    f.subplots_adjust(left=.093,right=.974,top=.84)
    ax.axhspan(-.05,.05,color='#f8e7d3',lw=0)
    ax.axhline(0,color=RUST,lw=.9)
    ax.axhline(-1/3,color=GREY,lw=1.,ls=(0,(2,2)))
    ax.axhline(-1,color=GREY,lw=.9)
    take = u>=1.18
    ax.plot(u[take],data["Pg"][take]/data["Eg"][take],c=INDIGO,lw=1.55,
            dashes=[4,2.1],label=tr("上篇的几何项","Geometry alone"))
    ax.plot(u[take],data["P"][take]/data["E"][take],c=TEAL,lw=2.3,
            label=tr("含场、辐射和初值补偿","Including field, radiation and compensation"))
    for x,offset in [(1.628,(32,-48)),(36.349,(15,24))]:
        ax.plot(x,0,'o',c=RUST,ms=5,zorder=4)
        ax.annotate(f"{x:g}",(x,0),textcoords='offset points',xytext=offset,
                    ha='center',fontsize=8.2,color=RUST,weight='bold',
                    arrowprops=dict(arrowstyle='-',shrinkB=5,color=RUST,lw=.8))
    ax.text(438,-.216,tr("曲率极限","Curvature limit"),ha="right",va='bottom',color=GREY,fontsize=8.2)
    ax.text(438,-.94,tr("宇宙学常数","Cosmological constant"),ha='right',color=GREY,fontsize=8.2)
    ax.set(xlim=(1.16,512),ylim=(-1.45,.5),yticks=[-1,-2/3,-1/3,0,1/3],
           yticklabels=['−1','−2/3','−1/3','0','1/3'])
    ax.set_ylabel(tr("压强与密度之比  w","Pressure / density  $w$"))
    logu(ax,[1.2,2,4,8,16,32,64,128,256,512])
    ax.legend(loc='lower left',bbox_to_anchor=(0.,1.015),ncol=2,borderaxespad=0,
              handlelength=3,columnspacing=1.8)
    save(f,'crossings',True)


def balance():
    f,a,b = split(3.24)
    f.subplots_adjust(left=.132,wspace=.43,right=.976)
    g = load("expansion")
    row = g[g['u']==2][0]
    values = np.array([row[t] for t in ['Eg','Ephi','Er','Ec','E']])
    labels = tr(['几何','场的响应','辐射','初值补偿','合计'],
                ['Geometry','Field','Radiation','Initial data','Total'])
    a.barh(range(5),values,height=.58,color=[INDIGO,RUST,'#649fbb','#c08945',TEAL])
    a.axvline(0,c=NAVY,lw=.8)
    a.set_yticks(range(5),labels)
    a.invert_yaxis()
    a.grid(axis="y",visible=False)
    a.set_xlim(-.85,1.28)
    for i,t in enumerate(values):
        a.text(t+np.sign(t)*.04,i,f'{t:.3f}',ha='left' if t>0 else 'right',
               va='center',fontsize=7.4)
    a.set_title(tr("半径加倍时的各项密度","Density at twice the radius"),loc='left')
    a.set_xlabel(tr("归一化密度  e","Scaled density  $e$"))
    u = g['u']
    r = (u>=8)&(u<=180)
    w = g['P'][r]/g['E'][r]
    pred = (15.389487-.01176104*u[r]**2)/(3*(15.389487+.01176104*u[r]**2))
    b.plot(u[r],w,color=TEAL,linewidth=2.4,label=tr("合计","Full sum"))
    b.plot(u[r],pred,c=RUST,lw=1.25,dashes=[3,2],
           label=tr("只取负二次和负四次项","Powers −2 and −4 only"))
    b.axhline(0,c=NAVY,lw=.85)
    b.plot(36.3486,0,"o",color=TEAL,ms=4)
    b.annotate("36.35",(36.3486,0),xytext=(8,15),textcoords="offset points",fontsize=8,color=TEAL)
    b.set_xlim(8,180)
    b.set_ylim(-.35,.55)
    b.set_title(tr("第二个零点从何而来","Origin of the second zero"),loc='left')
    logu(b,[8,16,32,64,128])
    b.set_ylabel('$w$',rotation=0,labelpad=2)
    b.legend(loc="upper right",fontsize=7.5)
    save(f,"balance")


def phase():
    f,ax = canvas(2.94)
    f.subplots_adjust(top=.837,bottom=.211)
    x = np.linspace(0,1,401)
    m = (1+3*np.cos(np.pi*x))/4
    v = 9/16*np.sin(np.pi*x)**2
    ax.plot(x,m*m+v,c=NAVY,lw=1.85,label=tr("分支分别求解后平均","Average of branch solutions"))
    ax.fill_between(x,m*m,m*m+v,color='#cfebe5',lw=0)
    ax.plot(x,m*m,c=TEAL,lw=2.1,label=tr("平均应力求解","Solution for the mean stress"))
    ax.plot(x,v,c=RUST,lw=1.7,dashes=[3,2],label=tr("两者之差","Difference"))
    t = np.arccos(-1/3)/np.pi
    ax.vlines(t,0,.5,color=GREY,linestyles=':',lw=1.15)
    ax.plot([t,t],[0,.5],'o',color=RUST,ms=4.2)
    ax.text(t+.019,.255,tr("相差 1/2","Gap of 1/2"),color=GREY,fontsize=8)
    ax.set(xlim=(0,1),ylim=(-.03,1.04),xticks=[0,.25,.5,.75,1],
           xticklabels=['0',r'$\pi/4$',r'$\pi/2$',r'$3\pi/4$',r'$\pi$'])
    ax.set_xlabel(tr(r"两条叠加分支的相对相位  θ",r"Relative phase  $\theta$"))
    ax.set_ylabel(tr("相对轴向响应的倍数","Fraction of axial response"))
    ax.legend(loc="lower left",bbox_to_anchor=(0,1.),ncol=3,borderaxespad=0,handlelength=2.)
    save(f,"phase",True)

def masses():
    f,a,b = split(3.3)
    f.subplots_adjust(left=.10,right=.974,wspace=.35)
    m = load('mass_curves')
    for mu,c,ls in [(.1,TEAL,"-"),(.5,RUST,"--"),(1,NAVY,"-"),(1.6,INDIGO,":")]:
        s = (m["mu"]==mu)&(m["u"]>=1.5)&(m["u"]<=1e4)
        a.plot(m['u'][s],m['w'][s],label=f"{mu:g}",color=c,ls=ls,lw=1.8)
    a.axhline(-1/3,color=GREY,ls=':',lw=.8)
    a.set_ylim(-1.08,.53)
    a.set_xlim(1.5,1.e4)
    a.set_yticks([-1,-2/3,-1/3,0,1/3],['−1','−2/3','−1/3','0','1/3'])
    logu(a,[2,10,100,1000,10000])
    a.set_ylabel(tr("总修正的  w","Total correction  $w$"))
    a.set_title(tr("只改场的质量","Changing the mass"),loc="left")
    a.legend(title=r"$mR$",title_fontsize=8,ncol=2,loc="upper right",
             borderaxespad=.17,frameon=True,facecolor='white',edgecolor='none',
             handlelength=1.35,columnspacing=.8,fontsize=7.3)
    z = load('cycles')
    t = z['mu']==1.6
    b.plot(z['cycle'][t],1e5*z['scaled_field'][t],c=TEAL,label=tr("密度","Density"))
    b.plot(z['cycle'][t],1e5*z['scaled_pressure'][t],c=RUST,ls="--",label=tr("压强","Pressure"))
    b.axhline(0,c=GREY,lw=.8)
    b.set(xlim=(0,1),xticks=[0,.25,.5,.75,1],ylim=(-6.3,7.7))
    b.set_title(tr("重场的一次振荡，mR = 1.6","One heavy cycle,  $mR=1.6$"),loc="left")
    b.set_xlabel(tr("对数半径中的周期份额","Fraction of a log-radius cycle"))
    b.set_ylabel(tr(r"场的修正乘  10⁵ u³",r"Field correction  $\times 10^5 u^3$"))
    b.legend(ncol=2,loc="upper right",borderaxespad=.18,fontsize=7.5)
    save(f,"mass",True)


def inhomogeneous():
    f,a,b = split(3.12)
    f.subplots_adjust(left=.098,wspace=.35)
    z = load('profiles')
    for u,c,ls in [(1.25,NAVY,"-"),(2.,TEAL,"--"),(4.,RUST,":")]:
        t = z['u']==u
        for ax,y in [(a,z['p']),(b,z['density_2'])]:
            ax.plot(z['chi'][t],y[t],color=c,ls=ls,label=rf"$u={u:g}$",lw=1.8)
    for ax in (a,b):
        ax.set(xlim=(0,np.pi),xticks=[0,np.pi/4,np.pi/2,3*np.pi/4,np.pi],
               xticklabels=['0',r'$\pi/4$',r'$\pi/2$',r'$3\pi/4$',r'$\pi$'])
        ax.axhline(0,c=GREY,lw=.65)
        ax.set_xlabel(tr(r"距北极的角距离  χ",r"Polar angle  $\chi$"))
    a.set_title(tr("二阶空间势  p","Second-order spatial potential  $p$"),loc='left')
    b.set_title(tr("二阶辐射密度系数","Second-order radiation contrast"),loc='left')
    a.legend(loc="best",fontsize=7.4,frameon=True,facecolor='white',edgecolor='none')
    save(f,"profiles")


def validation():
    f,a,b = split(3.08)
    f.subplots_adjust(left=.105,wspace=.35)
    x = load('nonlinear')
    for mu,c,mark in [(.1,TEAL,'o'),(1,RUST,'s'),(1.6,INDIGO,'^')]:
        i = (x['mu']==mu)&(x['u']==2.)
        a.loglog(x['eps'][i],abs(x['rel_error'][i]),color=c,marker=mark,ms=3.6,
                 lw=1.15,label=rf"$mR={mu:g}$")
    a.set_title(tr("非线性解与二阶预测","Nonlinear vs quadratic"),loc='left')
    a.set_xlabel(tr(r"耦合强度  ε",r"Coupling  $\epsilon$"))
    a.set_ylabel(tr("密度系数相对误差","Relative error in density"))
    a.legend(loc="upper left",fontsize=7.35)
    z = load('residuals')
    z = z[z['k']==2]
    keys = list(z.dtype.names[2:])
    for i,q in enumerate(keys):
        b.loglog(z['zeta'],z[q]/z[q][0],color=[TEAL,RUST,INDIGO][i%3],lw=1.4,alpha=.65)
    b.loglog(z['zeta'],(z['zeta']/.001)**3,color=NAVY,lw=1.1,dashes=[3,2],
             marker='o',markerfacecolor="white",ms=4,label=tr("三次幂","Cubic"))
    b.set_title(tr("七条局部方程的残差","Seven local residuals"),loc='left')
    b.set_xlabel(tr(r"耦合强度  ζ",r"Coupling  $\zeta$"))
    b.set_ylabel(tr("相对最大试验振幅时的值","Relative to largest trial"))
    b.legend(loc="upper left",fontsize=7.35)
    for ax in [a,b]:
        ax.xaxis.set_minor_locator(FixedLocator([]))
        ax.yaxis.set_minor_locator(FixedLocator([]))
    a.set_xticks([.0025,.005,.01,.02,.04],["0.0025","0.005","0.01","0.02","0.04"])
    b.set_xticks([1.e-4,2.5e-4,5.e-4,1.e-3],[r"$10^{-4}$",r"$2.5\cdot10^{-4}$",r"$5\cdot10^{-4}$",r"$10^{-3}$"])
    save(f,"validation")


def optical():
    f,a,b=split(3.15)
    f.subplots_adjust(left=.104,right=.965,wspace=.365,top=.835)
    data=load('optics')
    z=data['z']
    ix=int(np.argmin(abs(data['gap'])))
    z0=z[ix]
    a.set_title(tr("固定红移，全天平均的距离差","Mean distance at fixed redshift"),loc='left')
    a.axhline(0,color=GREY,lw=.8)
    a.fill_between(z,0,1000*data['gap'],color="#e4f2ee")
    a.plot(z,1000*data['gap'],color=TEAL)
    a.set_ylabel(tr("形变引起的二阶系数 × 10³","Shape coefficient × 10³"))
    a.set_ylim(-2.75,1.5)
    a.annotate("0.63437",(z0,0),xytext=(.31,-1.04),textcoords='data',fontsize=8.3,
               color=RUST,weight="bold",arrowprops=dict(arrowstyle='-',color=RUST,lw=.85))
    b.set_title(tr("平均值相同时，方向差仍在","Directional scatter survives"),loc="left")
    b.plot(z,1000*data['rms1'],color=INDIGO)
    b.set_ylim(0,40)
    b.set_ylabel(tr("一阶均方根系数 × 10³","First-order RMS × 10³"))
    b.annotate("33.76",(z0,1000*data['rms1'][ix]),xytext=(.39,20),textcoords='data',fontsize=8.3,
               color=RUST,weight="bold",arrowprops=dict(arrowstyle='-',color=RUST,lw=.85))
    for ax,y in [(a,0),(b,1000*data['rms1'][ix])]:
        ax.set_xlim(0,.72)
        ax.set_xticks([0,.2,.4,.6,.7])
        ax.set_xlabel(tr("观测红移  z","Observed redshift  $z$"))
        ax.axvline(z0,color=RUST,lw=.85,dashes=(2,3))
        ax.plot(z0,y,marker='o',color=RUST,ms=5)
    save(f,"optics",True)


def two_crosses():
    from ruler import round_response
    f = plt.figure(figsize=(7.05,3.06))
    a = f.add_axes([.017,.12,.38,.72])
    a.set_aspect('equal')
    a.set_xlim(-1.86,1.86)
    a.set_ylim(-1.76,1.77)
    a.axis("off")
    a.set_title(tr("同一中心，两种臂长","Two arm lengths, one centre"),loc="center")
    a.plot([-1.45,1.45],[0,0],color=INDIGO,lw=1.4)
    a.plot([0,0],[-1.45,1.45],color=INDIGO,lw=1.4)
    for r,color,mark in [(.8,TEAL,'o'),(1.45,INDIGO,'s')]:
        if r<1:
            a.plot([-r,r],[0,0],color=color,lw=2.2)
            a.plot([0,0],[-r,r],color=color,lw=2.2)
        a.plot([0,r,0,-r,0],[r,0,-r,0,r],lw=1.1,ls=(0,(3,2)),color=color)
        a.plot([0,r,0,-r],[r,0,-r,0],ls='none',marker=mark,color=color,ms=5)
    a.scatter([0],[0],s=26,facecolor="white",edgecolor=NAVY,lw=1,zorder=6)
    a.text(.25,-.22,r"$0.8R$",color=TEAL,fontsize=8.25,ha="center")
    a.text(1.32,.36,r"$1.45R$",color=INDIGO,fontsize=8.25,ha="left")
    a.text(-.12,1.47,"1",ha="right",va="center",color=NAVY,fontsize=8)
    a.text(1.45,-.14,"2",ha="center",va="top",color=NAVY,fontsize=8)
    a.text(-.12,-1.45,"3",ha="right",va="center",color=NAVY,fontsize=8)
    a.text(-1.45,-.14,"4",ha="center",va="top",color=NAVY,fontsize=8)
    f.text(.205,.055,tr("实线为两条对角线，虚线为边","Solid diagonals, dashed sides"),
           ha='center',color=GREY,fontsize=8)
    b = f.add_axes([.535,.21,.43,.63])
    u = np.geomspace(1.16,6.0,200)
    a1,a2 = .8,1.45
    def gain(t):
        j = round_response(np.array([a1,a2])/np.asarray(t)[...,None])
        return np.sum(abs(np.linalg.inv(j)[...,1,:]),axis=-1)
    b.loglog(u,gain(u),color=TEAL,label=tr("圆球处的误差放大率","Gain at the round metric"))
    b.loglog(u,5*u**4*(a1**-2+a2**-2)/(a2*a2-a1*a1),color=GREY,dashes=[4,3],lw=1.2,
             label=tr("短臂近似  ∝ u⁴",r"Short arms, $\propto u^4$"))
    b.set_title(tr("固定臂长，球越大越难读出形变","Larger spheres hide the distortion"),loc="left")
    b.set_xlabel(tr("体积半径比  u","Volume radius  $u$"))
    b.set_ylabel(tr("形变误差放大率","Shape error gain"))
    for v in [1.25,2.]:
        val=gain(v)
        b.plot(v,val,marker='o',color=RUST,ms=5)
        b.annotate(f"{val:.2f}",(v,val),xytext=(7,-4),textcoords="offset points",
                   color=RUST,fontsize=8,weight='bold')
    b.set_xlim(1.13,6.25)
    b.set_ylim(6,1.5e4)
    b.set_xticks([1.25,2,3,4,6],['1.25','2','3','4','6'])
    b.set_yticks([10,100,1000,10000])
    b.xaxis.set_minor_locator(FixedLocator([]))
    b.yaxis.set_minor_locator(FixedLocator([]))
    b.legend(loc='upper left',fontsize=7.4)
    save(f,"rulers",True)


if __name__=="__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--language",choices=("zh","en","both"),default="both")
    args = cli.parse_args()
    OUT.mkdir(parents=True,exist_ok=True)
    for lang in (["zh","en"] if args.language=="both" else [args.language]):
        setup(lang)
        crossing()
        balance()
        phase()
        masses()
        inhomogeneous()
        validation()
        two_crosses()
        optical()
