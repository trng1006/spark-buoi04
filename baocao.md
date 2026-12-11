# BÁO CÁO THỰC HÀNH BUỔI 04

**Họ và tên:** Trần Bảo Nguyên — **MSSV:** `2001230587`

**Chủ đề:** Phân tích dữ liệu lớn với Apache Pig 0.17.0 trên cụm Hadoop 3.3.6 (HDFS, YARN, MapReduce, JobHistory Server) & Đối chiếu PySpark 3.5.3

**Cấu trúc nộp bài:** `2001230587_TranBaoNguyen_Buoi04/` (gồm `ThucHanh/` [Bài 1–6 + biểu đồ], đầy đủ `BT01/`..`BT25/`, ảnh minh chứng thật, `baocao.md` và `baocao.docx`)

**Môi trường kiểm chứng thực tế:** Cụm 3 máy Ubuntu 22.04 (`hadoop-master`, `hadoop-slave1`, `hadoop-slave2`), OpenJDK 8, Apache Hadoop `3.3.6`, Apache Pig `0.17.0`, Apache Spark `3.5.3`, bộ dữ liệu thật Data Expo 2009 từ Harvard Dataverse (`1987–1996.csv` — **47.925.064** bản ghi, ~4,66 GB trên HDFS, bổ sung `2004.csv`, `2008.csv` cho BT12 và `carriers.csv` cho BT13) chạy thực nghiệm trên GitHub Actions (`trng1006/spark-buoi04`).

---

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

![Minh chứng cài đặt: jps 3 node, pig -version, dfsadmin -report, yarn node -list](ThucHanh/thuchanh_setup.png)

*Minh chứng cài đặt: jps 3 node, pig -version, dfsadmin -report, yarn node -list*

![Web UI thật HDFS NameNode (:9870) xác nhận 2 Live DataNode](ThucHanh/thuchanh_hdfs_overview.png)

*Web UI thật HDFS NameNode (:9870) xác nhận 2 Live DataNode*

![Web UI thật HDFS Explorer (:9870) hiển thị 10 tệp 1987–1996.csv trong /dataexpo](ThucHanh/thuchanh_hdfs_dataexpo.png)

*Web UI thật HDFS Explorer (:9870) hiển thị 10 tệp 1987–1996.csv trong /dataexpo*

![Web UI thật MapReduce JobHistory Server (:19888) xác nhận các job Pig SUCCEEDED](ThucHanh/thuchanh_jobhistory.png)

*Web UI thật MapReduce JobHistory Server (:19888) xác nhận các job Pig SUCCEEDED*

![Kết quả tổng hợp Bài 1–5 trên đủ 10 năm 1987–1996](ThucHanh/thuchanh_bai1_5.png)

*Kết quả tổng hợp Bài 1–5 trên đủ 10 năm 1987–1996*

![Biểu đồ Bài 1: Tổng thời gian trễ dương theo tháng (giờ, 1987–1996)](ThucHanh/thuchanh_bai1_chart.png)

*Biểu đồ Bài 1: Tổng thời gian trễ dương theo tháng (giờ, 1987–1996)*

![Biểu đồ Bài 2 (Bài 6): Tổng thời gian trễ trên tập valid theo tháng](ThucHanh/thuchanh_bai2_chart.png)

*Biểu đồ Bài 2 (Bài 6): Tổng thời gian trễ trên tập valid theo tháng*

![Biểu đồ Bài 3 (Bài 6): Top 5 hãng có ArrDelay trung bình thấp nhất](ThucHanh/thuchanh_bai3_chart.png)

*Biểu đồ Bài 3 (Bài 6): Top 5 hãng có ArrDelay trung bình thấp nhất*

![Biểu đồ Bài 4 (Bài 6): Top 10 sân bay xuất phát có tổng ArrDelay cao nhất](ThucHanh/thuchanh_bai4_chart.png)

*Biểu đồ Bài 4 (Bài 6): Top 10 sân bay xuất phát có tổng ArrDelay cao nhất*

![Biểu đồ Bài 5 (Bài 6): Tỷ lệ chuyến bay bị trễ theo tháng (%)](ThucHanh/thuchanh_bai5_chart.png)

*Biểu đồ Bài 5 (Bài 6): Tỷ lệ chuyến bay bị trễ theo tháng (%)*

![Minh chứng Mục 6: -param YEAR=1990, COUNT_STAR, DISTINCT, CROSS và JOIN](ThucHanh/thuchanh_muc6.png)

*Minh chứng Mục 6: -param YEAR=1990, COUNT_STAR, DISTINCT, CROSS và JOIN*

## 4. Nhận xét ngắn
- Toàn bộ quy trình HDFS → Pig Latin → YARN MapReduce → JobHistory Server → Python matplotlib vận hành đồng nhất trên 47,92 triệu bản ghi thật.
- Mùa đông (tháng 12 và tháng 1) có cả tổng phút trễ lẫn tỷ lệ chuyến trễ cao nhất (69.34% ở tháng 12), còn tháng 9 là tháng vận hành ổn định nhất (58.07% trễ, tổng trễ thấp nhất).

---

# Bài tập 1. Xem lược đồ và dữ liệu đầu tiên

## 1. Yêu cầu
- Nạp tệp `1987.csv` ở chế độ `local`, dùng `DESCRIBE` xem lược đồ 29 trường, dùng `LIMIT 10; DUMP` xem 10 bản ghi đầu tiên; xác định bản ghi đầu tiên có phải dòng tiêu đề không và nêu cách loại bỏ.

## 2. Cách làm
- Chạy `pig -x local BT01/bt01.pig` nạp `/home/hadoopuser/Desktop/1987.csv` qua `PigStorage(',')`, gọi `DESCRIBE dataset_raw`, `DUMP sample_raw` (10 dòng đầu), sau đó lọc bỏ dòng tiêu đề bằng `dataset = FILTER dataset_raw BY Year != 'Year';` và kiểm chứng 5 bản ghi sạch đầu tiên.

## 3. Kết quả
- **`DESCRIBE dataset_raw`:** Xác nhận đúng lược đồ **29 trường** (`Year:chararray`, `Month:chararray`, ..., `ArrDelay:int`, `DepDelay:int`, ..., `LateAircraftDelay:chararray`).
- **Bản ghi đầu tiên của `DUMP sample_raw`:** Chính là **dòng tiêu đề** `(Year,Month,DayofMonth,DayOfWeek,...,ArrDelay=null,DepDelay=null,...)` — trong đó các cột khai báo kiểu `int` (`ArrDelay`, `DepDelay`, `WeatherDelay`) bị Pig ép kiểu thất bại từ chữ sang `null` (trống giữa hai dấu phẩy).
- **Cách loại bỏ:** Dùng `dataset = FILTER dataset_raw BY Year != 'Year';` ngay sau `LOAD` (loại cùng lúc cả 10 dòng tiêu đề khi nạp 10 tệp 1987–1996).

![Minh chứng BT01: Kết quả DESCRIBE, DUMP 10 dòng đầu (có dòng tiêu đề) và 5 dòng sau khi lọc](BT01/bt01_1.png)

*Minh chứng BT01: Kết quả DESCRIBE, DUMP 10 dòng đầu (có dòng tiêu đề) và 5 dòng sau khi lọc*

## 4. Nhận xét ngắn
- Kiểm tra trên 1 tệp bằng `pig -x local` và `LIMIT 10` giúp phát hiện ngay dòng tiêu đề và các giá trị `NA` trước khi chạy MapReduce trên 47,9 triệu dòng, tránh sinh ra nhóm rác `Year` hoặc `null` trong các phép `GROUP BY` về sau.

