# Bài tập 18. Mười sân bay đến đông nhất

## 1. Yêu cầu
- Tìm 10 sân bay đến (`Dest`) có nhiều chuyến hạ cánh nhất và vẽ biểu đồ cột ngang.

## 2. Cách làm
- Chạy `BT18/bt18.pig` nhóm theo `Dest`, đếm `COUNT_STAR`, lấy Top 10 giảm dần và vẽ biểu đồ cột ngang `bt18_2.png`.

## 3. Kết quả
| Hạng | Sân bay đến (`Dest`) | Số chuyến hạ cánh (`NArrivals`) |
|---|---|---|
| 1 | ORD | 2.601.062 |
| 2 | DFW | 2.299.664 |
| 3 | ATL | 2.128.147 |
| 4 | LAX | 1.528.116 |
| 5 | DEN | 1.342.949 |
| 6 | STL | 1.306.807 |
| 7 | PHX | 1.294.711 |
| 8 | DTW | 1.200.462 |
| 9 | SFO | 1.162.399 |
| 10 | PIT | 1.138.255 |

![Minh chứng BT18: Top 10 sân bay đến đông nhất (1987–1996)](bt18_1.png)

*Minh chứng BT18: Top 10 sân bay đến đông nhất (1987–1996)*

![Biểu đồ BT18: Biểu đồ cột ngang Top 10 sân bay đến đông nhất](bt18_2.png)

*Biểu đồ BT18: Biểu đồ cột ngang Top 10 sân bay đến đông nhất*

## 4. Nhận xét ngắn
- Ba siêu cảng trung chuyển **`ORD`** (Chicago O'Hare), **`DFW`** (Dallas/Fort Worth) và **`ATL`** (Atlanta) dẫn đầu tuyệt đối cả về lưu lượng hạ cánh lẫn tổng phút trễ ở Bài 4 — xác nhận nhận xét rằng tổng thời gian trễ phụ thuộc rất mạnh vào quy mô lưu lượng của sân bay.
