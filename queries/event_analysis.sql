-- Event analysis

-- 1. How do one-day event sales compare to that month's daily average, by day of week?
SELECT event_totals.event_name, event_totals.event_day, event_totals.weekday,
       event_totals.event_sales, month_averages.month_average,
       event_totals.event_sales - month_averages.month_average AS difference
FROM (
    SELECT events.event_name, DATE(events.start_date) AS event_day, DAYNAME(events.start_date) AS weekday,
           SUM(sales.sale_quantity * products.prod_price) AS event_sales
    FROM events
    JOIN sales ON events.event_id = sales.event_id
    JOIN products ON sales.prod_code = products.prod_code
    WHERE DATE(events.start_date) = DATE(events.end_date)
    GROUP BY events.event_id, events.event_name, events.start_date
) AS event_totals
JOIN (
    SELECT YEAR(sale_date) AS sale_year, MONTH(sale_date) AS sale_month,
           ROUND(AVG(day_total), 2) AS month_average
    FROM (
        SELECT sales.sale_date, SUM(sales.sale_quantity * products.prod_price) AS day_total
        FROM sales
        JOIN products ON sales.prod_code = products.prod_code
        GROUP BY sales.sale_date
    ) AS daily_sales
    GROUP BY YEAR(sale_date), MONTH(sale_date)
) AS month_averages
  ON YEAR(event_totals.event_day) = month_averages.sale_year
 AND MONTH(event_totals.event_day) = month_averages.sale_month
ORDER BY event_totals.event_day;


-- 2. How do school events compare to community events?
SELECT CASE WHEN schools_events.event_id IS NOT NULL THEN 'School' ELSE 'Community' END AS event_type,
       COUNT(DISTINCT events.event_id) AS number_of_events,
       SUM(sales.sale_quantity * products.prod_price) AS total_sales,
       ROUND(SUM(sales.sale_quantity * products.prod_price) / COUNT(DISTINCT events.event_id), 2) AS average_per_event
FROM events
JOIN sales ON events.event_id = sales.event_id
JOIN products ON sales.prod_code = products.prod_code
LEFT JOIN schools_events ON events.event_id = schools_events.event_id
GROUP BY event_type;


-- 3. Which event made the most money?
SELECT events.event_name, DATE(events.start_date) AS event_day, events.city,
       SUM(sales.sale_quantity * products.prod_price) AS total_sales
FROM events
JOIN sales ON events.event_id = sales.event_id
JOIN products ON sales.prod_code = products.prod_code
GROUP BY events.event_id, events.event_name, events.start_date, events.city
ORDER BY total_sales DESC
LIMIT 1;
