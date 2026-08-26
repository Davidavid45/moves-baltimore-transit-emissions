-- 04_bev_comparison.sql
-- Battery-electric bus variant: verification, three-way comparison, and the grid term.
--
-- Databases assumed:
--   moves_out_baseline_v3_2025   baseline
--   moves_out_scenario_2025      +20% bus service, current fleet mix
--   moves_out_scenario_bev_2025  +20% bus service, added service battery-electric
--
-- Run each block separately. Blocks 0 and 1 must pass before blocks 2 and 3 mean anything.


-- ============================================================
-- BLOCK 0 -- confirm the decode tables exist in the new output database.
-- Do not assume a translate_* table is present just because it was last time.
-- ============================================================
SHOW TABLES IN moves_out_scenario_bev_2025 LIKE 'translate%';


-- ============================================================
-- BLOCK 1 -- did the AVFT change actually take effect?
-- Transit bus (42) vehicle-miles by fuel type, scenario vs BEV.
-- EXPECT: fuelTypeID 9 rises from a small share to about 16.7% + its prior share
--         (roughly 22% of transit bus miles), and total transit bus miles are UNCHANGED
--         between the two runs. If total bus miles moved, something other than AVFT changed.
-- ============================================================
SELECT 'scenario' AS run, fuelTypeID, SUM(activity) AS miles
FROM moves_out_scenario_2025.movesactivityoutput
WHERE activityTypeID = 1 AND sourceTypeID = 42
GROUP BY fuelTypeID
UNION ALL
SELECT 'bev', fuelTypeID, SUM(activity)
FROM moves_out_scenario_bev_2025.movesactivityoutput
WHERE activityTypeID = 1 AND sourceTypeID = 42
GROUP BY fuelTypeID
ORDER BY run, fuelTypeID;


-- ============================================================
-- BLOCK 2 -- three-way comparison by pollutant and process, per July weekday.
-- ============================================================
SELECT  p.pollutantName,
        pr.processName,
        b.grams                                  AS baseline_g,
        s.grams                                  AS scenario_g,
        v.grams                                  AS bev_g,
        s.grams - b.grams                        AS scenario_vs_baseline_g,
        v.grams - b.grams                        AS bev_vs_baseline_g,
        v.grams - s.grams                        AS bev_vs_scenario_g,
        100 * (v.grams - b.grams) / NULLIF(b.grams, 0) AS bev_vs_baseline_pct
FROM      (SELECT pollutantID, processID, SUM(emissionQuant) grams
           FROM moves_out_baseline_v3_2025.movesoutput  GROUP BY pollutantID, processID) b
JOIN      (SELECT pollutantID, processID, SUM(emissionQuant) grams
           FROM moves_out_scenario_2025.movesoutput     GROUP BY pollutantID, processID) s
       ON s.pollutantID = b.pollutantID AND s.processID = b.processID
JOIN      (SELECT pollutantID, processID, SUM(emissionQuant) grams
           FROM moves_out_scenario_bev_2025.movesoutput GROUP BY pollutantID, processID) v
       ON v.pollutantID = b.pollutantID AND v.processID = b.processID
JOIN moves_out_baseline_v3_2025.translate_pollutant p  ON p.pollutantID = b.pollutantID
JOIN moves_out_baseline_v3_2025.translate_process   pr ON pr.processID  = b.processID
ORDER BY ABS(v.grams - b.grams) DESC;


-- ============================================================
-- BLOCK 3 -- the grid term.
--
-- MOVES reports battery-electric vehicles at zero for every pollutant because its
-- boundary ends at the vehicle. It does report Total Energy Consumption, in joules,
-- which makes the missing term calculable.
--
-- Grid factor: eGRID2023, RFC East (RFCE) subregion, annual CO2 equivalent output
-- emission rate 599.170 lb/MWh = 271.78 g CO2e/kWh.
-- This is measured at the generator: it excludes transmission and distribution losses
-- (~5%) and the upstream fuel cycle, so it is a LOWER BOUND.
--
-- The energy pollutant is looked up by name rather than by a hardcoded ID.
-- ============================================================
SELECT  run,
        joules,
        joules / 3.6e6                          AS kwh,
        joules / 3.6e6 * 271.78                 AS grid_g_co2e,
        joules / 3.6e6 * 271.78 / 1e6           AS grid_tonnes_co2e_per_weekday
FROM (
    SELECT 'scenario' AS run, SUM(o.emissionQuant) AS joules
    FROM moves_out_scenario_2025.movesoutput o
    JOIN moves_out_scenario_2025.translate_pollutant p ON p.pollutantID = o.pollutantID
    WHERE p.pollutantName = 'Total Energy Consumption'
      AND o.sourceTypeID = 42 AND o.fuelTypeID = 9
    UNION ALL
    SELECT 'bev', SUM(o.emissionQuant)
    FROM moves_out_scenario_bev_2025.movesoutput o
    JOIN moves_out_scenario_bev_2025.translate_pollutant p ON p.pollutantID = o.pollutantID
    WHERE p.pollutantName = 'Total Energy Consumption'
      AND o.sourceTypeID = 42 AND o.fuelTypeID = 9
) x;


-- ============================================================
-- BLOCK 4 -- headline totals, CO2 equivalent only, all processes.
-- Annualisation multiplies a July weekday by 313. That is approximate and stated as such
-- in the brief; July weekdays are not representative of the full year.
-- ============================================================
SELECT  b.g / 1e6                     AS baseline_t_per_weekday,
        s.g / 1e6                     AS scenario_t_per_weekday,
        v.g / 1e6                     AS bev_t_per_weekday,
        (s.g - b.g) / 1e6 * 313       AS scenario_vs_baseline_t_per_year,
        (v.g - b.g) / 1e6 * 313       AS bev_vs_baseline_t_per_year
FROM      (SELECT SUM(o.emissionQuant) g FROM moves_out_baseline_v3_2025.movesoutput o
           JOIN moves_out_baseline_v3_2025.translate_pollutant p ON p.pollutantID = o.pollutantID
           WHERE p.pollutantName = 'CO2 Equivalent') b
CROSS JOIN (SELECT SUM(o.emissionQuant) g FROM moves_out_scenario_2025.movesoutput o
           JOIN moves_out_scenario_2025.translate_pollutant p ON p.pollutantID = o.pollutantID
           WHERE p.pollutantName = 'CO2 Equivalent') s
CROSS JOIN (SELECT SUM(o.emissionQuant) g FROM moves_out_scenario_bev_2025.movesoutput o
           JOIN moves_out_scenario_bev_2025.translate_pollutant p ON p.pollutantID = o.pollutantID
           WHERE p.pollutantName = 'CO2 Equivalent') v;
