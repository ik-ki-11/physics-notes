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
        "legend.fontsize":8.,"legend.frameon":False,"svg.hashsalt":"shapes-and-matter",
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


def mixing():
    t=load('mix_curve')
    v=load('combined')
    v=v[(v['mass_eV']==1e-19)&(v['free']>0)&(v['align2']==1)&(v['cut']==48)]
    fig,ax=canvas(3.48)
    fig.subplots_adjust(left=.095,right=.955,bottom=.184,top=.866)
    x=t['fraction']*100
    y=t['parallel']*1e6
    ax.set_title(tr('同向的两种驻波怎样改变晚期物质量','Late matter response to two aligned standing waves'),loc='left')
    ax.axhline(0,color=GREY,lw=1.0)
    ax.fill_between(x,0,y,where=y>=0,color='#d9eee9',interpolate=True)
    ax.fill_between(x,0,y,where=y<0,color='#fae6da',interpolate=True)
    diag=(t['ff']+t['ss'])*1e6
    ax.plot(x,diag,color=RUST,ls=(0,(4,2)),lw=1.45)
    ax.plot(x,y,color=TEAL,lw=2.3)
    ax.plot(100*v['fast_fraction'],1e6*v['share'],'o',mfc='white',mec=NAVY,mew=1.25,ms=5,
            label=tr('非线性复算','Nonlinear check'))
    ax.scatter([25],[1.e6*v['share'][v['fast_fraction']==.25][0]],s=50,c=TEAL,ec='white',zorder=6)
    tag(ax,25,y[50],12,42,tr('3∶1 混合   +29.2','3 to 1 mix   +29.2'),TEAL)
    label(ax,71,27,tr('含相互影响','With cross terms'),TEAL,'center')
    tag(ax,44,diag[88],26,-34,tr('只加各自的修正','Self terms alone'),RUST)
    label(ax,.6,-11,'−1.1',NAVY)
    label(ax,94,-78,'−77.5',NAVY,'right')
    ax.annotate('',xy=(36,y[72]),xytext=(36,diag[72]),arrowprops=dict(
        arrowstyle='<->',shrinkA=1,shrinkB=1,color=INDIGO,lw=1.1))
    label(ax,38,9.5,tr('交叉项','Cross terms'),INDIGO)
    ax.set(xlim=(-2,102),ylim=(-88,52),xticks=[0,25,50,75,100],yticks=[-80,-60,-40,-20,0,20,40],
           xlabel=tr('较短波长占初始物质预算的比例（%）','Shorter wavelength share of the initial matter budget (%)'),
           ylabel=tr('额外物质量（百万分之几）','Additional matter (ppm)'))
    ax.legend(loc='lower left')
    save(fig,'mixing',True)


def octa():
    t=load('octahedron')
    fig,a,b=split(3.)
    fig.subplots_adjust(left=.04,right=.96,wspace=.33,bottom=.18)
    a.axis('off')
    a.set_aspect('equal')
    a.set_xlim(-1.3,1.3)
    a.set_ylim(-1.28,1.25)
    p=np.array([[.96,-.32],[-.59,-.74],[0.,1.04]])
    labels=['x','y','z']
    for i in range(3):
        for s in [-1,1]:
            pt=s*p[i]
            a.plot([0.,pt[0]],[0.,pt[1]],lw=.8,color=GREY,ls=':')
            for j in range(i):
                for v in [-1,1]:
                    near=(s<0 and i==2) or (v<0 and j==1)
                    a.plot(*np.array([pt,v*p[j]]).T,color=('#8eabb5' if near else TEAL),
                           lw=1.25,ls='--' if near else '-')
            a.scatter(*pt,s=35,c=NAVY,zorder=4,ec='white',lw=.7)
            label(a,*(pt*1.18),('+' if s==1 else '−')+labels[i],NAVY,'center')
    a.scatter([0],[0],s=50,c=RUST,zorder=4,ec='white',lw=.8)
    label(a,-.13,.092,'O',RUST,'center')
    a.set_title(tr('六个端点，十二条边','Six endpoints, twelve edges'))
    b.set_title(tr('密度估计随半径收敛','Density error vs arm length'))
    for k,color,ls in ((.36,TEAL,'o-'),(-.36,INDIGO,'s--')):
        g=select(t,kappa=k)
        b.loglog(g['r'],abs(g['omega_est']-g['omega_exact']),ls,ms=4,color=color,
                 markerfacecolor='white',mew=1.2,label=r'$\kappa=%+.2f$'%k)
    g=select(t,kappa=.36)
    b.loglog(g['r'],.019*g['r']**2,':',color=GREY,lw=1.2)
    label(b,.031,6.e-5,r'$\propto r^2$',GREY)
    logaxis(b,[.01,.05,.2,.8])
    b.set(xlabel=tr('臂长','Arm length')+' r',ylabel=tr('密度参数绝对误差','Absolute density error'))
    b.legend(loc='lower right')
    save(fig,'stations',True)


