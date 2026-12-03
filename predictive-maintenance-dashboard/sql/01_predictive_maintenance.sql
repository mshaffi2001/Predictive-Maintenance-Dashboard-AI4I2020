-- Predictive Maintenance Dashboard using Machine Sensor Data
-- Dataset: AI4I 2020 Predictive Maintenance (synthetic, 10,000 rows) | MySQL 8.0+
CREATE DATABASE IF NOT EXISTS predictive_maintenance;
USE predictive_maintenance;

-- 1. Table + import (adjust the CSV path; may need: SET GLOBAL local_infile = 1;)
DROP TABLE IF EXISTS machine_raw;
CREATE TABLE machine_raw (
    udi INT PRIMARY KEY, 
    product_id VARCHAR(10), 
    type CHAR(1),
    air_temp_k DECIMAL(6,2), 
    process_temp_k DECIMAL(6,2),
    rpm INT, 
    torque_nm DECIMAL(6,2), 
    tool_wear_min INT,
    machine_failure INT,
    twf INT, 
    hdf INT, 
    pwf INT, 
    osf INT, 
	rnf INT
);

LOAD DATA LOCAL INFILE 'C:/data/ai4i2020.csv'
INTO TABLE machine_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(udi, product_id, type, air_temp_k, process_temp_k, rpm, torque_nm,
 tool_wear_min, machine_failure, twf, hdf, pwf, osf, rnf);

-- 2. Data quality checks
SELECT 
	COUNT(*) AS rows_with_nulls
FROM machine
WHERE udi IS NULL
   OR product_id IS NULL
   OR type IS NULL
   OR air_temp_k IS NULL
   OR process_temp_k IS NULL
   OR rpm IS NULL
   OR torque_nm IS NULL
   OR tool_wear_min IS NULL
   OR machine_failure IS NULL
   OR twf IS NULL
   OR hdf IS NULL
   OR pwf IS NULL
   OR osf IS NULL
   OR rnf IS NULL;

-- 3. Main view for Power BI
DROP VIEW IF EXISTS vw_machine_analysis;
CREATE VIEW vw_machine_analysis AS
SELECT 
	udi, 
    type AS product_type, 
    air_temp_k, 
    process_temp_k,
	ROUND(process_temp_k - air_temp_k, 2)     AS temp_diff_k,
	rpm, 
    torque_nm,
	-- Power (W) = Torque (N·m) × Angular Velocity (rad/s)
	-- Angular Velocity = RPM × 2π / 60
	ROUND(torque_nm * rpm * 2 * PI() / 60, 1) AS power_w,
	tool_wear_min,
	CASE 
		WHEN tool_wear_min < 50  THEN '0-49'
		WHEN tool_wear_min < 100 THEN '50-99'
		WHEN tool_wear_min < 150 THEN '100-149'
		WHEN tool_wear_min < 200 THEN '150-199'
		ELSE '200+' 
	END AS tool_wear_band,
	machine_failure, 
    twf, 
    hdf, 
    pwf, 
    osf, 
    rnf
FROM machine_raw;

-- 4. Failure modes unpivoted (for the Pareto chart)
DROP VIEW IF EXISTS vw_failure_modes;
CREATE VIEW vw_failure_modes AS
SELECT udi, 'TWF' AS failure_mode, twf AS failure_flag FROM machine_raw UNION ALL
SELECT udi, 'HDF', hdf FROM machine_raw UNION ALL
SELECT udi, 'PWF', pwf FROM machine_raw UNION ALL
SELECT udi, 'OSF', osf FROM machine_raw UNION ALL
SELECT udi, 'RNF', rnf FROM machine_raw;

-- 5. Validation queries
SELECT 
	COUNT(*) AS machines, 
    SUM(machine_failure) AS failures,
	ROUND(100 * SUM(machine_failure) / COUNT(*), 2) AS failure_rate_pct
FROM vw_machine_analysis;                                             -- 10,000 / 339 / 3.39

SELECT 
	tool_wear_band, 
    COUNT(*) AS machines, 
    SUM(machine_failure) AS failures,
	ROUND(100 * SUM(machine_failure) / COUNT(*), 2) AS failure_rate_pct
FROM vw_machine_analysis 
GROUP BY tool_wear_band 
ORDER BY tool_wear_band;

SELECT 
	product_type, 
    COUNT(*) AS machines, 
    SUM(machine_failure) AS failures,
	ROUND(100 * SUM(machine_failure) / COUNT(*), 2) AS failure_rate_pct
FROM vw_machine_analysis 
GROUP BY product_type 
ORDER BY failure_rate_pct DESC;
