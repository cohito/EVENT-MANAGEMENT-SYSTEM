import Link from 'next/link';

export default function NotFound() {
  return (
    <>
      <h1>Page not found</h1>
      <p className="muted">That concert or booking does not exist.</p>
      <Link href="/concerts" className="button">Back to concerts</Link>
    </>
  );
}
