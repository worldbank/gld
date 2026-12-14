
/*%%=============================================================================================
	0: GLD Harmonization Preamble
==============================================================================================%%*/

/* -----------------------------------------------------------------------

<_Program name_>				MUS_2021_CMPHS_V01_M_V01_A_GLD_ALL.do </_Program name_>
<_Application_>					Stata 19 <_Application_>
<_Author(s)_>					World Bank Jobs Group (gld@worldbank.org) </_Author(s)_>
<_Date created_>				2026-11-25 </_Date created_>

-------------------------------------------------------------------------

<_Country_>					MUS </_Country_>
<_Survey Title_>				CMPHS </_Survey Title_>
<_Survey Year_>					2021 </_Survey Year_>
<_Study ID_>					Not filled in </_Study ID_>
<_Data collection from_>			01/2021 </_Data collection from_>
<_Data collection to_>				12/2021 </_Data collection to_>
<_Source of dataset_> 				Statistics Mauritius </_Source of dataset_>
<_Sample size (HH)_> 				8443 </_Sample size (HH)_>
<_Sample size (IND)_> 				25,700 </_Sample size (IND)_>
<_Sampling method_> 				Two-stage sampling design </_Sampling method_>
<_Geographic coverage_> 			Not filled in </_Geographic coverage_>
<_Currency_> 					Mauritian rupees </_Currency_>

-----------------------------------------------------------------------

<_ICLS Version_>				ICLS-13 </_ICLS Version_>
<_ISCED Version_>				Not filled in </_ISCED Version_>
<_ISCO Version_>				ISCO-08 </_ISCO Version_>
<_OCCUP National_>				Not filled in </_OCCUP National_>
<_ISIC Version_>				ISIC Rev. 4 </_ISIC Version_>
<_INDUS National_>				Not filled in </_INDUS National_>

-----------------------------------------------------------------------
<_Version Control_>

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
local server  "C:/Users/wb510859/WBG/GLD - Current Contributors/510859_AS"
local country "MUS"
local year    "2021"
local survey  "CMPHS"
local vermast "V01"
local veralt  "V01"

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

* Load the master dataset, Year 2021_anon.dta.
use "`path_in_stata'/Year 2021_anon.dta", clear
* Rename the raw columns that have a GLD name
rename age __age_raw_0
rename empstat __empstat_raw_0
rename weight __weight_raw_0

/*%%=============================================================================================
	2: Survey & ID
==============================================================================================%%*/

