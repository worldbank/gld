* weights_util.do
* a lightweight util designed to check weight variables on a preloaded dataset.
cls
preserve

loc 	month = 1				// set to numerical 1-12 month

* Missing dict_v means V01. V02 status results are reported separately by framework.
capture confirm variable dict_v
local has_dict_v = _rc == 0
if `has_dict_v' {
	quietly count if !missing(dict_v) & !inlist(dict_v, 1, 2)
	if r(N) > 0 {
		display as error "dict_v contains values other than 1 or 2."
		restore
		exit 459
	}
	quietly count if dict_v == 2
	local has_v2 = r(N) > 0
	quietly count if missing(dict_v) | dict_v == 1
	local has_v1 = r(N) > 0
}
capture confirm variable icls_v
local has_icls_v = _rc == 0
if `has_icls_v' {
	capture confirm string variable icls_v
	if _rc == 0 {
		tempvar icls_v_code
		encode icls_v, generate(`icls_v_code')
		local icls_v_tabvar "`icls_v_code'"
	}
	else {
		local icls_v_tabvar "icls_v"
	}
}

*__________________ By wave ____ _____ _____ __ __ _

* Generate by-round weight variable 
gen 	wgt_rnd = wgt*4 		// only for in-round population
gen 	count = 1


* Weights by round
bysort 	month: sum wgt 

* Labor Force Partic + Population by Round 
foreach month in 1 4 7 10 {
di "For the `month' month"
* Labor Force Participation
if !`has_dict_v' {
	capture confirm variable lstatus
	if _rc == 0 {
		if `has_icls_v' {
			display as text "V01 legacy lstatus, tabulated by source icls_v."
			tab `icls_v_tabvar' lstatus [aw=wgt_] if age >= lb_mod_age & month == `month'
		}
		else {
			display as text "V01 legacy lstatus; icls_v is not recorded."
			tab lstatus [aw=wgt_] if age >= lb_mod_age & month == `month'
		}
	}
	else {
		display as error "V01 input has no lstatus variable."
	}
}
else {
	if `has_v2' {
		capture confirm variable lstatus_13
		if _rc == 0 {
			display as text "V02 ICLS-13 labor status."
			tab lstatus_13 [aw=wgt_] if dict_v == 2 & age >= lb_mod_age & month == `month'
		}
		else {
			display as error "lstatus_13 is unavailable; no ICLS-13 result."
		}
		capture confirm variable lstatus_19
		if _rc == 0 {
			display as text "V02 ICLS-19 labor status."
			tab lstatus_19 [aw=wgt_] if dict_v == 2 & age >= lb_mod_age & month == `month'
		}
		else {
			display as error "lstatus_19 is unavailable; no ICLS-19 result."
		}
	}
	if `has_v1' {
		capture confirm variable lstatus
		if _rc == 0 {
			if `has_icls_v' {
				display as text "V01 legacy lstatus, tabulated by source icls_v."
				tab `icls_v_tabvar' lstatus [aw=wgt_] if (missing(dict_v) | dict_v == 1) & age >= lb_mod_age & month == `month'
			}
			else {
				display as text "V01 legacy lstatus; icls_v is not recorded."
				tab lstatus [aw=wgt_] if (missing(dict_v) | dict_v == 1) & age >= lb_mod_age & month == `month'
			}
		}
		else {
			display as error "V01 input has no lstatus variable."
		}
	}
}

* Total Population 
sum 	count [aw=wgt_rnd] 	if month == `month'
svyset 	_n [pw=wgt_rnd] 
svy: 	total count 		if month == `month'	

* Working age Population 
sum 	count [aw=wgt_rnd] 	if month == `month' ///
							& age >= lb_mod_age
svyset 	_n [pw=wgt_rnd] 
svy: 	total count 		if month == `month'	///
							& age >= lb_mod_age

}


*__________________ Full Year ____ _____ _____ __ __ _
* Total working Population
** Using Junying's method 
sum 	count [aw=wgt]
di 		"the expanded population for the year is ~ `r(sum)'"


** Using Angelo's method 
svyset _n [pw=wgt] 
svy: total count 


** Working Age population
svyset _n [pw=wgt] 
svy: total count if age >= lb_mod_age


* Labor Force Participation
if !`has_dict_v' {
	capture confirm variable lstatus
	if _rc == 0 {
		if `has_icls_v' {
			display as text "V01 legacy lstatus, tabulated by source icls_v."
			tab `icls_v_tabvar' lstatus [aw=wgt] if age >= lb_mod_age
		}
		else {
			display as text "V01 legacy lstatus; icls_v is not recorded."
			tab lstatus [aw=wgt] if age >= lb_mod_age
		}
	}
	else {
		display as error "V01 input has no lstatus variable."
	}
}
else {
	if `has_v2' {
		capture confirm variable lstatus_13
		if _rc == 0 {
			display as text "V02 ICLS-13 labor status."
			tab lstatus_13 [aw=wgt] if dict_v == 2 & age >= lb_mod_age
		}
		else {
			display as error "lstatus_13 is unavailable; no ICLS-13 result."
		}
		capture confirm variable lstatus_19
		if _rc == 0 {
			display as text "V02 ICLS-19 labor status."
			tab lstatus_19 [aw=wgt] if dict_v == 2 & age >= lb_mod_age
		}
		else {
			display as error "lstatus_19 is unavailable; no ICLS-19 result."
		}
	}
	if `has_v1' {
		capture confirm variable lstatus
		if _rc == 0 {
			if `has_icls_v' {
				display as text "V01 legacy lstatus, tabulated by source icls_v."
				tab `icls_v_tabvar' lstatus [aw=wgt] if (missing(dict_v) | dict_v == 1) & age >= lb_mod_age
			}
			else {
				display as text "V01 legacy lstatus; icls_v is not recorded."
				tab lstatus [aw=wgt] if (missing(dict_v) | dict_v == 1) & age >= lb_mod_age
			}
		}
		else {
			display as error "V01 input has no lstatus variable."
		}
	}
}

restore

