% TP Automatique continue - Parties 2 et 3 : verifications par calcul (Q3 a Q8)
clear; close all; clc;
K = 1; T = 0.25;
H  = tf(K,[T 1 0]);
G  = tf(1,[0.1 1]);
GH = G*H;
% Q3 / Q4 : lieu de Black et marges
figure(1); nichols(H,GH); ngrid; legend('H(p)','G(p)H(p)');
[Gm1,Pm1,Wg1,Wp1] = margin(H)
[Gm2,Pm2,Wg2,Wp2] = margin(GH)
MG_GH_dB = 20*log10(Gm2)
% Q5 : boucle fermee a retour unitaire
BF = feedback(GH,1);
figure(2); step(BF); grid on;
S = stepinfo(BF,'SettlingTimeThreshold',0.05,'RiseTimeLimits',[0.1 0.9])
% Q7 : erreurs finales theoriques (theoreme de la valeur finale)
p = tf('s');
E_cons = minreal(1/(1+GH));          % epsilon / consigne
E_pert = minreal(-H/(1+GH));         % epsilon / perturbation (entre G et H)
eps_asserv    = dcgain(minreal(p*E_cons*10/p))
eps_regulation = dcgain(minreal(p*E_pert*1/p))
% Q8 : Kc critique
Kc_crit = Gm2                        % = 14
rlocus(GH);
