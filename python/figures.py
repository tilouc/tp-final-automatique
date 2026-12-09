import numpy as np, control as ct, json, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle
plt.rcParams.update({'font.size':10,'axes.grid':True,'grid.alpha':.4,'figure.dpi':150})
F='figures/'
t=np.arange(0,1.41,0.1)
s=np.array([0,0.0176,0.0624,0.1252,0.2004,0.2838,0.3726,0.4652,0.5602,0.6568,0.7546,0.853,0.952,1.0514,1.151])
K,T=1.0,0.25
H=ct.tf([K],[T,1,0]); G=ct.tf([1],[0.1,1]); GH=G*H
out={}
# Fig 1: reponse brute
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(t,s,'b-o',ms=3,label='s(t) mesurée')
ax.set(xlabel='t (s)',ylabel='s(t)',title='Réponse indicielle en boucle ouverte (plot(t,s))'); ax.legend(); fig.tight_layout(); fig.savefig(F+'q0_reponse.png'); plt.close()
# Fig 2: asymptote
a=np.polyfit(t[-4:],s[-4:],1); ta=np.linspace(0,1.4,50)
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(t,s,'b-o',ms=3,label='s(t) mesurée')
ax.plot(ta,a[0]*ta+a[1],'k--',label=f'asymptote : y = {a[0]:.3f}(t - {-a[1]/a[0]:.3f})')
ax.axhline(0,color='gray',lw=.8); ax.annotate('T ≈ 0,25 s',xy=(0.25,0),xytext=(0.4,-0.15),arrowprops=dict(arrowstyle='->'))
ax.set(xlabel='t (s)',ylabel='s(t)',title='Identification : asymptote oblique',ylim=(-0.25,1.25)); ax.legend(loc='upper left'); fig.tight_layout(); fig.savefig(F+'q1_asymptote.png'); plt.close()
# Fig 3: comparaison
_,y=ct.forced_response(H,t,np.ones_like(t))
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(t,s,'b',label='s(t) réelle'); ax.plot(t,y,'r--',label='y(t) modèle H(p) = 1/(0,25p² + p)')
ax.set(xlabel='t (s)',ylabel='amplitude',title="plot(t,s,'b',t,y,'r')"); ax.legend(); fig.tight_layout(); fig.savefig(F+'q1_comparaison.png'); plt.close()
with np.errstate(divide='ignore',invalid='ignore'): e=np.abs(s-y)/s*100
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(t,e,'m-o',ms=3); ax.axhline(5,color='r',ls=':',label='seuil 5 %')
ax.set(xlabel='t (s)',ylabel='erreur relative (%)',title='plot(t, erreur)',ylim=(0,6)); ax.legend(); fig.tight_layout(); fig.savefig(F+'q2_erreur.png'); plt.close()
# Q2bis : scope G*H vs H sur 1.4 s
tt=np.linspace(0,1.4,500)
_,y1=ct.step_response(GH,tt); _,y2=ct.step_response(H,tt)
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(tt,y1,'b',label='G(p)H(p) (avec actionneur)'); ax.plot(tt,y2,'r--',label='H(p) seul')
ax.set(xlabel='t (s)',ylabel='sortie',title='Scope Visu_2courbes (simulation 1,4 s)'); ax.legend(); fig.tight_layout(); fig.savefig(F+'q2_scope_GH_H.png'); plt.close()
# Nichols / Black
w=np.logspace(-1,2.5,2000)
fig,ax=plt.subplots(figsize=(7,5))
for L,c,lab in [(H,'r','H(p)'),(GH,'b','G(p)H(p)')]:
    m,p,_=ct.frequency_response(L,w); ax.plot(np.unwrap(p)*180/np.pi,20*np.log10(m),c,label=lab)
ax.plot(-180,0,'k+',ms=14,mew=2); ax.axvline(-180,color='k',lw=.6,ls=':'); ax.axhline(0,color='k',lw=.6,ls=':')
gm=20*np.log10(abs(ct.evalfr(GH,1j*np.sqrt(40))))
ax.plot(-180,gm,'bo'); ax.annotate(f'GH : {gm:.1f} dB à -180°',(-180,gm),xytext=(-235,-35),arrowprops=dict(arrowstyle='->'))
for L,c in [(H,'r'),(GH,'b')]:
    _,pm,_,wc=ct.margin(L); ph=pm-180; ax.plot(ph,0,c+'s'); 
