CREATE DATABASE zippto_night_owl_clean;

USE zippto_night_owl_clean;
-- import tales into database
-- Check row counts:
SELECT 'fact_orders' AS table_name,
       COUNT(*) AS total_rows
FROM fact_orders

UNION ALL

SELECT 'dim_customers',
       COUNT(*)
FROM dim_customers

UNION ALL

SELECT 'dim_stores',
       COUNT(*)
FROM dim_stores

UNION ALL

SELECT 'dim_riders',
       COUNT(*)
FROM dim_riders

UNION ALL

SELECT 'fact_experiment_assignment',
       COUNT(*)
FROM fact_experiment_assignment;



-- Check the main order fact:

SELECT *
FROM fact_orders
LIMIT 10;

-- Check the date range:

SELECT
    MIN(created_at_ist) AS first_order,
    MAX(created_at_ist) AS last_order
FROM fact_orders;

-- Check duplicate order IDs:

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM fact_orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Create analysis-ready SQL views To avoid repeating the same conditions in all 12 queries, create a reusable view.
-- View 1: Clean delivered orders

CREATE OR REPLACE VIEW vw_clean_orders AS

SELECT *
FROM fact_orders
WHERE status = 'DELIVERED'
  AND is_test = 0;
  
  -- View 2: Since-launch orders
  
  CREATE OR REPLACE VIEW vw_launch_orders AS

SELECT *
FROM vw_clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00';

-- View 3: Night and day classification

CREATE OR REPLACE VIEW vw_night_day_orders AS

SELECT
    *,

    CASE
        WHEN HOUR(created_at_ist) >= 0
         AND HOUR(created_at_ist) < 4
        THEN 'Night'
        ELSE 'Day'
    END AS order_period

FROM vw_launch_orders;

--  Answer the 12 business questions using SQL
-- Q1. How many delivered orders are there after cleaning?

SELECT
    COUNT(DISTINCT order_id) AS total_delivered_orders
FROM vw_clean_orders;

-- Q2. What is net GMV by city since launch? Rank the cities.
-- Business objective: Identify which cities generate the highest GMV after accounting for refunds.

SELECT
    city,

    SUM(gmv) AS total_gmv,

    SUM(refund_gmv) AS total_refunded_gmv,

    SUM(gmv) - SUM(refund_gmv) AS net_gmv,

    DENSE_RANK() OVER (
        ORDER BY SUM(gmv) - SUM(refund_gmv) DESC
    ) AS city_rank

FROM vw_launch_orders

GROUP BY city

ORDER BY net_gmv DESC;


-- Q3. What share of orders since launch are night orders?
-- Business objective: Measure the adoption of night delivery.

SELECT

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_period = 'Night'
            THEN 1 ELSE 0
        END
    ) AS total_night_orders,

    SUM(
        CASE
            WHEN order_period = 'Day'
            THEN 1 ELSE 0
        END
    ) AS total_day_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN order_period = 'Night'
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS night_order_share_pct

FROM vw_night_day_orders;

-- Q4. What is the average order value of night orders and day orders?
-- Business objective: Compare average customer basket value between night and day.

SELECT

    order_period,

    COUNT(*) AS total_orders,

    ROUND(SUM(gmv), 2) AS total_gmv,

    ROUND(AVG(gmv), 2) AS average_order_value

FROM vw_night_day_orders

GROUP BY order_period

ORDER BY order_period;

-- Q5. What is the on-time percentage for night and day orders?
-- Business objective: Compare delivery service quality.

SELECT

    order_period,

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN delivered_minutes <= promised_minutes
            THEN 1 ELSE 0
        END
    ) AS on_time_orders,

    SUM(
        CASE
            WHEN delivered_minutes > promised_minutes
            THEN 1 ELSE 0
        END
    ) AS late_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_percentage

FROM vw_night_day_orders

GROUP BY order_period;

-- Q6. What is the contribution margin per order for night and day?
-- Business objective: Determine whether night delivery generates positive financial contribution.

WITH order_contribution AS (

    SELECT

        order_period,

        COUNT(*) AS total_orders,

        SUM(
            net_revenue
        ) AS total_net_revenue,

        SUM(
            rider_cost
        ) AS total_rider_cost,

        SUM(
            packaging_cost
        ) AS total_packaging_cost

    FROM vw_night_day_orders

    GROUP BY order_period
),

store_cost AS (

    SELECT

        SUM(store_night_cost) AS total_night_store_cost

    FROM fact_store_night_cost

    WHERE store_night_date >= '2026-09-28'

)

SELECT

    o.order_period,

    o.total_orders,

    ROUND(o.total_net_revenue, 2)
        AS net_revenue,

    ROUND(o.total_rider_cost, 2)
        AS rider_cost,

    ROUND(o.total_packaging_cost, 2)
        AS packaging_cost,

    ROUND(
        CASE
            WHEN o.order_period = 'Night'
            THEN COALESCE(s.total_night_store_cost, 0)
            ELSE 0
        END,
        2
    ) AS night_store_cost,

    ROUND(

        o.total_net_revenue
        - o.total_rider_cost
        - o.total_packaging_cost
        - CASE
            WHEN o.order_period = 'Night'
            THEN COALESCE(s.total_night_store_cost, 0)
            ELSE 0
          END,

        2

    ) AS total_contribution,

    ROUND(

        (
            o.total_net_revenue
            - o.total_rider_cost
            - o.total_packaging_cost
            - CASE
                WHEN o.order_period = 'Night'
                THEN COALESCE(s.total_night_store_cost, 0)
                ELSE 0
              END
        ) / NULLIF(o.total_orders, 0),

        2

    ) AS contribution_per_order