---

# Bài tập 2. Số chuyến bay theo năm

## 1. Yêu cầu
- Đếm tổng số chuyến bay mỗi năm từ 1987 đến 1996 (`GROUP BY Year`, `COUNT_STAR`), sắp xếp tăng dần theo năm và `STORE` vào `/user/hadoopuser/q_year_count`.

## 2. Cách làm
- Chạy `BT02/bt02.pig` (ép `(int)Year AS YearInt` trước khi `GROUP` và `ORDER BY Year ASC`), lưu bằng `PigStorage(',')` và đọc lại bằng `hdfs dfs -cat /user/hadoopuser/q_year_count/part-*`.

## 3. Kết quả
| Năm | Số chuyến bay (`NFlights`) |
|---|---|
| 1987 | 1.311.826 |
| 1988 | 5.202.096 |
| 1989 | 5.041.200 |
| 1990 | 5.270.893 |
| 1991 | 5.076.925 |
| 1992 | 5.092.157 |
| 1993 | 5.070.501 |
| 1994 | 5.180.048 |
| 1995 | 5.327.435 |
| 1996 | 5.351.983 |
| **Tổng 10 năm** | **47.925.064** |

![Minh chứng BT02: Kết quả q_year_count trên HDFS cho 10 năm 1987–1996](BT02/bt02_1.png)

*Minh chứng BT02: Kết quả q_year_count trên HDFS cho 10 năm 1987–1996*

## 4. Nhận xét ngắn
- Năm **1987** chỉ có `1.311.826` chuyến (khoảng 1/4 các năm còn lại) vì Cục Thống kê Giao thông Hoa Kỳ (BTS) chỉ bắt đầu ghi nhận bộ dữ liệu đúng giờ từ **tháng 10/1987** (3 tháng cuối năm).
- Giai đoạn 1988–1996, quy mô hàng không ổn định trên 5 triệu chuyến/năm và đạt đỉnh giai đoạn vào năm **1996** (`5.351.983` chuyến).

---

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

![Minh chứng BT03: Số chuyến bị hủy theo từng tháng (1987–1996)](BT03/bt03_1.png)

*Minh chứng BT03: Số chuyến bị hủy theo từng tháng (1987–1996)*

## 4. Nhận xét ngắn
- **Tháng 1** có số chuyến bị hủy cao nhất (**118.068** chuyến), tiếp theo là tháng 2 (`81.749`), tháng 12 (`79.765`) và tháng 3 (`79.531`) — tập trung rõ rệt vào mùa đông/đầu xuân tại Bắc Mỹ.
- **Tháng 4** có số chuyến hủy ít nhất (**28.771** chuyến), thấp hơn tháng 1 hơn 4 lần.

---

# Bài tập 4. Mười hãng có nhiều chuyến nhất

## 1. Yêu cầu
- Đếm số chuyến bay của từng hãng (`UniqueCarrier`), sắp xếp giảm dần và lấy 10 hãng đứng đầu.

## 2. Cách làm
- Chạy `BT04/bt04.pig`: `GROUP dataset BY UniqueCarrier`, `COUNT_STAR`, `ORDER BY NFlights DESC`, `LIMIT 10`, lưu vào `/user/hadoopuser/bt04_top10_carrier`.

## 3. Kết quả
| Hạng | Mã hãng (`UniqueCarrier`) | Số chuyến bay (`NFlights`) |
|---|---|---|
| 1 | DL | 7.884.309 |
| 2 | US | 7.295.919 |
| 3 | AA | 6.655.735 |
| 4 | UA | 5.938.506 |
| 5 | NW | 4.410.734 |
| 6 | WN | 4.231.882 |
| 7 | CO | 4.017.862 |
| 8 | TW | 2.421.955 |
| 9 | HP | 1.809.250 |
| 10 | AS | 994.764 |

![Minh chứng BT04: Top 10 hãng hàng không có nhiều chuyến bay nhất](BT04/bt04_1.png)

*Minh chứng BT04: Top 10 hãng hàng không có nhiều chuyến bay nhất*

## 4. Nhận xét ngắn
- Top 4 hãng truyền thống lớn nhất (**DL** Delta `7,88 triệu`, **US** USAir `7,30 triệu`, **AA** American `6,66 triệu`, **UA** United `5,94 triệu`) chiếm tới **~57.9%** tổng số chuyến bay nội địa Hoa Kỳ giai đoạn 1987–1996.

---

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

![Minh chứng BT05: Top 10 tuyến bay có nhiều chuyến nhất (1987–1996)](BT05/bt05_1.png)

*Minh chứng BT05: Top 10 tuyến bay có nhiều chuyến nhất (1987–1996)*

## 4. Nhận xét ngắn
- Cặp hành lang California **`SFO ↔ LAX`** dẫn đầu tuyệt đối cả hai chiều (`187.423` và `187.282` chuyến), tiếp theo là `LAX ↔ PHX`, `LAX ↔ LAS` và `ORD ↔ MSP`.
- Tính đối xứng giữa chiều đi và chiều về rất cao (chênh lệch < 1%), phản ánh quy luật khai thác khứ hồi cân bằng của các hãng hàng không.

---

# Bài tập 6. Độ trễ trung bình theo ngày trong tuần

## 1. Yêu cầu
- Tính `ArrDelay` trung bình theo từng ngày trong tuần (`DayOfWeek`, 1 = Thứ 2 .. 7 = Chủ nhật); chỉ ra ngày có độ trễ trung bình thấp nhất và cao nhất.

## 2. Cách làm
- Chạy `BT06/bt06.pig`: lọc `ArrDelay IS NOT NULL`, ép `(int)DayOfWeek`, nhóm và tính `ROUND_TO(AVG(ArrDelay), 2)` kèm `COUNT_STAR`.

## 3. Kết quả
| `DayOfWeek` | Ngày trong tuần | ArrDelay TB (phút) | Số chuyến hợp lệ |
|---|---|---|---|
| 1 | Thứ 2 | **5.73** | 6.904.725 |
| 2 | Thứ 3 | **6.27** | 6.906.457 |
| 3 | Thứ 4 | **7.34** | 6.897.975 |
| 4 | Thứ 5 | **8.48** | 6.867.054 |
| 5 | Thứ 6 | **8.72** | 6.859.722 |
| 6 | Thứ 7 | **4.45** | 6.200.457 |
| 7 | Chủ nhật | **5.32** | 6.528.771 |

![Minh chứng BT06: ArrDelay trung bình theo từng ngày trong tuần](BT06/bt06_1.png)

*Minh chứng BT06: ArrDelay trung bình theo từng ngày trong tuần*

## 4. Nhận xét ngắn
- **Ngày trễ thấp nhất:** **Thứ 7 (`DayOfWeek = 6`)** với `4.45` phút (đồng thời có lưu lượng chuyến ít nhất tuần: `6,20 triệu` chuyến).
- **Ngày trễ cao nhất:** **Thứ 6 (`DayOfWeek = 5`)** với `8.72` phút (gần gấp đôi Thứ 7), tiếp sát là Thứ 5 (`8.48` phút) — phản ánh áp lực đi lại công tác/du lịch tăng dồn vào cuối tuần làm việc.

---

# Bài tập 7. Tổng quãng đường bay theo hãng

## 1. Yêu cầu
- Tính tổng quãng đường bay (`Distance`, ép kiểu `int`) của từng hãng hàng không, sắp xếp giảm dần và lấy 5 hãng đầu.

