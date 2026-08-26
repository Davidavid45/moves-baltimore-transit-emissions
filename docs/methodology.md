# Methodology

Baltimore City, 2025. How each input was derived, how the scenario was constructed, and what
was checked before any figure was used.

## 1. Scale and geography

County scale, inventory mode. Default Scale was used only to verify the installation, and for
this county it produced roughly nine times too much VMT: 77.6 million miles for a single July
weekday for passenger cars alone, against a city population near 570,000. At Default Scale the
user supplies no activity data and MOVES allocates national VMT downward by surrogate, which
reconciles to the national total but carries no guarantee for an individual county.

The population allocation behaved much better than the VMT allocation. Default Scale gave
Baltimore City 291,040 vehicles against MVA's observed 275,949, a 5.5% difference. Two
different surrogate mechanisms, only one of which failed.

Geography is FIPS 24510, Baltimore city, which is an independent city and a separate MOVES
county from Baltimore County (24005).

## 2. Activity data

### Annual VMT

MDOT SHA 2025 Mileage Report, table FCAVMT-ALL, Baltimore City row, all systems (SHA, toll,
county and municipal): 3,250 million annual vehicle-miles. The report year matches the analysis
year, so no growth factor is applied.

### Road type distribution

From the same report, functional classes 1 to 7 mapped to MOVES road types: 36.708% urban
restricted, 63.200% urban unrestricted, 0.092% rural unrestricted, 0% rural restricted. Rural
restricted returning exactly zero in the output is one of the checks that geography was applied
correctly, since Baltimore City has no rural interstates.

### Vehicle-class split

The 3,250 million total is local and observed. Its distribution across vehicle classes is not.
It uses FHWA Highway Statistics 2024 Table VM-1, All Urban column, which is a national average.
This likely understates combination trucks and buses given the Port of Baltimore, I-95, I-895
and I-83 through-traffic, and the city's transit provision.

The best available refinement is MDOT SHA vehicle classification counts, which would give a
Maryland-specific split in place of a national one.

### HPMS class to source type

MOVES5 uses `HPMSVtypeID = 25`, "Light Duty Vehicles". IDs 20 and 30 from earlier MOVES
versions are not used; the import rejects them and reports 25 as missing, which is how the
codes were confirmed rather than assumed. The six classes used are 10 motorcycles, 25 light
duty, 40 buses, 50 single unit trucks, 60 combination trucks.

The scenario required transit bus VMT to move on its own, but HPMS class 40 lumps transit,
school and other buses together. The VMT input was therefore switched from HPMS class to source
type, which allows sourceTypeID 42 to change alone. Within-class allocation to source types
used each source type's share of baseline weekday miles from the HPMS-based run.

The conversion was verified by re-running the baseline with the source type input: it returned
10,362,141.914 miles against 10,362,142.146 from the HPMS input, a difference of 0.23 miles in
10.4 million.

## 3. Vehicle population

Total: 275,949 registered vehicles, MDOT MVA registrations by county, July 2025, matching the
runspec month exactly.

Distribution across the 13 source types uses MOVES5's own national fleet composition, read from
`movesdb20241112.sourcetypeyear` for yearID 2025. That gives passenger trucks 53% of the fleet
against passenger cars at 33%, reflecting MOVES' read of the shift to SUVs and pickups.

### Transit bus override

The national rescale gave 106 transit buses, implying 70,600 miles per bus per year, roughly
double what a transit bus does. A national per-capita share cannot see that a city hosts a major
transit agency. It was replaced with 263:

- 240 for MTA Maryland allocated to the city. NTD 2024, agency 30034: 712 buses available for
  maximum service and 20,207,801 annual bus revenue miles agency-wide, with the city share taken
  as 37%.
- 23 for the Charm City Circulator, counted directly rather than allocated. NTD 2024, agency
  30201: 23 buses available for maximum service, 400,868 annual revenue miles, entirely within
  the city. Ferryboat mode excluded as not on-road.

