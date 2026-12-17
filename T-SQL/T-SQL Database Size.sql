-- View size of all databases in the server.
SELECT
	SERVERPROPERTY('MachineName') AS [Server Name],
	db.name AS [Database Name],
	SUM(mf.size) AS [Database Page Count],
	CASE
		WHEN (SUM(mf.size) >= 134217728) THEN CONCAT(CAST(SUM(mf.size * 8.0 / 1024 / 1024 / 1024) AS DECIMAL(18,2)), ' TB')
		WHEN (SUM(mf.size) >= 131072) THEN CONCAT(CAST(SUM(mf.size * 8.0 / 1024 / 1024) AS DECIMAL(18,2)), ' GB')
		ELSE CONCAT(CAST(SUM(mf.size * 8.0 / 1024) AS DECIMAL(18,2)), ' MB') 
	END AS [Database Size]
FROM sys.databases db
JOIN sys.master_files mf ON db.database_id = mf.database_id
WHERE db.database_id > 4 AND db.name != 'rdsadmin'
GROUP BY db.name
ORDER BY [Database Page Count];


-- [OLD] View Database Size in MB 
SELECT 
    d.name AS DatabaseName, 
    CAST(SUM(mf.size * 8.0 / 1024) AS DECIMAL(18,2)) AS TotalSize_MB
FROM sys.databases d
JOIN sys.master_files mf ON d.database_id = mf.database_id
GROUP BY d.name
ORDER BY TotalSize_MB DESC;
