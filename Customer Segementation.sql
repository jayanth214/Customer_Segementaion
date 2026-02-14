select max(transaction_date) from online_retail;

delete from online_retail where user_name is null and purchase_amount <= 0 limit 1000;

ALTER TABLE online_retail
ADD COLUMN transaction_date_clean DATE;

SET SQL_SAFE_UPDATES = 0;


UPDATE online_retail
SET transaction_date_clean = STR_TO_DATE(transaction_date, '%d-%m-%Y');

select * from online_retail;

create table customer_rfm as
select user_name, datediff('2024-12-31', max(transaction_date_clean)) as recency,
count(transaction_id) as frequency, sum(purchase_amount) as monetary from online_retail group by user_name;

create table customer_rfm_scores as
select *, ntile(4) over(order by recency asc) as recency_score,
ntile(4) over(order by frequency desc) as frequency_score,
ntile(4) over(order by monetary asc) as monetary_score
from customer_rfm;

create table customer_segement as
select *, (recency_score + frequency_score + monetary_score) as rfm_score,
case when (recency_score + frequency_score + monetary_score) >= 10 then 'Champions'
when (recency_score + frequency_score + monetary_score) between 7 and 9 then 'Loyal'
when (recency_score + frequency_score + monetary_score) between 4 and 6 then 'At risk'
else 'Low Value' end segment from customer_rfm_scores;

select segment, count(user_name) as customers from customer_segement group by segment;

/* revenue contibution per segment */
select segment, sum(monetary) as total_revenue from customer_segement
group by segment order by sum(monetary) desc;

/* Average spend per segment */
select segment, avg(monetary) from customer_segement group by segment;

select * from customer_segement;
