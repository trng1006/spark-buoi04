# Bài tập 5. Mười tuyến bay nhiều chuyến nhất

## 1. Yêu cầu
- Tìm 10 tuyến bay (cặp `Origin, Dest`) có số chuyến nhiều nhất (`GROUP dataset BY (Origin, Dest)`).

## 2. Cách làm
- Chạy `BT05/bt05.pig`: nhóm theo khóa ghép `(Origin, Dest)`, đếm `COUNT_STAR`, sắp xếp giảm dần và lấy 10 tuyến đứng đầu.

## 3. Kết quả
| Hạng | Sân bay đi (`Origin`) | Sân bay đến (`Dest`) | Số chuyến bay |
|---|---|---|---|
| 1 | SFO | LAX | 187.423 |
| 2 | LAX | SFO | 187.282 |
| 3 | LAX | PHX | 127.444 |
| 4 | PHX | LAX | 126.355 |
| 5 | LAX | LAS | 121.121 |
| 6 | LAS | LAX | 118.187 |
| 7 | ORD | MSP | 108.996 |
| 8 | MSP | ORD | 108.640 |
| 9 | PHX | LAS | 101.762 |
| 10 | HOU | DAL | 101.393 |

![Minh chứng BT05: Top 10 tuyến bay có nhiều chuyến nhất (1987–1996)](bt05_1.png)

*Minh chứng BT05: Top 10 tuyến bay có nhiều chuyến nhất (1987–1996)*

## 4. Nhận xét ngắn
- Cặp hành lang California **`SFO ↔ LAX`** dẫn đầu tuyệt đối cả hai chiều (`187.423` và `187.282` chuyến), tiếp theo là `LAX ↔ PHX`, `LAX ↔ LAS` và `ORD ↔ MSP`.
- Tính đối xứng giữa chiều đi và chiều về rất cao (chênh lệch < 1%), phản ánh quy luật khai thác khứ hồi cân bằng của các hãng hàng không.
