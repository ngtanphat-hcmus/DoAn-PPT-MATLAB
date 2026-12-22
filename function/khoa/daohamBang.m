function [d, errMsg] = daohamBang(x, y, x0, method, order)
d = NaN; errMsg = '';
x = x(:)'; y = y(:)';
if numel(x) ~= numel(y) || numel(x) < 2
    errMsg = 'x và y phải cùng độ dài (>= 2 điểm).'; return
end
h = x(2) - x(1);
if h <= 0 || any(abs(diff(x) - h) > 1e-9*max(1,abs(h)))
    errMsg = 'x phải tăng dần và cách đều.'; return
end
if x0 < x(1) || x0 > x(end)
    errMsg = 'x0 nằm ngoài phạm vi dữ liệu.'; return
end
i = round((x0 - x(1))/h) + 1;
if abs(x(i) - x0) > 1e-9*max(1,abs(h))
    errMsg = 'x0 phải trùng một nút trong bảng dữ liệu.'; return
end
[d, errMsg] = daohamCore(@(k) y(i+k), 1-i, numel(y)-i, h, method, order);
end

%[appendix]{"version":"1.0"}
%---