Buses were added to the MVA total rather than substituted into it, since state-owned agency
vehicles are not registered to the county. Final population 276,106.

The 37% city share is derived rather than measured and is the weakest remaining input. The
proper fix is to compute revenue miles inside the city boundary from MTA's public GTFS feed by
clipping `shapes.txt` to the boundary and weighting by trip frequency, which would replace both
the population allocation and the transit bus VMT with measured quantities.

## 4. Process selection

Running exhaust, start exhaust, brake wear and tire wear. Evaporative processes enter only as
VOC prerequisites.

Start exhaust matters here because a mode shift removes trips, and trips generate cold starts.
A running-exhaust-only process set can see miles but not trips, and would understate the benefit
on CO and VOC. Brake and tire wear were added because they are PM2.5 that does not scale with
fuel consumption, buses are heavy, and they respond differently from the exhaust processes.

Evaporative processes were not modelled as a separate objective. A July analysis in an ozone
nonattainment area has a real evaporative VOC story, deferred rather than dismissed.

## 5. Scenario construction

A 20% increase in transit bus vehicle-miles within Baltimore City, expressed relative to the
model's own baseline rather than to MTA's published revenue miles. Scaling the baseline keeps
the scenario internally consistent and avoids a second assumption about what share of MTA's
regional service falls inside city limits.

The light-duty reduction comes from a four-step chain, each step separately sourced:

| Parameter | Low | Central | High | Source |
|---|---|---|---|---|
| Service elasticity of ridership | 0.50 | 0.60 | 0.70 | Litman (VTPI); Pratt 1999; Fearnley & Bekken 2005 |
| Boardings per linked trip | 1.30 | 1.30 | 1.30 | transfer adjustment |
| Share representing a car trip removed | 0.25 | 0.375 | 0.50 | Litman, "a quarter to half" |
| Average auto trip length, miles | 5.0 | 6.5 | 8.0 | not sourced, placeholder |

The third step is the one most easily skipped. New transit riders come from walking, cycling,
trips that would not otherwise have happened, and shifted departure times, not only from cars.
Omitting it overstates the VMT reduction by a factor of two to four.

Only the VMT file differs between the baseline and scenario input databases. The database was
copied whole and one file replaced, so any difference in output is attributable to the
intervention rather than to a rebuild.

The scenario was checked against its own inputs: daily VMT fell by 6,479 miles, where the
applied annual change of -2,036,811 predicts -6,494, agreeing to 0.2%.

## 6. Result and sensitivity

Per-mile rates, both from the same baseline run: transit bus 1,709.9 g CO2e per mile, displaced
light-duty mix 404.1 g per mile, weighted across passenger car at 336.1 and passenger truck at
441.7. Break-even therefore requires 4.23 car miles removed per bus mile added.

The central chain delivers 2.674 car miles per bus mile (3,253,286 car miles removed against
1,216,475 bus miles added), which falls short and produces a net increase of roughly 780 tonnes
CO2e per year. A hand calculation made before the run predicted 765 tonnes.

The delivered ratio scales linearly with elasticity, auto-shift share and trip length, so the
low and high parameter cases give:

| Case | Car miles per bus mile | Against break-even of 4.23 |
|---|---|---|
| Low | 1.14 | emissions rise |
| Central | 2.67 | emissions rise |
| High | 5.12 | emissions fall |

The sign flips inside the published parameter range, near the top of it. These two outer values
are scaled from the central chain arithmetically and were not run through MOVES separately.

The 4.23 break-even ratio is the more robust part of the result, because both per-mile rates
come from the same run on the same fleet. The absolute tonnages depend on parameters that still
need work.

## 7. Verification

Six checks are in `sql/03_verification_checks.sql` with expected values in the comments. The
results are in `exports/baseline_v2/`.

