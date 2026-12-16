-- =====================================================================
--  African Music Concert Management System
--  File 03 : Sample data
--  Run after 01_schema.sql and 02_business_logic.sql. Every row below
--  passes through the triggers, so the data obeys all business rules.
-- ---------------------------------------------------------------------
--  Artists are real African musicians, used only as realistic sample
--  data. All concerts, fees, bookings, organisers, sponsors and
--  attendees are fictional. E-mail addresses use the reserved
--  ".example" domain so they can never belong to a real person.
-- =====================================================================

USE afro_concerts;

-- ---------------------------------------------------------------------
-- Countries, cities, genres
-- ---------------------------------------------------------------------
INSERT INTO country (country_id, country_name, iso_code, region) VALUES
 (1,  'Kenya',                 'KE', 'East Africa'),
 (2,  'Nigeria',               'NG', 'West Africa'),
 (3,  'South Africa',          'ZA', 'Southern Africa'),
 (4,  'Ghana',                 'GH', 'West Africa'),
 (5,  'Tanzania',              'TZ', 'East Africa'),
 (6,  'Uganda',                'UG', 'East Africa'),
 (7,  'DR Congo',              'CD', 'Central Africa'),
 (8,  'Senegal',               'SN', 'West Africa'),
 (9,  'Benin',                 'BJ', 'West Africa'),
 (10, 'Ethiopia',              'ET', 'East Africa'),
 (11, 'Cameroon',              'CM', 'Central Africa'),
 (12, 'Mali',                  'ML', 'West Africa');

INSERT INTO city (city_id, city_name, country_id) VALUES
 (1,  'Nairobi',       1),
 (2,  'Mombasa',       1),
 (3,  'Lagos',         2),
 (4,  'Abuja',         2),
 (5,  'Johannesburg',  3),
 (6,  'Cape Town',     3),
 (7,  'Accra',         4),
 (8,  'Dar es Salaam', 5),
 (9,  'Kampala',       6),
 (10, 'Kinshasa',      7),
 (11, 'Dakar',         8),
 (12, 'Kisumu',        1);

INSERT INTO genre (genre_id, genre_name, origin_country_id) VALUES
 (1,  'Afrobeats',       2),
 (2,  'Amapiano',        3),
 (3,  'Bongo Flava',     5),
 (4,  'Gengetone',       1),
 (5,  'Benga',           1),
 (6,  'Highlife',        4),
 (7,  'Congolese Rumba', 7),
 (8,  'Mbalax',          8),
 (9,  'Afro-House',      3),
 (10, 'Afro-Pop',        NULL),
 (11, 'African Hip Hop', NULL),
 (12, 'Afro-Soul',       NULL),
 (13, 'Afro-Fusion',     2);

-- ---------------------------------------------------------------------
-- Venues and stages
-- ---------------------------------------------------------------------
INSERT INTO venue (venue_id, venue_name, city_id, address, capacity, venue_type) VALUES
 (1, 'Uhuru Gardens',                          1,  'Lang''ata Road',      30000, 'Open Grounds'),
 (2, 'Moi International Sports Centre',        1,  'Thika Road, Kasarani', 60000, 'Stadium'),
 (3, 'Eko Convention Centre',                  3,  'Victoria Island',      6000, 'Arena'),
 (4, 'FNB Stadium',                            5,  'Nasrec',              94000, 'Stadium'),
 (5, 'Accra Sports Stadium',                   7,  'Osu',                 40000, 'Stadium'),
 (6, 'Kololo Independence Grounds',            9,  'Kololo Hill',         25000, 'Open Grounds'),
 (7, 'Stade des Martyrs',                      10, 'Lingwala',            80000, 'Stadium'),
 (8, 'Leaders Club Grounds',                   8,  'Kinondoni',           15000, 'Open Grounds');

INSERT INTO stage (stage_id, venue_id, stage_name, stage_capacity) VALUES
 (1,  1, 'Main Stage',        25000),
 (2,  1, 'Savannah Stage',     5000),
 (3,  2, 'Main Stage',        60000),
 (4,  3, 'Grand Hall Stage',   6000),
 (5,  4, 'Main Stage',        90000),
 (6,  4, 'Amapiano Tent',      4000),
 (7,  5, 'Main Stage',        40000),
 (8,  6, 'Main Stage',        22000),
 (9,  6, 'Acoustic Stage',     3000),
 (10, 7, 'Main Stage',        80000),
 (11, 8, 'Main Stage',        15000);

