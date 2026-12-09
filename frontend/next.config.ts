import type { NextConfig } from "next";

const BACKEND_URL = (
  process.env.BACKEND_URL ||
  process.env.NEXT_PUBLIC_BACKEND_URL ||
  'http://localhost:5000'
).replace(/\/$/, '');

const nextConfig: NextConfig = {
  async rewrites() {
    return [
      {
        source: '/api/auth/:path*',
        destination: `${BACKEND_URL}/api/auth/:path*`,
      },
      {
        source: '/api/admin/:path*',
        destination: `${BACKEND_URL}/api/admin/:path*`,
      },
      {
        source: '/api/cart/:path*',
        destination: `${BACKEND_URL}/api/cart/:path*`,
      },
      {
        source: '/api/ai/:path*',
        destination: `${BACKEND_URL}/api/ai/:path*`,
      },
      {
        source: '/api/orders/checkout',
        destination: `${BACKEND_URL}/api/orders/checkout`,
      },
      {
        source: '/api/orders/history',
        destination: `${BACKEND_URL}/api/orders/history`,
      },
      {
        source: '/api/create-order',
        destination: `${BACKEND_URL}/api/create-order`,
      },
      {
        source: '/api/verify-payment',
        destination: `${BACKEND_URL}/api/verify-payment`,
      },
    ];
  },
};

export default nextConfig;
