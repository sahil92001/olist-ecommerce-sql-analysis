-- Olist E-Commerce SQL Analysis (BigQuery)
-- Dataset: Brazilian E-Commerce Public Dataset by Olist (Kaggle)

-- Q1: How many orders are there for each order status? (GROUP BY, COUNT)
SELECT 
  order_status, 
  COUNT(1) AS number_of_orders,
  ROUND(100*COUNT(1)/SUM(COUNT(1)) OVER(),3) AS percentage_of_orders
  
FROM `E_Commerce.Orders_dataset`
GROUP BY order_status
ORDER BY number_of_orders DESC;
-- Finding:found that around 97% orders are delivered which is maximum with only .62% orders canceles 
--         suggesting a high fulfillment rate.

-- Q2: How many orders were placed each month? (date functions, trends)
WITH monthly_orders AS  
  (
  SELECT 
  FORMAT_TIMESTAMP('%Y-%m' ,order_purchase_timestamp) as month,
  COUNT(1) as number_of_orders
  FROM `E_Commerce.Orders_dataset`
  GROUP BY month
  ),

  order_days AS(
              SELECT 
                DATE(order_purchase_timestamp) AS date_

              FROM `E_Commerce.Orders_dataset`
              GROUP BY date_
              ),

  days_per_month AS (             
          SELECT FORMAT_DATE('%Y-%m' ,order_days.date_) as month_, COUNT(1) as days
          FROM order_days
          GROUP BY month_
          )

SELECT monthly_orders.month, monthly_orders.number_of_orders, days_per_month.days, monthly_orders.number_of_orders/days_per_month.days as daily_order_rate
FROM monthly_orders
  INNER JOIN days_per_month
    ON days_per_month.month_=monthly_orders.month
ORDER BY monthly_orders.month;
-- Finding: Monthly orders grew from 800 on 2017-01 to 6512 on 2018-08 peaking at 2017-11 with 7544 orders. There is missing daily data at both start and end of the dataset 
--          so those results are not considered ,sharp daily order rate declined from 210 orders per day to 1.4 orders per day with likely culprit being data cutoff.

-- Q3: Which 10 product categories earn the most revenue? (multi-table joins, SUM, LIMIT)
WITH category_ as(  
  SELECT string_field_1 AS category_eng,product_id
  FROM `E_Commerce.Product_category_name_translation` as t
  INNER JOIN `E_Commerce.Products_dataset` as p
    ON t.string_field_0 = p.product_category_name
),
  delivered_items AS(
  SELECT di.product_id AS di_id,
        od.order_status ,
        di.price AS di_price
  FROM `E_Commerce.Orders_dataset` AS od
  
  INNER JOIN `E_Commerce.Order_items` AS di
    ON  od.order_id = di.order_id 
  WHERE od.order_status = 'delivered'

  ),

category_revenue AS 
                  (
SELECT category_.category_eng AS category,
        ROUND(SUM(delivered_items.di_price),2) AS revenue
FROM category_
INNER JOIN delivered_items
  ON delivered_items.di_id = category_.product_id
GROUP BY category_.category_eng
                    )
                    
SELECT category, revenue, ROUND(100*revenue/sum(revenue) OVER(),2) AS pct_revenue
FROM category_revenue
ORDER BY revenue DESC
LIMIT 10;
-- Q3 check: how much delivered revenue has no category?
WITH null_categories AS(
  SELECT product_id 
  FROM `E_Commerce.Products_dataset`
  WHERE product_category_name IS NULL
                        ),

  delivered_items AS(
  SELECT di.product_id AS di_id,
        od.order_status ,
        di.price AS di_price
  FROM `E_Commerce.Orders_dataset` AS od
  
  INNER JOIN `E_Commerce.Order_items` AS di
    ON  od.order_id = di.order_id 
  WHERE od.order_status = 'delivered'
  )


  SELECT ROUND(SUM(delivered_items.di_price)) AS uncategorized_revenue
  FROM delivered_items
  INNER JOIN null_categories
    ON delivered_items.di_id=null_categories.product_id;
-- Finding: Health beauty has highest revenue of 9.45% and toys is at number 10 with 3.61%, and total revenue of top 10 categories is 63.28%.
-- This finding is only for products that have defined categories those with null categories make up for around 170727 revenue which is around 1.3% of total 13.2M.

