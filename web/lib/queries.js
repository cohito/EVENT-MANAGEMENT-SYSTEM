// Shared SQL used by more than one page

export const CONCERT_LIST_SQL = `
  SELECT c.concert_id, c.concert_name, c.concert_start, c.status,
         v.venue_name, ci.city_name, co.country_name,
         (SELECT a.artist_name
            FROM performance p JOIN artist a ON a.artist_id = p.artist_id
           WHERE p.concert_id = c.concert_id AND p.is_headliner
           LIMIT 1)                                                   AS headliner,
         (SELECT COUNT(*) FROM performance p WHERE p.concert_id = c.concert_id) AS acts,
         (SELECT MIN(tt.price_usd) FROM ticket_type tt WHERE tt.concert_id = c.concert_id) AS from_price
  FROM concert c
  JOIN venue v    ON v.venue_id    = c.venue_id
  JOIN city ci    ON ci.city_id    = v.city_id
  JOIN country co ON co.country_id = ci.country_id
`;
