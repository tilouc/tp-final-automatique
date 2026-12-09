clear; close all; clc;
t = 0:0.1:1.4;
num = 1;
den = conv([0.1 1],[0.25 1 0]);
u = ones(1,15);
y = reponse_tf(num,den,u,t);
plot(t,y,'r'); grid on; xlabel('t (s)'); ylabel('y(t)');

k = 1; tau = 0.35;
Kc = 0.8/(k*tau)
Ti = k*tau^2/0.15
Ic = 1/Ti

numBO = conv([Kc Ic],num);
denBO = conv([1 0],den);
numBF = numBO;
denBF = denBO + [zeros(1,numel(denBO)-numel(numBO)) numBO];
t2 = 0:0.001:10;
y2 = reponse_tf(10*numBF,denBF,ones(size(t2)),t2);
figure(2); plot(t2,y2); grid on; xlabel('t (s)'); ylabel('cap (deg)');
S = infos_reponse(t2,y2,10)
[MG_dB,Mphi] = marges_bo(numBO,denBO,logspace(-2,2,20000))
