
################################################################-
# 1. IMPORT DATA AND CHECK DATA STRUCTURE
################################################################

insects <- read.csv(
  file.choose(),
  fileEncoding = "latin1",
  colClasses = "character"
)

# Inspect column names and the number of records.
names(insects)
nrow(insects)

# Check the taxonomic rank assigned to each record.
# This shows whether records are identified to species, genus,
# family or another taxonomic level.

table(insects$taxonRank)

# Check the occurrence status of records marked as present or absent.

table(insects$occurrenceStatus)

# Check the units or type used for organism quantities.
# This is important because quantities may represent different
# things depending on the sampling protocol.

table(insects$organismQuantityType)

# Convert organismQuantity to numeric temporarily to inspect
# its distribution, including minimum, median and maximum values.
summary(as.numeric(insects$organismQuantity))

# Inspect records where organismQuantity is recorded as zero.
# This helps identify records that may represent absences rather
# than positive detections.

insects[insects$organismQuantity == "0",
        c("eventID", "commonName", "scientificName",
          "occurrenceStatus", "organismQuantity")]


################################################################
# 3. FILTER RECORDS TO INCLUDE PRESENT OCCURRENCES
################################################################-

library(dplyr)
library(tidyr)
library(ggplot2)

# Retain records where the organism was recorded as present.
# Records marked absent are excluded from the subsequent
# comparisons of detected invertebrates.

insects_present <- insects %>%
  filter(occurrenceStatus == "present")

# Check how many records remain after filtering.
nrow(insects_present)

# Check the taxonomic ranks represented in the filtered dataset.
table(insects_present$taxonRank)

# Examines the first two characters of eventID
# used to identify the survey hill.

table(substr(insects_present$eventID, 1, 2))


################################################################
# 4. ASSIGN RECORDS TO NORTH AND SOUTH HILL
################################################################

# Create a Hill column using the eventID prefixes:
# NS = North Hill
# SS = South Hill
#
# Records without either prefix are assigned NA at this stage.

insects_present <- insects_present %>%
  mutate(
    Hill = case_when(
      grepl("^NS", eventID) ~ "North",
      grepl("^SS", eventID) ~ "South",
      TRUE ~ NA_character_
    )
  )

# Check how many records have been assigned to each hill.
table(insects_present$Hill, useNA = "ifany")

# Inspect event IDs to check that the prefixes are being
# interpreted correctly.
head(insects_present$eventID, 10)
unique(insects_present$eventID)


################################################################
# 5. INVESTIGATE RECORDS WITHOUT AN EVENT ID
################################################################

# Identify records with an empty eventID and check how many
# of these records contain geographical coordinates.

insects_present %>%
  filter(is.na(eventID) | eventID == "") %>%
  summarise(
    total = n(),
    with_coordinates = sum(
      !is.na(decimalLatitude) &
        decimalLatitude != "" &
        !is.na(decimalLongitude) &
        decimalLongitude != ""
    )
  )


################################################################
# 6. CREATE A DATASET WITH IDENTIFIABLE HILL ASSIGNMENTS
################################################################

# Records with eventID beginning with NS or SS.
# This ensures that the North/South comparison only includes
# records that can be assigned to one of the two survey areas.

insects_hill <- insects_present %>%
  filter(grepl("^(NS|SS)", eventID)) %>%
  mutate(
    Hill = ifelse(grepl("^NS", eventID), "North", "South")
  )

# Check the number of records assigned to each hill.
table(insects_hill$Hill)


################################################################
# 7. COMPARE TAXONOMIC RECORDS BETWEEN HILLS
################################################################

# Count the number of occurrence records at each taxonomic
# rank for each hill.
#
# This describes the number of records

taxonomic_summary <- insects_hill %>%
  group_by(Hill, taxonRank) %>%
  summarise(
    Number_of_records = n(),
    .groups = "drop"
  )

taxonomic_summary


# Compare records for each scientific name between hills.
# Grouping by taxonRank as well as scientificName helps retain
# the taxonomic level associated with each identification.

all_taxa_comparison <- insects_hill %>%
  group_by(taxonRank, scientificName) %>%
  summarise(
    North = sum(Hill == "North"),
    South = sum(Hill == "South"),
    .groups = "drop"
  ) %>%
  arrange(taxonRank, scientificName)

all_taxa_comparison

# Calculate the total number of occurrence records represented
# in the comparison for each hill.

sum(all_taxa_comparison$North)
sum(all_taxa_comparison$South)


################################################################
# 8. PREPARE AND PLOT TAXONOMIC RECORD COUNTS
################################################################

# Convert the North and South columns to
# makes it easier for ggplot to display the two hills
# as separate bars.

all_taxa_long <- all_taxa_comparison %>%
  pivot_longer(
    cols = c(North, South),
    names_to = "Hill",
    values_to = "Records"
  )

# Create a horizontal grouped bar chart comparing the number
# of records for each scientific name between the two hills.

