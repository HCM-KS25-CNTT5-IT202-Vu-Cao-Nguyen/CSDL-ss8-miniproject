CREATE DATABASE global_multi_purpose_e_commerce_store_db;
USE global_multi_purpose_e_commerce_store_db;

DROP TABLE IF EXISTS Order_detail;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Categoris;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    phone       VARCHAR(15) NOT NULL UNIQUE,
    address     VARCHAR(255)
);

CREATE TABLE Category (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    description   TEXT
);

CREATE TABLE Product (
    product_id   INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150) NOT NULL,
    price        DECIMAL(15,2) NOT NULL,
    stock        INT DEFAULT 0,
    category_id  INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id    INT PRIMARY KEY AUTO_INCREMENT,
    order_date  DATETIME DEFAULT CURRENT_TIMESTAMP,
    total       DECIMAL(15,2),
    status      VARCHAR(50) DEFAULT 'pending',
    customer_id INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);


CREATE TABLE Order_Detail (
    detail_id  INT PRIMARY KEY AUTO_INCREMENT,
    quantity   INT NOT NULL,
    unit_price DECIMAL(15,2) NOT NULL,
    order_id   INT,
    product_id INT,
    FOREIGN KEY (order_id)   REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer VALUES
(1, 'Nguyễn Văn An',   'an.nguyen@gmail.com',   '0901234567', 'Hà Nội'),
(2, 'Trần Thị Bình',   'binh.tran@gmail.com',   '0912345678', 'TP.HCM'),
(3, 'Lê Văn Cường',    'cuong.le@gmail.com',    '0923456789', 'Đà Nẵng'),
(4, 'Phạm Thị Dung',   'dung.pham@gmail.com',   '0934567890', 'Cần Thơ'),
(5, 'Hoàng Văn Em',    'em.hoang@gmail.com',    '0945678901', 'Hải Phòng');

INSERT INTO Category VALUES
(1, 'Điện thoại',          'Các loại điện thoại di động'),
(2, 'Laptop',              'Máy tính xách tay'),
(3, 'Máy tính bảng',       'Tablet các hãng'),
(4, 'Phụ kiện',            'Tai nghe, sạc, ốp lưng'),
(5, 'Đồng hồ thông minh',  'Smartwatch các loại');

INSERT INTO Product VALUES
(1, 'iPhone 15 Pro',      27990000, 50,  1),
(2, 'Samsung Galaxy S24', 22990000, 40,  1),
(3, 'MacBook Air M3',     32990000, 20,  2),
(4, 'iPad Pro 12.9',      28990000, 30,  3),
(5, 'AirPods Pro',         6490000, 100, 4);

INSERT INTO Orders VALUES
(1, '2024-01-10 09:00:00', 27990000,  'completed', 1),
(2, '2024-01-15 14:30:00', 45980000,  'completed', 2),
(3, '2024-02-01 10:00:00', 32990000,  'shipping',  3),
(4, '2024-02-10 16:00:00', 6490000,   'pending',   4),
(5, '2024-03-05 08:00:00', 51980000,  'completed', 5);

INSERT INTO Order_Detail VALUES
(1, 1, 27990000, 1, 1),
(2, 2, 22990000, 2, 2),
(3, 1, 32990000, 3, 3),
(4, 1,  6490000, 4, 5),
(5, 1, 28990000, 5, 4),
(6, 1, 22990000, 5, 2);

-- Cách 1 — Correlated Subquery: Tham chiếu bên ngoài
SELECT p.product_id, p.product_name, p.price, p.category_id
FROM Product p
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p.category_id
);
-- Cách 2 — Subquery với IN: So sánh nhiều cột
SELECT p.product_id, p.product_name, p.price, p.category_id
FROM Product p
WHERE (p.category_id, p.price) IN (
    SELECT category_id, MAX(price)
    FROM Product
    GROUP BY category_id
);
       
-- Cách 1 — Lồng 4 cấp với IN:
SELECT full_name
FROM Customer
WHERE customer_id IN (                          -- cấp 1
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (                         -- cấp 2
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (                   -- cấp 3
            SELECT product_id
            FROM Product
            WHERE category_id IN (              -- cấp 4
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện thoại'
            )
        )
    )
    AND status = 'completed'                    -- điều kiện VIP
)
AND customer_id IN (
    SELECT customer_id
    FROM Orders
    GROUP BY customer_id
    HAVING COUNT(order_id) >= 2                 -- đã mua từ 2 đơn trở lên
);
-- Cách 2 — EXISTS lồng nhiều cấp:
SELECT full_name
FROM Customer c
WHERE EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.customer_id = c.customer_id         -- correlated cấp 1
    AND o.status = 'completed'
    AND EXISTS (
        SELECT 1
        FROM Order_Detail od
        WHERE od.order_id = o.order_id          -- correlated cấp 2
        AND EXISTS (
            SELECT 1
            FROM Product p
            WHERE p.product_id = od.product_id  -- correlated cấp 3
            AND EXISTS (
                SELECT 1
                FROM Category cat
                WHERE cat.category_id = p.category_id
                AND cat.category_name = 'Điện tử'
            )
        )
    )
);       