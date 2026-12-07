use airline
--READ COMMITTED
SET TRANSACTION ISOLATION LEVEL READ COMMITTED

BEGIN TRY

    BEGIN TRANSACTION

    DECLARE @Status VARCHAR(20)

    SELECT @Status = Status
    FROM Seats WITH (UPDLOCK)
    WHERE SeatID = 1
      AND FlightID = 101
      AND FlightDate = '2026-12-10'

    PRINT 'Customer 502 checked the seat'

    IF @Status = 'Available'
    BEGIN

        INSERT INTO Bookings
        (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (502, 1, 101, '2026-12-10')

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = 1

        COMMIT TRANSACTION

        PRINT 'Customer 502 Booking Successful'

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
SET TRANSACTION ISOLATION LEVEL SNAPSHOT

BEGIN TRY

    BEGIN TRANSACTION

    DECLARE @Status VARCHAR(20)

    SELECT @Status = Status
    FROM Seats
    WHERE SeatID = 1
      AND FlightID = 101
      AND FlightDate = '2026-12-10'

    PRINT 'Customer 502 checked the seat'

    IF @Status = 'Available'
    BEGIN

        INSERT INTO Bookings
        (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (502, 1, 101, '2026-12-10')

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = 1

        COMMIT TRANSACTION

        PRINT 'Customer 502 Booking Successful'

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

    PRINT 'Customer 502 checked the seat'

    IF @Status = 'Available'
    BEGIN

        INSERT INTO Bookings
        (CustomerID, SeatID, FlightID, FlightDate)
        VALUES
        (502, 1, 101, '2026-12-10')

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = 1

        COMMIT TRANSACTION

        PRINT 'Customer 502 Booking Successful'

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