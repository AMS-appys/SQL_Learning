# SQL Server Table Partitioning & Performance Optimization

## 1. Project Overview

| Detail | Description |
|---|---|
| Project Name | SQL Server Table Partitioning |
| Database | AdventureWorksDW2025 |
| Database Engine | Microsoft SQL Server |
| Query Language | T-SQL |
| Tool | SQL Server Management Studio (SSMS) |
| Main Concept | Table Partitioning |
| Additional Concepts | Filegroups, Partition Functions, Partition Schemes, Execution Plans |

## 2. Project Objective

The objective of this project is to understand and implement table partitioning in Microsoft SQL Server to organize large datasets based on date ranges.

In this project, we create a partitioned sales table where records are distributed across multiple partitions based on their order dates.

We also create a non-partitioned comparison table and execute identical queries against both tables to understand partition elimination and analyze query execution performance.

The project focuses on understanding how SQL Server organizes large tables and how partitioning can support database management, maintenance, and query optimization.

## 3. What Is Table Partitioning?

Table partitioning is a SQL Server feature that divides a large table into smaller logical sections called partitions.

Instead of managing all records as one logical partition, SQL Server distributes records into different partitions based on a specified partitioning column.

For example, a sales table can be divided based on order dates:

| Partition | Data Range |
|---|---|
| Partition 1 | Up to December 2010 |
| Partition 2 | 2011 |
| Partition 3 | 2012 |
| Partition 4 | 2013 |
| Partition 5 | 2014 |
| Partition 6 | 2015 onwards |

Although the data is divided internally, users can query the partitioned table as a single table.

### Why Do We Use Partitioning?

- Organize large tables based on date ranges.
- Improve query efficiency when partition elimination is possible.
- Simplify historical data management.
- Support partition-level maintenance.
- Make large data warehouse tables easier to manage.
- Support data archival and retention strategies.

## 4. Important Concepts Used

### 4.1 Partition Function

A partition function defines how SQL Server divides table records into partitions.

It specifies the boundary values used to distribute the data.

Example:

```sql
CREATE PARTITION FUNCTION PartitionByYear (INT)
AS RANGE LEFT FOR VALUES
(
    20101231,
    20111231,
    20121231,
    20131231,
    20141231
);
```

Here:
- INT represents the partitioning column's data type.
- RANGE LEFT means boundary values belong to the partition on the left.
- Five boundary values create six partitions.

### 4.2 RANGE LEFT vs RANGE RIGHT

**RANGE LEFT:** A boundary value belongs to the partition on the left.

**RANGE RIGHT:** A boundary value belongs to the partition on the right.

For example, with a boundary of 20101231:

- RANGE LEFT: 20101231 belongs to the first partition.
- RANGE RIGHT: 20101231 belongs to the second partition.

### 4.3 Filegroups

A filegroup is a logical storage container used to organize database files.

In this project, we create six filegroups:

- FG_2010
- FG_2011
- FG_2012
- FG_2013
- FG_2014
- FG_2015

Each filegroup is mapped to a corresponding partition.

### 4.4 Data Files

SQL Server stores database information in physical data files.

The main file types are:

| File Type | Description |
|---|---|
| MDF | Primary database data file |
| NDF | Secondary database data file |
| LDF | Transaction log file |

In this project, we create secondary NDF files and assign them to separate filegroups.

### 4.5 Partition Scheme

A partition scheme maps partitions created by a partition function to database filegroups.

Example:

```sql
CREATE PARTITION SCHEME SchemePartitionByYear
AS PARTITION PartitionByYear
TO
(
    FG_2010,
    FG_2011,
    FG_2012,
    FG_2013,
    FG_2014,
    FG_2015
);
```

### 4.6 Partitioned Table

A partitioned table is a table created using a partition scheme.

The partitioning column determines which partition stores each record.

In our project, OrderDate is the partitioning column.

## 5. Project Implementation

### Step 1: Select Database and Inspect Table

We selected AdventureWorksDW2025 and inspected the existing FactInternetSales table.

We also checked column data types to understand which data type should be used when creating the partition function.

### Step 2: Create Partition Function

We created a partition function named PartitionByYear using the INT data type.

We used five boundary values:

20101231, 20111231, 20121231, 20131231, 20141231.

SQL Server created six partitions from these boundaries.

### Step 3: Create Filegroups

We created six filegroups to organize the physical storage of different partitions.

