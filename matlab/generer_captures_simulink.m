function generer_captures_simulink()
ici = fileparts(mfilename('fullpath'));
cd(ici);
dossier = fullfile(ici,'..','captures');
if ~exist(dossier,'dir'), mkdir(dossier); end
construire_modeles_simulink();

simuler_et_capturer('tp_fig7', {}, dossier, 'cap_fig7');
simuler_et_capturer('tp_fig9', {}, dossier, 'cap_fig9');

simuler_et_capturer('tp_fig11', {}, dossier, 'cap_fig11');
generer_black_et_reponse();

simuler_et_capturer('tp_fig13', {}, dossier, 'cap_fig13');

simuler_et_capturer('tp_fig14', {'tp_fig14/Kc','Gain','10'}, dossier, 'cap_fig14_kc10');
for kc = [13 14 15]
    simuler_et_capturer('tp_fig14', {'tp_fig14/Kc','Gain',num2str(kc)}, dossier, sprintf('cap_fig14_kc%d',kc), '20');
end

simuler_et_capturer('tp_q10', {}, dossier, 'cap_q10');

simuler_et_capturer('tp_fig16', {'tp_fig16/PID Controller','P','1','I','0'}, dossier, 'cap_fig16_sans_pid');
simuler_et_capturer('tp_fig16', {'tp_fig16/PID Controller','P','2.2857','I','1.2245'}, dossier, 'cap_fig16_pi');

bdclose('all');
fprintf('\nCaptures enregistrees dans : %s\n', dossier);
end

function simuler_et_capturer(m, reglage, dossier, prefixe, stop)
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
out = sim(m,'ReturnWorkspaceOutputs','on','MaxStep','0.01');
for i = 1:numel(scopes)
    nomScope = get_param(scopes{i},'Name');
    base = fullfile(dossier, sprintf('%s_%s', prefixe, matlab.lang.makeValidName(nomScope)));
    d = out.get(noms{i});
    tracer_style_scope(d, sprintf('%s  (%s)', nomScope, m), [base '.png']);
end
close_system(m, 0);
drawnow;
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
