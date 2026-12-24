"""Regenerate the figures from CSV. Use --language en without a CJK typeface."""
from pathlib import Path
import argparse
import os
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
from matplotlib import pyplot as plt
from matplotlib import font_manager
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.ticker import FixedLocator, FuncFormatter, NullFormatter
import metric as mt
import stationary as st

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
        "legend.fontsize":8.,"legend.frameon":False,"svg.hashsalt":"spherical-geometry-notes",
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


def pair(height=3.03):
    fig,axes = plt.subplots(1,2,figsize=(7.1,height))
    fig.subplots_adjust(left=.092,right=.976,bottom=.188,top=.84,wspace=.32)
    return fig,*axes


def ticks(ax, values):
    ax.xaxis.set_major_locator(FixedLocator(values))
    ax.xaxis.set_major_formatter(FuncFormatter(lambda v,_: f"{v:g}"))
    ax.xaxis.set_minor_formatter(NullFormatter())


def title(ax,lbl,cn,en):
    ax.set_title(lbl+"   "+tr(cn,en),loc="left",color=NAVY)


def tag(ax,x,y,txt,color,where="left",size=8.4):
    ax.text(x,y,txt,ha=where,va="center",fontsize=size,color=color,
            bbox=dict(facecolor="white",edgecolor="none",pad=.65,alpha=.91))


def evolution():
    data = load("expansion")
    x = data["u"]
    fig,left,right = pair(3.1)
    for ax in (left,right):
        ax.set_xscale("log")
        ax.set_xlim(1,8)
        ticks(ax,[1,1.5,2,3,4,6,8])
        ax.set_xlabel(tr("半径比  u = a/R",r"Radius ratio  $u=a/R$"))
    title(left,"A","初始密度归一为 1","Density relative to its initial value")
    title(right,"B","压强与密度的比值","Pressure divided by density")
    left.set_yscale("log")
    left.set_ylim(3e-5,2.6)
    left.set_yticks([1.,.1,.01,.001,.0001])
    left.plot(x,np.ones_like(x),color=GREY,lw=1.2,ls="--")
    left.plot(x,x**-3,color=GREY,lw=1.2,ls="--")
    tag(left,5.4,1.07,r"$\Lambda$",GREY)
    tag(left,4.3,.024,tr("尘埃  u⁻³",r"Dust  $u^{-3}$"),GREY)
    for name,color,ls in [("tuned",TEAL,"-"),("line",RUST,(0,(3,1.2)))]:
        rho = data[name+"_E"]
        p = data[name+"_P"]
        left.plot(x,rho/rho[0],color=color,ls=ls)
        right.plot(x,p/rho,color=color,ls=ls)
    tag(left,1.3,.018,tr("叠加态","Superposition"),TEAL)
    tag(left,4.8,.00062,tr("张量单频","TT line"),RUST)
    right.set_ylim(-1.10,.38)
    right.set_yticks([-1.,-.75,-.5,-.25,0.,.25])
    for y in [0,-1]:
        right.axhline(y,color=GREY,ls="--",lw=1.0)
    tag(right,3.,-.13,tr("叠加态","Superposition"),TEAL)
    tag(right,1.15,.18,tr("张量单频","TT line"),RUST)
    tag(right,5.6,-.95,r"$\Lambda$",GREY)
    k = np.where(x==2)[0][0]
    for ax,y,xy,txt in [(left,data["tuned_E"][k]/data["tuned_E"][0],(2.3,.105),"3.31%"),
                        (right,data["tuned_P"][k]/data["tuned_E"][k],(2.25,-.46),r"$-0.088$")]:
        ax.scatter([2],[y],s=32,color=TEAL,edgecolor="white",zorder=8,linewidth=.9)
        ax.annotate(txt,(2,y),xytext=xy,color=TEAL,fontsize=8.7,
                    arrowprops=dict(arrowstyle="-",color=TEAL,lw=.8))
    save(fig,"expansion",True)


