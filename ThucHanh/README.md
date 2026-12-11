# Thực hành chính (Mục C) – Dựng Apache Pig 0.17.0 trên Hadoop 3.3.6 & Phân tích Bài 1–6

## 1. Yêu cầu
- Kiểm tra cụm Hadoop 3.3.6 (HDFS, YARN, JobHistory Server), cài đặt Apache Pig 0.17.0 trên `hadoop-master`, nạp đủ 10 năm Data Expo 2009 (`1987–1996.csv`) lên HDFS `/dataexpo/`.
- Thực hiện trọn bộ Bài 1–5 (Mục C.5), trực quan hóa bằng Python/matplotlib (Bài 6) và kiểm chứng các kỹ thuật Mục 6 (`-param`, `COUNT_STAR`, `DISTINCT`, `CROSS`, `JOIN`).

## 2. Cách làm
- Tải trực tiếp 10 tệp `.csv.bz2` từ Harvard Dataverse (`doi:10.7910/DVN/HG7NV7`), giải nén nạp lên HDFS `/dataexpo/{1987..1996}.csv`.
- Chạy kịch bản Pig Latin `ThucHanh/buoi04_bai1_5.pig` ở chế độ `-x mapreduce` (tối ưu Map-side Combiner bằng `0/1 + SUM` để tránh nghẽn RAM Reducer trên 47,9 triệu dòng) và vẽ đủ 5 biểu đồ matplotlib (Bài 1 và Bài 2–5 của Bài 6).

## 3. Kết quả
### C.1–C.4. Kiểm tra cụm Hadoop 3.3.6 + Apache Pig 0.17.0 & dữ liệu `/dataexpo`
- `hadoop-master`: chạy đủ 4 tiến trình `NameNode`, `SecondaryNameNode`, `ResourceManager`, `JobHistoryServer` (cổng `10020`/`19888`).
- `hadoop-slave1` & `hadoop-slave2`: đủ `2 Live DataNode` và `2 RUNNING NodeManager`.
- `pig -version`: `Apache Pig version 0.17.0 (r1797386)`.
- Dữ liệu trên HDFS `/dataexpo`: đủ **10 tệp CSV thật (1987–1996)** tổng dung lượng **~4,66 GB** (`47.925.064` bản ghi sau khi loại 10 dòng tiêu đề, trong đó `47.165.161` bản ghi có `ArrDelay` hợp lệ).

### Bài 1 & Bài 2 (Mục C.5): Tổng thời gian trễ dương theo tháng (`dataset` vs `valid`)
| Tháng | Tổng ArrDelay > 0 (phút) | Tổng ArrDelay (giờ) | Tổng DepDelay > 0 (phút) | Tổng DepDelay (giờ) |
|---|---|---|---|---|
| 1 | 46.982.783 | 783,046.4 | 37.562.556 | 626,042.6 |
| 2 | 39.074.476 | 651,241.3 | 31.175.203 | 519,586.7 |
| 3 | 40.945.999 | 682,433.3 | 32.736.539 | 545,609.0 |
| 4 | 32.029.718 | 533,828.6 | 24.208.294 | 403,471.6 |
| 5 | 32.651.317 | 544,188.6 | 24.086.346 | 401,439.1 |
| 6 | 38.844.369 | 647,406.2 | 29.848.175 | 497,469.6 |
| 7 | 39.170.233 | 652,837.2 | 30.533.979 | 508,899.7 |
| 8 | 38.811.166 | 646,852.8 | 30.315.608 | 505,260.1 |
| 9 | 28.537.201 | 475,620.0 | 20.863.302 | 347,721.7 |
| 10 | 36.638.843 | 610,647.4 | 27.166.828 | 452,780.5 |
| 11 | 39.418.192 | 656,969.9 | 30.272.752 | 504,545.9 |
| 12 | 56.328.883 | 938,814.7 | 46.718.854 | 778,647.6 |

