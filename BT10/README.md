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

![Minh chứng BT10: hdfs dfs -ls/-cat thư mục kết quả và kế hoạch EXPLAIN (3 job MR)](bt10_1.png)

*Minh chứng BT10: hdfs dfs -ls/-cat thư mục kết quả và kế hoạch EXPLAIN (3 job MR)*

![Web UI thật HDFS Explorer (:9870) hiển thị _SUCCESS và part-r-00000](bt10_2.png)

*Web UI thật HDFS Explorer (:9870) hiển thị _SUCCESS và part-r-00000*

![Web UI thật YARN ResourceManager (:8088) hiển thị các job MapReduce Pig SUCCEEDED](bt10_3.png)

*Web UI thật YARN ResourceManager (:8088) hiển thị các job MapReduce Pig SUCCEEDED*

## 4. Nhận xét ngắn
- Lệnh `EXPLAIN` giúp nhìn thấy trực tiếp cách Pig tối ưu hóa (`CombinerPackager`, `SecondaryKeyOptimizerMR`, `ColumnMapKeyPrune`) và lý do vì sao câu lệnh có `ORDER BY` luôn phát sinh thêm job lấy mẫu (`RandomSampleLoader`) trong MapReduce.
