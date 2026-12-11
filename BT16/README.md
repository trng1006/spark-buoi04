# Bài tập 16. Tổng thời gian trễ theo năm

## 1. Yêu cầu
- Tính tổng `ArrDelay` dương theo từng năm 1987–1996 bằng Pig và vẽ biểu đồ đường bằng matplotlib (đơn vị trục tung là giờ).

## 2. Cách làm
- Chạy `BT16/bt16.pig` lọc `ArrDelay > 0`, tổng hợp theo `(int)Year`, quy đổi phút sang giờ (`/ 60`) và vẽ biểu đồ đường `bt16_2.png`.

## 3. Kết quả
| Năm | Tổng ArrDelay > 0 (phút) | Tổng ArrDelay (giờ) | Số chuyến trễ đến |
|---|---|---|---|
| 1987 | 15.150.106 | **252,501.8** | 808.193 |
| 1988 | 49.289.945 | **821,499.1** | 2.789.190 |
| 1989 | 55.867.230 | **931,120.5** | 2.832.734 |
| 1990 | 52.677.618 | **877,960.3** | 2.741.070 |
| 1991 | 42.442.367 | **707,372.8** | 2.450.901 |
| 1992 | 42.071.747 | **701,195.8** | 2.510.606 |
| 1993 | 44.179.567 | **736,326.1** | 2.470.101 |
| 1994 | 46.369.035 | **772,817.2** | 2.529.947 |
| 1995 | 54.604.785 | **910,079.8** | 2.659.870 |
| 1996 | 66.780.780 | **1,113,013.0** | 2.825.553 |

![Minh chứng BT16: Tổng thời gian trễ dương theo từng năm 1987–1996](bt16_1.png)

*Minh chứng BT16: Tổng thời gian trễ dương theo từng năm 1987–1996*

![Biểu đồ BT16: Biểu đồ đường tổng thời gian trễ đến theo năm (giờ)](bt16_2.png)

*Biểu đồ BT16: Biểu đồ đường tổng thời gian trễ đến theo năm (giờ)*

## 4. Nhận xét ngắn
- Giai đoạn đầy đủ 1988–1996, tổng thời gian trễ giảm xuống đáy vào năm **1991–1992** (~701–707 nghìn giờ) rồi tăng mạnh trở lại, đạt đỉnh năm **1996** (**`1,11 triệu giờ`** trễ dương — tương ứng năm có tổng chuyến và tỷ lệ trễ > 15 phút cao nhất giai đoạn).
- Lưu ý năm 1987 thấp (`252,5 nghìn giờ`) chỉ do dữ liệu bắt đầu từ tháng 10/1987.
