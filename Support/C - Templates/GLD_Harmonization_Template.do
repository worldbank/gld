
/*%%=============================================================================================
	0: GLD Harmonization Preamble
==============================================================================================%%*/

/* -----------------------------------------------------------------------

<_Program name_>				[Name of your do file] </_Program name_>
<_Application_>					[Name of your software (STATA) and version] <_Application_>
<_Author(s)_>					World Bank Jobs Group (gld@worldbank.org) </_Author(s)_>
<_Date created_>				YYYY-MM-DD </_Date created_>

-------------------------------------------------------------------------

<_Country_>					[Country_Name (CCC)] </_Country_>
<_Survey Title_>				[SurveyName] </_Survey Title_>
<_Survey Year_>					[Year of start of the survey] </_Survey Year_>
<_Study ID_>					[Microdata Library ID if present] </_Study ID_>
<_Data collection from_>			[MM/YYYY] </_Data collection from_>
<_Data collection to_>				[MM/YYYY] </_Data collection to_>
<_Source of dataset_> 				[Source of data, e.g. NSO] </_Source of dataset_>
<_Sample size (HH)_> 				[#] </_Sample size (HH)_>
<_Sample size (IND)_> 				[#] </_Sample size (IND)_>
<_Sampling method_> 				[Brief description] </_Sampling method_>
<_Geographic coverage_> 			[To what level is data significant] </_Geographic coverage_>
<_Currency_> 					[Currency used for wages] </_Currency_>

-----------------------------------------------------------------------

<_ICLS Version_>				[Version of ICLS for Labor Questions] </_ICLS Version_>
<_ISCED Version_>				[Version of ISCED used for education] </_ISCED Version_>
<_ISCO Version_>				[Version of ISCO used for occupations] </_ISCO Version_>
<_OCCUP National_>				[National occupation classification used] </_OCCUP National_>
<_ISIC Version_>				[Version of ISIC used for industries] </_ISIC Version_>
<_INDUS National_>				[National industry classification used] </_INDUS National_>

-----------------------------------------------------------------------
<_Version Control_>

* Date: [YYYY-MM-DD] - [Description of changes]
* Date: [YYYY-MM-DD] - [Description of changes]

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
local server  "[Y:/GLD or Z:/GLD-Harmonization/123456_XY]"
local country "[CCC]"
local year    "[YYYY]"
local survey  "[SURV-NAME]"
local vermast "[V01]"
local veralt  "[V01]"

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

* All steps necessary to merge datasets (if several) to have all elements needed to produce
* harmonized output in a single file


/*%%=============================================================================================
	2: Survey & ID
==============================================================================================%%*/

