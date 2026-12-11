# Bài tập 19. Độ trễ khởi hành theo giờ

## 1. Yêu cầu
- Tính `DepDelay` trung bình theo giờ khởi hành dự kiến (`Hour = (int)CRSDepTime / 100`, 0–23), vẽ biểu đồ đường và nhận xét khung giờ trễ nhiều nhất.

## 2. Cách làm
- Chạy `BT19/bt19.pig` ép `(int)CRSDepTime`, lọc `IS NOT NULL` và `Hour` trong `0..23`, tính `ROUND_TO(AVG(DepDelay), 2)` và vẽ biểu đồ đường `bt19_2.png`.

## 3. Kết quả
| Giờ (0–23h) | DepDelay TB (phút) | Số chuyến |
|---|---|---|
| 00:00 | **10.04** | 339.638 |
| 01:00 | **5.97** | 128.195 |
| 02:00 | **1.22** | 19.967 |
| 03:00 | **1.94** | 7.294 |
| 04:00 | **1.81** | 8.406 |
| 05:00 | **1.73** | 107.717 |
| 06:00 | **2.54** | 2.319.205 |
| 07:00 | **3.19** | 3.532.748 |
| 08:00 | **4.52** | 3.579.850 |
| 09:00 | **5.19** | 3.097.525 |
| 10:00 | **5.44** | 2.653.062 |
| 11:00 | **6.1** | 2.885.121 |
| 12:00 | **6.45** | 3.156.533 |
| 13:00 | **6.77** | 3.209.115 |
| 14:00 | **7.19** | 2.692.835 |
| 15:00 | **8.07** | 2.827.218 |
| 16:00 | **8.74** | 2.982.674 |
| 17:00 | **9.74** | 3.234.472 |
| 18:00 | **10.57** | 3.139.670 |
| 19:00 | **11.08** | 2.538.857 |
| 20:00 | **11.44** | 2.379.277 |
| 21:00 | **10.36** | 1.476.942 |
| 22:00 | **9.13** | 612.064 |
| 23:00 | **7.15** | 356.819 |

![Minh chứng BT19: DepDelay trung bình theo khung giờ khởi hành dự kiến 0–23h](bt19_1.png)

*Minh chứng BT19: DepDelay trung bình theo khung giờ khởi hành dự kiến 0–23h*

![Biểu đồ BT19: Biểu đồ đường độ trễ khởi hành trung bình theo giờ trong ngày](bt19_2.png)

*Biểu đồ BT19: Biểu đồ đường độ trễ khởi hành trung bình theo giờ trong ngày*

## 4. Nhận xét ngắn
- Độ trễ khởi hành trung bình đạt mức thấp nhất vào sáng sớm (**02:00**, `1.22` phút) khi máy bay đã đậu sẵn qua đêm, sau đó **tăng lũy tiến đều suốt cả ngày** do hiệu ứng dây chuyền trễ máy bay (*late aircraft propagation*) và đạt đỉnh vào khung giờ tối muộn (**20:00**, `11.44` phút).
