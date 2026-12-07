--Set 2-> Bank Branch Accounts

--Business Scenario	A bank branch tracks accounts in a de-normalised sheet 
--(customer, address, account number, account type, branch, relationship
--manager, balance,KYC details).

--1.Normalization(3nf and bcnf) and er diagram

--2.Create the tables with appropriate data types (DECIMAL for money), constraints 
--and cascading rules; store KYC details in a column of the native JSON type and validate it with ISJSON.

CREATE DATABASE BankDB
use BankDB
CREATE TABLE Customer
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Phone VARCHAR(15) UNIQUE
)

CREATE TABLE Branch
(
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL,
    BranchAddress VARCHAR(200) NOT NULL
)
CREATE TABLE RelationshipManager
(
    ManagerID INT IDENTITY(1,1) PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL,

    BranchID INT NOT NULL,

    FOREIGN KEY (BranchID)
    REFERENCES Branch(BranchID)
)
CREATE TABLE AccountType
(
    AccountTypeID INT IDENTITY(1,1) PRIMARY KEY,
    AccountTypeName VARCHAR(30) UNIQUE NOT NULL
)
CREATE TABLE BankAccount
(
    AccountNo INT PRIMARY KEY,

    CustomerID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,

    Balance DECIMAL(15,2) NOT NULL
        CHECK (Balance >= 0),

    KYCDetails JSON NOT NULL,

    OpenedDate DATE NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    FOREIGN KEY (AccountTypeID)
        REFERENCES AccountType(AccountTypeID),

    FOREIGN KEY (BranchID)
        REFERENCES Branch(BranchID),

    FOREIGN KEY (ManagerID)
        REFERENCES RelationshipManager(ManagerID)
)

INSERT INTO Customer
(CustomerName, Address, Phone)
VALUES
('Adhi', 'Coimbatore', '9876543210'),
('Pretha', 'Chennai', '9876543211'),
('Rahul', 'Salem', '9876543212'),
('Dharshini', 'Erode', '9876543213')

INSERT INTO Branch
(BranchName, BranchAddress)
VALUES
('Main Branch', 'Coimbatore'),
('City Branch', 'Chennai')

INSERT INTO RelationshipManager
(ManagerName, BranchID)
VALUES
('Kumar', 1),
('Anitha', 2)

INSERT INTO AccountType
(AccountTypeName)
VALUES
('Savings'),
('Current'),
('Fixed Deposit')

insert into BankAccount
(AccountNo, CustomerID, AccountTypeID,
 BranchID, ManagerID, Balance, KYCDetails, OpenedDate)
VALUES
(1001, 1, 1, 1, 1, 25000,
 '{"Aadhaar":"XXXX1234","Status":"Verified"}',
 '2026-08-10'),

(1002, 2, 2, 2, 2, 75000,
 '{"PAN":"ABCDE1234F","Status":"Verified"}',
 '2026-09-15'),

(1003, 3, 1, 1, 1, 15000,
 '{"Aadhaar":"XXXX5678","Status":"Pending"}',
 '2026-10-05'),

(1004, 4, 3, 2, 2, 100000,
 '{"PAN":"FGHIJ5678K","Status":"Verified"}',
 '2026-07-20')

SELECT * FROM Customer
SELECT * FROM Branch
SELECT * FROM RelationshipManager
SELECT * FROM AccountType
SELECT * FROM BankAccount

--JSON VALIDATION(1-valid,0-not valid)
SELECT AccountNo,KYCDetails,ISJSON(KYCDetails) as JSON_Validation
FROM BankAccount

--3.Differentiate DROP, TRUNCATE and DELETE by running each on a test table and 
 -- recording the effect on IDENTITY values and rollback.
 --INSERT
 CREATE TABLE TestTable
(
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(50)
)

INSERT INTO TestTable(Name)
VALUES ('DEVA'), ('AJAY'), ('SUJA')

SELECT * FROM TestTable;
--DELETE(start from 7)
DELETE FROM TestTable
INSERT INTO TestTable(Name)
VALUES ('Kumar')

--TRUNCATE(start from 1)
TRUNCATE TABLE TestTable
INSERT INTO TestTable(Name)
VALUES ('ANU')

--DROP(gives error)
DROP TABLE TestTable

--4.Insert, update and delete records using the OUTPUT clause to capture 
--the deleted rows into an archive table.
--OUTPUT CLAUSE ->The OUTPUT clause is used to display or save the records affected by 
--INSERT,UPDATE and DELETE operations.
CREATE TABLE AccountArchive
(
    AccountNo BIGINT,
    CustomerID INT,
    Balance DECIMAL(15,2)
)
--This table stores deleted or old account.

--INSERT with OUTPUT
--Insert a new account and display the inserted details.
INSERT INTO BankAccount
(AccountNo, CustomerID, AccountTypeID,
BranchID, ManagerID, Balance, KYCDetails)
OUTPUT INSERTED.*VALUES (1005, 1, 1, 1, 1, 30000,
'{"Status":"Verified"}')

--UPDATE with OUTPUT
--Update the account balance and display the old and new balance
UPDATE BankAccount
SET Balance = 40000
OUTPUT DELETED.Balance AS OldBalance,INSERTED.Balance AS NewBalance
WHERE AccountNo = 1001

--DELETE with OUTPUT
--Delete an account and store its details in the archive table.
DELETE FROM BankAccount
OUTPUT DELETED.AccountNo,DELETED.CustomerID,DELETED.Balance
INTO AccountArchive
WHERE AccountNo = 1005

SELECT * FROM AccountArchive



--5.Use WHERE with AND, OR, IN, BETWEEN and LIKE to retrieve accounts 
--opened in the last quarter with a balance above a threshold;
--use column and table aliases.
--AND
SELECT AccountNo, Balance FROM BankAccount
WHERE Balance > 20000
AND BranchID = 1;
--OR
SELECT AccountNo, AccountTypeID FROM BankAccount
WHERE AccountTypeID = 1
OR AccountTypeID = 2;
--IN
SELECT AccountNo, Balance, BranchID FROM BankAccount
WHERE BranchID IN (1, 2);
--BETWEEN
SELECT AccountNo, Balance FROM BankAccount
WHERE Balance BETWEEN 20000 AND 100000;
--LIKE
SELECT CustomerName, Address FROM Customer
WHERE CustomerName LIKE 'A%';
--Last quarter + balance above threshold
SELECT AccountNo as AccountNumber,CustomerID as Customer,Balance as AccountBalance,
OpenedDate as OpeningDate from BankAccount as B
where OpenedDate BETWEEN '2026-07-01' AND '2026-09-30'
AND Balance > 20000;