## 2. Cách làm
- Chạy `BT07/bt07.pig`: ép `(int)Distance AS Dist`, lọc `Dist IS NOT NULL` (loại các giá trị `NA`), tính `SUM(Dist)` theo `UniqueCarrier`, sắp xếp giảm dần và `LIMIT 5`.

## 3. Kết quả
| Hạng | Mã hãng | Tổng quãng đường (dặm) | Số chuyến có Distance | Quãng đường TB/chuyến (dặm) |
|---|---|---|---|---|
| 1 | AA | 5.547.694.472 | 6.602.267 | 840.3 |
| 2 | DL | 4.951.504.638 | 7.829.867 | 632.4 |
| 3 | UA | 4.915.176.282 | 5.931.255 | 828.7 |
| 4 | US | 3.652.941.933 | 7.284.227 | 501.5 |
| 5 | CO | 3.025.408.204 | 4.012.874 | 753.9 |

![Minh chứng BT07: Top 5 hãng có tổng quãng đường bay lớn nhất](BT07/bt07_1.png)

*Minh chứng BT07: Top 5 hãng có tổng quãng đường bay lớn nhất*

## 4. Nhận xét ngắn
- Dù **DL** có nhiều chuyến bay nhất ở BT04 (`7,88 triệu`), **American Airlines (`AA`)** mới là hãng đứng đầu về tổng quãng đường bay (**`5,55 tỷ dặm`**) nhờ quãng đường trung bình mỗi chuyến dài hơn (~840 dặm/chuyến so với 632 dặm của DL và 501 dặm của US).
- **United Airlines (`UA`)** có chặng bay trung bình dài nhất trong Top 5 (~829 dặm/chuyến), cho thấy mạng đường bay xuyên lục địa dày đặc.

---

# Bài tập 8. Số chuyến chuyển hướng theo năm

## 1. Yêu cầu
- Đếm số chuyến bay bị chuyển hướng (`Diverted == '1'`) theo từng năm từ 1987 đến 1996.

## 2. Cách làm
- Chạy `BT08/bt08.pig`: lọc `Diverted == '1'`, ép `(int)Year`, nhóm và đếm `COUNT_STAR`, sắp xếp tăng dần theo năm.

## 3. Kết quả
| Năm | Số chuyến chuyển hướng (`NDiverted`) |
|---|---|
| 1987 | 3.815 |
| 1988 | 14.436 |
| 1989 | 14.839 |
| 1990 | 15.954 |
| 1991 | 12.585 |
| 1992 | 11.384 |
| 1993 | 10.333 |
| 1994 | 12.106 |
| 1995 | 10.492 |
| 1996 | 14.121 |

![Minh chứng BT08: Số chuyến chuyển hướng (Diverted == '1') theo năm](BT08/bt08_1.png)

*Minh chứng BT08: Số chuyến chuyển hướng (Diverted == '1') theo năm*

## 4. Nhận xét ngắn
- Giai đoạn đầy đủ 1988–1996 có từ `10.333` (1993) đến `15.954` (1990) chuyến bay chuyển hướng mỗi năm (~0.20%–0.30% tổng số chuyến). Năm 1987 thấp (`3.815`) do chỉ ghi nhận 3 tháng cuối năm.

---

# Bài tập 9. Năm chuyến bay trễ nhiều nhất

## 1. Yêu cầu
- Tìm 5 chuyến bay có `ArrDelay` lớn nhất; hiển thị các cột `Year, Month, DayofMonth, UniqueCarrier, Origin, Dest, ArrDelay`.

## 2. Cách làm
- Chạy `BT09/bt09.pig`: lọc `ArrDelay IS NOT NULL`, chọn đúng 7 cột, `ORDER BY ArrDelay DESC`, `LIMIT 5`.

## 3. Kết quả
| Hạng | Ngày bay | Hãng | Tuyến (`Origin → Dest`) | ArrDelay (phút) | Tương đương (giờ) |
|---|---|---|---|---|---|
| 1 | 1990-12-06 | PA (1) | BOS → LGA | **1.438** | 24.0h |
| 2 | 1992-08-25 | AA | MSY → DFW | **1.433** | 23.9h |
| 3 | 1990-12-21 | AA | MCI → DFW | **1.421** | 23.7h |
| 4 | 1996-11-16 | NW | MEM → BTR | **1.416** | 23.6h |
| 5 | 1988-03-10 | AA | HDN → ORD | **1.394** | 23.2h |

![Minh chứng BT09: Top 5 chuyến bay có ArrDelay lớn nhất (1987–1996)](BT09/bt09_1.png)

*Minh chứng BT09: Top 5 chuyến bay có ArrDelay lớn nhất (1987–1996)*

## 4. Nhận xét ngắn
- Chuyến bay trễ nặng nhất trong suốt 10 năm là chuyến của **PA (1)** ngày `1990-12-06` (`BOS → LGA`) trễ tới **`1.438` phút (~24.0 giờ)**; cả 5 chuyến đứng đầu đều trễ trên 23 giờ (chủ yếu rơi vào mùa đông tháng 11–12 hoặc tháng 3, cần lưu ý có thể bao gồm cả sai lệch ghi nhận ngày/giờ trên hệ thống cũ).

---

# Bài tập 10. Lưu kết quả lên HDFS và xem kế hoạch thực thi

## 1. Yêu cầu
- Lưu kết quả Bài tập 4 lên HDFS bằng `STORE ... USING PigStorage(',')`, kiểm tra bằng `hdfs dfs -ls` và `hdfs dfs -cat`, giải thích ý nghĩa các tệp `part-r-xxxxx` và `_SUCCESS`, chạy `EXPLAIN` và cho biết kế hoạch gồm bao nhiêu job MapReduce.

## 2. Cách làm
- Chạy `hdfs dfs -ls /user/hadoopuser/bt04_top10_carrier`, `hdfs dfs -cat /user/hadoopuser/bt04_top10_carrier/part-*` và `pig -x mapreduce BT10/bt10_explain.pig`; chụp thêm giao diện thật HDFS Explorer (`:9870`) và YARN ResourceManager (`:8088`).

## 3. Kết quả
- **Nội dung thư mục HDFS `/user/hadoopuser/bt04_top10_carrier`:** gồm đúng 2 tệp:
  - `_SUCCESS` (`0 bytes`): tệp đánh dấu (sentinel file) do Hadoop OutputCommitter tạo ra **chỉ khi toàn bộ job MapReduce hoàn tất thành công**, giúp pipeline phía sau kiểm tra tính toàn vẹn trước khi đọc.
  - `part-r-00000` (`109 bytes`): tệp kết quả do **Reducer số 0** ghi ra (tiền tố `part-r-` biểu thị job có pha Reduce; ngược lại map-only job sinh `part-m-xxxxx`). Do toán tử `LIMIT 10` ở cuối buộc gom về 1 reducer duy nhất nên chỉ có 1 tệp `part-r-00000`.
- **Kết quả `EXPLAIN bt04_top10`:** Kế hoạch thực thi vật lý gồm **3 job MapReduce nối tiếp**:
  1. `MapReduce node scope-106`: `LOAD` 10 tệp CSV → `FILTER Year != 'Year'` → `GROUP BY UniqueCarrier` + **Map-side Combiner (`CombinerPackager`)** để đếm `COUNT_STAR` theo hãng.
  2. `MapReduce node scope-109`: Dùng `RandomSampleLoader` lấy mẫu phân bố khóa phục vụ sắp xếp toàn cục (`ORDER BY NFlights DESC`).
  3. `MapReduce node scope-124`: Sắp xếp giảm dần toàn cục và áp dụng `LIMIT 10` trước khi `STORE`.

