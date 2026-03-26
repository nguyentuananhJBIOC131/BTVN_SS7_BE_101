CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    region VARCHAR(50)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE,
    status VARCHAR(20)
);

CREATE TABLE product (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    category VARCHAR(50)
);

CREATE TABLE order_detail (
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES product(product_id),
    quantity INT
);


INSERT INTO customer (customer_id, full_name, region) VALUES
(1, 'Nguyen Van A', 'North'),
(2, 'Tran Thi B', 'South'),
(3, 'Le Van C', 'Central'),
(4, 'Pham Thi D', 'North'),
(5, 'Hoang Van E', 'South');


INSERT INTO product (product_id, name, price, category) VALUES
(1, 'Laptop Dell', 1500.00, 'Electronics'),
(2, 'Mouse Logitech', 50.00, 'Accessories'),
(3, 'Bàn phím cơ', 100.00, 'Accessories'),
(4, 'Màn hình LG', 300.00, 'Electronics');


INSERT INTO orders (order_id, customer_id, total_amount, order_date, status) VALUES
(1, 1, 1550.00, '2023-10-01', 'Completed'),
(2, 2, 300.00, '2023-10-05', 'Completed'),
(3, 1, 100.00, '2023-10-10', 'Pending'),
(4, 3, 1600.00, '2023-11-02', 'Completed'),
(5, 4, 350.00, '2023-11-15', 'Completed'),
(6, 5, 50.00, '2023-11-20', 'Completed');

-- 4. Thêm dữ liệu vào bảng order_detail
INSERT INTO order_detail (order_id, product_id, quantity) VALUES
(1, 1, 1), 
(1, 2, 1), 
(2, 4, 1), 
(3, 3, 1), 
(4, 1, 1), 
(4, 3, 1), 
(5, 4, 1), 
(5, 2, 1), 
(6, 2, 1); 


--Tạo View tổng hợp doanh thu theo khu vực:
CREATE VIEW v_revenue_by_region AS
SELECT c.region, SUM(o.total_amount) AS total_revenue
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.region;

--Viết truy vấn xem top 3 khu vực có doanh thu cao nhất
SELECT region, total_revenue
FROM v_revenue_by_region
ORDER BY total_revenue DESC LIMIT 3;

--Tạo View chi tiết đơn hàng có thể cập nhật được:
CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT DATE_TRUNC('month', order_date) AS month,
       SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY DATE_TRUNC('month', order_date);

--Cập nhật status của đơn hàng thông qua View này
CREATE OR REPLACE VIEW v_active_orders AS
SELECT order_id, customer_id, total_amount, order_date, status
FROM orders WHERE status IN ('Pending', 'Processing')
WITH CHECK OPTION;

--Kiểm tra hành vi khi vi phạm điều kiện WITH CHECK OPTION
UPDATE v_active_orders
SET status = 'Completed'
WHERE order_id = 3;


/*
Tạo View phức hợp (Nested View):
Từ v_revenue_by_region, tạo View mới v_revenue_above_avg chỉ hiển thị khu vực có doanh thu > trung bình toàn quốc
*/

CREATE OR REPLACE VIEW v_revenue_above_avg AS
SELECT region, total_revenue
FROM v_revenue_by_region
WHERE total_revenue > (SELECT AVG(total_revenue) FROM v_revenue_by_region);

SELECT * FROM v_revenue_above_avg;