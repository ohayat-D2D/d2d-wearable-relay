function ops = solver_settings
% Pick whichever of MOSEK / SeDuMi / SDPT3 is actually on the MATLAB path; otherwise let YALMIP choose.
cand = {}; 
if ~isempty(which('mosekopt')), cand{end+1} = 'mosek'; end
if ~isempty(which('sedumi')),   cand{end+1} = 'sedumi'; end
if ~isempty(which('sdpt3')),    cand{end+1} = 'sdpt3'; end
if isempty(cand), ops = sdpsettings('verbose',0); else, ops = sdpsettings('solver',strjoin(cand,','),'verbose',0); end
end
