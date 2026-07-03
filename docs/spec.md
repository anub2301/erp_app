# Project Spec (Phase 1)

Fill this in before writing feature logic. This is the single source of truth
that screens, DB schema, and business rules all trace back to.

## 1. Modules
- [ ] Dashboard
- [ ] Billing
- [ ] Inventory
- [ ] Purchase
- [ ] Sales
- [ ] Accounting
- [ ] GST
- [ ] Reports
- [ ] Users & Roles
- [ ] Sync & Backup
- [ ] Settings
- [ ] Repairs/Warranty/Complaints

## 2. Invoice Types
List each type you need and any fields unique to it:
- GST invoice —
- Retail invoice —
- Wholesale invoice —
- Quotation —
- Purchase bill —
- Sales return —
- Purchase return —
- Credit note —
- Debit note —
- Delivery challan —

## 3. User Roles & Permissions

| Module | Owner | Manager | Cashier | Staff |
|---|---|---|---|---|
| Billing | | | | |
| Inventory | | | | |
| Accounting | | | | |
| Reports | | | | |
| Settings | | | | |

## 4. Business Rules
- Can cashier apply a discount? Up to what %?
- Can staff delete/void an invoice?
- Who approves a stock adjustment?
- (add more as they come up)

## 5. Tax Rules
- Inclusive or exclusive pricing by default?
- HSN-to-tax-rate mapping source?
- Same-state vs different-state CGST/SGST vs IGST logic confirmed?

## 6. Printer Types
- [ ] Bluetooth thermal (58mm / 80mm)
- [ ] USB thermal
- [ ] A4 PDF

## 7. Reports Needed
List every report by name — see `docs/ROADMAP.md` Phase 14 for a starter list.
