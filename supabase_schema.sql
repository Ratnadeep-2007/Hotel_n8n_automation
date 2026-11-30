-- ====================================================================
-- 🍽️ DINEFLOW RESTAURANT AI — CLEAN SUPABASE SQL SCHEMA (RUN ONCE)
-- ====================================================================

-- 1. Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Drop existing tables if re-creating (clean slate)
DROP TABLE IF EXISTS errors_log CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS reservations CASCADE;
DROP TABLE IF EXISTS menu_catalog CASCADE;

-- 3. Create Reservations Table
CREATE TABLE reservations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reservation_id VARCHAR(100) NOT NULL,
    source VARCHAR(100) DEFAULT 'WhatsApp AI',
    channel VARCHAR(50) DEFAULT 'whatsapp',
    customer_name VARCHAR(255) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    email VARCHAR(255),
    reservation_date DATE NOT NULL,
    time_slot VARCHAR(50) NOT NULL,
    party_size INTEGER NOT NULL DEFAULT 2,
    table_preference VARCHAR(100) DEFAULT 'Standard',
    special_requests TEXT,
    status VARCHAR(50) DEFAULT 'Confirmed',
    message TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_reservation_id UNIQUE (reservation_id)
);

-- 4. Create Orders Table
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id VARCHAR(100) NOT NULL,
    source VARCHAR(100) DEFAULT 'WhatsApp AI',
    channel VARCHAR(50) DEFAULT 'whatsapp',
    customer_name VARCHAR(255) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    email VARCHAR(255),
    order_type VARCHAR(50) DEFAULT 'Takeaway',
    table_number VARCHAR(50),
    items_ordered TEXT NOT NULL,
    total_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    special_requests TEXT,
    status VARCHAR(50) DEFAULT 'Received',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_order_id UNIQUE (order_id)
);

-- 5. Create Menu Catalog Table
CREATE TABLE menu_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category VARCHAR(100) NOT NULL,
    item_name VARCHAR(255) NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    dietary VARCHAR(50) DEFAULT 'Veg',
    is_available BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_menu_item_name UNIQUE (item_name)
);

-- 6. Create Error Logs Table
CREATE TABLE errors_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    channel VARCHAR(50) DEFAULT 'unknown',
    phone VARCHAR(50) DEFAULT 'unknown',
    error_message TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Create Fast Indexes
CREATE INDEX idx_reservations_phone ON reservations(phone);
CREATE INDEX idx_reservations_date ON reservations(reservation_date);
CREATE INDEX idx_orders_phone ON orders(phone);
CREATE INDEX idx_menu_category ON menu_catalog(category);
CREATE INDEX idx_menu_available ON menu_catalog(is_available);

-- 8. Enable Row Level Security (RLS)
ALTER TABLE menu_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE errors_log ENABLE ROW LEVEL SECURITY;

-- 9. Add RLS Policies
CREATE POLICY "Public can view available menu"
ON menu_catalog FOR SELECT
USING (is_available = TRUE);

CREATE POLICY "Service role full access to menu"
ON menu_catalog FOR ALL
TO service_role
USING (true)
WITH CHECK (true);

CREATE POLICY "Service role full access to reservations"
ON reservations FOR ALL
TO service_role
USING (true)
WITH CHECK (true);

CREATE POLICY "Service role full access to orders"
ON orders FOR ALL
TO service_role
USING (true)
WITH CHECK (true);

CREATE POLICY "Service role full access to errors"
ON errors_log FOR ALL
TO service_role
USING (true)
WITH CHECK (true);

