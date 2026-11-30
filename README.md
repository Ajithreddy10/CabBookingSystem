# Cab Booking Management System (`cab_booking_db`)

A relational database project built with **MySQL 8.0** that models an end-to-end cab booking platform, covering customer and driver management, vehicle allocation, automated fare calculation, real-time driver availability tracking, rating aggregation, and ACID-compliant payment transactions.

---

## Tech Stack

- **Database:** MySQL 8.0 (`InnoDB` engine, `utf8mb4`)
- **Tools:** MySQL CLI, VS Code (SQLTools Extension)

---

## Repository Structure

```text
SQL_Project/
├── cab_booking_system.sql   # Complete SQL script (DDL, DML, DQL, Views, Procedures, Triggers, Transactions)
└── README.md                # Project documentation
```

---

## Database Schema & Relationships

The database `cab_booking_db` contains **6 normalized tables** enforcing entity and referential integrity through `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `ENUM`, and `CHECK` constraints:

| Table | Purpose | Key Columns & Constraints |
| :--- | :--- | :--- |
| **`customers`** | Passenger profiles | `customer_id` (PK), `full_name`, `phone` (UNIQUE), `email` (UNIQUE), `created_at` |
| **`drivers`** | Driver records, availability, and ratings | `driver_id` (PK), `full_name`, `phone` (UNIQUE), `license_number` (UNIQUE), `status` (`Available`, `Busy`, `Offline`), `rating_avg` |
| **`vehicles`** | One-to-one vehicle mapping per driver | `vehicle_id` (PK), `driver_id` (FK, UNIQUE, `ON DELETE CASCADE`), `plate_number` (UNIQUE), `model`, `vehicle_type` (`Mini`, `Sedan`, `SUV`), `seats` (`CHECK 2–8`) |
| **`bookings`** | Ride bookings, routes, fares, and lifecycle | `booking_id` (PK), `customer_id` (FK), `driver_id` (FK, `ON DELETE SET NULL`), `pickup_location`, `drop_location`, `distance_km` (`CHECK > 0`), `fare`, `status` |
| **`payments`** | Ride payment records and modes | `payment_id` (PK), `booking_id` (FK, UNIQUE, `ON DELETE CASCADE`), `amount` (`CHECK > 0`), `method` (`Cash`, `Card`, `UPI`, `Wallet`), `pay_status` |
| **`ratings`** | Post-ride customer scores and feedback | `rating_id` (PK), `booking_id` (FK, UNIQUE, `ON DELETE CASCADE`), `score` (`CHECK 1–5`), `comment` |

### Relationship Summary
- **Customers $\rightarrow$ Bookings:** One-to-Many (`1:N`)
- **Drivers $\rightarrow$ Vehicles:** One-to-One (`1:1`)
- **Drivers $\rightarrow$ Bookings:** One-to-Many (`1:N`)
- **Bookings $\rightarrow$ Payments:** One-to-One (`1:1`, cascading delete)
- **Bookings $\rightarrow$ Ratings:** One-to-One (`1:1`, cascading delete)

---

## Database Objects & Automation

### Views
- **`vw_booking_details`**: Joins `bookings`, `customers`, `drivers`, and `vehicles` to display complete trip details in a single view.
- **`vw_driver_earnings`**: Calculates total trips and cumulative revenue per driver using `LEFT JOIN` and `COALESCE`.

### Stored Procedures
- **`sp_book_cab(p_customer_id, p_pickup, p_drop, p_km)`**: Automatically assigns an `Available` driver, computes the fare (`50 + distance_km * 20`), and creates a `Confirmed` (or `Pending`) booking.
- **`sp_complete_ride(p_booking_id)`**: Updates a booking's status to `Completed`.
- **`sp_customer_history(p_customer_id)`**: Returns all bookings for a given customer ordered by most recent first.
- **`sp_book_and_pay(p_customer, p_driver, p_km, p_method)`**: Atomically records a completed booking and payment within a transaction, rolling back automatically via an `EXIT HANDLER FOR SQLEXCEPTION` if an error occurs.

### Triggers
- **`trg_driver_busy`** (`AFTER INSERT` on `bookings`): Sets the assigned driver's status to `Busy` when a booking is inserted as `Confirmed`.
- **`trg_driver_free`** (`AFTER UPDATE` on `bookings`): Resets the driver's status to `Available` once a booking transitions to `Completed` or `Cancelled`.
- **`trg_update_rating`** (`AFTER INSERT` on `ratings`): Recalculates and updates `drivers.rating_avg` whenever a new rating is added.

---

## Key SQL Features Demonstrated

- **DDL & Constraints:** Table creation, `ALTER TABLE`, `CHECK` constraints, `ENUM` types, and `ON DELETE CASCADE` / `ON DELETE SET NULL` foreign keys.
- **DML & DQL:** Data seeding, conditional updates/deletes, pattern matching (`LIKE`), sorting (`ORDER BY`), and aggregate filtering (`GROUP BY`, `HAVING`).
- **Joins:** Multi-table `INNER JOIN` and `LEFT JOIN` reporting queries.
- **Transaction Management:** `START TRANSACTION`, `COMMIT`, `SAVEPOINT`, `ROLLBACK TO`, and exception-driven rollbacks.

---

## How to Run

### 1. MySQL Command Line
```bash
mysql -u root -p < cab_booking_system.sql
```

### 2. VS Code (SQLTools)
1. Connect SQLTools to your local MySQL server (`localhost:3306`).
2. Open `cab_booking_system.sql`.
3. Select the script (or individual sections) and run it via **SQLTools: Run Selected Query** (`Ctrl + E Ctrl + E`).

---

## Sample Queries

```sql
-- Book a cab automatically
CALL sp_book_cab(2, 'Miyapur', 'Jubilee Hills', 14.5);

-- View all consolidated ride details
SELECT * FROM vw_booking_details;

-- View driver trip counts and total earnings
SELECT * FROM vw_driver_earnings;
```

---

## Author

**Padigapati Ajith Reddy**