-- Q4: Which categories have the best and worst average review scores? (AVG, HAVING)
WITH category_ AS(  
  SELECT string_field_1 AS category_eng,product_id
  FROM `E_Commerce.Product_category_name_translation` AS t
  INNER JOIN `E_Commerce.Products_dataset` AS p
    ON t.string_field_0 = p.product_category_name
),

order_category AS(
  SELECT DISTINCT category_eng,order_id
  FROM category_ 
  INNER JOIN `E_Commerce.Order_items` AS order_items
    ON category_.product_id = order_items.product_id
),

order_reviews AS(
  SELECT category_eng,review_score
  FROM order_category
  INNER JOIN `E_Commerce.Order_reviews` AS reviews
    ON order_category.order_id = reviews.order_id
)

SELECT category_eng,ROUND(AVG(review_score),2) AS avg_review_score,COUNT(1) AS review_count
FROM order_reviews
GROUP BY category_eng
HAVING review_count>50
ORDER BY avg_review_score DESC;
-- Finding: books_general_interest has hightst score of 4.46 with 508 reviews and lowest is office_furniture with a score of 3.62 with 1268 reviews, minimum review threshold is of 50.
-- Note: Reviews are for orders rather than products so each order can have multiple categories which share the review, the status of order is deliberately not taken as a filter so ratings for cancled or undelivered orders is also included.


-- Q5: Which states have the most orders? (joining orders to customers)
SELECT c.customer_state, COUNT(1) AS total_orders, ROUND(100*COUNT(1)/SUM(COUNT(1)) OVER(), 2) AS order_percentage
FROM `E_Commerce.Orders_dataset` AS o
INNER JOIN `E_Commerce.Customers` AS c
  ON o.customer_id = c.customer_id

GROUP BY customer_state
ORDER BY total_orders DESC;
-- Finding: São Paulo (SP) has most orders at 41746 which is 41.98% of total orders. Top three states are São Paulo (SP),  Rio de Janeiro (RJ) and Minas Gerais (MG) which together account for 66.6% of total orders.


-- Q6: What is the average delivery time in days per state, and how often do orders arrive later than estimated? (date differences, CASE)
SELECT  
  c.customer_state,
  ROUND(AVG(TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_purchase_timestamp, HOUR)/24),2) AS delivery_days,
  ROUND(100*COUNT(CASE WHEN(TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date ,DAY)>0) THEN 1  END)/COUNT(1),1) AS delay_pct,
  COUNT(1) AS delivered_orders
  
FROM `E_Commerce.Orders_dataset`  AS o
INNER JOIN `E_Commerce.Customers` AS c
  ON o.customer_id=c.customer_id
WHERE order_delivered_customer_date IS NOT NULL 

GROUP BY c.customer_state 
ORDER BY delivery_days DESC;
-- Finding: *Shortest and longest*: The average delivery time was longest for Roraima (RR) at 29.36 days with 41 delivered orders and 12.2% delayed orders.While shortest is for São Paulo (SP) at 8.74 days with 40495 delivered orders and only 4.5% delayed orders.
-- Findings show that longer delivery doesn't necessarily mean more delays as seen in case of Amapá (AP) at 27.17 delivery days 
-- with only 3% delayed orders far below above national average of 6.8% suggest that Amapá (AP) is slow but rarely late.
-- Heighest delay rate of 21.4% belongs to Alagoas (AL) with 397 delivered orders and average delivery time of 24.52 days.
-- Every order with delivery date is considered including 6 canceled orders.
-- Any order delivered after estimated delivery date is considered as delayed order.


-- Q7: What share of total payment value does each payment type account for? (percentages, subquery or window function)
WITH grouped_payments AS(
  SELECT 
    payment_type AS payment_mode, 
    ROUND(CAST(SUM(payment_value) AS DECIMAL),2) AS total_payments

  FROM `E_Commerce.Order_payments`
  GROUP BY payment_type
)

SELECT 
  payment_mode,
  total_payments,
  ROUND(100*total_payments/SUM(total_payments) OVER(),2) AS pct_payment
FROM grouped_payments
WHERE payment_mode <> 'not_defined'
;
-- Finding: Credit card accounts for 78.34% of total payment value, followed by boleto at 17.92%, making up for 96.26% of total payment value. Voucher and debit card are at 2.37% and 1.36% respectively.
-- Not defined payments are excluded from analysis, and payments are not filtered by order status.



