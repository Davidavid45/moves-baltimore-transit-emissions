-- 02_emissions_by_pollutant_process.sql
-- Emissions by pollutant and emission process, with readable names.
-- Run against the output database; joins to the MOVES default database for labels.

SELECT
    p.pollutantName,
    e.processName,
    SUM(o.emissionQuant) AS grams
FROM movesoutput o
JOIN movesdb20241112.pollutant       p ON p.pollutantID = o.pollutantID
JOIN movesdb20241112.emissionprocess e ON e.processID   = o.processID
GROUP BY p.pollutantName, e.processName
ORDER BY grams DESC;


-- Same, broken out by source type - the view used for the scenario comparison.
-- SELECT
--     o.sourceTypeID,
--     p.pollutantName,
--     e.processName,
--     SUM(o.emissionQuant) AS grams
-- FROM movesoutput o
-- JOIN movesdb20241112.pollutant       p ON p.pollutantID = o.pollutantID
-- JOIN movesdb20241112.emissionprocess e ON e.processID   = o.processID
-- GROUP BY o.sourceTypeID, p.pollutantName, e.processName
-- ORDER BY o.sourceTypeID, grams DESC;
