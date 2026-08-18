/* Adapted from "SAS code.sas" (LOAD DATASET + DROPPING + TARGET VARIABLE
   PREPARATION + EXPLORATORY DATA ANALYSIS sections). LIBNAME
   b.ess9e03_1 replaced by mock ESS-shaped datalines (see t001); the
   hardcoded Windows ODS output folder
   (C:\Users\Jose Caloca\Desktop\...\images) is replaced with a
   relative ./graphs path. The %Frequency and %Continuous macros and
   their PROC SGPLOT calls are unmodified -- these are the same macros
   the author calls for every categorical/continuous predictor in the
   original EDA section. */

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
value national_income
1 = 'Labour Income'
2 = 'Capital Income'
3 = 'Grants'
4 = 'Other Income';
run;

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

data ess_01;
set ess;
if hincsrca in (77,88,99) then delete;
if gndr = 9 then delete;
if mnactic in (66,77,88,99) then delete;
if hhmmb in (77,88,99) then delete;
if eduyrs in (77,88,99) then delete;
if agea = 999 then delete;
run;

data ess_02 (drop=hincsrca);
set ess_01;
format y national_income. mnactic mainactivity.;
if hincsrca in (1, 3) then y=1;
else if hincsrca in (2, 7) then y=2;
else if hincsrca in (4, 5, 6) then y=3;
else if hincsrca=8 then y=4;
else y=.;
if mnactic in (1, 7) then mnactic=1;
else if mnactic in (3, 4) then mnactic=2;
else if mnactic in (5, 6) then mnactic=3;
else mnactic=4;
run;

/*Folder to save the plots -- relative path, replacing the author's
   hardcoded Windows desktop path */
%let graphs = ./graphs;

/* Categorical predictors;*/

%macro Frequency(Var);
	proc freq data=ess_02;
		tables &Var.*y;
		ods output CrossTabFreqs=pct01;
	run;
	ods listing gpath="&graphs";
	ods graphics /
	imagename="&Var._barplot"
	imagefmt=png;
	proc sgplot data=pct01(where=(^missing(RowPercent)));
		vbar &Var. / group=y groupdisplay=cluster response=RowPercent datalabel categoryorder=respdesc;
	run;
%mend;
%Frequency(gndr);
