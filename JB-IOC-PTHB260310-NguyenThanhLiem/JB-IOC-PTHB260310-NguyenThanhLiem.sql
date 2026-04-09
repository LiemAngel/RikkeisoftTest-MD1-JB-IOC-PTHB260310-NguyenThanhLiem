-- Phần 1 : Thao tác với dữ liệu
-- Tạo bảng 
CREATE TABLE Customer ( -- Bảng customer
	customer_id VARCHAR(5) PRIMARY KEY,
	customer_full_name VARCHAR(100) NOT NULL,
	customer_email VARCHAR(100) UNIQUE NOT NULL,
	customer_phone VARCHAR(15) NOT NULL,
	customer_address VARCHAR(255) NOT NULL
);
CREATE TABLE Room ( -- Bảng room
	room_id VARCHAR(5) PRIMARY KEY,
	room_type VARCHAR(50) NOT NULL,
	room_price DECIMAL(10, 2) NOT NULL,
	room_status VARCHAR(20) NOT NULL,
	room_area INT NOT NULL
);
CREATE TABLE Booking ( -- bảng booking 
	booking_id SERIAL PRIMARY KEY,
	customer_id VARCHAR(5) NOT NULL,
	room_id VARCHAR(5) NOT NULL,
	check_in_date DATE NOT NULL,
	check_out_date DATE NOT NULL,
	total_amount DECIMAL(10, 2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
	FOREIGN KEY (room_id) REFERENCES Room(room_id)
);
CREATE TABLE Payment ( -- Bảng payment
	payment_id SERIAL PRIMARY KEY,
	booking_id INT NOT NULL,
	payment_method VARCHAR(50) NOT NULL,
	payment_date DATE NOT NULL,
	payment_amount DECIMAL (10, 2) NOT NULL,
	FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);
-- Chèn dữ liệu
INSERT INTO Customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address ) VALUES
('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
('C003','Le Minh Hoang ','hoang.le@example.com','0934567890','Danang, Vietnam'),
('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');
INSERT INTO Room(room_id, room_type, room_price, room_status, room_area) VALUES
('R001','Single','100.0','Available','25'),
('R002','Double','150.0','Booked','40'),
('R003','Suite','250.0','Available','60'),
('R004','Single','120.0','Booked ','30'),
('R005','Double','160.0','Available','35');
INSERT INTO Booking (customer_id,room_id,check_in_date,check_out_date,total_amount) VALUES
('C001','R001','2025-03-01','2025-03-05','400.0'),
('C002','R002','2025-03-02','2025-03-06','600.0'),
('C003','R003','2025-03-03','2025-03-07','1000.0'),
('C004','R004','2025-03-04','2025-03-08','480.0'),
('C005','R005','2025-03-05','2025-03-09','800.0');
INSERT INTO Payment (booking_id, payment_method, payment_date, payment_amount) VALUES
('1','Cash','2025-03-05','400.0'),
('2','Credit Card','2025-03-06','600.0'),
('3','Bank Transfer','2025-03-07','1000.0'),
('4','Cash','2025-03-08','480.0'),
('5','Credit Card','2025-03-09','800.0');
-- 3. Cập nhật dữ liệu
UPDATE Booking b
SET total_amount = r.room_price * (b.check_out_date - b.check_in_date)
FROM Room r 
WHERE b.room_id = r.room_id AND r.room_status = 'Booked' AND b.check_in_date < CURRENT_DATE;
-- 4. Xóa dữ liệu
DELETE FROM Payment 
WHERE payment_method = 'Cash' AND payment_amount < 500;
-- Phần 2 : Truy vấn dữ liệu
-- 5 
SELECT customer_id, customer_full_name, customer_email, customer_phone, customer_address
FROM Customer 
ORDER BY customer_full_name ASC; -- Tăng dần
-- 6
SELECT room_id, room_type, room_price, room_area 
FROM Room
ORDER BY room_price DESC; -- Giảm dần
-- 7
SELECT c.customer_id, c.customer_full_name, b.room_id, b.check_in_date, b.check_out_date
FROM Booking b
JOIN Customer c ON b.customer_id = c.customer_id;
-- 8
SELECT c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount
FROM Payment p
JOIN Booking b ON p.booking_id = b.booking_id
JOIN Customer c ON b.customer_id = c.customer_id
ORDER BY p.payment_amount DESC; -- Sắp xếp theo số tiền thanh toán giảm dần
-- 9
SELECT * FROM Customer
ORDER BY customer_full_name ASC
OFFSET 1 LIMIT 3;
-- 10
SELECT c.customer_id, c.customer_full_name,	COUNT(b.room_id) AS total_rooms_booked
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY c.customer_id, c.customer_full_name
HAVING COUNT(b.room_id) >=2 AND SUM(p.payment_amount) > 1000;
-- 11
SELECT r.room_id, r.room_type, r.room_price, SUM(p.payment_amount) AS total_amount_paid
FROM Room r
JOIN Booking b ON r.room_id = b.room_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY r.room_id, r.room_type, r.room_price
HAVING SUM(p.payment_amount) < 1000 AND COUNT( DISTINCT b.customer_id) >=3
-- 12
SELECT c.customer_id, c.customer_full_name, b.room_id, SUM(p.payment_amount) AS total_paid
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY c.customer_id, c.customer_full_name, b.room_id
HAVING SUM(p.payment_amount) > 1000;
-- 13
SELECT customer_id, customer_full_name, customer_email, customer_phone
FROM Customer 
WHERE customer_full_name LIKE '%MINH%' OR customer_address LIKE '%Hanoi%'
ORDER BY customer_full_name ASC;
-- 14
SELECT room_id, room_type, room_price
FROM Room
ORDER BY room_price DESC
OFFSET 5 LIMIT 5;
-- Phần 3 : Tạo view 
-- 15
CREATE VIEW view_early_booking AS
SELECT r.room_id, r.room_type, c.customer_id, c.customer_full_name
FROM Booking b
JOIN Room r ON b.room_id = r.room_id
JOIN Customer C ON b.customer_id = c.customer_id
WHERE b.check_in_date < '2025-03-10';
-- 16
CREATE VIEW view_large_room AS
SELECT c.customer_id, c.customer_full_name, r.room_id, r.room_type
FROM Booking b
JOIN Customer C ON b.customer_id = c.customer_id
JOIN Room r ON b.room_id = r.room_id
WHERE r.room_area > 30;
-- Phần 4 : Tạo trigger
-- 17
CREATE OR REPLACE FUNCTION check_dates_func()
RETURNS TRIGGER AS $$
BEGIN 
	IF NEW.check_in_date > NEW.check.out.date THEN 
		RAISE EXCEPTION 'Ngày đặt phòng không thể sau ngày trả phòng được!';
	END IF;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER check_insert_booking
BEFORE INSERT ON Booking -- Trước khi chèn vào bảng book
FOR EACH ROW 
EXECUTE FUNCTION check_dates_func();
-- 18
CREATE OR REPLACE FUNCTION update_room_status_func()
RETURNS TRIGGER AS $$
BEGIN
	UPDATE Room
	SET room_status = 'Booked'
	WHERE room_id = NEW.room_id;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER update_room_status_on_booking
AFTER INSERT ON Booking -- Sau khi chèn vào bảng book
FOR EACH ROW 
EXECUTE FUNCTION update_room_status_func()
-- Phần 5 : Tạo store procedure	
-- 19
CREATE OR REPLACE PROCEDURE add_customer(
	p_id VARCHAR(5),
	p_name VARCHAR(100),
	p_email VARCHAR(100),
	p_phone VARCHAR(15),
	p_address VARCHAR(255)
)
LANGUAGE plpgsql AS $$
BEGIN
	INSERT INTO Customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
	VALUES (p_id, p_name, p_email, p_phone, p_address);
END;
$$;
-- 20
CREATE OR REPLACE PROCEDURE add_payment (
	p_booking_id INT,
	p_payment_method VARCHAR(50),
	p_payment_ammount DECIMAL(10,2),
	p_payment_date DATE
	
)
LANGUAGE plpgsql AS $$
BEGIN
	INSERT INTO Payment(booking_id, payment_method, payment_date, payment_amount)
	VALUES (p_booking_id, p_payment_method, p_payment_ammount, p_payment_date);
END;
$$;
