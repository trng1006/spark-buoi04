-- Batch Part 2B-1 (2 branches max): BT16 & BT17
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

bt16_f = FILTER dataset BY ArrDelay IS NOT NULL AND ArrDelay > 0;
bt16_p = FOREACH bt16_f GENERATE (int)Year AS YearInt, ArrDelay;
bt16_g = GROUP bt16_p BY YearInt;
bt16_s = FOREACH bt16_g GENERATE group AS Year, SUM(bt16_p.ArrDelay) AS TotalArrDelayMin, COUNT_STAR(bt16_p) AS NLateFlights;
STORE (ORDER bt16_s BY Year ASC) INTO '/user/hadoopuser/bt16_year_delay' USING PigStorage(',');

bt17_p = FOREACH dataset GENERATE (int)Month AS Month, (Cancelled == '1' ? 1 : 0) AS IsCancel;
bt17_g = GROUP bt17_p BY Month;
bt17_c = FOREACH bt17_g GENERATE group AS Month,
         COUNT_STAR(bt17_p) AS TotalFlights,
         SUM(bt17_p.IsCancel) AS CancelledFlights,
         ROUND_TO(100.0 * SUM(bt17_p.IsCancel) / COUNT_STAR(bt17_p), 4) AS CancelPct;
STORE (ORDER bt17_c BY Month ASC) INTO '/user/hadoopuser/bt17_month_cancel_rate' USING PigStorage(',');
