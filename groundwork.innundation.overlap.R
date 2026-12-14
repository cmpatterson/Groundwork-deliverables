# title: sattelite innundation population analysis 
# author: chloe patterson
# date updated: december 3, 2026

# load packages
library(dplyr)
library(tidyr)


# load data

setwd("//Client/C$/Users/chloepatterson/Documents/school/UW/flood class")

# this data comes from running the overlap tool in QGIS when census block data and 
# innundation extents are both mapped
#census block level data is avaible in the groundwork.deliverables file 

yonkers_ida <- read.csv("Overlap_Data_Yonkers_Ida.csv")
yonkers_extreme_rainfall <- read.csv("Overlap_Data_Yonkers_ExtremeRainfall.csv")
elizabeth_ida <- read.csv("Overlap_Data_Elizabeth_Ida.csv")
elizabeth_irene <- read.csv("Overlap_Data_Elizabeth_Irene.csv")
milwaukee_extreme_rainfall <- read.csv("Overlap_Data_Milwaukee.csv")

# clean datasets

yonkers_ida <- yonkers_ida %>%
  select(GISJOIN, STATEFP20, COUNTYFP20, TRACTCE20, BLOCKCE20, GEOID20, NAME20, 
         INTPTLAT20, INTPTLON20, city_demographics_tot_pop, city_demographics_amerind, 
         city_demographics_asian, city_demographics_black,city_demographics_hawaii_pi, 
         city_demographics_hisp, city_demographics_other,city_demographics_multi, 
         city_demographics_white, city_demographics_prop_minority,city_demographics_prop_white, 
         city_demographics_prop_rent, Yonkers_Ida_Innundation_area,
         Yonkers_Ida_Innundation_pc) %>%
  rename(tot_pop = city_demographics_tot_pop,
         white = city_demographics_white,
         black = city_demographics_black,
         asian = city_demographics_asian,
         hisp = city_demographics_hisp,
         hawaii_pi = city_demographics_hawaii_pi,
         amerind = city_demographics_amerind,
         other = city_demographics_other,
         multi = city_demographics_multi,
         prop_white = city_demographics_prop_white,
         prop_minority = city_demographics_prop_minority,
         innundation_area = Yonkers_Ida_Innundation_area,
         innundation_pc = Yonkers_Ida_Innundation_pc) %>%
  mutate(exposed_pop = tot_pop*(innundation_pc/100),
         event = "Hurricane Ida",
         city = "Yonkers")

yonkers_extreme_rainfall <- yonkers_extreme_rainfall %>%
  select(GISJOIN, STATEFP20, COUNTYFP20, TRACTCE20, BLOCKCE20, GEOID20, NAME20, 
         INTPTLAT20, INTPTLON20, city_demographics_tot_pop, city_demographics_amerind, 
         city_demographics_asian, city_demographics_black,city_demographics_hawaii_pi, 
         city_demographics_hisp, city_demographics_other,city_demographics_multi, 
         city_demographics_white, city_demographics_prop_minority,city_demographics_prop_white, 
         city_demographics_prop_rent, Yonkers_ExtremeRainfall_Innundation_area,
         Yonkers_ExtremeRainfall_Innundation_pc) %>%
  rename(tot_pop = city_demographics_tot_pop,
         white = city_demographics_white,
         black = city_demographics_black,
         asian = city_demographics_asian,
         hisp = city_demographics_hisp,
         hawaii_pi = city_demographics_hawaii_pi,
         amerind = city_demographics_amerind,
         other = city_demographics_other,
         multi = city_demographics_multi,
         prop_white = city_demographics_prop_white,
         prop_minority = city_demographics_prop_minority,
         innundation_area = Yonkers_ExtremeRainfall_Innundation_area,
         innundation_pc = Yonkers_ExtremeRainfall_Innundation_pc) %>%
  mutate(exposed_pop = tot_pop*(innundation_pc/100),
         event = "Extreme Rainfall",
         city = "Yonkers")

