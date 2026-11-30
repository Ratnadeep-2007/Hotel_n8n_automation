-- ====================================================================
-- PART 1: CREATE TABLES & RLS (Run in Supabase SQL Editor)
-- ====================================================================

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
