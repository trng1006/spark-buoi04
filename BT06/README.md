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

![Minh chứng BT06: ArrDelay trung bình theo từng ngày trong tuần](bt06_1.png)

*Minh chứng BT06: ArrDelay trung bình theo từng ngày trong tuần*

## 4. Nhận xét ngắn
- **Ngày trễ thấp nhất:** **Thứ 7 (`DayOfWeek = 6`)** với `4.45` phút (đồng thời có lưu lượng chuyến ít nhất tuần: `6,20 triệu` chuyến).
- **Ngày trễ cao nhất:** **Thứ 6 (`DayOfWeek = 5`)** với `8.72` phút (gần gấp đôi Thứ 7), tiếp sát là Thứ 5 (`8.48` phút) — phản ánh áp lực đi lại công tác/du lịch tăng dồn vào cuối tuần làm việc.
