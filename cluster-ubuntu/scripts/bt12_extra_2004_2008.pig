-- BT12 (Phan 2): Phan tich CancellationCode tren cac nam co du lieu (2004 va 2008) - dung combiner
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
extra_p = FOREACH extra GENERATE (int)Year AS YearInt,
          (Cancelled == '1' ? 1 : 0) AS IsCancel,
          (CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA' ? 1 : 0) AS HasCC,
          CancellationCode;

g_yr = GROUP extra_p BY YearInt;
chk_extra = FOREACH g_yr GENERATE group AS Year,
            COUNT_STAR(extra_p) AS TotalFlights,
            SUM(extra_p.IsCancel) AS CancelledFlights,
            SUM(extra_p.HasCC) AS HasCancelCode;
STORE (ORDER chk_extra BY Year ASC) INTO '/user/hadoopuser/bt12_check_extra' USING PigStorage(',');

valid_cc = FILTER extra_p BY HasCC == 1;
g_cc = GROUP valid_cc BY (YearInt, CancellationCode);
cc_cnt = FOREACH g_cc GENERATE group.YearInt AS Year, group.CancellationCode AS Code, COUNT_STAR(valid_cc) AS N;

g_yr_cc = GROUP cc_cnt BY Year;
yr_tot = FOREACH g_yr_cc GENERATE group AS Year, SUM(cc_cnt.N) AS TotalCC;

j_cc = JOIN cc_cnt BY Year, yr_tot BY Year;
cc_dist = FOREACH j_cc GENERATE cc_cnt::Year AS Year,
          cc_cnt::Code AS Code,
          cc_cnt::N AS N,
          ROUND_TO(100.0 * cc_cnt::N / yr_tot::TotalCC, 2) AS Pct;
STORE (ORDER cc_dist BY Year ASC, Code ASC) INTO '/user/hadoopuser/bt12_dist_extra' USING PigStorage(',');
