# 1. Load required packages ##############################

library(dplyr)    # Data manipulation and summarising
library(ggplot2)  # Data visualisation


# 2. Import mammal survey data ###########################

mammals <- read.csv(
  file.choose(),
  fileEncoding = "latin1",
  colClasses = "character"
)

# Inspect the imported dataset and its column names.
head(mammals)
names(mammals)

# Identify the unique mammal species recorded during the survey.
unique(mammals$Common.Name)


# 3. Summarise overall mammal species records ############

# Group the records by common species name.
# Count the number of records for each species across the dataset.
# Provides an overview of the mammal spp. recorded during the survey.

species_summary <- mammals %>%
  group_by(Common.Name) %>%
  summarise(
    Number_of_records = n(),
    .groups = "drop"
  )

# Display the overall species record summary.
species_summary


# 4. Summarise mammal records by habitat type#############

# Group records by habitat type and mammal species.
# Count the number of records for each species within
# each recorded habitat category.
#
# This allows comparisons of mammal records across
# the different habitats surveyed.

habitat_species <- mammals %>%
  group_by(HabitatType, Common.Name) %>%
  summarise(
    Number_of_records = n(),
    .groups = "drop"
  )

# Display mammal records by habitat and species.
habitat_species


# 5. Classify mammal records by survey hill###############

# Event IDs beginning with "NS" are assigned to North Hill.
# Event IDs beginning with "SS" are assigned to South Hill.
# Records that do not match either prefix are assigned NA.
#
# This classification allows mammal records to be compared
# between the two survey areas.

mammals <- mammals %>%
  mutate(
    Hill = case_when(
      grepl("^NS", eventID) ~ "North",
      grepl("^SS", eventID) ~ "South",
      TRUE ~ NA_character_
    )
  )

# Check how many records have been assigned to each hill.
table(mammals$Hill, useNA = "ifany")


# 6. Summarise mammal records by hill and habitat#########

# Group records by hill, habitat type and mammal species.
# Count the number of records within each combination.
# This enables comparison of mammal records across habitats
# between North and South Hill.

habitat_hill_species <- mammals %>%
  group_by(Hill, HabitatType, Common.Name) %>%
  summarise(
    Number_of_records = n(),
    .groups = "drop"
  )

# Display the summarised mammal records.
habitat_hill_species


# 7. Visualise mammal records across both hills############

# Create a grouped bar chart showing the number of mammal
# records for each species across the different habitat types.
#
# fill = Common.Name distinguishes mammal species.
# position_dodge2() places species bars alongside one another.
# facet_wrap(~Hill) separates the results into North and
# South Hill for comparison.


ggplot(
  habitat_hill_species,
  aes(
    x = HabitatType,
    y = Number_of_records,
    fill = Common.Name
  )
) +
  geom_col(
    position = position_dodge2(
      width = 0.8,
      preserve = "single"
    ),
    width = 0.65
  ) +
  facet_wrap(~Hill) +
  labs(
    title = "Mammal Records Across North and South Hill",
    x = "Habitat type",
    y = "Number of records",
    fill = "Mammal species"
  ) +
  theme_minimal() +
  scale_y_continuous(
    breaks = scales::breaks_width(1),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.05))
  ) +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )


