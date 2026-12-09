# Phase 1 Habitat Survey – README

## Sampling Event Data

The dataset follows the GBIF Sampling Event Data format and contains two sheets:

- **Sampling Events:** Contains information about each survey event, including the survey date, method, location and sampling effort.
- **Associated Occurrences – South:** Contains the species records associated with each sampling event. Each record is linked to its sampling event using `eventID` and has a unique `occurrenceID`.

## Column names

| Column name | Description |
|---|---|
| `eventID` | Unique ID containing codes for the hill, survey group, survey method, date and survey number. |
| `eventDate` | Date the survey was conducted. |
| `SamplingProtocol` | Survey method used. |
| `Sampling Effort` | Time spent conducting the survey. |
| `LocationID` | Identifies the hill surveyed. |
| `decimalLongitude` | Longitude of the survey location in decimal degrees. |

## Data processing

- Taxonomic information for recorded species was retrieved from GBIF.
- R was used to match species names and populate the relevant taxonomic columns.
- The cleaned dataset was saved as `results/1_clean_veg_survey.csv`.
- Some species names contained spelling errors and could not initially be matched with GBIF.
- These names were corrected manually before retrieving the missing taxonomic information.
- The final South Hill occurrence dataset was saved as `results/associated_occurrences_south.csv`.

## Figures

Maps showing the surveyed habitat feature points are stored in the `figs` folder.

```text
figs/
├── featurepoints1.png
├── featurepoints2.png
├── featurepoints3.png
├── featurepoints4.png
├── featurepoints5.png
├── featurepoints6.png
├── featurepoints7.png
└── full_map_feature_points.png
```

## GBIF template notes

The template uses Darwin Core (DwC) terms and is structured for publication through the GBIF Integrated Publishing Toolkit (IPT).

- **Sampling Events** maps to the Event Core.
- **Associated Occurrences** maps to the Occurrence Extension.
- Each occurrence must be linked to a sampling event using `eventID`.
- Required and recommended terms are indicated in the template headers.
- Additional columns must use appropriate Darwin Core terms.
- Column names must not be changed, although columns can be reordered.
- Lists should use the pipe (`|`) separator where applicable.

**Darwin Core references:**
- Event Core: http://rs.gbif.org/core/dwc_event_2016_06_21.xml
- Occurrence Extension: http://rs.gbif.org/core/dwc_occurrence_2015-07-02.xml
**Darwin