elizabeth_ida <- elizabeth_ida %>%
  select(GISJOIN, STATEFP20, COUNTYFP20, TRACTCE20, BLOCKCE20, GEOID20, NAME20, 
         INTPTLAT20, INTPTLON20, city_demographics_tot_pop, city_demographics_amerind, 
         city_demographics_asian, city_demographics_black,city_demographics_hawaii_pi, 
         city_demographics_hisp, city_demographics_other,city_demographics_multi, 
         city_demographics_white, city_demographics_prop_minority,city_demographics_prop_white, 
         city_demographics_prop_rent, Elizabeth_Ida_Innundation_area, Elizabeth_Ida_Innundation_pc) %>%
  rename(tot_pop = city_demographics_tot_pop,
         white = city_demographics_white,
         black = city_demographics_black,
         asian = city_demographics_asian,
         hisp = city_demographics_hisp,
         hawaii_pi = city_demographics_hawaii_pi,
         amerind = city_demographics_amerind,
         other = city_demographics_other,
         multi = city_demographics_multi,
         prop_white = city_demographics_prop_white,
         prop_minority = city_demographics_prop_minority,
         innundation_area = Elizabeth_Ida_Innundation_area,
         innundation_pc = Elizabeth_Ida_Innundation_pc) %>%
  mutate(exposed_pop = tot_pop*(innundation_pc/100),
         event = "Hurricane Ida",
         city = "Elizabeth")

elizabeth_irene <- elizabeth_irene %>%
  select(GISJOIN, STATEFP20, COUNTYFP20, TRACTCE20, BLOCKCE20, GEOID20, NAME20, 
         INTPTLAT20, INTPTLON20, city_demographics_tot_pop, city_demographics_amerind, 
         city_demographics_asian, city_demographics_black,city_demographics_hawaii_pi, 
         city_demographics_hisp, city_demographics_other,city_demographics_multi, 
         city_demographics_white, city_demographics_prop_minority,city_demographics_prop_white, 
         city_demographics_prop_rent, Elizabeth_Irene_Innundation_area, Elizabeth_Irene_Innundation_pc) %>%
  rename(tot_pop = city_demographics_tot_pop,
         white = city_demographics_white,
         black = city_demographics_black,
         asian = city_demographics_asian,
         hisp = city_demographics_hisp,
         hawaii_pi = city_demographics_hawaii_pi,
         amerind = city_demographics_amerind,
         other = city_demographics_other,
         multi = city_demographics_multi,
         prop_white = city_demographics_prop_white,
         prop_minority = city_demographics_prop_minority,
         innundation_area = Elizabeth_Irene_Innundation_area,
         innundation_pc = Elizabeth_Irene_Innundation_pc) %>%
  mutate(exposed_pop = tot_pop*(innundation_pc/100),
         event = "Hurricane Irene",
         city = "Elizabeth")

milwaukee_extreme_rainfall <- milwaukee_extreme_rainfall %>%
  select(GISJOIN, STATEFP20, COUNTYFP20, TRACTCE20, BLOCKCE20, GEOID20, NAME20, 
         INTPTLAT20, INTPTLON20, city_demographics_tot_pop, city_demographics_amerind, 
         city_demographics_asian, city_demographics_black,city_demographics_hawaii_pi, 
         city_demographics_hisp, city_demographics_other,city_demographics_multi, 
         city_demographics_white, city_demographics_prop_minority,city_demographics_prop_white, 
         city_demographics_prop_rent, Milwaukee_Sentinel1_Innundation_area, Milwaukee_Sentinel1_Innundation_pc) %>%
  rename(tot_pop = city_demographics_tot_pop,
         white = city_demographics_white,
         black = city_demographics_black,
         asian = city_demographics_asian,
         hisp = city_demographics_hisp,
         hawaii_pi = city_demographics_hawaii_pi,
         amerind = city_demographics_amerind,
         other = city_demographics_other,
         multi = city_demographics_multi,
         prop_white = city_demographics_prop_white,
         prop_minority = city_demographics_prop_minority,
         innundation_area = Milwaukee_Sentinel1_Innundation_area,
         innundation_pc = Milwaukee_Sentinel1_Innundation_pc) %>%
  mutate(exposed_pop = tot_pop*(innundation_pc/100),
         event = "Exreme Rainfall",
         city = "Milwaukee")

df <- bind_rows(elizabeth_ida, elizabeth_irene, milwaukee_extreme_rainfall,
                yonkers_extreme_rainfall, yonkers_ida)

# export dataset 

write.csv(df, "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/Innundation_Overlap.csv")
