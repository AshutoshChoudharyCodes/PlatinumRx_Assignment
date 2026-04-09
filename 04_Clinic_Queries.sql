-- Q1: Revenue per sales channel
SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
GROUP BY sales_channel;

-- Q2: Top 10 customers
SELECT uid, SUM(amount) AS total_spent
FROM clinic_sales
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- Q3: Monthly revenue, expense, profit
SELECT 
    DATE_FORMAT(cs.datetime, '%Y-%m') AS month,
    SUM(cs.amount) AS revenue,
    IFNULL(SUM(e.amount), 0) AS expense,
    (SUM(cs.amount) - IFNULL(SUM(e.amount), 0)) AS profit
FROM clinic_sales cs
LEFT JOIN expenses e 
ON cs.cid = e.cid 
AND DATE_FORMAT(cs.datetime, '%Y-%m') = DATE_FORMAT(e.datetime, '%Y-%m')
GROUP BY month;