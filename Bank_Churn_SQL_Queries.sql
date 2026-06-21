SELECT
ci.CustomerId,
ci.Surname,
ci.Age,
g.GenderCategory,
geo.GeographyLocation,
ci.EstimatedSalary,
bc.CreditScore,
bc.Tenure,
bc.Balance,
bc.NumOfProducts,
bc.HasCrCard,
bc.IsActiveMember,
bc.Exited
FROM customerinfo ci
JOIN bank_churn bc
ON ci.CustomerId = bc.CustomerId
JOIN geography geo
ON ci.GeographyID = geo.GeographyID
JOIN gender g
ON ci.GenderID = g.GenderID;

CREATE TABLE mastertable AS SELECT ci.CustomerId,
    ci.Surname,
    ci.Age,
    g.GenderCategory,
    geo.GeographyLocation,
    ci.EstimatedSalary,
    bc.CreditScore,
    bc.Tenure,
    bc.Balance,
    bc.NumOfProducts,
    bc.HasCrCard,
    bc.IsActiveMember,
    bc.Exited FROM
    customerinfo ci
        JOIN
    bank_churn bc ON ci.CustomerId = bc.CustomerId
        JOIN
    geography geo ON ci.GeographyID = geo.GeographyID
        JOIN
    gender g ON ci.GenderID = g.GenderID;


-- OBJECTIVES

-- Q.2.Identify the top 5 customers with the highest Estimated Salary in the last quarter of the year. (SQL)
SELECT 
CustomerId,
Surname,
EstimatedSalary
from customerinfo
order by  EstimatedSalary DESC
limit 5;

-- Q.3. Calculate the average number of products used by customers who have a credit card. (SQL)
SELECT 
AVG(NumOfProducts) AS Average_Products
FROM bank_churn
WHERE HasCrCard = 1;


-- Q.5. Compare the average credit score of customers who have exited and those who remain. (SQL)
select Exited,
avg (CreditScore) AS Average_CreditScore
from bank_churn
group by Exited

-- Q.6. Which gender has a higher average estimated salary, and how does it relate to the number of active accounts? (SQL)
select g.GenderCategory,
AVG(ci.EstimatedSalary) AS Average_Salary,
SUM(bc.IsActiveMember) AS Active_Accounts
from customerinfo ci
join gender g
ON ci.GenderID = g.GenderID
join bank_churn bc
ON ci.CustomerId = bc.CustomerId
group by g.GenderCategory; 

-- Segment the customers based on their credit score and identify the segment with the highest exit rate. (SQL)
select case
when CreditScore < 500 then 'Low Credit Score'
when CreditScore BETWEEN 500 AND 700 then'Medium Credit Score'
else 'High Credit Score'
END AS Credit_Segment,
avg(Exited) * 100 AS Exit_Rate
FROM bank_churn
group by Credit_Segment;

-- Find out which geographic region has the highest number of active customers with a tenure greater than 5 years. (SQL)
SELECT g.GeographyLocation,
    count(*) AS Active_Customers
from Bank_Churn b
join CustomerInfo c
on b.CustomerId = c.CustomerId
join Geography g
ON c.GeographyID = g.GeographyID
where b.IsActiveMember = 1
and b.Tenure > 5
group by g.GeographyLocation
order by Active_Customers desc;

-- Q.11 Examine the trend of customers joining over time and identify any seasonal patterns (yearly or monthly). Prepare the data through SQL and then visualize it.
SELECT 
YEAR(STR_TO_DATE(Bank_DOJ,'%d-%m-%Y')) AS Joining_Year,
MONTH(STR_TO_DATE(Bank_DOJ,'%d-%m-%Y')) AS Joining_Month,
COUNT(CustomerId) AS Total_Customers
FROM customerinfo
GROUP BY Joining_Year, Joining_Month
ORDER BY Joining_Year, Joining_Month;

-- Q.15. Using SQL, write a query to find out the gender-wise average income of males and females in each geography id. Also, rank the gender according to the average value. (SQL)
SELECT c.GeographyID, g.GenderCategory,
AVG(c.EstimatedSalary) AS Avg_Income,
RANK() OVER(
PARTITION BY c.GeographyID
ORDER BY AVG(c.EstimatedSalary) DESC
) AS Gender_Rank
FROM CustomerInfo c
JOIN Gender g ON c.GenderID = g.GenderID
GROUP BY c.GeographyID,g.GenderCategory;