def mode():
    t=load('windows')
    fig,a,b=split(3.0)
    fig.subplots_adjust(left=.079,right=.975,wspace=.38)
    a.set_title(tr('半径如何改变读数','Spatial averaging'))
    a.axhline(0,lw=.9,color=GREY)
    a.plot(t['u'],t['wire'],color=TEAL,label=tr('十二条边','Twelve wires'))
    a.plot(t['u'],t['ball'],ls='--',color=INDIGO,label=tr('均匀球窗','Uniform ball'))
    a.scatter([4.49341],[0],s=24,c=INDIGO,zorder=4)
    a.set(xticks=[0,3,6,9,12],xlim=(0,14),ylim=(-.15,1.06),xlabel=r'$2qr$',
          ylabel=tr('响应','Response'))
    a.legend(loc='upper right')
    b.set_title(tr('同一叠加态的两种涨落','Two fluctuations in one state'))
    x=np.linspace(0,1,181)
    y=np.cos(np.pi*x/2)
    b.plot(x,y,color=RUST,label=tr('横向光束','Transverse light'))
    b.plot(x,y/2,color=TEAL,ls='--',label=tr('密度，m = q','Density, m = q'))
    b.plot(x,0*x,color=NAVY,ls=':',label=tr('密度，m = 0','Density, m = 0'))
    b.set(xlim=(0,1),ylim=(-.055,1.08),xlabel=tr('叠加相位','Phase')+'  θ / π',
          ylabel=tr('应力标准差 / 平均密度','Stress SD / mean density'))
    b.set_xticks([0,.25,.5,.75,1])
    b.legend(loc='upper right',fontsize=7.5,bbox_to_anchor=(1.055,.99),handlelength=1.8,
             frameon=True,facecolor='white',edgecolor='none',framealpha=.97)
    save(fig,'two-readings')


def scatter():
    t=load('envelope')
    v=load('scattering')
    fig,a=canvas(2.92)
    fig.subplots_adjust(bottom=.207,left=.105)
    a.plot(t['mu'],t['all'],color=TEAL,label=tr('对所有允许的 k 取界','Bound for all allowed k'))
    a.plot(t['mu'],t['k2'],color=INDIGO,ls='--',label=tr('k = 2 的界','Bound at k = 2'))
    d=select(v,k=2)
    a.scatter(d['mu'],np.log10(abs(d['ratio'])),s=26,color=RUST,marker='D',
              label=tr('k = 2 的散射计算','Scattering at k = 2'))
    a.set(xlim=(1,10),ylim=(-25.3,1.65),xticks=[1.1,2,4,6,8,10],
          xlabel=tr('无量纲质量','Dimensionless mass')+'  μ = mR',
          ylabel=r'$\log_{10}|D_2/D_1|$')
    a.set_title(tr('静态过去模型中，质量越大，上界越低','Static past model, envelope of the matter response'),loc='left')
    a.legend(loc='upper right',fontsize=8.1)
    save(fig,'past')


