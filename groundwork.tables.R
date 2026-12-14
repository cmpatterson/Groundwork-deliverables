# title: creating tables for groundwork flood class presentation
# author: chloe patterson
# date updated: december 3, 2026

# load packages
library(dplyr)
library(tidyr)
library(tibble)
library(gt)
library(gtsummary)

options(scipen = 999)

#load and clean data

setwd("//Client/C$/Users/chloepatterson/Documents/school/UW/flood class/deliverables")

overlap_model <- read.csv("Model_Overlap.csv")
overlap_innundation <- read.csv("Innundation_Overlap.csv")
descriptives <- read.csv("city_demographics.csv")

overlap <- bind_rows(overlap_model, overlap_innundation)

overlap <- overlap %>%
  group_by(city) %>%
  arrange(GISJOIN) %>%
  select(-X)

###### descriptive statistics table 

# data in tibble 
descriptive_df <- tibble(
  id = 1:3,
  City = c("Milwaukee", "Elizabeth", "Yonkers"),
  population = c("563,512", "140,401", "211,062"),
  median_age = c("32.8", "35.2", "42.7"),
  household_size = c("2.3", "3", "2.5"),
  white = c("31.6", "8.7", "29.4"), 
  black = c("37.2", "15", "14.3"),
  amerind = c("0.3", "0", "0"),
  asian = c("5.1", "0.4", "6"),
  hisp = c("21.1", "70.5", "46.3"), 
  multi = c("4.4", "4.9", "2.4"),
  other = c("0.3", "0.4", "1.6"),
  hs = c("84.6", "72.8", "81.6"), 
  bach = c("30.7", "14.1", "35.9"),
  med_hh_inc = c("56,792", "62,114", "81,868"),
  pov = c("21.2", "17.4", "11.5"), 
  med_home_val = c("207,900", "518,100", "521,700"), # median value of owner occupied housing units 
  med_rent = c("1,081", "1,632", "1,789"), # renter occupied housing units
  renter = c("57", "73", "56"), # of occupied housing units 
  home_own = c("43", "27", "44"), #of occupied housing units 
  svi = c("0.8276", "0.8145", "0.6685"), # 2022 national overall svi rank for county (westchester and union counties)
  sovi = c("1.97 (80.6)", "-0.47 (42)", "-2.3 (18.4)") # percentile rank in parentheses 
)

# variable labels 
var_labels <- c(
  city = c("Milwaukee", "Elizabeth", "Yonkers"),
  population = "Total Population",
  median_age = "Median Age (Years)",
  household_size = "Average Size of Household",
  white = "White, non-Hispanic (%)", 
  black = "Black, non-Hispanic (%)",
  amerind = "Native American, non-Hispanic (%)",
  asian = "Asian, non-Hispanic (%)",
  hisp = "Hispanic or Latino (%)", 
  multi = "Multiracial (%)",
  other = "Other (%)",
  hs = "High school or less (%)", 
  bach = "Bachelor's degree or higher (%)",
  med_hh_inc = "Median household income ($)",
  pov = "Poverty rate (%)", 
  med_home_val = "Median Home Value ($)",
  med_rent = "Median Gross Rent ($)",
  renter = "Renter (%)", 
  home_own = "Homeowner (%)",
  svi = "Social Vulnerability Index (SVI)",
  sovi = "Social Vulnerability Index (SoVI)"
)

# reframing data
descriptive_df_formatted  <- descriptive_df %>%
  select(-id) %>%
  pivot_longer(-City, names_to = "variable", values_to = "value") %>%
  pivot_wider(names_from = City, values_from = value)


# variable categories 
race_vars <- c("white", "black", "amerind", "asian", "hisp", "multi", "other" )
edu_vars  <- c("hs", "bach")
other_demo_vars <- c("population", "median_age", "household_size")
econ_vars    <- c("med_hh_inc", "pov")
housing_vars <- c("med_home_val", "med_rent", "renter", "home_own") 
vuln_vars    <- c("svi", "sovi")

