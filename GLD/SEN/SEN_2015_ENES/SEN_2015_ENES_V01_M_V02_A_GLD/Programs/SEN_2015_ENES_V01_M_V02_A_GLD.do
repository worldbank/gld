
/*%%=============================================================================================
	0: GLD Harmonization Preamble
==============================================================================================%%*/

/* -----------------------------------------------------------------------

<_Program name_>				SEN_2015_ENES_V01_M_V02_A_GLD </_Program name_>
<_Application_>					Stata-19 <_Application_>
<_Author(s)_>					World Bank Jobs Group (gld@worldbank.org) </_Author(s)_>
<_Date created_>				2026-01-27 </_Date created_>

-------------------------------------------------------------------------

<_Country_>					SEN</_Country_>
<_Survey Title_>				ENES </_Survey Title_>
<_Survey Year_>					2015 </_Survey Year_>
<_Study ID_>					[Microdata Library ID if present] </_Study ID_>
<_Data collection from_>			[01/2015] </_Data collection from_>
<_Data collection to_>				[12/2015] </_Data collection to_>
<_Source of dataset_> 				[Source of data, e.g. NSO] </_Source of dataset_>
<_Sample size (HH)_> 				5,904 </_Sample size (HH)_>
<_Sample size (IND)_> 				55,391 </_Sample size (IND)_>
<_Sampling method_> 				[Brief description] </_Sampling method_>
<_Geographic coverage_> 			[To what level is data significant] </_Geographic coverage_>
<_Currency_> 					[Currency used for wages] </_Currency_>

-----------------------------------------------------------------------

<_ICLS Version_>				ICLS-13 </_ICLS Version_>
<_ISCED Version_>				ISCED 2011 </_ISCED Version_>
<_ISCO Version_>				ISCO 2008 </_ISCO Version_>
<_OCCUP National_>				ISCO 2008 </_OCCUP National_>
<_ISIC Version_>				ISIC REV 4 </_ISIC Version_>
<_INDUS National_>				ISIC REV 4 </_INDUS National_>

-----------------------------------------------------------------------
<_Version Control_>

* Date: [2026-01-27] - Update data to the latest template of the harmonization code.

* Date: [2026-12-16] - SEN_2015_ENES_V01_M_V02 - Corrected weekly hours calculation.
* Date: [2026-12-22] - SEN_2015_ENES_V01_M_V02 - Documented the seven-day internship/apprenticeship question and raw variable name.
</_Version Control_>

-------------------------------------------------------------------------*/


/*%%=============================================================================================
	1: Setting up of program environment, dataset
==============================================================================================%%*/

*----------1.1: Initial commands------------------------------*

clear
set more off
set mem 800m
set varabbrev off

*----------1.2: Set directories------------------------------*

* Define path sections
if "`c(username)'" == "wb611670" {
	local server "C:\Users\wb611670\WBG\GLD - 611670_SF"
} 
else {
	local server  "C:/Users/`c(username)'/WBG/GLD - Current Contributors/611670_SF"
}

local country "SEN"
local year    "2015"
local survey  "ENES"
local vermast "V01"
local veralt  "V02"

* From the definitions, set path chunks
local level_1      "`country'_`year'_`survey'"
local level_2_mast "`level_1'_`vermast'_M"
local level_2_harm "`level_1'_`vermast'_M_`veralt'_A_GLD"

* From chunks, define path_in, path_output folder
local path_in_stata "`server'/`country'/`level_1'/`level_2_mast'/Data/Stata"
local path_in_other "`server'/`country'/`level_1'/`level_2_mast'/Data/Original"
local path_output   "`server'/`country'/`level_1'/`level_2_harm'/Data/Harmonized"

* Define Output file name
local out_file "`level_2_harm'_ALL.dta"

*----------1.3: Database assembly------------------------------*
/*
* All steps necessary to merge datasets (if several) to have all elements needed to produce
* harmonized output in a single file

* The files are from b until X, or from C to X, hence the second is a subset of the first and
* merging is not necessary
use "`path_in_stata'/global_b_jusq_f v3.dta"

* Drop 19 cases that are odd with dots in the ID variable, do not have "C" variables
* needed for classifying lstatus, also do not have age (b4_r is missing)
gen dropper = regexm(ID,"\.")
drop if dropper == 1
drop dropper

save "`path_in_stata'/SEN_2015_ENES_workingdata.dta", replace
*/

use "`path_in_stata'/SEN_2015_ENES_workingdata.dta", clear


/*%%=============================================================================================
	2: Survey & ID
==============================================================================================%%*/

{

*<_countrycode_>
	gen str4 countrycode = "SEN"
	label var countrycode "Country code"
*</_countrycode_>


*<_survname_>
	gen survname = "ENES"
	label var survname "Survey acronym"
*</_survname_>


*<_survey_>
	gen survey = "LFS"
	label var survey "Survey type"
*</_survey_>


*<_icls_v_>
	gen icls_v = "ICLS-13"
	label var icls_v "ICLS version underlying questionnaire questions"
*</_icls_v_>


*<_isced_version_>
	gen isced_version = "isced_2011"
	label var isced_version "Version of ISCED used for educat_isced"
*</_isced_version_>


*<_isco_version_>
	gen isco_version = "isco_2008"
	label var isco_version "Version of ISCO used"
*</_isco_version_>


*<_isic_version_>
	gen isic_version = "isic_4"
	label var isic_version "Version of ISIC used"
*</_isic_version_>


*<_year_>
	gen int year =2015
	label var year "Year of survey"
*</_year_>


*<_vermast_>
	gen vermast = "`vermast'"
	label var vermast "Version of master data"
*</_vermast_>


*<_veralt_>
	gen veralt = "`veralt'"
	label var veralt "Version of the alt/harmonized data"
*</_veralt_>


*<_harmonization_>
	gen harmonization = "GLD"
	label var harmonization "Type of harmonization"
*</_harmonization_>


*<_int_year_>
	gen int_year=.
	label var int_year "Year of the interview"
*</_int_year_>


*<_int_month_>
	gen  int_month = .
	label de lblint_month 1 "January" 2 "February" 3 "March" 4 "April" 5 "May" 6 "June" 7 "July" 8 "August" 9 "September" 10 "October" 11 "November" 12 "December"
	label value int_month lblint_month
	label var int_month "Month of the interview"
*</_int_month_>


*<_hhid_>

/* <_hhid_note>

	The variable should be a string made up of the elements to define it, that is psu code, ssu, ...
	Each element should always be as long as needed for the longest element. That is, if there are
	60 psu coded 1 through 60, codes should be 01, 02, ..., 60. If there are 160 it should be 001,
	002, ..., 160.

</_hhid_note> */
	gen hhid = substr(ID,1,11)
	label var hhid "Household ID"
*</_hhid_>


*<_pid_>
	gen pid= ID
	isid pid
	label var pid "Individual ID"
*</_pid_>


*<_weight_>
	* Weight is not in data for people under 7. However, the weight is the same within the HH
	* For 90% of the HHs this is literally true. For the others there are cases where a single
	* individual has a different value (like a 8 people HH, 7 have the same, one different -
	* why this is I do not understand)
	bys hhid : egen weight_median = median(poids_cor1)
	gen weight = poids_cor1
	replace weight = weight_median if missing(weight)
	label var weight "Survey sampling weight"
*</_weight_>


*<_weight_m_>
	gen weight_m = .
	label var weight_m "Survey sampling weight to obtain national estimates for each month"
*</_weight_m_>


*<_weight_q_>
	gen weight_q = .
	label var weight_q "Survey sampling weight to obtain national estimates for each quarter"
*</_weight_q_>


*<_psu_>
	gen psu = dr
	label var psu "Primary sampling units"
*</_psu_>


*<_ssu_>
	gen ssu = hhid
	label var ssu "Secondary sampling units"
*</_ssu_>


*<_strata_>
	* Stratification is by rural/urban area of each region, so the combo of both
	egen strata = group(ba1 ba3)
	label var strata "Strata"
*</_strata_>


*<_wave_>
	gen wave = .
	label var wave "Survey wave"
*</_wave_>


*<_panel_>
	gen panel = ""
	label var panel "Panel individual belongs to"
*</_panel_>


*<_visit_no_>
	gen visit_no = .
	label var visit_no "Visit number in panel"
*</_visit_no_>

}


/*%%=============================================================================================
	3: Geography
==============================================================================================%%*/