FROM order_contribution o

CROSS JOIN store_cost s

ORDER BY o.order_period;

-- Q7. Which city has the most negative contribution margin per night order?
-- Business objective: Identify the city where night delivery is financially weakest.

WITH city_night_orders AS (

    SELECT

        city,

        COUNT(*) AS night_orders,

        SUM(net_revenue) AS total_net_revenue,

        SUM(rider_cost) AS total_rider_cost,

        SUM(packaging_cost) AS total_packaging_cost

    FROM vw_night_day_orders

    WHERE order_period = 'Night'

    GROUP BY city
),

city_store_cost AS (

    SELECT

        city,

        SUM(store_night_cost) AS total_store_cost

    FROM fact_store_night_cost

    WHERE store_night_date >= '2026-09-28'

    GROUP BY city
)

SELECT

    o.city,

    o.night_orders,

    ROUND(o.total_net_revenue, 2) AS net_revenue,

    ROUND(o.total_rider_cost, 2) AS rider_cost,

    ROUND(o.total_packaging_cost, 2) AS packaging_cost,

    ROUND(COALESCE(s.total_store_cost, 0), 2)
        AS night_store_cost,

    ROUND(

        (
            o.total_net_revenue
            - o.total_rider_cost
            - o.total_packaging_cost
            - COALESCE(s.total_store_cost, 0)
        ) / NULLIF(o.night_orders, 0),

        2

    ) AS contribution_per_night_order

FROM city_night_orders o

LEFT JOIN city_store_cost s
    ON o.city = s.city

ORDER BY contribution_per_night_order ASC;

-- Q8. What is the night repeat rate?
-- Business objective: Find the percentage of night customers who placed at least two night orders since launch.

WITH customer_night_orders AS (

    SELECT

        customer_id,

        COUNT(DISTINCT order_id) AS total_night_orders

    FROM vw_night_day_orders

    WHERE order_period = 'Night'

    GROUP BY customer_id
)

SELECT

    COUNT(*) AS total_night_customers,

    SUM(
        CASE
            WHEN total_night_orders >= 2
            THEN 1 ELSE 0
        END
    ) AS repeat_night_customers,

    SUM(
        CASE
            WHEN total_night_orders = 1
            THEN 1 ELSE 0
        END
    ) AS one_time_night_customers,

    ROUND(

        100.0 * SUM(
            CASE
                WHEN total_night_orders >= 2
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),

        2

    ) AS night_repeat_rate_pct

FROM customer_night_orders;

-- Q9. What is the refund rate for night and day orders?
-- Business objective: Determine whether night-time delivery has higher refund exposure.

SELECT

    order_period,

    COUNT(*) AS total_orders,

    ROUND(SUM(gmv), 2) AS total_gmv,

    ROUND(SUM(refund_gmv), 2) AS refunded_gmv,

    ROUND(

        100.0 * SUM(refund_gmv)
        / NULLIF(SUM(gmv), 0),

        2

    ) AS refund_rate_pct

FROM vw_night_day_orders

GROUP BY order_period;

-- Q10. How many duplicate order rows did you remove?
-- Business objective: Quantify the duplicate records identified during data cleaning.

SELECT

    validation,

    result AS duplicate_rows_removed

FROM data_quality_report

WHERE validation = 'Exact duplicate rows removed';

-- Alternatively, if you retained the original raw table in MySQL:

SELECT

    COUNT(*) AS raw_order_rows,

    COUNT(DISTINCT order_id) AS unique_order_ids

FROM raw_orders;

-- Q11. How many raw rows have timestamps stamped in UTC?
-- Business objective: Quantify how many timestamps needed UTC-to-IST conversion.

SELECT

    COUNT(*) AS utc_timestamp_rows

FROM raw_orders

WHERE created_at LIKE '%Z';

-- If your UTC identification also includes explicit +00:00 timestamps:

SELECT

    COUNT(*) AS utc_timestamp_rows

FROM raw_orders

WHERE created_at REGEXP '(Z|\\+00:00|\\+0000)$';

-- Q12. Experiment: Night orders per assigned user and percentage lift
-- Business objective: Evaluate whether free delivery increases night-time order adoption.

WITH user_night_orders AS (

    SELECT

        a.customer_id,

        a.experiment_group,

        COUNT(o.order_id) AS night_orders

    FROM fact_experiment_assignment a

    LEFT JOIN vw_night_day_orders o

        ON a.customer_id = o.customer_id

        AND o.order_period = 'Night'

        AND o.created_at_ist >= '2026-09-28 00:00:00'

        AND o.created_at_ist >= a.assigned_at

    GROUP BY

        a.customer_id,

        a.experiment_group
),

group_analysis AS (

    SELECT

        experiment_group,

        COUNT(*) AS assigned_users,

        SUM(night_orders) AS total_night_orders,

        ROUND(

            SUM(night_orders)
            / NULLIF(COUNT(*), 0),

            4

        ) AS night_orders_per_user

    FROM user_night_orders

    GROUP BY experiment_group
)

SELECT

    experiment_group,

    assigned_users,

    total_night_orders,

    night_orders_per_user

FROM group_analysis;