
/*%%=============================================================================================
	0: GLD Harmonization Preamble
==============================================================================================%%*/

/* -----------------------------------------------------------------------
<_Program name_>    TZA_2020_ILFS_V01_M_V05_A_GLD_ALL.do </_Program name_>
<_Application_>					Stata 17 <_Application_>
<_Author(s)_>					World Bank Jobs Group (gld@worldbank.org) </_Author(s)_>
<_Date created_>				2022-03-15 </_Date created_>
-------------------------------------------------------------------------
<_Country_>						TZA </_Country_>
<_Survey Title_>				Integrated Labour Force Survey </_Survey Title_>
<_Survey Year_>					2020 </_Survey Year_>
<_Study ID_>					N.A. </_Study ID_>
<_Data collection from_>		01 July 2020 </_Data collection from_>
<_Data collection to_>			30 June 2021 </_Data collection to_>
<_Source of dataset_> 			Shared by country office </_Source of dataset_>
<_Sample size (HH)_>          15,669 </_Sample size (HH)_>
<_Sample size (IND)_>          74,358 </_Sample size (IND)_>
<_Sampling method_> 			

Not described in report we have
https://www.nbs.go.tz/nbs/takwimu/labour/KILM_with_Policy_Brief%202020_21_ILFS%20English.pdf

								</_Sampling method_>
<_Geographic coverage_> 		Report has data by United Tanzania // Tanzania Mainland // Zanzibar 
								And by Dar Es Salaam // Other Urban // Rural
</_Geographic coverage_>
<_Currency_> 					Tanzanian Shilling </_Currency_>
-----------------------------------------------------------------------
<_ICLS Version_>				ICLS 19 </_ICLS Version_>
<_ISCED Version_>				ISCED 2011 </_ISCED Version_>
<_ISCO Version_>				ISCO 88 </_ISCO Version_>
<_OCCUP National_>				TASCO [?] Report does not specify which one
								Found this to match --> https://www.nbs.go.tz/nbs/takwimu/labour/TASCO_CSN_1-10.pdf
								At two digits equal to ISCO 88 (not 08 as report says)
								</_OCCUP National_>
<_ISIC Version_>				ISIC Rev 4 </_ISIC Version_>
<_INDUS National_>				[Uses ISIC 4 directly] </_INDUS National_>
-----------------------------------------------------------------------
<_Version Control_>

* Date: [2023-05-08] - Update lstatus codes: shift some from unemployed to employed
* Date: 2023-05-30 - Update vars educat7

* Date: 2026-02-18 - update wage_no_compen
* Date: 2026-11-18 - update educat7 to align with secondary complete incomplete and empstat to add cooperatives


* Date: 2026-12-17 - Reviewed identifiers, education, job status, income and hours across ILFS waves.
* Date: 2026-12-17 - Document why Q21 and Q33 code 12 remain in Other for both jobs.

* Date: 2026-12-18 - Set confirmed unpaid main and secondary job earnings to zero.
* Date: 2026-12-18 - Identify agricultural employers from regular paid employees in both jobs; preserve explicit non-agricultural status.
* Date: 2026-12-18 - Set both hours to missing for impossible combined weekly totals; correct household count.

* Date: 2026-12-22 - Following review guidance, leave unpaid earnings missing; document primary completion assumptions and secondary mapping.

* Date: 2026-12-22 - Cap combined weekly hours at 180 by reducing secondary hours only; supersedes the 168-hour missing-value rule.

</_Version Control_>
-------------------------------------------------------------------------*/


/*%%=============================================================================================
	1: Setting up of program environment, dataset
==============================================================================================%%*/

*----------1.1: Initial commands------------------------------*

clear
set more off
set mem 800m

*----------1.2: Set directories------------------------------*

* Define path sections
if "`c(username)'" == "wb582017" {
    local server "C:/Users/`c(username)'/WBG/GLD - 582018_AQ"
}
else {
    local server "C:/Users/`c(username)'/WBG/GLD - Current Contributors/582018_AQ"
}
if "`c(username)'" == "wb611670" {
    local server "C:/Users/wb611670/WBG/GLD - 611670_SF"
}
local country "TZA"
local year    "2020"
local survey  "ILFS"
local vermast "V01"
local veralt  "V05"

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

* Special case: override paths for wb582018
if "`c(username)'" == "wb582018" {
    local myroot "C:/Users/`c(username)'/OneDrive - WBG/GLD - `country'"
    local path_in_stata    "`myroot'/`level_1'/`level_2_mast'/Data/Stata"
    local path_in_other    "`myroot'/`level_1'/`level_2_mast'/Data/Original"
    local path_output      "`myroot'/`level_1'/`level_2_harm'/Data/Harmonized"
}


*----------1.3: Database assembly------------------------------*

use "`path_in_stata'/2020_ILFS_DATA_URT_ANONYMISED.dta"

* Reduce to finished interviews completed (?)
/*
Variable is RESULT, labels are string, in Swahili
Translation (from Google translate - other translation services are available)

1. Mahojiano yamekamilika ------------> The interview is complete
2. Hakuna anayeishi ------------------> No one lives
3. Makosa ya uorodheshaji ------------> Listing errors
4. Kaya imekataa kujibu --------------> Household declined to respond
5. Baadhi ya wahojiwa hawakupatikana -> Some of the respondents were not found
6. Matatizo ya nyumbani/familia ------> Problems at home / family
7. Mahojiano hayajakamilika ----------> The interview is incomplete 

*/
drop if RESULT != 1

/*%%=============================================================================================
	2: Survey & ID
==============================================================================================%%*/

