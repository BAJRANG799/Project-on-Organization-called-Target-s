desc customers;
select * from orders;

-- 1. Check the structure & characteristics of the dataset.
desc customers;
desc geolocation;
desc order_items;
desc order_reviews;
desc orders;
desc payments;
desc products;
desc sellers;

SELECT 
    (SELECT COUNT(*) FROM customers) AS total_customer_rows,
    (SELECT COUNT(DISTINCT customer_unique_id) FROM customers) AS unique_customers,
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(*) FROM order_items) AS total_order_items,
    (SELECT COUNT(*) FROM payments) AS total_payment_rows,
    (SELECT COUNT(DISTINCT geolocation_state) FROM geolocation) AS total_state,
    (SELECT ROUND(AVG(review_score), 2) FROM order_reviews) AS avg_review_score,
    (SELECT COUNT(DISTINCT payment_type) FROM payments) AS total_payment_type,
    (SELECT COUNT(DISTINCT product_category) FROM products) AS total_product_category,
    (SELECT COUNT(DISTINCT seller_id) FROM sellers) AS total_sellers,
    (SELECT COUNT(DISTINCT seller_state) FROM sellers) AS total_sellers_state,
    (select count(distinct customer_state) from customers) as total_customers_state;

-- 2.Data type of all columns in the "customers" table.
desc customers;

-- 3.Get the time range between which the orders were placed.
WITH ordered_events AS (
    SELECT 
        order_purchase_timestamp,
        LAG(order_purchase_timestamp) OVER (
            ORDER BY order_purchase_timestamp ASC, order_id ASC
        ) AS prev_order_timestamp
    FROM orders
    WHERE order_purchase_timestamp IS NOT NULL
)
SELECT 
    ROUND(AVG(TIMESTAMPDIFF(SECOND, prev_order_timestamp, order_purchase_timestamp)), 2) AS avg_diff_seconds,
    ROUND(AVG(TIMESTAMPDIFF(SECOND, prev_order_timestamp, order_purchase_timestamp)) / 60.0, 2) AS avg_diff_minutes,
    MIN(TIMESTAMPDIFF(SECOND, prev_order_timestamp, order_purchase_timestamp)) AS min_diff_seconds,
    MAX(TIMESTAMPDIFF(SECOND, prev_order_timestamp, order_purchase_timestamp)) AS max_diff_seconds
FROM ordered_events
WHERE prev_order_timestamp IS NOT NULL;

-- 3.Count the cities & states of customers who ordered during the given period.

SELECT 
    COUNT(DISTINCT c.customer_city) AS unique_ordering_cities,
    COUNT(DISTINCT c.customer_state) AS unique_ordering_states
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_purchase_timestamp IS NOT NULL;

-- 4.Count the cities & states of customers who ordered during the given period.
select 
	count(distinct c.customer_state) as 'count of state',
    count(distinct c.customer_city) as 'count of city'
from customers as c join orders as o
on c.customer_id = o.customer_id
where order_purchase_timestamp is not null
;

-- 5.Identify trends in the number of orders placed over the years.

WITH yearly_orders AS (
    SELECT 
        YEAR(order_purchase_timestamp) AS ordered_year,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders
    WHERE order_purchase_timestamp IS NOT NULL
    GROUP BY YEAR(order_purchase_timestamp)
)
SELECT 
    ordered_year,
    total_orders,
    ROUND(total_orders * 100.0 / SUM(total_orders) OVER (), 2) AS order_share_pct,
    ROUND((total_orders - LAG(total_orders) OVER (ORDER BY ordered_year)) * 100.0 / NULLIF(LAG(total_orders) OVER (ORDER BY ordered_year), 0), 2) AS yoy_growth_pct
FROM yearly_orders
ORDER BY ordered_year;

-- 6.Detect any monthly seasonality in the number of orders.

select 
	date_format(order_purchase_timestamp,'%Y-%m') as 'month_year',
    year(order_purchase_timestamp) as 'order_year',
    month(order_purchase_timestamp) as 'order_month',
    count(distinct order_id) as total_orders
from orders 
where order_purchase_timestamp is not null
group by 
	month_year,
    order_year,
    order_month
order by 
	order_year desc;
    
-- 7. Determine the time of day when Brazilian customers mostly place orders (Dawn, Morning, Afternoon, or Night)
select 
	case 
		when hour(order_purchase_timestamp) between 0 and 5 then '00:00 - 05:59 (Down)'
        when hour(order_purchase_timestamp) between 5 and 11 then '05:00 - 11:59 (morning)'
        when hour(order_purchase_timestamp) between 12 and 18 then '12:00 - 17:59 (Afternoon)'
        else '18:00 - 29:59 (Night)' end as 'Order_time_range',
		count(*) as total_orders
from orders 
group  by Order_time_range 
order by total_orders;

-- 8. Month-on-month number of orders placed in each state.
select distinct
	c.customer_state,
	year(o.order_purchase_timestamp) as year_or_order,
	month(o.order_purchase_timestamp) as month_of_order,
    count(o.order_purchase_timestamp) as count_of_total_orders
from orders as o join customers as c
	on c.customer_id = o.customer_id
group by 
	c.customer_state ,
	year(o.order_purchase_timestamp),
    month(o.order_purchase_timestamp)
		
order by month_of_order desc;

-- 9. Distribution of customers across all states.

