# Would expanding bus service reduce emissions in Baltimore City?

A county-scale EPA MOVES5 analysis

Oluwasegun (David) Adegoke. Self-directed portfolio project, August 2026.
Model: MOVES5.0.1, county scale, inventory mode. Draft.

## Question

If Baltimore City increased bus service by 20%, what would happen to on-road emissions, and
which pollutants, vehicle types and emission processes would drive the change?

## Answer

Emissions would most likely rise. Under central assumptions the scenario adds roughly 780
tonnes of CO2e per year. The sign flips near the top of the published elasticity range, but
the central case and the conservative case both point the same way.

The mechanism is arithmetic that is easy to skip past. A transit bus in this fleet emits
1,710 g CO2e per mile; the light-duty vehicles it displaces average 404 g. Every bus mile added
therefore has to remove 4.23 car miles just to break even. The mode-shift chain, built from
published elasticities, delivers 2.67.

## Method

Baseline: a county-scale MOVES5 run for Baltimore City (FIPS 24510), July 2025 weekday, all 13
source types, four emission processes (running exhaust, start exhaust, brake wear, tire wear).
Local activity data:

| Input | Value | Source |
|---|---|---|
| Annual VMT | 3,250 million | MDOT SHA 2025 Mileage Report, FCAVMT-ALL, all systems |
| Road type split | 36.7% urban restricted, 63.2% urban unrestricted | Same, functional classes 1 to 7 |
| Vehicle population | 275,949 plus 263 transit buses | MDOT MVA registrations July 2025; MTA and Charm City Circulator via NTD 2024 |

All other inputs are EPA MOVES5 defaults. Meteorology, fuel formulation and the VEIP inspection
programme are county-specific within MOVES and were accepted as such. Age and speed
distributions are national and were accepted for lack of a local source.

Scenario: a 20% increase in transit bus vehicle-miles, with a light-duty reduction derived from
a four-step chain, each step separately sourced.

```
+20% bus service
  x 0.60   service elasticity of ridership        Litman (VTPI); Pratt 1999; Fearnley & Bekken 2005
  / 1.30   boardings per linked trip              transfer adjustment
  x 0.375  share representing a real car trip     Litman, "a quarter to half"
  x 6.5    average auto trip length, miles        placeholder, not sourced
```

Baseline and scenario runs are identical in every respect except three VMT values, so any
difference in output is attributable to the intervention alone. Full derivations are in
`docs/methodology.md`.

## Results

Change per July weekday, baseline against scenario:

| Pollutant | Change | % |
|---|---|---|
| Methane (CH4) | +10,158 g | +2.764% |
| Total gaseous hydrocarbons | +10,562 g | +1.118% |
| Nitrous oxide (N2O) | +540 g | +0.350% |
| Oxides of nitrogen (NOx) | +6,778 g | +0.184% |
| CO2 equivalent | +2,491,917 g | +0.050% |
| Carbon monoxide | +2,128 g | +0.005% |
| PM2.5 brake wear | -3.7 g | -0.006% |
| PM2.5 tire wear | -4.4 g | -0.028% |

Only brake and tire wear fall. They track total vehicle-miles, which decline slightly.
Everything combustion-related rises.

NOx rises nearly four times faster than CO2 in percentage terms. Diesel buses are NOx-intensive
relative to the light-duty fleet they displace, so the pollutant deteriorating fastest is a
criteria pollutant with direct health consequences rather than the greenhouse gas.

Methane rises 55 times faster than CO2. MTA's fleet includes compressed natural gas buses, and
unburned methane slip is characteristic of CNG engines. It is small in absolute CO2e terms, but
it works as a diagnostic signature: the pattern of which pollutants move, and by how much,
identifies what changed in the fleet without being told.

## The battery-electric variant

Delivering the same 20% service increase on battery-electric buses reverses the result. The
intervention was expressed by shifting 16.667 percentage points of transit bus AVFT from
combustion fuels to battery-electric, that being the share of scenario bus miles the added
service represents; the model confirmed total transit bus miles unchanged to within 0.007 of a
mile and the electricity share up by exactly 16.6667 points.

MOVES returns **-1,358.7 tonnes CO2e per year**. Every combustion pollutant reverses: NOx from
+0.184% to -0.048%, methane from +2.764% to -0.129%. Brake wear falls about six times further
than in the scenario, which is regenerative braking.

