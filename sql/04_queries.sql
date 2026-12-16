-- =====================================================================
--  African Music Concert Management System
--  File 04 : Queries - CRUD, joins, aggregations, subqueries,
--            CTEs, window functions, views and index usage
--  Run after files 01-03. The whole file can be run top to bottom:
--  data changes in Part A are rolled back at the end of that part, so
--  the sample data stays the same every time you run it.
-- =====================================================================

USE afro_concerts;

-- MySQL Workbench's "safe update" mode blocks some of the UPDATE/DELETE
-- demos below; switch it off for this session only.
SET SQL_SAFE_UPDATES = 0;

-- #####################################################################
--  PART A - CRUD (Create, Read, Update, Delete)
-- #####################################################################
START TRANSACTION;

-- A1. CREATE - register a new fan
INSERT INTO attendee (first_name, last_name, email, phone, date_of_birth, country_id)
VALUES ('Makena', 'Gitau', 'makena.gitau@mail.example', '+254712345699', '1999-05-17', 1);

SELECT * FROM attendee WHERE email = 'makena.gitau@mail.example';

-- A2. CREATE - sign a new Kenyan Gengetone act and add them to the
--     Nairobi line-up (the trigger checks the stage slot is free)
INSERT INTO artist (artist_name, country_id, artist_type, career_start_year, standard_fee_usd)
VALUES ('Mejja', 1, 'Solo', 2008, 15000);

INSERT INTO artist_genre (artist_id, genre_id, is_primary)
SELECT artist_id, 4, TRUE FROM artist WHERE artist_name = 'Mejja';

INSERT INTO performance (concert_id, artist_id, stage_id, start_time, end_time, agreed_fee_usd)
SELECT 4, artist_id, 2, '2026-12-27 17:00:00', '2026-12-27 17:40:00', 15000
FROM artist WHERE artist_name = 'Mejja';

-- A3. READ - every Kenyan artist, most expensive first
SELECT artist_name, artist_type, career_start_year, standard_fee_usd
FROM artist
WHERE country_id = (SELECT country_id FROM country WHERE iso_code = 'KE')
ORDER BY standard_fee_usd DESC;

-- A4. READ - box-office search for a fan by part of their name
SELECT attendee_id, first_name, last_name, email, phone
FROM attendee
WHERE last_name LIKE 'K%' OR first_name LIKE 'K%'
ORDER BY last_name, first_name;

-- A5. UPDATE - Lagos tickets go on sale and prices rise 10% before launch
UPDATE concert SET status = 'On Sale' WHERE concert_id = 7;

UPDATE ticket_type
SET price_usd = ROUND(price_usd * 1.10, 2)
WHERE concert_id = 7;

SELECT type_name, price_usd FROM ticket_type WHERE concert_id = 7;

-- A6. UPDATE - scan a ticket at the gate (only if not already scanned)
UPDATE ticket
SET checked_in_at = NOW()
WHERE ticket_code = 'E04-0001' AND checked_in_at IS NULL;

-- A7. DELETE - remove the trial artist again
--     (artist_genre rows are removed automatically by ON DELETE CASCADE)
DELETE FROM performance
WHERE artist_id = (SELECT artist_id FROM artist WHERE artist_name = 'Mejja');
DELETE FROM artist WHERE artist_name = 'Mejja';

-- A8. DELETE - remove fans who registered but never made a booking
SELECT attendee_id, first_name, last_name FROM attendee
WHERE attendee_id NOT IN (SELECT attendee_id FROM booking);

DELETE FROM attendee
WHERE attendee_id NOT IN (SELECT attendee_id FROM booking);

ROLLBACK;   -- undo Part A so the sample data is unchanged


-- #####################################################################
--  PART B - JOINS
-- #####################################################################

-- B1. Full running order for Taste of Africa: Nairobi 2026 (6-table join)
SELECT s.stage_name,
       DATE_FORMAT(p.start_time, '%H:%i') AS starts,
       DATE_FORMAT(p.end_time,   '%H:%i') AS ends,
       a.artist_name,
       co.country_name AS from_country,
       g.genre_name    AS primary_genre,
       IF(p.is_headliner, 'HEADLINER', '') AS billing
FROM performance p
JOIN stage s         ON s.stage_id    = p.stage_id
JOIN artist a        ON a.artist_id   = p.artist_id
JOIN country co      ON co.country_id = a.country_id
JOIN artist_genre ag ON ag.artist_id  = a.artist_id AND ag.is_primary = TRUE
JOIN genre g         ON g.genre_id    = ag.genre_id
WHERE p.concert_id = 4
ORDER BY p.start_time;

