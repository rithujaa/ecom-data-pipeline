CREATE DATABASE IF NOT EXISTS ecom;

CREATE TABLE IF NOT EXISTS ecom.gold_comprehensive
USING DELTA
LOCATION "/mnt/delta/tables/gold/ecom_one_big_table";

SELECT * FROM ecom.gold_comprehensive LIMIT 20;

SELECT COUNT(*) AS rows FROM ecom.gold_comprehensive;

--Country-level KPI summary
SELECT
  Country,
  COUNT(*)                                         AS user_rows,          -- number of user rows in gold
  AVG(`Users_productsSold`)                        AS avg_user_sold,
  AVG(`Users_productsWished`)                      AS avg_user_wished,
  AVG(CASE WHEN Users_hasanyapp THEN 1 ELSE 0 END) AS app_adoption_rate,
  AVG(`Users_socialnbfollowers`)                   AS avg_followers,
  SUM(`Countries_Sellers`)                         AS sellers,
  SUM(`Countries_TopSellers`)                      AS top_sellers,
  SUM(`Buyers_Total`)                              AS buyers_total,
  SUM(`Buyers_Top`)                                AS buyers_top,
  SAFE_DIVIDE(SUM(`Countries_TopSellers`), NULLIF(SUM(`Countries_Sellers`),0)) AS top_seller_ratio,
  SAFE_DIVIDE(SUM(`Buyers_Top`), NULLIF(SUM(`Buyers_Total`),0))                 AS top_buyer_ratio
FROM ecom.gold_comprehensive
GROUP BY Country
ORDER BY buyers_total DESC NULLS LAST
LIMIT 50;

--Wish → Sold efficiency (per country)
SELECT
  Country,
  AVG(`Users_productsWished`) AS avg_wished,
  AVG(`Users_productsSold`)   AS avg_sold,
  CASE WHEN AVG(`Users_productsWished`) = 0 THEN NULL
       ELSE AVG(`Users_productsSold`) / AVG(`Users_productsWished`)
  END AS wish_to_sold_ratio
FROM ecom.gold_comprehensive
GROUP BY Country
HAVING AVG(`Users_productsWished`) IS NOT NULL
ORDER BY wish_to_sold_ratio DESC NULLS LAST
LIMIT 20;

--Seller productivity leaderboard
SELECT
  Country,
  AVG(`Sellers_MeanProductsSold`)     AS mean_sold,
  AVG(`Sellers_MeanProductsListed`)   AS mean_listed,
  CASE WHEN AVG(`Sellers_MeanProductsListed`) = 0 THEN NULL
       ELSE AVG(`Sellers_MeanProductsSold`) / AVG(`Sellers_MeanProductsListed`)
  END AS productivity_ratio
FROM ecom.gold_comprehensive
GROUP BY Country
ORDER BY productivity_ratio DESC NULLS LAST
LIMIT 20;

--Buyer gender mix (find imbalances)
SELECT
  Country,
  SUM(`Buyers_Female`) AS female_buyers,
  SUM(`Buyers_Male`)   AS male_buyers,
  CASE WHEN SUM(`Buyers_Male`) = 0 THEN NULL
       ELSE CAST(SUM(`Buyers_Female`) AS DOUBLE) / SUM(`Buyers_Male`)
  END AS female_to_male_ratio
FROM ecom.gold_comprehensive
GROUP BY Country
ORDER BY female_to_male_ratio DESC NULLS LAST
LIMIT 20;

--App adoption by account age group
SELECT
  `Users_account_age_group`,
  AVG(CASE WHEN Users_hasanyapp THEN 1 ELSE 0 END) AS app_adoption_rate,
  COUNT(*) AS n
FROM ecom.gold_comprehensive
GROUP BY `Users_account_age_group`
ORDER BY n DESC;

--Rank countries by multiple signals
WITH country_metrics AS (
  SELECT
    Country,
    AVG(CASE WHEN Users_hasanyapp THEN 1 ELSE 0 END) AS app_rate,
    AVG(`Users_productsSold`)                         AS avg_sold,
    SUM(`Buyers_Total`)                               AS buyers_total
  FROM ecom.gold_comprehensive
  GROUP BY Country
)
SELECT
  Country,
  app_rate,
  avg_sold,
  buyers_total,
  DENSE_RANK() OVER (ORDER BY app_rate DESC)   AS rk_app,
  DENSE_RANK() OVER (ORDER BY avg_sold DESC)   AS rk_sold,
  DENSE_RANK() OVER (ORDER BY buyers_total DESC) AS rk_buyers
FROM country_metrics
ORDER BY rk_app + rk_sold + rk_buyers ASC, buyers_total DESC
LIMIT 25;

--Create a reusable View for BI/Power users
CREATE OR REPLACE VIEW ecom.v_country_summary AS
SELECT
  Country,
  COUNT(*)                                         AS user_rows,
  AVG(`Users_productsSold`)                        AS avg_user_sold,
  AVG(`Users_productsWished`)                      AS avg_user_wished,
  AVG(CASE WHEN Users_hasanyapp THEN 1 ELSE 0 END) AS app_adoption_rate,
  AVG(`Users_socialnbfollowers`)                   AS avg_followers,
  SUM(`Countries_Sellers`)                         AS sellers,
  SUM(`Countries_TopSellers`)                      AS top_sellers,
  SUM(`Buyers_Total`)                              AS buyers_total,
  SUM(`Buyers_Top`)                                AS buyers_top
FROM ecom.gold_comprehensive
GROUP BY Country;


