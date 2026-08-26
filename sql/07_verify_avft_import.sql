-- 08_verify_avft_import.sql
-- Run AFTER importing fuel_avft_bev_2025.txt through the MOVES County Data Manager.
-- READ-ONLY. Nothing here deletes or empties anything.

-- ---- RESULT 1: the headline. All four must be right. ----
SELECT
  (SELECT COUNT(*) FROM cdb_baltimore_scenario_bev_2025.avft)                       AS avft_rows,
  (SELECT ROUND(fuelEngFraction,5) FROM cdb_baltimore_scenario_bev_2025.avft
     WHERE sourceTypeID=42 AND modelYearID=2025 AND fuelTypeID=9 AND engTechID=30)  AS my2025_electric,
  (SELECT ROUND(fuelEngFraction,5) FROM cdb_baltimore_scenario_bev_2025.avft
     WHERE sourceTypeID=42 AND modelYearID=2025 AND fuelTypeID=2 AND engTechID=1)   AS my2025_diesel,
  (SELECT COUNT(*) FROM cdb_baltimore_scenario_bev_2025.avft
     WHERE fuelEngFraction < 0)                                                     AS negative_fractions;
-- WANT  avft_rows = 6327
--       my2025_electric = 0.21931
--       my2025_diesel   = 0.49666
--       negative_fractions = 0


-- ---- RESULT 2: every source type's fractions must still sum to 1. Zero rows wanted. ----
SELECT sourceTypeID, modelYearID, ROUND(SUM(fuelEngFraction),9) AS total
FROM cdb_baltimore_scenario_bev_2025.avft
GROUP BY sourceTypeID, modelYearID
HAVING ABS(SUM(fuelEngFraction) - 1) > 1e-6;


-- ---- RESULT 3: nothing but transit bus may have moved. Zero rows wanted. ----
SELECT s.sourceTypeID, s.modelYearID, s.fuelTypeID, s.engTechID,
       s.fuelEngFraction AS scenario_frac, b.fuelEngFraction AS bev_frac
FROM cdb_baltimore_scenario_2025.avft s
JOIN cdb_baltimore_scenario_bev_2025.avft b
  ON  b.sourceTypeID = s.sourceTypeID AND b.modelYearID = s.modelYearID
  AND b.fuelTypeID   = s.fuelTypeID   AND b.engTechID   = s.engTechID
WHERE s.sourceTypeID <> 42
  AND ABS(s.fuelEngFraction - b.fuelEngFraction) > 1e-12;


-- ---- RESULT 4: the combustion share that moved. Should be 0.166667 for every model year. ----
SELECT s.modelYearID,
       ROUND(SUM(CASE WHEN s.fuelTypeID IN (1,2,3) THEN s.fuelEngFraction ELSE 0 END)
           - SUM(CASE WHEN b.fuelTypeID IN (1,2,3) THEN b.fuelEngFraction ELSE 0 END), 6) AS shifted
FROM cdb_baltimore_scenario_2025.avft s
JOIN cdb_baltimore_scenario_bev_2025.avft b
  ON  b.sourceTypeID = s.sourceTypeID AND b.modelYearID = s.modelYearID
  AND b.fuelTypeID   = s.fuelTypeID   AND b.engTechID   = s.engTechID
WHERE s.sourceTypeID = 42
GROUP BY s.modelYearID
HAVING ABS(shifted - 0.166667) > 1e-5;
-- Zero rows wanted. Any row here is a model year where the shift is wrong.


-- ---- RESULT 5: housekeeping, drop the scratch database before the MOVES run. ----
DROP DATABASE IF EXISTS moves_scratch;