def history():
    t=load('history')
    fig,a,b=split(3.03)
    fig.subplots_adjust(wspace=.35,left=.08,right=.97)
    for i,c,ls,n in [('1',INDIGO,'--',tr('长波','Long')),('2',TEAL,'-',tr('短波','Short'))]:
        a.plot(t['x'],t['y'+i],color=c,ls=ls,label=n)
        b.plot(t['x'],1e6*t['b'+i],color=c,ls=ls)
    b.plot(t['x'],(t['b1']+t['b2'])*1.e6,color=NAVY,lw=1.15)
    a.axhline(0,lw=.75,color=GREY)
    a.set(xlim=(0,5),ylim=(-.30,1.06),xlabel=r'$x=a/a_m$',ylabel=tr('相对场幅','Relative field amplitude'))
    a.legend(loc='upper right')
    a.set_title(tr('短波先开始振荡','The short wave oscillates first'))
    b.set_title(tr('各自引起的轴向形变','Axial strain from each wave'))
    b.set(xlim=(.045,40),xlabel=r'$x=a/a_m$',ylabel=tr('形变（百万分之几）','Strain (ppm)'))
    logaxis(b,[.05,.2,1,5,20])
    j=np.argmax(t['b2'])
    label(b,4.6,191,tr('合计','Sum'),NAVY)
    b.margins(y=.18)
    save(fig,'history')


def sign():
    t=load('hot_kernel')
    v=select(load('streaming_kernel'),cut=48)
    fig,a=canvas(2.97)
    fig.subplots_adjust(bottom=.208,left=.113)
    a.axhline(0,color=GREY,lw=.9)
    for table,col,mark,title in [(t,TEAL,'o-',tr('理想辐射','Perfect radiation')),
                                 (v,INDIGO,'s--',tr('含自由飞行成分','With free streaming'))]:
        sel=table['beta']<=1.5
        a.plot(table['beta'][sel],1.e3*table['ratio'][sel],mark[0],color=col,ms=4.3,
               mfc='white',mew=1.1,label=title)
    a.axvline(1.117675,color=GREY,lw=.85,ls=':')
    label(a,1.093,-15,'1.11765–1.11770',TEAL,'right')
    u=load("sign_curve")
    a.plot(u['beta'],1.e3*u['perfect'],lw=1.4,color=TEAL,zorder=1.9)
    a.plot(u['beta'],1.e3*u['free'],lw=1.35,ls='--',color=INDIGO,zorder=1.9)
    a.set(xlim=(0,1.52),ylim=(-42,11),xlabel=tr('无量纲波数','Dimensionless wavenumber')+'  β',
          ylabel=r'$10^3\, J/I$')
    a.legend(loc='lower left')
    a.set_title(tr('只改变一个波数，反馈就能变号','One wavelength, both signs of the response'),loc='left')
    save(fig,'sign')

def observations():
    g=load('boss_points')
    l=load('lens_points')
    v=select(load('mixed_points'),mass_eV=1e-19)[0]
    c=select(load('predictions'),mass_eV=1e-26)[0]
    fig,a,b=split(3.1)
    fig.subplots_adjust(left=.085,right=.97,wspace=.37,bottom=.18,top=.84)
    a.set_title(tr('BOSS DR12 的三个红移','Growth at three BOSS redshifts'))
    b.set_title(tr('Planck 的九个透镜频段','Nine Planck lensing bands'))
    a.errorbar(g['z'],g['growth'],g['err_growth'],fmt='o',ms=4.8,color=NAVY,capsize=3,lw=1.1)
    b.errorbar(l['ell_eff'],l['data']/l['cold'],l['sd']/l['cold'],fmt='o',ms=4.3,
               color=NAVY,capsize=2.5,lw=1.05)
    b.axhline(1,color=GREY,ls=':',lw=.85)
    for model,col,ls,mark in [(v,TEAL,'-','s'),(c,RUST,'--','^')]:
        gg=[model['B'+str(i)] for i in (3,6,9)]
        ll=[model['L'+str(i)] for i in range(1,10)]
        a.plot(g['z']+.008,gg,marker=mark,ls='none',color=col,mfc='white',ms=5,mew=1.2)
        b.plot(l['ell_eff'],np.array(ll)/l['cold'],ls=ls,color=col,lw=1.75)
    a.set(xticks=g['z'],xlim=(.345,.65),ylim=(.16,.575),ylabel=r'$f\sigma_8$',xlabel=tr('红移','Redshift')+'  z')
    b.set(xticks=[0,100,200,300,400],xlim=(0,405),ylim=(.25,1.72),
          ylabel=tr('频段值 / 冷暗物质预测','Band / cold prediction'),xlabel=tr('多极数','Multipole')+'  L')
    label(a,.50,.395,tr('混合驻波','Mixed waves'),TEAL,'center')
    label(a,.50,.26,tr('轻场对照','Light scalar'),RUST,'center')
    label(b,186,1.277,tr('混合驻波','Mixed waves'),TEAL,'center')
    label(b,110,.53,tr('轻场对照','Light scalar'),RUST)
    save(fig,'sky',True)