{

*<_countrycode_>
	gen strL countrycode = "MUS"
	label var countrycode "Country code"
*</_countrycode_>


*<_survname_>
	gen strL survname = "CMPHS"
	label var survname "Survey acronym"
*</_survname_>


*<_survey_>
	gen strL survey = "Multi-Purpose Household Survey"
	label var survey "Survey type"
*</_survey_>


*<_icls_v_>
	gen strL icls_v = "ICLS-13"
	label var icls_v "ICLS version underlying questionnaire questions"
*</_icls_v_>


*<_isced_version_>
	gen strL isced_version = ""
	label var isced_version "Version of ISCED used for educat_isced"
*</_isced_version_>


*<_isco_version_>
	gen strL isco_version = "isco_2008"
	label var isco_version "Version of ISCO used"
*</_isco_version_>


*<_isic_version_>
	gen strL isic_version = "isic_4"
	label var isic_version "Version of ISIC used"
*</_isic_version_>


*<_year_>
	gen double year = 2021
	label var year "Year of survey"
*</_year_>


*<_vermast_>
	gen strL vermast = "V01"
	label var vermast "Version of master data"
*</_vermast_>


*<_veralt_>
	gen strL veralt = "`veralt'"
	label var veralt "Version of the alt/harmonized data"
*</_veralt_>


*<_harmonization_>
	gen strL harmonization = "GLD"
	label var harmonization "Type of harmonization"
*</_harmonization_>


*<_int_year_>
	* The file has no interview date; use the survey year.
	gen double int_year = 2021
	label var int_year "Year of the interview"
*</_int_year_>


*<_int_month_>
	* Use the survey reference month; the interview month is not recorded separately.
	gen double int_month = month if !missing(month)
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
	* Six questionnaire numbers identify 12 households in different districts
	* (24 records). Each questionnaire-district group has one reported head.
	* Append district only for those reused numbers; keep the original ID elsewhere.
	capture confirm string variable questno
	if _rc == 0 {
	    gen strL hhid = questno if !missing(questno)
	}
	else {
	    gen strL hhid = strtrim(strofreal(questno, "%24.17g")) if !missing(questno)
	    assert real(hhid) == questno if !missing(questno)
	}
	tempvar hh_order district_min district_max
	gen long `hh_order' = _n
	bysort questno: egen int `district_min' = min(district) if !missing(questno)
	by questno: egen int `district_max' = max(district) if !missing(questno)
	assert inrange(district, 11, 20) if `district_min' < `district_max'
	replace hhid = hhid + "-d" + string(district, "%02.0f") if `district_min' < `district_max'
	sort `hh_order'
	drop `hh_order' `district_min' `district_max'
	label var hhid "Household ID"
*</_hhid_>


*<_pid_>
	gen strL pid = idd if !missing(idd)
	label var pid "Individual ID"
*</_pid_>


*<_weight_>
	gen double weight = __weight_raw_0 if !missing(__weight_raw_0)
	replace weight = . if weight <= 0
	label var weight "Survey sampling weight"
*</_weight_>


*<_weight_m_>
	gen double weight_m = .
	label var weight_m "Survey sampling weight to obtain national estimates for each month"
*</_weight_m_>


*<_weight_q_>
	* Set to missing
	gen double weight_q = .
	label var weight_q "Survey sampling weight to obtain national estimates for each quarter"
*</_weight_q_>


*<_psu_>
	gen strL psu = ""
	label var psu "Primary sampling units"
*</_psu_>


*<_ssu_>
	gen strL ssu = ""
	label var ssu "Secondary sampling units"
*</_ssu_>


*<_strata_>
	gen strL strata = ""
	label var strata "Strata"
*</_strata_>


*<_wave_>
	capture confirm string variable interviewround
	if _rc == 0 {
	    gen strL wave = interviewround if !missing(interviewround)
	}
	else {
	    gen strL wave = strtrim(strofreal(interviewround, "%24.17g")) if ///
	        !missing(interviewround)
	    assert real(wave) == interviewround if !missing(interviewround)
	}
	label var wave "Survey wave"
*</_wave_>


*<_panel_>
	gen strL panel = ""
	label var panel "Panel individual belongs to"
*</_panel_>


*<_visit_no_>
	gen double visit_no = .
	label var visit_no "Visit number in panel"
*</_visit_no_>

}


/*%%=============================================================================================
	3: Geography
==============================================================================================%%*/

{

*<_urban_>
	* Set to missing
	gen double urban = .
	label var urban "Location is urban"
	la de lblurban 1 "Urban" 0 "Rural"
	label values urban lblurban
*</_urban_>


*<_subnatid1_>
/* <_subnatid1_note>

	The variable is string and country-specific categorical. Numeric entries are coded in string format using the following naming convention: "1 – Hatay". That is, the variable itself is to be string, not a labelled numeric vector. 
	
	Example of entries would be "1 - Alaska",  "2 - Arkansas", ...

</_subnatid1_note> */
	capture confirm string variable district
	if _rc == 0 {
	    gen strL subnatid1 = district if !missing(district)
	}
	else {
	    gen strL subnatid1 = strtrim(strofreal(district, "%24.17g")) if ///
	        !missing(district)
	    assert real(subnatid1) == district if !missing(district)
	}
	* Use the original 1999 district IDs so labels match across CMPHS rounds.
	replace subnatid1 = "1 - Port Louis" if district == 11
	replace subnatid1 = "2 - Pamplemousses" if district == 12
	replace subnatid1 = "3 - Riviere-du-Rempart" if district == 13
	replace subnatid1 = "4 - Flacq" if district == 14
	replace subnatid1 = "5 - Grand Port" if district == 15
	replace subnatid1 = "6 - Savanne" if district == 16
	replace subnatid1 = "7 - Plaine-Wilhems" if district == 17
	replace subnatid1 = "8 - Moka" if district == 18
	replace subnatid1 = "9 - Black River" if district == 19
	replace subnatid1 = "10 - Rodrigues" if district == 20
	label var subnatid1 "Subnational ID at First Administrative Level"
*</_subnatid1_>


*<_subnatid2_>
	gen strL subnatid2 = ""
	label var subnatid2 "Subnational ID at Second Administrative Level"
*</_subnatid2_>


*<_subnatid3_>
	gen strL subnatid3 = ""
	label var subnatid3 "Subnational ID at Third Administrative Level"
*</_subnatid3_>


*<_subnatidsurvey_>
	gen strL subnatidsurvey = ""
	label var subnatidsurvey "Administrative level at which survey is representative"
*</_subnatidsurvey_>


*<_subnatid1_prev_>
	gen strL subnatid1_prev = ""
	label var subnatid1_prev "Classification used for subnatid1 from previous survey"
*</_subnatid1_prev_>


*<_subnatid2_prev_>
	gen strL subnatid2_prev = ""
	label var subnatid2_prev "Classification used for subnatid2 from previous survey"
*</_subnatid2_prev_>


*<_subnatid3_prev_>
	gen strL subnatid3_prev = ""
	label var subnatid3_prev "Classification used for subnatid3 from previous survey"
*</_subnatid3_prev_>


*<_gaul_adm1_code_>
	gen double gaul_adm1_code = .
	label var gaul_adm1_code "Global Administrative Unit Layers (GAUL) Admin 1 code"
*</_gaul_adm1_code_>


*<_gaul_adm2_code_>
	gen double gaul_adm2_code = .
	label var gaul_adm2_code "Global Administrative Unit Layers (GAUL) Admin 2 code"
*</_gaul_adm2_code_>


*<_gaul_adm3_code_>
	gen double gaul_adm3_code = .
	label var gaul_adm3_code "Global Administrative Unit Layers (GAUL) Admin 3 code"
*</_gaul_adm3_code_>

}


/*%%=============================================================================================
	4: Demography
==============================================================================================%%*/

{

*<_hsize_>
	* Household size: people with the same hhid
	egen double hsize = count(1) if !missing(hhid), by(hhid)
	label var hsize "Household size"
*</_hsize_>


*<_age_>
	* Age is reported in completed years; months are unavailable for children under five.
	gen age = __age_raw_0
	replace age = . if missing(age)
	label var age "Individual age"
*</_age_>


*<_male_>
	gen double male = .
	replace male = 1 if sex == 1
	replace male = 0 if sex == 2
	label var male "Sex - Ind is male"
	la de lblmale 1 "Male" 0 "Female"
	label values male lblmale
*</_male_>


*<_relationharm_>
	gen double relationharm = .
	replace relationharm = 1 if reltohead == 1
	replace relationharm = 2 if reltohead == 2
	replace relationharm = 3 if reltohead == 3
	replace relationharm = 4 if reltohead == 6
	replace relationharm = 5 if reltohead == 4 | reltohead == 5 | reltohead == 7 ///
	    | reltohead == 8
	replace relationharm = 6 if reltohead == 9
	* One head per household
	* No head: the spouse becomes the head, else the first in the ranking
	* More than one head: the first in the ranking stays, the others get 5
	* Ranking: known sex and age first, then male, then older, then lowest pid
	gen long _hh_row = _n
	gen byte _member = !missing(hhid)
	bysort hhid: egen _known = total(_member & !missing(relationharm))
	by hhid: egen _heads = total(_member & relationharm == 1)
	by hhid: egen _spouses = total(_member & relationharm == 2)
	gen byte _candidate = _member & _known > 0 & _heads != 1
	replace _candidate = _candidate & relationharm == 1 if _heads > 1
	replace _candidate = _candidate & relationharm == 2 ///
	    if _heads == 0 & _spouses > 0
	gen byte _sex_rank = cond(male == 1, 0, cond(male == 0, 1, 2))
	gen double _minus_age = -age
	gen byte _incomplete = _sex_rank == 2 | missing(age)
	gen byte _no_pid = missing(pid)
	sort hhid _candidate _incomplete _sex_rank _minus_age _no_pid pid _hh_row
	by hhid _candidate: gen byte _first = _n == 1 & _candidate
	replace relationharm = 5 if _candidate & !_first & _heads > 1
	replace relationharm = 1 if _first
	sort _hh_row
	drop _hh_row _member _known _heads _spouses _candidate _sex_rank _minus_age ///
	    _incomplete _no_pid _first
	label var relationharm "Relationship to the head of household - Harmonized"
	la de lblrelationharm  1 "Head of household" 2 "Spouse" 3 "Children" 4 "Parents" 5 "Other relatives" 6 "Other and non-relatives"
	label values relationharm  lblrelationharm
*</_relationharm_>


*<_relationcs_>
	gen double relationcs = reltohead if !missing(reltohead) & reltohead != 0
	label var relationcs "Relationship to the head of household - Country original"
*</_relationcs_>


*<_marital_>
	* The survey records marriage and consensual union together.
	gen double marital = .
	replace marital = 1 if maritalstat == 1
	replace marital = 5 if maritalstat == 2
	replace marital = 4 if maritalstat == 3 | maritalstat == 4
	replace marital = 2 if maritalstat == 5
	label var marital "Marital status"
	la de lblmarital 1 "Married" 2 "Never Married" 3 "Living together" 4 "Divorced/Separated" 5 "Widowed"
	label values marital lblmarital
*</_marital_>


*<_eye_dsablty_>
	gen double eye_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all"
	label values eye_dsablty dsablty
	label var eye_dsablty "Disability related to eyesight"
*</_eye_dsablty_>


*<_hear_dsablty_>
	gen double hear_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values hear_dsablty dsablty
	label var hear_dsablty "Disability related to hearing"
*</_hear_dsablty_>


*<_walk_dsablty_>
	gen double walk_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values walk_dsablty dsablty
	label var walk_dsablty "Disability related to walking or climbing stairs"
*</_walk_dsablty_>


*<_conc_dsord_>
	gen double conc_dsord = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values conc_dsord dsablty
	label var conc_dsord "Disability related to concentration or remembering"
*</_conc_dsord_>


*<_slfcre_dsablty_>
	gen double slfcre_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values slfcre_dsablty dsablty
	label var slfcre_dsablty "Disability related to selfcare"
*</_slfcre_dsablty_>


*<_comm_dsablty_>
	gen double comm_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values comm_dsablty dsablty
	label var comm_dsablty "Disability related to communicating"
*</_comm_dsablty_>

}


/*%%=============================================================================================
	5: Migration
==============================================================================================%%*/


{

*<_migrated_mod_age_>
	gen double migrated_mod_age = .
	label var migrated_mod_age "Migration module application age"
*</_migrated_mod_age_>


*<_migrated_ref_time_>
	gen double migrated_ref_time = .
	label var migrated_ref_time "Reference time applied to migration questions (in years)"
*</_migrated_ref_time_>


*<_migrated_binary_>
	gen double migrated_binary = .
	label de lblmigrated_binary 0 "No" 1 "Yes"
	label values migrated_binary lblmigrated_binary
	label var migrated_binary "Individual has migrated"
*</_migrated_binary_>


*<_migrated_years_>
	gen double migrated_years = .
	label var migrated_years "Years since latest migration"
*</_migrated_years_>


*<_migrated_from_urban_>
	gen double migrated_from_urban = .
	label de lblmigrated_from_urban 0 "Rural" 1 "Urban"
	label values migrated_from_urban lblmigrated_from_urban
	label var migrated_from_urban "Migrated from area"
*</_migrated_from_urban_>


*<_migrated_from_cat_>
	gen double migrated_from_cat = .
	label de lblmigrated_from_cat 1 "From same admin3 area" 2 "From same admin2 area" 3 "From same admin1 area" 4 "From other admin1 area" 5 "From other country" 6 "Within country, admin unknown" 7 "Wholly unknown"
	label values migrated_from_cat lblmigrated_from_cat
	label var migrated_from_cat "Category of migration area"
*</_migrated_from_cat_>


*<_migrated_from_code_>
	gen strL migrated_from_code = ""
	label var migrated_from_code "Code of migration area as subnatid level of migrated_from_cat"
*</_migrated_from_code_>


*<_migrated_from_country_>
	gen strL migrated_from_country = ""
	label var migrated_from_country "Code of migration country (ISO 3 Letter Code)"
*</_migrated_from_country_>


*<_migrated_reason_>
	gen double migrated_reason = .
	label de lblmigrated_reason 1 "Family reasons" 2 "Educational reasons" 3 "Employment" 4 "Forced (political reasons, natural disaster, …)" 5 "Other reasons"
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

	gen double ed_mod_age = 0
	label var ed_mod_age "Education module application age"

*</_ed_mod_age_>

*<_school_>
	gen byte school = .
	* Route 1: Current other study
	replace school = 1 if school == . & inlist(schatt, 1, 2, 3) ///
	    & inlist(whenstudied, 1, 2, 3)
	* Route 2: Current school
	replace school = 1 if school == . & schatt == 1
	* Route 3: Past or never study
	replace school = 0 if school == . & inlist(schatt, 2, 3) ///
	    & inlist(whenstudied, 4, 5)
	* Route 4: Never or not yet school
	replace school = 0 if school == . & inlist(schatt, 4, 5, 6)
	label var school "Attending school"
	la de lblschool 0 "No" 1 "Yes"
	label values school  lblschool
*</_school_>


*<_literacy_>
	gen double literacy = .
	replace literacy = 1 if schatt == 2 | schatt == 4
	replace literacy = 0 if schatt == 3 | schatt == 5
	label var literacy "Individual can read & write"
	la de lblliteracy 0 "No" 1 "Yes"
	label values literacy lblliteracy
*</_literacy_>


*<_educy_>
	gen double educy = .
	label var educy "Years of education"
*</_educy_>


*<_educat7_>
	* Q1.12b does not label every course code. Use the qualification-level prefixes applied in 2019.
	gen byte educat7 = .
	* Route 1: post-secondary non-university
	replace educat7 = 6 if educat7 == . & !missing(qualific) & qualific != 0 ///
	    & qualific >= 4000 & qualific < 6000
	* Route 2: University
	replace educat7 = 7 if educat7 == . & !missing(qualific) & qualific != 0 ///
	    & qualific >= 6000 & qualific < 9000
	* Route 3: No education
	replace educat7 = 1 if educat7 == . ///
	    & (educlevel == 1 ///
	    | ((missing(educlevel) | inlist(educlevel, 0, 99)) ///
	    & inlist(schatt, 4, 5, 6)))
	* Routes 4-5: As in 1999-2003, former Grade 6 pupils count as primary complete even without an exam pass.
	replace educat7 = 3 if missing(educat7) & ///
	    ((educlevel == 16 & inlist(schatt, 2, 3)) | ///
	     (educlevel == 17 & schatt != 1))
	replace educat7 = 2 if missing(educat7) & inrange(educlevel, 11, 17)
	* Routes 6-7: As in 1999-2003, former pupils who completed Form V need not have passed the exam.
	replace educat7 = 5 if missing(educat7) & ///
	    (inrange(educlevel, 29, 31) | (educlevel == 28 & inlist(schatt, 2, 3)))
	replace educat7 = 4 if missing(educat7) & (inrange(educlevel, 21, 28) | educlevel == 32)
	* Never taking an additional course does not establish that someone never attended school.
	label var educat7 "Level of education 1"
	la de lbleducat7 1 "No education" 2 "Primary incomplete" 3 "Primary complete" 4 "Secondary incomplete" 5 "Secondary complete" 6 "Higher than secondary but not university" 7 "University incomplete or complete"
	label values educat7 lbleducat7
*</_educat7_>


*<_educat5_>
	gen byte educat5 = educat7
	recode educat5 (4 = 3) (5 = 4) (6 7 = 5)
	label var educat5 "Level of education 2"
	la de lbleducat5 1 "No education" 2 "Primary incomplete"  3 "Primary complete but secondary incomplete" 4 "Secondary complete" 5 "Some tertiary/post-secondary"
	label values educat5 lbleducat5
*</_educat5_>


*<_educat4_>
	gen byte educat4 = educat7
	recode educat4 (2 3 4 = 2) (5 = 3) (6 7 = 4)
	label var educat4 "Level of education 3"
	la de lbleducat4 1 "No education" 2 "Primary" 3 "Secondary" 4 "Post-secondary"
	label values educat4 lbleducat4
*</_educat4_>


*<_educat_orig_>
	capture confirm string variable educlevel
	if _rc == 0 {
	    gen strL educat_orig = educlevel if !missing(educlevel) & educlevel != 0 ///
	        & educlevel != 99
	}
	else {
	    gen strL educat_orig = strtrim(strofreal(educlevel, "%24.17g")) if ///
	        !missing(educlevel) & educlevel != 0 & educlevel != 99
	    assert real(educat_orig) == educlevel if !missing(educlevel) ///
	        & educlevel != 0 & educlevel != 99
	}
	label var educat_orig "Original survey education code"
*</_educat_orig_>


*<_educat_isced_>
	gen double educat_isced = .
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
	gen double vocational = .
	label de lblvocational 0 "No" 1 "Yes"
	label var vocational "Ever received vocational training"
	label values vocational lblvocational
*</_vocational_>


*<_vocational_type_>
	gen double vocational_type = .
	label de lblvocational_type 1 "Inside Enterprise" 2 "External"
	label values vocational_type lblvocational_type
	label var vocational_type "Type of vocational training"
*</_vocational_type_>


*<_vocational_length_l_>
	gen double vocational_length_l = .
	label var vocational_length_l "Length of training in months, lower limit"
*</_vocational_length_l_>


*<_vocational_length_u_>
	gen double vocational_length_u = .
	label var vocational_length_u "Length of training in months, upper limit"
*</_vocational_length_u_>


*<_vocational_field_orig_>
	gen strL vocational_field_orig = ""
	label var vocational_field_orig "Original field of training information"
*</_vocational_field_orig_>


*<_vocational_financed_>
	gen double vocational_financed = .
	label de lblvocational_financed 1 "Employer" 2 "Government" 3 "Mixed Employer/Government" 4 "Own funds" 5 "Other"
	label var vocational_financed "How training was financed"
	label values vocational_financed lblvocational_financed
*</_vocational_financed_>

}


/*%%=============================================================================================
	8: Labour
==============================================================================================%%*/


*<_minlaborage_>
	gen double minlaborage = 12
	label var minlaborage "Labor module application age"
*</_minlaborage_>


*----------8.1: 7 day reference overall------------------------------*

{
*<_lstatus_>
	* Reported temporary absence counts as employment; the reason is not an additional condition.
	* Note: Stored code 0 has no value label; its age and skip pattern show it
	*   functioning as an out-of-universe placeholder, so it is declared missing
	*   rather than assigned a status.
	gen byte lstatus = .
	* Employed, direct work
	replace lstatus = 1 if q21workforpay == 1
	* Employed, sale or pay
	replace lstatus = 1 if missing(lstatus) & q21workforpay == 2 ///
	    & (q22activ_vegetable == 1 | q22activ_animal == 1 ///
	    | q22activ_fishing == 1 | q22activ_preparefood == 1 ///
	    | q22activ_tailoring == 1 | q22activ_basket == 1 ///
	    | q22activ_familyshop == 1 | q22activ_repairwork == 1 ///
	    | q22activ_hawker == 1 | q22activ_transport == 1 ///
	    | q22activ_domesticserv == 1 | q22activ_eldercare == 1 ///
	    | q22activ_otherjob == 1)
	* Employed, temporarily absent
	replace lstatus = 1 if missing(lstatus) & q21workforpay == 2 ///
	    & q22activ_vegetable == 2 & q22activ_animal == 2 & q22activ_fishing == 2 ///
	    & q22activ_preparefood == 2 & q22activ_tailoring == 2 ///
	    & q22activ_basket == 2 & q22activ_familyshop == 2 ///
	    & q22activ_repairwork == 2 & q22activ_hawker == 2 ///
	    & q22activ_transport == 2 & q22activ_domesticserv == 2 ///
	    & q22activ_eldercare == 2 & q22activ_otherjob == 2 & q23_tempaway == 1
	* Employment Service registration is a search action in the past-four-weeks question.
	* The skip pattern routes registered non-searchers to availability like other jobseekers.
	* Available respondents with a job or business to start soon also qualify.
	replace lstatus = 2 if missing(lstatus) & q21workforpay == 2 ///
	    & q22activ_vegetable == 2 & q22activ_animal == 2 & q22activ_fishing == 2 ///
	    & q22activ_preparefood == 2 & q22activ_tailoring == 2 ///
	    & q22activ_basket == 2 & q22activ_familyshop == 2 ///
	    & q22activ_repairwork == 2 & q22activ_hawker == 2 ///
	    & q22activ_transport == 2 & q22activ_domesticserv == 2 ///
	    & q22activ_eldercare == 2 & q22activ_otherjob == 2 & q23_tempaway == 2 ///
	    & (lookwk == 1 | (lookwk == 2 & (registered == 1 | whynotlookwk == 10))) & availwk == 1
	replace lstatus = . if missing(age) | age < 12
	replace lstatus = 3 if missing(lstatus) & age >= minlaborage & !missing(age)
	replace lstatus = . if missing(age)
	replace lstatus = . if age < minlaborage
	label var lstatus "Labor status"
	la de lbllstatus 1 "Employed" 2 "Unemployed" 3 "Non-LF"
	label values lstatus lbllstatus
*</_lstatus_>


*<_potential_lf_>
	gen byte potential_lf = .
	* Outside the labour force: split unavailable searchers and available non-searchers.
	replace potential_lf = 1 if lstatus == 3 & availwk == 2 ///
	    & (lookwk == 1 | (lookwk == 2 & registered == 1))
	replace potential_lf = 1 if lstatus == 3 & lookwk == 2 & registered == 2 ///
	    & q228liketowork == 1 & availwk == 1
	* Do not treat a skipped or unknown answer as No.
	replace potential_lf = 0 if lstatus == 3 & lookwk == 2 & registered == 2 ///
	    & (q228liketowork == 2 | (q228liketowork == 1 & availwk == 2))
	label var potential_lf "Potential labour force status"
	la de lblpotential_lf 0 "No" 1 "Yes"
	label values potential_lf lblpotential_lf
*</_potential_lf_>


*<_underemployment_>
	* Q2.19-Q2.20: search for work with more hours is a proxy for wanting more hours.
	* Only those available for extra work were asked. A skipped search answer is unknown.
	gen byte underemployment = .
	replace underemployment = (q220lookaddwk == 1) if lstatus == 1 ///
	    & !missing(age, minlaborage) & age >= minlaborage ///
	    & q219extrahrsavail == 1 & inlist(q220lookaddwk, 1, 2)
	label var underemployment "Underemployment status"
	la de lblunderemployment 0 "No" 1 "Yes"
	label values underemployment lblunderemployment
*</_underemployment_>


*<_nlfreason_>
	* Use the recorded reason for nonavailability where available, otherwise non-search.
	gen byte nlfreason = whynotavail if lstatus == 3 & availwk != 1 ///
	    & inrange(whynotavail, 1, 14)
	replace nlfreason = whynotlookwk if lstatus == 3 & missing(nlfreason) ///
	    & lookwk == 2 & registered == 2 & inrange(whynotlookwk, 1, 14)
	* Temporary illness is distinct from the permanent-disability response.
	recode nlfreason (1 2 = 1) (3 = 3) (4 = 4) (8 = 2) (5/7 9/14 = 5) (else = .)
	label var nlfreason "Reason not in the labor force"
	la de lblnlfreason 1 "Student" 2 "Housekeeper" 3 "Retired" 4 "Disabled" 5 "Other"
	label values nlfreason lblnlfreason
*</_nlfreason_>


*<_unempldur_l_>
	gen double unempldur_l = timelookwk if !missing(timelookwk)
	replace unempldur_l = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | lstatus != 2
	replace unempldur_l = . if lstatus != 2
	label var unempldur_l "Unemployment duration (months) lower bracket"
*</_unempldur_l_>


*<_unempldur_u_>
	gen double unempldur_u = timelookwk if !missing(timelookwk)
	replace unempldur_u = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | lstatus != 2
	replace unempldur_u = . if lstatus != 2
	label var unempldur_u "Unemployment duration (months) upper bracket"
*</_unempldur_u_>
}


*----------8.2: 7 day reference main job------------------------------*


{
*<_empstat_>
	gen double empstat = .
	replace empstat = 3 if __empstat_raw_0 == 1
	replace empstat = 4 if __empstat_raw_0 == 2
	replace empstat = 1 if __empstat_raw_0 == 3
	replace empstat = 1 if __empstat_raw_0 == 4
	replace empstat = 2 if __empstat_raw_0 == 5
	replace empstat = . if missing(__age_raw_0) | __age_raw_0 < 12 | lstatus != 1
	replace empstat = . if lstatus != 1
	label var empstat "Employment status during past week primary job 7 day recall"
	la de lblempstat 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat lblempstat
*</_empstat_>


*<_ocusec_>
	* Note: Code 8 is labelled only EBU, so its ownership and control cannot be
	*   matched to a GLD sector code.
	gen double ocusec = .
	replace ocusec = 1 if estnamecode == 1 | estnamecode == 2 | estnamecode == 3
	replace ocusec = 3 if estnamecode == 4
	replace ocusec = 2 if estnamecode == 5 | estnamecode == 6
	replace ocusec = 2 if estnamecode == 7
	replace ocusec = . if lstatus != 1 | missing(age) | missing(minlaborage) ///
	    | !(age >= minlaborage)
	replace ocusec = . if lstatus != 1
	label var ocusec "Sector of activity primary job 7 day recall"
	la de lblocusec 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec lblocusec
*</_ocusec_>


*<_industry_orig_>
	* Note: Stored code 0 appears in the employment-route fields but has no
	*   documented response label; it is treated as source missing rather than as a
	*   questionnaire answer.
	capture confirm string variable activity
	if _rc == 0 {
	    gen strL industry_orig = activity if !missing(activity)
	}
	else {
	    gen strL industry_orig = strtrim(strofreal(activity, "%24.17g")) if ///
	        !missing(activity)
	    assert real(industry_orig) == activity if !missing(activity) ///
	        & !missing(__age_raw_0) & __age_raw_0 >= 12 ///
	        & (q21workforpay == 1 | q22activ_vegetable == 1 ///
	        | q22activ_animal == 1 | q22activ_fishing == 1 ///
	        | q22activ_preparefood == 1 | q22activ_tailoring == 1 ///
	        | q22activ_basket == 1 | q22activ_familyshop == 1 ///
	        | q22activ_repairwork == 1 | q22activ_hawker == 1 ///
	        | q22activ_transport == 1 | q22activ_domesticserv == 1 ///
	        | q22activ_eldercare == 1 | q22activ_otherjob == 1 | q23_tempaway == 1)
	}
	replace industry_orig = "" if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | (q21workforpay != 1 & q22activ_vegetable != 1 & q22activ_animal != 1 ///
	    & q22activ_fishing != 1 & q22activ_preparefood != 1 ///
	    & q22activ_tailoring != 1 & q22activ_basket != 1 ///
	    & q22activ_familyshop != 1 & q22activ_repairwork != 1 ///
	    & q22activ_hawker != 1 & q22activ_transport != 1 ///
	    & q22activ_domesticserv != 1 & q22activ_eldercare != 1 ///
	    & q22activ_otherjob != 1 & q23_tempaway != 1)
	replace industry_orig = "" if lstatus != 1
	label var industry_orig "Original survey industry code, main job 7 day recall"
*</_industry_orig_>


*<_industrycat_isic_>
	* The glossary does not name the industry revision. GLD uses ISIC Rev. 4 at the division level.
	* First two digits of the ISIC code
	capture confirm string variable activity
	if _rc == 0 {
	    gen strL _code = strtrim(activity) if !missing(activity)
	}
	else {
	    gen strL _code = strtrim(strofreal(activity, "%24.17g")) ///
	        if !missing(activity)
	}
	replace _code = "" if !regexm(_code, "^[0-9]+$") | strlen(_code) > 2
	replace _code = substr("00", 1, 2 - strlen(_code)) + _code if _code != ""
	gen strL industrycat_isic = substr(_code, 1, 2) + "00" if _code != ""
	replace industrycat_isic = "" if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | (q21workforpay != 1 & q22activ_vegetable != 1 & q22activ_animal != 1 ///
	    & q22activ_fishing != 1 & q22activ_preparefood != 1 ///
	    & q22activ_tailoring != 1 & q22activ_basket != 1 ///
	    & q22activ_familyshop != 1 & q22activ_repairwork != 1 ///
	    & q22activ_hawker != 1 & q22activ_transport != 1 ///
	    & q22activ_domesticserv != 1 & q22activ_eldercare != 1 ///
	    & q22activ_otherjob != 1 & q23_tempaway != 1)
	drop _code
	replace industrycat_isic = "" if lstatus != 1
	* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	preserve 
	*drop if missing(industrycat_isic)
	*int_classif_universe, var(industrycat_isic) universe(ISIC)
	count
	*list
	*assert `r(N)' == 0
	restore 

	label var industrycat_isic "ISIC code of primary job 7 day recall"
*</_industrycat_isic_>


*<_industrycat10_>
	* Industry group from the ISIC Rev. 4 code
	confirm string variable industrycat_isic
	gen double industrycat10 = real(substr(industrycat_isic, 1, 2)) ///
	    if regexm(industrycat_isic, "^[0-9][0-9][0-9][0-9]$")
	recode industrycat10 (1/3 = 1) (5/9 = 2) (10/33 = 3) (35/39 = 4) (41/43 = 5) ///
	    (45/47 55 56 = 6) (49/53 58/63 = 7) (64/66 68/75 77/82 = 8) (84 = 9) ///
	    (85/88 90/99 = 10) (else = .)
	replace industrycat10 = 1 if industrycat_isic == "A"
	replace industrycat10 = 2 if industrycat_isic == "B"
	replace industrycat10 = 3 if industrycat_isic == "C"
	replace industrycat10 = 4 if inlist(industrycat_isic, "D", "E")
	replace industrycat10 = 5 if industrycat_isic == "F"
	replace industrycat10 = 6 if inlist(industrycat_isic, "G", "I")
	replace industrycat10 = 7 if inlist(industrycat_isic, "H", "J")
	replace industrycat10 = 8 if inlist(industrycat_isic, "K", "L", "M", "N")
	replace industrycat10 = 9 if industrycat_isic == "O"
	replace industrycat10 = 10 ///
	    if inlist(industrycat_isic, "P", "Q", "R", "S", "T", "U")
	replace industrycat10 = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | (q21workforpay != 1 & q22activ_vegetable != 1 & q22activ_animal != 1 ///
	    & q22activ_fishing != 1 & q22activ_preparefood != 1 ///
	    & q22activ_tailoring != 1 & q22activ_basket != 1 ///
	    & q22activ_familyshop != 1 & q22activ_repairwork != 1 ///
	    & q22activ_hawker != 1 & q22activ_transport != 1 ///
	    & q22activ_domesticserv != 1 & q22activ_eldercare != 1 ///
	    & q22activ_otherjob != 1 & q23_tempaway != 1)
	replace industrycat10 = . if lstatus != 1
	label var industrycat10 "1 digit industry classification, primary job 7 day recall"
	la de lblindustrycat10 1 "Agriculture" 2 "Mining" 3 "Manufacturing" 4 "Public utilities" 5 "Construction"  6 "Commerce" 7 "Transport and Communications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10 lblindustrycat10
*</_industrycat10_>


*<_industrycat4_>
	gen byte industrycat4 = industrycat10
	recode industrycat4 (1 = 1) (2 3 4 5 = 2) (6 7 8 9 = 3) (10 = 4)
	label var industrycat4 "Broad Economic Activities classification, primary job 7 day recall"
	la de lblindustrycat4 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4 lblindustrycat4
*</_industrycat4_>


*<_occup_orig_>
	* The source records occupation codes, not job titles.
	capture confirm string variable occupation
	if _rc == 0 {
	    gen strL occup_orig = occupation if !missing(occupation)
	}
	else {
	    gen strL occup_orig = strtrim(strofreal(occupation, "%24.17g")) if ///
	        !missing(occupation)
	    assert real(occup_orig) == occupation if !missing(occupation) ///
	        & !missing(__age_raw_0) & __age_raw_0 >= 12 ///
	        & (q21workforpay == 1 | q22activ_vegetable == 1 ///
	        | q22activ_animal == 1 | q22activ_fishing == 1 ///
	        | q22activ_preparefood == 1 | q22activ_tailoring == 1 ///
	        | q22activ_basket == 1 | q22activ_familyshop == 1 ///
	        | q22activ_repairwork == 1 | q22activ_hawker == 1 ///
	        | q22activ_transport == 1 | q22activ_domesticserv == 1 ///
	        | q22activ_eldercare == 1 | q22activ_otherjob == 1 | q23_tempaway == 1)
	}
	replace occup_orig = "" if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | (q21workforpay != 1 & q22activ_vegetable != 1 & q22activ_animal != 1 ///
	    & q22activ_fishing != 1 & q22activ_preparefood != 1 ///
	    & q22activ_tailoring != 1 & q22activ_basket != 1 ///
	    & q22activ_familyshop != 1 & q22activ_repairwork != 1 ///
	    & q22activ_hawker != 1 & q22activ_transport != 1 ///
	    & q22activ_domesticserv != 1 & q22activ_eldercare != 1 ///
	    & q22activ_otherjob != 1 & q23_tempaway != 1)
	replace occup_orig = "" if lstatus != 1
	label var occup_orig "Original occupation record primary job 7 day recall"
*</_occup_orig_>


*<_occup_isco_>
	gen str4 occup_isco = ""
	replace occup_isco = string(occupation, "%02.0f") + "00" ///
	    if !missing(occupation) & lstatus == 1
	label var occup_isco "ISCO code of primary job 7 day recall"
*</_occup_isco_>


*<_occup_>
	gen double occup = real(substr(occup_isco, 1, 1)) if !missing(occup_isco) & lstatus == 1
	replace occup = 10 if occup == 0
	label var occup "1 digit occupational classification, primary job 7 day recall"
	la de lbloccup 1 "Managers" 2 "Professionals" 3 "Technicians" 4 "Clerks" 5 "Service and market sales workers" 6 "Skilled agricultural" 7 "Craft workers" 8 "Machine operators" 9 "Elementary occupations" 10 "Armed forces"  99 "Others"
	label values occup lbloccup
*</_occup_>


*<_occup_skill_>
	gen double occup_skill = .
	replace occup_skill = 3 if inrange(occup, 1, 3)
	replace occup_skill = 2 if inrange(occup, 4, 8)
	replace occup_skill = 1 if occup == 9
	la de lblskill 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill lblskill
	label var occup_skill "Skill based on ISCO standard primary job 7 day recall"
*</_occup_skill_>


*<_wage_no_compen_>
	* For the self-employed, the income question does not specify whether operating costs were deducted.
	* The income amount refers to the previous month.
	gen double wage_no_compen = .
	* Route 1: Unpaid family worker
	replace wage_no_compen = 0 if wage_no_compen == . & lstatus == 1 ///
	    & __empstat_raw_0 == 5
	* Route 2: Employer or own-account income
	replace wage_no_compen = q212agrossincome if wage_no_compen == . ///
	    & lstatus == 1 & inlist(__empstat_raw_0, 1, 2) ///
	    & !missing(q212agrossincome) & q212agrossincome != 99
	* Route 3: Paid basic salary
	replace wage_no_compen = q212bbasicincome if wage_no_compen == . ///
	    & !(lstatus == 1 & inlist(__empstat_raw_0, 1, 2) ///
	    & !missing(q212agrossincome) & q212agrossincome != 99) & lstatus == 1 ///
	    & inlist(__empstat_raw_0, 3, 4) & !missing(q212bbasicincome) ///
	    & q212bbasicincome != 99
	replace wage_no_compen = . if ///
	    !(!missing(__age_raw_0) & __age_raw_0 >= 12 ///
	    & (q21workforpay == 1 | q22activ_vegetable == 1 | q22activ_animal == 1 ///
	    | q22activ_fishing == 1 | q22activ_preparefood == 1 ///
	    | q22activ_tailoring == 1 | q22activ_basket == 1 ///
	    | q22activ_familyshop == 1 | q22activ_repairwork == 1 ///
	    | q22activ_hawker == 1 | q22activ_transport == 1 ///
	    | q22activ_domesticserv == 1 | q22activ_eldercare == 1 ///
	    | q22activ_otherjob == 1 | q23_tempaway == 1))
	replace wage_no_compen = . if lstatus != 1
	label var wage_no_compen "Last wage payment primary job 7 day recall"
*</_wage_no_compen_>


*<_unitwage_>

/* <_unitwage_note>
	Unitwage refers to the unit used to record wage_no_compen, *not* the unit of
	general wage payment. For example, PHL LFS asks about wage periodicity, then
	asks for basic daily pay. The value of that pay would be wage_no_compen,
	while unitwage is code 1 ("Daily") for all, regardless of the periodicity.
</_unitwage_note> */

	* The income amount refers to the previous month.
	gen double unitwage = 5
	replace unitwage = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | (q21workforpay != 1 & q22activ_vegetable != 1 & q22activ_animal != 1 ///
	    & q22activ_fishing != 1 & q22activ_preparefood != 1 ///
	    & q22activ_tailoring != 1 & q22activ_basket != 1 ///
	    & q22activ_familyshop != 1 & q22activ_repairwork != 1 ///
	    & q22activ_hawker != 1 & q22activ_transport != 1 ///
	    & q22activ_domesticserv != 1 & q22activ_eldercare != 1 ///
	    & q22activ_otherjob != 1 & q23_tempaway != 1)
	replace unitwage = . if lstatus != 1
	replace unitwage = . if mi(wage_no_compen)
	label var unitwage "Last wages' time unit primary job 7 day recall"
	la de lblunitwage 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Bimonthly"  5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
	label values unitwage lblunitwage
*</_unitwage_>


*<_whours_>
	gen double whours = hrsmainjob if !missing(hrsmainjob)
	replace whours = . if missing(__age_raw_0) | __age_raw_0 < 12 | lstatus != 1
	replace whours = . if lstatus != 1
	label var whours "Hours of work in last week primary job 7 day recall"
*</_whours_>


*<_wmonths_>
	gen double wmonths = .
	label var wmonths "Months of work in past 12 months primary job 7 day recall"
*</_wmonths_>


*<_wage_total_>
	gen double wage_total = .
	label var wage_total "Annualized total wage primary job 7 day recall"
*</_wage_total_>


*<_contract_>
	* Set to missing
	gen double contract = .
	label var contract "Employment has contract primary job 7 day recall"
	la de lblcontract 0 "Without contract" 1 "With contract"
	label values contract lblcontract
*</_contract_>


*<_healthins_>
	gen double healthins = .
	label var healthins "Employment has health insurance primary job 7 day recall"
	la de lblhealthins 0 "Without health insurance" 1 "With health insurance"
	label values healthins lblhealthins
*</_healthins_>


*<_socialsec_>
	gen double socialsec = .
	label var socialsec "Employment has social security insurance primary job 7 day recall"
	la de lblsocialsec 1 "With social security" 0 "Without social security"
	label values socialsec lblsocialsec
*</_socialsec_>


*<_union_>
	gen double union = .
	label var union "Union membership at primary job 7 day recall"
	la de lblunion 0 "Not union member" 1 "Union member"
	label values union lblunion
*</_union_>


*<_firmsize_l_>
	gen double firmsize_l = .
	replace firmsize_l = 1 if q27noofpers == 1
	replace firmsize_l = 5 if q27noofpers == 2
	replace firmsize_l = 10 if q27noofpers == 3
	replace firmsize_l = . if missing(__age_raw_0) | __age_raw_0 < 12 | lstatus != 1
	replace firmsize_l = . if lstatus != 1
	label var firmsize_l "Firm size (lower bracket) primary job 7 day recall"
*</_firmsize_l_>


*<_firmsize_u_>
	* The largest firm-size group has no upper limit.
	gen double firmsize_u = .
	replace firmsize_u = 4 if q27noofpers == 1
	replace firmsize_u = 9 if q27noofpers == 2
	replace firmsize_u = . if missing(__age_raw_0) | __age_raw_0 < 12 | lstatus != 1
	replace firmsize_u = . if lstatus != 1
	label var firmsize_u "Firm size (upper bracket) primary job 7 day recall"
*</_firmsize_u_>

}