![Minh chứng BT10: hdfs dfs -ls/-cat thư mục kết quả và kế hoạch EXPLAIN (3 job MR)](BT10/bt10_1.png)

*Minh chứng BT10: hdfs dfs -ls/-cat thư mục kết quả và kế hoạch EXPLAIN (3 job MR)*

![Web UI thật HDFS Explorer (:9870) hiển thị _SUCCESS và part-r-00000](BT10/bt10_2.png)

*Web UI thật HDFS Explorer (:9870) hiển thị _SUCCESS và part-r-00000*

![Web UI thật YARN ResourceManager (:8088) hiển thị các job MapReduce Pig SUCCEEDED](BT10/bt10_3.png)

*Web UI thật YARN ResourceManager (:8088) hiển thị các job MapReduce Pig SUCCEEDED*

## 4. Nhận xét ngắn
- Lệnh `EXPLAIN` giúp nhìn thấy trực tiếp cách Pig tối ưu hóa (`CombinerPackager`, `SecondaryKeyOptimizerMR`, `ColumnMapKeyPrune`) và lý do vì sao câu lệnh có `ORDER BY` luôn phát sinh thêm job lấy mẫu (`RandomSampleLoader`) trong MapReduce.

---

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

![Minh chứng BT11: Tỷ lệ hủy chuyến theo hãng (>= 10.000 chuyến)](BT11/bt11_1.png)

*Minh chứng BT11: Tỷ lệ hủy chuyến theo hãng (>= 10.000 chuyến)*

## 4. Nhận xét ngắn
- Toàn bộ các hãng trong giai đoạn 1987–1996 đều vượt ngưỡng 10.000 chuyến (hãng nhỏ nhất `ML (1)` có `70.622` chuyến). Hãng có tỷ lệ hủy cao nhất đứng đầu bảng (như `EA` — Eastern Air Lines giai đoạn khủng hoảng/đình công cuối thập niên 1980–1991), trong khi `WN` (Southwest) duy trì tỷ lệ hủy rất thấp nhờ đội bay đồng nhất và mạng bay điểm–điểm.

---

# Bài tập 12. Nguyên nhân hủy chuyến

## 1. Yêu cầu
- Kiểm tra số bản ghi có `CancellationCode` khác rỗng theo từng năm để xác định những năm có dữ liệu, sau đó lập bảng phân bố nguyên nhân hủy chuyến (`A`: Hãng, `B`: Thời tiết, `C`: Không lưu NAS, `D`: An ninh) trên các năm có dữ liệu.

## 2. Cách làm
- Chạy `BT12/bt12.pig` kiểm tra trên 1987–1996 (lọc chặt `IS NOT NULL AND != '' AND != 'NA'`), sau đó chạy `BT12/bt12_extra_2004_2008.pig` trên hai năm có ghi nhận thực tế (`2004.csv` và `2008.csv` từ cùng nguồn Harvard Dataverse).

## 3. Kết quả
**Phần 1: Kiểm tra số bản ghi có `CancellationCode` khác rỗng/`NA` trên 10 năm 1987–1996:**

| Năm | Tổng chuyến | Số chuyến hủy (`Cancelled=1`) | Có `CancellationCode` hợp lệ |
|---|---|---|---|
| 1987 | 1.311.826 | 19.685 | **0** |
| 1988 | 5.202.096 | 50.163 | **0** |
| 1989 | 5.041.200 | 74.165 | **0** |
| 1990 | 5.270.893 | 52.458 | **0** |
| 1991 | 5.076.925 | 43.505 | **0** |
| 1992 | 5.092.157 | 52.836 | **0** |
| 1993 | 5.070.501 | 59.845 | **0** |
| 1994 | 5.180.048 | 66.740 | **0** |
| 1995 | 5.327.435 | 91.905 | **0** |
| 1996 | 5.351.983 | 128.536 | **0** |

**Phần 2: Kiểm tra và phân bố nguyên nhân hủy chuyến trên các năm có dữ liệu bổ sung (`2004` & `2008`):**

| Năm | Tổng chuyến | Số chuyến hủy | Có `CancellationCode` hợp lệ |
|---|---|---|---|
| 2004 | 7.129.270 | 127.757 | **127.764** |
| 2008 | 2.389.217 | 64.442 | **64.442** |

| Năm | Mã nguyên nhân | Số chuyến hủy | Tỷ trọng (%) |
|---|---|---|---|
| 2004 | A – Hãng hàng không (Carrier) | 59.357 | **46.46%** |
| 2004 | B – Thời tiết (Weather) | 44.559 | **34.88%** |
| 2004 | C – Hệ thống không lưu (NAS) | 23.733 | **18.58%** |
| 2004 | D – An ninh (Security) | 115 | **0.09%** |
| 2008 | A – Hãng hàng không (Carrier) | 26.075 | **40.46%** |
| 2008 | B – Thời tiết (Weather) | 25.744 | **39.95%** |
| 2008 | C – Hệ thống không lưu (NAS) | 12.617 | **19.58%** |
| 2008 | D – An ninh (Security) | 6 | **0.01%** |

![Minh chứng BT12: Kiểm tra 1987–1996 (0 bản ghi) và phân bố nguyên nhân A/B/C/D trên 2004 & 2008](BT12/bt12_1.png)

*Minh chứng BT12: Kiểm tra 1987–1996 (0 bản ghi) và phân bố nguyên nhân A/B/C/D trên 2004 & 2008*

## 4. Nhận xét ngắn
- Bước tự kiểm tra chứng minh thực tế quan trọng của bộ Data Expo 2009: **toàn bộ 10 năm 1987–1996 có đúng `0` bản ghi có `CancellationCode`** (BTS chỉ bắt đầu thu thập cột này từ tháng 6/2003); nếu quên lọc chuỗi `'NA'` thì sẽ đếm nhầm toàn bộ 47,9 triệu dòng!
- Trên hai năm có dữ liệu (`2004` và `2008`), 100% chuyến hủy đều có mã nguyên nhân; **Thời tiết (`B`)** và **Hãng hàng không (`A`)** là hai nguyên nhân áp đảo (chiếm tổng cộng ~75–85%), tiếp theo là **Không lưu (`C`)**, còn **An ninh (`D`)** cực kỳ nhỏ (< 0.1%).

---

# Bài tập 13. Ghép với danh mục hãng bay

## 1. Yêu cầu
- Chuẩn bị tệp `carriers.csv` (tải từ phần dữ liệu bổ sung Harvard Dataverse Data Expo 2009), dùng `JOIN` thay mã hãng ở kết quả Bài 3 bằng tên đầy đủ và so sánh `JOIN` với `COGROUP`.

## 2. Cách làm
- Tải và chuẩn hóa `BT13/carriers.csv` (bỏ dấu ngoặc kép bao quanh để khớp chuẩn `PigStorage(',')`), chạy `BT13/bt13.pig` thực hiện `LEFT OUTER JOIN` kết quả Bài 3 với `carriers.csv` và chạy minh họa `COGROUP` trên cùng khóa `Carrier == Code`.

## 3. Kết quả
| Mã hãng | Tên đầy đủ hãng bay (`Description`) | ArrDelay TB (phút) | Số chuyến (`valid`) |
|---|---|---|---|
| NW | Northwest Airlines Inc. | **4.35** | 4.329.635 |
| ML (1) | Midway Airlines Inc. (1) | **4.75** | 69.119 |
| WN | Southwest Airlines Co. | **4.91** | 4.192.832 |
| PA (1) | Pan American World Airways (1) | **5.43** | 311.436 |
| AA | American Airlines Inc. | **6.11** | 6.557.758 |