{

*<_urban_>
	gen byte urban =ba1
	recode urban 2=0 
	label var urban "Location is urban"
	la de lblurban 1 "Urban" 0 "Rural"
	label values urban lblurban
*</_urban_>


*<_subnatid1_>
/* <_subnatid1_note>

	The variable is string and country-specific categorical. Numeric entries are coded in string format using the following naming convention: "1 – Hatay". That is, the variable itself is to be string, not a labelled numeric vector. 
	
	Example of entries would be "1 - Alaska",  "2 - Arkansas", ...

</_subnatid1_note> */
/* Senegal-specific note (original):

	The variable is string and country-specific categorical. Numeric entries are coded in string format using the following naming convention: “1 – Hatay”. That is, the variable itself is to be string, not a labelled numeric vector. 
	
	Example of entries would be "1 - Alaska",  "2 - Arkansas", ...
	
	The state numbering in 2015 differs from the numbering used in subsequent years. To maintain consistency across years, we use the post-2015 state numbering convention here.

*/
	gen str subnatid1 = ""
	replace subnatid1 = "1 - Dakar"        if ba3 == 1
	replace subnatid1 = "2 - Ziguinchor"   if ba3 == 2
	replace subnatid1 = "3 - Diourbel"     if ba3 == 3
	replace subnatid1 = "4 - Saint-Louis"  if ba3 == 4
	replace subnatid1 = "5 - Tambacounda"  if ba3 == 5
	replace subnatid1 = "6 - Kaolack"      if ba3 == 6
	replace subnatid1 = "7 - Thies"        if ba3 == 7
	replace subnatid1 = "8 - Louga"        if ba3 == 8
	replace subnatid1 = "9 - Fatick"       if ba3 == 9
	replace subnatid1 = "10 - Kolda"       if ba3 == 10
	replace subnatid1 = "11 - Matam"       if ba3 == 11
	replace subnatid1 = "12 - Kaffrine"    if ba3 == 12
	replace subnatid1 = "13 - Kedougou"    if ba3 == 13
	replace subnatid1 = "14 - Sedhiou"     if ba3 == 14
	label var subnatid1 "Subnational ID at First Administrative Level"
*</_subnatid1_>


*<_subnatid2_>
	gen str subnatid2 = ""
	label var subnatid2 "Subnational ID at Second Administrative Level"
*</_subnatid2_>


*<_subnatid3_>
	gen str subnatid3 = ""
	label var subnatid3 "Subnational ID at Third Administrative Level"
*</_subnatid3_>


*<_subnatidsurvey_>
/* <_subnatidsurvey_note>

	Variable denoting lowest administrative info to which the survey is still significat.
	See entry in GLD Guidelines (https://github.com/worldbank/gld/blob/main/Support/A%20-%20Guides%20and%20Documentation/GLD_1.0_Guidelines.docx) for more details

</_subnatidsurvey_note> */
	gen str subnatidsurvey = subnatid1
	label var subnatidsurvey "Administrative level at which survey is representative"
*</_subnatidsurvey_>


*<_subnatid1_prev_>
/* <_subnatid1_prev_note>

	subnatid1_prev is coded as missing unless the classification used for subnatid1 has changed since the previous survey.

</_subnatid1_prev_note> */
	gen subnatid1_prev = .
	label var subnatid1_prev "Classification used for subnatid1 from previous survey"
*</_subnatid1_prev_>


*<_subnatid2_prev_>
	gen subnatid2_prev = .
	label var subnatid2_prev "Classification used for subnatid2 from previous survey"
*</_subnatid2_prev_>


*<_subnatid3_prev_>
	gen subnatid3_prev = .
	label var subnatid3_prev "Classification used for subnatid3 from previous survey"
*</_subnatid3_prev_>


*<_gaul_adm1_code_>
	gen gaul_adm1_code = .
	label var gaul_adm1_code "Global Administrative Unit Layers (GAUL) Admin 1 code"
*</_gaul_adm1_code_>


*<_gaul_adm2_code_>
	gen gaul_adm2_code = .
	label var gaul_adm2_code "Global Administrative Unit Layers (GAUL) Admin 2 code"
*</_gaul_adm2_code_>


*<_gaul_adm3_code_>
	gen gaul_adm3_code = .
	label var gaul_adm3_code "Global Administrative Unit Layers (GAUL) Admin 3 code"
*</_gaul_adm3_code_>

}


/*%%=============================================================================================
	4: Demography
==============================================================================================%%*/