def clock():
    dat = load("clock")
    x = dat["tau"]
    fig,a,b = pair()
    for ax in (a,b):
        ax.set_xscale("log")
        ax.set_xlim(.005,100)
        ax.set_xlabel(tr("时间窗  τ = σₜ / R",r"Time window  $\tau=\sigma_t/R$"))
        ticks(ax,[.01,.1,1,10,100])
    title(a,"A","九个四极分量的总均方根","RMS over nine quadrupoles")
    a.set_yscale("log")
    a.set_ylim(160.,1.6e6)
    for n,lab,c,ls in [("rms_R3",r"$X_3$",TEAL,"-"),("rms_R4",r"$X_4$",RUST,"--"),
                       ("rms_W",r"$X_E$",INDIGO,"-.")]:
        a.plot(x,dat[n],color=c,ls=ls,label=lab)
    a.legend(loc="upper right",ncol=1,handlelength=2.5)
    title(b,"B","空间曲率取决于测量方向","Spatial curvature by probe angle")
    for n,lab,c,ls in [("R3_parallel",r"$0^\circ$",TEAL,"-"),
                       ("R3_60",r"$60^\circ$",RUST,"--"),
                       ("R3_perpendicular",r"$90^\circ$",INDIGO,"-.")]:
        b.plot(x,dat[n],color=c,ls=ls,label=lab)
    b.set_ylim(-55,1650)
    b.set_yticks([0,400,800,1200,1600])
    b.legend(loc="lower left",ncol=1)
    save(fig,"clock",True)


def balance():
    dat = load("shell")
    k = dat["k"]
    fig,a,b = pair(3.1)
    title(a,"A","三种扰动各自贡献多少","Three contributions to the balance")
    a.set_xscale("log")
    a.set_xlim(1,524288)
    a.axhline(0,color=NAVY,lw=1.)
    for n,lab,c,ls in [("E_S_x","S",RUST,"--"),("E_V_x","V",INDIGO,"-."),
                       ("E_TT_x","TT",GREY,":"),("E_x",tr("合计","Total"),TEAL,"-")]:
        a.plot(k,dat[n],label=lab,ls=ls,color=c)
    a.set_ylabel(r"$E/(k+1)^2$")
    a.set_xlabel(tr("量子态阶数  k",r"Occupied degree  $k$"))
    a.legend(ncol=2,loc="upper left",columnspacing=1)
    a.scatter([44],[dat["E_x"][k==44][0]],s=20,color=TEAL,edgecolor="white",lw=.7,zorder=5)
    a.annotate(r"$k=44$",(44,0),(7,16),color=TEAL,fontsize=8.3,
               arrowprops=dict(arrowstyle="-",color=TEAL,lw=.75))
    title(b,"B","同一判据下的三处零点","Three zeros of the balance tests")
    x = np.linspace(1,2,175)
    b.axhline(0,color=NAVY,lw=1.)
    for n,label,c,ls in [(1024,r"$(A+2E)/x$",TEAL,"-"),(524288,r"$(A-E)/x$",RUST,"--")]:
        coeff = st.coefficients(n)
        E,_,A = np.array([st.separated(n,u,coeff=coeff).sum(0) for u in x]).T
        y = A-E if n!=1024 else A+2*E
        b.plot(x,y,color=c,ls=ls,label=label)
        for row in load("roots"):
            if row["k"]==n:
                b.scatter(row["b"],0,color=c,edgecolor="white",lw=.9,s=32,zorder=5)
    b.set_xlim(1.,2.)
    b.set_ylim(-5.1,6.4)
    b.set_xlabel(r"$b=\lambda_k^2/(k+1)^2$")
    b.legend(loc="upper right")
    save(fig,"balance")


def geometric():
    fig,a,b = pair(3.1)
    dat = load("cap")
    title(a,"A","球面上的最小失真","Least distortion on a sphere")
    for n,lab,color,ls in [("Dcap",tr("完整球冠","Full cap"),TEAL,"-"),("D8",r"$N=8$",INDIGO,"-."),
                           ("D4",r"$N=4$",RUST,"--")]:
        a.plot(dat["angle"],dat[n],label=lab,color=color,ls=ls)
    a.set_xlim(0,np.pi/2)
    a.set_xticks(np.pi*np.arange(5)/8,["0",r"$\pi/8$",r"$\pi/4$",r"$3\pi/8$",r"$\pi/2$"])
    a.set_xlabel(r"$r/R$")
    a.set_ylabel(r"$\mathcal{D}$")
    a.legend(loc="upper left")
    title(b,"B","三维标量曲率的重建误差","Error in recovered scalar curvature")
    raw = load("rays")
    for eps,c,mkr in ((.02,TEAL,"o"),(0.,GREY,"s"),(-.02,RUST,"^")):
        z = raw[raw["eps"]==eps]
        b.loglog(z["r"],z["abs_error"],lw=1.15,color=c,marker=mkr,markersize=4.,mfc="white",
                 label=r"$\epsilon="+f"{eps:g}"+r"$")
    b.set_xlabel(tr("测量半径  r/R",r"Probe radius  $r/R$"))
    b.legend(loc="upper left",handlelength=1.5)
    tag(b,.135,.0015,r"$\propto r^2$",GREY,size=9.6)
    save(fig,"recovery")


