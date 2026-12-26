-- Reconcile the change in gross profit from November to December by category.
-- Conditional aggregation preserves categories with sales in only one month.
WITH compare AS (
    SELECT category,
           sum(CASE WHEN month_key = '2025-11' THEN quantity ELSE 0 END) AS nov_copies,
           sum(CASE WHEN month_key = '2025-12' THEN quantity ELSE 0 END) AS dec_copies,
           sum(CASE WHEN month_key = '2025-11' THEN gross_profit ELSE 0 END) AS nov_profit,
           sum(CASE WHEN month_key = '2025-12' THEN gross_profit ELSE 0 END) AS dec_profit
    FROM shop.sales
    WHERE month_key IN ('2025-11', '2025-12')
    GROUP BY category
)
SELECT category, nov_copies, dec_copies, nov_profit, dec_profit,
       dec_profit - nov_profit AS change_bdt
FROM compare
ORDER BY change_bdt;

-- Check whether both volume and unit economics changed for each title.
SELECT category, product, month_key, sum(quantity) AS copies,
       sum(gross_profit) AS gross_profit,
       round(sum(gross_profit) / nullif(sum(quantity), 0), 2) AS profit_per_copy
FROM shop.sales
WHERE month_key IN ('2025-11', '2025-12')
GROUP BY category, product, month_key
ORDER BY category, product, month_key;
