# Đồ án môn Thực hành Phương pháp tính (MATLAB App Designer)

- **Trường:** Đại học Khoa học Tự nhiên – ĐHQG TP.HCM
- **Khoa:** Điện tử - Viễn thông (K24)
- **Môn học:** Thực hành Phương pháp tính
- **Giảng viên hướng dẫn:** ThS. Huỳnh Quốc Thịnh

---

## 1. Thành viên nhóm & Phân công nhiệm vụ

| STT | Họ và Tên | MSSV | Vai trò chính | Phạm vi phụ trách |
| :-: | :--- | :-: | :--- | :--- |
| 1 | **Nguyễn Tấn Phát** | `24207032` | GitHub, Giao diện & Ghép App | Dựng repo GitHub, thiết kế 6 Tab `.mlapp` & ghép toàn bộ hàm `.m` |
| 2 | **Đinh Huy Hoàng Hiếu** | `24207012` | Nội suy & Hồi quy | Code Nội suy (Newton, Lagrange) & 4 dạng Hồi quy |
| 3 | **Dương Phạm Đăng Khoa** | `24207019` | Tìm nghiệm & Đạo hàm | Code Chia đôi, Lặp đơn, Newton & Đạo hàm sai phân |
| 4 | **Phạm Võ Anh Khôi** | `24207022` | Tích phân | Code Hình thang (bảng & hàm), Simpson 1/3, Simpson 3/8 |
| 5 | **Trần Ngọc Long** | `24207098` | Báo cáo Word & Kiểm thử | Biên tập trọn bộ Báo cáo Word (Mục 1–7), vẽ lưu đồ & test App |

---

## 2. Cấu trúc thư mục

```text
DoAn-PPT-MATLAB/
├── app/
│   └── DoAnPPT_App.mlapp            # Ứng dụng MATLAB App Designer 6 Tab
├── function/
│   ├── khoa/                        # Tìm nghiệm & Đạo hàm
│   │   ├── chiadoi.m                # Phương pháp Chia đôi
│   │   ├── lap.m                    # Phương pháp Lặp đơn x = g(x)
│   │   ├── tieptuyen.m              # Phương pháp Newton (Tiếp tuyến)
│   │   ├── daohamCore.m             # Lõi tính sai phân tiến / lùi / trung tâm O(h), O(h^2)
│   │   ├── daohamBang.m             # Đạo hàm từ bảng dữ liệu (x, y)
│   │   └── daohamHam.m              # Đạo hàm từ hàm số f(x) và bước nhảy h
│   ├── hieu/                        # Nội suy & Hồi quy
│   │   ├── noisuy_newton.m          # Đa thức nội suy Newton
│   │   ├── noisuy_lagrange.m        # Đa thức nội suy Lagrange
│   │   ├── hoiquy_tuyentinh.m       # Hồi quy tuyến tính: y = a1*x + a0
│   │   ├── hoiquy_hammu.m           # Hồi quy hàm mũ: y = a*x^b
│   │   ├── hoiquy_mue.m             # Hồi quy mũ e: y = a*e^(b*x)
│   │   └── hoiquy_logarit.m         # Hồi quy logarit: y = a1*ln(x) + a0
│   └── khoi/                        # Tích phân
│       ├── tichphan_hinhthang.m     # Tích phân Hình thang (bảng & hàm)
│       ├── tichphan_simpson13.m     # Tích phân Simpson 1/3 (kiểm tra N chẵn)
│       └── tichphan_simpson38.m     # Tích phân Simpson 3/8 (kiểm tra N chia hết cho 3)
├── docs/                            # Báo cáo Word & hình ảnh minh họa
├── .gitignore
└── README.md
```

---

## 3. Hướng dẫn chạy ứng dụng

1. Tải toàn bộ repository (giữ nguyên cấu trúc thư mục `app/` và `function/`).
2. Mở MATLAB, double-click vào file `app/DoAnPPT_App.mlapp` và nhấn **Run** (hoặc chuyển Current Folder vào `app/` rồi gõ `DoAnPPT_App` trên Command Window).
   - Ứng dụng tự động `addpath` tới toàn bộ thư mục `function/`.

---

## 4. Các chức năng đáp ứng (25/25 tiêu chí)

| Tab | Chức năng đã cài đặt | File hàm tương ứng |
| :--- | :--- | :--- |
| **Nghiệm** | Chia đôi, Lặp đơn, Newton (Tiếp tuyến), vẽ đồ thị hàm số & vị trí nghiệm, hỗ trợ tự chèn phép nhân ẩn (`2x^2 - 2x - 1`) | `chiadoi.m`, `lap.m`, `tieptuyen.m` |
| **Nội suy** | Đa thức nội suy Newton & Lagrange, xuất đa thức rút gọn, dự đoán tại $x^*$, vẽ đồ thị so sánh với điểm thực | `noisuy_newton.m`, `noisuy_lagrange.m` |
| **Hồi quy** | Tuyến tính, Hàm mũ ($ax^b$), Mũ $e$ ($ae^{bx}$), Logarit ($a_1\ln x + a_0$), hệ số $R^2$, dự đoán & vẽ đồ thị | `hoiquy_tuyentinh.m`, `hoiquy_hammu.m`, `hoiquy_mue.m`, `hoiquy_logarit.m` |
| **Đạo hàm** | Hỗ trợ bảng $(x, y)$ và hàm $f(x) + h$; Xấp xỉ tiến, lùi, trung tâm; sai số $O(h)$ và $O(h^2)$; vẽ tiếp tuyến tại $x_0$ | `daohamCore.m`, `daohamBang.m`, `daohamHam.m` |
| **Tích phân** | Hỗ trợ bảng $(x, y)$ và hàm $f(x)$; Hình thang, Simpson 1/3 ($N$ chẵn