{

*<_hsize_>
	gen help_1 = 1
	bys hhid: egen hsize = total(help_1)
	label var hsize "Household size"
*</_hsize_>


*<_age_>

	gen age = .
	replace age=3 if b4_r==. //0 to 6 years
	replace age=11 if b4_r==1
	replace age=17 if b4_r==2
	replace age=22 if b4_r==3
	replace age=27 if b4_r==4
	replace age=32 if b4_r==5
	replace age=37 if b4_r==6
	replace age=42 if b4_r==7
	replace age=47 if b4_r==8
	replace age=52 if b4_r==9
	replace age=57 if b4_r==10
	replace age=62 if b4_r==11
	replace age=67 if b4_r==12
	replace age=72 if b4_r==13
	replace age=77 if b4_r==14
	replace age=80 if b4_r==15
	label var age "Individual age"
*</_age_>


*<_male_>
	gen male = b3
	recode male 2=0
	label var male "Sex - Ind is male"
	la de lblmale 1 "Male" 0 "Female"
	label values male lblmale
*</_male_>


*<_relationharm_>
	** Each household must have exactly one head **

	*Priority: 
	*(1) respondent originally coded `head
	gen relationharm = b5
	recode relationharm 7=6
	
	*If household has no head or more than one head:
	gen head = 1 if relationharm == 1
	bys hhid : egen number_heads = total(head)
	
	/*
	
	number_heads
	-----------------------------------------------------------
				  |      Freq.    Percent      Valid       Cum.
	--------------+--------------------------------------------
	Valid   0     |         74       0.14       0.14       0.14
			1     |      53588      99.86      99.86     100.00
			Total |      53662     100.00     100.00           
	-----------------------------------------------------------

	unique hhid if number_heads == 0
		Number of unique values of hhid is  9
	Number of records is  74

	*/
	
	*(2) spouse if no head
	bys hhid: replace relationharm = 1 if relationharm == 2 & number_heads == 0
	drop head number_heads
	
	*(3) oldest member if still no head
	gen head = relationharm == 1
	bys hhid : egen number_heads = total(head)
	
	bys hhid (age) : gen oldest = 1 if (_n == _N)
	bys hhid: replace relationharm = 1 if relationharm != 1 & number_heads == 0 & oldest == 1
	bys hhid: replace relationharm = 5 if relationharm != 1 & number_heads == 0 & oldest != 1
	
	*(4) If there is more than one head, keep the oldest
	bys hhid (head age) : gen oldest_head = 1 if (_n == _N)
	bys hhid: replace relationharm = 1 if relationharm == 1 & inrange(number_heads,2,99) & oldest_head == 1
	bys hhid: replace relationharm = 5 if inrange(number_heads,2,99) & oldest_head != 1
	
	*Prove that number_heads is now equal to 1 for all households
	drop head number_heads
	gen head = 1 if relationharm == 1
	bys hhid : egen number_heads = total(head)
	assert number_heads == 1
	
	label var relationharm "Relationship to the head of household - Harmonized"
	la de lblrelationharm  1 "Head of household" 2 "Spouse" 3 "Children" 4 "Parents" 5 "Other relatives" 6 "Other and non-relatives"
	label values relationharm  lblrelationharm
*</_relationharm_>



*<_relationcs_>
	gen relationcs = b5
	label var relationcs "Relationship to the head of household - Country original"
*</_relationcs_>


*<_marital_>
	gen byte marital = b14
	recode marital 1=2 2/4=1 5=4 6=5
	label var marital "Marital status"
	la de lblmarital 1 "Married" 2 "Never Married" 3 "Living together" 4 "Divorced/Separated" 5 "Widowed"
	label values marital lblmarital
*</_marital_>


*<_eye_dsablty_>
	gen eye_dsablty = b41
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all"
	label values eye_dsablty dsablty
	label var eye_dsablty "Disability related to eyesight"
*</_eye_dsablty_>


*<_hear_dsablty_>
	gen hear_dsablty = b42
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values hear_dsablty dsablty
	label var hear_dsablty "Disability related to hearing"
*</_hear_dsablty_>


*<_walk_dsablty_>
	gen walk_dsablty = b43
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values walk_dsablty dsablty
	label var walk_dsablty "Disability related to walking or climbing stairs"
*</_walk_dsablty_>


*<_conc_dsord_>
	gen conc_dsord = b44
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values conc_dsord dsablty
	label var conc_dsord "Disability related to concentration or remembering"
*</_conc_dsord_>


*<_slfcre_dsablty_>
	gen slfcre_dsablty  = b45
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values slfcre_dsablty dsablty
	label var slfcre_dsablty "Disability related to selfcare"
*</_slfcre_dsablty_>


*<_comm_dsablty_>
	gen comm_dsablty = b46
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values comm_dsablty dsablty
	label var comm_dsablty "Disability related to communicating"
*</_comm_dsablty_>

}


/*%%=============================================================================================
	5: Migration
==============================================================================================%%*/

*****************************************
*****************************************
*** --> Questions B9 - B13 are migration
*****************************************
*****************************************
{

*<_migrated_mod_age_>
	gen migrated_mod_age = 0
	label var migrated_mod_age "Migration module application age"
*</_migrated_mod_age_>


*<_migrated_ref_time_>
	gen migrated_ref_time = 99
	label var migrated_ref_time "Reference time applied to migration questions (in years)"
*</_migrated_ref_time_>


*<_migrated_binary_>
	gen migrated_binary = b9
	recode migrated_binary (1 = 0) (2 = 1)
	label de lblmigrated_binary 0 "No" 1 "Yes"
	label values migrated_binary lblmigrated_binary
	label var migrated_binary "Individual has migrated"
*</_migrated_binary_>


*<_migrated_years_>
	gen migrated_years = b10
	replace migrated_years = . if migrated_binary != 1
	label var migrated_years "Years since latest migration"
*</_migrated_years_>


*<_migrated_from_urban_>
	gen migrated_from_urban = .
	replace migrated_from_urban = 0 if inlist(b11a, 1, 2) & migrated_binary == 1
	replace migrated_from_urban = 1 if inlist(b11a, 3, 4) & migrated_binary == 1
	replace migrated_from_urban = . if b11a == 5
	replace migrated_from_urban = . if migrated_binary != 1
	label de lblmigrated_from_urban 0 "Rural" 1 "Urban"
	label values migrated_from_urban lblmigrated_from_urban
	label var migrated_from_urban "Migrated from area"
*</_migrated_from_urban_>


*<_migrated_from_cat_>
	gen migrated_from_cat = .
	* We cannot distinguish admin2 (department) for current residence, only admin1 (region).
	* b11a codes 1 & 3: same region as current residence  --> cat 3 (from same admin1)
	* b11a codes 2 & 4: different region                  --> cat 4 (from other admin1)
	* b11a code  5    : from abroad                       --> cat 5 (from other country)
	replace migrated_from_cat = 3 if inlist(b11a, 1, 3) & migrated_binary == 1
	replace migrated_from_cat = 4 if inlist(b11a, 2, 4) & migrated_binary == 1
	replace migrated_from_cat = 5 if b11a == 5           & migrated_binary == 1
	replace migrated_from_cat = . if migrated_binary != 1
	label de lblmigrated_from_cat 1 "From same admin3 area" 2 "From same admin2 area" ///
		3 "From same admin1 area" 4 "From other admin1 area" 5 "From other country" ///
		6 "Within country, admin unknown" 7 "Wholly unknown"
	label values migrated_from_cat lblmigrated_from_cat
	label var migrated_from_cat "Category of migration area"
*</_migrated_from_cat_>


*<_migrated_from_code_>
	gen migrated_from_code = ""
	replace migrated_from_code = "" if migrated_binary != 1
	label var migrated_from_code "Code of migration area as subnatid level of migrated_from_cat"
*</_migrated_from_code_>


*<_migrated_from_country_>
	gen migrated_from_country = ""
	* b11c country codes for abroad migrants (b11a == 5)
	replace migrated_from_country = "BEN" if b11c == 1  & migrated_binary == 1
	replace migrated_from_country = "BFA" if b11c == 2  & migrated_binary == 1
	replace migrated_from_country = "CIV" if b11c == 3  & migrated_binary == 1
	replace migrated_from_country = "GNB" if b11c == 4  & migrated_binary == 1
	replace migrated_from_country = "MLI" if b11c == 5  & migrated_binary == 1
	replace migrated_from_country = "NER" if b11c == 6  & migrated_binary == 1
	replace migrated_from_country = "TGO" if b11c == 7  & migrated_binary == 1
	replace migrated_from_country = "GIN" if b11c == 8  & migrated_binary == 1
	replace migrated_from_country = "GMB" if b11c == 9  & migrated_binary == 1
	replace migrated_from_country = "Other ECOWAS"         if b11c == 10 & migrated_binary == 1
	replace migrated_from_country = "MRT" if b11c == 11 & migrated_binary == 1
	replace migrated_from_country = "Other Africa non-ECOWAS" if b11c == 12 & migrated_binary == 1
	replace migrated_from_country = "FRA" if b11c == 13 & migrated_binary == 1
	replace migrated_from_country = "ESP" if b11c == 14 & migrated_binary == 1
	replace migrated_from_country = "ITA" if b11c == 15 & migrated_binary == 1
	replace migrated_from_country = "Other Americas"       if b11c == 16 & migrated_binary == 1
	replace migrated_from_country = "Other non-African"    if b11c == 17 & migrated_binary == 1
	replace migrated_from_country = "" if migrated_from_cat != 5
	replace migrated_from_country = "" if migrated_binary != 1
	label var migrated_from_country "Code of migration country (ISO 3 Letter Code)"
*</_migrated_from_country_>

*<_migrated_reason_>
	gen migrated_reason = .
	replace migrated_reason = 1 if b12 == 1 & migrated_binary == 1
	replace migrated_reason = 2 if b12 == 2 & migrated_binary == 1
	replace migrated_reason = 3 if inlist(b12, 3, 4, 6) & migrated_binary == 1
	replace migrated_reason = 4 if b12 == 5 & migrated_binary == 1
	replace migrated_reason = 5 if b12 == 7 & migrated_binary == 1
	replace migrated_reason = . if migrated_binary != 1
	label de lblmigrated_reason 1 "Family reasons" 2 "Educational reasons" ///
		3 "Employment" 4 "Forced (political reasons, natural disaster, …)" 5 "Other reasons"
	label values migrated_reason lblmigrated_reason
	label var migrated_reason "Reason for migrating"
*</_migrated_reason_>


}


/*%%=============================================================================================
	6: Education
==============================================================================================%%*/


{

*<_ed_mod_age_>

/* <_ed_mod_age_note>

Education module is only asked to those XX and older.

</_ed_mod_age_note> */
/* Senegal-specific note (original):
	Education information is available for individuals
	aged seven years and older.
*/

	gen byte ed_mod_age = 7
label var ed_mod_age "Education module application age"

*</_ed_mod_age_>


*<_school_>

	gen byte school = .
	replace school = 1 if b29 == 1
	replace school = 0 if b29 == 2
	label var school "Attending school"
	la de lblschool 0 "No" 1 "Yes"
	label values school  lblschool

*</_school_>


*<_literacy_>

/* <_literacy_note>
	Individuals are considered literate if they can read
	and write in at least one of the five language categories.
</_literacy_note> */

	gen byte literacy = .
	replace literacy = 1 if b40_1 == 1 | b40_2 == 1 | b40_3 == 1 | b40_4 == 1 | b40_5 == 1
	replace literacy = 0 if b40_1 == 2 & b40_2 == 2 & b40_3 == 2 & b40_4 == 2 & b40_5 == 2
	label var literacy "Individual can read & write"
	la de lblliteracy 0 "No" 1 "Yes"
	label values literacy lblliteracy

*</_literacy_>


*<_educy_>

/* <_educy_note>
	Years of education are derived from the highest grade
	successfully completed (b35), based on six years of
	primary, four years of lower secondary, and three years
	of upper secondary education. Years are left missing
	where programme equivalence cannot be established.
	Higher education of eight years or more is assigned
	21 years.
</_educy_note> */

	gen byte educy = .

	* Preschool
	replace educy = 0 if b35 == 1

	* Primary education
	replace educy = b35 - 1 if inrange(b35, 2, 7)

	* Lower secondary general education
	replace educy = b35 - 5 if inrange(b35, 12, 15)

	* Upper secondary general education
	replace educy = b35 - 5 if inrange(b35, 16, 18)

	* Higher education
	replace educy = b35 - 10 if inrange(b35, 24, 31)

	* Preschool where completed grade is unavailable
	replace educy = 0 if missing(educy) & b33 == 0

	* No formal education
	replace educy = 0 if inrange(b30, 2, 3)

	label var educy "Years of education"

*</_educy_>


*<_educat7_>

/* <_educat7_note>
	Educational attainment is derived from the highest grade
	successfully completed (b35), supplemented by the level
	attended (b33) and the highest diploma obtained (b36).
	Individuals who have never attended formal education,
	including those with Quranic education only, are classified
	as having no formal education (b30).
	Community school and vocational programmes are classified
	conservatively where level completion cannot be established.
</_educat7_note> */

	gen byte educat7 = .

	* No formal education or preschool only
	replace educat7 = 1 if b35 == 1

	* Primary incomplete
	replace educat7 = 2 if inrange(b35, 2, 6)

	* Primary complete: CM2
	replace educat7 = 3 if b35 == 7

	* Community school
	replace educat7 = 2 if inrange(b35, 8, 11)

	* Lower secondary general education
	replace educat7 = 4 if inrange(b35, 12, 15)

	* Upper secondary incomplete
	replace educat7 = 4 if inrange(b35, 16, 17)

	* Upper secondary complete: Terminale
	replace educat7 = 5 if b35 == 18

	* Secondary technical and vocational education
	replace educat7 = 4 if inrange(b35, 19, 23)

	* Higher education
	replace educat7 = 7 if inrange(b35, 24, 31) & b33 == 7
	replace educat7 = 6 if inrange(b35, 24, 31) & b33 == 8

	* Use level attended where completed grade is unavailable
	replace educat7 = 1 if missing(educat7) & b33 == 0
	replace educat7 = 2 if missing(educat7) & inrange(b33, 1, 2)
	replace educat7 = 4 if missing(educat7) & inrange(b33, 3, 6)
	replace educat7 = 7 if missing(educat7) & b33 == 7
	replace educat7 = 6 if missing(educat7) & b33 == 8

	* Refine classification using the highest diploma obtained

	* CEPE / CFEE
	replace educat7 = 3 if b36 == 2 & inrange(educat7, 1, 2)

	* BEPC / BEFM
	replace educat7 = 4 if b36 == 3 & inrange(educat7, 1, 3)

	* BAC / DT / BT
	replace educat7 = 5 if b36 == 6 & inrange(educat7, 1, 4)

	* DEUG / DUT / BTS
	replace educat7 = 6 if b36 == 7 & b33 == 8
	replace educat7 = 7 if b36 == 7 & b33 == 7

	* University-level qualifications
	replace educat7 = 7 if inrange(b36, 8, 11)

	* No formal education
	replace educat7 = 1 if inrange(b30, 2, 3)

	label var educat7 "Level of education 1"
	la de lbleducat7 1 "No education" 2 "Primary incomplete" 3 "Primary complete" 4 "Secondary incomplete" 5 "Secondary complete" 6 "Higher than secondary but not university" 7 "University incomplete or complete", replace
	label values educat7 lbleducat7

*</_educat7_>


*<_educat5_>

	gen byte educat5 = educat7
	recode educat5 4=3 5=4 6 7=5
	label var educat5 "Level of education 2"
	la de lbleducat5 1 "No education" 2 "Primary incomplete"  3 "Primary complete but secondary incomplete" 4 "Secondary complete" 5 "Some tertiary/post-secondary"
	label values educat5 lbleducat5

*</_educat5_>


*<_educat4_>

	gen byte educat4 = educat7
	recode educat4 (2 3 4=2) (5=3) (6 7=4)
	label var educat4 "Level of education 3"
	la de lbleducat4 1 "No education" 2 "Primary" 3 "Secondary" 4 "Post-secondary"
	label values educat4 lbleducat4

*</_educat4_>


*<_educat_orig_>

	clonevar educat_orig = b33
	label var educat_orig "Original survey education code"

*</_educat_orig_>


*<_educat_isced_>

	gen educat_isced = .
	label var educat_isced "ISCED standardised level of education"

*</_educat_isced_>


*----------6.1: Education cleanup------------------------------*

*<_% Correction min age_>

** Drop info for cases under the age for which questions to be asked (do not need a variable for this)
local ed_vars "school literacy educy educat7 educat5 educat4 educat_orig educat_isced"

foreach ed_var of local ed_vars {
	cap confirm numeric variable `ed_var'
	if _rc == 0 { // is indeed numeric
		replace `ed_var' = . if ( age < ed_mod_age & !missing(age) )
	}
	else { // is not
		replace `ed_var' = "" if ( age < ed_mod_age & !missing(age) )
	}
}


*</_% Correction min age_>


}


/*%%=============================================================================================
	7: Training
==============================================================================================%%*/


