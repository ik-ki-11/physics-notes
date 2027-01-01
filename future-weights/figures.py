"""Plot the synthetic examples. PNG files include all CJK lettering."""
from model import np, HERE, cap, star, minimum, G, H, a, batch_error
import os
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Arc
from matplotlib.ticker import PercentFormatter
mpl.rcParams.update({"axes.spines.top":False,"axes.spines.right":False,
    "axes.spines.left":False,"axes.edgecolor":"#aac0ca","font.size":14,
    "axes.labelcolor":"#163447","text.color":"#163447","xtick.color":"#405d6b",
    "ytick.color":"#405d6b","xtick.major.size":0,"ytick.major.size":0,
    "axes.unicode_minus":False,"axes.axisbelow":True})
ink,blue,green,rust,grey = "#143044","#18639a","#00776e","#bd4821","#637987"
def save(key):
    fig.savefig(HERE/"figures"/(key+"-"+lang+".png"), dpi=190, facecolor="white")
    plt.close(fig)

def plain(ax,ticks):
    ax.set_yticks(ticks)
    ax.yaxis.set_major_formatter(PercentFormatter(xmax=1,decimals=0))
    ax.grid(axis="y",color="#d3e2e5",linewidth=0.8)
    ax.tick_params(pad=7)

for lang in ["zh","en"]:
    zh=lang=="zh"
    mpl.rcParams["font.family"]=["DejaVu Sans", os.environ.get("NOTES_CJK_SANS","Hiragino Sans GB")]
    def L(c,e):return c if zh else e
    fig,ax=plt.subplots(figsize=(10,4.05))
    fig.subplots_adjust(left=.035,right=.97,top=.94,bottom=.09)
    ax.axis('off')
    x=np.linspace(0,2.3,400)
    ax.plot([-1.32,0],[0,0],lw=4,color=ink)
    ax.axvline(0,lw=1,color=grey,ls=(0,(3,3)))
    for b,c in zip([3,1,-1,-3],[green,blue,rust,"#8d5896"]):
        ax.plot(x,b*np.exp(-1/np.maximum(x,.001)**2),lw=3,c=c)
        ax.text(2.4,b*np.exp(-1/2.3**2),f"c = {b}",ha='left',va='center',color=c,weight='bold')
    ax.text(-.7,.23,L('同一段记录','Same record'),ha='center',weight='bold',color=ink)
    ax.text(.08,2.18,L('各阶导数都为零','All derivatives vanish'),va='center',color=grey)
    ax.text(0,-2.65,'t = 0',ha='center',weight='bold')
    ax.set(xlim=(-1.42,3.02),ylim=(-2.8,2.82))
    save("tails")

    fig,axes=plt.subplots(1,2,figsize=(10,4.35))
    fig.subplots_adjust(left=.01,bottom=.08,right=.99,top=.98,wspace=.08)
    for ax,C,type_ in zip(axes,[H,G],['H','G']):
        ax.axis("off")
        pts=np.array([[-1.05,.98],[1.05,.98],[1.05,-.7],[-1.05,-.7]])
        ax.set(xlim=(-1.65,1.65),ylim=(-1.55,1.76))
        for i in range(4):
            for j in range(i+1,4):
                p,q=pts[i],pts[j]
                ax.plot(*np.array([p,q]).T,color="#8aabb7",lw=1.6,ls="--" if j-i==2 else "-")
        for i,j in [(0,1),(1,2),(2,0)]:
            p,q=pts[i],pts[j]
            ax.annotate("",xy=.84*q+.16*p,xytext=.84*p+.16*q,
                arrowprops=dict(arrowstyle="-|>",mutation_scale=18,lw=2.5,color=green if C[i,j].imag==0 else rust))
            d={(0,1):[0,.21],(1,2):[.2,0],(2,0):[-.17,.18]}[i,j]
            ax.text(*((p+q)/2+d),'1' if C[i,j].imag==0 else '+i',fontsize=16,
                 weight="bold",color=green if C[i,j].imag==0 else rust,ha="center",va="center",
                 bbox=dict(fc="white",ec="none",pad=1))
        for j,p in enumerate(pts):
            ax.scatter(*p,s=600,color=ink,zorder=3)
            ax.text(*p,str(j+1),ha="center",va="center",color="white",fontsize=15,weight="bold")
        ax.text(0,-1.26,type_+L('    环相位  ','    Loop phase  ')+('0°' if type_=='H' else '+90°'),
                color=green if type_=='H' else rust,ha='center',weight='bold',fontsize=17)
    save("loops")

    fig,ax=plt.subplots(figsize=(10,4.8))
    fig.subplots_adjust(left=.092,bottom=.22,right=.946,top=.855)
    ax.set(xlim=(0,1.01),ylim=(.475,1.025))
    plain(ax,np.arange(.5,1.01,.1))
    ax.axvspan(star,1,facecolor='#ffeee4')
    ax.axvline(star,ls=(0,(3,4)),c=rust,lw=1.4)
    ax.plot([0,star],[.5,cap],color=green,lw=3.6)
    ax.plot([star,1],[cap,1],color=rust,lw=3.6)
    ax.hlines(cap,0,1,color=ink,lw=1.6,ls=(0,(4,3)))
    ax.scatter([star,1],[cap,1],s=76,color=rust,clip_on=False,zorder=5)
    ax.set_xticks([0,.2,.4,.6,star,1],["0","0.2","0.4","0.6","0.866","1"])
    ax.get_xticklabels()[4].set_color(rust)
    ax.set_xlabel(L('可见度  v','Visibility  v'),labelpad=8)
    ax.text(0,1.075,L('通过率  S','Pass probability  S'),weight='bold',fontsize=17)
    ax.text(.02,.952,L('逐次等亮的上限    93.30%','Equal intensity on every trial    93.30%'),color=ink)
    ax.text(.48,.548,L('可用随机相位重现','Random phases suffice'),ha="center",color=green,weight="bold")
    ax.annotate(L('需要放开等亮条件','Unequal intensities needed'),xy=(.955,.975),xytext=(.819,1.075),
                arrowprops=dict(arrowstyle='->',color=rust),color=rust,ha="center")
    save("threshold")

    fig,ax=plt.subplots(figsize=(10,4.85))
    fig.subplots_adjust(left=.1,right=.948,bottom=.22,top=.865)
    plain(ax,[0,.02,.04,.06])
    ax.set(xlim=(.90,1.001),ylim=(-.004,.074))
    s=np.linspace(.90,1,1501)
    y=np.array([minimum(w) for w in s])
    ax.fill_between(s,0,y,color="#ffeee4")
    ax.plot(s,y,c=rust,lw=3)
    ax.vlines(cap,0,.062,color=grey,ls="--",lw=1)
    ax.set_xticks([.9,cap,.95,.975,1],["90%","93.30%","95%","97.5%","100%"])
    ax.text(.90,.081,L('最小平均偏离  D','Minimum mean departure  D'),weight='bold',fontsize=17)
    ax.set_xlabel(L('通过率  S','Pass probability  S'), labelpad=8)
    for p,px,py in [(.95,.945,.024),(1,.982,.061)]:
        t=minimum(p)
        ax.scatter([p],[t],s=64,c=rust,clip_on=False,zorder=4)
        ax.annotate(f"{100*t:.3f}%",xy=(p,t),xytext=(px,py),arrowprops=dict(arrowstyle='->',color=rust),
                    color=rust,ha='center',weight='bold')
    save("departure")
