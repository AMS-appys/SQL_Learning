USE AdventureWorksDW2025;

SELECT * FROM FactInternetSales

-- CHECK TYPE
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'FactInternetSales';

-- STEP 1A CREATE A PARTITION FUNCTION if DATE is DATE DATA TYPE
CREATE PARTITION FUNCTION PartitionByYear (DATE)
as RANGE LEFT FOR VALUES 
('2010-12-31','2011-12-31','2012-12-31','2013-12-31','2014-12-31')

-- STEP 1B CREATE A PARTITION FUNCTION if DATE is INT DATA TYPE
CREATE PARTITION FUNCTION PartitionByYear (INT)
AS RANGE LEFT FOR VALUES
(
    20101231,
    20111231,
    20121231,
    20131231,
    20141231
);

SELECT name,function_id, type,type_desc ,boundary_value_on_right
FROM 
sys.partition_functions

-- STEP 2 CREATE Filegroups

ALTER DATABASE [AdventureWorksDW2025] ADD FILEGROUP FG_2010;
ALTER DATABASE [AdventureWorksDW2025] ADD FILEGROUP FG_2011;
ALTER DATABASE [AdventureWorksDW2025] ADD FILEGROUP FG_2012;
ALTER DATABASE [AdventureWorksDW2025] ADD FILEGROUP FG_2013;
ALTER DATABASE [AdventureWorksDW2025] ADD FILEGROUP FG_2014;
ALTER DATABASE [AdventureWorksDW2025] ADD FILEGROUP FG_2015;

-- REMOVE FILE GROUP
ALTER DATABASE [AdventureWorksDW2025] REMOVE FILEGROUP FG_2010;

-- LIST ALL FILEGROUPS

SELECT * FROM sys.filegroups
WHERE TYPE = 'FG'

-- STEP 3 Create Data Files
ALTER DATABASE [AdventureWorksDW2025] ADD FILE 
(
	NAME = P_2010, -- Logical Name
	FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2010.ndf'
) TO FIlEGROUP FG_2010;

-- YEAR 2011
ALTER DATABASE [AdventureWorksDW2025] ADD FILE 
(
	NAME = P_2011, -- Logical Name
	FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2011.ndf'
) TO FIlEGROUP FG_2011;

-- YEAR 2012
ALTER DATABASE [AdventureWorksDW2025] ADD FILE 
(
	NAME = P_2012, -- Logical Name
	FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2012.ndf'
) TO FIlEGROUP FG_2012;

-- YEAR 2013
ALTER DATABASE [AdventureWorksDW2025] ADD FILE 
(
	NAME = P_2013, -- Logical Name
	FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2013.ndf'
) TO FIlEGROUP FG_2013;

-- YEAR 2014
ALTER DATABASE [AdventureWorksDW2025] ADD FILE 
(
	NAME = P_2014, -- Logical Name
	FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2014.ndf'
) TO FIlEGROUP FG_2014;

-- YEAR 2015
ALTER DATABASE [AdventureWorksDW2025] ADD FILE 
(
	NAME = P_2015, -- Logical Name
	FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2015.ndf'
) TO FIlEGROUP FG_2015;

-- Check
SELECT
fg.name AS FileGroupName,
mf.name as LogicalFileName,
mf.physical_name as physicalFilePath,
mf.size /128 as SizeInMB

FROM sys.filegroups fg
JOIN
sys.master_files mf on fg.data_space_id = mf.data_space_id
where mf.database_id = DB_ID('AdventureWorksDW2025')

-- STEP 4 Creating Partition Scheme
CREATE PARTITION SCHEME SchemePartitionByYear
AS PARTITION PartitionByYear
TO (FG_2010,FG_2011,FG_2012,FG_2013,FG_2014,FG_2015)

-- Check All Partition
SELECT
    ps.name AS PartitionScheme,
    pf.name AS PartitionFunction,
    dds.destination_id AS PartitionNumber,
    fg.name AS FileGroupName
FROM sys.partition_schemes ps
JOIN sys.partition_functions pf
    ON ps.function_id = pf.function_id
JOIN sys.destination_data_spaces dds
    ON ps.data_space_id = dds.partition_scheme_id
JOIN sys.filegroups fg
    ON dds.data_space_id = fg.data_space_id
WHERE ps.name = 'SchemePartitionByYear'
ORDER BY dds.destination_id;

-- STEP 5 Create The Partitioned Table

CREATE TABLE FactSales_Partitioned
(
OrderID INT,
OrderDate INT,
SalesAmount INT
) ON SchemePartitionByYear(OrderDate)

-- INSERT DATA Into Partitioned Table
INSERT INTO FactSales_Partitioned Values (321,20150912,5000)
INSERT INTO FactSales_Partitioned Values (322,20150912,20000)
INSERT INTO FactSales_Partitioned Values (421,20140522,15000)
INSERT INTO FactSales_Partitioned Values (564,20140501,145000)
INSERT INTO FactSales_Partitioned Values (320,20140530,55000)
INSERT INTO FactSales_Partitioned Values (961,20130318,25000)
INSERT INTO FactSales_Partitioned Values (620,20130815,85000)

SELECT * FROM FactSales_Partitioned

-- Check Where The Data Inserted
SELECT
    p.partition_number AS PartitionNumber,
    f.name AS PartitionFilegroup,
    p.rows AS NumberOfRows
FROM sys.partitions p
JOIN sys.destination_data_spaces dds
    ON p.partition_number = dds.destination_id
JOIN sys.filegroups f
    ON dds.data_space_id = f.data_space_id
WHERE OBJECT_NAME(p.object_id) = 'FactSales_Partitioned';

-- DROP QUERY
DROP PARTITION SCHEME SchemePartitionByYear;
DROP PARTITION FUNCTION PartitionByYear;

-- Compare Partitiion and NoPartitioned Execution Plan
SELECT * 
INTO FactSales_NoPartitioned
FROM FactSales_Partitioned

-- NoPartitioned
SELECT * FROM FactSales_NoPartitioned
WHERE OrderDate = '20130318'

-- Partition
SELECT * FROM FactSales_Partitioned
WHERE OrderDate = '20130318'

-- DROP and TRY AGAIN 
DROP TABLE FactSales_NoPartitioned;