-- B2. Gate list: every valid ticket for the Johannesburg concert
SELECT t.ticket_code,
       CONCAT(fan.first_name, ' ', fan.last_name) AS ticket_holder,
       tt.type_name,
       t.price_paid_usd,
       b.status AS booking_status
FROM ticket t
JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
JOIN booking b      ON b.booking_id      = t.booking_id
JOIN attendee fan   ON fan.attendee_id   = b.attendee_id
WHERE tt.concert_id = 5
  AND b.status = 'Confirmed'
ORDER BY tt.price_usd DESC, ticket_holder;

-- B3. LEFT JOIN - number of artists per genre, including genres with none
SELECT g.genre_name,
       COALESCE(c.country_name, 'Pan-African') AS origin,
       COUNT(ag.artist_id) AS artists
FROM genre g
LEFT JOIN country c       ON c.country_id = g.origin_country_id
LEFT JOIN artist_genre ag ON ag.genre_id  = g.genre_id
GROUP BY g.genre_id, g.genre_name, c.country_name
ORDER BY artists DESC, g.genre_name;

-- B4. Anti-join - artists on the roster who have never been booked
SELECT a.artist_name, co.country_name, a.standard_fee_usd
FROM artist a
JOIN country co      ON co.country_id = a.country_id
LEFT JOIN performance p ON p.artist_id = a.artist_id
WHERE p.performance_id IS NULL;

-- B5. Self-join - pairs of artists from the same country on the same bill
SELECT c.concert_name,
       co.country_name,
       a1.artist_name AS artist_1,
       a2.artist_name AS artist_2
FROM performance p1
JOIN performance p2 ON p2.concert_id = p1.concert_id
                   AND p2.artist_id  > p1.artist_id
JOIN artist a1      ON a1.artist_id  = p1.artist_id
JOIN artist a2      ON a2.artist_id  = p2.artist_id
                   AND a2.country_id = a1.country_id
JOIN concert c      ON c.concert_id  = p1.concert_id
JOIN country co     ON co.country_id = a1.country_id
ORDER BY c.concert_name, artist_1, artist_2;


-- #####################################################################
--  PART C - AGGREGATION
-- #####################################################################

-- C1. Sales and revenue per concert (only confirmed bookings count)
SELECT c.concert_name,
       c.status,
       COUNT(t.ticket_id)                 AS tickets_sold,
       COALESCE(SUM(t.price_paid_usd), 0) AS ticket_revenue_usd,
       ROUND(AVG(t.price_paid_usd), 2)    AS avg_ticket_price_usd
FROM concert c
LEFT JOIN ticket_type tt ON tt.concert_id = c.concert_id
LEFT JOIN ticket t       ON t.ticket_type_id = tt.ticket_type_id
                        AND t.booking_id IN (SELECT booking_id FROM booking
                                              WHERE status = 'Confirmed')
GROUP BY c.concert_id, c.concert_name, c.status
ORDER BY ticket_revenue_usd DESC;

-- C2. How fans pay: totals per payment method and share of all revenue
SELECT method,
       COUNT(*)        AS payments,
       SUM(amount_usd) AS total_usd,
       ROUND(100 * SUM(amount_usd) / SUM(SUM(amount_usd)) OVER (), 1) AS pct_of_revenue
FROM payment
WHERE status = 'Completed'
GROUP BY method
ORDER BY total_usd DESC;

-- C3. Attendance rate at completed concerts (no-shows = not scanned)
SELECT c.concert_name,
       COUNT(t.ticket_id)     AS tickets_issued,
       COUNT(t.checked_in_at) AS checked_in,
       ROUND(100 * COUNT(t.checked_in_at) / COUNT(t.ticket_id), 1) AS attendance_pct
FROM concert c
JOIN ticket_type tt ON tt.concert_id = c.concert_id
JOIN ticket t       ON t.ticket_type_id = tt.ticket_type_id
JOIN booking b      ON b.booking_id = t.booking_id AND b.status = 'Confirmed'
WHERE c.status = 'Completed'
GROUP BY c.concert_id, c.concert_name;

-- C4. Fan demographics by region and age band
SELECT co.region,
       CASE
           WHEN TIMESTAMPDIFF(YEAR, a.date_of_birth, CURDATE()) < 25 THEN '18-24'
           WHEN TIMESTAMPDIFF(YEAR, a.date_of_birth, CURDATE()) < 35 THEN '25-34'
           ELSE '35+'
       END      AS age_band,
       COUNT(*) AS fans
FROM attendee a
JOIN country co ON co.country_id = a.country_id
GROUP BY co.region, age_band
ORDER BY co.region, age_band;

