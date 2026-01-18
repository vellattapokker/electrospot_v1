/**
 * Backend API Server for Electrospot
 * Connects to Supabase PostgreSQL Database
 * 
 * Requirements:
 * - Node.js 18+
 * - PostgreSQL database (Supabase)
 * 
 * Installation:
 * npm install express pg cors dotenv jsonwebtoken bcryptjs
 * 
 * Run:
 * node server.js
 */

const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key-change-in-production';

// Middleware
// Configure CORS for web and mobile access
const corsOptions = {
  origin: function (origin, callback) {
    // Allow requests with no origin (mobile apps, Postman, etc.)
    if (!origin) return callback(null, true);
    
    // In development, allow all origins
    if (process.env.NODE_ENV !== 'production') {
      return callback(null, true);
    }
    
    // In production, specify allowed origins
    const allowedOrigins = process.env.ALLOWED_ORIGINS 
      ? process.env.ALLOWED_ORIGINS.split(',')
      : [];
    
    if (allowedOrigins.indexOf(origin) !== -1 || allowedOrigins.length === 0) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'Accept'],
  exposedHeaders: ['Authorization'],
};

app.use(cors(corsOptions));
app.use(express.json());

// ==================== Database Connection ====================

/**
 * Create PostgreSQL connection pool
 */
const pool = new Pool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT || 5432,
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || 'postgres',
  ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false,
  max: 10, // Max clients in pool
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Test database connection
pool.connect()
  .then(client => {
    console.log('✅ Connected to Supabase PostgreSQL database');
    client.release();
  })
  .catch(err => {
    console.error('❌ Database connection error:', err.message);
  });

// ==================== Middleware ====================

/**
 * Authentication middleware
 * Verifies JWT token from Authorization header
 */
const authenticateToken = async (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.userId = decoded.userId;
    req.userEmail = decoded.email;
    next();
  } catch (error) {
    return res.status(403).json({ error: 'Invalid or expired token' });
  }
};

// ==================== Authentication Routes ====================

/**
 * POST /auth/register
 * Register a new user
 */
