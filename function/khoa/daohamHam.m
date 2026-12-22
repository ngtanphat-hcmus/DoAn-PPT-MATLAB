function [d, errMsg] = daohamHam(fx, x0, h, method, order)
d = NaN; errMsg = '';
if h <= 0, errMsg = 'Bước h phải > 0.'; return; end
[d, errMsg] = daohamCore(@(k) fx(x0 + k*h), -Inf, Inf, h, method, order);
end

%[appendix]{"version":"1.0"}
%---
