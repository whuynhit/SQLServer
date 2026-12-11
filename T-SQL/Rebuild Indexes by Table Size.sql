-- Rebuild Indexes of all User Tables by Table Size (smallest to largest)
DECLARE @sql NVARCHAR(MAX) = N'';

SELECT 
@sql += CONCAT('ALTER INDEX ALL ON ', '[', s.name,']', '.', '[',t.name, ']', ' REBUILD',';')
FROM sys.schemas s
INNER JOIN sys.tables t ON s.schema_id = t.schema_id
JOIN sys.indexes i ON t.OBJECT_ID = i.object_id
JOIN sys.partitions p ON i.object_id = p.OBJECT_ID AND i.index_id = p.index_id
JOIN sys.allocation_units a ON p.partition_id = a.container_id
GROUP BY s.name, t.name, p.rows
ORDER BY SUM(a.used_pages);

EXEC sp_executesql @sql;