*----------8.3: 7 day reference secondary job------------------------------*
* Since labels are the same as main job, values are labelled using main job labels


{
*<_empstat_2_>
	* Set to missing
	gen double empstat_2 = .
	label var empstat_2 "Employment status during past week secondary job 7 day recall"
	label values empstat_2 lblempstat
*</_empstat_2_>


*<_ocusec_2_>
	* Set to missing
	gen double ocusec_2 = .
	label var ocusec_2 "Sector of activity secondary job 7 day recall"
	label values ocusec_2 lblocusec
*</_ocusec_2_>


*<_industry_orig_2_>
	* Note: The glossary does not print classification labels or revision for the
	*   coded Q2.14 source; industry_orig_2 preserves the codes without assigning
	*   additional meaning.
	capture confirm string variable q214secactivitycode
	if _rc == 0 {
	    gen strL industry_orig_2 = q214secactivitycode if ///
	        !missing(q214secactivitycode)
	}
	else {
	    gen strL industry_orig_2 = ///
	        strtrim(strofreal(q214secactivitycode, "%24.17g")) if ///
	        !missing(q214secactivitycode)
	    assert real(industry_orig_2) == q214secactivitycode if ///
	        !missing(q214secactivitycode) & !missing(__age_raw_0) ///
	        & __age_raw_0 >= 12 & q213otherjob == 1 & lstatus == 1
	}
	replace industry_orig_2 = "" if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | q213otherjob != 1 | lstatus != 1
	replace industry_orig_2 = "" if lstatus != 1
	label var industry_orig_2 "Original survey industry code, secondary job 7 day recall"
*</_industry_orig_2_>


*<_industrycat_isic_2_>
	* The glossary does not name the industry revision. GLD uses ISIC Rev. 4 at the division level.
	* First two digits of the ISIC code
	capture confirm string variable q214secactivitycode
	if _rc == 0 {
	    gen strL _code = strtrim(q214secactivitycode) ///
	        if !missing(q214secactivitycode)
	}
	else {
	    gen strL _code = strtrim(strofreal(q214secactivitycode, "%24.17g")) ///
	        if !missing(q214secactivitycode)
	}
	replace _code = "" if !regexm(_code, "^[0-9]+$") | strlen(_code) > 2
	replace _code = substr("00", 1, 2 - strlen(_code)) + _code if _code != ""
	gen strL industrycat_isic_2 = substr(_code, 1, 2) + "00" if _code != ""
	replace industrycat_isic_2 = "" if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | q213otherjob != 1 | lstatus != 1
	drop _code
	replace industrycat_isic_2 = "" if lstatus != 1
	label var industrycat_isic_2 "ISIC code of secondary job 7 day recall"
*</_industrycat_isic_2_>


*<_industrycat10_2_>
	* Industry group from the ISIC Rev. 4 code
	confirm string variable industrycat_isic_2
	gen double industrycat10_2 = real(substr(industrycat_isic_2, 1, 2)) ///
	    if regexm(industrycat_isic_2, "^[0-9][0-9][0-9][0-9]$")
	recode industrycat10_2 (1/3 = 1) (5/9 = 2) (10/33 = 3) (35/39 = 4) ///
	    (41/43 = 5) (45/47 55 56 = 6) (49/53 58/63 = 7) (64/66 68/75 77/82 = 8) ///
	    (84 = 9) (85/88 90/99 = 10) (else = .)
	replace industrycat10_2 = 1 if industrycat_isic_2 == "A"
	replace industrycat10_2 = 2 if industrycat_isic_2 == "B"
	replace industrycat10_2 = 3 if industrycat_isic_2 == "C"
	replace industrycat10_2 = 4 if inlist(industrycat_isic_2, "D", "E")
	replace industrycat10_2 = 5 if industrycat_isic_2 == "F"
	replace industrycat10_2 = 6 if inlist(industrycat_isic_2, "G", "I")
	replace industrycat10_2 = 7 if inlist(industrycat_isic_2, "H", "J")
	replace industrycat10_2 = 8 if inlist(industrycat_isic_2, "K", "L", "M", "N")
	replace industrycat10_2 = 9 if industrycat_isic_2 == "O"
	replace industrycat10_2 = 10 ///
	    if inlist(industrycat_isic_2, "P", "Q", "R", "S", "T", "U")
	replace industrycat10_2 = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | q213otherjob != 1 | lstatus != 1
	replace industrycat10_2 = . if lstatus != 1
	label var industrycat10_2 "1 digit industry classification, secondary job 7 day recall"
	label values industrycat10_2 lblindustrycat10
*</_industrycat10_2_>


*<_industrycat4_2_>
	gen byte industrycat4_2 = industrycat10_2
	recode industrycat4_2 (1 = 1) (2 3 4 5 = 2) (6 7 8 9 = 3) (10 = 4)
	label var industrycat4_2 "Broad Economic Activities classification, secondary job 7 day recall"
	label values industrycat4_2 lblindustrycat4
*</_industrycat4_2_>


*<_occup_orig_2_>
	* Set to missing
	gen strL occup_orig_2 = ""
	label var occup_orig_2 "Original occupation record secondary job 7 day recall"
*</_occup_orig_2_>


*<_occup_isco_2_>
	* Set to missing
	gen strL occup_isco_2 = ""
	label var occup_isco_2 "ISCO code of secondary job 7 day recall"
*</_occup_isco_2_>


*<_occup_2_>
	* Set to missing
	gen double occup_2 = .
	label var occup_2 "1 digit occupational classification secondary job 7 day recall"
	label values occup_2 lbloccup
*</_occup_2_>


*<_occup_skill_2_>
	* Set to missing
	gen double occup_skill_2 = .
	la de lblskill2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2 lblskill2
	label var occup_skill_2 "Skill based on ISCO standard secondary job 7 day recall"
*</_occup_skill_2_>


*<_wage_no_compen_2_>
	* The source reports total second-job income without a breakdown of compensation.
	* The income amount refers to the previous month.
	gen double wage_no_compen_2 = .
	* Route 1: Monthly other-job income
	replace wage_no_compen_2 = q215incomesecjob if wage_no_compen_2 == . ///
	    & q213otherjob == 1 & lstatus == 1 & !missing(q215incomesecjob) ///
	    & q215incomesecjob != 99
	replace wage_no_compen_2 = . if ///
	    !(!missing(__age_raw_0) & __age_raw_0 >= 12 & q213otherjob == 1 ///
	    & lstatus == 1)
	replace wage_no_compen_2 = . if lstatus != 1
	label var wage_no_compen_2 "Last wage payment secondary job 7 day recall"
*</_wage_no_compen_2_>


*<_unitwage_2_>
	* The income amount refers to the previous month.
	gen double unitwage_2 = 5
	replace unitwage_2 = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | q213otherjob != 1 | lstatus != 1
	replace unitwage_2 = . if lstatus != 1
	label var unitwage_2 "Last wages' time unit secondary job 7 day recall"
	label values unitwage_2 lblunitwage
*</_unitwage_2_>


*<_whours_2_>
	gen double whours_2 = hrsother if !missing(hrsother) & hrsother != 99
	replace whours_2 = . if missing(__age_raw_0) | __age_raw_0 < 12 ///
	    | q213otherjob != 1 | lstatus != 1
	replace whours_2 = . if lstatus != 1
	label var whours_2 "Hours of work in last week secondary job 7 day recall"
*</_whours_2_>


*<_wmonths_2_>
	gen double wmonths_2 = .
	label var wmonths_2 "Months of work in past 12 months secondary job 7 day recall"
*</_wmonths_2_>


*<_wage_total_2_>
	gen double wage_total_2 = .
	label var wage_total_2 "Annualized total wage secondary job 7 day recall"
*</_wage_total_2_>


*<_firmsize_l_2_>
	gen double firmsize_l_2 = .
	label var firmsize_l_2 "Firm size (lower bracket) secondary job 7 day recall"
*</_firmsize_l_2_>


*<_firmsize_u_2_>
	gen double firmsize_u_2 = .
	label var firmsize_u_2 "Firm size (upper bracket) secondary job 7 day recall"
*</_firmsize_u_2_>

}

