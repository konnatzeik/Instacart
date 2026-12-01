-- eval_set distribution
select eval_set, count(*) as orders
from orders
group by eval_set;

-- distinct customers
select count(distinct user_id) as customers
from orders;

-- null per variable for orders table
select 
count(*) filter (where user_id is null) as null_user,
count(*) filter (where eval_set is null) as null_eval_set,
count(*) filter (where order_number is null) as null_order_number,
count(*) filter (where order_dow is null) as null_order_dow,
count(*) filter (where order_hour_of_day is null) as null_order_hour_of_day,
count(*) filter (where days_since_prior_order is null) as null_days_since_prior_order
from orders;

-- are the nulls in the days_since_prior_order only in the first order? 
select order_number = 1 as first_order, count(*) as orders, count(*) filter (where days_since_prior_order is null) as null_days
from orders
group by order_number =1;

-- ranges
select min(order_dow), max(order_dow),
min(order_hour_of_day), max(order_hour_of_day), 
min(days_since_prior_order), max(days_since_prior_order)
from orders;

-- orders without products per eval_set
select o.eval_set, count(*) as orders_without_products
from orders o
left join order_products_train t on t.order_id = o.order_id 
left join order_products_prior p on p.order_id = o.order_id 
where p.order_id is null 
	and t.order_id is null
group by o.eval_set;

-- products that were never bought
select product_id, product_name
from products p
where not exists (select 1 from order_products_prior pr where pr.product_id = p.product_id)
	and not exists (select 1 from order_products_train t where t.product_id = p.product_id)
;

--how many rows in order_products_prior/train whose order eval_set is not 'prior'/'train'
select count(*) as wrong_prior
from order_products_prior p join orders o using (order_id)
where o.eval_set <> 'prior';

select count(*) as wrong_train
from order_products_train t join orders o using (order_id)
where o.eval_set <> 'train';

--which day is order_dow = 0 
select order_dow, order_hour_of_day, count(*) as orders
from orders
group by order_dow, order_hour_of_day 
order by order_dow, order_hour_of_day;



