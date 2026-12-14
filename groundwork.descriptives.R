# flood project 
# chloe patterson 
# updated oct 22, 2026

rm(list = ls())
options(scipen = 999)

# load packages
library(dplyr)
library(haven)
library(tidyverse)
library(gt)
library(stringr)

# load data 
getwd()

df <- read.csv("nhgis0011_ds258_2020_block.csv")

#select columns and rename 
df <- df %>%
  dplyr::select(c(GISJOIN, STUSAB, STATEA, COUNTYA, PLACEA, TRACTA,
                  BLOCKA, INTPTLAT, INTPTLON, U7H001, U9V001, U9X002, 
                  U9X003, U9Y002, U9Y003, U9Y004, U7L003, U7L004,
                  U7L005, U7L006, U7L007, U7L008, U7L009, U7L010)) %>%
  dplyr::rename(tot_pop = U7H001, 
                tot_hu = U9V001,
                hu_occ = U9X002, 
                hu_vac = U9X003,
                hu_mort = U9Y002, 
                hu_own = U9Y003, 
                hu_rent = U9Y004, 
                white = U7L003, 
                black = U7L004, 
                amerind = U7L005,
                asian = U7L006, 
                hawaii_pi = U7L007, 
                other = U7L008, 
                multi = U7L009, 
                hisp = U7L010)

#create county fips variable 
df$STATEA <- as.character(df$STATEA)
df$COUNTYA <- str_pad(as.character(df$COUNTYA), width = 3, side = "left", pad = "0")
df$county <- paste0(df$STATEA, df$COUNTYA)

#filter to milwaukee, westchester, and union 
df <- df %>%
  filter(county == "55079" | county == "36119" | county == "34039")

#create some mapping variables 

df <- df %>%
  mutate(prop_owner = case_when(tot_hu == 0 ~ 0,
                                .default = (hu_mort + hu_own)/tot_hu),
         prop_rent = case_when(tot_hu == 0 ~ 0,
                               .default = hu_rent/tot_hu),
         prop_vacant = case_when(tot_hu == 0 ~ 0,
                                 .default = hu_vac/tot_hu),
         prop_white = case_when(tot_pop == 0 ~ 0,
                                .default = white/tot_pop),
         prop_minority = case_when(tot_pop == 0 ~ 0,
                                   .default = 1-prop_white))

# filter to places only 
df <- df %>%
  filter(PLACEA == "53000" | PLACEA == "21000" | PLACEA == "84000")

###descriptive statistics tables
#add city name var 
df <- df %>%
  mutate(city_name = case_when(PLACEA == "21000" ~ "Elizabeth",
                            PLACEA == "84000" ~ "Yonkers",
                               PLACEA == "53000" ~ "Milwaukee"))
#table comparison
df_summary <- df %>%
  group_by(city_name) %>%
  summarise(
    avg_prop_rent = weighted.mean(prop_rent, tot_hu, na.rm=TRUE),
    avg_prop_vacant = weighted.mean(prop_vacant, tot_hu, na.rm=TRUE),
    avg_prop_min = weighted.mean(prop_minority, tot_pop, na.rm=TRUE),
    .groups = "drop"
  )
print(df_summary)

#make tibble into a table
df_summary %>%
  gt() %>%
  tab_header(
    title = md("Target City Demographic Information")
  ) %>%
  cols_label(
    city_name = "City",
    avg_prop_rent = "Proportion Renters",
    avg_prop_vacant = "Proportion of Vacant Housing Units",
    avg_prop_min = "Proportion of Population that are Racial/Ethnic Minorities"
  ) %>%
  tab_options(
    table.width = pct(100),
    heading.background.color = "gray95"
  )

#export dataset
write.csv(df, file = "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/city_demographics.csv", row.names = FALSE)

#tract level analysis 

setwd("//Client/C$/Users/chloepatterson/Documents/school/UW/flood class")
tract_df <- read.csv("nhgis0014_ts_nominal_tract.csv")

tract_df <- tract_df %>%
  filter(COUNTY == "Union County" | COUNTY == "Milwaukee County" | COUNTY == "Westchester County")

tract_df <- tract_df %>%
  rename(tot_pop = AV0AA2020,
         pop_65_74 = B57AP2020,
         pop_75_84 = B57AQ2020,
         pop_85_plus = B57AR2020,
         med_age = D13AA2020,
         tot_hh = AR5AA2020,
         med_hh_inc = B79AA245,
         pov_tot_pop = AX6AA245,
         pov_pop = CL6AA245)

tract_df <- tract_df %>%
  mutate(pop_65_plus = pop_65_74+pop_75_84+pop_85_plus,
         prop_elderly = pop_65_plus/tot_pop,
         prop_pov = pov_pop/pov_tot_pop)

tract_df <- tract_df %>%
  mutate(TRACTA = str_pad(TRACTA, width = 6, side = "left", pad = "0"),
         COUNTYFP = str_pad(COUNTYFP, width = 3, side = "left", pad = "0"),
         STATEFP = str_pad(STATEFP, width = 2, side = "left", pad = "0"))

tract_df_csv_1 <- tract_df %>%
  select(c(NHGISCODE, GJOIN2024, TRACTA, NAME2024, tot_pop, tot_hh, prop_elderly, prop_pov, med_hh_inc, med_age))


tract_df_csv_1 <- tract_df %>%
  mutate(GEOID = paste(STATEFP, COUNTYFP, TRACTA, sep = ""))

write.csv(tract_df_csv_1, file = "//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/city_tract_demographics.csv", row.names = FALSE)