ax.annotate('phase à 0 dB : H -103,7° ; GH -109,1°',(-106,0),xytext=(-150,20),arrowprops=dict(arrowstyle='->'))
ax.set(xlim=(-270,-90),ylim=(-60,30),xlabel='phase (°)',ylabel='gain (dB)',title='Lieu de Black (Nichols) en boucle ouverte'); ax.legend(); fig.tight_layout(); fig.savefig(F+'q3_black.png'); plt.close()
# Q5 step closed loop
CL=ct.feedback(GH,1); tt=np.linspace(0,5,2000); _,yc=ct.step_response(CL,tt)
info=ct.step_info(CL,SettlingTimeThreshold=0.05)
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(tt,yc,'b'); ax.axhline(1,color='k',ls=':')
ax.axhspan(0.95,1.05,color='g',alpha=.1,label='bande ±5 %')
i1=np.argmax(yc>=0.1); i9=np.argmax(yc>=0.9); ax.plot(tt[[i1,i9]],yc[[i1,i9]],'ro')
ax.axvline(info['SettlingTime'],color='g',ls='--',label=f"tr5% = {info['SettlingTime']:.2f} s")
ax.set(xlabel='t (s)',ylabel='y(t)',title=f"Boucle fermée, réponse indicielle (tm = {info['RiseTime']:.2f} s)"); ax.legend(loc='lower right'); fig.tight_layout(); fig.savefig(F+'q5_step_bf.png'); plt.close()
# simulation temporelle generique
def simu(C,tf_=150,r=10,d_amp=1,td=100,wave=0,dt=0.01):
    tv=np.arange(0,tf_+dt,dt); R=r*np.ones_like(tv); D=d_amp*(tv>=td)+wave*np.sin(2*np.pi*0.2*tv)
    L=C*GH; Try=ct.feedback(L,1); Tdy=ct.feedback(H,C*G)
    _,y1=ct.forced_response(Try,tv,R); _,y2=ct.forced_response(Tdy,tv,D)
    y=y1+y2; return tv,y,R-y,D
def plot_simu(tv,y,e,title,fn,zoom=None):
    fig,ax=plt.subplots(2,1,figsize=(7,5.2),sharex=True)
    ax[0].plot(tv,y,'b'); ax[0].set(ylabel='cap y(t) (°)',title=title)
    ax[1].plot(tv,e,'r'); ax[1].set(ylabel='erreur ε(t) (°)',xlabel='t (s)'); ax[1].axhline(0,color='k',lw=.6)
    fig.tight_layout(); fig.savefig(F+fn); plt.close()
C1=ct.tf([1],[1])
tv,y,e,_=simu(C1); plot_simu(tv,y,e,'Q6 : consigne 10°, perturbation +1° à t = 100 s (Kc = 1)','q6_scope.png')
out['q6']={'e_99':e[tv<=99.99][-1],'e_150':e[-1],'y_150':y[-1]}
tv,y,e,_=simu(ct.tf([10],[1])); plot_simu(tv,y,e,'Q8 : correcteur proportionnel Kc = 10','q8_kc10.png')
out['q8']={'e_99':e[tv<=99.99][-1],'e_150':e[-1]}
# zoom Kc10 vs Kc1 en debut
fig,ax=plt.subplots(figsize=(6.5,4))
for kc,c in [(1,'b'),(5,'g'),(10,'r')]:
    tv2,y2,_,_=simu(ct.tf([kc],[1]),tf_=8,d_amp=0); ax.plot(tv2,y2,c,label=f'Kc = {kc}')
ax.axhline(10,color='k',ls=':'); ax.set(xlabel='t (s)',ylabel='cap (°)',title='Influence de Kc sur la réponse à une consigne de 10°'); ax.legend(); fig.tight_layout(); fig.savefig(F+'q8_influence_kc.png'); plt.close()
fig,ax=plt.subplots(figsize=(6.5,4))
for kc,c in [(13,'g'),(14,'r'),(15,'m')]:
    tv2,y2,_,_=simu(ct.tf([kc],[1]),tf_=20,d_amp=0); ax.plot(tv2,y2,c,label=f'Kc = {kc}')
