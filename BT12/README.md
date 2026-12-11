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

![Minh chứng BT12: Kiểm tra 1987–1996 (0 bản ghi) và phân bố nguyên nhân A/B/C/D trên 2004 & 2008](bt12_1.png)

*Minh chứng BT12: Kiểm tra 1987–1996 (0 bản ghi) và phân bố nguyên nhân A/B/C/D trên 2004 & 2008*

## 4. Nhận xét ngắn
- Bước tự kiểm tra chứng minh thực tế quan trọng của bộ Data Expo 2009: **toàn bộ 10 năm 1987–1996 có đúng `0` bản ghi có `CancellationCode`** (BTS chỉ bắt đầu thu thập cột này từ tháng 6/2003); nếu quên lọc chuỗi `'NA'` thì sẽ đếm nhầm toàn bộ 47,9 triệu dòng!
- Trên hai năm có dữ liệu (`2004` và `2008`), 100% chuyến hủy đều có mã nguyên nhân; **Thời tiết (`B`)** và **Hãng hàng không (`A`)** là hai nguyên nhân áp đảo (chiếm tổng cộng ~75–85%), tiếp theo là **Không lưu (`C`)**, còn **An ninh (`D`)** cực kỳ nhỏ (< 0.1%).
