-- Rebuild Indexes of all User Tables of all User Databases by Table Size (smallest to largest)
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
	@sql += CONCAT(''ALTER INDEX ALL ON '', ''['', s.name,'']'', ''.'', ''['',t.name, '']'', '' REBUILD'','';'')
	FROM sys.schemas s
	INNER JOIN sys.tables t ON s.schema_id = t.schema_id
	JOIN sys.indexes i ON t.OBJECT_ID = i.object_id
	JOIN sys.partitions p ON i.object_id = p.OBJECT_ID AND i.index_id = p.index_id
	JOIN sys.allocation_units a ON p.partition_id = a.container_id
	GROUP BY s.name, t.name, p.rows
	ORDER BY SUM(a.used_pages);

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
