import { query } from '@/lib/db';

export const dynamic = 'force-dynamic';
export const metadata = { title: 'Artists – Taste of Africa' };

const REGION_ORDER = ['West Africa', 'East Africa', 'Southern Africa', 'Central Africa', 'North Africa'];

export default async function ArtistsPage() {
  const artists = await query(`
    SELECT a.artist_id, a.artist_name, a.artist_type, a.career_start_year,
           co.country_name, co.region,
           (SELECT GROUP_CONCAT(g.genre_name ORDER BY ag.is_primary DESC, g.genre_name SEPARATOR ' · ')
              FROM artist_genre ag JOIN genre g ON g.genre_id = ag.genre_id
             WHERE ag.artist_id = a.artist_id)                          AS genres,
           (SELECT COUNT(*) FROM performance p WHERE p.artist_id = a.artist_id) AS shows
    FROM artist a
    JOIN country co ON co.country_id = a.country_id
    ORDER BY co.country_name, a.artist_name`);

  const regions = REGION_ORDER
    .map(region => ({ region, list: artists.filter(a => a.region === region) }))
    .filter(r => r.list.length > 0);

  return (
    <>
      <h1>Artists</h1>
      <p className="muted">{artists.length} artists from across the continent, grouped by region.</p>

      {regions.map(({ region, list }) => (
        <section key={region} className="region">
          <h2>{region}</h2>
          <div className="grid">
            {list.map(a => (
              <div key={a.artist_id} className="card">
                <h3>{a.artist_name}</h3>
                <div className="meta">{a.country_name} · {a.artist_type} · active since {a.career_start_year}</div>
                <div className="tag">{a.genres}</div>
                <div className="footer">
                  <span className="muted">
                    {a.shows === 0 ? 'Available for booking' : `${a.shows} show${a.shows === 1 ? '' : 's'} booked`}
                  </span>
                </div>
              </div>
            ))}
          </div>
        </section>
      ))}
    </>
  );
}
