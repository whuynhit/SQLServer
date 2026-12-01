DECLARE @BackupDir NVARCHAR(256) = N'\\<Server>\<Network Shared Folder>\<Folder>';
DECLARE @GBPerStripe INT = 50;          -- Target ~1 stripe per 50 GB of database size
DECLARE @MaxStripesCap INT = 16;        -- Hard upper limit to avoid excessive file handles
DECLARE @CpuRatio DECIMAL(3,2) = 0.50;  -- Cap stripes at 50% of logical CPUs (leaves headroom for compression/workload)

DECLARE @LogicalCPUs INT;
DECLARE @MaxCpuStripes INT;

-- 1. Get logical processor count and calculate CPU-safe stripe ceiling
SELECT @LogicalCPUs = cpu_count FROM sys.dm_os_sys_info;
SET @MaxCpuStripes = CASE 
                        WHEN FLOOR(@LogicalCPUs * @CpuRatio) < 1 THEN 1
                        WHEN FLOOR(@LogicalCPUs * @CpuRatio) > @MaxStripesCap THEN @MaxStripesCap
                        ELSE FLOOR(@LogicalCPUs * @CpuRatio)
                     END;

-- 2. Calculate database sizes (data files only) and generate commands
WITH DbSizes AS (
    SELECT 
        d.name AS DbName,
        -- Convert 8-KB pages to GB
        CAST(SUM(CAST(mf.size AS BIGINT)) * 8.0 / 1024 / 1024 AS DECIMAL(18,2)) AS SizeGB
    FROM sys.databases d
    JOIN sys.master_files mf ON d.database_id = mf.database_id
    WHERE d.database_id > 4       -- Exclude system databases
      AND d.state = 0             -- ONLINE databases only
      AND mf.type = 0             -- Data files only (exclude transaction log size)
    GROUP BY d.name
),
StripeCalc AS (
    SELECT 
        DbName,
        SizeGB,
        CASE 
            -- Ensure at least 1 file, scale by @GBPerStripe, and cap at @MaxCpuStripes
            WHEN CEILING(SizeGB / @GBPerStripe) < 1 THEN 1
            WHEN CEILING(SizeGB / @GBPerStripe) > @MaxCpuStripes THEN @MaxCpuStripes
            ELSE CAST(CEILING(SizeGB / @GBPerStripe) AS INT)
        END AS StripeCount
    FROM DbSizes
)
SELECT 
    sc.DbName,
    sc.SizeGB,
    sc.StripeCount,
    CONCAT(
        'BACKUP DATABASE ', QUOTENAME(sc.DbName), CHAR(13) + CHAR(10),
        'TO ',
        STUFF((
            SELECT TOP (sc.StripeCount)
                CONCAT(
                    ',', CHAR(13) + CHAR(10),
                    '   DISK = N''', @BackupDir, '\', sc.DbName, '_db_', 
                    RIGHT('00' + CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS VARCHAR(2)), 2), 
                    '_of_', 
                    RIGHT('00' + CAST(sc.StripeCount AS VARCHAR(2)), 2), 
                    '.bak'''
                )
            FROM sys.all_objects -- Tally source for generating N rows
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 3, ''),
        CHAR(13) + CHAR(10),
        'WITH COMPRESSION, INIT, STATS = 10;'
    ) AS BackupCommand
FROM StripeCalc sc
ORDER BY sc.SizeGB DESC;