{

*<_countrycode_>
	gen str4 countrycode = ""
	label var countrycode "Country code"
*</_countrycode_>


*<_survname_>
	gen survname = ""
	label var survname "Survey acronym"
*</_survname_>


*<_survey_>
	gen survey = ""
	label var survey "Survey type"
*</_survey_>

*<_dict_v_>
	gen byte dict_v = 2
	label var dict_v "GLD data dictionary version"
*</_dict_v_>


*<_icls_v_>
	gen icls_v = "ICLS-[##]"
	label var icls_v "ICLS version underlying questionnaire questions"
*</_icls_v_>


*<_isced_version_>
	* Use "isced_1997" or "isced_2011" according to the survey documentation.
	gen isced_version = ""
	label var isced_version "Version of ISCED used for educat_isced"
*</_isced_version_>


*<_isco_version_>
	gen isco_version = ""
	label var isco_version "Version of ISCO used"
*</_isco_version_>


*<_isic_version_>
	gen isic_version = ""
	label var isic_version "Version of ISIC used"
*</_isic_version_>


*<_year_>
	gen int year = .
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
	gen int_year = .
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
	egen hhid = concat( [Elements] )
	label var hhid "Household ID"
*</_hhid_>


*<_pid_>
	gen  pid = ""
	label var pid "Individual ID"
*</_pid_>


*<_weight_>
	gen weight = .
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
	gen psu = ""
	label var psu "Primary sampling units"
*</_psu_>


*<_ssu_>
	gen ssu = ""
	label var ssu "Secondary sampling units"
*</_ssu_>


*<_strata_>
	gen strata = ""
	label var strata "Strata"
*</_strata_>


*<_wave_>
	gen wave = ""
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
	gen byte urban = .
	label var urban "Location is urban"
	la de lblurban 1 "Urban" 0 "Rural"
	label values urban lblurban
*</_urban_>


*<_subnatid1_>
/* <_subnatid1_note>

	The variable is string and country-specific categorical. Numeric entries are coded in string format using the following naming convention: "1 – Hatay". That is, the variable itself is to be string, not a labelled numeric vector. 
	
	Example of entries would be "1 - Alaska",  "2 - Arkansas", ...

</_subnatid1_note> */
	gen str subnatid1 = ""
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
	gen str subnatidsurvey = ""
	label var subnatidsurvey "Administrative level at which survey is representative"
*</_subnatidsurvey_>


*<_subnatid1_prev_>
/* <_subnatid1_prev_note>

	subnatid1_prev is coded as missing unless the classification used for subnatid1 has changed since the previous survey.

</_subnatid1_prev_note> */
	gen subnatid1_prev = ""
	label var subnatid1_prev "Classification used for subnatid1 from previous survey"
*</_subnatid1_prev_>


*<_subnatid2_prev_>
	gen subnatid2_prev = ""
	label var subnatid2_prev "Classification used for subnatid2 from previous survey"
*</_subnatid2_prev_>


*<_subnatid3_prev_>
	gen subnatid3_prev = ""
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
	gen hsize = .
	label var hsize "Household size"
*</_hsize_>


*<_age_>
	gen age = .
	label var age "Individual age"
*</_age_>


*<_male_>
	gen male = .
	label var male "Sex - Ind is male"
	la de lblmale 1 "Male" 0 "Female"
	label values male lblmale
*</_male_>


*<_relationharm_>
	gen relationharm = .
	label var relationharm "Relationship to the head of household - Harmonized"
	la de lblrelationharm  1 "Head of household" 2 "Spouse" 3 "Children" 4 "Parents" 5 "Other relatives" 6 "Non-relatives"
	label values relationharm  lblrelationharm
*</_relationharm_>


*<_relationcs_>
	gen relationcs = .
	label var relationcs "Relationship to the head of household - Country original"
*</_relationcs_>


*<_marital_>
	gen byte marital = .
	label var marital "Marital status"
	la de lblmarital 1 "Married" 2 "Never Married" 3 "Living together" 4 "Divorced/Separated" 5 "Widowed"
	label values marital lblmarital
*</_marital_>


*<_eye_dsablty_>
	gen eye_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all"
	label values eye_dsablty dsablty
	label var eye_dsablty "Disability related to eyesight"
*</_eye_dsablty_>


*<_hear_dsablty_>
	gen hear_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values hear_dsablty dsablty
	label var hear_dsablty "Disability related to hearing"
*</_hear_dsablty_>


*<_walk_dsablty_>
	gen walk_dsablty = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values walk_dsablty dsablty
	label var walk_dsablty "Disability related to walking or climbing stairs"
*</_walk_dsablty_>


*<_conc_dsord_>
	gen conc_dsord = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values conc_dsord dsablty
	label var conc_dsord "Disability related to concentration or remembering"
*</_conc_dsord_>


*<_slfcre_dsablty_>
	gen slfcre_dsablty  = .
	label define dsablty 1 "No – no difficulty" 2 "Yes – some difficulty" 3 "Yes – a lot of difficulty" 4 "Cannot do at all", replace
	label values slfcre_dsablty dsablty
	label var slfcre_dsablty "Disability related to selfcare"
*</_slfcre_dsablty_>


*<_comm_dsablty_>
	gen comm_dsablty = .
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
	gen migrated_mod_age = .
	label var migrated_mod_age "Migration module application age"
*</_migrated_mod_age_>


*<_migrated_ref_time_>
	gen migrated_ref_time = .
	label var migrated_ref_time "Reference time applied to migration questions (in years)"
*</_migrated_ref_time_>


*<_migrated_binary_>
	gen migrated_binary = .
	label de lblmigrated_binary 0 "No" 1 "Yes"
	label values migrated_binary lblmigrated_binary
	label var migrated_binary "Individual has migrated"
*</_migrated_binary_>


*<_migrated_years_>
	gen migrated_years = .
	replace migrated_years = . if migrated_binary != 1
	label var migrated_years "Years since latest migration"
*</_migrated_years_>


*<_migrated_from_urban_>
	gen migrated_from_urban = .
	replace migrated_from_urban = . if migrated_binary != 1
	label de lblmigrated_from_urban 0 "Rural" 1 "Urban"
	label values migrated_from_urban lblmigrated_from_urban
	label var migrated_from_urban "Migrated from area"
*</_migrated_from_urban_>


*<_migrated_from_cat_>
	gen migrated_from_cat = .
	replace migrated_from_cat = . if migrated_binary != 1
	label de lblmigrated_from_cat 1 "From same admin3 area" 2 "From same admin2 area" 3 "From same admin1 area" 4 "From other admin1 area" 5 "From other country" 6 "Within country, admin unknown" 7 "Wholly unknown"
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
	replace migrated_from_country = "" if migrated_binary != 1
	label var migrated_from_country "Country of origin (ISO three-letter code) or reported region"
*</_migrated_from_country_>


*<_migrated_reason_>
	gen migrated_reason = .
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

Education module is only asked to those XX and older.

</_ed_mod_age_note> */

	gen byte ed_mod_age = .
	label var ed_mod_age "Education module application age"

*</_ed_mod_age_>

*<_school_>
	gen byte school = .
	label var school "Attending school"
	la de lblschool 0 "No" 1 "Yes"
	label values school  lblschool
*</_school_>


*<_literacy_>
	gen byte literacy = .
	label var literacy "Individual can read & write"
	la de lblliteracy 0 "No" 1 "Yes"
	label values literacy lblliteracy
*</_literacy_>


*<_educy_>
	gen byte educy = .
	label var educy "Years of education"
*</_educy_>


*<_educat7_>
	gen byte educat7 = .
	label var educat7 "Level of education (7 categories)"
	la de lbleducat7 1 "No education" 2 "Primary incomplete" 3 "Primary complete" 4 "Secondary incomplete" 5 "Secondary complete" 6 "Higher than secondary but not university" 7 "University incomplete or complete"
	label values educat7 lbleducat7
*</_educat7_>


*<_educat5_>
	gen byte educat5 = educat7
	recode educat5 (4 = 3) (5 = 4) (6 7 = 5)
	label var educat5 "Level of education (5 categories)"
	la de lbleducat5 1 "No education" 2 "Primary incomplete"  3 "Primary complete but secondary incomplete" 4 "Secondary complete" 5 "Some tertiary/post-secondary"
	label values educat5 lbleducat5
*</_educat5_>


*<_educat4_>
	gen byte educat4 = educat7
	recode educat4 (2 3 4 = 2) (5 = 3) (6 7 = 4)
	label var educat4 "Level of education (4 categories)"
	la de lbleducat4 1 "No education" 2 "Primary" 3 "Secondary" 4 "Post-secondary"
	label values educat4 lbleducat4
*</_educat4_>


*<_educat_orig_>
	gen educat_orig = ""
	label var educat_orig "Original survey education code"
*</_educat_orig_>


*<_educat_isced_>
	gen educat_isced = .
	label var educat_isced "ISCED standardised level of education"
*</_educat_isced_>

*<_educat_ilo_>
	* Use educat_orig or all relevant original survey responses, as for educat7.
	* Do not recode educat7, educat5, educat4 or educat_isced.
	* Use 9 for explicit unknown, refused or not-stated responses, not for skips or missing data.
	gen byte educat_ilo = .
	label var educat_ilo "ILOSTAT broad education attainment level"
	la de lbleducat_ilo 0 "Less than basic" 1 "Basic" 2 "Intermediate" 3 "Advanced" 9 "Level not stated or unknown"
	label values educat_ilo lbleducat_ilo
*</_educat_ilo_>


*----------6.1: Education cleanup------------------------------*

*<_% Correction min age_>

** Drop info for cases under the age for which questions to be asked (do not need a variable for this)
local ed_vars "school literacy educy educat7 educat5 educat4 educat_orig educat_isced educat_ilo"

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
	gen vocational = .
	label de lblvocational 0 "No" 1 "Yes"
	label var vocational "Ever received vocational training"
	label values vocational lblvocational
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
	label var vocational_field_orig "Original field of training information"
*</_vocational_field_orig_>


*<_vocational_financed_>
	gen vocational_financed = .
	label de lblvocational_financed 1 "Employer" 2 "Government" 3 "Mixed Employer/Government" 4 "Own funds" 5 "Other"
	label var vocational_financed "How training was financed"
	label values vocational_financed lblvocational_financed
*</_vocational_financed_>

}


/*%%=============================================================================================
	8: Labour
==============================================================================================%%*/


*<_minlaborage_>
	gen byte minlaborage = .
	label var minlaborage "Labor module application age"
*</_minlaborage_>


*----------8.1: 7 day reference overall------------------------------*

{
*<_lstatus_13_>
	gen byte lstatus_13 = .
	replace lstatus_13 = . if age < minlaborage
	label var lstatus_13 "Labor status (ICLS-13), last 7 days"
	la de lbllstatus 1 "Employed" 2 "Unemployed" 3 "Outside the labour force"
	label values lstatus_13 lbllstatus
*</_lstatus_13_>


*<_lstatus_19_>
	gen byte lstatus_19 = .
	replace lstatus_19 = . if age < minlaborage
	label var lstatus_19 "Labor status (ICLS-19), last 7 days"
	label values lstatus_19 lbllstatus
*</_lstatus_19_>


*<_potential_lf_>
	gen byte potential_lf = .
	replace potential_lf = . if age < minlaborage & !missing(age)
	replace potential_lf = . if lstatus_13 != 3 & lstatus_19 != 3
	label var potential_lf "Potential labour force status, last 7 days"
	la de lblpotential_lf 0 "No" 1 "Yes"
	label values potential_lf lblpotential_lf
*</_potential_lf_>


*<_underemployment_>
	gen byte underemployment = .
	replace underemployment = . if age < minlaborage & !missing(age)
	replace underemployment = . if lstatus_13 != 1 & lstatus_19 != 1
	label var underemployment "Underemployment status, last 7 days"
	la de lblunderemployment 0 "No" 1 "Yes"
	label values underemployment lblunderemployment
*</_underemployment_>


*<_nlfreason_>
	gen byte nlfreason = .
	replace nlfreason = . if lstatus_13 != 3 & lstatus_19 != 3
	label var nlfreason "Reason not in the labor force, last 7 days"
	la de lblnlfreason 1 "Student" 2 "Household or care responsibilities" 3 "Retired" 4 "Disabled" 5 "Other" 9 "Unknown or not reported"
	label values nlfreason lblnlfreason
*</_nlfreason_>


*<_unempldur_l_>
	gen double unempldur_l = .
	replace unempldur_l = . if lstatus_13 != 2 & lstatus_19 != 2
	label var unempldur_l "Unemployment duration (months), lower bracket, 7-day recall"
*</_unempldur_l_>


*<_unempldur_u_>
	gen double unempldur_u = .
	replace unempldur_u = . if lstatus_13 != 2 & lstatus_19 != 2
	label var unempldur_u "Unemployment duration (months), upper bracket, 7-day recall"
*</_unempldur_u_>
}


