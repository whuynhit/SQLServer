-- Rebuild Indexes by Index Size (smallest to largest)
DECLARE @sql NVARCHAR(MAX) = N'';

SELECT
@sql += CONCAT('ALTER INDEX ', '[', i.name,']', ' ON ','[', s.name,']', '.', '[',t.name, ']', ' REBUILD',';') AS [REBUILD INDEX]
FROM sys.indexes i
INNER JOIN sys.tables t 
ON i.object_id = t.object_id
INNER JOIN sys.schemas s 
ON t.schema_id = s.schema_id
JOIN sys.dm_db_partition_stats ps ON ps.object_id = i.object_id AND ps.index_id = i.index_id
WHERE t.is_ms_shipped = 0      -- Excludes internal Microsoft system tables
AND i.type_desc <> 'HEAP'    -- Excludes heaps (tables without a clustered index)
GROUP BY 
s.name, 
t.name, 
i.name,
i.type_desc,
i.is_unique,
i.is_primary_key
ORDER BY 
SUM(ps.reserved_page_count);

EXEC sp_executesql @sql;
