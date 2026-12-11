# Bài tập 7. Tổng quãng đường bay theo hãng

## 1. Yêu cầu
- Tính tổng quãng đường bay (`Distance`, ép kiểu `int`) của từng hãng hàng không, sắp xếp giảm dần và lấy 5 hãng đầu.

## 2. Cách làm
- Chạy `BT07/bt07.pig`: ép `(int)Distance AS Dist`, lọc `Dist IS NOT NULL` (loại các giá trị `NA`), tính `SUM(Dist)` theo `UniqueCarrier`, sắp xếp giảm dần và `LIMIT 5`.

## 3. Kết quả
| Hạng | Mã hãng | Tổng quãng đường (dặm) | Số chuyến có Distance | Quãng đường TB/chuyến (dặm) |
|---|---|---|---|---|
| 1 | AA | 5.547.694.472 | 6.602.267 | 840.3 |
| 2 | DL | 4.951.504.638 | 7.829.867 | 632.4 |
| 3 | UA | 4.915.176.282 | 5.931.255 | 828.7 |
| 4 | US | 3.652.941.933 | 7.284.227 | 501.5 |
| 5 | CO | 3.025.408.204 | 4.012.874 | 753.9 |

![Minh chứng BT07: Top 5 hãng có tổng quãng đường bay lớn nhất](bt07_1.png)

*Minh chứng BT07: Top 5 hãng có tổng quãng đường bay lớn nhất*

## 4. Nhận xét ngắn
- Dù **DL** có nhiều chuyến bay nhất ở BT04 (`7,88 triệu`), **American Airlines (`AA`)** mới là hãng đứng đầu về tổng quãng đường bay (**`5,55 tỷ dặm`**) nhờ quãng đường trung bình mỗi chuyến dài hơn (~840 dặm/chuyến so với 632 dặm của DL và 501 dặm của US).
- **United Airlines (`UA`)** có chặng bay trung bình dài nhất trong Top 5 (~829 dặm/chuyến), cho thấy mạng đường bay xuyên lục địa dày đặc.
