clear; close all; clc;
t = 0:0.1:1.4;
s = [0 0.0176 0.0624 0.1252 0.2004 0.2838 0.3726 0.4652 0.5602 ...
     0.6568 0.7546 0.853 0.952 1.0514 1.151];
figure(1); plot(t,s); grid on;
title('Reponse indicielle en boucle ouverte'); xlabel('t (s)'); ylabel('s(t)');

K = 1;
T = 0.25;
num = K;
den = [T 1 0];
H2p = tf(num,den)
u = ones(1,15);
y = lsim(H2p,u,t);
figure(2); plot(t,s,'b',t,y,'r'); grid on;
legend('s(t) reelle','y(t) modele'); xlabel('t (s)');

erreur = abs(s-y')./s*100
figure(3); plot(t,erreur); grid on;
xlabel('t (s)'); ylabel('erreur relative (%)');
fprintf('Erreur relative moyenne = %.3f %%\n', mean(erreur(2:end)));
