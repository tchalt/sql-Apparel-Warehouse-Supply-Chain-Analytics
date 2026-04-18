/*
================================================================================
Project: Apparel Warehouse & Supply Chain Analytics Portfolio
Description: MySQL script for apparel warehouse operations and supply chain
             management analytics (inventory, inbound, outbound, suppliers,
             replenishment KPIs).
Author: Assistant (Generated for User)
Date: 2026-01-30
Database: apparel_warehouse_analytics
================================================================================
*/

DROP DATABASE IF EXISTS apparel_warehouse_analytics;
CREATE DATABASE apparel_warehouse_analytics;
USE apparel_warehouse_analytics;

CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    country VARCHAR(80) NOT NULL,
    lead_time_days INT NOT NULL,
    incoterm VARCHAR(10),
    payment_terms VARCHAR(30),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_code VARCHAR(10) NOT NULL UNIQUE,
    warehouse_name VARCHAR(150) NOT NULL,
    country VARCHAR(80) NOT NULL,
    city VARCHAR(80) NOT NULL,
    timezone VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_id INT NOT NULL,
    location_code VARCHAR(30) NOT NULL,
    location_type ENUM('RECEIVING', 'STORAGE', 'PICKING', 'PACKING', 'SHIPPING') NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (warehouse_id, location_code),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE
);

