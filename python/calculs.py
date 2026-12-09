import numpy as np, control as ct, json
from scipy.optimize import least_squares
t=np.arange(0,1.41,0.1)
s=np.array([0,0.0176,0.0624,0.1252,0.2004,0.2838,0.3726,0.4652,0.5602,0.6568,0.7546,0.853,0.952,1.0514,1.151])
# methode graphique : asymptote sur les 3 derniers points
a=np.polyfit(t[-4:],s[-4:],1); K_g=a[0]; T_g=-a[1]/a[0]
f=lambda p: p[0]*(t-p[1]+p[1]*np.exp(-t/p[1]))-s
fit=least_squares(f,[1,0.3]).x
K,T=1.0,0.25
H=ct.tf([K],[T,1,0]); G=ct.tf([1],[0.1,1]); GH=G*H
_,y=ct.forced_response(H,t,np.ones_like(t))
err=np.abs(s[1:]-y[1:])/s[1:]*100
res={'asympt_K':K_g,'asympt_T':T_g,'fit':fit.tolist(),'err_mean':err.mean(),'err_max':err.max(),'err':err.tolist(),'y':y.tolist()}
for name,L in [('H',H),('GH',GH)]:
    gm,pm,wg,wp=ct.margin(L)
    res[name]={'gm':gm,'gm_db':20*np.log10(gm) if np.isfinite(gm) else None,'pm':pm,'w180':wg,'wc':wp}
CL=ct.feedback(GH,1)
info=ct.step_info(CL,SettlingTimeThreshold=0.05,RiseTimeLimits=(0.1,0.9))
res['CL']={k:float(v) for k,v in info.items()}
res['CL_poles']=[str(p) for p in ct.poles(CL)]
# Kc critique
res['Kc_crit']=1/abs(ct.evalfr(GH,1j*res['GH']['w180']))
CL10=ct.feedback(10*GH,1); res['CL10']={k:float(v) for k,v in ct.step_info(CL10,SettlingTimeThreshold=0.05).items()}
# PI (table procede integrateur, structure parallele)
k=K; tau=T+0.1
Kc_pi=0.8/(k*tau); Ti=k*tau**2/0.15; Ic=1/Ti
res['PI']={'k':k,'tau':tau,'Kc':Kc_pi,'Ti':Ti,'Ic':Ic,'ZN_Kc':0.9/(k*tau),'ZN_Ti':3.3*tau}
C=ct.tf([Kc_pi,Ic],[1,0]); L=C*GH
gm,pm,wg,wp=ct.margin(L); res['PI']['gm_db']=20*np.log10(gm); res['PI']['pm']=pm
res['PI']['step']={k2:float(v) for k2,v in ct.step_info(ct.feedback(L,1),SettlingTimeThreshold=0.05).items()}
res['PI']['poles']=[str(p) for p in ct.poles(ct.feedback(L,1))]
json.dump(res,open('python/resultats.json','w'),indent=1,default=float)
print(json.dumps(res,indent=1,default=float))
