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

p = FOREACH dataset GENERATE (int)Year AS Year,
    (Cancelled != '1' AND ArrDelay IS NOT NULL ? 1 : 0) AS ValidDenom,
    (Cancelled != '1' AND ArrDelay IS NOT NULL AND ArrDelay > 15 ? 1 : 0) AS IsLate15;
g = GROUP p BY Year;
agg = FOREACH g GENERATE group AS Year, COUNT_STAR(p) AS TotalAll, SUM(p.ValidDenom) AS ValidFlights,
      SUM(p.IsLate15) AS NLate15,
      ROUND_TO(100.0 * SUM(p.IsLate15) / SUM(p.ValidDenom), 2) AS PctLate15_Valid,
      ROUND_TO(100.0 * SUM(p.IsLate15) / COUNT_STAR(p), 2) AS PctLate15_All;
STORE (ORDER agg BY Year ASC) INTO '/user/hadoopuser/bt22_trend_late15' USING PigStorage(',');