ax.set(xlabel='t (s)',ylabel='cap (°)',title='Recherche de Kc critique (oscillations entretenues à Kc = 14)',ylim=(-15,35)); ax.legend(); fig.tight_layout(); fig.savefig(F+'q8_kc_critique.png'); plt.close()
# Q9 BO step for PI tuning
tt=np.linspace(0,3,1000); _,yo=ct.step_response(GH,tt)
fig,ax=plt.subplots(figsize=(6.5,4)); ax.plot(tt,yo,'r',label='réponse indicielle de G(p)H(p)')
ax.plot(tt,tt-0.35,'k--',label='asymptote : pente k = 1, coupe l\'axe en τ = 0,35 s'); ax.axhline(0,color='gray',lw=.8)
ax.set(xlabel='t (s)',ylabel='y(t)',ylim=(-0.3,2.8),title='Réponse en boucle ouverte G(p)H(p)'); ax.legend(loc='upper left'); fig.tight_layout(); fig.savefig(F+'q9_bo_step.png'); plt.close()
# PI
tau=0.35; Kc=0.8/tau; Ic=0.15/tau**2
CPI=ct.tf([Kc,Ic],[1,0])
tv,y,e,_=simu(CPI); plot_simu(tv,y,e,f'Q10 : correcteur PI (Kc = {Kc:.2f} ; Ic = {Ic:.2f})','q10_pi.png')
out['q10']={'e_99':e[tv<=99.99][-1],'e_150':e[-1],'max_dev_after100':float(np.max(np.abs(e[tv>=100])))}
fig,ax=plt.subplots(figsize=(6.5,4))
for C,c,lab in [(C1,'b','Kc = 1 (sans correction)'),(ct.tf([10],[1]),'g','P : Kc = 10'),(CPI,'r','PI')]:
    tv2,y2,_,_=simu(C,tf_=10,d_amp=0); ax.plot(tv2,y2,c,label=lab)
ax.axhline(10,color='k',ls=':'); ax.set(xlabel='t (s)',ylabel='cap (°)',title='Comparaison des réponses à une consigne de 10°'); ax.legend(); fig.tight_layout(); fig.savefig(F+'q10_comparaison.png'); plt.close()
fig,ax=plt.subplots(figsize=(6.5,4))
for C,c,lab in [(C1,'b','Kc = 1'),(ct.tf([10],[1]),'g','P : Kc = 10'),(CPI,'r','PI')]:
    tv2,y2,e2,_=simu(C); m=(tv2>=95)&(tv2<=130); ax.plot(tv2[m],e2[m],c,label=lab)
ax.set(xlabel='t (s)',ylabel='erreur (°)',title='Rejet de la perturbation de +1° à t = 100 s'); ax.legend(); fig.tight_layout(); fig.savefig(F+'q10_rejet.png'); plt.close()
# Q11 / Q12 vagues
for C,name,fn in [(C1,'Q11 : sans PID (Kc = 1, Ic = 0), dérive 5° + vagues 0,2 Hz','q11_vagues.png'),(CPI,'Q12 : avec PI, dérive 5° + vagues 0,2 Hz','q12_vagues.png')]:
    tv,y,e,_=simu(C,d_amp=5,wave=1); plot_simu(tv,y,e,name,fn)
    m=tv>=130; out[fn]={'e_mean_end':float(e[m].mean()),'e_amp_end':float((e[m].max()-e[m].min())/2),'e_mean_before':float(e[(tv>60)&(tv<99)].mean()),'e_amp_before':float((e[(tv>60)&(tv<99)].max()-e[(tv>60)&(tv<99)].min())/2)}
wv=2*np.pi*0.2
out['amp_theo_P1']=abs(ct.evalfr(ct.feedback(H,G),1j*wv)); out['amp_theo_PI']=abs(ct.evalfr(ct.feedback(H,CPI*G),1j*wv))
json.dump(out,open('python/resultats_simu.json','w'),indent=1,default=float); print(json.dumps(out,indent=1,default=float))
