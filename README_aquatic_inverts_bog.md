# GBIF IPT Template: Sampling Event Data

The GBIF Sampling Event Data template is used to organise species data collected through standardised biodiversity sampling and monitoring protocols. It contains two sheets: Sampling Events, which maps to the Event Core, and Associated Occurrences, which maps to the Occurrence Extension when publishing data through the Integrated Publishing Toolkit (IPT).

## Sheet Name and Purpose

### Sampling Events

This sheet records individual sampling events, including the sampling protocol followed, sample size and locality. Events should be recorded even when no associated occurrence data are available, as this allows researchers to interpret potential species absences. Where an event forms part of a series, the relevant `parentEventID` should also be provided.

**Notes:**
1. The header row identifies required and recommended terms. Definitions and examples are available through the header cell descriptions.
2. Additional columns may be added, but only Darwin Core terms from the Event Core should be used.
3. Columns may be reordered, but their header names must remain unchanged.
4. Where applicable, lists should be separated using the pipe (`|`) character.

### Associated Occurrences

This sheet records organism occurrence data associated with individual sampling events. Each occurrence record must be linked to its corresponding sampling event using `eventID`.

Abundance or cover should be recorded using `individualCount` and/or the combination of `organismQuantity` and `organismQuantityType`. Presence and absence data can be represented using `occurrenceStatus` values of `present` or `absent`.

Individual occurrence locations should only be provided where they differ from the sampling event location. Otherwise, the location is inherited from the associated event.

**Notes:**
1. The header row identifies required and recommended terms. Definitions and examples are available through the header cell descriptions.
2. Additional columns may be added, but only Darwin Core terms from the Occurrence Extension should be used.
3. Columns may be reordered, but their header names must remain unchanged.
4. Where applicable, lists should be separated using the pipe (`|`) character.

## Additional notes specific to this dataset

**Visual range:** No specific sample size value or unit was recorded, as surveys were conducted through visual observation of organisms encountered within the observable sampling area. Sampling effort was therefore not expressed as a defined sample size.

**Scientific names and common names:** All recorded organisms, with the exception of beetles, were identified at the larval stage. Taxonomic identification was recorded to the level supported by the available specimens and identification features.