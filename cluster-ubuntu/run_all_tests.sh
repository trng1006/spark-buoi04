#!/usr/bin/env bash
set -euo pipefail

export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export HADOOP_HOME=/usr/local/hadoop
export HADOOP_COMMON_HOME=$HADOOP_HOME
export HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop
export HADOOP_HDFS_HOME=$HADOOP_HOME
export HADOOP_MAPRED_HOME=$HADOOP_HOME
export HADOOP_YARN_HOME=$HADOOP_HOME
export PIG_HOME=/home/hadoopuser/pig-0.17.0
export PIG_CLASSPATH=$HADOOP_CONF_DIR
export PIG_OPTS="-Xmx1024m"
export SPARK_HOME=/home/hadoopuser/spark-3.5.3
export PYSPARK_PYTHON=python3
export PATH=$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PIG_HOME/bin:$SPARK_HOME/bin:$SPARK_HOME/sbin:$PATH

PHASE="${1:-bootstrap}"
RES="/workspace/results_cluster"
CSV_DIR="$RES/csv"
SCR="/workspace/cluster-ubuntu/scripts"
mkdir -p "$RES" "$CSV_DIR" "$RES/screenshots"

merge_hdfs_csv() {
  local hdfs_path="$1"
  local out_file="$2"
  rm -f "$out_file"
  hdfs dfs -cat "${hdfs_path}/part-*" > "$out_file"
}

bootstrap_cluster() {
  echo "=== [BOOTSTRAP] Formatting HDFS & starting HDFS + YARN + JobHistory Server ==="
  if [ ! -d /usr/local/hadoop/data/nameNode/current ]; then
    hdfs namenode -format -force -nonInteractive >/dev/null 2>&1
  fi
  start-dfs.sh
  start-yarn.sh
  mapred --daemon start historyserver

  hdfs dfsadmin -safemode wait
  for i in $(seq 1 40); do
    cnt=$(hdfs dfsadmin -report 2>/dev/null | grep -oP 'Live datanodes \(\K[0-9]+' || echo 0)
    [ "$cnt" = "2" ] && break
    sleep 1
  done
  for i in $(seq 1 30); do
    ncnt=$(yarn node -list 2>/dev/null | grep -c "RUNNING" || echo 0)
    [ "$ncnt" -ge 2 ] && break
    sleep 1
  done
  hdfs dfs -mkdir -p /user/hadoopuser /tmp
  hdfs dfs -chmod -R 777 /tmp /user/hadoopuser

  {
    echo "$ jps (hadoop-master, hadoop-slave1, hadoop-slave2)"
    for h in hadoop-master hadoop-slave1 hadoop-slave2; do
      echo "--- $h ---"
      ssh -n "$h" /usr/lib/jvm/java-8-openjdk-amd64/bin/jps
    done
    echo ""
    echo "$ pig -version"
    pig -version
    echo ""
    echo "$ hdfs dfsadmin -report | head -n 22"
    (set +o pipefail; hdfs dfsadmin -report | head -n 22)
    echo ""
    echo "$ yarn node -list"
    yarn node -list
  } > "$RES/thuchanh_setup.txt" 2>&1
  cat "$RES/thuchanh_setup.txt"
}

