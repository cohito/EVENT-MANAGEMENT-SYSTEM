-- =====================================================================
--  African Music Concert Management System
--  File 05 : Business-rule tests
--  Each test tries to break a rule. A small helper procedure runs the
--  statement, catches the error and prints PASS (rejected, as it should
--  be) or FAIL (accepted). Everything runs inside one transaction that
--  is rolled back, so the sample data is never changed.
-- =====================================================================

USE afro_concerts;

DROP PROCEDURE IF EXISTS sp_expect_error;
DELIMITER $$
CREATE PROCEDURE sp_expect_error(IN p_test_name VARCHAR(120), IN p_sql TEXT)
BEGIN
    DECLARE v_msg TEXT DEFAULT NULL;
    -- SQLWARNING is needed too: strict mode turns "Data truncated"
    -- (bad ENUM value) into an error, but its SQLSTATE is 01000,
    -- which belongs to the warning class, not the exception class.
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION, SQLWARNING
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
    END;

    SET @test_sql = p_sql;
    PREPARE test_stmt FROM @test_sql;
    EXECUTE test_stmt;
    DEALLOCATE PREPARE test_stmt;

    SELECT p_test_name AS test,
           IF(v_msg IS NULL, 'FAIL - statement was accepted', 'PASS - rejected') AS result,
           v_msg AS database_message;
END$$
DELIMITER ;

START TRANSACTION;