def linear():
    t=load('power_ratios')
    fig,a=canvas(3.06)
    fig.subplots_adjust(bottom=.209,left=.105,top=.856)
    a.axvspan(8,12,fc='#eef0f8',zorder=-10)
    a.axhline(.9,ls=':',color=GREY,lw=1.15)
    lines=[(1e-25,'#847149',':',.070,.52),
           (1e-24,INDIGO,'--',.415,.49),(1e-22,RUST,'-',2.25,.46),
           (1e-21,TEAL,'-.',7.1,.67)]
    for m,col,ls,x,y in lines:
        z=select(t,mass_eV=m)
        a.plot(z['k_h'],z['P3_ratio'],color=col,ls=ls)
        label(a,x,y,r'$10^{%d}$'%round(np.log10(m)),col)
    label(a,15.,.12,tr('平均区间','Band'),INDIGO,'right')
    a.set(xlim=(.04,16.),ylim=(-.023,1.085),xlabel=tr('共动波数','Comoving wavenumber')+'  k  [h Mpc⁻¹]',
          ylabel=tr('线性功率 / 冷暗物质','Linear power / cold'))
    a.set_title(tr('原初振幅相同，短尺度上的结构不同','Same primordial amplitude, different small-scale structure'),loc='left')
    logaxis(a,[.05,.1,.2,.5,1,2,5,10])
    save(fig,'control-power',True)


def directional():
    t=select(load('mixed_power'),mass_eV=1e-19)
    p=load('mixed_relic_power')
    x=select(p,mass_eV=1e-19,variant='full')
    fig,a,b=split(3.05)
    fig.subplots_adjust(left=.09,right=.97,wspace=.365)
    a.set_title(tr('沿波轴和横过波轴','Along and across the wave axis'))
    for k,c,ls,word in [('transverse',NAVY,':',tr('横向','Across')),('rel',TEAL,'-',tr('方向平均','Mean')),
                        ('parallel',RUST,'--',tr('轴向','Along'))]:
        a.plot(t['k_h'],t[k],ls=ls,color=c,label=word)
    a.axvspan(8.,12.,color='#eff3f8',zorder=-5)
    a.set(xlim=(0.,15.),ylim=(.64,1.027),xticks=[0,5,10,15],
          ylabel=tr('功率比','Power ratio'),xlabel=r'$k$  [$h\,\mathrm{Mpc}^{-1}$]')
    a.legend(loc='lower left')
    b.set_title(tr('独立的粒子模型核对','Collisionless particle check'))
    b.axhline(.9,color=GREY,ls=':',lw=1)
    for m,c in [(1e-19,TEAL),(1e-20,INDIGO)]:
        d=select(load('mixed_power'),mass_eV=m)
        v=select(p,mass_eV=m,variant='full')
        b.plot(d['k_h'],d['rel'],color=c,lw=1.85)
        b.plot(v['k_h'],v['rel'],ls='--',color=c,lw=1.35)
    label(b,11.5,.80,r'$10^{-19}$',TEAL,'center')
    label(b,5.15,.60,r'$10^{-20}$',INDIGO,'center')
    b.set(xlim=(0,15),ylim=(.19,1.06),xticks=[0,5,10,15],ylabel=tr('功率比','Power ratio'),
          xlabel=r'$k$  [$h\,\mathrm{Mpc}^{-1}$]')
    save(fig,'angles',True)