-- C5. HAVING - genres whose artists average more than USD 100,000 per show
SELECT g.genre_name,
       COUNT(*)                          AS artists,
       ROUND(AVG(a.standard_fee_usd), 0) AS avg_fee_usd,
       MAX(a.standard_fee_usd)           AS top_fee_usd
FROM artist a
JOIN artist_genre ag ON ag.artist_id = a.artist_id AND ag.is_primary = TRUE
JOIN genre g         ON g.genre_id   = ag.genre_id
GROUP BY g.genre_id, g.genre_name
HAVING AVG(a.standard_fee_usd) > 100000
ORDER BY avg_fee_usd DESC;

-- C6. ROLLUP - sponsorship by tier with sub-totals and a grand total
SELECT IF(GROUPING(cs.tier),    'ALL TIERS',    cs.tier)        AS tier,
       IF(GROUPING(s.industry), '-- subtotal --', s.industry)   AS industry,
       SUM(cs.contribution_usd) AS total_usd
FROM concert_sponsor cs
JOIN sponsor s ON s.sponsor_id = cs.sponsor_id
GROUP BY cs.tier, s.industry WITH ROLLUP;


-- #####################################################################
--  PART D - SUBQUERIES
-- #####################################################################

-- D1. Fans who have spent more than the average fan
SELECT a.first_name, a.last_name, SUM(p.amount_usd) AS total_spent_usd
FROM attendee a
JOIN booking b ON b.attendee_id = a.attendee_id
JOIN payment p ON p.booking_id  = b.booking_id AND p.status = 'Completed'
GROUP BY a.attendee_id, a.first_name, a.last_name
HAVING SUM(p.amount_usd) > (
        SELECT AVG(per_fan.total)
        FROM (SELECT b2.attendee_id, SUM(p2.amount_usd) AS total
                FROM booking b2
                JOIN payment p2 ON p2.booking_id = b2.booking_id
               WHERE p2.status = 'Completed'
               GROUP BY b2.attendee_id) AS per_fan)
ORDER BY total_spent_usd DESC;

-- D2. Correlated subquery - artists who charge more than the average
--     artist from their own country
SELECT a.artist_name, co.country_name, a.standard_fee_usd
FROM artist a
JOIN country co ON co.country_id = a.country_id
WHERE a.standard_fee_usd > (SELECT AVG(a2.standard_fee_usd)
                              FROM artist a2
                             WHERE a2.country_id = a.country_id)
ORDER BY co.country_name, a.standard_fee_usd DESC;

-- D3. NOT EXISTS - concerts that have not sold a single ticket yet
SELECT c.concert_name, c.concert_start, c.status
FROM concert c
WHERE NOT EXISTS (SELECT 1
                    FROM ticket t
                    JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
                   WHERE tt.concert_id = c.concert_id);

-- D4. Bookings where the customer still owes money
SELECT * FROM v_booking_summary
WHERE status IN ('Pending', 'Confirmed') AND balance_usd > 0;


-- #####################################################################
--  PART E - CTEs AND WINDOW FUNCTIONS
-- #####################################################################

-- E1. Top 2 highest-paid artists in each African region
WITH ranked AS (
    SELECT co.region,
           a.artist_name,
           co.country_name,
           a.standard_fee_usd,
           DENSE_RANK() OVER (PARTITION BY co.region
                              ORDER BY a.standard_fee_usd DESC) AS fee_rank
    FROM artist a
    JOIN country co ON co.country_id = a.country_id
)
SELECT region, fee_rank, artist_name, country_name, standard_fee_usd
FROM ranked
WHERE fee_rank <= 2
ORDER BY region, fee_rank;

-- E2. Running total of ticket revenue for the Nairobi festival
SELECT DATE(b.booking_date)  AS sale_date,
       COUNT(*)              AS tickets,
       SUM(t.price_paid_usd) AS daily_revenue_usd,
       SUM(SUM(t.price_paid_usd)) OVER (ORDER BY DATE(b.booking_date)) AS cumulative_revenue_usd
FROM ticket t
JOIN booking b      ON b.booking_id = t.booking_id AND b.status = 'Confirmed'
JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
WHERE tt.concert_id = 4
GROUP BY DATE(b.booking_date)
ORDER BY sale_date;

-- E3. LAG - changeover time between acts on each Nairobi stage
SELECT s.stage_name,
       a.artist_name,
       DATE_FORMAT(p.start_time, '%H:%i') AS starts,
       LAG(a.artist_name) OVER w          AS previous_act,
       TIMESTAMPDIFF(MINUTE, LAG(p.end_time) OVER w, p.start_time) AS changeover_minutes
