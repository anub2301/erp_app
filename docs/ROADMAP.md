# Full ERP Billing App — Build Roadmap (Flutter + Android Studio)

A step-by-step execution plan, phase by phase, with concrete setup commands,
folder structure, database schema starters, and screen checklists. Follow the
phases **in order** — each one depends on the last.

---

## Phase 0: Prerequisites Checklist

- [ ] Windows/Mac/Linux PC, 8GB+ RAM (16GB recommended)
- [ ] Stable internet for SDK downloads
- [ ] Android phone (for real-device testing) with USB debugging enabled
- [ ] GitHub account (version control)
- [ ] Supabase account (or Firebase, as sync backend — decide now, don't switch later)

---

## Phase 1: Foundation Decisions (Do This on Paper First)

Before opening Android Studio, write a **spec document** (Google Doc / Notion / plain `.md` file in your repo) answering:

1. **Modules list** — Dashboard, Billing, Inventory, Purchase, Sales, Accounting, GST, Reports, Users/Roles, Sync, Settings, Repairs/Warranty.
2. **Invoice types** — GST invoice, Retail invoice, Wholesale invoice, Quotation, Purchase bill, Sales Return, Purchase Return, Credit Note, Debit Note, Delivery Challan.
3. **User roles** — Owner, Manager, Cashier, Staff (define permissions per module for each).
4. **Business rules** — e.g. can cashier apply discount? Can staff delete invoice? Who approves stock adjustment?
5. **Tax rules** — CGST/SGST/IGST logic, HSN-based tax rates, inclusive vs exclusive pricing.
6. **Printer types** — Bluetooth thermal (58mm/80mm), USB thermal, A4 PDF.
7. **Reports needed** — list every report by name (see Phase 14).

Save this as `docs/spec.md` in your repo — you'll refer back to it constantly.

**Tech stack decision (lock this in now):**
- Framework: Flutter (stable channel)
- Local DB: SQLite via `sqflite` or `drift` (drift recommended for a project this size — compile-time safety, migrations)
- State management: Riverpod or Bloc (pick one, stay consistent)
- Sync backend: Supabase (Postgres + realtime + auth) — good fit for offline-first sync
- PDF/print: `esc_pos_printer`, `esc_pos_bluetooth`, `pdf` + `printing` packages

---

## Phase 2: Environment Setup

```bash
# 1. Install Android Studio (includes Android SDK + emulator)
# Download from developer.android.com/studio

# 2. Install Flutter SDK
# Follow flutter.dev/docs/get-started/install for your OS
flutter doctor          # run this and fix every ✗ item before continuing

# 3. Install Flutter + Dart plugins inside Android Studio
# Settings > Plugins > search "Flutter" > Install (Dart comes bundled)

# 4. Create the project
flutter create erp_app --org com.yourcompany
cd erp_app
flutter run              # confirm default counter app runs on emulator/device
```

**Then set up:**
- [ ] Git: `git init && git add . && git commit -m "init"` → push to a private GitHub repo
- [ ] `.gitignore` (Flutter's default is fine, double-check `*.g.dart` if using code-gen is committed or not per your team's preference)
- [ ] Folder structure (see Phase 3)
- [ ] Theme colors + typography in `lib/core/theme/`
- [ ] App icons via `flutter_launcher_icons` package
- [ ] Fonts added to `pubspec.yaml`
- [ ] Basic `go_router` or `Navigator 2.0` setup for navigation

---

## Phase 3: Project & Folder Structure

Use a **feature-first** structure — scales far better than a type-first one for an app this size.

```
lib/
├── core/
│   ├── db/                # SQLite setup, migrations
│   ├── network/           # Supabase client, sync engine
│   ├── theme/
│   ├── widgets/           # shared buttons, inputs, dialogs
│   ├── utils/
│   └── constants/
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── billing/
│   ├── inventory/
│   ├── purchase/
│   ├── sales/
│   ├── accounting/
│   ├── gst/
│   ├── reports/
│   ├── users_roles/
│   ├── sync_backup/
│   ├── settings/
│   └── repairs_warranty/
│       ├── data/           # models, repositories, DAOs
│       ├── domain/         # entities, use-cases
│       └── presentation/   # screens, widgets, state
└── main.dart
```

Each feature folder is self-contained — this is what lets you build/test modules independently in later phases.

---

## Phase 4: Database Design (Build This Before Any Screen)

Create SQLite tables first. Below is a **starter schema** — expand fields as your spec requires.

```sql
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
```

**Rules to enforce in every table going forward:**
- Every table gets `created_at`, `updated_at`, and (for synced tables) `deleted_at` / `synced_at` for soft-delete + sync tracking.
- Never mix header and line-item data in one table.
- Never let a "current stock" number be the only record — always keep the movement log.

---

## Phase 5: App Skeleton (Screens as Empty Shells)

Build navigation before features:

- [ ] Splash screen (checks login state, routes accordingly)
- [ ] Login screen (UI only for now)
- [ ] Dashboard shell with bottom nav / side drawer
- [ ] Placeholder screens for each module (just an AppBar + "Coming soon")
- [ ] Role-based route guarding (stub logic — real permission checks in Phase 6)
- [ ] Light/dark theme toggle
- [ ] Responsive layout check: run on a tablet emulator, confirm no overflow

**Do not build real feature logic yet.** The goal is a navigable, stable shell.

---

## Phase 6: Login & Security

- [ ] PIN-based login (hash PINs, never store plaintext — use `crypto` package)
- [ ] Optional fingerprint via `local_auth`
- [ ] Session timeout (auto-lock after N minutes idle)
- [ ] Role permission map: `{role: {module: [permissions]}}` stored in code or DB
- [ ] Audit log table: every create/update/delete/login writes a row
- [ ] Local DB encryption (`sqlcipher_flutter_libs` if data sensitivity requires it)
- [ ] Cloud backup access gated by role (only Owner/Manager)

---

## Phase 7: Billing Engine (The Core Module)

Build the fastest possible flow first, polish later.

**Screen: Billing**
- [ ] Barcode scan input (hardware scanner acts as keyboard wedge, or use `mobile_scanner` for camera scan)
- [ ] Product search (name/barcode, debounced, indexed query)
- [ ] Cart list with qty stepper
- [ ] Discount field (item-level + invoice-level)
- [ ] Tax auto-calculation from product's HSN/tax_rate
- [ ] Payment mode selector (cash/card/UPI/credit) + split payment support
- [ ] Round-off toggle
- [ ] Save invoice → writes to `invoice` + `invoice_item` + `stock_movement` + `ledger_entry` in one DB transaction
- [ ] Print button

**Invoice type variants to support from the same screen:**
GST invoice, Retail, Wholesale, Quotation, Purchase bill, Sales/Purchase Return, Credit/Debit Note, Delivery Challan — differentiate via `invoice_type` field and conditional UI (e.g., GSTIN field only shows for GST invoices).

⚠️ Wrap every invoice save in a single DB transaction — billing, stock, and ledger must never go out of sync.

---

## Phase 8: Printing

- [ ] Bluetooth thermal printing (`esc_pos_bluetooth` or `blue_thermal_printer`)
- [ ] USB thermal printing (`esc_pos_utils` + platform channel for USB)
- [ ] A4 PDF invoice (`pdf` + `printing` packages)
- [ ] Print preview screen before committing to print
- [ ] Printer selection + saved printer profile per branch/device (store in `settings` table)
- [ ] Test matrix: text alignment, logo image printing, barcode printing, QR code, 58mm vs 80mm paper, multi-copy

---

## Phase 9: Inventory

- [ ] Product CRUD (with category/brand/unit/variant/batch/serial/IMEI fields as needed)
- [ ] Warranty field on product/sale line
- [ ] Stock in/out screens
- [ ] Branch/godown transfer
- [ ] Stock adjustment (with reason code) and damaged-stock entry
- [ ] Expiry date tracking + expiry alerts
- [ ] Low-stock and dead-stock alert logic (scheduled check or on-dashboard query)
- [ ] Fast-moving item report query

Stock must **only** change via the `stock_movement` writes triggered by billing/purchase — never edited directly.

---

## Phase 10: Purchase Flow

- [ ] Supplier master CRUD
- [ ] Purchase bill entry (header + line items, mirrors invoice structure)
- [ ] GST input credit fields
- [ ] Purchase return
- [ ] Supplier payment entry + pending bills list
- [ ] PDF bill attachment (store file path/URI, not blob, in DB)
- [ ] (Later) OCR bill extraction — defer to Phase 18+

Every purchase save must also write `stock_movement` and `ledger_entry` — same transactional rule as billing.

---

## Phase 11: Sales & Customers

- [ ] Customer master + ledger view (running balance from `ledger_entry`)
- [ ] Sales history per customer
- [ ] Outstanding balance calculation
- [ ] Credit sale flag + due date + reminders (local notifications via `flutter_local_notifications`)
- [ ] Sales returns
- [ ] Frequent-buyer / tiered pricing rules (retail vs wholesale price fields on product)
- [ ] WhatsApp invoice sharing (`share_plus` with generated PDF)
- [ ] SMS reminders (requires SMS gateway API — defer if not scoped yet)

---

## Phase 12: Accounting

- [ ] Ledger groups + ledgers CRUD
- [ ] Journal, contra, payment, receipt, expense entry screens
- [ ] Cash book, bank book, day book views (queries over `ledger_entry`)
- [ ] Trial balance, P&L, balance sheet reports
- [ ] Every sale, purchase, expense, payment, and return must auto-post to `ledger_entry` — no manual double entry required from the user

This is the phase most worth writing unit tests for — a wrong debit/credit mapping silently corrupts every downstream report.

---

## Phase 13: GST & Taxation

- [ ] GSTIN field validation (format check)
- [ ] HSN summary report
- [ ] Tax summary (CGST/SGST/IGST split logic — same state vs different state)
- [ ] GST-compliant invoice format (mandatory fields per Indian GST rules)
- [ ] GST reports (GSTR-1 style outward supply summary, etc.)
- [ ] Return-ready export (CSV/Excel in government-expected column format)
- [ ] E-way bill prep fields (threshold-based flag)

Test tax calc against known correct invoices before trusting it in production — this is finance-critical.

---

## Phase 14: Reports

Build each as: query → data table → export.

- [ ] Daily sales, Monthly sales
- [ ] Profit report
- [ ] Stock report
- [ ] Customer outstanding, Supplier outstanding
- [ ] Category-wise sales, Brand-wise sales
- [ ] GST report
- [ ] Expense report
- [ ] Purchase report
- [ ] Fast-moving items

Shared components:
- [ ] Filter bar (date range, branch, user, product, category, bill type)
- [ ] PDF export (`pdf` package)
- [ ] Excel export (`excel` package)
- [ ] Share button (`share_plus`)

---

## Phase 15: Custom Invoice Templates

Build as a **JSON-driven template engine**, not hardcoded layouts:

- [ ] Template schema (JSON: field visibility, column order, colors, logo URL, footer text, T&C, notes)
- [ ] Template editor screen (toggle fields, reorder columns, pick colors, upload logo)
- [ ] Live preview pane rendering the JSON against a sample invoice
- [ ] Save multiple named templates (retail vs wholesale, per-branch)
- [ ] PDF generator reads the active template JSON and renders accordingly

This avoids rewriting invoice layout code every time a user wants a visual change.

---

## Phase 16: Sync & Backup

- [ ] Offline-first rule: every write goes to SQLite first, always, no exceptions
- [ ] Sync queue table tracking unsynced rows (or use `synced_at IS NULL` flag)
- [ ] Background sync worker (`workmanager` package) pushing queued rows to Supabase
- [ ] Conflict resolution strategy — decide now: last-write-wins by `updated_at`, or manual conflict review screen
- [ ] Auto sync on network restore (`connectivity_plus` listener)
- [ ] Manual "Sync now" button with progress indicator
- [ ] Cloud backup (full DB export) + restore flow
- [ ] Multi-device sync test: two devices editing the same invoice/stock concurrently
- [ ] Optional Google Drive export for backup files

---

## Phase 17: Extra Business Modules

Only start once Phases 7–16 are stable in daily use:

- [ ] Multi-shop / multi-branch switching
- [ ] Franchise-level reporting rollup
- [ ] Offers & combo pricing engine
- [ ] AMC (Annual Maintenance Contract) tracking
- [ ] Warranty tracking tied to product + sale
- [ ] Complaint/ticket tracking
- [ ] Repair/service job workflow (intake → diagnosis → repair → billing)
- [ ] Installation job tracking
- [ ] Price list management (per customer tier/branch)

---

## Phase 18: Smart Features

- [ ] Sales prediction (simple moving average or a lightweight on-device model to start)
- [ ] Inventory/reorder suggestions based on stock velocity
- [ ] Fast-selling item suggestions on dashboard
- [ ] Expense analysis/anomaly flags
- [ ] Voice search (`speech_to_text`)
- [ ] Hindi voice assistant support

Keep these **off the billing screen's critical path** — they should never slow down invoice creation.

---

## Phase 19: Import & Migration

- [ ] Excel/CSV import parser (`excel`/`csv` packages)
- [ ] Tally export import mapping
- [ ] Field-mapping screen (map source columns → product/customer/ledger fields)
- [ ] Duplicate detection (barcode/mobile/GSTIN match)
- [ ] Validation report before committing import (show what will be created/skipped/flagged)

---

## Phase 20: Testing & Release

**Device/scenario test matrix:**
- [ ] Low-end phone (2GB RAM class device)
- [ ] Tablet layout
- [ ] Airplane mode (full offline flow)
- [ ] Slow/flaky internet (sync retry logic)
- [ ] Real Bluetooth/USB printer
- [ ] Real barcode scanner hardware
- [ ] Large dataset (10,000+ products, 50,000+ invoices) — check query performance, add indexes if slow

**Release steps:**
```bash
flutter build appbundle --release   # for Play Store
flutter build apk --release --split-per-abi   # for direct APK distribution
```
- [ ] Sign the release build (`key.properties` + keystore, configured in `android/app/build.gradle`)
- [ ] Fix crash/ANR issues found in testing
- [ ] Profile performance (`flutter run --profile`, DevTools)
- [ ] Push final code to GitHub, tag a release
- [ ] Write a setup/deployment guide for whoever installs this at a shop

---

## Safe Build Order (Summary)

1. App setup
2. Database
3. Login/security
4. Billing
5. Printing
6. Inventory
7. Purchase & sales
8. Accounting
9. GST
10. Reports
11. Template editor
12. Sync & backup
13. Advanced modules
14. Smart features
15. Testing & release

Building in this order keeps the app **usable and demoable at every stage** — you can hand a working billing+printing app to a real shop after Phase 8, long before the whole ERP is finished.

## Immediate Next Step

1. Finish the Phase 1 spec doc (modules, invoice types, roles, business rules, tax rules, printer types, report list) — 1–2 hours of writing, saves weeks of rework later.
2. Run Phase 2 environment setup and confirm `flutter doctor` is clean.
3. Create the folder structure from Phase 3.
4. Start Phase 4 — write and run the SQLite schema as actual `CREATE TABLE` migration files before touching a single screen.
