# Birds and Bats Dataset – README

## Dataset structure

The dataset follows the GBIF Sampling Event Data structure and uses Darwin Core (DwC) terms to organise sampling event and associated occurrence information.

The dataset contains two main components:

- **Sampling Events:** Records information about each sampling event, including the sampling protocol, sampling effort, event date and locality.
- **Associated Occurrences:** Records species occurrence data linked to individual sampling events through the `eventID` field.

The sampling event structure allows occurrence records to be associated with the relevant survey period and location.

## Data recording and interpretation

### Bat presence and absence

Instead of using the standard Darwin Core `occurrenceStatus` values of `present` and `absent`, bat records were initially recorded using:

- `1` = Present
- `0` = Absent

The species list used for bat presence/absence recording was provided by Guillaume.

**Important:** When interpreting presence/absence data using Darwin Core, use the `occurrenceStatus` column and ensure that values have been appropriately standardised.

Where an AudioMoth recording failed or did not produce WAV files, the corresponding entries were recorded as `NA`, as no data were available for that sampling period. These records should not be interpreted as confirmed absences.

### Acoustic identification criteria

Only species detections with both `det_prob` and `class_prob` values greater than or equal to 0.3 were counted as present in the sample. This threshold was applied to both bird and bat acoustic data.

### Bat recording periods

Bat recordings were processed using BatDetect2 for the morning and evening recording periods only. Afternoon recordings were not processed using BatDetect2.

Recording effort differed between sampling periods:

- Morning (M): 3.5 hours
- Afternoon (A): 2 hours
- Evening (E): 3.5 hours

Consequently, recording effort was not equal across all periods and should be considered when comparing detections.

## Abbreviations and coding

| Code | Meaning |
|---|---|
| M | Morning |
| A | Afternoon |
| E | Evening |
| 1 | Present |
| 0 | Absent |
| NS | North slope |
| SS | South slope |
| BBS | Bird and bat surveys |
| AUBA | AudioMoth bat |
| AUBI | AudioMoth bird |
| PC | Point count |

## Potential Chiroptera species recorded on Arran

The following list was provided as the potential bat species list for the survey:

- *Pipistrellus pipistrellus*
- *Myotis nattereri*
- *Nyctalus noctula*
- *Nyctalus leisleri*
- *Eptesicus serotinus*
- *Barbastella barbastellus*
- *Pipistrellus nathusii*
- *Myotis alcathoe*
- *Myotis mystacinus*
- *Myotis brandtii*
- *Myotis daubentonii*
- *Plecotus auritus*
- *Plecotus austriacus*
- *Myotis bechsteinii*
- *Pipistrellus pygmaeus*
- *Rhinolophus ferrumequinum*
- *Rhinolophus hipposideros*