*----------8.4: 7 day reference additional jobs------------------------------*

*<_t_hours_others_>
	gen double t_hours_others = .
	label var t_hours_others "Annualized hours worked in all but primary and secondary jobs 7 day recall"
*</_t_hours_others_>


*<_t_wage_nocompen_others_>
	gen double t_wage_nocompen_others = .
	label var t_wage_nocompen_others "Annualized wage in all but 1st & 2nd jobs excl. bonuses, etc. 7 day recall"
*</_t_wage_nocompen_others_>


*<_t_wage_others_>
	gen double t_wage_others = .
	label var t_wage_others "Annualized wage in all but primary and secondary jobs (7-day recall)"
*</_t_wage_others_>


*----------8.5: 7 day reference total summary------------------------------*


*<_t_hours_total_>
	gen double t_hours_total = .
	label var t_hours_total "Annualized hours worked in all jobs 7 day recall"
*</_t_hours_total_>


*<_t_wage_nocompen_total_>
	gen double t_wage_nocompen_total = .
	label var t_wage_nocompen_total "Annualized wage in all jobs excl. bonuses, etc. 7 day recall"
*</_t_wage_nocompen_total_>


*<_t_wage_total_>
	gen double t_wage_total = .
	label var t_wage_total "Annualized total wage for all jobs 7 day recall"
