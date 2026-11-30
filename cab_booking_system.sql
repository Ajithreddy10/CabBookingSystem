-- ==========================================
-- 1. DATABASE SETUP
-- ==========================================
SHOW DATABASES;

DROP DATABASE cab_booking;
DROP DATABASE carbookingsystem_db;
DROP DATABASE project;

CREATE DATABASE CabBookingSystem_db;
CREATE DATABASE cab_booking_db;
USE cab_booking_db;


-- ==========================================
-- 2. TABLES
-- ==========================================
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    phone       VARCHAR(15)  NOT NULL UNIQUE,
    email       VARCHAR(100) UNIQUE,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE drivers (
    driver_id      INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    phone          VARCHAR(15)  NOT NULL UNIQUE,
    license_number VARCHAR(30)  NOT NULL UNIQUE,
    status         ENUM('Available','Busy','Offline') DEFAULT 'Available',
    rating_avg     DECIMAL(3,2) DEFAULT 0.00
);

CREATE TABLE vehicles (
    vehicle_id   INT AUTO_INCREMENT PRIMARY KEY,
    driver_id    INT NOT NULL UNIQUE,
    plate_number VARCHAR(15) NOT NULL UNIQUE,
    model        VARCHAR(50) NOT NULL,
    vehicle_type ENUM('Mini','Sedan','SUV') NOT NULL,
    seats        INT NOT NULL,
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id) ON DELETE CASCADE
);

CREATE TABLE bookings (
    booking_id      INT AUTO_INCREMENT PRIMARY KEY,
    customer_id     INT NOT NULL,
    driver_id       INT,
    pickup_location VARCHAR(150) NOT NULL,
    drop_location   VARCHAR(150) NOT NULL,
    distance_km     DECIMAL(6,2) NOT NULL,
    fare            DECIMAL(8,2),
    status          ENUM('Pending','Confirmed','Completed','Cancelled') DEFAULT 'Pending',
    booking_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (driver_id)   REFERENCES drivers(driver_id) ON DELETE SET NULL
);

