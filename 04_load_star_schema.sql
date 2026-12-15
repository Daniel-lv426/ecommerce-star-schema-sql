-- ===========================================================================
-- Projekt: Budowa modelu pod analizę transakcji e-commerce (dane syntetyczne)
-- Etap: Zasilanie tabel wymiarowych oraz tabeli faktu z 
-- wyczyszczonej tabeli źródłowej.
-- Tabela źródłowa: raw_ecommerce_transactions_150k.
-- ===========================================================================

-- 1. Utworzenie tymczasowej tabeli z wyczyszczonej tabeli 
-- źródłowej.

CREATE TEMPORARY TABLE temp_nowe_dane AS  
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

-- 2. Zasilenie dim_product_category.

INSERT INTO dim_product_category (product_category)
SELECT 
DISTINCT product_category
FROM temp_nowe_dane;

-- 3. Zasilenie dim_sales_region.

INSERT INTO dim_sales_region (sales_region)
SELECT 
DISTINCT sales_region
FROM temp_nowe_dane;

-- 4. Zasilenie dim_sales_channel.

INSERT INTO dim_sales_channel (sales_channel)
SELECT
DISTINCT sales_channel
FROM temp_nowe_dane;

-- 5. Zasilenie dim_payment_method.

INSERT INTO dim_payment_method (payment_method)
SELECT 
DISTINCT payment_method
FROM temp_nowe_dane;

-- 6. Zasilenie dim_order_status.

INSERT INTO dim_order_status (order_status)
SELECT
DISTINCT order_status
FROM temp_nowe_dane;

-- 7. Zasilenie fact_transactions.

INSERT INTO fact_transactions (order_id, customer_id, order_date, id_product_category, quantity, unit_price, discount_pct, id_sales_region, id_sales_channel, id_payment_method, id_order_status, shipping_cost, warehouse_id, customer_rating, gross_amount)
SELECT
tnd.order_id,
tnd.customer_id,
tnd.order_date,
dpc.id_product_category,
tnd.quantity,
tnd.unit_price,
tnd.discount_pct,
dsr.id_sales_region,
dsc.id_sales_channel,
dpm.id_payment_method,
dos.id_order_status,
tnd.shipping_cost,
tnd.warehouse_id,
tnd.customer_rating,
tnd.gross_amount
FROM temp_nowe_dane tnd
LEFT JOIN dim_product_category dpc ON tnd.product_category = dpc.product_category
LEFT JOIN dim_sales_region dsr ON tnd.sales_region = dsr.sales_region
LEFT JOIN dim_sales_channel dsc ON tnd.sales_channel = dsc.sales_channel
LEFT JOIN dim_payment_method dpm ON tnd.payment_method = dpm.payment_method
LEFT JOIN dim_order_status dos ON tnd.order_status = dos.order_status;