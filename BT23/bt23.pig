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
    (ArrDelay IS NULL ? 1 : 0) AS MissArr,
    (DepDelay IS NULL ? 1 : 0) AS MissDep,
    (ArrDelay IS NULL OR DepDelay IS NULL ? 1 : 0) AS MissAny;
g = GROUP p BY Year;
na = FOREACH g GENERATE group AS Year, COUNT_STAR(p) AS TotalRows,
     SUM(p.MissArr) AS MissArrCnt, SUM(p.MissDep) AS MissDepCnt, SUM(p.MissAny) AS MissAnyCnt,
     ROUND_TO(100.0 * SUM(p.MissAny) / COUNT_STAR(p), 3) AS PctMissAny;
STORE (ORDER na BY Year ASC) INTO '/user/hadoopuser/bt23_na_yearly' USING PigStorage(',');

cmp_p = FOREACH dataset GENERATE UniqueCarrier AS Carrier, ArrDelay, (ArrDelay IS NULL ? 0 : ArrDelay) AS ArrDelayZero;
cmp_g = GROUP cmp_p BY Carrier;
cmp = FOREACH cmp_g {
    non_null = FILTER cmp_p BY ArrDelay IS NOT NULL;
    GENERATE group AS Carrier, COUNT_STAR(cmp_p) AS TotalAll, COUNT_STAR(non_null) AS ValidCnt,
             ROUND_TO(AVG(non_null.ArrDelay), 3) AS AvgDropNull,
             ROUND_TO(AVG(cmp_p.ArrDelayZero), 3) AS AvgFillZero;
};
STORE (ORDER cmp BY AvgDropNull ASC) INTO '/user/hadoopuser/bt23_drop_vs_zero' USING PigStorage(',');
