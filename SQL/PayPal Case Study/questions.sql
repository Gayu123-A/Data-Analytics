/*
Q1:
Determine the top 5 countries by total transaction amount for both sending and receiving funds in the last quarter of 2023 (October to December 2023). 
Provide separate lists for the countries that sent the most funds and those that received the most funds.
Additionally, round the totalsent and totalreceived amounts to 2 decimal places.
*/

select c.country_name, ROUND(SUM(t.transaction_amount),2) as total_sent
from users u
join transactions t
on u.user_id = t.sender_id
join countries c
on u.country_id = c.country_id
WHERE t.transaction_date >= '2023-10-01' AND t.transaction_date < '2024-01-01'
GROUP BY c.country_name
ORDER BY total_sent DESC
LIMIT 5;

select c.country_name, ROUND(SUM(t.transaction_amount),2) as total_received
from users u
join transactions t
on u.user_id = t.recipient_id
join countries c
on u.country_id = c.country_id
WHERE t.transaction_date >= '2023-10-01' AND t.transaction_date < '2024-01-01'
GROUP BY c.country_name
ORDER BY total_received DESC
LIMIT 5;

/*
Q2:
Find transactions exceeding $10,000 in the year 2023 and include transaction ID, sender ID, recipient ID (if available), transaction amount, and currency used.
*/

select transaction_id, sender_id, recipient_id, transaction_amount, currency_code
from transactions 
where transaction_amount > 10000 AND 
(
    transaction_date >= '2023-01-01' AND transaction_date < '2024-01-01'
);

/*
Q3:
Your task is to analyze the transaction data and determine the top 10 merchants, sorted by the total transaction amount they received, 
within the period from November 2023 to April 2024. For each of these top 10 merchants, 
provide the following details: merchant ID, business name, the total transaction amount received, and the average transaction amount.
*/

select m.merchant_id, m.business_name, SUM(t.transaction_amount) as total_received, AVG(t.transaction_amount) as average_transaction
from transactions t
join merchants m
on t.recipient_id = m.merchant_id
WHERE transaction_date >=  '2023-11-01' AND transaction_date < '2024-05-01'
GROUP BY m.merchant_id, m.business_name
ORDER BY total_received DESC
LIMIT 10;

/*
Q4:
Analyze currency conversion trends from 22 May 2023 to 22 May 2024. 
Calculate the total amount converted from each source currency to the top 3 most popular destination currencies.
*/

SELECT currency_code, SUM(transaction_amount) AS total_converted
FROM Transactions
WHERE transaction_date >= '2023-05-22' AND transaction_date < '2024-05-22'
GROUP BY currency_code
ORDER BY total_converted DESC
LIMIT 3;

/*
Q5:
Categorize transactions as 'High Value' (above $10,000) or 'Regular' (less than or equal to $10,000) 
and calculate the total amount for each category for the year 2023.
*/

SELECT
CASE
    WHEN transaction_amount > 10000 THEN 'High Value'
    WHEN transaction_amount <= 10000 THEN 'Regular'
END as transaction_category, 
SUM(transaction_amount) as total_amount
FROM transactions
WHERE transaction_date >= '2023-01-01' AND transaction_date < '2024-01-01'
GROUP BY transaction_category;

/*
Q6:
To meet compliance requirements, the finance team needs to identify the nature of transactions conducted by the company. 
Specifically, you are required to analyze transaction data for the first quarter of 2024 (January to March).

Your task is to create a new column in the dataset that indicates whether each transaction is international 
(where the sender and recipient are from different countries) or domestic (where the sender and recipient are from the same country). 
Additionally, provide a count of the number of international and domestic transactions for this period.

This classification will assist in ensuring compliance with relevant regulations and provide insights into the distribution of transaction types. 
Please include a detailed summary of the counts for each type of transaction.
*/

SELECT
CASE
    WHEN u.country_id != m.country_id THEN 'International'
    WHEN u.country_id = m.country_id THEN 'Domestic'
END as transaction_type,
count(transaction_id) as transaction_count
from transactions t
join users u
on t.sender_id = u.user_id
join users m
on t.recipient_id = m.user_id
WHERE t.transaction_date>= '2024-01-01' AND t.transaction_date<'2024-04-01'
GROUP BY  transaction_type;

/*
Q7:
Your task is to calculate the average transaction amount per user (Round up to 2 Decimal Places) for the past six months, 
covering the period from 1 November 2023(inclusive) to 1 May 2024(inclusive). 
Once you have the average transaction amount for each user, identify and list the users whose average transaction amount exceeds $5,000.
*/

