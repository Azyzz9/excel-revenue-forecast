-- Creates the online_retail_ii table and loads the Online Retail II CSV (1,067,371 rows).

CREATE TABLE online_retail_ii (
    invoice VARCHAR(20) NOT NULL,
    stock_code VARCHAR(20) NOT NULL,
    description TEXT,
    quantity INTEGER NOT NULL,
    invoice_date TIMESTAMP NOT NULL,
    price NUMERIC(10,3) NOT NULL,
    customer_id NUMERIC,
    country VARCHAR(100) NOT NULL
);

COPY online_retail_ii
FROM 'C:/temp/online_retail_II.csv'
WITH (FORMAT csv, HEADER true);
