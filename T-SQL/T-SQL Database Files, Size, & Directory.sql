-- List Database Files, Size, & Directory
SELECT
	db.database_id,
	db.name AS [database_name],
	db.create_date,
	db.compatibility_level,
	db.state_desc,
	db.recovery_model_desc,
	mf.database_id,
	mf.name AS [logical_name],
	mf.physical_name,
	mf.type_desc,
	mf.size AS [file_page_count],
	CAST(mf.size * 8192.0 AS DECIMAL(18, 2)) AS [file_size_B],
	CAST(mf.size * 8192.0 / 1024 AS DECIMAL(18, 2)) AS [file_size_KB],
	CAST(mf.size * 8192.0 / 1024 / 1024 AS DECIMAL(18, 2)) AS [file_size_MB],
	CAST(mf.size * 8192.0 / 1024 / 1024 / 1024 AS DECIMAL(18, 2)) AS [file_size_GB],
	CAST(mf.size * 8192.0 / 1024 / 1024 / 1024 / 1024 AS DECIMAL(18, 2)) AS [file_size_TB],
	CAST(SUM(mf.size) OVER (PARTITION BY mf.database_id) * 8192.0 AS DECIMAL(18, 2)) AS [database_size_B],
	CAST(SUM(mf.size) OVER (PARTITION BY mf.database_id) * 8192.0 / 1024 AS DECIMAL(18, 2)) AS [database_size_KB],
	CAST(SUM(mf.size) OVER (PARTITION BY mf.database_id) * 8192.0 / 1024 / 1024 AS DECIMAL(18, 2)) AS [database_size_MB],
	CAST(SUM(mf.size) OVER (PARTITION BY mf.database_id) * 8192.0 / 1024 / 1024 / 1024 AS DECIMAL(18, 2)) AS [database_size_GB],
	CAST(SUM(mf.size) OVER (PARTITION BY mf.database_id) * 8192.0 / 1024 / 1024 / 1024 / 1024 AS DECIMAL(18, 2)) AS [database_size_TB],
	SUM(mf.size) OVER (PARTITION BY mf.database_id) AS [database_page_count],
	SUM(mf.size) OVER () AS [total_page_count],
	mf.state_desc
FROM sys.databases db
INNER JOIN sys.master_files mf
ON db.database_id = mf.database_id
WHERE db.database_id > 4;