WITH AvgTransaction AS (
  SELECT 
    sender_id, 
    ROUND(AVG(transaction_amount), 2) AS avg_amount
  FROM transactions
  WHERE transaction_date >= '2023-11-01' AND transaction_date < '2024-05-01'
  GROUP BY sender_id
)
SELECT 
  u.user_id, u.email, at.avg_amount
FROM AvgTransaction at
JOIN users u ON u.user_id = at.sender_id
WHERE at.avg_amount > 5000
ORDER BY u.user_id ASC;

/*
Q8:
As part of the financial review, the finance team requires detailed monthly transaction reports for the year 2023.

Your task is to extract the month and year from each transaction date and then calculate the total transaction amount for each month-year combination.
This will involve summarizing the total transactions on a monthly basis to provide a clear view of financial activities throughout the year. 
Please ensure that your report includes a breakdown of the total transaction amounts for each month and year combination for 2023, helping the finance team to review 
and analyze the company's monthly financial performance comprehensively.
*/

SELECT
YEAR(transaction_date) as transaction_year,MONTH(transaction_date) as transaction_month,
SUM(transaction_amount) as total_amount
FROM transactions
WHERE transaction_date >= '2023-01-01' AND  transaction_date < '2024-01-01'
GROUP BY YEAR(transaction_date), MONTH(transaction_date)
ORDER BY transaction_year, transaction_month ASC;

/*
Q9:
As part of identifying top customers for a new loyalty program, the finance team needs to find the most valuable customer over the past year. 
Specifically, your task is to determine the user who has the highest total transaction amount from May 22, 2023, to May 22, 2024.

Please provide the details of this user, including their user ID, name, and total transaction amount. 
*/

SELECT u.user_id, u.email, u.name, ROUND(SUM(t.transaction_amount),2) as total_amount
from transactions t
join users u
on t.sender_id = u.user_id
WHERE t.transaction_date>= '2023-05-22' AND t.transaction_date < '2024-05-23'
GROUP BY u.user_id, u.email, u.name
ORDER BY total_amount DESC
LIMIT 1;

/*
Q10:
The finance team is analyzing currency conversion trends to manage exposure to currency risks. 
Which currency had the highest transaction amount from in the past one year up to today indicating the greatest exposure? (assume today is 22-05-2024)
*/

SELECT currency_code, SUM(transaction_amount) as total_converted
FROM transactions
WHERE transaction_date > '2023-05-22' AND transaction_date <= '2024-05-22'
GROUP BY currency_code
ORDER BY total_converted DESC
LIMIT 1;

/*
Q11:
The sales team wants to identify top-performing merchants. 
Which merchant should be considered as the most successful in terms of total transaction amount received between November 2023 and April 2024?
*/

SELECT m.merchant_id, m.business_name, SUM(t.transaction_amount) AS total_received, AVG(t.transaction_amount) AS average_transaction
FROM transactions t
JOIN merchants m ON t.recipient_id = m.merchant_id
WHERE t.transaction_date >= '2023-11-01' AND t.transaction_date < '2024-05-01'
GROUP BY m.merchant_id, m.business_name
ORDER BY total_received DESC
LIMIT 10;

/*
Q12:
As part of a financial analysis, the team needs to categorize transactions based on multiple criteria. 
Create a report that categorizes transactions into 'High Value International', 'High Value Domestic', 'Regular International', and 'Regular Domestic' 
based on the following criteria:

High Value: transaction amount > $10,000
International: sender and recipient from different countries

Write a query to categorize each transaction and count the number of transactions in each category for the year 2023.
*/

SELECT 
    CASE 
        WHEN u.country_id != m.country_id AND t.transaction_amount > 10000 THEN 'High Value International'
        WHEN u.country_id = m.country_id  AND t.transaction_amount > 10000 THEN 'High Value Domestic'
        WHEN u.country_id != m.country_id AND t.transaction_amount <= 10000 THEN 'Regular International'
        WHEN u.country_id = m.country_id  AND t.transaction_amount <= 10000 THEN 'Regular Domestic'
    END AS transaction_category,
    COUNT(*) AS transaction_count
FROM transactions t
JOIN users u ON t.sender_id = u.user_id
JOIN users m ON t.recipient_id = m.user_id
WHERE t.transaction_date >= '2023-01-01' AND t.transaction_date<'2024-01-01'
GROUP BY transaction_category;

/*
Q13:
The finance department requires a comprehensive monthly report for the year 2023 that segments transactions by type and nature. 
Specifically, the report should classify transactions into 'High Value' (above $10,000) and 'Regular' (below $10,000), and further differentiate them as either 
'International' (sender and recipient from different countries) or 'Domestic' (sender and recipient from the same country).

Your task is to write a query that groups transactions by year, month, value_category, location_category, and then calculates both the total transaction 
amount and the average transaction amount for each group. This detailed analysis will provide valuable insights into transaction patterns 
and help the finance department in their review and planning processes.
*/

