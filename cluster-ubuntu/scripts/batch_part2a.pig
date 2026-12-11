-- Batch Part 2A (Algebraic Combiners): BT11, BT12 (1987-1996), BT13 (JOIN & COGROUP), BT14
SET default_parallel 4;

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

-- BT11: Ty le huy chuyen theo hang (>= 10.000 chuyen) - dung 0/1 + SUM de bat Map-side Combiner
bt11_p = FOREACH dataset GENERATE UniqueCarrier AS Carrier, (Cancelled == '1' ? 1 : 0) AS IsCancel;
bt11_g = GROUP bt11_p BY Carrier;
bt11_calc = FOREACH bt11_g GENERATE group AS Carrier,
            COUNT_STAR(bt11_p) AS TotalFlights,
            SUM(bt11_p.IsCancel) AS CancelledFlights,
            ROUND_TO(100.0 * SUM(bt11_p.IsCancel) / COUNT_STAR(bt11_p), 4) AS CancelPct;
bt11_flt = FILTER bt11_calc BY TotalFlights >= 10000L;
STORE (ORDER bt11_flt BY CancelPct DESC) INTO '/user/hadoopuser/bt11_cancel_rate_carrier' USING PigStorage(',');

-- BT12 (Phan 1): Kiem tra CancellationCode khac rong/NA theo nam (1987-1996) - dung 0/1 + SUM
bt12_p = FOREACH dataset GENERATE (int)Year AS YearInt,
         (Cancelled == '1' ? 1 : 0) AS IsCancel,
         (CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA' ? 1 : 0) AS HasCC;
bt12_g = GROUP bt12_p BY YearInt;
bt12_chk = FOREACH bt12_g GENERATE group AS Year,
           COUNT_STAR(bt12_p) AS TotalFlights,
           SUM(bt12_p.IsCancel) AS CancelledFlights,
           SUM(bt12_p.HasCC) AS HasCancelCode;
STORE (ORDER bt12_chk BY Year ASC) INTO '/user/hadoopuser/bt12_check_87_96' USING PigStorage(',');

-- BT13: Ghep ket qua Bai 3 voi carriers.csv bang JOIN & COGROUP
b3_raw = FOREACH valid GENERATE UniqueCarrier AS Carrier, ArrDelay;
b3_grp = GROUP b3_raw BY Carrier;
b3_avg = FOREACH b3_grp GENERATE group AS Carrier,
         ROUND_TO(AVG(b3_raw.ArrDelay), 2) AS AvgArr,
         COUNT_STAR(b3_raw) AS NFlights;
b3_best5 = LIMIT (ORDER b3_avg BY AvgArr ASC) 5;

carriers_raw = LOAD '/dataexpo/carriers.csv' USING PigStorage(',') AS (Code:chararray, Description:chararray);
carriers = FILTER carriers_raw BY Code != 'Code';

bt13_join = JOIN b3_best5 BY Carrier LEFT OUTER, carriers BY Code;
bt13_out = FOREACH bt13_join GENERATE b3_best5::Carrier AS Code,
           (carriers::Description IS NOT NULL ? carriers::Description : 'Unknown') AS CarrierName,
           b3_best5::AvgArr AS AvgArr,
           b3_best5::NFlights AS NFlights;
STORE (ORDER bt13_out BY AvgArr ASC) INTO '/user/hadoopuser/bt13_join_carriers' USING PigStorage(',');

bt13_cog = COGROUP b3_best5 BY Carrier INNER, carriers BY Code;
STORE bt13_cog INTO '/user/hadoopuser/bt13_cogroup_demo' USING PigStorage('|');

-- BT14: Phan loai muc do tre theo hang (DungGio <=0, TreNhe 1..15, TreNang >15)
bt14_v = FILTER dataset BY ArrDelay IS NOT NULL AND UniqueCarrier IS NOT NULL AND UniqueCarrier != '';
bt14_lvl = FOREACH bt14_v GENERATE UniqueCarrier AS Carrier,
           (ArrDelay <= 0 ? 1 : 0) AS IsDungGio,
           (ArrDelay > 0 AND ArrDelay <= 15 ? 1 : 0) AS IsTreNhe,
           (ArrDelay > 15 ? 1 : 0) AS IsTreNang;
bt14_g = GROUP bt14_lvl BY Carrier;
bt14_agg = FOREACH bt14_g GENERATE group AS Carrier,
           COUNT_STAR(bt14_lvl) AS TotalValid,
           SUM(bt14_lvl.IsDungGio) AS NDungGio,
           SUM(bt14_lvl.IsTreNhe) AS NTreNhe,
           SUM(bt14_lvl.IsTreNang) AS NTreNang,
           ROUND_TO(100.0 * SUM(bt14_lvl.IsDungGio) / COUNT_STAR(bt14_lvl), 2) AS PctDungGio,
           ROUND_TO(100.0 * SUM(bt14_lvl.IsTreNhe) / COUNT_STAR(bt14_lvl), 2) AS PctTreNhe,
           ROUND_TO(100.0 * SUM(bt14_lvl.IsTreNang) / COUNT_STAR(bt14_lvl), 2) AS PctTreNang;
STORE (ORDER bt14_agg BY TotalValid DESC) INTO '/user/hadoopuser/bt14_level_carrier' USING PigStorage(',');
