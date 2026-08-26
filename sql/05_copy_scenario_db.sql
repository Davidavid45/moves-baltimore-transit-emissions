-- 05_copy_scenario_db.sql
-- Copies cdb_baltimore_scenario_2025 -> cdb_baltimore_scenario_bev_2025, tables and data.
-- SAFE TO RUN AS A WHOLE FILE. It does not delete anything in the source database.
-- Re-running it is safe: it drops and rebuilds the target.

DROP DATABASE IF EXISTS cdb_baltimore_scenario_bev_2025;
CREATE DATABASE cdb_baltimore_scenario_bev_2025;

CREATE DATABASE IF NOT EXISTS moves_scratch;
DROP TABLE IF EXISTS moves_scratch.copy_check;
CREATE TABLE moves_scratch.copy_check (
    table_name VARCHAR(255),
    src_rows   BIGINT,
    dst_rows   BIGINT
);

DROP PROCEDURE IF EXISTS moves_scratch.copy_scenario_to_bev;

DELIMITER //
CREATE PROCEDURE moves_scratch.copy_scenario_to_bev()
BEGIN
    DECLARE done  INT DEFAULT 0;
    DECLARE tname VARCHAR(255);
    DECLARE cur CURSOR FOR
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'cdb_baltimore_scenario_2025'
          AND table_type   = 'BASE TABLE';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;
    copy_loop: LOOP
        FETCH cur INTO tname;
        IF done THEN LEAVE copy_loop; END IF;

        SET @s = CONCAT('CREATE TABLE cdb_baltimore_scenario_bev_2025.`', tname,
                        '` LIKE cdb_baltimore_scenario_2025.`', tname, '`');
        PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

        SET @s = CONCAT('INSERT INTO cdb_baltimore_scenario_bev_2025.`', tname,
                        '` SELECT * FROM cdb_baltimore_scenario_2025.`', tname, '`');
        PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

        SET @s = CONCAT('INSERT INTO moves_scratch.copy_check SELECT ''', tname, ''', ',
                        '(SELECT COUNT(*) FROM cdb_baltimore_scenario_2025.`',     tname, '`), ',
                        '(SELECT COUNT(*) FROM cdb_baltimore_scenario_bev_2025.`', tname, '`)');
        PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
    END LOOP;
    CLOSE cur;
END//
DELIMITER ;

CALL moves_scratch.copy_scenario_to_bev();
DROP PROCEDURE moves_scratch.copy_scenario_to_bev;

-- ---- RESULT 1: any table where the copy did not match. MUST return zero rows. ----
SELECT * FROM moves_scratch.copy_check WHERE src_rows <> dst_rows;

-- ---- RESULT 2: summary. tables_copied should equal tables_mismatched = 0. ----
SELECT COUNT(*)                                   AS tables_copied,
       SUM(src_rows)                              AS total_source_rows,
       SUM(dst_rows)                              AS total_copied_rows,
       SUM(src_rows <> dst_rows)                  AS tables_mismatched
FROM moves_scratch.copy_check;

-- ---- RESULT 3: locate the AVFT table by name, and count it exactly. ----
SELECT table_name, src_rows
FROM moves_scratch.copy_check
WHERE table_name LIKE '%avft%';
-- EXPECT one row, 6,327 rows, matching the file we built.
