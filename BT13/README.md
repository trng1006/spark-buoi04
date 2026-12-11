# Bài tập 13. Ghép với danh mục hãng bay

## 1. Yêu cầu
- Chuẩn bị tệp `carriers.csv` (tải từ phần dữ liệu bổ sung Harvard Dataverse Data Expo 2009), dùng `JOIN` thay mã hãng ở kết quả Bài 3 bằng tên đầy đủ và so sánh `JOIN` với `COGROUP`.

## 2. Cách làm
- Tải và chuẩn hóa `BT13/carriers.csv` (bỏ dấu ngoặc kép bao quanh để khớp chuẩn `PigStorage(',')`), chạy `BT13/bt13.pig` thực hiện `LEFT OUTER JOIN` kết quả Bài 3 với `carriers.csv` và chạy minh họa `COGROUP` trên cùng khóa `Carrier == Code`.

## 3. Kết quả
| Mã hãng | Tên đầy đủ hãng bay (`Description`) | ArrDelay TB (phút) | Số chuyến (`valid`) |
|---|---|---|---|
| NW | Northwest Airlines Inc. | **4.35** | 4.329.635 |
| ML (1) | Midway Airlines Inc. (1) | **4.75** | 69.119 |
| WN | Southwest Airlines Co. | **4.91** | 4.192.832 |
| PA (1) | Pan American World Airways (1) | **5.43** | 311.436 |
| AA | American Airlines Inc. | **6.11** | 6.557.758 |

**So sánh `JOIN` và `COGROUP` trong Apache Pig:**

| Tiêu chí | `JOIN A BY k, B BY k` | `COGROUP A BY k, B BY k` |
|---|---|---|
| Cấu trúc đầu ra | Phẳng (flat tuples): mỗi cặp bản ghi khớp `(a_i, b_j)` tạo thành 1 dòng (tích Đề-các theo từng khóa) | Lồng (nested bags): mỗi khóa duy nhất tạo **đúng 1 dòng** `(group: k, A: {bag_A}, B: {bag_B})` |
| Hành vi mặc định với khóa không khớp | Inner Join (loại bỏ khóa chỉ có ở 1 bên; phải ghi rõ `LEFT/RIGHT/FULL OUTER`) | Outer Cogroup mặc định (giữ mọi khóa ở cả 2 bên, bag rỗng `{}` nếu bên kia không có; dùng `INNER` để chỉ giữ khóa chung) |
| Trường hợp sử dụng | Ghép bảng danh mục 1–1 / N–1 (như thay mã hãng bằng tên hãng trong BT13) | Tổng hợp phức tạp trên 2 tập cùng khóa (ví dụ tính `COUNT(A)`, `SUM(B.x)` cùng lúc mà không cần nhân phẳng rồi `GROUP` lại) |

![Minh chứng BT13: Kết quả JOIN Bài 3 với carriers.csv và cấu trúc đầu ra COGROUP](bt13_1.png)

*Minh chứng BT13: Kết quả JOIN Bài 3 với carriers.csv và cấu trúc đầu ra COGROUP*

## 4. Nhận xét ngắn
- Toàn bộ 5 mã hãng đứng đầu Bài 3 đều ghép khớp 100% với tên chính thức từ `carriers.csv` (ví dụ `NW` → *Northwest Airlines Inc.*, `WN` → *Southwest Airlines Co.*, `AA` → *American Airlines Inc.*); riêng `ML (1)` (*Midway Airlines Inc.*) và `PA (1)` (*Pan American World Airways*) có hậu tố `(1)` trong bảng mã DOT do đã ngừng hoạt động/tái sử dụng mã.
