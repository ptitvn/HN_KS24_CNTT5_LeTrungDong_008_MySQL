DROP database LibraryDB;
CREATE DATABASE LibraryDB;
USE LibraryDB;


-- Bảng 1: Readers
CREATE TABLE Readers (
    reader_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(15),
    created_at DATE DEFAULT (CURRENT_DATE)
);

-- Bảng 2: Membership_Details
CREATE TABLE Membership_Details (
    card_number VARCHAR(20) PRIMARY KEY,
    reader_id INT UNIQUE,
    membership_type VARCHAR(20) NOT NULL,
    expiry_date DATE NOT NULL,
    citizen_id VARCHAR(20) UNIQUE NOT NULL,
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
);
-- Bảng 3: Categories
CREATE TABLE Categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    description TEXT
);

-- Bảng 4: Books
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100),
    category_id INT,
    price DECIMAL(10,2) CHECK (price > 0),
    stock_quantity INT CHECK (stock_quantity >= 0),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

-- Bảng 5: Loan_Records
CREATE TABLE Loan_Records (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    reader_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE DEFAULT (CURRENT_DATE),
    due_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    CHECK (due_date > borrow_date)
); 

-- Chèn dữ liệu mẫu
INSERT INTO Readers VALUES
(1,'Nguyen Van A','anv@gmail.com','901234567','2022-01-15'),
(2,'Tran Thi B','btt@yahoo.com','912345678','2022-05-20'),
(3,'Le Van C','cle@yahoo.com','922334455','2023-02-10'),
(4,'Pham Minh D','dpham@hotmail.com','933445566','2023-11-05'),
(5,'Hoang Anh E','ehoang@gmail.com','944556677','2024-01-12');

INSERT INTO Membership_Details VALUES
('CARD-001',1,'Standard','2025-01-15','123456789'),
('CARD-002',2,'VIP','2025-05-20','234567890'),
('CARD-003',3,'Standard','2024-02-10','345678901'),
('CARD-004',4,'VIP','2025-11-05','456789012'),
('CARD-005',5,'Standard','2026-01-12','567890123');

