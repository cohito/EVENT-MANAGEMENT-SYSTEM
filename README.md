# African Music Concert Management System

A relational database for organising African music concerts: artists, venues and
stages, concert line-ups, ticket sales, bookings, mobile-money payments and
sponsorship. Built for **Databases & Big Data** (Gisma University of Applied
Sciences), domain: *Event Management System*.

| | |
|---|---|
| **Student** | Chelsea Achieng Ohito (ID: GH1059707) |
| **Video demo** | [Watch the video on OneDrive](https://1drv.ms/v/c/33cb780d55a871e3/IQBnPsXgQMz9Ta7iOgoTTitVAa0xNU3pvY_gQ-5Aog9P_oc?e=vGIJgz) |
| **DBMS** | MySQL 8.0.16 or newer |

---

## 1. What the system does

The system runs **Taste of Africa**, a touring concert series of African music.
Each concert is one edition of the series in a different city, for example
*Taste of Africa: Nairobi 2026*.

Concert promoters across Africa, from Nairobi to Lagos to Johannesburg, need to:

- book **artists** onto **stages** without clashes and stay within concert hours
- sell several **ticket types** (Early Bird, Regular, VIP, VVIP) without overselling
- take **payments** the way African fans actually pay (M-Pesa, MTN MoMo, Airtel Money, card)
- handle **cancellations and refunds** when plans change
- report on **revenue, attendance, sponsorship and fan demographics**

The sample data contains 30 real African artists from 9 countries, 7 concerts in
7 cities, 30 fictional fans with African names, 35 bookings, 63 tickets and
36 payments.

## 2. Repository structure

```
sql/
  00_run_all.sql              builds and tests everything in one go (CLI)
  01_schema.sql               15 tables, keys, constraints, indexes
  02_business_logic.sql       triggers, function, stored procedures, views
  03_seed_data.sql            sample data
  04_queries.sql              CRUD, joins, aggregations, subqueries, CTEs, windows
  05_business_rule_tests.sql  automated PASS/FAIL tests for every rule
docs/
  ER_DIAGRAM.md               ER diagram (Mermaid) and relationship summary
web/                          optional Next.js website on top of the database
```

The `web` folder is an optional extra, not part of the core database project. It
reads from the views and books tickets through `sp_book_tickets`, so every
business rule is still enforced by the database. See [web/README.md](web/README.md)
to run it.

## 3. How to run

**MySQL Workbench:** open and run `01` → `02` → `03`, then `04` and `05`.

**Command line** (from inside the `sql` folder):

```bash
mysql -u root -p < 00_run_all.sql      # build + seed + run tests
mysql -u root -p afro_concerts < 04_queries.sql
```

Re-running `01` drops and rebuilds the database, so you can always reset to the
original sample data.

> If MySQL reports *"This function has none of DETERMINISTIC, NO SQL, or READS SQL
> DATA"* or a trigger privilege error, run `SET GLOBAL log_bin_trust_function_creators = 1;`
> as root once and try again.

## 4. Schema overview

See [docs/ER_DIAGRAM.md](docs/ER_DIAGRAM.md) for the full diagram.

| Group | Tables | Purpose |
|---|---|---|
| Reference | `country`, `city`, `genre` | Shared lookup data |
| Places | `venue`, `stage` | Where concerts happen; a venue can have several stages |
| Talent | `artist`, `artist_genre` | Artists and their genres (many-to-many) |
| Concerts | `organizer`, `concert`, `sponsor`, `concert_sponsor` | Who runs and who funds each concert |
| Schedule | `performance` | Which artist plays which concert, on which stage, when, for what fee |
| Ticketing | `ticket_type`, `attendee`, `booking`, `ticket`, `payment` | Sales from offer to payment |

## 5. Design decisions

**Normalisation (3NF).** Every table has a single-column or composite primary key,
every column holds one atomic value (1NF), no column depends on only part of a
composite key (2NF: `artist_genre` and `concert_sponsor` hold only facts about the
pair), and no non-key column depends on another non-key column (3NF). For
example, a venue's city is stored once in `venue`, and its country is reached
through `city`. It is not repeated on every concert.

**Deliberate exceptions, and why:**

- `ticket.price_paid_usd` copies the price at the moment of sale. Ticket prices
  change (see query A5), but what a customer paid must not change afterwards.
  It records a historical fact, so it is not redundant data.
- Booking totals are **not stored**. They are calculated in `v_booking_summary`,
  so they can never disagree with the tickets.

**One currency (USD).** Concerts run in five countries with five currencies.
Storing USD means revenue can be summed and compared without exchange-rate tables.
Multi-currency support is listed as future work.

**Revenue per concert is calculated from tickets, not payments.** One booking can
cover tickets for more than one concert (booking 35), so a payment cannot be
assigned to a single concert. Each ticket belongs to exactly one concert.

**ENUM vs lookup table.** Short, fixed lists that the application logic depends
on (`status`, `type_name`, `method`, `tier`) are ENUMs. Lists that grow
(countries, genres, sponsors) are tables.

**Foreign-key delete rules match the business:**

| Rule | Used for | Reason |
|---|---|---|
| `CASCADE` | stage → venue, ticket → booking, performance → concert | the child cannot exist without the parent |
| `RESTRICT` | payment → booking, booking → attendee, performance → artist | financial and historical records must never disappear silently |
| `SET NULL` | genre → origin country | the genre still exists if the country row is removed |

**Why triggers as well as CHECK constraints?** A `CHECK` can only see one row of
one table. Rules such as "a ticket type cannot be sold beyond its quantity" or
"two acts cannot share a stage at the same time" compare rows across tables, so
they are enforced with triggers.

**Indexes.** InnoDB already indexes every primary key, unique key and foreign key.
Six extra indexes support the most frequent searches. `04_queries.sql` part G uses
`EXPLAIN` to show that they are used.

| Index | Supports |
|---|---|
| `concert (concert_start, status)` | "upcoming concerts" range search |
| `performance (stage_id, start_time, end_time)` | stage-clash check in the trigger |
| `performance (artist_id, start_time, end_time)` | artist double-booking check |
| `attendee (last_name, first_name)` | box-office customer search |
| `booking (attendee_id, booking_date)` | customer booking history |
| `payment (status, payment_date)` | finance reports |

## 6. Business rules

Enforced in `02_business_logic.sql` and proven by `05_business_rule_tests.sql`:

| # | Rule | Enforced by |
|---|---|---|
| 1 | A stage must belong to the concert's venue | trigger on `performance` |
| 2 | A set must fall within concert hours | trigger on `performance` |
| 3 | No two sets may overlap on one stage | trigger on `performance` |
| 4 | An artist cannot be in two places at once | trigger on `performance` |
| 5 | Ticket sales close before the concert starts | trigger on `ticket_type` |
| 6 | Tickets offered cannot exceed venue capacity | trigger on `ticket_type` |
| 7 | No tickets for cancelled concerts | trigger on `ticket` |
| 8 | No tickets on cancelled or refunded bookings | trigger on `ticket` |
| 9 | No overselling | trigger on `ticket` + row lock in `sp_book_tickets` |
| 10 | Attendee must meet the concert's minimum age | trigger on `ticket` |
| 11 | Refunding a booking refunds its payments | trigger on `booking` |
| 12 | Booking, tickets and payment are saved together or not at all | transaction in `sp_book_tickets` |

## 7. Query catalogue (`04_queries.sql`)

| Part | Shows |
|---|---|
| A – CRUD | insert a fan and an artist, search, update prices, check in a ticket, delete. Rolled back at the end |
| B – Joins | 6-table line-up, gate list, `LEFT JOIN`, anti-join, self-join |
| C – Aggregation | revenue per concert, payment-method share, attendance rate, demographics with `CASE`, `HAVING`, `ROLLUP` |
| D – Subqueries | above-average spenders, correlated subquery, `NOT EXISTS`, outstanding balances |
| E – CTEs & windows | `DENSE_RANK` top-2 per region, running total, `LAG` changeovers, recursive calendar, loyal fans |
| F – Views & function | ticket availability, concert financials, `fn_tickets_remaining` |
| G – Indexes | `EXPLAIN` plans |
| H – Stored procedure | a full ticket purchase through `sp_book_tickets` |

## 8. About the data

Artist names are real African musicians, used only as realistic sample data.
All concerts, fees, bookings, organisers, sponsors and fans are fictional. Venue
capacities are approximate. E-mail addresses use the reserved `.example` domain.
