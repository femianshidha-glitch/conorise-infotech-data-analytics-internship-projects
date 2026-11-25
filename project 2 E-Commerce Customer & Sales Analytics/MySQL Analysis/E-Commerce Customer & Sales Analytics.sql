-- __________________part 1-create database and table -(not exists) Use ecommerce analystics_____________________

-- create database ecommerce_analytics;
-- SHOW databases;
-- USE ecommerce_analytics;


-- CREATE TABLE ecommerce_data (
--     Product_ID VARCHAR(20),
--     Product_Name VARCHAR(100),
--     Category VARCHAR(50),
--     Price DECIMAL(10,2),
--     Discount INT,
--     Tax_Rate INT,
--     Stock_Level INT,
--     Supplier_ID VARCHAR(20),
--     Customer_Age VARCHAR(20),
--     Customer_Location VARCHAR(100),
--     Customer_Gender VARCHAR(20),
--     Shipping_Cost DECIMAL(10,2),
--     Shipping_Method VARCHAR(20),
--     Return_Rate DECIMAL(5,2),
--     Seasonality VARCHAR(10),
--     Popularity_Index INT
-- );


-- ______________________part 2-data exist ________________

-- select * FROM ecommerce_data;
-- SELECT COUNT(*) AS total_rows FROM ecommerce_data;

-- SHOW VARIABLES LIKE 'secure_file_priv';

-- TRUNCATE TABLE ecommerce_data;

-- LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/diversified_ecommerce_dataset.csv'
-- INTO TABLE ecommerce_data
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;

-- __________________data analysis________________


-- 1 - data check /profiling

 -- SELECT COUNT(*) total,
--        COUNT(DISTINCT Product_ID) products,
--        COUNT(DISTINCT Category) categories,
--        COUNT(DISTINCT Customer_Location) locations
-- FROM ecommerce_data;

-- SELECT MIN(Price), MAX(Price), MIN(Discount), MAX(Discount),
--        MIN(Shipping_Cost), MAX(Shipping_Cost),
--        MIN(Return_Rate), MAX(Return_Rate)
-- FROM ecommerce_data;

-- SELECT SUM(Price IS NULL) null_price,
--        SUM(Category IS NULL OR Category='') null_cat,
--        SUM(Customer_Location IS NULL OR Customer_Location='') null_loc
-- FROM ecommerce_data;


-- 2
-- SELECT COUNT(*) total,
--        COUNT(DISTINCT Product_ID) products,
--        COUNT(DISTINCT Category) categories,
--        COUNT(DISTINCT Customer_Location) locations,
--        MIN(Discount) min_disc, MAX(Discount) max_disc,
--        MIN(Price) min_price, MAX(Price) max_price,
--        MAX(Return_Rate) max_return
-- FROM ecommerce_data;


-- - 3- create view (main dataset)

-- CREATE OR REPLACE VIEW v_ecommerce AS
-- SELECT Product_ID, Product_Name, Category,
--        Price, Discount, Tax_Rate, Shipping_Cost, Return_Rate,
--        Customer_Age, Customer_Gender, Customer_Location,
--        SUBSTRING_INDEX(Customer_Location, ', ', -1) AS Country,
--        Shipping_Method, Seasonality, Popularity_Index,
--        ROUND(Price * (1 - Discount/100), 2) AS Net_Revenue,
--        ROUND(Price * Discount/100, 2) AS Discount_Amount,
--        ROUND(Price * (1 - Discount/100) * Return_Rate/100, 2) AS Return_Loss,
--        ROUND(Price * (1 - Discount/100) * (1 - Return_Rate/100) - Shipping_Cost, 2) AS Proxy_Profit
-- FROM ecommerce_data;


-- 4-overall summery

-- SELECT COUNT(*) AS orders,
--        ROUND(SUM(Net_Revenue),0) AS revenue,
--        ROUND(AVG(Net_Revenue),2) AS average_order_value,
--        ROUND(SUM(Proxy_Profit),0) AS proxy_profit,
--        ROUND(SUM(Proxy_Profit)/SUM(Net_Revenue)*100,1) AS margin_pct
-- FROM v_ecommerce;


-- 5-by category

-- SELECT Category, COUNT(*) AS orders,
--        ROUND(SUM(Net_Revenue),0) AS revenue,
--        ROUND(SUM(Proxy_Profit),0) AS proxy_profit,
--        ROUND(SUM(Proxy_Profit)/SUM(Net_Revenue)*100,1) AS margin_pct
-- FROM v_ecommerce
-- GROUP BY Category
-- ORDER BY revenue DESC;


-- 6-by location

-- SELECT Customer_Location, COUNT(*) AS orders,
--        ROUND(SUM(Net_Revenue),0) AS revenue,
--        ROUND(AVG(Net_Revenue),2) AS aov,
--        ROUND(SUM(Proxy_Profit)/SUM(Net_Revenue)*100,1) AS margin_pct
-- FROM v_ecommerce
-- GROUP BY Customer_Location
-- ORDER BY revenue DESC;


-- 7-by shipping method