- **Tháng trễ ít nhất (Bài 1):** **Tháng 9** (`28.537.201` phút ≈ `475.620` giờ ArrDelay; `20.863.302` phút ≈ `347.722` giờ DepDelay).
- **Tháng trễ lớn nhất (Bài 2, trên `valid`):** **Tháng 12** cả về ArrDelay (`56.328.883` phút) lẫn DepDelay (`46.079.027` phút).
- **So sánh chênh lệch Bài 1 (`dataset`) và Bài 2 (`valid`):** Ở tháng 12, tổng `ArrDelay` bằng nhau tuyệt đối (`56.328.883`), nhưng tổng `DepDelay` của Bài 1 lớn hơn Bài 2 đúng **`639.827` phút** (`46.718.854` vs `46.079.027`). Nguyên nhân: các chuyến **chuyển hướng (`Diverted = 1`)** đã cất cánh nên có `DepDelay > 0` nhưng không hạ cánh đúng sân bay đích nên `ArrDelay = NA`; Bài 2 lọc `valid` (đòi hỏi cả 2 trường đều khác null) đã loại mất các chuyến này khỏi tổng `DepDelay`.

### Bài 3: Top 5 hãng bay có `ArrDelay` trung bình thấp nhất
| Hạng | Mã hãng | ArrDelay TB (phút) | Số chuyến (`valid`) |
|---|---|---|---|
| 1 | NW | 4.35 | 4.329.635 |
| 2 | ML (1) | 4.75 | 69.119 |
| 3 | WN | 4.91 | 4.192.832 |
| 4 | PA (1) | 5.43 | 311.436 |
| 5 | AA | 6.11 | 6.557.758 |

### Bài 4: Top 10 sân bay xuất phát (`Origin`) có tổng `ArrDelay > 0` cao nhất
| Hạng | Sân bay (`Origin`) | Tổng ArrDelay > 0 (phút) | Tổng (giờ) | Số chuyến trễ |
|---|---|---|---|---|
| 1 | ORD | 31.553.782 | 525,896 | 1.328.900 |
| 2 | DFW | 26.823.564 | 447,059 | 1.272.289 |
| 3 | ATL | 24.309.484 | 405,158 | 1.288.744 |
| 4 | LAX | 15.076.321 | 251,272 | 798.774 |
| 5 | DEN | 14.869.843 | 247,831 | 679.069 |
| 6 | EWR | 14.767.055 | 246,118 | 548.707 |
| 7 | STL | 13.830.519 | 230,509 | 676.175 |
| 8 | SFO | 12.636.382 | 210,606 | 615.360 |
| 9 | DTW | 12.418.338 | 206,972 | 567.639 |
| 10 | PIT | 12.198.875 | 203,315 | 646.924 |

### Bài 5: Tỷ lệ chuyến bay bị trễ theo tháng (loại chuyến hủy `Cancelled == '1'`)
| Tháng | Số chuyến (loại hủy) | Tỷ lệ chuyến trễ (%) |
|---|---|---|
| 1 | 3.813.099 | 66.83% |
| 2 | 3.516.002 | 65.62% |
| 3 | 3.880.783 | 65.63% |
| 4 | 3.794.172 | 61.54% |
| 5 | 3.889.718 | 60.82% |
| 6 | 3.828.187 | 65.14% |
| 7 | 3.948.205 | 63.68% |
| 8 | 3.991.856 | 64.86% |
| 9 | 3.796.823 | 58.07% |
| 10 | 4.390.697 | 62.01% |
| 11 | 4.155.596 | 63.96% |
| 12 | 4.280.088 | 69.34% |

### Mục 6: Kiểm chứng các kỹ thuật Pig Latin (`-param`, `COUNT_STAR`, `DISTINCT`, `CROSS`, `JOIN`)
- **6.1 `-param YEAR=1990`:** Đọc `5.270.894` dòng (gồm tiêu đề) → kết quả `(1990, 5270893)`.
- **6.2 `COUNT_STAR` vs `COUNT(ArrDelay)`:** `all_rows = 47.925.064`, `has_arrdelay = 47.165.161` (chênh `759.903` bản ghi thiếu `ArrDelay`).
- **6.3 `DISTINCT` Origin theo hãng:** `CO` phủ rộng nhất (146 sân bay), tiếp theo `US` (145), `DL` (142), `AA` (140), `UA` (140).
- **6.4 `CROSS` tính thị phần (%):** `DL` dẫn đầu (16.45%), `US` (15.22%), `AA` (13.89%), `UA` (12.39%).
- **6.6 `JOIN` tỷ lệ trễ > 15 phút theo sân bay:** `ORD` cao nhất trong Top 10 hub lớn (22.51%), tiếp theo `PIT` (22.27%), `ATL` (22.02%), trong khi `PHX` thấp nhất (17.27%).

