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

f = FILTER dataset BY ArrDelay IS NOT NULL AND ArrDelay > 0;
p = FOREACH f GENERATE (int)Year AS YearInt, ArrDelay;
g = GROUP p BY YearInt;
s = FOREACH g GENERATE group AS Year, SUM(p.ArrDelay) AS TotalArrDelayMin, COUNT_STAR(p) AS NLateFlights;
STORE (ORDER s BY Year ASC) INTO '/user/hadoopuser/bt16_year_delay' USING PigStorage(',');
