--Set 2 – >Insurance Premium Processing
--Business Scenario
--An insurer renews policies each month and needs premiums calculated consistently.
--1.Create vw_PolicyDue that lists policies due in 30 days without sensitive columns.
CREATE DATABASE InsuranceDB
use InsuranceDB
CREATE TABLE Customer
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    DOB DATE
)
CREATE TABLE Agent
(
    AgentID INT PRIMARY KEY,
    AgentName VARCHAR(100)
)
CREATE TABLE Product
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100)
)
CREATE TABLE Policy
(
    PolicyID INT PRIMARY KEY,
    PolicyNumber VARCHAR(50),
    CustomerID INT,
    ProductID INT,
    AgentID INT,
    Premium DECIMAL(10,2),
    StartDate DATE,
    ExpiryDate DATE,
    PolicyStatus VARCHAR(30),
    Riders VARCHAR(100),

    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (AgentID) REFERENCES Agent(AgentID),

    CHECK (PolicyStatus IN ('Active', 'Expired', 'Lapsed'))
)
CREATE TABLE Claim
(
    ClaimID INT PRIMARY KEY,
    PolicyID INT,
    ClaimAmount DECIMAL(10,2),
    ClaimDate DATE,
    ClaimStatus VARCHAR(30),

    FOREIGN KEY (PolicyID) REFERENCES Policy(PolicyID)
)
INSERT INTO Customer VALUES
(1, 'Anisha', '2003-05-10'),
(2, 'Rahul', '2001-08-15'),
(3, 'Priya', '2002-03-20')
INSERT INTO Agent VALUES
(1, 'Arun'),
(2, 'Kumar')
INSERT INTO Product VALUES
(1, 'Life Insurance'),
(2, 'Health Insurance')
INSERT INTO Policy VALUES
(101, 'POL101', 1, 1, 1, 10000, '2025-12-01', DATEADD(DAY, 10, GETDATE()), 'Active', 'Basic'),
(102, 'POL102', 2, 2, 1, 15000, '2025-12-01', DATEADD(DAY, 20, GETDATE()), 'Active', 'Premium'),
(103, 'POL103', 3, 1, 2, 20000, '2025-01-01', DATEADD(DAY, -5, GETDATE()), 'Active', 'Basic'),
(104, 'POL104', 1, 2, 2, 12000, '2025-12-01', DATEADD(DAY, 60, GETDATE()), 'Active', 'Premium'),
(105, 'POL105', 2, 1, 1, 18000, '2025-01-01', DATEADD(DAY, 15, GETDATE()), 'Expired', 'Basic')
INSERT INTO Claim VALUES
(1, 101, 5000, GETDATE(), 'Approved'),
(2, 102, 3000, GETDATE(), 'Pending'),
(3, 104, 2000, GETDATE(), 'Rejected')
--VIEW CREATION
CREATE VIEW vw_PolicyDue
AS
SELECT
    PolicyID,
    PolicyNumber,
    AgentID,
    ProductID,
    Premium,
    ExpiryDate,
    PolicyStatus
FROM Policy
WHERE ExpiryDate BETWEEN GETDATE()
AND DATEADD(DAY, 30, GETDATE())
SELECT * FROM vw_PolicyDue

--Write usp_RenewPolicy with validation (active policy, no pending claim), premium recalculation and
--an audit row in one transaction.

CREATE TABLE PolicyRenewalAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT,
    OldPremium DECIMAL(10,2),
    NewPremium DECIMAL(10,2),
    RenewalDate DATETIME
)
--STORED PROCEDURE
CREATE PROCEDURE usp_RenewPolicy
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @OldPremium DECIMAL(10,2);
        DECLARE @NewPremium DECIMAL(10,2);
        DECLARE @ExpiryDate DATE;
-- Check whether policy exists and is active
        SELECT
            @OldPremium = Premium,
            @ExpiryDate = ExpiryDate
        FROM Policy
        WHERE PolicyID = @PolicyID
        AND PolicyStatus = 'Active';

        IF @OldPremium IS NULL
            THROW 50001, 'Policy is not active or does not exist', 1;

   -- Check pending claims
        IF EXISTS
        (
            SELECT 1
            FROM Claim
            WHERE PolicyID = @PolicyID
            AND ClaimStatus = 'Pending'
        )
            THROW 50002, 'Policy has pending claims', 1;
 -- Recalculate premium: 10% discount if no claims
        IF EXISTS
        (
            SELECT 1
            FROM Claim
            WHERE PolicyID = @PolicyID
        )
            SET @NewPremium = @OldPremium;
        ELSE
            SET @NewPremium = @OldPremium * 0.90;

   -- Update policy
        UPDATE Policy
        SET Premium = @NewPremium,
            StartDate = @ExpiryDate,
            ExpiryDate = DATEADD(YEAR, 1, @ExpiryDate)
        WHERE PolicyID = @PolicyID;

   -- Insert audit record
        INSERT INTO PolicyRenewalAudit
        (PolicyID, OldPremium, NewPremium, RenewalDate)
        VALUES
        (@PolicyID, @OldPremium, @NewPremium, GETDATE());

        COMMIT TRANSACTION;

        PRINT 'Policy renewed successfully';
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT ERROR_MESSAGE();
    END CATCH
