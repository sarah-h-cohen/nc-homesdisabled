# extract raw data for the icfs we've identified. 

library(tidyverse)
library(here)

i_am ( "death-certificates/reports/extract-raw-icf-deaths.R")

# ARG ! I didn't keep the original rowid.  Changed in 01-import... to keep it in future runs.
death_ids <- readRDS(here("death-certificates/data/deaths_cleaned_2020_to_2026.RDS")) |> 
  select ( orig_rowid, death_id) 


raw_deaths <- readRDS(here("death-certificates/data/deaths_2020_to_2026_raw.RDS")) |> 
  left_join ( death_ids  , join_by (orig_rowid))


icf_deaths <- readRDS(here("death-certificates/processed/03-icf-deaths-matched.RDS")) |> 
  select ( ccn, provider_name, death_id)


icf_raw_deaths <-
  raw_deaths |> 
  inner_join ( icf_deaths, join_by (death_id))  

library(writexl)

write_xlsx ( icf_raw_deaths , here("death-certificates/reports/raw_icf_deaths.xlsx"))
