-- 03_verification_checks.sql
-- Sanity checks run against every MOVES output database before its numbers are used.
-- Each one compares model output against an independently published figure.

-- CHECK 1 -- diurnal profile.
-- Expect 24 rows with a commute curve: trough around hour 4, peaks at hours 8 and 18.
-- A single row means the runspec time span collapsed to one hour.
SELECT hourID, SUM(activity) AS distance
FROM movesactivityoutput
WHERE activityTypeID = 1
GROUP BY hourID
ORDER BY hourID;


-- CHECK 2 -- daily VMT against MDOT SHA.
-- SHA 2025 Mileage Report, FCAVMT-ALL, Baltimore City = 3,250 M annual VMT.
-- x 0.0923 July fraction x 0.762 weekday fraction / 23 July weekdays = ~9.94 M/weekday.
-- Baseline v2 returned 10,362,142 -- 4% agreement.
SELECT SUM(activity) AS daily_vmt
FROM movesactivityoutput
WHERE activityTypeID = 1;


-- CHECK 3 -- population against the imported file.
-- Must equal sourceTypePopulation input exactly (276,106).
SELECT SUM(activity) AS population
FROM movesactivityoutput
WHERE activityTypeID = 6;


-- CHECK 4 -- starts per vehicle per day. Expect roughly 4-6.
SELECT
    (SELECT SUM(activity) FROM movesactivityoutput WHERE activityTypeID = 7) /
    (SELECT SUM(activity) FROM movesactivityoutput WHERE activityTypeID = 6)
    AS starts_per_vehicle_per_day;


-- CHECK 5 -- road type distribution against the SHA functional-class input.
-- Expect 36.708% urban restricted (4), 63.200% urban unrestricted (5),
-- 0.092% rural unrestricted (3), 0% rural restricted (2).
SELECT
    roadTypeID,
    SUM(activity) AS distance,
    100 * SUM(activity) / SUM(SUM(activity)) OVER () AS pct
FROM movesactivityoutput
WHERE activityTypeID = 1
GROUP BY roadTypeID
ORDER BY roadTypeID;


-- CHECK 6 -- implied per-mile rates by source type. Physical plausibility.
-- Passenger car CO2e should land near 320-340 g/mi; transit bus far higher.
SELECT
    o.sourceTypeID,
    SUM(o.emissionQuant)                       AS co2e_grams,
    act.distance                               AS miles,
    SUM(o.emissionQuant) / act.distance        AS g_per_mile
FROM movesoutput o
JOIN (
    SELECT sourceTypeID, SUM(activity) AS distance
    FROM movesactivityoutput
    WHERE activityTypeID = 1
    GROUP BY sourceTypeID
) act ON act.sourceTypeID = o.sourceTypeID
JOIN movesdb20241112.pollutant p ON p.pollutantID = o.pollutantID
WHERE p.pollutantName LIKE '%CO2 Equivalent%'
GROUP BY o.sourceTypeID, act.distance
ORDER BY g_per_mile DESC;