-- Q.16 Using SQL, write a query to find out the average tenure of the people who have exited in each age bracket (18-30, 30-50, 50+).
SELECT  CASE
WHEN ci.Age BETWEEN 18 AND 30 THEN '18-30'
WHEN ci.Age BETWEEN 31 AND 50 THEN '30-50'
ELSE '50+'
END AS Age_Bracket,
AVG(bc.Tenure) AS Average_Tenure
FROM customerinfo ci
JOIN bank_churn bc ON ci.CustomerId = bc.CustomerId
WHERE bc.Exited = 1
GROUP BY Age_Bracket;

-- Q.20. According to the age buckets find the number of customers who have a credit card. Also retrieve those buckets that have lesser than average number of credit cards per bucket.
WITH Age_Buckets AS (
SELECT CASE 
WHEN Age BETWEEN 18 AND 30 THEN '18-30'
WHEN Age BETWEEN 31 AND 50 THEN '30-50'
ELSE '50+'
END AS Age_Bucket,
COUNT(*) AS CreditCard_Customers
FROM CustomerInfo c
JOIN Bank_Churn b ON c.CustomerId = b.CustomerId
WHERE HasCrCard = 1
GROUP BY CASE 
WHEN Age BETWEEN 18 AND 30 THEN '18-30'
WHEN Age BETWEEN 31 AND 50 THEN '30-50'
ELSE '50+'
END)SELECT *FROM Age_Buckets
	WHERE CreditCard_Customers < (SELECT AVG(CreditCard_Customers * 1.0) FROM Age_Buckets);
    
-- Q.23. Without using “Join”, can we get the “ExitCategory” from ExitCustomers table to Bank_Churn table? If yes do this using SQL.
SELECT CustomerId, Exited,
(SELECT ExitCategory
FROM ExitCustomer e
WHERE e.ExitID = b.Exited
) AS ExitCategory
FROM Bank_Churn b;
    
-- Q.25. Write the query to get the customer IDs, their last name, and whether they are active or not for the customers whose surname ends with “on”.
SELECT c.CustomerId,c.Surname,a.ActiveCategory
FROM CustomerInfo c
JOIN Bank_Churn b
ON c.CustomerId = b.CustomerId
JOIN ActiveCustomer a
ON b.IsActiveMember = a.ActiveID
WHERE c.Surname LIKE '%on';

-- Q.26. Can you observe any data disrupency in the Customer’s data? As a hint it’s present in the IsActiveMember and Exited columns. One more point to consider is that the data in the Exited Column is absolutely correct and accurate.
SELECT 
CustomerId,
IsActiveMember,
Exited
FROM Bank_Churn
WHERE IsActiveMember = 1
AND Exited = 1;

-- Q.9. Utilize SQL queries to segment customers based on demographics and account details.
SELECT c.CustomerId,c.GeographyID,c.GenderID,c.Age,
CASE 
WHEN c.Age BETWEEN 18 AND 30 THEN 'Young Customers'
WHEN c.Age BETWEEN 31 AND 50 THEN 'Middle Age Customers'
ELSE 'Senior Customers'
END AS Age_Segment,
CASE 
WHEN b.Balance < 50000 THEN 'Low Balance'
WHEN b.Balance BETWEEN 50000 AND 150000 THEN 'Medium Balance'
ELSE 'High Balance'
END AS Balance_Segment,
CASE 
WHEN b.CreditScore < 500 THEN 'Low Credit Score'
WHEN b.CreditScore BETWEEN 500 AND 700 THEN 'Medium Credit Score'
ELSE 'High Credit Score'
END AS CreditScore_Segment
FROM CustomerInfo c
JOIN Bank_Churn b
ON c.CustomerId = b.CustomerId;

-- Q.14. In the “Bank_Churn” table how can you modify the name of the “HasCrCard” column to “Has_creditcard”?
ALTER TABLE Bank_Churn
RENAME COLUMN HasCrCard TO Has_creditcard;
