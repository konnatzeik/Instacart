
-- 10 most common products
with order_products_all as (
	select order_id, product_id, add_to_cart_order, reordered 
    from order_products_prior
    union all
    select order_id, product_id, add_to_cart_order, reordered 
    from order_products_train
)

select p.product_name, p.product_id, count(*) as times_ordered
from order_products_all op
join products p using (product_id)
group by p.product_name, p.product_id
order by times_ordered desc
limit 10;


--orders by hour of day
select order_hour_of_day, count(*) as orders
from orders
group by order_hour_of_day;

-- average basket size (items per order)
with order_products_all as(
select order_id from order_products_prior
union all
select order_id from order_products_train
),
order_sizes as (
select distinct order_id, count(*) over (partition by order_id) as items
from order_products_all
)
select round(avg(items),2) as avg_basket_size
from order_sizes;

-- reorder rate and volume by department
with order_products_all as(
select product_id, reordered from order_products_prior
union all
select product_id, reordered from order_products_train
)
select d.department_id, d.department, count(*) as items_ordered, round(100.0 * avg(op.reordered), 1) as reorder_pct
from order_products_all op
join products p using (product_id)
join departments d using (department_id)
group by d.department_id, d.department
order by reorder_pct desc;

--top 3 products in each department
with product_counts as (
	select d.department, p.product_name, count(*) as times_ordered
	from order_products_all opa
	join products p using (product_id)
	join departments d using (department_id)
	group by d.department, p.product_name 
	),
ranked as (
	select *, rank() over (partition by department order by times_ordered desc) as rank
	from product_counts
	)
select department, product_name, times_ordered, rank
from ranked 
where rank <=3
order by department, rank;


-- Distribution of days between orders
select days_since_prior_order, count(*) as orders
from orders
where days_since_prior_order is not null 
group by days_since_prior_order;