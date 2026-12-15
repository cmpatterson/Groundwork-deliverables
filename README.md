# Groundwork-deliverables
This repository provides the necessary files for the population/demographic information and proxy validation segments of the final project deliverables. The proxy validation guide provides an overview for the data sources used to validate the CityCat model, and the ESRI project package provides visualization of these different validation sources and some population data from the census. More detailed descriptions of the included code are below. 

# groundwork descriptives notes
The purpose of this file is to download and clean the census block data that will be used to conduct population exposure estimates. Census block data for this project (and any other sites of future interest for groundwork) can be downloaded at IPUMS USA, which has an interactive data extract tool that can be found at https://usa.ipums.org/usa/. This data can be merged with block shapefiles in QGIS and used to conduct overlap analysis to estimate population exposure. I have included the city demographics file that is the output of this code. 

# groundwork inundation overlap notes
The purpose of this file is to clean the overlap data from QGIS for further analysis. This file builds on the previous groundwork descriptives file. In QGIS, overlap percentage is calculated using the overlap analysis tool. This gives us the percentage of each block (as our input layer) that is covered by the CityCat model. As each block also has population demographics from the census, we are then able to use this overlap dataset to estimate population exposure by group. This step is done in the tables file. 

# groundwork tables notes
The purpose of this file is to take the cleaned overlap data from the groundwork inundation overlap file and use it to calculate exposure by group. These exposure calculations are then put into a publication-ready table.

# ihp groundwork notes 
The purpose of this file is to access the fema ihp data, filter it to the project needs, and export it for use in QGIS. Extra information on fema ihp can be found at https://catalog.data.gov/dataset/fema-registration-intake-and-individuals-and-households-ri-ihp-program-data. The data is best downloaded into r using the rfema package, more information for which can be found at https://docs.ropensci.org/rfema/articles/getting_started.html. The final mapped data is available in a separate esri project package. 

# nfip groundwork notes 
The purpose of this file is to access the fema nfip data, filter it to the project needs, and export it for use in QGIS. Extra information on fema nfip can be found at https://agents.floodsmart.gov/flood-maps-and-data/flood-insurance-data. The data is best downloaded into r using the rfema package, more information for which can be found at https://docs.ropensci.org/rfema/articles/getting_started.html. The final mapped data is available in a separate esri project package. 

# groundsource groundwork notes 
The purpose of this file is to access the google groundsource data, filter it to the project needs, and export it for use in QGIS. The groundsource parquet file can be downloaded at https://zenodo.org/records/24553440. It is important to note that events filtered in this file are ultimately not able to be mapped. The groundsource parquet file can be loaded directly into QGIS for better results. Images of these maps, which are ultimately not suitable as a validation tool for this project, are included in the validation datasource breakdown document. 
