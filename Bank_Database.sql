-- Bank Management System | Oracle SQL
-- Run once in a clean schema. All records are fictional demonstration data.
CREATE TABLE Banks (Bank_ID NUMBER PRIMARY KEY, Bank_Name VARCHAR2(100) NOT NULL, Bank_Code VARCHAR2(20), Head_Office VARCHAR2(100), Phone VARCHAR2(20));
CREATE TABLE Branches (Branch_ID NUMBER PRIMARY KEY, Branch_Name VARCHAR2(100) NOT NULL, City VARCHAR2(50), Phone VARCHAR2(20), Manager_Name VARCHAR2(100), Bank_ID NUMBER REFERENCES Banks(Bank_ID));
CREATE TABLE Customers (Customer_ID NUMBER PRIMARY KEY, Customer_Name VARCHAR2(100) NOT NULL, Phone VARCHAR2(20), Email VARCHAR2(100), Address VARCHAR2(100), Monthly_Salary NUMBER(12,2) CHECK (Monthly_Salary > 0));
CREATE TABLE Accounts (Account_ID NUMBER PRIMARY KEY, Account_Type VARCHAR2(50) NOT NULL, Balance NUMBER(12,2) DEFAULT 0 CHECK (Balance >= 0), Open_Date DATE DEFAULT SYSDATE, Customer_ID NUMBER NOT NULL REFERENCES Customers(Customer_ID), Branch_ID NUMBER NOT NULL REFERENCES Branches(Branch_ID));
CREATE TABLE Loan_Types (Loan_Type_ID NUMBER PRIMARY KEY, Type_Name VARCHAR2(100) UNIQUE NOT NULL, Description VARCHAR2(200));
CREATE TABLE Loans (Loan_ID NUMBER PRIMARY KEY, Loan_Amount NUMBER(12,2) NOT NULL CHECK (Loan_Amount > 0), Interest_Rate NUMBER(5,2) CHECK (Interest_Rate >= 0), Start_Date DATE DEFAULT SYSDATE, Loan_Status VARCHAR2(30) DEFAULT 'Active' CHECK (Loan_Status IN ('Active','Paid','Overdue')), Customer_ID NUMBER NOT NULL REFERENCES Customers(Customer_ID), Loan_Type_ID NUMBER NOT NULL REFERENCES Loan_Types(Loan_Type_ID), Monthly_Installment NUMBER(12,2) CHECK (Monthly_Installment > 0), Loan_Duration NUMBER(4) CHECK (Loan_Duration > 0));
CREATE TABLE Payments (Payment_ID NUMBER PRIMARY KEY, Payment_Amount NUMBER(12,2) NOT NULL CHECK (Payment_Amount > 0), Payment_Date DATE DEFAULT SYSDATE, Payment_Method VARCHAR2(50), Loan_ID NUMBER NOT NULL REFERENCES Loans(Loan_ID));
CREATE TABLE Transactions (Transaction_ID NUMBER PRIMARY KEY, Transaction_Type VARCHAR2(30) NOT NULL CHECK (Transaction_Type IN ('Deposit','Withdrawal','Transfer')), Amount NUMBER(12,2) NOT NULL CHECK (Amount > 0), Transaction_Date DATE DEFAULT SYSDATE, Description VARCHAR2(200), Account_ID NUMBER NOT NULL REFERENCES Accounts(Account_ID));

-- Sample data (contact details omitted for privacy)
INSERT ALL
 INTO Banks VALUES (1,'Al Rajhi Bank','RJHI','Riyadh',NULL)
 INTO Banks VALUES (2,'Saudi National Bank','SNB','Jeddah',NULL)
 INTO Banks VALUES (3,'Riyad Bank','RIBL','Riyadh',NULL)
 INTO Banks VALUES (4,'Alinma Bank','ALINMA','Riyadh',NULL)
SELECT * FROM DUAL;
INSERT ALL
 INTO Branches VALUES (1,'Main Branch','Riyadh',NULL,'Mohammed Saleh',1)
 INTO Branches VALUES (2,'Jeddah Branch','Jeddah',NULL,'Ali Hassan',2)
 INTO Branches VALUES (3,'Dammam Branch','Dammam',NULL,'Omar Khalid',3)
 INTO Branches VALUES (4,'Makkah Branch','Makkah',NULL,'Fahad Ahmed',4)
SELECT * FROM DUAL;
INSERT ALL
 INTO Customers VALUES (1,'Ahmed Ali',NULL,'ahmed@example.com','Jeddah',12000)
 INTO Customers VALUES (2,'Khalid Omar',NULL,'khalid@example.com','Riyadh',15000)
 INTO Customers VALUES (3,'Sara Mohammed',NULL,'sara@example.com','Dammam',18000)
 INTO Customers VALUES (4,'Nora Hassan',NULL,'nora@example.com','Makkah',9000)
 INTO Customers VALUES (5,'Fahad Saleh',NULL,'fahad@example.com','Abha',10000)
SELECT * FROM DUAL;
INSERT ALL
 INTO Loan_Types VALUES (1,'Personal Loan','Personal financing for customers')
 INTO Loan_Types VALUES (2,'Car Loan','Financing for purchasing vehicles')
 INTO Loan_Types VALUES (3,'Home Loan','Financing for purchasing houses')
 INTO Loan_Types VALUES (4,'Credit Card Loan','Credit card financing and debt')
