% Q3/Q4 et Q5 sans Simulink Control Design (pas de linio/linearize) :
%  - lieu de Black calcule a partir des fonctions de transfert lues dans le modele tp_fig9
%  - reponse indicielle en boucle fermee simulee avec le modele tp_fig11 (Scope visu_GH(p))
% Usage : generer_black_et_reponse   (apres construire_modeles_simulink)
function generer_black_et_reponse()
ici = fileparts(mfilename('fullpath')); cd(ici);
dossier = fullfile(ici,'..','captures'); if ~exist(dossier,'dir'), mkdir(dossier); end

% ---------- Q3 / Q4 : lieu de Black de H(p) et G(p)H(p)
load_system('tp_fig9');
nG = str2num(get_param('tp_fig9/G(p)','Numerator')); dG = str2num(get_param('tp_fig9/G(p)','Denominator')); %#ok<ST2NM>
nH = str2num(get_param('tp_fig9/H(p)','Numerator')); dH = str2num(get_param('tp_fig9/H(p)','Denominator')); %#ok<ST2NM>
w = logspace(-1, 2.5, 6000); s = 1j*w;
H  = polyval(nH,s)./polyval(dH,s);
GH = polyval(nG,s)./polyval(dG,s).*H;
[MG1,Mp1,w1,wc1,G1,ph1] = marges(w,H);
[MG2,Mp2,w2,wc2,G2,ph2] = marges(w,GH);
f = figure('Color','w','Position',[100 100 820 560],'Visible','off'); ax = axes(f); hold(ax,'on'); grid(ax,'on'); box(ax,'on');
plot(ax, unwrap(angle(GH))*180/pi, 20*log10(abs(GH)), 'b', 'LineWidth', 1.4);
plot(ax, unwrap(angle(H))*180/pi,  20*log10(abs(H)),  'r', 'LineWidth', 1.4);
plot(ax, -180, 0, 'k+', 'MarkerSize', 14, 'LineWidth', 2);
plot(ax, -180, G2, 'bo', 'MarkerFaceColor', 'b');
plot(ax, ph2, 0, 'bs', 'MarkerFaceColor', 'b'); plot(ax, ph1, 0, 'rs', 'MarkerFaceColor', 'r');
xline(ax,-180,':k'); yline(ax,0,':k');
xlim(ax,[-270 -90]); ylim(ax,[-60 30]);
xlabel(ax,'Phase (deg)'); ylabel(ax,'Gain (dB)'); title(ax,'Lieu de Black en boucle ouverte (modele tp\_fig9)');
legend(ax,{'G(p)H(p)','H(p)','point critique'},'Location','southwest');
text(ax,-265,22,sprintf(['H(p)   : gain a -180 deg : aucun (-inf dB) | phase a 0 dB : %.1f deg\n' ...
    'G(p)H(p) : gain a -180 deg : %.1f dB (w = %.2f rad/s) | phase a 0 dB : %.1f deg'], ph1, G2, w2, ph2), ...
    'FontSize',9,'BackgroundColor','w','EdgeColor',[.6 .6 .6]);
exporter(f, fullfile(dossier,'cap_q3_black.png'));
fprintf('Q3  H  : phase a 0 dB = %.2f deg (wc = %.3f rad/s), pas de passage a -180 deg\n', ph1, wc1);
fprintf('Q3  GH : gain a -180 deg = %.2f dB (w = %.3f rad/s), phase a 0 dB = %.2f deg (wc = %.3f rad/s)\n', G2, w2, ph2, wc2);
fprintf('Q4  H  : MG = %g dB, Mphi = %.1f deg | GH : MG = %.1f dB, Mphi = %.1f deg\n', MG1, Mp1, MG2, Mp2);

% ---------- Q5 : reponse indicielle en boucle fermee (simulation Simulink)
load_system('tp_fig11');
set_param('tp_fig11','StopTime','5');
blk = 'tp_fig11/visu_GH(p)';
try
    set_param(blk,'DataLogging','on','DataLoggingVariableName','log_bf','DataLoggingSaveFormat','StructureWithTime');
catch
    set_param(blk,'DataLogging','on','DataLoggingVariableName','log_bf','DataLoggingSaveFormat','Structure With Time');
end
out = sim('tp_fig11','ReturnWorkspaceOutputs','on','MaxStep','0.001');
d = out.get('log_bf'); t = d.time; y = double(d.signals(1).values(:));
close_system('tp_fig11',0);
yf = y(end);
t10 = t(find(y >= 0.1*yf,1)); t90 = t(find(y >= 0.9*yf,1)); tm = t90 - t10;
k = find(abs(y - yf) > 0.05*abs(yf), 1, 'last'); tr5 = t(k+1);
[ymax,ip] = max(y); D = 100*(ymax - yf)/yf;
f = figure('Color','w','Position',[100 100 820 500],'Visible','off'); ax = axes(f); hold(ax,'on'); grid(ax,'on'); box(ax,'on');
patch(ax,[0 5 5 0],[0.95 0.95 1.05 1.05]*yf,[0.85 1 0.85],'EdgeColor','none','FaceAlpha',0.6);
plot(ax,t,y,'b','LineWidth',1.4);
plot(ax,[t10 t90],[0.1 0.9]*yf,'ro','MarkerFaceColor','r');
xline(ax,tr5,'--',sprintf('t_{5%%} = %.2f s',tr5),'Color',[0 .5 0]);
yline(ax,yf,':k');
xlabel(ax,'Time (s)'); ylabel(ax,'visu\_GH(p)'); title(ax,'Reponse indicielle en boucle fermee (modele tp\_fig11)');
text(ax,2.8,0.35,sprintf('Rise time (10-90 %%) = %.2f s\nSettling time (5 %%) = %.2f s\nSteady state = %.3f\nDepassement = %.2f %% (t = %.2f s)', ...
    tm, tr5, yf, D, t(ip)),'FontSize',10,'BackgroundColor','w','EdgeColor',[.6 .6 .6]);
exporter(f, fullfile(dossier,'cap_q5_step.png'));
fprintf('Q5  rise time = %.3f s, settling time 5%% = %.3f s, steady state = %.4f, depassement = %.2f %%\n', tm, tr5, yf, D);
end

function [MGdb, Mphi, w180, wc, G180, phc] = marges(w, L)
g = 20*log10(abs(L)); ph = unwrap(angle(L))*180/pi;
k = find(g(1:end-1) >= 0 & g(2:end) < 0, 1);
wc = interp1(g(k:k+1), w(k:k+1), 0); phc = interp1(w, ph, wc); Mphi = 180 + phc;
k = find(ph(1:end-1) > -180 & ph(2:end) <= -180, 1);
if isempty(k)
    MGdb = Inf; w180 = NaN; G180 = -Inf;
else
    w180 = interp1(ph(k:k+1), w(k:k+1), -180); G180 = interp1(w, g, w180); MGdb = -G180;
end
end

function exporter(f, fichier)
try, exportgraphics(f, fichier, 'Resolution', 150); catch, print(f,'-dpng','-r150',fichier); end
close(f);
end
