% Genere toutes les captures Simulink du TP dans le dossier ../captures
%   1. construit les modeles (construire_modeles_simulink)
%   2. exporte chaque schema bloc (print -s)
%   3. lance chaque simulation et capture chaque Scope
%   4. refait l'analyse Model Linearizer (lieu de Black, reponse indicielle BF)
% Usage : se placer dans le dossier matlab puis taper  generer_captures_simulink
function generer_captures_simulink()
ici = fileparts(mfilename('fullpath'));
cd(ici);
dossier = fullfile(ici,'..','captures');
if ~exist(dossier,'dir'), mkdir(dossier); end
construire_modeles_simulink();

% ---------------- Partie 2 : boucle ouverte (1,4 s)
simuler_et_capturer('tp_fig7', {}, dossier, 'cap_fig7');
simuler_et_capturer('tp_fig9', {}, dossier, 'cap_fig9');

% Q3/Q4 : lieu de Black via linearisation (equivalent Model Linearizer > Nichols)
try
    load_system('tp_fig9');
    io(1) = linio('tp_fig9/Step',1,'openinput');
    io(2) = linio('tp_fig9/H(p)',1,'output');
    io(3) = linio('tp_fig9/H2(p)',1,'output');
    sys = linearize('tp_fig9',io);
    f = figure('Color','w'); nichols(sys(1),sys(2)); ngrid;
    legend('G(p)H(p)','H(p)'); title('Lieu de Black en boucle ouverte');
    exporter(f, fullfile(dossier,'cap_q3_black.png'));
    [Gm1,Pm1] = margin(sys(2)); [Gm2,Pm2] = margin(sys(1));
    fprintf('Q4  H : MG = %g dB, Mphi = %.1f deg | GH : MG = %.1f dB, Mphi = %.1f deg\n', ...
        20*log10(Gm1), Pm1, 20*log10(Gm2), Pm2);
catch e, warning('Lieu de Black non genere : %s', e.message); end

% ---------------- Q5 : boucle fermee
simuler_et_capturer('tp_fig11', {}, dossier, 'cap_fig11');
try
    clear io
    load_system('tp_fig11');
    io(1) = linio('tp_fig11/Step',1,'input');
    io(2) = linio('tp_fig11/H(p)',1,'output');
    bf = linearize('tp_fig11',io);
    f = figure('Color','w'); step(bf,5); grid on; title('Reponse indicielle en boucle fermee');
    S = stepinfo(bf,'SettlingTimeThreshold',0.05,'RiseTimeLimits',[0.1 0.9]);
    text(2.5,0.4,sprintf('Rise time = %.2f s\nSettling time (5%%) = %.2f s\nSteady state = %.2f', ...
        S.RiseTime, S.SettlingTime, dcgain(bf)),'FontSize',10,'BackgroundColor','w','EdgeColor','k');
    exporter(f, fullfile(dossier,'cap_q5_step.png'));
catch e, warning('Reponse BF non generee : %s', e.message); end

% sans Simulink Control Design (linio absent) : version sans boite a outils
if exist('linio','file') == 0
    try, generer_black_et_reponse(); catch e, warning('Black / reponse BF : %s', e.message); end
end

% ---------------- Q6 : consigne 10 deg, perturbation +1 deg a 100 s
simuler_et_capturer('tp_fig13', {}, dossier, 'cap_fig13');

% ---------------- Q8 : correcteur proportionnel
simuler_et_capturer('tp_fig14', {'tp_fig14/Kc','Gain','10'}, dossier, 'cap_fig14_kc10');
for kc = [13 14 15]
    simuler_et_capturer('tp_fig14', {'tp_fig14/Kc','Gain',num2str(kc)}, dossier, sprintf('cap_fig14_kc%d',kc), '20');
end

% ---------------- Q10 : correcteur PI
simuler_et_capturer('tp_q10', {}, dossier, 'cap_q10');

% ---------------- Q11 : vagues + derive, sans PID (Kc = 1, Ic = 0)
simuler_et_capturer('tp_fig16', {'tp_fig16/PID Controller','P','1','I','0'}, dossier, 'cap_fig16_sans_pid');
% ---------------- Q12 : vagues + derive, avec le PI de la question 9
simuler_et_capturer('tp_fig16', {'tp_fig16/PID Controller','P','2.2857','I','1.2245'}, dossier, 'cap_fig16_pi');

