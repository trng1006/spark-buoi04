-- Batch Part 2A-1 (2 branches max, safe heap): BT11 & BT12 (1987-1996)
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

bt11_p = FOREACH dataset GENERATE UniqueCarrier AS Carrier, (Cancelled == '1' ? 1 : 0) AS IsCancel;
bt11_g = GROUP bt11_p BY Carrier;
bt11_calc = FOREACH bt11_g GENERATE group AS Carrier,
            COUNT_STAR(bt11_p) AS TotalFlights,
            SUM(bt11_p.IsCancel) AS CancelledFlights,
            ROUND_TO(100.0 * SUM(bt11_p.IsCancel) / COUNT_STAR(bt11_p), 4) AS CancelPct;
bt11_flt = FILTER bt11_calc BY TotalFlights >= 10000L;
STORE (ORDER bt11_flt BY CancelPct DESC) INTO '/user/hadoopuser/bt11_cancel_rate_carrier' USING PigStorage(',');

bt12_p = FOREACH dataset GENERATE (int)Year AS YearInt,
         (Cancelled == '1' ? 1 : 0) AS IsCancel,
         (CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA' ? 1 : 0) AS HasCC;
bt12_g = GROUP bt12_p BY YearInt;
bt12_chk = FOREACH bt12_g GENERATE group AS Year,
           COUNT_STAR(bt12_p) AS TotalFlights,
           SUM(bt12_p.IsCancel) AS CancelledFlights,
           SUM(bt12_p.HasCC) AS HasCancelCode;
STORE (ORDER bt12_chk BY Year ASC) INTO '/user/hadoopuser/bt12_check_87_96' USING PigStorage(',');
