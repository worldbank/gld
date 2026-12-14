# Labour status in the Mauritius CMPHS

This note describes how GLD constructs `lstatus` in the harmonized CMPHS. It does not assume that Statistics Mauritius applied the same coding in every published estimate.

## Employment

GLD counts people as employed if they worked during the past seven days or were temporarily absent from a job or business. In most rounds, GLD makes no distinction by reason for absence. For example, the [2023 questionnaire](Utilities/MUS_2023_CMPHS_Q-Household.pdf#page=7) asks why the person was absent (Q2.4), but all those who report a temporary absence go on to answer the questions about their job.

The [ILO standard (19th ICLS, paragraph 29)](https://www.ilo.org/wcmsp5/groups/public/---dgreports/---stat/documents/normativeinstrument/wcms_230304.pdf#page=9) uses the reason for absence to assess whether the person remains attached to the job. For annual leave or sick leave, the reason alone normally establishes job attachment. For a temporary layoff, for example, the standard calls for a further check on continued pay, the total duration of the absence, or both.

The [May-July 2020 telephone interviews](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2020/EI1553/RCMPHS_May-July%2020.pdf#page=10) were the exception. GLD counted people on sick leave, holiday or leave following the birth of a child as employed. For other reasons, GLD counted the person as employed only if they expected to return to the same job or business within three months of stopping work or continued to receive full or partial pay.

## Unemployment

To count as unemployed, a person must be **not employed and available to start work**. They must also meet at least one of three conditions: they looked for work, had a job or business due to start soon (*future starters*), or reported registration with an employment office.

A ✓ indicates that GLD uses the condition in that round. An X means the survey could not identify that group separately among people who did not report looking for work. Availability is required in every round.

| Year | Looking for work | Future starter | Employment office registration | Available to work |
|---|:---:|:---:|:---:|:---:|
| 1999 | ✓ | ✓ | X | ✓ |
| 2001-2002 | ✓ | X | X | ✓ |
| 2003-2004 | ✓ | ✓ | X | ✓ |
| 2005 to Q1 2020 | ✓ | ✓ | ✓ | ✓ |
| 2020 May-July (telephone) | ✓ | ✓ | X | ✓ |
| 2020 September, October and December (telephone) | ✓ | ✓ | ✓ | ✓ |
| 2021-2023 | ✓ | ✓ | ✓ | ✓ |

**Future starters.** In 2001 and 2002, people who had not looked for work went straight to the availability question (Q2.3 to Q2.11 in 2001 and Q3.3 to Q3.7 in 2002). Neither questionnaire asked why they had not looked for work. In the other rounds, starting a job or business soon was one of the reasons listed for not looking, as in the [2003 questionnaire](https://statsmauritius.govmu.org/Documents/Census_and_Surveys/cmphs/quest/CMPHS_Quest_Yr03.pdf#page=6).

**Employment office registration.** Before 2005, the survey asked about registration only as a follow-up to job search. It could not identify registered people who had not looked for work. From 2005 to 2019 and in the September, October and December 2020 interviews, GLD uses current registration. In Q1 2020 and 2021-2023, GLD uses registration in the previous four weeks. The May-July 2020 interviews did not ask about registration.

**Availability.** In 2015-2016 and 2019, people who had not looked for work were first asked whether they would have liked to work (Q2.34 and Q2.32, respectively). In 2017-2018, they were asked whether they were available to work (Q2.32). In all five rounds, GLD uses the separate question on whether they could have started work during the reference week (Q2.36 in 2015-2016 and Q2.34 in 2017-2019).

## Underemployment

In 2013-2019 and 2021-2023 the regular CMPHS asks employed respondents who were available for extra work whether they looked for additional or alternative work with more hours. GLD uses that answer as a proxy for wanting more hours: Yes is 1 and No is 0. A skipped or unanswered search question remains missing, including when a respondent was not available and therefore was not asked. People who were not employed are outside the measure. This is not the official time-related underemployment rate: GLD does not impose a weekly hours threshold.

## Comparing Rounds

The GLD labour module usually starts at age 12 in regular rounds, although some extracts cover only ages 16 and older and the 2013 module starts at age 16. In 2020, the Q1 module starts at age 12 and the phone modules cover ages 16-64. The May-July phone files exclude full-time students.

Use a consistent age group for comparisons. Use `weight_q` for Q1 and `weight_m` for individual phone months. The separate `weight_annual` is an imputed weight for annual estimates at ages 16 and older. It weights the observed rounds by their record counts, without filling gaps in population or calendar coverage. See [Survey weights in the 2020 CMPHS](Survey%20weights%20in%20the%202020%20CMPHS.md).

The table compares GLD, Statistics Mauritius reports, and ILOSTAT for each available round. GLD estimates use ages 16 and older. The employment-to-population ratio uses the working-age population; the unemployment rate uses the labour force. Where survey weights are unavailable, GLD rates are unweighted and weighted counts are not shown. Official figures are from Statistics Mauritius CMPHS results and [labour statistics releases](https://statsmauritius.govmu.org/Pages/Statistics/By_Subject/Labour/Arch_Labour.aspx); for example, the [2023 annual report](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2024/EI1787/LF_Emp_Unemp_Yr23_200524.pdf#page=2) gives the 2022 and 2023 figures used here. The international comparison uses annual Mauritius observations from [ILOSTAT](https://ilostat.ilo.org/data/). Age coverage and publication revisions can differ; `n/a` means no comparison figure is shown.

| Year | Employed (employment-to-population ratio) | Unemployed (unemployment rate) | Working-age population |
|---|---|---|---|
| 1999 | GLD: No weight (55.6% unweighted)<br>Official: n/a<br>ILOSTAT: 480,500 (52.2%) | GLD: No weight (8.2% unweighted)<br>Official: n/a<br>ILOSTAT: n/a | GLD: No weight<br>Official: n/a<br>ILOSTAT: n/a |
| 2001 | GLD: No weight (52.5% unweighted)<br>Official: n/a<br>ILOSTAT: 454,636 (52.7%) | GLD: No weight (9.1% unweighted)<br>Official: n/a<br>ILOSTAT: 45,731 (9.1%) | GLD: No weight<br>Official: n/a<br>ILOSTAT: 862,324 |
| 2002 | GLD: No weight (53.2% unweighted)<br>Official: n/a<br>ILOSTAT: 470,052 (53.9%) | GLD: No weight (8.2% unweighted)<br>Official: n/a (7.2%)<br>ILOSTAT: 42,013 (8.2%) | GLD: No weight<br>Official: n/a<br>ILOSTAT: 872,126 |
| 2003 | GLD: No weight (57.3% unweighted)<br>Official: n/a<br>ILOSTAT: 507,415 (57.5%) | GLD: No weight (6.0% unweighted)<br>Official: n/a (7.7%)<br>ILOSTAT: 31,837 (5.9%) | GLD: No weight<br>Official: n/a<br>ILOSTAT: 882,512 |
| 2004 | GLD: 475,230 (54.1%)<br>Official: 487,000 (53.3%)<br>ILOSTAT: 486,710 (54.4%) | GLD: 43,423 (8.4%)<br>Official: 45,100 (8.5%)<br>ILOSTAT: 44,270 (8.3%) | GLD: 878,874<br>Official: 913,600<br>ILOSTAT: 894,770 |
| 2005 | GLD: No weight (53.9% unweighted)<br>Official: 490,400 (52.9%)<br>ILOSTAT: 490,613 (54.1%) | GLD: No weight (9.8% unweighted)<br>Official: 52,100 (9.6%)<br>ILOSTAT: 51,644 (9.5%) | GLD: No weight<br>Official: 926,200<br>ILOSTAT: 906,652 |
| 2006 | GLD: 484,251 (53.9%)<br>Official: 498,600 (54.2%)<br>ILOSTAT: 484,251 (53.9%) | GLD: 48,128 (9.0%)<br>Official: 49,800 (9.1%)<br>ILOSTAT: 48,128 (9.0%) | GLD: 898,256<br>Official: 919,300<br>ILOSTAT: 898,256 |
| 2007 | GLD: 482,620 (53.4%)<br>Official: 502,100 (53.9%)<br>ILOSTAT: 482,645 (53.4%) | GLD: 44,694 (8.5%)<br>Official: 46,800 (8.5%)<br>ILOSTAT: 44,694 (8.5%) | GLD: 903,894<br>Official: 932,100<br>ILOSTAT: 903,986 |
| 2008 | GLD: 493,659 (54.1%)<br>Official: 519,000 (54.9%)<br>ILOSTAT: 493,659 (54.1%) | GLD: 38,128 (7.2%)<br>Official: 40,400 (7.2%)<br>ILOSTAT: 38,128 (7.2%) | GLD: 911,685<br>Official: 945,000<br>ILOSTAT: 911,685 |
| 2009 | GLD: 500,749 (54.2%)<br>Official: 524,800 (54.7%)<br>ILOSTAT: 500,791 (54.2%) | GLD: 39,236 (7.3%)<br>Official: 41,500 (7.3%)<br>ILOSTAT: 39,187 (7.3%) | GLD: 923,387<br>Official: 959,000<br>ILOSTAT: 923,430 |
| 2010 | GLD: 509,546 (54.7%)<br>Official: 536,100 (55.2%)<br>ILOSTAT: 509,592 (54.7%) | GLD: 42,212 (7.7%)<br>Official: 45,200 (7.8%)<br>ILOSTAT: 42,236 (7.7%) | GLD: 931,610<br>Official: 971,400<br>ILOSTAT: 931,704 |
| 2011 | GLD: 505,765 (54.0%)<br>Official: 536,700 (54.6%)<br>ILOSTAT: 505,765 (54.0%) | GLD: 42,702 (7.8%)<br>Official: 46,100 (7.9%)<br>ILOSTAT: 40,696 (7.4%) | GLD: 936,943<br>Official: 982,900<br>ILOSTAT: 936,943 |
| 2012 | GLD: 511,691 (54.1%)<br>Official: 511,700 (54.1%)<br>ILOSTAT: 511,691 (54.1%) | GLD: 43,830 (7.9%)<br>Official: 44,600 (8.0%)<br>ILOSTAT: 41,323 (7.5%) | GLD: 945,376<br>Official: 945,400<br>ILOSTAT: 945,376 |
| 2013 | GLD: 525,677 (55.2%)<br>Official: 525,700 (55.2%)<br>ILOSTAT: 525,676 (55.2%) | GLD: 43,941 (7.7%)<br>Official: 45,500 (8.0%)<br>ILOSTAT: 41,533 (7.3%) | GLD: 953,035<br>Official: 953,100<br>ILOSTAT: 953,035 |
| 2014 | GLD: 527,305 (55.3%)<br>Official: 530,900 (55.3%)<br>ILOSTAT: 530,927 (55.3%) | GLD: 43,861 (7.7%)<br>Official: 44,800 (7.8%)<br>ILOSTAT: 42,845 (7.5%) | GLD: 953,444<br>Official: 960,900<br>ILOSTAT: 960,885 |
| 2015 | GLD: 534,001 (55.6%)<br>Official: 538,300 (55.6%)<br>ILOSTAT: 538,411 (55.6%) | GLD: 44,929 (7.8%)<br>Official: 46,300 (7.9%)<br>ILOSTAT: 43,087 (7.4%) | GLD: 959,883<br>Official: 968,300<br>ILOSTAT: 968,340 |
| 2016 | GLD: 533,500 (55.2%)<br>Official: 538,600 (55.2%)<br>ILOSTAT: 538,620 (55.2%) | GLD: 41,077 (7.1%)<br>Official: 42,400 (7.3%)<br>ILOSTAT: 39,382 (6.8%) | GLD: 965,951<br>Official: 975,500<br>ILOSTAT: 975,503 |
| 2017 | GLD: 538,718 (55.4%)<br>Official: 545,100 (55.4%)<br>ILOSTAT: 545,134 (55.4%) | GLD: 40,597 (7.0%)<br>Official: 41,800 (7.1%)<br>ILOSTAT: 39,474 (6.8%) | GLD: 971,636<br>Official: 984,000<br>ILOSTAT: 984,044 |
| 2018 | GLD: 537,315 (55.0%)<br>Official: 543,700 (54.9%)<br>ILOSTAT: 543,986 (54.9%) | GLD: 38,034 (6.6%)<br>Official: 40,100 (6.9%)<br>ILOSTAT: 37,360 (6.4%) | GLD: 976,852<br>Official: 990,900<br>ILOSTAT: 990,936 |
| 2019 | GLD: 544,167 (55.5%)<br>Official: 551,300 (55.3%)<br>ILOSTAT: 551,379 (55.3%) | GLD: 38,063 (6.5%)<br>Official: 39,700 (6.7%)<br>ILOSTAT: 37,270 (6.3%) | GLD: 981,359<br>Official: 996,600<br>ILOSTAT: 996,555 |
| 2020 (imputed GLD) | GLD: 516,105 (54.5%)<br>Official: 517,900 (51.7%)<br>ILOSTAT: 655,138 (65.4%) | GLD: 51,129 (9.0%)<br>Official: 52,200 (9.2%)<br>ILOSTAT: 61,851 (8.6%) | GLD: 947,186<br>Official: 1,001,700<br>ILOSTAT: 1,002,487 |
| 2021 | GLD: 477,260 (48.3%)<br>Official: 484,400 (48.0%)<br>ILOSTAT: 483,606 (48.0%) | GLD: 44,032 (8.4%)<br>Official: 48,400 (9.1%)<br>ILOSTAT: 40,452 (7.7%) | GLD: 988,416<br>Official: 1,008,400<br>ILOSTAT: 1,008,424 |
| 2022 | GLD: 510,709 (51.6%)<br>Official: 519,600 (51.4%)<br>ILOSTAT: 519,611 (51.4%) | GLD: 36,556 (6.7%)<br>Official: 43,200 (7.7%)<br>ILOSTAT: 35,065 (6.3%) | GLD: 988,967<br>Official: 1,011,000<br>ILOSTAT: 1,011,000 |
| 2023 | GLD: 543,993 (54.9%)<br>Official: 555,200 (54.7%)<br>ILOSTAT: 555,300 (54.7%) | GLD: 35,444 (6.1%)<br>Official: 37,600 (6.3%)<br>ILOSTAT: 32,760 (5.6%) | GLD: 991,533<br>Official: 1,015,000<br>ILOSTAT: 1,015,142 |

The 2020 ILOSTAT employment estimate is higher than both the GLD reconstruction and the [Statistics Mauritius annual estimate](https://statsmauritius.govmu.org/Pages/Statistics/ESI/Labour/Labour/LF_Emp_Unemp_Yr20.aspx). The table preserves the source values; do not treat that gap as a like-for-like difference.