ggplot(all_taxa_long,
       aes(x = reorder(scientificName, Records),
           y = Records,
           fill = Hill)) +
  geom_col(position = "dodge", width = 0.9) +
  coord_flip() +
  labs(
    title = "Terrestrial Invertebrate Records: North vs South Hill",
    x = "Taxon",
    y = "Number of records",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(2),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


################################################################
# 9. COMPARE RECORDED ORGANISM QUANTITIES
################################################################

# Convert organismQuantity to numeric and calculate the total
# recorded quantity for each scientific name and hill.
#
# This assumes that organismQuantity values are comparable
# and that summing them is appropriate for the dataset.
#
# Check organismQuantityType before interpreting these totals.

abundance_comparison <- insects_hill %>%
  group_by(Hill, scientificName, taxonRank) %>%
  summarise(
    Total_individuals = sum(
      as.numeric(organismQuantity),
      na.rm = TRUE
    ),
    .groups = "drop"
  )

abundance_comparison

# Display up to 30 rows of the summary table.
print(abundance_comparison, n = 30)


################################################################
# 10. PLOT TOTAL INDIVIDUALS RECORED
################################################################

# Create a grouped horizontal bar chart comparing the
# summed organism quantities for each taxon between hills.

ggplot(abundance_comparison,
       aes(x = reorder(scientificName, Total_individuals),
           y = Total_individuals,
           fill = Hill)) +
  geom_col(position = "dodge", width = 0.9) +
  coord_flip() +
  labs(
    title = "Terrestrial Invertebrate Abundance: North vs South Hill",
    x = "Taxon",
    y = "Number of individuals recorded",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(20),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


################################################################
# 11. PLOT PIE CHARTS
################################################################

# Create pie charts showing the relative contribution of each
# scientific name to the summed organism quantity on each hill.
#
# These charts show composition of recorded quantities rather
# than differences in sampling-adjusted abundance.

ggplot(abundance_comparison,
       aes(x = "", y = Total_individuals, fill = scientificName)) +
  geom_col(width = 1, colour = "white") +
  coord_polar("y") +
  facet_wrap(~Hill) +
  labs(
    title = "Terrestrial Invertebrate Abundance: North vs South Hill",
    fill = "Taxon"
  ) +
  theme_void() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )


################################################################
# 12. PREPARE DATA FOR SPECIES RICHNESS AND SHANNON DIVERSITY
################################################################

# Create a dataset containing present records with identifiable
# North or South eventID prefixes.
#
# This repeats the filtering and hill assignment so that the
# diversity analysis starts from the original occurrence data.

insects_shannon <- insects %>%
  filter(
    occurrenceStatus == "present",
    grepl("^(NS|SS)", eventID)
  ) %>%
  mutate(
    Hill = ifelse(grepl("^NS", eventID), "North", "South")
  )

# Check the number of records assigned to each hill.
table(insects_shannon$Hill)


################################################################
# 13. CALCULATE RICHNESS
################################################################

# Count the number of distinct scientific names recorded
# on each hill.
#
# This is only equivalent to species richness if all included
# scientific names represent species-level identifications.
# If genus-, family- or other higher-level records are present,
# this should instead be described as recorded taxon richness.

insects_shannon %>%
  group_by(Hill) %>%
  summarise(
    Species_Richness = n_distinct(scientificName)
  )


##############################################################
# 14. SUM ORGANISM QUANTITIES FOR EACH TAXON
##############################################################

# Group records by hill, scientific name and taxonomic rank.
# Sum the numeric organism quantities to produce one value
# per taxon per hill for the diversity calculation.

insects_taxa_counts <- insects_shannon %>%
  group_by(Hill, scientificName, taxonRank) %>%
  summarise(
    Records = sum(
      as.numeric(organismQuantity),
      na.rm = TRUE
    ),
    .groups = "drop"
  )

insects_taxa_counts


#############################################################
# 15. CALCULATE SHANNON DIVERSITY INDEX
#############################################################

# Calculate Shannon diversity separately for each hill.
#
# vegan::diversity() calculates the Shannon index using the
# relative proportions of the supplied taxon quantities.
#
# Higher Shannon values generally indicate greater diversity,
# reflecting both the number of taxa and the evenness of their
# recorded quantities.
#
# The calculation assumes the quantities are comparable and
# that the taxonomic units represent equivalent levels of
# identification between the two hills.

insects_shannon_index <- insects_taxa_counts %>%
  group_by(Hill) %>%
  summarise(
    Shannon = vegan::diversity(Records, index = "shannon"),
    Taxa_Richness = n(),
    Total_Individuals = sum(Records),
    .groups = "drop"
  )

insects_shannon_index

##############################################################
# 16. PLOT SHANNON DIVERSITY
##############################################################

# Create a bar chart comparing the calculated Shannon
# diversity index between North and South Hill.

ggplot(insects_shannon_index,
       aes(x = Hill,
           y = Shannon,
           fill = Hill)) +
  geom_col(width = 0.65) +
  labs(
    title = "Shannon Diversity Index for Terrestrial Invertebrates: North vs South Hill",
    x = "Hill",
    y = "Shannon diversity index",
    fill = "Hill"
  ) +
  scale_y_continuous(
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5)
  )
