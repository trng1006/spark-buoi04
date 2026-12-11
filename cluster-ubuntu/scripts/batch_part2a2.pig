-- Batch Part 2A-2 (2 branches max, safe heap): BT13 (JOIN & COGROUP) & BT14 (Level per carrier)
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

b3_raw = FOREACH valid GENERATE UniqueCarrier AS Carrier, ArrDelay;
b3_grp = GROUP b3_raw BY Carrier;
b3_avg = FOREACH b3_grp GENERATE group AS Carrier, ROUND_TO(AVG(b3_raw.ArrDelay), 2) AS AvgArr, COUNT_STAR(b3_raw) AS NFlights;
b3_best5 = LIMIT (ORDER b3_avg BY AvgArr ASC) 5;

carriers_raw = LOAD '/dataexpo/carriers.csv' USING PigStorage(',') AS (Code:chararray, Description:chararray);
carriers = FILTER carriers_raw BY Code != 'Code';

bt13_join = JOIN b3_best5 BY Carrier LEFT OUTER, carriers BY Code;
bt13_out = FOREACH bt13_join GENERATE b3_best5::Carrier AS Code,
           (carriers::Description IS NOT NULL ? carriers::Description : 'Unknown') AS CarrierName,
           b3_best5::AvgArr AS AvgArr, b3_best5::NFlights AS NFlights;
STORE (ORDER bt13_out BY AvgArr ASC) INTO '/user/hadoopuser/bt13_join_carriers' USING PigStorage(',');

bt13_cog = COGROUP b3_best5 BY Carrier INNER, carriers BY Code;
STORE bt13_cog INTO '/user/hadoopuser/bt13_cogroup_demo' USING PigStorage('|');

bt14_v = FILTER dataset BY ArrDelay IS NOT NULL AND UniqueCarrier IS NOT NULL AND UniqueCarrier != '';
bt14_lvl = FOREACH bt14_v GENERATE UniqueCarrier AS Carrier,
           (ArrDelay <= 0 ? 1 : 0) AS IsDungGio,
           (ArrDelay > 0 AND ArrDelay <= 15 ? 1 : 0) AS IsTreNhe,
           (ArrDelay > 15 ? 1 : 0) AS IsTreNang;
bt14_g = GROUP bt14_lvl BY Carrier;
bt14_agg = FOREACH bt14_g GENERATE group AS Carrier,
           COUNT_STAR(bt14_lvl) AS TotalValid,
           SUM(bt14_lvl.IsDungGio) AS NDungGio,
           SUM(bt14_lvl.IsTreNhe) AS NTreNhe,
           SUM(bt14_lvl.IsTreNang) AS NTreNang,
           ROUND_TO(100.0 * SUM(bt14_lvl.IsDungGio) / COUNT_STAR(bt14_lvl), 2) AS PctDungGio,
           ROUND_TO(100.0 * SUM(bt14_lvl.IsTreNhe) / COUNT_STAR(bt14_lvl), 2) AS PctTreNhe,
           ROUND_TO(100.0 * SUM(bt14_lvl.IsTreNang) / COUNT_STAR(bt14_lvl), 2) AS PctTreNang;
STORE (ORDER bt14_agg BY TotalValid DESC) INTO '/user/hadoopuser/bt14_level_carrier' USING PigStorage(',');
