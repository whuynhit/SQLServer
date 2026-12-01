DECLARE @Page_Count FLOAT; -- 1 Page = 8192 B, 1 Page = 8 KB
SET @Page_Count = 2048; -- 128 Pages = 1 MB, 2048 Pages = 16 MB, 131072 Pages = 1 GB, 134217728 Pages = 1 TB
SELECT
	@Page_Count AS Page_Count,
	CAST(SUM(@Page_Count * 8192) AS DECIMAL(18,2)) AS TotalSize_Bytes,
	CAST(SUM(@Page_Count * 8.0) AS DECIMAL(18,2)) AS TotalSize_KB,
	CAST(SUM(@Page_Count * 8.0 / 1024) AS DECIMAL(18,2)) AS TotalSize_MB,
	CAST(SUM(@Page_Count * 8.0 / 1024 / 1024) AS DECIMAL(18,2)) AS TotalSize_GB,
	CAST(SUM(@Page_Count * 8.0 / 1024 / 1024 / 1024) AS DECIMAL(18,2)) AS TotalSize_TB;
