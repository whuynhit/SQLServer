-- Rebuild Indexes of all User Tables of all User Databases by Index Size (smallest to largest)
DECLARE @DatabaseName NVARCHAR(255)
DECLARE @SQL NVARCHAR(MAX)


-- Step 1: Declare cursor for user databases
DECLARE db_cursor CURSOR FOR
SELECT name 
FROM sys.databases 
WHERE database_id > 4  AND name != 'rdsadmin'
  AND state_desc = 'ONLINE'

-- Step 2: Open cursor
OPEN db_cursor
FETCH NEXT FROM db_cursor INTO @DatabaseName

-- Step 3: Loop through each database
WHILE @@FETCH_STATUS = 0
BEGIN
    -- Build dynamic SQL using 3-part naming (db.schema.table)
    SET @SQL = '
	USE ' + QUOTENAME(@DatabaseName) + ';
	DECLARE @sql NVARCHAR(MAX) = N'''';

	SELECT
	@sql += CONCAT(''ALTER INDEX '', ''['', i.name,'']'', '' ON '',''['', s.name,'']'', ''.'', ''['',t.name, '']'', '' REBUILD'','';'') AS [REBUILD INDEX]
	FROM sys.indexes i
	INNER JOIN sys.tables t 
	ON i.object_id = t.object_id
	INNER JOIN sys.schemas s 
	ON t.schema_id = s.schema_id
	JOIN sys.dm_db_partition_stats ps ON ps.object_id = i.object_id AND ps.index_id = i.index_id
	WHERE t.is_ms_shipped = 0      -- Excludes internal Microsoft system tables
	AND i.type_desc <> ''HEAP''    -- Excludes heaps (tables without a clustered index)
	GROUP BY 
	s.name, 
	t.name, 
	i.name,
	i.type_desc,
	i.is_unique,
	i.is_primary_key
	ORDER BY 
	SUM(ps.reserved_page_count);

	EXEC sp_executesql @sql;'

    BEGIN TRY
        EXEC(@SQL)
    END TRY
    BEGIN CATCH
        PRINT 'Error accessing database: ' + @DatabaseName + ' - ' + ERROR_MESSAGE()
    END CATCH

    FETCH NEXT FROM db_cursor INTO @DatabaseName
END

-- Step 4: Cleanup
CLOSE db_cursor
DEALLOCATE db_cursor
