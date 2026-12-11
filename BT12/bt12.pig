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

-- Phan 1: Kiem tra CancellationCode tren 1987-1996
p = FOREACH dataset GENERATE (int)Year AS YearInt, Cancelled, CancellationCode;
g = GROUP p BY YearInt;
chk = FOREACH g {
    has_cc = FILTER p BY CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA';
    canc = FILTER p BY Cancelled == '1';
    GENERATE group AS Year, COUNT_STAR(p) AS TotalFlights, COUNT_STAR(canc) AS CancelledFlights, COUNT_STAR(has_cc) AS HasCancelCode;
};
ord = ORDER chk BY Year ASC;
STORE ord INTO '/user/hadoopuser/bt12_check_87_96' USING PigStorage(',');
