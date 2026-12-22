function [yPred, eqStr, r2, xp, yp, errMsg] = hoiquy_tuyentinh(xa, ya, xPred)
% HOIQUY_TUYENTINH Hoi quy tuyen tinh y = a1*x + a0
% Dau vao: xa, ya (vector du lieu), xPred (gia tri can du doan)
% Dau ra : yPred, eqStr, r2, xp, yp, errMsg

yPred = NaN; eqStr = ''; r2 = NaN; xp = []; yp = []; errMsg = '';
xa = xa(:).'; ya = ya(:).';

errMsg = kiemTraChung(xa, ya, xPred);
if ~isempty(errMsg), return; end

[a1, a0, r2] = linearFitCore(xa, ya);
yPred = a1 * xPred + a0;

if a0 >= 0
    eqStr = sprintf('y = %.4g*x + %.4g  (R^2 = %.4f)', a1, a0, r2);
else
    eqStr = sprintf('y = %.4g*x - %.4g  (R^2 = %.4f)', a1, abs(a0), r2);
end

xp = linspace(min([xa, xPred]), max([xa, xPred]), 200);
yp = a1 * xp + a0;
end

function err = kiemTraChung(xa, ya, xPred)
err = '';
if isempty(xa) || any(~isfinite(xa))
    err = 'Dữ liệu x không hợp lệ hoặc đang trống.'; return;
end
if isempty(ya) || any(~isfinite(ya))
    err = 'Dữ liệu y không hợp lệ hoặc đang trống.'; return;
end
if numel(xa) ~= numel(ya)
    err = sprintf('Sai kích thước: x có %d phần tử nhưng y có %d phần tử.', numel(xa), numel(ya)); return;
end
if numel(xa) < 2
    err = 'Cần nhập ít nhất 2 điểm dữ liệu (x, y) để hồi quy.'; return;
end
if isempty(xPred) || ~isscalar(xPred) || ~isfinite(xPred)
    err = 'Giá trị cần dự đoán phải là một số hữu hạn.'; return;
end
if numel(unique(xa)) < 2
    err = 'Các giá trị x không đủ phân biệt (mẫu số bằng 0).'; return;
end
end

function [a1, a0, r2] = linearFitCore(x, y)
n = numel(x);
sumx = sum(x); sumy = sum(y);
sumxy = sum(x .* y); sumx2 = sum(x .^ 2);
xm = sumx / n; ym = sumy / n;
a1 = (n * sumxy - sumx * sumy) / (n * sumx2 - sumx^2);
a0 = ym - a1 * xm;
st = sum((y - ym).^2);
sr = sum((y - a1 * x - a0).^2);
if st == 0
    r2 = 1;
else
    r2 = (st - sr) / st;
end
end
