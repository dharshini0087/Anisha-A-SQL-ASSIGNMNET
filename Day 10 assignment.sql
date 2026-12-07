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