*</_t_wage_total_>


*----------8.6: 12 month reference overall------------------------------*

{

*<_lstatus_year_>
	gen double lstatus_year = .
	label var lstatus_year "Labor status during last year"
	la de lbllstatus_year 1 "Employed" 2 "Unemployed" 3 "Non-LF"
	label values lstatus_year lbllstatus_year
*</_lstatus_year_>

*<_potential_lf_year_>
	gen double potential_lf_year = .
	label var potential_lf_year "Potential labour force status"
	la de lblpotential_lf_year 0 "No" 1 "Yes"
	label values potential_lf_year lblpotential_lf_year
*</_potential_lf_year_>


*<_underemployment_year_>
	gen double underemployment_year = .
	label var underemployment_year "Underemployment status"
	la de lblunderemployment_year 0 "No" 1 "Yes"
	label values underemployment_year lblunderemployment_year
*</_underemployment_year_>


*<_nlfreason_year_>
	gen double nlfreason_year = .
	label var nlfreason_year "Reason not in the labor force"
	la de lblnlfreason_year 1 "Student" 2 "Housekeeper" 3 "Retired" 4 "Disabled" 5 "Other"
	label values nlfreason_year lblnlfreason_year
*</_nlfreason_year_>


*<_unempldur_l_year_>
	gen double unempldur_l_year = .
	label var unempldur_l_year "Unemployment duration (months) lower bracket"
*</_unempldur_l_year_>


*<_unempldur_u_year_>
	gen double unempldur_u_year = .
	label var unempldur_u_year "Unemployment duration (months) upper bracket"
*</_unempldur_u_year_>

}

