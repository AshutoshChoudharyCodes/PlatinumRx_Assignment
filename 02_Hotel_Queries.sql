-- Q1
SELECT user_id, room_no
FROM (
    SELECT user_id, room_no,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) AS rn
    FROM bookings
) t
WHERE rn = 1;

-- Q2
SELECT bc.booking_id,
       SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-11-01'
AND bc.bill_date < '2021-12-01'
GROUP BY bc.booking_id;

-- Q3
SELECT bc.bill_id,
       SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE DATE_FORMAT(bc.bill_date, '%Y-%m') = '2021-10'
GROUP BY bc.bill_id
HAVING total_amount > 1000;

-- Q4
SELECT month, item_id, total_qty, 'Most Ordered' AS type
FROM (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY total_qty DESC) AS rnk
    FROM (
        SELECT DATE_FORMAT(bill_date, '%Y-%m') AS month,
               item_id,
               SUM(item_quantity) AS total_qty
        FROM booking_commercials
        GROUP BY month, item_id
    ) t
) x
WHERE rnk = 1

UNION

SELECT month, item_id, total_qty, 'Least Ordered'
FROM (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY total_qty ASC) AS rnk
    FROM (
        SELECT DATE_FORMAT(bill_date, '%Y-%m') AS month,
               item_id,
               SUM(item_quantity) AS total_qty
        FROM booking_commercials
        GROUP BY month, item_id
    ) t
) y
WHERE rnk = 1;

-- Q5
SELECT *
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS rnk
    FROM (
        SELECT 
            b.user_id,
            bc.bill_id,
            DATE_FORMAT(bc.bill_date, '%Y-%m') AS month,
            SUM(i.item_rate * bc.item_quantity) AS bill_amount
        FROM booking_commercials bc
        JOIN bookings b ON bc.booking_id = b.booking_id
        JOIN items i ON bc.item_id = i.item_id
        GROUP BY b.user_id, bc.bill_id, month
    ) t
) x
WHERE rnk = 2;