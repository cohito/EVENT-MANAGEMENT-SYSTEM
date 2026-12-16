'use client';

export default function Error({ reset }) {
  return (
    <>
      <h1>Could not reach the database</h1>
      <p className="muted">
        The site could not load data. Check that the database is running and that the
        DB_* environment variables are set correctly.
      </p>
      <button className="button" onClick={() => reset()}>Try again</button>
    </>
  );
}