*----------8.7: 12 month reference main job------------------------------*

{

*<_empstat_year_>
	gen double empstat_year = .
	label var empstat_year "Employment status during past week primary job 12 month recall"
	la de lblempstat_year 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat_year lblempstat_year
*</_empstat_year_>

*<_ocusec_year_>
	gen double ocusec_year = .
	label var ocusec_year "Sector of activity primary job 12 month recall"
	la de lblocusec_year 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec_year lblocusec_year
*</_ocusec_year_>

*<_industry_orig_year_>
	gen strL industry_orig_year = ""
	label var industry_orig_year "Original industry record main job 12 month recall"
*</_industry_orig_year_>


*<_industrycat_isic_year_>
	gen strL industrycat_isic_year = ""
	label var industrycat_isic_year "ISIC code of primary job 12 month recall"
*</_industrycat_isic_year_>

*<_industrycat10_year_>
	gen double industrycat10_year = .
	label var industrycat10_year "1 digit industry classification, primary job 12 month recall"
	la de lblindustrycat10_year 1 "Agriculture" 2 "Mining" 3 "Manufacturing" 4 "Public utilities" 5 "Construction"  6 "Commerce" 7 "Transport and Communications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10_year lblindustrycat10_year
*</_industrycat10_year_>


*<_industrycat4_year_>
	gen double industrycat4_year = .
	label var industrycat4_year "Broad Economic Activities classification, primary job 12 month recall"
	la de lblindustrycat4_year 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4_year lblindustrycat4_year
*</_industrycat4_year_>


*<_occup_orig_year_>
	gen strL occup_orig_year = ""
	label var occup_orig_year "Original occupation record primary job 12 month recall"
*</_occup_orig_year_>


*<_occup_isco_year_>
	gen strL occup_isco_year = ""
	label var occup_isco_year "ISCO code of primary job 12 month recall"
*</_occup_isco_year_>


*<_occup_year_>
	gen double occup_year = .
	label var occup_year "1 digit occupational classification, primary job 12 month recall"
	la de lbloccup_year 1 "Managers" 2 "Professionals" 3 "Technicians" 4 "Clerks" 5 "Service and market sales workers" 6 "Skilled agricultural" 7 "Craft workers" 8 "Machine operators" 9 "Elementary occupations" 10 "Armed forces"  99 "Others"
	label values occup_year lbloccup_year
*</_occup_year_>


*<_occup_skill_year_>
	gen double occup_skill_year = .
	la de lblskillyear 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_year lblskillyear
	label var occup_skill_year "Skill based on ISCO standard primary job 12 month recall"
*</_occup_skill_year_>


*<_wage_no_compen_year_>
	gen double wage_no_compen_year = .
	label var wage_no_compen_year "Last wage payment primary job 12 month recall"
*</_wage_no_compen_year_>


*<_unitwage_year_>
	gen double unitwage_year = .
	label var unitwage_year "Last wages' time unit primary job 12 month recall"
	la de lblunitwage_year 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Bimonthly"  5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
	label values unitwage_year lblunitwage_year
*</_unitwage_year_>


*<_whours_year_>
	gen double whours_year = .
	label var whours_year "Hours of work in last week primary job 12 month recall"
*</_whours_year_>


*<_wmonths_year_>
	gen double wmonths_year = .
	label var wmonths_year "Months of work in past 12 months primary job 12 month recall"
*</_wmonths_year_>


*<_wage_total_year_>
	gen double wage_total_year = .
	label var wage_total_year "Annualized total wage primary job 12 month recall"
*</_wage_total_year_>


*<_contract_year_>
	gen double contract_year = .
	label var contract_year "Employment has contract primary job 12 month recall"
	la de lblcontract_year 0 "Without contract" 1 "With contract"
	label values contract_year lblcontract_year
*</_contract_year_>


*<_healthins_year_>
	gen double healthins_year = .
	label var healthins_year "Employment has health insurance primary job 12 month recall"
	la de lblhealthins_year 0 "Without health insurance" 1 "With health insurance"
	label values healthins_year lblhealthins_year
*</_healthins_year_>


*<_socialsec_year_>
	gen double socialsec_year = .
	label var socialsec_year "Employment has social security insurance primary job 12 month recall"
	la de lblsocialsec_year 1 "With social security" 0 "Without social security"
	label values socialsec_year lblsocialsec_year
*</_socialsec_year_>


*<_union_year_>
	gen double union_year = .
	label var union_year "Union membership at primary job 12 month recall"
	la de lblunion_year 0 "Not union member" 1 "Union member"
	label values union_year lblunion_year
*</_union_year_>


*<_firmsize_l_year_>
	gen double firmsize_l_year = .
	label var firmsize_l_year "Firm size (lower bracket) primary job 12 month recall"
*</_firmsize_l_year_>


*<_firmsize_u_year_>
	gen double firmsize_u_year = .
	label var firmsize_u_year "Firm size (upper bracket) primary job 12 month recall"
*</_firmsize_u_year_>

}


