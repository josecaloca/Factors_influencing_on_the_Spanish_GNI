/* Adapted from "SAS code.sas" (LOAD DATASET + DROPPING sections).
   The original reads `b.ess9e03_1` from a LIBNAME pointing at the author's
   local Windows folder (European Social Survey round 9 raw data). Here we
   stand up a small mock dataset with the same columns/codes (cntry,
   hincsrca, gndr, mnactic, hhmmb, eduyrs, agea), then run the author's
   PROC FORMAT + cleaning logic unmodified. */

PROC FORMAT lib=work;
value sex
1 = 'Male'
2 = 'Female'
9 = 'No answer' .d = 'No answer';
value sourceinc
1 = 'Wages or salaries'
2 = 'Income from self-employment (excluding farming)'
3 = 'Income from farming'
4 = 'Pensions'
5 = 'Unemployment/redundancy benefit'
6 = 'Any other social benefits or grants'
7 = 'Income from investments, savings etc.'
8 = 'Income from other sources'
77 = 'Refusal' .b = 'Refusal'
88 = 'Don''t know' .c = 'Don''t know'
99 = 'No answer' .d = 'No answer' ;
value mainactivity
1 = 'Employed'
2 = 'Unemployed'
3 = 'Inactive'
4 = 'Other';
value peoplelivinghouse
77 = 'Refusal' .b = 'Refusal'
88 = 'Don''t know' .c = 'Don''t know'
99 = 'No answer' .d = 'No answer' ;
value yearsedu
77 = 'Refusal' .b = 'Refusal'
88 = 'Don''t know' .c = 'Don''t know'
99 = 'No answer' .d = 'No answer' ;
value age
999 = 'Not available' .d = 'Not available' ;
run;

/* mock stand-in for: data ess; set b.ess9e03_1; where cntry='ES'; run;
   The original filters cntry='ES' with a WHERE against the SET source
   (b.ess9e03_1, the full multi-country ESS extract). Our mock rows are raw
   DATALINES read via INPUT, not a SET source, so WHERE isn't applicable
   here (it subsets SET/MERGE/MODIFY sources, not raw input) -- we use a
   subsetting IF instead, which is the documented substitute for filtering
   raw-input rows and is functionally identical to the author's filter
   given every mock row is already cntry='ES'. */
data ess;
  length cntry $2;
  input cntry $ hincsrca gndr mnactic hhmmb eduyrs agea;
  format hincsrca sourceinc. gndr sex. mnactic hhmmb peoplelivinghouse. eduyrs yearsedu. agea age.;
  keep hincsrca gndr mnactic hhmmb eduyrs agea;
  if cntry = 'ES';
  datalines;
ES 1 1 1 3 16 34
ES 2 2 1 2 18 41
ES 1 1 3 4 12 55
ES 4 2 4 1 10 71
ES 1 1 1 2 14 29
ES 7 2 1 3 20 38
ES 5 1 3 5 9  62
ES 1 2 1 4 16 45
ES 6 1 4 2 11 58
ES 8 2 1 3 17 33
ES 1 1 1 2 15 27
ES 2 2 5 1 13 49
ES 1 1 1 4 19 36
ES 3 2 3 3 8  67
ES 1 1 1 3 16 31
ES 99 2 1 2 14 39
ES 1 1 88 3 12 44
ES 7 9 1 2 16 52
ES 1 1 1 77 15 30
ES 4 2 4 1 10 999
ES 1 1 1 3 16 34
ES 2 2 1 2 18 41
ES 6 1 3 4 12 55
ES 1 2 4 1 10 71
ES 5 1 1 2 14 29
ES 1 2 1 3 20 38
ES 7 1 3 5 9  62
ES 1 2 1 4 16 45
ES 8 1 4 2 11 58
ES 1 2 1 3 17 33
;
run;

*Check the distribution of the response variable PRIOR MODIFYING;

proc freq data=ess;
    table hincsrca;
run;

* 'Refusal' and 'Don't know' = drop these rows, matching the author's rule;

data ess_01;
set ess;
if hincsrca in (77,88,99) then delete;
if gndr = 9 then delete;
if mnactic in (66,77,88,99) then delete;
if hhmmb in (77,88,99) then delete;
if eduyrs in (77,88,99) then delete;
if agea = 999 then delete;
run;

*Check the distribution of the response variable AFTER MODIFYING;

proc freq data=ess_01;
    table hincsrca;
run;