run_part1() {
  bash /workspace/data/download_dataexpo.sh 10y | tee "$RES/dataexpo_hdfs_ls.txt"
  {
    echo ""
    echo "$ hdfs dfs -ls /dataexpo"
    hdfs dfs -ls /dataexpo
    echo ""
    echo "$ hdfs dfs -du -h /dataexpo"
    hdfs dfs -du -h /dataexpo
  } >> "$RES/thuchanh_setup.txt"

  echo "=== [BT01] Pig local mode on 1987.csv ==="
  {
    echo "$ pig -x local bt01_local.pig"
    pig -x local "$SCR/bt01_local.pig" 2>&1 | grep -vE '\[main\] (INFO|WARN)|SLF4J:|log4j:' || true
  } > "$RES/bt01_output.txt"

  echo "=== [PART1A] Running Multi-Query Pig batch 1A (Bai 1-5) ==="
  pig -x mapreduce "$SCR/batch_part1a.pig" > "$RES/batch_part1a.log" 2>&1
  echo "=== [PART1B] Running Multi-Query Pig batch 1B (Muc 6.2-6.6, BT02-BT09) ==="
  pig -x mapreduce "$SCR/batch_part1b.pig" > "$RES/batch_part1b.log" 2>&1

  for item in \
    "bai1_month_delay" "bai2_max_arr" "bai2_max_dep" "bai3_best5_carrier" \
    "bai4_top10_origin" "bai5_month_delay_rate" \
    "muc6_2_count" "muc6_3_distinct" "muc6_4_share" "muc6_6_join" \
    "q_year_count" "bt03_cancel_month" "bt04_top10_carrier" "bt05_top10_route" \
    "bt06_dow_delay" "bt07_top5_distance" "bt08_diverted_year" "bt09_top5_late_flights"; do
    merge_hdfs_csv "/user/hadoopuser/${item}" "$CSV_DIR/${item}.csv"
  done

  echo "=== [MUC 6.1] Parameterized Pig script ==="
  {
    echo "$ pig -x mapreduce -param YEAR=1990 muc6_1_dem_theo_nam.pig"
    pig -x mapreduce -param YEAR=1990 "$SCR/muc6_1_dem_theo_nam.pig" 2>&1 | grep -E '^\(|Success|Input|Output' || true
    echo ""
    echo "=== Muc 6.2: COUNT_STAR vs COUNT(ArrDelay) ==="
    echo "all_rows,has_arrdelay"
    cat "$CSV_DIR/muc6_2_count.csv"
    echo ""
    echo "=== Muc 6.3: DISTINCT Origin per Carrier (Top 10) ==="
    echo "Carrier,NOrigins"
    head -n 10 "$CSV_DIR/muc6_3_distinct.csv"
    echo ""
    echo "=== Muc 6.4: CROSS Share % per Carrier (Top 10) ==="
    echo "Carrier,N,Pct"
    head -n 10 "$CSV_DIR/muc6_4_share.csv"
    echo ""
    echo "=== Muc 6.6: JOIN Origin Total vs Late>15 (Top 10) ==="
    echo "Origin,N,NLate,PctLate15"
    cat "$CSV_DIR/muc6_6_join.csv"
  } > "$RES/thuchanh_muc6.txt"

  # Tao log sach cho tung bai (ThucHanh Bai 1-5 & BT02-BT09)
  {
    echo "=== Bai 1: Tong thoi gian tre duong theo thang (1987-1996, dataset) ==="
    echo "Month,ArrDelay_min,DepDelay_min"
    cat "$CSV_DIR/bai1_month_delay.csv"
    echo ""
    echo "=== Bai 2: Thang co tong tre lon nhat (valid) ==="
    echo "-- Top ArrDelay (Month,SumArr,SumDep):"
    head -n 3 "$CSV_DIR/bai2_max_arr.csv"
    echo "-- Top DepDelay (Month,SumArr,SumDep):"
    head -n 3 "$CSV_DIR/bai2_max_dep.csv"
    echo ""
    echo "=== Bai 3: 5 hang co ArrDelay TB thap nhat ==="
    echo "Carrier,AvgArr,NFlights"
    cat "$CSV_DIR/bai3_best5_carrier.csv"
    echo ""
    echo "=== Bai 4: 10 san bay xuat phat co tong ArrDelay duong cao nhat ==="
    echo "Origin,TotArrDelay,NLate"
    cat "$CSV_DIR/bai4_top10_origin.csv"
    echo ""
    echo "=== Bai 5: Ty le chuyen bay bi tre theo thang (loai Cancelled='1') ==="
    echo "Month,NFlights,DelayPct"
    cat "$CSV_DIR/bai5_month_delay_rate.csv"
  } > "$RES/thuchanh_bai1_5.txt"

  { echo "=== BT02: So chuyen bay theo nam (q_year_count) ==="; echo "$ hdfs dfs -cat /user/hadoopuser/q_year_count/part-*"; echo "Year,NFlights"; cat "$CSV_DIR/q_year_count.csv"; } > "$RES/bt02_output.txt"
  { echo "=== BT03: So chuyen bi huy theo thang (Cancelled == '1') ==="; echo "Month,NCancelled"; cat "$CSV_DIR/bt03_cancel_month.csv"; } > "$RES/bt03_output.txt"
  { echo "=== BT04: 10 hang co nhieu chuyen nhat ==="; echo "Carrier,NFlights"; cat "$CSV_DIR/bt04_top10_carrier.csv"; } > "$RES/bt04_output.txt"
  { echo "=== BT05: 10 tuyen bay (Origin, Dest) nhieu chuyen nhat ==="; echo "Origin,Dest,NFlights"; cat "$CSV_DIR/bt05_top10_route.csv"; } > "$RES/bt05_output.txt"
  { echo "=== BT06: ArrDelay trung binh theo DayOfWeek (1=Thu 2 .. 7=Chu nhat) ==="; echo "DayOfWeek,AvgArrDelay,NFlights"; cat "$CSV_DIR/bt06_dow_delay.csv"; } > "$RES/bt06_output.txt"
  { echo "=== BT07: Top 5 hang co tong quang duong bay (Distance) lon nhat ==="; echo "Carrier,TotalDistance_miles,NFlights"; cat "$CSV_DIR/bt07_top5_distance.csv"; } > "$RES/bt07_output.txt"
  { echo "=== BT08: So chuyen chuyen huong (Diverted == '1') theo nam ==="; echo "Year,NDiverted"; cat "$CSV_DIR/bt08_diverted_year.csv"; } > "$RES/bt08_output.txt"
  { echo "=== BT09: 5 chuyen bay co ArrDelay lon nhat ==="; echo "Year,Month,DayofMonth,UniqueCarrier,Origin,Dest,ArrDelay"; cat "$CSV_DIR/bt09_top5_late_flights.csv"; } > "$RES/bt09_output.txt"

  echo "=== [BT10] HDFS STORE inspection & Pig EXPLAIN ==="
  {
    echo "$ hdfs dfs -ls /user/hadoopuser/bt04_top10_carrier"
    hdfs dfs -ls /user/hadoopuser/bt04_top10_carrier
    echo ""
    echo "$ hdfs dfs -cat /user/hadoopuser/bt04_top10_carrier/part-*"
    hdfs dfs -cat /user/hadoopuser/bt04_top10_carrier/part-*
    echo ""
    echo "$ pig -x mapreduce bt10_explain.pig (MapReduce Plan summary)"
    pig -x mapreduce "$SCR/bt10_explain.pig" 2>&1 | grep -E 'Map Reduce Plan|MapReduce node|JobId|Store\(|Load\(|Global Rearrange|Local Rearrange|Limit|Package|ForEach|Filter|-->' | head -n 45
  } > "$RES/bt10_output.txt"
}

