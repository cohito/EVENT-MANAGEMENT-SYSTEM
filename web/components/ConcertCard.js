import Link from 'next/link';
import { formatDate, usd, statusClass } from '@/lib/format';

export default function ConcertCard({ concert }) {
  return (
    <Link href={`/concerts/${concert.concert_id}`} className="card">
      <span className={statusClass(concert.status)}>{concert.status}</span>
      <h3>{concert.concert_name}</h3>
      <div className="meta">
        {formatDate(concert.concert_start)} · {concert.venue_name}, {concert.city_name}, {concert.country_name}
      </div>
      {concert.headliner && <div>Headliner: <strong>{concert.headliner}</strong></div>}
      <div className="footer">
        <span className="muted">{concert.acts} acts</span>
        {concert.from_price != null && <strong>From {usd(concert.from_price)}</strong>}
      </div>
    </Link>
  );
}
