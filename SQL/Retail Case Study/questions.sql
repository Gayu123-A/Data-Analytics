create database retail;
use retail;

-- Data Collection and Cleaning
alter table sales_transaction RENAME COLUMN ï»¿TransactionID TO TransactionID;
desc sales_transaction;
select * from sales_transaction limit 10;
alter table sales_transaction modify column TransactionDate DATE;
SET SQL_SAFE_UPDATES = 0;
UPDATE sales_transaction SET TransactionDate = str_to_date(TransactionDate,'%d-%m-%Y');
alter table sales_transaction drop column MyUnknownColumn;

alter table customer_profiles RENAME COLUMN ï»¿CustomerID TO CustomerID;
select * from customer_profiles limit 20;
desc customer_profiles;
UPDATE customer_profiles SET JoinDate = str_to_date(JoinDate,'%d/%m/%y');
alter table customer_profiles modify column JoinDate DATE;

alter table product_inventory RENAME COLUMN ï»¿ProductID TO ProductID;
select * from product_inventory limit 20;
SET SQL_SAFE_UPDATES = 1;

-- High and Low sale products

WITH CTE_product_sales as
(
	select prod.ProductID, prod.ProductName, ROUND(SUM(trans.QuantityPurchased * trans.Price),2) as total_sales
	from sales_transaction trans
	join product_inventory prod
	on trans.ProductID = prod.ProductID
	GROUP BY prod.ProductID, prod.ProductName
)
SELECT *, 
FIRST_VALUE(productName) OVER (ORDER BY total_sales) as low_sale_product, MIN(total_sales) OVER() as low_sale_value,
FIRST_VALUE(productName) OVER (ORDER BY total_sales DESC) as high_sale_product, MAX(total_sales) OVER() as high_sale_value
FROM CTE_product_sales;

-- Customer Segment based on total quantity of products purchased:
WITH CTE_Customer_Segment as 
(
select *,
(
	case
		when t.total_qty_purchased = 0 then 'No Orders'
        when t.total_qty_purchased > 0 AND t.total_qty_purchased <= 10 then 'Low'
        when t.total_qty_purchased > 10 AND t.total_qty_purchased <= 30 then 'Mid'
        when t.total_qty_purchased > 30 then 'High Value'
    end
) as customer_segment
FROM
(select CustomerID, SUM(QuantityPurchased) as total_qty_purchased
FROM sales_transaction
GROUP BY CustomerID) as t
)
SELECT *,
COUNT(CustomerID) OVER(PARTITION BY customer_segment) as segment_count
FROM CTE_Customer_Segment;

-- Repeat purchases
SELECT CustomerID, COUNT(TransactionID) as no_of_purchases
FROM sales_transaction
GROUP BY CustomerID
ORDER BY no_of_purchases DESC;

/*
Q1:
Write a query to identify the number of duplicates in "sales_transaction" table. 
Also, create a separate table containing the unique values and remove the the original table from the databases 
and replace the name of the new table with the original name.
*/

SELECT COUNT(TransactionID)  FROM sales_transaction; -- 5002
SELECT COUNT(DISTINCT TransactionID)  FROM sales_transaction; -- 5000

-- The TransactionIDs 4999, 5000 exists twice
SELECT TransactionID, COUNT(TransactionID) as no_of_records 
FROM sales_transaction
GROUP BY TransactionID
HAVING COUNT(TransactionID)  > 1;

SELECT * FROM sales_transaction WHERE TransactionID IN (4999, 5000);

CREATE TABLE sales_transaction_unique 
AS
SELECT DISTINCT * FROM sales_transaction;

SELECT COUNT(TransactionID) FROM sales_transaction_unique;

SELECT TransactionID, COUNT(TransactionID) as no_of_records 
FROM sales_transaction_unique
GROUP BY TransactionID
HAVING COUNT(TransactionID)  > 1;

-- Remove the original table
DROP TABLE sales_transaction;

-- Renamed the new table to the original table name
RENAME TABLE sales_transaction_unique TO sales_transaction;

SELECT * FROM sales_transaction; -- 5000 unique transaction records

/*
Q2:
Write a query to identify the discrepancies in the price of the same product in "sales_transaction" and "product_inventory" tables. 
Also, update those discrepancies to match the price in both the tables.
*/

SELECT * FROM sales_transaction;
SELECT * FROM product_inventory;

-- Check whether the table product_inventory has duplicates or not. The product_inventory table has no duplicates.
SELECT ProductID, count(*) 
FROM product_inventory
GROUP BY ProductID
HAVING count(*)  > 1;

-- The productID 51 has price mismatch.
SELECT trans.TransactionID, trans.ProductID, trans.Price as transactionPrice, prod.ProductID, prod.Price as productPrice
FROM sales_transaction as trans
join product_inventory prod
ON trans.ProductID = prod.ProductID
WHERE trans.Price != prod.Price;

