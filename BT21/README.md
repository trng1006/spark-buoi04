# Bài tập 21. Sân bay trễ nhất của mỗi hãng

## 1. Yêu cầu
- Với mỗi hãng hàng không, tìm sân bay xuất phát (`Origin`) có `ArrDelay` trung bình cao nhất (nhóm theo `(UniqueCarrier, Origin)`, sau đó nhóm lại theo `UniqueCarrier` và dùng `FOREACH` lồng `ORDER + LIMIT 1`).

## 2. Cách làm
- Chạy `BT21/bt21.pig` giữ kèm cột `NFlights` để phát hiện hiện tượng nhiễu do cỡ mẫu quá nhỏ ở các sân bay hiếm.

## 3. Kết quả
| Mã hãng | Sân bay trễ nhất (`Origin`) | ArrDelay TB (phút) | Số chuyến (`NFlights`) |
|---|---|---|---|
| AA | GJT | **88.5** | 2 |
| CO | PIR | **73.0** | 1 |
| PS | GEG | **38.14** | 170 |
| TW | HDN | **33.57** | 14 |
| EA | PSE | **33.1** | 60 |
| ML (1) | BDL | **30.52** | 172 |
| PA (1) | SEA | **29.27** | 310 |
| UA | ACV | **24.47** | 358 |
| NW | PSP | **22.97** | 32 |
| HP | MIA | **21.33** | 95 |
| AS | RDM | **18.93** | 126 |
| DL | EGE | **18.89** | 63 |
| PI | JFK | **17.29** | 6.903 |
| US | JFK | **14.41** | 17.800 |
| WN | PVD | **12.62** | 879 |

![Minh chứng BT21: Sân bay xuất phát có ArrDelay TB cao nhất của mỗi hãng](bt21_1.png)

*Minh chứng BT21: Sân bay xuất phát có ArrDelay TB cao nhất của mỗi hãng*

## 4. Nhận xét ngắn
- Các giá trị cực đại ở đầu bảng như `AA–GJT` (`88.5` phút) hay `CO–PIR` (`73.0` phút) chỉ có **2 chuyến và 1 chuyến** trong suốt 10 năm — minh họa kinh điển cho bài học thống kê: khi xếp hạng theo trung bình giữa các nhóm, cần hiển thị `NFlights` hoặc đặt ngưỡng tối thiểu (ví dụ `>= 100` chuyến) nếu muốn đánh giá các tuyến khai thác thường xuyên (như `US–JFK`: `14.41` phút trên `17.800` chuyến hay `PI–JFK`: `17.29` phút trên `6.903` chuyến).
