-- Phase 4: Initial schema. Run this via drift migration or sqflite onCreate.
-- Expand fields as your Phase 1 spec doc requires — this is the starter set.

-- Core masters
CREATE TABLE product (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  barcode TEXT,
  category_id INTEGER,
  brand_id INTEGER,
  hsn_code TEXT,
  unit TEXT,
  purchase_price REAL,
  sale_price REAL,
  tax_rate REAL,
  created_at TEXT, updated_at TEXT, deleted_at TEXT
);
CREATE INDEX idx_product_barcode ON product(barcode);
CREATE INDEX idx_product_name ON product(name);

CREATE TABLE customer (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT, mobile TEXT, gstin TEXT, address TEXT,
  created_at TEXT, updated_at TEXT
);
CREATE INDEX idx_customer_mobile ON customer(mobile);

CREATE TABLE supplier (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT, mobile TEXT, gstin TEXT, address TEXT
);

-- Invoicing (header/line separation — critical rule)
CREATE TABLE invoice (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  invoice_number TEXT UNIQUE,
  invoice_type TEXT,          -- gst, retail, wholesale, quotation, etc.
  customer_id INTEGER,
  branch_id INTEGER,
  subtotal REAL, discount REAL, tax_total REAL, round_off REAL, grand_total REAL,
  status TEXT,                 -- draft, saved, cancelled
  created_at TEXT, updated_at TEXT, synced_at TEXT
);
CREATE INDEX idx_invoice_number ON invoice(invoice_number);
CREATE INDEX idx_invoice_gst ON invoice(invoice_type);

CREATE TABLE invoice_item (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  invoice_id INTEGER,
  product_id INTEGER,
  qty REAL, price REAL, discount REAL, tax_rate REAL, line_total REAL,
  FOREIGN KEY(invoice_id) REFERENCES invoice(id)
);

-- Payments separate from invoices
CREATE TABLE payment (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  invoice_id INTEGER,
  amount REAL, mode TEXT, paid_at TEXT
);

-- Stock: current level separate from movement history
CREATE TABLE stock_current (
  product_id INTEGER PRIMARY KEY,
  branch_id INTEGER,
  qty REAL
);

CREATE TABLE stock_movement (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id INTEGER,
  branch_id INTEGER,
  movement_type TEXT,    -- sale, purchase, transfer, adjustment, damage
  qty REAL,
  ref_id INTEGER,        -- invoice_id or purchase_id
  created_at TEXT
);

-- Accounting entries separate from sales/purchase
CREATE TABLE ledger (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT, group_name TEXT, opening_balance REAL
);

CREATE TABLE ledger_entry (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  ledger_id INTEGER,
  entry_type TEXT,   -- debit, credit
  amount REAL,
  ref_type TEXT,     -- sale, purchase, expense, payment
  ref_id INTEGER,
  created_at TEXT
);

-- Users/roles
CREATE TABLE app_user (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT, pin_hash TEXT, role TEXT, branch_id INTEGER, active INTEGER
);
