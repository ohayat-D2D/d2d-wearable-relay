function ci = tci(x)
% 95% CI half-width using Student's t (n-1 dof). Ignores NaNs.
    x = x(~isnan(x));
    if numel(x) < 2, ci = 0; return; end
    if exist('tinv','file')
        t = tinv(0.975, numel(x)-1);
    else
        t = 1.96;
    end
    ci = t * std(x) / sqrt(numel(x));
end