-- Batch Part 1 (Multi-Query): Thuc hanh Chinh Bai 1-5, Muc 6.2-6.6, va BT02-BT09 tren 10 nam 1987-1996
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

-- ================= BAI 1 (Muc C.5): Tong thoi gian tre duong theo thang (dung dataset) =================
b1_rec = FOREACH dataset GENERATE (int)Month AS Month, ArrDelay, DepDelay;
b1_grp = GROUP b1_rec BY Month;
b1_delay = FOREACH b1_grp {
    arr_pos = FILTER b1_rec BY ArrDelay > 0;
    dep_pos = FILTER b1_rec BY DepDelay > 0;
    GENERATE group AS Month,
             SUM(arr_pos.ArrDelay) AS ArrDelay,
             SUM(dep_pos.DepDelay) AS DepDelay;
};
b1_sorted = ORDER b1_delay BY Month ASC;
STORE b1_sorted INTO '/user/hadoopuser/bai1_month_delay' USING PigStorage(',');

-- ================= BAI 2 (Muc C.5): Thang co tong thoi gian tre lon nhat (dung valid) =================
b2_rec = FOREACH valid GENERATE (int)Month AS Month, ArrDelay, DepDelay;
b2_grp = GROUP b2_rec BY Month;
b2_totals = FOREACH b2_grp {
    arr_pos = FILTER b2_rec BY ArrDelay > 0;
    dep_pos = FILTER b2_rec BY DepDelay > 0;
    GENERATE group AS Month,
             SUM(arr_pos.ArrDelay) AS SumArr,
             SUM(dep_pos.DepDelay) AS SumDep;
};
b2_big_arr = ORDER b2_totals BY SumArr DESC;
b2_big_dep = ORDER b2_totals BY SumDep DESC;
STORE b2_big_arr INTO '/user/hadoopuser/bai2_max_arr' USING PigStorage(',');
STORE b2_big_dep INTO '/user/hadoopuser/bai2_max_dep' USING PigStorage(',');

-- ================= BAI 3 (Muc C.5): 5 hang bay co ArrDelay trung binh thap nhat =================
b3_raw = FOREACH valid GENERATE UniqueCarrier AS Carrier, ArrDelay;
b3_grp = GROUP b3_raw BY Carrier;
b3_avg = FOREACH b3_grp GENERATE group AS Carrier,
         ROUND_TO(AVG(b3_raw.ArrDelay), 2) AS AvgArr,
         COUNT_STAR(b3_raw) AS NFlights;
b3_sorted = ORDER b3_avg BY AvgArr ASC;
b3_best5 = LIMIT b3_sorted 5;
STORE b3_best5 INTO '/user/hadoopuser/bai3_best5_carrier' USING PigStorage(',');

-- ================= BAI 4 (Muc C.5): 10 san bay xuat phat co tong ArrDelay duong cao nhat =================
b4_late = FILTER dataset BY ArrDelay IS NOT NULL AND ArrDelay > 0 AND Origin IS NOT NULL AND Origin != '';
b4_grp = GROUP b4_late BY Origin;
b4_tot = FOREACH b4_grp GENERATE group AS Origin,
         SUM(b4_late.ArrDelay) AS TotArrDelay,
         COUNT_STAR(b4_late) AS NLate;
b4_sorted = ORDER b4_tot BY TotArrDelay DESC;
b4_top10 = LIMIT b4_sorted 10;
STORE b4_top10 INTO '/user/hadoopuser/bai4_top10_origin' USING PigStorage(',');

-- ================= BAI 5 (Muc C.5): Ty le chuyen bay bi tre theo thang (loai Cancelled == '1') =================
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

-- ================= MUC 6.2 - 6.6: Ky thuat Pig Latin =================
m6_all = GROUP dataset ALL;
m6_cnt = FOREACH m6_all GENERATE COUNT_STAR(dataset) AS all_rows, COUNT(dataset.ArrDelay) AS has_arrdelay;
STORE m6_cnt INTO '/user/hadoopuser/muc6_2_count' USING PigStorage(',');

m6_car = GROUP dataset BY UniqueCarrier;
m6_n_origin = FOREACH m6_car {
    o = DISTINCT dataset.Origin;
    GENERATE group AS Carrier, COUNT(o) AS NOrigins;
};
m6_n_origin_ord = ORDER m6_n_origin BY NOrigins DESC;
STORE m6_n_origin_ord INTO '/user/hadoopuser/muc6_3_distinct' USING PigStorage(',');

m6_per = FOREACH m6_car GENERATE group AS Carrier, COUNT_STAR(dataset) AS N;
m6_gtot = GROUP m6_per ALL;
m6_tot = FOREACH m6_gtot GENERATE SUM(m6_per.N) AS Total;
m6_x = CROSS m6_per, m6_tot;
m6_share = FOREACH m6_x GENERATE m6_per::Carrier AS Carrier, m6_per::N AS N,
           ROUND_TO(100.0 * m6_per::N / m6_tot::Total, 2) AS Pct;
m6_share_ord = ORDER m6_share BY Pct DESC;
STORE m6_share_ord INTO '/user/hadoopuser/muc6_4_share' USING PigStorage(',');

