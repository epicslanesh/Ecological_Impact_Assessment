
# 1. Load required packages #######################################

library(ggplot2)  # Data visualisation
library(dplyr)    # Data manipulation and summarising
library(tidyr)    # Completing missing combinations of categories


# 2. Import habitat area data 

# Import the CSV containing mapped habitat areas for both hills.
# Each row represents a mapped habitat area, including its
# corresponding hill, Phase 1 habitat classification and area (ha).

habitats <- read.csv("Arran_Habitat_Areas.csv")

# Inspect the imported dataset to check its structure and contents.
head(habitats)
names(habitats)


# 3. Calculate total area by habitat and hill 

# Group records by hill and cleaned Phase 1 habitat classification.
# Sum the area of all polygons belonging to each habitat category.
# na.rm = TRUE excludes missing area values from the calculation.

habitat_summary <- habitats %>%
  group_by(Hill, Phase1_Clean) %>%
  summarise(
    Total_area_ha = sum(Area_ha, na.rm = TRUE),
    .groups = "drop"
  )

# Display the summarised habitat areas.
habitat_summary


# 4. Calculate percentage habitat composition 

# Remove records without a hill or habitat classification.
# Complete() ensures that habitat categories absent from one hill
# are retained
# This allows both hills to be compared using the same categories.

habitat_percent <- habitat_summary %>%
  filter(!is.na(Hill), !is.na(Phase1_Clean)) %>%
  complete(
    Hill,
    Phase1_Clean,
    fill = list(Total_area_ha = 0)
  ) %>%
  group_by(Hill) %>%
  mutate(
    # Calculate the percentage of each habitat relative to
    # the total mapped habitat area within its respective hill.
    Percentage = (Total_area_ha / sum(Total_area_ha)) * 100
  ) %>%
  ungroup()

# Inspect the calculated habitat percentages.
habitat_percent


# 5. Visualise habitat composition: grouped bar chart 

# Compare the percentage cover of each Phase 1 habitat type
# between North and South Hill.
#
# position_dodge2() places the bars alongside one another,
# allowing direct comparison between the two hills.
# reorder() arranges habitat categories according to their
# maximum percentage across the hills.

ggplot(
  habitat_percent,
  aes(
    x = Percentage,
    y = reorder(Phase1_Clean, Percentage, FUN = max),
    fill = Hill
  )
) +
  geom_col(
    position = position_dodge2(
      width = 0.8,
      preserve = "single"
    ),
    width = 0.7
  ) +
  labs(
    title = "Habitat Composition: North and South Hill",
    x = "Percentage of total habitat area (%)",
    y = "Phase 1 habitat type",
    fill = "Hill"
  ) +
  theme_minimal() +
  theme(
    legend.position = "top"
  )


# 6. Visualise habitat composition: pie charts --------

# Create separate pie charts for North and South Hill.
# Each segment represents the percentage of the total mapped
# habitat area occupied by an individual Phase 1 habitat type.
# geom_col() creates the proportional segments
# coord_polar() converts the stacked columns into pie charts.
# facet_wrap() creates a separate chart for each hill.

ggplot(
  habitat_percent,
  aes(
    x = "",
    y = Percentage,
    fill = Phase1_Clean
  )
) +
  geom_col(
    width = 1,
    colour = "white"
  ) +
  coord_polar(theta = "y") +
  facet_wrap(~Hill) +
  labs(
    title = "Habitat Composition of North and South Hill",
    fill = "Phase 1 Habitat"
  ) +
  theme_void() +
  theme(
    legend.position = "right",
    plot.title = element_text(hjust = 0.5)
  )
