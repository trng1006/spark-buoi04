# Bài tập 3. Số chuyến bị hủy theo tháng

## 1. Yêu cầu
- Đếm số chuyến bay bị hủy (`Cancelled == '1'`) theo từng tháng (1–12), sắp xếp tăng dần theo tháng.

## 2. Cách làm
- Chạy `BT03/bt03.pig`: lọc `Cancelled == '1'`, ép `(int)Month AS MonthInt`, nhóm và đếm bằng `COUNT_STAR`, sắp xếp `ORDER BY Month ASC`.

## 3. Kết quả
| Tháng | Số chuyến bị hủy (`NCancelled`) |
|---|---|
| 1 | 118.068 |
| 2 | 81.749 |
| 3 | 79.531 |
| 4 | 28.771 |
| 5 | 29.284 |
| 6 | 30.722 |
| 7 | 34.705 |
| 8 | 35.146 |
| 9 | 33.633 |
| 10 | 43.285 |
| 11 | 45.179 |
| 12 | 79.765 |

![Minh chứng BT03: Số chuyến bị hủy theo từng tháng (1987–1996)](bt03_1.png)

*Minh chứng BT03: Số chuyến bị hủy theo từng tháng (1987–1996)*

## 4. Nhận xét ngắn
- **Tháng 1** có số chuyến bị hủy cao nhất (**118.068** chuyến), tiếp theo là tháng 2 (`81.749`), tháng 12 (`79.765`) và tháng 3 (`79.531`) — tập trung rõ rệt vào mùa đông/đầu xuân tại Bắc Mỹ.
- **Tháng 4** có số chuyến hủy ít nhất (**28.771** chuyến), thấp hơn tháng 1 hơn 4 lần.
