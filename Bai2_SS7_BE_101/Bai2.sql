CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE
);

INSERT INTO customer (customer_id, full_name, email, phone) VALUES
(1, 'Nguyen Van A', 'nguyenvana@example.com', '0901234567'),
(2, 'Tran Thi B', 'tranthib@example.com', '0912345678'),
(3, 'Le Van C', 'levanc@example.com', '0923456789'),
(4, 'Pham Thi D', 'phamthid@example.com', '0934567890');

								
INSERT INTO orders (order_id, customer_id, total_amount, order_date) VALUES
(1, 1, 1500.00, '2023-10-01'),
(2, 2, 350.50, '2023-10-05'),
(3, 1, 120.00, '2023-10-15'),
(4, 3, 2000.00, '2023-11-20'),
(5, 4, 850.00, '2023-11-25'),
(6, 1, 50.00, '2023-12-01');	

--Tạo một View tên v_order_summary hiển thị:
--full_name, total_amount, order_date

CREATE OR REPLACE VIEW v_order_summary AS
SELECT c.full_name, o.total_amount, o.order_date
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id;

SELECT * FROM v_order_summary;

--Viết truy vấn để xem tất cả dữ liệu từ View
SELECT * FROM v_order_summary;

--Tạo 1 view lấy về thông tin của tất cả các đơn hàng với điều kiện total_amount ≥ 1 triệu .
--Sau đó bạn hãy cập nhật lại thông tin 1 bản ghi trong view đó nhé .

CREATE OR REPLACE VIEW v_high_value_orders AS
SELECT o.order_id, c.full_name, o.total_amount, o.order_date
FROM orders o
JOIN customer c ON o.customer_id = c.customer_id
WHERE o.total_amount >= 1000000;

UPDATE v_high_value_orders
SET total_amount = 1800000.00
WHERE order_id = 1;

--Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng
CREATE OR REPLACE VIEW v_monthly_sales AS
SELECT DATE_TRUNC('month', order_date)::DATE AS sales_month, 
    SUM(total_amount) AS total_revenue,                  
    COUNT(order_id) AS total_orders                    
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY sales_month DESC;

SELECT * FROM v_monthly_sales;

SELECT * FROM v_monthly_sales WHERE sales_month = '2023-10-01';

--Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL
--Xóa một View thông thường
DROP VIEW IF EXISTS v_order_summary;
-- Xóa một Materialized View (Giả sử bạn đã tạo mv_monthly_sales trước đó)
DROP MATERIALIZED VIEW IF EXISTS mv_monthly_sales;
--Xóa View kèm theo các đối tượng phụ thuộc (CASCADE)
-- Nếu có View khác đang lấy dữ liệu từ View này, nó cũng sẽ bị xóa theo.
DROP VIEW v_high_value_orders CASCADE;