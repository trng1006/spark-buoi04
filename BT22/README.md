# Bài tập 22. Xu hướng trễ trên 15 phút theo năm

## 1. Yêu cầu
- Tính tỷ lệ chuyến bay có `ArrDelay > 15` phút theo từng năm (1987–1996), vẽ biểu đồ xu hướng; nêu rõ và giải thích cách chọn mẫu số, xử lý chuyến hủy và giá trị `ArrDelay` thiếu.

## 2. Cách làm
- Chạy `BT22/bt22.pig` tính song song **2 mẫu số** để đối chiếu định lượng:
  1. **Mẫu số chuẩn (`ValidFlights`):** Chỉ gồm các chuyến **không bị hủy** (`Cancelled != '1'`) **và** có `ArrDelay IS NOT NULL` (loại chuyến hủy và chuyến chuyển hướng không có giờ hạ cánh).
  2. **Mẫu số toàn bộ (`TotalAll`):** Gồm toàn bộ chuyến trong năm (kể cả hủy và thiếu `ArrDelay`).

## 3. Kết quả
| Năm | Tổng chuyến (`TotalAll`) | Mẫu số chuẩn (`ValidFlights`) | Số chuyến trễ > 15p | Tỷ lệ chuẩn (%) | Tỷ lệ / toàn bộ (%) |
|---|---|---|---|---|---|
| 1987 | 1.311.826 | 1.288.326 | 291.947 | **22.66%** | 22.26% |
| 1988 | 5.202.096 | 5.137.497 | 910.460 | **17.72%** | 17.5% |
| 1989 | 5.041.200 | 4.952.196 | 1.050.606 | **21.21%** | 20.84% |
| 1990 | 5.270.893 | 5.202.481 | 954.609 | **18.35%** | 18.11% |
| 1991 | 5.076.925 | 5.020.835 | 777.309 | **15.48%** | 15.31% |
| 1992 | 5.092.157 | 5.027.937 | 779.598 | **15.51%** | 15.31% |
| 1993 | 5.070.501 | 5.000.323 | 805.674 | **16.11%** | 15.89% |
| 1994 | 5.180.048 | 5.101.202 | 825.865 | **16.19%** | 15.94% |
| 1995 | 5.327.435 | 5.225.038 | 982.790 | **18.81%** | 18.45% |
| 1996 | 5.351.983 | 5.209.326 | 1.161.396 | **22.29%** | 21.7% |

![Minh chứng BT22: Bảng xu hướng tỷ lệ trễ > 15 phút theo năm (2 mẫu số)](bt22_1.png)

*Minh chứng BT22: Bảng xu hướng tỷ lệ trễ > 15 phút theo năm (2 mẫu số)*

![Biểu đồ BT22: Xu hướng tỷ lệ chuyến trễ > 15 phút giai đoạn 1987–1996](bt22_2.png)

*Biểu đồ BT22: Xu hướng tỷ lệ chuyến trễ > 15 phút giai đoạn 1987–1996*

## 4. Nhận xét ngắn
- Xu hướng tạo hình chữ U rõ nét: cao năm 1987 (`22.66%`, chỉ gồm quý IV mùa lễ), giảm về đáy giai đoạn **1991–1992 (`15.48%–15.51%`)**, rồi tăng liên tục lên **`22.29%`** vào năm 1996.
- **Ảnh hưởng của cách chọn mẫu số:** Đưa chuyến hủy/NA vào mẫu số (nhưng không đếm vào tử số vì `ArrDelay` là `null`) làm tỷ lệ trễ giảm giả tạo từ `0.17` đến `0.59` điểm % (năm 1996 giảm từ `22.29% → 21.70%` do năm 1996 có tỷ lệ NA/hủy cao nhất `2.665%`). Do đó phải luôn nêu tường minh quy ước mẫu số trong báo cáo.
