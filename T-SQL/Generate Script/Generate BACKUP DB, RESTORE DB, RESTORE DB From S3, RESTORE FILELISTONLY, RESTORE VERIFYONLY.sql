-- Optional - run the following to create new subdirectory:
-- EXEC master.dbo.xp_create_subdir '\\<Server>\<Network Shared Folder>\<Folder>';
-- Generate the following commands based on existing databases:
-- BACKUP DATABASE (Copy-Only)
-- RESTORE DATABASE
-- RESTORE RDS DATABASE (From S3)
-- RESTORE FILELISTONLY
-- RESTORE VERIFYONLY
DECLARE @backup_dir NVARCHAR(256) = '\\<Server>\<Network Shared Folder>\<Folder>';
DECLARE @s3_bucket_name NVARCHAR(256) = '<s3_bucket_name>';
DECLARE @max_transfer_size INT = 4194304;
DECLARE @buffer_count INT = 256;
SELECT
	db.name AS [Database Name],
	SUM(mf.size) AS [Database Page Count],
	--CAST(SUM(mf.size * 8.0) AS DECIMAL(18,2)) AS [Database Size (KB)],
	--CAST(SUM(mf.size * 8.0 / 1024) AS DECIMAL(18,2)) AS [Database Size (MB)],
	--CAST(SUM(mf.size * 8.0 / 1024 / 1024) AS DECIMAL(18,2)) AS [Database Size (GB)],
	--CAST(SUM(mf.size * 8.0 / 1024 / 1024 / 1024) AS DECIMAL(18,2)) AS [Database Size (GB)],
	CASE
		WHEN (SUM(mf.size) >= 134217728) THEN CONCAT(CAST(SUM(mf.size * 8.0 / 1024 / 1024 / 1024) AS DECIMAL(18,2)), ' TB')
		WHEN (SUM(mf.size) >= 131072) THEN CONCAT(CAST(SUM(mf.size * 8.0 / 1024 / 1024) AS DECIMAL(18,2)), ' GB')
		ELSE CONCAT(CAST(SUM(mf.size * 8.0 / 1024) AS DECIMAL(18,2)), ' MB') 
	END AS [Database Size],
	CASE
		WHEN (SUM(mf.size) >= 134217728) -- 1 TB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			CONCAT('BACKUP DATABASE ', '[', db.name, ']'),
			'TO',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_05_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_06_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_07_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_08_of_08.bak'''),
			'WITH',
			CONCAT( CHAR(9),'COPY_ONLY,'),
			CONCAT( CHAR(9),'COMPRESSION,'),
			CONCAT( CHAR(9),'CHECKSUM,'),
			CONCAT( CHAR(9),'STATS = 10,'),
			CONCAT( CHAR(9),'MAXTRANSFERSIZE = ', @max_transfer_size,','),
			CONCAT( CHAR(9),'BUFFERCOUNT = ', @buffer_count, ';')
			)
		WHEN (SUM(mf.size) >= 6553600) -- 50 GB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			CONCAT('BACKUP DATABASE ', '[', db.name, ']'),
			'TO',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_04.bak'''),
			'WITH',
			CONCAT( CHAR(9),'COPY_ONLY,'),
			CONCAT( CHAR(9),'COMPRESSION,'),
			CONCAT( CHAR(9),'CHECKSUM,'),
			CONCAT( CHAR(9),'STATS = 10,'),
			CONCAT( CHAR(9),'MAXTRANSFERSIZE = ', @max_transfer_size,','),
			CONCAT( CHAR(9),'BUFFERCOUNT = ', @buffer_count, ';')
			)
		ELSE
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			CONCAT('BACKUP DATABASE ', '[', db.name, ']'),
			CONCAT('TO DISK = ''', @backup_dir, '\', db.name, '_db_backup.bak'''),
			'WITH',
			CONCAT( CHAR(9),'COPY_ONLY,'),
			CONCAT( CHAR(9),'COMPRESSION,'),
			CONCAT( CHAR(9),'CHECKSUM,'),
			CONCAT( CHAR(9),'STATS = 10,'),
			CONCAT( CHAR(9),'MAXTRANSFERSIZE = ', @max_transfer_size,','),
			CONCAT( CHAR(9),'BUFFERCOUNT = ', @buffer_count, ';')
			)
	END AS [BACKUP DATABASE Commands],
	CASE
		WHEN (SUM(mf.size) >= 134217728) -- 1 TB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			CONCAT('RESTORE DATABASE ', '[', db.name, ']'),
			'FROM',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_05_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_06_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_07_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_08_of_08.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM,'),
			CONCAT( CHAR(9),'STATS = 10,'),
			CONCAT( CHAR(9),'MAXTRANSFERSIZE = ', @max_transfer_size,','),
			CONCAT( CHAR(9),'BUFFERCOUNT = ', @buffer_count, ';')
			)
		WHEN (SUM(mf.size) >= 6553600) -- 50 GB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			CONCAT('RESTORE DATABASE ', '[', db.name, ']'),
			'FROM',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_04.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM,'),
			CONCAT( CHAR(9),'STATS = 10,'),
			CONCAT( CHAR(9),'MAXTRANSFERSIZE = ', @max_transfer_size,','),
			CONCAT( CHAR(9),'BUFFERCOUNT = ', @buffer_count, ';')
			)
		ELSE
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			CONCAT('RESTORE DATABASE ', '[', db.name, ']'),
			CONCAT('FROM DISK = ''', @backup_dir, '\', db.name, '_db_backup.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM,'),
			CONCAT( CHAR(9),'STATS = 10,'),
			CONCAT( CHAR(9),'MAXTRANSFERSIZE = ', @max_transfer_size,','),
			CONCAT( CHAR(9),'BUFFERCOUNT = ', @buffer_count, ';')
			)
	END AS [RESTORE DATABASE Commands],
	CASE
		WHEN (SUM(mf.size) >= 6553600) -- 50 GB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'exec msdb.dbo.rds_restore_database',
			CONCAT('@restore_db_name = ''', db.name, ''','),
			CONCAT('@s3_arn_to_restore_from = ''arn:aws:s3:::', @s3_bucket_name,'/', db.name, '_db_backup*'','),
			CONCAT('@max_transfer_size = ', @max_transfer_size, ','),
			CONCAT('@buffer_count = ', @buffer_count, ';')
			)
		ELSE
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'exec msdb.dbo.rds_restore_database',
			CONCAT('@restore_db_name = ''', db.name, ''','),
			CONCAT('@s3_arn_to_restore_from = ''arn:aws:s3:::', @s3_bucket_name,'/', db.name, '_db_backup.bak'','),
			CONCAT('@max_transfer_size = ', @max_transfer_size, ','),
			CONCAT('@buffer_count = ', @buffer_count, ';')
			)
	END AS [RESTORE RDS DATABASE from S3 Commands],
	CASE
		WHEN (SUM(mf.size) >= 134217728) -- 1 TB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'RESTORE FILELISTONLY',
			'FROM',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_05_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_06_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_07_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_08_of_08.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM;')
			)
		WHEN (SUM(mf.size) >= 6553600) -- 50 GB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'RESTORE FILELISTONLY',
			'FROM',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_04.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM;')
			)
		ELSE
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'RESTORE FILELISTONLY',
			CONCAT('FROM DISK = ''', @backup_dir, '\', db.name, '_db_backup.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM;')
			)
	END AS [RESTORE FILELISTONLY Commands],
	CASE
		WHEN (SUM(mf.size) >= 134217728) -- 1 TB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'RESTORE VERIFYONLY',
			'FROM',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_05_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_06_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_07_of_08.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_08_of_08.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM;')
			)
		WHEN (SUM(mf.size) >= 6553600) -- 50 GB
		THEN
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'RESTORE VERIFYONLY',
			'FROM',
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_01_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_02_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_03_of_04.bak'','),
			CONCAT(CHAR(9), 'DISK = ''', @backup_dir, '\', db.name, '_db_backup_04_of_04.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM;')
			)
		ELSE
			CONCAT_WS(
			CHAR(13) + CHAR(10),
			'RESTORE VERIFYONLY',
			CONCAT('FROM DISK = ''', @backup_dir, '\', db.name, '_db_backup.bak'''),
			'WITH',
			CONCAT( CHAR(9),'CHECKSUM;')
			)
	END AS [RESTORE VERIFYONLY Commands]
FROM sys.databases db
JOIN sys.master_files mf ON db.database_id = mf.database_id
WHERE db.database_id > 4
GROUP BY db.name
ORDER BY [Database Page Count];
