# Entity-Relationship Diagram

GitHub draws this diagram automatically. To get an image for the report, paste
the code block into <https://mermaid.live> and export it as PNG or SVG.

**Notation (crow's foot):** `||` exactly one · `|o` zero or one · `o{` zero or many · `|{` one or many.
PK = primary key, FK = foreign key, UK = unique.

```mermaid
erDiagram
    COUNTRY ||--o{ CITY          : "contains"
    COUNTRY ||--o{ ARTIST        : "is home of"
    COUNTRY ||--o{ ATTENDEE      : "is home of"
    COUNTRY ||--o{ ORGANIZER     : "hosts"
    COUNTRY |o--o{ GENRE         : "is origin of"
    CITY    ||--o{ VENUE         : "has"
    VENUE   ||--|{ STAGE         : "has"
    VENUE   ||--o{ CONCERT       : "hosts"
    ORGANIZER ||--o{ CONCERT     : "organises"
    CONCERT ||--o{ PERFORMANCE   : "schedules"
    ARTIST  ||--o{ PERFORMANCE   : "gives"
    STAGE   ||--o{ PERFORMANCE   : "is used for"
    ARTIST  ||--o{ ARTIST_GENRE  : "plays"
    GENRE   ||--o{ ARTIST_GENRE  : "is played by"
    CONCERT ||--o{ CONCERT_SPONSOR : "is funded by"
    SPONSOR ||--o{ CONCERT_SPONSOR : "funds"
    CONCERT ||--o{ TICKET_TYPE   : "offers"
    TICKET_TYPE ||--o{ TICKET    : "is sold as"
    ATTENDEE ||--o{ BOOKING      : "makes"
    BOOKING ||--|{ TICKET        : "contains"
    BOOKING ||--o{ PAYMENT       : "is paid by"

    COUNTRY {
        int country_id PK
        varchar country_name UK
        char iso_code UK
        enum region
    }
    CITY {
        int city_id PK
        varchar city_name
        int country_id FK
    }
    GENRE {
        int genre_id PK
        varchar genre_name UK
        int origin_country_id FK "nullable"
    }
    VENUE {
        int venue_id PK
        varchar venue_name
        int city_id FK
        varchar address
        int capacity "CHECK > 0"
        enum venue_type
    }
    STAGE {
        int stage_id PK
        int venue_id FK
        varchar stage_name
        int stage_capacity
    }
    ARTIST {
        int artist_id PK
        varchar artist_name UK
        int country_id FK
        enum artist_type
        smallint career_start_year
        decimal standard_fee_usd
    }
    ARTIST_GENRE {
        int artist_id PK, FK
        int genre_id PK, FK
        boolean is_primary
    }
    ORGANIZER {
        int organizer_id PK
        varchar company_name UK
        varchar contact_person
        varchar email UK
        varchar phone
        int country_id FK
    }
    CONCERT {
        int concert_id PK
        varchar concert_name
        int organizer_id FK
        int venue_id FK
        datetime concert_start
        datetime concert_end "CHECK > start"
        enum status
        tinyint min_age
        varchar description
    }
    SPONSOR {
        int sponsor_id PK
        varchar sponsor_name UK
        varchar industry
    }
    CONCERT_SPONSOR {
        int concert_id PK, FK
        int sponsor_id PK, FK
        enum tier
        decimal contribution_usd
    }
    PERFORMANCE {
        int performance_id PK
        int concert_id FK
        int artist_id FK
        int stage_id FK
        datetime start_time
        datetime end_time
        boolean is_headliner
        decimal agreed_fee_usd
    }
    TICKET_TYPE {
        int ticket_type_id PK
        int concert_id FK
        enum type_name
        decimal price_usd
        int quantity_total
        datetime sale_start
        datetime sale_end
    }
    ATTENDEE {
        int attendee_id PK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar phone UK
        date date_of_birth
        int country_id FK
        datetime registered_at
    }
    BOOKING {
        int booking_id PK
        int attendee_id FK
        datetime booking_date
        enum status
    }
    TICKET {
        int ticket_id PK
        int booking_id FK
        int ticket_type_id FK
        varchar ticket_code UK
        decimal price_paid_usd
        datetime checked_in_at "nullable"
    }
    PAYMENT {
        int payment_id PK
        int booking_id FK
        decimal amount_usd
        enum method
        varchar transaction_ref UK
        enum status
        datetime payment_date
    }
```

## Relationship summary

| Relationship | Type | How it is implemented |
|---|---|---|
| Country → City / Artist / Attendee / Organizer | 1 : N | FK `country_id` in the child table |
| Country → Genre (origin) | 0..1 : N | nullable FK, `ON DELETE SET NULL` |
| City → Venue, Venue → Stage, Venue → Concert | 1 : N | FK in the child table |
| Organizer → Concert | 1 : N | FK `organizer_id` |
| Artist ↔ Genre | M : N | junction table `artist_genre` |
| Concert ↔ Sponsor | M : N | junction table `concert_sponsor` (with `tier` and `contribution_usd`) |
| Concert ↔ Artist (via Stage) | M : N | associative entity `performance` (adds time, stage and fee) |
| Concert → Ticket type → Ticket | 1 : N : N | FKs `concert_id`, `ticket_type_id` |
| Attendee → Booking → Ticket / Payment | 1 : N | FKs `attendee_id`, `booking_id` |
