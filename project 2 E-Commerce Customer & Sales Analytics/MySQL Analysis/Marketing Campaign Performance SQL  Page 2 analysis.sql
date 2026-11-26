
-- -- 1-- data quality audit-- 
-- SELECT COUNT(*) total_rows,
--   COUNT(DISTINCT Campaign_ID) unique_ids,
--   SUM(Clicks > Impressions) clicks_gt_impr,
--   SUM(Acquisition_Cost IS NULL OR Acquisition_Cost='') null_cost,
--   SUM(Clicks IS NULL) null_clicks,
--   SUM(Conversion_Rate < 0 OR Conversion_Rate > 1) bad_rate
-- FROM campaign_raw;


-- -- 2 quick category check----

-- SELECT DISTINCT Channel_Used FROM campaign_raw;
-- SELECT DISTINCT Campaign_Type FROM campaign_raw;
-- SELECT DISTINCT Target_Audience FROM campaign_raw;
-- SELECT DISTINCT Company FROM campaign_raw;


-- -- 3 build the clean table 

-- -- SET SQL_SAFE_UPDATES = 0;

-- -- DROP TABLE IF EXISTS campaign_clean;
-- -- CREATE TABLE campaign_clean AS
-- -- SELECT Campaign_ID AS campaign_id,
-- --   TRIM(Company) AS company,
-- --   TRIM(Campaign_Type) AS campaign_type,
-- --   TRIM(Target_Audience) AS audience,
-- --   CAST(REPLACE(Duration,' days','') AS UNSIGNED) AS duration_days,
-- --   TRIM(Channel_Used) AS channel,
-- --   Conversion_Rate AS conv_rate,
-- --   CAST(REPLACE(REPLACE(Acquisition_Cost,'$',''),',','') AS DECIMAL(12,2)) AS spend,
-- --   ROI AS roas,
-- --   TRIM(Location) AS location,
-- --   TRIM(Language) AS language,
-- --   Clicks AS clicks,
-- --   Impressions AS impressions,
-- --   Engagement_Score AS engagement_score,
-- --   TRIM(Customer_Segment) AS customer_segment,
-- --   STR_TO_DATE(TRIM(REPLACE(Date,CHAR(13),'')),'%d-%m-%Y') AS campaign_date
-- -- FROM campaign_raw;

-- -- ALTER TABLE campaign_clean
-- --   ADD COLUMN conversions INT,
-- --   ADD COLUMN revenue DECIMAL(14,2);

-- -- UPDATE campaign_clean
-- -- SET conversions = ROUND(clicks * conv_rate),
-- --     revenue = ROUND(spend * roas, 2);

-- -- CREATE INDEX idx_ch ON campaign_clean(channel);
-- -- CREATE INDEX idx_dt ON campaign_clean(campaign_date);




-- -- 4-find the problem dates
-- SELECT Date, COUNT(*) AS n
-- FROM campaign_raw
-- WHERE STR_TO_DATE(TRIM(REPLACE(Date,CHAR(13),'')),'%d-%m-%Y') IS NULL
-- GROUP BY Date
-- LIMIT 20;

-- SELECT MIN(Date), MAX(Date),
--        MIN(LENGTH(Date)) AS min_len, MAX(LENGTH(Date)) AS max_len
-- FROM campaign_raw;


-- -- 5-- check a few raw values
-- SELECT Date, LENGTH(Date) FROM campaign_raw
-- ORDER BY Campaign_ID LIMIT 5;
-- SELECT Date, LENGTH(Date) FROM campaign_raw
-- ORDER BY Campaign_ID DESC LIMIT 5;


-- -- 6 run this full block again
-- SET SQL_SAFE_UPDATES = 0;

-- DROP TABLE IF EXISTS campaign_clean;
-- CREATE TABLE campaign_clean AS
-- SELECT Campaign_ID AS campaign_id,
--   TRIM(Company) AS company,
--   TRIM(Campaign_Type) AS campaign_type,
--   TRIM(Target_Audience) AS audience,
--   CAST(REPLACE(Duration,' days','') AS UNSIGNED) AS duration_days,
--   TRIM(Channel_Used) AS channel,
--   Conversion_Rate AS conv_rate,
--   CAST(REPLACE(REPLACE(Acquisition_Cost,'$',''),',','') AS DECIMAL(12,2)) AS spend,
--   ROI AS roas,
--   TRIM(Location) AS location,
--   TRIM(Language) AS language,
--   Clicks AS clicks,
--   Impressions AS impressions,
--   Engagement_Score AS engagement_score,
--   TRIM(Customer_Segment) AS customer_segment,
--   STR_TO_DATE(TRIM(REPLACE(Date,CHAR(13),'')),'%Y-%m-%d') AS campaign_date
-- FROM campaign_raw;

