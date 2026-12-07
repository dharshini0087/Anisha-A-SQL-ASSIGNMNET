--Set 2
--Set 2 –> Bank Loan Portfolio
--Business Scenario	
--A bank's credit team studies loans, customers, branches, repayments and guarantors.
CREATE DATABASE BankLoanDB
 USE BankLoanDB
 CREATE TABLE Customer
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50) NOT NULL,
    City VARCHAR(50)
)
CREATE TABLE Branch
(
    BranchID INT PRIMARY KEY,
    BranchName VARCHAR(50) NOT NULL,
    City VARCHAR(50)
)
CREATE TABLE Loan
(
    LoanID INT PRIMARY KEY,
    CustomerID INT,
    BranchID INT,
    LoanAmount DECIMAL(12,2),
    LoanDate DATE,
    GuarantorID INT,

    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    FOREIGN KEY (GuarantorID) REFERENCES Customer(CustomerID)
)
CREATE TABLE Repayment
(
    RepaymentID INT PRIMARY KEY,
    LoanID INT,
    InstallmentDate DATE,
    DueDate DATE,
    AmountPaid DECIMAL(10,2),
    Status VARCHAR(20),

    FOREIGN KEY (LoanID) REFERENCES Loan(LoanID)
)
--Guarantor table stores who guarantees whose loan. It also makes the guarantor relationship clear.
CREATE TABLE Guarantor
(
    GuarantorID INT PRIMARY KEY,
    LoanID INT,
    CustomerID INT,

    FOREIGN KEY (LoanID) REFERENCES Loan(LoanID),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
)
INSERT INTO Customer VALUES
(1, 'Arun', 'Coimbatore'),
(2, 'Priya', 'Chennai'),
(3, 'Ravi', 'Madurai'),
(4, 'Divya', 'Salem'),
(5, 'Kumar', 'Coimbatore'),
(6, 'Meena', 'Chennai'),
(7, 'Karthik', 'Erode'),
(8, 'Anu', 'Trichy')

INSERT INTO Branch VALUES
(101, 'Coimbatore Branch', 'Coimbatore'),
(102, 'Chennai Branch', 'Chennai'),
(103, 'Madurai Branch', 'Madurai'),
(104, 'Salem Branch', 'Salem')

INSERT INTO Loan
(LoanID, CustomerID, BranchID, LoanAmount, LoanDate, GuarantorID)
VALUES
(1, 1, 101, 500000, '2025-01-10', 5),
(2, 1, 102, 300000, '2025-03-15', 6),
(3, 2, 101, 400000, '2025-04-20', 1),
(4, 3, 102, 250000, '2025-05-10', 5),
(5, 4, 103, 600000, '2025-06-12', 2),
(6, 5, 101, 350000, '2025-07-18', 2),
(7, 6, 102, 450000, '2025-08-22', 3),
(8, 7, 103, 200000, '2025-09-05', 1)

INSERT INTO Repayment VALUES
(1, 1, '2026-01-10', '2025-02-10', 0, 'Overdue'),
(2, 1, '2026-02-10', '2025-03-10', 0, 'Overdue'),
(3, 1, '2026-03-10', '2025-04-10', 0, 'Overdue'),
(4, 1, '2026-04-10', '2025-05-10', 0, 'Overdue'),
(5, 2, '2026-10-01', '2026-10-01', 10000, 'Paid'),
(6, 2, '2026-10-15', '2026-10-15', 12000, 'Paid'),
(7, 2, '2026-11-01', '2026-11-01', 15000, 'Paid'),
(8, 3, '2026-05-10', '2026-05-10', 8000, 'Paid'),
(9, 3, '2026-06-10', '2026-06-10', 9000, 'Paid'),
(10, 3, '2026-07-10', '2026-07-10', 10000, 'Paid'),
(11, 4, '2026-10-05', '2026-10-05', 7000, 'Paid'),
(12, 4, '2026-11-05', '2026-11-05', 7500, 'Paid'),
(13, 5, '2026-01-12', '2026-01-12', 11000, 'Paid'),
(14, 5, '2026-02-12', '2026-02-12', 12000, 'Paid'),
(15, 5, '2026-03-12', '2026-03-12', 13000, 'Paid'),
(16, 6, '2026-10-18', '2026-10-18', 9000, 'Paid'),
(17, 6, '2026-11-10', '2026-11-10', 9500, 'Paid'),
(18, 7, '2026-04-22', '2026-04-22', 8000, 'Paid'),
(19, 7, '2026-05-22', '2026-05-22', 8500, 'Paid'),
(20, 8, '2026-06-05', '2026-06-05', 5000, 'Paid')

INSERT INTO Guarantor VALUES
(1, 1, 5),
(2, 2, 6),
(3, 3, 1),
(4, 4, 5),
(5, 5, 2),
(6, 6, 2),
(7, 7, 3),
(8, 8, 1)

--1.Solve ten questions including loans overdue by more than three instalments, customers with loans in more than one branch, 
--guarantors who are also borrowers (self join) and branches with no loans.
--QUERY 1  Display all customers and their loan details
SELECT C.CustomerID, C.CustomerName, L.LoanID, L.LoanAmount
FROM Customer C
INNER JOIN Loan L
ON C.CustomerID = L.CustomerID

--QUERY 2 Find loans overdue by more than three instalments
SELECT L.LoanID, L.CustomerID, COUNT(*) AS OverdueCount
FROM Loan L INNER JOIN Repayment R
ON L.LoanID = R.LoanID
WHERE R.Status = 'Overdue' GROUP BY L.LoanID, L.CustomerID
HAVING COUNT(*) > 3

