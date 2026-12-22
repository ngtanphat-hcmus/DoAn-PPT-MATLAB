function [yPred, polyStr, xp, yp, errMsg] = noisuy_lagrange(xa, ya, x)
% NOISUY_LAGRANGE Noi suy da thuc Lagrange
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
xp = linspace(min([xa, x]), max([xa, x]), 200);

yPred = 0;
yp = zeros(size(xp));
for i = 1:n
    Li = 1;
    Li_plot = ones(size(xp));
    for j = 1:n
        if j ~= i
            Li = Li * (x - xa(j)) / (xa(i) - xa(j));
            Li_plot = Li_plot .* (xp - xa(j)) / (xa(i) - xa(j));
        end
    end
    yPred = yPred + ya(i) * Li;
    yp = yp + ya(i) * Li_plot;
end

% Tao chuoi da thuc rut gon
try
    syms x_sym;
    polySym = sym(0);
    for i = 1:n
        pro = sym(ya(i));
        for j = 1:n
            if j ~= i
                pro = pro * (x_sym - xa(j)) / (xa(i) - xa(j));
            end
        end
        polySym = polySym + pro;
    end
    polySym = vpa(collect(expand(polySym), x_sym), 5);
    polyStr = strrep(char(polySym), 'x_sym', 'x');
catch
    p = zeros(1, n);
    for i = 1:n
        basis = 1;
        denom = 1;
        for j = 1:n
            if j ~= i
                basis = conv(basis, [1, -xa(j)]);
                denom = denom * (xa(i) - xa(j));
            end
        end
        p = p + (ya(i) / denom) * basis;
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