END
--EXECUTE THE PROCEDURE
EXEC usp_RenewPolicy @PolicyID = 101
SELECT * FROM Policy
WHERE PolicyID = 101

SELECT * FROM PolicyRenewalAudit
WHERE PolicyID = 101

--3.Create fn_PremiumWithNoClaimDiscount (scalar) and an inline table-valued function returning
--renewal quotes for an agent; explain when a scalar function hurts performance.

--SCALAR FUNCTION
CREATE FUNCTION fn_PremiumWithNoClaimDiscount
(
    @PolicyID INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Premium DECIMAL(10,2);

    SELECT @Premium = Premium
    FROM Policy
    WHERE PolicyID = @PolicyID;

    IF NOT EXISTS
    (
        SELECT 1
        FROM Claim
        WHERE PolicyID = @PolicyID
    )
        SET @Premium = @Premium * 0.90;

    RETURN @Premium;
END
SELECT dbo.fn_PremiumWithNoClaimDiscount(101) AS DiscountedPremium

--Inline table-valued function
INSERT INTO Policy
VALUES
(106, 'POL106', 3, 1, 1, 12000,
GETDATE(), DATEADD(DAY, 15, GETDATE()),
'Active', 'Basic')

CREATE FUNCTION fn_AgentRenewalQuotes
(
    @AgentID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        PolicyID,
        PolicyNumber,
        Premium AS OriginalPremium,
        Premium * 0.90 AS RenewalQuote,
        ExpiryDate
    FROM Policy
    WHERE AgentID = @AgentID
    AND PolicyStatus = 'Active'
    AND ExpiryDate BETWEEN GETDATE()
    AND DATEADD(DAY, 30, GETDATE())
    AND NOT EXISTS
    (
        SELECT 1
        FROM Claim
        WHERE Claim.PolicyID = Policy.PolicyID
    )
)
SELECT * FROM dbo.fn_AgentRenewalQuotes(1)
--WHY SCALAR FUNCTION HURT THE PERFORMANCE
--A scalar function can hurt performance when it is called repeatedly for every row in a large table.
--For example, if a table contains 10,000 policies, the function may be invoked 10,000 times.
--This can increase execution time, especially when the function prevents efficient query optimization or parallel execution.
--Remember:
-- Scalar function → Returns one value.
--Inline table-valued function → Returns a table.
--Hence Scalar function hurt the performance

--4.Write a cursor over policies with a lapsed premium, update the status and log each change; then
--rewrite it as a set-based UPDATE.
CREATE TABLE PolicyStatusLog
(
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT,
    OldStatus VARCHAR(30),
    NewStatus VARCHAR(30),
    ChangeDate DATETIME
)
--Using a cursor
DECLARE @PolicyID INT;
DECLARE PolicyCursor CURSOR FOR
SELECT PolicyID
FROM Policy
WHERE ExpiryDate < GETDATE()
AND PolicyStatus = 'Active';

OPEN PolicyCursor;

FETCH NEXT FROM PolicyCursor INTO @PolicyID;

WHILE @@FETCH_STATUS = 0
BEGIN

    UPDATE Policy
    SET PolicyStatus = 'Lapsed'
    WHERE PolicyID = @PolicyID;

    INSERT INTO PolicyStatusLog
    (PolicyID, OldStatus, NewStatus, ChangeDate)
    VALUES
    (@PolicyID, 'Active', 'Lapsed', GETDATE());

    FETCH NEXT FROM PolicyCursor INTO @PolicyID;

END;
CLOSE PolicyCursor;
DEALLOCATE PolicyCursor;
SELECT PolicyID, PolicyNumber, ExpiryDate, PolicyStatus FROM Policy
WHERE PolicyStatus = 'Lapsed'
SELECT * FROM PolicyStatusLog

--UPDATING THE VALUES
UPDATE Policy SET PolicyStatus = 'Active' WHERE PolicyID = 103
--USING SET BASED UPDATE
UPDATE Policy
SET PolicyStatus = 'Lapsed'
OUTPUT
    deleted.PolicyID,
    deleted.PolicyStatus,
    inserted.PolicyStatus,
    GETDATE()
INTO PolicyStatusLog
(
    PolicyID,
    OldStatus,
    NewStatus,
    ChangeDate
)
WHERE ExpiryDate < GETDATE()
AND PolicyStatus = 'Active';

SELECT * FROM Policy WHERE PolicyID = 103

--5.Write a dynamic-SQL search procedure that is safe from injection using sp_executesql with
--parameters.

