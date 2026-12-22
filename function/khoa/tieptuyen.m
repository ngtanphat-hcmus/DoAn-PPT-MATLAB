function [x1, n, errMsg] = tieptuyen(fx, a, b, saiso)
x1 = NaN; n = 0; errMsg = '';
if a >= b, errMsg = 'Khoảng [a,b] không hợp lệ.'; return; end
if fx(a)*fx(b) > 0, errMsg = 'f(a)*f(b) > 0: khoảng không đảm bảo có nghiệm.'; return; end
h = 1e-6; h2 = 1e-3;
d1 = @(x) (fx(x+h) - fx(x-h))/(2*h);
d2 = @(x) (fx(x+h2) - 2*fx(x) + fx(x-h2))/h2^2;
if     fx(a)*d2(a) > 0, x0 = a;
elseif fx(b)*d2(b) > 0, x0 = b;
else
    errMsg = 'Không chọn được x0 thỏa f(x0)*f''''(x0) > 0 trên [a,b].'; return
end
while n < 1000
    d = d1(x0);
    if abs(d) < 1e-12
        errMsg = sprintf('Đạo hàm ≈ 0 tại x = %g.', x0); return
    end
    x1 = x0 - fx(x0)/d; n = n + 1;
    if abs(x1 - x0) < saiso, return; end
    x0 = x1;
end
errMsg = 'Không hội tụ sau 1000 lần lặp.';
end

%[appendix]{"version":"1.0"}
%---