{

*<_countrycode_>
	gen str4 countrycode = "TZA"
	label var countrycode "Country code"
*</_countrycode_>


*<_survname_>
	gen survname = "ILFS"
	label var survname "Survey acronym"
*</_survname_>


*<_survey_>
	gen survey = "LFS"
	label var survey "Survey type"
*</_survey_>


*<_icls_v_>
	gen icls_v = "ICLS-19"
	label var icls_v "ICLS version underlying questionnaire questions"
*</_icls_v_>


*<_isced_version_>
	gen isced_version = "isced_2011"
	label var isced_version "Version of ISCED used for educat_isced"
*</_isced_version_>


*<_isco_version_>
	gen isco_version = "isco_1988"
	label var isco_version "Version of ISCO used"
*</_isco_version_>


*<_isic_version_>
	gen isic_version = "isic_4"
	label var isic_version "Version of ISIC used"
*</_isic_version_>


*<_year_>
	gen int year = 2020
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
	gen int_year = string(INTERV_DATE, "%08.0f")
	replace int_year = substr(int_year, 5,4)
	destring int_year, replace
	replace int_year = . if !inrange(int_year,2020,2021)
	label var int_year "Year of the interview"
*</_int_year_>


*<_int_month_>
	gen int_month = string(INTERV_DATE, "%08.0f")
	replace int_month = substr(int_month, 3,2)
	destring int_month, replace
	replace int_month = . if missing(int_year)
	
	* Correct months for the years where it may not fit (not Feb 2020 but if Feb 2021)
	
	label de lblint_month 1 "January" 2 "February" 3 "March" 4 "April" 5 "May" 6 "June" 7 "July" 8 "August" 9 "September" 10 "October" 11 "November" 12 "December", replace
	label value int_month lblint_month
	label var int_month "Month of the interview"
*</_int_month_>


*<_hhid_>
/* <_hhid_note>
	There are cases with duplicated hhid. By logic, HHID and Q01_PERSONNO should be unique
</_hhid_note> */

	rename hhid hhid_orig
	gen helper_reg = string(REGION, "%02.0f")
	gen helper_dis = string(DISTRICT, "%02.0f")
	gen helper_war = string(WARD_SHEHIA, "%03.0f")
	gen helper_vil = string(VILLAGE, "%02.0f")
	gen helper_ean = string(EA, "%03.0f")
	gen helper_hhn = string(HHNUMBER, "%03.0f")
	egen hhid = concat(helper_reg helper_dis helper_war helper_vil helper_ean helper_hhn)
	drop helper_*
		
	duplicates tag hhid Q01_PERSONNO, gen(repeat_ids)
	gen hh_with_repeat = hhid if repeat_ids == 1

	levelsof hh_with_repeat, local(cases)
	/* Run this only the first time or to confirm output, otherwise slows down the process
	foreach hh of local cases {
		distinct START_TIME B_LATITUDE B_LONGITUDE if hhid == "`hh'"
		qui : egen diff_lat_max = max(B_LATITUDE) if hhid == "`hh'"
		qui : egen diff_lat_min = max(B_LATITUDE) if hhid == "`hh'"
		qui : egen diff_lon_max = max(B_LONGITUDE) if hhid == "`hh'"
		qui : egen diff_lon_min = max(B_LONGITUDE) if hhid == "`hh'"
		qui : gen diff_lon = diff_lon_max - diff_lon_min if hhid == "`hh'"
		qui : gen diff_lat = diff_lat_max - diff_lat_min if hhid == "`hh'"
		tab diff_lat diff_lon
		drop diff_l*

	}
	*/

	* In all cases there are two distinct starting times. The hhsize info and the q01 line number make it
	* also look like these are distinct households, only that their codes were for some reason mixed up. 
	* The GPS coordinates even if sometimes not the same are basically equal (difference between max and min is 0)
	* So the location seems to be the same.
	* As the variable HHNUMBER goes up to 298, give value 999 to one of the two cases to break the repeat
	foreach hh of local cases {
		qui : egen start_max = max(START_TIME) if hhid == "`hh'"
		replace HHNUMBER = 999 if START_TIME == start_max & hhid == "`hh'"
		drop start_max
	}

	drop hhid repeat_ids
	gen helper_reg = string(REGION, "%02.0f")
	gen helper_dis = string(DISTRICT, "%02.0f")
	gen helper_war = string(WARD_SHEHIA, "%03.0f")
	gen helper_vil = string(VILLAGE, "%02.0f")
	gen helper_ean = string(EA, "%03.0f")
	gen helper_hhn = string(HHNUMBER, "%03.0f")
	egen hhid = concat(helper_reg helper_dis helper_war helper_vil helper_ean helper_hhn)

	duplicates tag hhid Q01_PERSONNO, gen(repeat_ids)
	tab repeat_ids
	* All good
	label var hhid "Household ID"
	drop helper_*
*</_hhid_>


*<_pid_>
	tostring Q01_PERSONNO, gen(helper_pid_str) format(%02.0f)
	egen pid = concat(hhid helper_pid_str)
	drop helper_*
	label var pid "Individual ID"
*</_pid_>


*<_weight_>
	gen weight = weight_final_A
	label var weight "Household sampling weight"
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
	gen psu = .
	label var psu "Primary sampling units"
*</_psu_>


*<_ssu_>
	gen ssu = .
	label var ssu "Secondary sampling units"
*</_ssu_>


*<_strata_>
	gen strata = 1 if urb_rur == 1
	replace strata = 2 if urb_rur == 2
	replace strata = 3 if REGION== 7
	label var strata "Strata"
*</_strata_>


*<_wave_>
	gen wave = .
	label var wave "Survey wave"
*</_wave_>

}


/*%%=============================================================================================
	3: Geography
==============================================================================================%%*/

