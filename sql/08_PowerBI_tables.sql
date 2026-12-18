create table dim_products as
select p.product_id, p.product_name, a.aisle, d.department
from products p
join aisles a using (aisle_id)
join departments d using (department_id);



create table dim_day as 
select * from (values
	(0, 'Saturday', TRUE),
  	(1, 'Sunday',   TRUE),
  	(2, 'Monday',   FALSE),
  	(3, 'Tuesday',  FALSE),
  	(4, 'Wednesday',FALSE),
  	(5, 'Thursday', FALSE),
  	(6, 'Friday',   FALSE)
) as t(order_dow, day_name, is_weekend);



-- Products per day
create table fact_product_dow as
select op.product_id, o.order_dow, count(*) as items, sum(op.reordered) as reordered_items
from order_products_all op
join orders o using (order_id)
group by op.product_id, o.order_dow;



-- Orders per day/hour
create table fact_orders_dow_hour as 
select order_dow, order_hour_of_day, count(*) as orders
from orders
where eval_set <> 'test'
group by order_dow, order_hour_of_day;



create table bi_basket_by_order_number as
select o.order_number, round(avg(b.items),2) as avg_items, count(*) as orders
from orders o 
join order_basket_size b using (order_id)
where o.order_number <=20
group by o.order_number;


create table bi_days_gap as
select days_since_prior_order::int as days_gap, count (*) as orders
from orders
where days_since_prior_order is not null and eval_set <> 'test'
group by days_since_prior_order::int;


create table bi_customer_segments as 
select frequency_quartile, count(*) as customers,round(avg(total_orders), 1) as avg_orders, round(avg(avg_gap_days),1) as avg_gap_days
from customer_segments
group by frequency_quartile;


-- 50 most common product pairs
create table bi_product_pairs as 
with top_products as (
select product_id
from order_products_all
group by product_id
order by count(*) desc
limit 50
),
basket as (
	select op.order_id, op.product_id
	from order_products_all op
	join top_products using (product_id)
	)
select 	p1.product_name as product_a,
		p2.product_name as product_b,
		count(*) as orders_together
		from basket a
		join basket b on a.order_id = b.order_id and a.product_id < b.product_id
		join products p1 on p1.product_id=a.product_id
		join products p2 on p2.product_id=b.product_id
		group by p1.product_name, p2.product_name
		order by orders_together desc
		limit 50;
