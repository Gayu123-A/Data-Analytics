create database ecommerce;
use ecommerce;

-- customers: customer_id, name, location
-- products: product_id, name, category, price
-- orders: order_id, order_date, customer_id, total_amount
-- orderdetails: order_id, product_id, quantity, price_per_unit

/*
Q1: Identify the top 3 cities with the highest number of customers to determine key markets for targeted marketing and logistic optimization.
*/

select location, count(*) as number_of_customers
FROM customers
GROUP BY location
ORDER BY number_of_customers DESC
LIMIT 3;

/*
Q2: Determine how many customers fall into each order frequency category based on the number of orders they have placed.
	Using the Orders table, calculate the number of customers who placed 1 order, 2 orders, 3 orders, etc.
*/

SELECT t.NumberOfOrders, COUNT(*) as CustomerCount
FROM
(
SELECT customer_id, COUNT(*) as NumberOfOrders
FROM orders
GROUP BY customer_id
) as t
GROUP BY t.NumberOfOrders
ORDER BY t.NumberOfOrders;

/*
Q3: Identify products where the average purchase quantity per order is 2 but with a high total revenue, suggesting premium product trends.
*/

SELECT product_id, AVG(quantity) as avgQuantity, SUM(quantity * price_per_unit) as TotalRevenue
FROM orderdetails
GROUP BY product_id
HAVING AVG(quantity) = 2
ORDER BY TotalRevenue DESC;

/*
Q4: For each product category, calculate the unique number of customers purchasing from it. 
    This will help understand which categories have wider appeal across the customer base.
*/

select p.category, count(distinct o.customer_id) as unique_customers
from orders o
join orderdetails od
on o.order_id = od.order_id
join products p
on od.product_id = p.product_id
group by p.category
order by unique_customers desc;

/*
Q5: Analyze the month-on-month percentage change in total sales to identify growth trends.
*/

WITH CTE_monthly_totalsales as
(
    select DATE_FORMAT(order_date, '%Y-%m') as Month, SUM(total_amount) as TotalSales
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
CTE_previous_sales as
(
    SELECT *, LAG(TotalSales) OVER(ORDER BY Month) as previous_sales_amount
    FROM CTE_monthly_totalsales
)
SELECT Month, TotalSales, ROUND(((TotalSales - previous_sales_amount)/previous_sales_amount)*100,2) as PercentChange FROM CTE_previous_sales;

/*
Q6: Examine how the average order value changes month-on-month. Insights can guide pricing and promotional strategies to enhance order value.
*/

WITH CTE_monthly_avgsales as
(
    select DATE_FORMAT(order_date, '%Y-%m') as Month, ROUND(AVG(total_amount),2) as AvgOrderValue
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
CTE_previous_avgsales as
(
    SELECT *, LAG(AvgOrderValue) OVER(ORDER BY Month) as previous_month
    FROM CTE_monthly_avgsales
)
SELECT Month, AvgOrderValue, ROUND((AvgOrderValue - previous_month),2) as ChangeInValue 
FROM CTE_previous_avgsales
ORDER BY ChangeInValue DESC;

/*
Q7: Based on sales data, identify products with the fastest turnover rates, suggesting high demand and the need for frequent restocking.
*/

select product_id, count(order_id) as SalesFrequency
FROM orderdetails
GROUP BY product_id
ORDER BY SalesFrequency DESC
LIMIT 5;

/*
Q8: List products purchased by less than 40% of the customer base, indicating potential mismatches between inventory and customer interest.
*/

-- Total Customers
select * from customers; -- 100 customers
-- 40% of the customer base
select 100 *0.4; -- 40 customers

-- List products purchased by less than 40% of the customer base (i.e) list products purchased by less than 40 customers

select p.product_id, p.name, count(distinct o.customer_id) as UniqueCustomerCount
from orders o
join customers c
on o.customer_id = c.customer_id
join orderdetails od
on o.order_id = od.order_id
join products p
on od.product_id = p.product_id
GROUP BY p.product_id, p.name
HAVING count(distinct o.customer_id) < 40;

/*
Q9: Evaluate the month-on-month growth rate in the customer base to understand the effectiveness of marketing campaigns and market expansion efforts.
*/

WITH CTE_FirstPurchases as
(
	SELECT customer_id, MIN(order_date) as FirstPurchaseDate
	FROM orders
	GROUP BY customer_id
)
SELECT DATE_FORMAT(FirstPurchaseDate, '%Y-%m') as FirstPurchaseMonth,
COUNT(customer_id) as TotalNewCustomers
FROM CTE_FirstPurchases
GROUP BY DATE_FORMAT(FirstPurchaseDate, '%Y-%m')
ORDER BY FirstPurchaseMonth;

/*
Q10: Identify the months with the highest sales volume, aiding in planning for stock levels, marketing efforts, and staffing in anticipation of peak demand periods.
*/

select 
DATE_FORMAT(order_date, '%Y-%m') as Month,
SUM(total_amount) as TotalSales
FROM Orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY TotalSales DESC
LIMIT 3;