def peaks():
    s=load('peak_profiles')
    l=load('peak_lens')
    fig,a,b=split(3.1)
    fig.subplots_adjust(left=.092,right=.966,wspace=.39)
    a.set_title(tr('中心密度对初值很敏感','Density near the centre'))
    b.set_title(tr('投影后的切向剪切','Projected tangential shear'))
    for m,c,ls,n in [(0.,NAVY,':',tr('冷暗物质','Cold')),(1e-19,TEAL,'-',r'$10^{-19}$ eV'),
                     (1e-20,RUST,'--',r'$10^{-20}$ eV')]:
        x=select(s,mass_eV=m)
        y=select(l,mass_eV=m)
        a.plot(x['r_phys_kpc'],x['mean_final'],color=c,ls=ls,label=n)
        b.plot(y['b_kpc'],y['shear']*1e5,color=c,ls=ls)
    a.set(ylabel=tr('球内平均密度 / 背景','Enclosed density / mean'),xlabel=tr('物理半径（kpc）','Physical radius (kpc)'),
          xlim=(0,100),ylim=(0,215))
    a.legend(loc='upper right',handlelength=2)
    b.axvline(30.,color=GREY,ls=(0,(2,2)),lw=1.)
    b.set(ylabel=r'$10^5 \gamma_t$',xlabel=tr('光线距中心（kpc）','Impact parameter (kpc)'),
          xlim=(3.,500.),ylim=(0.,12))
    logaxis(b,[3,10,30,100,300])
    save(fig,'peak',True)


def scale():
    s=load('mixed_streams')
    p=select(s,variant='primary')
    r=select(load('mixed_relic'),variant='full')
    fig,a,b=split(3.02)
    fig.subplots_adjust(left=.106,right=.965,wspace=.38)
    a.set_title(tr('较轻的场，反馈占比更大','Lighter fields respond more'))
    b.set_title(tr('较重的场，小尺度保留更多','Heavier fields retain power'))
    a.plot(p['mass_eV'],1e6*p['share'],'o-',lw=1.8,c=TEAL)
    a.set(yscale='log',ylim=(18,1450),ylabel=tr('反馈占比（百万分之几）','Matter response (ppm)'))
    b.axhline(.9,ls=':',color=GREY,lw=1.)
    b.plot(p['mass_eV'],p['band'],'o-',lw=1.8,c=TEAL,label=tr('混合驻波','Mixed waves'))
    b.plot(r['mass_eV'],r['band'],'s',ms=6,mfc='none',mew=1.15,c=RUST,label=tr('粒子对照','Particle check'))
    b.set(ylim=(-.04,1.08),ylabel=tr('短尺度功率比','Small-scale power ratio'))
    b.legend(loc='upper left',fontsize=7.6,bbox_to_anchor=(0,.82))
    for ax in (a,b):
        ax.set_xscale('log')
        ax.set_xticks(p['mass_eV'],[r'$10^{%d}$'%i for i in [-22,-21,-20,-19]])
        ax.minorticks_off()
        ax.set_xlabel(tr('质量','Mass')+'  m  [eV]')
    save(fig,'tradeoff',True)


def probe():
    t=load('comparison')
    fig,ax=canvas(2.98)
    fig.subplots_adjust(left=.095,top=.758,bottom=.16)
    ax.set_title(tr('两种分布的前三组读数完全重合','Two different distributions agree on every axis'),loc='left',pad=28)
    for i,j,caption in [(1,3,'x'),(4,6,'y'),(7,11,'z'),(12,15,tr('斜向','Diagonal'))]:
        if i>1:
            ax.axvline(i-.5,color=GRID,lw=1.25)
        label(ax,(i+j)/2,1.04,caption,GREY,'center',8.6)
    ax.axvspan(11.5,15.5,color='#f1f6f6',zorder=-10)
    ax.xaxis.grid(False)
    ax.set(xlim=(.5,15.5),ylim=(.06,1.001),xticks=t['index'],
           yticks=[.2,.4,.6,.8,1],ylabel=tr('余弦读数','Cosine reading'))
    ax.plot(t['index'],t['other'],'o',mfc='none',mew=1.6,ms=9,mec=RUST,
            label=tr('带有斜向分量','With an oblique component'))
    ax.plot(t['index'],t['recovered'],'o',ms=4.6,mec=TEAL,mfc=TEAL,label=tr('沿轴分布','Axis-supported'))
    ax.legend(loc='lower left',ncol=2,handletextpad=.25,fontsize=8.1,columnspacing=1.)
    ax.annotate(tr('相差 0.10','Gap of 0.10'),xy=(13.5,.253),xytext=(13.5,.55),
                ha='center',color=NAVY,fontsize=9,arrowprops={'arrowstyle':'-|>','color':GREY,'lw':.85})
    save(fig,'diagonal',True)


