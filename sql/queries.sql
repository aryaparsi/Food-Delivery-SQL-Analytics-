-- Q.1
-- Write a query to find the top 3 most frequently ordered dishes by customer called "Onveer Pandit" in the last 1 year.

SELECT
    customer_name,
    dishes,
    total_orders
FROM
	(SELECT
        c.customer_id,
        c.customer_name,
        o.order_item AS dishes,
        COUNT(*) AS total_orders,
        DENSE_RANK() OVER (
            ORDER BY COUNT(*) DESC
        ) AS `rank`
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_date >= CURRENT_DATE - INTERVAL 1 YEAR
      AND c.customer_name = 'Onveer Pandit'
    GROUP BY
        c.customer_id,
        c.customer_name,
        o.order_item
    ORDER BY total_orders DESC
) AS t1
WHERE `rank` <= 3;

-- Q.2
-- Identify the time slots during which the most orders are placed, based on 2-hour intervals.

SELECT
    CASE
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 0 AND 1 THEN '00:00 - 02:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 2 AND 3 THEN '02:00 - 04:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 4 AND 5 THEN '04:00 - 06:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 6 AND 7 THEN '06:00 - 08:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 8 AND 9 THEN '08:00 - 10:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 10 AND 11 THEN '10:00 - 12:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 12 AND 13 THEN '12:00 - 14:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 14 AND 15 THEN '14:00 - 16:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 16 AND 17 THEN '16:00 - 18:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 18 AND 19 THEN '18:00 - 20:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 20 AND 21 THEN '20:00 - 22:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 22 AND 23 THEN '22:00 - 00:00'
    END AS time_slot,
    COUNT(order_id) AS order_count
FROM orders
GROUP BY time_slot
ORDER BY order_count DESC;

SELECT
    FLOOR(HOUR(order_time) / 2) * 2 AS start_time,
    FLOOR(HOUR(order_time) / 2) * 2 + 2 AS end_time,
    COUNT(*) AS total_orders
FROM orders
GROUP BY
    start_time,
    end_time
ORDER BY total_orders DESC;



-- Q.3 Order Value Analysis
-- Question: Find the average order value per customer who has placed more than 750 orders.
-- Return customer_name and AOV (average order value).

SELECT
    c.customer_name,
    AVG(o.total_amount) AS aov
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING COUNT(o.order_id) > 20
ORDER BY aov DESC;



-- Q.4 High-Value Customers
-- Question: List the customers who have spent more than 100K in total on food orders.
-- Return customer_name and customer_id.

SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.total_amount) AS total_spent
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING SUM(o.total_amount) > 100000
ORDER BY total_spent DESC;

-- Q. 5 Rank restaurants within each city by their total revenue

SELECT
    r.city,
    r.restaurant_name,
    SUM(o.total_amount) AS revenue,
    RANK() OVER (
        PARTITION BY r.city
        ORDER BY SUM(o.total_amount) DESC
    ) AS `rank`
FROM orders AS o
JOIN restaurants AS r
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.city, r.restaurant_name
ORDER BY r.city, revenue DESC;

-- Q. 6 Find the highest-revenue restaurant in each city,
-- then rank those top restaurants globally by revenue.

WITH ranked_restaurants AS (
    SELECT
        r.city,
        r.restaurant_name,
        SUM(o.total_amount) AS revenue,
        RANK() OVER (
            PARTITION BY r.city
            ORDER BY SUM(o.total_amount) DESC
        ) AS `rank`
    FROM orders AS o
    JOIN restaurants AS r
        ON r.restaurant_id = o.restaurant_id
    GROUP BY r.city, r.restaurant_name
)

SELECT
    city,
    restaurant_name,
    revenue,
    RANK() OVER(ORDER BY revenue DESC) AS city_rank
FROM ranked_restaurants
WHERE `rank` <= 1
ORDER BY city_rank;

-- Q. 7 Most Popular Dish by City:
-- Identify the most popular dish in each city based on the number of orders.

-- Q. 7 Most Popular Dish by City:
-- Identify the most popular dish in each city based on the number of orders.

