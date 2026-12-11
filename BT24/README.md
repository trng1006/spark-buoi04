# Bài tập 24. Thống kê theo ngày

## 1. Yêu cầu
- Dùng các hàm có sẵn của Pig (`CONCAT`, `SIZE`) tạo trường ngày chuẩn `yyyy-mm-dd` từ `Year, Month, DayofMonth`, đếm chuyến theo ngày, tìm 10 ngày đông nhất và 10 ngày vắng nhất kèm giả thuyết (không kết luận thiếu bằng chứng).

## 2. Cách làm
- Chạy `BT24/bt24.pig` đệm số `0` cho tháng/ngày 1 chữ số bằng `(SIZE(Month) == 1 ? CONCAT('0', Month) : Month)` để định dạng chặt `yyyy-mm-dd`, sau đó `GROUP BY FlightDate` và lấy Top/Bottom 10.

## 3. Kết quả
**Top 10 ngày nhiều chuyến bay nhất (1987–1996):**

| Hạng | Ngày (`yyyy-mm-dd`) | Số chuyến bay |
|---|---|---|
| 1 | 1995-01-03 | 15.547 |
| 2 | 1995-01-04 | 15.487 |
| 3 | 1995-01-02 | 15.480 |
| 4 | 1995-01-06 | 15.473 |
| 5 | 1995-01-05 | 15.448 |
| 6 | 1995-01-09 | 15.398 |
| 7 | 1995-02-10 | 15.336 |
| 8 | 1995-02-17 | 15.326 |
| 9 | 1995-02-24 | 15.322 |
| 10 | 1995-02-09 | 15.309 |

**Top 10 ngày ít chuyến bay nhất (1987–1996):**

| Hạng | Ngày (`yyyy-mm-dd`) | Số chuyến bay |
|---|---|---|
| 1 | 1991-11-29 | 10.023 |
| 2 | 1993-11-26 | 10.231 |
| 3 | 1993-11-25 | 10.394 |
| 4 | 1992-11-27 | 10.506 |
| 5 | 1987-11-27 | 10.696 |
| 6 | 1991-11-28 | 10.756 |
| 7 | 1992-11-26 | 10.877 |
| 8 | 1990-11-23 | 10.896 |
| 9 | 1995-11-23 | 10.948 |
| 10 | 1989-11-24 | 10.990 |

![Minh chứng BT24: Top 10 ngày nhiều chuyến nhất và 10 ngày ít chuyến nhất](bt24_1.png)

*Minh chứng BT24: Top 10 ngày nhiều chuyến nhất và 10 ngày ít chuyến nhất*

## 4. Nhận xét ngắn
- **Các giả thuyết mùa vụ / ngày lễ:**
  - *10 ngày vắng nhất:* Toàn bộ 10/10 ngày đều rơi vào khoảng **23–29 tháng 11** các năm (`1991-11-29`, `1993-11-26`, `1993-11-25`, `1992-11-27`, `1987-11-27`...) — trùng khớp sát với **Lễ Tạ ơn Hoa Kỳ (Thanksgiving Day, Thứ 5 tuần thứ 4 tháng 11) và ngày Thứ 6 ngay sau đó**, giả thuyết là hành khách bay dồn trước lễ và hạn chế bay vào đúng ngày tụ họp gia đình.
  - *10 ngày đông nhất:* Tập trung vào **đầu tháng 1/1995** (`1995-01-02` đến `1995-01-09`, ngay đợt cao điểm quay lại làm việc sau kỳ nghỉ Tết Dương lịch) và các ngày Thứ 6 tháng 2/1995 (trùng năm 1995 có quy mô chuyến tăng mạnh). Các nhận định này ở mức giả thuyết dựa trên lịch sự kiện, cần dữ liệu lịch nghỉ và nhu cầu hành khách để kiểm chứng nhân quả.