{

*<_vocational_>
	gen vocational = b38
	recode vocational 2/3=1 4=0
	label de lblvocational 0 "No" 1 "Yes"
	label var vocational "Ever received vocational training"
*</_vocational_>

*<_vocational_type_>
	gen vocational_type = .
	label de lblvocational_type 1 "Inside Enterprise" 2 "External"
	label values vocational_type lblvocational_type
	label var vocational_type "Type of vocational training"
*</_vocational_type_>

*<_vocational_length_l_>
	gen vocational_length_l = .
	label var vocational_length_l "Length of training in months, lower limit"
*</_vocational_length_l_>

*<_vocational_length_u_>
	gen vocational_length_u = .
	label var vocational_length_u "Length of training in months, upper limit"
*</_vocational_length_u_>

*<_vocational_field_orig_>
	gen str vocational_field_orig = ""
	replace vocational_field_orig = "1 -  administration generale" if b39==1
	replace vocational_field_orig = "2 -  administration judiciaire" if b39==2
	replace vocational_field_orig = "3 -  agricultures et elevages" if b39==3
	replace vocational_field_orig = "4 -  architecture, urbanisme" if b39==4
	replace vocational_field_orig = "5 -  armee" if b39==5
	replace vocational_field_orig = "6 -  artisans" if b39==6
	replace vocational_field_orig = "7 -  artistes divers" if b39==7
	replace vocational_field_orig = "8 - autres sciences physiques appliquees" if b39==8
	replace vocational_field_orig = "9 -  banques, assurances" if b39==9
	replace vocational_field_orig = "10 -  bois et forets" if b39==10
	replace vocational_field_orig = "11 -  chaudronnerie, constructions metall" if b39==11
	replace vocational_field_orig = "12 -  cinema, theatre, arts" if b39==12
	replace vocational_field_orig = "13 -  commerce" if b39==13
	replace vocational_field_orig = "14 -  developpement rural, genie rurale" if b39==14
	replace vocational_field_orig = "15 -  diplomatie" if b39==15
	replace vocational_field_orig = "16 -  documentation, musees" if b39==16
	replace vocational_field_orig = "17 -  economie" if b39==17
	replace vocational_field_orig = "18 -  education physique et sportive" if b39==18
	replace vocational_field_orig = "19 -  education specialiste" if b39==19
	replace vocational_field_orig = "20 -  electronique, electrotechnique, ele" if b39==20
	replace vocational_field_orig = "21 -  emploi domestique" if b39==21
	replace vocational_field_orig = "22 -  enseignant primaire" if b39==22
	replace vocational_field_orig = "23 -  enseignant secondaire" if b39==23
	replace vocational_field_orig = "24 -  enseignant superieur" if b39==24
	replace vocational_field_orig = "25 - enseignement general  (cours primai" if b39==25
	replace vocational_field_orig = "26 -  filature, tissage, bonneterie" if b39==26
	replace vocational_field_orig = "27 -  fiscalite, finances, transit, domai" if b39==27
	replace vocational_field_orig = "28 -  formation periscolaire" if b39==28
	replace vocational_field_orig = "29 -  genie civil, travaux publics, batiment" if b39==29
	replace vocational_field_orig = "30 -  gestion, comptabilite, organisation" if b39==30
	replace vocational_field_orig = "31 -  hotellerie, tourisme" if b39==31
	replace vocational_field_orig = "32 -  industries alimentaires, boissons," if b39==32
	replace vocational_field_orig = "33 -  industries chimiques" if b39==33
	replace vocational_field_orig = "34 -  information, journalisme" if b39==34
	replace vocational_field_orig = "35 -  informatique" if b39==35
	replace vocational_field_orig = "36 -  interpretariat" if b39==36
	replace vocational_field_orig = "37 -  lettres, histo-geo" if b39==37
	replace vocational_field_orig = "38 -  mathematiques, statistique et autre" if b39==38
	replace vocational_field_orig = "39 -  mecanique generale, mecanique de pr" if b39==39
	replace vocational_field_orig = "40 -  medecine et sante publique" if b39==40
	replace vocational_field_orig = "41 -  menuiserie, charpenterie, ebanister" if b39==41
	replace vocational_field_orig = "42 -  mines, carrieres, geologie, hydraul" if b39==42
	replace vocational_field_orig = "43 -  peches" if b39==43
	replace vocational_field_orig = "44 -  photogravure, imprimerie" if b39==44
	replace vocational_field_orig = "45 -  police" if b39==45
	replace vocational_field_orig = "46 -  professions liberales de services" if b39==46
	replace vocational_field_orig = "47 -  sauvetage" if b39==47
	replace vocational_field_orig = "48 -  sciences de la nature" if b39==48
	replace vocational_field_orig = "49 -  sciences sociales, droit" if b39==49
	replace vocational_field_orig = "50 -  secretariat" if b39==50
	replace vocational_field_orig = "51 -  serie a (litteraire)" if b39==51
	replace vocational_field_orig = "52 -  serie c (sciences)" if b39==52
	replace vocational_field_orig = "53 -  serie d (sciences)" if b39==53
	replace vocational_field_orig = "54 -  soins personnels" if b39==54
	replace vocational_field_orig = "55 -  tannerie, maroquinerie, cordonnerie" if b39==55
	replace vocational_field_orig = "56 -  telecommunication" if b39==56
	replace vocational_field_orig = "58 -  topographie, cartographie" if b39==58
	replace vocational_field_orig = "59 -  transports" if b39==59
	replace vocational_field_orig = "60 -  verrerie, vitrerie, poterie, cerami" if b39==60
	label var vocational_field_orig "Original field of training information"
*</_vocational_field_orig_>

*<_vocational_financed_>
	gen vocational_financed = .
	label de lblvocational_financed 1 "Employer" 2 "Government" 3 "Mixed Employer/Government" 4 "Own funds" 5 "Other"
	label var vocational_financed "How training was financed"
*</_vocational_financed_>

}


/*%%=============================================================================================
	8: Labour
==============================================================================================%%*/


*<_minlaborage_>
	gen byte minlaborage =10
	label var minlaborage "Labor module application age"
*</_minlaborage_>


*----------8.1: 7 day reference overall------------------------------*

