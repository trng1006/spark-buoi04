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
