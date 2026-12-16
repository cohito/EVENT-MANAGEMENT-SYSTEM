-- =====================================================================
--  African Music Concert Management System
--  File 02 : Business logic - triggers, function, stored procedures, views
--  Run after 01_schema.sql and BEFORE 03_seed_data.sql, so that the
--  sample data is itself validated by these rules.
-- =====================================================================
--  CHECK constraints can only look at one row of one table. The rules
--  below compare rows across several tables, so they are written as
--  triggers and procedures instead.
-- =====================================================================

USE afro_concerts;

DELIMITER $$

-- ---------------------------------------------------------------------
-- RULE 1-4: a performance must be valid for its concert
--   1. the stage must belong to the concert's venue
--   2. the set must fall inside the concert's start/end time
--   3. no two sets may overlap on the same stage
--   4. an artist cannot be in two places at the same time
-- One procedure is shared by the INSERT and UPDATE triggers.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_validate_performance$$
CREATE PROCEDURE sp_validate_performance(
    IN p_performance_id INT,
    IN p_concert_id     INT,
    IN p_artist_id      INT,
    IN p_stage_id       INT,
    IN p_start          DATETIME,
    IN p_end            DATETIME)
BEGIN
    DECLARE v_concert_start DATETIME;
    DECLARE v_concert_end   DATETIME;
    DECLARE v_concert_venue INT;
    DECLARE v_stage_venue   INT;

    SELECT concert_start, concert_end, venue_id
      INTO v_concert_start, v_concert_end, v_concert_venue
      FROM concert WHERE concert_id = p_concert_id;

    SELECT venue_id INTO v_stage_venue
      FROM stage WHERE stage_id = p_stage_id;

    IF v_stage_venue <> v_concert_venue THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stage does not belong to the venue of this concert';
    END IF;

    IF p_start < v_concert_start OR p_end > v_concert_end THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Performance must take place within the concert start and end times';
    END IF;

    -- Two intervals overlap when each one starts before the other ends
    IF EXISTS (SELECT 1 FROM performance
                WHERE stage_id = p_stage_id
                  AND performance_id <> p_performance_id
                  AND p_start < end_time
                  AND p_end   > start_time) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stage is already booked for an overlapping time slot';
    END IF;

    IF EXISTS (SELECT 1 FROM performance
                WHERE artist_id = p_artist_id
                  AND performance_id <> p_performance_id
                  AND p_start < end_time
                  AND p_end   > start_time) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Artist is already performing somewhere else at this time';
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_performance_before_insert$$
CREATE TRIGGER trg_performance_before_insert
BEFORE INSERT ON performance
FOR EACH ROW
BEGIN
    -- performance_id is 0 before AUTO_INCREMENT assigns it
    CALL sp_validate_performance(0, NEW.concert_id, NEW.artist_id,
                                 NEW.stage_id, NEW.start_time, NEW.end_time);
END$$

DROP TRIGGER IF EXISTS trg_performance_before_update$$
CREATE TRIGGER trg_performance_before_update
BEFORE UPDATE ON performance
FOR EACH ROW
BEGIN
    CALL sp_validate_performance(OLD.performance_id, NEW.concert_id, NEW.artist_id,
                                 NEW.stage_id, NEW.start_time, NEW.end_time);
END$$

-- ---------------------------------------------------------------------
-- RULE 5-6: a ticket type must fit its concert
--   5. sales must close no later than the concert starts
--   6. total tickets offered for a concert cannot exceed venue capacity
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ticket_type_before_insert$$
CREATE TRIGGER trg_ticket_type_before_insert
BEFORE INSERT ON ticket_type
FOR EACH ROW
BEGIN
    DECLARE v_concert_start DATETIME;
    DECLARE v_capacity      INT;
    DECLARE v_already       INT;

    SELECT c.concert_start, v.capacity
      INTO v_concert_start, v_capacity
      FROM concert c JOIN venue v ON v.venue_id = c.venue_id
     WHERE c.concert_id = NEW.concert_id;

    IF NEW.sale_end > v_concert_start THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket sales must close before the concert starts';
    END IF;

    SELECT COALESCE(SUM(quantity_total), 0) INTO v_already
      FROM ticket_type WHERE concert_id = NEW.concert_id;

    IF v_already + NEW.quantity_total > v_capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Total tickets for this concert would exceed the venue capacity';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- RULE 7-10: a ticket can only be issued when
