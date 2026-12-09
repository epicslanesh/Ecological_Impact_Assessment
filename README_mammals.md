# Mammal Camera-Trapping Dataset – README

## Sampling Event Data

The GBIF Sampling Event Data template contains two sheets:

**Sampling Events:** Records information about each camera-trapping sampling event, including the camera used, sampling period, location and survey effort. Events should still be included when no mammal observations are recorded, as this allows researchers to distinguish between sampling events with no detections and events where no data were collected.

**Associated Occurrences:** Records mammal observations associated with each sampling event. Each occurrence is linked to its corresponding sampling event using `eventID`. Individual observations are assigned a unique `occurrenceID`.

## Column names, meanings and justifications

| Column name | Meaning | Justification |
|---|---|---|
| `eventID` | Unique identifier containing codes for the hill, survey group, sampling technique, date and survey number. | Identifies and distinguishes individual camera-trapping sampling events. |
| `eventDate` | Date on which the sampling event took place. | Provides information about when sampling occurred. |
| `Timing` | Indicates the period during which the camera trap was active. | Establishes when the camera was operational and provides context for detections. |
| `CameraID` | Identifies the camera used for trapping. | Allows observations to be associated with the relevant camera. |
| `SamplingProtocol` | Describes the sampling technique used. | Documents the method used to collect observations. |
| `Sampling Effort` | Describes the amount of time the camera trap was active. | Provides context for detection records and differences in sampling effort. |
| `LocationID` | Identifies the hill where the camera trap was deployed. | Distinguishes between North and South Hill sampling locations. |
| `decimalLongitude` | Longitude of the camera trap location, recorded in decimal degrees using WGS84. | Provides the geographical location of the camera trap. |
| `decimalLatitude` | Latitude of the camera trap location, recorded in decimal degrees using WGS84. | Provides the geographical location of the camera trap. |
| `GeodeticDatum` | Identifies the coordinate reference datum used. | Ensures the spatial coordinates can be interpreted correctly. |
| `LocationNotes` | Describes characteristics of the camera trap location. | Provides additional context about the environment surrounding the camera. |
| `CountryCode` | Identifies the country where sampling took place. | Provides geographical context for the observations. |
| `occurrenceID` | Unique identifier for each mammal observation, including a numerical indicator distinguishing observations from the same sampling event. | Allows individual observations to be identified and linked to their sampling event. |
| `OccurrenceTimeStamp` | Records the time of an observation using the 24-hour clock and local time zone. | Allows observations to be examined in relation to the time of day and activity patterns. |
| `AirTemperature` | Records ambient air temperature measured by the camera trap. | Provides environmental context at the time of observation. |
| `DayorNight` | Indicates whether the observation was recorded during the day or night. | Allows differences in daytime and nocturnal activity to be examined. |
| `CommonName` | Common name of the mammal recorded. | Provides an accessible description of the animal observed. |
| `ScientificName` | Scientific name of the mammal recorded. | Provides a standardised taxonomic identification. |
| `QuantityIndividuals` | Records the number of individual mammals visible in each camera-trap photograph. | Documents the number of animals observed in each photograph. |
| `HabitatType` | Describes the habitat surrounding the camera trap. | Provides habitat context for recorded mammal observations. |
| `ImageID` | Filename of the image associated with the occurrence. | Allows photographs to be located and used to check or validate species identifications. |
| `GroupID` | Identifies the survey group associated with the observation. | Provides information about which group collected the data. |
| `Direction` | Records the cardinal direction in which the camera trap was facing. | Provides additional context about camera orientation and the area monitored. |

## EventID coding

The `eventID` contains codes identifying the survey location, group, sampling technique, date and individual survey number.

**Hill**
- `NS` = North Slope
- `SS` = South Slope

**Survey group**
- `MAM` = Mammals

**Sampling technique**
- `CT` = Camera Trap

**Survey date**
- `139` = 13 September
- `149` = 14 September
- `159` = 15 September

**Survey number**

A numerical indicator (1, 2, 3, etc.) distinguishes between multiple surveys conducted using the same method or within the same survey period.