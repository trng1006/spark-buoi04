#!/usr/bin/env python3
"""Ve toan bo bieu do matplotlib tu ket qua CSV that cua Buoi 04 (Bai 1, Bai 6, BT14, BT15, BT16-19, BT22)."""
import os
import sys
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

plt.rcParams["figure.dpi"] = 140
plt.rcParams["axes.grid"] = True
plt.rcParams["grid.alpha"] = 0.3


def save_fig(path):
    plt.tight_layout()
    plt.savefig(path, dpi=140, bbox_inches="tight")
    plt.close()
    print(f"Saved chart: {path}")


def main():
    res_dir = sys.argv[1]
    csv_dir = os.path.join(res_dir, "csv")
    shot_dir = os.path.join(res_dir, "screenshots")
    os.makedirs(shot_dir, exist_ok=True)

    # 1. Bai 1: Tong thoi gian tre theo thang (gio)
    p = os.path.join(csv_dir, "bai1_month_delay.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Month", "ArrDelay", "DepDelay"])
        df = df.sort_values("Month").reset_index(drop=True)
        df["ArrHours"] = df["ArrDelay"] / 60.0
        df["DepHours"] = df["DepDelay"] / 60.0
        fig, ax = plt.subplots(figsize=(10.5, 4.6))
        ax.plot(df["Month"], df["ArrHours"], "-o", linewidth=2.2, label="Trễ đến (ArrDelay)")
        ax.plot(df["Month"], df["DepHours"], "-s", linewidth=2.2, label="Trễ khởi hành (DepDelay)")
        ax.set_xticks(range(1, 13))
        ax.set_title("Bài 1: Tổng thời gian trễ dương theo tháng (1987–1996, dataset)")
        ax.set_xlabel("Tháng")
        ax.set_ylabel("Tổng thời gian trễ (giờ)")
        ax.legend()
        save_fig(os.path.join(shot_dir, "thuchanh_bai1_chart.png"))

    # 2. Bai 2 (Bai 6): Tong thoi gian tre theo thang tren valid
    p = os.path.join(csv_dir, "bai2_max_arr.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Month", "SumArr", "SumDep"])
        df = df.sort_values("Month").reset_index(drop=True)
        fig, ax = plt.subplots(figsize=(10.5, 4.6))
        ax.plot(df["Month"], df["SumArr"] / 60.0, "-o", linewidth=2.2, color="#d62728", label="Tổng trễ đến (giờ)")
        ax.plot(df["Month"], df["SumDep"] / 60.0, "-s", linewidth=2.2, color="#1f77b4", label="Tổng trễ khởi hành (giờ)")
        ax.set_xticks(range(1, 13))
        ax.set_title("Bài 2: Tổng thời gian trễ dương theo tháng trên tập valid (1987–1996)")
        ax.set_xlabel("Tháng")
        ax.set_ylabel("Tổng thời gian trễ (giờ)")
        ax.legend()
        save_fig(os.path.join(shot_dir, "thuchanh_bai2_chart.png"))

    # 3. Bai 3 (Bai 6): 5 hang bay co ArrDelay TB thap nhat
    p = os.path.join(csv_dir, "bai3_best5_carrier.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Carrier", "AvgArr", "NFlights"])
        fig, ax = plt.subplots(figsize=(8.8, 4.5))
        bars = ax.bar(df["Carrier"], df["AvgArr"], color="#2ca02c", width=0.55)
        for b, v in zip(bars, df["AvgArr"]):
            ax.text(b.get_x() + b.get_width() / 2, v + 0.08, f"{v:.2f}", ha="center", va="bottom", fontsize=9.5)
        ax.set_title("Bài 3: Top 5 hãng bay có độ trễ đến trung bình thấp nhất (1987–1996)")
        ax.set_xlabel("Mã hãng bay (UniqueCarrier)")
        ax.set_ylabel("Độ trễ đến trung bình (phút)")
        save_fig(os.path.join(shot_dir, "thuchanh_bai3_chart.png"))

    # 4. Bai 4 (Bai 6): 10 san bay xuat phat co tong ArrDelay cao nhat
    p = os.path.join(csv_dir, "bai4_top10_origin.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Origin", "TotArrDelay", "NLate"])
        df = df.iloc[::-1]
        fig, ax = plt.subplots(figsize=(9.5, 5.0))
        vals = df["TotArrDelay"] / 60.0
        bars = ax.barh(df["Origin"], vals, color="#ff7f0e")
        for b, v in zip(bars, vals):
            ax.text(v + max(vals) * 0.01, b.get_y() + b.get_height() / 2, f"{v:,.0f}h", va="center", fontsize=8.8)
        ax.set_xlim(0, max(vals) * 1.15)
        ax.set_title("Bài 4: Top 10 sân bay xuất phát có tổng thời gian trễ đến cao nhất (1987–1996)")
        ax.set_xlabel("Tổng thời gian trễ đến (giờ)")
        ax.set_ylabel("Mã sân bay xuất phát (Origin)")
        save_fig(os.path.join(shot_dir, "thuchanh_bai4_chart.png"))

    # 5. Bai 5 (Bai 6): Ty le chuyen bay bi tre theo thang (%)
    p = os.path.join(csv_dir, "bai5_month_delay_rate.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Month", "NFlights", "DelayPct"])
        df = df.sort_values("Month").reset_index(drop=True)
        fig, ax = plt.subplots(figsize=(10.2, 4.5))
        ax.plot(df["Month"], df["DelayPct"], "-o", linewidth=2.2, color="#9467bd", label="Tỷ lệ chuyến bị trễ (%)")
        for m, v in zip(df["Month"], df["DelayPct"]):
            ax.text(m, v + 0.5, f"{v:.1f}%", ha="center", fontsize=8.5)
        ax.set_xticks(range(1, 13))
        ax.set_title("Bài 5: Tỷ lệ chuyến bay bị trễ theo tháng (1987–1996, loại chuyến hủy)")
        ax.set_xlabel("Tháng")
        ax.set_ylabel("Tỷ lệ chuyến bị trễ (%)")
        ax.legend()
        save_fig(os.path.join(shot_dir, "thuchanh_bai5_chart.png"))

    # 6. BT14: Bieu do cot chong phan loai muc do tre theo hang
    p = os.path.join(csv_dir, "bt14_level_carrier.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=[
            "Carrier", "TotalValid", "DungGio", "TreNhe", "TreNang",
            "PctDungGio", "PctTreNhe", "PctTreNang"
        ])
        fig, ax = plt.subplots(figsize=(11.0, 5.2))
        x = range(len(df))
        ax.bar(x, df["PctDungGio"], label="Đúng giờ (ArrDelay ≤ 0)", color="#2ca02c")
        ax.bar(x, df["PctTreNhe"], bottom=df["PctDungGio"], label="Trễ nhẹ (1–15 phút)", color="#ffbf00")
        ax.bar(x, df["PctTreNang"], bottom=df["PctDungGio"] + df["PctTreNhe"], label="Trễ nặng (> 15 phút)", color="#d62728")
        ax.set_xticks(list(x))
        ax.set_xticklabels(df["Carrier"])
        ax.set_ylim(0, 108)
        ax.set_title("BT14: Phân bố tỷ lệ mức độ trễ theo hãng hàng không (1987–1996)")
        ax.set_xlabel("Mã hãng hàng không (UniqueCarrier)")
        ax.set_ylabel("Tỷ lệ (%)")
        ax.legend(loc="upper right", ncol=3)
        save_fig(os.path.join(shot_dir, "bt14_2.png"))

    # 7. BT15: Bieu do so sanh thoi gian thuc thi Pig
    p = os.path.join(csv_dir, "bt15_times.csv")
    if os.path.exists(p):
        df = pd.read_csv(p)
        fig, ax = plt.subplots(figsize=(9.8, 4.6))
        colors = ["#1f77b4", "#aec7e8", "#ff7f0e", "#ffbb78", "#2ca02c", "#98df8a"]
        bars = ax.bar(df["Case"], df["ElapsedSec"], color=colors[:len(df)])
        for b, v in zip(bars, df["ElapsedSec"]):
            ax.text(b.get_x() + b.get_width() / 2, v + max(df["ElapsedSec"]) * 0.015, f"{v:.1f}s", ha="center", fontsize=9)
        ax.set_title("BT15: So sánh thời gian thực thi Pig (Local vs MapReduce, Default vs default_parallel=4)")
        ax.set_xlabel("Cấu hình chạy")
        ax.set_ylabel("Thời gian thực thi (giây)")
        plt.xticks(rotation=15, ha="right")
        save_fig(os.path.join(shot_dir, "bt15_2.png"))

    # 8. BT16: Tong ArrDelay duong theo nam (gio)
    p = os.path.join(csv_dir, "bt16_year_delay.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Year", "TotalArrDelayMin", "NLateFlights"]).sort_values("Year")
        hrs = df["TotalArrDelayMin"] / 60.0
        fig, ax = plt.subplots(figsize=(10.0, 4.5))
        ax.plot(df["Year"], hrs, "-o", linewidth=2.3, color="#1f77b4", label="Tổng trễ đến dương (giờ)")
        for y, v in zip(df["Year"], hrs):
            ax.text(y, v + max(hrs) * 0.02, f"{v/1e3:.0f}k", ha="center", fontsize=8.5)
        ax.set_xticks(df["Year"])
        ax.set_title("BT16: Tổng thời gian trễ đến dương theo từng năm (1987–1996)")
        ax.set_xlabel("Năm")
        ax.set_ylabel("Tổng thời gian trễ (giờ)")
        ax.legend()
        save_fig(os.path.join(shot_dir, "bt16_2.png"))

    # 9. BT17: Ty le huy chuyen theo thang (bieu do cot)
    p = os.path.join(csv_dir, "bt17_month_cancel_rate.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Month", "TotalFlights", "CancelledFlights", "CancelPct"]).sort_values("Month")
        fig, ax = plt.subplots(figsize=(10.0, 4.5))
        bars = ax.bar(df["Month"], df["CancelPct"], color="#d62728", width=0.6)
        for b, v in zip(bars, df["CancelPct"]):
            ax.text(b.get_x() + b.get_width() / 2, v + 0.05, f"{v:.2f}%", ha="center", fontsize=8.5)
        ax.set_xticks(range(1, 13))
        ax.set_title("BT17: Tỷ lệ chuyến bay bị hủy theo tháng (1987–1996)")
        ax.set_xlabel("Tháng")
        ax.set_ylabel("Tỷ lệ hủy chuyến (%)")
        save_fig(os.path.join(shot_dir, "bt17_2.png"))

    # 10. BT18: 10 san bay den dong nhat (bieu do cot ngang)
    p = os.path.join(csv_dir, "bt18_top10_dest.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Dest", "NArrivals"]).iloc[::-1]
        fig, ax = plt.subplots(figsize=(9.5, 5.0))
        vals = df["NArrivals"] / 1e6
        bars = ax.barh(df["Dest"], vals, color="#17becf")
        for b, v in zip(bars, vals):
            ax.text(v + max(vals) * 0.01, b.get_y() + b.get_height() / 2, f"{v:.2f}M", va="center", fontsize=8.8)
        ax.set_xlim(0, max(vals) * 1.15)
        ax.set_title("BT18: Top 10 sân bay đến (Dest) có nhiều chuyến hạ cánh nhất (1987–1996)")
        ax.set_xlabel("Số chuyến hạ cánh (triệu chuyến)")
        ax.set_ylabel("Mã sân bay đến (Dest)")
        save_fig(os.path.join(shot_dir, "bt18_2.png"))

    # 11. BT19: DepDelay trung binh theo gio khoi hanh du kien (0-23)
    p = os.path.join(csv_dir, "bt19_hour_dep_delay.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=["Hour", "AvgDepDelay", "NFlights"]).sort_values("Hour")
        fig, ax = plt.subplots(figsize=(10.5, 4.6))
        ax.plot(df["Hour"], df["AvgDepDelay"], "-o", linewidth=2.2, color="#e377c2", label="DepDelay trung bình (phút)")
        ax.set_xticks(range(0, 24))
        ax.set_title("BT19: Độ trễ khởi hành trung bình theo giờ khởi hành dự kiến (0–23h, 1987–1996)")
        ax.set_xlabel("Giờ khởi hành dự kiến (giờ)")
        ax.set_ylabel("Độ trễ khởi hành trung bình (phút)")
        ax.legend()
        save_fig(os.path.join(shot_dir, "bt19_2.png"))

    # 12. BT22: Xu huong ty le tre > 15 phut theo nam
    p = os.path.join(csv_dir, "bt22_trend_late15.csv")
    if os.path.exists(p):
        df = pd.read_csv(p, header=None, names=[
            "Year", "TotalAll", "ValidFlights", "NLate15", "PctLate15_Valid", "PctLate15_All"
        ]).sort_values("Year")
        fig, ax = plt.subplots(figsize=(10.0, 4.6))
        ax.plot(df["Year"], df["PctLate15_Valid"], "-o", linewidth=2.3, color="#d62728", label="Mẫu số chuẩn (loại chuyến hủy & NA)")
        ax.plot(df["Year"], df["PctLate15_All"], "--s", linewidth=1.8, color="#7f7f7f", label="Mẫu số toàn bộ (gồm cả hủy & NA)")
        for y, v in zip(df["Year"], df["PctLate15_Valid"]):
            ax.text(y, v + 0.35, f"{v:.1f}%", ha="center", fontsize=8.5, color="#d62728")
        ax.set_xticks(df["Year"])
        ax.set_title("BT22: Xu hướng tỷ lệ chuyến bay trễ trên 15 phút theo năm (1987–1996)")
        ax.set_xlabel("Năm")
        ax.set_ylabel("Tỷ lệ chuyến trễ > 15 phút (%)")
        ax.legend()
        save_fig(os.path.join(shot_dir, "bt22_2.png"))


if __name__ == "__main__":
    main()
