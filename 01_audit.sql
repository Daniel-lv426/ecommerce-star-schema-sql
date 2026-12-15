-- ==============================================================================
-- Projekt: Budowa modelu pod analizę transakcji e-commerce (dane syntetyczne)
-- Etap: Audyt jakości danych w tabeli surowej
-- Tabela źródłowa: raw_ecommerce_transactions_150k
-- Uwaga: Skrypt ma charakter diagnostyczny — nie modyfikuje tabeli surowej.
-- ==============================================================================

-- 1. Podgląd struktury i przykładowych rekordów
SELECT *
FROM raw_ecommerce_transactions_150k
LIMIT 100;


-- 2. Liczba wartości NULL w poszczególnych kolumnach
-- Wniosek: NULL-e występują wyłącznie w customer_rating (45 538 rekordów).
-- W innych kolumnach mogą pojawiać się puste ciągi znaków ('') zamiast NULL.
SELECT
    COUNT(*) AS ilosc_rekordow,
    COUNT(*) - COUNT(order_id) AS ilosc_null_order_id,
    COUNT(*) - COUNT(customer_id) AS ilosc_null_customer_id,
    COUNT(*) - COUNT(order_timestamp) AS ilosc_null_order_timestamp,
    COUNT(*) - COUNT(product_category) AS ilosc_null_product_category,
    COUNT(*) - COUNT(quantity) AS ilosc_null_quantity,
    COUNT(*) - COUNT(unit_price) AS ilosc_null_unit_price,
    COUNT(*) - COUNT(discount_pct) AS ilosc_null_discount_pct,
    COUNT(*) - COUNT(sales_region) AS ilosc_null_sales_region,
    COUNT(*) - COUNT(sales_channel) AS ilosc_null_sales_channel,
    COUNT(*) - COUNT(payment_method) AS ilosc_null_payment_method,
    COUNT(*) - COUNT(order_status) AS ilosc_null_order_status,
    COUNT(*) - COUNT(shipping_cost) AS ilosc_null_shipping_cost,
    COUNT(*) - COUNT(warehouse_id) AS ilosc_null_warehouse_id,
    COUNT(*) - COUNT(customer_rating) AS ilosc_null_customer_rating,
    COUNT(*) - COUNT(gross_amount) AS ilosc_null_gross_amount
FROM raw_ecommerce_transactions_150k;


-- 3. Puste ciągi znaków ('') w customer_id oraz order_id
SELECT
    COUNT(*) FILTER (WHERE customer_id = '') AS puste_customer_id,
    COUNT(*) FILTER (WHERE LENGTH(customer_id) < 10) AS krotsze_niz_10_customer_id,
    COUNT(*) FILTER (WHERE order_id = '') AS puste_order_id
FROM raw_ecommerce_transactions_150k;


-- 4. Duplikaty po order_id
-- Wniosek: Różnica między COUNT(order_id) a COUNT(DISTINCT order_id) wynosi 1 200.
-- Powtórzenia występują po 2 razy (brak rekordów z COUNT(*) >= 3);
-- w warstwie analitycznej pozostanie po jednym wystąpieniu każdego zamówienia.
SELECT
    COUNT(order_id) AS wszystkie_order_id,
    COUNT(DISTINCT order_id) AS unikalne_order_id,
    COUNT(order_id) - COUNT(DISTINCT order_id) AS roznica_duplikatow
FROM raw_ecommerce_transactions_150k;

SELECT
    order_id,
    COUNT(*) AS liczba_wystapien
FROM raw_ecommerce_transactions_150k
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT
    order_id,
    COUNT(*) AS liczba_wystapien
FROM raw_ecommerce_transactions_150k
GROUP BY order_id
HAVING COUNT(*) >= 3;

-- Podgląd wybranych powtarzających się identyfikatorów
SELECT *
FROM raw_ecommerce_transactions_150k
WHERE order_id IN ('ORD-103950', 'ORD-144632', 'ORD156790');


-- 5. Zakres i poprawność dat (order_timestamp)
-- Wniosek: Zakres obejmuje lata 2023–2035. Wykryto 150 rekordów z datą
-- późniejszą niż CURRENT_DATE — zostaną wykluczone z warstwy analitycznej.
SELECT
    MIN(order_timestamp) AS min_data,
    MAX(order_timestamp) AS max_data
