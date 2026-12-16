# Education in the Mauritius CMPHS

Mauritius has six years of primary education (Grades 1 to 6) and up to seven years of secondary education (Grades 7 to 13). Grades 7 to 9 (Forms I to III) make up lower secondary education. In the academic stream, pupils spend Grades 10 and 11 (Forms IV and V) preparing for the Cambridge School Certificate (SC). They sit the O Level examinations at the end of Grade 11.

After Grade 11, pupils may leave school, enter technical or vocational training, or continue in secondary school for two more years. These two years together are called Form VI. Grade 12 is Lower VI and Grade 13 is Upper VI. At the end of Grade 13, pupils sit the Cambridge Higher School Certificate (HSC) examinations, which include A Level subjects.

## Nuances in mapping to GLD education levels

In most CMPHS rounds, the question on education level covers schooling through Grade 13 (Upper VI). The highest GLD category this question alone can identify is secondary complete (`educat7 = 5`). To identify post-secondary attainment, GLD uses a separate question on qualifications and courses.

| GLD category (`educat7`) | Highest level reported in the CMPHS |
|---|---|
| 1. No education | No schooling or pre-primary education only |
| 2. Primary incomplete | Grades 1 to 5, or still attending Grade 6 |
| 3. Primary complete | Left school at Grade 6 (Standard VI), with or without an exam pass |
| 4. Secondary incomplete | Grades 7 to 9 (Forms I to III) |
| 5. Secondary complete | Grade 10 (Form IV) in the regular or extended (pre-vocational) stream, or Grades 11 to 13 |
| 6. Higher than secondary but not university | Certificate or diploma above secondary school but below degree level |
| 7. University incomplete or complete | Undergraduate or postgraduate study |

**Primary education.** Before 2004, the CMPHS recorded whether pupils had left school at Grade 6 (Standard VI), but not whether they had passed the final exam. From 2004 onwards, the survey distinguishes between those who passed and those who did not. To keep the series comparable, GLD classifies both groups as primary complete (`educat7 = 3`). Pupils still attending Grade 6 are primary incomplete (`educat7 = 2`).

For comparison with [ILOSTAT](https://ilostat.ilo.org/methods/concepts-and-definitions/classification-education/), combine the two GLD primary categories. In 2023, the combined share of people aged 25 and over was 28.9% in GLD and 29.0% in ILOSTAT. ILOSTAT does not report the two categories separately.

Users who require an exam pass for primary completion can reclassify former Grade 6 pupils without a pass as primary incomplete for 2004-2023. In the [2023 questionnaire](Utilities/MUS_2023_CMPHS_Q-Household.pdf#page=5), code `16` covers both current Grade 6 pupils and those who finished without passing. Code `17` denotes a pass. In the 2023 GLD file, restricting the recode to `educat7 == 3` excludes current pupils:

```stata
clonevar educat7_strict = educat7
replace educat7_strict = 2 if educat7 == 3 & educat_orig == "16"
```

For 2004-2012, use the original schooling variable where `educat_orig` records a course code rather than the grade.

**Secondary education.** GLD counts attendance in either Form IV stream as secondary complete, even if the pupil has not finished the year or passed the School Certificate exam.

**Post-secondary education.** In 1999, the education level question also identified university study. In 2020, the first-quarter questionnaire asked about qualifications separately, while the telephone interviews recorded certificates, diplomas and degrees in the education level question.

### Changes in course classification

In 2011, the CMPHS switched from three-digit to four-digit course codes. A leading `5` now identifies a diploma rather than undergraduate study.

From 2001 to 2010, GLD classifies `4xx` courses below university level (`educat7 = 6`) and `5xx` courses as university study (`educat7 = 7`). The 2006 to 2008 coding guides (question 1.10) distinguish undergraduate (`5xx`) from postgraduate (`6xx`) study. Both count as university study. GLD applies the same rule in 2009 and 2010 because the guides for those years do not specify the split.

From 2011, GLD groups certificates and diplomas (codes beginning with `4` or `5`) below university level and degree programmes (`6`, `7` or `8`) at university level. Among employed people aged 15 to 64, the share below university level but above secondary school rose from 5.63% in 2010 to 11.64% in 2011. The share with some university education changed little, from 8.23% to 8.52%.

**Comparison with [ILOSTAT](https://rplumber.ilo.org/data/indicator/?id=EMP_TEMP_SEX_AGE_EDU_NB_A&ref_area=MUS&timefrom=2006&timeto=2012&type=code&format=.csv).** For employed people aged 15 to 64, the weighted count for `5xx` matches the ILOSTAT count for short-cycle tertiary education (ISCED 5) to within one person each year from 2006 to 2010. This explains why the GLD university share in 2010 was 8.23%, compared with 1.49% for ISCED levels 6 to 8 in ILOSTAT. ILOSTAT has no comparable estimate for 2011.

### Unexplained changes

In 2022, the share of people aged 15 and over with incomplete secondary education rose from 10.8% in 2021 to 14.4%. It fell to 11.1% in 2023. Over the same period, the share with post-secondary education below university level fell from 15.2% to 8.9%, then rose to 12.8%.

![Weighted shares of people aged 15 and over in 2021, 2022 and 2023. Incomplete secondary education: 10.8%, 14.4% and 11.1%. Post-secondary education below university level: 15.2%, 8.9% and 12.8%.](Utilities/MUS_CMPHS_educat7_2021-2023.svg)

**Incomplete secondary education.** Most of the increase came from people who reported regular Grade 9 as their highest grade and no higher qualification. Their share of the population aged 15 and over rose from 5.3% to 8.7%, then fell to 5.7%.

| Highest grade and stream | 2021 | 2022 | 2023 |
|---|---:|---:|---:|
| Grade 7, regular | 1.2% | 1.1% | 1.0% |
| Grade 7, extended | 0.1% | 0.1% | 0.1% |
| Grade 8, regular | 2.6% | 3.1% | 2.0% |
| Grade 8, extended | 0.4% | 0.4% | 0.4% |
| Grade 9, regular | 5.3% | 8.7% | 5.7% |
| Grade 9, extended | 1.2% | 1.0% | 1.8% |
| **Secondary incomplete (4)** | **10.8%** | **14.4%** | **11.1%** |

**Post-secondary education below university level.** The decline was concentrated in certificate courses. The share reporting a certificate course fell from 9.6% in 2021 to 4.1% in 2022, compared with a fall from 5.6% to 4.8% for diplomas.

| Course level | 2021 | 2022 | 2023 |
|---|---:|---:|---:|
| Certificate (codes beginning with `4`) | 9.6% | 4.1% | 7.1% |
| Diploma (codes beginning with `5`) | 5.6% | 4.8% | 5.7% |
| **Higher than secondary but not university (6)** | **15.2%** | **8.9%** | **12.8%** |

*Both tables show weighted percentages of all people aged 15 and over, including those with missing education information. Totals may differ from the sum of the rows due to rounding.*

The same GLD rules apply in all three years. In [2022](Utilities/MUS_2022_CMPHS_Q-Household.pdf#page=4), everyone aged 15 and over who reported additional studies had a course code. The survey data do not explain why the share reporting certificate courses fell or why the share reporting regular Grade 9 rose that year.
