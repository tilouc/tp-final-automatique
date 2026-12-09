clear; close all; clc;
K = 1; T = 0.25;
numH = K;  denH = [T 1 0];
numG = 1;  denG = [0.1 1];
numGH = conv(numG,numH);  denGH = conv(denG,denH);

w = logspace(-2,2,20000);
[MG1,Mphi1,w180_1,wc1,g1,ph1] = marges_bo(numH,denH,w);
[MG2,Mphi2,w180_2,wc2,g2,ph2] = marges_bo(numGH,denGH,w);
figure(1); plot(ph1,g1,ph2,g2); grid on;
hold on; plot(-180,0,'k+','MarkerSize',12); hold off;
xlim([-270 -60]); ylim([-60 40]);
xlabel('phase (deg)'); ylabel('gain (dB)'); legend('H(p)','G(p)H(p)');
fprintf('H(p)     : MG = %g dB, Mphi = %.1f deg (wc = %.3f rad/s)\n', MG1, Mphi1, wc1);
fprintf('G(p)H(p) : MG = %.1f dB (w180 = %.3f rad/s), Mphi = %.1f deg (wc = %.3f rad/s)\n', MG2, w180_2, Mphi2, wc2);

numBF = numGH;
denBF = denGH + [zeros(1,numel(denGH)-numel(numGH)) numGH];
t = 0:0.001:5;
y = reponse_tf(numBF,denBF,ones(size(t)),t);
figure(2); plot(t,y); grid on; xlabel('t (s)'); ylabel('s(t)');
yfin = polyval(numBF,0)/polyval(denBF,0);
S = infos_reponse(t,y,yfin)
poles_BF = roots(denBF)

eps_asserv     = 10*polyval(denGH,0)/polyval(denBF,0)
eps_regulation = -polyval(conv(numH,denG),0)/polyval(denBF,0)
Kc_crit = 10^(MG2/20)

Kc = linspace(0,20,400);
P = zeros(numel(denGH)-1,numel(Kc));
for k = 1:numel(Kc)
    P(:,k) = roots(denGH + Kc(k)*[zeros(1,numel(denGH)-1) 1]);
end
figure(3); plot(real(P.'),imag(P.'),'.'); grid on;
xlabel('Re'); ylabel('Im'); title('poles en boucle fermee quand Kc varie de 0 a 20');
