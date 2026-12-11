# Bài tập 17. Tháng có tỷ lệ hủy chuyến cao nhất

## 1. Yêu cầu
- Tìm tháng có tỷ lệ chuyến bay bị hủy cao nhất, trình bày bảng 12 tháng và vẽ biểu đồ cột.

## 2. Cách làm
- Chạy `BT17/bt17.pig` tính `100.0 * SUM(IsCancel) / COUNT_STAR` cho từng tháng 1–12 và vẽ biểu đồ cột `bt17_2.png`.

## 3. Kết quả
| Tháng | Tổng số chuyến | Số chuyến bị hủy | Tỷ lệ hủy (%) |
|---|---|---|---|
| 1 | 3.931.167 | 118.068 | **3.0034%** |
| 2 | 3.597.751 | 81.749 | **2.2722%** |
| 3 | 3.960.314 | 79.531 | **2.0082%** |
| 4 | 3.822.943 | 28.771 | **0.7526%** |
| 5 | 3.919.002 | 29.284 | **0.7472%** |
| 6 | 3.858.909 | 30.722 | **0.7961%** |
| 7 | 3.982.910 | 34.705 | **0.8713%** |
| 8 | 4.027.002 | 35.146 | **0.8728%** |
| 9 | 3.830.456 | 33.633 | **0.878%** |
| 10 | 4.433.982 | 43.285 | **0.9762%** |
| 11 | 4.200.775 | 45.179 | **1.0755%** |
| 12 | 4.359.853 | 79.765 | **1.8295%** |

![Minh chứng BT17: Bảng tỷ lệ hủy chuyến 12 tháng (1987–1996)](bt17_1.png)

*Minh chứng BT17: Bảng tỷ lệ hủy chuyến 12 tháng (1987–1996)*

![Biểu đồ BT17: Biểu đồ cột tỷ lệ hủy chuyến theo tháng (%)](bt17_2.png)

*Biểu đồ BT17: Biểu đồ cột tỷ lệ hủy chuyến theo tháng (%)*

## 4. Nhận xét ngắn
- **Tháng 1** có tỷ lệ hủy chuyến cao nhất (**3.0034%**), theo sau là tháng 2 và tháng 3; giai đoạn tháng 4–9 duy trì rất ổn định dưới 1% — khớp hoàn toàn với phân tích số chuyến hủy tuyệt đối ở BT03.
