-- Run one section at a time. Select the statement, then press F5 in pgAdmin.
-- 1. Inspect the grain and the fields.
SELECT * FROM shop.raw_orders ORDER BY order_id LIMIT 10;

-- 2. How many rows are duplicates? Which records failed validation?
SELECT (SELECT count(*) FROM shop.raw_orders) AS raw_rows,
       (SELECT count(*) FROM shop.raw_orders) - count(*) AS extra_copies
FROM shop.review;
SELECT order_id, result FROM shop.review WHERE result <> 'Valid' ORDER BY order_id;

-- Stop if this returns rows. Two different records share an ID.
SELECT order_id, count(*) FROM shop.review GROUP BY order_id HAVING count(*) > 1;

-- 3. Headline numbers. Divide totals for the margin.
SELECT count(*) AS orders, sum(revenue) AS revenue, sum(gross_profit) AS gross_profit,
       round(100*sum(gross_profit)/nullif(sum(revenue),0),2) AS margin_pct,
       round(avg(revenue),2) AS average_order
FROM shop.sales;

-- 4. Which month earns the most sales? Which earns the most profit?
SELECT month_key, count(*) AS orders, sum(revenue) AS revenue, sum(gross_profit) AS gross_profit,
       round(100*sum(gross_profit)/nullif(sum(revenue),0),2) AS margin_pct
FROM shop.sales GROUP BY month_key ORDER BY month_key;

-- 5. Compare categories.
SELECT category, count(*) AS orders, sum(revenue) AS revenue, sum(gross_profit) AS gross_profit,
       round(100*sum(gross_profit)/nullif(sum(revenue),0),2) AS margin_pct
FROM shop.sales GROUP BY category ORDER BY revenue DESC;

-- 6. Test the Dhaka filter in Excel and the browser dashboard against this query.
SELECT city, count(*) AS orders, sum(revenue) AS revenue, sum(gross_profit) AS gross_profit
FROM shop.sales GROUP BY city ORDER BY revenue DESC;

-- 7. LAG returns the previous month's total.
WITH monthly AS (
  SELECT month_key, sum(revenue) AS revenue, sum(gross_profit) AS profit,
         sum(quantity*unit_price) AS list_value
  FROM shop.sales GROUP BY month_key
), compare AS (
  SELECT *, lag(revenue) OVER (ORDER BY month_key) AS prior FROM monthly
)
SELECT month_key, revenue, profit,
       round(100*(revenue-prior)/nullif(prior,0),2) AS change_pct,
       round(100*(list_value-revenue)/nullif(list_value,0),2) AS effective_discount_pct
FROM compare ORDER BY month_key;