1. Diurnal profile. 24 hourly rows with a commute curve: trough at hour 4 (48,376 miles),
   morning peak at hour 8 (721,560), evening peak at hour 18 (802,345), evening above morning.
2. Daily VMT against published state data. Applying MOVES' own July fraction (0.0923) and
   weekday fraction (0.762) to SHA's 3,250 million annual VMT across roughly 23 July weekdays
   predicts 9.94 million. The model returned 10.36 million.
3. Population. 276,106, matching the imported file exactly.
4. Starts per vehicle. 1,302,992 / 276,106 = 4.72 per day, inside the normal 4 to 6 range.
5. Road type shares. 36.7095 / 63.2032 / 0.0873 / 0 against inputs of 36.708 / 63.200 / 0.092 / 0.
6. CO2e per mile by source type, used for the break-even calculation.

An independent cross-check on two inputs that were never designed to be compared: 3,250 million
annual miles divided by 275,949 registered vehicles is 11,777 miles per vehicle per year,
against a US average near 11,000. Baltimore lands 7% above, in the expected direction, since
SHA counts every mile driven on city roads including through-traffic while MVA counts only
vehicles registered in the city.

The Phase A installation run was checked for internal consistency rather than accuracy: for
gasoline passenger cars on urban unrestricted roads, 2.527e14 J over 49,394,552 miles is
5.12e6 J per mile, which at roughly 1.27e8 J per gallon implies a fleet economy near 24.8 mpg;
1.99e6 gallons at roughly 8,887 g CO2 per gallon gives 17.7e9 g CO2 against MOVES' reported
18.4e9 g, within 4%.

## 8. Version and tooling notes

- MOVES5.0.1 ships no sample runspecs, despite documentation describing them.
- The installer bundles MariaDB 11.4. No manual `my.ini` configuration was needed.
- `mysqlPassword` in `MOVESConfiguration.txt` is not the literal database password, so direct
  `mysql` connections as user `moves` fail. HeidiSQL ships with MariaDB and carries a working
  saved MOVES connection, which is the simplest route to SQL access.
- Saving from the MOVES GUI directly to a redirected UNC path produces empty files. Java file
  dialogs do not flush reliably over UNC; save locally and copy.
- County Scale has no default VMT to export, since supplying it is the point of the mode. The
  month, day and hour fractions do export populated; the quantities do not.
- `Export Default Data` exists on some County Data Manager tabs and not others. Where it exists
  it is more useful than `Create Template`, because it returns populated EPA values.
- The Summary Report tool does not expose Population as a data item, regardless of which
  processes are in the run.

## 9. The battery-electric variant

A third run asks what changes if the added service is delivered by battery-electric buses. It
uses the same construction discipline: one file differs from the scenario input database, in that
case `fuel_avft.txt`, shifting 16.667 percentage points of transit bus vehicle-miles from
combustion to battery-electric. Derivation, verification and results are in `bev_variant.md`.

The reason it belongs in a methodology note rather than only in the results is that it is where
the model's boundary becomes visible. MOVES reports battery-electric vehicles at zero for every
pollutant because it stops at the vehicle. It does report Total Energy Consumption, so the
electricity is quantifiable, and applying a published grid emission rate to it recovers a term
the model cannot produce and removes 54% of the saving the model reports. Which figure is correct
depends entirely on the question being asked, and the boundary belongs next to the number
whenever the number is quoted.

## 10. Refinement priorities

1. Average auto trip length, currently a placeholder and a direct multiplier on the result.
   Candidates are NHTS and the Baltimore Metropolitan Council regional model.
2. MTA city share via GTFS clipping, which would fix the transit bus VMT and the population
   allocation together.
3. MTA fleet composition. The agency operates hybrids and battery-electric buses, so the real
   fleet is likely cleaner than MOVES' default transit bus, and this bears directly on the
   headline finding.
4. Vehicle classification counts from MDOT SHA, replacing FHWA national shares.