-- Q8: How many customers ordered more than once? (HAVING, CTE; use customer_unique_id)
WITH customer_orders AS(
  SELECT 
    c.customer_unique_id

  FROM `E_Commerce.Customers` AS c
  INNER JOIN `E_Commerce.Orders_dataset` AS o
    ON c.customer_id = o.customer_id
),
num_orders_c AS (
  SELECT 
    customer_unique_id, 
    COUNT(1) as num_orders
  FROM customer_orders
  GROUP BY customer_unique_id
  )

SELECT 
  COUNT(1) AS total_customers,
  COUNT(CASE WHEN num_orders_c.num_orders>1 THEN 1 END) AS ordered_more_than_once,--COUNTIF (num_orders_c.num_orders>1)
  ROUND(100*COUNT(CASE WHEN num_orders_c.num_orders>1 THEN 1 END)/COUNT(1),2) AS  reorder_pct

FROM num_orders_c;
-- Finding: 2,997 out of 96,096 ordered more than once which is around 3.1% of total unique customers, suggesting that most unique customers are one-time buyers.
-- Data suggests growth depedns on acquiring new customers rather than retaning customers.


-- Q9: Who are the top 5 sellers by revenue, and what are their average review scores? (multi-table join, CTE)
WITH revenue_per_seller AS(
  SELECT 
    seller_id,
    COUNT(1) AS items_sold,
    ROUND(SUM(price),2) AS revenue
  FROM `E_Commerce.Order_items` AS i
  INNER JOIN `E_Commerce.Orders_dataset` AS d
    ON i.order_id = d.order_id
  WHERE d.order_status = 'delivered'
  GROUP BY seller_id

),

clean_reviews AS(
  SELECT 
    r.order_id,
    i.seller_id,
    r.review_score
  FROM `E_Commerce.Order_reviews` AS r
  INNER JOIN `E_Commerce.Order_items` AS i
    ON r.order_id = i.order_id
  INNER JOIN `E_Commerce.Orders_dataset` AS d
    ON d.order_id = r.order_id
  WHERE d.order_status = 'delivered'
  GROUP BY r.order_id,i.seller_id,r.review_score
),

review_per_seller AS(
  SELECT 
    seller_id,
    ROUND(AVG(review_score),2) as rating,
    COUNT(1) AS review_count
  FROM clean_reviews
  GROUP BY seller_id
)


SELECT 
  ri.seller_id,
  re.items_sold,
  re.revenue,
  ROUND(100*re.revenue/SUM(re.revenue) OVER(),2) AS revenue_pct,
  ri.rating,
  ri.review_count
FROM review_per_seller AS ri
INNER JOIN revenue_per_seller AS re
  ON ri.seller_id = re.seller_id
ORDER BY  re.revenue DESC
LIMIT 5;
-- Finding: Top 5 sellers have average rating of 4.01 with average seller rating of 4.1, they make up for 7.71% of total revenue 
-- this means that marketplace is not dependent on few sellers. Top seller has rating of 4.15 with 1116 reviews.


-- Q10: What is the month-over-month revenue growth? (CTE, LAG window function)
WITH monthly_revenue AS( 
  SELECT 
    FORMAT_TIMESTAMP('%Y-%m',d.order_purchase_timestamp) AS month,
    ROUND(SUM(p.payment_value),2) AS revenue

  FROM `E_Commerce.Orders_dataset` AS d
  INNER JOIN `E_Commerce.Order_payments` AS p
    ON d.order_id = p.order_id
  WHERE d.order_status = 'delivered' AND p.payment_value >0
  GROUP BY month
  HAVING month > '2016-12' AND month < '2018-09'
),

growth AS(
  SELECT 
    month,
    LAG(revenue)OVER(ORDER BY month) as prev_revenue
  FROM monthly_revenue
)

SELECT 
  r.month,
  r.revenue,
  ROUND(r.revenue-g.prev_revenue, 2) AS growth_num,
  ROUND(100*(r.revenue-g.prev_revenue)/g.prev_revenue,2) AS growth_pct
FROM monthly_revenue AS r
INNER JOIN growth AS g
  ON r.month = g.month
ORDER BY r.month
-- Finding: Highest growth percentage is seen in october 2017 recording a growth of 112.72%. 
-- While heightst growth in term of increase in revenue number is seen in november 2017 with an increase of 402387.78 which is 2.8 times of the highest growth percentage.
-- Which means a small base can overstate the impact of growth.
-- Biggest drop of -26.9% is seen in december 2017.
-- Only months with consistent data are considered in analysis which are between 2017-01 to 2018-08.