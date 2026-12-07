--Set 2 – Bank Account Balance Guard
-- Business Scenario
--The bank must keep an immutable audit of balance changes and prevent a balance from going negative.

--1.Create AFTER INSERT, UPDATE and DELETE triggers on AccountTransaction that write audit rows.
create database bankbalance
use bankbalance
CREATE TABLE Customer
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    City VARCHAR(50)
)
CREATE TABLE Account
(
    AccountID INT PRIMARY KEY,
    CustomerID INT,
    AccountType VARCHAR(20),
    Balance DECIMAL(12,2),

    FOREIGN KEY (CustomerID)
    REFERENCES Customer(CustomerID),

    CHECK (Balance >= 0),

    CHECK (AccountType IN ('Savings', 'Current'))
)
CREATE TABLE AccountTransaction
(
    TransactionID INT PRIMARY KEY,
    AccountID INT,
    TransactionType VARCHAR(20),
    Amount DECIMAL(12,2),
    TransactionDate DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (AccountID)
    REFERENCES Account(AccountID)
)
CREATE TABLE AccountAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT,
    AccountID INT,
    ActionType VARCHAR(20),
    OldAmount DECIMAL(12,2),
    NewAmount DECIMAL(12,2),
    AuditDate DATETIME DEFAULT GETDATE()
)
INSERT INTO Customer VALUES
(1, 'Arun', 'Chennai'),
(2, 'Priya', 'Coimbatore'),
(3, 'Ravi', 'Madurai'),
(4, 'Divya', 'Salem'),
(5, 'Karthik', 'Chennai')
INSERT INTO Account VALUES
(101, 1, 'Savings', 10000),
(102, 2, 'Savings', 15000),
(103, 3, 'Current', 20000),
(104, 4, 'Savings', 8000),
(105, 5, 'Savings', 12000)
INSERT INTO AccountTransaction (TransactionID, AccountID, TransactionType, Amount)VALUES
(1, 101, 'Deposit', 2000),
(2, 102, 'Withdrawal', 1000),
(3, 103, 'Deposit', 5000),
(4, 104, 'Withdrawal', 2000),
(5, 105, 'Deposit', 3000)

--TASK 1
CREATE TRIGGER trg_Transaction_Insert
ON AccountTransaction
AFTER INSERT
AS
BEGIN
    INSERT INTO AccountAudit
    (TransactionID, AccountID, ActionType, OldAmount, NewAmount)
    SELECT
        TransactionID,
        AccountID,
        'INSERT',
        NULL,
        Amount
    FROM inserted
END
CREATE TRIGGER trg_Transaction_Update
ON AccountTransaction
AFTER UPDATE
AS
BEGIN
    INSERT INTO AccountAudit
    (TransactionID, AccountID, ActionType, OldAmount, NewAmount)
    SELECT
        i.TransactionID,
        i.AccountID,
        'UPDATE',
        d.Amount,
        i.Amount
    FROM inserted i
    INNER JOIN deleted d
    ON i.TransactionID = d.TransactionID
END
CREATE TRIGGER trg_Transaction_Delete
ON AccountTransaction
AFTER DELETE
AS
BEGIN
    INSERT INTO AccountAudit
    (TransactionID, AccountID, ActionType, OldAmount, NewAmount)
    SELECT
        TransactionID,
        AccountID,
        'DELETE',
        Amount,
        NULL
    FROM deleted
END
-- INSERT
INSERT INTO AccountTransaction
(TransactionID, AccountID, TransactionType, Amount)
VALUES (6, 101, 'Deposit', 1000)

-- UPDATE
UPDATE AccountTransaction
SET Amount = 2500
WHERE TransactionID = 1

-- DELETE
DELETE FROM AccountTransaction
WHERE TransactionID = 5

-- Check audit records
SELECT * FROM AccountAudit

--TASK 2
CREATE VIEW SavingsAccountView
AS
SELECT AccountID, CustomerID, AccountType, Balance
FROM Account
WHERE AccountType = 'Savings'
CREATE TRIGGER trg_PreventNegativeBalance
ON SavingsAccountView
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE Balance < 0
    )
    BEGIN
        THROW 50001, 'Savings account balance cannot be negative', 1
    END

    UPDATE A
    SET A.Balance = I.Balance
    FROM Account A
    INNER JOIN inserted I
    ON A.AccountID = I.AccountID
END
-- This should work
UPDATE SavingsAccountView
SET Balance = 11000
WHERE AccountID = 101

-- This should fail
UPDATE SavingsAccountView
SET Balance = -500
WHERE AccountID = 102

--TASK 3
UPDATE SavingsAccountView
SET Balance =
    CASE AccountID
        WHEN 101 THEN 11000
        WHEN 102 THEN 14000
        WHEN 104 THEN 7500
        WHEN 105 THEN 13000
    END