*----------8.2: 7 day reference main job------------------------------*


{
* ICLS-13 governs job-field eligibility. Do not clear job details because lstatus_19 differs.
*<_empstat_>
/* <_empstat_note>
    Example only: adapt the source questions and codes to the survey.
    main_farm = 1 confirms the person's main job was farming this week.
    farm_use = 3 or 4 means mostly or entirely for the household's own consumption.
    skipped_main = 1 confirms the ICLS-19 exclusion caused the main-job skip.
    A "No" to market farming, item nonresponse or other own-use work (e.g. building
    one's own house) never suffices. Do not use for secondary jobs or ICLS-19 results.
    Code reported details first; use the examples below only for skipped items.
</_empstat_note> */
	* local farm_proxy "lstatus_13 == 1 & inlist(lstatus_19, 2, 3) & main_farm == 1 & inlist(farm_use, 3, 4) & skipped_main == 1"
	gen byte empstat = .
	replace empstat = . if lstatus_13 != 1
	* replace empstat = 4 if `farm_proxy' & missing(empstat)
	label var empstat "Employment status, primary job, 7-day recall"
	la de lblempstat 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat lblempstat
*</_empstat_>


*<_empstat_icse18_1d_>
	gen byte empstat_icse18_1d = .
	replace empstat_icse18_1d = . if lstatus_13 != 1
	* replace empstat_icse18_1d = 2 if `farm_proxy' & missing(empstat_icse18_1d)
	label var empstat_icse18_1d "ICSE-18-A broad group, primary job 7-day recall"
	la de lblempstat_icse18_1d 1 "Employers" 2 "Independent workers without employees" 3 "Dependent contractors" 4 "Employees" 5 "Contributing family workers"
	label values empstat_icse18_1d lblempstat_icse18_1d
*</_empstat_icse18_1d_>


*<_empstat_icse18_2d_>
	gen byte empstat_icse18_2d = .
	replace empstat_icse18_2d = . if lstatus_13 != 1
	* No detailed proxy: broad group 2 does not establish category 22.
	label var empstat_icse18_2d "ICSE-18-A detailed category, primary job 7-day recall"
	la de lblempstat_icse18_2d 11 "Employers in corporations" 12 "Employers in household market enterprises" 21 "Owner-operators of corporations without employees" 22 "Own-account workers in household market enterprises without employees" 30 "Dependent contractors" 41 "Permanent employees" 42 "Fixed-term employees" 43 "Short-term and casual employees" 44 "Paid apprentices, trainees and interns" 51 "Contributing family workers"
	label values empstat_icse18_2d lblempstat_icse18_2d
*</_empstat_icse18_2d_>


*<_workloc_>
	gen byte workloc = .
	replace workloc = . if lstatus_13 != 1
	label var workloc "Workplace location, primary job 7-day recall"
	la de lblworkloc 1 "Employer's or own business premises" 2 "Own home" 3 "Client's premises" 4 "Farm or outdoor worksite" 5 "Mobile or no fixed workplace" 6 "Other location" 7 "Multiple locations, no main location" 9 "Unknown or not reported"
	label values workloc lblworkloc
*</_workloc_>


*<_job_tenure_l_>
	gen double job_tenure_l = .
	replace job_tenure_l = . if lstatus_13 != 1
	label var job_tenure_l "Job tenure lower limit (months), primary job 7-day recall"
*</_job_tenure_l_>


*<_job_tenure_u_>
	gen double job_tenure_u = .
	replace job_tenure_u = . if lstatus_13 != 1
	label var job_tenure_u "Job tenure upper limit (months), primary job 7-day recall"
*</_job_tenure_u_>


*<_ocusec_>
	gen byte ocusec = .
	replace ocusec = . if lstatus_13 != 1
	* replace ocusec = 2 if `farm_proxy' & missing(ocusec)
	label var ocusec "Sector of activity primary job 7 day recall"
	la de lblocusec 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec lblocusec
*</_ocusec_>


*<_industry_orig_>
	gen industry_orig = ""
	replace industry_orig = "" if lstatus_13 != 1
	label var industry_orig "Original survey industry code, main job 7 day recall"
*</_industry_orig_>


*<_industrycat_isic_>
	* Keep a section letter alone. Otherwise store four digits, e.g. division 01 as "0100".
	gen str4 industrycat_isic = ""
	replace industrycat_isic = "" if lstatus_13 != 1
	* replace industrycat_isic = "0100" if `farm_proxy' & isic_version == "isic_4" & missing(industrycat_isic)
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
	gen byte industrycat10 = .
	replace industrycat10 = . if lstatus_13 != 1
	* replace industrycat10 = 1 if `farm_proxy' & missing(industrycat10)
	label var industrycat10 "1 digit industry classification, primary job 7 day recall"
	la de lblindustrycat10 1 "Agriculture, hunting, fishing, etc." 2 "Mining" 3 "Manufacturing" 4 "Public utility services" 5 "Construction" 6 "Commerce" 7 "Transport and Communications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10 lblindustrycat10
*</_industrycat10_>


*<_industrycat4_>
	* The own-consumption agriculture proxy carries through from industrycat10 as 1.
	gen byte industrycat4 = industrycat10
	replace industrycat4 = . if lstatus_13 != 1
	recode industrycat4 (1 = 1) (2 3 4 5 = 2) (6 7 8 9 = 3) (10 = 4)
	label var industrycat4 "Broad Economic Activities classification, primary job 7 day recall"
	la de lblindustrycat4 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4 lblindustrycat4
*</_industrycat4_>


*<_occup_orig_>
	gen occup_orig = ""
	replace occup_orig = "" if lstatus_13 != 1
	label var occup_orig "Original occupation record primary job 7 day recall"
*</_occup_orig_>


*<_occup_isco_>
	* Append zeros on the right to reach four digits, e.g. sub-major group 63 as "6300".
	gen str4 occup_isco = ""
	replace occup_isco = "" if lstatus_13 != 1
	* replace occup_isco = "6300" if `farm_proxy' & isco_version == "isco_2008" & missing(occup_isco)
	* Check that no errors --> using our universe check function, count should be 0 (no obs wrong)
	* https://github.com/worldbank/gld/tree/main/Support/Z%20-%20GLD%20Ecosystem%20Tools/ISIC%20ISCO%20universe%20check
	preserve 
	*drop if missing(occup_isco)
	*int_classif_universe, var(occup_isco) universe(ISCO)
	count
	*list
	*assert `r(N)' == 0
	restore

	label var occup_isco "ISCO code of primary job 7 day recall"
*</_occup_isco_>


*<_occup_>
	gen byte occup = .
	replace occup = . if lstatus_13 != 1
	* replace occup = 6 if `farm_proxy' & missing(occup)
	label var occup "1 digit occupational classification, primary job 7 day recall"
	la de lbloccup 1 "Managers" 2 "Professionals" 3 "Technicians and associate professionals" 4 "Clerical support workers" 5 "Service and sales workers" 6 "Skilled agricultural, forestry and fishery workers" 7 "Craft and related trades workers" 8 "Plant and machine operators, and assemblers" 9 "Elementary occupations" 10 "Armed forces occupations" 99 "Other/unspecified"
	label values occup lbloccup
*</_occup_>


*<_occup_skill_>
	* The own-consumption agriculture proxy (occup = 6) implies medium skill (2).
	gen occup_skill = .
	replace occup_skill = . if lstatus_13 != 1
	replace occup_skill = 3 if inrange(occup, 1, 3)
	replace occup_skill = 2 if inrange(occup, 4, 8)
	replace occup_skill = 1 if occup == 9
	la de lblskill 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill lblskill
	label var occup_skill "Skill based on ISCO standard primary job 7 day recall"
*</_occup_skill_>


*<_wage_no_compen_>
	gen double wage_no_compen = .
	replace wage_no_compen = . if lstatus_13 != 1
	label var wage_no_compen "Last wage payment primary job 7 day recall"
*</_wage_no_compen_>


*<_unitwage_>

/* <_unitwage_note>
	Unitwage refers to the unit used to record wage_no_compen, *not* the unit of
	general wage payment. For example, PHL LFS asks about wage periodicity, then
	asks for basic daily pay. The value of that pay would be wage_no_compen,
	while unitwage is code 1 ("Daily") for all, regardless of the periodicity.
</_unitwage_note> */

	gen byte unitwage = .
	replace unitwage = . if lstatus_13 != 1
	replace unitwage = . if mi(wage_no_compen)
	label var unitwage "Last wages' time unit primary job 7 day recall"
	la de lblunitwage 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Twice monthly" 5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
	label values unitwage lblunitwage
*</_unitwage_>


*<_whours_act_>
	gen double whours_act = .
	replace whours_act = . if lstatus_13 != 1
	label var whours_act "Actual hours worked primary job 7 day recall"
*</_whours_act_>


*<_whours_usu_>
	gen double whours_usu = .
	replace whours_usu = . if lstatus_13 != 1
	label var whours_usu "Usual weekly hours primary job 7 day recall"
*</_whours_usu_>


*<_wmonths_>
	gen wmonths = .
	replace wmonths = . if lstatus_13 != 1
	label var wmonths "Months of work in past 12 months primary job 7 day recall"
*</_wmonths_>


*<_wage_total_>
/* <_wage_total_note>

	Use gross wages when available and net wages only when gross wages are not available.
	This is done to make it easy to compare earnings in formal and informal sectors.

</_wage_total_note> */
	gen wage_total = .
	replace wage_total = . if lstatus_13 != 1
	label var wage_total "Annualized total wage primary job 7 day recall"
*</_wage_total_>


*<_contract_>
	gen byte contract = .
	replace contract = . if lstatus_13 != 1
	label var contract "Employment has contract primary job 7 day recall"
	la de lblcontract 0 "Without contract" 1 "With contract"
	label values contract lblcontract
*</_contract_>


*<_healthins_>
	gen byte healthins = .
	replace healthins = . if lstatus_13 != 1
	label var healthins "Employment has health insurance primary job 7 day recall"
	la de lblhealthins 0 "Without health insurance" 1 "With health insurance"
	label values healthins lblhealthins
*</_healthins_>


*<_socialsec_>
	gen byte socialsec = .
	replace socialsec = . if lstatus_13 != 1
	label var socialsec "Employment has social security insurance primary job 7 day recall"
	la de lblsocialsec 1 "With social security" 0 "Without social security"
	label values socialsec lblsocialsec
*</_socialsec_>


*<_union_>
	gen byte union = .
	replace union = . if lstatus_13 != 1
	label var union "Union membership at primary job 7 day recall"
	la de lblunion 0 "Not union member" 1 "Union member"
	label values union lblunion
*</_union_>


*<_firmsize_l_>
	gen firmsize_l = .
	replace firmsize_l = . if lstatus_13 != 1
	label var firmsize_l "Firm size (lower bracket) primary job 7 day recall"
*</_firmsize_l_>


*<_firmsize_u_>
	gen firmsize_u = .
	replace firmsize_u = . if lstatus_13 != 1
	label var firmsize_u "Firm size (upper bracket) primary job 7 day recall"
*</_firmsize_u_>

}