# adding rows 
descriptive_df_formatted <- descriptive_df_formatted %>%
  add_row(variable = "Race/ethnicity",
          .before = which(.$variable == race_vars[1])) %>%
  add_row(variable = "Educational attainment",
          .before = which(.$variable == edu_vars[1]))

# making table 
descriptives_table <- descriptive_df_formatted %>%
  gt(rowname_col = "variable") %>%
  tab_header(
    title = "Descriptive Statistics",
    subtitle = "Milwaukee, Elizabeth, and Yonkers"
  ) %>%
  tab_source_note("Source: 2024 American Community Survey 1-Year Estimates") %>%
  tab_row_group(
    label = md("**Demographic**"),
    rows = c(other_demo_vars, "Race/ethnicity", race_vars,
             "Educational attainment", edu_vars),
    id = "demographic"
  ) %>%
  tab_row_group(label = md("**Economic**"),      rows = econ_vars,    id = "economic") %>%
  tab_row_group(label = md("**Housing**"),       rows = housing_vars, id = "housing") %>%
  tab_row_group(label = md("**Vulnerability**"), rows = vuln_vars,    id = "vulnerability") %>%
  row_group_order(groups = c("demographic", "economic", "housing", "vulnerability")) %>%
  sub_missing(missing_text = "") %>%
  tab_style(
    style = cell_text(weight = "bold", style = "italic"),
    locations = cells_stub(rows = c("Race/ethnicity", "Educational attainment"))
  ) %>%
  tab_stub_indent(rows = c(race_vars, edu_vars), indent = 3) %>%
  tab_footnote("For population over 25 years of age",
               locations = cells_stub(rows = "Educational attainment")) %>%
  tab_footnote("Of owner-occupied housing units",
               locations = cells_stub(rows = housing_vars[1])) %>%
  tab_footnote("Of renter-occupied housing units",
               locations = cells_stub(rows = housing_vars[2])) %>%
  tab_footnote("Of occupied housing units",
               locations = cells_stub(rows = housing_vars[3:4])) %>%
  tab_footnote("County-level value",
               locations = cells_stub(rows = vuln_vars)) %>%
  tab_footnote("Percentile rank in parentheses",
               locations = cells_stub(rows = vuln_vars[2])) %>%
  text_transform(
    locations = cells_stub(),
    fn = function(x) {
      out <- unname(var_labels[x])
      ifelse(is.na(out), x, out)  
    }
  )%>%
  tab_stubhead(label = "Characteristic") %>%
  cols_label(
    Milwaukee = "Milwaukee",
    Elizabeth = "Elizabeth",
    Yonkers   = "Yonkers"
  ) %>%
  cols_align(align = "center", columns = -variable) %>%
  opt_table_font(font = "Times New Roman") %>%
  tab_options(
    table.border.top.style = "solid",
    table.border.top.color = "black",
    table.border.bottom.color = "black",
    heading.border.bottom.color = "black",
    column_labels.border.top.color = "black",
    column_labels.border.bottom.color = "black",
    table_body.hlines.style = "none",
    row_group.border.top.color = "black",
    row_group.border.bottom.color = "black",
    table.font.size = px(12),
    data_row.padding = px(3)
  )

descriptives_table

##### population exposure table 

# fix data

overlap_fixed <- overlap %>%
  mutate(
    tot_min_pop = tot_pop-white, 
    innundation_pc = innundation_pc/100,
    min_pop_exposed = tot_min_pop*innundation_pc
  )

exposure_summary <- overlap_fixed %>%
  select(city, event, GISJOIN, exposed_pop, tot_pop, tot_min_pop, prop_minority, min_pop_exposed, innundation_pc) %>%
  group_by(city, event) %>%
  summarise(
    tot_pop = sum(tot_pop, na.rm = TRUE),
    min_pop = sum(tot_min_pop, na.rm = TRUE),
    exposed_pop = sum(exposed_pop, na.rm = TRUE), 
    min_pop_exposed = sum(min_pop_exposed, na.rm = TRUE)
  )