-- ---------------------------------------------------------------------
-- Artists and genres
-- ---------------------------------------------------------------------
INSERT INTO artist (artist_id, artist_name, country_id, artist_type, career_start_year, standard_fee_usd) VALUES
 (1,  'Burna Boy',              2, 'Solo',  2010, 450000),
 (2,  'Wizkid',                 2, 'Solo',  2009, 400000),
 (3,  'Tems',                   2, 'Solo',  2018, 250000),
 (4,  'Davido',                 2, 'Solo',  2011, 380000),
 (5,  'Ayra Starr',             2, 'Solo',  2021, 150000),
 (6,  'Rema',                   2, 'Solo',  2019, 220000),
 (7,  'Sauti Sol',              1, 'Group', 2005, 120000),
 (8,  'Nyashinski',             1, 'Solo',  2002,  40000),
 (9,  'Bien',                   1, 'Solo',  2021,  45000),
 (10, 'Khaligraph Jones',       1, 'Solo',  2009,  35000),
 (11, 'Otile Brown',            1, 'Solo',  2014,  30000),
 (12, 'Nviiri the Storyteller', 1, 'Solo',  2018,  20000),
 (13, 'Diamond Platnumz',       5, 'Solo',  2009, 200000),
 (14, 'Zuchu',                  5, 'Solo',  2020,  80000),
 (15, 'Harmonize',              5, 'Solo',  2015,  90000),
 (16, 'Nandy',                  5, 'Solo',  2016,  50000),
 (17, 'Black Coffee',           3, 'DJ',    2005, 300000),
 (18, 'Tyla',                   3, 'Solo',  2019, 260000),
 (19, 'Kabza De Small',         3, 'DJ',    2015, 120000),
 (20, 'Master KG',              3, 'DJ',    2016,  90000),
 (21, 'Sho Madjozi',            3, 'Solo',  2016,  40000),
 (22, 'Sarkodie',               4, 'Solo',  2008, 100000),
 (23, 'Stonebwoy',              4, 'Solo',  2012,  90000),
 (24, 'Black Sherif',           4, 'Solo',  2019, 110000),
 (25, 'Eddy Kenzo',             6, 'Solo',  2008,  60000),
 (26, 'Jose Chameleone',        6, 'Solo',  1999,  50000),
 (27, 'Fally Ipupa',            7, 'Solo',  2006, 180000),
 (28, 'Innoss''B',              7, 'Solo',  2015,  60000),
 (29, 'Youssou N''Dour',        8, 'Solo',  1975, 150000),
 (30, 'Angélique Kidjo',        9, 'Solo',  1980, 140000);

INSERT INTO artist_genre (artist_id, genre_id, is_primary) VALUES
 (1, 13, TRUE),  (1, 1, FALSE),
 (2, 1, TRUE),   (2, 10, FALSE),
 (3, 12, TRUE),  (3, 10, FALSE),
 (4, 1, TRUE),   (4, 10, FALSE),
 (5, 10, TRUE),  (5, 1, FALSE),
 (6, 1, TRUE),   (6, 10, FALSE),
 (7, 10, TRUE),  (7, 12, FALSE),
 (8, 11, TRUE),
 (9, 10, TRUE),
 (10, 11, TRUE),
 (11, 10, TRUE), (11, 3, FALSE),
 (12, 12, TRUE), (12, 10, FALSE),
 (13, 3, TRUE),  (13, 1, FALSE),
 (14, 3, TRUE),
 (15, 3, TRUE),  (15, 1, FALSE),
 (16, 3, TRUE),
 (17, 9, TRUE),
 (18, 10, TRUE), (18, 2, FALSE),
 (19, 2, TRUE),
 (20, 9, TRUE),  (20, 2, FALSE),
 (21, 11, TRUE),
 (22, 11, TRUE), (22, 6, FALSE),
 (23, 1, TRUE),  (23, 6, FALSE),
 (24, 11, TRUE), (24, 6, FALSE),
 (25, 10, TRUE),
 (26, 10, TRUE),
 (27, 7, TRUE),  (27, 10, FALSE),
 (28, 10, TRUE), (28, 7, FALSE),
 (29, 8, TRUE),
 (30, 10, TRUE), (30, 12, FALSE);

-- ---------------------------------------------------------------------
-- Organisers and sponsors (fictional companies)
-- ---------------------------------------------------------------------
INSERT INTO organizer (organizer_id, company_name, contact_person, email, phone, country_id) VALUES
 (1, 'Savannah Live Events Ltd',    'Wanjiru Kariuki',  'bookings@savannahlive.example',  '+254720111222', 1),
 (2, 'Jollof Nights Entertainment', 'Olumide Adebayo',  'hello@jollofnights.example',     '+2348031112233', 2),
 (3, 'Ubuntu Stages (Pty) Ltd',     'Nomvula Sithole',  'events@ubuntustages.example',    '+27821234567', 3),
 (4, 'Gold Coast Sound Co.',        'Kwabena Asamoah',  'info@goldcoastsound.example',    '+233244556677', 4);

INSERT INTO sponsor (sponsor_id, sponsor_name, industry) VALUES
 (1, 'Simba Telecom',      'Telecommunications'),
 (2, 'Baobab Bank',        'Banking'),
 (3, 'Kilima Breweries',   'Beverages'),
 (4, 'Mzansi Motors',      'Automotive'),
 (5, 'Sahara Airways',     'Aviation'),
 (6, 'JamboPay Wallet',    'Fintech');

