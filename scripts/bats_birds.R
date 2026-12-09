# Import the bird and bat occurrence dataset.

birds_bats <- read.csv(file.choose(),
                       fileEncoding = "latin1",
                       colClasses = "character")

# Inspect the number of rows and columns.
dim(birds_bats)

# Inspect the column names.
names(birds_bats)

# Examine the basis of record, which describes occurrence records.
table(birds_bats$basisOfRecord, useNA = "ifany")

# Examine the taxonomic classification fields.
table(birds_bats$type, useNA = "ifany")
table(birds_bats$class, useNA = "ifany")
table(birds_bats$order, useNA = "ifany")

# Inspect event identifiers to understand how records
# are linked to individual sampling events.

head(birds_bats$eventID, 20)
unique(birds_bats$eventID)

# Identify occurrence IDs associated with event IDs
# beginning with BBS-PC.
# This helps investigate records that not use the
# same North/South event ID prefixes as other records.

unique(birds_bats$occurrenceID[grepl("^BBS-PC", birds_bats$eventID)])


##########################################################
# 2. IMPORT AND INSPECT SAMPLING EVENT DATA
##########################################################

# Import the sampling events spreadsheet.
# This contains information about individual sampling events
# such as event IDs and locality information.

sampling_events <- read.csv(file.choose(),
                            fileEncoding = "latin1",
                            colClasses = "character")

# Inspect the column names.
names(sampling_events)

# Identify sampling events beginning with BBS-PC.
# Display their event IDs and associated locality information.
# This helps establish where these records were collected.

sampling_events %>%
  filter(grepl("^BBS-PC", eventID)) %>%
  select(eventID, locality)

# Check whether any event IDs occur more than once.
# Duplicate event IDs can cause records to be duplicated
# when the occurrence and sampling event datasets are joined.

sampling_events %>%
  count(eventID) %>%
  filter(n > 1, eventID != "")


##########################################################
# 3. LINK OCCURRENCE RECORDS TO SAMPLING EVENT DATA
##########################################################

# Join the locality information from the sampling events
# dataset to the bird and bat occurrence records.
#
# left_join() retains all occurrence records and adds
# matching locality information using eventID as the
# common identifier.

birds_bats <- birds_bats %>%
  left_join(
    sampling_events %>% select(eventID, locality),
    by = "eventID"
  )


##########################################################
# 4. PREPARE A CLEANER SAMPLING EVENT LOOKUP TABLE
##########################################################

# Re-import the original occurrence dataset before carrying
# out the final join.

birds_bats <- read.csv(file.choose(),
                       fileEncoding = "latin1",
                       colClasses = "character")

# Remove any repeated header row that may have been imported
# as data, then retain the event ID and locality columns.

sampling_lookup <- sampling_events %>%
  filter(eventID != "eventID") %>%
  select(eventID, locality)

# Check whether the lookup table contains duplicate event IDs.
# These should be investigated because duplicate keys can
# multiply occurrence records during the join.

sampling_lookup %>%
  count(eventID) %>%
  filter(n > 1)

# Remove empty event IDs and retain the required columns.
# This creates the lookup table used for the final join.

sampling_lookup <- sampling_events %>%
  filter(eventID != "eventID", eventID != "") %>%
  select(eventID, locality)

# Add locality information to the occurrence dataset
# using the cleaned sampling event lookup table.

birds_bats <- birds_bats %>%
  left_join(sampling_lookup, by = "eventID")


##########################################################
# 5. ASSIGN RECORDS TO NORTH AND SOUTH HILL
##########################################################

# Create a Hill column to identify the survey area associated
# with each occurrence record.
#
# Records are assigned using:
# 1. Event ID prefixes:
#    NS = North Hill
#    SS = South Hill
# 2. Locality information:
#    The what3words locations are used to identify additional records 
#    that do not have the usual NS or SS
#    event ID prefixes.
# Records that cannot be assigned are given NA.

