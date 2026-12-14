# Education in the Mauritius CMPHS

## The education system in Mauritius

Children in Mauritius generally spend two years in pre-primary education and six years in primary school. General secondary education lasts up to seven years. Pupils sit for the School Certificate (SC) at the end of Grade 11. Those who continue for another two years sit for the Higher School Certificate (HSC) at the end of Grade 13. See the [Ministry of Education, Education Card 2020](Utilities/MUS_2020_Education-Card.pdf#page=4).

The [2023 CMPHS questionnaire (Q1.10)](Utilities/MUS_2023_CMPHS_Q-Household.pdf#page=5) uses both the earlier class names and the corresponding grade numbers. Form VI covers two school years, Lower VI and Upper VI.

| Level | Class | Grade | Certificate at the end of the stage |
|---|---|---|---|
| Primary | Standards I to VI | 1 to 6 | Certificate of Primary Education (CPE) through 2016, Primary School Achievement Certificate (PSAC) from 2017 |
| Lower secondary | Forms I to III | 7 to 9 | National Certificate of Education (NCE) under the nine-year system |
| Secondary | Forms IV and V | 10 and 11 | School Certificate (SC) |
| Upper secondary | Lower VI and Upper VI | 12 and 13 | Higher School Certificate (HSC) |

In 2017, Mauritius introduced [Nine-Year Continuous Basic Education](Utilities/MUS_2018_Education-Statistics.pdf#page=4). The first six years are spent in primary school and the remaining three in lower secondary school. The CMPHS distinguishes between regular and extended classes because pupils in the [Extended Programme](https://education.govmu.org/Pages/Education%20Sectors/Secondary%20Education/The-Extended-Programme.aspx) cover the Grades 7 to 9 curriculum over four years instead of three.

Students can also enter [technical and vocational education](https://education.govmu.org/Pages/Education%20Sectors/Secondary%20Education/Secondary-Education-.aspx) after Grade 9, 11 or 13. A vocational certificate therefore does not necessarily indicate education beyond secondary school. Students who pass the HSC can [continue their studies at a polytechnic or a higher education institution](Utilities/MUS_2020_Education-Card.pdf#page=4).

## Mapping of education levels to the GLD

In most rounds, the question on the highest class attended covers schooling only up to Form VI. For example, a university graduate and a person who left school after the HSC may both report Upper VI. To distinguish between them, the GLD also uses the question on other educational qualifications. For those still studying, the survey records the course they are attending. See the [2010 questionnaire, Q1.8 and Q1.10](Utilities/MUS_2010_CMPHS_Q-Household-B1.pdf#page=2) and the [2023 questionnaire, Q1.10 to Q1.12](Utilities/MUS_2023_CMPHS_Q-Household.pdf#page=5).

| GLD category (`educat7`) | Corresponding level in the CMPHS |
|---|---|
| 1. No education | No schooling or pre-primary education only |
| 2. Primary incomplete | Standards I to V, or currently attending Standard VI |
| 3. Primary complete | Left school at Standard VI, whether or not the pupil passed the examination |
| 4. Secondary incomplete | Forms I to IV, including the pre-vocational and extended programmes, or Form V without a pass |
| 5. Secondary complete | Passed Form V or attended Form VI |
| 6. Higher than secondary but not university | A course or qualification classified above secondary but below degree level |
| 7. University incomplete or complete | Undergraduate or postgraduate study, whether completed or not |

Where a course indicates study above secondary school, the GLD uses the level of the course rather than the school grade. Two rounds differ from the usual question format. In 1999, codes `301` to `399` in the school question (`q304edulevel`) identify tertiary study. These are distinct from the three-digit course codes used from 2001. In the 2020 telephone interviews, respondents reported the level of their qualification directly.

A missing grade does not by itself indicate that a person never went to school. In 1999 and 2001-2009, for example, the GLD uses the responses on school attendance and other studies to identify people aged five or older who never attended school and reported no other studies. In 2013-2019 this includes respondents who could read and write. In 2021, if a person attended school but the grade is unknown, a response of "never" to the question on other studies is insufficient to assign a level.

### Primary and secondary completion

In 1999 and 2001-2003 the survey records the last class attended but does not distinguish pupils who passed the examination from those who did not. From 2004, the survey distinguishes a pass in Standard VI (code `17`) from two other situations recorded together under code `16`: the pupil is still in Standard VI or left school at the end of that year without passing.

For comparability with the earlier rounds, the GLD uses school attendance to distinguish these two cases. A pupil still in Standard VI is classified as primary incomplete. A former pupil whose last class was Standard VI is classified as primary complete. Among respondents aged 16 and over, the unweighted share classified as primary complete was 27.8% in 2003 and 28.3% in 2004. A requirement to have passed the examination in 2004 would have reduced the latter share to 9.8%.

For secondary education, the GLD uses the School Certificate at the end of Form V as the threshold. A pupil who passed Form V and a pupil who went on to Form VI are both classified as secondary complete. Neither needs to have passed the HSC.

The codes below refer to the school grade. In 2011 the grade is recorded in the last two digits of the education variable.

| Survey years | Form V, still attending or not passed | Form V, passed |
|---|---|---|
| 1999 and 2001-2003 | Current Form V pupils | A pass is not separately identified. The GLD classifies former pupils who left school at Form V as secondary complete. |
| 2004-2005 | `25` | `26` |
| 2006-2021 | `28` | `29` |
| 2022 | `31` | `32` |
| 2023 | `31` | `32` (at least five credits) or `35` (fewer than five credits) |

The [2022](Utilities/MUS_2022_CMPHS_Q-Household.pdf#page=4) and [2023](Utilities/MUS_2023_CMPHS_Q-Household.pdf#page=5) questionnaires illustrate the change in the pass categories. In the 2020 telephone rounds, attendance code `2` indicates a current pupil, whereas in the first quarter it indicates a former pupil.

### Qualifications and courses

[Table 3 of the 2001 CMPHS report](Utilities/MUS_2001_CMPHS_Results.pdf#page=4) distinguishes diplomas above the HSC but below a first university degree from university degrees. The numbers in the two categories match the counts of respondents with course codes beginning with `4` and `5`, respectively. The same correspondence holds in [2002, Tables 4 and 5](Utilities/MUS_2002_CMPHS_Results.pdf#page=5), when the report presents separate results for people who had completed their studies and those still studying.

| Survey year | Diploma, below degree level (`4xx`) | University study (`5xx`) |
|---|---:|---:|
| 2001 | 430 | 592 |
| 2002, completed studies | 395 | 455 |
| 2002, still studying | 116 | 269 |
| 2002, total | 511 | 724 |

One additional respondent in 2002 reported a degree in information technology in Q5.9 but had no course code. The GLD therefore classifies 725 respondents as having attended university.

From 2001 to 2010 the first digit of the three-digit course code identifies the level and the last two digits identify the field of study. For example, `338` and `438` both refer to computing. Only `438` indicates study above secondary school. The code `339` identifies a different field at the same level as `338`. The 2010 coding guide refers to a separate list of qualifications. As this list was not available, the interpretation below draws on the [census coding manual](Utilities/MUS_1990_Census_Education-Coding-Manual.pdf#page=7), its [course table](Utilities/MUS_1990_Census_Education-Coding-Manual.pdf#page=19), the [census list of fields of study](Utilities/MUS_2000_Census_Educational-Characteristics.pdf#page=193) and the CMPHS reports.

| Course code | Level of study | GLD classification |
|---|---|---|
| `1xx` | Elementary vocational or technical training | Based on school grade |
| `2xx` | Preliminary vocational or technical training | Based on school grade |
| `3xx` | Lower-intermediate training, between SC and HSC | Based on school grade |
| `4xx` | Higher-intermediate training, above HSC but below a first degree | Higher than secondary but not university |
| `5xx` | Degree-level study | University incomplete or complete |
| `6xx` | Postgraduate study, where identified from 2006 | University incomplete or complete |

[Section 6.4 of the 2002 report](Utilities/MUS_2002_CMPHS_Results.pdf#page=4) lists 926 former students with vocational or technical certificates separately from diploma and degree holders. In the survey, 25 had a code beginning with `1`, 71 with `2` and 830 with `3`. The GLD applies the 2001-2002 distinction between diplomas and degrees to 2003-2005. The 2006-2008 instructions distinguish undergraduate (`5`) and postgraduate (`6`) study. The same coding is used for 2009 and 2010.

## Change in the classification of courses in 2011

In 2011 the CMPHS adopted the National Standard Classification of Education (NSCED-97) for qualifications and courses. The 2011 coding guide (Q1.11) specifies four digits in place of three. The first digit still identifies the level, but its meaning changed. For example, a code beginning with `5` indicated university study in 2010 and a diploma below degree level in 2011.

| GLD category | 2001-2010: first digit | From 2011: first digit |
|---|---|---|
| 6. Higher than secondary but not university | `4` | `4` or `5` |
| 7. University incomplete or complete | `5` or, where applicable, `6` | `6`, `7` or `8` |

The change affects comparisons of secondary and post-secondary attainment. Among people aged 16 and over, the weighted share with a school grade corresponding to secondary completion rose from 34.65% in 2010 to 35.53% in 2011. Once qualifications are taken into account, the share classified as secondary complete fell from 23.49% to 21.00%, while the share above secondary but below university rose from 4.15% to 8.71%. The files do not identify which individual courses changed category.

The survey used four-digit codes in 2011-2019, in the first quarter of 2020 and in 2021. The codes have five digits in 2022 and seven in 2023, with the same first-digit classification. The 2020 telephone rounds use separate codes for certificates (`40`), diplomas (`50`), degrees (`60`), master's degrees (`70`) and MPhil or PhD studies (`80`). The first two correspond to category 6 and the remaining three to category 7. For annual estimates, see [Survey weights in the 2020 CMPHS](Survey%20weights%20in%20the%202020%20CMPHS.md).

## Note on the 2022 estimates

In 2022, the share of people aged 16 and over with education above secondary but below university fell from 15.5% to 9.0%. It rose to 13.0% in 2023. Over the same three years, the share with incomplete secondary education rose from 23.9% to 30.7% and fell back to 24.1%. Both changes are apparent in the responses to the questions on qualifications and school grades.

![Weighted shares of people aged 16 or older in 2021, 2022 and 2023: secondary incomplete peaks in 2022 while education above secondary but below university dips.](Utilities/MUS_CMPHS_educat7_2021-2023.svg)

Most of the decline in education above secondary was among respondents reporting certificate courses. The following table gives weighted counts and percentages of the population aged 16 and over, including people with missing education.

| Survey response | 2021 | 2022 | 2023 |
|---|---:|---:|---:|
| Reported past additional study (`whenstudied = 4`) | 197,085 (19.9%) | 142,817 (14.4%) | 231,169 (23.3%) |
| Any positive course code (`qualific > 0`, excluding missing) | 231,746 (23.4%) | 183,283 (18.5%) | 281,251 (28.4%) |
| Certificate-level course (leading `4`) | 96,288 (9.7%) | 41,338 (4.2%) | 71,140 (7.2%) |
| Diploma-level course (leading `5`) | 56,493 (5.7%) | 47,944 (4.8%) | 57,540 (5.8%) |
| **Higher than secondary but below university (leading `4` or `5`; `educat7 = 6`)** | 152,781 (15.5%) | 89,282 (9.0%) | 128,680 (13.0%) |

The decline in 2022 reflects fewer respondents reporting additional studies. All 3,779 respondents who reported current or past additional study that year had a course code.

The increase in incomplete secondary education was concentrated in regular Grades 9 and 10. The table below shows unweighted sample counts and percentages of all respondents aged 16 and over. It excludes respondents assigned a higher level on the basis of their course. The [2022 questionnaire, Q1.10 to Q1.12](Utilities/MUS_2022_CMPHS_Q-Household.pdf#page=4) records school grade and other qualifications separately.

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

Regular Grades 9 and 10 accounted for 1,692 of the 2,135 additional respondents classified as secondary incomplete in 2022. Even before taking courses into account, the unweighted share reporting an incomplete-secondary grade rose from 27.1% to 31.0% and then fell to 26.6%.

In 2023 the number classified as secondary incomplete changed little, from 7,139 to 7,123. The larger sample accounts for the fall in the percentage. The [survey introduction](1.%20Introduction%20to%20Mauritius%20CMPHS.md) describes the lower response rates in 2021 and 2022 and the sampling redesign in 2023. The available information does not establish whether either change explains the unusual distribution in 2022.
