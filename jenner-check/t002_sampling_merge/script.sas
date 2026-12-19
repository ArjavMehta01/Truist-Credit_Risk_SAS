/* Adapted from Data Analysis/Analysis/sampling.sas: merge the sampled-ID file onto a quarter's combined data */
/* environment setup: write the first rows of Data/ACQ_IDsample.csv to a temp file, mock DATA.combined_Q1 */
%let quarter = Q1;
libname DATA ".";

filename ACQid temp;
data _null_;
  file ACQid;
  put "train_flg,id";
  put "1,100047441765";
  put "0,100096351171";
  put "1,100305765292";
  put "1,100605996148";
  put "0,100960871787";
  put "0,101004246617";
  put "0,101064369561";
  put "0,101284273913";
  put "0,101547851633";
  put "0,101699970832";
  put "0,101796402256";
  put "0,101975176837";
  put "0,102094613740";
  put "0,102133443786";
  put "1,102252781017";
  put "0,102273403200";
  put "0,102301428020";
  put "0,102480082621";
  put "0,102610903370";
  put "0,102659727580";
run;

data DATA.combined_Q1;
  input loan_id :$12. dlq_stat act_upb;
  datalines;
100047441765 1 101000
100096351171 2 102000
100305765292 3 103000
100605996148 0 104000
100960871787 1 105000
101004246617 2 106000
101064369561 3 107000
101284273913 0 108000
100000000001 0 50000
;
run;

data id_sample;
  infile ACQid dsd firstobs = 2;
  input tran_flg loan_id:$12.;
run;

proc sort data = id_sample;
  by loan_id;
run;

proc sort data = DATA.combined_&quarter tagsort;
  by loan_id;
run;

data DATA.sample_&quarter;
  merge DATA.combined_&quarter id_sample;
  by loan_id;
  if tran_flg & ^missing(dlq_stat);
run;

proc print data = DATA.sample_&quarter;
run;
