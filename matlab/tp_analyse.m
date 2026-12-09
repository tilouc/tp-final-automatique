clear; close all; clc;
K = 1; T = 0.25;
H  = tf(K,[T 1 0]);
G  = tf(1,[0.1 1]);
GH = G*H;
figure(1); nichols(H,GH); ngrid; legend('H(p)','G(p)H(p)');
[Gm1,Pm1,Wg1,Wp1] = margin(H)
[Gm2,Pm2,Wg2,Wp2] = margin(GH)
MG_GH_dB = 20*log10(Gm2)
BF = feedback(GH,1);
figure(2); step(BF); grid on;
S = stepinfo(BF,'SettlingTimeThreshold',0.05,'RiseTimeLimits',[0.1 0.9])
p = tf('s');
E_cons = minreal(1/(1+GH));
E_pert = minreal(-H/(1+GH));
eps_asserv    = dcgain(minreal(p*E_cons*10/p))
eps_regulation = dcgain(minreal(p*E_pert*1/p))
Kc_crit = Gm2
rlocus(GH);
