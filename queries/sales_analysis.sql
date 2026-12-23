-- Sales analysis

-- 1. What was the best-selling product each month?
SELECT current_product.sale_year, current_product.sale_month, current_product.prod_name,
       current_product.units_sold, current_product.revenue
FROM (
    SELECT YEAR(sales.sale_date) AS sale_year, MONTH(sales.sale_date) AS sale_month, products.prod_name,
           SUM(sales.sale_quantity) AS units_sold, SUM(sales.sale_quantity * products.prod_price) AS revenue
    FROM sales
    JOIN products ON sales.prod_code = products.prod_code
    GROUP BY YEAR(sales.sale_date), MONTH(sales.sale_date), products.prod_name
) AS current_product
JOIN (
    SELECT sale_year, sale_month, MAX(revenue) AS top_revenue
    FROM (
        SELECT YEAR(sales.sale_date) AS sale_year, MONTH(sales.sale_date) AS sale_month,
               SUM(sales.sale_quantity * products.prod_price) AS revenue
        FROM sales
        JOIN products ON sales.prod_code = products.prod_code
        GROUP BY YEAR(sales.sale_date), MONTH(sales.sale_date), products.prod_name
    ) AS every_product
    GROUP BY sale_year, sale_month
) AS month_best
  ON current_product.sale_year = month_best.sale_year
 AND current_product.sale_month = month_best.sale_month
 AND current_product.revenue = month_best.top_revenue
ORDER BY current_product.sale_year, current_product.sale_month;


-- 2. What are the most and least popular products in each category?
SELECT product_totals.category_name, product_totals.prod_name, product_totals.units_sold,
       CASE WHEN product_totals.units_sold = category_limits.most_sold
            THEN 'Most popular' ELSE 'Least popular' END AS popularity
FROM (
    SELECT categories.category_name, products.prod_name, COALESCE(SUM(sales.sale_quantity), 0) AS units_sold
    FROM products
    JOIN categories ON products.category_id = categories.category_id
    LEFT JOIN sales ON products.prod_code = sales.prod_code
    GROUP BY categories.category_name, products.prod_name
) AS product_totals
JOIN (
    SELECT category_name, MAX(units_sold) AS most_sold, MIN(units_sold) AS least_sold
    FROM (
        SELECT categories.category_name, products.prod_name, COALESCE(SUM(sales.sale_quantity), 0) AS units_sold
        FROM products
        JOIN categories ON products.category_id = categories.category_id
        LEFT JOIN sales ON products.prod_code = sales.prod_code
        GROUP BY categories.category_name, products.prod_name
    ) AS every_product
    GROUP BY category_name
) AS category_limits
  ON product_totals.category_name = category_limits.category_name
WHERE product_totals.units_sold = category_limits.most_sold
   OR product_totals.units_sold = category_limits.least_sold
ORDER BY product_totals.category_name, product_totals.units_sold DESC;


-- 3. Which products were never sold?
SELECT products.prod_code, products.prod_name, products.prod_price
FROM products
WHERE products.prod_code NOT IN (SELECT sales.prod_code FROM sales);


-- 4. What are the total sales per year?
SELECT YEAR(sales.sale_date) AS sale_year,
       COUNT(DISTINCT sales.sale_date) AS days_with_sales,
       SUM(sales.sale_quantity) AS units_sold,
       SUM(sales.sale_quantity * products.prod_price) AS total_sales
FROM sales
JOIN products ON sales.prod_code = products.prod_code
GROUP BY YEAR(sales.sale_date)
ORDER BY sale_year;
