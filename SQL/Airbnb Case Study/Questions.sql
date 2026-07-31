use airbnb;

/*
Q1:
Which of the following are true?

Statements:
1. A user can have multiple device type.
2. Windows users spend more time than Mac and Iphone users combined.
3. ‘view’ is the most common action type.
*/

select user_id, GROUP_CONCAT(distinct device_type) as device_types
from sessions_data
group by user_id;

select device_type, SUM(secs_elapsed) 
from sessions_data 
group by device_type 
order by SUM(secs_elapsed) desc;

select action_type, COUNT(*) 
from sessions_data 
group by action_type 
order by COUNT(*) desc;

/*
Q2:
Which of the following are true about users and sessions data?

Statements:
1. There are multiple entries of 'id' column in users data.
2. All the entries of 'id' in users has an entry in 'user_id' in sessions_data.
3. The number of IPhone users are 252.
4. The number of males are greater than number of females in users data.
*/
select id, count(id)
from users
group by id
having count(id) > 1;

-- This query proves that 1614 users have NO session data.
select u.id, s.user_id
from users u
left join sessions_data s
on u.id = s.user_id
where s.user_id IS NULL;

select count(id) 
from users 
where first_device_type = 'iPhone';

select gender, count(id) 
from users
group by gender;

/*
Q3:
Using the users data table, determine which country_destination appears most frequently. 
Identify and report the country code that occurs the highest number of times in the country_destination column.

NOTE:
The country_destination column has ‘NDF’ entries which implies Not Defined. The output should not contain the countries as Not Defined.
*/

SELECT country_destination, COUNT(id) as frequency
from users
where country_destination != 'NDF'
group by country_destination
order by frequency desc;

/*
Q4:
Using the user data table, identify the most frequently used signup method among users categorized as female who have made a booking. 
Determine which signup method has the highest count for this group.
*/

SELECT signup_method, COUNT(id) as frequency
from users
where country_destination != 'NDF' AND gender = 'female'
group by signup_method
order by frequency desc;

/*
Q5:
Identify the top 5 most active users who have spent more than 10,000 seconds on at least one session. 
'Most active' is defined as having the highest number of sessions. 
This will help you analyze user session data to find a potential correlation between session duration and user activity.
*/

select user_id, COUNT(user_id) as sessions_count, SUM(secs_elapsed) as total_secs_spend
from sessions_data
GROUP BY user_id
having SUM(secs_elapsed) > 10000 and COUNT(user_id) >= 1
order by sessions_count desc
limit 5;

/*
Q6:
Using the Users data table, determine the most frequently used signup method for each Gender category, considering only users who have made a booking 
(as indicated by a non-null value in the Date_first_booking column).

Hints:
Include all gender values (including null and other). 
Count bookings only where the country is defined and Date_first_booking is not null.
*/
select gender, signup_method, count(id) as frequency
from users
where date_first_booking <> '' and country_destination <> 'NDF'
group by gender, signup_method
order by frequency desc;

/*
Q7:
Determine the average age of users by destination country, considering only those with a booking and available age data. 
Sort the results from the youngest to the oldest users.

This will help you understand the destination country preferences for different age of users.
*/

select country_destination, AVG(age) as avg_age
from users
where country_destination <> 'NDF' and age IS NOT NULL
group by country_destination
order by avg_age;

/*
Q8:
Identify the anomalies in the age column, specifically the unusually large values. Determine the number of records where the age is greater than 100.
*/
select count(*) from users where age > 100;

/*
Q9:
We want to analyze how user sessions impact bookings. 
Write a query to find users with fewer than 5 sessions who made a booking to the destination "US". 
Sort the results by the number of sessions in descending order.
*/

select u.id, count(*) as sessions_cnt
from users u
join sessions_data s
on u.id = s.user_id
where u.country_destination = 'US'
group by u.id
having count(*) < 5
order by sessions_cnt desc;

/*
Q10:
We want to analyze the activity of organic users, defined as those with "direct" listed as their affiliate provider. 
Specifically, we are interested in the total number of clicks made by these users. 
Please write a query to calculate the total clicks made by organic users.
*/