-- ---------------------------------------------------------------------
-- Concerts: every concert is one edition of the touring series
--   "Taste of Africa"
--   Concert 3 is inserted as 'On Sale' and cancelled at the end of this
--   script, to show the refund workflow running through the triggers.
-- ---------------------------------------------------------------------
INSERT INTO concert (concert_id, concert_name, organizer_id, venue_id, concert_start, concert_end, status, min_age, description) VALUES
 (1, 'Taste of Africa: Accra 2026',          4, 5, '2026-08-15 16:00:00', '2026-08-16 01:00:00', 'Completed', 18,
     'West African celebration of highlife roots and modern Afrobeats.'),
 (2, 'Taste of Africa: Kampala 2026',        1, 6, '2026-10-10 15:00:00', '2026-10-10 23:30:00', 'Completed', 18,
     'East African super-show across two stages.'),
 (3, 'Taste of Africa: Kinshasa 2026',       1, 7, '2026-11-21 17:00:00', '2026-11-21 23:59:00', 'On Sale',   18,
     'A night of Congolese rumba and ndombolo.'),
 (4, 'Taste of Africa: Nairobi 2026',        1, 1, '2026-12-27 14:00:00', '2026-12-28 02:00:00', 'On Sale',   18,
     'End-of-year festival headlined by Burna Boy.'),
 (5, 'Taste of Africa: Johannesburg 2027',   3, 4, '2027-02-13 15:00:00', '2027-02-14 01:00:00', 'On Sale',   18,
     'Amapiano and Afro-house from sunset to late.'),
 (6, 'Taste of Africa: Dar es Salaam 2027',  1, 8, '2027-03-20 16:00:00', '2027-03-20 23:00:00', 'On Sale',   16,
     'The biggest names in Bongo Flava on the Dar es Salaam coast.'),
 (7, 'Taste of Africa: Lagos 2027',          2, 3, '2027-04-17 18:00:00', '2027-04-18 01:00:00', 'Scheduled', 18,
     'Nigeria''s Afrobeats stars come home.');

INSERT INTO concert_sponsor (concert_id, sponsor_id, tier, contribution_usd) VALUES
 (1, 1, 'Platinum',  50000), (1, 3, 'Gold',     25000),
 (2, 6, 'Gold',      20000), (2, 3, 'Silver',   10000),
 (3, 5, 'Gold',      30000),
 (4, 1, 'Platinum', 120000), (4, 2, 'Gold',     60000), (4, 3, 'Gold', 50000), (4, 6, 'Silver', 15000),
 (5, 4, 'Platinum', 100000), (5, 2, 'Silver',   20000),
 (6, 1, 'Gold',      40000), (6, 5, 'Silver',   15000),
 (7, 2, 'Platinum',  90000), (7, 5, 'Gold',     35000);

-- ---------------------------------------------------------------------
-- Performances (the schedule) - validated by trg_performance_before_insert
-- ---------------------------------------------------------------------
INSERT INTO performance (performance_id, concert_id, artist_id, stage_id, start_time, end_time, is_headliner, agreed_fee_usd) VALUES
 -- 1. Accra
 (1,  1, 24, 7,  '2026-08-15 18:00:00', '2026-08-15 18:45:00', FALSE, 100000),
 (2,  1, 23, 7,  '2026-08-15 19:00:00', '2026-08-15 19:50:00', FALSE,  85000),
 (3,  1, 22, 7,  '2026-08-15 20:10:00', '2026-08-15 21:10:00', FALSE,  95000),
 (4,  1, 2,  7,  '2026-08-15 21:40:00', '2026-08-15 23:10:00', TRUE,  380000),
 -- 2. Kampala (two stages)
 (5,  2, 26, 8,  '2026-10-10 17:00:00', '2026-10-10 17:50:00', FALSE,  45000),
 (6,  2, 25, 8,  '2026-10-10 18:10:00', '2026-10-10 19:00:00', FALSE,  55000),
 (7,  2, 12, 9,  '2026-10-10 17:30:00', '2026-10-10 18:20:00', FALSE,  18000),
 (8,  2, 7,  8,  '2026-10-10 19:30:00', '2026-10-10 20:45:00', FALSE, 110000),
 (9,  2, 13, 8,  '2026-10-10 21:15:00', '2026-10-10 22:45:00', TRUE,  190000),
 -- 3. Kinshasa (later cancelled)
 (10, 3, 28, 10, '2026-11-21 19:00:00', '2026-11-21 19:50:00', FALSE,  55000),
 (11, 3, 27, 10, '2026-11-21 21:00:00', '2026-11-21 22:45:00', TRUE,  170000),
 -- 4. Nairobi (two stages)
 (12, 4, 12, 2,  '2026-12-27 15:00:00', '2026-12-27 15:45:00', FALSE,  20000),
 (13, 4, 11, 2,  '2026-12-27 16:00:00', '2026-12-27 16:45:00', FALSE,  28000),
 (14, 4, 10, 1,  '2026-12-27 16:30:00', '2026-12-27 17:15:00', FALSE,  35000),
 (15, 4, 8,  1,  '2026-12-27 17:30:00', '2026-12-27 18:20:00', FALSE,  38000),
 (16, 4, 9,  1,  '2026-12-27 18:40:00', '2026-12-27 19:30:00', FALSE,  42000),
 (17, 4, 5,  1,  '2026-12-27 20:00:00', '2026-12-27 20:50:00', FALSE, 145000),
 (18, 4, 3,  1,  '2026-12-27 21:15:00', '2026-12-27 22:15:00', FALSE, 240000),
 (19, 4, 1,  1,  '2026-12-27 22:45:00', '2026-12-28 00:30:00', TRUE,  430000),
 -- 5. Johannesburg (two stages)
 (20, 5, 21, 5,  '2027-02-13 16:00:00', '2027-02-13 16:45:00', FALSE,  38000),
 (21, 5, 20, 6,  '2027-02-13 17:00:00', '2027-02-13 18:00:00', FALSE,  85000),
 (22, 5, 19, 6,  '2027-02-13 18:30:00', '2027-02-13 20:00:00', FALSE, 115000),
 (23, 5, 18, 5,  '2027-02-13 20:00:00', '2027-02-13 21:00:00', FALSE, 250000),
 (24, 5, 17, 5,  '2027-02-13 21:30:00', '2027-02-13 23:30:00', TRUE,  290000),
 -- 6. Dar es Salaam
 (25, 6, 16, 11, '2027-03-20 17:00:00', '2027-03-20 17:45:00', FALSE,  48000),
 (26, 6, 14, 11, '2027-03-20 18:00:00', '2027-03-20 18:50:00', FALSE,  75000),
 (27, 6, 15, 11, '2027-03-20 19:15:00', '2027-03-20 20:15:00', FALSE,  85000),
 (28, 6, 13, 11, '2027-03-20 20:45:00', '2027-03-20 22:15:00', TRUE,  200000),
 -- 7. Lagos
 (29, 7, 5,  4,  '2027-04-17 19:00:00', '2027-04-17 19:45:00', FALSE, 150000),
 (30, 7, 6,  4,  '2027-04-17 20:05:00', '2027-04-17 20:55:00', FALSE, 210000),
 (31, 7, 4,  4,  '2027-04-17 21:30:00', '2027-04-17 23:00:00', TRUE,  370000);