![Minh chứng cài đặt: jps 3 node, pig -version, dfsadmin -report, yarn node -list](thuchanh_setup.png)

*Minh chứng cài đặt: jps 3 node, pig -version, dfsadmin -report, yarn node -list*

![Web UI thật HDFS NameNode (:9870) xác nhận 2 Live DataNode](thuchanh_hdfs_overview.png)

*Web UI thật HDFS NameNode (:9870) xác nhận 2 Live DataNode*

![Web UI thật HDFS Explorer (:9870) hiển thị 10 tệp 1987–1996.csv trong /dataexpo](thuchanh_hdfs_dataexpo.png)

*Web UI thật HDFS Explorer (:9870) hiển thị 10 tệp 1987–1996.csv trong /dataexpo*

![Web UI thật MapReduce JobHistory Server (:19888) xác nhận các job Pig SUCCEEDED](thuchanh_jobhistory.png)

*Web UI thật MapReduce JobHistory Server (:19888) xác nhận các job Pig SUCCEEDED*

![Kết quả tổng hợp Bài 1–5 trên đủ 10 năm 1987–1996](thuchanh_bai1_5.png)

*Kết quả tổng hợp Bài 1–5 trên đủ 10 năm 1987–1996*

![Biểu đồ Bài 1: Tổng thời gian trễ dương theo tháng (giờ, 1987–1996)](thuchanh_bai1_chart.png)

*Biểu đồ Bài 1: Tổng thời gian trễ dương theo tháng (giờ, 1987–1996)*

![Biểu đồ Bài 2 (Bài 6): Tổng thời gian trễ trên tập valid theo tháng](thuchanh_bai2_chart.png)

*Biểu đồ Bài 2 (Bài 6): Tổng thời gian trễ trên tập valid theo tháng*

![Biểu đồ Bài 3 (Bài 6): Top 5 hãng có ArrDelay trung bình thấp nhất](thuchanh_bai3_chart.png)

*Biểu đồ Bài 3 (Bài 6): Top 5 hãng có ArrDelay trung bình thấp nhất*

![Biểu đồ Bài 4 (Bài 6): Top 10 sân bay xuất phát có tổng ArrDelay cao nhất](thuchanh_bai4_chart.png)

*Biểu đồ Bài 4 (Bài 6): Top 10 sân bay xuất phát có tổng ArrDelay cao nhất*

![Biểu đồ Bài 5 (Bài 6): Tỷ lệ chuyến bay bị trễ theo tháng (%)](thuchanh_bai5_chart.png)

*Biểu đồ Bài 5 (Bài 6): Tỷ lệ chuyến bay bị trễ theo tháng (%)*

![Minh chứng Mục 6: -param YEAR=1990, COUNT_STAR, DISTINCT, CROSS và JOIN](thuchanh_muc6.png)

*Minh chứng Mục 6: -param YEAR=1990, COUNT_STAR, DISTINCT, CROSS và JOIN*

## 4. Nhận xét ngắn
- Toàn bộ quy trình HDFS → Pig Latin → YARN MapReduce → JobHistory Server → Python matplotlib vận hành đồng nhất trên 47,92 triệu bản ghi thật.
- Mùa đông (tháng 12 và tháng 1) có cả tổng phút trễ lẫn tỷ lệ chuyến trễ cao nhất (69.34% ở tháng 12), còn tháng 9 là tháng vận hành ổn định nhất (58.07% trễ, tổng trễ thấp nhất).
