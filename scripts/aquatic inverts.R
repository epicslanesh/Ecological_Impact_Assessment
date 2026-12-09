# Load readxl to import the Excel dataset.
library(readxl)

# Import the aquatic invertebrate dataset.
# file.choose() opens a file browser to select the Excel file.

aquatic <- read_excel(file.choose())

# Inspect the number of rows and columns.
dim(aquatic)

# Inspect the column names.
names(aquatic)


##########################################################--
# 2. CHECK OCCURRENCE STATUS AND EVENT IDENTIFIERS
##########################################################

# Check how many records are classified as present or absent.
table(aquatic$occurrenceStatus)

# Examines the first two characters of eventID.
# useNA = "ifany" includes missing values in the table.

table(substr(aquatic$eventID, 1, 2), useNA = "ifany")


##########################################################
# 3. INVESTIGATE RECORDS WITHOUT AN EVENT ID
##########################################################

# Identify records with missing or empty eventID values.
# Display their occurrence ID, taxonomic identification
# and geographical coordinates.
# establishES whether records without an eventID
# can still be associated with a particular survey location.

aquatic %>%
  filter(is.na(eventID) | eventID == "") %>%
  select(
    occurrenceID,
    scientificName,
    commonName,
    decimalLatitude,
    decimalLongitude
  )


##########################################################
# 4. FILTER PRESENT RECORDS AND ASSIGN SURVEY HILLS
##########################################################

# Retain records where an aquatic invertebrate was recorded
# as present.
# Assign records to hills using either eventID or occurrenceID:
# NS = North Hill
# SS = South Hill
# Records that do not match either prefix are assigned NA.

aquatic_present <- aquatic %>%
  filter(occurrenceStatus == "present") %>%
  mutate(
    Hill = case_when(
      grepl("^NS", eventID) | grepl("^NS", occurrenceID) ~ "North",
      grepl("^SS", eventID) | grepl("^SS", occurrenceID) ~ "South",
      TRUE ~ NA_character_
    )
  )

# Check how many records have been assigned to each hill.
# Missing or unclassified assignments are also displayed.

table(aquatic_present$Hill, useNA = "ifany")


##########################################################-
# 5. SUMMARISE TAXONOMIC RECORDS
##########################################################

# Count the number of occurrence records for each taxon
# on each hill.
# The summary retains scientific name, common name and
# taxonomic rank to distinguish different identification
# levels.

aquatic_present %>%
  count(Hill, scientificName, commonName, taxonRank)


##########################################################-
# 6. SUMMARISE TOTAL RECORDED ORGANISM QUANTITIES
##########################################################

# Converts organismQuantity to numeric and calculate the
# total recorded quantity for each hill.
# na.rm = TRUE excludes missing quantity values.
# Check organismQuantityType before interpreting
# totals as numbers of individual organisms.

aquatic_present %>%
  group_by(Hill) %>%
  summarise(
    Total_individuals = sum(
      as.numeric(organismQuantity),
      na.rm = TRUE
    )
  )


##########################################################
# 7. PREPARE TAXONOMIC RECORD COUNTS FOR PLOTTING
##########################################################

# Count occurrence records for each taxon on each hill.
# Create a combined taxon label using the common name and
# taxonomic rank to make the graph labels more informative.

aquatic_taxa <- aquatic_present %>%
  count(
    Hill,
    scientificName,
    commonName,
    taxonRank,
    name = "Records"
  ) %>%
  mutate(
    Taxon = paste(commonName, "(", taxonRank, ")")
  )


##########################################################
# 8. PLOT AQUATIC INVERTEBRATE OCCURRENCE RECORDS
##########################################################

# Create a horizontal grouped bar chart comparing the
# number of occurrence records for each taxon between hills.
#
# position_dodge2() places the North and South bars alongside
# each other to make comparisons easier.
#
# coord_flip() displays taxa along the vertical axis.

ggplot(aquatic_taxa,
       aes(x = reorder(Taxon, Records),
           y = Records,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  labs(
    title = "Aquatic Invertebrate Records: North vs South Hill",
    x = "Taxon",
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
    axis.text.y = element_text(
      angle = 45,
      hjust = 1,
      size = 9
    )
  )


##########################################################
# 9. CALCULATE RECORDED ORGANISM QUANTITIES BY TAXON
##########################################################

# Group records by hill, scientific name, common name
# and taxonomic rank.
#
# Sum organismQuantity to calculate the total recorded
# quantity for each taxon on each hill.
#
# This assumes that the quantities are comparable and can
# legitimately be added together.

aquatic_abundance <- aquatic_present %>%
  group_by(Hill, scientificName, commonName, taxonRank) %>%
  summarise(
    Total_individuals = sum(
      as.numeric(organismQuantity),
      na.rm = TRUE
    ),
    .groups = "drop"
  ) %>%
  mutate(
    Taxon = paste(commonName, "(", taxonRank, ")")
  )


##########################################################
# 10. PLOT RECORDED ORGANISMS QUANTITIES
##########################################################

# Create a horizontal grouped bar chart comparing the summed
# organism quantities for each taxon between North and South.

ggplot(aquatic_abundance,
       aes(x = reorder(Taxon, Total_individuals),
           y = Total_individuals,
           fill = Hill)) +
  geom_col(
    position = position_dodge2(width = 0.9, preserve = "single"),
    width = 0.65
  ) +
  coord_flip() +
  labs(
    title = "Aquatic Invertebrate Abundance: North vs South Hill",
    x = "Taxon",
    y = "Number of individuals recorded",
    fill = "Hill"
  ) +
  scale_y_continuous(
    breaks = scales::breaks_width(2),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.y = element_text(
      angle = 45,
      hjust = 1,
      size = 9
    )
  )
