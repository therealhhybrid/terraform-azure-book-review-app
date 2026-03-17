#!/bin/bash
# Backend (Node.js) Installation Script for Dolapo's Book Review App

set -e

# Update system
apt-get update
apt-get upgrade -y

# Install Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs mysql-client git build-essential

# Install PM2 globally
npm install -g pm2

# Create backend directory
mkdir -p /opt/backend
cd /opt/backend

# Initialize Node.js project
npm init -y

# Install dependencies
npm install express mysql2 sequelize cors dotenv bcryptjs jsonwebtoken helmet compression morgan axios joi express-validator

# Install dev dependencies
npm install -D nodemon

# Create environment file
cat > /opt/backend/.env << EOF
NODE_ENV=production
PORT=3001
DB_HOST=${db_host}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=${db_password}
DB_PORT=3306
JWT_SECRET=$(openssl rand -base64 32)
JWT_EXPIRE=7d
CORS_ORIGIN=http://${app_lb_ip}
APP_NAME=${app_name}
OWNER=Dolapo
EOF

# Create main application file
cat > /opt/backend/app.js << 'EOF'
const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const dotenv = require('dotenv');
const helmet = require('helmet');
const compression = require('compression');
const morgan = require('morgan');

dotenv.config();

const app = express();

// Middleware
app.use(helmet());
app.use(compression());
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  credentials: true
}));
app.use(express.json());
app.use(morgan('combined'));

// Database connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  port: process.env.DB_PORT,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelay: 0
});

const promisePool = pool.promise();

// Health check endpoint
app.get('/health', async (req, res) => {
  try {
    const [rows] = await promisePool.query('SELECT 1');
    res.status(200).json({ 
      status: 'healthy', 
      timestamp: new Date().toISOString(),
      database: 'connected',
      app: process.env.APP_NAME,
      owner: process.env.OWNER
    });
  } catch (error) {
    res.status(500).json({ 
      status: 'unhealthy', 
      database: 'disconnected',
      error: error.message 
    });
  }
});

