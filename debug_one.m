% Diagnostic: run this and send me everything it prints.
fprintf('MATLAB %s\n', version);
fprintf('YALMIP on path: %d | mosekopt: %d | sedumi: %d | sdpt3: %d\n', ~isempty(which('sdpvar')), ~isempty(which('mosekopt')), ~isempty(which('sedumi')), ~isempty(which('sdpt3')));
p = params('reduced'); s = scenario(p,11); P = setup_problem(p,s,'prop');
[W,R,Pw] = init_point(P); r = eval_state(P,W,R,Pw);
fprintf('Initial point: D=%.2f s, Lam=%.3f, CU rates %s Mb/s, D2D rates %s Mb/s\n', r.D, r.Lam(1), mat2str(round(r.Rk'/1e6)), mat2str(round(r.Rd'/1e6)));
ax = aux_params(P,W,R,Pw); z0 = max(min(r.Lam),1e-3);
fprintf('Calling solve_A ...\n');
[W1,R1,slk] = solve_A(P,Pw,ax,z0,10);
if isempty(W1), fprintf('solve_A returned EMPTY (see the failure message above).\n'); else, fprintf('solve_A OK, slack = %.4f\n', slk); end
