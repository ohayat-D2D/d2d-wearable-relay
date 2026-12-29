% derive_priority.m
% Derive the ECG priority distribution from MIT-BIH annotations.
% Requires: WFDB Toolbox on the path, and the mitdb folder.

mitdb_dir = 'mit-bih-arrhythmia-database-1.0.0';   % adjust if needed

records = {'100','101','102','103','104','105','106','107','108','109', ...
           '111','112','113','114','115','116','117','118','119','121', ...
           '122','123','124','200','201','202','203','205','207','208', ...
           '209','210','212','213','214','215','217','219','220','221', ...
           '222','223','228','230','231','232','233','234'};

routine = 0; elevated = 0; critical = 0;

for k = 1:numel(records)
    rec = fullfile(mitdb_dir, records{k});
    try
        [~, anntype] = rdann(rec, 'atr');
    catch ME
        fprintf('Skipping %s: %s\n', records{k}, ME.message);
        continue;
    end
    for j = 1:numel(anntype)
        sym = anntype{j};
        switch sym
            case {'N','L','R','e','j'}          % normal + benign
                routine  = routine  + 1;
            case {'S','A','a','J','F'}          % supraventricular + fusion
                elevated = elevated + 1;
            case {'V','E'}                      % ventricular ectopic / escape
                critical = critical + 1;
            otherwise
                elevated = elevated + 1;        % paced / unknown -> elevated
        end
    end
end

total = routine + elevated + critical;
fprintf('\nMIT-BIH beat distribution (AAMI EC57 mapping):\n');
fprintf('  Routine  (N,L,R,e,j)      : %6d  (%.2f%%)\n', ...
    routine,  100*routine/total);
fprintf('  Elevated (S,A,a,J,F,other): %6d  (%.2f%%)\n', ...
    elevated, 100*elevated/total);
fprintf('  Critical (V,E)            : %6d  (%.2f%%)\n', ...
    critical, 100*critical/total);
fprintf('  Total                     : %6d\n\n', total);

% Save for config.m
P.priority_prob = [routine elevated critical] / total;
save('priority_distribution.mat', 'P');
fprintf('Saved priority_distribution.mat\n');