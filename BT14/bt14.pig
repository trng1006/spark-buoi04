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

v = FILTER dataset BY ArrDelay IS NOT NULL AND UniqueCarrier IS NOT NULL AND UniqueCarrier != '';
lvl = FOREACH v GENERATE UniqueCarrier AS Carrier,
      (ArrDelay <= 0 ? 'DungGio' : (ArrDelay <= 15 ? 'TreNhe' : 'TreNang')) AS Level,
      (ArrDelay <= 0 ? 1 : 0) AS IsDungGio,
      (ArrDelay > 0 AND ArrDelay <= 15 ? 1 : 0) AS IsTreNhe,
      (ArrDelay > 15 ? 1 : 0) AS IsTreNang;
g = GROUP lvl BY Carrier;
agg = FOREACH g GENERATE group AS Carrier, COUNT_STAR(lvl) AS TotalValid,
      SUM(lvl.IsDungGio) AS NDungGio, SUM(lvl.IsTreNhe) AS NTreNhe, SUM(lvl.IsTreNang) AS NTreNang,
      ROUND_TO(100.0 * SUM(lvl.IsDungGio) / COUNT_STAR(lvl), 2) AS PctDungGio,
      ROUND_TO(100.0 * SUM(lvl.IsTreNhe) / COUNT_STAR(lvl), 2) AS PctTreNhe,
      ROUND_TO(100.0 * SUM(lvl.IsTreNang) / COUNT_STAR(lvl), 2) AS PctTreNang;
STORE (ORDER agg BY TotalValid DESC) INTO '/user/hadoopuser/bt14_level_carrier' USING PigStorage(',');
