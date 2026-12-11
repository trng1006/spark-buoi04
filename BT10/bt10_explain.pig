-- BT10: EXPLAIN ke hoach thuc thi cua Bai tap 4 (Top 10 hang nhieu chuyen nhat)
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
bt04_grp = GROUP dataset BY UniqueCarrier;
bt04_cnt = FOREACH bt04_grp GENERATE group AS Carrier, COUNT_STAR(dataset) AS NFlights;
bt04_ord = ORDER bt04_cnt BY NFlights DESC;
bt04_top10 = LIMIT bt04_ord 10;
EXPLAIN bt04_top10;
