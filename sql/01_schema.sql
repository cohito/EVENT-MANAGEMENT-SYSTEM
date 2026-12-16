-- =====================================================================
--  African Music Concert Management System
--  File 01 : Schema - tables, primary/foreign keys, constraints, indexes
--  Target  : MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16)
-- =====================================================================
--  All money is stored in US dollars (USD) so that concerts held in
--  different African countries can be compared and aggregated directly.
-- =====================================================================

DROP DATABASE IF EXISTS afro_concerts;
CREATE DATABASE afro_concerts
    CHARACTER SET utf8mb4            -- supports accented names e.g. "Angélique"
    COLLATE utf8mb4_0900_ai_ci;
USE afro_concerts;

-- ---------------------------------------------------------------------
-- 1. Reference / lookup tables
-- ---------------------------------------------------------------------

CREATE TABLE country (
    country_id    INT          NOT NULL AUTO_INCREMENT,
    country_name  VARCHAR(60)  NOT NULL,
    iso_code      CHAR(2)      NOT NULL,
    region        ENUM('North Africa','West Africa','Central Africa',
                       'East Africa','Southern Africa') NOT NULL,
    CONSTRAINT pk_country       PRIMARY KEY (country_id),
    CONSTRAINT uq_country_name  UNIQUE (country_name),
    CONSTRAINT uq_country_iso   UNIQUE (iso_code),
    CONSTRAINT chk_country_iso  CHECK (CHAR_LENGTH(iso_code) = 2)
);

