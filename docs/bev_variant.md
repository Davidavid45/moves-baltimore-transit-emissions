# Battery-electric bus variant: specification

Third run in the series. The scenario run asked what a 20% bus service increase does to
emissions. This run asks what changes if the added service is delivered by battery-electric
buses instead of the current fleet mix.

Status: complete. Run executed 24 Aug 2026, output database `moves_out_scenario_bev_2025`,
152,064 emission rows, 11,327 activity rows, 0 rows in `moveserror`. Compared against the
baseline and scenario runs in `sql/04_bev_comparison.sql`.

## 1. What changes

One file, again. `fuel_avft.txt` is the only difference between the scenario input database and
the BEV input database. Activity, population, road types, meteorology, fuel formulation and the
runspec vehicle and pollutant selections are all unchanged.

The scenario runspec already selects Transit Bus with fuelTypeID 9 (Electricity), so no runspec
edit is needed beyond pointing at the new input and output databases.

## 2. How the electrification is represented

MOVES cannot tag particular vehicle-miles as belonging to newly added service. The AVFT table
sets, for each source type and model year, the fraction of vehicles by fuel and engine
technology. The intervention is therefore expressed as a shift in that fraction.

The scenario increases transit bus VMT by 20%, so the added service is 0.2 / 1.2 = 1/6 of
scenario bus vehicle-miles. In the BEV variant, 16.667 percentage points of transit bus AVFT
move from combustion fuels to battery-electric:

```
for each model year of sourceTypeID 42:
    combustion_old = f(gasoline) + f(diesel) + f(CNG)
    scale          = (combustion_old - 1/6) / combustion_old
    f(gasoline), f(diesel), f(CNG)  x= scale
    f(electricity, engTechID 30)   += 1/6
    f(electricity, engTechID 40)    unchanged
```

Applied to all 111 model years. For model year 2025 that takes the fleet from 21.4% gasoline /
60.3% diesel / 13.0% CNG / 5.3% battery-electric to 17.7 / 49.7 / 10.7 / 21.9.

This shifts exactly 16.667% of transit bus vehicle-miles from combustion to electric, which is
the same quantity of combustion miles the added service would have generated.

Two properties of this construction are worth stating plainly:

- It spreads the electric share evenly across all model years rather than concentrating it in
  new vehicles. Concentrating it would be more realistic, but the age-0 to age-3 vintages hold
  only about 17.6% of the transit bus population by count and a different share by
  vehicle-miles, so reaching the target share that way would require also changing the age
  distribution. The uniform shift gets the aggregate mile displacement exactly right with one
  file changed rather than two.
- Vehicle population is held constant, as it was in the scenario run. The intervention is
  modelled as more service from the same fleet size.

## 3. File verification

`cdm_inputs/scenario_bev_2025/fuel_avft_bev_2025.txt`, checked before import:

Checked in the file before import, and again in the database after import:

| Check | Result |
|---|---|
| Model years modified | 111, all of sourceTypeID 42 |
| Fractions summing to something other than 1 | 0 of 6,327 rows |
| Negative fractions | 0 |
| Non-transit-bus rows identical to baseline | 5,772 of 5,772 |
| Combustion share shifted | 0.166667 in every model year |
| After import: rows in `avft` | 6,327 |
| After import: MY2025 electric / diesel | 0.21931 / 0.49666, as built |
| After import: fractions not summing to 1 | 0 |
| After import: non-transit-bus rows changed | 0 |

The input database was built by copying `cdb_baltimore_scenario_2025` table by table (41 tables,
row counts matched on every one), emptying `avft`, and importing the BEV file through the County
Data Manager. `sourcetypeyearvmt` came across with transit bus at 7,298,847 and a total of
3,247,963,188, which is the scenario total and confirms the copy took the right source.

## 4. Expected result, calculated before the run

The project's practice is to predict before running, because a prediction that disagrees with
the model is how two earlier errors were caught.

Transit bus emits 1,709.9 g CO2e per mile in the baseline run. The added service is 1,216,475
bus vehicle-miles per year. Moving those miles to a tailpipe-free powertrain removes roughly
2,080 tonnes CO2e per year. The scenario run gave +780 tonnes against the baseline, so the BEV
variant should land near **-1,300 tonnes per year**: the same service increase, with the sign
reversed.

If the model returns something materially different from -1,300 t, the AVFT construction or the
run configuration is wrong and should be investigated before the number is used.

## 5. The part that matters: the model boundary

MOVES will report battery-electric buses at zero for every pollutant, because MOVES is a
tailpipe model. Its boundary ends at the vehicle. That is correct behaviour and not a defect,
but a -1,300 t/yr result stated without qualification would be an artefact of where the model
stops rather than a claim about the atmosphere.

MOVES does report Total Energy Consumption for electric vehicles, in joules, which makes the
missing term calculable rather than merely acknowledged.

Baltimore City sits in the RFC East (RFCE) eGRID subregion. eGRID2023 gives RFCE an annual CO2
equivalent output emission rate of **599.170 lb/MWh**, or **271.8 g CO2e/kWh**.

