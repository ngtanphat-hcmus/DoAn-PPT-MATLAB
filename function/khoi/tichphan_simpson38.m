function [I, errMsg] = tichphan_simpson38(mode, varargin)
% TICHPHAN_SIMPSON38 Tinh gan dung tich phan bang cong thuc Simpson 3/8
% Yeu cau: So doan chia N phai la so nguyen duong CHIA HET CHO 3 (N = 3, 6, 9, ...)
% Cach goi:
%   1) Dang bang du lieu (x, y) cach deu:
%      [I, errMsg] = tichphan_simpson38('bang', x, y)
%   2) Dang ham so f(x) tren [a, b] voi N chia het cho 3:
%      [I, errMsg] = tichphan_simpson38('ham', fx, a, b, N)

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
        if N < 3 || mod(N, 3) ~= 0
            errMsg = sprintf('Simpson 3/8 yêu cầu số đoạn chia N = %d phải CHIA HẾT CHO 3 (số điểm là 4, 7, 10,...).', N); return;
        end
        h = x(2) - x(1);
        if h <= 0 || any(abs(diff(x) - h) > 1e-9 * max(1, abs(h)))
            errMsg = 'Simpson 3/8 dạng bảng yêu cầu các nút x tăng dần và cách đều nhau.'; return;
        end
        s3 = 0; s_other = 0;
        for k = 1:N-1
            if mod(k, 3) == 0
                s3 = s3 + y(k + 1);
            else
                s_other = s_other + y(k + 1);
            end
        end
        I = (3 * h / 8) * (y(1) + y(end) + 3 * s_other + 2 * s3);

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
        if ~isscalar(N) || ~isfinite(N) || N < 3 || N ~= floor(N) || mod(N, 3) ~= 0
            errMsg = sprintf('Simpson 3/8 yêu cầu số đoạn chia N phải là số nguyên dương CHIA HẾT CHO 3 (hiện nhập N = %g).', N); return;
        end
        h = (b - a) / N;
        xs = a + (0:N) * h;
        ys = arrayfun(fx, xs);
        if any(~isfinite(ys))
            errMsg = 'Hàm f(x) có giá trị không xác định (NaN/Inf) trên [a, b].'; return;
        end
        s3 = 0; s_other = 0;
        for k = 1:N-1
            if mod(k, 3) == 0
                s3 = s3 + ys(k + 1);
            else
                s_other = s_other + ys(k + 1);
            end
        end
        I = (3 * h / 8) * (ys(1) + ys(end) + 3 * s_other + 2 * s3);

    otherwise
        errMsg = 'Chế độ không hợp lệ (chỉ nhận ''bang'' hoặc ''ham'').';
end
end