-- ---------------------------------------------------------------------
-- Ticket types - validated by trg_ticket_type_before_insert
-- ---------------------------------------------------------------------
INSERT INTO ticket_type (ticket_type_id, concert_id, type_name, price_usd, quantity_total, sale_start, sale_end) VALUES
 (1,  1, 'Early Bird',  25.00,  2000, '2026-05-01 00:00:00', '2026-06-30 23:59:59'),
 (2,  1, 'Regular',     40.00,  5000, '2026-05-01 00:00:00', '2026-08-15 16:00:00'),
 (3,  1, 'VIP',        120.00,   500, '2026-05-01 00:00:00', '2026-08-15 16:00:00'),
 (4,  2, 'Regular',     30.00,  3000, '2026-07-01 00:00:00', '2026-10-10 15:00:00'),
 (5,  2, 'VIP',        100.00,   300, '2026-07-01 00:00:00', '2026-10-10 15:00:00'),
 (6,  3, 'Regular',     35.00,  4000, '2026-08-01 00:00:00', '2026-11-21 17:00:00'),
 (7,  3, 'VIP',        110.00,   400, '2026-08-01 00:00:00', '2026-11-21 17:00:00'),
 (8,  4, 'Early Bird',  30.00,  3000, '2026-09-01 00:00:00', '2026-10-31 23:59:59'),
 (9,  4, 'Regular',     50.00, 15000, '2026-09-01 00:00:00', '2026-12-27 14:00:00'),
 (10, 4, 'VIP',        150.00,  1500, '2026-09-01 00:00:00', '2026-12-27 14:00:00'),
 (11, 4, 'VVIP',       400.00,     6, '2026-09-01 00:00:00', '2026-12-27 14:00:00'),
 (12, 5, 'Early Bird',  35.00,  2500, '2026-10-01 00:00:00', '2026-11-30 23:59:59'),
 (13, 5, 'Regular',     55.00, 20000, '2026-10-01 00:00:00', '2027-02-13 15:00:00'),
 (14, 5, 'VIP',        160.00,  1000, '2026-10-01 00:00:00', '2027-02-13 15:00:00'),
 (15, 6, 'Regular',     25.00,  6000, '2026-11-15 00:00:00', '2027-03-20 16:00:00'),
 (16, 6, 'VIP',         90.00,   400, '2026-11-15 00:00:00', '2027-03-20 16:00:00'),
 (17, 7, 'Regular',     60.00,  3000, '2027-01-15 00:00:00', '2027-04-17 18:00:00'),
 (18, 7, 'VIP',        200.00,   400, '2027-01-15 00:00:00', '2027-04-17 18:00:00'),
 (19, 7, 'VVIP',       500.00,    50, '2027-01-15 00:00:00', '2027-04-17 18:00:00');