// API Routes
// Books endpoints
app.get('/api/books', async (req, res) => {
  try {
    const [rows] = await promisePool.query('SELECT * FROM books ORDER BY created_at DESC LIMIT 50');
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/books/:id', async (req, res) => {
  try {
    const [rows] = await promisePool.query('SELECT * FROM books WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Book not found' });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/books', async (req, res) => {
  const { title, author, isbn, published_year, description } = req.body;
  try {
    const [result] = await promisePool.query(
      'INSERT INTO books (title, author, isbn, published_year, description) VALUES (?, ?, ?, ?, ?)',
      [title, author, isbn, published_year, description]
    );
    res.status(201).json({ id: result.insertId, ...req.body });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Reviews endpoints
app.get('/api/books/:bookId/reviews', async (req, res) => {
  try {
    const [rows] = await promisePool.query(
      `SELECT r.*, u.username FROM reviews r 
       JOIN users u ON r.user_id = u.id 
       WHERE r.book_id = ? ORDER BY r.created_at DESC`,
      [req.params.bookId]
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/reviews', async (req, res) => {
  const { user_id, book_id, rating, review_text } = req.body;
  try {
    const [result] = await promisePool.query(
      'INSERT INTO reviews (user_id, book_id, rating, review_text) VALUES (?, ?, ?, ?)',
      [user_id, book_id, rating, review_text]
    );
    res.status(201).json({ id: result.insertId, ...req.body });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Users endpoints
app.post('/api/users/register', async (req, res) => {
  const { username, email, password } = req.body;
  const bcrypt = require('bcryptjs');
  
  try {
    const hashedPassword = await bcrypt.hash(password, 10);
    const [result] = await promisePool.query(
      'INSERT INTO users (username, email, password_hash) VALUES (?, ?, ?)',
      [username, email, hashedPassword]
    );
    res.status(201).json({ id: result.insertId, username, email });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/users/login', async (req, res) => {
  const { email, password } = req.body;
  const bcrypt = require('bcryptjs');
  const jwt = require('jsonwebtoken');
  
  try {
    const [rows] = await promisePool.query('SELECT * FROM users WHERE email = ?', [email]);
    if (rows.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }
    
    const user = rows[0];
    const validPassword = await bcrypt.compare(password, user.password_hash);
    
    if (!validPassword) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }
    
    const token = jwt.sign(
      { id: user.id, username: user.username, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRE }
    );
    
    res.json({ 
      token, 
      user: { id: user.id, username: user.username, email: user.email } 
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

const PORT = process.env.PORT || 3001;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`$${process.env.APP_NAME} backend running on port $${PORT}`);
  console.log(`Owner: $${process.env.OWNER}`);
});
EOF

# Create database initialization script
cat > /opt/backend/init-db.sql << 'EOF'
-- Create database if not exists
CREATE DATABASE IF NOT EXISTS bookreview_dolapo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bookreview_dolapo;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Books table
CREATE TABLE IF NOT EXISTS books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    isbn VARCHAR(13),
    published_year INT,
    description TEXT,
    cover_image_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_title (title),
    INDEX idx_author (author)
);

-- Reviews table
CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    book_id INT NOT NULL,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    review_text TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_book (user_id, book_id),
    INDEX idx_book_id (book_id),
    INDEX idx_user_id (user_id)
);

-- Reading lists table
CREATE TABLE IF NOT EXISTS reading_lists (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id)
);

-- Reading list items table
CREATE TABLE IF NOT EXISTS reading_list_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    list_id INT NOT NULL,
    book_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (list_id) REFERENCES reading_lists(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    UNIQUE KEY unique_list_book (list_id, book_id)
);

-- Insert sample data
INSERT IGNORE INTO users (username, email, password_hash) VALUES 
('dolapo_reader', 'dolapo@example.com', '$2a$10$YourHashedPasswordHere'),
('booklover', 'lover@example.com', '$2a$10$YourHashedPasswordHere');

INSERT IGNORE INTO books (title, author, isbn, published_year, description) VALUES 
('The Great Gatsby', 'F. Scott Fitzgerald', '9780743273565', 1925, 'A classic novel about the American Dream'),
('To Kill a Mockingbird', 'Harper Lee', '9780061120084', 1960, 'A story of racial injustice in the Deep South'),
('1984', 'George Orwell', '9780451524935', 1949, 'A dystopian social science fiction novel'),
('Pride and Prejudice', 'Jane Austen', '9780141439518', 1813, 'A romantic novel of manners'),
('The Catcher in the Rye', 'J.D. Salinger', '9780316769488', 1951, 'A story about teenage alienation');

INSERT IGNORE INTO reviews (user_id, book_id, rating, review_text) VALUES 
(1, 1, 5, 'Absolutely loved this book! A masterpiece. - Dolapo'),
(1, 2, 4, 'Powerful and moving. Highly recommend.'),
(2, 3, 5, 'Still relevant today. Scary but important read.');
EOF

# Wait for database to be ready
echo "Waiting for database to be ready..."
timeout=60
while ! mysql -h ${db_host} -u ${db_user} -p${db_password} -e "SELECT 1" >/dev/null 2>&1; do
    timeout=$((timeout-1))
    if [ $timeout -eq 0 ]; then
        echo "Database connection timeout"
        exit 1
    fi
    sleep 2
done

# Initialize database
echo "Initializing database..."
mysql -h ${db_host} -u ${db_user} -p${db_password} < /opt/backend/init-db.sql

# Start with PM2
pm2 start app.js --name "backend-dolapo"
pm2 startup systemd
pm2 save

# Setup log rotation
pm2 install pm2-logrotate

echo "Backend installation completed successfully by Dolapo"
echo "Backend running on port 3001"
EOF

**scripts/install_frontend.sh** (continued from previous):
```bash
# Create a simple health check endpoint (continued)
mkdir -p /opt/health
cat > /opt/health/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Dolapo's Book Review App - Health Check</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background-color: #f0f8ff; }
        .healthy { color: green; font-weight: bold; }
        .container { max-width: 800px; margin: auto; padding: 20px; background: white; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
        h1 { color: #2c3e50; }
        .info { margin-top: 20px; padding: 10px; background: #ecf0f1; border-radius: 5px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Dolapo's Book Review App</h1>
        <p class="healthy">✓ Application is healthy and running</p>
        <div class="info">
            <p><strong>Status:</strong> Online</p>
            <p><strong>Server Time:</strong> <span id="datetime"></span></p>
            <p><strong>Version:</strong> 1.0.0</p>
            <p><strong>Owner:</strong> Dolapo</p>
        </div>
    </div>
    <script>
        document.getElementById('datetime').innerHTML = new Date().toLocaleString();
    </script>
</body>
</html>
EOF

# Setup Nginx health check endpoint
cat > /etc/nginx/sites-available/health << 'EOF'
server {
    listen 8080;
    root /opt/health;
    index index.html;
}
EOF

ln -sf /etc/nginx/sites-available/health /etc/nginx/sites-enabled/

# Restart Nginx
systemctl restart nginx

echo "Frontend installation completed successfully by Dolapo"
echo "Application is running on port 80"