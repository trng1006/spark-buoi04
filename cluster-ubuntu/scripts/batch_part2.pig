-- Batch Part 2 (Multi-Query): BT11, BT12 (1987-1996), BT13 (JOIN & COGROUP), BT14, BT16-BT19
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

-- ================= BT11: Ty le huy chuyen theo hang (>= 10.000 chuyen) =================
bt11_g = GROUP dataset BY UniqueCarrier;
bt11_calc = FOREACH bt11_g {
    canc = FILTER dataset BY Cancelled == '1';
    GENERATE group AS Carrier,
             COUNT_STAR(dataset) AS TotalFlights,
             COUNT_STAR(canc) AS CancelledFlights,
             ROUND_TO(100.0 * COUNT_STAR(canc) / COUNT_STAR(dataset), 4) AS CancelPct;
};
bt11_flt = FILTER bt11_calc BY TotalFlights >= 10000L;
bt11_ord = ORDER bt11_flt BY CancelPct DESC;
STORE bt11_ord INTO '/user/hadoopuser/bt11_cancel_rate_carrier' USING PigStorage(',');

-- ================= BT12 (Phan 1): Kiem tra CancellationCode khac rong/NA theo nam (1987-1996) =================
bt12_p = FOREACH dataset GENERATE (int)Year AS YearInt, Cancelled, CancellationCode;
bt12_g = GROUP bt12_p BY YearInt;
bt12_chk = FOREACH bt12_g {
    has_cc = FILTER bt12_p BY CancellationCode IS NOT NULL AND CancellationCode != '' AND CancellationCode != 'NA';
    canc = FILTER bt12_p BY Cancelled == '1';
    GENERATE group AS Year,
             COUNT_STAR(bt12_p) AS TotalFlights,
             COUNT_STAR(canc) AS CancelledFlights,
             COUNT_STAR(has_cc) AS HasCancelCode;
};
bt12_ord = ORDER bt12_chk BY Year ASC;
STORE bt12_ord INTO '/user/hadoopuser/bt12_check_87_96' USING PigStorage(',');

-- ================= BT13: Ghep ket qua Bai 3 voi carriers.csv bang JOIN va minh hoa COGROUP =================
b3_raw = FOREACH valid GENERATE UniqueCarrier AS Carrier, ArrDelay;
b3_grp = GROUP b3_raw BY Carrier;
b3_avg = FOREACH b3_grp GENERATE group AS Carrier,
         ROUND_TO(AVG(b3_raw.ArrDelay), 2) AS AvgArr,
         COUNT_STAR(b3_raw) AS NFlights;
b3_sorted = ORDER b3_avg BY AvgArr ASC;
b3_best5 = LIMIT b3_sorted 5;

carriers_raw = LOAD '/dataexpo/carriers.csv' USING PigStorage(',') AS (Code:chararray, Description:chararray);
carriers = FILTER carriers_raw BY Code != 'Code';

bt13_join = JOIN b3_best5 BY Carrier LEFT OUTER, carriers BY Code;
bt13_out = FOREACH bt13_join GENERATE b3_best5::Carrier AS Code,
           (carriers::Description IS NOT NULL ? carriers::Description : 'Unknown') AS CarrierName,
           b3_best5::AvgArr AS AvgArr,
           b3_best5::NFlights AS NFlights;
bt13_ord = ORDER bt13_out BY AvgArr ASC;
STORE bt13_ord INTO '/user/hadoopuser/bt13_join_carriers' USING PigStorage(',');

bt13_cog = COGROUP b3_best5 BY Carrier INNER, carriers BY Code;
STORE bt13_cog INTO '/user/hadoopuser/bt13_cogroup_demo' USING PigStorage('|');

-- ================= BT14: Phan loai muc do tre theo hang (DungGio, TreNhe, TreNang) =================
bt14_v = FILTER dataset BY ArrDelay IS NOT NULL AND UniqueCarrier IS NOT NULL AND UniqueCarrier != '';
bt14_lvl = FOREACH bt14_v GENERATE UniqueCarrier AS Carrier,
           (ArrDelay <= 0 ? 'DungGio' : (ArrDelay <= 15 ? 'TreNhe' : 'TreNang')) AS Level,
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
bt14_ord = ORDER bt14_agg BY TotalValid DESC;
STORE bt14_ord INTO '/user/hadoopuser/bt14_level_carrier' USING PigStorage(',');

-- ================= BT16: Tong ArrDelay duong theo nam 1987-1996 =================
bt16_f = FILTER dataset BY ArrDelay IS NOT NULL AND ArrDelay > 0;
bt16_p = FOREACH bt16_f GENERATE (int)Year AS YearInt, ArrDelay;
bt16_g = GROUP bt16_p BY YearInt;
bt16_s = FOREACH bt16_g GENERATE group AS Year, SUM(bt16_p.ArrDelay) AS TotalArrDelayMin, COUNT_STAR(bt16_p) AS NLateFlights;
bt16_o = ORDER bt16_s BY Year ASC;
STORE bt16_o INTO '/user/hadoopuser/bt16_year_delay' USING PigStorage(',');

-- ================= BT17: Ty le huy chuyen theo thang (12 thang) =================
bt17_p = FOREACH dataset GENERATE (int)Month AS Month, (Cancelled == '1' ? 1 : 0) AS IsCancel;
bt17_g = GROUP bt17_p BY Month;
bt17_c = FOREACH bt17_g GENERATE group AS Month,
         COUNT_STAR(bt17_p) AS TotalFlights,
         SUM(bt17_p.IsCancel) AS CancelledFlights,
         ROUND_TO(100.0 * SUM(bt17_p.IsCancel) / COUNT_STAR(bt17_p), 4) AS CancelPct;
bt17_o = ORDER bt17_c BY Month ASC;
STORE bt17_o INTO '/user/hadoopuser/bt17_month_cancel_rate' USING PigStorage(',');

-- ================= BT18: 10 san bay den (Dest) dong nhat =================
bt18_f = FILTER dataset BY Dest IS NOT NULL AND Dest != '';
bt18_g = GROUP bt18_f BY Dest;
bt18_c = FOREACH bt18_g GENERATE group AS Dest, COUNT_STAR(bt18_f) AS NArrivals;
bt18_o = ORDER bt18_c BY NArrivals DESC;
bt18_t = LIMIT bt18_o 10;
STORE bt18_t INTO '/user/hadoopuser/bt18_top10_dest' USING PigStorage(',');

-- ================= BT19: Do tre khoi hanh (DepDelay) trung binh theo gio du kien (0-23) =================
bt19_p = FOREACH dataset GENERATE (int)CRSDepTime AS CRSDepInt, DepDelay;
bt19_f = FILTER bt19_p BY CRSDepInt IS NOT NULL AND DepDelay IS NOT NULL;
bt19_h = FOREACH bt19_f GENERATE (CRSDepInt / 100) AS Hour, DepDelay;
bt19_hv = FILTER bt19_h BY Hour >= 0 AND Hour <= 23;
bt19_g = GROUP bt19_hv BY Hour;
bt19_c = FOREACH bt19_g GENERATE group AS Hour,
         ROUND_TO(AVG(bt19_hv.DepDelay), 2) AS AvgDepDelay,
         COUNT_STAR(bt19_hv) AS NFlights;
bt19_o = ORDER bt19_c BY Hour ASC;
STORE bt19_o INTO '/user/hadoopuser/bt19_hour_dep_delay' USING PigStorage(',');