birds_bats <- birds_bats %>%
  mutate(
    Hill = case_when(
      grepl("^NS", eventID) ~ "North",
      grepl("^SS", eventID) ~ "South",
      locality %in% c(
        "///templates.digesting.galloping",
        "///expensive.showering.tangible",
        "///pupils.hurry.notice"
      ) ~ "North",
      locality %in% c(
        "///hubcaps.timed.letter",
        "///eagles.mixes.loaning",
        "///coach.fewer.minivans"
      ) ~ "South",
      TRUE ~ NA_character_
    )
  )

# Check how many records have been assigned to each hill.
# Missing assignments are included in the output.

table(birds_bats$Hill, useNA = "ifany")

# Examine the taxonomic classes represented in the dataset.

table(birds_bats$class, useNA = "ifany")


##########################################################
# 6. CLEAN THE OCCURRENCE DATASET
##########################################################

# Remove any rows where the class column contains the
# text "class", which may represent an imported header row.and retain 
# records with missing class values
birds_bats_clean <- birds_bats %>%
  filter(is.na(class) | class != "class")

# Check the distribution of taxonomic classes across hills.
# This helps establish whether records have been assigned
# to the correct survey areas.

table(birds_bats_clean$Hill,
      birds_bats_clean$class,
      useNA = "ifany")

# Check the overall taxonomic class distribution.

table(birds_bats_clean$class, useNA = "ifany")

# Check the number of records assigned to each hill.

table(birds_bats_clean$Hill, useNA = "ifany")


##########################################################
# 7. PREPARE BIRD OCCURRENCE RECORDS
##########################################################

# Filter the dataset to include records classified as birds
# (Aves), with an assigned hill and a recorded scientific name.
# Count the number of occurrence records for each scientific
# name on each hill.
# This produces a species  record summary.

bird_summary <- birds_bats_clean %>%
  filter(class == "Aves",
         !is.na(Hill),
         scientificName != "") %>%
  count(Hill, scientificName, name = "Records")


##########################################################
# 8. SUMMARISE BIRD RECORDS BY TAXONOMIC ORDER
##########################################################

# Create a summary of bird occurrence records by taxonomic
# order for each hill.
# This additional summary is required for the following
# graphs, which use bird_order_summary.
# Records are counted within each taxonomic order and hill.

bird_order_summary <- birds_bats_clean %>%
  filter(
    class == "Aves",
    !is.na(Hill),
    !is.na(order),
    order != ""
  ) %>%
  count(Hill, Order = order, name = "Records")


##########################################################
# 9. PLOT BIRD RECORDS BY TAXONOMIC ORDER
##########################################################

# Create a horizontal grouped bar chart comparing the number
# of bird occurrence records within each taxonomic order.
# The square-root scale reduces the orders with particularly high record counts, making
# smaller values easier to see.

