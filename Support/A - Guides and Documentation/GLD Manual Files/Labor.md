# Labor module

## Variables 

**minlaborage**

This is the lowest age for which the labor module is implemented in the survey or the minimum working age in the country. For this reason, the lower age cutoff at which information is collected will vary from country to country.

### Labour status, 7-day reference period

V02 contains two independently derived person-level labor status measures. Both use the following codes, and both must be missing for individuals below `minlaborage`:

- 1 = Employed
- 2 = Unemployed
- 3 = Outside the labour force

**lstatus_13** records status under the 13th International Conference of Labour Statisticians (ICLS-13) framework. Its employment measure can include qualifying own-use production.

**lstatus_19** records status under the 19th ICLS (ICLS-19) framework. Employment is work for pay or profit; qualifying own-use production is not employment under this framework.

Derive each measure independently from the questionnaire, skip patterns and survey documentation. Do not recode one status from the other. The survey-level `icls_v` records the framework used by the source questionnaire; it does not replace either harmonized status. Leave a measure missing when the source does not support it.

For either framework, classify unemployment only when the person has no employment under that framework and the available job-search and availability information supports unemployment. Classify a person outside the labour force only when the source supports that distinction from unemployment. Follow the applicable ILO resolution and questionnaire logic for future starters and other edge cases.

The 12-month counterparts are `lstatus_13_year` and `lstatus_19_year`. Code 1 when qualifying work occurred at any point in the year. If the survey establishes only whether someone worked, leave nonworkers missing rather than guessing between unemployed and outside the labour force.

Each survey is harmonized independently. Differences between ICLS-13 and ICLS-19 results are expected and should be retained, not reconciled by overwriting either measure.

**Identifying people employed only under ICLS-13**

To identify someone excluded from employment under ICLS-19 because they produced for own use, establish both that **the person did the work** in the reference period and **what the production was intended for**. Check who was asked each question and where each answer led. A skip past the main-job questions alone does not establish that the person worked.

- **The survey confirms farming and asks about its purpose.** Respondents who worked on their farm last week are asked whether production was (1) entirely for the market, (2) mostly for the market, (3) mostly for own consumption or (4) entirely for own consumption. Answers 1 and 2 lead to the employment questions because this farming counts as employment under both definitions. Answers 3 and 4 identify farmers whose activity is excluded under ICLS-19. If the activity qualifies under ICLS-13, code `lstatus_13 = 1` for these farmers even though the questionnaire routed them past the employment questions for this activity.
- **The survey asks only about market farming.** Suppose everyone is asked "Did you farm for the market last week?" A "No" could mean that the person farmed for own consumption or that they did not farm at all. If no other response resolves this distinction or establishes employment, leave `lstatus_13` missing. Do not infer unemployment, inactivity or an own-use job from that answer.

Check for other employment before classifying the person under ICLS-19. For example, a farmer producing entirely for household consumption who also worked for pay is employed under both definitions. If there was no employment for pay or profit, use the search and availability responses to distinguish `lstatus_19 = 2` from `lstatus_19 = 3`. Leave the status missing if the distinction cannot be made.

**potential_lf**

The ILO defines unemployment (as stated above) as seeking *and* available for a job. The potential labour force is formed by the “available potential job seekers”, who are available but not looking for a job and the “unavailable job seekers”, that is those looking but not available. The below decision tree) ([source here](https://ilostat.ilo.org/persons-outside-the-labour-force-how-inactive-are-they-really/)) shows the different definitions.

```
Population
│
├── Has a job (produces goods or provides services for pay or profit)
│   └── EMPLOYED
│       └── Works below threshold hours,
│           wants more hours,
│           and is available
│           → Time-related underemployed
│
└── Jobless
    ├── Available AND looking for work
    │   └── UNEMPLOYED
    │
    └── Not available and/or not looking for work
        └── OUTSIDE THE LABOUR FORCE
            └── Potential labour force
                ├── Available, not looking
                │   → Available potential jobseekers
                └── Looking, not available
                    → Unavailable jobseekers
```
 
The variable potential_lf records whether a person outside the labour force under either status measure is i) available but not searching or ii) searching but not immediately available to work. It is missing when neither `lstatus_13` nor `lstatus_19` is 3, or when the source does not ask enough to determine the answer. The codes are:

- 0 = No (not potentially in the labour force)
- 1 = Yes

**underemployment**

Codifies whether the person is employed under either status measure and, according to the source, would take on more jobs or more hours if possible/available. It is missing when neither `lstatus_13` nor `lstatus_19` is 1, or when the relevant question is not asked. The codes are:

- 0 = No (not underemployed)
- 1 = Yes

