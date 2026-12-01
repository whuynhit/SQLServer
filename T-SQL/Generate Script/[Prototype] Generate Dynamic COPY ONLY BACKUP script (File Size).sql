DECLARE @BackupDir NVARCHAR(256) = N'\\<Server>\<Network Shared Folder>\<Folder>';
DECLARE @GBPerFile INT = 50; -- Target size in GB per backup stripe
DECLARE @MaxFiles INT = 16;  -- Cap maximum stripes to avoid thread/I/O contention

;WITH DbSizes AS (
    SELECT 
        d.name AS DbName,
        -- sys.master_files.size is in 8-KB pages; divide by 131072.0 (1024 * 1024 / 8) for GB
        SUM(mf.size) / 131072.0 AS SizeGB
    FROM sys.databases d
    INNER JOIN sys.master_files mf ON d.database_id = mf.database_id
    WHERE d.database_id > 4        -- Exclude system databases
      AND d.state_desc = 'ONLINE'  -- Only online databases
      -- AND mf.type = 0         -- Uncomment to base striping only on data files (.mdf/.ndf)
    GROUP BY d.name
),
StripeCounts AS (
    SELECT 
        DbName,
        CAST(SizeGB AS DECIMAL(10, 2)) AS SizeGB,
        CASE 
            WHEN CEILING(SizeGB / @GBPerFile) < 1 THEN 1
            WHEN CEILING(SizeGB / @GBPerFile) > @MaxFiles THEN @MaxFiles
            ELSE CAST(CEILING(SizeGB / @GBPerFile) AS INT)
        END AS FileCount
    FROM DbSizes
),
FileNumbers AS (
    -- Tally table supporting up to 64 files (SQL Server max is 64 backup devices)
    SELECT TOP (@MaxFiles) 
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS FileNum
    FROM sys.all_objects
)
SELECT 
    sc.DbName,
    sc.SizeGB,
    sc.FileCount,
    CONCAT(
        'BACKUP DATABASE ', QUOTENAME(sc.DbName), CHAR(13) + CHAR(10),
        'TO ',
        STRING_AGG(
            CAST(
                CONCAT(
                    'DISK = N''', @BackupDir, '\', sc.DbName, '_db_', 
                    RIGHT('00' + CAST(fn.FileNum AS VARCHAR(2)), 2), '_of_', 
                    RIGHT('00' + CAST(sc.FileCount AS VARCHAR(2)), 2), '.bak'''
                ) AS NVARCHAR(MAX)
            ),
            ',' + CHAR(13) + CHAR(10) + '   '
        ) WITHIN GROUP (ORDER BY fn.FileNum),
        CHAR(13) + CHAR(10),
        'WITH COMPRESSION, CHECKSUM, STATS = 10;'
    ) AS BackupCommand
FROM StripeCounts sc
INNER JOIN FileNumbers fn ON fn.FileNum <= sc.FileCount
GROUP BY sc.DbName, sc.SizeGB, sc.FileCount
ORDER BY sc.SizeGB DESC;