--   7. the concert has not been cancelled
--   8. the booking is still active (not cancelled / refunded)
--   9. the ticket type is not sold out (no overselling)
--  10. the attendee meets the concert's minimum age
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ticket_before_insert$$
CREATE TRIGGER trg_ticket_before_insert
BEFORE INSERT ON ticket
FOR EACH ROW
BEGIN
    DECLARE v_quantity       INT;
    DECLARE v_concert_status VARCHAR(20);
    DECLARE v_concert_start  DATETIME;
    DECLARE v_min_age        INT;
    DECLARE v_booking_status VARCHAR(20);
    DECLARE v_dob            DATE;
    DECLARE v_sold           INT;

    SELECT tt.quantity_total, c.status, c.concert_start, c.min_age
      INTO v_quantity, v_concert_status, v_concert_start, v_min_age
      FROM ticket_type tt JOIN concert c ON c.concert_id = tt.concert_id
     WHERE tt.ticket_type_id = NEW.ticket_type_id;

    SELECT b.status, a.date_of_birth
      INTO v_booking_status, v_dob
      FROM booking b JOIN attendee a ON a.attendee_id = b.attendee_id
     WHERE b.booking_id = NEW.booking_id;

    IF v_concert_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot issue tickets for a cancelled concert';
    END IF;

    IF v_booking_status IN ('Cancelled', 'Refunded') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot add tickets to a cancelled or refunded booking';
    END IF;

    -- Tickets in Pending bookings are counted too: they are reserved
    SELECT COUNT(*) INTO v_sold
      FROM ticket t JOIN booking b ON b.booking_id = t.booking_id
     WHERE t.ticket_type_id = NEW.ticket_type_id
       AND b.status IN ('Pending', 'Confirmed');

    IF v_sold >= v_quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This ticket type is sold out';
    END IF;

    IF TIMESTAMPDIFF(YEAR, v_dob, DATE(v_concert_start)) < v_min_age THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendee is below the minimum age for this concert';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- RULE 11: keep payments consistent with the booking status
