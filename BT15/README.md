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

![Minh chứng BT15: Bảng thời gian đo thực tế 6 cấu hình chạy Pig](bt15_1.png)

*Minh chứng BT15: Bảng thời gian đo thực tế 6 cấu hình chạy Pig*

![Biểu đồ BT15: So sánh thời gian thực thi Local vs MapReduce và default_parallel=4](bt15_2.png)

*Biểu đồ BT15: So sánh thời gian thực thi Local vs MapReduce và default_parallel=4*

## 4. Nhận xét ngắn
- **Chi phí khởi động job với dữ liệu nhỏ (1 năm, 121 MB):** Chế độ `pig -x local` nhanh hơn rõ rệt so với `pig -x mapreduce` trên 1 năm vì không phải khởi tạo YARN ApplicationMaster, cấp phát container và ghi dữ liệu trung gian qua HDFS giữa 3 job MR.
- **Ảnh hưởng của `SET default_parallel 4;`:** Với dữ liệu 1 năm (nhỏ), tăng số reducer lên 4 không giúp nhanh hơn (thậm chí nhỉnh hơn do overhead điều phối thêm container); với 10 năm (~4,66 GB, ~48 triệu dòng), đặt `default_parallel 4` phân tải đều hơn trên 2 Slave nhưng vì truy vấn Bài 3 đã có Map-side Combiner (chỉ còn 15 nhóm hãng vào Reducer) nên phần lớn thời gian vẫn nằm ở pha Map đọc 40 block HDFS.