SET SQL_SAFE_UPDATES = 0;
UPDATE sales_transaction SET Price = 
(
	SELECT Price FROM product_inventory WHERE ProductID = 51
)
WHERE ProductID = 51;

SELECT * FROM sales_transaction;

/*
Q3:
Write a SQL query to identify the null values in the dataset and replace those by “Unknown”.

-- Use the customer_profiles table.
-- Identify the columns which contains null values and count the number of cells containing null values. 
Update those values with “unknown” and showcase the changes that the query has created.
*/

SELECT count(*) FROM customer_profiles; -- 1000 customers

DESC customer_profiles;

-- Returned 0, which tells the customerID has NO NULL or empty values or negative or 0 
select count(CustomerID) from customer_profiles
WHERE CustomerID <= 0 OR CustomerID IS NULL OR CustomerID = '';

-- Returned 0, which tells the age has NO NULL or empty values or negative or 0 
select count(age) from customer_profiles
WHERE age <= 0 OR age IS NULL OR age = '';

-- Returned 0, which tells the gender has NO NULL or empty values
select count(gender) from customer_profiles
WHERE gender IS NULL OR gender = '';

-- Returned 13, which tells the location has 13 NULL or empty records
select count(location) from customer_profiles
WHERE location IS NULL OR location = '';

-- Returned 0, which tells joinDate has NO NULL or empty values or negative or 0 
select count(joinDate) from customer_profiles
WHERE joinDate IS NULL OR joinDate <= 0;

-- We found location column has 13 empty values
SELECT location from customer_profiles where location IS NULL OR location = '';

-- Recommended Version:
SELECT
    COUNT(*) AS TotalRows,
    SUM(CustomerID IS NULL) AS CustomerID_Nulls,
    SUM(Age IS NULL) AS Age_Nulls,
    SUM(Gender IS NULL OR Gender = '') AS Gender_Nulls,
    SUM(Location IS NULL OR Location = '') AS Location_Nulls,
    SUM(JoinDate IS NULL) AS JoinDate_Nulls
FROM customer_profiles;

SET SQL_SAFE_UPDATES = 0;
UPDATE customer_profiles SET location = 'Unknown' WHERE location IS NULL OR location = '';

SELECT location from customer_profiles where location IS NULL OR location = '';

/*
Q4:
Write a SQL query to clean the DATE column in the dataset.

Steps:
Create a separate table and change the data type of the date column as it is in TEXT format and name it as you wish to.
Remove the original table from the database.
Change the name of the new table and replace it with the original name of the table.
*/

-- Step 1: Create a new table with the correct date column
CREATE TABLE sales_transaction_updated AS
SELECT *,
       CAST(TransactionDate AS DATE) AS TransactionDate_updated
FROM sales_transaction;

-- Step 2: Drop the original table to remove the old structure
DROP TABLE sales_transaction;

-- Step 3: Rename your new table to the original table name
ALTER TABLE sales_transaction_updated RENAME TO sales_transaction;

-- (Optional) View your final table
SELECT * FROM sales_transaction;

/*
Q5:
Write a SQL query to summarize the total sales and quantities sold per product by the company.
*/

SELECT ProductID, SUM(QuantityPurchased) as TotalUnitsSold, SUM(Price * QuantityPurchased) as TotalSales
FROM sales_transaction
GROUP BY productID
ORDER BY TotalSales DESC;

/*
Q6:
Write a SQL query to count the number of transactions per customer to understand purchase frequency.
*/
SELECT CustomerID, COUNT(*) as NumberOfTransactions 
FROM sales_transaction
GROUP BY CustomerID
ORDER BY NumberOfTransactions DESC;

/*
Q7:
Write a SQL query to evaluate the performance of the product categories based on the total sales which help us understand the product categories 
which needs to be promoted in the marketing campaigns.
*/
SELECT p.Category, SUM(st.QuantityPurchased) as TotalUnitsSold, SUM(st.QuantityPurchased * st.Price) as TotalSales
FROM sales_transaction st
join product_inventory p
ON st.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY TotalSales DESC;

/*
Q8:
Write a SQL query to find the top 10 products with the highest total sales revenue from the sales transactions. 
This will help the company to identify the High sales products which needs to be focused to increase the revenue of the company.
*/

SELECT ProductID, SUM(QuantityPurchased*Price) as TotalRevenue
FROM sales_transaction
GROUP BY ProductID
ORDER BY TotalRevenue DESC
LIMIT 10;

/*
Q9:
Write a SQL query to find the ten products with the least amount of units sold from the sales transactions, 
provided that at least one unit was sold for those products.
*/

SELECT ProductID, SUM(QuantityPurchased) as TotalUnitsSold
FROM sales_transaction
GROUP BY ProductID
HAVING SUM(QuantityPurchased) >= 1
ORDER BY TotalUnitsSold
LIMIT 10;

