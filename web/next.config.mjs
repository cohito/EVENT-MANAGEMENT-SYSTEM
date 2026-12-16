/** @type {import('next').NextConfig} */
const nextConfig = {
  // mysql2 is a Node.js driver; load it at runtime instead of bundling it
  serverExternalPackages: ['mysql2'],
};

export default nextConfig;
