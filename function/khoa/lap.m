function [x1, n, errMsg] = lap(g, a, b, saiso)
x1 = NaN; n = 0; errMsg = '';
if a >= b, errMsg = 'Khoảng [a,b] không hợp lệ.'; return; end
xs = linspace(a, b, 200);
gx = arrayfun(g, xs);
if min(gx) < a || max(gx) > b
    errMsg = 'g(x) không ánh xạ [a,b] vào chính nó.'; return
end
h = 1e-6;
q = max(abs((arrayfun(g, xs+h) - arrayfun(g, xs-h))/(2*h)));
if q >= 1
    errMsg = sprintf('max|g''(x)| ≈ %.3f >= 1: không đảm bảo hội tụ.', q); return
end
x0 = (a+b)/2;
while n < 1000
    x1 = g(x0); n = n + 1;
    if abs(x1 - x0) < saiso, return; end
    x0 = x1;
end
errMsg = 'Không hội tụ sau 1000 lần lặp.';
end

%[appendix]{"version":"1.0"}
%---