--   Refunded  booking -> its completed payments become 'Refunded'
--   Cancelled booking -> its pending payments become 'Failed'
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_booking_after_update$$
CREATE TRIGGER trg_booking_after_update
AFTER UPDATE ON booking
FOR EACH ROW
BEGIN
    IF NEW.status = 'Refunded' AND OLD.status <> 'Refunded' THEN
        UPDATE payment SET status = 'Refunded'
         WHERE booking_id = NEW.booking_id AND status = 'Completed';
    ELSEIF NEW.status = 'Cancelled' AND OLD.status <> 'Cancelled' THEN
        UPDATE payment SET status = 'Failed'
         WHERE booking_id = NEW.booking_id AND status = 'Pending';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- FUNCTION: tickets still available for a ticket type
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_tickets_remaining$$
CREATE FUNCTION fn_tickets_remaining(p_ticket_type_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT;
    DECLARE v_sold  INT;

    SELECT quantity_total INTO v_total
      FROM ticket_type WHERE ticket_type_id = p_ticket_type_id;

    SELECT COUNT(*) INTO v_sold
      FROM ticket t JOIN booking b ON b.booking_id = t.booking_id
     WHERE t.ticket_type_id = p_ticket_type_id
       AND b.status IN ('Pending', 'Confirmed');

    RETURN v_total - v_sold;
END$$

-- ---------------------------------------------------------------------
-- PROCEDURE: book tickets as one atomic transaction
--   booking + N tickets + payment are all saved, or nothing is saved.
--   SELECT ... FOR UPDATE locks the ticket type row so two customers
--   buying the last ticket at the same moment cannot both succeed.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_book_tickets$$
CREATE PROCEDURE sp_book_tickets(
    IN  p_attendee_id      INT,
    IN  p_ticket_type_id   INT,
    IN  p_quantity         INT,
    IN  p_method           VARCHAR(20),
    IN  p_transaction_ref  VARCHAR(40),
    OUT p_booking_id       INT)
BEGIN
    DECLARE v_price       DECIMAL(10,2);
    DECLARE v_quantity    INT;
    DECLARE v_sale_start  DATETIME;
    DECLARE v_sale_end    DATETIME;
    DECLARE v_concert_id  INT;
    DECLARE v_status      VARCHAR(20);
    DECLARE v_sold        INT;
    DECLARE i             INT DEFAULT 0;

    -- any error -> undo everything, then pass the error to the caller
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantity IS NULL OR p_quantity NOT BETWEEN 1 AND 10 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'You can book between 1 and 10 tickets at a time';
    END IF;

    START TRANSACTION;

    SELECT tt.price_usd, tt.quantity_total, tt.sale_start, tt.sale_end,
           tt.concert_id, c.status
      INTO v_price, v_quantity, v_sale_start, v_sale_end,
           v_concert_id, v_status
      FROM ticket_type tt JOIN concert c ON c.concert_id = tt.concert_id
     WHERE tt.ticket_type_id = p_ticket_type_id
       FOR UPDATE;

    IF v_price IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ticket type not found';
    END IF;

    IF v_status <> 'On Sale' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tickets for this concert are not on sale';
    END IF;

    IF NOW() NOT BETWEEN v_sale_start AND v_sale_end THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This ticket type is outside its sale window';
    END IF;

    SELECT COUNT(*) INTO v_sold
      FROM ticket t JOIN booking b ON b.booking_id = t.booking_id
     WHERE t.ticket_type_id = p_ticket_type_id
       AND b.status IN ('Pending', 'Confirmed');

    IF v_sold + p_quantity > v_quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough tickets remaining';
    END IF;

    INSERT INTO booking (attendee_id, status) VALUES (p_attendee_id, 'Pending');
    SET p_booking_id = LAST_INSERT_ID();

    WHILE i < p_quantity DO
        INSERT INTO ticket (booking_id, ticket_type_id, ticket_code, price_paid_usd)
        VALUES (p_booking_id, p_ticket_type_id,
                CONCAT('E', LPAD(v_concert_id, 2, '0'), '-',
                       UPPER(LEFT(REPLACE(UUID(), '-', ''), 8))),
                v_price);
        SET i = i + 1;
    END WHILE;

    INSERT INTO payment (booking_id, amount_usd, method, transaction_ref, status)
    VALUES (p_booking_id, v_price * p_quantity, p_method, p_transaction_ref, 'Completed');

    UPDATE booking SET status = 'Confirmed' WHERE booking_id = p_booking_id;

    COMMIT;
END$$

-- ---------------------------------------------------------------------
-- PROCEDURE: cancel a booking
--   paid booking   -> 'Refunded'  (trigger refunds the payments)
--   unpaid booking -> 'Cancelled' (trigger fails pending payments)
--   Either way its tickets stop counting as sold, freeing inventory.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_cancel_booking$$
CREATE PROCEDURE sp_cancel_booking(IN p_booking_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_paid   DECIMAL(10,2);

    SELECT status INTO v_status FROM booking WHERE booking_id = p_booking_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking not found';
    ELSEIF v_status IN ('Cancelled', 'Refunded') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking is already cancelled';
    END IF;

    IF EXISTS (SELECT 1
                 FROM ticket t
                 JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
                 JOIN concert c      ON c.concert_id = tt.concert_id
                WHERE t.booking_id = p_booking_id
                  AND c.status = 'Completed') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot cancel a booking for a concert that has already taken place';
    END IF;

    SELECT COALESCE(SUM(amount_usd), 0) INTO v_paid
      FROM payment WHERE booking_id = p_booking_id AND status = 'Completed';

    UPDATE booking
       SET status = IF(v_paid > 0, 'Refunded', 'Cancelled')
     WHERE booking_id = p_booking_id;

    SELECT p_booking_id AS booking_id,
           IF(v_paid > 0, 'Refunded', 'Cancelled') AS new_status,
           v_paid AS amount_refunded_usd;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- VIEWS - saved queries the box office and management use every day
-- ---------------------------------------------------------------------

-- Full line-up of every concert
CREATE OR REPLACE VIEW v_concert_lineup AS
SELECT c.concert_id,
       c.concert_name,
       v.venue_name,
       ci.city_name,
       s.stage_name,
       a.artist_name,
       co.country_name                                   AS artist_country,
       p.start_time,
       p.end_time,
       TIMESTAMPDIFF(MINUTE, p.start_time, p.end_time)   AS set_minutes,
       p.is_headliner
FROM performance p
JOIN concert c  ON c.concert_id  = p.concert_id
JOIN stage s    ON s.stage_id    = p.stage_id
JOIN venue v    ON v.venue_id    = c.venue_id
JOIN city ci    ON ci.city_id    = v.city_id
JOIN artist a   ON a.artist_id   = p.artist_id
JOIN country co ON co.country_id = a.country_id;

-- Live stock level of every ticket type
CREATE OR REPLACE VIEW v_ticket_availability AS
SELECT tt.ticket_type_id,
       c.concert_name,
       tt.type_name,
       tt.price_usd,
       tt.quantity_total,
       COUNT(b.booking_id)                                    AS tickets_sold,
       tt.quantity_total - COUNT(b.booking_id)                AS tickets_remaining,
       ROUND(100 * COUNT(b.booking_id) / tt.quantity_total, 2) AS pct_sold
FROM ticket_type tt
JOIN concert c       ON c.concert_id = tt.concert_id
LEFT JOIN ticket t   ON t.ticket_type_id = tt.ticket_type_id
LEFT JOIN booking b  ON b.booking_id = t.booking_id
                    AND b.status IN ('Pending', 'Confirmed')
GROUP BY tt.ticket_type_id, c.concert_name, tt.type_name,
         tt.price_usd, tt.quantity_total;

-- Money in and money out per concert.
-- Each total is computed in its own derived table BEFORE joining, so that
-- joining tickets, sponsors and performances together does not multiply
-- rows and double-count amounts (the "fan-out" problem).
CREATE OR REPLACE VIEW v_concert_financials AS
SELECT c.concert_id,
       c.concert_name,
       c.status,
       COALESCE(ts.tickets_sold, 0)    AS tickets_sold,
       COALESCE(ts.ticket_revenue, 0)  AS ticket_revenue_usd,
       COALESCE(sp.sponsorship, 0)     AS sponsorship_usd,
       COALESCE(af.artist_fees, 0)     AS artist_fees_usd
FROM concert c
LEFT JOIN (SELECT tt.concert_id,
                  COUNT(*)              AS tickets_sold,
                  SUM(t.price_paid_usd) AS ticket_revenue
             FROM ticket t
             JOIN booking b      ON b.booking_id = t.booking_id AND b.status = 'Confirmed'
             JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
            GROUP BY tt.concert_id) ts ON ts.concert_id = c.concert_id
LEFT JOIN (SELECT concert_id, SUM(contribution_usd) AS sponsorship
             FROM concert_sponsor GROUP BY concert_id) sp ON sp.concert_id = c.concert_id
LEFT JOIN (SELECT concert_id, SUM(agreed_fee_usd) AS artist_fees
             FROM performance GROUP BY concert_id) af ON af.concert_id = c.concert_id;

-- One line per booking: what was due, what was paid, what is outstanding
CREATE OR REPLACE VIEW v_booking_summary AS
SELECT b.booking_id,
       CONCAT(a.first_name, ' ', a.last_name)   AS attendee,
       b.booking_date,
       b.status,
       COUNT(t.ticket_id)                       AS tickets,
       COALESCE(SUM(t.price_paid_usd), 0)       AS amount_due_usd,
       COALESCE(pay.paid, 0)                    AS amount_paid_usd,
       COALESCE(SUM(t.price_paid_usd), 0) - COALESCE(pay.paid, 0) AS balance_usd
FROM booking b
JOIN attendee a     ON a.attendee_id = b.attendee_id
LEFT JOIN ticket t  ON t.booking_id = b.booking_id
LEFT JOIN (SELECT booking_id, SUM(amount_usd) AS paid
             FROM payment WHERE status = 'Completed'
            GROUP BY booking_id) pay ON pay.booking_id = b.booking_id
GROUP BY b.booking_id, a.first_name, a.last_name, b.booking_date, b.status, pay.paid;
