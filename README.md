# Baltimore City transit emissions scenario

A county-scale EPA MOVES5 inventory for Baltimore City, and a scenario testing what a 20%
increase in bus service does to on-road emissions.

Self-directed portfolio project. The technical brief is a draft. Not produced for or reviewed by
any agency.

## Finding

Under central assumptions the service increase raises emissions, by roughly 780 tonnes CO2e
per year.

A transit bus in this fleet emits 1,710 g CO2e per mile, against 404 g for the light-duty
vehicles it displaces. Each added bus mile therefore has to remove 4.23 car miles before the
scenario breaks even. A mode-shift chain built from published elasticities delivers 2.67.

Only brake and tire wear fall, because they track total vehicle-miles, which decline slightly.
Combustion-related pollutants all rise, at rates spanning two orders of magnitude: methane
2.76%, NOx 0.184%, CO2e 0.050%.

The break-even ratio is a property of the vehicles rather than of transit service, so this is
a result about diesel and CNG buses more than about bus service. Delivering the same increase
with battery-electric buses reverses the sign: MOVES returns -1,359 tonnes CO2e per year.

That second number is where the more interesting result is. MOVES reports battery-electric
vehicles at zero for every pollutant, because it is a tailpipe model and its boundary ends at
the vehicle. It does report Total Energy Consumption, so the electricity is calculable: 10,237
kWh per weekday, which at eGRID2023's rate for Baltimore's grid subregion is **+731 tonnes CO2e
per year**. The saving is really **-627 t/yr**, and the grid erases 54% of what the model
reports. Quoting the MOVES figure alone would overstate the benefit by a factor of 2.2, and
nothing inside MOVES would reveal it.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/emissions_change_by_pollutant_dark.png">
  <img alt="Percentage change in emissions by pollutant. Methane +2.764%, total gaseous hydrocarbons +1.118%, nitrous oxide +0.350%, NOx +0.184%, CO2 equivalent +0.050%, carbon monoxide +0.005%, PM2.5 brake wear -0.006%, PM2.5 tire wear -0.028%." src="figures/emissions_change_by_pollutant.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/break_even_ratio_dark.png">
  <img alt="Car miles displaced per bus mile added: 4.23 required to break even, 2.67 delivered by the mode shift." src="figures/break_even_ratio.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="figures/bev_grid_boundary_dark.png">
  <img alt="Annual CO2 equivalent change by scenario: current fleet +780 tonnes, battery-electric tailpipe -1,359 tonnes, grid electricity +731 tonnes, net -627 tonnes." src="figures/bev_grid_boundary.png">
</picture>

Interactive versions with tooltips and table views are in `figures/scenario_figures.html`.

## Model configuration

| | |
|---|---|
| Model | MOVES5.0.1, county scale, inventory mode |
| Geography | Baltimore city, MD, FIPS 24510 (the independent city, not Baltimore County 24005) |
| Period | July 2025, weekday, hours 1 to 24 |
| Runs | Baseline, +20% bus service, and +20% bus service on battery-electric buses |
| Vehicles | All 13 source types, all valid fuel combinations |
| Processes | Running exhaust, start exhaust, brake wear, tire wear, plus evaporative processes pulled in as VOC prerequisites |
| Output | Hour / county, by process, road type, source use type and fuel type |

## Local data supplied

| Input | Value | Source |
|---|---|---|
| Annual VMT | 3,250 million vehicle-miles | MDOT SHA 2025 Mileage Report, table FCAVMT-ALL, all systems |
| Road type split | 36.708% urban restricted, 63.200% urban unrestricted, 0.092% rural unrestricted | Same report, functional classes 1 to 7 |
| Vehicle population | 275,949 registered vehicles plus 263 transit buses | MDOT MVA registrations July 2025; MTA Maryland and Charm City Circulator via NTD 2024 |

Everything else is an EPA MOVES5 default. `notes/EPA_Defaults_Log.md` records each one, whether
it is genuinely county-specific or a national average, and which direction it biases the result
if wrong.

Baseline and scenario runs are identical except for three annual VMT values, so any difference
in output is attributable to the intervention.

## Scenario derivation

```
+20% transit bus vehicle-miles
  x 0.60    service elasticity of ridership        Litman (VTPI); Pratt 1999; Fearnley & Bekken 2005
  / 1.30    boardings per linked trip              transfer adjustment
  x 0.375   share representing a car trip removed  Litman, "a quarter to half"
  x 6.5     average auto trip length, miles        placeholder, not sourced
```

Annual VMT changes applied:

| sourceTypeID | Baseline | Scenario | Change |
|---|---|---|---|
| 42 Transit bus | 6,082,373 | 7,298,847 | +1,216,475 |
| 21 Passenger car | 989,663,746 | 988,507,191 | -1,156,554 |
| 31 Passenger truck | 1,794,173,514 | 1,792,076,783 | -2,096,732 |

The other ten source types are byte-identical between the two input files.

The battery-electric variant changes one further file and nothing else: `fuel_avft.txt`, shifting
16.667 percentage points of transit bus vehicle-miles from combustion fuels to battery-electric,
which is the share of scenario bus miles that the added service represents. Derivation and
verification are in `docs/bev_variant.md`.

## Repository

```
docs/        technical brief, methodology, battery-electric variant
notes/       defaults log: every input, its source, and its likely bias
sql/         extraction and verification queries, numbered in the order they are run
runspecs/    MOVES .mrs run specifications
cdm_inputs/  county database input files and importer XML
exports/     verified query results as CSV
figures/     charts, static and interactive
data/        public source data, git-ignored and re-fetchable from Sources below
```

## Reproducing

