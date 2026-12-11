-- Batch Part 2B (Algebraic Combiners): BT16, BT17, BT18, BT19 tren 10 nam 1987-1996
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

-- BT16: Tong ArrDelay duong theo nam 1987-1996
bt16_f = FILTER dataset BY ArrDelay IS NOT NULL AND ArrDelay > 0;
bt16_p = FOREACH bt16_f GENERATE (int)Year AS YearInt, ArrDelay;
bt16_g = GROUP bt16_p BY YearInt;
bt16_s = FOREACH bt16_g GENERATE group AS Year, SUM(bt16_p.ArrDelay) AS TotalArrDelayMin, COUNT_STAR(bt16_p) AS NLateFlights;
STORE (ORDER bt16_s BY Year ASC) INTO '/user/hadoopuser/bt16_year_delay' USING PigStorage(',');

-- BT17: Ty le huy chuyen theo thang (12 thang)
bt17_p = FOREACH dataset GENERATE (int)Month AS Month, (Cancelled == '1' ? 1 : 0) AS IsCancel;
bt17_g = GROUP bt17_p BY Month;
bt17_c = FOREACH bt17_g GENERATE group AS Month,
         COUNT_STAR(bt17_p) AS TotalFlights,
         SUM(bt17_p.IsCancel) AS CancelledFlights,
         ROUND_TO(100.0 * SUM(bt17_p.IsCancel) / COUNT_STAR(bt17_p), 4) AS CancelPct;
STORE (ORDER bt17_c BY Month ASC) INTO '/user/hadoopuser/bt17_month_cancel_rate' USING PigStorage(',');

-- BT18: 10 san bay den (Dest) dong nhat
bt18_f = FILTER dataset BY Dest IS NOT NULL AND Dest != '';
bt18_g = GROUP bt18_f BY Dest;
bt18_c = FOREACH bt18_g GENERATE group AS Dest, COUNT_STAR(bt18_f) AS NArrivals;
STORE (LIMIT (ORDER bt18_c BY NArrivals DESC) 10) INTO '/user/hadoopuser/bt18_top10_dest' USING PigStorage(',');

-- BT19: Do tre khoi hanh (DepDelay) trung binh theo gio du kien (0-23)
bt19_p = FOREACH dataset GENERATE (int)CRSDepTime AS CRSDepInt, DepDelay;
bt19_f = FILTER bt19_p BY CRSDepInt IS NOT NULL AND DepDelay IS NOT NULL;
bt19_h = FOREACH bt19_f GENERATE (CRSDepInt / 100) AS Hour, DepDelay;
bt19_hv = FILTER bt19_h BY Hour >= 0 AND Hour <= 23;
bt19_g = GROUP bt19_hv BY Hour;
bt19_c = FOREACH bt19_g GENERATE group AS Hour,
         ROUND_TO(AVG(bt19_hv.DepDelay), 2) AS AvgDepDelay,
         COUNT_STAR(bt19_hv) AS NFlights;
STORE (ORDER bt19_c BY Hour ASC) INTO '/user/hadoopuser/bt19_hour_dep_delay' USING PigStorage(',');
