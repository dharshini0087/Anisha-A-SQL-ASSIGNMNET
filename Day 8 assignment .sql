--Set 2 -> Airline Seat Booking
--Business Scenario
--An airline&#39;s booking service must reserve a seat and record the booking atomically, even when two
--customers select the same seat.

--1.Write the booking transaction with seat check (UPDLOCK), booking insert and seat update plus error
--handling.
create database airline
use airline
CREATE TABLE Seats
(
    SeatID INT PRIMARY KEY,
    FlightID INT,
    SeatNumber VARCHAR(10),
    FlightDate DATE,
    Status VARCHAR(20) DEFAULT 'Available'
)

CREATE TABLE Bookings
(
    BookingID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    SeatID INT,
    FlightID INT,
    FlightDate DATE,
    BookingDate DATETIME DEFAULT GETDATE()
)
INSERT INTO Seats
VALUES
(1, 101, 'A1', '2026-12-10', 'Available'),
(2, 101, 'A2', '2026-12-10', 'Available'),
(3, 101, 'A3', '2026-12-10', 'Available')

--Booking Transaction
BEGIN TRY
BEGIN TRANSACTION
DECLARE @SeatStatus VARCHAR(20)
SELECT @SeatStatus = Status
FROM Seats WITH (UPDLOCK)
WHERE SeatID = 1
AND FlightID = 101
AND FlightDate = '2026-12-10'

 IF @SeatStatus = 'Available'
    BEGIN
 INSERT INTO Bookings
 (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (501, 1, 101, '2026-12-10')
 UPDATE Seats
 SET Status = 'Booked'
 WHERE SeatID = 1
        COMMIT TRANSACTION
        PRINT 'Booking Successful'
 END
 ELSE
 BEGIN
 ROLLBACK TRANSACTION
 PRINT 'Seat Already Booked'
END
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION
PRINT ERROR_MESSAGE()
END CATCH

Select * from Bookings

--2.Run two concurrent sessions for the same seat under READ COMMITTED, SNAPSHOT and SERIALIZABLE and explain 
--the outcome of each.
--READ COMMITED
SET TRANSACTION ISOLATION LEVEL READ COMMITTED

BEGIN TRY

    BEGIN TRANSACTION

    DECLARE @Status VARCHAR(20)

    SELECT @Status = Status
    FROM Seats WITH (UPDLOCK)
    WHERE SeatID = 1
      AND FlightID = 101
      AND FlightDate = '2026-12-10'

    PRINT 'Customer 501 checked the seat'

    WAITFOR DELAY '00:00:20'

    IF @Status = 'Available'
    BEGIN

        INSERT INTO Bookings
        (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (501, 1, 101, '2026-12-10')

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = 1

        COMMIT TRANSACTION

        PRINT 'Customer 501 Booking Successful'

    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION
        PRINT 'Seat Already Booked'
    END

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION

    PRINT ERROR_MESSAGE()

END CATCH
--SNAPSHOT
ALTER DATABASE CURRENT
SET ALLOW_SNAPSHOT_ISOLATION ON
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN TRY

    BEGIN TRANSACTION

    DECLARE @Status VARCHAR(20)

    SELECT @Status = Status
    FROM Seats
    WHERE SeatID = 1
      AND FlightID = 101
      AND FlightDate = '2026-12-10'

    PRINT 'Customer 501 checked the seat'

    WAITFOR DELAY '00:00:20'

    IF @Status = 'Available'
    BEGIN

        INSERT INTO Bookings
        (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (501, 1, 101, '2026-12-10')

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = 1

        COMMIT TRANSACTION

        PRINT 'Customer 501 Booking Successful'

    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION
        PRINT 'Seat Already Booked'
    END

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION

    PRINT ERROR_MESSAGE()

END CATCH


DELETE FROM Bookings
WHERE SeatID = 1
AND FlightID = 101
UPDATE Seats
SET Status = 'Available'
WHERE SeatID = 1
AND FlightID = 101
AND FlightDate = '2026-12-10'
SELECT * FROM Seats
WHERE SeatID = 1

--SERIALIZABLE
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE

BEGIN TRY

    BEGIN TRANSACTION

    DECLARE @Status VARCHAR(20)

    SELECT @Status = Status
    FROM Seats WITH (UPDLOCK)
    WHERE SeatID = 1
      AND FlightID = 101
      AND FlightDate = '2026-12-10'

    PRINT 'Customer 501 checked the seat'

    WAITFOR DELAY '00:00:10'

    IF @Status = 'Available'
    BEGIN

        INSERT INTO Bookings
        (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (501, 1, 101, '2026-12-10')

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = 1

        COMMIT TRANSACTION

        PRINT 'Customer 501 Booking Successful'

    END
    ELSE
    BEGIN

        ROLLBACK TRANSACTION

        PRINT 'Seat Already Booked'

    END

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION

    PRINT ERROR_MESSAGE()

END CATCH

--3.Create the clustered and non-clustered indexes for the &#39;available seats by flight and date&#39; query;
--explain the column order of the composite index.
SELECT * FROM Seats
EXEC sp_helpindex 'Seats'
ALTER TABLE Seats
DROP CONSTRAINT PK__Seats__311713D36EF255A5
ALTER TABLE Seats
ADD CONSTRAINT PK_Seats
PRIMARY KEY NONCLUSTERED (SeatID)
--CLUSTERED INDEX
CREATE CLUSTERED INDEX IX_Seats_Flight_Date
ON Seats(FlightID, FlightDate, SeatNumber)
--NON CLUSTERED INDEX
CREATE NONCLUSTERED INDEX IX_Seats_Available
ON Seats(FlightID, FlightDate, Status) INCLUDE (SeatID, SeatNumber)

SELECT SeatID, SeatNumber
FROM Seats WHERE FlightID = 101
AND FlightDate = '2026-12-10' AND Status = 'Available'
EXEC sp_helpindex 'Seats'

--4.Show the effect of an index on write performance by loading 100,000 booking rows with and without
--the index.
CREATE TABLE Booking_NoIndex
(
    BookingID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    FlightID INT,
    SeatID INT,
    FlightDate DATE
)

CREATE TABLE Booking_WithIndex
(
    BookingID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    FlightID INT,
    SeatID INT,
    FlightDate DATE
)
--Insert 100,000 records without an additional index
DECLARE @StartTime DATETIME = GETDATE()

INSERT INTO Booking_NoIndex
(CustomerID, FlightID, SeatID, FlightDate)

SELECT TOP 100000
    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)),
    101,
    1,
    '2026-12-10'
FROM sys.all_objects A
CROSS JOIN sys.all_objects B

SELECT DATEDIFF(MILLISECOND, @StartTime, GETDATE())
AS TimeWithoutIndex

--Create an index on the second table
CREATE NONCLUSTERED INDEX IX_Booking_Flight
ON Booking_WithIndex(FlightID, FlightDate)

DECLARE @StartTime2 DATETIME = GETDATE()

INSERT INTO Booking_WithIndex
(CustomerID, FlightID, SeatID, FlightDate)

SELECT TOP 100000
    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)),
    101,
    1,
    '2026-12-10'