CREATE TABLE payments (
    payment_id   INT AUTO_INCREMENT PRIMARY KEY,
    booking_id   INT NOT NULL UNIQUE,
    amount       DECIMAL(8,2) NOT NULL,
    method       ENUM('Cash','Card','UPI','Wallet') NOT NULL,
    pay_status   ENUM('Paid','Failed','Refunded') DEFAULT 'Paid',
    paid_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

CREATE TABLE ratings (
    rating_id  INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    score      INT NOT NULL,
    comment    VARCHAR(255),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);


-- ==========================================
-- 3. CONSTRAINTS (ALTER TABLE)
-- ==========================================
ALTER TABLE vehicles ADD CONSTRAINT chk_seats CHECK (seats BETWEEN 2 AND 8);
ALTER TABLE bookings ADD CONSTRAINT chk_distance CHECK (distance_km > 0);
ALTER TABLE payments ADD CONSTRAINT chk_amount CHECK (amount > 0);
ALTER TABLE ratings  ADD CONSTRAINT chk_score CHECK (score BETWEEN 1 AND 5);


-- ==========================================
-- 4. INSERT DATA
-- ==========================================
INSERT INTO customers (full_name, phone, email) VALUES
('Arjun Reddy',  '9876500001', 'arjun@mail.com'),
('Priya Sharma', '9876500002', 'priya@mail.com'),
('Karthik Rao',  '9876500003', 'karthik@mail.com'),
('Sneha Iyer',   '9876500004', 'sneha@mail.com');

INSERT INTO drivers (full_name, phone, license_number, status) VALUES
('Ravi Kumar',  '9000000001', 'TS09-2020-1001', 'Available'),
('Suresh Babu', '9000000002', 'TS09-2019-1002', 'Available'),
('Imran Khan',  '9000000003', 'TS09-2021-1003', 'Busy'),
('Venkat Rao',  '9000000004', 'TS09-2018-1004', 'Offline');

INSERT INTO vehicles (driver_id, plate_number, model, vehicle_type, seats) VALUES
(1, 'TS09AB1001', 'Swift Dzire', 'Sedan', 4),
(2, 'TS09AB1002', 'Hyundai i10', 'Mini',  4),
(3, 'TS09AB1003', 'Innova',      'SUV',   7),
(4, 'TS09AB1004', 'Honda Amaze', 'Sedan', 4);

INSERT INTO bookings (customer_id, driver_id, pickup_location, drop_location, distance_km, fare, status) VALUES
(1, 1, 'Hitech City',   'Gachibowli',    8.5,  150.00, 'Completed'),
(2, 2, 'Banjara Hills', 'Airport',      32.0,  620.00, 'Completed'),
(3, 3, 'Secunderabad',  'Madhapur',     18.0,  380.00, 'Confirmed'),
(1, 2, 'Kukatpally',    'Begumpet',     12.0,  230.00, 'Completed'),
(4, NULL,'Uppal',       'Charminar',    10.0,  NULL,   'Pending');

INSERT INTO payments (booking_id, amount, method) VALUES
(1, 150.00, 'UPI'), (2, 620.00, 'Card'), (4, 230.00, 'Cash');

INSERT INTO ratings (booking_id, score, comment) VALUES
(1, 5, 'Great ride'), (2, 4, 'On time'), (4, 3, 'Average');


-- ==========================================
-- 5. UPDATE & DELETE QUERIES
-- ==========================================
UPDATE drivers  SET status = 'Busy' WHERE driver_id = 1;
UPDATE bookings SET status = 'Cancelled' WHERE booking_id = 5;
UPDATE bookings SET fare = 50 + distance_km * 20 WHERE fare IS NULL;

DELETE FROM ratings  WHERE rating_id = 3;
DELETE FROM bookings WHERE status = 'Cancelled';


-- ==========================================
-- 6. SELECT & AGGREGATE QUERIES
-- ==========================================
-- All available drivers
SELECT driver_id, full_name FROM drivers WHERE status = 'Available';

-- Completed bookings, highest fare first
SELECT * FROM bookings WHERE status = 'Completed' ORDER BY fare DESC;

-- Total revenue
SELECT SUM(amount) AS total_revenue FROM payments WHERE pay_status = 'Paid';

-- Bookings per customer
SELECT customer_id, COUNT(*) AS total_bookings
FROM bookings GROUP BY customer_id;

-- Customers with more than 1 booking
SELECT customer_id, COUNT(*) AS cnt
FROM bookings GROUP BY customer_id HAVING cnt > 1;

-- Search by pattern
SELECT * FROM bookings WHERE pickup_location LIKE '%City%';

-- Average fare and distance
SELECT AVG(fare) AS avg_fare, AVG(distance_km) AS avg_distance FROM bookings;


-- ==========================================
-- 7. JOIN QUERIES
-- ==========================================
-- INNER JOIN: booking details with customer and driver
SELECT b.booking_id, c.full_name AS customer, d.full_name AS driver,
       b.pickup_location, b.drop_location, b.fare
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN drivers   d ON b.driver_id   = d.driver_id;

-- LEFT JOIN: all customers, including those who never booked
SELECT c.full_name, b.booking_id
FROM customers c LEFT JOIN bookings b ON c.customer_id = b.customer_id;

-- Driver with vehicle
SELECT d.full_name, v.model, v.plate_number
FROM drivers d JOIN vehicles v ON d.driver_id = v.driver_id;

-- Payment report
SELECT b.booking_id, c.full_name, p.amount, p.method
FROM payments p
JOIN bookings  b ON p.booking_id  = b.booking_id
JOIN customers c ON b.customer_id = c.customer_id;


-- ==========================================
-- 8. VIEWS
-- ==========================================
-- Full booking details
CREATE VIEW vw_booking_details AS
SELECT b.booking_id, c.full_name AS customer, d.full_name AS driver,
       v.model, b.pickup_location, b.drop_location, b.fare, b.status
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
LEFT JOIN drivers  d ON b.driver_id = d.driver_id
LEFT JOIN vehicles v ON d.driver_id = v.driver_id;

-- Driver earnings
CREATE VIEW vw_driver_earnings AS
SELECT d.driver_id, d.full_name,
       COUNT(b.booking_id) AS trips,
       COALESCE(SUM(p.amount), 0) AS total_earnings
FROM drivers d
LEFT JOIN bookings b ON d.driver_id = b.driver_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
GROUP BY d.driver_id, d.full_name;

SELECT * FROM vw_booking_details;
SELECT * FROM vw_driver_earnings;


-- ==========================================
-- 9. STORED PROCEDURES
-- ==========================================
DELIMITER //

-- 1. Book a cab: auto-assigns an available driver and calculates fare
CREATE PROCEDURE sp_book_cab(
    IN p_customer_id INT,
    IN p_pickup VARCHAR(150),
    IN p_drop   VARCHAR(150),
    IN p_km     DECIMAL(6,2)
)
BEGIN
    DECLARE v_driver INT;
    DECLARE v_fare   DECIMAL(8,2);

    SELECT driver_id INTO v_driver
    FROM drivers WHERE status = 'Available' LIMIT 1;

    SET v_fare = 50 + (p_km * 20);

    INSERT INTO bookings (customer_id, driver_id, pickup_location, drop_location, distance_km, fare, status)
    VALUES (p_customer_id, v_driver, p_pickup, p_drop, p_km, v_fare,
            IF(v_driver IS NULL, 'Pending', 'Confirmed'));
END //

-- 2. Complete a ride
CREATE PROCEDURE sp_complete_ride(IN p_booking_id INT)
BEGIN
    UPDATE bookings SET status = 'Completed' WHERE booking_id = p_booking_id;
END //

-- 3. Customer booking history
CREATE PROCEDURE sp_customer_history(IN p_customer_id INT)
BEGIN
    SELECT * FROM bookings WHERE customer_id = p_customer_id ORDER BY booking_time DESC;
END //

DELIMITER ;

CALL sp_book_cab(2, 'Miyapur', 'Jubilee Hills', 14.5);
CALL sp_customer_history(1);


-- ==========================================
-- 10. TRIGGERS
-- ==========================================
DELIMITER //

-- 1. Mark driver Busy when a booking is confirmed
CREATE TRIGGER trg_driver_busy
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status = 'Confirmed' AND NEW.driver_id IS NOT NULL THEN
        UPDATE drivers SET status = 'Busy' WHERE driver_id = NEW.driver_id;
    END IF;
END //

-- 2. Free the driver when the ride completes or is cancelled
CREATE TRIGGER trg_driver_free
AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status IN ('Completed','Cancelled')
       AND OLD.status <> NEW.status
       AND NEW.driver_id IS NOT NULL THEN
        UPDATE drivers SET status = 'Available' WHERE driver_id = NEW.driver_id;
    END IF;
END //

-- 3. Update driver's average rating after a new rating
CREATE TRIGGER trg_update_rating
AFTER INSERT ON ratings
FOR EACH ROW
BEGIN
    UPDATE drivers SET rating_avg = (
        SELECT AVG(r.score) FROM ratings r
        JOIN bookings b ON r.booking_id = b.booking_id
        WHERE b.driver_id = (SELECT driver_id FROM bookings WHERE booking_id = NEW.booking_id)
    )
    WHERE driver_id = (SELECT driver_id FROM bookings WHERE booking_id = NEW.booking_id);
END //

DELIMITER ;


-- ==========================================
-- 11. TRANSACTIONS & SAVEPOINTS
-- ==========================================
-- Book a ride and take payment atomically
START TRANSACTION;

INSERT INTO bookings (customer_id, driver_id, pickup_location, drop_location, distance_km, fare, status)
VALUES (3, 1, 'Ameerpet', 'Kondapur', 9.0, 230.00, 'Completed');

SET @new_booking = LAST_INSERT_ID();

INSERT INTO payments (booking_id, amount, method)
VALUES (@new_booking, 230.00, 'UPI');

COMMIT;

-- Failure case with savepoint & rollback
START TRANSACTION;
UPDATE drivers SET status = 'Busy' WHERE driver_id = 2;
SAVEPOINT sp1;
DELETE FROM bookings WHERE booking_id = 1;
ROLLBACK TO sp1;
ROLLBACK;

-- Manual cascading delete inside a transaction
START TRANSACTION;
DELETE FROM ratings  WHERE booking_id = 1;
DELETE FROM payments WHERE booking_id = 1;
DELETE FROM bookings WHERE booking_id = 1;
COMMIT;


-- ==========================================
-- 12. FOREIGN KEY CASCADE UPDATES
-- ==========================================
SHOW CREATE TABLE payments;
SHOW CREATE TABLE ratings;

ALTER TABLE payments DROP FOREIGN KEY payments_ibfk_1;
ALTER TABLE payments ADD CONSTRAINT fk_payment_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE;

ALTER TABLE ratings DROP FOREIGN KEY ratings_ibfk_1;
ALTER TABLE ratings ADD CONSTRAINT fk_rating_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE;


-- ==========================================
-- 13. TRANSACTIONAL PROCEDURE WITH ERROR HANDLER
-- ==========================================
DELIMITER //

CREATE PROCEDURE sp_book_and_pay(
    IN p_customer INT, IN p_driver INT, IN p_km DECIMAL(6,2), IN p_method VARCHAR(10)
)
BEGIN
    DECLARE v_fare DECIMAL(8,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    SET v_fare = 50 + p_km * 20;

    START TRANSACTION;
    INSERT INTO bookings (customer_id, driver_id, pickup_location, drop_location, distance_km, fare, status)
    VALUES (p_customer, p_driver, 'Pickup', 'Drop', p_km, v_fare, 'Completed');
    INSERT INTO payments (booking_id, amount, method)
    VALUES (LAST_INSERT_ID(), v_fare, p_method);
    COMMIT;
END //

DELIMITER ;