*----------8.8: 12 month reference secondary job------------------------------*

{

*<_empstat_2_year_>
	gen double empstat_2_year = .
	label var empstat_2_year "Employment status during past week secondary job 12 month recall"
	label values empstat_2_year lblempstat_year
*</_empstat_2_year_>


*<_ocusec_2_year_>
	gen double ocusec_2_year = .
	label var ocusec_2_year "Sector of activity secondary job 12 month recall"
	la de lblocusec_2_year 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec_2_year lblocusec_2_year
*</_ocusec_2_year_>


*<_industry_orig_2_year_>
	gen strL industry_orig_2_year = ""
	label var industry_orig_2_year "Original survey industry code, secondary job 12 month recall"
*</_industry_orig_2_year_>


*<_industrycat_isic_2_year_>
	gen strL industrycat_isic_2_year = ""
	label var industrycat_isic_2_year "ISIC code of secondary job 12 month recall"
*</_industrycat_isic_2_year_>


*<_industrycat10_2_year_>
	gen double industrycat10_2_year = .
	label var industrycat10_2_year "1 digit industry classification, secondary job 12 month recall"
	label values industrycat10_2_year lblindustrycat10_year
*</_industrycat10_2_year_>


*<_industrycat4_2_year_>
	gen double industrycat4_2_year = .
	label var industrycat4_2_year "Broad Economic Activities classification, secondary job 12 month recall"
	label values industrycat4_2_year lblindustrycat4_year
*</_industrycat4_2_year_>


*<_occup_orig_2_year_>
	gen strL occup_orig_2_year = ""
	label var occup_orig_2_year "Original occupation record secondary job 12 month recall"
*</_occup_orig_2_year_>


*<_occup_isco_2_year_>
	gen strL occup_isco_2_year = ""
	label var occup_isco_2_year "ISCO code of secondary job 12 month recall"
*</_occup_isco_2_year_>


*<_occup_2_year_>
	gen double occup_2_year = .
	label var occup_2_year "1 digit occupational classification, secondary job 12 month recall"
	label values occup_2_year lbloccup_year
*</_occup_2_year_>


*<_occup_skill_2_year_>
	gen double occup_skill_2_year = .
	la de lblskilly2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2_year lblskilly2
	label var occup_skill_2_year "Skill based on ISCO standard secondary job 12 month recall"
*</_occup_skill_2_year_>


*<_wage_no_compen_2_year_>
	gen double wage_no_compen_2_year = .
	label var wage_no_compen_2_year "Last wage payment secondary job 12 month recall"
*</_wage_no_compen_2_year_>


*<_unitwage_2_year_>
	gen double unitwage_2_year = .
	label var unitwage_2_year "Last wages' time unit secondary job 12 month recall"
	label values unitwage_2_year lblunitwage_year
*</_unitwage_2_year_>


*<_whours_2_year_>
	gen double whours_2_year = .
	label var whours_2_year "Hours of work in last week secondary job 12 month recall"
*</_whours_2_year_>


*<_wmonths_2_year_>
	gen double wmonths_2_year = .
	label var wmonths_2_year "Months of work in past 12 months secondary job 12 month recall"
*</_wmonths_2_year_>


*<_wage_total_2_year_>
	gen double wage_total_2_year = .
	label var wage_total_2_year "Annualized total wage secondary job 12 month recall"
*</_wage_total_2_year_>

*<_firmsize_l_2_year_>
	gen double firmsize_l_2_year = .
	label var firmsize_l_2_year "Firm size (lower bracket) secondary job 12 month recall"
*</_firmsize_l_2_year_>


*<_firmsize_u_2_year_>
	gen double firmsize_u_2_year = .
	label var firmsize_u_2_year "Firm size (upper bracket) secondary job 12 month recall"
*</_firmsize_u_2_year_>

}


