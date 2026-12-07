--Day 6 – Functions, Aggregation, Grouping and Joins – SQL Server 2025
--Set 2 – Insurance Policy Reporting
--Business Scenario
--An insurer's policy-administration team requires reports from policies, customers, premiums and claims.
--Tasks
--1. Write eight queries: 
--policies expiring in the next 30 days, premium per product, customers with more than one active policy, claim ratio per product, policies without claims, average premium by age band, monthly new policies and the top-5 agents by premium.
create database insurance
use insurance
CREATE TABLE Customer
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    DOB DATE
);
CREATE TABLE Agent
(
    AgentID INT PRIMARY KEY,
    AgentName VARCHAR(100)
);
CREATE TABLE Product
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100)
);
CREATE TABLE Policy
(
    PolicyID INT PRIMARY KEY,
    PolicyNumber VARCHAR(30),
    CustomerID INT,
    ProductID INT,
    AgentID INT,
    Premium DECIMAL(10,2),
    StartDate DATE,
    ExpiryDate DATE,
    PolicyStatus VARCHAR(20),
    Riders VARCHAR(MAX),

    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (AgentID) REFERENCES Agent(AgentID),

    CHECK (ISJSON(Riders) = 1)
);
CREATE TABLE Claim
(
    ClaimID INT PRIMARY KEY,
    PolicyID INT,
    ClaimAmount DECIMAL(10,2),
    ClaimDate DATE,
    ClaimStatus VARCHAR(20),

    FOREIGN KEY (PolicyID) REFERENCES Policy(PolicyID)
);
INSERT INTO Customer (CustomerID, CustomerName, DOB)
VALUES
(1, 'Arun', '1995-05-10'),
(2, 'Priya', '1988-08-15'),
(3, 'Ravi', '2002-03-20'),
(4, 'Divya', '1970-11-25'),
(5, 'Kumar', '1990-06-12'),
(6, 'Sneha', '1980-02-18')

INSERT INTO Agent (AgentID, AgentName)
VALUES
(1, 'Ramesh'),
(2, 'Suresh'),
(3, 'Karthik'),
(4, 'Meena'),
(5, 'Priya');

INSERT INTO Product (ProductID, ProductName)
VALUES
(1, 'Life Insurance'),
(2, 'Health Insurance'),
(3, 'Vehicle Insurance'),
(4, 'Travel Insurance')

INSERT INTO Policy
(PolicyID, PolicyNumber, CustomerID, ProductID,
 AgentID, Premium, StartDate, ExpiryDate, PolicyStatus, Riders)
VALUES
(101, 'POL12345678', 1, 1, 1, 25000, '2026-01-01', '2026-12-01', 'Active',
 N'{"riders":[{"name":"critical illness","amount":500000}]}'),

(102, 'POL12345679', 1, 2, 2, 15000, '2026-02-01', '2027-02-01', 'Active',
 N'{"riders":[{"name":"accidental death","amount":200000}]}'),

(103, 'POL12345680', 2, 2, 1, 30000, '2026-03-01', '2026-11-25', 'Active',
 N'{"riders":[{"name":"critical illness","amount":300000}]}'),

(104, 'POL12345681', 3, 3, 3, 12000, '2026-04-01', '2027-04-01', 'Active',
 N'{"riders":[{"name":"roadside assistance","amount":50000}]}'),

(105, 'POL12345682', 4, 1, 2, 40000, '2026-05-01', '2026-11-30', 'Active',
 N'{"riders":[{"name":"critical illness","amount":400000}]}'),

(106, 'POL12345683', 5, 4, 4, 8000, '2026-06-01', '2027-06-01', 'Active',
 N'{"riders":[{"name":"travel protection","amount":100000}]}'),

(107, 'POL12345684', 6, 2, 5, 20000, '2026-07-01', '2027-07-01', 'Active',
 N'{"riders":[{"name":"critical illness","amount":250000}]}'),

(108, 'POL12345685', 2, 3, 3, 18000, '2026-08-01', '2027-08-01', 'Active',
 N'{"riders":[{"name":"accidental death","amount":150000}]}');

 INSERT INTO Claim
(ClaimID, PolicyID, ClaimAmount, ClaimDate, ClaimStatus)
VALUES
(1, 101, 5000, '2026-03-10', 'Approved'),
(2, 101, 2000, '2026-05-15', 'Approved'),
(3, 103, 10000, '2026-06-20', 'Pending'),
(4, 104, 3000, '2026-07-10', 'Approved'),
(5, 107, 7000, '2026-08-12', 'Approved')