-- ---------------------------------------------------------------------
-- Rules enforced by triggers
-- ---------------------------------------------------------------------
CALL sp_expect_error('R1 No overselling: buy a 7th Nairobi VVIP ticket (only 6 exist)',
  "INSERT INTO ticket (booking_id, ticket_type_id, ticket_code, price_paid_usd)
   VALUES (19, 11, 'E04-TEST1', 400)");

CALL sp_expect_error('R2 No stage clash: book Youssou N''Dour on the Main Stage during Tems',
  "INSERT INTO performance (concert_id, artist_id, stage_id, start_time, end_time, agreed_fee_usd)
   VALUES (4, 29, 1, '2026-12-27 21:30:00', '2026-12-27 22:00:00', 140000)");

CALL sp_expect_error('R3 No double booking: Burna Boy on a second stage while headlining',
  "INSERT INTO performance (concert_id, artist_id, stage_id, start_time, end_time, agreed_fee_usd)
   VALUES (4, 1, 2, '2026-12-27 23:00:00', '2026-12-27 23:30:00', 1000)");

CALL sp_expect_error('R4 Stage must be at the concert venue: Nairobi concert on an FNB Stadium stage',
  "INSERT INTO performance (concert_id, artist_id, stage_id, start_time, end_time, agreed_fee_usd)
   VALUES (4, 30, 5, '2026-12-27 15:00:00', '2026-12-27 15:30:00', 1000)");

CALL sp_expect_error('R5 Set must be inside concert hours: performance at 10:00 before gates open',
  "INSERT INTO performance (concert_id, artist_id, stage_id, start_time, end_time, agreed_fee_usd)
   VALUES (4, 30, 2, '2026-12-27 10:00:00', '2026-12-27 11:00:00', 1000)");

CALL sp_expect_error('R6 No tickets for a cancelled concert (Kinshasa)',
  "INSERT INTO ticket (booking_id, ticket_type_id, ticket_code, price_paid_usd)
   VALUES (13, 6, 'E03-TEST1', 35)");

CALL sp_expect_error('R7 No tickets on a refunded booking',
  "INSERT INTO ticket (booking_id, ticket_type_id, ticket_code, price_paid_usd)
   VALUES (11, 9, 'E04-TEST2', 50)");

-- set-up for R8: a 14-year-old fan with a pending booking
INSERT INTO attendee (first_name, last_name, email, phone, date_of_birth, country_id)
VALUES ('Zawadi', 'Otieno', 'zawadi.otieno@mail.example', '+254712345698', '2012-01-01', 1);
INSERT INTO booking (attendee_id, status) VALUES (LAST_INSERT_ID(), 'Pending');
SET @teen_booking = LAST_INSERT_ID();

CALL sp_expect_error('R8 Minimum age: 14-year-old buys an 18+ Nairobi ticket',
  "INSERT INTO ticket (booking_id, ticket_type_id, ticket_code, price_paid_usd)
   VALUES (@teen_booking, 9, 'E04-TEST3', 50)");

CALL sp_expect_error('R9 Venue capacity: offer 5,000 more Lagos tickets (venue holds 6,000)',
  "INSERT INTO ticket_type (concert_id, type_name, price_usd, quantity_total, sale_start, sale_end)
   VALUES (7, 'Early Bird', 40, 5000, '2027-01-01', '2027-02-01')");

CALL sp_expect_error('R10 Sales must close before the concert starts',
  "INSERT INTO ticket_type (concert_id, type_name, price_usd, quantity_total, sale_start, sale_end)
   VALUES (7, 'Early Bird', 40, 10, '2027-01-01', '2027-05-01')");

-- ---------------------------------------------------------------------
-- Rules enforced by CHECK, UNIQUE, FOREIGN KEY and ENUM constraints
-- ---------------------------------------------------------------------
CALL sp_expect_error('C1 CHECK: ticket price cannot be negative',
  "INSERT INTO ticket_type (concert_id, type_name, price_usd, quantity_total, sale_start, sale_end)
   VALUES (7, 'Early Bird', -10, 10, '2027-01-01', '2027-02-01')");

CALL sp_expect_error('C2 CHECK: a concert cannot end before it starts',
  "INSERT INTO concert (concert_name, organizer_id, venue_id, concert_start, concert_end)
   VALUES ('Time Travel Gig', 1, 1, '2027-06-01 20:00:00', '2027-06-01 18:00:00')");

CALL sp_expect_error('C3 CHECK: e-mail must look like an e-mail address',
  "INSERT INTO attendee (first_name, last_name, email, phone, date_of_birth, country_id)
   VALUES ('Jabali', 'Mutua', 'not-an-email', '+254712345697', '1995-01-01', 1)");

CALL sp_expect_error('U1 UNIQUE: two fans cannot share an e-mail address',
  "INSERT INTO attendee (first_name, last_name, email, phone, date_of_birth, country_id)
   VALUES ('Wanjiku', 'Njoroge', 'wanjiku.kamau@mail.example', '+254712345696', '1996-02-02', 1)");

CALL sp_expect_error('U2 UNIQUE: an artist appears only once per concert line-up',
  "INSERT INTO performance (concert_id, artist_id, stage_id, start_time, end_time, agreed_fee_usd)
   VALUES (4, 12, 1, '2026-12-27 14:10:00', '2026-12-27 14:20:00', 1000)");

CALL sp_expect_error('F1 FOREIGN KEY: cannot delete an artist who has performances',
  "DELETE FROM artist WHERE artist_id = 1");

CALL sp_expect_error('F2 FOREIGN KEY: cannot delete a booking that has payment records',
  "DELETE FROM booking WHERE booking_id = 1");

CALL sp_expect_error('F3 FOREIGN KEY: cannot book a fan who does not exist',
  "INSERT INTO booking (attendee_id) VALUES (9999)");

CALL sp_expect_error('E1 ENUM: unsupported payment method',
  "INSERT INTO payment (booking_id, amount_usd, method, transaction_ref)
   VALUES (1, 10, 'Bitcoin', 'BTC-0001')");

-- ---------------------------------------------------------------------
-- Positive test: cancelling a booking frees its tickets
-- ---------------------------------------------------------------------
SELECT 'Before cancellation' AS step, fn_tickets_remaining(11) AS vvip_remaining;

CALL sp_cancel_booking(20);              -- Chukwuemeka cancels 2 VVIP tickets

SELECT 'After cancellation' AS step, fn_tickets_remaining(11) AS vvip_remaining;

SELECT payment_id, booking_id, amount_usd, status   -- trigger marked it Refunded
FROM payment WHERE booking_id = 20;

-- The VVIP ticket that was rejected in R1 can now be sold
INSERT INTO ticket (booking_id, ticket_type_id, ticket_code, price_paid_usd)
VALUES (19, 11, 'E04-TEST4', 400);
SELECT 'Re-sold after cancellation' AS step, fn_tickets_remaining(11) AS vvip_remaining;

-- ---------------------------------------------------------------------
-- Stored procedure input validation (kept last: the procedure's error
-- handler issues ROLLBACK, which ends this test transaction)
-- ---------------------------------------------------------------------
CALL sp_expect_error('P1 Procedure: cannot book 11 tickets in one go',
  "CALL sp_book_tickets(1, 13, 11, 'M-Pesa', 'MPESA-TEST-0001', @bk)");

ROLLBACK;
DROP PROCEDURE IF EXISTS sp_expect_error;
