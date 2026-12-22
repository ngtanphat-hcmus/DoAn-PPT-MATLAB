function [I, errMsg] = tichphan_simpson13(mode, varargin)
% TICHPHAN_SIMPSON13 Tinh gan dung tich phan bang cong thuc Simpson 1/3
% Yeu cau: So doan chia N phai la so nguyen duong CHAN (N = 2, 4, 6, ...)
% Cach goi:
%   1) Dang bang du lieu (x, y) cach deu:
%      [I, errMsg] = tichphan_simpson13('bang', x, y)
%   2) Dang ham so f(x) tren [a, b] voi N doan chia chan:
%      [I, errMsg] = tichphan_simpson13('ham', fx, a, b, N)

I = NaN;
errMsg = '';

switch lower(strtrim(mode))
    case 'bang'
        if numel(varargin) < 2
            errMsg = 'Thiếu dữ liệu x, y cho chế độ bảng.'; return;
        end
        x = varargin{1};
        y = varargin{2};
        x = x(:).'; y = y(:).';
        if isempty(x) || any(~isfinite(x)) || isempty(y) || any(~isfinite(y))
            errMsg = 'Dữ liệu x hoặc y không hợp lệ hoặc đang trống.'; return;
        end
        if numel(x) ~= numel(y)
            errMsg = sprintf('Sai kích thước: x có %d phần tử nhưng y có %d phần tử.', numel(x), numel(y)); return;
        end
        N = numel(x) - 1;
        if N < 2 || mod(N, 2) ~= 0
            errMsg = sprintf('Simpson 1/3 yêu cầu số đoạn chia N = %d phải là số CHẴN (số điểm phải là số lẻ >= 3).', N); return;
        end
        h = x(2) - x(1);
        if h <= 0 || any(abs(diff(x) - h) > 1e-9 * max(1, abs(h)))
            errMsg = 'Simpson 1/3 dạng bảng yêu cầu các nút x tăng dần và cách đều nhau.'; return;
        end
        % y(1) la y0, y(end) la yN; chi so le (y1, y3, ...) o vi tri 2:2:end-1; chi so chan (y2, y4, ...) o 3:2:end-2
        I = (h / 3) * (y(1) + y(end) + 4 * sum(y(2:2:end-1)) + 2 * sum(y(3:2:end-2)));

    case 'ham'
        if numel(varargin) < 4
            errMsg = 'Thiếu tham số (fx, a, b, N) cho chế độ hàm số.'; return;
        end
        fx = varargin{1};
        a = varargin{2};
        b = varargin{3};
        N = varargin{4};
        if ~isfinite(a) || ~isfinite(b) || a >= b
            errMsg = 'Cận tích phân [a, b] không hợp lệ (cần a < b).'; return;
        end
        if ~isscalar(N) || ~isfinite(N) || N < 2 || N ~= floor(N) || mod(N, 2) ~= 0
            errMsg = sprintf('Simpson 1/3 yêu cầu số đoạn chia N phải là số nguyên dương CHẴN (hiện nhập N = %g).', N); return;
        end
        h = (b - a) / N;
        xs = a + (0:N) * h;
        ys = arrayfun(fx, xs);
        if any(~isfinite(ys))
            errMsg = 'Hàm f(x) có giá trị không xác định (NaN/Inf) trên [a, b].'; return;
        end
        I = (h / 3) * (ys(1) + ys(end) + 4 * sum(ys(2:2:end-1)) + 2 * sum(ys(3:2:end-2)));

    otherwise
        errMsg = 'Chế độ không hợp lệ (chỉ nhận ''bang'' hoặc ''ham'').';
end
end