FROM performance p
JOIN stage s  ON s.stage_id  = p.stage_id
JOIN artist a ON a.artist_id = p.artist_id
WHERE p.concert_id = 4
WINDOW w AS (PARTITION BY p.stage_id ORDER BY p.start_time)
ORDER BY s.stage_name, p.start_time;

-- E4. Recursive CTE - daily sales for 1-14 December 2026, including days
--     with zero sales (a plain GROUP BY would skip those days)
WITH RECURSIVE calendar AS (
    SELECT DATE('2026-12-01') AS sale_day
    UNION ALL
    SELECT sale_day + INTERVAL 1 DAY FROM calendar WHERE sale_day < '2026-12-14'
)
SELECT cal.sale_day,
       COUNT(t.ticket_id)                 AS tickets_sold,
       COALESCE(SUM(t.price_paid_usd), 0) AS revenue_usd
FROM calendar cal
LEFT JOIN booking b ON DATE(b.booking_date) = cal.sale_day AND b.status = 'Confirmed'
LEFT JOIN ticket t  ON t.booking_id = b.booking_id
GROUP BY cal.sale_day
ORDER BY cal.sale_day;

-- E5. Loyal fans - people with confirmed tickets to more than one concert
WITH fan_concerts AS (
    SELECT DISTINCT b.attendee_id, tt.concert_id
    FROM booking b
    JOIN ticket t       ON t.booking_id = b.booking_id
    JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
    WHERE b.status = 'Confirmed'
)
SELECT CONCAT(a.first_name, ' ', a.last_name) AS fan,
       COUNT(*)                               AS concerts,
       GROUP_CONCAT(c.concert_name ORDER BY c.concert_start SEPARATOR ' | ') AS attended
FROM fan_concerts fc
JOIN attendee a ON a.attendee_id = fc.attendee_id
JOIN concert c  ON c.concert_id  = fc.concert_id
GROUP BY a.attendee_id, a.first_name, a.last_name
HAVING COUNT(*) > 1
ORDER BY concerts DESC, fan;


-- #####################################################################
--  PART F - VIEWS AND FUNCTION
-- #####################################################################

-- F1. Ticket stock levels - the VVIP tickets for Nairobi are sold out
SELECT * FROM v_ticket_availability ORDER BY pct_sold DESC LIMIT 5;

-- F2. Money in vs money out for each concert
SELECT * FROM v_concert_financials;

-- F3. The stored function used inline
SELECT tt.ticket_type_id, c.concert_name, tt.type_name,
       fn_tickets_remaining(tt.ticket_type_id) AS remaining
FROM ticket_type tt
JOIN concert c ON c.concert_id = tt.concert_id
WHERE c.concert_id = 4;


-- #####################################################################
--  PART G - INDEX USAGE (compare the "key" column of each plan)
-- #####################################################################

-- G1. Upcoming concerts - should use idx_concert_start_status
EXPLAIN
SELECT concert_name, concert_start FROM concert
WHERE concert_start BETWEEN '2027-01-01' AND '2027-12-31';

-- G2. The trigger's stage-clash check - should use idx_perf_stage_time
EXPLAIN
SELECT 1 FROM performance
WHERE stage_id = 1
  AND start_time < '2026-12-27 22:00:00'
  AND end_time   > '2026-12-27 21:30:00';

-- G3. Finance report - should use idx_payment_status_date
EXPLAIN
SELECT SUM(amount_usd) FROM payment
WHERE status = 'Completed'
  AND payment_date >= '2026-11-01';


-- #####################################################################
--  PART H - BOOKING TICKETS THROUGH THE STORED PROCEDURE
--  NOTE: this part is COMMITTED and adds a real booking every time it
--  runs. Re-run files 01-03 to reset the database.
--  The procedure checks the sale window against today's date: ticket
--  type 13 (Joburg Regular) is on sale until 13 Feb 2027.
-- #####################################################################

-- H1. Ngozi Obi buys 2 Regular tickets for Taste of Africa: Johannesburg 2027
CALL sp_book_tickets(29, 13, 2, 'M-Pesa',
                     CONCAT('MPESA-DEMO-', UNIX_TIMESTAMP()), @new_booking);

-- H2. The booking, its tickets and its payment were all created together
SELECT * FROM v_booking_summary WHERE booking_id = @new_booking;
SELECT ticket_code, price_paid_usd FROM ticket  WHERE booking_id = @new_booking;
SELECT method, amount_usd, status  FROM payment WHERE booking_id = @new_booking;
