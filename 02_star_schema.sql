-- ===========================================================================
-- Projekt: Budowa modelu pod analizę transakcji e-commerce (dane syntetyczne)
-- Etap: Budowanie struktury pod docelowy model gwiazdy.
-- Żródło zasilania: warstwa oczyszczona raw_ecommerce_transactions_150k
-- ===========================================================================

-- 1. Tabela wymiaru dim_product_category.

CREATE TABLE dim_product_category (
id_product_category INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
product_category VARCHAR(50) NOT NULL,
CONSTRAINT uq_dim_product_category UNIQUE (product_category));

-- 2. Tabela wymiaru dim_sales_region.

CREATE TABLE dim_sales_region (
id_sales_region INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
sales_region VARCHAR(50) NOT NULL,
CONSTRAINT uq_dim_sales_region UNIQUE (sales_region));

-- 3. Tabela wymiaru dim_sales_channel.

CREATE TABLE dim_sales_channel (
id_sales_channel INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
sales_channel VARCHAR(50) NOT NULL,
CONSTRAINT uq_dim_sales_channel UNIQUE (sales_channel));

-- 4. Tabela wymiaru dim_payment_method.

CREATE TABLE dim_payment_method (
id_payment_method INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
payment_method VARCHAR(20) NOT NULL,
CONSTRAINT uq_dim_payment_method UNIQUE (payment_method));

-- 5. Tabela wymiaru dim_order_status.

CREATE TABLE dim_order_status (
id_order_status INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
order_status VARCHAR(50) NOT NULL,
CONSTRAINT uq_dim_order_status UNIQUE (order_status));

-- 6. Tabela faktu fact_transactions.

CREATE TABLE fact_transactions (
order_id VARCHAR(50) PRIMARY KEY NOT NULL,
customer_id VARCHAR(50) NOT NULL,
order_date DATE,
id_product_category INTEGER NOT NULL REFERENCES dim_product_category (id_product_category),
quantity INTEGER NOT NULL,
unit_price DECIMAL(10,2) NOT NULL,
discount_pct DECIMAL(6,2),
id_sales_region INTEGER NOT NULL REFERENCES dim_sales_region (id_sales_region),
id_sales_channel INTEGER NOT NULL REFERENCES dim_sales_channel (id_sales_channel),
id_payment_method INTEGER NOT NULL REFERENCES dim_payment_method (id_payment_method),
id_order_status INTEGER NOT NULL REFERENCES dim_order_status (id_order_status),
shipping_cost DECIMAL(8,2) NOT NULL,
warehouse_id VARCHAR(20),
customer_rating INTEGER,
gross_amount DECIMAL(10,2) NOT NULL);

CREATE INDEX idx_fact_trans ON fact_transactions (id_product_category);
CREATE INDEX idx_fact_trans_region ON fact_transactions (id_sales_region);
CREATE INDEX idx_fact_trans_channel ON fact_transactions (id_sales_channel);
CREATE INDEX idx_fact_trans_payment ON fact_transactions (id_payment_method);
CREATE INDEX idx_fact_trans_status ON fact_transactions (id_order_status);