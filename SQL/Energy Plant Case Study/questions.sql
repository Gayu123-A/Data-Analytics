/*
Q1:
Write a query to list the top 5 production plants with the highest average carbon emissions per unit of energy produced (in kg/kWh). 
Include the plant name, location, and average carbon emissions per kWh.
*/

select  prod.plant_name, prod.location, (SUM(ep.carbon_emission_kg)/ SUM(ep.amount_kwh)) as avg_carbon_emission_per_kwh
from energy_production ep
join production_plants prod
on ep.production_plant_id = prod.plant_id
group by prod.plant_name, prod.location
order by avg_carbon_emission_per_kwh desc 
limit 5;

/*
Q2:
Write a query to list the top 3 sustainability initiatives based on the total energy savings achieved. 
Include the initiative name, start date, end date, and total energy savings. 
The resulting table should be in descending order for the total energy savings column.
*/

select initiative_name, start_date, end_date, SUM(energy_savings_kwh) as energy_savings_kwh
from sustainability_initiatives
group by initiative_name, start_date, end_date
order by energy_savings_kwh desc
limit 3;

/*
Q3:
Write a query to list all energy production records along with a new column that shows the total energy production amount for each energy_type. 
The resulting table should contain production ID, production plant ID, the date of production, energy type, amount of production and 
the total amount according to the energy type.
*/

SELECT production_id, production_plant_id, date, energy_type, amount_kwh, 
SUM(amount_kwh) OVER(PARTITION BY energy_type) as total_energy_by_type
from energy_production;

/*
Q4:
Write a SQL query that lists all energy production records and includes a new column for ranking the production amount within each energy type. 
The rank should be calculated such that it reflects the relative position of each production record within its respective energy type, 
based on the production amount. The resulting output should contain the Production ID, Production Plant ID, Date, Type of Energy, Amount_kwh and 
the calculated Ranking as shown in the output.
*/

SELECT production_id, production_plant_id, date, energy_type, amount_kwh, 
RANK() OVER(PARTITION BY energy_type ORDER BY amount_kwh DESC) as rank_within_type
from energy_production;

/*
Q5:
Write a query to list all energy consumption records while also providing a new column that displays the cumulative energy consumption for each customer 
over time. The cumulative consumption should be calculated in a way that adds up the energy consumed by each customer up to each record, based on the date 
of consumption. The resulting table should contain consumption ID, customer ID, date of consumption, energy type, amount consumed by the customer, and the 
cumulative consumption.
*/

select consumption_id, customer_id, date, energy_type, amount_kwh,
SUM(amount_kwh) OVER(PARTITION BY customer_id ORDER BY date) as cumulative_consumption
FROM energy_consumption;

/*
Q6:
Write a query to list the monthly energy production amounts for each plant along with the previous month's production amount and the next month's production 
amount using the LAG() and LEAD() functions. Include columns for the plant ID, month, current month's production amount, previous month's production amount, 
and next month's production amount.
*/

WITH CTE_current_month_production as
(
    select production_plant_id, DATE_FORMAT(date, '%Y-%m-01') as month,
    SUM(amount_kwh) as current_month_production
    from energy_production 
    group by production_plant_id, DATE_FORMAT(date, '%Y-%m-01')
    order by production_plant_id
)
select *,
LAG(current_month_production) OVER(PARTITION BY production_plant_id) as previous_month_production,
LEAD(current_month_production) OVER(PARTITION BY production_plant_id) as next_month_production
FROM CTE_current_month_production;

/*
Q7:
Write a query to list the production plant ID, energy type, date, and amount of the top 3 highest energy production records for each energy type. 
Ensure that you assign a unique rank to each record within its energy type category. 
The resulting table should contain the production plant ID, energy type, date of the production and the amount that the plant has produced. 
The output table should be in ascending order for energy type and the ranking.
*/

WITH CTE_top_3_records as
(
    SELECT production_plant_id, energy_type, date, amount_kwh,
    ROW_NUMBER() OVER(PARTITION BY energy_type ORDER BY amount_kwh DESC) as rnk
    from energy_production
    order by energy_type, rnk
)
SELECT production_plant_id, energy_type, date, amount_kwh
FROM CTE_top_3_records
where rnk <= 3;

/*
Q8:
Write a query to rank the production plants based on their average monthly energy production. 
Include columns for plant ID, month, average monthly production, and rank. 
Ensure that your query accurately calculates the average monthly production for each plant and assigns ranks that reflect the plants' performance 
in terms of energy production consistency. The resulting table should be in ascending order for the month and the ranking column.
*/

WITH CTE_avg_monthly_prod_data as
(
    SELECT production_plant_id, DATE_FORMAT(date, '%Y-%m') as month,
    AVG(amount_kwh) as avg_monthly_production
    FROM energy_production
    group by production_plant_id, DATE_FORMAT(date, '%Y-%m')
)
SELECT *, RANK() OVER(PARTITION BY month ORDER BY avg_monthly_production DESC) as ranking
FROM CTE_avg_monthly_prod_data
order by month, ranking;

