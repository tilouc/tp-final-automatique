% Construit automatiquement les schemas Simulink du TP.
% Usage : construire_modeles_simulink  (cree tp_fig7, tp_fig9, tp_fig11, tp_fig13, tp_fig14, tp_q10, tp_fig16)
function construire_modeles_simulink()
% Verification que Simulink est disponible avant de construire quoi que ce soit
if exist('new_system') == 0 || ~license('test','Simulink')
    error('TP:simulink', ['Simulink n''est pas installe ou pas couvert par la licence de ce MATLAB. ' ...
           'Tapez "ver" pour voir les produits installes, puis ajoutez Simulink ' ...
           '(HOME > Add-Ons > Get Add-Ons) et, pour les questions 3 a 5, Simulink Control Design.']);
end
load_system('simulink');   % charge la bibliotheque Simulink
Gnum='1'; Gden='[0.1 1]'; Hnum='1'; Hden='[0.25 1 0]';

% ---- Figure 7 : chaine directe G -> H
m = nouveau('tp_fig7','1.4');
add_block('simulink/Sources/Step',[m '/Step'],'Time','0','Before','0','After','1','Position',[30 40 60 70]);
tfb(m,'G(p)',Gnum,Gden,[120 35 200 75]); tfb(m,'H(p)',Hnum,Hden,[260 35 340 75]);
add_block('simulink/Sinks/Scope',[m '/visu_GH(p)'],'Position',[400 40 430 70]);
lien(m,'Step','G(p)'); lien(m,'G(p)','H(p)'); lien(m,'H(p)','visu_GH(p)'); save_system(m);

% ---- Figure 9 : comparaison GH et H (Mux)
m = nouveau('tp_fig9','1.4');
add_block('simulink/Sources/Step',[m '/Step'],'Time','0','Before','0','After','1','Position',[30 40 60 70]);
tfb(m,'G(p)',Gnum,Gden,[120 35 200 75]); tfb(m,'H(p)',Hnum,Hden,[260 35 340 75]);
tfb(m,'H2(p)',Hnum,Hden,[260 135 340 175]);
add_block('simulink/Signal Routing/Mux',[m '/Mux'],'Inputs','2','Position',[420 70 425 140]);
add_block('simulink/Sinks/Scope',[m '/visu_GH(p)'],'Position',[420 10 450 40]);
add_block('simulink/Sinks/Scope',[m '/visu_H(p)'],'Position',[420 170 450 200]);
add_block('simulink/Sinks/Scope',[m '/Visu_2courbes'],'Position',[480 90 510 120]);
lien(m,'Step','G(p)'); lien(m,'Step','H2(p)'); lien(m,'G(p)','H(p)');
lien(m,'H(p)','visu_GH(p)'); add_line(m,'H(p)/1','Mux/1','autorouting','on');
lien(m,'H2(p)','visu_H(p)'); add_line(m,'H2(p)/1','Mux/2','autorouting','on');
lien(m,'Mux','Visu_2courbes'); save_system(m);

% ---- Figure 11 : boucle fermee
m = nouveau('tp_fig11','1.4'); boucle(m,'none',0); save_system(m);
% ---- Figure 13 : consigne 10, perturbation +1 a t=100 s
m = nouveau('tp_fig13','150'); boucle(m,'none',1); save_system(m);
% ---- Figure 14 : correcteur proportionnel Kc = 10
m = nouveau('tp_fig14','150'); boucle(m,'gain',1); save_system(m);
% ---- Question 10 : schema de la figure 13 avec le correcteur PI
m = nouveau('tp_q10','150'); boucle(m,'pid',1); save_system(m);
% ---- Figure 16 : PI + vagues (0.2 Hz) + derive de 5 deg
m = nouveau('tp_fig16','150'); boucle(m,'pid',2); save_system(m);
end

function m = nouveau(nom,stop)
try, close_system(nom,0); catch, end   % ferme le modele s'il etait deja ouvert
new_system(nom); open_system(nom); set_param(nom,'StopTime',stop); m = nom;
end
function tfb(m,nom,n,d,pos)
add_block('simulink/Continuous/Transfer Fcn',[m '/' nom],'Numerator',n,'Denominator',d,'Position',pos);
end
function lien(m,a,b)
add_line(m,[a '/1'],[b '/1'],'autorouting','on');
end
function boucle(m,corr,pert)
amp = '1'; if pert>0, amp='10'; end
add_block('simulink/Sources/Step',[m '/Step'],'Time','0','Before','0','After',amp,'Position',[20 100 50 130]);
add_block('simulink/Math Operations/Sum',[m '/Comparateur'],'Inputs','|+-','Position',[90 105 110 125]);
tfb(m,'G(p)','1','[0.1 1]',[260 95 330 135]); tfb(m,'H(p)','1','[0.25 1 0]',[460 95 530 135]);
add_block('simulink/Sinks/Scope',[m '/visu_GH(p)'],'Position',[600 100 630 130]);
add_line(m,'Step/1','Comparateur/1','autorouting','on');
src = 'Comparateur';
switch corr
  case 'gain'
    add_block('simulink/Math Operations/Gain',[m '/Kc'],'Gain','10','Position',[160 100 200 130]); lien(m,src,'Kc'); src='Kc';
  case 'pid'
    add_block('simulink/Continuous/PID Controller',[m '/PID Controller'],'P','2.2857','I','1.2245','D','0','Position',[150 95 220 135]);
    lien(m,src,'PID Controller'); src='PID Controller';
end
lien(m,src,'G(p)');
if pert>0
  add_block('simulink/Math Operations/Sum',[m '/Somme_pert'],'Inputs','|++','Position',[390 105 410 125]);
  lien(m,'G(p)','Somme_pert'); lien(m,'Somme_pert','H(p)');
  if pert==1
    add_block('simulink/Sources/Step',[m '/Step1'],'Time','100','Before','0','After','1','Position',[385 20 415 50]);
    add_line(m,'Step1/1','Somme_pert/2','autorouting','on');
    add_block('simulink/Sinks/Scope',[m '/visu_erreur'],'Position',[160 20 190 50]);
    add_line(m,'Comparateur/1','visu_erreur/1','autorouting','on');
  else
    add_block('simulink/Sources/Step',[m '/Step1'],'Time','100','Before','0','After','5','Position',[420 -60 450 -30]);
    add_block('simulink/Sources/Signal Generator',[m '/Signal Generator'],'WaveForm','sine','Amplitude','1','Frequency','0.2','Units','Hertz','Position',[300 -20 340 10]);
    add_block('simulink/Math Operations/Sum',[m '/Somme_vagues'],'Inputs','++','Position',[390 30 410 50]);
    add_line(m,'Signal Generator/1','Somme_vagues/1','autorouting','on'); add_line(m,'Step1/1','Somme_vagues/2','autorouting','on');
    add_line(m,'Somme_vagues/1','Somme_pert/2','autorouting','on');
  end
else
  lien(m,'G(p)','H(p)');
end
lien(m,'H(p)','visu_GH(p)');
add_line(m,'H(p)/1','Comparateur/2','autorouting','on');
end
