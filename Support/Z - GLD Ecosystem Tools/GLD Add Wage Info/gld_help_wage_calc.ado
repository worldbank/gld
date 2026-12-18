
* Start program
program define gld_help_wage_calc, rclass

* LOGIC: This code does the coding of the wage. We have three options, both can be present or not
*        thus we have 2^3 options (8). We differentiate year vs week (y/w), hourly vs month (h/m),
*        and wage worker vs all (w/a). It can be thus:
*			% Option W-M-W: 7 day recall / monthly wage / wage workers
*			% Option W-M-A: 7 day recall / monthly wage / wage workers
*			% Option W-H-W: 7 day recall / monthly wage / wage workers
*			% Option W-H-A: 7 day recall / monthly wage / wage workers
*			% Option Y-M-W: 7 day recall / monthly wage / wage workers
*			% Option Y-M-A: 7 day recall / monthly wage / wage workers
*			% Option Y-H-W: 7 day recall / monthly wage / wage workers
*			% Option Y-H-A: 7 day recall / monthly wage / wage workers

	* Define version, syntax
    version 18.0
    syntax [, YEAR HOUR ALL STATUS(varname) EMPSTAT(varname) WAGE(varname) UNITWAGE(varname) HOURS(varname)]

	local statusvar "lstatus"
	local empstatvar "empstat"
	local wagevar "wage_no_compen"
	local unitwagevar "unitwage"
	local hoursvar "whours"
	if "`year'" != "" {
		local statusvar "lstatus_year"
		local empstatvar "empstat_year"
		local wagevar "wage_no_compen_year"
		local unitwagevar "unitwage_year"
		local hoursvar "whours_year"
	}
	if "`status'" != "" local statusvar "`status'"
	if "`empstat'" != "" local empstatvar "`empstat'"
	if "`wage'" != "" local wagevar "`wage'"
	if "`unitwage'" != "" local unitwagevar "`unitwage'"
	if "`hours'" != "" local hoursvar "`hours'"

	* Do everything quietly as we want this to happen in the background
	quietly {

		* If year empty --> 7D
		if "`year'" == "" {

			* If hour empty --> Monthly
			if "`hour'" == "" {

				* If all empty --> Wage workers
				if "`all'" == "" {

					* Option W-M-W
					gen month_wage = .
					replace month_wage = `wagevar'*4.333 if `unitwagevar' == 2 // (weekly)
					replace month_wage = `wagevar'*2.167 if `unitwagevar' == 3 // (every two weeks)
					replace month_wage = `wagevar'*2     if `unitwagevar' == 4 // (bi-monthly)
					replace month_wage = `wagevar'	      if `unitwagevar' == 5 // (monthly)
					replace month_wage = `wagevar'/3     if `unitwagevar' == 6 // (Trimester)
					replace month_wage = `wagevar'/6     if `unitwagevar' == 7 // (Biannual)
					replace month_wage = `wagevar'/12    if `unitwagevar' == 8 // (Annual)

					* Hourly we multiply by the weekly hours, then 4.333 to take the week to month
					replace month_wage = `wagevar'*`hoursvar'*4.333 if `unitwagevar' == 9 // (Hourly wage)

					* Daily, we assume 5 days of labour. Not because of a strict weokweek but that too,
					* moslty the idea of daily workers potentially not being able to obtain work every day
					replace month_wage = `wagevar'*5*4.33 if `unitwagevar' == 1 // (daily)

					replace month_wage = . if `empstatvar' != 1 // Clean up
					label variable month_wage "Employee monthly wage - 7D"

				} // Close wage workers

				* If all present --> All workers
				if "`all'" != "" {

					* Option W-M-A
					gen month_wage = .
					replace month_wage = `wagevar'*4.333 if `unitwagevar' == 2 // (weekly)
					replace month_wage = `wagevar'*2.167 if `unitwagevar' == 3 // (every two weeks)
					replace month_wage = `wagevar'*2     if `unitwagevar' == 4 // (bi-monthly)
					replace month_wage = `wagevar'	      if `unitwagevar' == 5 // (monthly)
					replace month_wage = `wagevar'/3     if `unitwagevar' == 6 // (Trimester)
					replace month_wage = `wagevar'/6     if `unitwagevar' == 7 // (Biannual)
					replace month_wage = `wagevar'/12    if `unitwagevar' == 8 // (Annual)

					* Hourly we multiply by the weekly hours, then 4.333 to take the week to month
					replace month_wage = `wagevar'*`hoursvar'*4.333 if `unitwagevar' == 9 // (Hourly wage)

					* Daily, we assume 5 days of labour. Not because of a strict weokweek but that too,
					* moslty the idea of daily workers potentially not being able to obtain work every day
					replace month_wage = `wagevar'*5*4.33 if `unitwagevar' == 1 // (daily)

					replace month_wage = . if `statusvar' != 1 // Clean up
					label variable month_wage "Employed monthly wage - 7D"

				} // Close all workers

			} // Close monthly

			* If hour present --> Hourly
			if "`hour'" != "" {

				* If all empty --> Wage workers
				if "`all'" == "" {

					* Option W-H-W
					gen helper_wkwg = .
					replace helper_wkwg = `wagevar'*7    if `unitwagevar' == 1 // (daily)
					replace helper_wkwg = `wagevar'      if `unitwagevar' == 2 // (weekly)
					replace helper_wkwg = `wagevar'/2    if `unitwagevar' == 3 // (every two weeks)
					replace helper_wkwg = `wagevar'/2.17 if `unitwagevar' == 4 // (bi-monthly)
					replace helper_wkwg = `wagevar'/4.33 if `unitwagevar' == 5 // (monthly)
					replace helper_wkwg = `wagevar'/13   if `unitwagevar' == 6 // (Trimester)
					replace helper_wkwg = `wagevar'/26   if `unitwagevar' == 7 // (Biannual)
					replace helper_wkwg = `wagevar'/52   if `unitwagevar' == 8 // (Annual)

					gen hour_wage = .
					replace hour_wage = helper_wkwg / `hoursvar' if `hoursvar' > 0
					replace hour_wage = `wagevar' if `unitwagevar' == 9 // (Hourly wage)
					replace hour_wage = . if `empstatvar' != 1 // Clean up if centred on employees
					label variable hour_wage "Employee hourly wage - 7D"
					drop helper_wkwg

				} // Close wage workers

				* If all present --> All workers
				if "`all'" != "" {

					* Option W-H-A
					gen helper_wkwg =.
					replace helper_wkwg = `wagevar'*7    if `unitwagevar' == 1 // (daily)
					replace helper_wkwg = `wagevar'      if `unitwagevar' == 2 // (weekly)
					replace helper_wkwg = `wagevar'/2    if `unitwagevar' == 3 // (every two weeks)
					replace helper_wkwg = `wagevar'/2.17 if `unitwagevar' == 4 // (bi-monthly)
					replace helper_wkwg = `wagevar'/4.33 if `unitwagevar' == 5 // (monthly)
					replace helper_wkwg = `wagevar'/13   if `unitwagevar' == 6 // (Trimester)
					replace helper_wkwg = `wagevar'/26   if `unitwagevar' == 7 // (Biannual)
					replace helper_wkwg = `wagevar'/52   if `unitwagevar' == 8 // (Annual)

					gen hour_wage = .
					replace hour_wage = helper_wkwg / `hoursvar' if `hoursvar' > 0
					replace hour_wage = `wagevar' if `unitwagevar' == 9 // (Hourly wage)
					replace hour_wage = . if `statusvar' != 1 // Clean up if centred on employees
					label variable hour_wage "Employed hourly wage - 7D"
					drop helper_wkwg

				} // Close all workers

			} // Close hourly

		} // Close calculate for 7 day period

		* If year present --> 12M
		if "`year'" != "" {

			* If hour empty --> Monthly
			if "`hour'" == "" {

				* If all empty --> Wage workers
				if "`all'" == "" {

					* Option Y-M-W
					gen month_wage_year = .
					replace month_wage_year = `wagevar'*4.333 if `unitwagevar' == 2 // (weekly)
					replace month_wage_year = `wagevar'*2.167 if `unitwagevar' == 3 // (every two weeks)
					replace month_wage_year = `wagevar'*2     if `unitwagevar' == 4 // (bi-monthly)
					replace month_wage_year = `wagevar'	      if `unitwagevar' == 5 // (monthly)
					replace month_wage_year = `wagevar'/3     if `unitwagevar' == 6 // (Trimester)
					replace month_wage_year = `wagevar'/6     if `unitwagevar' == 7 // (Biannual)
					replace month_wage_year = `wagevar'/12    if `unitwagevar' == 8 // (Annual)

					* Hourly we multiply by the weekly hours, then 4.333 to take the week to month
					replace month_wage_year = `wagevar'*`hoursvar'*4.333 if `unitwagevar' == 9 // (Hourly wage)

					* Daily, we assume 5 days of labour. Not because of a strict weokweek but that too,
					* moslty the idea of daily workers potentially not being able to obtain work every day
					replace month_wage_year = `wagevar'*5*4.33 if `unitwagevar' == 1 // (daily)

					replace month_wage_year = . if `empstatvar' != 1 // Clean up
					label variable month_wage_year "Employee monthly wage - 12M"

				} // Close wage workers

				* If all present --> All workers
				if "`all'" != "" {

					* Option Y-M-A
					gen month_wage_year = .
					replace month_wage_year = `wagevar'*4.333 if `unitwagevar' == 2 // (weekly)
					replace month_wage_year = `wagevar'*2.167 if `unitwagevar' == 3 // (every two weeks)
					replace month_wage_year = `wagevar'*2     if `unitwagevar' == 4 // (bi-monthly)
					replace month_wage_year = `wagevar'	      if `unitwagevar' == 5 // (monthly)
					replace month_wage_year = `wagevar'/3     if `unitwagevar' == 6 // (Trimester)
					replace month_wage_year = `wagevar'/6     if `unitwagevar' == 7 // (Biannual)
					replace month_wage_year = `wagevar'/12    if `unitwagevar' == 8 // (Annual)

					* Hourly we multiply by the weekly hours, then 4.333 to take the week to month
					replace month_wage_year = `wagevar'*`hoursvar'*4.333 if `unitwagevar' == 9 // (Hourly wage)

					* Daily, we assume 5 days of labour. Not because of a strict weokweek but that too,
					* moslty the idea of daily workers potentially not being able to obtain work every day
					replace month_wage_year = `wagevar'*5*4.33 if `unitwagevar' == 1 // (daily)

					replace month_wage_year = . if `statusvar' != 1 // Clean up
					label variable month_wage_year "Employed monthly wage - 12M"

				} // Close all workers

			} // Close monthly

			* If hour present --> Hourly
			if "`hour'" != "" {

				* If all empty --> Wage workers
				if "`all'" == "" {

					* Option Y-H-W
					gen helper_wkwg =.
					replace helper_wkwg = `wagevar'*7    if `unitwagevar' == 1 // (daily)
					replace helper_wkwg = `wagevar'      if `unitwagevar' == 2 // (weekly)
					replace helper_wkwg = `wagevar'/2    if `unitwagevar' == 3 // (every two weeks)
					replace helper_wkwg = `wagevar'/2.17 if `unitwagevar' == 4 // (bi-monthly)
					replace helper_wkwg = `wagevar'/4.33 if `unitwagevar' == 5 // (monthly)
					replace helper_wkwg = `wagevar'/13   if `unitwagevar' == 6 // (Trimester)
					replace helper_wkwg = `wagevar'/26   if `unitwagevar' == 7 // (Biannual)
					replace helper_wkwg = `wagevar'/52   if `unitwagevar' == 8 // (Annual)

					gen hour_wage_year = .
					replace hour_wage_year = helper_wkwg / `hoursvar' if `hoursvar' > 0
					replace hour_wage_year = `wagevar' if `unitwagevar' == 9 // (Hourly wage)
					replace hour_wage_year = . if `empstatvar' != 1 // Clean up if centred on employees
					label variable hour_wage_year "Employee hourly wage - 12M"
					drop helper_wkwg

				} // Close wage workers

				* If all present --> All workers
				if "`all'" != "" {

					* Option Y-H-A
					gen helper_wkwg =.
					replace helper_wkwg = `wagevar'*7    if `unitwagevar' == 1 // (daily)
					replace helper_wkwg = `wagevar'      if `unitwagevar' == 2 // (weekly)
					replace helper_wkwg = `wagevar'/2    if `unitwagevar' == 3 // (every two weeks)
					replace helper_wkwg = `wagevar'/2.17 if `unitwagevar' == 4 // (bi-monthly)
					replace helper_wkwg = `wagevar'/4.33 if `unitwagevar' == 5 // (monthly)
					replace helper_wkwg = `wagevar'/13   if `unitwagevar' == 6 // (Trimester)
					replace helper_wkwg = `wagevar'/26   if `unitwagevar' == 7 // (Biannual)
					replace helper_wkwg = `wagevar'/52   if `unitwagevar' == 8 // (Annual)

					gen hour_wage_year = .
					replace hour_wage_year = helper_wkwg / `hoursvar' if `hoursvar' > 0
					replace hour_wage_year = `wagevar' if `unitwagevar' == 9 // (Hourly wage)
					replace hour_wage_year = . if `statusvar' != 1 // Clean up if centred on employees
					label variable hour_wage_year "Employed hourly wage - 12M"
					drop helper_wkwg

				} // Close all workers

			} // Close hourly

		} // Close calculate for 12 month period

	} // End quietly

end
