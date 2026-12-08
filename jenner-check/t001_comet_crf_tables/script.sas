/*******************************************************************\
*  PROGRAM:      COMET data description
*  PROJECT:      AFT25: COMET                                      *
*  PROGRAMMER:   Christel Rushing                                  *
*  DATE:         12 July 2021                                      * 
*  DESCRIPTION:  summarizing data and switching             	   *
*   NOTES:     data quality is the priority                        * 
\*******************************************************************/;


libname cometdta '.';
%let cutdate='14Jun2021'd;

comment CRF: Registration;
/** .N means the parent question was answered "No" so the follow-up should be blank. .M means the parent questioned wasn't answered and that is why the follow-up is blank. **/
proc sql;
	create table elig as
	select subject, site, eligible, ELIGIBLE_STD as eligible_numeric label="Numeric Eligibility (1=Yes, 2=No)", NEWDCISDX 
		label="New diagnosis of DCIS without invasive cancer (Unilateral, bilateral, unifocal, multifocal, or multicentric DCIS or atypia verging on DCIS or DCIS + LCIS will be 
		eligible, provided that each meets eligibility criteria)", datepart(LASTMAMMDT) as dt_lastmammo format=date9. label="Date of last mammogram, should be <=120 days from
		registration date or <=60 days from registration if patient has had prior surgery", datepart(CONFIRMDCISDT) as dt_dcisconfm format=date9. 
		label="Date of confirmation of DCIS, atypia verging on DCIS, DCIS+LCIS (last diagnostic core biopsy or surgical excision—must be <=120 days from registration date)",
		CONIRMPATH label="Is there confirmation that pathology was reviewed by 2 pathologists?", ICPARSIGN label="Has patient signed an informed consent to participate in this study?",
		ifn(missing(ICPARSIGN),.M, ifn(ICPARSIGN="No",.N,datepart(ICPARSIGNDT))) as dt_ic_this format=date9. label="Date informed consent for this study was signed",
		ICFUTSIGN label="Has patient signed an informed consent to be contacted for future studies?",
		ifn(missing(ICFUTSIGN),.M, ifn(ICFUTSIGN="No",.N,datepart(ICFUTSIGNDT))) as dt_ic_future format=date9. label="Date informed consent for future contact was signed"
	from cometdta.registration
	order by subject asc;
quit;

comment CRF: Randomization;
proc sql;
	create table randomization as
	select subject,recordid, site, REGIME_NAME,REGIME_NAME_STD as REGIME_numeric label="Numeric treatment code", REGIME_NAME_DRV label="Treatment Arm (derived field in database)",  
		datepart(RANDOMIZED_AT) as dt_randomized format=date9.,DCISAGE, DCISAGE_STD as dcisage_numeric,MICROCALC,MICROCALC_STD as microcalc_numeric, GRADE, GRADE_STD as grade_numeric 
	from cometdta.randomize
	where datepart(RANDOMIZED_AT) le &cutdate.	
	order by subject asc, recordid asc;
quit;
/** recordid was included just in case subjects were in the data twice**/
/** patients are not informed of arm assignment until after baseline survey packet. so check on arms and data completeness for baseline and then after**/


comment CRF: Demographics;
proc sql;
	create table demographics_a as
	select subject, recordid, site, datepart(PER_BIR_DT) as dt_birth format=date9. label='Date of birth',ifc(race="Other, specify",propcase(RACESP),propcase(race)) as race_comb 
		label="Race with any written in 'Other' included", race label='Original race variable',  RACE_STD as race_numeric label='Numeric codes for original race variable',
		racesp,ethnicity,ETHNICITY_STD as ETHNICITY_numeric	label='Numeric codes for ethnicity variable',INITIALS,datepart(NOW) as dt_now format=date9. 
		label='a date variable from the demographic data named NOW'
	from cometdta.raceeth
	order by subject asc, recordid asc;
quit; /**Patients were given the option to choose just one race. Some biracial pts chose "other" and then wrote in the two. 
		I wonder how many other biracial patients are in the dataset mispecified because they were told to choose just one and followed that instruction...**/


comment CRF: On-Study;
/** .N means the parent question was answered "No" so the follow-up should be blank. .M means the parent questioned wasn't answered and that is why the follow-up is blank. **/
proc sql;
	create table demographics_b as
	select subject, recordid,height label='height in cm',weight label="weight in kg", weight/(height/100)**2 as cnr_bmi label="BMI kg/m^2", ECOGPSBSL_STD label='ECOG performance status', 
		DCISLAT, DCISLAT_STD as dcislat_numeric,HPTUSEYN as hrt_ever label="hormone replacement therapy use, ever",
		ifn(missing(HPTUSEYN),.M, ifn(HPTUSEYN="No",.N,datepart(HPTLASTDT))) as dt_last_hpt format=date9. label="date of last hormone therapy use",  
		ifc(missing(HPTUSEYN),' ', ifc(HPTUSEYN="No",'No - Never had HRT',HTUSECUR)) as hrt_current label="hormone replacement therapy, currently" ,
		PREGFULLTERM, PREGFULLTERM_STD as PREGFULLTERM_numeric,
		ifn(missing(PREGFULLTERM) or strip(PREGFULLTERM)="Unknown",.M, ifn(PREGFULLTERM="No",.N,AGEATFRSTPREGFULLTERM)) as first_preg_age label="age at first full term pregnancy", 
		ifn(missing(PREGFULLTERM) or strip(PREGFULLTERM)="Unknown",.M, ifn(PREGFULLTERM="No",0,numdaughter)) as daughter_count label="number of daughters born", 
		ifn(missing(PREGFULLTERM) or strip(PREGFULLTERM)="Unknown",.M, ifn(PREGFULLTERM="No",0,numson)) as son_count label="number of sons born", 
		ifn(missing(PREGFULLTERM) or strip(PREGFULLTERM)="Unknown",.M, ifn(PREGFULLTERM="No",0,numdaughter))+ 
		ifn(missing(PREGFULLTERM) or strip(PREGFULLTERM)="Unknown",.M, ifn(PREGFULLTERM="No",0,numson))as cnr_children_born label="number of children born",	
		PREVDCISSURG label="Has the patient had previous surgery for DCIS (must be <=120 days from registration date)?", 
		PREVDCISSURG_STD as PREVDCISSURG_numeric label="Numeric code for previous DCIS surgery indicator (1=Yes, 2=No)",
		CANDFORLUMPECTMY label="Does the surgeon feel the patient was a candidate for lumpectomy at baseline assessment?",CANDFORLUMPECTMY_STD as CANDFORLUMPECTMY_numeric,
		MENOSTATRAND label="Menopausal status at time of randomization",MENOSTATRAND_STD as MENOSTATRAND_numeric 
	from cometdta.onstudy
	order by subject asc,recordid asc;
quit; /** noticed subject 250016007 is missing everything in this table. should run a check on how many patients have no data in each table **/

proc freq data=demographics_b;
	tables _character_ / missing;
run;