/*
Q9:
Write a query to rank the sustainability initiatives based on their total energy savings. 
The query should include columns for the initiative name, start date, end date, total energy savings, and their rank based on these savings.
*/

WITH CTE_total_energy_savings as 
(
select initiative_name, start_date, end_date, SUM(energy_savings_kwh) as energy_savings_kwh
from sustainability_initiatives
group by initiative_name, start_date, end_date
)
SELECT *, RANK() OVER(ORDER BY energy_savings_kwh DESC) as initiative_rank
FROM CTE_total_energy_savings;

/*
Q10:
Write a query to list the monthly energy production amounts for each plant along with the previous month's production amount and 
the next month's production amount. Include columns for the plant ID, month, current month's production amount, previous month's production amount, and 
next month's production amount. The resulting table should be order in ascending order for the production_plant_id and the month column.
*/

WITH CTE_current_month_production AS (
    SELECT
        production_plant_id,
        DATE_FORMAT(date, '%Y-%m') AS month,
        SUM(amount_kwh) AS current_month_production
    FROM
        energy_production
    GROUP BY
        production_plant_id,
        DATE_FORMAT(date, '%Y-%m')
)
SELECT
    production_plant_id,
    month,
    current_month_production,
    LAG(current_month_production) OVER (
        PARTITION BY production_plant_id ORDER BY month
    ) AS previous_month_production,
    LEAD(current_month_production) OVER (
        PARTITION BY production_plant_id ORDER BY month
    ) AS next_month_production
FROM
    CTE_current_month_production
ORDER BY
    production_plant_id,
    month;
    
/*
Q11:
The energy_consumption table contains data on energy usage, including multiple entries per day and across different energy types (e.g., gas, electricity). 
Your task is to write a SQL query that will list each customer's ID along with their first and last total daily consumption values in 2023. 
Return the resulting table in ascending order by customer ID.
*/

select 
distinct customer_id, 
ROUND(FIRST_VALUE(amount_kwh) OVER(PARTITION BY customer_id ORDER BY date),2) as first_consumption,
ROUND(LAST_VALUE(amount_kwh) OVER(PARTITION BY customer_id ORDER BY date ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING),2) as last_consumption
from energy_consumption
where date >= '2023-01-01' AND date < '2024-01-01'
order by customer_id;

/*
Q12:
Write a query to list each customer's total energy consumption and their average monthly consumption. 
The output table should contain the customer_id, name, total consumption, and average monthly energy consumption. 
The resulting table should be ordered in ascending order for the customer ID column.
*/

WITH cte_monthly_consumption as 
(
    select ec.customer_id, cus.name, DATE_FORMAT(ec.date,'%Y-%m') as month , SUM(amount_kwh) as monthy_consumption
    from energy_consumption as ec
    join customers cus
    on ec.customer_id = cus.customer_id
    GROUP BY ec.customer_id, cus.name, DATE_FORMAT(ec.date,'%Y-%m')
)
SELECT distinct customer_id, name, ROUND(SUM(monthy_consumption) OVER(PARTITION BY customer_id),2) as total_consumption,
ROUND(AVG(monthy_consumption) OVER(PARTITION BY customer_id),2) as avg_monthy_consumption
FROM cte_monthly_consumption
order by customer_id;

/*
Q13:
Your task is to create a detailed SQL query that analyzes carbon emission data across all production plants. 
This query should utilize the energy_production and production_plants tables to calculate both the average and total carbon emissions for each plant. 
The final output should list each production plant's ID, name, average carbon emissions, and total carbon emissions, ordered by the plant ID for easy reference.
*/

WITH cte_carbon_emission_data as 
(
    select ep.production_plant_id, prod.plant_name,
    ROUND(AVG(ep.carbon_emission_kg),2) as avg_emissions,
    ROUND(SUM(ep.carbon_emission_kg),2) as total_emissions
    from energy_production as ep
    join production_plants prod
    on ep.production_plant_id = prod.plant_id
    GROUP BY ep.production_plant_id, prod.plant_name
)
SELECT *
FROM cte_carbon_emission_data
order by production_plant_id;

/*
Q14:
Write a query to list each initiative's total energy savings and the average monthly energy savings. 
The final output should present the initiative ID, name, total savings, and average monthly savings, ordered by initiative ID.
*/

WITH CTE_initiatives_data as
(
select initiative_id, initiative_name, MIN(start_date) as st, MAX(end_date) as et, SUM(energy_savings_kwh) as total_savings
from sustainability_initiatives
group by initiative_id, initiative_name
)
SELECT initiative_id, initiative_name, total_savings,
ROUND((total_savings/TIMESTAMPDIFF(MONTH, st, et)),2) as avg_monthly_savings
FROM CTE_initiatives_data;










