function [yPred, polyStr, xp, yp, errMsg] = noisuy_newton(xa, ya, x)
% NOISUY_NEWTON Noi suy da thuc Newton (bang ti hieu)
% Dau vao:
%   xa, ya : vector du lieu thuc (cung do dai >= 2, cac gia tri x phan biet)
%   x      : gia tri can noi suy (so thuc)
% Dau ra:
%   yPred  : gia tri noi suy tai x
%   polyStr: chuoi bieu thuc da thuc noi suy rut gon
%   xp, yp : toa do duong cong noi suy de ve do thi
%   errMsg : thong bao loi (rong neu hop le)

yPred = NaN;
polyStr = '';
xp = [];
yp = [];
errMsg = '';

xa = xa(:).';
ya = ya(:).';

if isempty(xa) || any(~isfinite(xa))
    errMsg = 'Dữ liệu x không hợp lệ hoặc đang trống.';
    return;
end
if isempty(ya) || any(~isfinite(ya))
    errMsg = 'Dữ liệu y không hợp lệ hoặc đang trống.';
    return;
end
if numel(xa) ~= numel(ya)
    errMsg = sprintf('Sai kích thước: x có %d phần tử nhưng y có %d phần tử.', numel(xa), numel(ya));
    return;
end
if numel(xa) < 2
    errMsg = 'Cần nhập ít nhất 2 điểm dữ liệu (x, y) để nội suy.';
    return;
end
if numel(unique(xa)) < numel(xa)
    errMsg = 'Các giá trị x không được trùng nhau (gây chia cho 0).';
    return;
end
if isempty(x) || ~isscalar(x) || ~isfinite(x)
    errMsg = 'Giá trị cần nội suy phải là một số hữu hạn.';
    return;
end

n = numel(xa);
d = ya;
for i = 1:n
    for j = 1:i-1
        d(i) = (d(j) - d(i)) / (xa(j) - xa(i));
    end
end

% Tinh gia tri noi suy bang so (Horner dang Newton)
yPred = d(n);
for i = n-1:-1:1
    yPred = yPred * (x - xa(i)) + d(i);
end

% Tinh duong cong de ve do thi (khong phu thuoc Symbolic Toolbox)
xp = linspace(min([xa, x]), max([xa, x]), 200);
yp = d(n) * ones(size(xp));
for i = n-1:-1:1
    yp = yp .* (xp - xa(i)) + d(i);
end

% Tao chuoi da thuc rut gon (dung Symbolic neu co, khong thi dung polyfit/conv)
try
    syms x_sym;
    polySym = sym(d(n));
    for i = n-1:-1:1
        polySym = polySym * (x_sym - xa(i)) + d(i);
    end
    polySym = vpa(collect(expand(polySym), x_sym), 5);
    polyStr = strrep(char(polySym), 'x_sym', 'x');
catch
    % Fallback neu may khong cai Symbolic Math Toolbox
    p = d(n);
    for i = n-1:-1:1
        p = conv(p, [1, -xa(i)]);
        p(end) = p(end) + d(i);
    end
    polyStr = formatPolyStr(p);
end
end

function s = formatPolyStr(p)
deg = numel(p) - 1;
terms = {};
for k = 1:numel(p)
    c = p(k);
    pw = deg - (k - 1);
    if abs(c) < 1e-10
        continue;
    end
    if pw == 0
        terms{end+1} = sprintf('%.5g', c); %#ok<AGROW>
    elseif pw == 1
        terms{end+1} = sprintf('%.5g*x', c); %#ok<AGROW>
    else
        terms{end+1} = sprintf('%.5g*x^%d', c, pw); %#ok<AGROW>
    end
end
if isempty(terms)
    s = '0';
else
    s = strjoin(terms, ' + ');
    s = strrep(s, '+ -', '- ');
end
end