**So sánh `JOIN` và `COGROUP` trong Apache Pig:**

| Tiêu chí | `JOIN A BY k, B BY k` | `COGROUP A BY k, B BY k` |
|---|---|---|
| Cấu trúc đầu ra | Phẳng (flat tuples): mỗi cặp bản ghi khớp `(a_i, b_j)` tạo thành 1 dòng (tích Đề-các theo từng khóa) | Lồng (nested bags): mỗi khóa duy nhất tạo **đúng 1 dòng** `(group: k, A: {bag_A}, B: {bag_B})` |
| Hành vi mặc định với khóa không khớp | Inner Join (loại bỏ khóa chỉ có ở 1 bên; phải ghi rõ `LEFT/RIGHT/FULL OUTER`) | Outer Cogroup mặc định (giữ mọi khóa ở cả 2 bên, bag rỗng `{}` nếu bên kia không có; dùng `INNER` để chỉ giữ khóa chung) |
| Trường hợp sử dụng | Ghép bảng danh mục 1–1 / N–1 (như thay mã hãng bằng tên hãng trong BT13) | Tổng hợp phức tạp trên 2 tập cùng khóa (ví dụ tính `COUNT(A)`, `SUM(B.x)` cùng lúc mà không cần nhân phẳng rồi `GROUP` lại) |

![Minh chứng BT13: Kết quả JOIN Bài 3 với carriers.csv và cấu trúc đầu ra COGROUP](BT13/bt13_1.png)

*Minh chứng BT13: Kết quả JOIN Bài 3 với carriers.csv và cấu trúc đầu ra COGROUP*

## 4. Nhận xét ngắn
- Toàn bộ 5 mã hãng đứng đầu Bài 3 đều ghép khớp 100% với tên chính thức từ `carriers.csv` (ví dụ `NW` → *Northwest Airlines Inc.*, `WN` → *Southwest Airlines Co.*, `AA` → *American Airlines Inc.*); riêng `ML (1)` (*Midway Airlines Inc.*) và `PA (1)` (*Pan American World Airways*) có hậu tố `(1)` trong bảng mã DOT do đã ngừng hoạt động/tái sử dụng mã.

---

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

![Minh chứng BT14: Bảng phân loại mức độ trễ theo từng hãng](BT14/bt14_1.png)

*Minh chứng BT14: Bảng phân loại mức độ trễ theo từng hãng*

![Biểu đồ BT14: Biểu đồ cột chồng tỷ lệ Đúng giờ / Trễ nhẹ / Trễ nặng theo hãng](BT14/bt14_2.png)

*Biểu đồ BT14: Biểu đồ cột chồng tỷ lệ Đúng giờ / Trễ nhẹ / Trễ nặng theo hãng*

## 4. Nhận xét ngắn
- Tỷ lệ đúng giờ (`ArrDelay <= 0`) giữa các hãng dao động đáng kể; nhóm hãng có tỷ lệ `TreNang (>15p)` thấp nhất khớp chặt với thứ hạng `ArrDelay` trung bình thấp nhất ở Bài 3 (`NW`, `WN`).
- Lọc `ArrDelay IS NOT NULL` trước toán tử điều kiện 3 nhánh là bước bắt buộc vì trong Pig `null <= 0` và `null <= 15` đều trả về false.

---

# Bài tập 15. Đánh giá hiệu năng Pig

## 1. Yêu cầu
- Chạy cùng truy vấn Bài 3 theo 3 cách: (a) `pig -x local` trên 1 năm (`1987.csv`), (b) `pig -x mapreduce` trên 1 năm, (c) `pig -x mapreduce` trên 10 năm; so sánh cấu hình mặc định với `SET default_parallel 4;` và nhận xét.

## 2. Cách làm
- Chạy 6 phép đo thực nghiệm liên tiếp bằng `BT15/bt15_bench_default.pig` và `BT15/bt15_bench_par4.pig` trên cùng cụm 3 node, ghi thời gian wall-clock ra `bt15_times.csv` và vẽ biểu đồ `bt15_2.png`.

## 3. Kết quả
| Kịch bản | Chế độ | Tập dữ liệu | `default_parallel` | Thời gian chạy (giây) |
|---|---|---|---|---|
| a_local_1y_def | local | 1987 (1 nam) | default | **8.12s** |
| a_local_1y_par4 | local | 1987 (1 nam) | 4 | **8.30s** |
| b_mr_1y_def | mapreduce | 1987 (1 nam) | default | **72.41s** |
| b_mr_1y_par4 | mapreduce | 1987 (1 nam) | 4 | **80.93s** |
| c_mr_10y_def | mapreduce | 1987-1996 (10 nam) | default | **212.53s** |
| c_mr_10y_par4 | mapreduce | 1987-1996 (10 nam) | 4 | **216.97s** |

![Minh chứng BT15: Bảng thời gian đo thực tế 6 cấu hình chạy Pig](BT15/bt15_1.png)

*Minh chứng BT15: Bảng thời gian đo thực tế 6 cấu hình chạy Pig*

![Biểu đồ BT15: So sánh thời gian thực thi Local vs MapReduce và default_parallel=4](BT15/bt15_2.png)

*Biểu đồ BT15: So sánh thời gian thực thi Local vs MapReduce và default_parallel=4*

## 4. Nhận xét ngắn
- **Chi phí khởi động job với dữ liệu nhỏ (1 năm, 121 MB):** Chế độ `pig -x local` nhanh hơn rõ rệt so với `pig -x mapreduce` trên 1 năm vì không phải khởi tạo YARN ApplicationMaster, cấp phát container và ghi dữ liệu trung gian qua HDFS giữa 3 job MR.
- **Ảnh hưởng của `SET default_parallel 4;`:** Với dữ liệu 1 năm (nhỏ), tăng số reducer lên 4 không giúp nhanh hơn (thậm chí nhỉnh hơn do overhead điều phối thêm container); với 10 năm (~4,66 GB, ~48 triệu dòng), đặt `default_parallel 4` phân tải đều hơn trên 2 Slave nhưng vì truy vấn Bài 3 đã có Map-side Combiner (chỉ còn 15 nhóm hãng vào Reducer) nên phần lớn thời gian vẫn nằm ở pha Map đọc 40 block HDFS.

---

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

![Minh chứng BT16: Tổng thời gian trễ dương theo từng năm 1987–1996](BT16/bt16_1.png)

*Minh chứng BT16: Tổng thời gian trễ dương theo từng năm 1987–1996*

![Biểu đồ BT16: Biểu đồ đường tổng thời gian trễ đến theo năm (giờ)](BT16/bt16_2.png)

*Biểu đồ BT16: Biểu đồ đường tổng thời gian trễ đến theo năm (giờ)*

## 4. Nhận xét ngắn
- Giai đoạn đầy đủ 1988–1996, tổng thời gian trễ giảm xuống đáy vào năm **1991–1992** (~701–707 nghìn giờ) rồi tăng mạnh trở lại, đạt đỉnh năm **1996** (**`1,11 triệu giờ`** trễ dương — tương ứng năm có tổng chuyến và tỷ lệ trễ > 15 phút cao nhất giai đoạn).
- Lưu ý năm 1987 thấp (`252,5 nghìn giờ`) chỉ do dữ liệu bắt đầu từ tháng 10/1987.

---

# Bài tập 17. Tháng có tỷ lệ hủy chuyến cao nhất

## 1. Yêu cầu
- Tìm tháng có tỷ lệ chuyến bay bị hủy cao nhất, trình bày bảng 12 tháng và vẽ biểu đồ cột.

