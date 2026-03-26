CREATE TABLE post (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);

INSERT INTO post (user_id, content, tags, is_public) VALUES
(101, 'Hôm nay học về Index trong PostgreSQL thấy rất hay!', ARRAY['sql', 'database', 'learning'], true),
(102, 'Vừa hoàn thành dự án Java Backend đầu tay.', ARRAY['java', 'backend', 'coding'], true),
(101, 'Chia sẻ lộ trình học Flutter cho người mới.', ARRAY['mobile', 'dart', 'flutter'], true),
(103, 'Cảm thấy mệt mỏi với đống bug này...', ARRAY['debug', 'life'], false), -- Bài viết riêng tư
(104, 'Gợi ý 5 tựa game RPG cực đỉnh trên PC.', ARRAY['gaming', 'rpg', 'pc'], true);


INSERT INTO post_like (user_id, post_id) VALUES
(102, 1), 
(103, 1), 
(101, 2), 
(105, 1), 
(102, 5); 

/*
Tối ưu hóa truy vấn tìm kiếm bài đăng công khai theo từ khóa:


Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
So sánh hiệu suất trước và sau khi tạo chỉ mục
*/

EXPLAIN ANALYZE 
SELECT * FROM post WHERE is_public = TRUE AND content ILIKE '%du lịch%';

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX idx_post_content_lower_trgm 
ON post USING gin (LOWER(content) gin_trgm_ops);

EXPLAIN ANALYZE 
SELECT * FROM post WHERE is_public = TRUE AND LOWER(content) LIKE '%du lịch%';

/*
Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags):


Tạo GIN Index cho cột tags
Phân tích hiệu suất bằng EXPLAIN ANALYZE
 */

EXPLAIN ANALYZE 
SELECT * FROM post WHERE tags @> ARRAY['travel'];

CREATE INDEX idx_post_tags_gin ON post USING gin (tags);

/*
Tối ưu hóa truy vấn tìm bài đăng mới trong 7 ngày gần nhất:
Tạo Partial Index cho bài viết công khai gần đây:
Kiểm tra hiệu suất với truy vấn:
*/

CREATE INDEX idx_post_recent_public ON post(created_at DESC) WHERE is_public = TRUE;

EXPLAIN ANALYZE SELECT * FROM post WHERE is_public = TRUE 
AND created_at >= NOW() - INTERVAL '7 days'
ORDER BY created_at DESC;



EXPLAIN (ANALYZE, BUFFERS) 
SELECT * FROM post 
WHERE is_public = TRUE AND created_at >= NOW() - INTERVAL '7 days';

/*
Phân tích chỉ mục tổng hợp (Composite Index):
Tạo chỉ mục (user_id, created_at DESC)

Kiểm tra hiệu suất khi người dùng xem “bài đăng gần đây của bạn bè”
*/

CREATE INDEX idx_post_user_recent 
ON post (user_id, created_at DESC);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM post 
WHERE user_id = 101
ORDER BY created_at DESC
LIMIT 5;