That number should not be quoted on its own. MOVES reports battery-electric vehicles at zero for
every pollutant because it is a tailpipe model and its boundary ends at the vehicle. This is
correct behaviour, not a defect, but a reader who does not know it will read -1,358.7 as a claim
about the atmosphere.

MOVES does report Total Energy Consumption, which makes the missing term calculable rather than
merely acknowledged. The BEV fleet draws 10,237 kWh per July weekday, an implied 2.197 kWh per
mile. That figure is worth pausing on: published consumption for battery-electric transit buses
runs about 2.0 to 2.5 kWh per mile, and MOVES was never given it. It falls out of a fleet
described to the model only as a set of AVFT fractions.

At eGRID2023's annual CO2 equivalent output rate for the RFC East subregion, 599.170 lb/MWh or
271.8 g/kWh, that electricity carries **+731.5 tonnes CO2e per year**.

| Term | t CO2e/yr | Source |
|---|---|---|
| Tailpipe saving | -1,358.7 | MOVES |
| Grid electricity | +731.5 | eGRID2023, RFCE |
| **Net** | **-627.2** | |

The grid erases 54% of the saving the model reports. The intervention still reduces emissions,
and against the current-fleet scenario it is worth -1,407 tonnes per year, but the MOVES figure
alone overstates the benefit by a factor of 2.2.

Both limits on the grid term push the same way. eGRID's rate is measured at the generator, so it
excludes transmission and distribution losses of roughly 5% and the entire upstream fuel cycle; a
full fuel-cycle model returns a higher number for the same kilowatt-hour. Against that, the grid
decarbonises over the service life of the buses, which a single-year calculation does not
capture. The defensible statement is that the answer depends on the boundary and on the year, and
that both belong next to the number.

## Scope of the claim

This analysis does not say that bus service is bad for Baltimore. Emissions are one outcome
among many, and nothing here speaks to access, equity, congestion or safety.

It is a result about which buses. The break-even ratio is a property of the vehicles, not of
transit. The emissions case for expanding bus service in Baltimore depends on electrifying the
buses that get added, and, as the variant above shows, on where the electricity comes from.

It is also a case for measuring rather than assuming. The intuition that more transit means
fewer emissions is reasonable, and at these parameter values it is wrong, because the per-mile
gap between a bus and a car is larger than the number of car miles each bus mile actually
displaces.

## Limitations

Average auto trip length is a placeholder. 6.5 miles is not sourced and multiplies directly
through to the result. It is the single most valuable input to tighten.

The scenario removes miles but not trips. A mode shift eliminates cold starts as well as
running miles; this scenario holds starts constant, which understates the benefit on CO and
VOC.

Transit bus VMT is understated by roughly 25%. The model implies 23,127 vehicle-miles per bus
per year against MTA's published 28,382 revenue miles per bus, which is not possible, since
total miles must exceed revenue miles. Correcting it would increase the bus miles added and
make the result worse.

Vehicle-class splits come from national data. VMT by vehicle class uses FHWA Highway Statistics
2024 national urban shares; population uses MOVES5's national fleet composition. Both likely
understate combination trucks and buses given the Port of Baltimore and interstate
through-traffic.

Every source type receives the same road-type distribution, because SHA publishes VMT by
functional class but not by functional class and vehicle class together. Trucks concentrate on
interstates more than the model assumes.

Annualisation is approximate. The 780 t/yr figure scales a single July weekday result, and July
weekdays are not representative of the full year.

MOVES produces an emissions inventory, not ambient concentrations. Nothing here supports claims
about exposure or health outcomes.

The first three of these bias against the finding, so its direction is more robust than its
magnitude.

## Note on tooling

The MOVES Summary Report tool was found to inflate reported activity by a factor of 22 when
multiple pollutant-process combinations are present. It was caught by cross-checking model
output against MDOT SHA's published VMT, and resolved by querying the output database directly.
Every figure in this brief traces to a SQL query in the repository rather than to the GUI
reporter. An earlier baseline taken from that tool was discarded.

---

Self-directed work, not produced for or reviewed by any agency. All data public: EPA MOVES5
defaults, MDOT SHA, MDOT MVA, FHWA Highway Statistics, FTA National Transit Database.
