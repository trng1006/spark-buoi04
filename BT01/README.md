# Bài tập 1. Xem lược đồ và dữ liệu đầu tiên

## 1. Yêu cầu
- Nạp tệp `1987.csv` ở chế độ `local`, dùng `DESCRIBE` xem lược đồ 29 trường, dùng `LIMIT 10; DUMP` xem 10 bản ghi đầu tiên; xác định bản ghi đầu tiên có phải dòng tiêu đề không và nêu cách loại bỏ.

## 2. Cách làm
- Chạy `pig -x local BT01/bt01.pig` nạp `/home/hadoopuser/Desktop/1987.csv` qua `PigStorage(',')`, gọi `DESCRIBE dataset_raw`, `DUMP sample_raw` (10 dòng đầu), sau đó lọc bỏ dòng tiêu đề bằng `dataset = FILTER dataset_raw BY Year != 'Year';` và kiểm chứng 5 bản ghi sạch đầu tiên.

## 3. Kết quả
- **`DESCRIBE dataset_raw`:** Xác nhận đúng lược đồ **29 trường** (`Year:chararray`, `Month:chararray`, ..., `ArrDelay:int`, `DepDelay:int`, ..., `LateAircraftDelay:chararray`).
- **Bản ghi đầu tiên của `DUMP sample_raw`:** Chính là **dòng tiêu đề** `(Year,Month,DayofMonth,DayOfWeek,...,ArrDelay=null,DepDelay=null,...)` — trong đó các cột khai báo kiểu `int` (`ArrDelay`, `DepDelay`, `WeatherDelay`) bị Pig ép kiểu thất bại từ chữ sang `null` (trống giữa hai dấu phẩy).
- **Cách loại bỏ:** Dùng `dataset = FILTER dataset_raw BY Year != 'Year';` ngay sau `LOAD` (loại cùng lúc cả 10 dòng tiêu đề khi nạp 10 tệp 1987–1996).

![Minh chứng BT01: Kết quả DESCRIBE, DUMP 10 dòng đầu (có dòng tiêu đề) và 5 dòng sau khi lọc](bt01_1.png)

*Minh chứng BT01: Kết quả DESCRIBE, DUMP 10 dòng đầu (có dòng tiêu đề) và 5 dòng sau khi lọc*

## 4. Nhận xét ngắn
- Kiểm tra trên 1 tệp bằng `pig -x local` và `LIMIT 10` giúp phát hiện ngay dòng tiêu đề và các giá trị `NA` trước khi chạy MapReduce trên 47,9 triệu dòng, tránh sinh ra nhóm rác `Year` hoặc `null` trong các phép `GROUP BY` về sau.