WHERE AccountID IN (101, 102, 104, 105)
UPDATE Account
SET Balance =
    CASE AccountID
        WHEN 101 THEN 11000
        WHEN 102 THEN -500
        WHEN 103 THEN 22000
        WHEN 104 THEN 7500
        WHEN 105 THEN 13000
    END
WHERE AccountID IN (101, 102, 103, 104, 105)
UPDATE SavingsAccountView
SET Balance =
    CASE AccountID
        WHEN 101 THEN 11000
        WHEN 102 THEN -500
        WHEN 104 THEN 7500
        WHEN 105 THEN 13000
    END
WHERE AccountID IN (101, 102, 104, 105)

DROP TRIGGER trg_PreventNegativeBalance
DROP VIEW SavingsAccountView
CREATE VIEW SavingsAccountView
AS
SELECT AccountID, CustomerID, AccountType, Balance
FROM Account
CREATE TRIGGER trg_PreventNegativeBalance
ON SavingsAccountView
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE AccountType = 'Savings'
        AND Balance < 0
    )
    BEGIN
        THROW 50001, 'Savings account balance cannot be negative', 1
    END

    UPDATE A
    SET A.Balance = I.Balance
    FROM Account A
    INNER JOIN inserted I
    ON A.AccountID = I.AccountID
END
UPDATE SavingsAccountView
SET Balance =
    CASE AccountID
        WHEN 101 THEN 11000
        WHEN 102 THEN -500
        WHEN 103 THEN 22000
        WHEN 104 THEN 7500
        WHEN 105 THEN 13000
    END
WHERE AccountID IN (101, 102, 103, 104, 105)
SELECT * FROM Account

--TASK 4
CREATE TABLE TriggerLog
(
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    Message VARCHAR(100),
    LogDate DATETIME DEFAULT GETDATE()
)
CREATE TRIGGER trg_Audit_Nested
ON AccountAudit
AFTER INSERT
AS
BEGIN
    INSERT INTO TriggerLog (Message)
    SELECT 'Audit record created'
    FROM inserted
END
INSERT INTO AccountTransaction
(TransactionID, AccountID, TransactionType, Amount)
VALUES (7, 101, 'Deposit', 500)

--Recursive triggers
CREATE TABLE RecursiveDemo
(
    ID INT PRIMARY KEY,
    Balance INT
)
INSERT INTO RecursiveDemo VALUES (1, 100)

ALTER DATABASE bankbalance
SET RECURSIVE_TRIGGERS ON
CREATE TRIGGER trg_RecursiveDemo
ON RecursiveDemo
AFTER UPDATE
AS
BEGIN
    IF TRIGGER_NESTLEVEL() > 1
        RETURN

    UPDATE RecursiveDemo
    SET Balance = Balance + 1
    WHERE ID IN (SELECT ID FROM inserted)
END

UPDATE RecursiveDemo
SET Balance = 200
WHERE ID = 1

SELECT * FROM RecursiveDemo

ALTER DATABASE bankbalance
SET RECURSIVE_TRIGGERS OFF

--TASK 5
CREATE PROCEDURE SearchAccounts
    @AccountID INT = NULL,
    @CustomerID INT = NULL,
    @AccountType VARCHAR(20) = NULL,
    @MinBalance DECIMAL(12,2) = NULL,
    @MaxBalance DECIMAL(12,2) = NULL
AS
BEGIN
    DECLARE @SQL NVARCHAR(MAX)

    SET @SQL =
    'SELECT
        A.AccountID,
        C.CustomerName,
        C.City,
        A.AccountType,
        A.Balance
     FROM Account A
     INNER JOIN Customer C
     ON A.CustomerID = C.CustomerID
     WHERE 1 = 1'

    IF @AccountID IS NOT NULL
        SET @SQL = @SQL + ' AND A.AccountID = @AccountID'

    IF @CustomerID IS NOT NULL
        SET @SQL = @SQL + ' AND A.CustomerID = @CustomerID'

    IF @AccountType IS NOT NULL
        SET @SQL = @SQL + ' AND A.AccountType = @AccountType'

    IF @MinBalance IS NOT NULL
        SET @SQL = @SQL + ' AND A.Balance >= @MinBalance'

    IF @MaxBalance IS NOT NULL
        SET @SQL = @SQL + ' AND A.Balance <= @MaxBalance'

    EXEC sp_executesql
        @SQL,
        N'@AccountID INT,
          @CustomerID INT,
          @AccountType VARCHAR(20),
          @MinBalance DECIMAL(12,2),
          @MaxBalance DECIMAL(12,2)',
        @AccountID = @AccountID,
        @CustomerID = @CustomerID,
        @AccountType = @AccountType,
        @MinBalance = @MinBalance,
        @MaxBalance = @MaxBalance
END

EXEC SearchAccounts @AccountID = 101
EXEC SearchAccounts @AccountType = 'Savings'
EXEC SearchAccounts
    @MinBalance = 8000,
    @MaxBalance = 15000
EXEC SearchAccounts
    @CustomerID = 2,
    @AccountType = 'Savings'