-- ---------------------------------------------------------------------
-- Attendees (fictional people with African names)
-- ---------------------------------------------------------------------
INSERT INTO attendee (attendee_id, first_name, last_name, email, phone, date_of_birth, country_id, registered_at) VALUES
 (1,  'Wanjiku',     'Kamau',     'wanjiku.kamau@mail.example',      '+254712345601', '1995-03-14', 1,  '2026-04-02 10:00:00'),
 (2,  'Otieno',      'Odhiambo',  'otieno.odhiambo@mail.example',    '+254712345602', '1992-07-22', 1,  '2026-04-05 12:30:00'),
 (3,  'Chiamaka',    'Okafor',    'chiamaka.okafor@mail.example',    '+2348021234503', '1998-11-05', 2,  '2026-04-10 09:15:00'),
 (4,  'Kwame',       'Mensah',    'kwame.mensah@mail.example',       '+233241234504', '1990-01-30', 4,  '2026-04-12 18:45:00'),
 (5,  'Amara',       'Diallo',    'amara.diallo@mail.example',       '+221771234505', '1997-06-18', 8,  '2026-04-20 14:00:00'),
 (6,  'Thandiwe',    'Ndlovu',    'thandiwe.ndlovu@mail.example',    '+27821234506',  '1994-09-09', 3,  '2026-05-01 08:20:00'),
 (7,  'Abebe',       'Bekele',    'abebe.bekele@mail.example',       '+251911234507', '1989-12-02', 10, '2026-05-03 16:10:00'),
 (8,  'Fatoumata',   'Traoré',    'fatoumata.traore@mail.example',   '+223761234508', '1999-04-25', 12, '2026-05-06 11:11:00'),
 (9,  'Baraka',      'Kiprono',   'baraka.kiprono@mail.example',     '+254712345609', '2001-08-13', 1,  '2026-05-08 19:30:00'),
 (10, 'Tunde',       'Adeyemi',   'tunde.adeyemi@mail.example',      '+2348021234510', '1993-02-17', 2,  '2026-05-15 13:40:00'),
 (11, 'Zanele',      'Dlamini',   'zanele.dlamini@mail.example',     '+27821234511',  '1996-05-29', 3,  '2026-05-20 10:05:00'),
 (12, 'Kofi',        'Boateng',   'kofi.boateng@mail.example',       '+233241234512', '1991-10-11', 4,  '2026-05-22 17:50:00'),
 (13, 'Aisha',       'Mwinyi',    'aisha.mwinyi@mail.example',       '+255751234513', '2000-03-03', 5,  '2026-06-01 09:00:00'),
 (14, 'Njeri',       'Wambui',    'njeri.wambui@mail.example',       '+254712345614', '1997-12-24', 1,  '2026-06-04 20:20:00'),
 (15, 'Sipho',       'Mahlangu',  'sipho.mahlangu@mail.example',     '+27821234515',  '1988-06-06', 3,  '2026-06-10 07:45:00'),
 (16, 'Halima',      'Juma',      'halima.juma@mail.example',        '+255751234516', '1999-09-19', 5,  '2026-06-15 15:15:00'),
 (17, 'Moussa',      'Keita',     'moussa.keita@mail.example',       '+223761234517', '1995-11-30', 12, '2026-06-18 12:00:00'),
 (18, 'Adaeze',      'Eze',       'adaeze.eze@mail.example',         '+2348021234518', '1996-01-08', 2,  '2026-06-25 18:00:00'),
 (19, 'Yaw',         'Owusu',     'yaw.owusu@mail.example',          '+233241234519', '1994-04-04', 4,  '2026-07-01 10:30:00'),
 (20, 'Imani',       'Achieng',   'imani.achieng@mail.example',      '+254712345620', '2002-02-14', 1,  '2026-07-04 21:00:00'),
 (21, 'Lindiwe',     'Khumalo',   'lindiwe.khumalo@mail.example',    '+27821234521',  '1993-07-07', 3,  '2026-07-10 11:45:00'),
 (22, 'Chukwuemeka', 'Nwosu',     'chukwuemeka.nwosu@mail.example',  '+2348021234522', '1990-05-21', 2,  '2026-07-12 14:25:00'),
 (23, 'Nakato',      'Namubiru',  'nakato.namubiru@mail.example',    '+256771234523', '1998-08-28', 6,  '2026-07-20 16:35:00'),
 (24, 'Mugisha',     'Ssempala',  'mugisha.ssempala@mail.example',   '+256771234524', '1992-03-16', 6,  '2026-07-25 09:50:00'),
 (25, 'Ama',         'Asante',    'ama.asante@mail.example',         '+233241234525', '2000-10-01', 4,  '2026-07-28 13:13:00'),
 (26, 'Kipchoge',    'Rotich',    'kipchoge.rotich@mail.example',    '+254712345626', '1987-11-11', 1,  '2026-08-02 08:08:00'),
 (27, 'Neema',       'Mushi',     'neema.mushi@mail.example',        '+255751234527', '2001-06-12', 5,  '2026-08-10 19:19:00'),
 (28, 'Ousmane',     'Sow',       'ousmane.sow@mail.example',        '+221771234528', '1991-02-27', 8,  '2026-08-05 22:00:00'),
 (29, 'Ngozi',       'Obi',       'ngozi.obi@mail.example',          '+2348021234529', '1995-08-08', 2,  '2026-08-20 10:10:00'),
 (30, 'Mbuyi',       'Tshibanda', 'mbuyi.tshibanda@mail.example',    '+243811234530', '1994-12-12', 7,  '2026-08-25 17:00:00');

