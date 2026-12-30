# Overview
SQL analysis of a Brazilian e-commerce marketplace to understand order volume, product performance, customer satisfaction, and customer geography. Questions 1–5 are complete. Delivery performance, payment types, repeat customers, sellers, and revenue growth are in progress.



## Dataset
Brazilian E-Commerce Public Dataset by Olist (Kaggle): about 100,000 orders across several related tables (orders, customers, order items, products, reviews, and others). The data files are not included in this repo. Download them from Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce



## Tools
BigQuery (SQL), VS Code, Git/GitHub



## Business questions
1. Orders by status 
2. Orders per month 
3. Top 10 categories by revenue 
4. Review scores by category 
5. Orders by state 
6. Delivery time and late deliveries by state 
7. Payment type share
8. Repeat customers 
9. Top sellers by revenue and review score
10. Month-over-month revenue growth




## Limitations
- **Currency used**: Brazilian Real(BRL) and is consistent throughout
- **Incomplete months:** The first and last months of the dataset are incomplete (for example, 2018-09 has only 11 days of orders), so monthly trends are read from the full months in between.
- **Uncategorized products:**  Revenue findings cover only products that have a category and translation in the translation table. Products with no category or translation are excluded from category-level results. Products without category make up for around 170727 revenue which is around 1.3% of total 13.2M.



## Data notes
- **Review scores (Q4):** the reviews are considered per order so order can have multiple items and multiple categories which will share the same review.
- **Order status (Q4):** orders status is not filtered for delivered only so other status can bring down rating.
- **Minimum sample (Q4):** Minimum review per category is set to 50.
- **NULL Filter (Q6):** Filtered out null values and not by delivery status since some cancelled orders were delivered.
- **Late Arrivals (Q6):** Orders arriving later than estimated are considered to be late, rate is delayed orders divided by total orders.
- **Delivery metrics (Q6):** Delivery metrics use all orders with a recorded delivery date. This includes 6 cancelled orders with delivery dates, which is negligible.
- **Estimated delivery (Q6):** The estimates given in dataset are all measured at 0hrs of day so instead of using delayed hours and dividing by 24 I just used days.
- **Payment modes(Q7):** Not defined payments from the data set are not taken into account for this analysis
- **Status Filtering(Q8):** Orders are not filtered by status so any placed order is counted in both repeated buyer and total buyers even if order is cancelled.
- **Scope (Q8):** Results is within the dataset's period, which is around 2 years.
- **Items without reviews (Q9):** 5 sellers who made revenue but were not in reviews are not considered in analysis.
- **Average rating (Q9):** The average rating is average of each seller rather than each product, this is a deliberate choice.
- **Revenue (Q10):** Revenue is sum of price of all delivered orders. 
- **Data inconsistency (Q10):** Only months with consistent data are considered in analysis which are between 2017-01 to 2018-08 because some months have incomplete data.




## Key Findings
- **Q1** 97% orders are delivered which is maximum with only .62% orders cancelled suggesting a high fulfilment rate.
- **Q2** Monthly orders grew from 800 on 2017-01 to 6512 on 2018-08 peaking at 2017-11 with 7544 orders.
- **Q3** Health beauty has highest revenue of 9.45% and toys is at number 10 with 3.61%, and total revenue of top 10 categories is 63.28%.
- **Q4** books_general_interest has highest score of 4.46 with 508 reviews and lowest is office_furniture with a score of 3.62 with 1268 reviews
- **Q5** São Paulo (SP) has most orders at 41746 which is 41.98% of total orders. Top three states are São Paulo (SP),  Rio de Janeiro (RJ) and Minas Gerais (MG) which together account for 66.6% of total orders.
- **Q6** Findings show that longer delivery doesn't necessarily means more delays. *National average* delivery time is 12.09 days and national delay percentage is 6.8%
- **Q7** Credit card accounts for 78.34% of total payment value, followed by boleto at 17.92%, making up for 96.26% of total payment value. Voucher and debit card are at 2.37% and 1.36% respectively.
- **Q8** 2997 out of 96096 ordered more than once which is around 3.1% of total customers, suggesting that most customers are one-time buyers. 
- **Q9** Average rating is 4.1, top 5 sellers make up for 7.71% of total revenue with average rating of 4.01.
- **Q10**  Highest growth percentage is seen in october 2017 recording a growth of 112.72%. Biggest drop of -26.9% is seen in december 2017.
- Found that the top 10 product categories generate 63% of delivered revenue, São Paulo accounts for 42% of orders, and only 3.1% of customers ordered more than once, pointing to retention as a growth gap.


## SQL skills used
Multi Table JOINS, Aggregation, CTE, Window Functions, GROUP BY/HAVING, Date Functions, Distinct, CASE, LAG


## Repository contents
- .gitignore ignoring all csv files
- Queries contaning main queries used and results
- Readme contaning data limitations ,questions answered and results 




## How to reproduce
1. Download the dataset from the Kaggle link above
2. Import the CSV files into BigQuery as separate tables
3. Run the queries in `queries.sql`