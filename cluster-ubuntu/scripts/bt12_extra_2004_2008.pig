-- BT12 (Phan 2): Phan tich CancellationCode tren cac nam co du lieu (2004 va 2008)
SET default_parallel 4;

extra_raw = LOAD '/dataexpo_extra/{2004,2008}.csv'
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

extra = FILTER extra_raw BY Year != 'Year';
extra_p = FOREACH extra GENERATE (int)Year AS YearInt, Cancelled, CancellationCode;

g_yr = GROUP extra_p BY YearInt;
chk_extra = FOREACH g_yr {
    has_cc = FILTER extra_p BY CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA';
    canc = FILTER extra_p BY Cancelled == '1';
    GENERATE group AS Year,
             COUNT_STAR(extra_p) AS TotalFlights,
             COUNT_STAR(canc) AS CancelledFlights,
             COUNT_STAR(has_cc) AS HasCancelCode;
};
chk_extra_ord = ORDER chk_extra BY Year ASC;
STORE chk_extra_ord INTO '/user/hadoopuser/bt12_check_extra' USING PigStorage(',');

valid_cc = FILTER extra_p BY CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA';
g_cc = GROUP valid_cc BY (YearInt, CancellationCode);
cc_cnt = FOREACH g_cc GENERATE group.YearInt AS Year, group.CancellationCode AS Code, COUNT_STAR(valid_cc) AS N;

g_yr_cc = GROUP cc_cnt BY Year;
yr_tot = FOREACH g_yr_cc GENERATE group AS Year, SUM(cc_cnt.N) AS TotalCC;

j_cc = JOIN cc_cnt BY Year, yr_tot BY Year;
cc_dist = FOREACH j_cc GENERATE cc_cnt::Year AS Year,
          cc_cnt::Code AS Code,
          cc_cnt::N AS N,
          ROUND_TO(100.0 * cc_cnt::N / yr_tot::TotalCC, 2) AS Pct;
cc_dist_ord = ORDER cc_dist BY Year ASC, Code ASC;
STORE cc_dist_ord INTO '/user/hadoopuser/bt12_dist_extra' USING PigStorage(',');