Note that [ILO guidelines (see chapter 9)](https://ilostat.ilo.org/methods/concepts-and-definitions/description-labour-force-statistics/) defines "time-related" underemployment additionally as a person who has *worked less than a threshold relating to working time*, where the threshold is determined nationally. This is not done here. Users may add that using `whours_act`.

**nlfreason**

nlfreason is the self-reported main reason an individual was outside the labour force in the last 7 days. Retain the answer when either status measure is 3 and the source reports a reason; otherwise leave it missing. Do not infer the reason from age, schooling or family role.

Codes after harmonization:

- 1 = Student (a person currently studying.)
- 2 = Household or care responsibilities
- 3 = Retired
- 4 = Disabled (a person who cannot work due to physical conditions) 
- 5 = Other (a person does not work for any other reason)
- 9 = Unknown or not reported (explicit source nonresponse only)
  
Use 9 only for an explicit unknown, refusal or other nonresponse code. Skips, blanks, unrecorded answers and inseparable "Other/unknown" responses remain missing. Apply the same coding to `nlfreason_year`.

**unempldur_l**

unempldur_l is a continuous variable specifying the duration of unemployment in months (lower bracket).

The variable is constructed when either status measure is 2 and the source reports unemployment duration. If it is specified as continuous in the survey, it records the number of months in unemployment. If categorical, it records the lower boundary of the bracket.

Missing values are allowed for everyone who is not unemployed. Other missing values are also allowed.

**unempldur_u**

unempldur_u is a continuous variable specifying the duration of unemployment in months (upper bracket).

The variable is constructed when either status measure is 2 and the source reports unemployment duration. If it is specified as continuous in the survey, it records the number of months in unemployment. If categorical, it records the upper boundary of the bracket. If the right bracket is open, leave it missing.

Missing values are allowed for everyone who is not unemployed. Other missing values are also allowed. If the duration of unemployment is not reported as a range, but as continuous variables, the unempldur_l and unempldur_u variables will have the same value. If the high range is open-ended the unempldur_u variable will be missing.

### V02 job-field conventions

Use `lstatus_13 == 1` for weekly job details and `lstatus_13_year == 1` for annual job details. Retain reported details even when the corresponding ICLS-19 status differs or is missing. An ambiguous "No" to market farming does not justify assigning `empstat`, `industrycat_isic` or any other job detail.

Require evidence for the specific job and do not copy primary-job answers into secondary-job fields. Annual job fields describe the job identified over the year, which may differ from the current-week job. Do not carry weekly answers into annual fields without a documented link to the same job and period.

#### ICSE-18-A employment status

The `empstat_icse18_1d` fields classify employment status by authority at one-digit breadth. A broad code is valid without a detailed code. Use:

| Code | One-digit group |
|---:|---|
| 1 | Employers |
| 2 | Independent workers without employees |
| 3 | Dependent contractors |
| 4 | Employees |
| 5 | Contributing family workers |

The `empstat_icse18_2d` fields record the two-digit category only when supported by the source. Its first digit must agree with the corresponding one-digit group.

| Code | Two-digit category |
|---:|---|
| 11 | Employers in corporations |
| 12 | Employers in household market enterprises |
| 21 | Owner-operators of corporations without employees |
| 22 | Own-account workers in household market enterprises without employees |
| 30 | Dependent contractors |
| 41 | Permanent employees |
| 42 | Fixed-term employees |
| 43 | Short-term and casual employees |
| 44 | Paid apprentices, trainees and interns |
| 51 | Contributing family workers |

Do not infer ICSE codes from `empstat` or use unofficial 9/99 codes. For example, an employee whose contract type is unknown has one-digit code 4 and a missing two-digit code. Under the own-consumption agriculture rule below, assign broad group 2 as a proxy, not as a recode of `empstat`. Do not infer a two-digit category.

#### ICLS-13-only proxy for skipped job questions

**These proxies apply only to agriculture for the household's own consumption.** A difference between the two employment measures is not enough. Check all three conditions for the same reference period:

1. The survey confirms that the person's **main job** was farming and that production was entirely or mostly for the household's own consumption.
2. The person was employed under ICLS-13 (`lstatus_13 == 1`) but not under ICLS-19 (`lstatus_19 == 2` or `3`). A missing ICLS-19 status is not sufficient.
3. The questionnaire skipped the main-job questions because ICLS-19 excluded that activity. A blank answer, refusal or other item nonresponse is not a skip.

For example, a respondent grew food mainly for the household, had no other employment and was routed past the main-job questions for that reason. If both statuses are established as above, use the following values **only for the skipped details**. Preserve reported answers and original survey codes.

| Field | Proxy |
|---|---|
| `empstat` | 4 - self-employed / own-account worker |
| `ocusec` | 2 - private sector (GLD category "Private, NGO") |
| `industrycat10`, `industrycat4` | 1 - agriculture |
| `occup`, `occup_skill` | 6 - skilled agricultural; derive medium skill (2) using the existing GLD grouping |
| `industrycat_isic` | Store `"0100"` for division `01` (crop and animal production, hunting and related services), ISIC Rev. 4 only |
| `occup_isco` | Store `"6300"` for sub-major group `63` (subsistence farmers, fishers, hunters and gatherers), ISCO-08 only |
| `empstat_icse18_1d` | 2 - independent workers without employees |
| `empstat_icse18_2d` | Missing; do not assume category 22 |

**Counterexample:** Someone building a house for their own household is engaged in non-agricultural own-use production. Even if this work qualifies under ICLS-13 and the survey skips the same questions, apply **none** of these proxies, including `empstat = 4`. Retain details supported by the survey and leave the rest missing. Do the same if the type of own-use production is unknown.

For the annual main job, check the conditions independently using `lstatus_13_year`, `lstatus_19_year` and the annual questions. Never copy weekly assignments into the annual fields. Do not use these proxies for secondary jobs or ICLS-19 reporting. Document the source questions, skip pattern and assignments in the harmonization code.

#### Workplace and job tenure

The `workloc` fields record the physical workplace category for the specific job, not the respondent's usual location. Map the recorded answer without ranking locations or inferring a main workplace. Occasional remote work alone is insufficient.

| Code | Workplace |
|---:|---|
| 1 | Employer's or own business premises |
| 2 | Own home |
| 3 | Client's premises |
| 4 | Farm or outdoor worksite |
| 5 | Mobile or no fixed workplace |
| 6 | Other location |
| 7 | Multiple locations, no main location |
| 9 | Unknown or not reported (explicit source nonresponse only) |

**Job tenure and months worked**

The reference period identifies **which job** to describe. Use `_2`, `_year` and `_2_year` for the secondary job in the last 7 days, the primary job in the last 12 months and the secondary job in the last 12 months, respectively. For each job, distinguish two questions:

- **How many months did the person work in this job during the last 12 months?** Record this in `wmonths` or its matching variant. It cannot exceed 12, even if the job started years ago. Count months worked even if the job has since ended.
- **How long has the person held this job?** Record elapsed months from the start of the job to the interview in `job_tenure_l` and `job_tenure_u`. Tenure can exceed 12 months. If the job ended before the interview, leave both limits missing.

For an exact duration, repeat the value in both limits. For a range, record its lower and upper limits. Leave an unknown or open upper limit missing. The examples below use separately reported months worked; do not derive them from tenure.

| Tenure reported for an ongoing job | `job_tenure_l` | `job_tenure_u` | `wmonths` |
|---|---:|---:|---:|
| 3 years; worked all of the last 12 months | 36 | 36 | 12 |
| 5 months; worked all 5 months | 5 | 5 | 5 |
| 24 to 35 months; worked all of the last 12 months | 24 | 35 | 12 |
| 60 months or more; worked all of the last 12 months | 60 | Missing | 12 |

### Primary Employment, 7-day reference period

**empstat**

`empstat` records employment status in the main job in the last 7 days. Retain reported status when `lstatus_13 == 1`, even if `lstatus_19` differs. If the question was skipped under the [own-consumption agriculture rule](#icls-13-only-proxy-for-skipped-job-questions), use 4 (self-employed). Otherwise leave unsupported status missing.

The definitions are taken from the International Labor Organization’s Classification of Status in Employment with some revisions to take into account the data available.

Five categories after harmonization:

- 1 = Paid Employee
- 2 = Non-Paid Employee 
- 3 = Employer
- 4 = Self-employed (or own-account)
- 5 = Other, workers not classifiable by status

- 1 = Paid Employee

Paid employee includes anyone whose basic remuneration is not directly dependent on the revenue of the unit they work for, typically remunerated by wages and salaries but may be paid for piece work or in-kind. The ‘continuous’ criteria used in the ILO definition is not used here as data are often absent and due to country specificity.

- 2 = Non-Paid Employee

Non-paid employee includes contributing family workers who hold a self-employment job in a market-oriented establishment operated by a related person living in the same households who cannot be regarded as a partner because of their degree of commitment to the operation of the establishment, in terms of working time or other factors, is not at a level comparable to that of the head of the establishment. All apprentices should be mapped as ‘non-paid employee’

- 3 = Employer

An employer is a business owner (whether alone or in partnership) with employees. If the only people working in the business are the owner and contributing family workers, the person is not considered an employer (as has no employees) and is, instead classified as self-employed.

- 4 = Self-employed

Own account or self-employment includes jobs where remuneration is directly dependent from the goods and service produced (where home consumption is considered to be part of the profits) and where one has not engaged any permanent employees to work for them on a continuous basis during the reference period.

Members of producers’ cooperatives are workers who hold a self-employment job in a cooperative producing goods and services, in which each member takes part on an equal footing with other members in determining the organization of production, sales and/or other work of the establishment, the investments and the distribution of the proceeds of the establishment amongst the members.

- 5 = Other, workers not classifiable by status

Other, workers not classifiable by status include those for whom insufficient relevant information is available and/or who cannot be included in any of the above categories.

**ocusec**

ocusec is a categorical variable that specifies the sector of activity in the last 7 days. It classifies the main job's sector of activity of any individual with a job (lstatus_13=1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire.

Under the own-consumption agriculture rule, use 2 (Private, NGO) for the skipped sector question. Do not infer the sector from an agricultural industry code alone.

Four categories after harmonization:

- 1 = Public sector, Central Government, Army (including armed forces) 
- 2 = Private, NGO
- 3 = State-owned
- 4 = Public or State-owned, but cannot distinguish

- 1 = Public Sector, Central Government, Army (including armed forces) Public sector 

The part of economy run by the government.

- 2 = Private, NGO

Private sector is that part of the economy which is both run for private profit and is not controlled by the state, it also includes non-governmental organizations.

- 3 = State-owned enterprises

State-owned includes para-state firms and all others in which the government has control (participation over 50%).

- 4 = Public or State-owned, but cannot distinguish

Select this option is the questionnaire does not ask for State-owned enterprises, and only for Public sector.

Additionally, recall the fact that, in common English usage, a public company (often denoted as public limited company or PLC) are private companies in the private sector but whose ownership is organized via stocks tradeable in a public market, i.e., accessible to all, not run by the public sector. The table below is an example of the relevant question in the 2010 Pakistani LFS:

| Code | Enterprise type | Skip instruction |
|-----:|-----------------|------------------|
| 01 | Federal Government | Skip to Col. 5.15 |
| 02 | Provincial Government | Skip to Col. 5.15 |
| 03 | Local body Government | Skip to Col. 5.15 |
| 04 | Public enterprise (Corporation by act of national or provincial assembly) | Skip to Col. 5.15 |
| 05 | Private limited company | Skip to Col. 5.15 |
| 06 | Public limited company | Skip to Col. 5.15 |
| 07 | Cooperative society | Skip to Col. 5.15 |
| 08 | Individual ownership | — |
| 09 | Partnership | — |
| 10 | Other (Specify) | — |

Here code 4 represents a public enterprise (explicitly mentioned as a corporation created by a legislative body) and code 6 a public limited company (a private sector company whose shares can be bought by the general public). Code 6 should not be considered part of the public sector.

Coding would then be (assuming the original question is called var_sector):

```
gen ocusec = .
replace ocusec = 1 if inrange(var_sector,1,3)
replace ocusec = 2 if inrange(var_sector,5,9)
replace ocusec = 3 if var_sector == 4
replace ocusec = 4 if var_sector == 10
```

Note to not code basis of occupation (ISCO) or industry (ISIC) codes.

Finally, in case that the information is only asked to wage employees (i.e., own account workers are excluded), assume that workers other than wage employees work in the private sector. 

**industry_orig**

industry_orig is a string variable that specifies the original industry codes in the last 7 days for the main job provided in the survey (the actual question) and should correspond to whatever is in the original file with no recoding. It will contain missing values for people below the working age. Other missing values are allowed. It classifies the main job of any individual with a job (lstatus_13=1) and is missing otherwise

**industrycat_isic**

Code (string variable) of the industry according to the International Standard Industrial Classification (ISIC) in the last 7 days for the main job of any individual with a job (`lstatus_13 = 1`), and missing otherwise. The preamble to the harmonization code should specify the ISIC revision used by the source survey.

Under the [own-consumption agriculture rule](#icls-13-only-proxy-for-skipped-job-questions), store ISIC Rev. 4 division `01` as `"0100"`, not `"01"` or `"100"`. For other revisions, leave the unsupported ISIC code missing. The broad GLD agriculture codes still apply.

The value should always be stored using the deepest level of detail available for the corresponding ISIC revision. For example, ISIC Rev. 4, [available here](https://unstats.un.org/unsd/demographic-social/census/documents/isic_rev4.pdf), classifies industries hierarchically into **sections**, **divisions**, **groups**, and **classes**, from the broadest to the most detailed level.

The example below illustrates this hierarchy for selected industries within ISIC Rev. 4.

| Section | Division | Group | Class | Description |
|:-------:|:--------:|:-----:|:-----:|-------------|
| C | 25 | 251 | 2512 | Manufacture of tanks, reservoirs and containers of metal |
| C | 28 | 281 | 2816 | Manufacture of lifting and handling equipment |
| C | 28 | 282 | 2821 | Manufacture of agricultural and forestry machinery |
| C | 28 | 282 | 2822 | Manufacture of metal-forming machinery and machine tools |
| C | 28 | 282 | 2824 | Manufacture of machinery for mining, quarrying and construction |

A section may contain one or many divisions. For example, section **D** contains only division **35** (*Electricity, gas, steam and air conditioning supply*), whereas section **C** (*Manufacturing*) contains divisions **10** through **33**. Consequently, section letters cannot be inferred from division numbers and should be stored explicitly whenever only section-level information is available.

If the survey identifies the industry only at the **section** level (or can only be translated to the section level), store the corresponding section letter as a string (e.g., `C`).

Otherwise, store the industry code as a **four-digit string**. The same format applies to primary and secondary jobs in both reference periods:

- Divisions **1** through **9** must be left-padded with a zero (e.g., `0100`, not `100`).
- If information is available only at the **division** level, append two trailing zeros (e.g., `0100`, `2800`).
- If information is available only at the **group** level, append one trailing zero (e.g., `0140`, `1510`).
- If information is available at the **class** level, store the complete four-digit class code.
- The trailing-zero convention applies regardless of whether the lower levels of the hierarchy contain one or multiple categories.

The examples below illustrate these conventions.

| Available information | ISIC level | Example | Stored value | Explanation |
|-----------------------|------------|---------|--------------|-------------|
| Section | Section | **Section C** — Manufacturing | `C` | Only the section is known, so store the section letter. |
| Division | Division | **Division 28** — Manufacture of machinery and equipment n.e.c. | `2800` | Only the division is known, so append two trailing zeros. |
| Division | Division | **Division 01** — Crop and animal production, hunting and related service activities | `0100` | Division 1 is left-padded with a zero and two trailing zeros are appended. |
| Group | Group | **Group 014** — Animal production | `0140` | Only the group is known, so append one trailing zero. |
| Class | Class | **Class 0142** — Raising of horses and other equines | `0142` | The complete class code is available and stored unchanged. |
| Group | Group | **Group 142** — Manufacture of articles of fur | `1420` | Only the group is known. The trailing zero is retained even though the group contains a single class. |
| Group | Group | **Group 151** — Tanning and dressing of leather; manufacture of luggage, handbags, saddlery and harness; dressing and dyeing of furs | `1510` | Only the group is known, so the final digit is set to zero. |
| Class | Class | **Class 1511** — Tanning and dressing of leather; dressing and dyeing of fur | `1511` | The complete class code is available and stored unchanged. |

Use the source classification to determine the level of detail. A trailing zero is not necessarily padding: for example, ISIC Rev. 4 class `8610` (hospital activities) already ends in zero.

**industrycat10**

industrycat10 is a categorical variable that specifies the 1-digit industry classification in the last 7 days for the main job of any individual with a job (lstatus_13=1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire. The codes for the main job are given here based on the UN International Standard Industrial Classification. It classifies the main job of any individual with a job (lstatus_13=1) and is missing otherwise

Ten categories after harmonization:

- 1 = Agriculture, Hunting, Fishing, etc. 
- 2 = Mining
- 3 = Manufacturing
- 4 = Public Utility Services 
- 5 = Construction
- 6 = Commerce
- 7 = Transport and Communications 
- 8 = Financial and Business Services 
- 9 = Public Administration
- 10 = Other Services, Unspecified 
 
Notes: 
- In the case of different classifications (former Soviet Union republics, for example), recoding has been done to best match the ISIC codes.
- Category 10 is also assigned for unspecified categories or items.
- If the questionnaire cannot distinguish all 10 categories, leave this variable missing and proceed to `industrycat4`. The own-consumption agriculture rule is an exception: use 1 (agriculture) even without a detailed ISIC code.
- Over the years, the different ISIC versions have changed. The original industrycat10 categories are largely based on ISIC Revision 2. Table 5, below shows how to classify the different ISIC revision codes into industrycat10.

<br></br>
Table 5 - Overview of coding of industrycat based on different ISIC revisions

| Industrycat10 | ISIC Rev. 2 | ISIC Rev. 3 / 3.1 | ISIC Rev. 4 |
|---------------|-------------|-------------------|-------------|
| Agriculture | **Sect. 1** — Div. **11–13**: Agriculture, hunting, forestry, and fishing | **Sect. A** — Div. **1–2**: Agriculture, hunting and forestry<br>**Sect. B** — Div. **5**: Fishing | **Sect. A** — Div. **1–3**: Agriculture; forestry and fishing |
| Mining | **Sect. 2** — Div. **21–23, 29**: Mining and quarrying | **Sect. C** — Div. **10–14**: Mining and quarrying | **Sect. B** — Div. **5–9**: Mining and quarrying |
| Manufacturing | **Sect. 3** — Div. **31–39**: Manufacturing | **Sect. D** — Div. **15–37**: Manufacturing | **Sect. C** — Div. **10–33**: Manufacturing |
| Public Utilities | **Sect. 4** — Div. **41–42**: Electricity, gas, and water | **Sect. E** — Div. **40–41**: Electricity, gas and water supply | **Sect. D** — Div. **35**: Electricity, gas, steam and air conditioning supply<br>**Sect. E** — Div. **36–39**: Water supply; sewerage; waste management and remediation activities |
| Construction | **Sect. 5** — Div. **50**: Construction | **Sect. F** — Div. **45**: Construction | **Sect. F** — Div. **41–43**: Construction |
| Commerce | **Sect. 6** — Div. **61–63**: Wholesale and retail trade and restaurants and hotels | **Sect. G** — Div. **50–52**: Wholesale and retail trade; repair of motor vehicles, motorcycles and personal and household goods<br>**Sect. H** — Div. **55**: Hotels and restaurants | **Sect. G** — Div. **45–47**: Wholesale and retail trade; repair of motor vehicles and motorcycles<br>**Sect. I** — Div. **55–56**: Accommodation and food service activities |
| Transport & Communication | **Sect. 7** — Div. **71–72**: Transport, storage, and communication | **Sect. I** — Div. **60–64**: Transport, storage and communications | **Sect. H** — Div. **49–53**: Transportation and storage<br>**Sect. J** — Div. **58–63**: Information and communication |
| Financial & Business Services | **Sect. 8** — Div. **81–83**: Financing, insurance, real estate and business services | **Sect. J** — Div. **65–67**: Financial intermediation<br>**Sect. K** — Div. **70–74**: Real estate, renting and business activities | **Sect. K** — Div. **64–66**: Financial and insurance activities<br>**Sect. L** — Div. **68**: Real estate activities<br>**Sect. M** — Div. **69–75**: Professional, scientific and technical activities<br>**Sect. N** — Div. **77–82**: Administrative and support service activities |
| Public Administration | **Sect. 9** — Div. **91**: Public administration and defence | **Sect. L** — Div. **75**: Public administration and defence; compulsory social security | **Sect. O** — Div. **84**: Public administration and defence; compulsory social security |
| Other | **Sect. 9** — Div. **92–96**: Community, social, and personal services (without public administration)<br>**Sect. 0** — Div. **000**: Activities not adequately defined | **Sect. M** — Div. **80**: Education<br>**Sect. N** — Div. **85**: Health and social work<br>**Sect. O** — Div. **90–93**: Other community, social and personal service activities<br>**Sect. P** — Div. **95**: Activities of private households as employers and undifferentiated production activities of private households for own use<br>**Sect. Q** — Div. **99**: Extraterritorial organizations and bodies | **Sect. P** — Div. **85**: Education<br>**Sect. Q** — Div. **86–88**: Human health and social work activities<br>**Sect. R** — Div. **90–93**: Arts, entertainment and recreation<br>**Sect. S** — Div. **94–96**: Other service activities<br>**Sect. T** — Div. **97–98**: Activities of households as employers; undifferentiated goods- and services-producing activities of households for own use<br>**Sect. U** — Div. **99**: Activities of extraterritorial organizations and bodies |

<br></br>

**industrycat4**

industrycat4 is a categorical variable that specifies the 1-digit industry classification in the last 7 days for the main job for Broad Economic Activities. This variable is either created directly from the data (if industry classification does not exist for ten categories) or created from industrycat10.

Four categories after harmonization:

- 1 = Agriculture
- 2 = Industry
- 3 = Services
- 4 = Other

Under the own-consumption agriculture rule, use 1 (agriculture), consistent with `industrycat10`.

**occup_orig**

occup_orig is a string variable that specifies the original occupation code in the last 7 days for the main job. This variable corresponds to whatever is in the original file with no recoding.

**occup_isco**

Code (string variable) of the occupation according to the International Standard Classification of Occupations (ISCO) in the last 7 days for the main job of any individual with a job (lstatus_13=1) and is missing otherwise. Note that the preamble to the harmonization code should record what version of ISCO is being used.

Under the [own-consumption agriculture rule](#icls-13-only-proxy-for-skipped-job-questions), store ISCO-08 sub-major group `63` as `"6300"`, not `"63"`. For other revisions, leave the unsupported ISCO code missing. The broad GLD occupation and skill codes still apply.

For primary and secondary jobs in both reference periods, store the most detailed ISCO code supported by the survey as a **four-digit string**. Append zeros on the right for missing levels of the hierarchy. Keep all four digits when the unit group is known.

In [ISCO-08](https://www.ilo.org/public/english/bureau/stat/isco/isco08/index.htm), major groups run from 1 (Managers) to 9 (Elementary Occupations), plus 0 (Armed Forces Occupations). Preserve the initial zero for armed forces codes.

| Level | Code | Description | Stored value |
|-------|:----:|-------------|:------------:|
| Major group | 5 | Services and Sales Workers | `"5000"` |
| Sub-major group | 51 | Personal Services Workers | `"5100"` |
| Sub-major group | 63 | Subsistence Farmers, Fishers, Hunters and Gatherers | `"6300"` |
| Minor group | 511 | Travel Attendants, Conductors and Guides | `"5110"` |
| Unit group | 5111 | Travel Attendants and Travel Stewards | `"5111"` |
| Unit group | 5112 | Transport Conductors | `"5112"` |
| Unit group | 5113 | Travel Guides | `"5113"` |

**occup_skill**

Categorical code for the broad skill level of workers at the main job in the last 7 days of any individual with a job (lstatus_13=1) and is missing otherwise. It follows from the ISCO classification as shown in the table below.

The own-consumption agriculture proxy `occup = 6` implies `occup_skill = 2` (medium skill).

| Broad skill level | ISCO-08 | ISCO-88 |
|-------------------|---------|---------|
| Skill levels 3 and 4 (high) | **1.** Managers | **1.** Legislators, senior officials and managers |
| Skill levels 3 and 4 (high) | **2.** Professionals | **2.** Professionals |
| Skill levels 3 and 4 (high) | **3.** Technicians and associate professionals | **3.** Technicians and associate professionals |
| Skill level 2 (medium) | **4.** Clerical support workers | **4.** Clerks |
| Skill level 2 (medium) | **5.** Service and sales workers | **5.** Service workers and shop and market sales workers |
| Skill level 2 (medium) | **6.** Skilled agricultural, forestry and fishery workers | **6.** Skilled agricultural and fishery workers |
| Skill level 2 (medium) | **7.** Craft and related trades workers | **7.** Craft and related trades workers |
| Skill level 2 (medium) | **8.** Plant and machine operators and assemblers | **8.** Plant and machine operators and assemblers |
| Skill level 1 (low) | **9.** Elementary occupations | **9.** Elementary occupations |
| Armed forces | **0.** Armed forces occupations | **0.** Armed forces |
| Not elsewhere classified | **X.** Not elsewhere classified | **X.** Not elsewhere classified |

Thus, the codes are:

- 3 = High
- 2 = Medium
- 1 = Low 
. = Armed Forces and not elsewhere classified

**occup**

Under the own-consumption agriculture rule, use 6 (skilled agricultural workers) even without a detailed ISCO code.

occup is a categorical variable that specifies the 1-digit occupational classification for the main job in the last 7 days of any individual with a job (lstatus_13=1) and is missing otherwise. This variable is constructed for all persons administered this module in each questionnaire. For this reason, the lower age cutoff (and perhaps upper age cutoff) at which information is collected will vary from country to country. Most surveys collect detailed information and then code it, without keeping the original data, no attempt has been made to correct or check the original coding. The classification is based on the International Standard Classification of Occupations (ISCO). It classifies the main job of any individual with a job (lstatus_13=1) and is missing otherwise.

Eleven categories after harmonization:

- 1 = Managers
- 2 = Professionals
- 3 = Technicians and associate professionals 
- 4 = Clerical support workers
- 5 = Service and sales workers
- 6 = Skilled agricultural, forestry and fishery workers 
- 7 = Craft and related trades workers
- 8 = Plant and machine operators, and assemblers 
- 9 = Elementary occupations
- 10 = Armed forces occupations 
- 99 = Other/unspecified

**wage_no_compen**

wage_no_compen is a continuous variable that specifies the last wage payment in local currency of any employed individual (`lstatus_13 == 1`) in the primary occupation at the reference period reported in the survey; it is missing otherwise. The wage should come from the main job, or the job to which the person dedicated most time in the week preceding the survey. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Notes:

- For all those with self-employment or owners of own businesses, this should be net revenues (net of all costs EXCEPT for tax payments) or the amount of salary taken from the business. Due to the almost complete lack of information on taxes, the wage from main job is NOT net of taxes.
- By definition, non-paid employees (empstat=2) should have wage=0.
- The reference period of the wage_no_compen will be recorded in the unitwage variable.

**unitwage**

unitwage is a categorical variable that specifies the time reference for the wage_no_compen variable. It specifies the time unit measurement for the wages of any individual (lstatus_13=1 & empstat=1) and it is missing otherwise. Acceptable values include:

- 1 = Daily
- 2 = Weekly
- 3 = Every two weeks 
- 4 = Twice monthly
- 5 = Monthly
- 6 = Quarterly
- 7 = Every six months 
- 8 = Annually
- 9 = Hourly
- 10 = Other

**whours_act**

`whours_act` records hours actually worked in a specifically identified reference week on the primary job, not paid or scheduled hours. It is eligible when `lstatus_13 == 1` and the job and reference-week evidence support it. Record zero if the respondent still held the job but was absent for the entire reference week. Leave unknown hours missing.

Do not code hours from a previous week in which the respondent worked as actual hours in the survey's reference week. A question asking for average or normal weekly hours belongs in `whours_usu`; if there is no specified reference week, leave actual hours missing. Do not infer usual hours from a previous-worked-week answer.

**whours_usu**

`whours_usu` records usual weekly hours on the primary job. Use the source's normal weekly pattern, not an annual total or a substituted actual week. When the source gives hours per month, divide by 4.3 to express a weekly amount. Where only daily hours are reported and the source provides no number of days worked, apply the existing GLD convention of multiplying by 5 and document the assumption.

| Survey response for the same job | `whours_act` | `whours_usu` |
|---|---:|---:|
| Usually works 40 hours; worked 32 in the reference week | 32 | 40 |
| Usually works 40 hours; on leave for the entire reference week | 0 | 40 |
| Reports an average of 40 hours per week; no specific week identified | Missing | 40 |
| Worked 35 hours in the reference week; usual hours not asked | 35 | Missing |

The same distinction applies to primary and secondary jobs in both reference periods. Both measures are **hours per week**, including for jobs identified over the last 12 months. Do not fill either field from the other.

**wmonths**

When `lstatus_13 == 1`, identify the job on which the person spent the most time in the last 7 days. Record in `wmonths` the months worked in that job over the last 12 months, not the time since the job began. Leave missing if the person is not employed under ICLS-13 or the months worked are unknown.

**wage_total**

wage_total is a continuous variable that specifies the annualized wage payment (regular wage plus bonuses, in-kind, compensation, etc.) for the primary occupation in local currency of any individual (lstatus_13=1 & empstat=1) and is missing otherwise. The wage should come from the main job, in other words, the job that the person dedicated most time in the week preceding the survey. This wage includes tips, compensations such as bonuses, dwellings or clothes, and other payments. wage_total should be equal to wage_no_compen in case there are no bonuses, tips etc. offered as part of the job. The variable is constructed for all persons administered this module in each questionnaire. The annualization of the wage_total should consider the number of months/weeks the persons have been working and receiving this income. Harmonizer should not assume the person has been working the whole year. Box 4 shows the creation of wage_total when there are no bonuses nor other compensations.

**Box 4 - Example of `wage_total` creation**

```stata
gen double wage_total=.
replace wage_total=(wage_no_compen*5*4.3)*wmonths	if unitwage==1
//Wage in daily unit 
replace wage_total=(wage_no_compen*4.3)*wmonths if unitwage==2 //Wage in weekly unit
replace wage_total=(wage_no_compen*2.15)*wmonths	if unitwage==3
//Wage in every two weeks unit 
replace wage_total=(wage_no_compen*2)*wmonths	if unitwage==4 //Wage paid twice monthly
replace wage_total=( wage_no_compen)*wmonths	if unitwage==5 //Wage in monthly unit
replace wage_total=( wage_no_compen)/3*wmonths	if unitwage==6
//Wage in every quarterly unit 
replace wage_total=(wage_no_compen)/6*wmonths	if unitwage==7 //Wage in every six months unit 
replace wage_total= wage_no_compen/12*wmonths	if unitwage==8 //Wage in annual unit
// Hourly pay: use actual hours for this estimate only when usual hours are missing.
tempvar weekly_hours
gen double `weekly_hours' = cond(missing(whours_usu), whours_act, whours_usu) if unitwage == 9
replace wage_total = wage_no_compen * `weekly_hours' * 4.3 * wmonths ///
    if unitwage == 9 & `weekly_hours' > 0 & !missing(`weekly_hours')
```

Use positive usual weekly hours for wage conversions and estimated annual hours. If usual hours are missing, positive actual hours for the same job and period may be used as a documented fallback for estimates only. Do not impute either hours field from the other, create separate actual-hours and usual-hours wages, or divide by zero. Use gross wages when available and net wages only when gross wages are not available.

**contract**

contract is a dummy variable that classifies the contract status (yes/no) of any individual with a job (lstatus_13=1) and is missing otherwise. It indicates whether a person has a signed (formal and written – not verbal) contract, regardless of duration. The variable is constructed for all persons administered this module in each questionnaire. Two categories after harmonization:

- 0 = No
- 1 = Yes

**healthins**

healthins is a dummy variable that classifies the health insurance status (yes/no) of any individual with a job (lstatus_13=1) and is missing otherwise. Variable is constructed for all persons administered this module in each questionnaire. However, this variable is only constructed if there is an explicit question about health insurance provided by the job. Two categories after harmonization:
- 0 = No
- 1 = Yes

**socialsec**

socialsec is a dummy variable that classifies the social security status (yes/no) of any individual with a job (lstatus_13=1) and is missing otherwise. Variable is constructed for all persons administered this module in each questionnaire. For this reason, the lower age cutoff (and perhaps upper age cutoff) at which information is collected will vary from country to country. However, this variable is only constructed if there is an explicit question about pension plans or social security. Two categories after harmonization:

- 0 = No
- 1 = Yes

**union**

union is a dummy variable that classifies the union membership status (yes/no) of any individual with a job (lstatus_13=1) and is missing otherwise. Variable is constructed for all persons administered this module in each questionnaire. For this reason, the lower age cutoff (and perhaps upper age cutoff) at which information is collected will vary from country to country. However, this variable is only constructed if there is an explicit question about trade unions. Two categories after harmonization:

- 0 = No
- 1 = Yes

**firmsize_l**

firmsize_l specifies the lower bracket of the firm size. The variable is constructed for all persons who are employed in the last 7 days for the main job. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the lower boundary of the bracket.

**firmsize_u**

firmsize_u specifies the upper bracket of the firm size. The variable is constructed for all persons who are employed in the last 7 days for the main job. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the upper boundary of the bracket. If the right bracket is open, this variable should be missing.

### Secondary Employment, 7-day reference period

**empstat_2**

empstat_2 is a categorical variable that specifies employment status of the secondary job in the last 7 days. It is eligible when `lstatus_13 == 1` and the source supports a distinct secondary job; it is missing otherwise. Do not copy the primary-job status or apply the ICLS-13-only proxy to this field.

The definitions are taken from the International Labor Organization’s Classification of Status in Employment with some revisions to take into account the data available. Five categories after harmonization:

- 1 = Paid Employee
- 2 = Non-Paid Employee
- 3 = Employer
- 4 = Self-employed
- 5 = Other, workers not classifiable by status

- 1 = Paid Employee

Paid employee includes anyone whose basic remuneration is not directly dependent on the revenue of the unit they work for, typically remunerated by wages and salaries but may be paid for piece work or in-kind. The ‘continuous’ criteria used in the ILO definition is not used here as data are often absent and due to country specificity.

- 2 = Non-Paid Employee

Non-paid employee includes contributing family workers who hold a self-employment job in a market-oriented establishment operated by a related person living in the same households who cannot be regarded as a partner because of their degree of commitment to the operation of the establishment, in terms of working time or other factors, is not at a level comparable to that of the head of the establishment. All apprentices should be mapped as non-paid employee.

- 3 = Employer

Employer is a business owner (whether alone or in partnership) with employees. If the only people working in the business are the owner and ‘contributing family workers, the person is not considered an employer (as has no employees) and is, instead classified as own account.

- 4 = Self-employed

Own account or self-employment includes jobs are those where remuneration is directly dependent from the goods and service produced (where home consumption is considered to be part of the profits) and have not engaged any permanent employees to work for them on a continuous basis during the reference period.

Members of producers’ cooperatives are workers who hold a self-employment job in a cooperative producing goods and services in which each member takes part on an equal footing with other members in determining the organization of production, sales and/or other work of the establishment, the investments and the distribution of the proceeds of the establishment amongst the members.

- 5 = Other, workers not classifiable by status

Other, workers not classifiable by status include those for whom insufficient relevant information is available and/or who cannot be included in any of the above categories.

**ocusec_2**

ocusec_2 is a categorical variable that specifies the sector of activity in the last 7 days. It classifies the secondary job's sector of activity of any individual with a job (lstatus_13=1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire.

Four categories after harmonization:

- 1 = Public sector, Central Government, Army (including armed forces) 
- 2 = Private, NGO
- 3 = State-owned
- 4 = Public or State-owned, but cannot distinguish

- 1 = Public Sector, Central Government, Army (including armed forces) 

Public sector is the part of economy run by the government.

- 2 = Private, NGO

Private sector is that part of the economy which is both run for private profit and is not controlled by the state, it also includes non-governmental organizations

- 3 = State-owned enterprises

State-owned includes para-state firms and all others in which the government has control (participation over 50%).

- 4 = Public or State-owned, but cannot distinguish

Select this option is the questionnaire does not ask for State-owned enterprises, and only for Public sector.

Notes: Do not code basis of occupation (ISCO) or industry (ISIC) codes.

**industry_orig_2**

`industry_orig_2` stores the original industry code for the secondary job in the last 7 days as a string, without recoding. Leave it missing below `minlaborage`, when `lstatus_13` is not 1 or when the survey does not report a secondary-job industry code.

**industrycat_isic_2**

Code (string variable) of the industry according to the International Standard Industry Classification (ISIC) in the last 7 days for the second job of any individual with a job (`lstatus_13 == 1`) and is missing otherwise.

Follow `industrycat_isic` for storage. If the second job is classified only to division `01`, store `"0100"`. Do not apply the main-job proxy.

**industrycat10_2**

industrycat10_2 is a categorical variable that specifies the 1-digit industry classification that classifies the second job with reference period of the last 7 days of any individual with a job (lstatus_13=1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire. The codes for the second job are given here based on the UN International Standard Industrial Classification.

Ten categories after harmonization:

- 1 = Agriculture, Hunting, Fishing, etc. 
- 2 = Mining
- 3 = Manufacturing
- 4 = Public Utility Services 
- 5 = Construction
- 6 = Commerce
- 7 = Transport and Communications
- 8 = Financial and Business Services 
- 9 = Public Administration
- 10 = Other Services, Unspecified 

Notes:

- In the case of different classifications (former Soviet Union republics, for example), recoding has been done to best match the ISIC codes.
- Category 10 is also assigned for unspecified categories or items.
- For details on how to code different ISIC versions to industrycat10_2 see the industrycat10 entry.

**industrycat4_2**

industrycat4_2 is a categorical variable that specifies the 1-digit industry classification for Broad Economic Activities for the second job with reference period of the last 7 days. This variable is either created directly from the data (if industry classification does not exist for 10 categories) or created from industrycat10_2.

Four categories after harmonization:

- 1 = Agriculture
- 2 = Industry
- 3 = Services
- 4 = Other

This variable is either created directly from the data (if industry classification does not exist for 10 categories) or created from industrycat10.

**occup_orig_2**

occup_orig_2 is a string variable that specifies the original occupation code in the last 7 days for the secondary job. This variable corresponds to whatever is in the original file with no recoding.

**occup_isco_2**

Code (string variable) of the occupation according to the International Standard Classification of Occupations (ISCO) in the last 7 days for the second job of any individual with a job (`lstatus_13 == 1`) and is missing otherwise.

Follow `occup_isco` for storage. If the second job is classified only to sub-major group `63`, store `"6300"`. Do not apply the main-job proxy.

**occup_skill_2**

Categorical code for the broad skill level of workers at the second job in the last 7 days of any individual with a job (lstatus_13=1) and is missing otherwise.

See occup_skill for details.

**occup_2**

occup_2 is a categorical variable that specifies the 1-digit occupation classification. It classifies the second job of any individual with a job (lstatus_13=1) and is missing otherwise. This variable is constructed for all persons administered this module in each questionnaire. Most surveys collect detailed information and then code it, without keeping the original data. No attempt has been made to correct or check the original coding. The classification is based on the International Standard Classification of Occupations (ISCO). In the case of different classifications, re-coding has been done to best match the ISCO.

Eleven categories after harmonization:

- 1 = Managers
- 2 = Professionals
- 3 = Technicians and associate professionals 
- 4 = Clerical support workers
- 5 = Service and sales workers
- 6 = Skilled agricultural, forestry and fishery workers 
- 7 = Craft and related trades workers
- 8 = Plant and machine operators, and assemblers 
- 9 = Elementary occupations
- 10 = Armed forces occupations 
- 99 = Other/unspecified

**wage_no_compen_2**

wage_no_compen_2 is a continuous variable that specifies the last wage payment in local currency for the secondary occupation. It is eligible when `lstatus_13 == 1` and `empstat_2 == 1`, and is missing otherwise. The wage comes from the second job identified for the 7-day reference period. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Notes:

- For all those with self-employment or owners of own businesses, this should be net revenues (net of all costs EXCEPT for tax payments) or the amount of salary taken from the business. Due to the almost complete lack of information on taxes, the wage from main job is NOT net of taxes.
- By definition, non-paid employees (empstat_2=2) should have wage=0.
- The reference period of the wage_no_compen_2 will be recorded in the unitwage_2 variable.
- Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**unitwage_2**

unitwage_2 is a categorical variable that specifies the time reference for the wage_no_compen_2 variable. It specifies the time unit measurement for the wages for the secondary job of any individual (`lstatus_13 == 1` and `empstat_2 == 1`) and is missing otherwise.

Ten categories after harmonization:

- 1 = Daily
- 2 = Weekly
- 3 = Every two weeks 
- 4 = Twice monthly 
- 5 = Monthly
- 6 = Quarterly
- 7 = Every six months 
- 8 = Annually
- 9 = Hourly
- 10 = Other

**whours_act_2** and **whours_usu_2**

These fields describe the secondary job over the 7-day reference period. `whours_act_2` records hours actually worked in a specifically identified reference week; confirmed absence for the full week is zero. `whours_usu_2` records the job's normal weekly hours. A previous-worked-week answer is not actual hours for the survey reference week, and average or normal hours are not actual hours. Apply the same unit-conversion and missing-value rules as for the primary-job hours.

**wmonths_2**

When `lstatus_13 == 1`, record the months worked during the last 12 months in the secondary job identified over the last 7 days. Leave `wmonths_2` missing if the secondary job or months worked are not established.

**wage_total_2**

wage_total_2 is the annualized wage payment (regular wage plus bonuses, in-kind compensation, etc.) for the secondary job identified for the 7-day reference period. It is eligible when `lstatus_13 == 1` and `empstat_2 == 1`, and is missing otherwise. It should equal `wage_no_compen_2` when the job has no bonuses, tips or other compensation.

Notes:

- The annualization of the wage_total_2 should consider the number of months/weeks the persons have been working and receiving this income. Harmonizer should not assume the person has been working the whole year.
- For an example on how to annualize wage see 5.2.2 Primary Employment last 7-days variable wage_total (Example: Creation of wage_total when there are no bonuses nor other compensations).

**firmsize_l_2**

firmsize_l_2 specifies the lower bracket of the firm size. The variable is constructed for all persons who are employed. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the lower boundary of the bracket.

**firmsize_u_2**

firmsize_u_2 specifies the upper bracket of the firm size. The variable is constructed for all persons who are employed. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the upper boundary of the bracket. If the right bracket is open, a missing value should be inputted.

### Other Employment, 7-day reference period

**t_hours_others**

t_hours_others is a continuous variable that specifies the hours of work in last 12 months in all jobs excluding the primary and secondary ones.

**t_wage_nocompen_others**

t_wage_nocompen_others is a continuous variable that specifies the annualized wage in all jobs excluding the primary and secondary ones. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Note: Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**t_wage_others**

t_wage_others is a continuous variable that specifies the annualized wage in all jobs excluding the primary and secondary ones. This wage includes tips, compensations such as bonuses, dwellings or clothes, and other payments. wage_others should be equal to wage_nocompen_ others in case there are no bonuses, tips etc. offered as part of any of the jobs.

### Total Employment Earnings, 7-day reference period

**t_hours_total**

t_hours_total is a continuous variable that specifies the hours of work in last 12 months in all jobs including primary, secondary and others.

Use positive usual weekly hours from the matching `whours_usu` field for each job and period. If usual hours are missing, positive actual hours from the matching `whours_act` field may be used as a documented fallback for estimates only. Do not impute one field from the other or divide by zero. If the number of months worked is missing, a documented whole-year assumption (monthly data multiplied by 12, weekly data by 48) functions as an upper bound.

**t_wage_nocompen_total**

t_wage_nocompen_total is a continuous variable that specifies the total annualized wage income in all jobs including primary, secondary and others. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Note: Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**t_wage_total**

t_wage_total is a continuous variable that specifies the total annualized wage income in all jobs including primary, secondary and others. This income includes tips, compensations such as bonuses, dwellings or clothes, and other payments. t_wage_total should be equal to t_wage_nocompen_total in case there are no bonuses, tips etc. offered as part of any of the jobs. 

If the number of months worked in this job is missing the harmonizer may assume that the person worked the whole year in this job (multiply monthly data by 12, weekly data by 48). Thus, the variable functions as an upper bound.

### Labor status, 12-month reference period

The annual status measures are `lstatus_13_year` and `lstatus_19_year`, using the same codes and independent framework-specific definitions as their 7-day counterparts. Each must be missing below `minlaborage`. Code 1 when qualifying work occurred at any point in the year. Apply the same evidence rule to own-use production: a "No" to market farming in the last 12 months does not establish whether the person farmed for own consumption during that period. Classify nonworkers as unemployed or outside the labour force only when annual search and availability information supports that distinction. If the survey establishes only whether someone worked, leave nonworkers missing.

**potential_lf_year**

Codifies whether a person outside the labour force under either annual status measure is i) available but not searching or ii) searching but not immediately available to work. It is missing when neither `lstatus_13_year` nor `lstatus_19_year` is 3, or when the source does not establish the answer. The codes are:

- 0 = No (not potentially in the labour force)
- 1 = Yes

**underemployment_year**

Codifies whether the person was employed under either annual status measure and, according to the source, would take on more jobs or hours if possible/available. It is missing when neither `lstatus_13_year` nor `lstatus_19_year` is 1, or when the source does not establish the answer. The codes are:

- 0 = No (not underemployed)
- 1 = Yes

See details under `underemployment` (7 day recall) for more details.

**nlfreason_year**

nlfreason_year is the self-reported main reason an individual was outside the labour force in the last 12 months. Retain the answer when either annual status measure is 3 and the source reports a reason; otherwise leave it missing. Do not infer the reason from age, schooling or family role.

Codes after harmonization:

- 1 = Student (a person currently studying.)
- 2 = Household or care responsibilities
- 3 = Retired
- 4 = Disabled (a person who cannot work due to physical conditions) 
- 5 = Other (a person does not work for any other reason)
- 9 = Unknown or not reported (explicit source nonresponse only)

Use 9 only for an explicit unknown, refusal or other nonresponse code. Skips, blanks, unrecorded answers and inseparable "Other/unknown" responses remain missing. Apply the same coding to `nlfreason`.

**unempldur_l_year**

unempldur_l_year is a continuous variable specifying the duration of unemployment in months (lower bracket).

The variable is constructed when either annual status measure is 2 and the source reports unemployment duration. If continuous, it records the number of months in unemployment; if categorical, it records the lower boundary of the bracket.

Missing values are allowed for everyone who is not unemployed. Other missing values are also allowed.

**unempldur_u_year**

unempldur_u_year is a continuous variable specifying the duration of unemployment in months (upper bracket).

The variable is constructed when either annual status measure is 2 and the source reports unemployment duration. If continuous, it records the number of months in unemployment; if categorical, it records the upper boundary of the bracket. Leave an open upper boundary missing.

Missing values are allowed for everyone who is not unemployed. Other missing values are also allowed. If the duration of unemployment is not reported as a range, but as continuous variables, the unempldur_l_year and unempldur_u_year variables will have the same value. If the high range is open- ended the unempldur_u_year variable will be missing.

### Primary Employment, 12-month reference period

**empstat_year**

`empstat_year` records employment status in the primary job identified over the last 12 months. Retain reported status when `lstatus_13_year == 1`, even if `lstatus_19_year` differs. Use 4 (self-employed) as a proxy only if the annual main job meets the [own-consumption agriculture rule](#icls-13-only-proxy-for-skipped-job-questions). Otherwise leave unsupported status missing.

The definitions are taken from the International Labor Organization’s Classification of Status in Employment with some revisions to take into account the data available. Five categories after harmonization:

- 1 = Paid Employee
- 2 = Non-Paid Employee 
- 3 = Employer
- 4 = Self-employed
- 5 = Other, workers not classifiable by status

- 1 = Paid Employee

Paid employee includes anyone whose basic remuneration is not directly dependent on the revenue of the unit they work for, typically remunerated by wages and salaries but may be paid for piece work or in-kind. The ‘continuous’ criteria used in the ILO definition is not used here as data are often absent and due to country specificity.

- 2 = Non-Paid Employee

Non-paid employee includes contributing family workers who hold a self-employment job in a market-oriented establishment operated by a related person living in the same households who cannot be regarded as a partner because of their degree of commitment to the operation of the establishment, in terms of working time or other factors, is not at a level comparable to that of the head of the establishment. All apprentices should be mapped as ‘non-paid employee’.

- 3 = Employer

An employer is a business owner (whether alone or in partnership) with employees. If the only people working in the business are the owner and contributing family workers, the person is not considered an employer (as has no employees) and is, instead classified as self-employed.

- 4 = Self-employed

Own account or self-employment includes jobs where remuneration is directly dependent from the goods and service produced (where home consumption is considered to be part of the profits) and where one has not engaged any permanent employees to work for them on a continuous basis during the reference period.

Members of producers’ cooperatives are workers who hold a self-employment job in a cooperative producing goods and services, in which each member takes part on an equal footing with other members in determining the organization of production, sales and/or other work of the establishment, the investments and the distribution of the proceeds of the establishment amongst the members.

- 5 = Other, workers not classifiable by status

Other, workers not classifiable by status include those for whom insufficient relevant information is available and/or who cannot be included in any of the above categories.

**ocusec_year**

ocusec_year is a categorical variable that specifies the sector of activity in the last 12 months. It classifies the main job's sector of activity of any individual with a job (lstatus_13_year =1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire.

Under the annual own-consumption agriculture rule, use 2 (Private, NGO) for the skipped sector question.

Four categories after harmonization:

- 1 = Public sector, Central Government, Army (including armed forces) 
- 2 = Private, NGO
- 3 = State-owned
- 4 = Public or State-owned, but cannot distinguish

- 1 = Public Sector, Central Government, Army (including armed forces) 

Public sector is the part of economy run by the government.

- 2 = Private, NGO

Private sector is that part of the economy which is both run for private profit and is not controlled by the state, it also includes non-governmental organizations

- 3 = State-owned enterprises

State-owned includes para-state firms and all others in which the government has control (participation over 50%).

- 4 = Public or State-owned, but cannot distinguish

Select this option is the questionnaire does not ask for State-owned enterprises, and only for Public sector.

Notes: Do not code basis of occupation (ISCO) or industry (ISIC) codes.

**industry_orig_year**

industry_orig_year is a string variable that specifies the original industry codes in the last 12 months for the main job provided in the survey (the actual question) and should correspond to whatever is in the original file with no recoding. It will contain missing values for people below the working age. Other missing values are allowed. It classifies the main job of any individual with a job (lstatus_13_year =1) and is missing otherwise

**industrycat_isic_year**

Code (string variable) of the industry according to the International Standard Industry Classification (ISIC) in the last 12 months for the main job of any individual with a job (`lstatus_13_year == 1`) and is missing otherwise.

Under the annual own-consumption agriculture rule, store division `01` as `"0100"` for ISIC Rev. 4 only. See `industrycat_isic` for coding conventions.

**industrycat10_year**

industrycat10_year is a categorical variable that specifies the 1-digit industry classification in the last 12 months for the main job of any individual with a job (lstatus_13_year =1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire. The codes for the main job are given here based on the UN International Standard Industrial Classification. It classifies the main job of any individual with a job (lstatus_13_year =1) and is missing otherwise

Ten categories after harmonization:

- 1 = Agriculture, Hunting, Fishing, etc. 
- 2 = Mining
- 3 = Manufacturing
- 4 = Public Utility Services
- 5 = Construction
- 6 = Commerce
- 7 = Transport and Communications 
- 8 = Financial and Business Services 
- 9 = Public Administration
- 10 = Other Services, Unspecified Notes:

Notes:

- In the case of different classifications (former Soviet Union republics, for example), recoding has been done to best match the ISIC codes.
- Category 10 is also assigned for unspecified categories or items.
- If the questionnaire cannot distinguish all 10 categories, leave this variable missing and proceed to `industrycat4_year`. Under the annual own-consumption agriculture rule, use 1 (agriculture) even without a detailed ISIC code.
- For details on how to code different ISIC versions to industrycat10_year see the industrycat10 entry.

**industrycat4_year**

industrycat4_year is a categorical variable that specifies the 1-digit industry classification in the last 12 months for the main job for Broad Economic Activities. This variable is either created directly from the data (if industry classification does not exist for ten categories) or created from industrycat10_year.

Four categories after harmonization:

- 1 = Agriculture
- 2 = Industry
- 3 = Services
- 4 = Other

Under the annual own-consumption agriculture rule, use 1 (agriculture), consistent with `industrycat10_year`.

**occup_orig_year**

occup_orig_year is a string variable that specifies the original occupation code in the last 12 months for the main job. This variable corresponds to whatever is in the original file with no recoding.

**occup_isco_year**

Code (string variable) of the occupation according to the International Standard Classification of Occupations (ISCO) in the last 12 months for the main job of any individual with a job (`lstatus_13_year == 1`) and is missing otherwise.

Under the annual own-consumption agriculture rule, store sub-major group `63` as `"6300"` for ISCO-08 only. See `occup_isco` for coding conventions.

**occup_skill_year**

Categorical code for the broad skill level of workers at the main job in the last 12 months of any individual with a job (lstatus_13_year=1) and is missing otherwise.

The annual own-consumption agriculture proxy `occup_year = 6` implies `occup_skill_year = 2` (medium skill). See `occup_skill` for the full classification.

**occup_year**

Under the annual own-consumption agriculture rule, use 6 (skilled agricultural workers) even without a detailed ISCO code.

occup_year is a categorical variable that specifies the 1-digit occupational classification for the main job in the last 12 months of any individual with a job (lstatus_13_year =1) and is missing otherwise. This variable is constructed for all persons administered this module in each questionnaire. For this reason, the lower age cutoff (and perhaps upper age cutoff) at which information is collected will vary from country to country. Most surveys collect detailed information and then code it, without keeping the original data, no attempt has been made to correct or check the original coding. The classification is based on the International Standard Classification of Occupations (ISCO). It classifies the main job of any individual with a job (lstatus_13_year=1) and is missing otherwise.

Eleven categories after harmonization:

- 1 = Managers
- 2 = Professionals
- 3 = Technicians and associate professionals 
- 4 = Clerical support workers
- 5 = Service and sales workers
- 6 = Skilled agricultural, forestry and fishery workers 
- 7 = Craft and related trades workers
- 8 = Plant and machine operators, and assemblers 
- 9 = Elementary occupations
- 10 = Armed forces occupations 
- 99 = Other/unspecified

**wage_no_compen_year**

wage_no_compen_year is the last wage payment in local currency for the primary occupation identified over the last 12 months. It is eligible when `lstatus_13_year == 1` and `empstat_year == 1`, and is missing otherwise. This excludes tips, bonuses, dwellings, clothes and other compensation.

Notes:

- For all those with self-employment or owners of own businesses, this should be net revenues (net of all costs EXCEPT for tax payments) or the amount of salary taken from the business. Due to the almost complete lack of information on taxes, the wage from main job is NOT net of taxes.
- By definition, non-paid employees (empstat_year=2) should have wage=0.
- The reference period of the wage_no_compen_year will be recorded in the unitwage_year variable.
- Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**unitwage_year**

unitwage_year is a categorical variable that specifies the time reference for `wage_no_compen_year`. It is eligible when `lstatus_13_year == 1` and `empstat_year == 1`, and is missing otherwise. Acceptable values include:

- 1 = Daily
- 2 = Weekly
- 3 = Every two weeks 
- 4 = Twice monthly 
- 5 = Monthly
- 6 = Quarterly
- 7 = Every six months 
- 8 = Annually
- 9 = Hourly
- 10 = Other

**whours_act_year** and **whours_usu_year**

Both fields describe the primary job identified over the last 12 months, which may differ from the current job.

- `whours_usu_year`: retain usual weekly hours explicitly reported for that job, **even if it ended before the interview**.
- `whours_act_year`: record hours actually worked only if the survey identifies a specific reference week in which the person held that job. If the job ended before that week, leave actual hours missing, not zero. Do not substitute a previous week worked or the hours of a different job.

**wmonths_year**

When `lstatus_13_year == 1`, record the months worked during the last 12 months in the job on which the person spent the most time over that period. Leave `wmonths_year` missing if the annual employment or months worked are not established.

**Example: a change of jobs.** A respondent spent 10 months in a factory and the last 2 months in a new job. The factory was the main job over the year, but the new job was the main job last week. The respondent reports usually working 40 hours per week at the factory. The survey asks about actual hours only for last week.

- For the factory, record `wmonths_year = 10` and `whours_usu_year = 40`. Leave `whours_act_year` missing because the factory job ended before last week. Leave `job_tenure_l_year` and `job_tenure_u_year` missing because the job ended before the interview.
- For the new job, record `wmonths = 2` and, if it started exactly two months ago and is still held, `job_tenure_l = job_tenure_u = 2`. Record last week's actual hours in `whours_act` only for that job.

**wage_total_year**

wage_total_year is the annualized wage payment (regular wage plus bonuses, in-kind compensation, etc.) for the primary occupation identified over the last 12 months. It is eligible when `lstatus_13_year == 1` and `empstat_year == 1`, and is missing otherwise. It should equal `wage_no_compen_year` when there are no bonuses, tips or other compensation. Do not assume the person worked or received income for the whole year.

For an example on how to annualize wage see 5.2.2 Primary Employment last 7-days variable wage_total (Example: Creation of wage_total when there are no bonuses nor other compensations).

**contract_year**

contract_year is a dummy variable that classifies the contract status (yes/no) of any individual with a job (lstatus_13_year =1) and is missing otherwise. It indicates whether a person has a signed (formal) contract, regardless of duration. The variable is constructed for all persons administered this module in each questionnaire. Two categories after harmonization:

- 0 = No
- 1 = Yes

**healthins_year**

healthins_year is a dummy variable that classifies the health insurance status (yes/no) of any individual with a job (lstatus_13_year =1) and is missing otherwise. Variable is constructed for all persons administered this module in each questionnaire. However, this variable is only constructed if there is an explicit question about health insurance provided by the job. Two categories after harmonization:

- 0 = No
- 1 = Yes

**socialsec_year**

socialsec_year is a dummy variable that classifies the social security status (yes/no) of any individual with a job (lstatus_13_year =1) and is missing otherwise. Variable is constructed for all persons administered this module in each questionnaire. For this reason, the lower age cutoff (and perhaps upper age cutoff) at which information is collected will vary from country to country. However, this variable is only constructed if there is an explicit question about pension plans or social security. Two categories after harmonization:

- 0 = No
- 1 = Yes

**union_year**

union_year is a dummy variable that classifies the union membership status (yes/no) of any individual with a job (lstatus_13_year =1) and is missing otherwise. Variable is constructed for all persons administered this module in each questionnaire. For this reason, the lower age cutoff (and perhaps upper age cutoff) at which information is collected will vary from country to country. However, this variable is only constructed if there is an explicit question about trade unions. Two categories after harmonization:

- 0 = No
- 1 = Yes

**firmsize_l_year**

firmsize_l_year specifies the lower bracket of the firm size. The variable is constructed for all persons who are employed in the last 12 months for the main job. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the lower boundary of the bracket.

**firmsize_u_year**

firmsize_u_year specifies the upper bracket of the firm size. The variable is constructed for all persons who are employed in the last 12 months for the main job. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the upper boundary of the bracket. If the right bracket is open, this variable should be missing.

### Secondary Employment, 12-month reference period

**empstat_2_year**

empstat_2_year specifies the employment status of a distinct secondary job identified over the last 12 months. It is eligible when `lstatus_13_year == 1` and supported by the source, and is missing otherwise. Do not copy primary-job answers or apply the ICLS-13-only proxy to this field.

The definitions are taken from the International Labor Organization’s Classification of Status in Employment with some revisions to take into account the data available. Five categories after harmonization:

- 1 = Paid Employee
- 2 = Non-Paid Employee 
- 3 = Employer
- 4 = Self-employed
- 5 = Other, workers not classifiable by status

- 1 = Paid Employee

Paid employee includes anyone whose basic remuneration is not directly dependent on the revenue of the unit they work for, typically remunerated by wages and salaries but may be paid for piece work or in-kind. The ‘continuous’ criteria used in the ILO definition is not used here as data are often absent and due to country specificity.

- 2 = Non-Paid Employee

Non-paid employee includes contributing family workers who hold a self-employment job in a market-oriented establishment operated by a related person living in the same households who cannot be regarded as a partner because of their degree of commitment to the operation of the establishment, in terms of working time or other factors, is not at a level comparable to that of the head of the establishment. All apprentices should be mapped as non-paid employee.

- 3 = Employer

Employer is a business owner (whether alone or in partnership) with employees. If the only people working in the business are the owner and ‘contributing family workers, the person is not considered an employer (as has no employees) and is, instead classified as own account.

- 4 = Self-employed

Own account or self-employment includes jobs are those where remuneration is directly dependent from the goods and service produced (where home consumption is considered to be part of the profits) and have not engaged any permanent employees to work for them on a continuous basis during the reference period.

Members of producers’ cooperatives are workers who hold a self-employment job in a cooperative producing goods and services in which each member takes part on an equal footing with other members in determining the organization of production, sales and/or other work of the establishment, the investments and the distribution of the proceeds of the establishment amongst the members.

- 5 = Other, workers not classifiable by status

Other, workers not classifiable by status include those for whom insufficient relevant information is available and/or who cannot be included in any of the above categories.

**ocusec_2_year**

ocusec_2_year is a categorical variable that specifies the sector of activity in the last 12 months. It classifies the secondary job's sector of activity of any individual with a job (lstatus_13_year =1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire.

Four categories after harmonization:

- 1 = Public sector, Central Government, Army (including armed forces) 
- 2 = Private, NGO
- 3 = State-owned
- 4 = Public or State-owned, but cannot distinguish

- 1 = Public Sector, Central Government, Army (including armed forces) 

Public sector is the part of economy run by the government.

- 2 = Private, NGO

Private sector is that part of the economy which is both run for private profit and is not controlled by the state, it also includes non-governmental organizations

- 3 = State-owned enterprises

State-owned includes para-state firms and all others in which the government has control (participation over 50%).

- 4 = Public or State-owned, but cannot distinguish

Select this option is the questionnaire does not ask for State-owned enterprises, and only for Public sector.

Notes: Do not code basis of occupation (ISCO) or industry (ISIC) codes.

**industry_orig_2_year**

`industry_orig_2_year` stores the original industry code for the secondary job in the last 12 months as a string, without recoding. Leave it missing below `minlaborage`, when `lstatus_13_year` is not 1 or when the survey does not report an annual secondary-job industry code.

**industrycat_isic_2_year**

Code (string variable) of the industry according to the International Standard Industry Classification (ISIC) in the last 12 months for the second job of any individual with a job (`lstatus_13_year == 1`) and is missing otherwise.

Follow `industrycat_isic` for storage. If the annual second job is classified only to division `01`, store `"0100"`. Do not apply the main-job proxy.

**industrycat10_2_year**

industrycat10_2_year is a categorical variable that specifies the 1-digit industry classification that classifies the second job with reference period of the last 12 months of any individual with a job (lstatus_13_year =1) and is missing otherwise. The variable is constructed for all persons administered this module in each questionnaire. The codes for the second job are given here based on the UN International Standard Industrial Classification.

Ten categories after harmonization:

- 1 = Agriculture, Hunting, Fishing, etc. 
- 2 = Mining
- 3 = Manufacturing
- 4 = Public Utility Services 
- 5 = Construction
- 6 = Commerce
- 7 = Transport and Communications 
- 8 = Financial and Business Services 
- 9 = Public Administration
- 10 = Other Services, Unspecified 

Notes:

- In the case of different classifications (former Soviet Union republics, for example), recoding has been done to best match the ISIC codes.
- Category 10 is also assigned for unspecified categories or items.
- For details on how to code different ISIC versions to industrycat10_2_year see the industrycat10 entry.

**industrycat4_2_year**

industrycat4_2_year is a categorical variable that specifies the 1-digit industry classification for Broad Economic Activities for the second job with reference period of the last 12 months. This variable is either created directly from the data (if industry classification does not exist for 10 categories) or created from industrycat10_year.

Four categories after harmonization:

- 1 = Agriculture
- 2 = Industry
- 3 = Services
- 4 = Other

This variable is either created directly from the data (if industry classification does not exist for 10 categories) or created from industrycat10_2_year.

**occup_orig_2_year**

occup_orig_2_year is a string variable that specifies the original occupation code in the last 12 months for the secondary job. This variable corresponds to whatever is in the original file with no recoding.

**occup_isco_2_year**

Code (string variable) of the occupation according to the International Standard Classification of Occupations (ISCO) for the second job of any individual with a job in the last 12 months (`lstatus_13_year == 1`) and is missing otherwise.

Follow `occup_isco` for storage. If the annual second job is classified only to sub-major group `63`, store `"6300"`. Do not apply the main-job proxy.

**occup_skill_2_year**

Categorical code for the broad skill level of workers at the second job in the last 12 months of any individual with a job (lstatus_13_year=1) and is missing otherwise.

See occup_skill for details.

**occup_2_year**

occup_2_year is a categorical variable that specifies the 1-digit occupation classification. It classifies the second job of any individual with a job (lstatus_13_year =1) and is missing otherwise. This variable is constructed for all persons administered this module in each questionnaire. Most surveys collect detailed information and then code it, without keeping the original data. No attempt has been made to correct or check the original coding. The classification is based on the International Standard Classification of Occupations (ISCO). In the case of different classifications, re-coding has been done to best match the ISCO.

Eleven categories after harmonization:

- 1 = Managers
- 2 = Professionals
- 3 = Technicians and associate professionals 
- 4 = Clerical support workers
- 5 = Service and sales workers
- 6 = Skilled agricultural, forestry and fishery workers 
- 7 = Craft and related trades workers
- 8 = Plant and machine operators, and assemblers 
- 9 = Elementary occupations
- 10 = Armed forces occupations 
- 99 = Other/unspecified

**wage_no_compen_2_year**

wage_no_compen_2_year is the last wage payment in local currency for the secondary occupation identified over the last 12 months. It is eligible when `lstatus_13_year == 1` and `empstat_2_year == 1`, and is missing otherwise. This excludes tips, bonuses, dwellings, clothes and other compensation.

Notes:

- For all those with self-employment or owners of own businesses, this should be net revenues (net of all costs EXCEPT for tax payments) or the amount of salary taken from the business. Due to the almost complete lack of information on taxes, the wage from main job is NOT net of taxes.
- By definition, non-paid employees (empstat_year_2 =2) should have wage=0.
- The reference period of the wage_no_compen_year_2 will be recorded in the unitwage_2_year variable.
- Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**unitwage_2_year**

unitwage_2_year is a categorical variable that specifies the time reference for `wage_no_compen_2_year`. It is eligible when `lstatus_13_year == 1` and `empstat_2_year == 1`, and is missing otherwise.

Ten categories after harmonization:

- 1 = Daily
- 2 = Weekly
- 3 = Every two weeks 
- 4 = Twice monthly
- 5 = Monthly
- 6 = Quarterly
- 7 = Every six months 
- 8 = Annually
- 9 = Hourly
- 10 = Other

**whours_act_2_year** and **whours_usu_2_year**

Apply the same rules to the secondary job identified over the last 12 months. Retain explicitly reported usual weekly hours in `whours_usu_2_year` even if the job has ended. Record `whours_act_2_year` only for a specific reference week in which the person held that job. A job that ended before that week has missing actual hours, not zero. Do not infer weekly hours from annual totals or substitute a previous week worked.

**wmonths_2_year**

When `lstatus_13_year == 1`, record the months worked in the annual secondary job during the last 12 months, even if the job has ended. Leave `wmonths_2_year` missing if the job or months worked are not established. If the job ended before the interview, leave `job_tenure_l_2_year` and `job_tenure_u_2_year` missing.

**wage_total_2_year**

wage_total_2_year is the annualized wage payment (regular wage plus bonuses, in-kind compensation, etc.) for the secondary occupation identified over the last 12 months. It is eligible when `lstatus_13_year == 1` and `empstat_2_year == 1`, and is missing otherwise. It should equal `wage_no_compen_2_year` when there are no bonuses, tips or other compensation. Do not assume the job lasted or paid income for the whole year.

Notes:

- The annualization of the wage_total_2_year should consider the number of months/weeks the persons have been working and receiving this income. Harmonizer should not assume the person has been working the whole year.
- For an example on how to annualize wage see 5.2.2 Primary Employment last 7-days variable wage_total (Example: Creation of wage_total when there are no bonuses nor other compensations).

**firmsize_l_2_year**

firmsize_l_2_year specifies the lower bracket of the firm size. The variable is constructed for all persons who are employed. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the lower boundary of the bracket.

**firmsize_u_2_year**

firmsize_u_2_year specifies the upper bracket of the firm size. The variable is constructed for all persons who are employed. If it is continuous, it records the number of people working for the same employer. If the variable is categorical, it records the upper boundary of the bracket. If the right bracket is open, a missing value should be inputted.

### Other Employment, 12-month reference period

**t_hours_others_year**

t_hours_others_year is a continuous variable that specifies the hours of work in last 12 months in all jobs excluding the primary and secondary ones.

**t_wage_nocompen_others_year**

t_wage_nocompen_others_year is a continuous variable that specifies annual wage in all jobs excluding the primary and secondary ones. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Note: Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**t_wage_others_year**

t_wage_others_year is a continuous variable that specifies the annual wage in all jobs excluding the primary and secondary ones. This wage includes tips, compensations such as bonuses, dwellings or clothes, and other payments. t_wage_others should be equal to t_wage_nocompen_ others in case there are no bonuses, tips etc. offered as part of any of the jobs.

### Total Employment Earnings, 12-month reference period

**t_hours_total_year**

t_hours_total_year is a continuous variable that specifies the hours of work in last 12 months in all jobs including primary, secondary and others.

Use positive usual weekly hours from the matching annual `whours_usu` field for each job. If usual hours are missing, positive actual hours from the matching annual `whours_act` field may be used as a documented fallback for estimates only. Apply `_2_year` fields to secondary jobs. Do not impute one field from the other or divide by zero. If months worked are missing, a documented whole-year assumption (monthly data multiplied by 12, weekly data by 48) functions as an upper bound.

**t_wage_nocompen_total_year**

t_wage_nocompen_total_year is a continuous variable that specifies the total annualized wage income in all jobs including primary, secondary and others. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Note: Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**t_wage_total_year**

t_wage_total_year is a continuous variable that specifies the total annualized wage income in all jobs including primary, secondary and others. This income includes tips, compensations such as bonuses, dwellings or clothes, and other payments. t_wage_total should be equal to t_wage_nocompen_total in case there are no bonuses, tips etc. offered as part of any of the jobs.

If the number of months worked in this job is missing the harmonizer may assume that the person worked the whole year in this job (multiply monthly data by 12, weekly data by 48). Thus, the variable functions as an upper bound.

**njobs**

njobs is a numeric variable that specifies the total number of jobs.

**t_hours_annual**

t_hours_annual is a continuous variable that specifies the annual numbers of hours worked in all the jobs including primary, secondary and others regardless of their period of reference.

**linc_nc**

linc_nc is a continuous variable that specifies the total annualized wage income in all the jobs including primary, secondary and others regardless of their period of reference. This excludes tips, bonuses, other compensation such as dwellings or clothes, and other payments.

Note: Use gross wages when available and net wages only when gross wages are not available. This is done to make it easy to compare earnings in formal and informal sectors.

**laborincome**

laborincome is a continuous variable that specifies the total annualized individual labor income in all jobs including primary, secondary and others regardless of their period of reference. This income includes tips, compensations such as bonuses, dwellings or clothes, and other payments. This variable should be used as the total annual labor income of an individual.

## Legacy V01 Quality Check Notes

The checks below document V01 variable names and are retained as historical notes, not as a V02 validation specification. Quality-check redesign and published survey updates are outside the V02 scope; do not copy these checks into a V02 workflow without a separate redesign.

### Lessons Learned and Challenges

For any variable not collected in a country, the variable should be created and left as missing (.) in the final harmonized file.

Variables in the data files must follow the sequence in which they appear in the manual.
Labor status during last 12 months only reflects if the person has worked during last year or not, as the vast majority of the surveys do not provide enough information to distinguish those individuals that are unemployed from those that are out of the labor force.

Individuals working in cooperatives are considered as “paid employee” in the employment status variable.

Several checks should be conducted to ensure that the data is harmonized correctly. lstatus should be an integer in the range [1,3].

```
lstatus<0 & lstatus>3 & mod(lstatus, 1) == 1	
```

If lstatus is classified as employed then the employment type needs to be defined.

```
lstatus==1 & empstat>5	
```

minlaborage should be an integer.

```
mod(minlaborage,1)==1	
```

The minimum age for employment should not be higher than 20.

```
minlaborage >20 & minlaborage <.
```

empstat should be an integer in the range [1,5].

```
mod(empstat, 1) != 0 & empstat<1 & empstat>5	
```

If employment type is defined then labor force status should be employed.

```
empstat<=5 & lstatus!=1	
```

industrycat10 should be an integer in the range [1,10].

```
industrycat10<0 & industrycat10>10 & mod(industrycat10, 1) == 1	
```

industrycat4 should be an integer in the range [1,4].

```
industrycat4<0 & industrycat4>4 & mod(industrycat4, 1) == 1	
```

There should not be a mismatch between industry and industrycat4.

```
((industrycat4==1 & industrycat10!=1 ) | (industrycat4==2 & (industrycat10 <2 | industrycat10 >5)) | (industrycat4==3 & (industrycat10 <6 | industrycat10 >9)) | (industrycat4==1 & industrycat10 !=1 ) ) & industrycat10 !=.
```

firmsize_u should not be lower than firmsize_l

```
firmsize_u < firmsize_l
```

## Overview of Variables

The V02 labor fields are listed below. References to the [own-consumption agriculture proxy](#icls-13-only-proxy-for-skipped-job-questions) apply only to skipped main-job questions, never to other own-use activities or secondary jobs.

| Module | Variable name | Variable label | Notes |
|--------|---------------|----------------|-------|
| Labor | `minlaborage` | Labor module application age |  |
| Labor | `lstatus_13` | Labor status (ICLS-13, 7-day reference period) | Person-level status derived independently under ICLS-13; leave unsupported measures missing. |
| Labor | `lstatus_19` | Labor status (ICLS-19, 7-day reference period) | Person-level status derived independently under ICLS-19; leave unsupported measures missing. |
| Labor | `potential_lf` | Potential labour force<br>(7-day ref period) | A binary indicator taking a value only if the person is not in the labour force (missing if in LF or unemployed). Codes 1 if i) available but not searching or ii) searching but not immediately available to work. Codes 0 otherwise. |
| Labor | `underemployment` | Underemployment<br>(7-day ref period) | A binary indicator taking value only if the person is in the labour force and working (missing if not or unemployed). Codes 1 if person would take on more jobs or more hours at their job if possible/available, 0 otherwise. |
| Labor | `nlfreason` | Reason not in the labor force <br>(7-day ref period) | Retain one self-reported main reason. Use 9 only for explicit source nonresponse (including explicit unknown); generic Other is 5. Skips, blanks and inseparable Other/unknown responses are missing. |
| Labor | `unempldur_l` | Unemployment duration (months)<br> lower bracket (7-day ref period) |  |
| Labor | `unempldur_u` | Unemployment duration (months)<br>upper bracket (7-day ref period) |  |
| Labor | `empstat` | Employment status, primary job<br>(7-day ref period) | Retain reported details when lstatus_13 == 1, even if lstatus_19 differs. Own-consumption agriculture proxy: use 4 only if the main job was farming entirely or mostly for household consumption, lstatus_13 == 1, lstatus_19 is 2 or 3 and that exclusion caused the skip. Never apply these proxies to other own-use work such as building one's own house. |
| Labor | `empstat_icse18_1d` | ICSE-18-A employment status, one-digit group, primary job, 7-day reference period | A broad group does not require a detailed code. Own-consumption agriculture proxy (see empstat): 2, independent workers without employees. |
| Labor | `empstat_icse18_2d` | ICSE-18-A employment status, two-digit category, primary job, 7-day reference period | The first digit must agree with the broad group. No detailed proxy for own-consumption agriculture (see empstat): leave missing without evidence, not 22. |
| Labor | `workloc` | Workplace location, primary job, 7-day reference period | Map the recorded workplace category; do not infer a usual or main location. Use 9 only for explicit unknown/nonresponse; otherwise unsupported or skipped responses are missing. |
| Labor | `job_tenure_l` | Tenure in current job, lower limit, primary job, 7-day reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `job_tenure_u` | Tenure in current job, upper limit, primary job, 7-day reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `ocusec` | Sector of activity, primary job<br>(7-day ref period) | NGOs were classified in I2D2 as public sector, switched to private. Own-consumption agriculture proxy (see empstat): 2, Private, NGO. |
| Labor | `industry_orig` | Original industry code, primary<br>job (7-day ref period) |  |
| Labor | `industrycat_isic` | ISIC code of the classification,<br>primary job (7-day ref period) | Store division 01 as "0100". Preserve leading zeros and append zeros on the right to reach four digits. Keep a section letter alone.<br><br>ISIC Rev. 4 examples: section Q = "Q", division 86 = "8600", group 861 = "8610", class 8620 = "8620".<br><br>Own-consumption agriculture proxy (see empstat): "0100" for ISIC Rev. 4 only. |
| Labor | `industrycat10` | 1 digit industry classification,<br>primary job (7-day ref period) | Own-consumption agriculture proxy (see empstat): 1, agriculture, even without a detailed ISIC code. |
| Labor | `industrycat4` | 4-category industry classification,<br>primary job (7-day ref period) | Own-consumption agriculture proxy (see empstat): 1, agriculture, consistent with industrycat10. |
| Labor | `occup_orig` | Original occupational classification,<br>primary job (7-day ref period) |  |
| Labor | `occup_isco` | ISCO code of the classification,<br>primary job (7-day ref period) | Store sub-major group 63 as "6300". Append zeros on the right to reach four digits. Preserve the leading zero for armed forces.<br><br>ISCO-08 examples: 8 = "8000", 81 = "8100", 811 = "8110", 8111 = "8111".<br><br>Own-consumption agriculture proxy (see empstat): "6300" for ISCO-08 only. |
| Labor | `occup_skill` | Skill level based on ISCO standard | Own-consumption agriculture proxy (see empstat): derive 2, medium skill, from occup = 6.<br>https://ilostat.ilo.org/resources/concepts-and-definitions/classification-occupation/ |
| Labor | `occup` | 1 digit occupational classification,<br>primary job (7-day ref period) | Own-consumption agriculture proxy (see empstat): 6, skilled agricultural workers, even without a detailed ISCO code. |
| Labor | `wage_no_compen` | Last wage payment,<br>primary job, excl. bonuses, etc.<br>(7-day ref period) |  |
| Labor | `unitwage` | Time unit of last wages<br> payment, primary job<br>(7-day ref period) |  |
| Labor | `whours_act` | Hours actually worked in reference week, primary job, 7-day reference period | Use only when the source identifies a reference week and hours actually worked in it. Confirmed absence for the full week is zero; unknown is missing. |
| Labor | `whours_usu` | Usual weekly hours, primary job, 7-day reference period | Normal weekly hours on the identified job; do not substitute actual hours, annual totals, or a previous worked week. |
| Labor | `wmonths` | Months worked in the last 12 months,<br>primary job (7-day ref period) | Count months worked in the last 12 months in the primary job identified over the last 7 days, not elapsed job tenure. |
| Labor | `wage_total` | Annualized total wage,<br>primary job (7-day ref period) |  |
| Labor | `contract` | Contract (7-day ref period) |  |
| Labor | `healthins` | Health insurance<br>(7-day ref period) |  |
| Labor | `socialsec` | Social security (7-day ref period) |  |
| Labor | `union` | Union membership<br>(7-day ref period) |  |
| Labor | `firmsize_l` | Firm size (lower bracket),<br>primary job (7-day ref period) |  |
| Labor | `firmsize_u` | Firm size (upper bracket),<br>primary job (7-day ref period) |  |
| Labor | `empstat_2` | Employment status,<br>secondary job (7-day ref period) | Secondary job details require evidence for that job and lstatus_13 == 1. Never copy primary-job answers or apply the own-consumption agriculture proxy to a secondary job. |
| Labor | `empstat_icse18_1d_2` | ICSE-18-A employment status, one-digit group, secondary job, 7-day reference period | Code only the broad group supported by the source. A two-digit code is not required. |
| Labor | `empstat_icse18_2d_2` | ICSE-18-A employment status, two-digit category, secondary job, 7-day reference period | The first digit must agree with the one-digit group. Leave missing when detailed evidence is unavailable. |
| Labor | `workloc_2` | Workplace location, secondary job, 7-day reference period | Map the recorded workplace category; do not infer a usual or main location. Use 9 only for explicit unknown/nonresponse; otherwise unsupported or skipped responses are missing. |
| Labor | `job_tenure_l_2` | Tenure in current job, lower limit, secondary job, 7-day reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `job_tenure_u_2` | Tenure in current job, upper limit, secondary job, 7-day reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `ocusec_2` | Sector of activity,<br>secondary job (7-day ref period) |  |
| Labor | `industry_orig_2` | Original industry code,<br>secondary job (7-day ref period) |  |
| Labor | `industrycat_isic_2` | ISIC code of the classification, secondary job (7-day ref period) | Follow industrycat_isic: store division 01 as "0100" when supported by the second job's data. No main-job proxy. |
| Labor | `industrycat10_2` | 1 digit industry classification,<br>secondary job (7-day ref period) |  |
| Labor | `industrycat4_2` | 4-category industry classification,<br>secondary job (7-day ref period) |  |
| Labor | `occup_orig_2` | Original occupational classification,<br>secondary job (7-day ref period) |  |
| Labor | `occup_isco_2` | ISCO code of the classification, secondary job (7-day ref period) | Follow occup_isco: store sub-major group 63 as "6300" when supported by the second job's data. No main-job proxy. |
| Labor | `occup_skill_2` | Skill level based on ISCO standard | https://ilostat.ilo.org/resources/concepts-and-definitions/classification-occupation/ |
| Labor | `occup_2` | 1 digit occupational classification,<br>secondary job (7-day ref period) |  |
| Labor | `wage_no_compen_2` | wage payment,<br>secondary job, excl. bonuses, etc.<br>(7-day ref period) |  |
| Labor | `unitwage_2` | Time unit of last wages payment,<br>secondary job (7-day ref period) |  |
| Labor | `whours_act_2` | Hours actually worked in reference week, secondary job, 7-day reference period | Use only when the source identifies a reference week and hours actually worked in it. Confirmed absence for the full week is zero; unknown is missing. |
| Labor | `whours_usu_2` | Usual weekly hours, secondary job, 7-day reference period | Normal weekly hours on the identified job; do not substitute actual hours, annual totals, or a previous worked week. |
| Labor | `wmonths_2` | Months worked in the last 12 months,<br>secondary job (7-day ref period) | Count months worked in the last 12 months in the secondary job identified over the last 7 days, not elapsed job tenure. |
| Labor | `wage_total_2` | Annualized total wage,<br>secondary job<br>(7-day ref period) |  |
| Labor | `firmsize_l_2` | Firm size (lower bracket),<br>secondary job<br>(7-day ref period) |  |
| Labor | `firmsize_u_2` | Firm size (upper bracket),<br>secondary job<br>(7-day ref period) |  |
| Labor | `t_hours_others` | Total hours of work in the last 12 months in other jobs excluding the primary and secondary ones | Count hours worked in the last 12 months excluding the primary and secondary jobs identified over the last 7 days. |
| Labor | `t_wage_nocompen_others` | Annualized wage in all jobs excluding the primary and secondary ones (excluding tips, bonuses, etc.). |  |
| Labor | `t_wage_others` | Annualized wage (including tips, bonuses, etc.) in all other jobs excluding the primary and secondary ones. (7 day ref). |  |
| Labor | `t_hours_total` | Annualized hours worked in all jobs<br>(7-day ref period) |  |
| Labor | `t_wage_nocompen_total` | Annualized wage in all jobs excl. bonuses, etc.<br>(7-day ref period) |  |
| Labor | `t_wage_total` | Annualized total wage for all jobs<br>(7-day ref period) |  |
| Labor | `lstatus_13_year` | Labor status (ICLS-13, 12-month reference period) | Code 1 when qualifying work occurred at any point in the year. If only work/no-work is established, leave nonworkers missing. |
| Labor | `lstatus_19_year` | Labor status (ICLS-19, 12-month reference period) | Code 1 when qualifying work occurred at any point in the year. If only work/no-work is established, leave nonworkers missing. |
| Labor | `potential_lf_year` | Potential labour force<br>(12-mon ref period) | A binary indicator taking a value only if the person is not in the labour force (missing if in LF or unemployed). Codes 1 if i) available but not searching or ii) searching but not immediately available to work. Codes 0 otherwise. |
| Labor | `underemployment_year` | Underemployment<br>(12-mon ref period) | A binary indicator taking value only if the person is in the labour force and working (missing if not or unemployed). Codes 1 if person would take on more jobs or more hours at their job if possible/available, 0 otherwise. |
| Labor | `nlfreason_year` | Reason not in the labor force<br>(12-mon ref period) | Retain one self-reported main reason. Use 9 only for explicit source nonresponse (including explicit unknown); generic Other is 5. Skips, blanks and inseparable Other/unknown responses are missing. |
| Labor | `unempldur_l_year` | Unemployment duration (months)<br>lower bracket (12-mon ref period) |  |
| Labor | `unempldur_u_year` | Unemployment duration (months)<br>upper bracket (12-mon ref period) |  |
| Labor | `empstat_year` | Employment status, primary job<br>(12-mon ref period) | Retain reported details when lstatus_13_year == 1, even if lstatus_19_year differs. Own-consumption agriculture proxy: use 4 only if the annual main job was farming entirely or mostly for household consumption, lstatus_13_year == 1, lstatus_19_year is 2 or 3 and that exclusion caused the annual skip. Never apply these proxies to other own-use work such as building one's own house. |
| Labor | `empstat_icse18_1d_year` | ICSE-18-A employment status, one-digit group, primary job, 12-month reference period | A broad group does not require a detailed code. Own-consumption agriculture proxy (see empstat_year): 2, independent workers without employees. |
| Labor | `empstat_icse18_2d_year` | ICSE-18-A employment status, two-digit category, primary job, 12-month reference period | The first digit must agree with the broad group. No detailed proxy for own-consumption agriculture (see empstat_year): leave missing without evidence, not 22. |
| Labor | `workloc_year` | Workplace location, primary job, 12-month reference period | Map the recorded workplace category; do not infer a usual or main location. Use 9 only for explicit unknown/nonresponse; otherwise unsupported or skipped responses are missing. |
| Labor | `job_tenure_l_year` | Tenure in current job, lower limit, primary job, 12-month reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `job_tenure_u_year` | Tenure in current job, upper limit, primary job, 12-month reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `ocusec_year` | Sector of activity, primary job<br>(12-mon ref period) | Own-consumption agriculture proxy (see empstat_year): 2, Private, NGO. |
| Labor | `industry_orig_year` | Original industry code,<br>primary job<br>(12-mon ref period) |  |
| Labor | `industrycat_isic_year` | ISIC code of the classification, primary job (12 month ref period) | Follow industrycat_isic: store division 01 as "0100". Annual own-consumption agriculture proxy (see empstat_year): ISIC Rev. 4 only. |
| Labor | `industrycat10_year` | 1 digit industry classification,<br>primary job (12-mon ref period) | Own-consumption agriculture proxy (see empstat_year): 1, agriculture, even without a detailed ISIC code. |
| Labor | `industrycat4_year` | 4-category industry classification<br>primary job (12-mon ref period) | Own-consumption agriculture proxy (see empstat_year): 1, agriculture, consistent with industrycat10_year. |
| Labor | `occup_orig_year` | Original occupational<br>classification, primary job<br>(12-mon ref period) |  |
| Labor | `occup_isco_year` | ISCO code of the classification, primary job (12 month ref period) | Follow occup_isco: store sub-major group 63 as "6300". Annual own-consumption agriculture proxy (see empstat_year): ISCO-08 only. |
| Labor | `occup_skill_year` | Skill level based on ISCO standard | Own-consumption agriculture proxy (see empstat_year): derive 2, medium skill, from occup_year = 6.<br>https://ilostat.ilo.org/resources/concepts-and-definitions/classification-occupation/ |
| Labor | `occup_year` | 1 digit occupational classification,<br>primary job (12-mon ref period) | Own-consumption agriculture proxy (see empstat_year): 6, skilled agricultural workers, even without a detailed ISCO code. |
| Labor | `wage_no_compen_year` | Last wage payment, primary job,<br>excl. bonuses, etc.<br>(12-mon ref period) |  |
| Labor | `unitwage_year` | Time unit of last wages payment,<br>primary job (12-mon ref period) |  |
| Labor | `whours_act_year` | Hours actually worked in reference week, primary job, 12-month reference period | Use actual hours for a specific week linked to this job. Confirmed full-week absence is zero; unknown hours or a job that ended before that week mean missing. |
| Labor | `whours_usu_year` | Usual weekly hours, primary job, 12-month reference period | Retain usual weekly hours explicitly reported for this job even if it has ended. Do not substitute actual hours or annual totals. |
| Labor | `wmonths_year` | Months worked in the last 12 months,<br>primary job (12-mon ref period) | Count months worked in the annual primary job during the last 12 months, even if the job has ended. |
| Labor | `wage_total_year` | Annualized total wage,<br>primary job (12-mon ref period) |  |
| Labor | `contract_year` | Contract (12-mon ref period) |  |
| Labor | `healthins_year` | Health insurance<br>(12-mon ref period) |  |
| Labor | `socialsec_year` | Social security<br>(12-mon ref period) |  |
| Labor | `union_year` | Union membership<br>(12-mon ref period) |  |
| Labor | `firmsize_l_year` | Firm size (lower bracket),<br>primary job (12-mon ref period) |  |
| Labor | `firmsize_u_year` | Firm size (upper bracket),<br>primary job (12-mon ref period) |  |
| Labor | `empstat_2_year` | Employment status,<br>secondary job<br>(12-mon ref period) | Annual secondary job details require evidence for that job and lstatus_13_year == 1. Never copy primary-job answers or apply the own-consumption agriculture proxy to a secondary job. |
| Labor | `empstat_icse18_1d_2_year` | ICSE-18-A employment status, one-digit group, secondary job, 12-month reference period | Code only the broad group supported by the source. A two-digit code is not required. |
| Labor | `empstat_icse18_2d_2_year` | ICSE-18-A employment status, two-digit category, secondary job, 12-month reference period | The first digit must agree with the one-digit group. Leave missing when detailed evidence is unavailable. |
| Labor | `workloc_2_year` | Workplace location, secondary job, 12-month reference period | Map the recorded workplace category; do not infer a usual or main location. Use 9 only for explicit unknown/nonresponse; otherwise unsupported or skipped responses are missing. |
| Labor | `job_tenure_l_2_year` | Tenure in current job, lower limit, secondary job, 12-month reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `job_tenure_u_2_year` | Tenure in current job, upper limit, secondary job, 12-month reference period | Elapsed tenure in the ongoing identified job, not months worked in the last year. Exact values are repeated in both fields; brackets are lower/upper limits; open upper limits are missing. |
| Labor | `ocusec_2_year` | Sector of activity, secondary job<br>(12-mon ref period) |  |
| Labor | `industry_orig_2_year` | Original industry code,<br>secondary job<br>(12-mon ref period) |  |
| Labor | `industrycat_isic_2_year` | ISIC code of the classification, secondary job (12 month ref period) | Follow industrycat_isic: store division 01 as "0100" when supported by the annual second job's data. No main-job proxy. |
| Labor | `industrycat10_2_year` | 1 digit industry classification,<br>secondary job<br>(12-mon ref period) |  |
| Labor | `industrycat4_2_year` | 4-category industry classification,<br>secondary job<br>(12-mon ref period) |  |
| Labor | `occup_orig_2_year` | Original occupational classification, secondary job (12-mon ref period) |  |
| Labor | `occup_isco_2_year` | ISCO code of the classification, secondary job (12 month ref period) | Follow occup_isco: store sub-major group 63 as "6300" when supported by the annual second job's data. No main-job proxy. |
| Labor | `occup_skill_2_year` | Skill level based on ISCO standard | https://ilostat.ilo.org/resources/concepts-and-definitions/classification-occupation/ |
| Labor | `occup_2_year` | 1 digit occupational classification,<br>secondary job<br>(12-mon ref period) |  |
| Labor | `wage_no_compen_2_year` | last wage payment, secondary job,<br>excl. bonuses, etc.<br>(12-mon ref period) |  |
| Labor | `unitwage_2_year` | Time unit of last wages payment,<br>secondary job<br>(12-mon ref period) |  |
| Labor | `whours_act_2_year` | Hours actually worked in reference week, secondary job, 12-month reference period | Use actual hours for a specific week linked to this job. Confirmed full-week absence is zero; unknown hours or a job that ended before that week mean missing. |
| Labor | `whours_usu_2_year` | Usual weekly hours, secondary job, 12-month reference period | Retain usual weekly hours explicitly reported for this job even if it has ended. Do not substitute actual hours or annual totals. |
| Labor | `wmonths_2_year` | Months worked in the last 12 months,<br>secondary job<br>(12-mon ref period) | Count months worked in the annual secondary job during the last 12 months, even if the job has ended. |
| Labor | `wage_total_2_year` | Annualized total wage,<br>secondary job<br>(12-mon ref period) |  |
| Labor | `firmsize_l_2_year` | Firm size (lower bracket),<br>secondary job<br>(12-mon ref period) |  |
| Labor | `firmsize_u_2_year` | Firm size (upper bracket),<br>secondary job<br>(12-mon ref period) |  |
| Labor | `t_hours_others_year` | Annualized hours worked<br>in all but primary and secondary jobs<br>(12-mon ref period) |  |
| Labor | `t_wage_nocompen_others_year` | Annualized wage in all<br>but primary & secondary jobs<br>excl. bonuses, etc.<br>(12-mon ref period) |  |
| Labor | `t_wage_others_year` | Annualized wage in all<br>but primary and secondary jobs<br>(12-mon ref period) |  |
| Labor | `t_hours_total_year` | Annualized hours worked in all jobs<br>(12-mon ref period) |  |
| Labor | `t_wage_nocompen_total_year` | Annualized wage in all jobs<br>excl. bonuses, etc.<br>(12-mon ref period) |  |
| Labor | `t_wage_total_year` | Annualized total wage for all jobs<br>(12-mon ref period) |  |
| Labor | `njobs` | Total number of jobs | This and the following three variable in GMD codify the so called "Total Labor Income". The note in the guidelines states:<br><br>Total Labor income will be created based on either the 7 days or 12 months reference period variables or a combination of both. Harmonizers should make sure that all jobs are included and none of them are double counted. |
| Labor | `t_hours_annual` | Total hours worked in all jobs<br>in the previous 12 months |  |
| Labor | `linc_nc` | Total annual wage income in all<br>jobs, excl. bonuses, etc. | Difference to t_wage_nocompen_total_year? |
| Labor | `laborincome` | Total annual individual labor income<br>in all jobs, incl. bonuses, etc. | Difference to t_wage_total_year? |
