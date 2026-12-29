function ci = compute_ci(x)
% 95% CI half-width using Student's t (n-1 dof). Ignores NaNs.
    x = x(~isnan(x));
    n = numel(x);
    if n < 2, ci = NaN; return; end
    ci = tinv(0.975, n-1) * std(x) / sqrt(n);
end