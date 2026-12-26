-- Run once inside a new, empty database called bookshop_lab.
-- Each row is a complete order containing a single product.
BEGIN;
CREATE SCHEMA shop;
CREATE TABLE shop.raw_orders (
    order_id text, order_date date, city text, category text, product text,
    quantity integer, unit_price integer, unit_cost integer, discount_pct integer
);

-- Remove identical rows only. Never silently pick a winner for conflicting IDs.
CREATE VIEW shop.review AS
SELECT DISTINCT *,
    CASE
        WHEN nullif(trim(order_id),'') IS NULL OR order_date IS NULL THEN 'Missing key'
        WHEN nullif(trim(city),'') IS NULL THEN 'Missing city'
        WHEN nullif(trim(category),'') IS NULL OR nullif(trim(product),'') IS NULL THEN 'Missing product'
        WHEN quantity IS NULL OR quantity <= 0 THEN 'Invalid quantity'
        WHEN unit_price IS NULL OR unit_price <= 0 OR unit_cost IS NULL OR unit_cost < 0 THEN 'Invalid price or cost'
        WHEN discount_pct IS NULL OR discount_pct NOT BETWEEN 0 AND 100 THEN 'Invalid discount'
        ELSE 'Valid'
    END AS result
FROM shop.raw_orders;

-- A view is a saved SELECT. It reflects new data each time you query it.
CREATE VIEW shop.sales AS
WITH priced AS (
    SELECT order_id, order_date, to_char(order_date,'YYYY-MM') AS month_key,
           city, category, product, quantity, unit_price, unit_cost, discount_pct,
           round(quantity * unit_price * (100 - discount_pct) / 100.0,2) AS revenue
    FROM shop.review WHERE result='Valid'
)
SELECT *, revenue - quantity * unit_cost AS gross_profit
FROM priced;
COMMIT;