-- SELECT Shipping_Method, COUNT(*) AS orders,
--        ROUND(AVG(Shipping_Cost),2) AS avg_ship,
--        ROUND(SUM(Proxy_Profit)/SUM(Net_Revenue)*100,1) AS margin_pct
-- FROM v_ecommerce
-- GROUP BY Shipping_Method;


-- 8-discount impact

-- SELECT CASE WHEN Discount = 0 THEN '0%'
--             WHEN Discount <= 10 THEN '1-10%'
--             WHEN Discount <= 20 THEN '11-20%'
--             ELSE '21-25%' END AS discount_band,
--        COUNT(*) AS orders,
--        ROUND(SUM(Net_Revenue),0) AS revenue,
--        ROUND(AVG(Net_Revenue),2) AS average_order_value,
--        ROUND(SUM(Proxy_Profit)/SUM(Net_Revenue)*100,1) AS margin_percent
-- FROM v_ecommerce
-- GROUP BY discount_band
-- ORDER BY MIN(Discount);


-- 9-top products

-- SELECT Product_Name, Category,
--        COUNT(*) AS orders,
--        ROUND(SUM(Net_Revenue),0) AS revenue,
--        ROUND(SUM(Proxy_Profit),0) AS profit,
--        ROUND(SUM(Return_Loss),0) AS return_loss
-- FROM v_ecommerce
-- GROUP BY Product_Name, Category
-- ORDER BY revenue DESC
-- LIMIT 15;


-- 10 high revenue, low profit products

-- WITH p AS (
--   SELECT Product_Name, Category,
--          COUNT(*) AS record_count,
--          ROUND(SUM(Net_Revenue),0) AS revenue,
--          ROUND(SUM(Proxy_Profit)/SUM(Net_Revenue)*100,2) AS margin_pct,
--          ROUND(AVG(Discount),1) AS avg_disc,
--          ROUND(AVG(Return_Rate),1) AS avg_return,
--          ROUND(AVG(Shipping_Cost),1) AS avg_ship
--   FROM v_ecommerce
--   GROUP BY Product_Name, Category
-- )
-- SELECT * FROM p
-- WHERE revenue >= (SELECT AVG(revenue) FROM p)
--   AND margin_pct < (SELECT AVG(margin_pct) FROM p)
-- ORDER BY revenue DESC;


-- 11  seasonality analysis-- 

-- SELECT
--     Seasonality,
--     Category,
--     COUNT(*) AS record_count,
--     ROUND(SUM(Net_Revenue), 2) AS revenue,
--     ROUND(SUM(Proxy_Profit), 2) AS proxy_profit
-- FROM v_ecommerce
-- GROUP BY Seasonality, Category
-- ORDER BY revenue DESC;

-- 12 - customer gender analysis-- 

-- SELECT
--     Customer_Gender,
--     COUNT(*) AS record_count,
--     ROUND(SUM(Net_Revenue), 2) AS revenue,
--     ROUND(AVG(Net_Revenue), 2) AS avg_record_revenue,
--     ROUND(SUM(Proxy_Profit), 2) AS proxy_profit
-- FROM v_ecommerce
-- GROUP BY Customer_Gender
-- ORDER BY revenue DESC;

-- 13 customer age group analysis

-- SELECT
--     Customer_Age AS age_group,
--     COUNT(*) AS record_count,
--     ROUND(SUM(Net_Revenue), 2) AS revenue,
--     ROUND(AVG(Net_Revenue), 2) AS avg_record_revenue
-- FROM v_ecommerce
-- GROUP BY Customer_Age
-- ORDER BY revenue DESC;

-- 14 return rate by category

-- SELECT
--     Category,
--     ROUND(AVG(Return_Rate), 2) AS avg_return_rate,
--     ROUND(SUM(Return_Loss), 2) AS estimated_return_loss,
--     ROUND(SUM(Net_Revenue), 2) AS revenue
-- FROM v_ecommerce
-- GROUP BY Category
-- ORDER BY avg_return_rate DESC;

-- 15 category preference by age and gender

-- SELECT Customer_Age, Customer_Gender, Category,
--        COUNT(*) AS purchases,
--        ROUND(SUM(Net_Revenue),0) AS total_spend
-- FROM v_ecommerce
-- GROUP BY Customer_Age, Customer_Gender, Category
-- ORDER BY total_spend DESC;

-- data quality check 

-- SELECT
--     COUNT(*) AS total_rows,
--     SUM(Product_ID IS NULL OR Product_ID = '') AS missing_product_id,
--     SUM(Product_Name IS NULL OR Product_Name = '') AS missing_product_name,
--     SUM(Category IS NULL OR Category = '') AS missing_category,
--     SUM(Price IS NULL) AS missing_price,
--     SUM(Discount IS NULL) AS missing_discount,
--     SUM(Customer_Location IS NULL OR Customer_Location = '') AS missing_location,
--     SUM(Price < 0) AS negative_price,
--     SUM(Discount < 0 OR Discount > 100) AS invalid_discount,
--     SUM(Return_Rate < 0 OR Return_Rate > 100) AS invalid_return_rate
-- FROM ecommerce_data;