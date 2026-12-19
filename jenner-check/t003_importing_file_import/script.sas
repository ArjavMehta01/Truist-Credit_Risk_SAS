/* Adapted from RUNTHIS/importing.sas: the file_import macro's acquisition read (pipe-delimited, mm/yyyy dates) */
/* environment setup: write two mock pipe-delimited acquisition rows to a temp file */
%let acq_head = loan_id :$12.     orig_chn :$1.     seller :$80.
                orig_rt           orig_amt          orig_trm
                x_orig_date :$7.  x_first_pay :$7.  oltv
                ocltv             num_bo            dti
                cscore_b          fthb_flg :$1.     purpose :$1.
                prop_typ :$2.     num_unit          occ_stat :$1.
                state :$2.        zip_3 :$3.        mi_pct
                x_prod_type :$3.  cscore_c          mi_type
                relo_flg :$1.
                ;

filename acqfile temp;
data _null_;
  file acqfile;
  put "100000000001|R|SOME BANK|4.5|200000|360|03/2007|05/2007|80|80|1|35|720|N|P|SF|1|P|CA|940|0|FRM|720||N";
  put "100000000002|B|OTHER BANK|5.125|150000|360|06/2007|08/2007|90|90|2|42|665|Y|C|CO|1|I|TX|750|25|FRM|665|1|Y";
run;

%macro file_import (quarter);
  data acq_&quarter (drop=x_orig_date x_first_pay x_prod_type);
    infile acqfile delimiter='|' MISSOVER DSD
      lrecl=32767;
    input &acq_head;
    ** date conversion - convert mm/yyyy to sas date **;
    format orig_dte frst_dte mmddyy8.;
    orig_dte=mdy(input(substr(x_orig_date, 1, 2), 2.), 1,
      input(substr(x_orig_date, 4, 4), 4.));
    frst_dte=mdy(input(substr(x_first_pay, 1, 2), 2.), 1,
      input(substr(x_first_pay, 4, 4), 4.));
    ** product **;
    length product $ 4;
    product='fr30';
  run;
%mend file_import;

%file_import(2007Q1);

proc print data = acq_2007Q1;
run;
