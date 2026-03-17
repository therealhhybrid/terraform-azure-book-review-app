#!/bin/bash
# Frontend (Next.js) Installation Script for Dolapo's Book Review App

set -e

# Update system
apt-get update
apt-get upgrade -y

# Install Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs nginx git

# Install PM2 globally
npm install -g pm2

# Create frontend directory
mkdir -p /opt/frontend
cd /opt/frontend

# Initialize Next.js app
npx create-next-app@latest . --typescript --eslint --tailwind --app --src-dir --import-alias "@/*" --use-npm

# Install additional dependencies
npm install axios react-query axios @mui/material @emotion/react @emotion/styled

# Create environment file
cat > /opt/frontend/.env.local << 'EOF'
NEXT_PUBLIC_API_URL=http://${app_lb_ip}:3001
NEXT_PUBLIC_APP_NAME=${app_name}
NEXT_PUBLIC_APP_VERSION=1.0.0
NEXT_PUBLIC_OWNER=Dolapo
EOF

# Create sample pages
mkdir -p /opt/frontend/src/app/books
mkdir -p /opt/frontend/src/app/reviews
mkdir -p /opt/frontend/src/components

# Create main page
cat > /opt/frontend/src/app/page.tsx << 'EOF'
'use client';

import { useState, useEffect } from 'react';
import axios from 'axios';

export default function Home() {
  const [books, setBooks] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    axios.get(`$${process.env.NEXT_PUBLIC_API_URL}/api/books`)
      .then(response => {
        setBooks(response.data);
        setLoading(false);
      })
      .catch(error => {
        console.error('Error fetching books:', error);
        setLoading(false);
      });
  }, []);

  return (
    <div className="min-h-screen bg-gray-100">
      <header className="bg-blue-600 text-white p-6">
        <h1 className="text-3xl font-bold">Welcome to Dolapo's Book Review App</h1>
        <p className="mt-2">Share your thoughts on your favorite books</p>
      </header>
      
      <main className="container mx-auto p-6">
        <h2 className="text-2xl font-semibold mb-4">Featured Books</h2>
        {loading ? (
          <p>Loading books...</p>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {books.map((book: any) => (
              <div key={book.id} className="bg-white rounded-lg shadow p-4">
                <h3 className="text-xl font-medium">{book.title}</h3>
                <p className="text-gray-600">by {book.author}</p>
                <button className="mt-4 bg-blue-500 text-white px-4 py-2 rounded hover:bg-blue-600">
                  View Reviews
                </button>
              </div>
            ))}
          </div>
        )}
      </main>
    </div>
  );
}
EOF

# Build the Next.js app
npm run build

# Start with PM2
pm2 start npm --name "frontend-dolapo" -- start
pm2 startup systemd
pm2 save

# Configure Nginx as reverse proxy
cat > /etc/nginx/sites-available/frontend-dolapo << 'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    
    server_name _;
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    location /_next/static {
        alias /opt/frontend/.next/static;
        expires 365d;
        access_log off;
    }
}
EOF

ln -sf /etc/nginx/sites-available/frontend-dolapo /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Test and restart Nginx
nginx -t && systemctl restart nginx

# Create a simple health check endpoint
mkdir -p /opt/health
cat