WITH dish_counts AS (
    SELECT
        r.city,
        o.order_item,
        COUNT(o.order_id) AS order_count,
        RANK() OVER (
            PARTITION BY r.city
            ORDER BY COUNT(*) DESC
        ) AS `rank`
    FROM orders AS o
    JOIN restaurants AS r
        ON r.restaurant_id = o.restaurant_id
    GROUP BY r.city, o.order_item
)

SELECT
    city,
    order_item,
    order_count
FROM dish_counts
WHERE `rank` = 1
ORDER BY city;

-- Q. 8 Customer Churn:
-- Find customers who haven't placed an order in 2024 but did place an order in 2023.

SELECT DISTINCT
    o.customer_id,
    (SELECT c.customer_name
     FROM customers AS c
     WHERE o.customer_id = c.customer_id) AS name
FROM orders AS o
WHERE YEAR(o.order_date) = 2023
  AND o.customer_id NOT IN (
      SELECT customer_id
      FROM orders
      WHERE YEAR(order_date) = 2024
  );
  

-- Q. 9 Cancellation Rate Comparison:
-- Calculate and compare the order cancellation rate for each restaurant
-- between the current year (2024) and the previous year (2023).

SELECT
    r.restaurant_name,

    ROUND(
        100 * SUM(o.order_status = 'Cancelled'
                  AND YEAR(o.order_date) = 2023)
        / SUM(YEAR(o.order_date) = 2023),
        2
    ) AS cancel_rate_2023,

    ROUND(
        100 * SUM(o.order_status = 'Cancelled'
                  AND YEAR(o.order_date) = 2024)
        / SUM(YEAR(o.order_date) = 2024),
        2
    ) AS cancel_rate_2024

FROM orders AS o
JOIN restaurants AS r
    ON o.restaurant_id = r.restaurant_id

WHERE YEAR(o.order_date) IN (2023, 2024)

GROUP BY r.restaurant_id, r.restaurant_name;
 
 
-- Q. 10 Rider Average Delivery Time:
-- Determine each rider's average delivery time for delivered orders.

SELECT
    r.rider_id,
    r.rider_name,
    SEC_TO_TIME(
        AVG(
            CASE
                WHEN d.delivery_time >= o.order_time
                THEN TIME_TO_SEC(
                    TIMEDIFF(d.delivery_time, o.order_time)
                )
                ELSE TIME_TO_SEC(
                    TIMEDIFF(
                        ADDTIME(d.delivery_time, '24:00:00'),
                        o.order_time
                    )
                )
            END
        )
    ) AS avg_delivery_time
FROM deliveries AS d
JOIN orders AS o
    ON d.order_id = o.order_id
JOIN riders AS r
    ON d.rider_id = r.rider_id
WHERE o.order_status = 'Delivered'
  AND d.delivery_status = 'Delivered'
GROUP BY r.rider_id, r.rider_name
ORDER BY avg_delivery_time;

-- Q. 11 Monthly Restaurant Growth Ratio:
-- Calculate each restaurant's monthly growth ratio based on the total number
-- of delivered orders.

WITH growth_ratio AS (
    SELECT
        o.restaurant_id,
        DATE_FORMAT(o.order_date, '%Y-%m') AS month,
        COUNT(o.order_id) AS cr_month_orders,

        LAG(COUNT(o.order_id), 1) OVER (
            PARTITION BY o.restaurant_id
            ORDER BY DATE_FORMAT(o.order_date, '%Y-%m')
        ) AS prev_month_orders

    FROM orders AS o
    JOIN deliveries AS d
        ON o.order_id = d.order_id

    WHERE d.delivery_status = 'Delivered'

    GROUP BY
        o.restaurant_id,
        DATE_FORMAT(o.order_date, '%Y-%m')

    ORDER BY
        o.restaurant_id,
        month
)

SELECT
    restaurant_id,
    month,
    prev_month_orders,
    cr_month_orders,
    ROUND(
        (cr_month_orders - prev_month_orders)
        / NULLIF(prev_month_orders, 0) * 100,
        2
    ) AS growth_ratio
FROM growth_ratio
ORDER BY restaurant_id, month;

