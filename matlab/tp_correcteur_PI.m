clear; close all; clc;
t = 0:0.1:1.4;
num = 1;
den = conv([0.1 1],[0.25 1 0]);
H2p = tf(num,den);
u = ones(1,15);
y = lsim(H2p,u,t);
plot(t,y,'r'); grid on; xlabel('t (s)'); ylabel('y(t)');
k = 1; tau = 0.35;
Kc = 0.8/(k*tau)
Ti = k*tau^2/0.15
Ic = 1/Ti
C = pid(Kc,Ic,0);
BF = feedback(C*H2p,1);
figure(2); step(10*BF,10); grid on;
[Gm,Pm] = margin(C*H2p)