{
*<_lstatus_>
	* C4c is the seven-day internship/apprenticeship question; codes 1 and 2 are both affirmative.
	** Employed **
	
	* Employed should be anyone who says yes to the c (7 day) questions c1 to c5 
	* plus those who have done at least one of the c6 activities
	* plus those who will be back within a month (c8 is 1 | 2)
	*                     or were off due to leave (annual/medical) or strike (c9 is 1,2, or 3)
	
	* Unemployment questions (determine whether unemployed or NLF are questions from section G)

	gen byte lstatus = .
	*c5c includes people working on their own things at home , there is no information on whether they sell or not.
	replace lstatus=1 if c1c==1 | c2c==1 | c3c==1 | inlist(c4c,1,2) | c5c==1 
	replace lstatus=1 if inlist(c8,1,2)
	replace lstatus=1 if inlist(c9,1,2,3)
	
	forvalues i = 1/7 {
		replace lstatus = 1 if c6_`i' == 1
	}
	
	** Unemployed **
	gen active = (g1 == 1 | g2 == 1)
	gen passive = (g8 == 1)
	gen starters = (g5 == 16) //future starter
	
	replace lstatus = 2 if (active == 1 & passive == 1) & missing(lstatus)
	replace lstatus = 2 if starters == 1 & missing(lstatus)

	** NLF **
	replace lstatus=3 if missing(lstatus)
	
	replace lstatus = . if age < minlaborage
	label var lstatus "Labor status"
	la de lbllstatus 1 "Employed" 2 "Unemployed" 3 "Non-LF"
	label values lstatus lbllstatus
*</_lstatus_>


*<_potential_lf_>
	gen byte potential_lf = .
	replace potential_lf = (active == 1 | passive == 1)
	replace potential_lf = . if age < minlaborage & age != .
	replace potential_lf = . if lstatus != 3
	label var potential_lf "Potential labour force status"
	la de lblpotential_lf 0 "No" 1 "Yes"
	label values potential_lf lblpotential_lf
*</_potential_lf_>


*<_underemployment_>
	gen byte underemployment = .
	replace underemployment = . if age < minlaborage & age != .
	replace underemployment = . if lstatus != 1
	label var underemployment "Underemployment status"
	la de lblunderemployment 0 "No" 1 "Yes"
	label values underemployment lblunderemployment
*</_underemployment_>


*<_nlfreason_>
	/*
	01. No reason given 
	02. There is no suitable/appropriate job (in relation to my skills, abilities) 
	03. Does not think they can get a job matching their qualifications 
	04. Illness, accident 
	05. Disability 
	06. Maternity 
	07. Personal or family reasons 
	08. Does not know how to search for a job 
	09. Low season 
	10. I have not started looking for work yet 
	11. Wages are very low 
	12. It is not easy to start a personal business 
	13. Lack of funding 
	14. Does not need it to live or does not want to work 
	15. Waiting for a response to a job application 
	16. Has a job that starts later 
	17. I am waiting to be reinstated in my previous job 
	18. I have already made arrangements to start an independent activity later 
	19. Training leave or training 
	20. Other, please specify
	*/
	gen byte nlfreason= g5
	recode nlfreason (1 2 3 8 9 10 11 12 13 14 15 17 18 20 = 5) (5 = 4) (6 7 = 2) (19 = 1)
	
	replace nlfreason = . if lstatus != 3
	label var nlfreason "Reason not in the labor force"
	la de lblnlfreason 1 "Student" 2 "Housekeeper" 3 "Retired" 4 "Disabled" 5 "Other"
	label values nlfreason lblnlfreason
*</_nlfreason_>


*<_unempldur_l_>
	gen byte unempldur_l= g4 if g4 != 99
	replace unempldur_l = . if lstatus != 2
	label var unempldur_l "Unemployment duration (months) lower bracket"
*</_unempldur_l_>


*<_unempldur_u_>
	gen byte unempldur_u=unempldur_l
	replace unempldur_u = . if lstatus != 2
	label var unempldur_u "Unemployment duration (months) upper bracket"
*</_unempldur_u_>
}


*----------8.2: 7 day reference main job------------------------------*

*************************************************************************************************
* First note that the questionnaire as on ILO and other places does not seem correct. Use 
* file MAN_MANUEL_ENES_2015 DV_05_06_15
* Moreover, we cannot only use section D as that is the section for employees. Section
* for own account and employers is, for example, section E. Section F is for farm workers
* they need to be combined.

*************************************************************************************************

{
*<_empstat_>

/* <_empstat_note>
	Apprentices and interns are classified as paid employees,
	unless explicitly identified as unpaid (review guidance).
	The original survey category does not distinguish between
	apprentices and interns.
</_empstat_note> */

	gen byte empstat=c14 if lstatus == 1
	recode empstat (1/3 7=1) (4=3) (6=4) (5 8=2)
	replace empstat = . if lstatus != 1
	label var empstat "Employment status during past week primary job 7 day recall"
	la de lblempstat 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat lblempstat

*</_empstat_>

*<_ocusec_>
	gen byte ocusec = .
	replace ocusec=1 if inrange(d5,1,2)
	replace ocusec=2 if inrange(d5,2,10) | inrange(e4,3,10) | inrange(f6,1,5)
	replace ocusec=4 if d5==11 | e4==11
	replace ocusec = . if lstatus != 1
	label var ocusec "Sector of activity primary job 7 day recall"
	la de lblocusec 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec lblocusec
*</_ocusec_>


*<_industry_orig_>
	tostring d4b, gen (industry_helper)
	tostring e3_b, gen(industry_helper_1)
	tostring f5, gen(industry_helper_2)
	gen industry_orig = ""
	replace industry_orig=industry_helper if inrange(c14,1,3) | c14==7
	replace industry_orig=industry_helper_1 if c14==4 | c14==6
	replace industry_orig=industry_helper_2 if c14==5 | c14==8
	replace industry_orig = "" if lstatus != 1
	label var industry_orig "Original survey industry code, main job 7 day recall"
*</_industry_orig_>


*<_industrycat_isic_>
	gen industrycat_isic = substr(4 * "0", 1, 4 - length(industry_orig)) + industry_orig
	replace industrycat_isic="" if industrycat_isic=="000." | industrycat_isic=="0000" | lstatus != 1
	replace industrycat_isic="0100" if industrycat_isic=="0134" | industrycat_isic=="0136" | industrycat_isic=="0147" | industrycat_isic=="0137" | industrycat_isic=="0148"
	replace industrycat_isic="0200" if industrycat_isic=="0211" | industrycat_isic=="0212" | industrycat_isic=="0213" 
	replace industrycat_isic="0300" if industrycat_isic=="0301" | industrycat_isic=="0302" | industrycat_isic=="0303" 
	replace industrycat_isic="0600" if industrycat_isic=="0601" 
	replace industrycat_isic="0700" if industrycat_isic=="0722" | industrycat_isic=="0726" |industrycat_isic=="0724" | industrycat_isic=="0725" 
	replace industrycat_isic="0800" if industrycat_isic=="0821" | industrycat_isic=="0822" |industrycat_isic=="0824" | industrycat_isic=="0825" | industrycat_isic=="0823" 
	replace industrycat_isic="1000" if industrycat_isic=="1021" | industrycat_isic=="1023" |industrycat_isic=="1091" | industrycat_isic=="1095" | industrycat_isic=="1022" | industrycat_isic=="1093" | industrycat_isic=="1094" 
	replace industrycat_isic="1300"	if industrycat_isic=="1321" | industrycat_isic=="1322" 
	replace industrycat_isic="1700" if industrycat_isic=="1703" 
	replace industrycat_isic="2000" if industrycat_isic=="2025" | industrycat_isic=="2024" 
	replace industrycat_isic="2100" if industrycat_isic=="2101" | industrycat_isic=="2102" 
	replace industrycat_isic="2200" if industrycat_isic=="2212" 
	replace industrycat_isic="2300" if industrycat_isic=="2321" | industrycat_isic=="2322" |industrycat_isic=="2332" | industrycat_isic=="2333" |industrycat_isic=="2331"
	replace industrycat_isic="2600" if industrycat_isic=="2612"|  industrycat_isic=="2611" | industrycat_isic=="2622"
	replace industrycat_isic = "3000" if industrycat_isic=="3014" 
	replace industrycat_isic="3100" if industrycat_isic=="3102" | industrycat_isic=="3101" 
	replace industrycat_isic="3200" if industrycat_isic=="3202" |industrycat_isic=="3203" 
	replace industrycat_isic="3800" if industrycat_isic=="3801" | industrycat_isic=="3802" 
	replace industrycat_isic="4100" if industrycat_isic=="4111" | industrycat_isic=="4120" 
	replace industrycat_isic="4300" if industrycat_isic=="4301" |industrycat_isic=="4302" | industrycat_isic=="4303" | industrycat_isic=="4304" 
	replace industrycat_isic="4600" if industrycat_isic=="4621" | industrycat_isic=="4622" | industrycat_isic=="4623" | industrycat_isic=="4631" | industrycat_isic=="4632" |industrycat_isic=="4633" | industrycat_isic=="4643" | industrycat_isic=="4644" | industrycat_isic=="4642" 
	replace industrycat_isic="4700" if industrycat_isic=="4724" | industrycat_isic=="4725" | industrycat_isic=="4727" |industrycat_isic=="4728" | industrycat_isic=="4729" | industrycat_isic=="4734" |industrycat_isic=="4743" | industrycat_isic=="4746" | industrycat_isic=="4735"
	replace industrycat_isic="5100" if industrycat_isic=="5101" | industrycat_isic=="5102"
	replace industrycat_isic="5300" if industrycat_isic=="5301" | industrycat_isic=="5302"
	replace industrycat_isic="6000" if industrycat_isic=="6001" | industrycat_isic=="6002" 
	replace industrycat_isic="6300" if industrycat_isic=="6302" 
	replace industrycat_isic="6400" if industrycat_isic=="6412" | industrycat_isic=="6431" | industrycat_isic=="6432" 
	replace industrycat_isic="6500" if industrycat_isic=="6501" | industrycat_isic=="6502" 
	replace industrycat_isic="6600" if industrycat_isic=="6601" | industrycat_isic=="6602" | industrycat_isic=="6603" 
	replace industrycat_isic="6900" if industrycat_isic=="6901" | industrycat_isic=="6902" 
	replace industrycat_isic="7000" if industrycat_isic=="7001" | industrycat_isic=="7002" 
	replace industrycat_isic="7100" if industrycat_isic=="7101" |industrycat_isic=="7102" 
	replace industrycat_isic="7400" if industrycat_isic=="7403" 
	replace industrycat_isic="7700" if industrycat_isic=="7702" | industrycat_isic=="7703" | industrycat_isic=="7704" 
	replace industrycat_isic="8200" if industrycat_isic=="8201" | industrycat_isic=="8203"  
	replace industrycat_isic="8600" if industrycat_isic=="8632" 
	replace industrycat_isic="8100" if industrycat_isic=="8101"
	replace industrycat_isic="9400" if industrycat_isic=="9431" | industrycat_isic=="9432" |industrycat_isic=="9433" 
	replace industrycat_isic="9600" if industrycat_isic=="9604" 
	replace industrycat_isic="9800" if industrycat_isic=="9801" | industrycat_isic=="9802"
	label var industrycat_isic "ISIC code of primary job 7 day recall"
	
	
	
	replace industrycat_isic = "" if lstatus != 1
	* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	*https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	
	/*preserve 
	drop if missing(industrycat_isic)
	int_classif_universe, var(industrycat_isic) universe(ISIC)
	count
	list
	assert `r(N)' == 0
	restore 
	*/
	
*</_industrycat_isic_>


*<_industrycat10_>
	gen byte industrycat10 = .
	replace industrycat10=1 if inrange(industrycat_isic,"0100","0399")
	replace industrycat10=2 if inrange(industrycat_isic,"0500","0999")
	replace industrycat10=3 if inrange(industrycat_isic,"1000","3399")
	replace industrycat10=4 if inrange(industrycat_isic,"3400","3999")
	replace industrycat10=5 if inrange(industrycat_isic,"4000","4399")
	replace industrycat10=6 if inrange(industrycat_isic,"4400","4799")
	replace industrycat10=7 if inrange(industrycat_isic,"4800","5399")
	replace industrycat10=6 if inrange(industrycat_isic,"5400","5699")
	replace industrycat10=7 if inrange(industrycat_isic,"5700","6399")
	replace industrycat10=8 if inrange(industrycat_isic,"6400","6899")
	replace industrycat10=8 if inrange(industrycat_isic,"6900","7599")
	replace industrycat10=8 if inrange(industrycat_isic,"7600","8299")
	replace industrycat10=9 if inrange(industrycat_isic,"8300","8419")
	replace industrycat10=9 if inrange(industrycat_isic,"8420", "8499")
	replace industrycat10=10 if inrange(industrycat_isic,"8500","8599")
	replace industrycat10=10 if inrange(industrycat_isic,"8600","8999")
	replace industrycat10=10 if inrange(industrycat_isic,"9000","9399")
	replace industrycat10=10 if inrange(industrycat_isic,"9400","9699")
	replace industrycat10=10 if inrange(industrycat_isic,"9700","9899")
	replace industrycat10=10 if inrange(industrycat_isic,"9900","9999")
	replace industrycat10 = . if lstatus != 1
	label var industrycat10 "1 digit industry classification, primary job 7 day recall"
	la de lblindustrycat10 1 "Agriculture" 2 "Mining" 3 "Manufacturing" 4 "Public utilities" 5 "Construction"  6 "Commerce" 7 "Transport and Comnunications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10 lblindustrycat10
*</_industrycat10_>


*<_industrycat4_>
	gen byte industrycat4 = industrycat10
	recode industrycat4 (1=1)(2 3 4 5 =2)(6 7 8 9=3)(10=4)
	label var industrycat4 "Broad Economic Activities classification, primary job 7 day recall"
	la de lblindustrycat4 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4 lblindustrycat4
*</_industrycat4_>



 *Problem: Lost observations for self employed because the raw data is not in digits but in strings. We have created a file that groups the occupation information to the one digit according to the strings. 
 rename e2 description
 preserve
 import delimited "`server'/`country'/`level_1'/`level_2_mast'/Programs/occup_codes_from_e2.csv", varnames(1) clear
 save "`server'/`country'/`level_1'/`level_2_mast'/occup_codes_from_e2.dta",replace
restore
 merge m:1 description using "`server'/`country'/`level_1'/`level_2_mast'/occup_codes_from_e2.dta"
 drop if _merge == 2
 drop _merge



*<_occup_orig_>
	tostring d3b, gen(isco_1) force
	tostring f4_c, gen(isco_3)
	gen occup_orig = ""
	replace occup_orig=isco_1 if inrange(c14,1,3) | c14==7
	replace occup_hint="9" if occup_hint=="10"
	replace occup_hint="" if occup_hint=="NA"
	replace occup_orig=occup_hint if c14==4 | c14==6
	replace occup_orig=isco_3 if c14==5 | c14==8
	label var occup_orig "Original occupation record primary job 7 day recall"
*</_occup_orig_>


*<_occup_isco_>


	gen isco1= isco_1 + substr("0000", 1, 4 - length(isco_1))
	replace isco1="" if isco1=="."
	gen isco3 = isco_3 + substr("0000", 1, 4 - length(isco_3)) 
	replace isco3="" if isco3=="."
	gen isco2 = occup_hint + substr("0000", 1, 4 - length(occup_hint)) 
	replace isco2="" if isco2=="0000"
	gen occup_isco = ""
	replace occup_isco = isco1 if  inrange(c14,1,3) | c14==7
	replace occup_isco = isco2 if c14==4 | c14==6
	replace occup_isco = isco3 if  c14==5 | c14==8
	replace occup_isco="" if occup_isco==".000" | lstatus != 1
	label var occup_isco "ISCO code of primary job 7 day recall"
	
	replace occup_isco = "" if lstatus != 1
	* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	/*
	preserve 
	drop if missing(occup_isco)
	int_classif_universe, var(occup_isco) universe(ISCO)
	count
	list
	assert `r(N)' == 0
	restore
	*/
	
*</_occup_isco_>


*<_occup_>
	gen byte occup = .
	replace occup=1 if inrange(occup_isco,"1000","1499")
	replace occup=2 if inrange(occup_isco,"2000","2699")
	replace occup=3 if inrange(occup_isco,"3000","3599")
	replace occup=4 if inrange(occup_isco,"4000","4499")
	replace occup=5 if inrange(occup_isco,"5000","5499")
	replace occup=6 if inrange(occup_isco,"6000","6499")
	replace occup=7 if inrange(occup_isco,"7000","7599")
	replace occup=8 if inrange(occup_isco,"8000","8399")
	replace occup=9 if inrange(occup_isco,"9000","9699")
	replace occup=10 if inrange(occup_isco,"0001","0999")
	replace occup = . if lstatus != 1
	label var occup "1 digit occupational classification, primary job 7 day recall"
	la de lbloccup 1 "Managers" 2 "Professionals" 3 "Technicians" 4 "Clerks" 5 "Service and market sales workers" 6 "Skilled agricultural" 7 "Craft workers" 8 "Machine operators" 9 "Elementary occupations" 10 "Armed forces"  99 "Others"
	label values occup lbloccup
*</_occup_>


*<_occup_skill_>
	gen occup_skill = .
	replace occup_skill = 3 if inrange(occup, 1, 3)
	replace occup_skill = 2 if inrange(occup, 4, 8)
	replace occup_skill = 1 if occup == 9
	la de lblskill 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill lblskill
	label var occup_skill "Skill based on ISCO standard primary job 7 day recall"
*</_occup_skill_>

*<_wage_no_compen_>
	* In the questionnaire, but of 12K working, 3K employees only 33 give answer to actual value 
	* d12a, by cateogry (d13) 669, not enough anywhere, set to missing
	gen double wage_no_compen = .
	replace wage_no_compen = . if lstatus != 1
	label var wage_no_compen "Last wage payment primary job 7 day recall"
*</_wage_no_compen_>


*<_unitwage_>

/* <_unitwage_note>
	Unitwage refers to the unit used to record wage_no_compen, *not* the unit of
	general wage payent. For example, PHL LFS asks about wage periodicity, then
	asks for basic daily pay. The value of that pay would be wage_no_compen,
	while unitwage is code 1 ("Daily") for all, regardless of the periodicity.
</_unitwage_note> */
	gen byte unitwage = . 	
	replace unitwage = . if mi(wage_no_compen)
	label var unitwage "Last wages' time unit primary job 7 day recall"
	la de lblunitwage 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Bimonthly"  5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
	label values unitwage lblunitwage
*</_unitwage_>


*<_whours_>
	gen whours = .
	replace whours =d29c*d29b if inrange(c14,1,3) | c14==7
	
	*weird hours per day and days per week, truncate it
	gen e20c_trun = e20c if inrange(e20c,0,24)
	gen e20b_trun = e20b if inrange(e20b,0,7)
	
	replace whours=e20c_trun*e20b_trun if (c14==4 | c14==6) & (e20c != 99) 
	replace whours=f15 if c14==5 | c14==8
	replace whours = . if lstatus != 1 | whours == 0
	label var whours "Hours of work in last week primary job 7 day recall"
*</_whours_>

*<_wmonths_>
	gen wmonths = .
	replace wmonths =d29a0 if inrange(c14,1,3) | c14==7
	replace wmonths=e20a0 if c14==4 | c14==6
	replace wmonths = . if lstatus != 1
	label var wmonths "Months of work in past 12 months primary job 7 day recall"
*</_wmonths_>


*<_wage_total_>
/* <_wage_total_note>

	Use gross wages when available and net wages only when gross wages are not available.
	This is done to make it easy to compare earnings in formal and informal sectors.

</_wage_total_note> */
	gen wage_total = .
	replace wage_total=( wage_no_compen)*wmonths if unitwage==5 & lstatus == 1 //Wage in monthly unit
	label var wage_total "Annualized total wage primary job 7 day recall"
*</_wage_total_>


*<_contract_>
	gen byte contract = d14 if lstatus == 1
	recode contract 1/4=1 5/7=0 8=.
	replace contract = . if lstatus != 1
	label var contract "Employment has contract primary job 7 day recall"
	la de lblcontract 0 "Without contract" 1 "With contract"
	label values contract lblcontract
*</_contract_>


*<_healthins_>
	gen byte healthins = d18_8 if lstatus == 1
	recode healthins 2=0 3=.
	replace healthins = . if lstatus != 1
	label var healthins "Employment has health insurance primary job 7 day recall"
	la de lblhealthins 0 "Without health insurance" 1 "With health insurance"
	label values healthins lblhealthins
*</_healthins_>


*<_socialsec_>
	gen byte socialsec = d18_10 if lstatus == 1
	recode socialsec 2=0 3=.
	label var socialsec "Employment has social security insurance primary job 7 day recall"
	la de lblsocialsec 1 "With social security" 0 "Without social secturity"
	label values socialsec lblsocialsec
*</_socialsec_>


*<_union_>
	gen byte union = d46 if lstatus == 1
	recode union 2=0
	replace union = . if lstatus != 1
	label var union "Union membership at primary job 7 day recall"
	la de lblunion 0 "Not union member" 1 "Union member"
	label values union lblunion
*</_union_>


*<_firmsize_l_>
	*employees
	gen firmsize_l = d8 if lstatus == 1 & d8 != 99
	gen total_workers = e10_1 + e10_2 + e10_3 + e10_4 + e10_5
	replace total_workers = . if total_workers == 99
	*employers and self employers
	replace firmsize_l = total_workers if missing(firmsize_l)
	replace firmsize_l = . if lstatus != 1
	label var firmsize_l "Firm size (lower bracket) primary job 7 day recall"
*</_firmsize_l_>


*<_firmsize_u_>
	gen firmsize_u= firmsize_l
	replace firmsize_u = . if lstatus != 1
	label var firmsize_u "Firm size (upper bracket) primary job 7 day recall"
*</_firmsize_u_>

}


*----------8.3: 7 day reference secondary job------------------------------*
* Since labels are the same as main job, values are labelled using main job labels


{
*<_empstat_2_>
	gen byte empstat_2 = .
	label var empstat_2 "Employment status during past week secondary job 7 day recall"
	label values empstat_2 lblempstat
*</_empstat_2_>


*<_ocusec_2_>
	gen byte ocusec_2 = .
	label var ocusec_2 "Sector of activity secondary job 7 day recall"
	label values ocusec_2 lblocusec
*</_ocusec_2_>


*<_industry_orig_2_>
	gen industry_orig_2 = .
	label var industry_orig_2 "Original survey industry code, secondary job 7 day recall"
*</_industry_orig_2_>


*<_industrycat_isic_2_>
	gen industrycat_isic_2 = .
	label var industrycat_isic_2 "ISIC code of secondary job 7 day recall"
*</_industrycat_isic_2_>


*<_industrycat10_2_>
	gen byte industrycat10_2 = .
	label var industrycat10_2 "1 digit industry classification, secondary job 7 day recall"
	label values industrycat10_2 lblindustrycat10
*</_industrycat10_2_>


*<_industrycat4_2_>
	gen byte industrycat4_2 = industrycat10_2
	recode industrycat4_2 (1=1)(2 3 4 5 =2)(6 7 8 9=3)(10=4)
	label var industrycat4_2 "Broad Economic Activities classification, secondary job 7 day recall"
	label values industrycat4_2 lblindustrycat4
*</_industrycat4_2_>


*<_occup_orig_2_>
	gen occup_orig_2 = .
	label var occup_orig_2 "Original occupation record secondary job 7 day recall"
*</_occup_orig_2_>


*<_occup_isco_2_>
	gen occup_isco_2 = ""
	label var occup_isco_2 "ISCO code of secondary job 7 day recall"
*</_occup_isco_2_>


*<_occup_2_>
	gen byte occup_2 = .
	label var occup_2 "1 digit occupational classification secondary job 7 day recall"
	label values occup_2 lbloccup
*</_occup_2_>


*<_occup_skill_2_>
	gen occup_skill_2 = .
	replace occup_skill_2 = 3 if inrange(occup_2, 1, 3)
	replace occup_skill_2 = 2 if inrange(occup_2, 4, 8)
	replace occup_skill_2 = 1 if occup_2 == 9
	la de lblskill2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2 lblskill2
	label var occup_skill_2 "Skill based on ISCO standard secondary job 7 day recall"
*</_occup_skill_2_>


*<_wage_no_compen_2_>
	gen double wage_no_compen_2 = .
	label var wage_no_compen_2 "Last wage payment secondary job 7 day recall"
*</_wage_no_compen_2_>


*<_unitwage_2_>
	gen byte unitwage_2 = .
	label var unitwage_2 "Last wages' time unit secondary job 7 day recall"
	label values unitwage_2 lblunitwage
*</_unitwage_2_>


*<_whours_2_>
	gen whours_2 = .
	label var whours_2 "Hours of work in last week secondary job 7 day recall"
*</_whours_2_>


*<_wmonths_2_>
	gen wmonths_2 = .
	label var wmonths_2 "Months of work in past 12 months secondary job 7 day recall"
*</_wmonths_2_>


*<_wage_total_2_>
	gen wage_total_2 = .
	label var wage_total_2 "Annualized total wage secondary job 7 day recall"
*</_wage_total_2_>


*<_firmsize_l_2_>
	gen firmsize_l_2 = .
	label var firmsize_l_2 "Firm size (lower bracket) secondary job 7 day recall"
*</_firmsize_l_2_>


*<_firmsize_u_2_>
	gen firmsize_u_2 = .
	label var firmsize_u_2 "Firm size (upper bracket) secondary job 7 day recall"
*</_firmsize_u_2_>

}

*----------8.4: 7 day reference additional jobs------------------------------*

*<_t_hours_others_>
	gen t_hours_others = .
	label var t_hours_others "Annualized hours worked in all but primary and secondary jobs 7 day recall"
*</_t_hours_others_>


*<_t_wage_nocompen_others_>
	gen t_wage_nocompen_others = .
	label var t_wage_nocompen_others "Annualized wage in all but 1st & 2nd jobs excl. bonuses, etc. 7 day recall"
*</_t_wage_nocompen_others_>


*<_t_wage_others_>
	gen t_wage_others = .
	label var t_wage_others "Annualized wage in all but primary and secondary jobs (12-mon ref period)"
*</_t_wage_others_>


*----------8.5: 7 day reference total summary------------------------------*


*<_t_hours_total_>
	gen t_hours_total = .
	label var t_hours_total "Annualized hours worked in all jobs 7 day recall"
*</_t_hours_total_>


*<_t_wage_nocompen_total_>
	gen t_wage_nocompen_total = .
	label var t_wage_nocompen_total "Annualized wage in all jobs excl. bonuses, etc. 7 day recall"
*</_t_wage_nocompen_total_>


*<_t_wage_total_>
	gen t_wage_total = .
	label var t_wage_total "Annualized total wage for all jobs 7 day recall"
*</_t_wage_total_>


*----------8.6: 12 month reference overall------------------------------*

{

*<_lstatus_year_>
	gen byte lstatus_year = .
	replace lstatus_year=. if age < minlaborage & age != .
	label var lstatus_year "Labor status during last year"
	la de lbllstatus_year 1 "Employed" 2 "Unemployed" 3 "Non-LF"
	label values lstatus_year lbllstatus_year
*</_lstatus_year_>

*<_potential_lf_year_>
	gen byte potential_lf_year = .
	replace potential_lf_year=. if age < minlaborage & age != .
	replace potential_lf_year = . if lstatus_year != 3
	label var potential_lf_year "Potential labour force status"
	la de lblpotential_lf_year 0 "No" 1 "Yes"
	label values potential_lf_year lblpotential_lf_year
*</_potential_lf_year_>


*<_underemployment_year_>
	gen byte underemployment_year = .
	replace underemployment_year = . if age < minlaborage & age != .
	replace underemployment_year = . if lstatus_year == 1
	label var underemployment_year "Underemployment status"
	la de lblunderemployment_year 0 "No" 1 "Yes"
	label values underemployment_year lblunderemployment_year
*</_underemployment_year_>


*<_nlfreason_year_>
	gen byte nlfreason_year=.
	label var nlfreason_year "Reason not in the labor force"
	la de lblnlfreason_year 1 "Student" 2 "Housekeeper" 3 "Retired" 4 "Disabled" 5 "Other"
	label values nlfreason_year lblnlfreason_year
*</_nlfreason_year_>


*<_unempldur_l_year_>
	gen byte unempldur_l_year=.
	label var unempldur_l_year "Unemployment duration (months) lower bracket"
*</_unempldur_l_year_>


*<_unempldur_u_year_>
	gen byte unempldur_u_year=.
	label var unempldur_u_year "Unemployment duration (months) upper bracket"
*</_unempldur_u_year_>

}

*----------8.7: 12 month reference main job------------------------------*

{

*<_empstat_year_>
	gen byte empstat_year = .
	label var empstat_year "Employment status during past week primary job 12 month recall"
	la de lblempstat_year 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat_year lblempstat_year
*</_empstat_year_>

*<_ocusec_year_>
	gen byte ocusec_year = .
	label var ocusec_year "Sector of activity primary job 12 month recall"
	la de lblocusec_year 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec_year lblocusec_year
*</_ocusec_year_>

*<_industry_orig_year_>
	gen industry_orig_year = .
	label var industry_orig_year "Original industry record main job 12 month recall"
*</_industry_orig_year_>


*<_industrycat_isic_year_>
	gen industrycat_isic_year = .

	* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	preserve 
	*drop if missing(industrycat_isic_year)
	*int_classif_universe, var(industrycat_isic_year) universe(ISIC)
	count
	*list
	*assert `r(N)' == 0
	restore 

	label var industrycat_isic_year "ISIC code of primary job 12 month recall"
*</_industrycat_isic_year_>

*<_industrycat10_year_>
	gen byte industrycat10_year = .
	label var industrycat10_year "1 digit industry classification, primary job 12 month recall"
	la de lblindustrycat10_year 1 "Agriculture" 2 "Mining" 3 "Manufacturing" 4 "Public utilities" 5 "Construction"  6 "Commerce" 7 "Transport and Comnunications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10_year lblindustrycat10_year
*</_industrycat10_year_>


*<_industrycat4_year_>
	gen byte industrycat4_year=industrycat10_year
	recode industrycat4_year (1=1)(2 3 4 5 =2)(6 7 8 9=3)(10=4)
	label var industrycat4_year "Broad Economic Activities classification, primary job 12 month recall"
	la de lblindustrycat4_year 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4_year lblindustrycat4_year
*</_industrycat4_year_>


*<_occup_orig_year_>
	gen occup_orig_year = .
	label var occup_orig_year "Original occupation record primary job 12 month recall"
*</_occup_orig_year_>


*<_occup_isco_year_>
	gen occup_isco_year = ""

	* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	preserve 
	*drop if missing(occup_isco_year)
	*int_classif_universe, var(occup_isco_year) universe(ISCO)
	count
	*list
	*assert `r(N)' == 0
	restore

	label var occup_isco_year "ISCO code of primary job 12 month recall"
*</_occup_isco_year_>


*<_occup_year_>
	gen byte occup_year = .
	label var occup_year "1 digit occupational classification, primary job 12 month recall"
	la de lbloccup_year 1 "Managers" 2 "Professionals" 3 "Technicians" 4 "Clerks" 5 "Service and market sales workers" 6 "Skilled agricultural" 7 "Craft workers" 8 "Machine operators" 9 "Elementary occupations" 10 "Armed forces"  99 "Others"
	label values occup_year lbloccup_year
*</_occup_year_>


*<_occup_skill_year_>
	gen occup_skill_year = .
	replace occup_skill_year = 3 if inrange(occup_year, 1, 3)
	replace occup_skill_year = 2 if inrange(occup_year, 4, 8)
	replace occup_skill_year = 1 if occup_year == 9
	la de lblskillyear 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_year lblskillyear
	label var occup_skill_year "Skill based on ISCO standard primary job 12 month recall"
*</_occup_skill_year_>


*<_wage_no_compen_year_> --- this var has the same name as other and when quoted in the keep and order codes is repeated.
	gen double wage_no_compen_year = .
	label var wage_no_compen_year "Last wage payment primary job 12 month recall"
*</_wage_no_compen_year_>


*<_unitwage_year_>
	gen byte unitwage_year = .
	label var unitwage_year "Last wages' time unit primary job 12 month recall"
	la de lblunitwage_year 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Bimonthly"  5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
	label values unitwage_year lblunitwage_year
*</_unitwage_year_>


*<_whours_year_>
	gen whours_year = .
	label var whours_year "Hours of work in last week primary job 12 month recall"
*</_whours_year_>


*<_wmonths_year_>
	gen wmonths_year = .
	label var wmonths_year "Months of work in past 12 months primary job 12 month recall"
*</_wmonths_year_>


*<_wage_total_year_>
	gen wage_total_year = .
	label var wage_total_year "Annualized total wage primary job 12 month recall"
*</_wage_total_year_>


*<_contract_year_>
	gen byte contract_year = .
	label var contract_year "Employment has contract primary job 12 month recall"
	la de lblcontract_year 0 "Without contract" 1 "With contract"
	label values contract_year lblcontract_year
*</_contract_year_>


*<_healthins_year_>
	gen byte healthins_year = .
	label var healthins_year "Employment has health insurance primary job 12 month recall"
	la de lblhealthins_year 0 "Without health insurance" 1 "With health insurance"
	label values healthins_year lblhealthins_year
*</_healthins_year_>


*<_socialsec_year_>
	gen byte socialsec_year = .
	label var socialsec_year "Employment has social security insurance primary job 7 day recall"
	la de lblsocialsec_year 1 "With social security" 0 "Without social secturity"
	label values socialsec_year lblsocialsec_year
*</_socialsec_year_>


*<_union_year_>
	gen byte union_year = .
	label var union_year "Union membership at primary job 12 month recall"
	la de lblunion_year 0 "Not union member" 1 "Union member"
	label values union_year lblunion_year
*</_union_year_>


*<_firmsize_l_year_>
	gen firmsize_l_year = .
	label var firmsize_l_year "Firm size (lower bracket) primary job 12 month recall"
*</_firmsize_l_year_>


*<_firmsize_u_year_>
	gen firmsize_u_year = .
	label var firmsize_u_year "Firm size (upper bracket) primary job 12 month recall"
*</_firmsize_u_year_>

}


*----------8.8: 12 month reference secondary job------------------------------*

{

*<_empstat_2_year_>
	gen byte empstat_2_year = .
	label var empstat_2_year "Employment status during past week secondary job 12 month recall"
	label values empstat_2_year lblempstat_year
*</_empstat_2_year_>


*<_ocusec_2_year_>
	gen byte ocusec_2_year = .
	label var ocusec_2_year "Sector of activity secondary job 12 month recall"
	la de lblocusec_2_year 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec_2_year lblocusec_2_year
*</_ocusec_2_year_>



*<_industry_orig_2_year_>
	gen industry_orig_2_year = .
	label var industry_orig_2_year "Original survey industry code, secondary job 12 month recall"
*</_industry_orig_2_year_>



*<_industrycat_isic_2_year_>
	gen industrycat_isic_2_year = .
	label var industrycat_isic_2_year "ISIC code of secondary job 12 month recall"
*</_industrycat_isic_2_year_>


*<_industrycat10_2_year_>
	gen byte industrycat10_2_year = .
	label var industrycat10_2_year "1 digit industry classification, secondary job 12 month recall"
	label values industrycat10_2_year lblindustrycat10_year
*</_industrycat10_2_year_>


*<_industrycat4_2_year_>
	gen byte industrycat4_2_year=industrycat10_2_year
	recode industrycat4_2_year (1=1)(2 3 4 5 =2)(6 7 8 9=3)(10=4)
	label var industrycat4_2_year "Broad Economic Activities classification, secondary job 12 month recall"
	label values industrycat4_2_year lblindustrycat4_year
*</_industrycat4_2_year_>


*<_occup_orig_2_year_>
	gen occup_orig_2_year = .
	label var occup_orig_2_year "Original occupation record secondary job 12 month recall"
*</_occup_orig_2_year_>


*<_occup_isco_2_year_>
	gen occup_isco_2_year = ""
	label var occup_isco_2_year "ISCO code of secondary job 12 month recall"
*</_occup_isco_2_year_>


*<_occup_2_year_>
	gen byte occup_2_year = .
	label var occup_2_year "1 digit occupational classification, secondary job 12 month recall"
	label values occup_2_year lbloccup_year
*</_occup_2_year_>


*<_occup_skill_2_year_>
	gen occup_skill_2_year = .
	replace occup_skill_2_year = 3 if inrange(occup_2_year, 1, 3)
	replace occup_skill_2_year = 2 if inrange(occup_2_year, 4, 8)
	replace occup_skill_2_year = 1 if occup_2_year == 9
	la de lblskilly2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2_year lblskilly2
	label var occup_skill_2_year "Skill based on ISCO standard secondary job 12 month recall"
*</_occup_skill_2_year_>


*<_wage_no_compen_2_year_>
	gen double wage_no_compen_2_year = .
	label var wage_no_compen_2_year "Last wage payment secondary job 12 month recall"
*</_wage_no_compen_2_year_>


*<_unitwage_2_year_>
	gen byte unitwage_2_year = .
	label var unitwage_2_year "Last wages' time unit secondary job 12 month recall"
	label values unitwage_2_year lblunitwage_year
*</_unitwage_2_year_>


*<_whours_2_year_>
	gen whours_2_year = .
	label var whours_2_year "Hours of work in last week secondary job 12 month recall"
*</_whours_2_year_>


*<_wmonths_2_year_>
	gen wmonths_2_year = .
	label var wmonths_2_year "Months of work in past 12 months secondary job 12 month recall"
*</_wmonths_2_year_>


*<_wage_total_2_year_>
	gen wage_total_2_year = .
	label var wage_total_2_year "Annualized total wage secondary job 12 month recall"
*</_wage_total_2_year_>

*<_firmsize_l_2_year_>
	gen firmsize_l_2_year = .
	label var firmsize_l_2_year "Firm size (lower bracket) secondary job 12 month recall"
*</_firmsize_l_2_year_>


*<_firmsize_u_2_year_>
	gen firmsize_u_2_year = .
	label var firmsize_u_2_year "Firm size (upper bracket) secondary job 12 month recall"
*</_firmsize_u_2_year_>

}


*----------8.9: 12 month reference additional jobs------------------------------*


*<_t_hours_others_year_>
	gen t_hours_others_year = .
	label var t_hours_others_year "Annualized hours worked in all but primary and secondary jobs 12 month recall"
*</_t_hours_others_year_>

*<_t_wage_nocompen_others_year_>
	gen t_wage_nocompen_others_year = .
	label var t_wage_nocompen_others_year "Annualized wage in all but 1st & 2nd jobs excl. bonuses, etc. 12 month recall"
*</_t_wage_nocompen_others_year_>

*<_t_wage_others_year_>
	gen t_wage_others_year = .
	label var t_wage_others_year "Annualized wage in all but primary and secondary jobs 12 month recall"
*</_t_wage_others_year_>


*----------8.10: 12 month total summary------------------------------*


*<_t_hours_total_year_>
	gen t_hours_total_year = .
	label var t_hours_total_year "Annualized hours worked in all jobs 12 month month recall"
*</_t_hours_total_year_>


*<_t_wage_nocompen_total_year_>
	gen t_wage_nocompen_total_year = .
	label var t_wage_nocompen_total_year "Annualized wage in all jobs excl. bonuses, etc. 12 month recall"
*</_t_wage_nocompen_total_year_>


*<_t_wage_total_year_>
	gen t_wage_total_year = .
	label var t_wage_total_year "Annualized total wage for all jobs 12 month recall"
*</_t_wage_total_year_>


*----------8.11: Overall across reference periods------------------------------*


*<_njobs_>
	gen njobs = .
	label var njobs "Total number of jobs"
*</_njobs_>


*<_t_hours_annual_>
	gen t_hours_annual = .
	label var t_hours_annual "Total hours worked in all jobs in the previous 12 months"
*</_t_hours_annual_>


*<_linc_nc_>
	gen linc_nc = .
	label var linc_nc "Total annual wage income in all jobs, excl. bonuses, etc."
*</_linc_nc_>


*<_laborincome_>
	gen laborincome = t_wage_total_year
	label var laborincome "Total annual individual labor income in all jobs, incl. bonuses, etc."
*</_laborincome_>


*----------8.13: Labour cleanup------------------------------*

{
*<_% Correction min age_>

** Drop info for cases under the age for which questions to be asked (do not need a variable for this)
	local lab_vars "minlaborage lstatus nlfreason unempldur_l unempldur_u empstat ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year unitwage_year whours_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome"

	foreach lab_var of local lab_vars {
		cap confirm numeric variable `lab_var'
		if _rc == 0 { // is indeed numeric
			replace `lab_var' = . if ( age < minlaborage & !missing(age) )
		}
		else { // is not
			replace `lab_var' = "" if ( age < minlaborage & !missing(age) )
		}

	}

*</_% Correction min age_>
}


/*%%=============================================================================================
	9: Final steps
==============================================================================================%%*/

quietly{

*<_% KEEP VARIABLES - ALL_>

	keep countrycode survname survey icls_v isced_version isco_version isic_version year vermast veralt harmonization int_year int_month hhid pid weight weight_m weight_q psu ssu strata wave panel visit_no urban subnatid1 subnatid2 subnatid3 subnatidsurvey subnatid1_prev subnatid2_prev subnatid3_prev gaul_adm1_code gaul_adm2_code gaul_adm3_code hsize age male relationharm relationcs marital eye_dsablty hear_dsablty walk_dsablty conc_dsord slfcre_dsablty comm_dsablty migrated_mod_age migrated_ref_time migrated_binary migrated_years migrated_from_urban migrated_from_cat migrated_from_code migrated_from_country migrated_reason ed_mod_age school literacy educy educat7 educat5 educat4 educat_orig educat_isced vocational vocational_type vocational_length_l vocational_length_u vocational_field_orig vocational_financed minlaborage lstatus potential_lf underemployment nlfreason unempldur_l unempldur_u empstat ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_year potential_lf_year underemployment_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year wage_no_compen_year unitwage_year whours_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome

*</_% KEEP VARIABLES - ALL_>

*<_% ORDER VARIABLES_>

	order countrycode survname survey icls_v isced_version isco_version isic_version year vermast veralt harmonization int_year int_month hhid pid weight weight_m weight_q psu ssu strata wave panel visit_no urban subnatid1 subnatid2 subnatid3 subnatidsurvey subnatid1_prev subnatid2_prev subnatid3_prev gaul_adm1_code gaul_adm2_code gaul_adm3_code hsize age male relationharm relationcs marital eye_dsablty hear_dsablty walk_dsablty conc_dsord slfcre_dsablty comm_dsablty migrated_mod_age migrated_ref_time migrated_binary migrated_years migrated_from_urban migrated_from_cat migrated_from_code migrated_from_country migrated_reason ed_mod_age school literacy educy educat7 educat5 educat4 educat_orig educat_isced vocational vocational_type vocational_length_l vocational_length_u vocational_field_orig vocational_financed minlaborage lstatus potential_lf underemployment nlfreason unempldur_l unempldur_u empstat ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_year potential_lf_year underemployment_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year wage_no_compen_year unitwage_year whours_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome

*</_% ORDER VARIABLES_>

*<_% DROP UNUSED LABELS_>

	* Store all labels in data
	label dir
	local all_lab `r(names)'

	* Store all variables with a label, extract value label names
	local used_lab = ""
	ds, has(vallabel)

	local labelled_vars `r(varlist)'

	foreach varName of local labelled_vars {
		local y : value label `varName'
		local used_lab `"`used_lab' `y'"'
	}

	* Compare lists, `notused' is list of labels in directory but not used in final variables
	local notused 		: list all_lab - used_lab 		// local `notused' defines value labs not in remaining vars
	local notused_len 	: list sizeof notused 			// store size of local

	* drop labels if the length of the notused vector is 1 or greater, otherwise nothing to drop
	if `notused_len' >= 1 {
		label drop `notused'
	}
	else {
		di "There are no unused labels to drop. No value labels dropped."
	}


*</_% DROP UNUSED LABELS_>

}


*<_% DELETE MISSING VARIABLES_>

quietly: describe, varlist
local kept_vars `r(varlist)'

foreach kept_var of local kept_vars {
	
	capture assert missing(`kept_var')
	if !_rc drop `kept_var'
   
}

*</_% DELETE MISSING VARIABLES_>


*<_% COMPRESS_>

compress

*</_% COMPRESS_>


*<_% SAVE_>

save "`path_output'/`out_file'", replace

*</_% SAVE_>

