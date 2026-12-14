#chloe patterson
#nfip claims data for groundwrk project 
#november 10, 2026

rm(list = ls())

#install packages
library(dplyr)
library(haven)
install.packages("rfema", repos = "https://ropensci.r-universe.dev")
library(rfema)

#get data
valid_parameters("NfipClaims")

my_filters <- list(yearOfLoss = c("2025","2026"), state = c("WI","NY","NJ"))

claims_filtered <- open_fema(
  data_set = "NfipClaims",
  filters = my_filters
)

table(claims_filtered$floodEvent)

#milwaukee data 

claims_filtered_mil <- claims_filtered %>%
  filter(floodEvent == "2025-08-MilwaukeeMetro-Flood",
         nfipCommunityName == "MILWAUKEE, CITY OF") %>%
  select(floodEvent, nfipCommunityName, censusGeoid, buildingPropertyValue, netBuildingPaymentAmount)

claims_filtered_mil <- claims_filtered_mil %>%
  group_by(censusGeoid) %>%
  mutate(avg_prop_value = mean(as.numeric(buildingPropertyValue),  na.rm = TRUE),
         avg_payment = mean(as.numeric(netBuildingPaymentAmount),  na.rm = TRUE),
         tot_claims = n()) #dont worry about the error checked and both values are NULL initially 

claims_filtered_mil <- claims_filtered_mil %>%
  select(-buildingPropertyValue, -netBuildingPaymentAmount)

claims_filtered_mil <- claims_filtered_mil %>%
  unique()

setwd("//Client/C$/Users/chloepatterson/Documents/school/UW/flood class")
full_df <- read.csv("milwaukee.nfip.qgis.csv")

full_df <- full_df %>%
  mutate(claims = case_when(is.na(nfip_claims_mil_tot_claims) ~ 0,
                            .default = nfip_claims_mil_tot_claims))

write.csv(claims_filtered_mil, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/nfip_claims_mil.csv")
write.csv(full_df, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/nfip_claims_mil_full.csv")

#yonkers data 

claims_filtered_yonk <- claims_filtered %>%
  filter(nfipCommunityName == "YONKERS, CITY OF") %>%
  select(nfipCommunityName, censusGeoid, buildingPropertyValue, netBuildingPaymentAmount)

claims_filtered_yonk <- claims_filtered_yonk %>%
  group_by(censusGeoid) %>%
  mutate(avg_prop_value = mean(as.numeric(buildingPropertyValue),  na.rm = TRUE),
         avg_payment = mean(as.numeric(netBuildingPaymentAmount),  na.rm = TRUE),
         tot_claims = n())  

claims_filtered_yonk <- claims_filtered_yonk %>%
  select(-buildingPropertyValue, -netBuildingPaymentAmount)

claims_filtered_yonk <- claims_filtered_yonk %>%
  unique()

full_df_yonk <- read.csv("full_block_group_nfip_yonk.csv")
full_df_yonk <- full_df_yonk %>%
  mutate(claims = case_when(is.na(nfip_claims_yonk_tot_claims) ~ 0,
                            .default = nfip_claims_yonk_tot_claims))

write.csv(claims_filtered_yonk, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/nfip_claims_yonk.csv")
write.csv(full_df_yonk, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/full_nfip_claims_yonk.csv")

#elizabeth data 
claims_filtered_liz <- claims_filtered %>%
  filter(nfipCommunityName == "ELIZABETH, CITY OF") %>%
  select(nfipCommunityName, censusGeoid, buildingPropertyValue, netBuildingPaymentAmount)

claims_filtered_liz <- claims_filtered_liz %>%
  group_by(censusGeoid) %>%
  mutate(avg_prop_value = mean(as.numeric(buildingPropertyValue),  na.rm = TRUE),
         avg_payment = mean(as.numeric(netBuildingPaymentAmount),  na.rm = TRUE),
         tot_claims = n())  

claims_filtered_liz <- claims_filtered_liz %>%
  select(-buildingPropertyValue, -netBuildingPaymentAmount)

claims_filtered_liz <- claims_filtered_liz %>%
  unique()

full_df_liz <- read.csv("full_block_group_nfip_liz.csv")

full_df_liz <- full_df_liz %>%
  mutate(claims = case_when(is.na(nfip_claims_liz_tot_claims) ~ 0,
                            .default = nfip_claims_liz_tot_claims))

write.csv(claims_filtered_liz, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/nfip_claims_liz.csv")
write.csv(full_df_liz, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/full_nfip_claims_liz.csv")
