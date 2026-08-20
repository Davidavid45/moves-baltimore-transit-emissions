# Defaults and assumptions log — Baltimore City 2025

Standing record. Supersedes the blank template. Every input in the county database, what it
is, where it came from, and what it biases if wrong.

**Geography:** Baltimore city, MD — FIPS **24510** (independent city, not Baltimore County 24005)
**Analysis year:** 2025 · **Period:** July, weekday, hours 1–24
**Input database:** `cdb_baltimore_city_2025` · **Model:** MOVES5.0.1, default DB `movesdb20241112`

---

## 1. Local data supplied

| Input | Value | Source |
|---|---|---|
| **Annual VMT** | 3,250 M vehicle-miles | MDOT SHA 2025 Mileage Report, table FCAVMT-ALL, all systems (SHA + toll + county + municipal). Year matched to analysis year, so **no growth factor applied** |
| **Road type distribution** | 36.708% urban restricted / 63.200% urban unrestricted / 0.092% rural unrestricted / 0% rural restricted | Same report, functional classes 1–7 mapped to MOVES road types |
| **Vehicle population** | 275,949 total | MDOT MVA vehicle registrations by county, **July 2025** — exact month match to the runspec |

**Cross-check on the first and third:** 3,250 M miles ÷ 275,949 vehicles = **11,777 miles per
vehicle per year**, against a US average near 11,000. Baltimore ~7% above, which is the
expected direction — SHA counts every mile driven on city roads including commuters and
through-traffic, while MVA counts only vehicles registered in the city. Two state datasets
never designed to be compared, agreeing to within 7% of the national norm.

---

## 2. EPA defaults accepted unchanged

**These three are genuinely county-specific in MOVES, not national averages.** Worth stating
explicitly, because the common criticism of MOVES defaults does not apply to them.

| Input | Note |
|---|---|
| **Meteorology** | `zoneID 245100`. July hourly temperature 69.6–87.6°F with inversely tracking humidity — a real Baltimore July profile |
| **Fuel** (supply, formulation, usage fraction, AVFT) | `countyID 24510`. Reflects Maryland fuel requirements; E-85 usage split 0.969 / 0.031 |
| **I/M Programs** | `countyID 24510`, `stateID 24`, biennial inspection, model-year groups 1977–1995 and 1996–2023, compliance factors 87.84 / 87.36. **This is Maryland's actual VEIP program**, already encoded |

**These are national or generic and were accepted for lack of a local source.**

| Input | Note |
|---|---|
| **Age distribution** | No local registration-age data. Improving it would require MVA VIN decoding, as MDE did for the SIP |
| **Average speed distribution** | No local speed data. Would require a regional travel demand model |
| **Month / day / hour VMT fractions** | July fraction 0.0923 against 0.0833 for an average month; motorcycles 0.1333, reflecting summer riding |
| **Starts — `startsPerDay`, soak distribution** | **Became material at the process expansion.** Green from first opening the CDM and never touched, which was harmless while the runspec was running-exhaust-only. Now that start exhaust is modelled it directly drives a large share of CO and VOC. No local trip-frequency data available; improvement would need household travel survey or regional model trip data |
| **Hotelling, Idle, Retrofit, Generic** | Defaults; minor or not exercised for a Baltimore City on-road inventory |

---

## 3. Assumptions requiring disclosure

**Vehicle-class split of VMT.** The 3,250 M total is local and observed; its distribution
across the six HPMS classes uses **FHWA Highway Statistics 2024 Table VM-1 "All Urban"**
national shares — the most recent edition published (FHWA runs about a year in arrears, so no
2025 edition exists). Likely **understates combination trucks and buses** given the Port of
Baltimore, interstate through-traffic and local transit provision.
*Best refinement:* MDOT SHA vehicle classification counts.

**Uniform road type split across vehicle types.** SHA publishes VMT by functional class but
not by functional class *and* vehicle class, so every source type receives the same road-type
distribution. In reality combination trucks concentrate on interstates far more than
motorcycles do. **This matters because road type is the axis the scenario acts on.**

**Vehicle-type split of population.** Total observed (MVA); distribution across the 13 source
types taken from MOVES5's own national fleet composition (`movesdb20241112.sourcetypeyear`,
yearID 2025). Note this gives passenger trucks 53% of the fleet against cars at 33% — MOVES'
read of the US shift to SUVs and pickups.

**Transit bus population — overridden.** The national rescale gave **106**, which is
implausible: it implies 70,600 miles per bus per year, roughly double what a transit bus does.
A national per-capita share cannot see that a city hosts a major transit agency. Replaced with
**263**:

- **240** — MTA Maryland allocated to Baltimore City. NTD 2024 (agency 30034): 712 buses
  available for maximum service, 20,207,801 annual bus revenue miles, agency-wide. City share
  taken as 37%.
- **23** — Charm City Circulator, counted directly. NTD 2024 (agency 30201, City of
  Baltimore): 23 buses available for maximum service, 400,868 annual bus revenue miles,
  **100% within Baltimore City** so no allocation needed. Ferryboat mode excluded as
  non-on-road.

*Cross-check:* implied 28,459 MOVES vehicle-miles per bus per year against MTA's published
28,382 revenue miles per bus — a ratio of 1.00, where ~1.10 would be expected since MOVES VMT
includes deadhead and revenue miles do not. **This suggests the transit-bus VMT allocation is
roughly 10% low**, not that the population is wrong.

*Buses added to rather than subtracted from the MVA total* (state-owned agency vehicles are not
registered to the county), giving 276,106.

**Baltimore City share of MTA service (37%).** Derived, not measured. **This is the weakest
remaining input, and it matters** — the headline finding turns on bus emissions.
*Proper fix:* compute revenue miles inside the city boundary from MTA's public GTFS feed by
clipping `shapes.txt` to the city boundary and weighting by trip frequency. That would replace
both the population allocation and the bus VMT with a measured quantity.

---

## 4. Model configuration decisions

- **County Scale**, inventory mode. Default Scale was used only for the Phase A install
  verification and produced VMT roughly 9x too high for this county. Details in docs/methodology.md.
- **All 13 source types**, all valid fuel combinations. Necessary because the SHA VMT figure
  is an all-vehicle total; modelling a subset would require inventing a vehicle-class share.
- **All five road types** included, per EPA guidance for national and county scale runs.
- **Processes: running exhaust, start exhaust, brake wear, tire wear.** Start exhaust is not
  optional for a mode-shift scenario — the intervention removes *trips*, and trips generate
  cold starts. A mileage-only process set would systematically understate the benefit on CO
  and VOC.
- **Evaporative processes not included.** A July analysis in an ozone nonattainment area has a
  real evaporative VOC story; deferred rather than dismissed.

---

## 5. Refinement priorities, in order

1. **Average auto trip length** — currently a placeholder in the mode-shift chain and a direct
   multiplier on the headline result. Candidates: NHTS, Baltimore Metropolitan Council model.
2. **MTA city share via GTFS** — replaces the weakest input with a measured one, and fixes
   transit bus VMT and population together.
3. **MTA fleet composition** — the agency operates hybrids and battery-electric buses, so the
   real fleet is likely cleaner than MOVES' default transit bus. Bears directly on the
   headline finding.
4. **Vehicle classification counts** from MDOT SHA, replacing FHWA national shares.
