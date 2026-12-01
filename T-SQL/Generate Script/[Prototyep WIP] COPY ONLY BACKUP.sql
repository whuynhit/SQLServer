-- Optional - run the following to create new subdirectory:
-- EXEC master.dbo.xp_create_subdir '\\<Server>\<Network Shared Folder>\<Folder>';
-- Generate Copy-Only BACKUP command based on existing databases
DECLARE @backup_dir NVARCHAR(256) = 'K:\SQL Server\Backups';
SELECT 
	db.name AS [Database Name],
	SUM(mf.size) AS [Database Page Count],
	CAST(SUM(mf.size * 8.0) AS DECIMAL(18,2)) AS [Database Size (KB)],
    CAST(SUM(mf.size * 8.0 / 1024) AS DECIMAL(18,2)) AS [Database Size (MB)],
	CAST(SUM(mf.size * 8.0 / 1024 / 1024) AS DECIMAL(18,2)) AS [Database Size (GB)],
	CAST(SUM(mf.size * 8.0 / 1024 / 1024 / 1024) AS DECIMAL(18,2)) AS [Database Size (GB)],
	CASE
		WHEN (SUM(mf.size) >= 134217728) THEN CONCAT(CAST(SUM(mf.size * 8.0 / 1024 / 1024 / 1024) AS DECIMAL(18,2)), ' TB')
		WHEN (SUM(mf.size) >= 131072) THEN CONCAT(CAST(SUM(mf.size * 8.0 / 1024 / 1024) AS DECIMAL(18,2)), ' GB')
		ELSE CONCAT(CAST(SUM(mf.size * 8.0 / 1024) AS DECIMAL(18,2)), ' MB') 
	END AS [Database Size],
	CONCAT_WS(
	CHAR(13) + CHAR(10),
	CONCAT('BACKUP DATABASE ', '[', db.name, ']'), 
	CONCAT('TO DISK = ''', @backup_dir, '\', db.name, '_db_backup.bak'''),
	'WITH COPY_ONLY;'
	) AS [BACKUP DATABASE Commands],
	CONCAT_WS(
	CHAR(13) + CHAR(10),
	CONCAT('RESTORE DATABASE ', '[', db.name, ']'), 
	CONCAT('FROM DISK = ''', @backup_dir, '\', db.name, '_db_backup.bak''')
	) AS [RESTORE DATABASE Commands]
FROM sys.databases db
JOIN sys.master_files mf ON db.database_id = mf.database_id
WHERE db.database_id > 4
GROUP BY db.name
ORDER BY db.name;
