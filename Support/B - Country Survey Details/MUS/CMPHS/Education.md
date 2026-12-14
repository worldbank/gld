# Education in the Mauritius CMPHS

In most CMPHS rounds, the **school-grade question stops at secondary school**. It tells us, for example, whether someone passed Form V, but not whether they later studied for a diploma or a degree. GLD starts with the school grade and uses the separate **qualification/course** question to identify study above secondary: `educat7 = 6` for a qualification above secondary but below university, and `educat7 = 7` for university study, incomplete or complete. See the [2010 questionnaire, Q1.8 and Q1.10](https://statsmauritius.govmu.org/Documents/Census_and_Surveys/cmphs/quest/CMPHS_Quest_Yr10_B1.pdf).

There are two exceptions to this question structure. In **1999**, the school-level variable `q304edulevel` itself identifies tertiary study (`301-399`), which GLD maps to `7`. Those are **school-level codes**, not the three-digit **course codes** described below. In the **2020 phone interviews**, one education question records the qualification level directly.

## Evidence for study above secondary

The early CMPHS reports distinguish a **post-secondary diploma** from a **university degree**. The raw course codes reproduce the published sample counts:

| Survey evidence | Post-secondary, below university (`educat7 = 6`) | University study (`educat7 = 7`) |
|---|---|---|
| [2001 CMPHS report, Table 3](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2002/EI0384/ESI%200384.pdf#page=4) | **430** people had a `4xx` course code. The report counts 430 diplomas above the Higher School Certificate but below a first university degree. | **592** had a `5xx` course code. The report counts 592 in its university-degree category. |
| [2002 CMPHS report, Tables 4 and 5](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2003/EI0422/ESI%200422.pdf#page=5) | **511** had `4xx`: 395 who had finished their studies and 116 still studying for a diploma. | **724** had `5xx`: 455 who had finished degree-level studies and 269 still studying. |

GLD counts **university study, not just graduates**. In 2002, one additional respondent had no main course code but explicitly reported an IT degree in Q5.9. The harmonized university count is therefore **725**, one above the main-course total.

## Reading the three-digit course codes, 2001-2010

Read a code such as `338` as **`3` (level) + `38` (field)**. For vocational and technical training, the [Mauritius census coding manual, pp. 7-8 of the PDF](Utilities/MUS_1990_Census_Education-Coding-Manual.pdf#page=7) defines the levels; its [course grid](Utilities/MUS_1990_Census_Education-Coding-Manual.pdf#page=19) gives the combinations. These are national census coding references, not a labeled 2010 CMPHS code list: the 2010 CMPHS coding guide, Q1.10 refers coders to a separate list. The CMPHS reports above and the later survey instructions provide survey-specific evidence for the split.

| First digit | Meaning in the old scheme | How GLD uses the course code |
|---|---|---|
| `1xx` | Elementary vocational or technical training. | Retain the school-grade classification; the course alone does not establish study above secondary. |
| `2xx` | Preliminary vocational or technical training. | Same treatment as `1xx`. |
| `3xx` | Lower-intermediate vocational or technical training, between the School Certificate (SC) and Higher School Certificate (HSC) levels. | Retain the school-grade classification. This is secondary-level training, not evidence of a post-secondary diploma. |
| `4xx` | Higher-intermediate vocational or technical training, above HSC but below a first university degree. | `educat7 = 6`. |
| `5xx` | University degree-level study in the early reports; identified as undergraduate study in the 2006-2008 instructions. | `educat7 = 7`. |
| `6xx` | Postgraduate study in the 2006-2008 instructions. | `educat7 = 7` where this code is used in 2006-2010. |

For example, **`338` and `438` both indicate computing**. The last two digits, `38`, identify the field; the first digit tells us that only `438` is above secondary in this scheme. Changing the field instead gives `339`: still lower-intermediate training, but in other mathematics, statistics or computer science. See the [2000 census field list, Appendix VI](Utilities/MUS_2000_Census_Educational-Characteristics.pdf#page=193). In the [2002 CMPHS report, p. 4](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2003/EI0422/ESI%200422.pdf#page=4), the 926 former students with vocational or technical certificates are accounted for by 25 with `1xx`, 71 with `2xx` and 830 with `3xx`; the report counts diplomas and degrees separately.

For **2003-2005**, the diploma/degree split is carried forward from 2001-2002 rather than independently verified against degree-only totals. The 2006, 2007 and 2008 instructions explicitly distinguish undergraduate (`5`) from postgraduate (`6`) study. GLD carries this interpretation forward to **2009-2010**, when the same three-digit series continues.

## The 2010-2011 classification break

The 2011 CMPHS coding guide, Q1.10 explicitly records the change to the National Standard Classification of Education (NSCED-97): the course code went from three to four digits. The first digit still gives the level and the remaining digits give the field, but **the level codes changed meaning**.

| GLD category | Through 2010: three-digit course codes | From 2011: leading digit of the new course code |
|---|---|---|
| `6`: above secondary, below university | `4xx` | `4` or `5` (certificate or diploma) |
| `7`: university incomplete or complete | `5xx`, plus `6xx` where used | `6`, `7` or `8` (degree level and above) |

**Do not carry a leading `5` across the break:** in 2010 it signaled university study; in 2011 it belonged to the below-university group. Nor is there a one-to-one conversion based on field alone. Among people aged 16+, the weighted share with a secondary-complete **school grade** rose from 34.65% in 2010 to 35.53% in 2011. After accounting for qualifications, the share classified as **secondary complete** fell from 23.49% to 21.00%, while **above secondary but below university** rose from 4.15% to 8.71%. The two GLD categories are therefore not directly comparable across the break; the data do not establish which individual courses were reclassified.

The 2011 course format continues through 2019 and in 2020 Q1. The 2021 file uses the same leading-digit mapping as 2019; the delivered codes lengthen to five digits in 2022 and seven in 2023. The separate 2020 phone forms use `40` (certificate) and `50` (diploma) for GLD category 6, and `60` (degree), `70` (master's) and `80` (MPhil/PhD) for category 7. Use the [GLD annual weight](Survey%20weights%20in%20the%202020%20CMPHS.md) for annual comparisons in 2020.

## Sharp changes between 2021 and 2022

A comparison of harmonized education levels in 2021, 2022 and 2023 shows two sharp changes in 2022. Among people aged 16 or older, the weighted share with education **above secondary but below university** (`educat7 = 6`) fell from 15.5% to 9.0%, then recovered to 13.0% in 2023. The share with **incomplete secondary education** (`educat7 = 4`) moved in the opposite direction: 23.9%, 30.7% and 24.1%. Both movements are visible in the raw course and grade responses, rather than resulting from a change in how GLD assigns these categories.

![Weighted shares of people aged 16 or older in 2021, 2022 and 2023: secondary incomplete peaks in 2022 while education above secondary but below university dips.](Utilities/MUS_CMPHS_educat7_2021-2023.svg)

**What fell: reported qualifications.** The table shows weighted counts and percentages of the full population aged 16 or older, including those with missing education.

| Survey response | 2021 | 2022 | 2023 |
|---|---:|---:|---:|
| Reported past additional study (`whenstudied = 4`) | 197,085 (19.9%) | 142,817 (14.4%) | 231,169 (23.3%) |
| Any positive course code (`qualific > 0`, excluding missing) | 231,746 (23.4%) | 183,283 (18.5%) | 281,251 (28.4%) |
| Certificate-level course (leading `4`) | 96,288 (9.7%) | 41,338 (4.2%) | 71,140 (7.2%) |
| Diploma-level course (leading `5`) | 56,493 (5.7%) | 47,944 (4.8%) | 57,540 (5.8%) |
| **Higher than secondary but below university (leading `4` or `5`; `educat7 = 6`)** | 152,781 (15.5%) | 89,282 (9.0%) | 128,680 (13.0%) |

Most of the decline came from certificate-level courses, not diplomas. The difference is visible one question earlier: fewer respondents reported having undertaken additional study in the past. All 3,779 respondents who reported current or past additional study in the 2022 sample had a positive course code. The decline was not due to missing codes for people who reported such study.

**What rose: regular Grades 9 and 10.** The table shows unweighted respondent counts, with percentages of the full age-16+ sample in parentheses. It includes only respondents who remained in secondary incomplete after GLD accounted for their course. For example, someone reporting Grade 10 and a certificate-level course is counted in category 6, not in the Grade 10 row. The [2022 questionnaire, Q1.10-Q1.12](https://statsmauritius.govmu.org/Documents/Census_and_Surveys/cmphs/quest/CMPHS_Questionnaire_Yr22_191022.pdf#page=4) records grade and course separately.

| School grade | Raw `educlevel` code (2021 / 2022 / 2023 if changed) | 2021 | 2022 | 2023 |
|---|---|---:|---:|---:|
| Grade 7, regular | `21` | 268 (1.3%) | 303 (1.3%) | 307 (1.1%) |
| Grade 7, extended | `22` | 16 (0.1%) | 15 (0.1%) | 43 (0.1%) |
| Grade 8, regular | `23` | 563 (2.7%) | 772 (3.2%) | 590 (2.0%) |
| Grade 8, extended | `24` | 81 (0.4%) | 90 (0.4%) | 128 (0.4%) |
| Grade 9, regular | `25` | 1,087 (5.2%) | 1,844 (7.6%) | 1,457 (5.0%) |
| Grade 9, extended | `26` | 233 (1.1%) | 222 (0.9%) | 488 (1.7%) |
| Grade 10, regular | `27` | 1,437 (6.8%) | 2,372 (9.8%) | 2,252 (7.7%) |
| Grade 10, extended/pre-vocational | `32 / 28 / 28` | 105 (0.5%) | 125 (0.5%) | 203 (0.7%) |
| Grade 11, not passed or still attending | `28 / 31 / 31` | 1,214 (5.8%) | 1,396 (5.8%) | 1,655 (5.7%) |
| **Total secondary incomplete** | | 5,004 (23.8%) | 7,139 (29.5%) | 7,123 (24.4%) |
| Full sample aged 16+ | | 21,056 | 24,187 | 29,182 |

Regular Grades 9 and 10 accounted for 1,692 of the 2,135 additional respondents classified as secondary incomplete in 2022. Neither grade changed code or meaning. Even before taking courses into account, the unweighted share reporting an incomplete-secondary grade rose from 27.1% to 31.0% and then fell to 26.6%.

In 2023 it was the **share**, not the number, classified as secondary incomplete that fell sharply: the count barely changed (7,139 to 7,123), while the sample grew. The files do not establish why 2022 differs. Differences in which households responded or in how grades and courses were reported are possible explanations. The [survey introduction](1.%20Introduction%20to%20Mauritius%20CMPHS.md) documents the smaller household samples in 2021 and 2022 and the January 2023 sampling redesign; neither establishes the cause of the education pattern.

## Primary and secondary completion

**No education is not the same as a missing grade.** For people aged 5+ in the 1999 and 2001-2009 rounds, GLD uses the explicit never-attended response when grade and course are blank and the person reports no other studies. In 2013-2019, this rule also captures people who never attended school but can read and write. In 2021, reporting no additional coursework does not establish that a person never attended school: if they attended but the grade is unknown, attainment stays missing.

**Primary completion.** GLD classifies former pupils whose last grade was Standard VI (Grade 6) as **primary complete** (`educat7 = 3`), even if they did not pass the exam. Pupils still in Grade 6 are **primary incomplete** (`educat7 = 2`). This is a measure of attainment, not an exam pass rate.

The 1999 and 2001-2003 rounds report the grade but not the exam result. From 2004, code `16` combines pupils still in Grade 6 with those who left without passing. GLD uses school attendance to distinguish the two groups. Code `17` indicates a pass and counts as complete unless the respondent is still attending Grade 6. In 2011, these codes are the last two digits of the education variable. In 2020, attendance code `2` identifies former pupils in the first quarter but current pupils in the phone rounds.

Among respondents aged 16 or older, the unweighted share classified as primary complete was **27.8% in 2003** and **28.3% in 2004**. Requiring an exam pass in 2004 would reduce that year's share to 9.8%, a distinction the 2003 survey cannot make.

**Secondary completion.** GLD uses the Form V exam result when the survey reports it.

| Survey years | How GLD identifies secondary completion |
|---|---|
| 1999 and 2001-2003 | For former pupils, Form V is a proxy for secondary completion. Current Form V pupils and those who report Form IV are coded incomplete. Reaching Form VI counts as secondary complete. |
| 2004-2005 | The questionnaire distinguishes Form V not passed or still attending (`25`) from passed (`26`). Passing Form V or reaching Form VI counts as secondary complete. |
| 2006-2021 | The same rule applies, including the 2020 phone rounds. Form V passed is `29`. Form IV, including the pre-vocational track where identified, and Form V not passed or still attending are secondary incomplete. |
| 2022-2023 | The meaning is unchanged, but Form V not passed or still attending is now `31`, and passed is `32`. In 2023 a separate code (`35`) identifies a pass with fewer than five credits; both pass codes count as secondary complete. |

See the 2005 coding manual, the 2013 data dictionary and the 2023 questionnaire, Q1.10.
