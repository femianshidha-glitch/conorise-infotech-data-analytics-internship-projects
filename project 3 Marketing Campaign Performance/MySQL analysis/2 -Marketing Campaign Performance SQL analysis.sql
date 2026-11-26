
USE marketing_analytics;

DROP TABLE IF EXISTS campaign_raw;

CREATE TABLE campaign_raw (
Campaign_ID INT,
Company VARCHAR(50),
Campaign_Type VARCHAR(50),
Target_Audience VARCHAR(50),
Duration VARCHAR(20),
Channel_Used VARCHAR(50),
Conversion_Rate DECIMAL(5,2),
Acquisition_Cost VARCHAR(20),
ROI DECIMAL(5,2),
Location VARCHAR(50),
Language VARCHAR(30),
Clicks INT,
Impressions INT,
Engagement_Score INT,
Customer_Segment VARCHAR(50),
Date VARCHAR(15)
);

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/marketing_campaign_dataset.csv'
INTO TABLE campaign_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM campaign_raw;