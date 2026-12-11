#!/usr/bin/env python3
"""BT25: Viet lai Bai 3 (5 hang co ArrDelay trung binh thap nhat) bang PySpark DataFrame va do thoi gian."""
import time
from pyspark.sql import SparkSession
from pyspark.sql import functions as F

t0 = time.perf_counter()

spark = (
    SparkSession.builder
    .appName("BT25_PySpark_Bai3_Compare_Pig")
    .master("local[*]")
    .config("spark.driver.memory", "3g")
    .getOrCreate()
)
spark.sparkContext.setLogLevel("WARN")

paths = [f"hdfs://hadoop-master:9000/dataexpo/{y}.csv" for y in range(1987, 1997)]
df = (
    spark.read
    .option("header", "true")
    .option("nullValue", "NA")
    .csv(paths)
)

valid = (
    df.select(
        F.col("UniqueCarrier").alias("Carrier"),
        F.col("ArrDelay").cast("int").alias("ArrDelay"),
        F.col("DepDelay").cast("int").alias("DepDelay"),
    )
    .filter(F.col("ArrDelay").isNotNull() & F.col("DepDelay").isNotNull())
)

best5 = (
    valid.groupBy("Carrier")
    .agg(
        F.round(F.avg("ArrDelay"), 2).alias("AvgArr"),
        F.count("*").alias("NFlights"),
    )
    .orderBy(F.col("AvgArr").asc())
    .limit(5)
)

rows = best5.collect()
elapsed = time.perf_counter() - t0

print("=== PySpark DataFrame Result (Top 5 Lowest Avg ArrDelay, 1987-1996) ===")
print("Carrier,AvgArr,NFlights")
for r in rows:
    print(f"{r['Carrier']},{r['AvgArr']:.2f},{r['NFlights']}")
print(f"PYSPARK_ELAPSED_SEC={elapsed:.2f}")

spark.stop()