--Query 1 Policies expiring in the next 30 days
SELECT *FROM Policy
WHERE ExpiryDate >= CAST(GETDATE() AS DATE)
AND ExpiryDate < DATEADD(DAY, 31, CAST(GETDATE() AS DATE))

--Query 2 Premium per product
SELECT pr.ProductName,SUM(p.Premium) AS TotalPremium
FROM Policy p
INNER JOIN Product pr
ON p.ProductID = pr.ProductID
GROUP BY pr.ProductName

--Query 3 Customers with more than one active policy
SELECT c.CustomerID,c.CustomerName,COUNT(p.PolicyID) AS TotalPolicies
FROM Customer c
INNER JOIN Policy p
ON c.CustomerID = p.CustomerID
WHERE p.PolicyStatus = 'Active'
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(p.PolicyID) > 1

--Query 4 Policies without claims
SELECT p.PolicyID,p.PolicyNumber, p.Premium
FROM Policy p
LEFT JOIN Claim c
ON p.PolicyID = c.PolicyID
WHERE c.ClaimID IS NULL

--Query 5 Monthly new policies
SELECT
YEAR(StartDate) AS PolicyYear,
MONTH(StartDate) AS PolicyMonth,
COUNT(*) AS TotalPolicies
FROM Policy
GROUP BY
YEAR(StartDate),
MONTH(StartDate)
ORDER BY
PolicyYear,
PolicyMonth

--Query 6 Top 5 agents by premium
SELECT a.AgentID,a.AgentName,
SUM(p.Premium) AS TotalPremium
FROM Agent a
INNER JOIN Policy p
ON a.AgentID = p.AgentID
GROUP BY a.AgentID, a.AgentName
ORDER BY SUM(p.Premium) DESC
OFFSET 0 ROWS
FETCH NEXT 5 ROWS ONLY

--2.Use DATEADD, DATEDIFF, CASE and string functions to build age bands and masked policy numbers.

--Query 1 DATEADD
SELECT DATEDIFF(YEAR, '2000-05-10', GETDATE()) AS Age

--Query 2 CASE
SELECT
    PolicyNumber,
    CASE
        WHEN Premium > 50000 THEN 'High Premium'
        WHEN Premium > 20000 THEN 'Medium Premium'
        ELSE 'Low Premium'
    END AS PremiumCategory
FROM Policy;

--Query 3 Masked policy
SELECT
    PolicyNumber,
    CONCAT(
        'xxx',
        SUBSTRING(PolicyNumber, LEN(PolicyNumber) - 3, 4)
    ) AS MaskedPolicyNumber
FROM Policy;

--3.Store policy riders as native JSON and use JSON_VALUE and OPENJSON to report policies with a 'critical illness' rider.
INSERT INTO Policy
(
    PolicyID, PolicyNumber, CustomerID,
    ProductID, AgentID, Premium,
    StartDate, ExpiryDate, PolicyStatus, Riders
)
VALUES
(
    109, 'POL12345678', 1,
    1, 1, 25000,
    '2026-01-01', '2027-01-01', 'Active',
    N'{
        "riders": [
            {"name": "critical illness", "amount": 500000},
            {"name": "accidental death", "amount": 200000}
        ]
    }'
)

--Query Extracts a single value from JSON.
SELECT PolicyNumber,
JSON_VALUE(Riders, '$.riders[0].name') AS RiderName
FROM Policy

--5.Use GROUP BY with HAVING and explain the difference between WHERE and HAVING with one query.
SELECT ProductID,
COUNT(*) AS TotalPolicies
FROM Policy
GROUP BY ProductID
HAVING COUNT(*) > 5
--GROUP BY groups records based on ProductID.
--COUNT() counts policies.
--HAVING filters groups with more than five policies.

--5.Use INNER, LEFT, RIGHT, FULL and CROSS joins at least once each and explain the choice.
--1.INNER JOIN
SELECT c.CustomerName,p.PolicyNumber
FROM Customer c
INNER JOIN Policy p
ON c.CustomerID = p.CustomerID

--2.LEFT JOIN
SELECT p.PolicyNumber,c.CustomerName
FROM Policy p
LEFT JOIN Customer c
ON p.CustomerID = c.CustomerID

--3.RIGHT JOIN
SELECT p.PolicyNumber, c.CustomerName
FROM Policy p
RIGHT JOIN Customer c
ON p.CustomerID = c.CustomerID

-- 4.FULL OUTER JOIN
SELECT c.CustomerName,p.PolicyNumber
FROM Customer c
FULL OUTER JOIN Policy p
ON c.CustomerID = p.CustomerID

-- 5.CROSS JOIN
SELECT c.CustomerName,pr.ProductName
FROM Customer c
CROSS JOIN Product pr



