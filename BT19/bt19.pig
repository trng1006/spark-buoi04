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

p = FOREACH dataset GENERATE (int)CRSDepTime AS CRSDepInt, DepDelay;
f = FILTER p BY CRSDepInt IS NOT NULL AND DepDelay IS NOT NULL;
h = FOREACH f GENERATE (CRSDepInt / 100) AS Hour, DepDelay;
hv = FILTER h BY Hour >= 0 AND Hour <= 23;
g = GROUP hv BY Hour;
c = FOREACH g GENERATE group AS Hour, ROUND_TO(AVG(hv.DepDelay), 2) AS AvgDepDelay, COUNT_STAR(hv) AS NFlights;
STORE (ORDER c BY Hour ASC) INTO '/user/hadoopuser/bt19_hour_dep_delay' USING PigStorage(',');
