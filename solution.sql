-- TASK 1
create or replace function calculate_order_total(p_order_id int)
returns numeric
language sql
as $$
    select 
        coalesce(sum(quantity * price), 0) as order_total
    from order_items
    group by order_id
    having order_id = p_order_id
$$;

select * from calculate_order_total(3);

-- TASK 2
create or replace procedure create_order(p_customer_id int)
language sql
as $$
    insert into orders (customer_id, order_date, total_amount)
    select p_customer_id, now(), 0
    where exists (
        select 1 from customers where customer_id = p_customer_id
    )
$$;

call create_order(4);

-- TASK 3
create or replace procedure add_product_to_order(
    p_order_id int,
    p_product_id int,
    p_quantity int
)
language plpgsql
as $$
begin
    if p_quantity > 0 and exists (
        select 1 from products
        where product_id = p_product_id and stock_quantity >= p_quantity 
    ) then

        insert into order_items (order_id, product_id, quantity, price)
        select 
            p_order_id, 
            p_product_id, 
            p_quantity,
            price
        from products
        where product_id = p_product_id;

        update products
        set stock_quantity = stock_quantity - p_quantity
        where product_id = p_product_id;
    end if;
end;
$$;

call add_product_to_order(1, 1, 1);

-- TASK 4
create or replace function update_order_total()
returns trigger
language plpgsql
as $$
begin
    update orders
    set total_amount = (
        select coalesce(sum(quantity * price), 0)
        from order_items
        where order_id = new.order_id
    )
    where order_id = new.order_id;
    return new;
end;
$$;

create or replace trigger order_items_changed
after insert on order_items
for each row 
execute function update_order_total();

-- TASK 5
create or replace function update_order_log()
returns trigger
language plpgsql
as $$
begin
    insert into order_log (order_id, customer_id, action, log_date)
    values (new.order_id, new.customer_id, 'ADD', now());
    return new;
end;
$$;

create or replace trigger orders_changed
after insert on orders
for each row 
execute function update_order_log();

-- TASK 6
-- customers can be created
insert into customers (customer_id, full_name, email, balance)
values (5, 'Will Smith', 'will.smith.@example.com', 100);
select * from customers;

-- products can be created
insert into products (product_id, product_name, price, stock_quantity)
values (6, 'Headphones', 50, 5);
select * from products;

-- orders can be created using the procedure
call create_order(5);
select * from orders;

-- products can be added to orders using the procedure
call add_product_to_order(6, 6, 1);
select * from order_items;

-- order totals are updated automatically
select * from orders;

-- product stock decreases correctly
select * from products;

-- order creation is logged in `order_log`.
select * from order_log;

-- BONUS TASK 3
explain analyze
select
    oi.order_id,
    p.product_name,
    oi.quantity,
    oi.price,
    oi.quantity * oi.price as item_total
from order_items oi
join products p on oi.product_id = p.product_id
where oi.order_id = 1;