ggplot(bird_order_summary,
       aes(x = reorder(Order, Records),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  scale_y_sqrt(
    breaks = c(0, 1, 2, 5, 10, 20, 50, 100, 250),
    expand = expansion(mult = c(0, 0.05))
  ) +
  labs(
    title = "Bird Records by Taxonomic Order: North vs South Hill",
    x = "Taxonomic order",
    y = "Number of records (square-root scale)",
    fill = "Hill"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


##########################################################
# 10. ALTERNATIVE BIRD RECORD GRAPH: LINEAR SCALE
##########################################################

# Create the same comparison using a standard linear y-axis.
# The axis is set to extend to 147, with tick marks every 20.
# This version allows record counts to be interpreted
# directly, but smaller values are not legible 

ggplot(bird_order_summary,
       aes(x = reorder(Order, Records),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  scale_y_continuous(
    breaks = seq(0, 140, 20),
    limits = c(0, 147),
    expand = c(0, 0)
  ) +
  labs(
    title = "Bird Records by Taxonomic Order: North vs South Hill",
    x = "Taxonomic order",
    y = "Number of records",
    fill = "Hill"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


##########################################################
# 11. ALTERNATIVE BIRD RECORD GRAPH: AXIS CAPPED AT 20
##########################################################

# Create another version of the taxonomic order comparison.
# The y-axis is restricted to values between 0 and 20.
# Attempted smaller record counts to be viewed more clearly.

ggplot(bird_order_summary,
       aes(x = reorder(Order, Records),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  scale_y_continuous(
    limits = c(0, 20),
    breaks = seq(0, 20, 5),
    expand = c(0, 0)
  ) +
  labs(
    title = "Bird Records by Taxonomic Order: North vs South Hill",
    x = "Taxonomic order",
    y = "Number of records (axis capped at 20)",
    fill = "Hill"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


##########################################################
# 12. ALTERNATIVE BIRD RECORD GRAPH: LINEAR SCALE
##########################################################

# Produces another version of the grouped bar chart using
# a linear y-axis with values extending to 140.
ggplot(bird_order_summary,
       aes(x = reorder(Order, Records),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  labs(
    title = "Bird Records by Taxonomic Order: North vs South Hill",
    x = "Taxonomic order",
    y = "Number of records",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = seq(0, 140, 5),
    limits = c(0, 140),
    expand = c(0, 0)
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.y = element_text(angle = 45, hjust = 1, size = 9)
  )


##########################################################
# 13. CALCULATE BIRD SPECIES RICHNESS
##########################################################

# Calculate the number of distinct scientific names recorded
# on each hill.
#
# distinct() removes duplicate combinations of hill and
# scientific name before the records are counted.
#
# This provides a measure of recorded species richness,
# assuming the scientific names represent species-level
# identifications.

bird_richness <- birds_bats_clean %>%
  filter(
    class == "Aves",
    !is.na(Hill),
    !is.na(scientificName),
    scientificName != ""
  ) %>%
  distinct(Hill, scientificName) %>%
  count(Hill, name = "Species_Richness")


##########################################################
# 14. PLOT BIRD SPECIES RICHNESS
##########################################################

# Create a bar chart comparing the number of distinct
# bird scientific names recorded on each hill.

ggplot(bird_richness,
       aes(x = Hill,
           y = Species_Richness,
           fill = Hill)) +
  geom_col(width = 0.65) +
  labs(
    title = "Bird Species Richness: North vs South Hill",
    x = "Hill",
    y = "Number of bird species"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(5),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


##########################################################
# 15. PREPARE BIRD DATA FOR SHANNON DIVERSITY
##########################################################

# Filter bird records to include:
# - Records classified as Aves
# - Records assigned to North or South Hill
# - Records with a scientific name
# Count the number of occurrence records for each scientific
# name on each hill. These counts are then used as the
# abundance values for the Shannon diversity calculation.

bird_shannon_data <- birds_bats_clean %>%
  filter(
    class == "Aves",
    !is.na(Hill),
    !is.na(scientificName),
    scientificName != ""
  ) %>%
  count(Hill, scientificName, name = "Abundance")


##########################################################
# 16. CALCULATE BIRD SHANNON DIVERSITY
##########################################################

# Calculates the Shannon diversity index separately for
# North and South Hill.
# vegan::diversity() calculates Shannon diversity using
# the relative proportions of the supplied record counts.
# Higher Shannon values generally indicate greater diversity,
# reflecting both richness and evenness of recorded taxa.
# Input values are occurrence record counts rather
# than confirmed counts of unique individual birds.

bird_shannon <- bird_shannon_data %>%
  group_by(Hill) %>%
  summarise(
    Shannon = vegan::diversity(Abundance, index = "shannon"),
    Species_Richness = n(),
    .groups = "drop"
  )

# Displays the calculated Shannon diversity values.

bird_shannon


##########################################################
# 17. PLOT BIRD SHANNON DIVERSITY
##########################################################

# Creates a bar chart comparing the Shannon diversity index
# between North and South Hill.

ggplot(bird_shannon,
       aes(x = Hill,
           y = Shannon,
           fill = Hill)) +
  geom_col(width = 0.65) +
  labs(
    title = "Bird Shannon Diversity: North vs South Hill",
    x = "Hill",
    y = "Shannon diversity index (H')"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(0.5),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )

######################## BATS ############################

##########################################################
# 18. PREPARE BAT OCCURRENCE RECORDS
##########################################################

# Filter the occurrence dataset to include records belonging
# to the taxonomic order Chiroptera (bats).
# Retain records assigned to a hill and with a recorded
# scientific name.
# Count the number of occurrence records for each bat species
# on each hill.

bat_summary <- birds_bats_clean %>%
  filter(
    order == "Chiroptera",
    !is.na(Hill),
    !is.na(scientificName),
    scientificName != ""
  ) %>%
  count(Hill, scientificName, name = "Records")

# Display the unique scientific names recorded for bats.
# This helps identify spelling inconsistencies and
# potential duplicate taxonomic names.

bat_summary %>%
  distinct(scientificName)


##########################################################
# 19. CLEAN AND STANDARDISE BAT SCIENTIFIC NAMES
##########################################################

# Standardise bat scientific names before comparing records.
# trimws() removes any leading or trailing spaces.
# case_when() corrects spelling inconsistencies identified
# in the original dataset, so that records referring to the
# same species are grouped under one standardised name.
# The original scientificName column is retained, while
# Clean_species contains the corrected names.

bat_summary <- birds_bats_clean %>%
  filter(
    order == "Chiroptera",
    !is.na(Hill),
    !is.na(scientificName),
    scientificName != ""
  ) %>%
  mutate(
    Clean_species = trimws(scientificName),
    Clean_species = case_when(
      Clean_species == "Myotis natterei" ~ "Myotis nattereri",
      Clean_species == "Pipistellus pipistrellus" ~ "Pipistrellus pipistrellus",
      Clean_species %in% c(
        "Plectos auritus",
        "Plectous auritus",
        "Pleoctus auritus"
      ) ~ "Plecotus auritus",
      Clean_species %in% c(
        "Plectous austriacus",
        "Pleoctus austriacus"
      ) ~ "Plecotus austriacus",
      TRUE ~ Clean_species
    )
  ) %>%
  count(Hill, Clean_species, name = "Records")


##########################################################
# 20. PLOT BAT RECORDS BY SPECIES
##########################################################

# Create a horizontal grouped bar chart comparing the number
# of bat occurrence records for each species between hills.
# reorder() arranges species according to their total
# recorded values to make the graph easier to interpret.

ggplot(bat_summary,
       aes(x = reorder(Clean_species, Records, FUN = sum),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  labs(
    title = "Bat Records by Species: North vs South Hill",
    x = "Bat species",
    y = "Number of records",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(1),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.y = element_text(angle = 45, hjust = 1, size = 9)
  )


##########################################################
# 21. INSPECT THE BAT SPECIES SUMMARY
##########################################################

# Display the bat species summary, ordered alphabetically
# by standardised scientific name and hill.

bat_summary %>%
  arrange(Clean_species, Hill) %>%
  print(n = Inf)

# Convert the summary to a standard data frame and display
# the same information in an ordered format.

as.data.frame(bat_summary) %>%
  arrange(Clean_species, Hill)


##########################################################
# 22. INVESTIGATE BARBASTELLE RECORDS
##########################################################

# Inspect records identified as Barbastella barbastellus
# on North Hill.
# The selected fields allow the original record information
# to be checked, including the event ID, occurrence ID,
# recording method, organism quantity, individual count
# and occurrence status.
# This is a targeted check of the original records rather
# than a separate abundance calculation.

birds_bats_clean %>%
  filter(
    order == "Chiroptera",
    Hill == "North",
    trimws(scientificName) == "Barbastella barbastellus"
  ) %>%
  select(
    eventID,
    occurrenceID,
    basisOfRecord,
    organismQuantity,
    individualCount,
    occurrenceStatus
  )


##########################################################
# 23. CHECK BAT OCCURRENCE STATUS
##########################################################

# Load the tidyverse packages used for data manipulation
# and visualisation.
# These packages have already been loaded above, but are
# included here as in the original analysis.

library(tidyverse)
library(dplyr)
library(ggplot2)

# Examine the occurrence status values associated with
# bat records, including any missing values.
# This check is important for establishing which value
# represents a confirmed presence in this dataset.

table(
  birds_bats_clean$occurrenceStatus[
    birds_bats_clean$order == "Chiroptera"
  ],
  useNA = "ifany"
)

# Count bat records by occurrence status and hill.
# This allows the distribution of status values to be
# compared between North and South Hill.

birds_bats_clean %>%
  filter(order == "Chiroptera") %>%
  count(occurrenceStatus, Hill)


##########################################################
# 24. FILTER BAT RECORDS BY OCCURRENCE STATUS
##########################################################

# Filter bat records to include those with occurrenceStatus
# equal to 1
# This retains records with the specified status code.
# Confirm from the original dataset metadata that "1"
# represents present/confirmed records before interpreting
# these as confirmed detections.
# Standardise the species names using the same corrections
# applied previously, then count records by species and hill.

bat_summary <- birds_bats_clean %>%
  filter(
    order == "Chiroptera",
    occurrenceStatus == "1",
    !is.na(Hill),
    !is.na(scientificName),
    scientificName != ""
  ) %>%
  mutate(
    Clean_species = trimws(scientificName),
    Clean_species = case_when(
      Clean_species == "Myotis natterei" ~ "Myotis nattereri",
      Clean_species == "Pipistellus pipistrellus" ~ "Pipistrellus pipistrellus",
      Clean_species %in% c(
        "Plectos auritus",
        "Plectous auritus",
        "Pleoctus auritus"
      ) ~ "Plecotus auritus",
      Clean_species %in% c(
        "Plectous austriacus",
        "Pleoctus austriacus"
      ) ~ "Plecotus austriacus",
      TRUE ~ Clean_species
    )
  ) %>%
  count(Hill, Clean_species, name = "Records")


##########################################################
# 25. SUMMARISE BAT DETECTIONS BY HILL
##########################################################

# Calculate the total number of records and the number
# of distinct bat species recorded on each hill.
# Records represents the number of occurrence records
# in the filtered dataset, not necessarily unique animals.

bat_summary %>%
  group_by(Hill) %>%
  summarise(
    Total_detections = sum(Records),
    Species_detected = n()
  )


##########################################################
# 26. PLOT BAT DETECTIONS BY SPECIES
##########################################################

# Creates a horizontal grouped bar chart comparing the
# number of records for each bat species between hills.
# coord_flip(clip = "off") allows labels and plot elements
# to extend beyond the normal plotting panel if required.
# The graph uses the filtered occurrence status dataset.

ggplot(bat_summary,
       aes(x = reorder(Clean_species, Records, FUN = sum),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip(clip = "off") +
  labs(
    title = "Bat Detections by Species: North vs South Hill",
    x = "Bat species",
    y = "Number of confirmed detections",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(1),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.y = element_text(angle = 0, hjust = 1, size = 9),
    plot.margin = margin(10, 20, 10, 40)
  )


##########################################################
# 27. CALCULATE BAT SHANNON DIVERSITY
##########################################################

# Calculates the Shannon diversity index for bat species
# separately on North and South Hill.
# The calculation uses the number of occurrence records
# for each species as the input values.
# vegan::diversity() calculates the Shannon index using
# the relative proportions of the supplied record counts.
# Species_Richness is calculated as the number of species
# represented in the summary for each hill.

bat_shannon <- bat_summary %>%
  group_by(Hill) %>%
  summarise(
    Shannon = vegan::diversity(Records, index = "shannon"),
    Species_Richness = n(),
    .groups = "drop"
  )

# Display the calculated Shannon diversity values.

bat_shannon


##########################################################
# 28. PLOT BAT SHANNON DIVERSITY
##########################################################

# Creates a bar chart comparing the Shannon diversity index
# between North and South Hill.

ggplot(bat_shannon,
       aes(x = Hill,
           y = Shannon,
           fill = Hill)) +
  geom_col(width = 0.65) +
  labs(
    title = "Shannon Diversity Index of Bat Species: North vs South Hill",
    x = "Hill",
    y = "Shannon diversity index (H')"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(0.5),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


##########################################################
# 29. INSPECT DATASET VARIABLES
##########################################################

# Display all column names in the cleaned occurrence dataset.
# Allows the available metadata fields to be checked.

names(birds_bats_clean)


##########################################################
# 30. CHECK BAT RECORDING METHODS
##########################################################

# Examine the basis of record for bat records with
# occurrenceStatus equal to 1
# identifieds the recording methods represented in
# the filtered bat dataset and allows the records to be
# interpreted in the context of how they were collected.

birds_bats_clean %>%
  filter(
    order == "Chiroptera",
    occurrenceStatus == "1"
  ) %>%
  count(Hill, basisOfRecord)


##########################################################
# 31. CALCULATE BAT SPECIES COMPOSITION
##########################################################

# Calculate the total number of bat records for each hill.
# Then calculate the percentage contributed by each species
# to the total records for that hill.
# expresses the relative composition of recorded
# bat detections rather than absolute population abundance.

bat_composition <- bat_summary %>%
  group_by(Hill) %>%
  mutate(
    Total = sum(Records),
    Percentage = (Records / Total) * 100
  ) %>%
  ungroup()

# Display the calculated percentages.

bat_composition


##########################################################
# 32. PLOT BAT SPECIES COMPOSITION
##########################################################

# Create a horizontal grouped bar chart showing the
# percentage contribution of each bat species to the
# recorded detections on each hill.

ggplot(bat_composition,
       aes(x = reorder(Clean_species, Percentage, FUN = sum),
           y = Percentage,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  labs(
    title = "Bat Species Composition: North vs South Hill",
    x = "Bat species",
    y = "Percentage of confirmed detections (%)",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(5),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.y = element_text(angle = 0, hjust = 1, size = 9)
  )


##########################################################
# 33. PLOT BAT SPECIES COMPOSITION AS STACKED BARS
##########################################################

# Create a proportional stacked bar chart showing the
# percentage composition of bat detections on each hill.
#
# Each bar represents 100% of the recorded bat detections
# for that hill.

# The colours distinguish the different bat species.
# The manually supplied colour palette provides separate
# colours for the species represented in the graph.

ggplot(bat_composition,
       aes(x = Hill,
           y = Percentage,
           fill = Clean_species)) +
  geom_col(
    width = 0.65,
    colour = "white",
    linewidth = 0.4
  ) +
  labs(
    title = "Bat Species Composition: North vs South Hill",
    x = "Hill",
    y = "Percentage of confirmed detections (%)",
    fill = "Bat species"
  ) +
  scale_y_continuous(
    breaks = seq(0, 100, 10),
    limits = c(0, 100),
    expand = c(0, 0)
  ) +
  scale_fill_manual(values = c(
    "#F8766D",
    "#D277FF",
    "#B2A100",
    "#28A3FF",
    "#FF8C00",
    "#00BC51",
    "#FFF176",
    "#F166E8",
    "#45B500",
    "#00C0B2",
    "#FF0000",
    "#FF689E",
    "#00BCD6",
    "#FF61C7",
    "#00C087",
    "#9C8DFF",
    "#00B3F2"
  )) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    legend.position = "right",
    panel.background = element_rect(fill = "white", colour = NA),
    plot.background = element_rect(fill = "white", colour = NA),
    legend.background = element_rect(fill = "white", colour = NA),
    legend.key = element_rect(fill = "white", colour = NA)
  )


scales::hue_pal()(17)
