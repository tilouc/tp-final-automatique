import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle
def new(w=10,h=3):
    fig,ax=plt.subplots(figsize=(w,h)); ax.set_xlim(0,w); ax.set_ylim(0,h); ax.axis('off'); ax.set_aspect('equal'); return fig,ax
def box(ax,x,y,txt,lab='',w=1.3,h=0.7,fc='white'):
    ax.add_patch(Rectangle((x-w/2,y-h/2),w,h,fc=fc,ec='k',lw=1.2)); ax.text(x,y,txt,ha='center',va='center',fontsize=9)
    if lab: ax.text(x,y-h/2-0.15,lab,ha='center',va='top',fontsize=8,color='#333')
def summ(ax,x,y,signs='+-',r=0.18,lab=''):
    ax.add_patch(Circle((x,y),r,fc='white',ec='k',lw=1.2))
    ax.text(x-r-0.08,y+0.12,signs[0],fontsize=8,ha='right'); ax.text(x+0.05,y-r-0.05,signs[1],fontsize=8,va='top')
def arr(ax,pts,head=True):
    for (a,b),(c,d) in zip(pts[:-2],pts[1:-1]): ax.plot([a,c],[b,d],'k',lw=1)
    (a,b),(c,d)=pts[-2],pts[-1]
    ax.annotate('',xy=(c,d),xytext=(a,b),arrowprops=dict(arrowstyle='-|>' if head else '-',lw=1,color='k',shrinkA=0,shrinkB=0))
def save(fig,fn): fig.tight_layout(); fig.savefig('figures/'+fn,dpi=170,bbox_inches='tight'); plt.close(fig)
G='1\n───────\n0,1s + 1'; H='1\n───────\n0,25s² + s'
# schema 1 : chaine BO
fig,ax=new(9,1.6); y=0.9
box(ax,0.8,y,'Step','',0.9); box(ax,3,y,G,'G(p)'); box(ax,5.4,y,H,'H(p)'); box(ax,7.8,y,'Scope','visu_GH(p)',1.1)
arr(ax,[(1.25,y),(2.35,y)]); arr(ax,[(3.65,y),(4.75,y)]); arr(ax,[(6.05,y),(7.25,y)]); save(fig,'schema_fig2.png')
# schema 2 : comparaison GH / H (fig 8-9)
fig,ax=new(10,3.4); y1=2.5; y2=0.9
box(ax,0.8,y1,'Step','',0.9); box(ax,3,y1,G,'G(p)'); box(ax,5.3,y1,H,'H(p)'); box(ax,5.3,y2,H,'H2(p)'); box(ax,7.4,1.7,'Mux','',0.5,1.0); box(ax,9.1,1.7,'Scope','Visu_2courbes',1.0)
box(ax,7.6,y1+0.45,'Scope','',1.0,0.5); ax.text(8.2,y1+0.45,'visu_GH(p)',fontsize=8,va='center'); box(ax,7.6,y2-0.45,'Scope','visu_H(p)',1.0,0.5)
arr(ax,[(1.25,y1),(2.35,y1)]); arr(ax,[(1.8,y1),(1.8,y2),(4.65,y2)]); arr(ax,[(3.65,y1),(4.65,y1)])
arr(ax,[(5.95,y1),(6.4,y1),(6.4,y1+0.45),(7.1,y1+0.45)]); arr(ax,[(6.4,y1),(6.4,1.95),(7.15,1.95)])
arr(ax,[(5.95,y2),(6.4,y2),(6.4,1.45),(7.15,1.45)]); arr(ax,[(6.4,y2),(6.4,y2-0.45),(7.1,y2-0.45)]); arr(ax,[(7.65,1.7),(8.6,1.7)])
ax.text(1.3,y1+0.55,'▼ entrée (open-loop input)',fontsize=7,color='b'); ax.text(5.95,y1-0.45,'▲ sortie',fontsize=7,color='b'); ax.text(5.95,y2+0.35,'▼ sortie',fontsize=7,color='b')
save(fig,'schema_fig9.png')
def loop(fn,gain=None,pert=False,pid=False,wave=False):
    fig,ax=new(11,3.6 if (pert or wave) else 2.4); y=0.9
    box(ax,0.7,y,'Step\n(consigne)','',1.1); summ(ax,1.9,y); x=1.9
    if gain or pid:
        box(ax,3.1,y,gain if gain else 'PI(s)\nKc + Ic/s','Gain Kc' if gain else 'PID Controller',1.1); arr(ax,[(2.08,y),(2.55,y)]); xg=3.65; xG=4.9
    else: xg=2.08; xG=3.4
    box(ax,xG,y,G,'G(p)'); arr(ax,[(xg,y),(xG-0.65,y)])
    if pert:
        xs=xG+1.3; summ(ax,xs,y,'++'); arr(ax,[(xG+0.65,y),(xs-0.18,y)])
        box(ax,xs,2.6,'Step1\n(perturbation)','',1.3)
        if wave:
            box(ax,xs-1.6,2.6,'Signal\nGenerator','',1.1); summ(ax,xs,1.8,'++'); arr(ax,[(xs,2.25),(xs,1.98)]); arr(ax,[(xs-1.05,2.6),(xs-1.05,1.8),(xs-0.18,1.8)]); arr(ax,[(xs,1.62),(xs,y+0.18)])
        else: arr(ax,[(xs,2.25),(xs,y+0.18)])
        xH=xs+1.4; arr(ax,[(xs+0.18,y),(xH-0.65,y)])
    else: xH=xG+2.2; arr(ax,[(xG+0.65,y),(xH-0.65,y)])
    box(ax,xH,y,H,'H(p)'); xo=xH+2.0; box(ax,xo,y,'Scope','visu_GH(p)',1.0); arr(ax,[(xH+0.65,y),(xo-0.5,y)])
    arr(ax,[(1.25,y),(1.72,y)]); arr(ax,[(xH+1.0,y),(xH+1.0,0.1),(1.9,0.1),(1.9,y-0.18)])
    if pert and not wave and not gain: box(ax,3.3,2.6,'Scope','visu_erreur',1.0,0.5); arr(ax,[(2.3,y),(2.3,2.6),(2.8,2.6)])
    save(fig,fn)
loop('schema_fig11.png'); loop('schema_fig13.png',pert=True); loop('schema_fig14.png',gain='Kc = 10',pert=True); loop('schema_fig16.png',pid=True,pert=True,wave=True)