1. Install MOVES5.0.1. Windows only; the installer bundles MariaDB 11.4.
2. Create a county input database and import `cdm_inputs/baseline_2025/`, or rebuild it from
   `cdm_inputs/cdb_baltimore_city_2025_importer_v2.xml`.
3. Open `runspecs/baltimore_county_baseline_v3_2025.mrs` and execute.
4. Run `sql/03_verification_checks.sql` against the output database and compare to the table
   below.
5. For the scenario, copy the input database, swap in
   `cdm_inputs/scenario_2025/SourceTypeYearVMT_scenario_2025.txt`, and run
   `runspecs/baltimore_county_scenario_v1_2025.mrs`.
6. For the battery-electric variant, copy the scenario database with
   `sql/05_copy_scenario_db.sql`, verify with `sql/06_verify_db_copy.sql`, empty the `avft`
   table, import `cdm_inputs/scenario_bev_2025/fuel_avft_bev_2025.txt` through the County Data
   Manager, and verify with `sql/07_verify_avft_import.sql`. Re-run
   `runspecs/baltimore_county_scenario_v1_2025.mrs` with only the input and output database
   names changed. Compare all three runs with `sql/04_bev_comparison.sql`.

`MOVESConfiguration.txt` holds the MOVES database credentials and is git-ignored. The queries
here expect a separate read-only database user.

## Verification

Values the baseline run returned, all from direct SQL against the output database:

| Check | Value | Expected |
|---|---|---|
| Distance, July weekday | 10,362,142 miles | 9.94 M from an independent SHA-based calculation, 4% agreement |
| Source hours operating | 377,574 | |
| Population | 276,106 | 276,106, exactly the imported file |
| Starts | 1,302,992 | |
| Starts per vehicle per day | 4.72 | normal range 4 to 6 |
| Road type shares | 36.7095 / 63.2032 / 0.0873 / 0 | 36.708 / 63.200 / 0.092 / 0 from the input file |

The independent distance check applies MOVES' own July fraction (0.0923) and weekday fraction
(0.762) to MDOT SHA's 3,250 million annual VMT across roughly 23 July weekdays. It never uses
SHA's figure as an input to the model run being checked.

The MOVES Summary Report GUI reported total distance for this run as 229,447,431 miles, 22.1
times the value in `movesactivityoutput`. It was caught because the reported figure was about
20 times the previous baseline while per-mile emission rates were unchanged, which points at a
counting problem rather than a modelling one. The mechanism is still unexplained: the obvious
hypothesis, that the reporter repeats activity rows once per pollutant-process combination,
predicts different factors for a one-process and a four-process run, and the observed factor
was 22.14 in both. Every figure in this repository comes from a query in `sql/`, not from the
GUI reporter. An earlier baseline taken from that tool was discarded.

## Limitations

Average auto trip length, 6.5 miles, is a placeholder and multiplies straight through to the
result. It is the highest-value input to tighten.

The scenario removes vehicle-miles but not trips, so start emissions are identical between the
two runs. A real mode shift removes cold starts too, which understates the benefit on CO and
VOC.

Transit bus VMT is understated by roughly 25%. The model implies 23,127 vehicle-miles per bus
per year against MTA's published 28,382 revenue miles per bus, and total miles must exceed
revenue miles.

Vehicle-class splits of both VMT and population come from national data, FHWA Highway
Statistics 2024 and MOVES5 fleet composition respectively. Both likely understate combination
trucks and buses given the Port of Baltimore and interstate through-traffic.

Every source type receives the same road-type distribution, because SHA publishes VMT by
functional class but not by functional class and vehicle class together.

Annualisation is approximate. The 780 t/yr figure scales a single July weekday.

MOVES produces an emissions inventory, not ambient concentrations. Nothing here supports claims
about exposure or health outcomes.

The grid term is a lower bound. eGRID's rate is measured at the generator, so it excludes
transmission and distribution losses of around 5% and the whole upstream fuel cycle. It is also a
single-year figure, and the grid decarbonises over the service life of the buses.

The first three of these bias against the finding, so its direction is more robust than its
magnitude.

## Sources

- [EPA MOVES5](https://www.epa.gov/moves/latest-version-motor-vehicle-emission-simulator-moves) and the [model source](https://github.com/USEPA/EPA_MOVES_Model)
- [MDOT SHA 2025 Mileage Reports](https://www.roads.maryland.gov/OPPEN/2025_Mileage_Reports.pdf)
- [MDOT MVA vehicle registrations by county](https://opendata.maryland.gov/Transportation/MVA-Vehicle-Registrations-by-County-as-of-Each-Mon/db8v-9ewn)
- FTA National Transit Database: [MTA Maryland, 30034](https://www.transit.dot.gov/sites/fta.dot.gov/files/transit_agency_profile_doc/2024/30034.pdf) and [City of Baltimore, 30201](https://www.transit.dot.gov/sites/fta.dot.gov/files/transit_agency_profile_doc/2024/30201.pdf)
- [FHWA Highway Statistics 2024](https://www.fhwa.dot.gov/policyinformation/statistics/2024/)
- [EPA eGRID2023 summary tables](https://www.epa.gov/system/files/documents/2025-06/summary_tables_rev2.pdf), RFC East subregion CO2 equivalent output emission rate
- Litman, *Transit Elasticities*, Victoria Transport Policy Institute, after Pratt (1999) and Fearnley & Bekken (2005)
- [MDE mobile source documentation for the Baltimore ozone nonattainment area](https://mde.maryland.gov/programs/air/AirQualityPlanning/Documents/Baltimore%20Ozone%20NAA%2070ppm/Appendix%20E%20-%20Mobile%20Documentation.pdf), used as a reference implementation
