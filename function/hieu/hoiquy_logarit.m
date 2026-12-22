function [yPred, eqStr, r2, xp, yp, errMsg] = hoiquy_logarit(xa, ya, xPred)
% HOIQUY_LOGARIT Hoi quy logarit: y = a1*ln(x) + a0
% Yeu cau x > 0 va xPred > 0

yPred = NaN; eqStr = ''; r2 = NaN; xp = []; yp = []; errMsg = '';
xa = xa(:).'; ya = ya(:).';

if isempty(xa) || any(~isfinite(xa))
    errMsg = 'Dữ liệu x không hợp lệ hoặc đang trống.'; return;
end
if isempty(ya) || any(~isfinite(ya))
    errMsg = 'Dữ liệu y không hợp lệ hoặc đang trống.'; return;
end
if numel(xa) ~= numel(ya)
    errMsg = sprintf('Sai kích thước: x có %d phần tử nhưng y có %d phần tử.', numel(xa), numel(ya)); return;
end
if numel(xa) < 2
    errMsg = 'Cần nhập ít nhất 2 điểm dữ liệu (x, y) để hồi quy.'; return;
end
if isempty(xPred) || ~isscalar(xPred) || ~isfinite(xPred)
    errMsg = 'Giá trị cần dự đoán phải là một số hữu hạn.'; return;
end
if any(xa <= 0) || xPred <= 0
    errMsg = 'Hồi quy logarit yêu cầu tất cả giá trị x và giá trị dự đoán > 0.'; return;
end

X = log(xa);
if numel(unique(X)) < 2
    errMsg = 'Các giá trị x không đủ phân biệt (mẫu số bằng 0).'; return;
end

n = numel(X);
sumx = sum(X); sumy = sum(ya);
sumxy = sum(X .* ya); sumx2 = sum(X .^ 2);
xm = sumx / n; ym = sumy / n;
a1 = (n * sumxy - sumx * sumy) / (n * sumx2 - sumx^2);
a0 = ym - a1 * xm;

st = sum((ya - ym).^2);
sr = sum((ya - a1 * X - a0).^2);
if st == 0, r2 = 1; else, r2 = (st - sr) / st; end

yPred = a1 * log(xPred) + a0;
if a0 >= 0
    eqStr = sprintf('y = %.4g*ln(x) + %.4g  (R^2 = %.4f)', a1, a0, r2);
else
    eqStr = sprintf('y = %.4g*ln(x) - %.4g  (R^2 = %.4f)', a1, abs(a0), r2);
end

xp = linspace(min([xa, xPred]), max([xa, xPred]), 200);
yp = a1 * log(xp) + a0;
end
