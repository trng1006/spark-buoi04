-- Batch Part 2B-2 (2 branches max): BT18 & BT19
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

bt18_f = FILTER dataset BY Dest IS NOT NULL AND Dest != '';
bt18_g = GROUP bt18_f BY Dest;
bt18_c = FOREACH bt18_g GENERATE group AS Dest, COUNT_STAR(bt18_f) AS NArrivals;
STORE (LIMIT (ORDER bt18_c BY NArrivals DESC) 10) INTO '/user/hadoopuser/bt18_top10_dest' USING PigStorage(',');

bt19_p = FOREACH dataset GENERATE (int)CRSDepTime AS CRSDepInt, DepDelay;
bt19_f = FILTER bt19_p BY CRSDepInt IS NOT NULL AND DepDelay IS NOT NULL;
bt19_h = FOREACH bt19_f GENERATE (CRSDepInt / 100) AS Hour, DepDelay;
bt19_hv = FILTER bt19_h BY Hour >= 0 AND Hour <= 23;
bt19_g = GROUP bt19_hv BY Hour;
bt19_c = FOREACH bt19_g GENERATE group AS Hour,
         ROUND_TO(AVG(bt19_hv.DepDelay), 2) AS AvgDepDelay,
         COUNT_STAR(bt19_hv) AS NFlights;
STORE (ORDER bt19_c BY Hour ASC) INTO '/user/hadoopuser/bt19_hour_dep_delay' USING PigStorage(',');
