-- 01_activity_summary.sql
-- Total activity by type for a MOVES run. Run against the output database.
--
-- activityTypeID reference (confirm against movesdb20241112.activitytype):
--   1 = Distance traveled (miles)
--   4 = Source hours operating
--   6 = Population (vehicles)
--   7 = Starts
--
-- NOTE: use this, not the MOVES Summary Report GUI. The reporter was found to
-- inflate Distance by ~22x when multiple pollutant/process combinations are
-- present. See the Verification section of README.md.

SELECT
    MOVESRunID,
    activityTypeID,
    SUM(activity) AS total
FROM movesactivityoutput
GROUP BY MOVESRunID, activityTypeID
ORDER BY MOVESRunID, activityTypeID;
