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

v = FILTER dataset BY ArrDelay IS NOT NULL AND UniqueCarrier IS NOT NULL AND Origin IS NOT NULL AND Origin != '';
g1 = GROUP v BY (UniqueCarrier, Origin);
avg_tbl = FOREACH g1 GENERATE group.UniqueCarrier AS Carrier, group.Origin AS Origin,
          ROUND_TO(AVG(v.ArrDelay), 2) AS AvgArr, COUNT_STAR(v) AS NFlights;
g2 = GROUP avg_tbl BY Carrier;
top = FOREACH g2 {
    ord = ORDER avg_tbl BY AvgArr DESC;
    t1 = LIMIT ord 1;
    GENERATE FLATTEN(t1);
};
flat = FOREACH top GENERATE $0 AS Carrier, $1 AS Origin, $2 AS AvgArr, $3 AS NFlights;
STORE (ORDER flat BY AvgArr DESC) INTO '/user/hadoopuser/bt21_worst_origin' USING PigStorage(',');
