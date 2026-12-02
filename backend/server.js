require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { Pool } = require('pg');

const app = express();
app.use(cors());
app.use(express.json());

const JWT_SECRET = process.env.JWT_SECRET || 'shambasmart_pro_secret_2026';

// Connects to PostgreSQL when DATABASE_URL is set, or runs local in-memory store for instant testing
const pool = process.env.DATABASE_URL
  ? new Pool({ connectionString: process.env.DATABASE_URL, ssl: { rejectUnauthorized: false } })
  : null;

const demoFarmers = [];
const demoRecords = [
  { id: 1, category: 'Dairy', title: 'Friesian Cow #DC-01', metric_value: 24.5, unit: 'Liters', revenue_kes: 1470, expense_kes: 350, notes: 'Morning & evening milking' },
  { id: 2, category: 'Goats & Sheep', title: 'Dorper & Galla Flock (#GS-14)', metric_value: 18, unit: 'Head', revenue_kes: 8500, expense_kes: 1200, notes: 'Dewormed & sold 1 mature wether' },
  { id: 3, category: 'Poultry', title: 'Layers & Kienyeji House B', metric_value: 14, unit: 'Trays', revenue_kes: 5600, expense_kes: 2100, notes: '420 eggs collected; 1 bag layers mash' }
];

async function initDb() {
  if (!pool) {
    console.log('API running in Local Demo Mode (Add DATABASE_URL in backend/.env for PostgreSQL)');
    return;
  }
  await pool.query(`
    CREATE TABLE IF NOT EXISTS farmers (
      id SERIAL PRIMARY KEY,
      full_name VARCHAR(100) NOT NULL,
      phone VARCHAR(20) UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      plan VARCHAR(30) DEFAULT 'Free 14-Day Trial',
      expires_at TIMESTAMP DEFAULT (NOW() + INTERVAL '14 days')
    );
    CREATE TABLE IF NOT EXISTS farm_records (
      id SERIAL PRIMARY KEY,
      farmer_id INT REFERENCES farmers(id) ON DELETE CASCADE,
      category VARCHAR(30) NOT NULL,
      title VARCHAR(100) NOT NULL,
      metric_value NUMERIC(10,2) NOT NULL,
      unit VARCHAR(20) NOT NULL,
      revenue_kes NUMERIC(10,2) DEFAULT 0,
      expense_kes NUMERIC(10,2) DEFAULT 0,
      notes TEXT,
      recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `);
  console.log('PostgreSQL tables verified.');
}

app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', app: 'ShambaSmart Pro API', modules: ['Dairy', 'Goats & Sheep', 'Poultry'] });
});

app.get('/api/records', async (req, res) => {
  if (pool) {
    const result = await pool.query('SELECT * FROM farm_records ORDER BY id DESC');
    return res.json(result.rows);
  }
  res.json(demoRecords);
});

app.post('/api/records', async (req, res) => {
  const { category, title, metric_value, unit, revenue_kes, expense_kes, notes } = req.body;
  if (!category || !title) return res.status(400).json({ error: 'Category and title are required' });

  if (pool) {
    const result = await pool.query(
      'INSERT INTO farm_records (category, title, metric_value, unit, revenue_kes, expense_kes, notes) VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING *',
      [category, title, metric_value || 0, unit || 'Units', revenue_kes || 0, expense_kes || 0, notes || '']
    );
    return res.status(201).json(result.rows[0]);
  }
  const newRec = {
    id: demoRecords.length + 1,
    category,
    title,
    metric_value: Number(metric_value || 0),
    unit: unit || 'Units',
    revenue_kes: Number(revenue_kes || 0),
    expense_kes: Number(expense_kes || 0),
    notes: notes || ''
  };
  demoRecords.unshift(newRec);
  res.status(201).json(newRec);
});

app.post('/api/mpesa/subscribe', async (req, res) => {
  const { phone, plan } = req.body;
  const receipt = 'SLK' + Math.random().toString(36).substring(2, 9).toUpperCase();
  res.json({ success: true, phone, plan: plan || 'Pro Farmer (KES 300/mo)', receipt });
});

const PORT = process.env.PORT || 4000;
initDb().then(() => {
  app.listen(PORT, '0.0.0.0', () => console.log(`ShambaSmart API running on http://localhost:${PORT}`));
});
