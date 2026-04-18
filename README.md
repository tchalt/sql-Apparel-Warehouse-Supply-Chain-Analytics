## Apparel Warehouse & Supply Chain Analytics (MySQL)

This repository contains a single MySQL script that builds an apparel-focused warehouse and supply chain analytics dataset (schema + seed data) and includes example KPI queries.

### What’s Included

- End-to-end apparel warehouse + supply chain schema:
  - Suppliers, purchase orders, inbound receipts (inbound flow)
  - Warehouses, locations, inventory balances, inventory transactions (warehouse ops)
  - Customers, sales orders, outbound shipments (outbound flow)
- Seed data for realistic joins and KPI outputs
- Example analytics queries:
  - Replenishment candidates (reorder point + 30-day demand + days-of-cover)
  - Supplier lead time and on-time receipt %
  - Order-to-shipment visibility (ordered vs shipped units)

### Files

- `global_trade_analytics.sql` — Full DDL + seed data + analytics queries (apparel warehouse & supply chain only)

### How to Run (MySQL)

1. Open a MySQL client (CLI or Workbench).
2. Run the script:

```sql
SOURCE global_trade_analytics.sql;
```

The script drops and recreates the database `apparel_warehouse_analytics`, then creates tables, inserts sample data, and finally runs analytics queries.

### Notes

- Designed for MySQL 8.x.
- The script uses `WITH` (CTEs) and standard MySQL date functions.

### Validation Queries (Quick Checks)

Run these after loading the schema and data:

```sql
USE apparel_warehouse_analytics;

-- Row counts (sanity)
SELECT 'suppliers' AS table_name, COUNT(*) AS rows_cnt FROM suppliers
UNION ALL SELECT 'warehouses', COUNT(*) FROM warehouses
UNION ALL SELECT 'locations', COUNT(*) FROM locations
UNION ALL SELECT 'skus', COUNT(*) FROM skus
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'purchase_orders', COUNT(*) FROM purchase_orders
UNION ALL SELECT 'purchase_order_lines', COUNT(*) FROM purchase_order_lines
UNION ALL SELECT 'inbound_receipts', COUNT(*) FROM inbound_receipts
UNION ALL SELECT 'inbound_receipt_lines', COUNT(*) FROM inbound_receipt_lines
UNION ALL SELECT 'sales_orders', COUNT(*) FROM sales_orders
UNION ALL SELECT 'sales_order_lines', COUNT(*) FROM sales_order_lines
UNION ALL SELECT 'outbound_shipments', COUNT(*) FROM outbound_shipments
UNION ALL SELECT 'outbound_shipment_lines', COUNT(*) FROM outbound_shipment_lines
UNION ALL SELECT 'inventory_balances', COUNT(*) FROM inventory_balances
UNION ALL SELECT 'inventory_transactions', COUNT(*) FROM inventory_transactions;

-- Inventory balance sanity
SELECT * FROM inventory_balances WHERE on_hand_qty < 0 OR allocated_qty < 0;
SELECT * FROM inventory_balances WHERE allocated_qty > on_hand_qty;

-- Location/warehouse consistency
SELECT ib.*
FROM inventory_balances ib
JOIN locations l ON l.location_id = ib.location_id
WHERE ib.warehouse_id <> l.warehouse_id;
```

