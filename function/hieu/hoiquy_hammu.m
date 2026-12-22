function [yPred, eqStr, r2, xp, yp, errMsg] = hoiquy_hammu(xa, ya, xPred)
% HOIQUY_HAMMU Hoi quy ham mu (luy thua) y = a * x^b
% Tuyen tinh hoa: ln(y) = ln(a) + b*ln(x), yeu cau x > 0, y > 0, xPred > 0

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
    errMsg = 'Hồi quy hàm mũ y = a*x^b yêu cầu tất cả x và giá trị dự đoán > 0.'; return;
end
if any(ya <= 0)
    errMsg = 'Hồi quy hàm mũ y = a*x^b yêu cầu tất cả y > 0 (vì lấy ln(y)).'; return;
end

X = log(xa);
Y = log(ya);
if numel(unique(X)) < 2
    errMsg = 'Các giá trị x không đủ phân biệt (mẫu số bằng 0).'; return;
end

n = numel(X);
sumx = sum(X); sumy = sum(Y);
sumxy = sum(X .* Y); sumx2 = sum(X .^ 2);
xm = sumx / n; ym = sumy / n;
b = (n * sumxy - sumx * sumy) / (n * sumx2 - sumx^2);
A0 = ym - b * xm;
a = exp(A0);

st = sum((Y - ym).^2);
sr = sum((Y - b * X - A0).^2);
if st == 0, r2 = 1; else, r2 = (st - sr) / st; end

yPred = a * (xPred ^ b);
eqStr = sprintf('y = %.4g * x^(%.4g)  (R^2 = %.4f)', a, b, r2);

xp = linspace(min([xa, xPred]), max([xa, xPred]), 200);
yp = a * (xp .^ b);
end
