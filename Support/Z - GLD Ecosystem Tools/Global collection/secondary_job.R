# secondary job check

library(tidyverse)

# source main 
here::i_am("main.R")
source("main.R")
source(file.path(code, "Global/import_surveys.R"))

phl <- import_surveys(PHL,
                      vars = c("weight", "dict_v", "icls_v", "wave", "age",
                              "industrycat10", "industrycat10_2",
                              "occup", "occup_2"))

if (!"dict_v" %in% names(phl)) phl$dict_v <- 1L
if (!is.numeric(phl$dict_v)) {
  stop("dict_v must be numeric.")
}
if (any(!is.na(phl$dict_v) & !phl$dict_v %in% c(1, 2))) {
  stop("dict_v must be 1 or 2; missing dict_v is interpreted as V01.")
}
phl$dict_v <- as.integer(phl$dict_v)
phl$dict_v[is.na(phl$dict_v)] <- 1L
if (!"icls_v" %in% names(phl)) phl$icls_v <- NA_character_

phl <- phl %>%
  mutate(
    job_framework = if_else(
      dict_v == 2L,
      "V02: job fields use ICLS-13 eligibility",
      paste0("V01 legacy; source icls_v=", if_else(is.na(icls_v), "not recorded", as.character(icls_v)))
    )
  )

sum.nonmiss <- phl %>% 
  group_by(year, job_framework) %>%
  summarize(across(c("industrycat10", "industrycat10_2","occup", "occup_2"),
                   ~ round((sum(!is.na(.x))/n() * 100), 1), .names = "pctNonMiss_{.col}" ))

            
sum.nonmiss.qtr <- phl %>% 
  group_by(year, wave, job_framework) %>%
  summarize(across(c("industrycat10", "industrycat10_2","occup", "occup_2"),
                   ~ round((sum(!is.na(.x))/n() * 100), 1), .names = "pctNonMiss_{.col}" ))


save(
  sum.nonmiss, sum.nonmiss.qtr,
  file = file.path(PHL, "PHL_data/GLD/secondary_job.Rdata")
)
