# Bài tập 14. Phân loại mức độ trễ

## 1. Yêu cầu
- Thêm cột `Level` (`DungGio`: `ArrDelay <= 0`, `TreNhe`: `1..15` phút, `TreNang`: `> 15` phút), tính số chuyến và tỷ lệ % ở mỗi mức theo từng hãng, lưu CSV (`BT14/bt14_level_carrier.csv`) và vẽ biểu đồ cột chồng bằng Python.

## 2. Cách làm
- Chạy `BT14/bt14.pig` (lọc `ArrDelay IS NOT NULL` trước khi phân loại để tránh rơi giá trị `null` vào nhánh `TreNang`!), tổng hợp bằng 0/1 + `SUM` và vẽ biểu đồ cột chồng 100% (`bt14_2.png`).

## 3. Kết quả
| Mã hãng | Tổng chuyến hợp lệ | Đúng giờ (%) | Trễ nhẹ 1–15p (%) | Trễ nặng >15p (%) |
|---|---|---|---|---|
| DL | 7.796.473 | 39.25% (3.060.493) | 40.85% (3.185.163) | **19.89%** (1.550.817) |
| US | 7.157.674 | 46.38% (3.319.864) | 35.52% (2.542.615) | **18.1%** (1.295.195) |
| AA | 6.557.758 | 50.55% (3.315.133) | 31.72% (2.080.425) | **17.72%** (1.162.200) |
| UA | 5.831.589 | 49.1% (2.863.367) | 30.76% (1.794.035) | **20.13%** (1.174.187) |
| NW | 4.329.635 | 54.59% (2.363.586) | 29.77% (1.288.913) | **15.64%** (677.136) |
| WN | 4.192.832 | 56.45% (2.366.655) | 29.94% (1.255.234) | **13.62%** (570.943) |
| CO | 3.949.056 | 50.09% (1.978.078) | 31.08% (1.227.294) | **18.83%** (743.684) |
| TW | 2.373.529 | 48.0% (1.139.216) | 31.98% (759.094) | **20.02%** (475.219) |
| HP | 1.788.339 | 43.05% (769.909) | 41.52% (742.537) | **15.43%** (275.893) |
| AS | 979.142 | 40.7% (398.535) | 41.67% (407.977) | **17.63%** (172.630) |
| EA | 884.077 | 51.86% (458.443) | 30.46% (269.310) | **17.68%** (156.324) |
| PI | 862.209 | 32.26% (278.118) | 44.37% (382.578) | **23.37%** (201.513) |
| PA (1) | 311.436 | 51.9% (161.631) | 29.66% (92.369) | **18.44%** (57.436) |
| PS | 82.293 | 41.78% (34.380) | 36.61% (30.124) | **21.62%** (17.789) |
| ML (1) | 69.119 | 57.28% (39.588) | 29.29% (20.243) | **13.44%** (9.288) |

![Minh chứng BT14: Bảng phân loại mức độ trễ theo từng hãng](bt14_1.png)

*Minh chứng BT14: Bảng phân loại mức độ trễ theo từng hãng*

![Biểu đồ BT14: Biểu đồ cột chồng tỷ lệ Đúng giờ / Trễ nhẹ / Trễ nặng theo hãng](bt14_2.png)

*Biểu đồ BT14: Biểu đồ cột chồng tỷ lệ Đúng giờ / Trễ nhẹ / Trễ nặng theo hãng*

## 4. Nhận xét ngắn
- Tỷ lệ đúng giờ (`ArrDelay <= 0`) giữa các hãng dao động đáng kể; nhóm hãng có tỷ lệ `TreNang (>15p)` thấp nhất khớp chặt với thứ hạng `ArrDelay` trung bình thấp nhất ở Bài 3 (`NW`, `WN`).
- Lọc `ArrDelay IS NOT NULL` trước toán tử điều kiện 3 nhánh là bước bắt buộc vì trong Pig `null <= 0` và `null <= 15` đều trả về false.
