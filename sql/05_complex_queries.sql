-- 1. progress of customer's order frequency (5 customer sample)
select user_id, order_number, days_since_prior_order,
		sum(days_since_prior_order) over (partition by user_id order by order_number) as cumulative_days,
		round(AVG(days_since_prior_order) over (partition by user_id order by order_number
				rows between 2 preceding and current row),1) as moving_avg_gap
from orders
where user_id <=5
order by user_id, order_number;


-- 2. Does the order getting bigger when the customer becomes regular?
with basket as (
	select order_id, count(*) as items
	from order_products_all
	group by order_id
)
select o.order_number, round(avg(b.items), 2) as avg_items, count(*) as orders
from orders o
join basket b using (order_id)
where o.order_number <=20
group by o.order_number 
order by o.order_number ;


-- 3. customer segmentation
create view customer_segments as 
with user_stats as (
	select user_id, count(*) as total_orders, round(avg(days_since_prior_order), 1) as avg_gap_days
	from orders
	group by user_id
)
select *, ntile(4) over (order by total_orders desc) as frequency_quartile
from user_stats;

-- group profile
select 	frequency_quartile, 
		count(*) as customers, 
		round(avg(total_orders), 1) as avg_orders,  
		round(avg(avg_gap_days), 1) as avg_gap_days
from customer_segments
group by frequency_quartile 
order by frequency_quartile ;


-- 4. which products are bought together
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
		limit 20;
