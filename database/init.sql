-- VulnBookStore Database Initialization Script
-- This script creates tables and populates them with sample data

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- Drop tables if they exist
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

-- Create users table (Vulnerable: plain text passwords for demo)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,  -- Vulnerable: storing plain text passwords
    email VARCHAR(100) NOT NULL,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    role ENUM('user', 'admin') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    INDEX idx_username (username),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create categories table
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create books table
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    category_id INT,
    isbn VARCHAR(20),
    publisher VARCHAR(100),
    publish_year INT,
    stock_quantity INT DEFAULT 0,
    image_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    INDEX idx_title (title),
    INDEX idx_author (author),
    INDEX idx_category (category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create cart_items table
CREATE TABLE cart_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT DEFAULT 1,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_book (user_id, book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create orders table
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'processing', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',
    payment_method VARCHAR(50),
    shipping_address TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user (user_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create order_items table
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create reviews table (Vulnerable to XSS)
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,  -- Vulnerable: No XSS protection
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_book (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default users (Vulnerable: plain text passwords)
INSERT INTO users (username, password, email, full_name, phone, address, role) VALUES
('admin', 'admin123', 'admin@bookstore.com', 'Administrator', '0901234567', '123 Admin St, Hanoi', 'admin'),
('user', 'user123', 'user@example.com', 'Nguyen Van A', '0912345678', '456 User St, HCMC', 'user'),
('testuser', 'password', 'test@example.com', 'Tran Thi B', '0923456789', '789 Test St, Da Nang', 'user');

-- Insert categories
INSERT INTO categories (name, description) VALUES
('Văn học Việt Nam', 'Sách văn học trong nước'),
('Văn học nước ngoài', 'Sách văn học dịch từ nước ngoài'),
('Lịch sử', 'Sách về lịch sử Việt Nam và thế giới'),
('Tâm lý - Kỹ năng sống', 'Sách về phát triển bản thân'),
('Kinh tế', 'Sách về kinh tế và kinh doanh'),
('Khoa học - Công nghệ', 'Sách khoa học và công nghệ'),
('Thiếu nhi', 'Sách dành cho trẻ em'),
('Giáo dục', 'Sách giáo khoa và tham khảo');

-- Insert sample books (based on images provided)
INSERT INTO books (title, author, description, price, category_id, isbn, publisher, publish_year, stock_quantity, image_url) VALUES
('Người Truyền Ký Ức', 'Lois Lowry', 'Một câu chuyện về một xã hội không có nỗi đau, không có chiến tranh, không có sợ hãi, không có bất hạnh. Nhưng cũng không có sự lựa chọn, không có màu sắc, không có âm nhạc và không có tình yêu.', 89000, 2, '978-6041120877', 'NXB Trẻ', 2020, 50, 'nguoi_truyen_ky_uc.jpg'),
('Phía Sau Nghi Can X', 'Higashino Keigo', 'Một tác phẩm trinh thám xuất sắc của tác giả Nhật Bản, kể về một vụ án giết người phức tạp và tình yêu đầy hy sinh.', 105000, 2, '978-6041056787', 'NXB Văn học', 2019, 75, 'phiasaunghicanx.jpg'),
('Chí Lá Sách Thời', 'Nguyễn Nhật Ánh', 'Tác phẩm văn học thiếu nhi nổi tiếng của Nguyễn Nhật Ánh, kể về tuổi thơ và tình bạn đáng nhớ.', 78000, 1, '978-6041001234', 'NXB Trẻ', 2018, 100, 'chilasachthoi.jpg'),
('Sống Lưng Của Jesse', 'Nguyễn Phong Việt', 'Một câu chuyện cảm động về tình yêu, gia đình và sự hy sinh.', 92000, 1, '978-6041002345', 'NXB Hội Nhà Văn', 2021, 60, 'songlungcuajesse.jpg'),
('Lịch Sử TP.HCM', 'Nhiều tác giả', 'Cuốn sách về lịch sử phát triển của Thành phố Hồ Chí Minh từ xưa đến nay.', 150000, 3, '978-6041003456', 'NXB TP.HCM', 2020, 40, 'HCMlichsu.jpg'),
('Đắc Nhân Tâm', 'Dale Carnegie', 'Cuốn sách kinh điển về nghệ thuật giao tiếp và ứng xử.', 86000, 4, '978-6041004567', 'NXB Tổng hợp', 2017, 120, 'f671f0cbf069b60cb153614377526fed-2972997159330207774.jpg'),
('Sapiens - Lược Sử Loài Người', 'Yuval Noah Harari', 'Cuốn sách về lịch sử tiến hóa của loài người từ thời tiền sử đến hiện đại.', 189000, 3, '978-6041005678', 'NXB Văn học', 2018, 85, '3143575a5eb2d3553b423cea08f4d366-2973181946459778238.jpg'),
('Thinking, Fast and Slow', 'Daniel Kahneman', 'Cuốn sách về tâm lý học và cách con người đưa ra quyết định.', 165000, 4, '978-6041006789', 'NXB Thế giới', 2019, 70, '8c824078303348f0f3cf0770ad51aeb0-2973684328110674355.jpg'),
('The Lean Startup', 'Eric Ries', 'Phương pháp khởi nghiệp tinh gọn cho doanh nghiệp hiện đại.', 145000, 5, '978-6041007890', 'NXB Trẻ', 2020, 55, '9c7206b6e9f83e3583419678bd68cbd6-2973684445278567842.jpg');

-- Insert sample reviews (Some with XSS payloads for testing)
INSERT INTO reviews (book_id, user_id, rating, comment) VALUES
(1, 2, 5, 'Sách rất hay, nội dung sâu sắc và ý nghĩa!'),
(1, 3, 4, 'Một cuốn sách đáng đọc'),
(2, 2, 5, 'Higashino Keigo không bao giờ làm tôi thất vọng'),
(3, 3, 5, 'Tuổi thơ của tôi ❤️'),
(4, 2, 4, 'Câu chuyện cảm động');

-- Insert sample cart items
INSERT INTO cart_items (user_id, book_id, quantity) VALUES
(2, 1, 1),
(2, 3, 2),
(3, 2, 1);

-- Insert sample orders
INSERT INTO orders (user_id, total_amount, status, payment_method, shipping_address, notes) VALUES
(2, 167000, 'delivered', 'COD', '456 User St, HCMC', 'Giao giờ hành chính'),
(3, 105000, 'processing', 'Banking', '789 Test St, Da Nang', 'Gọi trước khi giao');

-- Insert sample order items
INSERT INTO order_items (order_id, book_id, quantity, price) VALUES
(1, 1, 1, 89000),
(1, 3, 1, 78000),
(2, 2, 1, 105000);

-- Grant privileges
GRANT ALL PRIVILEGES ON bookstore.* TO 'bookuser'@'%';
FLUSH PRIVILEGES;

-- Display summary
SELECT 'Database initialization completed!' AS Status;
SELECT COUNT(*) AS total_users FROM users;
SELECT COUNT(*) AS total_books FROM books;
SELECT COUNT(*) AS total_categories FROM categories;
