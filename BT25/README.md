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

![Minh chứng BT25: Đối chiếu trực tiếp Apache Pig 0.17.0 và PySpark 3.5.3 DataFrame trên 10 năm](bt25_1.png)

*Minh chứng BT25: Đối chiếu trực tiếp Apache Pig 0.17.0 và PySpark 3.5.3 DataFrame trên 10 năm*

## 4. Nhận xét ngắn
- Khi đồng nhất quy tắc lọc tiêu đề (`header=true`) và chuỗi thiếu (`nullValue='NA'` + `ArrDelay IS NOT NULL AND DepDelay IS NOT NULL`), Pig và PySpark cho kết quả **trùng khớp tuyệt đối** (nếu quên `nullValue='NA'` hoặc dùng `inferSchema` không nhất quán, kết quả có thể lệch nhẹ).
- PySpark DataFrame nhanh hơn **6.28 lần** (`32.99s` vs `207.02s`) nhờ tính toán trên bộ nhớ (in-memory), sinh mã bytecode (Whole-Stage Codegen / Catalyst Optimizer) và loại bỏ hoàn toàn chi phí khởi chạy 3 job MapReduce nối tiếp kèm ghi đĩa HDFS trung gian của Pig.
