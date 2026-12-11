-- Batch Part 3 (Multi-Query): BT21, BT22, BT23, BT24 tren 10 nam 1987-1996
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

-- ================= BT21: San bay xuat phat (Origin) tre TB cao nhat cua moi hang =================
bt21_v = FILTER dataset BY ArrDelay IS NOT NULL AND UniqueCarrier IS NOT NULL AND Origin IS NOT NULL AND Origin != '';
bt21_g1 = GROUP bt21_v BY (UniqueCarrier, Origin);
bt21_avg = FOREACH bt21_g1 GENERATE group.UniqueCarrier AS Carrier,
           group.Origin AS Origin,
           ROUND_TO(AVG(bt21_v.ArrDelay), 2) AS AvgArr,
           COUNT_STAR(bt21_v) AS NFlights;
bt21_g2 = GROUP bt21_avg BY Carrier;
bt21_top = FOREACH bt21_g2 {
    ord = ORDER bt21_avg BY AvgArr DESC;
    t1 = LIMIT ord 1;
    GENERATE FLATTEN(t1);
};
bt21_flat = FOREACH bt21_top GENERATE $0 AS Carrier, $1 AS Origin, $2 AS AvgArr, $3 AS NFlights;
bt21_ord = ORDER bt21_flat BY AvgArr DESC;
STORE bt21_ord INTO '/user/hadoopuser/bt21_worst_origin' USING PigStorage(',');

-- ================= BT22: Xu huong ty le tre tren 15 phut theo nam (1987-1996) =================
-- Tinh song song 2 mau so de chung minh anh huong cua lua chon xu ly chuyen huy & NA:
--   (1) Mau so chuan: chuyen khong huy (Cancelled != '1') VA co ArrDelay hop le (IS NOT NULL)
--   (2) Mau so toan bo: moi chuyen trong nam (ke ca huy/chuyen huong/NA)
bt22_p = FOREACH dataset GENERATE (int)Year AS Year,
         (Cancelled != '1' AND ArrDelay IS NOT NULL ? 1 : 0) AS ValidDenom,
         (Cancelled != '1' AND ArrDelay IS NOT NULL AND ArrDelay > 15 ? 1 : 0) AS IsLate15;
bt22_g = GROUP bt22_p BY Year;
bt22_agg = FOREACH bt22_g GENERATE group AS Year,
           COUNT_STAR(bt22_p) AS TotalAll,
           SUM(bt22_p.ValidDenom) AS ValidFlights,
           SUM(bt22_p.IsLate15) AS NLate15,
           ROUND_TO(100.0 * SUM(bt22_p.IsLate15) / SUM(bt22_p.ValidDenom), 2) AS PctLate15_Valid,
           ROUND_TO(100.0 * SUM(bt22_p.IsLate15) / COUNT_STAR(bt22_p), 2) AS PctLate15_All;
bt22_o = ORDER bt22_agg BY Year ASC;
STORE bt22_o INTO '/user/hadoopuser/bt22_trend_late15' USING PigStorage(',');

-- ================= BT23: Danh gia chat luong du lieu (NA theo nam + so sanh loai bo vs thay bang 0) =================
bt23_p = FOREACH dataset GENERATE (int)Year AS Year,
         (ArrDelay IS NULL ? 1 : 0) AS MissArr,
         (DepDelay IS NULL ? 1 : 0) AS MissDep,
         (ArrDelay IS NULL OR DepDelay IS NULL ? 1 : 0) AS MissAny;
bt23_g = GROUP bt23_p BY Year;
bt23_na = FOREACH bt23_g GENERATE group AS Year,
          COUNT_STAR(bt23_p) AS TotalRows,
          SUM(bt23_p.MissArr) AS MissArrCnt,
          SUM(bt23_p.MissDep) AS MissDepCnt,
          SUM(bt23_p.MissAny) AS MissAnyCnt,
          ROUND_TO(100.0 * SUM(bt23_p.MissAny) / COUNT_STAR(bt23_p), 3) AS PctMissAny;
bt23_na_o = ORDER bt23_na BY Year ASC;
STORE bt23_na_o INTO '/user/hadoopuser/bt23_na_yearly' USING PigStorage(',');

-- So sanh 2 cach xu ly cho Bai 5 (Ty le tre theo thang) va Bai 3 (AVG ArrDelay theo hang):
-- So sanh tren Bai 3: (a) loai bo null vs (b) thay null = 0
bt23_cmp_p = FOREACH dataset GENERATE UniqueCarrier AS Carrier,
             ArrDelay,
             (ArrDelay IS NULL ? 0 : ArrDelay) AS ArrDelayZero;
bt23_cmp_g = GROUP bt23_cmp_p BY Carrier;
bt23_cmp = FOREACH bt23_cmp_g {
    non_null = FILTER bt23_cmp_p BY ArrDelay IS NOT NULL;
    GENERATE group AS Carrier,
             COUNT_STAR(bt23_cmp_p) AS TotalAll,
             COUNT_STAR(non_null) AS ValidCnt,
             ROUND_TO(AVG(non_null.ArrDelay), 3) AS AvgDropNull,
             ROUND_TO(AVG(bt23_cmp_p.ArrDelayZero), 3) AS AvgFillZero;
};
bt23_cmp_o = ORDER bt23_cmp BY AvgDropNull ASC;
STORE bt23_cmp_o INTO '/user/hadoopuser/bt23_drop_vs_zero' USING PigStorage(',');

-- ================= BT24: Thong ke theo ngay (yyyy-mm-dd) =================
bt24_d = FOREACH dataset GENERATE
         CONCAT(CONCAT(CONCAT(CONCAT(Year, '-'),
             (SIZE(Month) == 1 ? CONCAT('0', Month) : Month)), '-'),
             (SIZE(DayofMonth) == 1 ? CONCAT('0', DayofMonth) : DayofMonth)) AS FlightDate;
bt24_g = GROUP bt24_d BY FlightDate;
bt24_c = FOREACH bt24_g GENERATE group AS FlightDate, COUNT_STAR(bt24_d) AS NFlights;
bt24_desc = ORDER bt24_c BY NFlights DESC;
bt24_top10 = LIMIT bt24_desc 10;
bt24_asc = ORDER bt24_c BY NFlights ASC;
bt24_bot10 = LIMIT bt24_asc 10;
STORE bt24_top10 INTO '/user/hadoopuser/bt24_top10_days' USING PigStorage(',');
STORE bt24_bot10 INTO '/user/hadoopuser/bt24_bot10_days' USING PigStorage(',');
