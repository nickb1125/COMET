/* cap input rows for the captured run */
options obs=100;

/* small mock of the COMET CRF tables that the script reads */
libname cometdta '.';

data cometdta.registration;
  length subject 8 site $8 eligible $3 eligible_std 8 newdcisdx $3 conirmpath $3 icparsign $3 icfutsign $3;
  input subject site $ eligible $ eligible_std newdcisdx $ conirmpath $ icparsign $ icfutsign $ lastmammdt confirmdcisdt icparsigndt icfutsigndt;
  format lastmammdt confirmdcisdt icparsigndt icfutsigndt datetime20.;
  datalines;
250016001 S01 Yes 1 Yes Yes Yes Yes 1930000000 1930100000 1930200000 1930200000
250016002 S01 Yes 1 Yes Yes Yes No 1930300000 1930400000 1930500000 .
250016003 S02 No 2 Yes No No . 1930600000 1930700000 . .
250016004 S02 Yes 1 Yes Yes Yes Yes 1930800000 1930900000 1931000000 1931000000
;
run;

data cometdta.randomize;
  length subject recordid 8 site $8 regime_name $24 regime_name_std 8 regime_name_drv $24 dcisage dcisage_std 8 microcalc $3 microcalc_std 8 grade $12 grade_std 8;
  input subject recordid site $ regime_name $ regime_name_std regime_name_drv $ randomized_at dcisage dcisage_std microcalc $ microcalc_std grade $ grade_std;
  format randomized_at datetime20.;
  datalines;
250016001 1 S01 Surgery 1 Surgery 1930500000 55 55 Yes 1 Low 1
250016002 1 S01 ActiveMonitoring 2 ActiveMonitoring 1930600000 61 61 No 2 Intermediate 2
250016004 1 S02 Surgery 1 Surgery 1931100000 49 49 Yes 1 High 3
;
run;

data cometdta.raceeth;
  length subject recordid 8 site $8 race $20 racesp $20 per_bir_dt 8 race_std 8 ethnicity $24 ethnicity_std 8 initials $4;
  input subject recordid site $ race $ racesp $ per_bir_dt race_std ethnicity $ ethnicity_std initials $ now;
  format now per_bir_dt datetime20.;
  datalines;
250016001 1 S01 White . 1500000000 1 NotHispanic 2 AB 1930000000
250016002 1 S01 Other asian_white 1400000000 5 NotHispanic 2 CD 1930100000
250016004 1 S02 Black . 1600000000 2 Hispanic 1 EF 1930200000
;
run;

data cometdta.onstudy;
  length subject recordid 8 height weight ecogpsbsl_std 8 dcislat $5 dcislat_std 8 hptuseyn $3 htusecur $3 hptlastdt 8
         pregfullterm $8 pregfullterm_std 8 ageatfrstpregfullterm numdaughter numson 8
         prevdcissurg $3 prevdcissurg_std 8 candforlumpectmy $3 candforlumpectmy_std 8 menostatrand $15 menostatrand_std 8;
  input subject recordid height weight ecogpsbsl_std dcislat $ dcislat_std hptuseyn $ htusecur $ hptlastdt pregfullterm $ pregfullterm_std
        ageatfrstpregfullterm numdaughter numson prevdcissurg $ prevdcissurg_std candforlumpectmy $ candforlumpectmy_std menostatrand $ menostatrand_std;
  format hptlastdt datetime20.;
  datalines;
250016001 1 165 70 0 Left 1 Yes No 1900000000 Yes 1 24 1 1 No 2 Yes 1 Post 2
250016002 1 170 82 0 Right 2 No . . No 2 . . . Yes 1 Yes 1 Pre 1
250016004 1 160 60 1 Left 1 . . . Unknown 3 . . . No 2 No 2 Post 2
;
run;