/*
Q10:
Write a SQL query to identify the sales trend to understand the revenue pattern of the company.
*/

SELECT TransactionDate_updated as DATETRANS,
COUNT(*) as Transaction_count,
SUM(QuantityPurchased) as TotalUnitsSold,
ROUND(SUM(QuantityPurchased * Price),2) as TotalSales
FROM sales_transaction
GROUP BY TransactionDate_updated
ORDER BY DATETRANS DESC;

/*
Q11:
Write a SQL query to understand the month on month growth rate of sales of the company which will help understand the growth trend of the company.
Month on month growth percentange should be calculated: ((Total sales present month - total sales previous month)/ total sales previous month) * 100
*/

WITH CTE_Monthly_ts as
(
    SELECT DATE_FORMAT(TransactionDate_updated, '%Y-%m') as month,
    ROUND(SUM(QuantityPurchased * Price),2) as total_sales
    FROM sales_transaction
    GROUP BY DATE_FORMAT(TransactionDate_updated, '%Y-%m')
),
CTE_previous_ts as
(
    SELECT *, 
    ROUND(LAG(total_sales) OVER(ORDER BY month),2) as previous_month_sales
    FROM CTE_Monthly_ts
)
SELECT *, ROUND(((total_sales - previous_month_sales)/previous_month_sales) * 100,2) as mom_growth_percentage
FROM CTE_previous_ts
ORDER BY month;

/*
Q12:Write a SQL query that describes the number of transaction along with the total amount spent by each customer 
which are on the higher side and will help us understand the customers who are the high frequency purchase customers in the company.

The resulting table must have number of transactions more than 10 and TotalSpent more than 1000 on those transactions by the corresponding customers.
*/

SELECT CustomerID, COUNT(*) as NumberOfTransactions, SUM(QuantityPurchased*Price) as TotalSpent
FROM sales_transaction
GROUP BY CustomerID
HAVING COUNT(*) > 10 AND SUM(QuantityPurchased*Price) > 1000
ORDER BY TotalSpent DESC;

/*
Q13:
Write a SQL query that describes the number of transaction along with the total amount spent by each customer, 
which will help us understand the customers who are occasional customers or have low purchase frequency in the company.

The resulting table must have number of transactions less than or equal to 2 and corresponding total amount spent on those transactions by related customers.
Return the result table of “NumberOfTransactions” in ascending order and “TotalSpent” in descending order.
*/

SELECT CustomerID, COUNT(*) as NumberOfTransactions, SUM(QuantityPurchased*Price) as TotalSpent
FROM sales_transaction
GROUP BY CustomerID
HAVING COUNT(*) <= 2
ORDER BY NumberOfTransactions ASC, TotalSpent DESC;

/*
Q14:
Write a SQL query that describes the total number of purchases made by each customer against each productID to understand the repeat customers in the company.
The number of times the customer has purchased should be more than once.
*/

SELECT CustomerID, ProductID, COUNT(*) as TimesPurchased
FROM sales_transaction
GROUP BY CustomerID, ProductID
HAVING COUNT(*) > 1
ORDER BY TimesPurchased DESC;

/*
Q15:
Write a SQL query that describes the duration between the first and the last purchase of the customer in that particular company 
to understand the loyalty of the customer.
The difference between the first and the last date of purchase should be more than 0.
*/

SELECT CustomerID, 
MIN(TransactionDate_updated) as FirstPurchase,
MAX(TransactionDate_updated) as LastPurchase,
DATEDIFF(MAX(TransactionDate_updated), MIN(TransactionDate_updated)) as DaysBetweenPurchases
FROM sales_transaction
GROUP BY CustomerID
HAVING DATEDIFF(MAX(TransactionDate_updated), MIN(TransactionDate_updated)) > 0
ORDER BY DaysBetweenPurchases DESC;

/*
Q16:
Write an SQL query that segments customers based on the total quantity of products they have purchased. 
Also, count the number of customers in each segment which will help us target a particular segment for marketing.
*/

-- Create a separate table named customer_segment and create the segments on the total quantity of the purchased products.
CREATE TABLE customer_segment
AS
SELECT c.CustomerID,
(
	case
		when SUM(s.QuantityPurchased) BETWEEN 1 AND 10 THEN 'Low'
        when SUM(s.QuantityPurchased) BETWEEN 11 AND 30 THEN 'Med'
        when SUM(s.QuantityPurchased) > 30 THEN 'High'
    end
) as Customer_Segment
FROM sales_transaction s
join customer_profiles c
ON s.CustomerID = c.CustomerID
GROUP BY c.CustomerID;

-- count the number of customers in different customer segments.
SELECT Customer_Segment as CustomerSegment, COUNT(*) 
FROM customer_segment
GROUP BY Customer_Segment;