# percent change over time population 

#load data
setwd("//Client/C$/Users/chloepatterson/Documents/school/UW/flood class")

overlap_df <- read.csv("overlap_milwaukee.csv")
overlap_yonk<- read.csv("overlap_yonkers.csv")
overlap_liz <- read.csv("overlap_elizabeth.csv")

#fix milwaukee and make vars 
overlap_df<- overlap_df %>%
  rename(overlap_pct = Vector.Milwaukee.CityCat_pc)

overlap_df<- overlap_df %>%
  mutate(overlap_pct = overlap_pct/100)

overlap_df <- overlap_df %>%
  mutate(affected_pop = city_demographics_tot_pop*overlap_pct,
         affected_hu = city_demographics_tot_hu*overlap_pct,
         affected_minority = (city_demographics_tot_pop-city_demographics_white)*overlap_pct,
         total_pop = city_demographics_tot_pop,
         total_min = city_demographics_tot_pop - city_demographics_white)

# total milwaukee numbers
sum(overlap_df$affected_pop, na.rm = TRUE)
sum(overlap_df$affected_minority, na.rm = TRUE)
sum(overlap_df$city_demographics_tot_pop, na.rm = TRUE)

# fix yonkers and make vars 
overlap_yonk <- overlap_yonk %>%
  rename(overlap_pct = Vectorized_pc)

overlap_yonk<- overlap_yonk %>%
  mutate(overlap_pct = overlap_pct/100)

overlap_yonk <- overlap_yonk %>%
  mutate(affected_pop = city_demographics_tot_pop*overlap_pct,
         affected_hu = city_demographics_tot_hu*overlap_pct,
         affected_minority = (city_demographics_tot_pop-city_demographics_white)*overlap_pct,
         total_pop = city_demographics_tot_pop,
         total_min = city_demographics_tot_pop - city_demographics_white)

# total yonkers numbers 
sum(overlap_yonk$affected_pop, na.rm = TRUE)
sum(overlap_yonk$affected_minority, na.rm = TRUE)
sum(overlap_yonk$city_demographics_tot_pop, na.rm = TRUE)

#fix elizabeth and make vars 
overlap_liz<- overlap_liz %>%
  rename(overlap_pct = Vectorized_pc)

overlap_liz<- overlap_liz %>%
  mutate(overlap_pct = overlap_pct/100)

overlap_liz <- overlap_liz %>%
  mutate(affected_pop = city_demographics_tot_pop*overlap_pct,
         affected_hu = city_demographics_tot_hu*overlap_pct,
         affected_minority = (city_demographics_tot_pop-city_demographics_white)*overlap_pct,
         total_pop = city_demographics_tot_pop,
         total_min = city_demographics_tot_pop - city_demographics_white)


# total elizabeth numbers
tot_liz <- data.frame(city = "Elizabeth", 
                      total_pop = sum(overlap_liz$city_demographics_tot_pop, na.rm = TRUE),
                      prop_min = (sum(overlap_liz$total_min, na.rm = TRUE)/sum(overlap_liz$total_pop, na.rm = TRUE)),
                      prop_pop_in_flood = (sum(overlap_liz$affected_pop, na.rm = TRUE)/sum(overlap_liz$total_pop, na.rm = TRUE)),
                      prop_flood_area_min = (sum(overlap_liz$affected_minority, na.rm = TRUE)/sum(overlap_liz$affected_pop, na.rm = TRUE)))

# total yonkers numbers
tot_yonk <- data.frame(city = "Yonkers", 
                      total_pop = sum(overlap_yonk$city_demographics_tot_pop, na.rm = TRUE),
                      prop_min = (sum(overlap_yonk$total_min, na.rm = TRUE)/sum(overlap_yonk$total_pop, na.rm = TRUE)),
                      prop_pop_in_flood = (sum(overlap_yonk$affected_pop, na.rm = TRUE)/sum(overlap_yonk$total_pop, na.rm = TRUE)),
                      prop_flood_area_min = (sum(overlap_yonk$affected_minority, na.rm = TRUE)/sum(overlap_yonk$affected_pop, na.rm = TRUE)))                       

# total yonkers numbers
tot_mil <- data.frame(city = "Milwaukee", 
                       total_pop = sum(overlap_df$city_demographics_tot_pop, na.rm = TRUE),
                       prop_min = (sum(overlap_df$total_min, na.rm = TRUE)/sum(overlap_df$total_pop, na.rm = TRUE)),
                       prop_pop_in_flood = (sum(overlap_df$affected_pop, na.rm = TRUE)/sum(overlap_df$total_pop, na.rm = TRUE)),
                       prop_flood_area_min = (sum(overlap_df$affected_minority, na.rm = TRUE)/sum(overlap_df$affected_pop, na.rm = TRUE))) 

#table comparison flood area
combined_df <- rbind(tot_liz, tot_mil, tot_yonk)

view(combined_df)

# repeat everything with 2010 data

#make tibble into a table
combined_df %>%
  gt() %>%
  tab_header(
    title = md("CityCat Urban Flood Model Impacted Population Data ")
  ) %>%
  cols_label(
    city = "City",
    total_pop = "Total Population",
    prop_pop_in_flood = "Proportion of Total Population in the Flood Zone (Affected Population)",
    prop_flood_area_min = "Proportion of Affected Population that are Racial or Ethnic Minorities"
    
  ) %>%
  tab_options(
    table.width = pct(100),
    heading.background.color = "gray95"
  )