-- 10. Insert Clean Single-Line Menu Items & Policies
INSERT INTO menu_catalog (category, item_name, description, price, dietary, is_available, notes) VALUES
('Starters', 'Paneer Tikka', 'Marinated cottage cheese cubes grilled in tandoor', 320.00, 'Veg', TRUE, 'Served with mint chutney'),
('Starters', 'Crispy Corn', 'Crispy fried sweet corn tossed with bell peppers and pepper', 280.00, 'Veg', TRUE, 'Mild spicy, crowd favorite'),
('Starters', 'Chicken Seekh Kebab', 'Minced spiced chicken skewers char-grilled', 390.00, 'Non-Veg', TRUE, 'Chef Special'),
('Starters', 'Amritsari Fish Fry', 'Crispy battered fish fillets with carom seeds', 440.00, 'Non-Veg', TRUE, 'Served with spiced tartar'),
('Main Course', 'Butter Chicken', 'Tender chicken simmered in rich creamy tomato butter gravy', 480.00, 'Non-Veg', TRUE, 'Signature Dish - Best with Garlic Naan'),
('Main Course', 'Mutton Rogan Josh', 'Slow-cooked tender mutton in aromatic whole spices', 560.00, 'Non-Veg', TRUE, 'Medium Spicy'),
('Main Course', 'Paneer Butter Masala', 'Fresh paneer cubes in creamy cashew tomato gravy', 380.00, 'Veg', TRUE, 'House Specialty'),
('Main Course', 'Dal Makhani', 'Slow cooked black lentils with fresh churned butter and cream', 340.00, 'Veg', TRUE, 'Slow-cooked for 18 hours'),
('Main Course', 'Kadhai Paneer', 'Paneer cooked with bell peppers, onions and crushed spices', 360.00, 'Veg', TRUE, 'Spicy and flavorful'),
('Breads', 'Butter Naan', 'Leavened flatbread brushed with fresh butter', 60.00, 'Veg', TRUE, 'Fresh from tandoor'),
('Breads', 'Garlic Naan', 'Leavened flatbread topped with minced garlic and cilantro', 80.00, 'Veg', TRUE, 'Crispy and fragrant'),
('Breads', 'Tandoori Roti', 'Whole wheat flatbread baked in traditional tandoor', 40.00, 'Veg', TRUE, 'Can be served without butter'),
('Breads', 'Laccha Paratha', 'Multi-layered flaky whole wheat bread', 70.00, 'Veg', TRUE, 'Crispy layered'),
('Rice & Biryani', 'Chicken Dum Biryani', 'Fragrant basmati rice layered with spiced chicken and saffron', 450.00, 'Non-Veg', TRUE, 'Served with Raita'),
('Rice & Biryani', 'Veg Dum Biryani', 'Fresh vegetables and basmati rice slow-cooked in sealed pot', 360.00, 'Veg', TRUE, 'Served with Burani Raita'),
('Rice & Biryani', 'Jeera Rice', 'Basmati rice tempered with roasted cumin seeds and ghee', 220.00, 'Veg', TRUE, 'Light and fluffy'),
('Beverages', 'Mango Lassi', 'Thick sweet yogurt drink blended with mango pulp', 140.00, 'Veg', TRUE, 'Chilled and creamy'),
('Beverages', 'Masala Lemonade', 'Fresh lemon juice with mint and roasted cumin soda', 110.00, 'Veg', TRUE, 'Refreshing'),
('Beverages', 'Cold Coffee', 'Brewed espresso blended with milk and vanilla ice cream', 180.00, 'Veg', TRUE, 'Served cold'),
('Desserts', 'Gulab Jamun (2 pcs)', 'Warm milk dumplings soaked in cardamom sugar syrup', 120.00, 'Veg', TRUE, 'Served warm'),
('Desserts', 'Rasmalai (2 pcs)', 'Soft cottage cheese discs in saffron pistachio milk', 150.00, 'Veg', TRUE, 'Served chilled'),
('Policy', 'Operating Hours', 'Open daily for Lunch (11:00 AM - 3:30 PM) and Dinner (7:00 PM - 11:00 PM)', 0.00, 'General', TRUE, 'Kitchen takes last order at 10:30 PM'),
('Policy', 'Reservation Policy', 'Tables are held for up to 15 minutes past reserved time. Max party size 25', 0.00, 'General', TRUE, 'Advance booking recommended on weekends'),
('Policy', 'Parking Info', 'Valet parking available for all dining guests', 0.00, 'General', TRUE, 'Complimentary');
