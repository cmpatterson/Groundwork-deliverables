#chloe patterson
#ihp claims data for groundwrk project 
#december 14, 2026

rm(list = ls())

#install packages
library(dplyr)
library(haven)
library(rfema)

#get data
datasets <- fema_data_sets()
paste(datasets$name, sep = ", ")
valid_parameters("RegistrationIntakeIndividualsHouseholdPrograms")

# limiting to hurricane ida for elizabeth and yonkers and april 2026 storms for milwaukee
my_filters <- list(state = c("WI","NY","NJ"), 
                   county = c("Westchester County", "Union County", "Milwaukee County"),
                   city = c("ELIZABETH", "YONKERS", "MILWAUKEE"),
                   disasterNumber = c("4923", "4614",  "4615")) 

claims_filtered <- open_fema(
  data_set = "RegistrationIntakeIndividualsHouseholdPrograms",
  filters = my_filters
)

write.csv(claims_filtered, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/deliverables/ihp_claims_all.csv")