app.post('/auth/register', async (req, res) => {
  try {
    const { name, email, password, phone } = req.body;

    // Validate required fields
    if (!name || !email || !password) {
      return res.status(400).json({ error: 'Name, email, and password are required' });
    }
    
    // Validate phone number
    if (!phone || phone === null || phone === undefined || phone === '') {
      return res.status(400).json({ error: 'Phone number is required' });
    }
    
    const phoneTrimmed = String(phone).trim();
    
    if (phoneTrimmed === '' || phoneTrimmed.length === 0) {
      return res.status(400).json({ error: 'Phone number cannot be empty' });
    }
    
    // Validate phone number format (at least 10 digits)
    const digitsOnly = phoneTrimmed.replace(/[^\d+]/g, '').replace(/\+/g, '');
    if (digitsOnly.length < 10) {
      return res.status(400).json({ error: 'Phone number must be at least 10 digits' });
    }

    // Check if user already exists
    const existingUsers = await pool.query(
      'SELECT id FROM users WHERE email = $1',
      [email]
    );

    if (existingUsers.rows.length > 0) {
      return res.status(400).json({ error: 'User with this email already exists' });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert new user
    // PostgreSQL uses RETURNING * to get the inserted row
    const result = await pool.query(
      'INSERT INTO users (name, email, password, phone, created_at) VALUES ($1, $2, $3, $4, NOW()) RETURNING id, name, email, phone',
      [name, email, hashedPassword, phoneTrimmed]
    );

    const newUser = result.rows[0];

    // Generate JWT token
    const token = jwt.sign(
      { userId: newUser.id, email: email },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.status(201).json({
      message: 'User registered successfully',
      token: token,
      user: {
        id: newUser.id,
        name: newUser.name,
        email: newUser.email,
        phone: newUser.phone
      }
    });
  } catch (error) {
    console.error('Registration error:', error.message);
    
    // Check key constraint violations (23505 is unique_violation)
    if (error.code === '23505') {
       return res.status(400).json({ error: 'User with this email or phone already exists' });
    }

    if (error.code === '23502') { // not_null_violation
      return res.status(400).json({ 
        error: 'Missing required fields'
      });
    }
    
    res.status(500).json({ 
      error: 'Internal server error',
      ...(process.env.NODE_ENV === 'development' && { details: error.message })
    });
  }
});

/**
 * POST /auth/login
 * Login user
 */
app.post('/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }

    // Find user
    const users = await pool.query(
      'SELECT id, name, email, password FROM users WHERE email = $1',
      [email]
    );

    if (users.rows.length === 0) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const user = users.rows[0];

    // Verify password
    const isValidPassword = await bcrypt.compare(password, user.password);
    if (!isValidPassword) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    // Generate JWT token
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      message: 'Login successful',
      token: token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * POST /auth/logout
 * Logout user (token is handled client-side, but endpoint exists for consistency)
 */
app.post('/auth/logout', authenticateToken, (req, res) => {
  res.json({ message: 'Logout successful' });
});

// ==================== Charging Stations Routes ====================

/**
 * GET /stations
 * Get all charging stations
 */
app.get('/stations', async (req, res) => {
  try {
    const stations = await pool.query(
      "SELECT * FROM charging_stations WHERE status != 'inactive' ORDER BY name"
    );
    res.json(stations.rows);
  } catch (error) {
    console.error('Error fetching stations:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /stations/:id
 * Get charging station by ID
 */
app.get('/stations/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const stations = await pool.query(
      'SELECT * FROM charging_stations WHERE id = $1',
      [id]
    );

    if (stations.rows.length === 0) {
      return res.status(404).json({ error: 'Station not found' });
    }

    res.json(stations.rows[0]);
  } catch (error) {
    console.error('Error fetching station:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /stations/search
 * Search stations by location (latitude, longitude, radius)
 */
app.get('/stations/search', async (req, res) => {
  try {
    const { latitude, longitude, radius = 10 } = req.query;

    if (!latitude || !longitude) {
      return res.status(400).json({ error: 'Latitude and longitude are required' });
    }

    // Calculate distance using standard Haversine formula in SQL
    // Filtering is done via where clause instead of HAVING to be safer with aliasing
    const query = `
      SELECT * FROM (
        SELECT *,
          (6371 * acos(
            cos(radians($1)) * 
            cos(radians(latitude)) * 
            cos(radians(longitude) - radians($2)) + 
            sin(radians($1)) * 
            sin(radians(latitude))
          )) AS distance
        FROM charging_stations
        WHERE status != 'inactive'
      ) AS filtered_stations
      WHERE distance <= $3
      ORDER BY distance
      LIMIT 50
    `;

    const stations = await pool.query(query, [parseFloat(latitude), parseFloat(longitude), parseFloat(radius)]);

    res.json(stations.rows);
  } catch (error) {
    console.error('Error searching stations:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ==================== Bookings Routes ====================

/**
 * POST /bookings
 * Create a new booking
 */
app.post('/bookings', authenticateToken, async (req, res) => {
  try {
    const { station_id, start_time, duration } = req.body;

    if (!station_id || !start_time) {
      return res.status(400).json({ error: 'Station ID and start time are required' });
    }

    // Verify station exists
    const stations = await pool.query(
      'SELECT id, status FROM charging_stations WHERE id = $1',
      [station_id]
    );

    if (stations.rows.length === 0) {
      return res.status(404).json({ error: 'Station not found' });
    }

    if (stations.rows[0].status !== 'available') {
      return res.status(400).json({ error: 'Station is not available' });
    }

    // Create booking
    const endTime = duration 
      ? new Date(new Date(start_time).getTime() + duration * 60000)
      : null;

    const result = await pool.query(
      "INSERT INTO bookings (user_id, station_id, start_time, end_time, status, created_at) VALUES ($1, $2, $3, $4, 'active', NOW()) RETURNING id",
      [req.userId, station_id, start_time, endTime]
    );

    const bookingId = result.rows[0].id;

    // Update station status
    await pool.query(
      "UPDATE charging_stations SET status = 'occupied' WHERE id = $1",
      [station_id]
    );

    res.status(201).json({
      message: 'Booking created successfully',
      booking: {
        id: bookingId,
        user_id: req.userId,
        station_id: station_id,
        start_time: start_time,
        end_time: endTime,
        status: 'active'
      }
    });
  } catch (error) {
    console.error('Error creating booking:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /bookings
 * Get user's bookings
 */
app.get('/bookings', authenticateToken, async (req, res) => {
  try {
    const bookings = await pool.query(
      `SELECT b.*, cs.name as station_name, cs.address, cs.latitude, cs.longitude
       FROM bookings b
       JOIN charging_stations cs ON b.station_id = cs.id
       WHERE b.user_id = $1
       ORDER BY b.created_at DESC`,
      [req.userId]
    );

    res.json(bookings.rows);
  } catch (error) {
    console.error('Error fetching bookings:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * DELETE /bookings/:id
 * Cancel a booking
 */
app.delete('/bookings/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    // Get booking
    const bookings = await pool.query(
      'SELECT * FROM bookings WHERE id = $1 AND user_id = $2',
      [id, req.userId]
    );

    if (bookings.rows.length === 0) {
      return res.status(404).json({ error: 'Booking not found' });
    }

    const booking = bookings.rows[0];

    // Cancel booking
    await pool.query(
      "UPDATE bookings SET status = 'cancelled', cancelled_at = NOW() WHERE id = $1",
      [id]
    );

    // Update station status back to available
    await pool.query(
      "UPDATE charging_stations SET status = 'available' WHERE id = $1",
      [booking.station_id]
    );

    res.json({ message: 'Booking cancelled successfully' });
  } catch (error) {
    console.error('Error cancelling booking:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ==================== User Profile Routes ====================

/**
 * GET /users/profile
 * Get user profile
 */
app.get('/users/profile', authenticateToken, async (req, res) => {
  try {
    const users = await pool.query(
      'SELECT id, name, email, phone, created_at FROM users WHERE id = $1',
      [req.userId]
    );

    if (users.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(users.rows[0]);
  } catch (error) {
    console.error('Error fetching profile:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * PUT /users/profile
 * Update user profile
 */
app.put('/users/profile', authenticateToken, async (req, res) => {
  try {
    const { name, email, phone } = req.body;
    const updates = [];
    const values = [];
    let queryIndex = 1;

    if (name) {
      updates.push(`name = $${queryIndex++}`);
      values.push(name);
    }
    if (email) {
      updates.push(`email = $${queryIndex++}`);
      values.push(email);
    }
    if (phone) {
      updates.push(`phone = $${queryIndex++}`);
      values.push(phone);
    }

    if (updates.length === 0) {
      return res.status(400).json({ error: 'No fields to update' });
    }

    updates.push(`updated_at = NOW()`);
    values.push(req.userId);

    await pool.query(
      `UPDATE users SET ${updates.join(', ')} WHERE id = $${queryIndex}`,
      values
    );

    // Get updated user
    const users = await pool.query(
      'SELECT id, name, email, phone FROM users WHERE id = $1',
      [req.userId]
    );

    res.json(users.rows[0]);
  } catch (error) {
    console.error('Error updating profile:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ==================== Health Check ====================

app.get('/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'healthy', database: 'connected' });
  } catch (error) {
    res.status(500).json({ status: 'unhealthy', database: 'disconnected', error: error.message });
  }
});

// ==================== Start Server ====================

// Listen on all network interfaces (0.0.0.0) to allow mobile devices to connect
// Use 'localhost' or '127.0.0.1' if you only want local access
const HOST = process.env.HOST || '0.0.0.0';

app.listen(PORT, HOST, () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`📡 API available at http://localhost:${PORT}`);
  console.log(`📡 Local network: http://${getLocalIP()}:${PORT}`);
  console.log(`\n💡 For mobile testing, use your computer's IP address:`);
  console.log(`   Find it with: ipconfig (Windows) or ifconfig (Mac/Linux)`);
});

// Helper function to get local IP address
function getLocalIP() {
  const os = require('os');
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      // Skip internal (loopback) and non-IPv4 addresses
      if (iface.family === 'IPv4' && !iface.internal) {
        return iface.address;
      }
    }
  }
  return 'localhost';
}