run_part2a() {
  bash /workspace/data/download_dataexpo.sh 10y_plus
  cp -f /home/hadoopuser/Desktop/carriers.csv "$CSV_DIR/carriers.csv"

  echo "=== [PART2A-1] BT11 & BT12 (1987-1996) ==="
  pig -x mapreduce "$SCR/batch_part2a1.pig" > "$RES/batch_part2a1.log" 2>&1
  echo "=== [PART2A-2] BT13 (JOIN & COGROUP) & BT14 (Level) ==="
  pig -x mapreduce "$SCR/batch_part2a2.pig" > "$RES/batch_part2a2.log" 2>&1
  echo "=== [BT12 EXTRA] 2004 & 2008 CancellationCode ==="
  pig -x mapreduce "$SCR/bt12_extra_2004_2008.pig" > "$RES/bt12_extra.log" 2>&1

  for item in \
    "bt11_cancel_rate_carrier" "bt12_check_87_96" "bt12_check_extra" "bt12_dist_extra" \
    "bt13_join_carriers" "bt13_cogroup_demo" "bt14_level_carrier"; do
    merge_hdfs_csv "/user/hadoopuser/${item}" "$CSV_DIR/${item}.csv"
  done

  { echo "=== BT11: Ty le huy chuyen theo hang (>= 10.000 chuyen) ==="; echo "Carrier,TotalFlights,CancelledFlights,CancelPct"; cat "$CSV_DIR/bt11_cancel_rate_carrier.csv"; } > "$RES/bt11_output.txt"
  {
    echo "=== BT12 (Phan 1): Kiem tra CancellationCode khac rong/NA tren 1987-1996 ==="
    echo "Year,TotalFlights,CancelledFlights,HasCancelCode"
    cat "$CSV_DIR/bt12_check_87_96.csv"
    echo ""
    echo "=== BT12 (Phan 2): Kiem tra tren 2004 & 2008 (nam co du lieu) ==="
    echo "Year,TotalFlights,CancelledFlights,HasCancelCode"
    cat "$CSV_DIR/bt12_check_extra.csv"
    echo ""
    echo "=== Phan bo nguyen nhan huy chuyen (A=Carrier, B=Weather, C=NAS, D=Security) ==="
    echo "Year,Code,Count,Pct"
    cat "$CSV_DIR/bt12_dist_extra.csv"
  } > "$RES/bt12_output.txt"
  {
    echo "=== BT13: JOIN Bai 3 voi carriers.csv ==="
    echo "Code,CarrierName,AvgArr,NFlights"
    cat "$CSV_DIR/bt13_join_carriers.csv"
    echo ""
    echo "=== Minh hoa COGROUP (gom thanh 2 bag rieng biet theo khoa) ==="
    cat "$CSV_DIR/bt13_cogroup_demo.csv"
  } > "$RES/bt13_output.txt"
  { echo "=== BT14: Phan loai muc do tre theo hang (DungGio <=0, TreNhe 1..15, TreNang >15) ==="; echo "Carrier,TotalValid,DungGio,TreNhe,TreNang,PctDungGio,PctTreNhe,PctTreNang"; cat "$CSV_DIR/bt14_level_carrier.csv"; } > "$RES/bt14_output.txt"
}