-- ---------------------------------------------------------------------
-- Bookings
--   6 and 24 start as 'Pending' and are cancelled at the end (payment failed)
--   11 and 12 are for concert 3 and are refunded when it is cancelled
--   23 stays 'Pending' (M-Pesa payment awaiting confirmation)
--   35 is one booking covering two different concerts
-- ---------------------------------------------------------------------
INSERT INTO booking (booking_id, attendee_id, booking_date, status) VALUES
 (1,  4,  '2026-05-10 10:15:00', 'Confirmed'),
 (2,  12, '2026-06-02 14:00:00', 'Confirmed'),
 (3,  19, '2026-07-20 20:10:00', 'Confirmed'),
 (4,  25, '2026-08-01 09:40:00', 'Confirmed'),
 (5,  3,  '2026-07-05 12:25:00', 'Confirmed'),
 (6,  28, '2026-08-10 22:00:00', 'Pending'),
 (7,  23, '2026-08-15 10:55:00', 'Confirmed'),
 (8,  24, '2026-09-01 15:15:00', 'Confirmed'),
 (9,  1,  '2026-09-12 19:40:00', 'Confirmed'),
 (10, 9,  '2026-09-20 08:10:00', 'Confirmed'),
 (11, 30, '2026-09-05 12:55:00', 'Confirmed'),
 (12, 5,  '2026-10-02 10:05:00', 'Confirmed'),
 (13, 1,  '2026-09-03 09:00:00', 'Confirmed'),
 (14, 2,  '2026-09-15 18:25:00', 'Confirmed'),
 (15, 14, '2026-10-20 21:10:00', 'Confirmed'),
 (16, 20, '2026-11-05 07:50:00', 'Confirmed'),
 (17, 26, '2026-11-10 16:35:00', 'Confirmed'),
 (18, 10, '2026-11-12 11:05:00', 'Confirmed'),
 (19, 6,  '2026-11-18 20:15:00', 'Confirmed'),
 (20, 22, '2026-11-25 09:55:00', 'Confirmed'),
 (21, 9,  '2026-12-01 13:25:00', 'Confirmed'),
 (22, 7,  '2026-12-03 17:40:00', 'Confirmed'),
 (23, 2,  '2026-12-05 08:55:00', 'Pending'),
 (24, 13, '2026-12-08 22:05:00', 'Pending'),
 (25, 6,  '2026-10-05 11:55:00', 'Confirmed'),
 (26, 11, '2026-10-18 19:20:00', 'Confirmed'),
 (27, 15, '2026-11-02 07:55:00', 'Confirmed'),
 (28, 21, '2026-11-20 14:10:00', 'Confirmed'),
 (29, 3,  '2026-12-02 09:05:00', 'Confirmed'),
 (30, 18, '2026-12-10 17:55:00', 'Confirmed'),
 (31, 16, '2026-11-20 15:55:00', 'Confirmed'),
 (32, 27, '2026-11-28 12:10:00', 'Confirmed'),
 (33, 13, '2026-12-12 10:40:00', 'Confirmed'),
 (34, 14, '2026-12-14 19:55:00', 'Confirmed'),
 (35, 1,  '2026-12-11 11:25:00', 'Confirmed');

