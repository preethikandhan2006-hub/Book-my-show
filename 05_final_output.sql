USE CineBookDB;
GO

SELECT
    b.BookingID,
    b.BookingReference,
    u.FullName,
    u.Email,
    u.Mobile,
    m.Title AS MovieName,
    t.TheatreName,
    t.City,
    s.ShowDateTime,
    STRING_AGG(ss.SeatLabel, ', ') AS BookedSeats,
    COUNT(ss.ShowSeatID) AS TotalSeats,
    b.TotalAmount,
    b.Status AS BookingStatus,
    p.PaymentStatus,
    p.Provider AS PaymentMethod,
    b.CreatedAt AS BookingDate
FROM dbo.Bookings b
INNER JOIN dbo.Users u
    ON b.UserID = u.UserID
INNER JOIN dbo.Shows s
    ON b.ShowID = s.ShowID
INNER JOIN dbo.Movies m
    ON s.MovieID = m.MovieID
INNER JOIN dbo.Screens sc
    ON s.ScreenID = sc.ScreenID
INNER JOIN dbo.Theatres t
    ON sc.TheatreID = t.TheatreID
INNER JOIN dbo.BookingSeats bs
    ON b.BookingID = bs.BookingID
INNER JOIN dbo.ShowSeats ss
    ON bs.ShowSeatID = ss.ShowSeatID
LEFT JOIN dbo.Payments p
    ON b.BookingID = p.BookingID
GROUP BY
    b.BookingID,
    b.BookingReference,
    u.FullName,
    u.Email,
    u.Mobile,
    m.Title,
    t.TheatreName,
    t.City,
    s.ShowDateTime,
    b.TotalAmount,
    b.Status,
    p.PaymentStatus,
    p.Provider,
    b.CreatedAt
ORDER BY b.CreatedAt DESC;