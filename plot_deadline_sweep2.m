%% plot_deadline_sweep.m
function plot_deadline_sweep2()
load('sweep_deadline_all.mat');     COMPL_nom = COMPL;
load('sweep_deadline_stress.mat');  COMPL_str = COMPL;

schemes = {'direct','nearest','max_csi','energy','proposed'};
displayNames = {'Direct','Nearest-Relay','Max-CSI','Energy-Aware','Proposed'};
mk  = {'o','s','^','d','p'};
ls  = {'-','--','-.',':','-'};
clr = [0.00 0.00 0.00; 0.30 0.30 0.30; 0.55 0.15 0.15; 0.15 0.35 0.65; 0.10 0.55 0.20];
DEADLINES = [30 50 100 200];
fs = 9; lw = 1.4;

f = figure('Units','centimeters','Position',[2 2 18 7]);

subplot(1,2,1); hold on; box on; grid on;
for si = 1:numel(schemes)
    y  = squeeze(mean(COMPL_nom(si,:,:), 3));
    ci = arrayfun(@(di) tci(squeeze(COMPL_nom(si,di,:))), 1:numel(DEADLINES));
    errorbar(DEADLINES, y, ci, ls{si}, 'Color', clr(si,:), 'Marker', mk{si}, ...
        'LineWidth', lw, 'MarkerFaceColor', clr(si,:), 'MarkerSize', 6, 'CapSize', 4);
end
xlabel('Deadline D_{max} (ms)'); ylabel('Compliance (%)');
xlim([20 220]); ylim([75 100]);
set(gca,'FontSize',fs, 'XTick', DEADLINES);
legend(displayNames, 'Location', 'southeast', 'FontSize', fs-1);
title('(a) Nominal load', 'FontSize', fs);

subplot(1,2,2); hold on; box on; grid on;
for si = 1:numel(schemes)
    y  = squeeze(mean(COMPL_str(si,:,:), 3));
    ci = arrayfun(@(di) tci(squeeze(COMPL_str(si,di,:))), 1:numel(DEADLINES));
    errorbar(DEADLINES, y, ci, ls{si}, 'Color', clr(si,:), 'Marker', mk{si}, ...
        'LineWidth', lw, 'MarkerFaceColor', clr(si,:), 'MarkerSize', 6, 'CapSize', 4);
end
xlabel('Deadline D_{max} (ms)'); ylabel('Compliance (%)');
xlim([20 220]); ylim([75 100]);
set(gca,'FontSize',fs, 'XTick', DEADLINES);
legend(displayNames, 'Location', 'southeast', 'FontSize', fs-1);
title('(b) 5\times load', 'FontSize', fs);

set(f,'PaperPositionMode','auto');
print(f,'Fig12_deadline','-dpdf','-r300');
print(f,'Fig12_deadline','-dpng','-r300');

function ci = tci(x)
    x = x(~isnan(x));
    if numel(x) < 2, ci = 0; return; end
    if exist('tinv','file'), t = tinv(0.975, numel(x)-1); else, t = 1.96; end
    ci = t * std(x) / sqrt(numel(x));
end
end