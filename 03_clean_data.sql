-- ===========================================================================
-- Projekt: Budowa modelu pod analizę transakcji e-commerce (dane syntetyczne)
-- Etap: Czyszczenie danych w tabeli źródłowej.
-- Tabela źródłowa: raw_ecommerce_transactions_150k.
-- ===========================================================================

WITH czyste_dane AS (SELECT
order_id,
ROW_NUMBER() OVER(PARTITION BY order_id ORDER BY order_timestamp) AS nr_order_id,
COALESCE(NULLIF(TRIM(customer_id), ''), 'Brak ID') AS customer_id,
order_timestamp::DATE AS order_date,
CASE
WHEN TRIM(product_category) = 'dom i ogród' THEN 'Dom i Ogród'
WHEN TRIM(product_category) = 'elektronika' THEN 'Elektronika'
WHEN TRIM(product_category) = 'książki i muzyka' THEN 'Książki i Muzyka'
WHEN TRIM(product_category) = 'odzież' THEN 'Odzież'
WHEN TRIM(product_category) = 'sport' THEN 'Sport'
ELSE product_category 
END AS product_category,
quantity,
unit_price,
discount_pct,
COALESCE(NULLIF(TRIM(sales_region), ''), 'Nieokreślone') AS sales_region,
CASE
WHEN TRIM(sales_channel) = 'allegro_pl' THEN 'Allegro'
WHEN TRIM(sales_channel) = 'MOBILE_APP' THEN 'Mobile App'
WHEN TRIM(sales_channel) = 'web_site' THEN 'Web'
ELSE sales_channel
END AS sales_channel,
COALESCE(NULLIF(TRIM(payment_method), ''), 'Nieokreślone') AS payment_method,
order_status,
shipping_cost,
warehouse_id,
customer_rating,
gross_amount
FROM raw_ecommerce_transactions_150k
WHERE order_timestamp::DATE <= CURRENT_DATE AND quantity > 0 AND discount_pct >= 0 AND shipping_cost >= 0)
SELECT
order_id,
customer_id,
order_date,
product_category,
quantity,
unit_price,
discount_pct,
sales_region,
sales_channel,
payment_method,
order_status,
shipping_cost,
warehouse_id,
customer_rating,
gross_amount
FROM czyste_dane
WHERE nr_order_id = 1;