m6_g1 = GROUP valid BY Origin;
m6_ocnt = FOREACH m6_g1 GENERATE group AS Origin, COUNT_STAR(valid) AS N;
m6_late15 = FILTER valid BY ArrDelay > 15;
m6_g2 = GROUP m6_late15 BY Origin;
m6_olate = FOREACH m6_g2 GENERATE group AS Origin, COUNT_STAR(m6_late15) AS NLate;
m6_j = JOIN m6_ocnt BY Origin, m6_olate BY Origin;
m6_lrate = FOREACH m6_j GENERATE m6_ocnt::Origin AS Origin, m6_ocnt::N AS N,
           m6_olate::NLate AS NLate,
           ROUND_TO(100.0 * m6_olate::NLate / m6_ocnt::N, 2) AS PctLate15;
m6_lrate_ord = ORDER m6_lrate BY N DESC;
m6_lrate_top10 = LIMIT m6_lrate_ord 10;
STORE m6_lrate_top10 INTO '/user/hadoopuser/muc6_6_join' USING PigStorage(',');

-- ================= BT02: So chuyen bay theo nam 1987-1996 =================
bt02_p = FOREACH dataset GENERATE (int)Year AS YearInt;
bt02_g = GROUP bt02_p BY YearInt;
bt02_c = FOREACH bt02_g GENERATE group AS Year, COUNT_STAR(bt02_p) AS NFlights;
bt02_o = ORDER bt02_c BY Year ASC;
STORE bt02_o INTO '/user/hadoopuser/q_year_count' USING PigStorage(',');

-- ================= BT03: So chuyen bi huy theo thang =================
bt03_f = FILTER dataset BY Cancelled == '1';
bt03_p = FOREACH bt03_f GENERATE (int)Month AS MonthInt;
bt03_g = GROUP bt03_p BY MonthInt;
bt03_c = FOREACH bt03_g GENERATE group AS Month, COUNT_STAR(bt03_p) AS NCancelled;
bt03_o = ORDER bt03_c BY Month ASC;
STORE bt03_o INTO '/user/hadoopuser/bt03_cancel_month' USING PigStorage(',');

-- ================= BT04 (& BT10): 10 hang co nhieu chuyen nhat =================
bt04_g = GROUP dataset BY UniqueCarrier;
bt04_c = FOREACH bt04_g GENERATE group AS Carrier, COUNT_STAR(dataset) AS NFlights;
bt04_o = ORDER bt04_c BY NFlights DESC;
bt04_t = LIMIT bt04_o 10;
STORE bt04_t INTO '/user/hadoopuser/bt04_top10_carrier' USING PigStorage(',');

-- ================= BT05: 10 tuyen bay (Origin, Dest) nhieu chuyen nhat =================
bt05_g = GROUP dataset BY (Origin, Dest);
bt05_c = FOREACH bt05_g GENERATE group.Origin AS Origin, group.Dest AS Dest, COUNT_STAR(dataset) AS NFlights;
bt05_o = ORDER bt05_c BY NFlights DESC;
bt05_t = LIMIT bt05_o 10;
STORE bt05_t INTO '/user/hadoopuser/bt05_top10_route' USING PigStorage(',');

-- ================= BT06: Do tre trung binh theo ngay trong tuan (DayOfWeek) =================
bt06_f = FILTER dataset BY ArrDelay IS NOT NULL;
bt06_p = FOREACH bt06_f GENERATE (int)DayOfWeek AS DowInt, ArrDelay;
bt06_g = GROUP bt06_p BY DowInt;
bt06_c = FOREACH bt06_g GENERATE group AS DayOfWeek,
         ROUND_TO(AVG(bt06_p.ArrDelay), 2) AS AvgArrDelay,
         COUNT_STAR(bt06_p) AS NFlights;
bt06_o = ORDER bt06_c BY DayOfWeek ASC;
STORE bt06_o INTO '/user/hadoopuser/bt06_dow_delay' USING PigStorage(',');

-- ================= BT07: Tong quang duong bay theo hang (Top 5) =================
bt07_p = FOREACH dataset GENERATE UniqueCarrier AS Carrier, (int)Distance AS Dist;
bt07_f = FILTER bt07_p BY Dist IS NOT NULL;
bt07_g = GROUP bt07_f BY Carrier;
bt07_c = FOREACH bt07_g GENERATE group AS Carrier, SUM(bt07_f.Dist) AS TotalDistance, COUNT_STAR(bt07_f) AS NFlights;
bt07_o = ORDER bt07_c BY TotalDistance DESC;
bt07_t = LIMIT bt07_o 5;
STORE bt07_t INTO '/user/hadoopuser/bt07_top5_distance' USING PigStorage(',');

-- ================= BT08: So chuyen chuyen huong (Diverted == '1') theo nam =================
bt08_f = FILTER dataset BY Diverted == '1';
bt08_p = FOREACH bt08_f GENERATE (int)Year AS YearInt;
bt08_g = GROUP bt08_p BY YearInt;
bt08_c = FOREACH bt08_g GENERATE group AS Year, COUNT_STAR(bt08_p) AS NDiverted;
bt08_o = ORDER bt08_c BY Year ASC;
STORE bt08_o INTO '/user/hadoopuser/bt08_diverted_year' USING PigStorage(',');

-- ================= BT09: 5 chuyen bay tre nhieu nhat =================
bt09_f = FILTER dataset BY ArrDelay IS NOT NULL;
bt09_p = FOREACH bt09_f GENERATE Year, Month, DayofMonth, UniqueCarrier, Origin, Dest, ArrDelay;
bt09_o = ORDER bt09_p BY ArrDelay DESC;
bt09_t = LIMIT bt09_o 5;
STORE bt09_t INTO '/user/hadoopuser/bt09_top5_late_flights' USING PigStorage(',');