def motifs():
    fig = plt.figure(figsize=(7.1,2.82))
    axs = [fig.add_axes([.018+.337*i,.09,.295,.81]) for i in range(3)]
    for ax in axs:
        ax.set(xlim=(-1.27,1.27),ylim=(-1.23,1.26),aspect="equal")
        ax.set_axis_off()
    a,b,c = axs
    title(a,"A","交叉的两条线","Two crossed wires")
    title(b,"B","带中心的三角形","Triangle and centre")
    title(c,"C","合并代价的缺口","Joint price defects")
    for ax,n,start in [(a,4,np.pi/4),(b,3,np.pi/2)]:
        t = np.arange(n)*2*np.pi/n+start
        z = (1.03*np.exp(1j*t))
        ax.add_patch(plt.Circle((0,0),1.03,color=GRID,fill=False,ls="--",lw=1))
        closed = np.r_[z,z[0]]
        ax.plot(closed.real,closed.imag,color=GREY if n==4 else RUST,lw=1.2 if n==4 else 2,
                ls="--" if n==4 else "-")
        for r in z:
            ax.plot([0,r.real],[0,r.imag],color=TEAL if n==4 else GREY,
                    lw=2 if n==4 else 1.,ls="-" if n==4 else "--")
        ax.scatter(z.real,z.imag,s=45,c=NAVY,edgecolor="white",lw=1.,zorder=6)
        ax.scatter(0,0,s=33,facecolor="white",edgecolor=NAVY,lw=1.15,zorder=7)
        ax.text(0,-.22,r"$p$",ha="center",fontsize=9.5)
    tag(a,.02,.91,r"$s_4$",GREY,"center")
    tag(a,.24,.46,r"$r$",TEAL)
    tag(b,.09,.54,r"$r$",GREY)
    tag(b,.0,-.74,r"$s_3$",RUST,"center")
    c.set_axis_on()
    c.set_aspect("auto")
    c.set_position([.714,.215,.26,.652])
    c.set(xlim=(0.,1.2),ylim=(-.04,1.58))
    rr = np.linspace(.002,1.2,120)
    c.plot(rr,3*mt.cells(1.,rr)[:,4]/rr**3,color=TEAL)
    c.plot(rr,8*mt.cells(-1.,rr)[:,5]/np.sqrt(3)/rr**3,color=RUST,ls="--")
    c.set_xlabel(tr("r（曲率半径为 1）",r"$r$  (unit curvature radius)"),fontsize=8.1)
    c.set_xticks([0,.4,.8,1.2])
    c.set_yticks([0,.5,1.,1.5])
    tag(c,.2,1.29,r"$3\Delta_+/r^3$",TEAL)
    tag(c,.13,.54,r"$8\Delta_-/(\sqrt{3}r^3)$",RUST)
    save(fig,"cells",True)


def aperture():
    d = load("aperture")
    rays = load("polar")
    from aperture import BLIND
    fig,left,right = pair(2.95)
    fig.subplots_adjust(wspace=.335,bottom=.192)
    for ax in (left,right):
        ax.axhline(0,color=GREY,lw=.8)
        ax.set_xlabel(tr("十字半径  r",r"Cross radius  $r$"))
    title(left,"A","曲率振幅的读出比例","Signed amplitude transfer")
    title(right,"B","四阶信号反号处","Degree four changes sign")
    for q,c,ls in [(2,TEAL,"-"),(4,RUST,"--"),(6,INDIGO,"-.")]:
        left.plot(d["r"],d["T"+str(q)],label=rf"$\ell={q}$",color=c,ls=ls)
        sel = rays[rays["ell"]==q]
        left.scatter(sel["r"],sel["shooting"],s=16,facecolor="white",edgecolor=c,lw=1,zorder=4)
    left.set(xlim=(0,1.59),ylim=(-.06,1.04),xticks=[0,.5,1.,1.5],yticks=[0,.25,.5,.75,1.])
    left.legend(loc="upper right",handlelength=2.4)
    left.set_ylabel(r"$T_\ell(r)$")
    right.set(xlim=(1.25,1.569),ylim=(-.033,.065),xticks=[1.25,1.35,1.45,1.55],
              yticks=[-.02,0,.02,.04,.06])
    right.plot(d["r"],d["T4"],color=RUST,ls="--")
    right.axvline(BLIND,color=GREY,ls=":",lw=1)
    right.scatter([BLIND],[0],s=30,facecolor="white",edgecolor=RUST,lw=1.2,zorder=4)
    right.annotate(r"$r_* \approx 1.37669$",xy=(BLIND+.004,.001),xytext=(1.407,.033),
                   fontsize=8.4,color=NAVY,arrowprops=dict(arrowstyle="-",color=GREY,lw=.8))
    save(fig,"aperture",True)