INSERT INTO Categories VALUES
(1,'IT','Sách về công nghệ thông tin và lập trình'),
(2,'Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
(3,'Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
(4,'Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
(5,'Lich Su','Sách nghiên cứu lịch sử, văn hóa');

INSERT INTO Books VALUES
(1,'Clean Code','Robert C. Martin',1,450000,10),
(2,'Dac Nhan Tam','Dale Carnegie',2,150000,50),
(3,'Harry Potter 1','J.K. Rowling',3,250000,5),
(4,'IELTS Reading','Cambridge',4,180000,0),
(5,'Dai Viet Su Ky','Le Van Huu',5,300000,20);

INSERT INTO Loan_Records VALUES
(101,1,1,'2023-11-15','2023-11-22','2023-11-20'),
(102,2,2,'2023-12-01','2023-12-08','2023-12-05'),
(103,3,3,'2024-01-10','2024-01-17',NULL),
(104,4,4,'2023-05-20','2023-05-27',NULL),
(105,5,5,'2024-01-18','2024-01-25',NULL);

-- Gia hạn thêm 7 ngày cho due_date sách 'Van Hoc' chưa trả
UPDATE Loan_Records lr
JOIN Books b ON lr.book_id=b.book_id
JOIN Categories c ON b.category_id=c.category_id
SET lr.due_date=DATE_ADD(lr.due_date,INTERVAL 7 DAY)
WHERE c.category_name='Van Hoc' AND lr.return_date IS NULL;

-- Xóa hồ sơ đã trả trước 10/2023
DELETE FROM Loan_Records
WHERE return_date IS NOT NULL AND borrow_date<'2023-10-01';


-- PHẦN 2: TRUY VẤN CƠ BẢN
-- Câu 1 : câu lệnh lấy ra danh sách các cuốn sách thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
SELECT b.book_id,b.title,b.price
FROM Books b JOIN Categories c ON b.category_id=c.category_id
WHERE c.category_name='IT' AND b.price>200000;

-- Câu 2 : Lấy ra thông tin độc giả đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
SELECT reader_id,full_name,email
FROM Readers
WHERE YEAR(created_at)=2022 AND email LIKE '%gmail.com';


-- Câu 3: Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, bỏ qua 2 cuốn đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7)
SELECT book_id, title, price
FROM Books
ORDER BY price DESC
LIMIT 5 OFFSET 2;

-- PHẦN 3: TRUY VẤN NÂNG CAO
-- Câu 1 : truy vấn các thông tin để hiện thị ra các đơn mượn chưa trả sách.
SELECT lr.loan_id,r.full_name,b.title,lr.borrow_date,lr.return_date
FROM Loan_Records lr
JOIN Readers r ON lr.reader_id=r.reader_id
JOIN Books b ON lr.book_id=b.book_id
WHERE lr.return_date IS NULL;

-- Câu 2 : Tính tổng số lượng sách đang tồn kho (Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.)
SELECT c.category_name,SUM(b.stock_quantity) AS TongTonKho
FROM Books b JOIN Categories c ON b.category_id=c.category_id
GROUP BY c.category_name HAVING SUM(b.stock_quantity)>10;

-- Câu 3 : Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
SELECT r.full_name
FROM Readers r JOIN Membership_Details md ON r.reader_id=md.reader_id
WHERE md.membership_type='VIP'
AND r.reader_id NOT IN (
    SELECT lr.reader_id
    FROM Loan_Records lr JOIN Books b ON lr.book_id=b.book_id
    WHERE b.price>300000
);


-- PHẦN 4: INDEX & VIEW
-- Câu 1 : Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
CREATE INDEX idx_loan_dates ON Loan_Records(borrow_date,return_date);

-- Câu 2 : Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
CREATE VIEW vw_overdue_loans AS
SELECT lr.loan_id,r.full_name,b.title,lr.borrow_date,lr.due_date
FROM Loan_Records lr
JOIN Readers r ON lr.reader_id=r.reader_id
JOIN Books b ON lr.book_id=b.book_id
WHERE lr.return_date IS NULL AND CURDATE()>lr.due_date;


-- PHẦN 5: TRIGGER
-- Câu 1 : Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị.
DELIMITER //
CREATE TRIGGER trg_after_loan_insert
AFTER INSERT ON Loan_Records
FOR EACH ROW
BEGIN
    UPDATE Books SET stock_quantity=stock_quantity-1
    WHERE book_id=NEW.book_id;
END//
DELIMITER ;

-- Câu 2 : Viết Trigger trg_prevent_delete_active_reader. Ngăn chặn việc xóa thông tin độc giả trong bảng Readers nếu độc giả đó vẫn còn sách đang mượn (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL). Gợi ý: Sử dụng SIGNAL SQLSTATE.
DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_reader
BEFORE DELETE ON Readers
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Loan_Records
               WHERE reader_id=OLD.reader_id AND return_date IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Không thể xóa độc giả còn sách đang mượn';
    END IF;
END//
DELIMITER ;


-- PHẦN 6: STORED PROCEDURE
-- Câu 1  Viết Procedure sp_check_availability nhận vào Mã sách (p_book_id). Procedure trả về thông báo qua tham số OUT p_message: 
-- 'Hết hàng' nếu tồn kho = 0.
-- 'Sắp hết' nếu 0 < tồn kho <= 5.
-- 'Còn hàng' nếu tồn kho > 5.
DELIMITER //
CREATE PROCEDURE sp_check_availability(IN p_book_id INT,OUT p_message VARCHAR(50))
BEGIN
    DECLARE v_stock INT;
    SELECT stock_quantity INTO v_stock FROM Books WHERE book_id=p_book_id;
    IF v_stock IS NULL THEN
        SET p_message='Không tìm thấy sách';
    ELSEIF v_stock=0 THEN
        SET p_message='Hết hàng';
    ELSEIF v_stock<=5 THEN
        SET p_message='Sắp hết';
    ELSE
        SET p_message='Còn hàng';
    END IF;
END //
DELIMITER ;

-- câu 2 : 

