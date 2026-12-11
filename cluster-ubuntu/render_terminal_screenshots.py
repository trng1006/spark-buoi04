#!/usr/bin/env python3
"""Render real command + real Pig/Hadoop/PySpark logs as clean Ubuntu terminal screenshots."""
import html
import os
import pathlib
import subprocess
import sys
import tempfile


def render_terminal_png(chrome_bin: str, prompt_cmd: str, body_text: str, out_png: str, max_lines: int = 44):
    lines = body_text.splitlines()
    if len(lines) > max_lines:
        lines = lines[:max_lines] + [f"... ({len(body_text.splitlines()) - max_lines} more lines)"]
    content = "\n".join(lines)
    height = max(360, min(1180, 125 + (len(lines) + 2) * 20))

    doc = f"""<!doctype html>
<html>
<head>
<meta charset="utf-8">
<style>
  body {{
    margin: 0; padding: 18px; background: #1e1e2e; color: #e6edf3;
    font-family: "DejaVu Sans Mono", "Liberation Mono", "Consolas", monospace;
    font-size: 13.5px; line-height: 1.42;
  }}
  .win {{
    background: #0d1117; border: 1px solid #30363d; border-radius: 8px;
    overflow: hidden; box-shadow: 0 8px 24px rgba(0,0,0,0.45);
  }}
  .bar {{
    background: #161b22; padding: 8px 14px; border-bottom: 1px solid #30363d;
    display: flex; align-items: center; gap: 8px; color: #8b949e; font-size: 12px;
  }}
  .dot {{ width: 11px; height: 11px; border-radius: 50%; display: inline-block; }}
  .r {{ background: #ff5f56; }} .y {{ background: #ffbd2e; }} .g {{ background: #27c93f; }}
  .title {{ margin-left: 8px; }}
  pre {{ margin: 0; padding: 14px 16px; white-space: pre-wrap; word-break: break-word; }}
  .prompt {{ color: #7ee787; font-weight: bold; }}
  .cmd {{ color: #79c0ff; font-weight: bold; }}
</style>
</head>
<body>
  <div class="win">
    <div class="bar">
      <span class="dot r"></span><span class="dot y"></span><span class="dot g"></span>
      <span class="title">hadoopuser@hadoop-master: ~/Buoi04</span>
    </div>
    <pre><span class="prompt">hadoopuser@hadoop-master:~$</span> <span class="cmd">{html.escape(prompt_cmd)}</span>
{html.escape(content)}</pre>
  </div>
</body>
</html>"""

    with tempfile.NamedTemporaryFile("w", suffix=".html", encoding="utf-8", delete=False) as tf:
        tf.write(doc)
        html_path = tf.name
    try:
        uri = pathlib.Path(html_path).resolve().as_uri()
        subprocess.run(
            [
                chrome_bin,
                "--headless=new",
                "--no-sandbox",
                "--disable-gpu",
                "--hide-scrollbars",
                f"--window-size=1280,{height}",
                f"--screenshot={out_png}",
                uri,
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    finally:
        os.unlink(html_path)


def main():
    chrome_bin = sys.argv[1]
    res_dir = sys.argv[2]
    shot_dir = os.path.join(res_dir, "screenshots")
    os.makedirs(shot_dir, exist_ok=True)

    def read_txt(name):
        p = os.path.join(res_dir, name)
        return open(p, encoding="utf-8", errors="replace").read().strip() if os.path.exists(p) else ""

    specs = [
        ("thuchanh_setup.png", "start-dfs.sh && start-yarn.sh && mapred --daemon start historyserver && pig -version && hdfs dfs -ls /dataexpo", read_txt("thuchanh_setup.txt")),
        ("thuchanh_bai1_5.png", "pig -x mapreduce buoi04_bai1_5.pig (Ket qua thuc hanh chinh Bai 1-5 tren 10 nam 1987-1996)", read_txt("thuchanh_bai1_5.txt")),
        ("thuchanh_muc6.png", "pig -x mapreduce (Muc 6: -param, COUNT_STAR, DISTINCT, CROSS, JOIN)", read_txt("thuchanh_muc6.txt")),
        ("bt01_1.png", "pig -x local bt01_local.pig (DESCRIBE + LIMIT 10 DUMP tren 1987.csv)", read_txt("bt01_output.txt")),
        ("bt02_1.png", "pig -x mapreduce bt02.pig && hdfs dfs -cat /user/hadoopuser/q_year_count/part-*", read_txt("bt02_output.txt")),
        ("bt03_1.png", "pig -x mapreduce bt03.pig (So chuyen bi huy Cancelled=='1' theo thang)", read_txt("bt03_output.txt")),
        ("bt04_1.png", "pig -x mapreduce bt04.pig (Top 10 hang bay co nhieu chuyen nhat)", read_txt("bt04_output.txt")),
        ("bt05_1.png", "pig -x mapreduce bt05.pig (Top 10 tuyen bay Origin-Dest nhieu chuyen nhat)", read_txt("bt05_output.txt")),
        ("bt06_1.png", "pig -x mapreduce bt06.pig (Do tre trung binh ArrDelay theo DayOfWeek)", read_txt("bt06_output.txt")),
        ("bt07_1.png", "pig -x mapreduce bt07.pig (Top 5 hang co tong quang duong bay lon nhat)", read_txt("bt07_output.txt")),
        ("bt08_1.png", "pig -x mapreduce bt08.pig (So chuyen chuyen huong Diverted=='1' theo nam)", read_txt("bt08_output.txt")),
        ("bt09_1.png", "pig -x mapreduce bt09.pig (Top 5 chuyen bay co ArrDelay lon nhat)", read_txt("bt09_output.txt")),
        ("bt10_1.png", "hdfs dfs -ls/-cat /user/hadoopuser/bt04_top10_carrier && pig -x mapreduce bt10_explain.pig", read_txt("bt10_output.txt")),
        ("bt11_1.png", "pig -x mapreduce bt11.pig (Ty le huy chuyen theo hang >= 10.000 chuyen)", read_txt("bt11_output.txt")),
        ("bt12_1.png", "pig -x mapreduce bt12.pig (Kiem tra CancellationCode 1987-1996 va phan tich 2004, 2008)", read_txt("bt12_output.txt")),
        ("bt13_1.png", "pig -x mapreduce bt13.pig (JOIN ket qua Bai 3 voi carriers.csv & COGROUP)", read_txt("bt13_output.txt")),
        ("bt14_1.png", "pig -x mapreduce bt14.pig (Phan loai muc do tre DungGio/TreNhe/TreNang theo hang)", read_txt("bt14_output.txt")),
        ("bt15_1.png", "Benchmark Pig (a) local 1y, (b) MR 1y, (c) MR 10y x default vs default_parallel=4", read_txt("bt15_output.txt")),
        ("bt16_1.png", "pig -x mapreduce bt16.pig (Tong ArrDelay duong theo nam 1987-1996)", read_txt("bt16_output.txt")),
        ("bt17_1.png", "pig -x mapreduce bt17.pig (Ty le huy chuyen theo thang 1-12)", read_txt("bt17_output.txt")),
        ("bt18_1.png", "pig -x mapreduce bt18.pig (Top 10 san bay den Dest dong nhat)", read_txt("bt18_output.txt")),
        ("bt19_1.png", "pig -x mapreduce bt19.pig (DepDelay trung binh theo gio du kien 0-23)", read_txt("bt19_output.txt")),
        ("bt21_1.png", "pig -x mapreduce bt21.pig (San bay xuat phat co ArrDelay TB cao nhat cua moi hang)", read_txt("bt21_output.txt")),
        ("bt22_1.png", "pig -x mapreduce bt22.pig (Xu huong ty le chuyen tre > 15 phut theo nam)", read_txt("bt22_output.txt")),
        ("bt23_1.png", "pig -x mapreduce bt23.pig (Ty le NA theo nam & so sanh loai bo null vs thay bang 0)", read_txt("bt23_output.txt")),
        ("bt24_1.png", "pig -x mapreduce bt24.pig (Thong ke theo ngay yyyy-mm-dd: Top 10 dong/vang nhat)", read_txt("bt24_output.txt")),
        ("bt25_1.png", "So sanh Apache Pig 0.17.0 vs PySpark 3.5.3 DataFrame tren Bai 3 (10 nam 1987-1996)", read_txt("bt25_output.txt")),
    ]

    for fname, cmd, txt in specs:
        if txt.strip():
            render_terminal_png(chrome_bin, cmd, txt, os.path.join(shot_dir, fname))
            print(f"Rendered {fname}")


if __name__ == "__main__":
    main()