--QUERY 3 Find customers having loans in more than one branch
SELECT C.CustomerID, C.CustomerName
FROM Customer C INNER JOIN Loan L
ON C.CustomerID = L.CustomerID
GROUP BY C.CustomerID, C.CustomerName
HAVING COUNT(DISTINCT L.BranchID) > 1

--QUERY 4 Find guarantors who are also borrowers (Self Join)
SELECT DISTINCT C.CustomerID, C.CustomerName
FROM Customer C INNER JOIN Loan L
ON C.CustomerID = L.GuarantorID
INNER JOIN Loan L2
ON C.CustomerID = L2.CustomerID

--QUERY 5 Find branches that have no loans
SELECT B.BranchID, B.BranchName
FROM Branch B LEFT JOIN Loan L
ON B.BranchID = L.BranchID
WHERE L.LoanID IS NULL

--QUERY 6 Display all branches and their loan details
SELECT B.BranchName, L.LoanID, L.LoanAmount
FROM Branch B LEFT JOIN Loan L
ON B.BranchID = L.BranchID

--QUERY 7 Find customers who have not taken any loans
SELECT C.CustomerID, C.CustomerName
FROM Customer C LEFT JOIN Loan L
ON C.CustomerID = L.CustomerID
WHERE L.LoanID IS NULL

--QUERY 8 Display loan details with guarantor names
SELECT L.LoanID, L.LoanAmount, C.CustomerName AS GuarantorName
FROM Loan L INNER JOIN Customer C
ON L.GuarantorID = C.CustomerID

--2.Use correlated subqueries to find customers whose loan exposure exceeds the branch average and EXISTS/NOT EXISTS for
--customers without recent repayments.
--1. Find customers whose loan amount is greater than their branch average
SELECT C.CustomerName, L.LoanAmount, L.BranchID
FROM Customer C
JOIN Loan L ON C.CustomerID = L.CustomerID
WHERE L.LoanAmount >
(
    SELECT AVG(L2.LoanAmount)
    FROM Loan L2
    WHERE L2.BranchID = L.BranchID
)
--2. Find customers who have recent repayments
SELECT C.CustomerID, C.CustomerName
FROM Customer C
WHERE EXISTS
(
    SELECT 1
    FROM Loan L
    JOIN Repayment R ON L.LoanID = R.LoanID
    WHERE L.CustomerID = C.CustomerID
    AND R.InstallmentDate >= DATEADD(MONTH, -3, GETDATE())
)
--3.Find customers who have no recent repayments
SELECT C.CustomerID, C.CustomerName
FROM Customer C
WHERE NOT EXISTS
(
    SELECT 1
    FROM Loan L
    JOIN Repayment R ON L.LoanID = R.LoanID
    WHERE L.CustomerID = C.CustomerID
    AND R.InstallmentDate >= DATEADD(MONTH, -3, GETDATE())
)

--3.Use window functions SUM() OVER, LAG and LEAD to show a running repayment total and the gap between instalments.

--1. Running repayment total using SUM() OVER
SELECT LoanID, InstallmentDate, AmountPaid,
SUM(AmountPaid) OVER
(
    PARTITION BY LoanID
    ORDER BY InstallmentDate
) AS RunningTotal FROM Repayment

--2.Find the previous instalment amount using LAG()
SELECT LoanID, InstallmentDate, AmountPaid,
LAG(AmountPaid) OVER
(
    PARTITION BY LoanID
    ORDER BY InstallmentDate
) AS PreviousAmount FROM Repayment

--3. Find the next instalment amount using LEAD()
SELECT LoanID, InstallmentDate, AmountPaid,
LEAD(AmountPaid) OVER
(
    PARTITION BY LoanID
    ORDER BY InstallmentDate
) AS NextAmount FROM Repayment

--4.Use FIRST_VALUE to show each customer's first loan date next to every loan and a moving average of the last three repayments.
--1.Display each customer's first loan date alongside every loan
SELECT CustomerID, LoanID, LoanDate,
FIRST_VALUE(LoanDate) OVER
(
    PARTITION BY CustomerID
    ORDER BY LoanDate
) AS FirstLoanDate FROM Loan
--2.Calculate moving average of the last three repayments
SELECT LoanID, InstallmentDate, AmountPaid,
AVG(AmountPaid) OVER
(
    PARTITION BY LoanID
    ORDER BY InstallmentDate
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
) AS MovingAverage FROM Repayment

--5.Write a recursive CTE for the guarantor chain (who guarantees whom) with a maximum depth.
--to find the chain of people who guarantee loans. A guarantor can also be a borrower and have another guarantor.
WITH GuarantorChain AS
(
    SELECT
        LoanID,
        CustomerID,
        GuarantorID,
        1 AS Depth
    FROM Loan
    WHERE GuarantorID IS NOT NULL

    UNION ALL

    -- Recursive query
    SELECT
        L.LoanID,
        L.CustomerID,
        L.GuarantorID,
        G.Depth + 1
    FROM Loan L
    INNER JOIN GuarantorChain G
    ON L.CustomerID = G.GuarantorID
    WHERE G.Depth < 5
)
SELECT
    G.LoanID,
    C1.CustomerName AS Borrower,
    C2.CustomerName AS Guarantor,
    G.Depth
FROM GuarantorChain G
INNER JOIN Customer C1
ON G.CustomerID = C1.CustomerID
INNER JOIN Customer C2
ON G.GuarantorID = C2.CustomerID
OPTION (MAXRECURSION 5)