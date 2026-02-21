-- ==========================================================
-- WALMART SALES FORECASTING DATA PIPELINE
-- Author: John
-- Description:
--   Builds modeling-ready dataset with lag and rolling features
--   for time-series forecasting.
-- ==========================================================


-- ==========================================================
-- 1. CREATE BASE TABLES
-- ==========================================================

DROP TABLE IF EXISTS final_model_data;
DROP TABLE IF EXISTS sales_with_lags;
DROP TABLE IF EXISTS master_sales_data;
DROP TABLE IF EXISTS train;
DROP TABLE IF EXISTS features;
DROP TABLE IF EXISTS stores;


-- Store metadata
CREATE TABLE stores (
    store INT PRIMARY KEY,
    type VARCHAR(1),
    size INT
);


-- Historical weekly sales
CREATE TABLE train (
    store INT REFERENCES stores(store),
    dept INT,
    date DATE,
    weekly_sales NUMERIC(12,2),
    isholiday BOOLEAN,
    PRIMARY KEY (store, dept, date)
);


-- External economic & promotional features
CREATE TABLE features (
    store INT REFERENCES stores(store),
    date DATE,
    temperature NUMERIC(6,2),
    fuel_price NUMERIC(6,3),
    markdown1 NUMERIC(12,2),
    markdown2 NUMERIC(12,2),
    markdown3 NUMERIC(12,2),
    markdown4 NUMERIC(12,2),
    markdown5 NUMERIC(12,2),
    cpi NUMERIC(8,2),
    unemployment NUMERIC(5,2),
    isholiday BOOLEAN,
    PRIMARY KEY (store, date)
);


-- ==========================================================
-- 2. LOAD DATA
-- ==========================================================

COPY stores
FROM 'C:\SQL_Data\stores.csv'
DELIMITER ','
CSV HEADER;

COPY train
FROM 'C:\SQL_Data\train.csv'
DELIMITER ','
CSV HEADER;

COPY features
FROM 'C:\SQL_Data\features.csv'
DELIMITER ','
CSV HEADER
NULL 'NA';


-- ==========================================================
-- 3. CREATE MASTER JOINED DATASET
-- ==========================================================

CREATE TABLE master_sales_data AS
SELECT
    t.store,
    t.dept,
    t.date,
    t.weekly_sales,

    -- Store attributes
    s.type AS store_type,
    s.size AS store_size,

    -- External factors
    f.temperature,
    f.fuel_price,
    f.cpi,
    f.unemployment,
    f.isholiday AS economic_isholiday

FROM train t
INNER JOIN stores s
    ON t.store = s.store
INNER JOIN features f
    ON t.store = f.store
    AND t.date = f.date;


-- Index for faster window operations
CREATE INDEX idx_master_store_dept_date
ON master_sales_data (store, dept, date);


-- ==========================================================
-- 4. ADD LAG FEATURES
-- ==========================================================

CREATE TABLE sales_with_lags AS
SELECT
    *,

    -- Previous week's sales
    LAG(weekly_sales, 1)
        OVER (PARTITION BY store, dept ORDER BY date)
        AS sales_lag_1,

    -- Sales 4 weeks ago
    LAG(weekly_sales, 4)
        OVER (PARTITION BY store, dept ORDER BY date)
        AS sales_lag_4

FROM master_sales_data;


-- ==========================================================
-- 5. ADD ROLLING FEATURES + FILTER NULLS
-- ==========================================================

CREATE TABLE final_model_data AS
SELECT
    *,

    -- Rolling 4-week average (excluding current week)
    AVG(weekly_sales) OVER (
        PARTITION BY store, dept
        ORDER BY date
        ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING
    ) AS rolling_4wk_avg

FROM sales_with_lags
WHERE sales_lag_1 IS NOT NULL
  AND sales_lag_4 IS NOT NULL;


-- ==========================================================
-- 6. EXPORT MODELING DATASET
-- ==========================================================

COPY final_model_data
TO 'C:\SQL_Data\walmart_model_data.csv'
DELIMITER ','
CSV HEADER;
