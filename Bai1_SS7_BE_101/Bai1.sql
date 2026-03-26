CREATE TABLE book (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(255),
    author VARCHAR(100),
    genre VARCHAR(50),
    price DECIMAL(10,2),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO book (title, author, genre, price, description) VALUES
('Clean Code', 'Robert C. Martin', 'Technology', 45.50, 'Hướng dẫn viết mã sạch và nghệ thuật phát triển phần mềm Agile.'),
('Design Patterns', 'Erich Gamma', 'Technology', 55.00, 'Các mẫu thiết kế cơ bản trong lập trình hướng đối tượng.'),
('Dế Mèn Phiêu Lưu Ký', 'Tô Hoài', 'Literature', 12.00, 'Cuộc phiêu lưu đầy thú vị và ý nghĩa của chú Dế Mèn.'),
('Đắc Nhân Tâm', 'Dale Carnegie', 'Self-help', 20.00, 'Nghệ thuật thu phục lòng người và giao tiếp hiệu quả.'),
('Nhà Giả Kim', 'Paulo Coelho', 'Novel', 18.50, 'Hành trình theo đuổi giấc mơ của cậu bé chăn cừu Santiago.'),
('PostgreSQL Up and Running', 'Regina O. Obe', 'Technology', 35.00, 'Sách hướng dẫn thực hành và quản trị cơ sở dữ liệu PostgreSQL.'),
('Sapiens: Lược sử loài người', 'Yuval Noah Harari', 'History', 25.00, 'Khám phá lịch sử tiến hóa và phát triển của loài người.'),
('Thinking, Fast and Slow', 'Daniel Kahneman', 'Psychology', 22.50, 'Phân tích về hai hệ thống tư duy của con người.');

--Tạo các chỉ mục phù hợp để tối ưu truy vấn sau:
CREATE INDEX idx_book_genre_btree ON book (genre);

CREATE INDEX idx_book_genre_hash ON book USING hash (genre);

--So sánh thời gian truy vấn trước và sau khi tạo Index (dùng EXPLAIN ANALYZE)
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';
CREATE INDEX idx_book_genre_btree ON book (genre);
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';

--Thử nghiệm các loại chỉ mục khác nhau:
--B-tree cho genre
EXPLAIN ANALYZE 
SELECT * FROM book WHERE genre = 'Fantasy';

CREATE INDEX idx_book_genre_btree ON book USING btree (genre);

EXPLAIN ANALYZE 
SELECT * FROM book WHERE genre = 'Fantasy';

--GIN cho title hoặc description (phục vụ tìm kiếm full-text)
EXPLAIN ANALYZE 
SELECT * FROM book WHERE description ILIKE '%database%';

CREATE INDEX idx_book_desc_gin ON book USING GIN (to_tsvector('simple', description));

EXPLAIN ANALYZE 
SELECT * FROM book WHERE to_tsvector('simple', description) @@ to_tsquery('simple', 'database');	

--Tạo một Clustered Index (sử dụng lệnh CLUSTER) trên bảng book theo cột genre và kiểm tra sự khác biệt trong hiệu suất	
CREATE INDEX IF NOT EXISTS idx_book_genre_btree ON book (genre);

EXPLAIN (ANALYZE, BUFFERS) 
SELECT * FROM book WHERE genre = 'Technology';

CLUSTER book USING idx_book_genre_btree;

ANALYZE book;

EXPLAIN (ANALYZE, BUFFERS) 
SELECT * FROM book WHERE genre = 'Technology';


/*
Viết báo cáo ngắn (5-7 dòng) giải thích:
Loại chỉ mục nào hiệu quả nhất cho từng loại truy vấn?
Khi nào Hash index không được khuyến khích trong PostgreSQL?

- B-tree: Lựa chọn đa dụng và hiệu quả nhất cho các truy vấn so sánh (=, <, >), tìm trong khoảng (BETWEEN) và sắp xếp (ORDER BY).
- GIN: Tối ưu nhất cho Full-text search, tìm kiếm chuỗi chứa ký tự đại diện (ILIKE '%...') và dữ liệu phức tạp (Array, JSONB).
- GiST: Chuyên dụng và mang lại hiệu quả cao nhất cho dữ liệu không gian (GIS), hình học và tìm kiếm đa chiều.
- Hash Index không được khuyến khích khi: Truy vấn của bạn yêu cầu sắp xếp dữ liệu, tìm kiếm theo khoảng, hoặc cần tạo chỉ mục trên nhiều cột (vì Hash chỉ hỗ trợ duy nhất toán tử =). 
Thực tế, B-tree hiện nay đã được tối ưu cực kỳ tốt cho toán tử =, do đó Hash Index hiếm khi mang lại sự chênh lệch hiệu suất đủ lớn để bù đắp lại sự thiếu linh hoạt của nó.

*/