## 2. Cách làm
- Chạy `BT17/bt17.pig` tính `100.0 * SUM(IsCancel) / COUNT_STAR` cho từng tháng 1–12 và vẽ biểu đồ cột `bt17_2.png`.

## 3. Kết quả
| Tháng | Tổng số chuyến | Số chuyến bị hủy | Tỷ lệ hủy (%) |
|---|---|---|---|
| 1 | 3.931.167 | 118.068 | **3.0034%** |
| 2 | 3.597.751 | 81.749 | **2.2722%** |
| 3 | 3.960.314 | 79.531 | **2.0082%** |
| 4 | 3.822.943 | 28.771 | **0.7526%** |
| 5 | 3.919.002 | 29.284 | **0.7472%** |
| 6 | 3.858.909 | 30.722 | **0.7961%** |
| 7 | 3.982.910 | 34.705 | **0.8713%** |
| 8 | 4.027.002 | 35.146 | **0.8728%** |
| 9 | 3.830.456 | 33.633 | **0.878%** |
| 10 | 4.433.982 | 43.285 | **0.9762%** |
| 11 | 4.200.775 | 45.179 | **1.0755%** |
| 12 | 4.359.853 | 79.765 | **1.8295%** |

![Minh chứng BT17: Bảng tỷ lệ hủy chuyến 12 tháng (1987–1996)](BT17/bt17_1.png)

*Minh chứng BT17: Bảng tỷ lệ hủy chuyến 12 tháng (1987–1996)*

![Biểu đồ BT17: Biểu đồ cột tỷ lệ hủy chuyến theo tháng (%)](BT17/bt17_2.png)

*Biểu đồ BT17: Biểu đồ cột tỷ lệ hủy chuyến theo tháng (%)*

## 4. Nhận xét ngắn
- **Tháng 1** có tỷ lệ hủy chuyến cao nhất (**3.0034%**), theo sau là tháng 2 và tháng 3; giai đoạn tháng 4–9 duy trì rất ổn định dưới 1% — khớp hoàn toàn với phân tích số chuyến hủy tuyệt đối ở BT03.

---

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

![Minh chứng BT18: Top 10 sân bay đến đông nhất (1987–1996)](BT18/bt18_1.png)

*Minh chứng BT18: Top 10 sân bay đến đông nhất (1987–1996)*

![Biểu đồ BT18: Biểu đồ cột ngang Top 10 sân bay đến đông nhất](BT18/bt18_2.png)

*Biểu đồ BT18: Biểu đồ cột ngang Top 10 sân bay đến đông nhất*