def future():
    from late import late_result
    bounds = late_result()
    # Read a rounded midpoint only for the reference line on the plot.
    def midpoint(s):
        return float(s.strip("[]").split()[0])
    d = load("future")
    d = d[d["u"] >= 4.]
    x = d["u"]
    fig,a,b = pair(2.93)
    title(a,"A","密度乘以半径比的平方",r"Density times $u^2$")
    title(b,"B","压强比的晚期极限","Late pressure ratio")
    for ax in (a,b):
        ax.set_xscale("log")
        ax.set_xlim(4.,1.e6)
        ticks(ax,[4,10,100,1000,1e4,1e5,1e6])
        ax.set_xticklabels(["4","10",r"$10^2$",r"$10^3$",r"$10^4$",r"$10^5$",r"$10^6$"])
        ax.set_xlabel(tr("半径比  u = a/R",r"Radius ratio  $u=a/R$"))
    a.set_yscale("log")
    a.set_ylim(.010,3.8)
    a.set_ylabel(r"$u^2 E$")
    b.set_ylim(-.43,.37)
    b.set_xlim(4,1e3)
    ticks(b,[4,10,30,100,300,1000])
    b.set_ylabel(r"$P_g/E$")
    b.set_yticks([-1/3,-.2,0,.2])
    b.set_yticklabels([r"$-1/3$","−0.2","0","0.2"])
    b.axhline(-1/3,color=GREY,ls=":",lw=1.3)
    for key,m,c,ls,ref,lab in [
        ("equal4",25.,TEAL,"-",25*midpoint(bounds["k4"]["scaled_limit"]),
         tr("等能线总和","All equal-energy lines")),
        ("line",1.,RUST,"--",midpoint(bounds["line_4_8"]["unscaled_limit"]),
         tr("单条张量波","One TT line"))]:
        v = d[key+"_u2E"]
        a.axhline(ref,color=c,ls=":",lw=1.)
        a.plot(x,m*v,color=c,ls=ls)
        b.plot(x,d[key+"_u2P"]/v,color=c,ls=ls,label=lab)
        tag(a,1.8e5,ref*1.55,f"{ref:.5f}",c,where="right")
    b.legend(loc="upper right",fontsize=7.7)
    save(fig,"future",True)


def short_clock():
    import json
    with (HERE/"data"/"late.json").open(encoding="utf-8") as file:
        certificate = json.load(file)["short_clock"]
    target = float(certificate["vacuum_tau_cubed"].strip("[]").split()[0])
    d = load("short_clock")
    d = d[d["tau"] <= .5]
    x = 1/d["tau"]
    fig,a,b = pair(2.94)
    title(a,"A","真空项乘以时间宽度的三次方",r"Vacuum term times $\tau^3$")
    title(b,"B","一粒子态减真空","One particle minus vacuum")
    for ax in (a,b):
        ax.set_xscale("log",base=2)
        ax.set_xlim(2,256)
        ticks(ax,[2,4,8,16,32,64,128,256])
        ax.set_xlabel(tr("过去的逆时间宽度  1/τ",r"Inverse past clock width  $1/\tau$"))
    a.set_ylabel(r"$10^3\,\tau^3 C_{\rm vac}$")
    a.set_ylim(0,1.06)
    a.set_yticks([0,.2,.4,.6,.8,1.0])
    a.plot(x,1000*d["tau3_vacuum"],color=RUST)
    a.axhline(1000*target,color=GREY,lw=1.35,ls=":")
    tag(a,2.7,.87,tr("极限  0.95418","Limit  0.95418"),GREY)
    tag(a,205,.63,"0.85102",RUST,"right")
    a.scatter([256],[1000*d["tau3_vacuum"][0]],zorder=4,color=RUST,s=18,clip_on=False)
    b.set_ylim(.15,.78)
    b.set_yticks([.2,.3,.4,.5,.6,.7])
    b.set_ylabel(r"$C_{\rm exc}$")
    b.plot(x,d["excess"],color=TEAL)
    b.plot(x,d["excess_TT2"],color=INDIGO,ls="--")
    tag(b,3.4,.55,tr("全部阶数","All degrees"),TEAL)
    tag(b,3.4,.277,tr("只取二阶张量波","TT degree two only"),INDIGO)
    tag(b,220,.574,"0.69612",TEAL,"right")
    tag(b,220,.28,"0.21926",INDIGO,"right")
    save(fig,"short-clock",True)


