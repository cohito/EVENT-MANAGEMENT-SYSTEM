import Link from 'next/link';
import './globals.css';

export const metadata = {
  title: 'Taste of Africa – African Music Concerts',
  description: 'Concerts, line-ups and tickets for African music across the continent.',
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <header className="site-header">
          <div className="container nav">
            <Link href="/" className="brand">Taste of <span>Africa</span></Link>
            <nav>
              <Link href="/concerts">Concerts</Link>
              <Link href="/artists">Artists</Link>
              <Link href="/dashboard">Dashboard</Link>
            </nav>
          </div>
        </header>

        <main className="container">{children}</main>

        <footer className="site-footer">
          <div className="container">
            Databases &amp; Big Data project. Demo data: artist names are real;
            concerts, fans, fees and bookings are fictional. Please do not enter real
            personal details.{' '}
            <a href="https://github.com/cohito/EVENT-MANAGEMENT-SYSTEM">Source on GitHub</a>
          </div>
        </footer>
      </body>
    </html>
  );
}
