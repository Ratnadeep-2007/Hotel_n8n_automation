CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

DROP TABLE IF EXISTS errors_log CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS reservations CASCADE;
DROP TABLE IF EXISTS menu_catalog CASCADE;

CREATE TABLE reservations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reservation_id TEXT UNIQUE NOT NULL,
    source TEXT DEFAULT 'WhatsApp AI',
    channel TEXT DEFAULT 'whatsapp',
    customer_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    reservation_date DATE NOT NULL,
    time_slot TEXT NOT NULL,
    party_size INT NOT NULL DEFAULT 2,
    table_preference TEXT DEFAULT 'Standard',
    special_requests TEXT,
    status TEXT DEFAULT 'Confirmed',
    message TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id TEXT UNIQUE NOT NULL,
    source TEXT DEFAULT 'WhatsApp AI',
    channel TEXT DEFAULT 'whatsapp',
    customer_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    order_type TEXT DEFAULT 'Takeaway',
    table_number TEXT,
    items_ordered TEXT NOT NULL,
    total_amount NUMERIC NOT NULL DEFAULT 0,
    special_requests TEXT,
    status TEXT DEFAULT 'Received',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE menu_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category TEXT NOT NULL,
    item_name TEXT UNIQUE NOT NULL,
    description TEXT,
    price NUMERIC NOT NULL DEFAULT 0,
    dietary TEXT DEFAULT 'Veg',
    is_available BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE errors_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    channel TEXT DEFAULT 'unknown',
    phone TEXT DEFAULT 'unknown',
    error_message TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_res_phone ON reservations(phone);
CREATE INDEX idx_res_date ON reservations(reservation_date);
CREATE INDEX idx_ord_phone ON orders(phone);
CREATE INDEX idx_menu_cat ON menu_catalog(category);
CREATE INDEX idx_menu_avail ON menu_catalog(is_available);

ALTER TABLE menu_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE errors_log ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public can view menu" ON menu_catalog FOR SELECT USING (is_available = TRUE);
CREATE POLICY "Service role full menu" ON menu_catalog FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "Service role full reservations" ON reservations FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "Service role full orders" ON orders FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "Service role full errors" ON errors_log FOR ALL TO service_role USING (true) WITH CHECK (true);

INSERT INTO menu_catalog (category, item_name, description, price, dietary, is_available, notes) VALUES
('Starters', 'Paneer Tikka', 'Marinated cottage cheese cubes grilled in tandoor', 320, 'Veg', TRUE, 'Served with mint chutney'),
('Starters', 'Crispy Corn', 'Crispy fried sweet corn tossed with bell peppers and pepper', 280, 'Veg', TRUE, 'Mild spicy'),
('Starters', 'Chicken Seekh Kebab', 'Minced spiced chicken skewers char-grilled', 390, 'Non-Veg', TRUE, 'Chef Special'),
('Starters', 'Amritsari Fish Fry', 'Crispy battered fish fillets with carom seeds', 440, 'Non-Veg', TRUE, 'Spiced tartar'),
('Main Course', 'Butter Chicken', 'Tender chicken simmered in rich creamy tomato butter gravy', 480, 'Non-Veg', TRUE, 'Signature Dish'),
('Main Course', 'Mutton Rogan Josh', 'Slow-cooked tender mutton in aromatic whole spices', 560, 'Non-Veg', TRUE, 'Medium Spicy'),
('Main Course', 'Paneer Butter Masala', 'Fresh paneer cubes in creamy cashew tomato gravy', 380, 'Veg', TRUE, 'House Specialty'),
('Main Course', 'Dal Makhani', 'Slow cooked black lentils with fresh churned butter and cream', 340, 'Veg', TRUE, 'Slow-cooked'),
('Main Course', 'Kadhai Paneer', 'Paneer cooked with bell peppers, onions and crushed spices', 360, 'Veg', TRUE, 'Spicy'),
('Breads', 'Butter Naan', 'Leavened flatbread brushed with fresh butter', 60, 'Veg', TRUE, 'Fresh from tandoor'),
('Breads', 'Garlic Naan', 'Leavened flatbread topped with minced garlic and cilantro', 80, 'Veg', TRUE, 'Crispy'),
('Breads', 'Tandoori Roti', 'Whole wheat flatbread baked in traditional tandoor', 40, 'Veg', TRUE, 'Plain or butter'),
('Breads', 'Laccha Paratha', 'Multi-layered flaky whole wheat bread', 70, 'Veg', TRUE, 'Crispy layered'),
('Rice & Biryani', 'Chicken Dum Biryani', 'Fragrant basmati rice layered with spiced chicken and saffron', 450, 'Non-Veg', TRUE, 'Served with Raita'),
('Rice & Biryani', 'Veg Dum Biryani', 'Fresh vegetables and basmati rice slow-cooked in sealed pot', 360, 'Veg', TRUE, 'Served with Raita'),
('Rice & Biryani', 'Jeera Rice', 'Basmati rice tempered with roasted cumin seeds and ghee', 220, 'Veg', TRUE, 'Light and fluffy'),
('Beverages', 'Mango Lassi', 'Thick sweet yogurt drink blended with mango pulp', 140, 'Veg', TRUE, 'Chilled'),
('Beverages', 'Masala Lemonade', 'Fresh lemon juice with mint and roasted cumin soda', 110, 'Veg', TRUE, 'Refreshing'),
('Beverages', 'Cold Coffee', 'Brewed espresso blended with milk and vanilla ice cream', 180, 'Veg', TRUE, 'Cold brew'),
('Desserts', 'Gulab Jamun (2 pcs)', 'Warm milk dumplings soaked in cardamom sugar syrup', 120, 'Veg', TRUE, 'Warm'),
('Desserts', 'Rasmalai (2 pcs)', 'Soft cottage cheese discs in saffron pistachio milk', 150, 'Veg', TRUE, 'Chilled'),
('Policy', 'Operating Hours', 'Open daily for Lunch 11:00 AM - 3:30 PM and Dinner 7:00 PM - 11:00 PM', 0, 'General', TRUE, 'Last order 10:30 PM'),
('Policy', 'Reservation Policy', 'Tables are held for up to 15 minutes past reserved time', 0, 'General', TRUE, 'Max party 25'),
('Policy', 'Parking Info', 'Valet parking available for all dining guests', 0, 'General', TRUE, 'Complimentary');
