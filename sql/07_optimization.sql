analyze;

-- Optimization for product_id
-- before
explain (analyze, buffers)
select count(*) from order_products_prior where product_id = 24852;

-- index creation
create index idx_prior_product on order_products_prior (product_id);
create index idx_train_product on order_products_train (product_id);
analyze order_products_prior;
analyze order_products_train;

-- after
explain (analyze, buffers)
select count(*) from order_products_prior where product_id = 24852;


-- Optimization for orders
-- before
explain (analyze, buffers)
select * 
from orders 
where user_id=1234 
order by order_number;

-- index creation user_id, order_number
create index idx_orders_user on orders (user_id, order_number);
analyze orders;

-- after
explain (analyze, buffers)
select * 
from orders
where user_id = 1234 
order by order_number;

-- optimization for query 2 from 05_complex_queries
explain (analyze, buffers)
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

create materialized view order_basket_size as 
select order_id, count(*) as items
from order_products_all
group by order_id;

create index idx_basket_order on order_basket_size (order_id);
analyze order_basket_size;

explain (analyze, buffers)
select o.order_number, round(avg(b.items), 2) as avg_items, count(*) as orders
from orders o
join order_basket_size b using (order_id)
where o.order_number <=20
group by o.order_number 
order by o.order_number ;

-- optimization for query 4 from 05_complex_queries
explain (analyze, buffers)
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