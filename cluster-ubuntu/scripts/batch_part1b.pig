-- Batch Part 1B (Algebraic Combiners): Muc 6.2-6.6 & BT02-BT09 tren 10 nam 1987-1996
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

-- MUC 6.2: COUNT_STAR vs COUNT
m6_all = GROUP dataset ALL;
m6_cnt = FOREACH m6_all GENERATE COUNT_STAR(dataset) AS all_rows, COUNT(dataset.ArrDelay) AS has_arrdelay;
STORE m6_cnt INTO '/user/hadoopuser/muc6_2_count' USING PigStorage(',');

-- MUC 6.3: DISTINCT Origin theo hang (gom cap (Carrier, Origin) roi dem -> combiner an toan!)
m6_co = FOREACH dataset GENERATE UniqueCarrier AS Carrier, Origin;
m6_co_dist = DISTINCT m6_co;
m6_co_g = GROUP m6_co_dist BY Carrier;
m6_n_origin = FOREACH m6_co_g GENERATE group AS Carrier, COUNT_STAR(m6_co_dist) AS NOrigins;
STORE (ORDER m6_n_origin BY NOrigins DESC) INTO '/user/hadoopuser/muc6_3_distinct' USING PigStorage(',');

-- MUC 6.4 & BT04: So chuyen theo hang + ty trong % (CROSS) + Top 10 hang
bt04_g = GROUP dataset BY UniqueCarrier;
bt04_c = FOREACH bt04_g GENERATE group AS Carrier, COUNT_STAR(dataset) AS NFlights;
bt04_o = ORDER bt04_c BY NFlights DESC;
bt04_t = LIMIT bt04_o 10;
STORE bt04_t INTO '/user/hadoopuser/bt04_top10_carrier' USING PigStorage(',');

m6_gtot = GROUP bt04_c ALL;
m6_tot = FOREACH m6_gtot GENERATE SUM(bt04_c.NFlights) AS Total;
m6_x = CROSS bt04_c, m6_tot;
m6_share = FOREACH m6_x GENERATE bt04_c::Carrier AS Carrier, bt04_c::NFlights AS N,
           ROUND_TO(100.0 * bt04_c::NFlights / m6_tot::Total, 2) AS Pct;
STORE (ORDER m6_share BY Pct DESC) INTO '/user/hadoopuser/muc6_4_share' USING PigStorage(',');

-- MUC 6.6: JOIN Origin Total vs Late>15 (Top 10)
m6_g1 = GROUP valid BY Origin;
m6_ocnt = FOREACH m6_g1 GENERATE group AS Origin, COUNT_STAR(valid) AS N;
m6_late15 = FILTER valid BY ArrDelay > 15;
m6_g2 = GROUP m6_late15 BY Origin;
m6_olate = FOREACH m6_g2 GENERATE group AS Origin, COUNT_STAR(m6_late15) AS NLate;
m6_j = JOIN m6_ocnt BY Origin, m6_olate BY Origin;
m6_lrate = FOREACH m6_j GENERATE m6_ocnt::Origin AS Origin, m6_ocnt::N AS N,
           m6_olate::NLate AS NLate,
           ROUND_TO(100.0 * m6_olate::NLate / m6_ocnt::N, 2) AS PctLate15;
STORE (LIMIT (ORDER m6_lrate BY N DESC) 10) INTO '/user/hadoopuser/muc6_6_join' USING PigStorage(',');

-- BT02: So chuyen bay theo nam 1987-1996
bt02_p = FOREACH dataset GENERATE (int)Year AS YearInt;
bt02_g = GROUP bt02_p BY YearInt;
bt02_c = FOREACH bt02_g GENERATE group AS Year, COUNT_STAR(bt02_p) AS NFlights;
STORE (ORDER bt02_c BY Year ASC) INTO '/user/hadoopuser/q_year_count' USING PigStorage(',');

-- BT03: So chuyen bi huy theo thang
bt03_f = FILTER dataset BY Cancelled == '1';
bt03_p = FOREACH bt03_f GENERATE (int)Month AS MonthInt;
bt03_g = GROUP bt03_p BY MonthInt;
bt03_c = FOREACH bt03_g GENERATE group AS Month, COUNT_STAR(bt03_p) AS NCancelled;
STORE (ORDER bt03_c BY Month ASC) INTO '/user/hadoopuser/bt03_cancel_month' USING PigStorage(',');

-- BT05: 10 tuyen bay (Origin, Dest) nhieu chuyen nhat
bt05_g = GROUP dataset BY (Origin, Dest);
bt05_c = FOREACH bt05_g GENERATE group.Origin AS Origin, group.Dest AS Dest, COUNT_STAR(dataset) AS NFlights;
STORE (LIMIT (ORDER bt05_c BY NFlights DESC) 10) INTO '/user/hadoopuser/bt05_top10_route' USING PigStorage(',');

-- BT06: Do tre trung binh theo ngay trong tuan (DayOfWeek)
bt06_f = FILTER dataset BY ArrDelay IS NOT NULL;
bt06_p = FOREACH bt06_f GENERATE (int)DayOfWeek AS DowInt, ArrDelay;
bt06_g = GROUP bt06_p BY DowInt;
bt06_c = FOREACH bt06_g GENERATE group AS DayOfWeek, ROUND_TO(AVG(bt06_p.ArrDelay), 2) AS AvgArrDelay, COUNT_STAR(bt06_p) AS NFlights;
STORE (ORDER bt06_c BY DayOfWeek ASC) INTO '/user/hadoopuser/bt06_dow_delay' USING PigStorage(',');

-- BT07: Tong quang duong bay theo hang (Top 5)
bt07_p = FOREACH dataset GENERATE UniqueCarrier AS Carrier, (int)Distance AS Dist;
bt07_f = FILTER bt07_p BY Dist IS NOT NULL;
bt07_g = GROUP bt07_f BY Carrier;
bt07_c = FOREACH bt07_g GENERATE group AS Carrier, SUM(bt07_f.Dist) AS TotalDistance, COUNT_STAR(bt07_f) AS NFlights;
STORE (LIMIT (ORDER bt07_c BY TotalDistance DESC) 5) INTO '/user/hadoopuser/bt07_top5_distance' USING PigStorage(',');

-- BT08: So chuyen chuyen huong (Diverted == '1') theo nam
bt08_f = FILTER dataset BY Diverted == '1';
bt08_p = FOREACH bt08_f GENERATE (int)Year AS YearInt;
bt08_g = GROUP bt08_p BY YearInt;
bt08_c = FOREACH bt08_g GENERATE group AS Year, COUNT_STAR(bt08_p) AS NDiverted;
STORE (ORDER bt08_c BY Year ASC) INTO '/user/hadoopuser/bt08_diverted_year' USING PigStorage(',');

-- BT09: 5 chuyen bay tre nhieu nhat
bt09_f = FILTER dataset BY ArrDelay IS NOT NULL;
bt09_p = FOREACH bt09_f GENERATE Year, Month, DayofMonth, UniqueCarrier, Origin, Dest, ArrDelay;
STORE (LIMIT (ORDER bt09_p BY ArrDelay DESC) 5) INTO '/user/hadoopuser/bt09_top5_late_flights' USING PigStorage(',');
