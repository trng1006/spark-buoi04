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

joined = JOIN b3_best5 BY Carrier LEFT OUTER, carriers BY Code;
out = FOREACH joined GENERATE b3_best5::Carrier AS Code,
      (carriers::Description IS NOT NULL ? carriers::Description : 'Unknown') AS CarrierName,
      b3_best5::AvgArr AS AvgArr, b3_best5::NFlights AS NFlights;
STORE (ORDER out BY AvgArr ASC) INTO '/user/hadoopuser/bt13_join_carriers' USING PigStorage(',');

cog = COGROUP b3_best5 BY Carrier INNER, carriers BY Code;
STORE cog INTO '/user/hadoopuser/bt13_cogroup_demo' USING PigStorage('|');
