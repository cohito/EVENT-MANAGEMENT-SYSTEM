-- =====================================================================
--  Builds the whole database from scratch.
--  From a terminal opened in the "sql" folder:
--      mysql -u root -p < 00_run_all.sql
--  (In MySQL Workbench, open and run files 01 -> 05 in order instead.)
-- =====================================================================
SOURCE 01_schema.sql;
SOURCE 02_business_logic.sql;
SOURCE 03_seed_data.sql;
SOURCE 05_business_rule_tests.sql;

SELECT 'afro_concerts database built and tested' AS status;