def balanced():
    two=select(load('mixed_power'),mass_eV=1e-19)
    three=select(load('angular_power'),mass_eV=1e-18)
    fig,a,b=split(3.)
    fig.subplots_adjust(left=.089,right=.97,wspace=.31,top=.825)
    for ax,t,title,px,pz in [(a,two,tr('两种波长','Two wavelengths'),'transverse','parallel'),
            (b,three,tr('三种波长','Three wavelengths'),'along_x','along_z')]:
        ax.set_title(title+'   '+('10⁻¹⁹ eV' if ax==a else '10⁻¹⁸ eV'))
        ax.set(xlim=(0,12.3),xticks=[0,4,8,12],ylim=(.70,1.025),xlabel=r'$k$  [$h\,\mathrm{Mpc}^{-1}$]')
        ax.axvspan(8.,12.,fc='#eff3f8',zorder=-4)
        for key,col,ls,name in [(px,NAVY,':',tr('沿 x','Along x')),(pz,RUST,'--',tr('沿 z','Along z')),
                                  ('rel',TEAL,'-',tr('角平均','Mean'))]:
            ax.plot(t['k_h'],t[key],ls=ls,c=col,lw=1.9 if key!='rel' else 1.45,label=name)
    a.legend(loc='lower left',fontsize=8.2)
    a.set_ylabel(tr('线性功率 / 冷暗物质','Linear power / cold'))
    label(b,6.45,.798,tr('三条线接近重合','Nearly coincident curves'),GREY,'center')
    save(fig,'balanced',True)


def stability():
    t=load('noise_trials')
    pick=(t['max_error_12']>1.e-12)&(t['max_error_12']<3.e-5)
    ex=t['max_error_12'][pick]
    hidden=t['hidden'][pick]
    grid=np.geomspace(4.e-12,2.6e-5,80)
    fig,ax=canvas(2.54)
    fig.subplots_adjust(left=.103,right=.966,bottom=.21,top=.94)
    ax.set_xscale('log')
    ax.set_yscale('log')
    ax.set_xlim(4.e-12,2.6e-5)
    ax.set_ylim(1.1e-11,1.2e-3)
    ax.set_xticks([1.e-11,1.e-9,1.e-7,1.e-5])
    ax.set_yticks([1.e-10,1.e-8,1.e-6,1.e-4])
    ax.tick_params(which='minor',bottom=False,left=False)
    ax.set_xlabel(tr('每次读数允许的绝对误差','Allowed absolute error per reading')+'   ε')
    ax.set_ylabel(tr('斜向质量份额','Oblique mass fraction'))
    ax.plot(ex,hidden,'o-',c=RUST,ms=4.6,lw=1.55,
            label=tr('12 次 · 构造出的下界','12 · example (lower bound)'))
    ax.plot(grid,12.465*grid,'--',c=INDIGO,lw=1.6,label=tr('14 次 · 上界','14 · upper bound'))
    ax.plot(grid,4*grid,c=TEAL,lw=1.6,label=tr('15 次 · 上界','15 · upper bound'))
    ax.legend(loc='lower right',handlelength=2.3,fontsize=8.1)
    label(ax,7.3e-12,1.95e-5,tr('可隐藏的量随误差平方根变化','Hidden mass scales as the square root'),RUST,sz=8.1)
    save(fig,'stability',True)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--language',choices=('zh','en','both'),default='both')
    lang=parser.parse_args().language
    OUT.mkdir(exist_ok=True)
    for edition in (('zh','en') if lang=='both' else (lang,)):
        setup(edition)
        for func in (mixing,octa,mode,scatter,history,sign,observations,linear,directional,peaks,scale,probe,balanced,stability):
            func()
            print(edition,func.__name__)


if __name__=='__main__':
    main()