{

*<_panel_>
	gen panel = ""
	label var panel "Panel individual belongs to"
*</_panel_>

*<_visit_no_>
	gen visit_no = .
	label var visit_no "Visit number in panel"
*</_visit_no_>

*<_urban_>
	gen byte urban = urb_rur
	recode urban (2 = 1) (1 = 0)
	label var urban "Location is"
	la de lblurban 1 "Urban" 0 "Rural"
	label values urban lblurban
*</_urban_>


*<_subnatid1_>
/* <_subnatid1>
	Tanzanian case is special as the first admin level is technically the region. We could also just use Tanzania Mainland
	and Zanzibar. Subnatid 1 here will use the breakdown of the survey that is
		Mainland
			Dar es Salaam
			Other Urban
			Rural
		Zanzibar
			Other Urban
			Rural
</_subnatid1> */
	gen str subnatid1 = ""
	replace subnatid1 = "1 - TNZ Mainlad Dar es Salaam" if inrange(REGION,1,26) & Area == 3
	replace subnatid1 = "2 - TNZ Mainlad Other Urban" if inrange(REGION,1,26) & Area == 2
	replace subnatid1 = "3 - TNZ Mainlad Rural" if inrange(REGION,1,26) & Area == 1
	replace subnatid1 = "4 - Zanzibar Other Urban" if inrange(REGION,51,55) & Area == 2
	replace subnatid1 = "5 - Zanzibar Rural" if inrange(REGION,51,55) & Area == 1
	label var subnatid1 "Subnational ID at First Administrative Level"
*</_subnatid1_>


*<_subnatid2_>
	gen subnatid2 = ""
	replace subnatid2 = "1 - Dodoma" if REGION == 1
	replace subnatid2 = "2 - Arusha" if REGION == 2
	replace subnatid2 = "3 - Kilimanjaro" if REGION == 3
	replace subnatid2 = "4 - Tanga" if REGION == 4
	replace subnatid2 = "5 - Morogoro" if REGION == 5
	replace subnatid2 = "6 - Pwani" if REGION == 6
	replace subnatid2 = "7 - Dar Es Salaam" if REGION == 7
	replace subnatid2 = "8 - Lindi" if REGION == 8
	replace subnatid2 = "9 - Mtwara" if REGION == 9
	replace subnatid2 = "10 - Ruvuma" if REGION == 10
	replace subnatid2 = "11 - Iringa" if REGION == 11
	replace subnatid2 = "12 - Mbeya" if REGION == 12
	replace subnatid2 = "13 - Singida" if REGION == 13
	replace subnatid2 = "14 - Tabora" if REGION == 14
	replace subnatid2 = "15 - Rukwa" if REGION == 15
	replace subnatid2 = "16 - Kigoma" if REGION == 16
	replace subnatid2 = "17 - Shinyanga" if REGION == 17
	replace subnatid2 = "18 - Kagera" if REGION == 18
	replace subnatid2 = "19 - Mwanza" if REGION == 19
	replace subnatid2 = "20 - Mara" if REGION == 20
	replace subnatid2 = "21 - Manyara" if REGION == 21
	replace subnatid2 = "22 - Njombe" if REGION == 22
	replace subnatid2 = "23 - Katavi" if REGION == 23
	replace subnatid2 = "24 - Simiyu" if REGION == 24
	replace subnatid2 = "25 - Geita" if REGION == 25
	replace subnatid2 = "26 - Songwe" if REGION == 26
	replace subnatid2 = "51 - Kaskazini Unguja" if REGION == 51
	replace subnatid2 = "52 - Kusini Unguja" if REGION == 52
	replace subnatid2 = "53 - Mjini Magharibi" if REGION == 53
	replace subnatid2 = "54 - Kaskazini Pemba" if REGION == 54
	replace subnatid2 = "55 - Kusini Pemba" if REGION == 55
	label var subnatid2 "Subnational ID at Second Administrative Level"
*</_subnatid2_>


*<_subnatid3_>
	gen helper_reg = string(REGION, "%02.0f")
	gen helper_dis = string(DISTRICT, "%02.0f")
	egen subnatid3 = concat(helper_reg helper_dis)
	label var subnatid3 "Subnational ID at Third Administrative Level"
	drop helper_*
*</_subnatid3_>


*<_subnatidsurvey_>
	gen subnatidsurvey = subnatid1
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
	gen subnatid2_prev = subnatid2
	replace subnatid2_prev =  "12 - Mbeya"    if REGION == 12 | REGION == 26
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
	
	/* <_hsize_note>
	
	Just simply use HHID to be consistent with past surveys. If desired by the user, it is possible to exclude by relationship status
	anyway given the relationharm variable. 
	
	</_hsize_note> */
	
	
	gen hsize = HHSIZE	
	label var hsize "Household size"
*</_hsize_>


*<_age_>
	gen age = Q05B_AGE if Q05B_AGE < 98
	label var age "Individual age"
*</_age_>


*<_male_>
	gen male = Q04_SEX
	recode male (2 = 0)
	label var male "Sex - Ind is male"
	la de lblmale 1 "Male" 0 "Female"
	label values male lblmale
*</_male_>


*<_relationharm_>
	gen relationharm = Q03_RELATIONSHIP
	recode relationharm (3 4 12 = 3) (7 8 = 4) (5 6 9 10 = 5) (11 13 = 6)
	label var relationharm "Relationship to the head of household - Harmonized"
	la de lblrelationharm  1 "Head of household" 2 "Spouse" 3 "Children" 4 "Parents" 5 "Other relatives" 6 "Other and non-relatives"
	label values relationharm  lblrelationharm
	
	bys hhid: gen one=1 if Q03_RELATIONSHIP== 1
	bys hhid: egen temp=count(one)
	tab temp
	/* 106 households have no head - assign head rules:
		a) eldest male head, if not
		b) eldest female if no male the head. Use
		c) lowest running ID to break ties
	Other heads sent to value 5, coded as "Other relatives"
	*/
	
	gen helper_pid = Q01_PERSONNO
	
	bys hhid: egen istheremale = total(male==1) if temp==0
	bys hhid: egen maxagemale = max(cond(male==1,age,.)) if temp==0
	bys hhid: egen maxagefemale = max(cond(male==0,age,.)) if temp==0
	bys hhid: egen minid_male = min(cond(male==1,helper_pid,.)) if temp==0
	bys hhid: egen minid_female = min(cond(male==0,helper_pid,.)) if temp==0
	bys hhid: egen howmany_male = total(age==maxagemale) if temp==0
	bys hhid: egen howmany_female = total(age==maxagefemale) if temp==0

	* Oldest male if just one oldest
	replace relationharm = 1 if temp==0 & istheremale>=1 & age==maxagemale & howmany_male == 1
	* Oldest male with lowest pid if more then one same age
	replace relationharm = 1 if temp==0 & istheremale>=1 & age==maxagemale & howmany_male == 2 & minid_male==helper_pid
	* Oldest female if just one oldest
	replace relationharm = 1 if temp==0 & istheremale==0 & age==maxagefemale & howmany_female == 1
	* Oldest female with lowest pid if more then one same age
	replace relationharm = 1 if temp==0 & istheremale==0 & age==maxagefemale & howmany_female == 2 & minid_female==helper_pid
	
	drop istheremale maxage* minid_female minid_male howmany_* one temp
	bys hhid: gen one=1 if Q03_RELATIONSHIP==1
	bys hhid: egen temp=count(one)
	tab temp
	
	* First check if there are instances where there are no or more than 1 HH head
	gen head = Q03_RELATIONSHIP==1
	bys hhid: egen tot_head = sum(head)
	
	count if tot_head!=1
	
	gen neg_age = -(age)
	gen sex = -(male)
	
	sort hhid sex neg_age Q01_PERSONNO
	by hhid: gen hhorder = _n
	replace hhorder = . if hhorder!=1
	
	replace relationharm = 1 if hhorder==1 & tot_head!=1
	replace relationharm = 5 if hhorder!=1 & Q03_RELATIONSHIP ==1 & tot_head!=1
	
	drop tot_head head
	gen head = relationharm==1
	bys hhid: egen tot_head = sum(head)
	
	assert tot_head ==  1
	* Published 2020 head-reassignment rule retained; all 15,669 harmonized households have one head.
*</_relationharm_>


*<_relationcs_>
	gen relationcs = Q03_RELATIONSHIP
	label var relationcs "Relationship to the head of household - Country original"
*</_relationcs_>


*<_marital_>
	gen byte marital = Q09_MARSTAT
	recode marital (1 = 2) (2 = 1) (4 = 5) (5 6 = 4)
	label var marital "Marital status"
	la de lblmarital 1 "Married" 2 "Never Married" 3 "Living together" 4 "Divorced/Separated" 5 "Widowed"
	label values marital lblmarital
*</_marital_>

     
*<_eye_dsablty_>
	gen eye_dsablty = Q07A
	recode eye_dsablty (5 = 1)
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all"
	label values eye_dsablty dsablty
	label var eye_dsablty "Disability related to eyesight"
*</_eye_dsablty_>


*<_hear_dsablty_>
	gen hear_dsablty = Q07B
	recode hear_dsablty (5 = 1)
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values hear_dsablty dsablty
	label var hear_dsablty "Disability related to hearing"
*</_hear_dsablty_>


*<_walk_dsablty_>
	gen walk_dsablty = Q07C
	recode walk_dsablty (5 = 1)
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values walk_dsablty dsablty
	label var walk_dsablty "Disability related to walking or climbing stairs"
*</_walk_dsablty_>


*<_conc_dsord_>
	gen conc_dsord = Q07D
	recode conc_dsord (5 = 1)
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values conc_dsord dsablty
	label var conc_dsord "Disability related to concentration or remembering"
*</_conc_dsord_>


*<_slfcre_dsablty_>
	gen slfcre_dsablty  = Q07E
	recode slfcre_dsablty (5 = 1)
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values slfcre_dsablty dsablty
	label var slfcre_dsablty "Disability related to selfcare"
*</_slfcre_dsablty_>


*<_comm_dsablty_>
	gen comm_dsablty = Q07F
	recode comm_dsablty (5 = 1)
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
	gen migrated_mod_age = 5
	label var migrated_mod_age "Migration module application age"
*</_migrated_mod_age_>


*<_migrated_ref_time_>
	gen migrated_ref_time = 99
	label var migrated_ref_time "Reference time applied to migration questions (in years)"
*</_migrated_ref_time_>


*<_migrated_binary_>
	gen migrated_binary = .
	replace migrated_binary = 0 if age >= migrated_mod_age
	replace migrated_binary = 1 if !missing(Q10D)
	label de lblmigrated_binary 0 "No" 1 "Yes"
	label values migrated_binary lblmigrated_binary
	label var migrated_binary "Individual has migrated"
*</_migrated_binary_>


*<_migrated_years_>
	gen helper = Q10C1_YYYY
	replace helper = . if Q10C1_YYYY == 9999
	gen migrated_years = int_year - helper if !missing(helper)
	label var migrated_years "Years since latest migration"
*</_migrated_years_>


*<_migrated_from_urban_>
	gen migrated_from_urban = Q10E1
	recode migrated_from_urban (2 = 0)
	label de lblmigrated_from_urban 0 "Rural" 1 "Urban"
	label values migrated_from_urban lblmigrated_from_urban
	label var migrated_from_urban "Migrated from area"
*</_migrated_from_urban_>


*<_migrated_from_cat_>
	gen migrated_from_cat = .
	label de lblmigrated_from_cat 1 "From same admin3 area" 2 "From same admin2 area" 3 "From same admin1 area" 4 "From other admin1 area" 5 "From other country"
	label values migrated_from_cat lblmigrated_from_cat
	label var migrated_from_cat "Category of migration area"
*</_migrated_from_cat_>


*<_migrated_from_code_>
	gen migrated_from_code = .
	*label de lblmigrated_from_code
	*label values migrated_from_code lblmigrated_from_code
	label var migrated_from_code "Code of migration area as subnatid level of migrated_from_cat"
*</_migrated_from_code_>


*<_migrated_from_country_>
	gen migrated_from_country = .
	label var migrated_from_country "Code of migration country (ISO 3 Letter Code)"
*</_migrated_from_country_>


*<_migrated_reason_>
	gen migrated_reason = Q10F
	recode migrated_reason (1 2 3 9 = 3) (4 = 2) (5 6 = 1) (8 = 4) (7 10 11 12 = 5)
	replace migrated_reason = . if migrated_binary != 1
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
The education module covers household members aged five years and older.
</_ed_mod_age_note> */

gen byte ed_mod_age = 5
label var ed_mod_age "Education module application age"

*</_ed_mod_age_>

*<_school_>
	gen byte school = .
	replace school = 1 if Q11B == 2
	replace school = 0 if inlist(Q11B,1,3,4)
	label var school "Attending school"
	la de lblschool 0 "No" 1 "Yes"
	label values school  lblschool
*</_school_>


*<_literacy_>
	gen byte literacy = .
	replace literacy = 0 if Q11A == 5
	replace literacy = 1 if inrange(Q11A,1,4)
	label var literacy "Individual can read & write"
	la de lblliteracy 0 "No" 1 "Yes"
	label values literacy lblliteracy
*</_literacy_>


*<_educy_>
    * Completed school years. Forms use the seven-year primary sequence as a proxy.
    * Training and degree categories do not identify programme duration.
    gen byte educy = 0 if Q11B == 4 | Q11D == 0
    replace educy = Q11D if inrange(Q11D,1,8) & inrange(Q11B,1,3)
    replace educy = Q11D-3 if inrange(Q11D,11,14) & inrange(Q11B,1,3)
    replace educy = Q11D-4 if inrange(Q11D,16,17) & inrange(Q11B,1,3)
    replace educy = educy-1 if inlist(Q11B,2,3) & educy > 0 & educy < .
    replace educy = . if educy > age
    label var educy "Years of education"
*</_educy_>


*<_educat7_>
    * Q11B distinguishes completion from current attendance and dropout.
    * Standard 6 or 7 counts as primary complete only when completion is reported.
    * The six- and seven-year primary systems coexist across areas and cohorts;
    * the respondent's historical school system cannot be identified reliably.
    * This common threshold is an approximation, not verified attainment.
    * Users may apply an alternative cohort/grade mapping using source Q11B/Q11D.
    * Form IV completes ordinary (lower) secondary, but is secondary incomplete
    * in the GLD broad grouping; Form V attendance enters secondary complete.
    * ISCED attainment is coded separately. The Form IV choice is retained for review.
    gen byte educat7 = .
    replace educat7 = 1 if Q11B == 4 | Q11D == 0
    replace educat7 = 2 if inrange(Q11D,1,5) | (inrange(Q11D,6,7) & inlist(Q11B,2,3))
    replace educat7 = 3 if (inrange(Q11D,6,7) & Q11B == 1) | inlist(Q11D,8,9)
    replace educat7 = 4 if inrange(Q11D,11,15)
    replace educat7 = 5 if inlist(Q11D,16,17)
    replace educat7 = 6 if inlist(Q11D,18,19)
    replace educat7 = 7 if inrange(Q11D,20,22)
    label var educat7 "Level of education 1"
    la de lbleducat7 1 "No education" 2 "Primary incomplete" 3 "Primary complete" 4 "Secondary incomplete" 5 "Secondary complete" 6 "Higher than secondary but not university" 7 "University incomplete or complete"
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
	recode educat4 (2 3 4 = 2) (5=3) (6 7=4)
	label var educat4 "Level of education 3"
	la de lbleducat4 1 "No education" 2 "Primary" 3 "Secondary" 4 "Post-secondary"
	label values educat4 lbleducat4
*</_educat4_>


*<_educat_orig_>
	gen educat_orig = string(Q11D) if !missing(Q11D)
	label var educat_orig "Original survey education code"
*</_educat_orig_>


*<_educat_isced_>
    * Highest identifiable attained level. Training duration and entry alone do not establish a degree.
    gen int educat_isced = 0 if inlist(educat7,1,2)
    replace educat_isced = 100 if educat7 == 3 | inrange(Q11D,11,13) | (Q11D == 14 & inlist(Q11B,2,3))
    replace educat_isced = 200 if (Q11D == 14 & Q11B == 1) | inlist(Q11D,15,16) | (Q11D == 17 & inlist(Q11B,2,3))
    replace educat_isced = 300 if Q11D == 17 & Q11B == 1
    format educat_isced %03.0f
    label var educat_isced "ISCED standardised level of education"
*</_educat_isced_>




*----------6.1: Education cleanup------------------------------*

*<_% Correction min age_>

** Drop info for cases under the age for which questions to be asked (do not need a variable for this)
local ed_var "school literacy educy educat7 educat5 educat4 educat_orig educat_isced"

foreach v of local ed_var {
	cap confirm numeric variable `v'
	if _rc == 0 { // is indeed numeric
		replace `v'=. if ( age < ed_mod_age & !missing(age) )
	}
	else { // is not
		replace `v'= "" if ( age < ed_mod_age & !missing(age) )
	}
}


*</_% Correction min age_>


}


/*%%=============================================================================================
	7: Training
==============================================================================================%%*/


{

*<_vocational_>
/* <_vocational_note>
	Question in TZA questionnaire is training for at least one month in length
</_vocational_note> */
	gen vocational = .
	replace vocational = 1 if inrange(Q11G,2,9)
	replace vocational = 0 if Q11G == 1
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
	gen vocational_length_l = Q11K
	label var vocational_length_l "Length of training in months, lower limit"
*</_vocational_length_l_>

*<_vocational_length_u_>
	gen vocational_length_u = Q11K
	label var vocational_length_u "Length of training in months, upper limit"
*</_vocational_length_u_>

*<_vocational_field_orig_>
	gen str vocational_field_orig = ""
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
    * Labour-module eligibility is age 5+; published working-age indicators use age 15+.
	gen byte minlaborage = 5
	label var minlaborage "Labor module application age"
*</_minlaborage_>


*----------8.1: 7 day reference overall------------------------------*

{
*<_lstatus_>
/* <_lstatus_note>
	
	TZA survey uses new ICLS definition of only counting as employed those 
	working for market exchange. Own produce thus must be "mostly for sale".
	This definition is used here as this is how the questionnaire was designed (see Q13E, Q13N)
	
	This code uses the code shared by the Tanzanian National Bureau of Statistics (NBS) according
	to a strict new ILO employment definition.
	
	The only place it differs is in the concept of temporarily absent workers. Here the code relies
	on Q13J, coding as employed those in paid employment or other businesses. For those in 
	agriculture, it depends on whether Q13N determines whether they work is commercial or not.

</_lstatus_note> */


  ***************************
  * Create Variable
  ***************************
	gen byte lstatus = .
  
  
  ***************************
  * Define those employed
  ***************************
  
    * Define the employment options from the questionnaire flow. Q13D asks for nay production form. If yes (range 1-7), asks for 
	* degree of market exchange (if 50%+, straight to labour), if not joins Q13D == 8 in Q13F, G, and H for employment options.
	* F, G, and H are flow outs, that is, if F is yes, striaght to labour, only if no goes to G, same relationship to H. Hence,
	* H == 2 only if F, G, also 2.
	
	* Note that the English questionnaire has a typo and if 13H = 2 and 13E is 3 or 4 (which needs to be, otherwise 13H not
	* asked), then Swahili version says go to 13IB, not 14A like in English. How to get to 13IA I don't know as it seems im-
	* possible. Does not matter because in either option if absent goes to Q13J so we can chose that.
	
	* Absence then can be from job or business (Q13J 1 or 4), which we will accept as employed if out for less than a month
	* or more than a month but still being paid (Q13M == 1).
	
	* Absence from agriculture needs to be for needs to be at less than a month and 50%+ for market exchange.
	
	* E1 - Did Ag work for market exchange
	replace lstatus = 1 if inrange(Q13E, 1, 2)
	
	* E2 - Did some other work (paid employment, F, business, G, or helping in business, H)
	replace lstatus = 1 if Q13F == 1 | Q13G == 1 | Q13H == 1
	
	* E3 - Did not work in categories defined by E1 or E2 but absent from paid job or business for less than a month
	replace lstatus = 1 if inlist(Q13J, 1, 4) & Q13K == 1
	
	* E4 - Did not work in categories defined by E1 or E2 but absent from paid job or business for over a month, still paid
	replace lstatus = 1 if inlist(Q13J, 1, 4) & inrange(Q13K, 2, 5) & Q13M == 1
	
	* E5 - Did not work in categories defined by E1 or E2 but absent from market farming for less than a month
	replace lstatus = 1 if inlist(Q13J, 2, 3) & Q13K == 1 & inrange(Q13N, 1, 2)

  ***************************
  * Define those unemployed
  ***************************
  
	* Unemployment is now defined among those still with no lstatus (for whom lstatus == .)
  
	* U1 - Unemployed is no work (lstatus == .) + took steps to find work and would accept
	replace lstatus = 2 if missing(lstatus) & (Q15A == 1 & Q15D ==1)
  
  ***************************
  * Define those NLF
  ***************************
  
	* Not in the labour force is the remainder
	  
	* N1 - Not in the labour force (NLF) is: old enough to answer (age >= 5) and lstatus still missing
	replace lstatus = 3 if missing(lstatus) & inrange(Q05B_AGE, 5, 99)
	
	replace lstatus = . if age < minlaborage
	label var lstatus "Labor status"
	la de lbllstatus 1 "Employed" 2 "Unemployed" 3 "Non-LF"
	label values lstatus lbllstatus
*</_lstatus_>

*</_lstatus_>


*<_potential_lf_>
	gen byte potential_lf = .
	replace potential_lf = 0 if lstatus == 3
	replace potential_lf = 1 if potential_lf == 0 & (Q15A == 1 & Q15D == 2)
	replace potential_lf = . if age < minlaborage & age != .
	replace potential_lf = . if lstatus != 3
	label var potential_lf "Potential labour force status"
	la de lblpotential_lf 0 "No" 1 "Yes"
	label values potential_lf lblpotential_lf
*</_potential_lf_>


*<_underemployment_>
	gen byte underemployment = .
	replace underemployment = . if age < minlaborage & age != .
	replace underemployment = . if lstatus == 1
	label var underemployment "Underemployment status"
	la de lblunderemployment 0 "No" 1 "Yes"
	label values underemployment lblunderemployment
*</_underemployment_>


*<_nlfreason_>
	gen byte nlfreason= Q15C
	replace nlfreason = . if lstatus != 3
	recode nlfreason (1/5 7 9 11/13 15 16 = 5) (6 = 3) (8 = 1) (10 = 4) (14 = 2)
	label var nlfreason "Reason not in the labor force"
	la de lblnlfreason 1 "Student" 2 "Housekeeper" 3 "Retired" 4 "Disabled" 5 "Other"
	label values nlfreason lblnlfreason
*</_nlfreason_>


*<_unempldur_l_>
	gen byte unempldur_l=.
	replace unempldur_l = 0 if Q15K == 1
	replace unempldur_l = 3 if Q15K == 2
	replace unempldur_l = 6 if Q15K == 3
	replace unempldur_l = 12 if Q15K == 4
	replace unempldur_l = . if lstatus != 2
	label var unempldur_l "Unemployment duration (months) lower bracket"
*</_unempldur_l_>


*<_unempldur_u_>
	gen byte unempldur_u=.
	replace unempldur_u = 3 if Q15K == 1
	replace unempldur_u = 6 if Q15K == 2
	replace unempldur_u = 12 if Q15K == 3
	replace unempldur_u = . if Q15K == 4
	replace unempldur_u = . if lstatus != 2
	label var unempldur_u "Unemployment duration (months) upper bracket"
*</_unempldur_u_>
}


*----------8.2: 7 day reference main job------------------------------*


{
    
*<_empstat_>
	gen byte empstat=.
	replace empstat = 1 if Q21 == 1
	replace empstat = 2 if inlist(Q21,8,9,10,11)
	replace empstat = 3 if Q21 == 2
	replace empstat = 4 if inlist(Q21,3,4,5,6,7)
    * Keep the explicit non-agricultural status in Q21; the follow-up has conflicting responses.
    * For agricultural own-account activities only, identify employers using regular paid employees.
    * Decode the source Yes/No labels rather than assuming their numeric codes.
    tempvar regular_paid_empstat
    decode Q26D, gen(`regular_paid_empstat')
    replace empstat = 3 if inlist(Q21,4,5,6) & lower(strtrim(`regular_paid_empstat')) == "yes"
    drop `regular_paid_empstat'

    * Members of producer cooperatives are self-employed in both jobs.
	* Code 12 also covers other unclassifiable workers. Apprentices and interns cannot be identified separately.
	replace empstat = 5 if Q21 == 12
	replace empstat = . if lstatus != 1
	label var empstat "Employment status during past week primary job 7 day recall"
	la de lblempstat 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat lblempstat
*</_empstat_>


*<_ocusec_>
	gen byte ocusec = .
	replace ocusec = 1  if inlist(Q25,1,2,5)
	replace ocusec = 3 if Q25 == 3
	replace ocusec = 2 if inlist(Q25,4,6,7,8,9,10,11)
	replace ocusec = . if lstatus != 1
	label var ocusec "Sector of activity primary job 7 day recall"
	la de lblocusec 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec lblocusec
*</_ocusec_>


*<_industry_orig_>
	* ---- industry_orig (string, 2020 variable name in uppercase)
gen industry_orig = ""
replace industry_orig = string(Q23B_DETAILS_ISIC_CODES, "%04.0f") if lstatus == 1 & !missing(Q23B_DETAILS_ISIC_CODES)
replace industry_orig = "" if lstatus != 1
replace industry_orig = "" if industry_orig == "0000"
label var industry_orig "Original survey industry code, main job 7 day recall"

*</_industry_orig_>


*<_industrycat_isic_>

/* Keep reported ISIC Rev. 4 classes where supported. A nonstandard class can
   still have a usable division for the broader industry groups. */
	gen industrycat_isic = string(Q23B_DETAILS_ISIC_CODES, "%04.0f")
	replace industrycat_isic = "" if industrycat_isic == "."
	replace industrycat_isic = "" if lstatus != 1
	* Leave the three unverified class codes missing in the international field.
	replace industrycat_isic = "" if inlist(industrycat_isic, "1319", "4989", "9111")
		* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	preserve 
	drop if missing(industrycat_isic)
	int_classif_universe, var(industrycat_isic) universe(ISIC)
    list industrycat_isic if _n <= 10
    count
	assert `r(N)' == 0
	restore 

	label var industrycat_isic "ISIC code of primary job 7 day recall"
*</_industrycat_isic_>


*<_industrycat10_>
	gen byte industrycat10 = floor(Q23B_DETAILS_ISIC_CODES/100)
	recode industrycat10 (1/3=1) (5/9 = 2) (10/33 = 3) (35/39 = 4) (41/43 = 5) (45/47 55/56 = 6) (49/53 58/63 = 7) (64/82 = 8) (84 = 9) (85/99 = 10)
	replace industrycat10 = . if lstatus != 1
	label var industrycat10 "1 digit industry classification, primary job 7 day recall"
	la de lblindustrycat10 1 "Agriculture" 2 "Mining" 3 "Manufacturing" 4 "Public utilities" 5 "Construction"  6 "Commerce" 7 "Transport and Communications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10 lblindustrycat10
*</_industrycat10_>


*<_industrycat4_>
	gen byte industrycat4 = industrycat10
	recode industrycat4 (1=1)(2 3 4 5 =2)(6 7 8 9=3)(10=4)
	label var industrycat4 "Broad Economic Activities classification, primary job 7 day recall"
	la de lblindustrycat4 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4 lblindustrycat4
*</_industrycat4_>


*<_occup_orig_>
* ---- occup_orig (string, 2020 variable name in uppercase)
gen occup_orig = ""
replace occup_orig = string(Q18B_DETAILS_TASCO_CODES, "%9.0f") if lstatus == 1 & !missing(Q18B_DETAILS_TASCO_CODES)
replace occup_orig = "" if lstatus != 1
label var occup_orig "Original occupation record primary job 7 day recall"

*</_occup_orig_>


*<_occup_isco_>

/* <_occup_isco_note>
	TASCO codes are equal at two digits to ISCO-88
	Note further, ISCO 88 has codes:
		- 5. Service Workers and Shop and Market Sales Workers
			- 51 – Personal and Protective Services Workers
			- 52 – Models, Salespersons and Demonstrators
	while TASCO has 
		- 5. SERVICE WORKERS AND SHOP SALES WORKERS
			- 51 PERSONAL SERVICE WORKERS
			- 52 PROTECTIVE SERVICE WORKERS
			- 53 SALESPERSONS, DEMONSTRATORS AND MODELS
	So 52 needs to be changed to 51, 53 to 52. All other cases are the same.
</_occup_isco_note> */

	gen occup_isco = string(Q18B_DETAILS_TASCO_CODES, "%04.0f")
	replace occup_isco = "" if lstatus != 1
	replace occup_isco = "" if occup_isco == "."
	replace occup_isco = substr(occup_isco, 1, 2)
	replace occup_isco = occup_isco + "00" if !missing(occup_isco)
	replace occup_isco = "5100" if occup_isco == "5200"
	replace occup_isco = "5200" if occup_isco == "5300"
	
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	preserve 
	drop if missing(occup_isco)
	int_classif_universe, var(occup_isco) universe(ISCO)
    list occup_isco if _n <= 10
    count
	assert `r(N)' == 0
	restore
	label var occup_isco "ISCO code of primary job 7 day recall"
*</_occup_isco_>


*<_occup_skill_>
	gen occup_skill = floor(Q18B_DETAILS_TASCO_CODES/1000)
	recode occup_skill (1/3 = 3) (4/8 = 2) (9 = 1) (0 = .)
	la de lblskill 1 "Low skill" 2 "Medium skill" 3 "High skill"
	replace occup_skill = . if lstatus != 1
	label values occup_skill lblskill
	label var occup_skill "Skill based on ISCO standard primary job 7 day recall"
*</_occup_skill_>


*<_occup_>
	gen occup = substr(occup_isco,1,1)
	destring occup, replace
	recode occup (0 = 10)
	label var occup "1 digit occupational classification, primary job 7 day recall"
	la de lbloccup 1 "Managers" 2 "Professionals" 3 "Technicians" 4 "Clerks" 5 "Service and market sales workers" 6 "Skilled agricultural" 7 "Craft workers" 8 "Machine operators" 9 "Elementary occupations" 10 "Armed forces"  99 "Others"
	label values occup lbloccup
*</_occup_>


*<_wage_no_compen_>
    * Assign cash wages or net income from the activity corresponding to the main job.
    * A valid net-income period distinguishes a reported zero from a skipped item.
    gen double wage_no_compen = Q43B_CASH if lstatus==1 & empstat==1 & Q43B_CASH>0 & Q33!=1
    replace wage_no_compen = Q44D_TSH if lstatus==1 & inlist(Q21,2,3,7) & !inlist(Q33,2,3,7) & inrange(Q44D_PERIOD,1,2)
    replace wage_no_compen = Q45D_TSH if lstatus==1 & inlist(Q21,4,5,6) & !inlist(Q33,4,5,6) & inrange(Q45D_PRIOD,1,2)
    * Following the 18 Dec review guidance, unpaid employee wages are missing.
    replace wage_no_compen = . if empstat == 2 & lstatus == 1
    label var wage_no_compen "Cash wage or net self-employment income, main job"
*</_wage_no_compen_>


*<_unitwage_>
    gen byte unitwage = 5 if empstat==1 & !missing(wage_no_compen)
    replace unitwage = cond(Q44D_PERIOD==1,2,5) if inlist(Q21,2,3,7) & !missing(wage_no_compen)
    replace unitwage = cond(Q45D_PRIOD==1,2,5) if inlist(Q21,4,5,6) & !missing(wage_no_compen)
    replace unitwage = . if empstat == 2
    label var unitwage "Reference period for main-job earnings"
    la de lblunitwage 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Bimonthly"  5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
    label values unitwage lblunitwage
*</_unitwage_>


*<_whours_>
	gen whours = Q40B_TOTAL
	replace whours = . if lstatus != 1
	label var whours "Hours of work in last week primary job 7 day recall"
*</_whours_>


*<_wmonths_>
	gen wmonths = .
	label var wmonths "Months of work in past 12 months primary job 7 day recall"
*</_wmonths_>


*<_wage_total_>
/* <_wage_total_note>
	Use gross wages when available and net wages only when gross wages are not available.
	This is done to make it easy to compare earnings in formal and informal sectors.
</_wage_total_note> */
	gen wage_total = .
	label var wage_total "Annualized total wage primary job 7 day recall"
*</_wage_total_>


*<_contract_>
	gen byte contract = 0
	replace contract = 1 if Q22A == 1
	replace contract = . if lstatus!=1
	label var contract "Employment has contract primary job 7 day recall"
	la de lblcontract 0 "Without contract" 1 "With contract"
	label values contract lblcontract
*</_contract_>


*<_healthins_>
	gen byte healthins = .
	label var healthins "Employment has health insurance primary job 7 day recall"
	la de lblhealthins 0 "Without health insurance" 1 "With health insurance"
	label values healthins lblhealthins
*</_healthins_>


*<_socialsec_>
	gen byte socialsec = 0
	replace socialsec = 1 if Q22I == 1
	replace socialsec = . if lstatus!=1
	
	label var socialsec "Employment has social security insurance primary job 7 day recall"
	la de lblsocialsec 1 "With social security" 0 "Without social secturity"
	label values socialsec lblsocialsec
*</_socialsec_>


*<_union_>
	gen byte union = 0
	replace union = 1 if Q22G == 1
	replace union = . if lstatus!=1
	
	label var union "Union membership at primary job 7 day recall"
	la de lblunion 0 "Not union member" 1 "Union member"
	label values union lblunion
*</_union_>


*<_firmsize_l_>
	gen byte firmsize_l = .
	replace firmsize_l = 1 if Q26E == 1
	replace firmsize_l = 5 if Q26E == 2
	replace firmsize_l = . if lstatus != 1
	label var firmsize_l "Firm size (lower bracket) primary job 7 day recall"
*</_firmsize_l_>


*<_firmsize_u_>
	gen byte firmsize_u= .
	replace firmsize_u = 4 if Q26E == 1
	replace firmsize_u = . if Q26E == 2
	replace firmsize_u = . if lstatus != 1
	label var firmsize_u "Firm size (upper bracket) primary job 7 day recall"
*</_firmsize_u_>

}


*----------8.3: 7 day reference secondary job------------------------------*
* Since labels are the same as main job, values are labelled using main job labels


{
    
*<_empstat_2_>
	gen byte empstat_2 = .
	replace empstat_2 = 1 if Q33 == 1
	replace empstat_2 = 2 if inlist(Q33,8,9,10,11)
	replace empstat_2 = 3 if Q33 == 2
	replace empstat_2 = 4 if inlist(Q33,3,4,5,6,7)
    * Keep the explicit non-agricultural status in Q33; the follow-up has conflicting responses.
    * For agricultural own-account activities only, identify employers using regular paid employees.
    * Decode the source Yes/No labels rather than assuming their numeric codes.
    tempvar regular_paid_empstat_2
    decode Q37D, gen(`regular_paid_empstat_2')
    replace empstat_2 = 3 if inlist(Q33,4,5,6) & lower(strtrim(`regular_paid_empstat_2')) == "yes"
    drop `regular_paid_empstat_2'
	* Code 12 also covers other unclassifiable workers. Apprentices and interns cannot be identified separately.
	replace empstat_2 = 5 if Q33 == 12
	replace empstat_2 = . if lstatus != 1
	label var empstat_2 "Employment status during past week secondary job 7 day recall"
	label values empstat_2 lblempstat
*</_empstat_2_>


*<_ocusec_2_>
	gen byte ocusec_2 = .
	replace ocusec_2 = 1  if inlist(Q36,1,2,5)
	replace ocusec_2 = 3 if Q36 == 3
	replace ocusec_2 = 2 if inlist(Q36,4,6,7,8,9,10,11)
	replace ocusec_2 = . if missing(empstat_2)
	label var ocusec_2 "Sector of activity secondary job 7 day recall"
	label values ocusec_2 lblocusec
*</_ocusec_2_>


*<_industry_orig_2_>
	* ---- industry_orig_2 (string, secondary job)
gen industry_orig_2 = ""
replace industry_orig_2 = string(Q35B_DETAILS_ISIC_CODES, "%04.0f") if !missing(empstat_2) & !missing(Q35B_DETAILS_ISIC_CODES)
replace industry_orig_2 = "" if missing(empstat_2)
label var industry_orig_2 "Original survey industry code, secondary job 7 day recall"

*</_industry_orig_2_>


*<_industrycat_isic_2_>
	gen industrycat_isic_2 = string(Q35B_DETAILS_ISIC_CODES, "%04.0f") if !missing(Q35B_DETAILS_ISIC_CODES)
	replace industrycat_isic_2 = "" if missing(empstat_2)	
	label var industrycat_isic_2 "ISIC code of secondary job 7 day recall"
*</_industrycat_isic_2_>


*<_industrycat10_2_>
	gen byte industrycat10_2 = floor(Q35B_DETAILS_ISIC_CODES/100)
	recode industrycat10_2 (1/3=1) (5/9 = 2) (10/33 = 3) (35/39 = 4) (41/43 = 5) (45/47 55/56 = 6) (49/53 58/63 = 7) (64/82 = 8) (84 = 9) (85/99 = 10)
	replace industrycat10_2 = . if missing(empstat_2)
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
* ---- occup_orig_2 (string, secondary job)
gen occup_orig_2 = ""
replace occup_orig_2 = string(Q30B_DETAILS_TASCO_CODES, "%9.0f") if !missing(empstat_2) & !missing(Q30B_DETAILS_TASCO_CODES)
replace occup_orig_2 = "" if missing(empstat_2)
label var occup_orig_2 "Original occupation record, secondary job 7 day recall"

*</_occup_orig_2_>


*<_occup_isco_2_>
	gen occup_isco_2 = string(Q30B_DETAILS_TASCO_CODES, "%04.0f") if !missing(Q30B_DETAILS_TASCO_CODES)
	replace occup_isco_2 = "" if missing(empstat_2)
	replace occup_isco_2 = substr(occup_isco_2, 1, 2)
	replace occup_isco_2 = occup_isco_2 + "00" if !missing(occup_isco_2)
	replace occup_isco_2 = "5100" if occup_isco_2 == "5200"
	replace occup_isco_2 = "5200" if occup_isco_2 == "5300"
	label var occup_isco_2 "ISCO code of secondary job 7 day recall"
*</_occup_isco_2_>


*<_occup_skill_2_>
	gen occup_skill_2 = floor(Q30B_DETAILS_TASCO_CODES/1000) if !missing(empstat_2)
	recode occup_skill_2 (1/3 = 3) (4/8 = 2) (9 = 1) (0 = .)
	la de lblskill2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2 lblskill2
	label var occup_skill_2 "Skill based on ISCO standard secondary job 7 day recall"
*</_occup_skill_2_>


*<_occup_2_>
	gen occup_2 = substr(occup_isco_2,1,1)
	destring occup_2, replace
	recode occup_2 (0 = 10)
	label var occup_2 "1 digit occupational classification secondary job 7 day recall"
	label values occup_2 lbloccup
*</_occup_2_>


*<_wage_no_compen_2_>
	gen double wage_no_compen_2 = .
    * No separately attributable secondary earnings; unpaid earnings also remain missing.
	label var wage_no_compen_2 "Last wage payment secondary job 7 day recall"
*</_wage_no_compen_2_>


*<_unitwage_2_>
	gen byte unitwage_2 = .
	label var unitwage_2 "Last wages' time unit secondary job 7 day recall"
	label values unitwage_2 lblunitwage
*</_unitwage_2_>


*<_whours_2_>
	gen whours_2 = Q40D_TOTAL if !missing(empstat_2)
    * Following the Dec 2026 review, cap combined reported hours at 180 by
    * reducing secondary hours only; preserve the main job and labor status.
    * The 22 Dec raw diagnostics found two totals above 180 (181 and 182);
    * three additional totals between 169 and 180 are retained as reported.
    * The 180 cutoff is a cleaning convention, not a feasible weekly total.
    * Guard against negative secondary hours if the main job exceeds the cap.
    count if !missing(whours, whours_2) & whours + whours_2 > 180 & whours <= 180
    replace whours_2 = 180 - whours if !missing(whours, whours_2) & ///
        whours + whours_2 > 180 & whours <= 180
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
	gen byte firmsize_l_2 = .
	replace firmsize_l_2 = 1 if Q37E == 1
	replace firmsize_l_2 = 5 if Q37E == 2
	replace firmsize_l_2 = . if missing(empstat_2)	
	label var firmsize_l_2 "Firm size (lower bracket) secondary job 7 day recall"
*</_firmsize_l_2_>


*<_firmsize_u_2_>
	gen byte firmsize_u_2 = .
	replace firmsize_u_2 = 4 if Q37E == 1
	replace firmsize_u_2 = . if Q37E == 2
	replace firmsize_u_2 = . if missing(empstat_2)	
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
	replace lstatus_year =  1 if (Q47A == 2) | (Q47A == 1 & inlist(Q47B,1,2))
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
	la de lblnlfreason_year 1 "Student" 2 "Housekeeper" 3 "Retired" 4 "Disable" 5 "Other"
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
	label var industrycat_isic_year "ISIC code of primary job 12 month recall"
*</_industrycat_isic_year_>

*<_industrycat10_year_>
	gen byte industrycat10_year = .
	label var industrycat10_year "1 digit industry classification, primary job 12 month recall"
	la de lblindustrycat10_year 1 "Agriculture" 2 "Mining" 3 "Manufacturing" 4 "Public utilities" 5 "Construction"  6 "Commerce" 7 "Transport and Communications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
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
	label var occup_isco_year "ISCO code of primary job 12 month recall"
*</_occup_isco_year_>


*<_occup_skill_year_>
	gen occup_skill_year = .
	la de lblskillyear 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_year lblskillyear
	label var occup_skill_year "Skill based on ISCO standard primary job 12 month recall"
*</_occup_skill_year_>


*<_occup_year_>
	gen byte occup_year = .
	label var occup_year "1 digit occupational classification, primary job 12 month recall"
	la de lbloccup_year 1 "Managers" 2 "Professionals" 3 "Technicians" 4 "Clerks" 5 "Service and market sales workers" 6 "Skilled agricultural" 7 "Craft workers" 8 "Machine operators" 9 "Elementary occupations" 10 "Armed forces"  99 "Others"
	label values occup_year lbloccup_year
*</_occup_year_>


*<_wage_no_compen_year_>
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
	gen byte firmsize_l_year = .
	label var firmsize_l_year "Firm size (lower bracket) primary job 12 month recall"
*</_firmsize_l_year_>


*<_firmsize_u_year_>
	gen byte firmsize_u_year = .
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


*<_occup_skill_2_year_>
	gen occup_skill_2_year = .
	la de lblskilly2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2_year lblskilly2
	label var occup_skill_2_year "Skill based on ISCO standard secondary job 12 month recall"
*</_occup_skill_2_year_>


*<_occup_2_year_>
	gen byte occup_2_year = .
	label var occup_2_year "1 digit occupational classification, secondary job 12 month recall"
	label values occup_2_year lbloccup_year
*</_occup_2_year_>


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
	gen byte firmsize_l_2_year = .
	label var firmsize_l_2_year "Firm size (lower bracket) secondary job 12 month recall"
*</_firmsize_l_2_year_>


*<_firmsize_u_2_year_>
	gen byte firmsize_u_2_year = .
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
	local lab_var "minlaborage lstatus nlfreason unempldur_l unempldur_u empstat ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year unitwage_year whours_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome"

	foreach v of local lab_var {
		cap confirm numeric variable `v'
		if _rc == 0 { // is indeed numeric
			replace `v'=. if ( age < minlaborage & !missing(age) )
		}
		else { // is not
			replace `v'= "" if ( age < minlaborage & !missing(age) )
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

foreach var of local kept_vars {
   capture assert missing(`var')
   if !_rc drop `var'
}

*</_% DELETE MISSING VARIABLES_>


*<_% COMPRESS_>

compress

*</_% COMPRESS_>


*<_% SAVE_>

save "`path_output'/`out_file'", replace

*</_% SAVE_>