FROM sys.all_objects A
CROSS JOIN sys.all_objects B

SELECT DATEDIFF(MILLISECOND, @StartTime2, GETDATE())
AS TimeWithIndex

SELECT COUNT(*) AS TotalRecords FROM Booking_NoIndex
SELECT COUNT(*) AS TotalRecords FROM Booking_WithIndex

--5.Design a retry strategy for the deadlock victim (error 1205) in the T-SQL or the calling application.
DECLARE @Attempt INT = 1
DECLARE @MaxAttempts INT = 3
DECLARE @Status VARCHAR(20)

WHILE @Attempt <= @MaxAttempts
BEGIN

    BEGIN TRY

        BEGIN TRANSACTION

        SELECT @Status = Status
        FROM Seats WITH (UPDLOCK)
        WHERE SeatID = 1
          AND FlightID = 101
          AND FlightDate = '2026-12-10'

        IF @Status = 'Available'
        BEGIN

            INSERT INTO Bookings
            (CustomerID, SeatID, FlightID, FlightDate)
            VALUES
            (501, 1, 101, '2026-12-10')

            UPDATE Seats
            SET Status = 'Booked'
            WHERE SeatID = 1

            COMMIT TRANSACTION

            PRINT 'Booking Successful'

            BREAK
        END
        ELSE
        BEGIN

            ROLLBACK TRANSACTION

            PRINT 'Seat Already Booked'

            BREAK
        END

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION

        IF ERROR_NUMBER() = 1205
        BEGIN

            PRINT 'Deadlock Occurred. Retrying...'

            SET @Attempt = @Attempt + 1

            WAITFOR DELAY '00:00:02'

        END
        ELSE
        BEGIN

            THROW

        END

    END CATCH

END

IF @Attempt > @MaxAttempts
    PRINT 'Booking Failed After 3 Attempts'
SELECT * FROM Bookings

SELECT * FROM Seats
WHERE SeatID = 1
