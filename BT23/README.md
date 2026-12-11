# Bài tập 23. Đánh giá chất lượng dữ liệu

## 1. Yêu cầu
- Đếm số bản ghi thiếu `ArrDelay` hoặc `DepDelay` và tỷ lệ % theo từng năm; phân tích ảnh hưởng tới Bài 1, 2, 5; so sánh trực tiếp 2 cách xử lý (loại bỏ vs thay bằng `0`) và giải thích vì sao thay bằng `0` gây sai lệch thống kê.

## 2. Cách làm
- Chạy `BT23/bt23.pig` đếm chi tiết từng loại thiếu theo năm và tính song song `AvgDropNull` vs `AvgFillZero` cho toàn bộ 15 hãng bay trên 47,92 triệu bản ghi.

## 3. Kết quả
**Phần 1: Số lượng và tỷ lệ bản ghi thiếu `ArrDelay` hoặc `DepDelay` (null sau ép kiểu) theo năm:**

| Năm | Tổng bản ghi | Thiếu `ArrDelay` | Thiếu `DepDelay` | Thiếu ít nhất 1 cột | Tỷ lệ NA (%) |
|---|---|---|---|---|---|
| 1987 | 1.311.826 | 23.500 | 19.685 | 23.500 | **1.791%** |
| 1988 | 5.202.096 | 64.599 | 50.163 | 64.599 | **1.242%** |
| 1989 | 5.041.200 | 89.004 | 74.165 | 89.004 | **1.766%** |
| 1990 | 5.270.893 | 68.412 | 52.458 | 68.412 | **1.298%** |
| 1991 | 5.076.925 | 56.090 | 43.505 | 56.090 | **1.105%** |
| 1992 | 5.092.157 | 64.220 | 52.836 | 64.220 | **1.261%** |
| 1993 | 5.070.501 | 70.178 | 59.845 | 70.178 | **1.384%** |
| 1994 | 5.180.048 | 78.846 | 66.740 | 78.846 | **1.522%** |
| 1995 | 5.327.435 | 102.397 | 91.905 | 102.397 | **1.922%** |
| 1996 | 5.351.983 | 142.657 | 128.536 | 142.657 | **2.665%** |

**Phần 2: So sánh kết quả Bài 3 (`AVG(ArrDelay)` theo hãng) giữa (a) Loại bỏ `null` và (b) Thay `null = 0`:**

| Hãng | Tổng dòng | Dòng hợp lệ | AVG (Loại bỏ `null`) | AVG (Thay `null = 0`) | Sai lệch (phút) |
|---|---|---|---|---|---|
| NW | 4.410.734 | 4.329.635 | **4.349** | 4.269 | -0.080 |
| ML (1) | 70.622 | 69.119 | **4.748** | 4.647 | -0.101 |
| WN | 4.231.882 | 4.192.832 | **4.913** | 4.867 | -0.046 |
| PA (1) | 316.167 | 311.436 | **5.434** | 5.353 | -0.081 |
| AA | 6.655.735 | 6.557.758 | **6.112** | 6.022 | -0.090 |
| HP | 1.809.250 | 1.788.339 | **6.467** | 6.392 | -0.075 |
| US | 7.295.919 | 7.157.674 | **6.543** | 6.419 | -0.124 |
| CO | 4.017.862 | 3.949.056 | **6.593** | 6.48 | -0.113 |
| TW | 2.421.955 | 2.373.529 | **7.023** | 6.883 | -0.140 |
| EA | 919.785 | 884.077 | **7.103** | 6.827 | -0.276 |
| UA | 5.938.506 | 5.831.589 | **7.476** | 7.341 | -0.135 |
| AS | 994.764 | 979.142 | **7.492** | 7.374 | -0.118 |
| DL | 7.884.309 | 7.796.473 | **8.241** | 8.149 | -0.092 |
| PS | 83.617 | 82.293 | **9.262** | 9.115 | -0.147 |
| PI | 873.957 | 862.209 | **10.464** | 10.324 | -0.140 |

![Minh chứng BT23: Tỷ lệ NA theo năm và đối chiếu AVG(ArrDelay) loại bỏ null vs thay bằng 0](bt23_1.png)

*Minh chứng BT23: Tỷ lệ NA theo năm và đối chiếu AVG(ArrDelay) loại bỏ null vs thay bằng 0*

## 4. Nhận xét ngắn
- Tỷ lệ NA dao động từ **1.105%** (1991) lên **2.665%** (1996); mọi bản ghi thiếu `DepDelay` đều thiếu `ArrDelay` (`MissAny == MissArr`, phần chênh `MissArr - MissDep` chính là các chuyến chuyển hướng `Diverted = 1`).
- **Vì sao thay `null = 0` làm sai lệch thống kê:** Các bản ghi thiếu `ArrDelay` thực chất là chuyến **bị hủy hoặc chuyển hướng** (trạng thái sự cố nghiêm trọng), KHÔNG phải chuyến bay đúng giờ (`0` phút). Khi thay `null = 0`, mẫu số bị thổi phồng thêm các số `0` giả tạo kéo `AVG(ArrDelay)` của **100% hãng tụt xuống** — đặc biệt méo nặng ở hãng có tỷ lệ hủy cao như **`EA` giảm mạnh tới `-0.276` phút** (`7.103 → 6.827`), tạo ra nghịch lý hãng hủy nhiều chuyến hơn lại có vẻ 'đúng giờ' hơn!
