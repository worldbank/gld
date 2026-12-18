# Training module

## Variables

**vocational**

Codifies whether the person ever attended vocational training. The codes are: 

0 = No
1 = Yes

**vocational_type**

Codifies whether the vocational training took place within the enterprise or was administered by an external party. The codes are: 

1 = Inside Enterprise
2 = External

**vocational_length_l**

Codifies how long the training was in months. Divided into lower and upper in case the information is coded as a range (e.g., 0-3 months, 6-12 months, …). If it is an exact number, lower and upper length are equal. 

**vocational_length_u**

see vocational_length_l

**vocational_field_orig**

Information on the field of training as stored originally in the survey. This variable is to be a string variable. If numeric convert to string while preserving its original structure.

**vocational_financed**

Information on how the vocational training was financed. The codes are: 

1 = Employer
2 = Government
3 = Mixed Employer-Government
4 = Own funds
5 = Other

## Overview of Variables

| Module | Variable name | Variable label | Notes |
|--------|---------------|----------------|-------|
| Training | vocational | Ever received vocational training | |
| Training | vocational_type | Type of vocational training | |
| Training | vocational_length_l | Length of training in months, lower limit | |
| Training | vocational_length_u | Length of training in months, upper limit | |
| Training | vocational_field_orig | Original field of training information | Store as a string, preserving the original survey code. |
| Training | vocational_financed | How training was financed | If funded from different sources, choose the main source. |
