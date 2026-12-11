# Bài tập 4. Mười hãng có nhiều chuyến nhất

## 1. Yêu cầu
- Đếm số chuyến bay của từng hãng (`UniqueCarrier`), sắp xếp giảm dần và lấy 10 hãng đứng đầu.

## 2. Cách làm
- Chạy `BT04/bt04.pig`: `GROUP dataset BY UniqueCarrier`, `COUNT_STAR`, `ORDER BY NFlights DESC`, `LIMIT 10`, lưu vào `/user/hadoopuser/bt04_top10_carrier`.

## 3. Kết quả
| Hạng | Mã hãng (`UniqueCarrier`) | Số chuyến bay (`NFlights`) |
|---|---|---|
| 1 | DL | 7.884.309 |
| 2 | US | 7.295.919 |
| 3 | AA | 6.655.735 |
| 4 | UA | 5.938.506 |
| 5 | NW | 4.410.734 |
| 6 | WN | 4.231.882 |
| 7 | CO | 4.017.862 |
| 8 | TW | 2.421.955 |
| 9 | HP | 1.809.250 |
| 10 | AS | 994.764 |

![Minh chứng BT04: Top 10 hãng hàng không có nhiều chuyến bay nhất](bt04_1.png)

*Minh chứng BT04: Top 10 hãng hàng không có nhiều chuyến bay nhất*

## 4. Nhận xét ngắn
- Top 4 hãng truyền thống lớn nhất (**DL** Delta `7,88 triệu`, **US** USAir `7,30 triệu`, **AA** American `6,66 triệu`, **UA** United `5,94 triệu`) chiếm tới **~57.9%** tổng số chuyến bay nội địa Hoa Kỳ giai đoạn 1987–1996.
