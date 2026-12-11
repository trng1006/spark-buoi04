#!/usr/bin/env bash
set -euo pipefail

# Tai du lieu that Data Expo 2009 tu Harvard Dataverse (doi:10.7910/DVN/HG7NV7)
# Mode: "10y" (1987-1996) hoac "10y_plus" (them 2004, 2008 cho BT12 va carriers.csv cho BT13)
MODE="${1:-10y}"
LOCAL_DIR="/home/hadoopuser/Desktop"
TMP_DIR="/tmp/dataexpo_dl"
mkdir -p "$LOCAL_DIR" "$TMP_DIR"

declare -A FILE_IDS=(
  [1987]=1375005
  [1988]=1375004
  [1989]=1375003
  [1990]=1375002
  [1991]=1375001
  [1992]=1375000
  [1993]=1374999
  [1994]=1374998
  [1995]=1374997
  [1996]=1374996
  [2004]=1374925
  [2008]=1374917
)

hdfs dfs -mkdir -p /dataexpo

download_and_put() {
  local yr="$1"
  local hdfs_dir="$2"
  local keep_local="$3"
  local fid="${FILE_IDS[$yr]}"
  local bz="$TMP_DIR/${yr}.csv.bz2"
  echo "[DATA] Downloading ${yr}.csv.bz2 (Dataverse ID ${fid})..."
  curl -fSL --retry 5 --retry-delay 3 "https://dataverse.harvard.edu/api/access/datafile/${fid}" -o "$bz"
  if [ "$keep_local" = "yes" ]; then
    lbzip2 -dc "$bz" > "$LOCAL_DIR/${yr}.csv"
    hdfs dfs -put -f "$LOCAL_DIR/${yr}.csv" "${hdfs_dir}/${yr}.csv"
  else
    lbzip2 -dc "$bz" | hdfs dfs -put -f - "${hdfs_dir}/${yr}.csv"
  fi
  rm -f "$bz"
}

# Giu 1987.csv cuc bo cho che do local (BT01, BT15a) va nap ca 10 nam len HDFS /dataexpo
download_and_put 1987 /dataexpo yes
for yr in 1988 1989 1990 1991 1992 1993 1994 1995 1996; do
  download_and_put "$yr" /dataexpo no
done

if [ "$MODE" = "10y_plus" ]; then
  hdfs dfs -mkdir -p /dataexpo_extra
  download_and_put 2004 /dataexpo_extra no
  download_and_put 2008 /dataexpo_extra no

  echo "[DATA] Downloading carriers.csv (Dataverse ID 1374931)..."
  curl -fSL --retry 5 --retry-delay 3 "https://dataverse.harvard.edu/api/access/datafile/1374931" -o "$TMP_DIR/carriers_raw.csv"
  python3 - "$TMP_DIR/carriers_raw.csv" "$LOCAL_DIR/carriers.csv" <<'PY'
import csv, sys
src, dst = sys.argv[1], sys.argv[2]
with open(src, "r", encoding="utf-8", errors="replace", newline="") as fin, \
     open(dst, "w", encoding="utf-8", newline="") as fout:
    r = csv.reader(fin)
    for row in r:
        if len(row) >= 2:
            code = row[0].strip().replace(",", "")
            desc = row[1].strip().replace(",", " -")
            fout.write(f"{code},{desc}\n")
PY
  hdfs dfs -put -f "$LOCAL_DIR/carriers.csv" /dataexpo/carriers.csv
  rm -f "$TMP_DIR/carriers_raw.csv"
fi

echo "[DATA] Done. HDFS /dataexpo summary:"
hdfs dfs -ls /dataexpo
hdfs dfs -du -h /dataexpo