*----------8.3: 7 day reference secondary job------------------------------*
* Since labels are the same as main job, values are labelled using main job labels


{
*<_empstat_2_>
	gen byte empstat_2 = .
	replace empstat_2 = . if lstatus_13 != 1
	label var empstat_2 "Employment status, secondary job, 7-day recall"
	label values empstat_2 lblempstat
*</_empstat_2_>


*<_empstat_icse18_1d_2_>
	gen byte empstat_icse18_1d_2 = .
	replace empstat_icse18_1d_2 = . if lstatus_13 != 1
	label var empstat_icse18_1d_2 "ICSE-18-A broad group, secondary job 7-day recall"
	label values empstat_icse18_1d_2 lblempstat_icse18_1d
*</_empstat_icse18_1d_2_>


*<_empstat_icse18_2d_2_>
	gen byte empstat_icse18_2d_2 = .
	replace empstat_icse18_2d_2 = . if lstatus_13 != 1
	label var empstat_icse18_2d_2 "ICSE-18-A detailed category, secondary job 7-day recall"
	label values empstat_icse18_2d_2 lblempstat_icse18_2d
*</_empstat_icse18_2d_2_>


*<_workloc_2_>
	gen byte workloc_2 = .
	replace workloc_2 = . if lstatus_13 != 1
	label var workloc_2 "Workplace location, secondary job 7-day recall"
	label values workloc_2 lblworkloc
*</_workloc_2_>


*<_job_tenure_l_2_>
	gen double job_tenure_l_2 = .
	replace job_tenure_l_2 = . if lstatus_13 != 1
	label var job_tenure_l_2 "Job tenure lower limit (months), secondary job 7-day recall"
*</_job_tenure_l_2_>


*<_job_tenure_u_2_>
	gen double job_tenure_u_2 = .
	replace job_tenure_u_2 = . if lstatus_13 != 1
	label var job_tenure_u_2 "Job tenure upper limit (months), secondary job 7-day recall"
*</_job_tenure_u_2_>


*<_ocusec_2_>
	gen byte ocusec_2 = .
	replace ocusec_2 = . if lstatus_13 != 1
	label var ocusec_2 "Sector of activity secondary job 7 day recall"
	label values ocusec_2 lblocusec
*</_ocusec_2_>


*<_industry_orig_2_>
	gen industry_orig_2 = ""
	replace industry_orig_2 = "" if lstatus_13 != 1
	label var industry_orig_2 "Original survey industry code, secondary job 7 day recall"
*</_industry_orig_2_>


*<_industrycat_isic_2_>
	* Use the second job's own data (division 01 as "0100"), never the main-job proxy.
	gen str4 industrycat_isic_2 = ""
	replace industrycat_isic_2 = "" if lstatus_13 != 1
	label var industrycat_isic_2 "ISIC code of secondary job 7 day recall"
*</_industrycat_isic_2_>


*<_industrycat10_2_>
	gen byte industrycat10_2 = .
	replace industrycat10_2 = . if lstatus_13 != 1
	label var industrycat10_2 "1 digit industry classification, secondary job 7 day recall"
	label values industrycat10_2 lblindustrycat10
*</_industrycat10_2_>


*<_industrycat4_2_>
	gen byte industrycat4_2 = industrycat10_2
	replace industrycat4_2 = . if lstatus_13 != 1
	recode industrycat4_2 (1 = 1) (2 3 4 5 = 2) (6 7 8 9 = 3) (10 = 4)
	label var industrycat4_2 "Broad Economic Activities classification, secondary job 7 day recall"
	label values industrycat4_2 lblindustrycat4
*</_industrycat4_2_>


*<_occup_orig_2_>
	gen occup_orig_2 = ""
	replace occup_orig_2 = "" if lstatus_13 != 1
	label var occup_orig_2 "Original occupation record secondary job 7 day recall"
*</_occup_orig_2_>


*<_occup_isco_2_>
	* Use the second job's own data (sub-major group 63 as "6300"), never the main-job proxy.
	gen str4 occup_isco_2 = ""
	replace occup_isco_2 = "" if lstatus_13 != 1
	label var occup_isco_2 "ISCO code of secondary job 7 day recall"
*</_occup_isco_2_>


*<_occup_2_>
	gen byte occup_2 = .
	replace occup_2 = . if lstatus_13 != 1
	label var occup_2 "1 digit occupational classification secondary job 7 day recall"
	label values occup_2 lbloccup
*</_occup_2_>


*<_occup_skill_2_>
	gen occup_skill_2 = .
	replace occup_skill_2 = . if lstatus_13 != 1
	replace occup_skill_2 = 3 if inrange(occup_2, 1, 3)
	replace occup_skill_2 = 2 if inrange(occup_2, 4, 8)
	replace occup_skill_2 = 1 if occup_2 == 9
	la de lblskill2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2 lblskill2
	label var occup_skill_2 "Skill based on ISCO standard secondary job 7 day recall"
*</_occup_skill_2_>


*<_wage_no_compen_2_>
	gen double wage_no_compen_2 = .
	replace wage_no_compen_2 = . if lstatus_13 != 1
	label var wage_no_compen_2 "Last wage payment secondary job 7 day recall"
*</_wage_no_compen_2_>


*<_unitwage_2_>
	gen byte unitwage_2 = .
	replace unitwage_2 = . if lstatus_13 != 1
	label var unitwage_2 "Last wages' time unit secondary job 7 day recall"
	label values unitwage_2 lblunitwage
*</_unitwage_2_>


*<_whours_act_2_>
	gen double whours_act_2 = .
	replace whours_act_2 = . if lstatus_13 != 1
	label var whours_act_2 "Actual hours worked secondary job 7 day recall"
*</_whours_act_2_>


*<_whours_usu_2_>
	gen double whours_usu_2 = .
	replace whours_usu_2 = . if lstatus_13 != 1
	label var whours_usu_2 "Usual weekly hours secondary job 7 day recall"
*</_whours_usu_2_>


*<_wmonths_2_>
	gen wmonths_2 = .
	replace wmonths_2 = . if lstatus_13 != 1
	label var wmonths_2 "Months of work in past 12 months secondary job 7 day recall"
*</_wmonths_2_>


*<_wage_total_2_>
	gen wage_total_2 = .
	replace wage_total_2 = . if lstatus_13 != 1
	label var wage_total_2 "Annualized total wage secondary job 7 day recall"
*</_wage_total_2_>


*<_firmsize_l_2_>
	gen firmsize_l_2 = .
	replace firmsize_l_2 = . if lstatus_13 != 1
	label var firmsize_l_2 "Firm size (lower bracket) secondary job 7 day recall"
*</_firmsize_l_2_>


*<_firmsize_u_2_>
	gen firmsize_u_2 = .
	replace firmsize_u_2 = . if lstatus_13 != 1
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
	label var t_wage_others "Annualized wage in all but primary and secondary jobs (7-day recall)"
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

*<_lstatus_13_year_>
	gen byte lstatus_13_year = .
	replace lstatus_13_year = . if age < minlaborage & !missing(age)
	label var lstatus_13_year "Labor status (ICLS-13), last 12 months"
	la de lbllstatus_year 1 "Employed" 2 "Unemployed" 3 "Outside the labour force"
	label values lstatus_13_year lbllstatus_year
*</_lstatus_13_year_>


*<_lstatus_19_year_>
	gen byte lstatus_19_year = .
	replace lstatus_19_year = . if age < minlaborage & !missing(age)
	label var lstatus_19_year "Labor status (ICLS-19), last 12 months"
	label values lstatus_19_year lbllstatus_year
*</_lstatus_19_year_>

*<_potential_lf_year_>
	gen byte potential_lf_year = .
	replace potential_lf_year = . if age < minlaborage & !missing(age)
	replace potential_lf_year = . if lstatus_13_year != 3 & lstatus_19_year != 3
	label var potential_lf_year "Potential labour force status, last 12 months"
	la de lblpotential_lf_year 0 "No" 1 "Yes"
	label values potential_lf_year lblpotential_lf_year
*</_potential_lf_year_>


*<_underemployment_year_>
	gen byte underemployment_year = .
	replace underemployment_year = . if age < minlaborage & !missing(age)
	replace underemployment_year = . if lstatus_13_year != 1 & lstatus_19_year != 1
	label var underemployment_year "Underemployment status, last 12 months"
	la de lblunderemployment_year 0 "No" 1 "Yes"
	label values underemployment_year lblunderemployment_year
*</_underemployment_year_>


*<_nlfreason_year_>
	gen byte nlfreason_year = .
	replace nlfreason_year = . if lstatus_13_year != 3 & lstatus_19_year != 3
	label var nlfreason_year "Reason not in the labor force, last 12 months"
	la de lblnlfreason_year 1 "Student" 2 "Household or care responsibilities" 3 "Retired" 4 "Disabled" 5 "Other" 9 "Unknown or not reported"
	label values nlfreason_year lblnlfreason_year
*</_nlfreason_year_>


*<_unempldur_l_year_>
	gen double unempldur_l_year = .
	replace unempldur_l_year = . if lstatus_13_year != 2 & lstatus_19_year != 2
	label var unempldur_l_year "Unemployment duration (months), lower bracket, 12-month recall"
*</_unempldur_l_year_>


*<_unempldur_u_year_>
	gen double unempldur_u_year = .
	replace unempldur_u_year = . if lstatus_13_year != 2 & lstatus_19_year != 2
	label var unempldur_u_year "Unemployment duration (months), upper bracket, 12-month recall"
*</_unempldur_u_year_>

}