*----------8.9: 12 month reference additional jobs------------------------------*


*<_t_hours_others_year_>
	gen double t_hours_others_year = .
	label var t_hours_others_year "Annualized hours worked in all but primary and secondary jobs 12 month recall"
*</_t_hours_others_year_>

*<_t_wage_nocompen_others_year_>
	gen double t_wage_nocompen_others_year = .
	label var t_wage_nocompen_others_year "Annualized wage in all but 1st & 2nd jobs excl. bonuses, etc. 12 month recall"
*</_t_wage_nocompen_others_year_>

*<_t_wage_others_year_>
	gen double t_wage_others_year = .
	label var t_wage_others_year "Annualized wage in all but primary and secondary jobs 12 month recall"
*</_t_wage_others_year_>


*----------8.10: 12 month total summary------------------------------*


*<_t_hours_total_year_>
	gen double t_hours_total_year = .
	label var t_hours_total_year "Annualized hours worked in all jobs 12 month recall"
*</_t_hours_total_year_>


*<_t_wage_nocompen_total_year_>
	gen double t_wage_nocompen_total_year = .
	label var t_wage_nocompen_total_year "Annualized wage in all jobs excl. bonuses, etc. 12 month recall"
*</_t_wage_nocompen_total_year_>


*<_t_wage_total_year_>
	gen double t_wage_total_year = .
	label var t_wage_total_year "Annualized total wage for all jobs 12 month recall"
*</_t_wage_total_year_>


*----------8.11: Overall across reference periods------------------------------*


*<_njobs_>
	gen double njobs = .
	label var njobs "Total number of jobs"
*</_njobs_>


*<_t_hours_annual_>
	gen double t_hours_annual = .
	label var t_hours_annual "Total hours worked in all jobs in the previous 12 months"
*</_t_hours_annual_>


*<_linc_nc_>
	gen double linc_nc = .
	label var linc_nc "Total annual wage income in all jobs, excl. bonuses, etc."
*</_linc_nc_>


*<_laborincome_>
	gen double laborincome = .
	label var laborincome "Total annual individual labor income in all jobs, incl. bonuses, etc."
*</_laborincome_>


*----------8.13: Labour cleanup------------------------------*

{
*<_% Correction min age_>

** Drop info for cases under the age for which questions to be asked (do not need a variable for this)
	local lab_vars "minlaborage lstatus nlfreason unempldur_l unempldur_u empstat ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year wage_no_compen_year unitwage_year whours_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome"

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

capture mkdir "`server'/`country'/`level_1'/`level_2_harm'"
capture mkdir "`server'/`country'/`level_1'/`level_2_harm'/Data"
capture mkdir "`path_output'"

save "`path_output'/`out_file'", replace

*</_% SAVE_>
