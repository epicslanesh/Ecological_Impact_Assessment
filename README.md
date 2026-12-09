##Taxonomic classification for each recorded species was obtained using GBIF. 
#R was used to populate the relevant taxonomic columns, the resulting dataset was saved as: 

results/1_clean_veg_survey.csv.

#Some species names were misspelled and therefore could not be matched automatically. 
#These misspellings were corrected, after which the missing taxonomic information was populated. 
#The final dataset was saved as:

results/associated_occurrences_south.csv.

## Figures

Maps showing the surveyed feature points are provided in the `figs` folder.

figs/
├── featurepoints1.png
├── featurepoints2.png
├── featurepoints3.png
├── featurepoints4.png
├── featurepoints5.png
├── featurepoints6.png
├── featurepoints7.png
└── full_map_feature_points.png

############################################################

check data structure

############################################################

	GBIF IPT Template:
	Sampling Event Data
	
	Use this template for filling in species data derived from standardized protocols for measuring and observing biodiversity. Upload the template to the IPT where it can be published in Darwin Core Archive (DwC-A) format. Note this template includes two sheets: the Sampling Events sheet must be mapped to the Event Core, and the Associated Occurrences must be mapped to the Occurrence Extension (in the IPT).
	
Sheet Name	Purpose
Sampling Events	This sheet is used to record the list of sampling events indicating what protocol was followed, and information about its sample size and its locality. To enable researchers to infer absence of particular species from events, be sure to include the event even if it has no associated occurrence data. Furthermore, make sure to indicate the "parentEventID" for each event when it is part of an event series.
	Notes:
	#1. The header row shows required and recommended terms. Hover over the cell to find out if it's required or recommended, and to obtain a definition of the term examples. 
	#2. Additional columns can be added, but you should only use DwC term names from the Event Core: http://rs.gbif.org/core/dwc_event_2016_06_21.xml
	#3. Columns can be reordered, but the header name (equal to a DwC term name) cannot be changed.
	#4. Enter lists using the pipe (“|”) character as a separator, for applicable DwC terms only.
	
Associated Occurrences - South	This sheet is used to record the occurrence data derived from (associated to) each sampling event. Each record must link to a sampling event via its eventID. Although redundant in some cases, the abundance/cover of the species should be recorded using "individualCount" and the combination of "organismQuantity"/"organismQuantityType". Presence/absence data can be recorded by setting "occurrenceStatus" to "present" or "absent". Only provide a location for individual occurrences if it is different from the location of the event, otherwise the location gets inherted from the event. 
	Notes:
	#1. The header row shows required and recommended terms. Hover over the cell to find out if it's required or recommended, and to obtain a definition of the term examples. 
	#2. Additional columns can be added, but you should use DwC term names from the Occurrence Extension: http://rs.gbif.org/core/dwc_occurrence_2015-07-02.xml
	#3. Columns can be reordered, but the header name (equal to a DwC term name) cannot be changed.
	#4. Enter lists using the pipe (“|”) character as a separator, for applicable DwC terms only.