CREATE TABLE skus (
    sku_id INT AUTO_INCREMENT PRIMARY KEY,
    sku_code VARCHAR(30) NOT NULL UNIQUE,
    product_name VARCHAR(150) NOT NULL,
    brand VARCHAR(80),
    category VARCHAR(60) NOT NULL,
    size VARCHAR(20),
    color VARCHAR(30),
    material VARCHAR(80),
    season VARCHAR(20),
    unit_cost DECIMAL(10, 2) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    reorder_point_qty INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    channel ENUM('Retail', 'Wholesale', 'Marketplace') NOT NULL,
    country VARCHAR(80) NOT NULL,
    city VARCHAR(80),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE purchase_orders (
    po_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    order_date DATE NOT NULL,
    expected_arrival_date DATE NOT NULL,
    status ENUM('Created', 'Approved', 'In Transit', 'Partially Received', 'Closed', 'Cancelled') NOT NULL DEFAULT 'Created',
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE purchase_order_lines (
    po_line_id INT AUTO_INCREMENT PRIMARY KEY,
    po_id INT NOT NULL,
    sku_id INT NOT NULL,
    ordered_qty INT NOT NULL,
    unit_cost DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id) ON DELETE CASCADE,
    FOREIGN KEY (sku_id) REFERENCES skus(sku_id)
);

CREATE TABLE inbound_receipts (
    receipt_id INT AUTO_INCREMENT PRIMARY KEY,
    po_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    receipt_date DATE NOT NULL,
    status ENUM('Received', 'Putaway Pending', 'Completed') NOT NULL DEFAULT 'Received',
    FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
);

CREATE TABLE inbound_receipt_lines (
    receipt_line_id INT AUTO_INCREMENT PRIMARY KEY,
    receipt_id INT NOT NULL,
    sku_id INT NOT NULL,
    received_qty INT NOT NULL,
    damaged_qty INT NOT NULL DEFAULT 0,
    FOREIGN KEY (receipt_id) REFERENCES inbound_receipts(receipt_id) ON DELETE CASCADE,
    FOREIGN KEY (sku_id) REFERENCES skus(sku_id)
);

CREATE TABLE sales_orders (
    so_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    promised_ship_date DATE,
    status ENUM('Created', 'Allocated', 'Shipped', 'Delivered', 'Cancelled') NOT NULL DEFAULT 'Created',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE sales_order_lines (
    so_line_id INT AUTO_INCREMENT PRIMARY KEY,
    so_id INT NOT NULL,
    sku_id INT NOT NULL,
    ordered_qty INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (so_id) REFERENCES sales_orders(so_id) ON DELETE CASCADE,
    FOREIGN KEY (sku_id) REFERENCES skus(sku_id)
);

CREATE TABLE outbound_shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    so_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    carrier VARCHAR(50),
    tracking_number VARCHAR(100),
    ship_date DATE,
    delivery_date DATE,
    delivery_status ENUM('Pending', 'Shipped', 'In Transit', 'Delivered', 'Exception') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (so_id) REFERENCES sales_orders(so_id) ON DELETE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
);

CREATE TABLE outbound_shipment_lines (
    shipment_line_id INT AUTO_INCREMENT PRIMARY KEY,
    shipment_id INT NOT NULL,
    sku_id INT NOT NULL,
    shipped_qty INT NOT NULL,
    FOREIGN KEY (shipment_id) REFERENCES outbound_shipments(shipment_id) ON DELETE CASCADE,
    FOREIGN KEY (sku_id) REFERENCES skus(sku_id)
);

CREATE TABLE inventory_balances (
    warehouse_id INT NOT NULL,
    location_id INT NOT NULL,
    sku_id INT NOT NULL,
    on_hand_qty INT NOT NULL DEFAULT 0,
    allocated_qty INT NOT NULL DEFAULT 0,
    PRIMARY KEY (warehouse_id, location_id, sku_id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE,
    FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE CASCADE,
    FOREIGN KEY (sku_id) REFERENCES skus(sku_id) ON DELETE CASCADE
);

CREATE TABLE inventory_transactions (
    txn_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    txn_ts DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    warehouse_id INT NOT NULL,
    location_id INT NOT NULL,
    sku_id INT NOT NULL,
    txn_type ENUM('RECEIPT', 'PICK', 'ADJUSTMENT', 'TRANSFER_IN', 'TRANSFER_OUT') NOT NULL,
    qty INT NOT NULL,
    reference_type VARCHAR(30),
    reference_id INT,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    FOREIGN KEY (location_id) REFERENCES locations(location_id),
    FOREIGN KEY (sku_id) REFERENCES skus(sku_id)
);

CREATE INDEX idx_locations_warehouse_type ON locations (warehouse_id, location_type);
CREATE INDEX idx_skus_category ON skus (category);
CREATE INDEX idx_po_supplier_status ON purchase_orders (supplier_id, status);
CREATE INDEX idx_po_lines_po_sku ON purchase_order_lines (po_id, sku_id);
CREATE INDEX idx_receipts_po_wh ON inbound_receipts (po_id, warehouse_id);
CREATE INDEX idx_so_customer_status ON sales_orders (customer_id, status);
CREATE INDEX idx_shipments_so_wh_status ON outbound_shipments (so_id, warehouse_id, delivery_status);
CREATE INDEX idx_ship_lines_shipment_sku ON outbound_shipment_lines (shipment_id, sku_id);
CREATE INDEX idx_inv_bal_wh_sku ON inventory_balances (warehouse_id, sku_id);
CREATE INDEX idx_inv_txn_wh_sku_ts ON inventory_transactions (warehouse_id, sku_id, txn_ts);

INSERT INTO suppliers (supplier_name, country, lead_time_days, incoterm, payment_terms) VALUES
('VietStitch Manufacturing', 'Vietnam', 28, 'FOB', 'Net 30'),
('Guangzhou Knit Co.', 'China', 21, 'FOB', 'Net 45'),
('Anatolia Denim Works', 'Turkey', 35, 'CIF', 'Net 30');

INSERT INTO warehouses (warehouse_code, warehouse_name, country, city, timezone) VALUES
('LAX1', 'Los Angeles Distribution Center', 'USA', 'Los Angeles', 'America/Los_Angeles'),
('RTM1', 'Rotterdam EU Hub', 'Netherlands', 'Rotterdam', 'Europe/Amsterdam');

INSERT INTO locations (warehouse_id, location_code, location_type) VALUES
(1, 'LAX1-REC', 'RECEIVING'),
(1, 'LAX1-A01', 'STORAGE'),
(1, 'LAX1-P01', 'PICKING'),
(1, 'LAX1-SHP', 'SHIPPING'),
(2, 'RTM1-REC', 'RECEIVING'),
(2, 'RTM1-A01', 'STORAGE'),
(2, 'RTM1-P01', 'PICKING'),
(2, 'RTM1-SHP', 'SHIPPING');

INSERT INTO skus (
    sku_code, product_name, brand, category, size, color, material, season,
    unit_cost, unit_price, reorder_point_qty
) VALUES
('TSH-OC-WHT-L', 'Organic Cotton T-Shirt', 'Everday Basics', 'T-Shirt', 'L', 'White', 'Organic Cotton', 'SS', 6.50, 24.00, 120),
('TSH-OC-BLK-M', 'Organic Cotton T-Shirt', 'Everday Basics', 'T-Shirt', 'M', 'Black', 'Organic Cotton', 'SS', 6.50, 24.00, 120),
('JKT-RP-NVY-M', 'Recycled Poly Jacket', 'North Harbor', 'Jacket', 'M', 'Navy', 'Recycled Polyester', 'FW', 24.00, 89.00, 60),
('JKT-RP-BLK-L', 'Recycled Poly Jacket', 'North Harbor', 'Jacket', 'L', 'Black', 'Recycled Polyester', 'FW', 24.00, 89.00, 60),
('JNS-DN-IND-32', 'Denim Jeans Classic', 'Anatolia', 'Jeans', '32', 'Indigo', 'Cotton Blend', 'All', 18.00, 64.00, 80),
('PNT-HMP-KHK-34', 'Hemp Cargo Pants', 'Field & Loom', 'Pants', '34', 'Khaki', 'Hemp/Cotton', 'SS', 16.00, 74.00, 70),
('SCK-BMB-WHT-3P', 'Bamboo Fiber Socks (3 Pack)', 'SoftStep', 'Socks', 'One Size', 'White', 'Bamboo Viscose', 'All', 3.20, 12.00, 200),
('HOD-FLC-GRY-M', 'Fleece Hoodie', 'North Harbor', 'Hoodie', 'M', 'Grey', 'Cotton/Poly Fleece', 'FW', 14.00, 52.00, 90);

INSERT INTO customers (customer_name, channel, country, city) VALUES
('Sunset Retail Group', 'Retail', 'USA', 'Los Angeles'),
('EU Style Outlet', 'Wholesale', 'Netherlands', 'Amsterdam'),
('MarketHub Online', 'Marketplace', 'USA', 'San Francisco');

INSERT INTO purchase_orders (supplier_id, order_date, expected_arrival_date, status, currency) VALUES
(1, '2024-01-05', '2024-02-02', 'Closed', 'USD'),
(2, '2024-02-10', '2024-03-02', 'Closed', 'USD'),
(3, '2024-03-01', '2024-04-05', 'In Transit', 'EUR');

INSERT INTO purchase_order_lines (po_id, sku_id, ordered_qty, unit_cost) VALUES
(1, 1, 800, 6.50),
(1, 2, 700, 6.50),
(1, 7, 1200, 3.20),
(2, 3, 250, 24.00),
(2, 4, 220, 24.00),
(2, 8, 350, 14.00),
(3, 5, 500, 18.00),
(3, 6, 420, 16.00);

INSERT INTO inbound_receipts (po_id, warehouse_id, receipt_date, status) VALUES
(1, 1, '2024-02-03', 'Completed'),
(2, 1, '2024-03-01', 'Completed');

INSERT INTO inbound_receipt_lines (receipt_id, sku_id, received_qty, damaged_qty) VALUES
(1, 1, 790, 10),
(1, 2, 690, 10),
(1, 7, 1195, 5),
(2, 3, 248, 2),
(2, 4, 220, 0),
(2, 8, 345, 5);

INSERT INTO sales_orders (customer_id, order_date, promised_ship_date, status) VALUES
(1, '2024-03-10', '2024-03-13', 'Delivered'),
(2, '2024-03-18', '2024-03-22', 'Delivered'),
(3, '2024-03-25', '2024-03-27', 'Shipped'),
(1, '2024-04-02', '2024-04-05', 'Allocated');

INSERT INTO sales_order_lines (so_id, sku_id, ordered_qty, unit_price) VALUES
(1, 1, 120, 24.00),
(1, 7, 300, 12.00),
(2, 3, 40, 89.00),
(2, 8, 70, 52.00),
(3, 2, 90, 24.00),
(3, 4, 25, 89.00),
(4, 1, 180, 24.00),
(4, 5, 60, 64.00);

INSERT INTO outbound_shipments (so_id, warehouse_id, carrier, tracking_number, ship_date, delivery_date, delivery_status) VALUES
(1, 1, 'FedEx', 'FX-LAX-10001', '2024-03-12', '2024-03-14', 'Delivered'),
(2, 1, 'DHL', 'DHL-LAX-10002', '2024-03-21', '2024-03-25', 'Delivered'),
(3, 1, 'UPS', 'UPS-LAX-10003', '2024-03-26', NULL, 'In Transit');

INSERT INTO outbound_shipment_lines (shipment_id, sku_id, shipped_qty) VALUES
(1, 1, 120),
(1, 7, 300),
(2, 3, 40),
(2, 8, 70),
(3, 2, 90),
(3, 4, 25);

INSERT INTO inventory_balances (warehouse_id, location_id, sku_id, on_hand_qty, allocated_qty) VALUES
(1, 2, 1, 470, 180),
(1, 2, 2, 600, 90),
(1, 2, 3, 208, 0),
(1, 2, 4, 195, 25),
(1, 2, 7, 895, 0),
(1, 2, 8, 275, 0),
(2, 6, 1, 0, 0),
(2, 6, 5, 0, 0),
(2, 6, 6, 0, 0);

INSERT INTO inventory_transactions (txn_ts, warehouse_id, location_id, sku_id, txn_type, qty, reference_type, reference_id) VALUES
('2024-02-03 09:10:00', 1, 1, 1, 'RECEIPT', 790, 'RECEIPT', 1),
('2024-02-03 09:10:00', 1, 1, 2, 'RECEIPT', 690, 'RECEIPT', 1),
('2024-02-03 09:10:00', 1, 1, 7, 'RECEIPT', 1195, 'RECEIPT', 1),
('2024-03-01 10:05:00', 1, 1, 3, 'RECEIPT', 248, 'RECEIPT', 2),
('2024-03-01 10:05:00', 1, 1, 4, 'RECEIPT', 220, 'RECEIPT', 2),
('2024-03-01 10:05:00', 1, 1, 8, 'RECEIPT', 345, 'RECEIPT', 2),
('2024-03-12 13:20:00', 1, 3, 1, 'PICK', -120, 'SHIPMENT', 1),
('2024-03-12 13:20:00', 1, 3, 7, 'PICK', -300, 'SHIPMENT', 1),
('2024-03-21 15:40:00', 1, 3, 3, 'PICK', -40, 'SHIPMENT', 2),
('2024-03-21 15:40:00', 1, 3, 8, 'PICK', -70, 'SHIPMENT', 2),
('2024-03-26 11:15:00', 1, 3, 2, 'PICK', -90, 'SHIPMENT', 3),
('2024-03-26 11:15:00', 1, 3, 4, 'PICK', -25, 'SHIPMENT', 3);

WITH Demand30D AS (
    SELECT
        s.warehouse_id,
        osl.sku_id,
        SUM(osl.shipped_qty) AS shipped_qty_30d
    FROM outbound_shipments s
    JOIN outbound_shipment_lines osl ON s.shipment_id = osl.shipment_id
    WHERE s.ship_date >= (CURRENT_DATE - INTERVAL 30 DAY)
    GROUP BY s.warehouse_id, osl.sku_id
),
InventorySnapshot AS (
    SELECT
        ib.warehouse_id,
        ib.sku_id,
        SUM(ib.on_hand_qty) AS on_hand_qty,
        SUM(ib.allocated_qty) AS allocated_qty
    FROM inventory_balances ib
    GROUP BY ib.warehouse_id, ib.sku_id
)
SELECT
    w.warehouse_code,
    k.sku_code,
    k.product_name,
    (i.on_hand_qty - i.allocated_qty) AS available_qty,
    k.reorder_point_qty,
    COALESCE(d.shipped_qty_30d, 0) AS shipped_qty_30d,
    ROUND((i.on_hand_qty - i.allocated_qty) / NULLIF(COALESCE(d.shipped_qty_30d, 0) / 30.0, 0), 1) AS days_of_cover
FROM InventorySnapshot i
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
JOIN skus k ON i.sku_id = k.sku_id
LEFT JOIN Demand30D d ON d.warehouse_id = i.warehouse_id AND d.sku_id = i.sku_id
WHERE (i.on_hand_qty - i.allocated_qty) < k.reorder_point_qty
ORDER BY w.warehouse_code, days_of_cover;

SELECT
    s.supplier_name,
    COUNT(DISTINCT po.po_id) AS po_count,
    ROUND(AVG(DATEDIFF(r.receipt_date, po.order_date)), 1) AS avg_actual_lead_time_days,
    ROUND(AVG(DATEDIFF(po.expected_arrival_date, po.order_date)), 1) AS avg_expected_lead_time_days,
    ROUND(100 * AVG(CASE WHEN r.receipt_date <= po.expected_arrival_date THEN 1 ELSE 0 END), 1) AS on_time_receipt_pct
FROM suppliers s
JOIN purchase_orders po ON s.supplier_id = po.supplier_id
LEFT JOIN inbound_receipts r ON po.po_id = r.po_id
WHERE po.status IN ('Closed', 'Partially Received', 'In Transit')
GROUP BY s.supplier_name
ORDER BY on_time_receipt_pct DESC, avg_actual_lead_time_days ASC;

SELECT
    so.so_id,
    c.customer_name,
    c.channel,
    so.order_date,
    so.status AS order_status,
    sh.carrier,
    sh.tracking_number,
    sh.delivery_status,
    SUM(sl.ordered_qty) AS ordered_units,
    COALESCE(SUM(osl.shipped_qty), 0) AS shipped_units
FROM sales_orders so
JOIN customers c ON so.customer_id = c.customer_id
JOIN sales_order_lines sl ON so.so_id = sl.so_id
LEFT JOIN outbound_shipments sh ON so.so_id = sh.so_id
LEFT JOIN outbound_shipment_lines osl
    ON sh.shipment_id = osl.shipment_id
    AND sl.sku_id = osl.sku_id
GROUP BY
    so.so_id, c.customer_name, c.channel, so.order_date, so.status,
    sh.carrier, sh.tracking_number, sh.delivery_status
ORDER BY so.order_date DESC
LIMIT 10;
