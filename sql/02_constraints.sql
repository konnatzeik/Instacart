alter table order_products_train add primary key (order_id, product_id);
alter table order_products_train add foreign key (order_id) references orders(order_id);
alter table order_products_train add foreign key (product_id) references products(product_id);

alter table order_products_prior add primary key (order_id, product_id);
alter table order_products_prior add foreign key (order_id) references orders(order_id);
alter table order_products_prior add foreign key (product_id) references products(product_id);