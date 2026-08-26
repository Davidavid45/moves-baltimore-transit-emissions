-- 07_verify_copy.sql
-- READ-ONLY except for a scratch table. Safe to run as a whole file.
-- Confirms the BEV input database is a faithful copy of the scenario database,
-- with AVFT deliberately empty and awaiting import.

CREATE DATABASE IF NOT EXISTS moves_scratch;
DROP TABLE IF EXISTS moves_scratch.copy_check;
CREATE TABLE moves_scratch.copy_check (
    table_name VARCHAR(255), src_rows BIGINT, dst_rows BIGINT
);

DROP PROCEDURE IF EXISTS moves_scratch.verify_copy;
DELIMITER //
CREATE PROCEDURE moves_scratch.verify_copy()
BEGIN
    DECLARE done  INT DEFAULT 0;
    DECLARE tname VARCHAR(255);
    DECLARE cur CURSOR FOR
        SELECT table_name FROM information_schema.tables
        WHERE table_schema = 'cdb_baltimore_scenario_2025' AND table_type = 'BASE TABLE';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    OPEN cur;
    v_loop: LOOP
        FETCH cur INTO tname;
        IF done THEN LEAVE v_loop; END IF;
        SET @s = CONCAT('INSERT INTO moves_scratch.copy_check SELECT ''', tname, ''', ',
                        '(SELECT COUNT(*) FROM cdb_baltimore_scenario_2025.`',     tname, '`), ',
                        '(SELECT COUNT(*) FROM cdb_baltimore_scenario_bev_2025.`', tname, '`)');
        PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
    END LOOP;
    CLOSE cur;
END//
DELIMITER ;
CALL moves_scratch.verify_copy();
DROP PROCEDURE moves_scratch.verify_copy;


-- ---- RESULT 1: the headline. ----
SELECT
  (SELECT COUNT(*) FROM information_schema.tables
     WHERE table_schema='cdb_baltimore_scenario_2025'     AND table_type='BASE TABLE') AS tables_in_scenario,
  (SELECT COUNT(*) FROM information_schema.tables
     WHERE table_schema='cdb_baltimore_scenario_bev_2025' AND table_type='BASE TABLE') AS tables_in_bev,
  (SELECT COUNT(*) FROM moves_scratch.copy_check
     WHERE src_rows <> dst_rows AND table_name NOT LIKE '%avft%')                      AS mismatches_excluding_avft,
  (SELECT dst_rows FROM moves_scratch.copy_check WHERE table_name LIKE '%avft%')       AS avft_rows_in_bev,
  (SELECT src_rows FROM moves_scratch.copy_check WHERE table_name LIKE '%avft%')       AS avft_rows_in_scenario;
-- WANT: tables_in_scenario = tables_in_bev
--       mismatches_excluding_avft = 0
--       avft_rows_in_bev = 0        (emptied, ready for import)
--       avft_rows_in_scenario = 6327


-- ---- RESULT 2: name of the AVFT table, and any table that did not match. ----
SELECT * FROM moves_scratch.copy_check
WHERE src_rows <> dst_rows OR table_name LIKE '%avft%';


-- ---- RESULT 3: spot-check that real data came across, not just empty tables. ----
SELECT
  (SELECT COUNT(*) FROM cdb_baltimore_scenario_bev_2025.sourcetypeyearvmt)  AS vmt_rows,
  (SELECT SUM(VMT) FROM cdb_baltimore_scenario_bev_2025.sourcetypeyearvmt)  AS total_annual_vmt,
  (SELECT VMT FROM cdb_baltimore_scenario_bev_2025.sourcetypeyearvmt
     WHERE sourceTypeID = 42)                                              AS transit_bus_vmt;
-- WANT transit_bus_vmt = 7,298,847  (the scenario value, since this is a copy of the scenario)
-- If the table name is wrong, RESULT 2 above lists the real names.
