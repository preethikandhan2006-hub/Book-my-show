USE CineBookDB;
GO
CREATE TABLE dbo.Users (
  UserID INT IDENTITY PRIMARY KEY,
  FullName NVARCHAR(100) NOT NULL,
  Email NVARCHAR(150) NOT NULL UNIQUE,
  Mobile NVARCHAR(15) NOT NULL,
  PasswordHash NVARCHAR(255) NOT NULL,
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
CREATE TABLE dbo.Movies (
  MovieID INT IDENTITY PRIMARY KEY,
  Title NVARCHAR(150) NOT NULL,
  Description NVARCHAR(1000) NULL,
  Language NVARCHAR(50) NOT NULL,
  Genre NVARCHAR(100) NOT NULL,
  DurationMinutes INT NOT NULL,
  PosterUrl NVARCHAR(500) NULL,
  ReleaseDate DATE NULL
);
CREATE TABLE dbo.Theatres (
  TheatreID INT IDENTITY PRIMARY KEY,
  TheatreName NVARCHAR(150) NOT NULL,
  Address NVARCHAR(300) NOT NULL,
  City NVARCHAR(100) NOT NULL
);
CREATE TABLE dbo.Screens (
  ScreenID INT IDENTITY PRIMARY KEY,
  TheatreID INT NOT NULL REFERENCES dbo.Theatres(TheatreID),
  ScreenName NVARCHAR(50) NOT NULL,
  SeatCapacity INT NOT NULL
);
CREATE TABLE dbo.Shows (
  ShowID INT IDENTITY PRIMARY KEY,
  MovieID INT NOT NULL REFERENCES dbo.Movies(MovieID),
  ScreenID INT NOT NULL REFERENCES dbo.Screens(ScreenID),
  ShowDateTime DATETIME2 NOT NULL,
  BasePrice DECIMAL(10,2) NOT NULL
);
CREATE TABLE dbo.ShowSeats (
  ShowSeatID INT IDENTITY PRIMARY KEY,
  ShowID INT NOT NULL REFERENCES dbo.Shows(ShowID),
  SeatLabel NVARCHAR(10) NOT NULL,
  SeatType NVARCHAR(30) NOT NULL DEFAULT 'STANDARD',
  Price DECIMAL(10,2) NOT NULL,
  SeatStatus NVARCHAR(20) NOT NULL DEFAULT 'AVAILABLE'
    CHECK (SeatStatus IN ('AVAILABLE','HELD','BOOKED')),
  CONSTRAINT UQ_ShowSeat UNIQUE (ShowID, SeatLabel)
);
CREATE TABLE dbo.Bookings (
  BookingID INT IDENTITY PRIMARY KEY,
  BookingReference NVARCHAR(34) NOT NULL UNIQUE DEFAULT
    ('CB' + UPPER(CONVERT(VARCHAR(32), NEWID(), 2))),
  UserID INT NOT NULL REFERENCES dbo.Users(UserID),
  ShowID INT NOT NULL REFERENCES dbo.Shows(ShowID),
  TotalAmount DECIMAL(10,2) NOT NULL,
  Status NVARCHAR(20) NOT NULL CHECK (Status IN ('PENDING','CONFIRMED','CANCELLED')),
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  ConfirmedAt DATETIME2 NULL
);
CREATE TABLE dbo.BookingSeats (
  BookingID INT NOT NULL REFERENCES dbo.Bookings(BookingID),
  ShowSeatID INT NOT NULL REFERENCES dbo.ShowSeats(ShowSeatID),
  CONSTRAINT PK_BookingSeats PRIMARY KEY (BookingID, ShowSeatID),
  CONSTRAINT UQ_BookingSeats_ShowSeat UNIQUE (ShowSeatID)
);
CREATE TABLE dbo.Payments (
  PaymentID INT IDENTITY PRIMARY KEY,
  BookingID INT NOT NULL REFERENCES dbo.Bookings(BookingID),
  Amount DECIMAL(10,2) NOT NULL,
  PaymentStatus NVARCHAR(20) NOT NULL,
  Provider NVARCHAR(30) NOT NULL,
  TransactionReference NVARCHAR(100) NULL,
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

INSERT dbo.Movies (Title,Description,Language,Genre,DurationMinutes,PosterUrl,ReleaseDate) VALUES
('Street Fighter','A special investigator uncovers a dangerous network.','Tamil','Action / Thriller',174,'https://media.themoviedb.org/t/p/w440_and_h660_face/dJPT2Uf12X6aFg8i5N67NTpIZ9t.jpg','2027-01-03'),
('The Angry Birds Movie 3','In The Angry Birds Movie 3, Red and Silver are now parents to three children and must balance family life with saving their island and world from extinction','Tamil','Action / Drama',168,'https://m.media-amazon.com/images/M/MV5BNjk4N2IwMzUtZDI2Ny00NTE2LTk4ZTMtODVhYjU2YjUwZDM5XkEyXkFqcGc@._V1_.jpg','2026-12-10'),
('Jumanji: Open World','Open World follows the game breaking free of its console into the real world, where jungle hazards and video game avatars collide with everyday life.','Tamil','Action / Thriller',164,'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQCCsdFiUHGDjO337lU7DncXJJObQiz1cht78urV-_LJA&s=10','2026-11-19'),
('Avengers Doomsday','follows heroes from three distinct universes—including the Avengers, New Avengers, Wakandans, Fantastic Four, and the X-Men—as they face Doctor Doom (played by Robert Downey Jr.) amidst collapsing realities and multiverse incursions.','English','Sci-Fi',169,'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRGP7PFz3CrP1hLPxbZcWe-NadSqLK6m22wKdNEbZnR-Q&s=10','2026-12-17');

INSERT dbo.Theatres (TheatreName,Address,City) VALUES
('CineBook Grand','Main Road, Cuddalore','Cuddalore');
INSERT dbo.Screens (TheatreID,ScreenName,SeatCapacity) VALUES (1,'Screen 1',40);
INSERT dbo.Shows (MovieID,ScreenID,ShowDateTime,BasePrice)
SELECT MovieID,1,DATEADD(DAY,1,DATEADD(HOUR,10,CONVERT(DATETIME2,CONVERT(DATE,SYSDATETIME())))),150
FROM dbo.Movies;
GO
-- Create 40 seats per seeded show (A-D rows, 10 seats each).
DECLARE @show INT, @row CHAR(1), @n INT;
DECLARE show_cursor CURSOR FOR SELECT ShowID FROM dbo.Shows;
OPEN show_cursor; FETCH NEXT FROM show_cursor INTO @show;
WHILE @@FETCH_STATUS = 0
BEGIN
  SET @row='A';
  WHILE @row <= 'D'
  BEGIN
    SET @n=1;
    WHILE @n <= 10
    BEGIN
      INSERT dbo.ShowSeats(ShowID,SeatLabel,SeatType,Price)
      VALUES(@show,CONCAT(@row,@n),'STANDARD',150);
      SET @n=@n+1;
    END
    SET @row=CHAR(ASCII(@row)+1);
  END
  FETCH NEXT FROM show_cursor INTO @show;
END
CLOSE show_cursor; DEALLOCATE show_cursor;
GO

SELECT * FROM dbo.Users;