*----------8.7: 12 month reference main job------------------------------*

{

*<_empstat_year_>
/* <_empstat_year_note>
    Apply the own-consumption agriculture example only if the annual questions
    independently confirm the main farming job, its purpose and the ICLS-19 skip.
    Never carry the weekly proxy into annual fields or apply it to other own-use work.
</_empstat_year_note> */
	* local farm_proxy_year "lstatus_13_year == 1 & inlist(lstatus_19_year, 2, 3) & main_farm_year == 1 & inlist(farm_use_year, 3, 4) & skipped_main_year == 1"
	gen byte empstat_year = .
	replace empstat_year = . if lstatus_13_year != 1
	* replace empstat_year = 4 if `farm_proxy_year' & missing(empstat_year)
	label var empstat_year "Employment status, primary job, 12-month recall"
	la de lblempstat_year 1 "Paid employee" 2 "Non-paid employee" 3 "Employer" 4 "Self-employed" 5 "Other, workers not classifiable by status"
	label values empstat_year lblempstat_year
*</_empstat_year_>


*<_empstat_icse18_1d_year_>
	gen byte empstat_icse18_1d_year = .
	replace empstat_icse18_1d_year = . if lstatus_13_year != 1
	* replace empstat_icse18_1d_year = 2 if `farm_proxy_year' & missing(empstat_icse18_1d_year)
	label var empstat_icse18_1d_year "ICSE-18-A broad group, primary job 12-month recall"
	label values empstat_icse18_1d_year lblempstat_icse18_1d
*</_empstat_icse18_1d_year_>


*<_empstat_icse18_2d_year_>
	gen byte empstat_icse18_2d_year = .
	replace empstat_icse18_2d_year = . if lstatus_13_year != 1
	* No detailed proxy: broad group 2 does not establish category 22.
	label var empstat_icse18_2d_year "ICSE-18-A detailed category, primary job 12-month recall"
	label values empstat_icse18_2d_year lblempstat_icse18_2d
*</_empstat_icse18_2d_year_>


*<_workloc_year_>
	gen byte workloc_year = .
	replace workloc_year = . if lstatus_13_year != 1
	label var workloc_year "Workplace location, primary job 12-month recall"
	label values workloc_year lblworkloc
*</_workloc_year_>


*<_job_tenure_l_year_>
	gen double job_tenure_l_year = .
	replace job_tenure_l_year = . if lstatus_13_year != 1
	label var job_tenure_l_year "Job tenure lower limit (months), primary job 12-month recall"
*</_job_tenure_l_year_>


*<_job_tenure_u_year_>
	gen double job_tenure_u_year = .
	replace job_tenure_u_year = . if lstatus_13_year != 1
	label var job_tenure_u_year "Job tenure upper limit (months), primary job 12-month recall"
*</_job_tenure_u_year_>

*<_ocusec_year_>
	gen byte ocusec_year = .
	replace ocusec_year = . if lstatus_13_year != 1
	* replace ocusec_year = 2 if `farm_proxy_year' & missing(ocusec_year)
	label var ocusec_year "Sector of activity primary job 12 month recall"
	la de lblocusec_year 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec_year lblocusec_year
*</_ocusec_year_>

*<_industry_orig_year_>
	gen industry_orig_year = ""
	replace industry_orig_year = "" if lstatus_13_year != 1
	label var industry_orig_year "Original industry record main job 12 month recall"
*</_industry_orig_year_>


*<_industrycat_isic_year_>
	* Same format as industrycat_isic: division 01 as "0100".
	gen str4 industrycat_isic_year = ""
	replace industrycat_isic_year = "" if lstatus_13_year != 1
	* replace industrycat_isic_year = "0100" if `farm_proxy_year' & isic_version == "isic_4" & missing(industrycat_isic_year)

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
	replace industrycat10_year = . if lstatus_13_year != 1
	* replace industrycat10_year = 1 if `farm_proxy_year' & missing(industrycat10_year)
	label var industrycat10_year "1 digit industry classification, primary job 12 month recall"
	la de lblindustrycat10_year 1 "Agriculture, hunting, fishing, etc." 2 "Mining" 3 "Manufacturing" 4 "Public utility services" 5 "Construction" 6 "Commerce" 7 "Transport and Communications" 8 "Financial and Business Services" 9 "Public Administration" 10 "Other Services, Unspecified"
	label values industrycat10_year lblindustrycat10_year
*</_industrycat10_year_>


*<_industrycat4_year_>
	* The own-consumption agriculture proxy carries through from industrycat10_year as 1.
	gen byte industrycat4_year = industrycat10_year
	replace industrycat4_year = . if lstatus_13_year != 1
	recode industrycat4_year (1 = 1) (2 3 4 5 = 2) (6 7 8 9 = 3) (10 = 4)
	label var industrycat4_year "Broad Economic Activities classification, primary job 12 month recall"
	la de lblindustrycat4_year 1 "Agriculture" 2 "Industry" 3 "Services" 4 "Other"
	label values industrycat4_year lblindustrycat4_year
*</_industrycat4_year_>


*<_occup_orig_year_>
	gen occup_orig_year = ""
	replace occup_orig_year = "" if lstatus_13_year != 1
	label var occup_orig_year "Original occupation record primary job 12 month recall"
*</_occup_orig_year_>


*<_occup_isco_year_>
	* Same format as occup_isco: sub-major group 63 as "6300".
	gen str4 occup_isco_year = ""
	replace occup_isco_year = "" if lstatus_13_year != 1
	* replace occup_isco_year = "6300" if `farm_proxy_year' & isco_version == "isco_2008" & missing(occup_isco_year)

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
	replace occup_year = . if lstatus_13_year != 1
	* replace occup_year = 6 if `farm_proxy_year' & missing(occup_year)
	label var occup_year "1 digit occupational classification, primary job 12 month recall"
	la de lbloccup_year 1 "Managers" 2 "Professionals" 3 "Technicians and associate professionals" 4 "Clerical support workers" 5 "Service and sales workers" 6 "Skilled agricultural, forestry and fishery workers" 7 "Craft and related trades workers" 8 "Plant and machine operators, and assemblers" 9 "Elementary occupations" 10 "Armed forces occupations" 99 "Other/unspecified"
	label values occup_year lbloccup_year
*</_occup_year_>


*<_occup_skill_year_>
	* The own-consumption agriculture proxy (occup_year = 6) implies medium skill (2).
	gen occup_skill_year = .
	replace occup_skill_year = . if lstatus_13_year != 1
	replace occup_skill_year = 3 if inrange(occup_year, 1, 3)
	replace occup_skill_year = 2 if inrange(occup_year, 4, 8)
	replace occup_skill_year = 1 if occup_year == 9
	la de lblskillyear 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_year lblskillyear
	label var occup_skill_year "Skill based on ISCO standard primary job 12 month recall"
*</_occup_skill_year_>


*<_wage_no_compen_year_> --- this var has the same name as other and when quoted in the keep and order codes is repeated.
	gen double wage_no_compen_year = .
	replace wage_no_compen_year = . if lstatus_13_year != 1
	label var wage_no_compen_year "Last wage payment primary job 12 month recall"
*</_wage_no_compen_year_>


*<_unitwage_year_>
	gen byte unitwage_year = .
	replace unitwage_year = . if lstatus_13_year != 1
	label var unitwage_year "Last wages' time unit primary job 12 month recall"
	la de lblunitwage_year 1 "Daily" 2 "Weekly" 3 "Every two weeks" 4 "Twice monthly" 5 "Monthly" 6 "Trimester" 7 "Biannual" 8 "Annually" 9 "Hourly" 10 "Other"
	label values unitwage_year lblunitwage_year
*</_unitwage_year_>


*<_whours_act_year_>
	gen double whours_act_year = .
	replace whours_act_year = . if lstatus_13_year != 1
	label var whours_act_year "Actual hours worked primary job 12 month recall"
*</_whours_act_year_>


*<_whours_usu_year_>
	gen double whours_usu_year = .
	replace whours_usu_year = . if lstatus_13_year != 1
	label var whours_usu_year "Usual weekly hours primary job 12 month recall"
*</_whours_usu_year_>


*<_wmonths_year_>
	gen wmonths_year = .
	replace wmonths_year = . if lstatus_13_year != 1
	label var wmonths_year "Months of work in past 12 months primary job 12 month recall"
*</_wmonths_year_>


*<_wage_total_year_>
	gen wage_total_year = .
	replace wage_total_year = . if lstatus_13_year != 1
	label var wage_total_year "Annualized total wage primary job 12 month recall"
*</_wage_total_year_>


*<_contract_year_>
	gen byte contract_year = .
	replace contract_year = . if lstatus_13_year != 1
	label var contract_year "Employment has contract primary job 12 month recall"
	la de lblcontract_year 0 "Without contract" 1 "With contract"
	label values contract_year lblcontract_year
*</_contract_year_>


*<_healthins_year_>
	gen byte healthins_year = .
	replace healthins_year = . if lstatus_13_year != 1
	label var healthins_year "Employment has health insurance primary job 12 month recall"
	la de lblhealthins_year 0 "Without health insurance" 1 "With health insurance"
	label values healthins_year lblhealthins_year
*</_healthins_year_>


*<_socialsec_year_>
	gen byte socialsec_year = .
	replace socialsec_year = . if lstatus_13_year != 1
	label var socialsec_year "Employment has social security insurance primary job 12 month recall"
	la de lblsocialsec_year 1 "With social security" 0 "Without social security"
	label values socialsec_year lblsocialsec_year
*</_socialsec_year_>


*<_union_year_>
	gen byte union_year = .
	replace union_year = . if lstatus_13_year != 1
	label var union_year "Union membership at primary job 12 month recall"
	la de lblunion_year 0 "Not union member" 1 "Union member"
	label values union_year lblunion_year
*</_union_year_>


*<_firmsize_l_year_>
	gen firmsize_l_year = .
	replace firmsize_l_year = . if lstatus_13_year != 1
	label var firmsize_l_year "Firm size (lower bracket) primary job 12 month recall"
*</_firmsize_l_year_>


*<_firmsize_u_year_>
	gen firmsize_u_year = .
	replace firmsize_u_year = . if lstatus_13_year != 1
	label var firmsize_u_year "Firm size (upper bracket) primary job 12 month recall"
*</_firmsize_u_year_>

}


*----------8.8: 12 month reference secondary job------------------------------*

{

*<_empstat_2_year_>
	gen byte empstat_2_year = .
	replace empstat_2_year = . if lstatus_13_year != 1
	label var empstat_2_year "Employment status, secondary job, 12-month recall"
	label values empstat_2_year lblempstat_year
*</_empstat_2_year_>


*<_empstat_icse18_1d_2_year_>
	gen byte empstat_icse18_1d_2_year = .
	replace empstat_icse18_1d_2_year = . if lstatus_13_year != 1
	label var empstat_icse18_1d_2_year "ICSE-18-A broad group, secondary job 12-month recall"
	label values empstat_icse18_1d_2_year lblempstat_icse18_1d
*</_empstat_icse18_1d_2_year_>


*<_empstat_icse18_2d_2_year_>
	gen byte empstat_icse18_2d_2_year = .
	replace empstat_icse18_2d_2_year = . if lstatus_13_year != 1
	label var empstat_icse18_2d_2_year "ICSE-18-A detailed category, secondary job 12-month recall"
	label values empstat_icse18_2d_2_year lblempstat_icse18_2d
*</_empstat_icse18_2d_2_year_>


*<_workloc_2_year_>
	gen byte workloc_2_year = .
	replace workloc_2_year = . if lstatus_13_year != 1
	label var workloc_2_year "Workplace location, secondary job 12-month recall"
	label values workloc_2_year lblworkloc
*</_workloc_2_year_>


*<_job_tenure_l_2_year_>
	gen double job_tenure_l_2_year = .
	replace job_tenure_l_2_year = . if lstatus_13_year != 1
	label var job_tenure_l_2_year "Job tenure lower limit (months), secondary job 12-month recall"
*</_job_tenure_l_2_year_>


*<_job_tenure_u_2_year_>
	gen double job_tenure_u_2_year = .
	replace job_tenure_u_2_year = . if lstatus_13_year != 1
	label var job_tenure_u_2_year "Job tenure upper limit (months), secondary job 12-month recall"
*</_job_tenure_u_2_year_>


*<_ocusec_2_year_>
	gen byte ocusec_2_year = .
	replace ocusec_2_year = . if lstatus_13_year != 1
	label var ocusec_2_year "Sector of activity secondary job 12 month recall"
	la de lblocusec_2_year 1 "Public Sector, Central Government, Army" 2 "Private, NGO" 3 "State owned" 4 "Public or State-owned, but cannot distinguish"
	label values ocusec_2_year lblocusec_2_year
*</_ocusec_2_year_>


*<_industry_orig_2_year_>
	gen industry_orig_2_year = ""
	replace industry_orig_2_year = "" if lstatus_13_year != 1
	label var industry_orig_2_year "Original survey industry code, secondary job 12 month recall"
*</_industry_orig_2_year_>


*<_industrycat_isic_2_year_>
	* Use the annual second job's own data (division 01 as "0100"), never the main-job proxy.
	gen str4 industrycat_isic_2_year = ""
	replace industrycat_isic_2_year = "" if lstatus_13_year != 1
	label var industrycat_isic_2_year "ISIC code of secondary job 12 month recall"
*</_industrycat_isic_2_year_>


*<_industrycat10_2_year_>
	gen byte industrycat10_2_year = .
	replace industrycat10_2_year = . if lstatus_13_year != 1
	label var industrycat10_2_year "1 digit industry classification, secondary job 12 month recall"
	label values industrycat10_2_year lblindustrycat10_year
*</_industrycat10_2_year_>


*<_industrycat4_2_year_>
	gen byte industrycat4_2_year = industrycat10_2_year
	replace industrycat4_2_year = . if lstatus_13_year != 1
	recode industrycat4_2_year (1 = 1) (2 3 4 5 = 2) (6 7 8 9 = 3) (10 = 4)
	label var industrycat4_2_year "Broad Economic Activities classification, secondary job 12 month recall"
	label values industrycat4_2_year lblindustrycat4_year
*</_industrycat4_2_year_>


*<_occup_orig_2_year_>
	gen occup_orig_2_year = ""
	replace occup_orig_2_year = "" if lstatus_13_year != 1
	label var occup_orig_2_year "Original occupation record secondary job 12 month recall"
*</_occup_orig_2_year_>


*<_occup_isco_2_year_>
	* Use the annual second job's own data (sub-major group 63 as "6300"), never the main-job proxy.
	gen str4 occup_isco_2_year = ""
	replace occup_isco_2_year = "" if lstatus_13_year != 1
	label var occup_isco_2_year "ISCO code of secondary job 12 month recall"
*</_occup_isco_2_year_>


*<_occup_2_year_>
	gen byte occup_2_year = .
	replace occup_2_year = . if lstatus_13_year != 1
	label var occup_2_year "1 digit occupational classification, secondary job 12 month recall"
	label values occup_2_year lbloccup_year
*</_occup_2_year_>


*<_occup_skill_2_year_>
	gen occup_skill_2_year = .
	replace occup_skill_2_year = . if lstatus_13_year != 1
	replace occup_skill_2_year = 3 if inrange(occup_2_year, 1, 3)
	replace occup_skill_2_year = 2 if inrange(occup_2_year, 4, 8)
	replace occup_skill_2_year = 1 if occup_2_year == 9
	la de lblskilly2 1 "Low skill" 2 "Medium skill" 3 "High skill"
	label values occup_skill_2_year lblskilly2
	label var occup_skill_2_year "Skill based on ISCO standard secondary job 12 month recall"
*</_occup_skill_2_year_>


*<_wage_no_compen_2_year_>
	gen double wage_no_compen_2_year = .
	replace wage_no_compen_2_year = . if lstatus_13_year != 1
	label var wage_no_compen_2_year "Last wage payment secondary job 12 month recall"
*</_wage_no_compen_2_year_>


*<_unitwage_2_year_>
	gen byte unitwage_2_year = .
	replace unitwage_2_year = . if lstatus_13_year != 1
	label var unitwage_2_year "Last wages' time unit secondary job 12 month recall"
	label values unitwage_2_year lblunitwage_year
*</_unitwage_2_year_>


*<_whours_act_2_year_>
	gen double whours_act_2_year = .
	replace whours_act_2_year = . if lstatus_13_year != 1
	label var whours_act_2_year "Actual hours worked secondary job 12 month recall"
*</_whours_act_2_year_>


*<_whours_usu_2_year_>
	gen double whours_usu_2_year = .
	replace whours_usu_2_year = . if lstatus_13_year != 1
	label var whours_usu_2_year "Usual weekly hours secondary job 12 month recall"
*</_whours_usu_2_year_>


*<_wmonths_2_year_>
	gen wmonths_2_year = .
	replace wmonths_2_year = . if lstatus_13_year != 1
	label var wmonths_2_year "Months of work in past 12 months secondary job 12 month recall"
*</_wmonths_2_year_>


*<_wage_total_2_year_>
	gen wage_total_2_year = .
	replace wage_total_2_year = . if lstatus_13_year != 1
	label var wage_total_2_year "Annualized total wage secondary job 12 month recall"
*</_wage_total_2_year_>

*<_firmsize_l_2_year_>
	gen firmsize_l_2_year = .
	replace firmsize_l_2_year = . if lstatus_13_year != 1
	label var firmsize_l_2_year "Firm size (lower bracket) secondary job 12 month recall"
*</_firmsize_l_2_year_>


*<_firmsize_u_2_year_>
	gen firmsize_u_2_year = .
	replace firmsize_u_2_year = . if lstatus_13_year != 1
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
	label var t_hours_total_year "Annualized hours worked in all jobs 12 month recall"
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
	local lab_vars "minlaborage lstatus_13 lstatus_19 potential_lf underemployment nlfreason unempldur_l unempldur_u empstat empstat_icse18_1d empstat_icse18_2d workloc job_tenure_l job_tenure_u ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours_act whours_usu wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 empstat_icse18_1d_2 empstat_icse18_2d_2 workloc_2 job_tenure_l_2 job_tenure_u_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_act_2 whours_usu_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_13_year lstatus_19_year potential_lf_year underemployment_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year empstat_icse18_1d_year empstat_icse18_2d_year workloc_year job_tenure_l_year job_tenure_u_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year wage_no_compen_year unitwage_year whours_act_year whours_usu_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year empstat_icse18_1d_2_year empstat_icse18_2d_2_year workloc_2_year job_tenure_l_2_year job_tenure_u_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_act_2_year whours_usu_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome"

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

	keep countrycode survname survey dict_v icls_v isced_version isco_version isic_version year vermast veralt harmonization int_year int_month hhid pid weight weight_m weight_q psu ssu strata wave panel visit_no urban subnatid1 subnatid2 subnatid3 subnatidsurvey subnatid1_prev subnatid2_prev subnatid3_prev gaul_adm1_code gaul_adm2_code gaul_adm3_code hsize age male relationharm relationcs marital eye_dsablty hear_dsablty walk_dsablty conc_dsord slfcre_dsablty comm_dsablty migrated_mod_age migrated_ref_time migrated_binary migrated_years migrated_from_urban migrated_from_cat migrated_from_code migrated_from_country migrated_reason ed_mod_age school literacy educy educat7 educat5 educat4 educat_orig educat_isced educat_ilo vocational vocational_type vocational_length_l vocational_length_u vocational_field_orig vocational_financed minlaborage lstatus_13 lstatus_19 potential_lf underemployment nlfreason unempldur_l unempldur_u empstat empstat_icse18_1d empstat_icse18_2d workloc job_tenure_l job_tenure_u ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours_act whours_usu wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 empstat_icse18_1d_2 empstat_icse18_2d_2 workloc_2 job_tenure_l_2 job_tenure_u_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_act_2 whours_usu_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_13_year lstatus_19_year potential_lf_year underemployment_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year empstat_icse18_1d_year empstat_icse18_2d_year workloc_year job_tenure_l_year job_tenure_u_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year wage_no_compen_year unitwage_year whours_act_year whours_usu_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year empstat_icse18_1d_2_year empstat_icse18_2d_2_year workloc_2_year job_tenure_l_2_year job_tenure_u_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_act_2_year whours_usu_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome

*</_% KEEP VARIABLES - ALL_>

*<_% ORDER VARIABLES_>

	order countrycode survname survey dict_v icls_v isced_version isco_version isic_version year vermast veralt harmonization int_year int_month hhid pid weight weight_m weight_q psu ssu strata wave panel visit_no urban subnatid1 subnatid2 subnatid3 subnatidsurvey subnatid1_prev subnatid2_prev subnatid3_prev gaul_adm1_code gaul_adm2_code gaul_adm3_code hsize age male relationharm relationcs marital eye_dsablty hear_dsablty walk_dsablty conc_dsord slfcre_dsablty comm_dsablty migrated_mod_age migrated_ref_time migrated_binary migrated_years migrated_from_urban migrated_from_cat migrated_from_code migrated_from_country migrated_reason ed_mod_age school literacy educy educat7 educat5 educat4 educat_orig educat_isced educat_ilo vocational vocational_type vocational_length_l vocational_length_u vocational_field_orig vocational_financed minlaborage lstatus_13 lstatus_19 potential_lf underemployment nlfreason unempldur_l unempldur_u empstat empstat_icse18_1d empstat_icse18_2d workloc job_tenure_l job_tenure_u ocusec industry_orig industrycat_isic industrycat10 industrycat4 occup_orig occup_isco occup_skill occup wage_no_compen unitwage whours_act whours_usu wmonths wage_total contract healthins socialsec union firmsize_l firmsize_u empstat_2 empstat_icse18_1d_2 empstat_icse18_2d_2 workloc_2 job_tenure_l_2 job_tenure_u_2 ocusec_2 industry_orig_2 industrycat_isic_2 industrycat10_2 industrycat4_2 occup_orig_2 occup_isco_2 occup_skill_2 occup_2 wage_no_compen_2 unitwage_2 whours_act_2 whours_usu_2 wmonths_2 wage_total_2 firmsize_l_2 firmsize_u_2 t_hours_others t_wage_nocompen_others t_wage_others t_hours_total t_wage_nocompen_total t_wage_total lstatus_13_year lstatus_19_year potential_lf_year underemployment_year nlfreason_year unempldur_l_year unempldur_u_year empstat_year empstat_icse18_1d_year empstat_icse18_2d_year workloc_year job_tenure_l_year job_tenure_u_year ocusec_year industry_orig_year industrycat_isic_year industrycat10_year industrycat4_year occup_orig_year occup_isco_year occup_skill_year occup_year wage_no_compen_year unitwage_year whours_act_year whours_usu_year wmonths_year wage_total_year contract_year healthins_year socialsec_year union_year firmsize_l_year firmsize_u_year empstat_2_year empstat_icse18_1d_2_year empstat_icse18_2d_2_year workloc_2_year job_tenure_l_2_year job_tenure_u_2_year ocusec_2_year industry_orig_2_year industrycat_isic_2_year industrycat10_2_year industrycat4_2_year occup_orig_2_year occup_isco_2_year occup_skill_2_year occup_2_year wage_no_compen_2_year unitwage_2_year whours_act_2_year whours_usu_2_year wmonths_2_year wage_total_2_year firmsize_l_2_year firmsize_u_2_year t_hours_others_year t_wage_nocompen_others_year t_wage_others_year t_hours_total_year t_wage_nocompen_total_year t_wage_total_year njobs t_hours_annual linc_nc laborincome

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