bdclose('all');
fprintf('\nCaptures enregistrees dans : %s\n', dossier);
end

% ======================================================================
function simuler_et_capturer(m, reglage, dossier, prefixe, stop)
% Ouvre le modele, applique les reglages, simule, exporte le schema et chaque Scope,
% puis referme tout (sans enregistrer) pour ne pas accumuler les fenetres.
open_system(m);
if ~isempty(reglage), set_param(reglage{:}); end
if nargin >= 5, set_param(m,'StopTime',stop); end
try
    print(['-s' m], '-dpng', '-r200', fullfile(dossier,[prefixe '_schema.png']));
catch e, warning('Schema %s non exporte : %s', m, e.message); end
scopes = find_system(m,'SearchDepth',1,'BlockType','Scope');
noms = cell(size(scopes));
for i = 1:numel(scopes)
    noms{i} = matlab.lang.makeValidName(['log_' get_param(scopes{i},'Name')]);
    try
        set_param(scopes{i},'DataLogging','on','DataLoggingVariableName',noms{i}, ...
            'DataLoggingSaveFormat','StructureWithTime');
    catch
        set_param(scopes{i},'DataLogging','on','DataLoggingVariableName',noms{i}, ...
            'DataLoggingSaveFormat','Structure With Time');
    end
end
out = sim(m,'ReturnWorkspaceOutputs','on','MaxStep','0.01');   % pas fin : courbes lisses
for i = 1:numel(scopes)
    nomScope = get_param(scopes{i},'Name');
    base = fullfile(dossier, sprintf('%s_%s', prefixe, matlab.lang.makeValidName(nomScope)));
    d = out.get(noms{i});
    % trace des donnees du Scope (toujours produit, sert de secours)
    tracer_style_scope(d, sprintf('%s  (%s)', nomScope, m), [base '_trace.png']);
    % capture de la vraie fenetre du Scope, axes ajustes aux donnees
    capture_fenetre_scope(scopes{i}, [base '.png'], d);
end
close_system(m, 0);      % referme sans enregistrer
drawnow;
end

function ok = capture_fenetre_scope(blk, fichier, d)
ok = false; cfg = [];
try
    cfg = get_param(blk,'ScopeConfiguration');
    v = double(d.signals(1).values(:)); lo = min(v); hi = max(v); mg = 0.1*max(hi-lo, 1e-3);
    try, cfg.YLimits = [lo-mg hi+mg]; catch, end
    cfg.Visible = true; drawnow; pause(1.5);
    set(0,'ShowHiddenHandles','on');
    f = findall(groot,'Type','figure','Name',get_param(blk,'Name'));
    set(0,'ShowHiddenHandles','off');
    if ~isempty(f)
        try
            exportapp(f(1), fichier); ok = true;
        catch
            try, print(f(1),'-dpng','-r150',fichier); ok = true; catch, end
        end
    end
catch
end
set(0,'ShowHiddenHandles','off');
try, cfg.Visible = false; catch, end
try, close_system(blk); catch, end
end

function tracer_style_scope(d, titre, fichier)
f = figure('Color',[0.94 0.94 0.94],'Position',[100 100 760 420],'Visible','off');
ax = axes(f,'Color','k','XColor',[.2 .2 .2],'YColor',[.2 .2 .2], ...
    'GridColor',[.75 .75 .75],'GridAlpha',.5,'ColorOrder',[1 1 0; 0 .8 1; 1 0 1]);
hold(ax,'on'); grid(ax,'on'); box(ax,'on');
v = d.signals(1).values;
plot(ax, d.time, reshape(v, numel(d.time), []), 'LineWidth', 1.3);
axis(ax,'tight'); yl = ylim(ax); m = 0.08*max(diff(yl),eps); ylim(ax,[yl(1)-m yl(2)+m]);
xlabel(ax,'Time (s)'); title(ax,titre,'Interpreter','none');
exporter(f, fichier);
end

function exporter(f, fichier)
try
    exportgraphics(f, fichier, 'Resolution', 150);
catch
    print(f, '-dpng', '-r150', fichier);
end
close(f);
end
