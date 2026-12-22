function [d, errMsg] = daohamCore(get, kmin, kmax, h, method, order)
d = NaN; errMsg = '';
switch method
    case 'tien'
        if order == 1, k = [0 1];   c = [-1 1];    den = h;
        else,          k = [0 1 2]; c = [-3 4 -1]; den = 2*h; end
    case 'lui'
        if order == 1, k = [-1 0];   c = [-1 1];   den = h;
        else,          k = [-2 -1 0]; c = [1 -4 3]; den = 2*h; end
    case 'trungtam'   % trong giáo trình chỉ có O(h^2)
        k = [-1 1]; c = [-1 1]; den = 2*h;
    otherwise
        errMsg = 'Phương pháp không hợp lệ.'; return
end
if min(k) < kmin || max(k) > kmax
    errMsg = 'Không đủ điểm lân cận để dùng công thức này.'; return
end
d = sum(c .* arrayfun(get, k)) / den;
end

%[appendix]{"version":"1.0"}
%---
