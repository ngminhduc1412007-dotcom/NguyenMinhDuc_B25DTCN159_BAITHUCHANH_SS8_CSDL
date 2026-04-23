CREATE DATABASE sales_management;
USE sales_management;

CREATE TABLE Customer (
	cus_id INT PRIMARY KEY AUTO_INCREMENT,
    cus_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    gender BIT NOT NULL,
    birth_date DATE
);

CREATE TABLE Category (
	cat_id INT PRIMARY KEY AUTO_INCREMENT,
    cat_name VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
	pro_id INT PRIMARY KEY AUTO_INCREMENT,
    pro_name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    cat_id INT NOT NULL,
    FOREIGN KEY (cat_id) REFERENCES Category(cat_id)
);

CREATE TABLE Orders (
	order_id INT PRIMARY KEY AUTO_INCREMENT,
    cus_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (cus_id) REFERENCES Customer(cus_id)
);

CREATE TABLE Order_Detail (
	order_id INT,
    pro_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, pro_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (pro_id) REFERENCES Product(pro_id)
);

INSERT INTO Category (cat_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thực phẩm');

INSERT INTO Customer (cus_name, email, gender, birth_date) VALUES
('Nguyễn Văn A', 'a@gmail.com', 1, '2000-05-10'),
('Trần Thị B', 'b@gmail.com', 0, '1998-03-15'),
('Lê Văn C', 'c@gmail.com', 1, '2002-07-20'),
('Phạm Thị D', 'd@gmail.com', 0, '1995-01-12'),
('Hoàng Văn E', 'e@gmail.com', 1, '2001-11-05');

INSERT INTO Product (pro_name, price, cat_id) VALUES
('Laptop', 20000000, 1),
('Điện thoại', 15000000, 1),
('Áo thun', 300000, 2),
('Quần jean', 500000, 2),
('Nồi cơm điện', 1200000, 3);

INSERT INTO Orders (cus_id, order_date) VALUES
(1, '2024-01-10'),
(2, '2024-02-15'),
(1, '2024-03-01'),
(3, '2024-03-05'),
(4, '2024-03-10');

INSERT INTO Order_Detail VALUES
(1, 1, 1, 20000000),
(1, 3, 2, 300000),
(2, 2, 1, 15000000),
(3, 4, 1, 500000),
(4, 5, 1, 1200000);

UPDATE Product
SET price = 18000000
WHERE pro_name = 'Laptop';

DELETE FROM Order_Detail
WHERE order_id = 4
AND pro_id = 5;

SELECT cus_name AS 'Họ tên', email AS 'Email',
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS 'Giới tính'
FROM Customer;

SELECT cus_name, YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT o.order_id, c.cus_name, o.order_date
FROM Orders o
INNER JOIN Customer c
ON o.cus_id = c.cus_id;

SELECT c.cat_name, COUNT(p.pro_id) AS total_products
FROM Category c
JOIN Product p
ON c.cat_id = p.cat_id
GROUP BY c.cat_id
HAVING COUNT(p.pro_id) >= 2;

SELECT *
FROM Product
WHERE price >
(
    SELECT AVG(price)
    FROM Product
);

SELECT *
FROM Customer
WHERE cus_id NOT IN
(
    SELECT cus_id
    FROM Orders
);

SELECT c.cat_name, SUM(od.quantity * od.unit_price) AS revenue
FROM Category c
JOIN Product p
ON c.cat_id = p.cat_id
JOIN Order_Detail od
ON p.pro_id = od.pro_id
GROUP BY c.cat_id
HAVING SUM(od.quantity * od.unit_price) >
(
    SELECT AVG(total_revenue) * 1.2
    FROM
    (
        SELECT SUM(quantity * unit_price) AS total_revenue
        FROM Order_Detail
        GROUP BY pro_id
    ) AS temp
);

SELECT *
FROM Product p
WHERE price =
(
    SELECT MAX(price)
    FROM Product
    WHERE cat_id = p.cat_id
);

SELECT cus_name
FROM Customer
WHERE cus_id IN
(
    SELECT cus_id
    FROM Orders
    WHERE order_id IN
    (
        SELECT order_id
        FROM Order_Detail
        WHERE pro_id IN
        (
            SELECT pro_id
            FROM Product
            WHERE cat_id =
            (
                SELECT cat_id
                FROM Category
                WHERE cat_name = 'Điện tử'
            )
        )
    )
);