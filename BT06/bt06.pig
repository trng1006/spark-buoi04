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

f = FILTER dataset BY ArrDelay IS NOT NULL;
p = FOREACH f GENERATE (int)DayOfWeek AS DowInt, ArrDelay;
g = GROUP p BY DowInt;
c = FOREACH g GENERATE group AS DayOfWeek, ROUND_TO(AVG(p.ArrDelay), 2) AS AvgArrDelay, COUNT_STAR(p) AS NFlights;
o = ORDER c BY DayOfWeek ASC;
STORE o INTO '/user/hadoopuser/bt06_dow_delay' USING PigStorage(',');