```
grid CO2e  =  (MOVES Total Energy Consumption for sourceTypeID 42, fuelTypeID 9, in joules)
              / 3.6e6 J per kWh
              x 271.8 g CO2e per kWh
```

Two limits on that figure, both making it a lower bound:

- The eGRID output rate is measured at the generator. It excludes transmission and distribution
  losses, which run around 5%.
- It counts combustion at the power plant only. It excludes the upstream fuel cycle: extraction,
  processing and delivery of the fuel burned, and the manufacture of the generating and storage
  assets. A full fuel-cycle model such as GREET includes those terms and returns a higher number
  for the same kilowatt-hour.

The comparison this sets up is the point of the run. MOVES answers "what comes out of the
vehicles in this county", eGRID answers "what came out of the power plants that charged them",
and a lifecycle model answers "what came out of the whole chain". The same intervention has
three defensible numbers attached to it, and which one is correct depends entirely on the
question being asked. Reporting the MOVES number alone would not be wrong, but it would be
incomplete in a way the reader cannot see.

## 6. Result

### The gate: did the AVFT change do what it was supposed to?

Transit bus vehicle-miles by fuel type, per July weekday:

| fuelTypeID | Scenario | BEV variant |
|---|---|---|
| 1 Gasoline | 4,700.64 | 3,890.29 |
| 2 Diesel | 14,870.72 | 12,307.19 |
| 3 CNG | 2,835.04 | 2,342.30 |
| 9 Electricity | 793.26 | 4,659.87 |
| **Total** | **23,199.660** | **23,199.653** |

Total transit bus miles differ by 0.007 of a mile in 23,200, which is floating-point noise. The
electricity share of transit bus miles rises from 3.419% to 20.086%, a shift of **16.6667
percentage points**, matching 1/6 to four decimal places. The intervention is exactly what the
specification said it was, and nothing else moved.

### Tailpipe result

| | t CO2e per July weekday | Annualised, t CO2e/yr |
|---|---|---|
| Baseline | 5,075.55 | |
| Scenario, current fleet | 5,078.04 | **+780.0** vs baseline |
| Scenario, battery-electric | 5,071.21 | **-1,358.7** vs baseline |

The prediction made before the run was -1,300 t/yr. The model returned -1,358.7, a 4.5%
difference by an independent route.

Every combustion pollutant reverses direction. NOx goes from +0.184% in the scenario to -0.048%
in the BEV variant; methane from +2.764% to -0.129%. Brake wear falls about six times further
than in the scenario (-0.035% against -0.006%), which is MOVES applying regenerative braking to
the electric fleet.

### The grid term

MOVES reports battery-electric vehicles at zero for every pollutant. It does report Total Energy
Consumption:

| | Electricity, transit buses | Implied consumption |
|---|---|---|
| Scenario | 1,638 kWh per weekday | 2.065 kWh/mile |
| BEV variant | 10,237 kWh per weekday | 2.197 kWh/mile |

**2.197 kWh per mile is an unplanned check on the whole construction.** Published consumption for
battery-electric transit buses runs roughly 2.0 to 2.5 kWh/mile. MOVES was never told that
number; it falls out of the energy output for a fleet that was only ever described to it as an
AVFT fraction.

At eGRID2023's RFC East rate of 271.8 g CO2e/kWh:

| | t CO2e per weekday | Annualised |
|---|---|---|
| Scenario | 0.445 | |
| BEV variant | 2.782 | |
| **Difference** | **2.337** | **+731.5 t CO2e/yr** |

### Net

| Term | t CO2e/yr | Source |
|---|---|---|
| Tailpipe saving | -1,358.7 | MOVES |
| Grid electricity | +731.5 | eGRID2023, RFCE |
| **Net** | **-627.2** | |

**The grid erases 54% of the saving MOVES reports.** The intervention still reduces emissions,
and against the do-nothing scenario it is worth -1,407 t CO2e/yr net of the grid. But a
-1,358.7 t figure quoted from MOVES alone would overstate the benefit by a factor of 2.2, and
nothing inside MOVES would reveal that.

Both limits on the grid term push the same way. The eGRID rate is measured at the generator, so
it excludes transmission and distribution losses of around 5% and the entire upstream fuel cycle.
A full fuel-cycle model returns a higher number for the same kilowatt-hour, which makes -627 t/yr
an upper bound on the benefit rather than an estimate of it.

The grid also decarbonises over the life of the buses, which this single-year calculation does
not capture. The honest statement is that the answer depends on the boundary and on the year, and
that both need to be stated whenever the number is.

## 7. Run configuration

| | |
|---|---|
| Input database | `cdb_baltimore_scenario_bev_2025`, copied from `cdb_baltimore_scenario_2025` |
| File replaced | `fuel_avft.txt` |
| Runspec | The scenario runspec with only the input and output database names changed. Saved on the modelling machine as `baltimore_county_scenario_bev_2025.mrs`; not committed here, since it differs from `runspecs/baltimore_county_scenario_v1_2025.mrs` in two fields and would otherwise be a near-duplicate file |
| Output database | `moves_out_scenario_bev_2025` |
| Comparison | `sql/04_bev_comparison.sql` |
| Figure | `figures/bev_grid_boundary.png`, and figure 3 in `figures/scenario_figures.html` |
