function [I, errMsg] = tichphan_hinhthang(mode, varargin)
% TICHPHAN_HINHTHANG Tinh gan dung tich phan bang cong thuc hinh thang
% Cach goi:
%   1) Dang bang du lieu (x, y):
%      [I, errMsg] = tichphan_hinhthang('bang', x, y)
%   2) Dang ham so f(x) tren [a, b] voi N doan chia:
%      [I, errMsg] = tichphan_hinhthang('ham', fx, a, b, N)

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
        if numel(x) < 2
            errMsg = 'Cần ít nhất 2 điểm dữ liệu (x, y) để tính tích phân hình thang.'; return;
        end
        if any(diff(x) <= 0)
            errMsg = 'Các giá trị x phải sắp xếp tăng dần nghiêm ngặt.'; return;
        end
        % Cong thuc hinh thang tong quat (ho tro ca buoc deu lan khong deu)
        dx = diff(x);
        I = sum(dx .* (y(1:end-1) + y(2:end)) / 2);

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
        if ~isscalar(N) || ~isfinite(N) || N < 1 || N ~= floor(N)
            errMsg = 'Số đoạn chia N phải là số nguyên dương (>= 1).'; return;
        end
        h = (b - a) / N;
        xs = a + (0:N) * h;
        ys = arrayfun(fx, xs);
        if any(~isfinite(ys))
            errMsg = 'Hàm f(x) có giá trị không xác định (NaN/Inf) trên [a, b].'; return;
        end
        I = (h / 2) * (ys(1) + ys(end) + 2 * sum(ys(2:end-1)));

    otherwise
        errMsg = 'Chế độ không hợp lệ (chỉ nhận ''bang'' hoặc ''ham'').';
end
end
