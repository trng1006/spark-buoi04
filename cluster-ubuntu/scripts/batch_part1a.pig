-- Batch Part 1A (Algebraic Combiners): Bai 1-5 & Muc 6.2-6.6 tren 10 nam 1987-1996
SET default_parallel 4;

dataset_raw = LOAD '/dataexpo/{1987,1988,1989,1990,1991,1992,1993,1994,1995,1996}.csv'
    USING PigStorage(',') AS (
        Year:chararray, Month:chararray, DayofMonth:chararray, DayOfWeek:chararray,
        DepTime:chararray, CRSDepTime:chararray, ArrTime:chararray, CRSArrTime:chararray,
        UniqueCarrier:chararray, FlightNum:chararray, TailNum:chararray,
        ActualElapsedTime:chararray, CRSElapsedTime:chararray, AirTime:chararray,
        ArrDelay:int, DepDelay:int, Origin:chararray, Dest:chararray,
        Distance:chararray, TaxiIn:chararray, TaxiOut:chararray,
        Cancelled:chararray, CancellationCode:chararray, Diverted:chararray,
        CarrierDelay:chararray, WeatherDelay:int, NASDelay:chararray,
        SecurityDelay:chararray, LateAircraftDelay:chararray
    );

dataset = FILTER dataset_raw BY Year != 'Year';
valid = FILTER dataset BY (ArrDelay IS NOT NULL) AND (DepDelay IS NOT NULL);

-- BAI 1: Tong thoi gian tre duong theo thang (dung dataset, map-side combiner bang SUM)
b1_rec = FOREACH dataset GENERATE (int)Month AS Month,
         (ArrDelay IS NOT NULL AND ArrDelay > 0 ? (long)ArrDelay : 0L) AS ArrPos,
         (DepDelay IS NOT NULL AND DepDelay > 0 ? (long)DepDelay : 0L) AS DepPos;
b1_grp = GROUP b1_rec BY Month;
b1_delay = FOREACH b1_grp GENERATE group AS Month, SUM(b1_rec.ArrPos) AS ArrDelay, SUM(b1_rec.DepPos) AS DepDelay;
b1_sorted = ORDER b1_delay BY Month ASC;
STORE b1_sorted INTO '/user/hadoopuser/bai1_month_delay' USING PigStorage(',');

-- BAI 2: Thang co tong thoi gian tre lon nhat (dung valid, map-side combiner bang SUM)
b2_rec = FOREACH valid GENERATE (int)Month AS Month,
         (ArrDelay > 0 ? (long)ArrDelay : 0L) AS ArrPos,
         (DepDelay > 0 ? (long)DepDelay : 0L) AS DepPos;
b2_grp = GROUP b2_rec BY Month;
b2_totals = FOREACH b2_grp GENERATE group AS Month, SUM(b2_rec.ArrPos) AS SumArr, SUM(b2_rec.DepPos) AS SumDep;
b2_big_arr = ORDER b2_totals BY SumArr DESC;
b2_big_dep = ORDER b2_totals BY SumDep DESC;
STORE b2_big_arr INTO '/user/hadoopuser/bai2_max_arr' USING PigStorage(',');
STORE b2_big_dep INTO '/user/hadoopuser/bai2_max_dep' USING PigStorage(',');

-- BAI 3: 5 hang bay co ArrDelay TB thap nhat
b3_raw = FOREACH valid GENERATE UniqueCarrier AS Carrier, ArrDelay;
b3_grp = GROUP b3_raw BY Carrier;
b3_avg = FOREACH b3_grp GENERATE group AS Carrier,
         ROUND_TO(AVG(b3_raw.ArrDelay), 2) AS AvgArr,
         COUNT_STAR(b3_raw) AS NFlights;
b3_sorted = ORDER b3_avg BY AvgArr ASC;
b3_best5 = LIMIT b3_sorted 5;
STORE b3_best5 INTO '/user/hadoopuser/bai3_best5_carrier' USING PigStorage(',');

-- BAI 4: 10 san bay xuat phat co tong ArrDelay duong cao nhat
b4_late = FILTER dataset BY ArrDelay IS NOT NULL AND ArrDelay > 0 AND Origin IS NOT NULL AND Origin != '';
b4_grp = GROUP b4_late BY Origin;
b4_tot = FOREACH b4_grp GENERATE group AS Origin, SUM(b4_late.ArrDelay) AS TotArrDelay, COUNT_STAR(b4_late) AS NLate;
b4_sorted = ORDER b4_tot BY TotArrDelay DESC;
b4_top10 = LIMIT b4_sorted 10;
STORE b4_top10 INTO '/user/hadoopuser/bai4_top10_origin' USING PigStorage(',');

-- BAI 5: Ty le chuyen bay bi tre theo thang (loai Cancelled == '1')
b5_flights = FILTER dataset BY Cancelled != '1';
b5_raw = FOREACH b5_flights GENERATE (int)Month AS M,
         (((ArrDelay IS NOT NULL AND ArrDelay > 0) OR
           (DepDelay IS NOT NULL AND DepDelay > 0)) ? 1 : 0) AS IsDelay;
b5_grp = GROUP b5_raw BY M;
b5_rate = FOREACH b5_grp GENERATE group AS Month,
          COUNT_STAR(b5_raw) AS NFlights,
          ROUND_TO(100.0 * SUM(b5_raw.IsDelay) / COUNT_STAR(b5_raw), 2) AS DelayPct;
b5_sorted = ORDER b5_rate BY Month ASC;
STORE b5_sorted INTO '/user/hadoopuser/bai5_month_delay_rate' USING PigStorage(',');