run_part2b() {
  bash /workspace/data/download_dataexpo.sh 10y

  echo "=== [PART2B-1] BT16 & BT17 ==="
  pig -x mapreduce "$SCR/batch_part2b1.pig" > "$RES/batch_part2b1.log" 2>&1
  echo "=== [PART2B-2] BT18 & BT19 ==="
  pig -x mapreduce "$SCR/batch_part2b2.pig" > "$RES/batch_part2b2.log" 2>&1

  for item in "bt16_year_delay" "bt17_month_cancel_rate" "bt18_top10_dest" "bt19_hour_dep_delay"; do
    merge_hdfs_csv "/user/hadoopuser/${item}" "$CSV_DIR/${item}.csv"
  done

  { echo "=== BT16: Tong ArrDelay duong theo nam (1987-1996) ==="; echo "Year,TotalArrDelayMin,NLateFlights"; cat "$CSV_DIR/bt16_year_delay.csv"; } > "$RES/bt16_output.txt"
  { echo "=== BT17: Ty le huy chuyen theo thang (12 thang) ==="; echo "Month,TotalFlights,CancelledFlights,CancelPct"; cat "$CSV_DIR/bt17_month_cancel_rate.csv"; } > "$RES/bt17_output.txt"
  { echo "=== BT18: 10 san bay den (Dest) dong nhat ==="; echo "Dest,NArrivals"; cat "$CSV_DIR/bt18_top10_dest.csv"; } > "$RES/bt18_output.txt"
  { echo "=== BT19: Do tre khoi hanh TB (DepDelay) theo gio du kien (0-23) ==="; echo "Hour,AvgDepDelay,NFlights"; cat "$CSV_DIR/bt19_hour_dep_delay.csv"; } > "$RES/bt19_output.txt"

  echo "=== [BT15] Performance benchmark (a) local 1y, (b) MR 1y, (c) MR 10y x default vs default_parallel 4 ==="
  echo "Case,Mode,Dataset,Parallel,ElapsedSec" > "$CSV_DIR/bt15_times.csv"

  bench_run() {
    local label="$1" mode="$2" ds_label="$3" par_label="$4" script="$5" inpath="$6" outpath="$7"
    if [ "$mode" = "local" ]; then
      rm -rf "$outpath"
    else
      hdfs dfs -rm -r -f "$outpath" >/dev/null 2>&1 || true
    fi
    local t0 t1 sec
    t0=$(date +%s.%N)
    pig -x "$mode" -param "INPUT_PATH=${inpath}" -param "OUT_PATH=${outpath}" "$script" > "/tmp/bt15_${label}.log" 2>&1
    t1=$(date +%s.%N)
    sec=$(python3 -c "print(f'{$t1 - $t0:.2f}')")
    echo "${label},${mode},${ds_label},${par_label},${sec}" >> "$CSV_DIR/bt15_times.csv"
    echo "[BT15] ${label}: ${sec}s"
  }

  bench_run "a_local_1y_def"   "local"     "1987 (1 nam)"       "default" "$SCR/bt15_bench_default.pig" "/home/hadoopuser/Desktop/1987.csv" "/tmp/bt15_a_def"
  bench_run "a_local_1y_par4"  "local"     "1987 (1 nam)"       "4"       "$SCR/bt15_bench_par4.pig"    "/home/hadoopuser/Desktop/1987.csv" "/tmp/bt15_a_par4"
  bench_run "b_mr_1y_def"      "mapreduce" "1987 (1 nam)"       "default" "$SCR/bt15_bench_default.pig" "/dataexpo/1987.csv"                "/user/hadoopuser/bt15_b_def"
  bench_run "b_mr_1y_par4"     "mapreduce" "1987 (1 nam)"       "4"       "$SCR/bt15_bench_par4.pig"    "/dataexpo/1987.csv"                "/user/hadoopuser/bt15_b_par4"
  bench_run "c_mr_10y_def"     "mapreduce" "1987-1996 (10 nam)" "default" "$SCR/bt15_bench_default.pig" "/dataexpo/{1987,1988,1989,1990,1991,1992,1993,1994,1995,1996}.csv" "/user/hadoopuser/bt15_c_def"
  bench_run "c_mr_10y_par4"    "mapreduce" "1987-1996 (10 nam)" "4"       "$SCR/bt15_bench_par4.pig"    "/dataexpo/{1987,1988,1989,1990,1991,1992,1993,1994,1995,1996}.csv" "/user/hadoopuser/bt15_c_par4"

  {
    echo "=== BT15: Bang thoi gian thuc thi Pig (Bai 3) ==="
    cat "$CSV_DIR/bt15_times.csv"
    echo ""
    echo "=== Kiem tra ket qua 10 nam (default_parallel 4) ==="
    hdfs dfs -cat /user/hadoopuser/bt15_c_par4/part-*
  } > "$RES/bt15_output.txt"
}