### Step 4: Create Secondary Data Files

We added six secondary data files with the `.ndf` extension.

Each data file was assigned to its corresponding filegroup.

### Step 5: Create Partition Scheme

We created SchemePartitionByYear and mapped the six partitions to the six filegroups.

### Step 6: Create Partitioned Table

We created a new table named FactSales_Partitioned.

The table contains three columns:

| Column | Data Type | Purpose |
|---|---|---|
| OrderID | INT | Order identifier |
| OrderDate | INT | Partitioning column |
| SalesAmount | DECIMAL(12,2) | Sales amount |

The table was created on the SchemePartitionByYear partition scheme.

### Step 7: Insert Sample Records

We inserted seven sample sales records with dates belonging to 2013, 2014, and 2015.

SQL Server automatically distributed these records across the appropriate partitions based on the OrderDate values.

### Step 8: Verify Partition Distribution

We queried system catalog views:

- sys.partitions
- sys.indexes
- sys.data_spaces
- sys.destination_data_spaces
- sys.filegroups

This allowed us to identify the partition number, associated filegroup, and number of records in each partition.

### Step 9: Identify Individual Partition Numbers

We used the `$PARTITION` function to identify which partition contains each record.

Example:

```sql
SELECT
    OrderID,
    OrderDate,
    SalesAmount,
    $PARTITION.PartitionByYear(OrderDate) AS PartitionNumber
FROM dbo.FactSales_Partitioned;
```

This helped us understand how SQL Server distributes records based on partition boundaries.

### Step 10: Create Non-Partitioned Comparison Table

We created FactSales_NoPartitioned using SELECT INTO.

This table contains the same sample records but does not use the partition scheme.

### Step 11: Execute Comparison Queries

We executed the same filtering condition against both tables:

```sql
WHERE OrderDate = 20130318
```

This allowed us to compare the behavior of partitioned and non-partitioned tables.

### Step 12: Analyze Execution Plans

We enabled Actual Execution Plan using Ctrl + M in SSMS.