exposure_summary <- exposure_summary %>%
  mutate(pop_exposed_pt= (exposed_pop/tot_pop)*100,
         min_pop_exposed_pt = (min_pop_exposed/min_pop)*100, 
         exposed_pop_min_pt = (min_pop_exposed/exposed_pop)*100)
exposure_summary

# table
fmt_n <- function(x) ifelse(is.na(x), NA_character_,
                            ifelse(x != 0 & x < 10,
                                   formatC(x, format = "f", digits = 2),
                                   formatC(x, format = "f", digits = 0, big.mark = ",")))
fmt_p <- function(x) ifelse(is.finite(x), sprintf("%.1f", x), NA_character_)

city_order <- c("Elizabeth", "Milwaukee", "Yonkers")

long <- exposure_summary %>%
  mutate(
    event     = recode(event, "Exreme Rainfall" = "Extreme Rainfall"),
    event_lab = ifelse(grepl("CityCat", event), "CityCat", event),
    city      = factor(city, levels = city_order),
    col_id    = paste(city, event_lab, sep = "__")
  ) %>%
  arrange(city, event_lab != "CityCat", event_lab)

body <- long %>%
  select(-city) %>%
  transmute(
    col_id,
    `Total population`                     = fmt_n(tot_pop),
    `Minority population`                  = fmt_n(min_pop),
    `Exposed population`                   = fmt_n(exposed_pop),
    `Minority exposure`                    = NA_character_,
    `Min. pop. exposed (%)`                = fmt_p(min_pop_exposed_pt),
    `Exposed pop. that are minorities (%)` = fmt_p(exposed_pop_min_pt)
  ) %>%
  pivot_longer(-col_id, names_to = "variable", values_to = "value") %>%
  pivot_wider(names_from = col_id, values_from = value) %>%
  mutate(variable = factor(variable, levels = unique(variable))) %>%
  arrange(variable) %>%
  mutate(variable = as.character(variable))

col_info <- long %>% distinct(city, col_id, event_lab)

exposure_table <- gt(body, rowname_col = "variable") %>%
  tab_header(
    title    = "Population Exposure by Flood Event",
    subtitle = "Elizabeth, Milwaukee, and Yonkers"
  ) %>%
  tab_source_note("Source: 2020 Decennial Census") %>%
  cols_label(.list = setNames(as.list(col_info$event_lab), col_info$col_id))

for (cty in city_order) {
  exposure_table <- exposure_table %>%
    tab_spanner(
      label   = md(paste0("**", cty, "**")),
      columns = all_of(col_info$col_id[col_info$city == cty]),
      id      = cty
    )
}

exposure_table <- exposure_table %>%
  sub_missing(missing_text = "\u2014") %>%
  # blank out the dash on the "Minority exposure" label row
  text_transform(
    locations = cells_body(rows = variable == "Minority exposure"),
    fn = function(x) ""
  ) %>%
  tab_style(
    style = cell_text(weight = "bold", style = "italic"),
    locations = cells_stub(rows = "Minority exposure")
  ) %>%
  tab_stub_indent(
    rows = c("Min. pop. exposed (%)", "Exposed pop. that are minorities (%)"),
    indent = 3
  ) %>%
  tab_stubhead(label = "") %>%
  cols_align(align = "center", columns = -variable) %>%
  opt_table_font(font = "Times New Roman") %>%
  tab_options(
    table.border.top.style = "solid",
    table.border.top.color = "black",
    table.border.bottom.color = "black",
    heading.border.bottom.color = "black",
    column_labels.border.top.color = "black",
    column_labels.border.bottom.color = "black",
    table_body.border.bottom.color = "black",
    table_body.hlines.style = "none",
    table.font.size = px(12),
    data_row.padding = px(3)
  )

exposure_table