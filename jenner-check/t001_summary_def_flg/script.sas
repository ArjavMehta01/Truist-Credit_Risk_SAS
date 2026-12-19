/* Adapted from Data Analysis/Analysis/summary.sas: default-flag derivation + PD by date */
/* environment setup: small mock of DATA.sample (loan-month performance rows) */
libname DATA ".";
data DATA.sample;
  input loan_id :$12. act_date :$7. dlq_stat zb_code :$2.;
  datalines;
L001 2010Q1 0 .
L001 2010Q2 1 .
L001 2010Q3 3 .
L002 2010Q1 0 .
L002 2010Q2 0 .
L002 2010Q3 999 01
L003 2010Q1 0 .
L003 2010Q2 2 .
L003 2010Q3 999 03
L004 2010Q1 1 .
L004 2010Q2 4 .
L004 2010Q3 5 .
L005 2010Q1 0 .
L005 2010Q2 0 .
L005 2010Q3 .  .
;
run;

* prepare data for calculating PD;
data DATA.tmp;
  set DATA.sample;
  label def_flg = "Default Flag";
  if missing(dlq_stat) then delete;
  else do;
    if dlq_stat < 3 then def_flg = 0;
    else if dlq_stat = 999 and (nmiss(zb_code) or zb_code in ("01" "06")) then def_flg = 0;
    else def_flg = 1;
  end;
run;

proc sort data = DATA.tmp;
  by loan_id descending def_flg;
run;

* PD time series scatter plot;
ods output CrossTabFreqs = tmp;
proc freq data = DATA.tmp;
  table act_date*def_flg;
run;

data tmp(keep = act_date rowpercent);
  set tmp;
  label rowpercent = "Probability of Default (%)";
  if def_flg = 1 & _type_ = "11";
run;

proc print data = tmp;
run;
