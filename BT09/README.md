# Bài tập 9. Năm chuyến bay trễ nhiều nhất

## 1. Yêu cầu
- Tìm 5 chuyến bay có `ArrDelay` lớn nhất; hiển thị các cột `Year, Month, DayofMonth, UniqueCarrier, Origin, Dest, ArrDelay`.

## 2. Cách làm
- Chạy `BT09/bt09.pig`: lọc `ArrDelay IS NOT NULL`, chọn đúng 7 cột, `ORDER BY ArrDelay DESC`, `LIMIT 5`.

## 3. Kết quả
| Hạng | Ngày bay | Hãng | Tuyến (`Origin → Dest`) | ArrDelay (phút) | Tương đương (giờ) |
|---|---|---|---|---|---|
| 1 | 1990-12-06 | PA (1) | BOS → LGA | **1.438** | 24.0h |
| 2 | 1992-08-25 | AA | MSY → DFW | **1.433** | 23.9h |
| 3 | 1990-12-21 | AA | MCI → DFW | **1.421** | 23.7h |
| 4 | 1996-11-16 | NW | MEM → BTR | **1.416** | 23.6h |
| 5 | 1988-03-10 | AA | HDN → ORD | **1.394** | 23.2h |

![Minh chứng BT09: Top 5 chuyến bay có ArrDelay lớn nhất (1987–1996)](bt09_1.png)

*Minh chứng BT09: Top 5 chuyến bay có ArrDelay lớn nhất (1987–1996)*

## 4. Nhận xét ngắn
- Chuyến bay trễ nặng nhất trong suốt 10 năm là chuyến của **PA (1)** ngày `1990-12-06` (`BOS → LGA`) trễ tới **`1.438` phút (~24.0 giờ)**; cả 5 chuyến đứng đầu đều trễ trên 23 giờ (chủ yếu rơi vào mùa đông tháng 11–12 hoặc tháng 3, cần lưu ý có thể bao gồm cả sai lệch ghi nhận ngày/giờ trên hệ thống cũ).
