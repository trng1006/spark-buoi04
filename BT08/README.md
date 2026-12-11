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

![Minh chứng BT08: Số chuyến chuyển hướng (Diverted == '1') theo năm](bt08_1.png)

*Minh chứng BT08: Số chuyến chuyển hướng (Diverted == '1') theo năm*

## 4. Nhận xét ngắn
- Giai đoạn đầy đủ 1988–1996 có từ `10.333` (1993) đến `15.954` (1990) chuyến bay chuyển hướng mỗi năm (~0.20%–0.30% tổng số chuyến). Năm 1987 thấp (`3.815`) do chỉ ghi nhận 3 tháng cuối năm.
