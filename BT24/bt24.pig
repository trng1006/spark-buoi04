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

d = FOREACH dataset GENERATE
    CONCAT(CONCAT(CONCAT(CONCAT(Year, '-'),
        (SIZE(Month) == 1 ? CONCAT('0', Month) : Month)), '-'),
        (SIZE(DayofMonth) == 1 ? CONCAT('0', DayofMonth) : DayofMonth)) AS FlightDate;
g = GROUP d BY FlightDate;
c = FOREACH g GENERATE group AS FlightDate, COUNT_STAR(d) AS NFlights;
STORE (LIMIT (ORDER c BY NFlights DESC) 10) INTO '/user/hadoopuser/bt24_top10_days' USING PigStorage(',');
STORE (LIMIT (ORDER c BY NFlights ASC) 10) INTO '/user/hadoopuser/bt24_bot10_days' USING PigStorage(',');
