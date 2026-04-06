create table products(
	product_id serial primary key,
	name varchar(50),
	stock int
);

create table sales(
	sale_id serial primary key,
	product_id int references products(product_id),
	quantity int
);

create or replace function sale_insert()
returns trigger as $$
declare 
	current_stock int;
begin
	select stock into current_stock 
	from products
	where product_id = new.product_id;

	if current_stock is null then
		raise exception 'Sản phẩm không tồn tại';
	end if;

	if new.quantity > current_stock then
		raise exception 'Không đủ hàng trong kho! Còn lại: %', current_stock;
	end if;

	update products 
	set stock = stock - new.quantity
	where product_id = new.product_id;

	return new;
end;
$$ language plpgsql

create trigger trg_sale_insert
before insert on sales
for each row
execute function sale_insert();

-- Thêm sản phẩm
insert into products(name, stock) values 
('Laptop', 10),
('Mouse', 50);

insert into sales(product_id, quantity) values 
(1, 5);
insert into sales(product_id, quantity)values
(1, 10);

-- Thêm trigger
create or replace function update_stock_after_sale()
returns trigger as $$
begin
    update products
    set stock = stock - new.quantity
    where product_id = new.product_id;

    return new;
end;
$$ language plpgsql;

create trigger trg_after_sale_insert
after insert on sales
for each row
execute function update_stock_after_sale();

insert into sales(product_id, quantity) values (1, 3);

select * from products;