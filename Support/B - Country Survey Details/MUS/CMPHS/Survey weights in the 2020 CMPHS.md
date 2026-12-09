# Survey weights in the 2020 CMPHS

Use the supplied quarterly weight (`weight_q`) for the first quarter (Q1, January-March) and the supplied monthly weight (`weight_m`) for a single phone round. To compare the observed rounds with the national annual figures in the [Statistics Mauritius annual report](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2021/EI1583/LF_Emp_Unemp_Yr20_180521.pdf#page=1), GLD constructs a separate weight, `weight_annual`. The official annual weights were not available to GLD.

## How GLD weights the rounds

For each record aged 16 or older with a positive survey weight, GLD calculates:

**Annual weight = supplied weight for that round × (number of person records in that round / 21,832).**

**21,832 is the number of person records in the seven survey files before any age or weight restriction:** 9,192 in Q1 plus 12,640 in the six monthly phone files. A record is one entry on a household roster. Children count when they appear on a roster, and a person listed in two rounds counts once in each. This is not a count of households, unique people over the year, or people who answered the labour questions.

For example, Q1 is one round, so each eligible Q1 record retains **9,192 / 21,832 = 42.1%** of its quarterly weight. May is one round too: each eligible May record retains **1,838 / 21,832 = 8.4%** of its monthly weight. The shares use all 21,832 records, but only **18,535 records** receive an annual weight. Their weights add up to an estimated **947,186 people aged 16+**.

GLD received [all six phone rounds conducted](https://statsmauritius.govmu.org/Documents/Statistics/By_Subject/Labour/CMPHS%20Methodology_211123.pdf#page=1). No interviews took place in April, August or November. The saved weight gives more influence to rounds with more records, not to rounds covering more months. It does not estimate the three months without interviews or replace groups left out of a phone round.

## Who the phone rounds covered

| Round | Person records (all ages in the file) | Who was listed and who answered the labour questions |
|---|---:|---|
| Q1 (January-March) | 9,192 | The roster includes all ages. This is the only round with labour status for people aged 65+. |
| May, June and July | 5,282 across three files | The released records cover ages 16-64 outside full-time education, including some part-time students. No one aged 65+ appears in these files. [May-July report, p. 10](https://statsmauritius.govmu.org/Documents/Statistics/ESI/2020/EI1553/RCMPHS_May-July%2020.pdf#page=10) |
| September, October and December | 7,358 across three files | The rosters include all ages, but the labour questions cover ages 16-64. People aged 65+ can therefore be listed without an employment or unemployment response. |

The later phone rosters contain **1,012 records** for people aged 65+ with unknown labour status. Their annual weights add up to **51,984 people**. They count in the estimated population aged 16+, but not in any labour status category. A missing response is not treated as being outside the labour force.

School attendance does not affect anyone's saved weight. It matters only for the age-and-schooling check below: the published phone estimates exclude full-time students, while the Q1 comparison uses ages 16-64 who were not attending school. The groups are not identical because the Q1 rule can also exclude part-time students.

## Sensitivity checks

In the table, a **round total** is the sum of the original survey weights for the people being counted in that round: everyone aged 16+, those employed, or those unemployed. Each GLD formula adds the contributions of the seven rounds. The alternatives change two things:

- **How much each round contributes.** The saved method uses its share of the 21,832 records. The calendar alternative uses its share of 12 months, estimating April, August and November from the adjacent periods. For example, Q1 represents three months plus half of April, so its calendar share is 3.5/12 (29.2%) rather than 42.1%.
- **Whether Q1 stands in for people outside phone coverage.** In the two rows labelled “with Q1 coverage adjustment,” Q1 uses its full age-16+ total. Each *adjusted* phone total adds the Q1 count for adults outside the age-and-schooling group to the phone count for people inside that group. The saved method makes no such addition.

The percentages have different denominators: the **employment-to-population ratio** is employed / population aged 16+, including roster members with unknown labour status; the **unemployment rate** is unemployed / (employed + unemployed).

| Method, ages 16+ | Formula for each count | Population aged 16+ | Employed (employment-to-population ratio) | Unemployed (unemployment rate) |
|---|---|---:|---:|---:|
| Statistics Mauritius annual report | Published count | 1,001,700 | 517,900 (51.7%) | 52,200 (9.2%) |
| **Saved: round size, no coverage adjustment** | `sum(round size / 21,832 * round total)` | **947,186** | **516,105 (54.5%)** | **51,129 (9.0%)** |
| Calendar, no coverage adjustment | `sum(months represented / 12 * round total)` | 927,125 | 505,936 (54.6%) | 53,016 (9.5%) |
| Round size, with Q1 coverage adjustment | `sum(round size / 21,832 * adjusted round total)` | 982,262 | 523,558 (53.3%) | 51,253 (8.9%) |
| Calendar, with Q1 coverage adjustment (previous GLD method) | `sum(months represented / 12 * adjusted round total)` | 978,687 | 515,154 (52.6%) | 53,182 (9.4%) |

Compared with the previous GLD method, the saved estimate counts about 950 more employed people but 31,501 fewer people aged 16+ overall. That smaller denominator raises the employment-to-population ratio from 52.6% to 54.5%. Compared with the official report, the unemployment rates are close (9.0% versus 9.2%), but the saved population estimate is 54,514 lower and its employment-to-population ratio is 2.8 percentage points higher.

Two further checks address phone coverage:

- **Restrict the population before comparing weights.** For ages 16-64 outside full-time education (using the Q1 approximation above), round-size and calendar weights give unemployment rates of 9.1% and 9.5%, respectively. The corresponding employment-to-population ratios are 64.7% and 64.0%. Here the population denominator is the restricted group, not everyone aged 16+.
- **Test an assumption about older adults with unknown status.** Keep the population estimate fixed at 947,186. If the 51,984 older people represented on the later rosters had the same employment and unemployment proportions as people aged 65+ in Q1, estimated employment would rise to 520,867 (55.0%). Unemployment would remain at 51,129, but the unemployment rate would fall to 8.9% because the labour force would be larger. This test does not change any individual record or add older adults to the May-July files.

[Back to the Mauritius CMPHS introduction](1.%20Introduction%20to%20Mauritius%20CMPHS.md)
