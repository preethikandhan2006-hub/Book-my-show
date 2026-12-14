/* Run against an existing CineBookDB. Safe to rerun; preserves users and bookings. */
USE CineBookDB;
GO

/* Make sure the reference column can store the project's generated reference. */
IF COL_LENGTH('dbo.Bookings', 'BookingReference') IS NOT NULL
BEGIN
    ALTER TABLE dbo.Bookings ALTER COLUMN BookingReference NVARCHAR(34) NOT NULL;
END;
GO

/* Replace any old default constraint that used an undersized GUID conversion. */
DECLARE @ConstraintName SYSNAME, @sql NVARCHAR(MAX);
SELECT @ConstraintName = dc.name
FROM sys.default_constraints dc
JOIN sys.columns c
  ON c.object_id = dc.parent_object_id
 AND c.column_id = dc.parent_column_id
WHERE dc.parent_object_id = OBJECT_ID(N'dbo.Bookings')
  AND c.name = N'BookingReference';

IF @ConstraintName IS NOT NULL
BEGIN
    SET @sql = N'ALTER TABLE dbo.Bookings DROP CONSTRAINT ' + QUOTENAME(@ConstraintName) + N';';
    EXEC sys.sp_executesql @sql;
END;

ALTER TABLE dbo.Bookings
ADD CONSTRAINT DF_Bookings_BookingReference
DEFAULT ('CB' + UPPER(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', '')))
FOR BookingReference;
GO

/* Confirm the column and default are in place. */
SELECT c.name AS ColumnName, TYPE_NAME(c.user_type_id) AS DataType,
       c.max_length, dc.name AS DefaultConstraint, dc.definition AS DefaultDefinition
FROM sys.columns c
LEFT JOIN sys.default_constraints dc
  ON dc.parent_object_id = c.object_id AND dc.parent_column_id = c.column_id
WHERE c.object_id = OBJECT_ID(N'dbo.Bookings')
  AND c.name = N'BookingReference';
GO

SELECT * FROM dbo.Users;