We also enabled:

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
```

We examined:
- Logical reads.
- CPU time.
- Elapsed time.
- Actual execution operators.
- Partition elimination.
- Actual rows read and returned.

## 6. Expected Partition Distribution

Since we used RANGE LEFT with five boundary values, SQL Server creates six partitions.

Our seven inserted records are distributed as follows:

| Partition | Filegroup | Date Range | Records |
|---|---|---|---:|
| 1 | FG_2010 | Up to 2010-12-31 | 0 |
| 2 | FG_2011 | 2011 | 0 |
| 3 | FG_2012 | 2012 | 0 |
| 4 | FG_2013 | 2013 | 2 |
| 5 | FG_2014 | 2014 | 3 |
| 6 | FG_2015 | 2015 onwards | 2 |
| **Total** | | | **7** |

## 7. What Is Partition Elimination?

Partition elimination is an optimization technique in SQL Server.

When a query filters using the partitioning column, SQL Server can identify which partitions contain the required data and skip unrelated partitions.

Example:

```sql
SELECT *
FROM dbo.FactSales_Partitioned
WHERE OrderDate = 20130318;
```

Since the date belongs to the 2013 partition, SQL Server can eliminate other partitions.

This reduces the amount of data that needs to be accessed.

**Important:** Partition elimination does not guarantee faster execution in every situation. Actual benefits depend on query conditions, indexes, data distribution, and the execution plan.

## 8. Partitioned vs Non-Partitioned Tables

| Feature | Partitioned Table | Non-Partitioned Table |
|---|---|---|
| Storage organization | Multiple logical partitions | One logical partition |
| Partition elimination | Supported | Not applicable |
| Data management | Partition-level operations possible | Table-level operations |
| Archival | Can simplify archival | Requires alternative strategies |
| Query performance | Can benefit from elimination | Depends on indexes and query |
| Implementation | More complex | Simpler |

## 9. Performance Analysis

We compared the partitioned and non-partitioned tables using the same WHERE condition.

The main performance metrics were:

**Logical Reads:** Number of pages SQL Server reads from the buffer cache.

**CPU Time:** Time spent processing the query using CPU resources.

**Elapsed Time:** Total time taken to execute the query.

**Execution Plan:** The operations SQL Server uses to execute the query.

**Partition Elimination:** Whether SQL Server skips irrelevant partitions.

### Important Observation

The current project contains only seven sample records.

Therefore, the project demonstrates partition creation, data distribution, and partition elimination concepts, but it does not establish a measurable performance improvement.

For a meaningful performance benchmark, the same test should be repeated using a larger dataset and comparable indexes on both tables.

## 10. Real-World Applications

Table partitioning is useful in:

1. Sales and transaction data warehouses.
2. Banking and financial systems.
3. E-commerce order databases.
4. Healthcare transaction databases.
5. Historical reporting systems.
6. Large log and event tables.
7. Enterprise data warehouse solutions.

### Real-World Example

Imagine an e-commerce company storing millions of orders every year.

Instead of managing all historical records together, the company can partition its sales table based on order dates.

This can simplify historical data management, retention, archival, and reporting operations.

## 11. Project Challenges and Learning

During this project, I learned:

- How to identify the correct partitioning column and data type.
- How boundary values determine partition distribution.
- How RANGE LEFT and RANGE RIGHT work.
- How filegroups and data files are configured.
- How partition functions connect with partition schemes.
- How to create partitioned tables.
- How to identify partition numbers using `$PARTITION`.
- How to inspect partition distribution using system catalog views.
- How partition elimination works.
- How to analyze execution plans and SQL Server performance metrics.

## 12. Interview Questions and Answers

**Q1. What is table partitioning?**

Table partitioning divides a large table into smaller logical sections based on a specified column.

**Q2. What is a partition function?**

A partition function defines how SQL Server distributes records using boundary values.

**Q3. What is a partition scheme?**

A partition scheme maps the partitions created by a partition function to database filegroups.

**Q4. What is a filegroup?**

A filegroup is a logical container that groups one or more database data files.

**Q5. What is the difference between MDF and NDF?**

MDF is the primary database data file, whereas NDF is a secondary database data file.

**Q6. What is RANGE LEFT?**

RANGE LEFT assigns a boundary value to the partition on the left.

**Q7. What is RANGE RIGHT?**

RANGE RIGHT assigns a boundary value to the partition on the right.

**Q8. What is partition elimination?**

Partition elimination allows SQL Server to skip partitions that do not contain the required data.

**Q9. Does partitioning always improve query performance?**

No. Performance depends on query conditions, indexes, data distribution, and execution plans.

**Q10. Why did you create a non-partitioned table?**

I created a non-partitioned table to compare its query execution behavior with the partitioned table using identical filtering conditions.

**Q11. Can we partition an existing table?**

Yes. An existing table can be moved to a partition scheme by creating or rebuilding an appropriate index on the partition scheme.

**Q12. How many partitions are created with five boundary values?**

Six partitions are created because the number of partitions is always one greater than the number of boundary values.

**Q13. What is the purpose of the `$PARTITION` function?**

It returns the partition number to which a specified partitioning column value belongs.

**Q14. What is the difference between partitioning and indexing?**

Partitioning divides table data into logical sections, while indexing creates an access structure to help SQL Server locate records efficiently. They can be used together.

## 13. Final Interview Explanation

I worked on a SQL Server Table Partitioning project using the AdventureWorksDW2025 database.

The main objective was to understand how large tables can be divided into smaller logical partitions based on date ranges.

First, I inspected the table structure and data types. Then I created a partition function using yearly boundary values, followed by separate filegroups and secondary data files.

After that, I created a partition scheme to map partitions to filegroups and used it to create a partitioned sales table.

I inserted sample sales records and verified their distribution using SQL Server system catalog views and the `$PARTITION` function.

Finally, I created a non-partitioned comparison table and executed identical queries against both tables. I analyzed their execution plans and learned how partition elimination works.

Through this project, I gained practical knowledge of SQL Server partitioning, database storage organization, partition elimination, and execution plan analysis.

## 14. Conclusion

This project provided practical experience with SQL Server table partitioning and database storage management.

I learned how to distribute records across multiple partitions, map those partitions to filegroups, inspect partition distribution, and understand how partition elimination can reduce unnecessary data access.

The project also helped me understand the relationship between table partitioning, indexing, and query performance in large database systems.

**Future Enhancement:** Extend the project with a larger sales dataset, compare performance using consistent indexes, and explore partition switching, archival, and monthly partitioning.

---

**Project Status:** Partitioning implementation and conceptual validation completed. Large-scale performance benchmarking is a planned enhancement.
