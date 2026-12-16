create table product_gap_stats as 
with user_timeline as (
	select 	order_id, 
			user_id, 
			order_number, 
			sum(coalesce(days_since_prior_order, 0)) over (partition by  user_id order by order_number) as day_index
	from orders
				),
purchases as (
	select t.user_id, op.product_id, t.order_number, t.day_index
	from order_products_all op
	join user_timeline t using (order_id)	
				),
gaps as (
	select 	product_id,
			day_index - lag(day_index) over w as days_gap,
			order_number - lag(order_number) over w as orders_gap
	from purchases
	window w as (partition by user_id, product_id order by order_number)
			)
select 	p.product_id, 
		p.product_name,
		d.department,
		count(*) as repurchases, 
		round(avg(days_gap), 1) as avg_days_between,
		round(avg(orders_gap), 1) as avg_orders_between
from gaps g
join products p using (product_id)
join departments d using (department_id)
where g.days_gap is not null
group by p.product_id, p.product_name, d.department;


-- which products are selling faster
select product_name, department, repurchases, avg_days_between, avg_orders_between
from product_gap_stats
where repurchases >=100
order by avg_days_between asc
limit 15;

-- which products are selling slower
select product_name, department, repurchases, avg_days_between, avg_orders_between
from product_gap_stats
where repurchases >=100
order by avg_days_between desc
limit 15;

-- department comparison
select department, sum(repurchases) as repurchases, round(sum(avg_days_between * repurchases)/ sum(repurchases), 1) as avg_days_between
from product_gap_stats
group by department
order by avg_days_between;