FROM raw_ecommerce_transactions_150k;

SELECT
    COUNT(*) AS ilosc_rekordow,
    COUNT(order_timestamp) FILTER (WHERE order_timestamp <= CURRENT_DATE) AS rekordy_do_biezacej_daty,
    COUNT(order_timestamp) FILTER (WHERE order_timestamp > CURRENT_DATE) AS rekordy_z_przyszlosci
FROM raw_ecommerce_transactions_150k;

-- Sprawdzenie długości zapisu tekstowego daty (standardowy format: 19 znaków)
SELECT
    COUNT(*) FILTER (WHERE LENGTH(order_timestamp::VARCHAR(50)) < 19) AS krotsze_niz_19_znakow
FROM raw_ecommerce_transactions_150k;


-- 6. Kolumny słownikowe / tekstowe
-- Wniosek:
-- - product_category, sales_channel: występują duplikaty różniące się spacjami / zapisem.
-- - sales_region, payment_method: występują puste ciągi '' (do zamiany na 'nieokreślone').
-- - order_status, warehouse_id: wartości wyglądają spójnie.
SELECT DISTINCT product_category
FROM raw_ecommerce_transactions_150k;

SELECT DISTINCT sales_region
FROM raw_ecommerce_transactions_150k;

SELECT DISTINCT sales_channel
FROM raw_ecommerce_transactions_150k;

SELECT DISTINCT payment_method
FROM raw_ecommerce_transactions_150k;

SELECT DISTINCT order_status
FROM raw_ecommerce_transactions_150k;

SELECT DISTINCT warehouse_id
FROM raw_ecommerce_transactions_150k;


-- 7. Kolumny liczbowe — wartości ujemne
-- Wniosek: Ujemne wartości występują w quantity (582) oraz discount_pct (143).
-- Ze względu na syntetyczny charakter danych i brak jednoznacznej logiki korekt
-- wiersze z ujemnym quantity oraz ujemnym discount_pct zostaną wykluczone
-- z warstwy analitycznej.
SELECT
    COUNT(*) FILTER (WHERE quantity < 0) AS ujemne_quantity,
    COUNT(*) FILTER (WHERE unit_price < 0) AS ujemne_unit_price,
    COUNT(*) FILTER (WHERE discount_pct < 0) AS ujemne_discount_pct,
    COUNT(*) FILTER (WHERE shipping_cost < 0) AS ujemne_shipping_cost,
    COUNT(*) FILTER (WHERE customer_rating < 0) AS ujemne_customer_rating,
    COUNT(*) FILTER (WHERE gross_amount < 0) AS ujemne_gross_amount
FROM raw_ecommerce_transactions_150k;

SELECT
    MIN(quantity) AS min_quantity,
    MIN(discount_pct) AS min_discount_pct
FROM raw_ecommerce_transactions_150k;

SELECT *
FROM raw_ecommerce_transactions_150k
WHERE quantity < 0
LIMIT 100;


-- 8. Kolumny liczbowe — wartości równe zero
-- Wniosek:
-- - discount_pct = 0 (75 714) oraz shipping_cost = 0 (24): pozostają w analizie
--   (brak rabatu oraz darmowa/zerowa wysyłka).
-- - quantity = 0 (168): rekordy wykluczane z warstwy analitycznej, aby nie
--   zaburzały średnich i wskaźników wolumenowych.
SELECT
    COUNT(*) FILTER (WHERE quantity = 0) AS zerowe_quantity,
    COUNT(*) FILTER (WHERE unit_price = 0) AS zerowe_unit_price,
    COUNT(*) FILTER (WHERE discount_pct = 0) AS zerowe_discount_pct,
    COUNT(*) FILTER (WHERE shipping_cost = 0) AS zerowe_shipping_cost,
    COUNT(*) FILTER (WHERE customer_rating = 0) AS zerowe_customer_rating,
    COUNT(*) FILTER (WHERE gross_amount = 0) AS zerowe_gross_amount
FROM raw_ecommerce_transactions_150k;

SELECT *
FROM raw_ecommerce_transactions_150k
WHERE quantity = 0
LIMIT 100;