/* Run once against the existing CineBookDB after 02_schema_and_seed.sql.
   Adds city-wise demo theatres, screens, shows and seats without deleting existing data. */
USE CineBookDB;
GO

DECLARE @Cities TABLE (City NVARCHAR(100) PRIMARY KEY, TheatreName NVARCHAR(150), Address NVARCHAR(300));
INSERT INTO @Cities VALUES
(N'Chennai',N'CineBook Chennai Central',N'T. Nagar, Chennai'),
(N'Puducherry',N'CineBook Puducherry',N'White Town, Puducherry'),
(N'Cuddalore',N'CineBook Grand',N'Main Road, Cuddalore'),
(N'Villupuram',N'CineBook Villupuram',N'Gandhi Road, Villupuram'),
(N'Madurai',N'CineBook Madurai',N'Anna Nagar, Madurai'),
(N'Coimbatore',N'CineBook Coimbatore',N'Gandhipuram, Coimbatore'),
(N'Trichy',N'CineBook Trichy',N'Thennur, Tiruchirappalli'),
(N'Salem',N'CineBook Salem',N'Fairlands, Salem');

INSERT dbo.Theatres(TheatreName,Address,City)
SELECT c.TheatreName,c.Address,c.City FROM @Cities c
WHERE NOT EXISTS (SELECT 1 FROM dbo.Theatres t WHERE t.City=c.City);

INSERT dbo.Screens(TheatreID,ScreenName,SeatCapacity)
SELECT t.TheatreID,N'Screen 1',40 FROM dbo.Theatres t
WHERE NOT EXISTS (SELECT 1 FROM dbo.Screens sc WHERE sc.TheatreID=t.TheatreID);

/* Add a future show for each movie in each city's first screen if absent. */
INSERT dbo.Shows(MovieID,ScreenID,ShowDateTime,BasePrice)
SELECT m.MovieID, sc.ScreenID,
       DATEADD(DAY,1,DATEADD(HOUR,10,CONVERT(DATETIME2,CONVERT(DATE,SYSDATETIME())))),
       150
FROM dbo.Movies m
CROSS JOIN dbo.Theatres t
JOIN dbo.Screens sc ON sc.TheatreID=t.TheatreID
WHERE sc.ScreenName=N'Screen 1'
AND NOT EXISTS (
  SELECT 1 FROM dbo.Shows s
  WHERE s.MovieID=m.MovieID AND s.ScreenID=sc.ScreenID
    AND CONVERT(date,s.ShowDateTime)=DATEADD(DAY,1,CONVERT(date,SYSDATETIME()))
);

/* Add 40 seats to each show only where seat labels are missing. */
DECLARE @ShowID INT, @Row CHAR(1), @SeatNo INT;
DECLARE show_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT ShowID FROM dbo.Shows;
OPEN show_cursor;
FETCH NEXT FROM show_cursor INTO @ShowID;
WHILE @@FETCH_STATUS=0
BEGIN
  SET @Row='A';
  WHILE @Row<='D'
  BEGIN
    SET @SeatNo=1;
    WHILE @SeatNo<=10
    BEGIN
      IF NOT EXISTS (SELECT 1 FROM dbo.ShowSeats WHERE ShowID=@ShowID AND SeatLabel=CONCAT(@Row,@SeatNo))
        INSERT dbo.ShowSeats(ShowID,SeatLabel,SeatType,Price,SeatStatus)
        VALUES(@ShowID,CONCAT(@Row,@SeatNo),N'STANDARD',150,N'AVAILABLE');
      SET @SeatNo+=1;
    END
    SET @Row=CHAR(ASCII(@Row)+1);
  END
  FETCH NEXT FROM show_cursor INTO @ShowID;
END
CLOSE show_cursor;
DEALLOCATE show_cursor;
GO

/* Fix the BookingReference default that caused the GUID conversion error. */
DECLARE @ConstraintName SYSNAME, @sql NVARCHAR(MAX);
SELECT @ConstraintName=dc.name
FROM sys.default_constraints dc
JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id
WHERE dc.parent_object_id=OBJECT_ID(N'dbo.Bookings') AND c.name=N'BookingReference';
IF @ConstraintName IS NOT NULL
BEGIN
  SET @sql=N'ALTER TABLE dbo.Bookings DROP CONSTRAINT '+QUOTENAME(@ConstraintName)+N';';
  EXEC sys.sp_executesql @sql;
END;
ALTER TABLE dbo.Bookings ADD CONSTRAINT DF_Bookings_BookingReference
DEFAULT ('CB'+UPPER(CONVERT(VARCHAR(32),NEWID(),2))) FOR BookingReference;
GO

SELECT * FROM dbo.Users;