## 4. Nhận xét ngắn
- Ba siêu cảng trung chuyển **`ORD`** (Chicago O'Hare), **`DFW`** (Dallas/Fort Worth) và **`ATL`** (Atlanta) dẫn đầu tuyệt đối cả về lưu lượng hạ cánh lẫn tổng phút trễ ở Bài 4 — xác nhận nhận xét rằng tổng thời gian trễ phụ thuộc rất mạnh vào quy mô lưu lượng của sân bay.

---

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

![Minh chứng BT19: DepDelay trung bình theo khung giờ khởi hành dự kiến 0–23h](BT19/bt19_1.png)

*Minh chứng BT19: DepDelay trung bình theo khung giờ khởi hành dự kiến 0–23h*

![Biểu đồ BT19: Biểu đồ đường độ trễ khởi hành trung bình theo giờ trong ngày](BT19/bt19_2.png)

*Biểu đồ BT19: Biểu đồ đường độ trễ khởi hành trung bình theo giờ trong ngày*

## 4. Nhận xét ngắn
- Độ trễ khởi hành trung bình đạt mức thấp nhất vào sáng sớm (**02:00**, `1.22` phút) khi máy bay đã đậu sẵn qua đêm, sau đó **tăng lũy tiến đều suốt cả ngày** do hiệu ứng dây chuyền trễ máy bay (*late aircraft propagation*) và đạt đỉnh vào khung giờ tối muộn (**20:00**, `11.44` phút).

---

# Bài tập 20. Đối chiếu Pig Latin và SQL

## 1. Yêu cầu
- Lập bảng đối chiếu Pig Latin và SQL cho 5 truy vấn đã làm (lọc, nhóm, tính trung bình, sắp xếp có giới hạn Top N, ghép bảng).

## 2. Cách làm
- Chọn 5 truy vấn đại diện trực tiếp từ các bài đã chạy thành công trên cụm (`BT01`, `BT02`, `BT04`, `BT06`, `BT13`) và ánh xạ 1–1 giữa phong cách luồng dữ liệu (dataflow) của Pig Latin với phong cách khai báo (declarative) của SQL.

## 3. Kết quả
| STT & Loại truy vấn | Câu lệnh Pig Latin đã thực thi | Câu lệnh SQL tương ứng |
|---|---|---|
| **1. Lọc dữ liệu (BT01 / Bài 1)** | `dataset = FILTER dataset_raw BY Year != 'Year';`
`valid = FILTER dataset BY ArrDelay IS NOT NULL AND DepDelay IS NOT NULL;` | `SELECT * FROM flights WHERE Year != 'Year' AND ArrDelay IS NOT NULL AND DepDelay IS NOT NULL;` |
| **2. Nhóm & đếm (BT02 – Chuyến bay theo năm)** | `g = GROUP dataset BY (int)Year;`
`c = FOREACH g GENERATE group AS Year, COUNT_STAR(dataset) AS NFlights;`
`o = ORDER c BY Year ASC;` | `SELECT CAST(Year AS INT) AS Year, COUNT(*) AS NFlights FROM flights GROUP BY CAST(Year AS INT) ORDER BY Year ASC;` |
| **3. Tính trung bình theo nhóm (BT06 – ArrDelay TB theo thứ)** | `f = FILTER dataset BY ArrDelay IS NOT NULL;`
`g = GROUP f BY (int)DayOfWeek;`
`c = FOREACH g GENERATE group AS DayOfWeek, ROUND_TO(AVG(f.ArrDelay), 2) AS AvgArr;` | `SELECT CAST(DayOfWeek AS INT) AS DayOfWeek, ROUND(AVG(ArrDelay), 2) AS AvgArr FROM flights WHERE ArrDelay IS NOT NULL GROUP BY CAST(DayOfWeek AS INT);` |
| **4. Sắp xếp có giới hạn Top N (BT04 – Top 10 hãng)** | `g = GROUP dataset BY UniqueCarrier;`
`c = FOREACH g GENERATE group AS Carrier, COUNT_STAR(dataset) AS NFlights;`
`top10 = LIMIT (ORDER c BY NFlights DESC) 10;` | `SELECT UniqueCarrier AS Carrier, COUNT(*) AS NFlights FROM flights GROUP BY UniqueCarrier ORDER BY NFlights DESC LIMIT 10;` |
| **5. Ghép bảng danh mục (BT13 – JOIN với carriers.csv)** | `j = JOIN b3_best5 BY Carrier LEFT OUTER, carriers BY Code;`
`out = FOREACH j GENERATE b3_best5::Carrier, carriers::Description, b3_best5::AvgArr;` | `SELECT b.Carrier, c.Description, b.AvgArr FROM bai3_best5 b LEFT JOIN carriers c ON b.Carrier = c.Code;` |

## 4. Nhận xét ngắn
- Pig Latin mô tả tường minh từng bước biến đổi trung gian (`LOAD → FILTER → GROUP → FOREACH → ORDER → LIMIT`), thuận tiện gỡ lỗi từng bước (`DESCRIBE`, `ILLUSTRATE`, `EXPLAIN`) và xử lý dữ liệu lồng (`Bag`, `COGROUP`); trong khi SQL ngắn gọn hơn cho truy vấn bảng phẳng và để trình tối ưu quyết định thứ tự thực thi.

---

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

![Minh chứng BT21: Sân bay xuất phát có ArrDelay TB cao nhất của mỗi hãng](BT21/bt21_1.png)

*Minh chứng BT21: Sân bay xuất phát có ArrDelay TB cao nhất của mỗi hãng*

## 4. Nhận xét ngắn
- Các giá trị cực đại ở đầu bảng như `AA–GJT` (`88.5` phút) hay `CO–PIR` (`73.0` phút) chỉ có **2 chuyến và 1 chuyến** trong suốt 10 năm — minh họa kinh điển cho bài học thống kê: khi xếp hạng theo trung bình giữa các nhóm, cần hiển thị `NFlights` hoặc đặt ngưỡng tối thiểu (ví dụ `>= 100` chuyến) nếu muốn đánh giá các tuyến khai thác thường xuyên (như `US–JFK`: `14.41` phút trên `17.800` chuyến hay `PI–JFK`: `17.29` phút trên `6.903` chuyến).

---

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

![Minh chứng BT22: Bảng xu hướng tỷ lệ trễ > 15 phút theo năm (2 mẫu số)](BT22/bt22_1.png)

*Minh chứng BT22: Bảng xu hướng tỷ lệ trễ > 15 phút theo năm (2 mẫu số)*

![Biểu đồ BT22: Xu hướng tỷ lệ chuyến trễ > 15 phút giai đoạn 1987–1996](BT22/bt22_2.png)

*Biểu đồ BT22: Xu hướng tỷ lệ chuyến trễ > 15 phút giai đoạn 1987–1996*

## 4. Nhận xét ngắn
- Xu hướng tạo hình chữ U rõ nét: cao năm 1987 (`22.66%`, chỉ gồm quý IV mùa lễ), giảm về đáy giai đoạn **1991–1992 (`15.48%–15.51%`)**, rồi tăng liên tục lên **`22.29%`** vào năm 1996.
- **Ảnh hưởng của cách chọn mẫu số:** Đưa chuyến hủy/NA vào mẫu số (nhưng không đếm vào tử số vì `ArrDelay` là `null`) làm tỷ lệ trễ giảm giả tạo từ `0.17` đến `0.59` điểm % (năm 1996 giảm từ `22.29% → 21.70%` do năm 1996 có tỷ lệ NA/hủy cao nhất `2.665%`). Do đó phải luôn nêu tường minh quy ước mẫu số trong báo cáo.

---

# Bài tập 23. Đánh giá chất lượng dữ liệu

## 1. Yêu cầu
- Đếm số bản ghi thiếu `ArrDelay` hoặc `DepDelay` và tỷ lệ % theo từng năm; phân tích ảnh hưởng tới Bài 1, 2, 5; so sánh trực tiếp 2 cách xử lý (loại bỏ vs thay bằng `0`) và giải thích vì sao thay bằng `0` gây sai lệch thống kê.

## 2. Cách làm
- Chạy `BT23/bt23.pig` đếm chi tiết từng loại thiếu theo năm và tính song song `AvgDropNull` vs `AvgFillZero` cho toàn bộ 15 hãng bay trên 47,92 triệu bản ghi.

## 3. Kết quả
**Phần 1: Số lượng và tỷ lệ bản ghi thiếu `ArrDelay` hoặc `DepDelay` (null sau ép kiểu) theo năm:**

| Năm | Tổng bản ghi | Thiếu `ArrDelay` | Thiếu `DepDelay` | Thiếu ít nhất 1 cột | Tỷ lệ NA (%) |
|---|---|---|---|---|---|
| 1987 | 1.311.826 | 23.500 | 19.685 | 23.500 | **1.791%** |
| 1988 | 5.202.096 | 64.599 | 50.163 | 64.599 | **1.242%** |
| 1989 | 5.041.200 | 89.004 | 74.165 | 89.004 | **1.766%** |
| 1990 | 5.270.893 | 68.412 | 52.458 | 68.412 | **1.298%** |
| 1991 | 5.076.925 | 56.090 | 43.505 | 56.090 | **1.105%** |
| 1992 | 5.092.157 | 64.220 | 52.836 | 64.220 | **1.261%** |
| 1993 | 5.070.501 | 70.178 | 59.845 | 70.178 | **1.384%** |
| 1994 | 5.180.048 | 78.846 | 66.740 | 78.846 | **1.522%** |
| 1995 | 5.327.435 | 102.397 | 91.905 | 102.397 | **1.922%** |
| 1996 | 5.351.983 | 142.657 | 128.536 | 142.657 | **2.665%** |

**Phần 2: So sánh kết quả Bài 3 (`AVG(ArrDelay)` theo hãng) giữa (a) Loại bỏ `null` và (b) Thay `null = 0`:**

| Hãng | Tổng dòng | Dòng hợp lệ | AVG (Loại bỏ `null`) | AVG (Thay `null = 0`) | Sai lệch (phút) |
|---|---|---|---|---|---|
| NW | 4.410.734 | 4.329.635 | **4.349** | 4.269 | -0.080 |
| ML (1) | 70.622 | 69.119 | **4.748** | 4.647 | -0.101 |
| WN | 4.231.882 | 4.192.832 | **4.913** | 4.867 | -0.046 |
| PA (1) | 316.167 | 311.436 | **5.434** | 5.353 | -0.081 |
| AA | 6.655.735 | 6.557.758 | **6.112** | 6.022 | -0.090 |
| HP | 1.809.250 | 1.788.339 | **6.467** | 6.392 | -0.075 |
| US | 7.295.919 | 7.157.674 | **6.543** | 6.419 | -0.124 |
| CO | 4.017.862 | 3.949.056 | **6.593** | 6.48 | -0.113 |
| TW | 2.421.955 | 2.373.529 | **7.023** | 6.883 | -0.140 |
| EA | 919.785 | 884.077 | **7.103** | 6.827 | -0.276 |
| UA | 5.938.506 | 5.831.589 | **7.476** | 7.341 | -0.135 |
| AS | 994.764 | 979.142 | **7.492** | 7.374 | -0.118 |
| DL | 7.884.309 | 7.796.473 | **8.241** | 8.149 | -0.092 |
| PS | 83.617 | 82.293 | **9.262** | 9.115 | -0.147 |
| PI | 873.957 | 862.209 | **10.464** | 10.324 | -0.140 |

![Minh chứng BT23: Tỷ lệ NA theo năm và đối chiếu AVG(ArrDelay) loại bỏ null vs thay bằng 0](BT23/bt23_1.png)

*Minh chứng BT23: Tỷ lệ NA theo năm và đối chiếu AVG(ArrDelay) loại bỏ null vs thay bằng 0*

## 4. Nhận xét ngắn
- Tỷ lệ NA dao động từ **1.105%** (1991) lên **2.665%** (1996); mọi bản ghi thiếu `DepDelay` đều thiếu `ArrDelay` (`MissAny == MissArr`, phần chênh `MissArr - MissDep` chính là các chuyến chuyển hướng `Diverted = 1`).
- **Vì sao thay `null = 0` làm sai lệch thống kê:** Các bản ghi thiếu `ArrDelay` thực chất là chuyến **bị hủy hoặc chuyển hướng** (trạng thái sự cố nghiêm trọng), KHÔNG phải chuyến bay đúng giờ (`0` phút). Khi thay `null = 0`, mẫu số bị thổi phồng thêm các số `0` giả tạo kéo `AVG(ArrDelay)` của **100% hãng tụt xuống** — đặc biệt méo nặng ở hãng có tỷ lệ hủy cao như **`EA` giảm mạnh tới `-0.276` phút** (`7.103 → 6.827`), tạo ra nghịch lý hãng hủy nhiều chuyến hơn lại có vẻ 'đúng giờ' hơn!

---

# Bài tập 24. Thống kê theo ngày

## 1. Yêu cầu
- Dùng các hàm có sẵn của Pig (`CONCAT`, `SIZE`) tạo trường ngày chuẩn `yyyy-mm-dd` từ `Year, Month, DayofMonth`, đếm chuyến theo ngày, tìm 10 ngày đông nhất và 10 ngày vắng nhất kèm giả thuyết (không kết luận thiếu bằng chứng).

## 2. Cách làm
- Chạy `BT24/bt24.pig` đệm số `0` cho tháng/ngày 1 chữ số bằng `(SIZE(Month) == 1 ? CONCAT('0', Month) : Month)` để định dạng chặt `yyyy-mm-dd`, sau đó `GROUP BY FlightDate` và lấy Top/Bottom 10.

## 3. Kết quả
**Top 10 ngày nhiều chuyến bay nhất (1987–1996):**

| Hạng | Ngày (`yyyy-mm-dd`) | Số chuyến bay |
|---|---|---|
| 1 | 1995-01-03 | 15.547 |
| 2 | 1995-01-04 | 15.487 |
| 3 | 1995-01-02 | 15.480 |
| 4 | 1995-01-06 | 15.473 |
| 5 | 1995-01-05 | 15.448 |
| 6 | 1995-01-09 | 15.398 |
| 7 | 1995-02-10 | 15.336 |
| 8 | 1995-02-17 | 15.326 |
| 9 | 1995-02-24 | 15.322 |
| 10 | 1995-02-09 | 15.309 |

**Top 10 ngày ít chuyến bay nhất (1987–1996):**

| Hạng | Ngày (`yyyy-mm-dd`) | Số chuyến bay |
|---|---|---|
| 1 | 1991-11-29 | 10.023 |
| 2 | 1993-11-26 | 10.231 |
| 3 | 1993-11-25 | 10.394 |
| 4 | 1992-11-27 | 10.506 |
| 5 | 1987-11-27 | 10.696 |
| 6 | 1991-11-28 | 10.756 |
| 7 | 1992-11-26 | 10.877 |
| 8 | 1990-11-23 | 10.896 |
| 9 | 1995-11-23 | 10.948 |
| 10 | 1989-11-24 | 10.990 |

![Minh chứng BT24: Top 10 ngày nhiều chuyến nhất và 10 ngày ít chuyến nhất](BT24/bt24_1.png)

*Minh chứng BT24: Top 10 ngày nhiều chuyến nhất và 10 ngày ít chuyến nhất*

## 4. Nhận xét ngắn
- **Các giả thuyết mùa vụ / ngày lễ:**
  - *10 ngày vắng nhất:* Toàn bộ 10/10 ngày đều rơi vào khoảng **23–29 tháng 11** các năm (`1991-11-29`, `1993-11-26`, `1993-11-25`, `1992-11-27`, `1987-11-27`...) — trùng khớp sát với **Lễ Tạ ơn Hoa Kỳ (Thanksgiving Day, Thứ 5 tuần thứ 4 tháng 11) và ngày Thứ 6 ngay sau đó**, giả thuyết là hành khách bay dồn trước lễ và hạn chế bay vào đúng ngày tụ họp gia đình.
  - *10 ngày đông nhất:* Tập trung vào **đầu tháng 1/1995** (`1995-01-02` đến `1995-01-09`, ngay đợt cao điểm quay lại làm việc sau kỳ nghỉ Tết Dương lịch) và các ngày Thứ 6 tháng 2/1995 (trùng năm 1995 có quy mô chuyến tăng mạnh). Các nhận định này ở mức giả thuyết dựa trên lịch sự kiện, cần dữ liệu lịch nghỉ và nhu cầu hành khách để kiểm chứng nhân quả.

---

# Bài tập 25. Viết lại bằng PySpark và so sánh với Pig

## 1. Yêu cầu
- Viết lại Bài 3 (5 hãng có `ArrDelay` trung bình thấp nhất) bằng PySpark DataFrame trên cùng tập 10 năm (`1987–1996`), so sánh với Pig về giá trị, thứ tự, số dòng mã và thời gian chạy.

## 2. Cách làm
- Chạy độc lập cùng Bài 3 trên đúng 10 tệp HDFS `/dataexpo/{1987..1996}.csv` (`47.925.064` dòng): Apache Pig 0.17.0 (`pig -x mapreduce`, `default_parallel=4`) và PySpark 3.5.3 (`BT25/bt25_pyspark_bai3.py`, dùng `.option('header','true').option('nullValue','NA')` và `.cast('int')` để đồng nhất tuyệt đối cách xử lý tiêu đề & `NA`).

## 3. Kết quả
| Tiêu chí so sánh | Apache Pig 0.17.0 (MapReduce, `default_parallel=4`) | PySpark 3.5.3 DataFrame (`local[*]`, đọc HDFS) |
|---|---|---|
| Top 5 kết quả `(Carrier, AvgArr, NFlights)` | `NW (4.35, 4.329.635)`, `ML (1) (4.75, 69.119)`, `WN (4.91, 4.192.832)`, `PA (1) (5.43, 311.436)`, `AA (6.11, 6.557.758)` | `NW (4.35, 4.329.635)`, `ML (1) (4.75, 69.119)`, `WN (4.91, 4.192.832)`, `PA (1) (5.43, 311.436)`, `AA (6.11, 6.557.758)` |
| Khớp giá trị & thứ tự | Chuẩn đối chiếu | **Khớp 100.00% từng hãng, từng số chuyến và từng chữ số thập phân** |
| Số dòng mã logic cốt lõi | ~18 dòng Pig Latin (gồm khai báo lược đồ 29 cột) | **~12 dòng PySpark DataFrame** (tự đọc header, không cần khai báo 29 cột) |
| Thời gian thực thi thực tế (10 năm) | **207.02 giây** | **32.99 giây** (**nhanh hơn 6.28×**) |

![Minh chứng BT25: Đối chiếu trực tiếp Apache Pig 0.17.0 và PySpark 3.5.3 DataFrame trên 10 năm](BT25/bt25_1.png)

*Minh chứng BT25: Đối chiếu trực tiếp Apache Pig 0.17.0 và PySpark 3.5.3 DataFrame trên 10 năm*

## 4. Nhận xét ngắn
- Khi đồng nhất quy tắc lọc tiêu đề (`header=true`) và chuỗi thiếu (`nullValue='NA'` + `ArrDelay IS NOT NULL AND DepDelay IS NOT NULL`), Pig và PySpark cho kết quả **trùng khớp tuyệt đối** (nếu quên `nullValue='NA'` hoặc dùng `inferSchema` không nhất quán, kết quả có thể lệch nhẹ).
- PySpark DataFrame nhanh hơn **6.28 lần** (`32.99s` vs `207.02s`) nhờ tính toán trên bộ nhớ (in-memory), sinh mã bytecode (Whole-Stage Codegen / Catalyst Optimizer) và loại bỏ hoàn toàn chi phí khởi chạy 3 job MapReduce nối tiếp kèm ghi đĩa HDFS trung gian của Pig.