SELECT * FROM DUAL;
INSERT ALL
 INTO Accounts VALUES (101,'Savings',15000,DATE '2026-01-10',1,1)
 INTO Accounts VALUES (102,'Current',25000,DATE '2026-02-15',2,2)
 INTO Accounts VALUES (103,'Savings',8000,DATE '2026-03-01',3,3)
 INTO Accounts VALUES (104,'Current',30000,DATE '2026-04-12',4,4)
 INTO Accounts VALUES (105,'Savings',12000,DATE '2026-05-20',5,1)
SELECT * FROM DUAL;
INSERT ALL
 INTO Loans VALUES (201,50000,5.5,DATE '2026-01-15','Active',1,1,1000,60)
 INTO Loans VALUES (202,80000,4.5,DATE '2026-02-20','Active',2,2,1700,60)
 INTO Loans VALUES (203,200000,3.5,DATE '2026-03-10','Active',3,3,2400,120)
 INTO Loans VALUES (204,15000,6,DATE '2026-04-05','Active',4,4,750,24)
 INTO Loans VALUES (205,30000,5,DATE '2026-05-18','Active',5,1,950,36)
SELECT * FROM DUAL;
INSERT ALL
 INTO Payments VALUES (301,5000,DATE '2026-06-01','Bank Transfer',201)
 INTO Payments VALUES (302,10000,DATE '2026-06-05','Cash',202)
 INTO Payments VALUES (303,15000,DATE '2026-06-10','Bank Transfer',203)
 INTO Payments VALUES (304,3000,DATE '2026-06-15','Credit Card',204)
 INTO Payments VALUES (305,5000,DATE '2026-06-20','Cash',205)
SELECT * FROM DUAL;
INSERT ALL
 INTO Transactions VALUES (401,'Deposit',3000,DATE '2026-06-01','Cash Deposit',101)
 INTO Transactions VALUES (402,'Withdrawal',1000,DATE '2026-06-02','ATM Withdrawal',102)
 INTO Transactions VALUES (403,'Transfer',2000,DATE '2026-06-03','Money Transfer',103)
 INTO Transactions VALUES (404,'Deposit',5000,DATE '2026-06-04','Salary Deposit',104)
 INTO Transactions VALUES (405,'Withdrawal',500,DATE '2026-06-05','ATM Withdrawal',105)
SELECT * FROM DUAL;
COMMIT;

-- Reports: remaining amount excludes interest; installments are illustrative.
CREATE OR REPLACE VIEW Loan_Payment_Report AS
SELECT l.Loan_ID,c.Customer_Name,lt.Type_Name,l.Loan_Amount,
 NVL(SUM(p.Payment_Amount),0) AS Total_Paid,
 l.Loan_Amount-NVL(SUM(p.Payment_Amount),0) AS Remaining_Amount,l.Loan_Status
FROM Loans l INNER JOIN Customers c ON l.Customer_ID=c.Customer_ID
INNER JOIN Loan_Types lt ON l.Loan_Type_ID=lt.Loan_Type_ID
LEFT JOIN Payments p ON l.Loan_ID=p.Loan_ID
GROUP BY l.Loan_ID,c.Customer_Name,lt.Type_Name,l.Loan_Amount,l.Loan_Status;
CREATE OR REPLACE VIEW Customer_Bank_Report AS
SELECT DISTINCT c.Customer_ID,c.Customer_Name,b.Bank_Name,br.Branch_Name,a.Account_ID,a.Account_Type,a.Balance
FROM Customers c INNER JOIN Accounts a ON c.Customer_ID=a.Customer_ID
INNER JOIN Branches br ON a.Branch_ID=br.Branch_ID
INNER JOIN Banks b ON br.Bank_ID=b.Bank_ID;
CREATE OR REPLACE VIEW Account_Transaction_Report AS
SELECT a.Account_ID,c.Customer_Name,t.Transaction_ID,t.Transaction_Type,t.Amount,t.Transaction_Date,t.Description
FROM Transactions t INNER JOIN Accounts a ON t.Account_ID=a.Account_ID
INNER JOIN Customers c ON a.Customer_ID=c.Customer_ID;
CREATE OR REPLACE VIEW Customer_Deduction_Report AS
SELECT c.Customer_ID,c.Customer_Name,c.Monthly_Salary,
 NVL(SUM(l.Monthly_Installment),0) AS Total_Monthly_Installments,
 ROUND(NVL(SUM(l.Monthly_Installment),0)/NULLIF(c.Monthly_Salary,0)*100,2) AS Deduction_Rate
FROM Customers c LEFT JOIN Loans l ON c.Customer_ID=l.Customer_ID AND l.Loan_Status IN ('Active','Overdue')
GROUP BY c.Customer_ID,c.Customer_Name,c.Monthly_Salary;

-- Example queries
SELECT * FROM Loan_Payment_Report;
SELECT * FROM Customer_Bank_Report;
SELECT * FROM Account_Transaction_Report;
SELECT * FROM Customer_Deduction_Report;
SELECT lt.Type_Name,COUNT(l.Loan_ID) AS Number_Of_Loans,NVL(SUM(l.Loan_Amount),0) AS Total_Loan_Amount FROM Loan_Types lt LEFT JOIN Loans l ON lt.Loan_Type_ID=l.Loan_Type_ID GROUP BY lt.Type_Name;
SELECT * FROM Loans WHERE Loan_Amount=(SELECT MAX(Loan_Amount) FROM Loans);
SELECT SUM(Balance) AS Total_Bank_Balances FROM Accounts;
SELECT TABLE_NAME FROM USER_TABLES ORDER BY TABLE_NAME;
SELECT VIEW_NAME FROM USER_VIEWS ORDER BY VIEW_NAME;