run_part2() {
  run_part2a
  run_part2b
}

run_part3() {
  bash /workspace/data/download_dataexpo.sh 10y

  echo "=== [PART3] Running Multi-Query Pig batch (BT21-BT24) ==="
  pig -x mapreduce "$SCR/batch_part3.pig" > "$RES/batch_part3.log" 2>&1

  for item in \
    "bt21_worst_origin" "bt22_trend_late15" "bt23_na_yearly" "bt23_drop_vs_zero" \
    "bt24_top10_days" "bt24_bot10_days"; do
    merge_hdfs_csv "/user/hadoopuser/${item}" "$CSV_DIR/${item}.csv"
  done

  { echo "=== BT21: San bay xuat phat (Origin) co ArrDelay TB cao nhat cua moi hang ==="; echo "Carrier,Origin,AvgArr,NFlights"; cat "$CSV_DIR/bt21_worst_origin.csv"; } > "$RES/bt21_output.txt"
  { echo "=== BT22: Xu huong ty le tre > 15 phut theo nam (1987-1996) ==="; echo "Year,TotalAll,ValidFlights,NLate15,PctLate15_Valid,PctLate15_All"; cat "$CSV_DIR/bt22_trend_late15.csv"; } > "$RES/bt22_output.txt"
  {
    echo "=== BT23 (Phan 1): Ty le ban ghi thieu ArrDelay/DepDelay theo nam ==="
    echo "Year,TotalRows,MissArrCnt,MissDepCnt,MissAnyCnt,PctMissAny"
    cat "$CSV_DIR/bt23_na_yearly.csv"
    echo ""
    echo "=== BT23 (Phan 2): So sanh AVG(ArrDelay) theo hang: Loai bo null vs Thay null = 0 ==="
    echo "Carrier,TotalAll,ValidCnt,AvgDropNull,AvgFillZero"
    cat "$CSV_DIR/bt23_drop_vs_zero.csv"
  } > "$RES/bt23_output.txt"
  {
    echo "=== BT24: Top 10 ngay nhieu chuyen bay nhat (yyyy-mm-dd) ==="
    echo "FlightDate,NFlights"
    cat "$CSV_DIR/bt24_top10_days.csv"
    echo ""
    echo "=== BT24: Top 10 ngay it chuyen bay nhat (yyyy-mm-dd) ==="
    echo "FlightDate,NFlights"
    cat "$CSV_DIR/bt24_bot10_days.csv"
  } > "$RES/bt24_output.txt"

  echo "=== [BT25] Standalone Pig vs PySpark DataFrame comparison (Bai 3, 10 years) ==="
  hdfs dfs -rm -r -f /user/hadoopuser/bt25_pig_bai3 >/dev/null 2>&1 || true
  T0=$(date +%s.%N)
  pig -x mapreduce -param "INPUT_PATH=/dataexpo/{1987,1988,1989,1990,1991,1992,1993,1994,1995,1996}.csv" \
      -param "OUT_PATH=/user/hadoopuser/bt25_pig_bai3" \
      "$SCR/bt15_bench_par4.pig" > "$RES/bt25_pig.log" 2>&1
  T1=$(date +%s.%N)
  PIG_SEC=$(python3 -c "print(f'{$T1 - $T0:.2f}')")

  {
    echo "=== Apache Pig 0.17.0 (MapReduce, default_parallel=4, 10 nam 1987-1996) ==="
    echo "Carrier,AvgArr,NFlights"
    hdfs dfs -cat /user/hadoopuser/bt25_pig_bai3/part-*
    echo "PIG_ELAPSED_SEC=${PIG_SEC}"
    echo ""
    echo "=== PySpark 3.5.3 DataFrame (local[*], doc truc tiep HDFS /dataexpo/1987..1996.csv) ==="
    spark-submit --master "local[*]" --driver-memory 3g "$SCR/bt25_pyspark_bai3.py"
  } > "$RES/bt25_output.txt" 2>&1
  cat "$RES/bt25_output.txt"
}

case "$PHASE" in
  bootstrap) bootstrap_cluster ;;
  part1) run_part1 ;;
  part2) run_part2 ;;
  part2a) run_part2a ;;
  part2b) run_part2b ;;
  part3) run_part3 ;;
  *) echo "Unknown phase: $PHASE"; exit 1 ;;
esac