select YEAR(t.transaction_date) as transaction_year, MONTH(t.transaction_date) as transaction_month,
CASE
    WHEN t.transaction_amount >= 10000 THEN 'High Value'
    WHEN t.transaction_amount < 10000 THEN 'Regular'
END as value_category,
CASE
    WHEN u.country_id != m.country_id THEN 'International'
    WHEN u.country_id = m.country_id THEN 'Domestic'
END as location_category,
ROUND(SUM(t.transaction_amount),2) as total_amount,
ROUND(AVG(t.transaction_amount),2) as average_amount
from transactions t
join users u
on t.sender_id = u.user_id
join users m
on t.recipient_id = m.user_id
WHERE t.transaction_date>='2023-01-01' AND t.transaction_date<'2024-01-01'
GROUP BY YEAR(t.transaction_date), MONTH(t.transaction_date), value_category, location_category
ORDER BY transaction_year, transaction_month;

/*
Q14:
The sales team wants to evaluate the performance of merchants by creating a score based on their transaction amounts. 
The score is calculated as follows:

If total transactions exceed $50,000, the score is 'Excellent'
If total transactions are greater than $20,000 and lesser than or equal to $50,000, the score is 'Good'
If total transactions are greater than $10,000 and lesser than or equal to $20,000, the score is 'Average'
If total transactions are lesser than or equal to $10,000, the score is 'Below Average'

Write a query to assign a performance score to each merchant and calculate the average transaction amount for each performance category 
for the period from November 2023 to April 2024.
*/

SELECT m.merchant_id, m.business_name, ROUND(SUM(t.transaction_amount),2) as total_received,
CASE
    WHEN SUM(t.transaction_amount) > 50000 THEN 'Excellent'
    WHEN SUM(t.transaction_amount) > 20000 AND SUM(t.transaction_amount) <= 50000 THEN 'Good'
    WHEN SUM(t.transaction_amount) > 10000 AND SUM(t.transaction_amount) <= 20000 THEN 'Average'
    WHEN SUM(t.transaction_amount) <= 10000 THEN 'Below Average'
END as performance_score,
ROUND(AVG(t.transaction_amount),2) as average_transaction
from transactions t
join merchants m
on t.recipient_id = m.merchant_id
WHERE t.transaction_date>= '2023-11-01' AND  t.transaction_date< '2024-05-01'
GROUP BY m.merchant_id, m.business_name
ORDER BY total_received DESC;

/*
Q15:
The marketing team wants to identify users who have been consistently engaged over the last year (from May 2023 to April 2024). 
A consistently engaged user is defined as one who has made at least one transaction in at least 6 out of the 12 months during this period.

Write a query to list user IDs and their email addresses for users who have made at least one transaction in at least 6 out of 12 months 
from May 2023 to April 2024.
*/

select u.user_id, u.email
from transactions t
join users u
on t.sender_id = u.user_id
where t.transaction_date>= '2023-05-01' AND t.transaction_date<'2024-05-01'
GROUP BY u.user_id, u.email
HAVING COUNT(distinct DATE_FORMAT(t.transaction_date,'%Y-%m')) >= 6
ORDER BY u.user_id ASC;

/*
Q16:
The sales team wants to analyze the performance of each merchant by tracking their monthly total transaction amounts and identifying months where their 
transactions exceeded $50,000.

Write a query that calculates the total transaction amount for each merchant by month, and then create a column to indicate whether the merchant exceeded 
$50,000 in that month. The transaction date range should be considered from 1st Nov 2023 to 1st May 2024 (inclusive). 
The new column should contain the values 'Exceeded $50,000' or 'Did Not Exceed $50,000'. Display the merchant ID, business name, 
transaction year, transaction month, total transaction amount (rounding to 2 decimal place), and the new column indicating performance status.
*/

SELECT m.merchant_id, m.business_name, YEAR(t.transaction_date) as transaction_year, MONTH(t.transaction_date) as transaction_month,
ROUND(SUM(t.transaction_amount),2) as total_transaction_amount,
CASE
    WHEN SUM(t.transaction_amount) > 50000 THEN 'Exceeded $50,000'
    ELSE 'Did Not Exceed $50,000'
END as performance_status
from transactions t
join merchants m
on t.recipient_id = m.merchant_id
WHERE t.transaction_date >= '2023-11-01' AND t.transaction_date< '2024-05-02'
GROUP BY m.merchant_id, m.business_name, YEAR(t.transaction_date), MONTH(t.transaction_date)
ORDER BY m.merchant_id, transaction_year, transaction_month ASC;