-- ---------------------------------------------------------------------
-- Tickets - validated by trg_ticket_before_insert
--   Ticket type 11 (Nairobi VVIP, 6 available) becomes SOLD OUT here.
-- ---------------------------------------------------------------------
INSERT INTO ticket (ticket_id, booking_id, ticket_type_id, ticket_code, price_paid_usd, checked_in_at) VALUES
 -- Accra (completed - most tickets scanned at the gate)
 (1,  1,  1,  'E01-0001',  25.00, '2026-08-15 16:40:00'),
 (2,  1,  1,  'E01-0002',  25.00, '2026-08-15 16:41:00'),
 (3,  2,  1,  'E01-0003',  25.00, '2026-08-15 17:05:00'),
 (4,  3,  3,  'E01-0004', 120.00, '2026-08-15 18:20:00'),
 (5,  3,  3,  'E01-0005', 120.00, '2026-08-15 18:21:00'),
 (6,  4,  2,  'E01-0006',  40.00, '2026-08-15 17:30:00'),
 (7,  4,  2,  'E01-0007',  40.00, '2026-08-15 17:31:00'),
 (8,  4,  2,  'E01-0008',  40.00, NULL),
 (9,  5,  2,  'E01-0009',  40.00, '2026-08-15 19:02:00'),
 (10, 6,  2,  'E01-0010',  40.00, NULL),
 -- Kampala (completed)
 (11, 7,  4,  'E02-0001',  30.00, '2026-10-10 16:10:00'),
 (12, 7,  4,  'E02-0002',  30.00, '2026-10-10 16:11:00'),
 (13, 8,  5,  'E02-0003', 100.00, '2026-10-10 17:45:00'),
 (14, 9,  5,  'E02-0004', 100.00, '2026-10-10 18:00:00'),
 (15, 9,  5,  'E02-0005', 100.00, '2026-10-10 18:01:00'),
 (16, 10, 4,  'E02-0006',  30.00, NULL),
 -- Kinshasa (cancelled later)
 (17, 11, 7,  'E03-0001', 110.00, NULL),
 (18, 11, 7,  'E03-0002', 110.00, NULL),
 (19, 12, 6,  'E03-0003',  35.00, NULL),
 -- Nairobi
 (20, 13, 8,  'E04-0001',  30.00, NULL),
 (21, 13, 8,  'E04-0002',  30.00, NULL),
 (22, 14, 8,  'E04-0003',  30.00, NULL),
 (23, 15, 8,  'E04-0004',  30.00, NULL),
 (24, 15, 8,  'E04-0005',  30.00, NULL),
 (25, 15, 8,  'E04-0006',  30.00, NULL),
 (26, 15, 8,  'E04-0007',  30.00, NULL),
 (27, 16, 9,  'E04-0008',  50.00, NULL),
 (28, 16, 9,  'E04-0009',  50.00, NULL),
 (29, 17, 10, 'E04-0010', 150.00, NULL),
 (30, 17, 10, 'E04-0011', 150.00, NULL),
 (31, 18, 11, 'E04-0012', 400.00, NULL),
 (32, 18, 11, 'E04-0013', 400.00, NULL),
 (33, 19, 11, 'E04-0014', 400.00, NULL),
 (34, 19, 11, 'E04-0015', 400.00, NULL),
 (35, 20, 11, 'E04-0016', 400.00, NULL),
 (36, 20, 11, 'E04-0017', 400.00, NULL),
 (37, 21, 9,  'E04-0018',  50.00, NULL),
 (38, 21, 9,  'E04-0019',  50.00, NULL),
 (39, 21, 9,  'E04-0020',  50.00, NULL),
 (40, 22, 10, 'E04-0021', 150.00, NULL),
 (41, 23, 9,  'E04-0022',  50.00, NULL),
 (42, 24, 9,  'E04-0023',  50.00, NULL),
 (43, 24, 9,  'E04-0024',  50.00, NULL),
 -- Johannesburg
 (44, 25, 12, 'E05-0001',  35.00, NULL),
 (45, 25, 12, 'E05-0002',  35.00, NULL),
 (46, 26, 12, 'E05-0003',  35.00, NULL),
 (47, 26, 12, 'E05-0004',  35.00, NULL),
 (48, 26, 12, 'E05-0005',  35.00, NULL),
 (49, 27, 13, 'E05-0006',  55.00, NULL),
 (50, 27, 13, 'E05-0007',  55.00, NULL),
 (51, 28, 14, 'E05-0008', 160.00, NULL),
 (52, 28, 14, 'E05-0009', 160.00, NULL),
 (53, 29, 14, 'E05-0010', 160.00, NULL),
 (54, 30, 13, 'E05-0011',  55.00, NULL),
 (55, 30, 13, 'E05-0012',  55.00, NULL),
 -- Dar es Salaam
 (56, 31, 15, 'E06-0001',  25.00, NULL),
 (57, 31, 15, 'E06-0002',  25.00, NULL),
 (58, 32, 16, 'E06-0003',  90.00, NULL),
 (59, 32, 16, 'E06-0004',  90.00, NULL),
 (60, 33, 15, 'E06-0005',  25.00, NULL),
 (61, 34, 16, 'E06-0006',  90.00, NULL),
 -- Booking 35: one booking, two concerts
 (62, 35, 10, 'E04-0025', 150.00, NULL),
 (63, 35, 16, 'E06-0007',  90.00, NULL);