-- ALTER TABLE campaign_clean
--   ADD COLUMN conversions INT,
--   ADD COLUMN revenue DECIMAL(14,2);

-- UPDATE campaign_clean
-- SET conversions = ROUND(clicks * conv_rate),
--     revenue = ROUND(spend * roas, 2);

-- CREATE INDEX idx_ch ON campaign_clean(channel);
-- CREATE INDEX idx_dt ON campaign_clean(campaign_date);


-- -- 7- validate
-- SELECT COUNT(*) rows_kept, MIN(campaign_date) first_date,
--   MAX(campaign_date) last_date, SUM(campaign_date IS NULL) bad_dates,
--   SUM(spend IS NULL) null_spend, SUM(conversions IS NULL) null_conv
-- FROM campaign_clean;

-- SELECT * FROM campaign_clean LIMIT 10;


-- -- 8-overall kpi
-- SELECT SUM(impressions) impressions, SUM(clicks) clicks,
--   ROUND(SUM(clicks)/SUM(impressions)*100,2) ctr_pct,
--   SUM(conversions) conversions,
--   ROUND(SUM(spend)) spend, ROUND(SUM(revenue)) revenue,
--   ROUND(SUM(spend)/SUM(clicks),2) cpc,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas,
--   ROUND((SUM(revenue)-SUM(spend))/SUM(spend)*100,1) roi_pct
-- FROM campaign_clean;


-- -- 9 by channel
-- SELECT channel, COUNT(*) campaigns,
--   ROUND(SUM(spend)) spend, SUM(conversions) conversions,
--   ROUND(SUM(clicks)/SUM(impressions)*100,2) ctr_pct,
--   ROUND(SUM(spend)/SUM(clicks),2) cpc,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas
-- FROM campaign_clean
-- GROUP BY channel
-- ORDER BY roas DESC;

-- -- 10-by campaing type
-- SELECT campaign_type, COUNT(*) campaigns,
--   ROUND(SUM(spend)) spend, SUM(conversions) conversions,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas
-- FROM campaign_clean
-- GROUP BY campaign_type
-- ORDER BY roas DESC;

-- -- 11-by audience
-- SELECT audience, COUNT(*) campaigns,
--   ROUND(SUM(spend)) spend, SUM(conversions) conversions,
--   ROUND(SUM(clicks)/SUM(impressions)*100,2) ctr_pct,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas
-- FROM campaign_clean
-- GROUP BY audience
-- ORDER BY roas DESC;


-- -- 12-by month
-- SELECT DATE_FORMAT(campaign_date,'%Y-%m') ym,
--   ROUND(SUM(spend)) spend, ROUND(SUM(revenue)) revenue,
--   SUM(conversions) conversions,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas
-- FROM campaign_clean
-- GROUP BY ym ORDER BY ym;

-- -- 13
-- SELECT company, campaign_type, channel, COUNT(*) campaigns,
--   ROUND(SUM(spend)) spend,
--   ROUND(SUM(revenue)/SUM(spend),2) roas,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   RANK() OVER (ORDER BY SUM(revenue)/SUM(spend) DESC) rnk
-- FROM campaign_clean
-- GROUP BY company, campaign_type, channel
-- HAVING COUNT(*) >= 100
-- ORDER BY rnk;



-- SELECT campaign_id, company, campaign_type, channel, spend, conversions, roas
-- FROM campaign_clean ORDER BY roas DESC LIMIT 10;

-- SELECT campaign_id, company, campaign_type, channel, spend, conversions, roas
-- FROM campaign_clean ORDER BY roas ASC LIMIT 10;


-- SELECT
--  ROUND((AVG(spend*conversions)-AVG(spend)*AVG(conversions))
--   /(STDDEV_POP(spend)*STDDEV_POP(conversions)),3) corr_spend_conv,
--  ROUND((AVG(spend*revenue)-AVG(spend)*AVG(revenue))
--   /(STDDEV_POP(spend)*STDDEV_POP(revenue)),3) corr_spend_rev
-- FROM campaign_clean;

-- SELECT CASE WHEN spend<8000 THEN '1: under 8k'
--   WHEN spend<12000 THEN '2: 8k-12k'
--   WHEN spend<16000 THEN '3: 12k-16k'
--   ELSE '4: 16k+' END spend_band,
--   COUNT(*) campaigns,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas
-- FROM campaign_clean
-- GROUP BY spend_band ORDER BY spend_band;