select 
	customer_state,
    count(distinct customer_unique_id) as unique_customers,
    round(
    count(distinct customer_unique_id) * 100.0/ sum(count(distinct(customer_unique_id))) over(),2) as customer_share
from customers
where customer_state is not null 
group by customer_state
order by unique_customers desc;

-- 10. Analyze money movement by looking at order prices, freight, and other factors.

select 
	count(distinct order_id) as 'total_orders_with_items',
    round(sum(price),2) as 'total_item_price',
    round( sum(freight_value),2) as 'total_freight_value',
    round(sum( price+freight_value),2) as 'price_and_freight_value',
    round( avg(price),2) as 'avg_price',
    round(avg(freight_value),2) as 'avg_freight_value',
    round(sum(freight_value)*100.0/ nullif(sum(price),0),2) as freight_pct_on_price
    from order_items;
    
    
-- 11. Calculate the percentage increase in the cost of orders from 2017 to 2018 (Jan-Aug).

WITH jan_aug_cost AS (
    SELECT 
        YEAR(o.order_purchase_timestamp) AS order_year,
        SUM(oi.price + oi.freight_value) AS total_order_cost,
        SUM(oi.price) AS total_item_price,
        SUM(oi.freight_value) AS total_freight_cost
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_purchase_timestamp IS NOT NULL
      AND MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
      AND YEAR(o.order_purchase_timestamp) IN (2017, 2018)
    GROUP BY YEAR(o.order_purchase_timestamp)
)
SELECT 
    ROUND(MAX(CASE WHEN order_year = 2017 THEN total_order_cost END), 2) AS cost_2017_jan_aug,
    ROUND(MAX(CASE WHEN order_year = 2018 THEN total_order_cost END), 2) AS cost_2018_jan_aug,
    ROUND(MAX(CASE WHEN order_year = 2018 THEN total_order_cost END) - MAX(CASE WHEN order_year = 2017 THEN total_order_cost END), 2) AS absolute_increase,
    
    ROUND(((MAX(CASE WHEN order_year = 2018 THEN total_order_cost END) - MAX(CASE WHEN order_year = 2017 THEN total_order_cost END))* 100.0) / 
    NULLIF(MAX(CASE WHEN order_year = 2017 THEN total_order_cost END), 0),2) AS pct_increase_2017_to_2018
FROM jan_aug_cost;

-- 12. Calculate the total & average value of order prices and freight for each state.

select distinct
	c.customer_state,
    round(sum(oi.price),2) as 'total_price',
    round(avg(oi.price),2) as 'avg_price',
    round(sum(oi.freight_value),2) as 'total_freight_value'
from customers as c join orders as o
	on c.customer_id=o.customer_id
	join order_items as oi
	on o.order_id = oi.order_id
group by c.customer_state
order by total_freight_value desc;

-- 13. Calculate the delivery time and the difference between estimated and actual delivery dates.
	
select 
	order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    datediff(order_delivered_customer_date,order_purchase_timestamp) as 'delivery_days',
    datediff(order_estimated_delivery_date,order_delivered_customer_date) as 'diff_of_estimated-and-actual',
	case 
		when  datediff(order_estimated_delivery_date,order_delivered_customer_date)>0 then 'earlier'
        when datediff(order_estimated_delivery_date,order_delivered_customer_date)=0 then 'on est_date'
        else 'delayed' end as 'delivery_status'
	from orders
    where order_delivered_customer_date is not null
			and  order_estimated_delivery_date is not null
	order by order_purchase_timestamp desc
    ;
    
    -- 14. Identify the top 5 states with the highest & lowest average freight values.
    
with state_freight as(
select	
	c.customer_state,
    round(avg(oi.freight_value),2) as avg_freight_value,
    rank() over(order by avg (oi.freight_value) desc) as rank_highest,
    rank() over(order by avg (oi.freight_value) asc) as rank_lowest
from customers as c join orders as o 
	on c.customer_id = o.customer_id
    join order_items as oi 
    on o.order_id = oi.order_id
where 
	c.customer_state is not null and
    oi.freight_value is not null
group by c.customer_state
) 
select 'highest 5' as 
	category, 
	customer_state,
    avg_freight_value,
    rank_highest as state_rank
	from state_freight 
    where rank_highest <=5
union all
	select 'lowest' as 
		category,
        customer_state,
        avg_freight_value,
        rank_lowest as state_rank
        from state_freight
        where rank_lowest <=5
        order by category, state_rank;
        
-- 15. Identify the top 5 states where delivery is faster than the estimated date
SELECT 
    c.customer_state,
    COUNT(o.order_id) AS delivered_orders,
    ROUND(AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_delivered_customer_date)), 2) AS avg_days_earlier_than_est
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND c.customer_state IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_days_earlier_than_est DESC
LIMIT 5;

-- 16. Month-on-month number of orders placed using different payment types
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month1,
    p.payment_type,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders AS o
JOIN payments AS p
    ON o.order_id = p.order_id
WHERE o.order_purchase_timestamp IS NOT NULL
  AND p.payment_type IS NOT NULL
GROUP BY year_month1, p.payment_type
ORDER BY year_month1, total_orders DESC;

-- 17. Number of orders based on payment installments.

select 
	p.payment_installments,
	count(o.order_id) as num_of_orders
from orders as o join payments as p
	on o.order_id = p.order_id
where 
	p.payment_installments is not null
group by p.payment_installments
order by payment_installments desc;

-- 18. Provide insights and recommendations based on the analysis.

    
		