-- ---------------------------------------------------------------------
-- Payments (M-Pesa, MTN MoMo and Airtel Money reflect how most
-- African fans actually pay for tickets)
-- ---------------------------------------------------------------------
INSERT INTO payment (payment_id, booking_id, amount_usd, method, transaction_ref, status, payment_date) VALUES
 (1,  1,   50.00, 'MTN MoMo',      'MOMO-GH-100001',  'Completed', '2026-05-10 10:17:00'),
 (2,  2,   25.00, 'MTN MoMo',      'MOMO-GH-100002',  'Completed', '2026-06-02 14:03:00'),
 (3,  3,  240.00, 'Card',          'CARD-7731001',    'Completed', '2026-07-20 20:11:00'),
 (4,  4,  120.00, 'MTN MoMo',      'MOMO-GH-100003',  'Completed', '2026-08-01 09:45:00'),
 (5,  5,   40.00, 'Card',          'CARD-7731002',    'Completed', '2026-07-05 12:30:00'),
 (6,  6,   40.00, 'Card',          'CARD-7731003',    'Failed',    '2026-08-10 22:05:00'),
 (7,  7,   60.00, 'Airtel Money',  'AIRTEL-UG-55001', 'Completed', '2026-08-15 11:00:00'),
 (8,  8,  100.00, 'MTN MoMo',      'MOMO-UG-20001',   'Completed', '2026-09-01 15:20:00'),
 (9,  9,  200.00, 'M-Pesa',        'MPESA-QK7H2A1B',  'Completed', '2026-09-12 19:42:00'),
 (10, 10,  30.00, 'M-Pesa',        'MPESA-QK9J3C2D',  'Completed', '2026-09-20 08:15:00'),
 (11, 11, 220.00, 'Card',          'CARD-7731004',    'Completed', '2026-09-05 13:00:00'),
 (12, 12,  35.00, 'Card',          'CARD-7731005',    'Completed', '2026-10-02 10:10:00'),
 (13, 13,  60.00, 'M-Pesa',        'MPESA-RA1B2C3D',  'Completed', '2026-09-03 09:05:00'),
 (14, 14,  30.00, 'M-Pesa',        'MPESA-RA4E5F6G',  'Completed', '2026-09-15 18:30:00'),
 (15, 15, 120.00, 'M-Pesa',        'MPESA-RB7H8I9J',  'Completed', '2026-10-20 21:12:00'),
 (16, 16, 100.00, 'M-Pesa',        'MPESA-RC1K2L3M',  'Completed', '2026-11-05 07:55:00'),
 (17, 17, 300.00, 'Card',          'CARD-7731006',    'Completed', '2026-11-10 16:40:00'),
 (18, 18, 800.00, 'Card',          'CARD-7731007',    'Completed', '2026-11-12 11:11:00'),
 (19, 19, 800.00, 'Card',          'CARD-7731008',    'Completed', '2026-11-18 20:20:00'),
 (20, 20, 800.00, 'Bank Transfer', 'BANK-NG-900101',  'Completed', '2026-11-25 10:00:00'),
 (21, 21, 150.00, 'M-Pesa',        'MPESA-RD4N5O6P',  'Completed', '2026-12-01 13:30:00'),
 (22, 22, 150.00, 'Card',          'CARD-7731009',    'Completed', '2026-12-03 17:45:00'),
 (23, 23,  50.00, 'M-Pesa',        'MPESA-RE7Q8R9S',  'Pending',   '2026-12-05 09:00:00'),
 (24, 24, 100.00, 'M-Pesa',        'MPESA-RF1T2U3V',  'Failed',    '2026-12-08 22:10:00'),
 (25, 25,  70.00, 'Card',          'CARD-7731010',    'Completed', '2026-10-05 12:00:00'),
 (26, 26, 105.00, 'Card',          'CARD-7731011',    'Completed', '2026-10-18 19:25:00'),
 (27, 27, 110.00, 'Card',          'CARD-7731012',    'Failed',    '2026-11-02 08:00:00'),
 (28, 27, 110.00, 'Bank Transfer', 'BANK-ZA-300201',  'Completed', '2026-11-02 10:30:00'),
 (29, 28, 320.00, 'Card',          'CARD-7731013',    'Completed', '2026-11-20 14:14:00'),
 (30, 29, 160.00, 'Card',          'CARD-7731014',    'Completed', '2026-12-02 09:09:00'),
 (31, 30, 110.00, 'Card',          'CARD-7731015',    'Completed', '2026-12-10 18:00:00'),
 (32, 31,  50.00, 'M-Pesa',        'MPESA-TZ-880001', 'Completed', '2026-11-20 16:00:00'),
 (33, 32, 180.00, 'Airtel Money',  'AIRTEL-TZ-66001', 'Completed', '2026-11-28 12:12:00'),
 (34, 33,  25.00, 'M-Pesa',        'MPESA-TZ-880002', 'Completed', '2026-12-12 10:45:00'),
 (35, 34,  90.00, 'M-Pesa',        'MPESA-SG2W3X4Y',  'Completed', '2026-12-14 20:00:00'),
 (36, 35, 240.00, 'M-Pesa',        'MPESA-SH5Z6A7B',  'Completed', '2026-12-11 11:30:00');

-- ---------------------------------------------------------------------
-- Events that happened after the tickets were sold
-- ---------------------------------------------------------------------
-- Kinshasa concert cancelled -> bookings refunded.
-- trg_booking_after_update automatically marks their payments 'Refunded'.
UPDATE concert SET status = 'Cancelled' WHERE concert_id = 3;
UPDATE booking SET status = 'Refunded'  WHERE booking_id IN (11, 12);

-- Bookings whose payment failed are cancelled, releasing their tickets.
UPDATE booking SET status = 'Cancelled' WHERE booking_id IN (6, 24);
