--drop table if exists order_products_train, order_products_prior, orders, products, departments, aisles;

create table aisles(
	aisle_id INT primary key,
	aisle text not null
	);

create table departments (
  department_id int primary key,
  department    text not null
);

create table products(
	product_id int primary key,
	product_name text not null,
	aisle_id int references aisles(aisle_id),
	department_id int references departments(department_id)
);


create table orders (
	order_id int primary key,
	user_id int not null,
	eval_set text, 
	order_number int,
	order_dow smallint, 
	order_hour_of_day smallint, 
	days_since_prior_order numeric(4,1)
);

create table order_products_prior (
	order_id int, 
	product_id int, 
	add_to_cart_order int, 
	reordered smallint
);

create table order_products_train (
	order_id int, 
	product_id int, 
	add_to_cart_order int, 
	reordered smallint
);


