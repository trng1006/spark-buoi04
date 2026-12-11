# Bài tập 11. Tỷ lệ hủy chuyến theo hãng

## 1. Yêu cầu
- Tính tỷ lệ chuyến bay bị hủy (`Cancelled == '1'`) theo từng hãng, chỉ xét các hãng có tối thiểu `10.000` chuyến, sắp xếp giảm dần theo tỷ lệ hủy.

## 2. Cách làm
- Chạy `BT11/bt11.pig`: mã hóa `IsCancel = (Cancelled == '1' ? 1 : 0)`, nhóm theo `UniqueCarrier`, dùng `SUM` + `COUNT_STAR` (bật Map-side Combiner), lọc `TotalFlights >= 10000L` và sắp xếp giảm dần theo `CancelPct`.

## 3. Kết quả
| Hạng | Mã hãng | Tổng số chuyến | Số chuyến hủy | Tỷ lệ hủy (%) |
|---|---|---|---|---|
| 1 | EA | 919.785 | 28.702 | **3.1205%** |
| 2 | ML (1) | 70.622 | 1.342 | **1.9003%** |
| 3 | TW | 2.421.955 | 40.730 | **1.6817%** |
| 4 | US | 7.295.919 | 122.448 | **1.6783%** |
| 5 | NW | 4.410.734 | 69.203 | **1.569%** |
| 6 | UA | 5.938.506 | 90.822 | **1.5294%** |
| 7 | CO | 4.017.862 | 55.900 | **1.3913%** |
| 8 | PS | 83.617 | 1.151 | **1.3765%** |
| 9 | AA | 6.655.735 | 78.535 | **1.18%** |
| 10 | AS | 994.764 | 11.376 | **1.1436%** |
| 11 | PA (1) | 316.167 | 3.521 | **1.1137%** |
| 12 | PI | 873.957 | 8.910 | **1.0195%** |
| 13 | DL | 7.884.309 | 77.091 | **0.9778%** |
| 14 | HP | 1.809.250 | 17.621 | **0.9739%** |
| 15 | WN | 4.231.882 | 32.486 | **0.7676%** |

![Minh chứng BT11: Tỷ lệ hủy chuyến theo hãng (>= 10.000 chuyến)](bt11_1.png)

*Minh chứng BT11: Tỷ lệ hủy chuyến theo hãng (>= 10.000 chuyến)*

## 4. Nhận xét ngắn
- Toàn bộ các hãng trong giai đoạn 1987–1996 đều vượt ngưỡng 10.000 chuyến (hãng nhỏ nhất `ML (1)` có `70.622` chuyến). Hãng có tỷ lệ hủy cao nhất đứng đầu bảng (như `EA` — Eastern Air Lines giai đoạn khủng hoảng/đình công cuối thập niên 1980–1991), trong khi `WN` (Southwest) duy trì tỷ lệ hủy rất thấp nhờ đội bay đồng nhất và mạng bay điểm–điểm.