-- Q. 12 Customer Segmentation:
-- Segment customers into 'Gold' or 'Silver' based on their total spending.
-- Customers whose total spending is above the average customer spending
-- are classified as 'Gold'; otherwise, they are classified as 'Silver'.
-- Determine the total number of customers, total orders, and total revenue
-- for each segment.

WITH customer_spending AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders,
        SUM(total_amount) AS total_spending
    FROM orders
    GROUP BY customer_id
),

average_spending AS (
    SELECT
        AVG(total_spending) AS avg_customer_spending
    FROM customer_spending
)

SELECT
    CASE
        WHEN cs.total_spending > a.avg_customer_spending
            THEN 'Gold'
        ELSE 'Silver'
    END AS customer_segment,
    COUNT(cs.customer_id) AS total_customers,
    SUM(cs.total_orders) AS total_orders,
    SUM(cs.total_spending) AS total_revenue
FROM customer_spending AS cs
CROSS JOIN average_spending AS a
GROUP BY customer_segment
ORDER BY customer_segment;

-- Q. 13 Rider Monthly Earnings:
-- Calculate each rider's total monthly earnings, assuming they earn 8% of the order amount.

SELECT
    d.rider_id,
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(o.total_amount) AS revenue,
    ROUND(SUM(o.total_amount) * 0.08, 2) AS riders_earning
FROM orders AS o
JOIN deliveries AS d
    ON o.order_id = d.order_id
WHERE o.order_status = 'Delivered'
  AND d.delivery_status = 'Delivered'
GROUP BY d.rider_id, DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY d.rider_id, month;

-- Q. 14 Rider Ratings Analysis:
-- Find the number of 5-star, 4-star, and 3-star ratings each rider has.
-- Riders receive ratings based on delivery time.
-- Below 20 minutes = 5 stars.
-- 20 to below 25 minutes = 4 stars.
-- 25 minutes and above = 3 stars.

SELECT
    rider_id,
    stars,
    COUNT(*) AS total_stars
FROM (
    SELECT
        rider_id,
        delivery_took_time,
        CASE
            WHEN delivery_took_time < 20 THEN '5 star'
            WHEN delivery_took_time >= 20
                 AND delivery_took_time < 25 THEN '4 star'
            ELSE '3 star'
        END AS stars
    FROM (
        SELECT
            o.order_id,
            o.order_time,
            d.delivery_time,

            CASE
                WHEN d.delivery_time >= o.order_time
                THEN TIME_TO_SEC(
                    TIMEDIFF(d.delivery_time, o.order_time)
                ) / 60

                ELSE TIME_TO_SEC(
                    TIMEDIFF(
                        ADDTIME(d.delivery_time, '24:00:00'),
                        o.order_time
                    )
                ) / 60
            END AS delivery_took_time,

            d.rider_id

        FROM orders AS o
        JOIN deliveries AS d
            ON o.order_id = d.order_id

        WHERE d.delivery_status = 'Delivered'
    ) AS t1
) AS t2

GROUP BY rider_id, stars
ORDER BY rider_id, stars;

-- Q. 15 Order Frequency by Day:
-- Analyze order frequency per day of the week and identify the peak day for each restaurant.

WITH daily_orders AS (
    SELECT
        o.restaurant_id,
        DAYNAME(o.order_date) AS day,
        COUNT(o.order_id) AS order_count
    FROM orders AS o
    JOIN deliveries AS d
        ON o.order_id = d.order_id
    WHERE d.delivery_status = 'Delivered'
    GROUP BY
        o.restaurant_id,
        DAYNAME(o.order_date)
),

ranked_days AS (
    SELECT
        restaurant_id,
        day,
        order_count,
        RANK() OVER (
            PARTITION BY restaurant_id
            ORDER BY order_count DESC
        ) AS `rank`
    FROM daily_orders
)

SELECT
    r.restaurant_name,
    rd.day,
    rd.order_count
FROM ranked_days AS rd
JOIN restaurants AS r
    ON rd.restaurant_id = r.restaurant_id
WHERE rd.`rank` = 1
ORDER BY r.restaurant_name;

-- Q. 16 Customer Lifetime Value (CLV):
-- Calculate the total revenue generated by each customer over all their orders.

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY lifetime_value DESC;
