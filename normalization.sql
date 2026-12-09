select * from sales_data sd 

select COLUMN_NAME,DATA_TYPE,IS_NULLABLE
from information_schema.COLUMNS
where Table_name='sales_data';
-- 1nf
create table sales_data_1NF(
row_id INT PRIMARY KEY,
order_id INT,
order_date DATE,
customer_id INT,
customer_name VARCHAR(100),
customer_email VARCHAR(100),
customer_phone VARCHAR(20),
customer_city VARCHAR(50),
customer_state VARCHAR(50),
customer_country VARCHAR(50),
product_id INT,
product_name VARCHAR(100),
product_category VARCHAR(50),
unit_price DECIMAL(10,2),
supplier_id INT,
supplier_name VARCHAR(100),
supplier_country VARCHAR(50),
employee_id INT,
employee_name VARCHAR(100),
employee_dept VARCHAR(50),
quantity INT,
discount_pct DECIMAL(5,2),
total_amount DECIMAL(10,2),
payment_method VARCHAR(30),
order_status VARCHAR(20),
shipping_date DATE NULL
);
INSERT INTO sales_data_1NF
SELECT *
FROM sales_data;

Alter table sales_data_1NF 
modify column customer_country varchar(100);

select * from sales_data_1NF;
select distinct (order_id )

-- 2nf 
create TABLE products_2nf(
product_id INT primary key ,
product_name VARCHAR(100),
product_category VARCHAR(50),
unit_price DECIMAL(10,2),
supplier_id INT,
supplier_name VARCHAR(100),
supplier_country VARCHAR(50)
);
insert into products_2nf
select distinct product_id,product_name, product_category, unit_price,supplier_id,supplier_name,supplier_country from sales_data;
select * from products_2nf


CREATE TABLE order_2nf (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    customer_phone VARCHAR(20),
    customer_city VARCHAR(50),
    customer_state VARCHAR(50),
    customer_country VARCHAR(50),
    payment_method VARCHAR(30),
    order_status VARCHAR(20)
);
insert into order_2nf
select distinct
order_id,order_date,customer_id,customer_name,customer_email,
customer_phone,customer_city,customer_state,customer_country,payment_method,order_status
from sales_data_1NF;

alter table order_2nf modify customer_country varchar(100)
select * from order_2nf



create table order_item_2nf(
row_id int PRIMARY KEY,
order_id int,
product_id int,
quantity INT,
discount_pct DECIMAL(5,2),
total_amount DECIMAL(10,2),
shipping_date DATE NULL,
foreign key(order_id) references order_2nf (order_id),
foreign key(product_id) references products_2nf (product_id)
);
insert into order_item_2nf 
select distinct row_id, order_id,product_id,quantity,discount_pct,total_amount,shipping_date
from sales_data_1NF 
select * from order_item_2nf 

/*SELECT
    customer_id,
    COUNT(DISTINCT customer_name) AS names,
    COUNT(DISTINCT customer_email) AS emails,
    COUNT(DISTINCT customer_phone) AS phones,
    COUNT(DISTINCT customer_city) AS cities
FROM sales_data_1NF
GROUP BY customer_id
HAVING names > 1
    OR emails > 1
    OR phones > 1
    OR cities > 1;
SELECT
    supplier_id,
    COUNT(DISTINCT supplier_name) AS names,
    COUNT(DISTINCT supplier_country) AS countries
FROM sales_data_1NF
GROUP BY supplier_id
HAVING names > 1 OR countries > 1;*/

-- 3nf 

create table customer_3nf(
customer_id INT primary key,
customer_name VARCHAR(100),
customer_email VARCHAR(100),
customer_phone VARCHAR(20),
customer_city VARCHAR(50),
customer_state VARCHAR(50),
customer_country VARCHAR(100)
);
INSERT into customer_3nf 
select distinct customer_id, customer_name,customer_email,customer_phone,
customer_city,customer_state,customer_country
from sales_data_1NF 
select * from customer_3nf


create table supplier_3nf(
supplier_id INT PRIMARY KEY ,
supplier_name VARCHAR(100),
supplier_country VARCHAR(50)
);
                                                    
INSERT INTO supplier_3nf 
select distinct supplier_id,supplier_name,supplier_country
from sales_data_1NF

select * from supplier_3nf


CREATE TABLE employee_3nf(
employee_id int PRIMARY KEY,
employee_name VARCHAR(100),
employee_dept VARCHAR(100)
);
insert into employee_3nf 
select distinct employee_id,employee_name,employee_dept
from sales_data_1NF 
select * from employee_3nf 

/*SELECT COUNT(distinct employee_id)
FROM sales_data_1NF;*/ 


CREATE TABLE product_3nf(
product_id INT PRIMARY KEY,
product_name VARCHAR(100),
product_category VARCHAR(50),
supplier_id INT,
foreign key(supplier_id) references supplier_3nf(supplier_id)
)

INSERT INTO product_3nf
select distinct product_id,product_name,product_category,supplier_id
from sales_data_1NF 
select * from product_3nf
/*select count(distinct product_id) from sales_data_1NF */

CREATE TABLE order_3nf(
order_id int primary key,
order_date DATE,
customer_id INT,
employee_id INT,
payment_method VARCHAR(30),
order_status VARCHAR(50),
FOREIGN KEY(customer_id) references customer_3nf(customer_id),
FOREIGN KEY(employee_id) references employee_3nf(employee_id)
);

INSERT INTO order_3nf 
select distinct order_id,order_date,customer_id,employee_id,payment_method,order_status
from sales_data_1NF 
select * from order_3nf

CREATE TABLE order_item_3nf(
row_id int PRIMARY KEY,
order_id int,
product_id int,
unit_price DECIMAL(10,2),
quanity int,
discount_pct DECIMAL(5,2),
total_amount DECIMAL(10,2),
FOREIGN KEY(order_id) references order_3nf(order_id),
FOREIGN KEY(product_id) references product_3nf(product_id)
);

INSERT INTO order_item_3nf
select distinct row_id,order_id,product_id,unit_price,quantity,discount_pct,total_amount
from sales_data_1NF 

select * from order_item_3nf

CREATE TABLE shipment_3nf (
 shipment_id INT AUTO_INCREMENT PRIMARY KEY,
 row_id INT,
 shipping_date DATE,
 FOREIGN KEY (row_id) REFERENCES order_item_3nf(row_id)
);


INSERT INTO shipment_3nf(row_id,shipping_date)
SELECT DISTINCT row_id,shipping_date
FROM sales_data_1NF
WHERE shipping_date IS NOT NULL;
select * from shipment_3nf



-- ALL DATA ACCESS 

SELECT * FROM customer_3nf
SELECT * FROM supplier_3nf 
SELECT * FROM employee_3nf 
SELECT * FROM product_3nf 
SELECT * FROM order_3nf 
SELECT * FROM order_item_3nf 
SELECT * FROM shipment_3nf 

/*Explanation of each relationship
1. Customer - Order: One customer can place multiple orders, but each order belongs to one customer.
2. Employee -Order: One employee can handle multiple orders, but each order is assigned to one employee.
3. Supplier - Product: One supplier can supply multiple products, but each product is assigned to one supplier in your current design.
4. Order - Order Item: One order can contain multiple order items, but each order item belongs to one order.
5. Product - Order Item: One product can appear in multiple order items, but each order item refers to one product.
6. Order Item - Shipment: One order item can have zero or one shipment record in your current design.*/
