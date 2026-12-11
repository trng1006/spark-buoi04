# Bài tập 2. Số chuyến bay theo năm

## 1. Yêu cầu
- Đếm tổng số chuyến bay mỗi năm từ 1987 đến 1996 (`GROUP BY Year`, `COUNT_STAR`), sắp xếp tăng dần theo năm và `STORE` vào `/user/hadoopuser/q_year_count`.

## 2. Cách làm
- Chạy `BT02/bt02.pig` (ép `(int)Year AS YearInt` trước khi `GROUP` và `ORDER BY Year ASC`), lưu bằng `PigStorage(',')` và đọc lại bằng `hdfs dfs -cat /user/hadoopuser/q_year_count/part-*`.

## 3. Kết quả
| Năm | Số chuyến bay (`NFlights`) |
|---|---|
| 1987 | 1.311.826 |
| 1988 | 5.202.096 |
| 1989 | 5.041.200 |
| 1990 | 5.270.893 |
| 1991 | 5.076.925 |
| 1992 | 5.092.157 |
| 1993 | 5.070.501 |
| 1994 | 5.180.048 |
| 1995 | 5.327.435 |
| 1996 | 5.351.983 |
| **Tổng 10 năm** | **47.925.064** |

![Minh chứng BT02: Kết quả q_year_count trên HDFS cho 10 năm 1987–1996](bt02_1.png)

*Minh chứng BT02: Kết quả q_year_count trên HDFS cho 10 năm 1987–1996*

## 4. Nhận xét ngắn
- Năm **1987** chỉ có `1.311.826` chuyến (khoảng 1/4 các năm còn lại) vì Cục Thống kê Giao thông Hoa Kỳ (BTS) chỉ bắt đầu ghi nhận bộ dữ liệu đúng giờ từ **tháng 10/1987** (3 tháng cuối năm).
- Giai đoạn 1988–1996, quy mô hàng không ổn định trên 5 triệu chuyến/năm và đạt đỉnh giai đoạn vào năm **1996** (`5.351.983` chuyến).