CREATE TABLE city (
    city_id     INT          NOT NULL AUTO_INCREMENT,
    city_name   VARCHAR(60)  NOT NULL,
    country_id  INT          NOT NULL,
    CONSTRAINT pk_city          PRIMARY KEY (city_id),
    CONSTRAINT uq_city_country  UNIQUE (city_name, country_id),
    CONSTRAINT fk_city_country  FOREIGN KEY (country_id)
        REFERENCES country (country_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE genre (
    genre_id           INT          NOT NULL AUTO_INCREMENT,
    genre_name         VARCHAR(40)  NOT NULL,
    origin_country_id  INT          NULL,      -- NULL = pan-African genre
    CONSTRAINT pk_genre          PRIMARY KEY (genre_id),
    CONSTRAINT uq_genre_name     UNIQUE (genre_name),
    CONSTRAINT fk_genre_country  FOREIGN KEY (origin_country_id)
        REFERENCES country (country_id) ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---------------------------------------------------------------------
-- 2. Venues and stages
-- ---------------------------------------------------------------------

CREATE TABLE venue (
    venue_id    INT           NOT NULL AUTO_INCREMENT,
    venue_name  VARCHAR(100)  NOT NULL,
    city_id     INT           NOT NULL,
    address     VARCHAR(150)  NOT NULL,
    capacity    INT           NOT NULL,
    venue_type  ENUM('Stadium','Arena','Open Grounds','Theatre','Club') NOT NULL,
    CONSTRAINT pk_venue          PRIMARY KEY (venue_id),
    CONSTRAINT uq_venue_city     UNIQUE (venue_name, city_id),
    CONSTRAINT chk_venue_cap     CHECK (capacity > 0),
    CONSTRAINT fk_venue_city     FOREIGN KEY (city_id)
        REFERENCES city (city_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE stage (
    stage_id        INT          NOT NULL AUTO_INCREMENT,
    venue_id        INT          NOT NULL,
    stage_name      VARCHAR(60)  NOT NULL,
    stage_capacity  INT          NOT NULL,
    CONSTRAINT pk_stage          PRIMARY KEY (stage_id),
    CONSTRAINT uq_stage_venue    UNIQUE (venue_id, stage_name),
    CONSTRAINT chk_stage_cap     CHECK (stage_capacity > 0),
    CONSTRAINT fk_stage_venue    FOREIGN KEY (venue_id)
        REFERENCES venue (venue_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 3. Artists and their genres (many-to-many)
-- ---------------------------------------------------------------------

CREATE TABLE artist (
    artist_id          INT            NOT NULL AUTO_INCREMENT,
    artist_name        VARCHAR(80)    NOT NULL,   -- stage / performing name
    country_id         INT            NOT NULL,
    artist_type        ENUM('Solo','Group','Band','DJ') NOT NULL DEFAULT 'Solo',
    career_start_year  SMALLINT       NOT NULL,
    standard_fee_usd   DECIMAL(12,2)  NOT NULL,
    CONSTRAINT pk_artist          PRIMARY KEY (artist_id),
    CONSTRAINT uq_artist_name     UNIQUE (artist_name),
    CONSTRAINT chk_artist_year    CHECK (career_start_year BETWEEN 1950 AND 2100),
    CONSTRAINT chk_artist_fee     CHECK (standard_fee_usd >= 0),
    CONSTRAINT fk_artist_country  FOREIGN KEY (country_id)
        REFERENCES country (country_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE artist_genre (
    artist_id   INT      NOT NULL,
    genre_id    INT      NOT NULL,
    is_primary  BOOLEAN  NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_artist_genre  PRIMARY KEY (artist_id, genre_id),
    CONSTRAINT fk_ag_artist     FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ag_genre      FOREIGN KEY (genre_id)
        REFERENCES genre (genre_id)   ON UPDATE CASCADE ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 4. Organisers, sponsors and concerts
-- ---------------------------------------------------------------------

CREATE TABLE organizer (
    organizer_id    INT           NOT NULL AUTO_INCREMENT,
    company_name    VARCHAR(100)  NOT NULL,
    contact_person  VARCHAR(80)   NOT NULL,
    email           VARCHAR(120)  NOT NULL,
    phone           VARCHAR(20)   NOT NULL,
    country_id      INT           NOT NULL,
    CONSTRAINT pk_organizer         PRIMARY KEY (organizer_id),
    CONSTRAINT uq_organizer_name    UNIQUE (company_name),
    CONSTRAINT uq_organizer_email   UNIQUE (email),
    CONSTRAINT chk_organizer_email  CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT chk_organizer_phone  CHECK (phone LIKE '+%'),
    CONSTRAINT fk_organizer_country FOREIGN KEY (country_id)
        REFERENCES country (country_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE concert (
    concert_id     INT           NOT NULL AUTO_INCREMENT,
    concert_name   VARCHAR(120)  NOT NULL,
    organizer_id   INT           NOT NULL,
    venue_id       INT           NOT NULL,
    concert_start  DATETIME      NOT NULL,
    concert_end    DATETIME      NOT NULL,
    status         ENUM('Scheduled','On Sale','Sold Out','Completed','Cancelled')
                                 NOT NULL DEFAULT 'Scheduled',
    min_age        TINYINT       NOT NULL DEFAULT 18,
    description    VARCHAR(255)  NULL,
    CONSTRAINT pk_concert           PRIMARY KEY (concert_id),
    CONSTRAINT uq_concert_name_date UNIQUE (concert_name, concert_start),
    CONSTRAINT chk_concert_times    CHECK (concert_end > concert_start),
    CONSTRAINT chk_concert_age      CHECK (min_age BETWEEN 0 AND 21),
    CONSTRAINT fk_concert_organizer FOREIGN KEY (organizer_id)
        REFERENCES organizer (organizer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_concert_venue     FOREIGN KEY (venue_id)
        REFERENCES venue (venue_id)         ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE sponsor (
    sponsor_id    INT           NOT NULL AUTO_INCREMENT,
    sponsor_name  VARCHAR(100)  NOT NULL,
    industry      VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_sponsor       PRIMARY KEY (sponsor_id),
    CONSTRAINT uq_sponsor_name  UNIQUE (sponsor_name)
);

CREATE TABLE concert_sponsor (
    concert_id        INT            NOT NULL,
    sponsor_id        INT            NOT NULL,
    tier              ENUM('Platinum','Gold','Silver') NOT NULL,
    contribution_usd  DECIMAL(12,2)  NOT NULL,
    CONSTRAINT pk_concert_sponsor  PRIMARY KEY (concert_id, sponsor_id),
    CONSTRAINT chk_cs_amount       CHECK (contribution_usd > 0),
    CONSTRAINT fk_cs_concert       FOREIGN KEY (concert_id)
        REFERENCES concert (concert_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_cs_sponsor       FOREIGN KEY (sponsor_id)
        REFERENCES sponsor (sponsor_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- 5. Schedule: which artist performs at which concert, on which stage,
--    and when. Overlap rules are enforced by triggers (file 02).
-- ---------------------------------------------------------------------

CREATE TABLE performance (
    performance_id  INT            NOT NULL AUTO_INCREMENT,
    concert_id      INT            NOT NULL,
    artist_id       INT            NOT NULL,
    stage_id        INT            NOT NULL,
    start_time      DATETIME       NOT NULL,
    end_time        DATETIME       NOT NULL,
    is_headliner    BOOLEAN        NOT NULL DEFAULT FALSE,
    agreed_fee_usd  DECIMAL(12,2)  NOT NULL,
    CONSTRAINT pk_performance           PRIMARY KEY (performance_id),
    CONSTRAINT uq_performance_artist    UNIQUE (concert_id, artist_id),
    CONSTRAINT chk_performance_times    CHECK (end_time > start_time),
    CONSTRAINT chk_performance_fee      CHECK (agreed_fee_usd >= 0),
    CONSTRAINT fk_performance_concert   FOREIGN KEY (concert_id)
        REFERENCES concert (concert_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_performance_artist    FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id)   ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_performance_stage     FOREIGN KEY (stage_id)
        REFERENCES stage (stage_id)     ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- 6. Ticketing: ticket types, attendees, bookings, tickets, payments
-- ---------------------------------------------------------------------

CREATE TABLE ticket_type (
    ticket_type_id  INT            NOT NULL AUTO_INCREMENT,
    concert_id      INT            NOT NULL,
    type_name       ENUM('Early Bird','Regular','VIP','VVIP') NOT NULL,
    price_usd       DECIMAL(10,2)  NOT NULL,
    quantity_total  INT            NOT NULL,
    sale_start      DATETIME       NOT NULL,
    sale_end        DATETIME       NOT NULL,
    CONSTRAINT pk_ticket_type        PRIMARY KEY (ticket_type_id),
    CONSTRAINT uq_ticket_type        UNIQUE (concert_id, type_name),
    CONSTRAINT chk_tt_price          CHECK (price_usd >= 0),
    CONSTRAINT chk_tt_quantity       CHECK (quantity_total > 0),
    CONSTRAINT chk_tt_sale_window    CHECK (sale_end > sale_start),
    CONSTRAINT fk_tt_concert         FOREIGN KEY (concert_id)
        REFERENCES concert (concert_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE attendee (
    attendee_id    INT           NOT NULL AUTO_INCREMENT,
    first_name     VARCHAR(50)   NOT NULL,
    last_name      VARCHAR(50)   NOT NULL,
    email          VARCHAR(120)  NOT NULL,
    phone          VARCHAR(20)   NOT NULL,
    date_of_birth  DATE          NOT NULL,
    country_id     INT           NOT NULL,
    registered_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_attendee          PRIMARY KEY (attendee_id),
    CONSTRAINT uq_attendee_email    UNIQUE (email),
    CONSTRAINT uq_attendee_phone    UNIQUE (phone),
    CONSTRAINT chk_attendee_email   CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT chk_attendee_phone   CHECK (phone LIKE '+%'),
    CONSTRAINT fk_attendee_country  FOREIGN KEY (country_id)
        REFERENCES country (country_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE booking (
    booking_id    INT       NOT NULL AUTO_INCREMENT,
    attendee_id   INT       NOT NULL,
    booking_date  DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status        ENUM('Pending','Confirmed','Cancelled','Refunded')
                            NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_booking           PRIMARY KEY (booking_id),
    CONSTRAINT fk_booking_attendee  FOREIGN KEY (attendee_id)
        REFERENCES attendee (attendee_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE ticket (
    ticket_id       INT            NOT NULL AUTO_INCREMENT,
    booking_id      INT            NOT NULL,
    ticket_type_id  INT            NOT NULL,
    ticket_code     VARCHAR(20)    NOT NULL,   -- printed on the QR code
    price_paid_usd  DECIMAL(10,2)  NOT NULL,   -- price at time of sale
    checked_in_at   DATETIME       NULL,       -- NULL = not yet scanned at gate
    CONSTRAINT pk_ticket             PRIMARY KEY (ticket_id),
    CONSTRAINT uq_ticket_code        UNIQUE (ticket_code),
    CONSTRAINT chk_ticket_price      CHECK (price_paid_usd >= 0),
    CONSTRAINT fk_ticket_booking     FOREIGN KEY (booking_id)
        REFERENCES booking (booking_id)         ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ticket_type        FOREIGN KEY (ticket_type_id)
        REFERENCES ticket_type (ticket_type_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE payment (
    payment_id       INT            NOT NULL AUTO_INCREMENT,
    booking_id       INT            NOT NULL,
    amount_usd       DECIMAL(10,2)  NOT NULL,
    method           ENUM('M-Pesa','MTN MoMo','Airtel Money','Card',
                          'Bank Transfer','Cash') NOT NULL,
    transaction_ref  VARCHAR(40)    NOT NULL,
    status           ENUM('Pending','Completed','Failed','Refunded')
                                    NOT NULL DEFAULT 'Pending',
    payment_date     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_payment          PRIMARY KEY (payment_id),
    CONSTRAINT uq_payment_ref      UNIQUE (transaction_ref),
    CONSTRAINT chk_payment_amount  CHECK (amount_usd > 0),
    -- financial records must never disappear, so RESTRICT not CASCADE
    CONSTRAINT fk_payment_booking  FOREIGN KEY (booking_id)
        REFERENCES booking (booking_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- 7. Secondary indexes
--    InnoDB already indexes every PRIMARY KEY, UNIQUE constraint and
--    FOREIGN KEY column. The indexes below support the most frequent
--    searches and the overlap checks done by the triggers.
-- ---------------------------------------------------------------------

-- "What concerts are coming up?" - range search on date, filtered by status
CREATE INDEX idx_concert_start_status ON concert (concert_start, status);

-- Stage-clash and artist-clash checks scan by stage/artist and time
CREATE INDEX idx_perf_stage_time  ON performance (stage_id, start_time, end_time);
CREATE INDEX idx_perf_artist_time ON performance (artist_id, start_time, end_time);

-- Box-office search for a customer by name
CREATE INDEX idx_attendee_name ON attendee (last_name, first_name);

-- A customer's booking history, newest first (also serves the FK)
CREATE INDEX idx_booking_attendee_date ON booking (attendee_id, booking_date);

-- Finance reports filter on payment status and date
CREATE INDEX idx_payment_status_date ON payment (status, payment_date);