-- -- 15-- compare by dimension
-- SELECT channel, COUNT(*) campaigns,
--   ROUND(SUM(spend)) spend, SUM(conversions) conv,
--   ROUND(SUM(clicks)/SUM(impressions)*100,2) ctr_pct,
--   ROUND(SUM(spend)/SUM(clicks),2) cpc,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND(SUM(revenue)/SUM(spend),2) roas,
--   ROUND(AVG(engagement_score),2) avg_engagement
-- FROM campaign_clean
-- GROUP BY channel
-- ORDER BY roas DESC;

-- -- 16-time analysis
-- SELECT DATE_FORMAT(campaign_date,'%Y-%m') ym,
--   ROUND(SUM(spend)) spend, ROUND(SUM(revenue)) revenue,
--   SUM(conversions) conv,
--   ROUND(SUM(revenue)/SUM(spend),2) roas,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   ROUND((SUM(revenue)-LAG(SUM(revenue)) OVER (ORDER BY DATE_FORMAT(campaign_date,'%Y-%m')))
--     /LAG(SUM(revenue)) OVER (ORDER BY DATE_FORMAT(campaign_date,'%Y-%m'))*100,1) revenue_mom_pct
-- FROM campaign_clean
-- GROUP BY ym ORDER BY ym;

-- -- 17-strongest and weakest campaigns
-- SELECT company, campaign_type, channel, COUNT(*) campaigns,
--   ROUND(SUM(spend)) spend,
--   ROUND(SUM(revenue)/SUM(spend),2) roas,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa,
--   RANK() OVER (ORDER BY SUM(revenue)/SUM(spend) DESC) rnk
-- FROM campaign_clean
-- GROUP BY company, campaign_type, channel
-- HAVING COUNT(*) >= 100
-- ORDER BY rnk;

-- -- 18-spend vs conversion and revenue
-- SELECT
--  ROUND((AVG(spend*conversions)-AVG(spend)*AVG(conversions))
--   /(STDDEV_POP(spend)*STDDEV_POP(conversions)),3) corr_spend_conv,
--  ROUND((AVG(spend*revenue)-AVG(spend)*AVG(revenue))
--   /(STDDEV_POP(spend)*STDDEV_POP(revenue)),3) corr_spend_rev
-- FROM campaign_clean;

-- SELECT CASE WHEN spend<8000 THEN '1: <8k'
--   WHEN spend<12000 THEN '2: 8-12k'
--   WHEN spend<16000 THEN '3: 12-16k'
--   ELSE '4: 16k+' END spend_band,
--   COUNT(*) campaigns, ROUND(SUM(revenue)/SUM(spend),2) roas,
--   ROUND(SUM(spend)/SUM(conversions),2) cpa
-- FROM campaign_clean GROUP BY spend_band ORDER BY spend_band;


-- -- 19 recommendation
-- WITH seg AS (
--   SELECT campaign_type, channel,
--     SUM(spend) spend, SUM(revenue)/SUM(spend) roas,
--     SUM(spend)/SUM(conversions) cpa,
--     SUM(clicks)/SUM(impressions) ctr
--   FROM campaign_clean GROUP BY campaign_type, channel),
-- bm AS (
--   SELECT SUM(revenue)/SUM(spend) b_roas, SUM(spend)/SUM(conversions) b_cpa,
--     SUM(clicks)/SUM(impressions) b_ctr FROM campaign_clean)
-- SELECT s.campaign_type, s.channel, ROUND(s.roas,2) roas, ROUND(s.cpa,2) cpa,
--   CASE WHEN s.roas > b.b_roas AND s.cpa < b.b_cpa THEN 'INCREASE'
--        WHEN s.roas < b.b_roas AND s.cpa > b.b_cpa THEN 'REDUCE'
--        ELSE 'OPTIMIZE' END action
-- FROM seg s CROSS JOIN bm b
-- ORDER BY s.roas DESC;


-- -- 20 views for power BI
-- CREATE OR REPLACE VIEW vw_campaign_fact AS
-- SELECT * FROM campaign_clean;

-- CREATE OR REPLACE VIEW vw_monthly AS
-- SELECT DATE_FORMAT(campaign_date,'%Y-%m-01') month_start, channel,
--   SUM(spend) spend, SUM(revenue) revenue, SUM(conversions) conversions,
--   SUM(clicks) clicks, SUM(impressions) impressions
-- FROM campaign_clean GROUP BY 1, 2;