def resonance():
    fig,ax = plt.subplots(figsize=(7.1,2.18))
    fig.subplots_adjust(left=.083,right=.976,bottom=.26,top=.94)
    d = load("retarded")
    for col,label,c,ls in [("resonant",r"$1.0$",TEAL,"-"),("near",r"$1.1$",RUST,"--"),
                          ("off",r"$1.5$",INDIGO,"-."),("envelope",r"$\eta/(2\omega_*)$",GREY,":")]:
        ax.plot(d["eta"],d[col],label=label,color=c,ls=ls,lw=1.35)
    ax.set_xlim(0,70)
    ax.set_ylim(0,47)
    ax.set_ylabel(r"$|F/Q_0|$")
    ax.set_xlabel(tr("共形时间  η",r"Conformal time  $\eta$"))
    ax.legend(ncol=2,loc="upper left",title=r"$\nu/\omega_*$")
    save(fig,"resonance")


def globe():
    """Orthographic rendering of a real quadrupole on a great S^2."""
    n = 1100
    v = np.linspace(-1.12,1.12,n)
    x,y = np.meshgrid(v,v[::-1])
    ok = x*x+y*y <= 1
    z = np.sqrt(np.maximum(1-x*x-y*y,0))
    field = z*z-2*x*x+1.5*y*y
    cm = LinearSegmentedColormap.from_list("spherical",["#153055","#07596B","#009283","#94CDB8",
                                                     "#F3E9C4","#E59B62","#BA4525"])
    col = cm((field+2)/3.5)
    light = np.clip(.81*z+.34*y-.21*x,0,1)
    col[:,:,:3] *= (.70+.30*light)[:,:,None]
    col[:,:,3] = ok
    fig,ax = plt.subplots(figsize=(3.5,3.5))
    fig.subplots_adjust(left=0,right=1,bottom=0,top=1)
    ax.imshow(col,extent=[-1.12,1.12,-1.12,1.12])
    ax.contour(x,y,np.where(ok,field,np.nan),levels=np.arange(-1.75,1.5,.25),
               colors="white",linewidths=.52,alpha=.46,linestyles="solid")
    a = .88
    v = np.linspace(-a,a,250)
    for b in (np.pi/4,-np.pi/4):
        ax.plot(np.sin(v)*np.cos(b),np.sin(v)*np.sin(b),lw=1.55,c="white")
    pts = np.c_[np.cos(np.arange(4)*np.pi/2+np.pi/4)*np.sin(a),
                np.sin(np.arange(4)*np.pi/2+np.pi/4)*np.sin(a),np.full(4,np.cos(a))]
    for p,q in zip(pts,np.roll(pts,1,axis=0)):
        xy = np.linspace(p,q,120)
        xy /= np.linalg.norm(xy,axis=1)[:,None]
        ax.plot(*xy[:,:2].T,lw=1.1,c="white",ls=(0,(2,2)))
    ax.scatter(*pts[:,:2].T,s=42,facecolor="white",edgecolor=NAVY,lw=1,zorder=7)
    ax.scatter(0,0,s=39,facecolor=NAVY,edgecolor="white",lw=1,zorder=7)
    ax.set_axis_off()
    fig.savefig(OUT/"quadrupole.png",dpi=260,transparent=True,metadata={"Software":"Matplotlib"})
    plt.close(fig)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--language",choices=["zh","en","both"],default="both")
    opts = cli.parse_args()
    OUT.mkdir(exist_ok=True)
    for language in (["zh","en"] if opts.language=="both" else [opts.language]):
        setup(language)
        for draw in (evolution,clock,balance,geometric,motifs,aperture,future,short_clock,resonance):
            draw()
    globe()
