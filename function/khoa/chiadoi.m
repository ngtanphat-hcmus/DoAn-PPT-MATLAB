function [c, n, errMsg] = chiadoi(fx, a, b, saiso)
c = NaN; n = 0; errMsg = '';
if a >= b, errMsg = 'Khoảng [a,b] không hợp lệ (cần a < b).'; return; end
if saiso <= 0, errMsg = 'Sai số phải > 0.'; return; end
fa = fx(a); fb = fx(b);
if fa == 0, c = a; return; end
if fb == 0, c = b; return; end
if fa*fb > 0
    errMsg = 'f(a)*f(b) > 0: khoảng này không đảm bảo có nghiệm.'; return
end
while (b-a)/2 > saiso && n < 1000
    c = (a+b)/2; fc = fx(c); n = n + 1;
    if fc == 0, return; end
    if fa*fc < 0, b = c; else, a = c; fa = fc; end
end
c = (a+b)/2;
end

%[appendix]{"version":"1.0"}
%---
