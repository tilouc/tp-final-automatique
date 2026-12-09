% TP Automatique continue - Partie 1 : identification du systeme (Q1, Q2)
clear; close all; clc;
t = 0:0.1:1.4;                       % t varie de 0 a 1.4 s avec un pas de 0.1
s = [0 0.0176 0.0624 0.1252 0.2004 0.2838 0.3726 0.4652 0.5602 ...
     0.6568 0.7546 0.853 0.952 1.0514 1.151];   % reponse indicielle mesuree
figure(1); plot(t,s); grid on;
title('Reponse indicielle en boucle ouverte'); xlabel('t (s)'); ylabel('s(t)');
% [x y] = ginput(2)   % a utiliser pour relever 2 points de l'asymptote

% --- Identification : H(p) = K / (p(1+Tp)), n = 1
% asymptote oblique : pente K, intersection avec l'axe des temps en t = T
K = 1;
T = 0.25;
num = K;
den = [T 1 0];                       % T p^2 + p
H2p = tf(num,den)
u = ones(1,15);                      % echelon unitaire
y = lsim(H2p,u,t);                   % lsim avec un "l"
figure(2); plot(t,s,'b',t,y,'r'); grid on;
legend('s(t) reelle','y(t) modele'); xlabel('t (s)');

% --- Validation : erreur relative en %
erreur = abs(s-y')./s*100           % le premier point (s=0) donne NaN
figure(3); plot(t,erreur); grid on;
xlabel('t (s)'); ylabel('erreur relative (%)');
fprintf('Erreur relative moyenne = %.3f %%\n', mean(erreur(2:end)));