select count(s.user_id) as clicks_cnt
from users u
join sessions_data s
on u.id = s.user_id
where u.affiliate_provider = 'direct' and s.action_type = 'click';

/*
Q11:
Write a SQL query to identify the top 5 most common actions performed by users who made a booking (i.e., country_destination is not 'NDF') and
 the devices they use for these actions.

Identify the top 5 most common actions performed by users who made a booking and the devices they use for these actions.
*/

select s.action, s.device_type, COUNT(*) as action_count
from users u
inner join sessions_data s
ON u.id = s.user_id
where u.country_destination != 'NDF'
GROUP BY s.action, s.device_type
ORDER BY action_count DESC
LIMIT 5;

/*
Q12:
Write a SQL query to determine the average time spent on actions by users who have made a booking (i.e., country_destination is not 'NDF'), 
across action type and device type. Sort the results by average time spent in descending order.
*/

select s.action_type, s.device_type, AVG(secs_elapsed) as avg_time_spent
from users u
inner join sessions_data s
ON u.id = s.user_id
where u.country_destination != 'NDF'
GROUP BY s.action_type, s.device_type
ORDER BY avg_time_spent DESC;

/*
Q13:
Write a SQL query to find the most frequent combinations of two actions (performed by the same user on Windows Desktop devices) where the most time is spent, 
for users who have made a booking (i.e., countrydestination is not 'NDF'). 
Consider the top 10 combinations from the resulting table ordered by totaltime_spent in descending order which will be considered as most frequent.
*/

select s1.action as first_action, s2.action as second_action, COUNT(*) as action_pair_count, SUM(s1.secs_elapsed + s2.secs_elapsed) as total_time_spent
from users u
join sessions_data s1
on u.id = s1.user_id
join sessions_data s2
on u.id = s2.user_id
where s1.device_type = 'Windows Desktop' AND s2.device_type = 'Windows Desktop' AND u.country_destination != 'NDF'
AND s1.action < s2.action AND s1.action != '' AND s2.action != ''
GROUP BY s1.action, s2.action
ORDER BY total_time_spent DESC
LIMIT 10;

/*
Q14:
Write an SQL query to find the number of bookings and the conversion rate for each first affiliate channel. 
Consider a booking as made if country_destination is not 'NDF'.

To calculate the conversion rates, use the following formula and round off the values up to 4 decimal places:
Total Bookings / Total Users * 100
*/

select first_affiliate_tracked as affiliate_channel, COUNT(id) as total_users,
COUNT(
    case
        when country_destination != 'NDF' then TRUE
    end
) as bookings,
(
    COUNT(
    case
        when country_destination != 'NDF' then TRUE
    end
)/
COUNT(id)
) * 100 as conversion_rate
from users
GROUP BY first_affiliate_tracked
ORDER BY conversion_rate DESC;

/*
Q15:
Write a SQL query to calculate the conversion rate for each combination of affiliate provider and signup method. 
Consider a booking as made if country_destination is not 'NDF'.
*/

select affiliate_provider, signup_method,
count(id) as total_users,
count(
    case
        when country_destination != 'NDF' THEN date_first_booking
    end
) as bookings,
(
    count(
        case
            when country_destination != 'NDF' THEN date_first_booking
        end
    )/count(id)
) * 100 as conversion_rate
from users
GROUP BY affiliate_provider, signup_method
ORDER BY conversion_rate DESC;

/*
Q16:
Write a SQL query to assess the effectiveness of different marketing channels by calculating the conversion rate for each affiliate channel. 
Consider a booking as made if country_destination is not 'NDF'.
*/

select affiliate_channel, COUNT(id) as total_users,
COUNT(
    case
        when country_destination != 'NDF' then TRUE
    end
) as bookings,
(
   COUNT(
    case
        when country_destination != 'NDF' then TRUE
    end
)/ COUNT(id)
)* 100 as conversion_rate
from users
group by affiliate_channel
order by conversion_rate desc;

