# 🍽️ DineFlow Restaurant AI Automation — Supabase + Google Sheet 2-Way Sync Guide

An enterprise-grade **Restaurant Conversational AI, Table Reservation & Food Ordering System** built on **n8n**, featuring **Two-Way Synchronization** between **Supabase (PostgreSQL)** as the fast transactional database and **Google Sheets** as the live staff management spreadsheet.

---

## 🏗️ Two-Way Synchronization Architecture

```mermaid
flowchart TD
    subgraph Flow1 ["1️⃣ Guest Booking / Lead Flow (AI ➔ Supabase ➔ Sheet)"]
        W["🌐 Website Lead"]
        O["🛍️ Food Order Lead"]
        WA["💬 WhatsApp Guest"]
        V["📞 Voice AI Caller"]
        
        W & O & WA & V --> n8n["⚡ n8n Workflow Engine"]
        n8n -->|1. Fast Insert <30ms| Supa[("🐘 Supabase DB
        (reservations / orders)")]
        Supa -->|2. Async Sync| n8n_sync["⚡ n8n Sync Node"]
        n8n_sync -->|3. Append/Upsert Row| GS[("📊 Google Sheets
        (Staff View)")]
        n8n -->|4. Instant WhatsApp/Email| Guest["📱 Guest Confirmation"]
    end

    subgraph Flow2 ["2️⃣ Staff Management Flow (Sheet ➔ Supabase)"]
        Staff["👨‍🍳 Staff updates Status or Menu Price"] -->|Edits Cell in Sheet| GS
        GS -->|5. Google Apps Script onEdit| SyncWH["⚡ POST /restaurant/sheet-sync"]
        SyncWH -->|6. SQL Upsert| Supa
    end
```

---

## 🐘 Step 1: Create Supabase Tables

Open your **Supabase Dashboard** ➔ Go to **SQL Editor** ➔ Paste and run the following script:

```sql
-- 1. Table Reservations
CREATE TABLE IF NOT EXISTS reservations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reservation_id TEXT UNIQUE NOT NULL,
    source TEXT DEFAULT 'WhatsApp AI',
    channel TEXT DEFAULT 'whatsapp',
    customer_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    reservation_date DATE NOT NULL,
    time_slot TEXT NOT NULL,
    party_size INTEGER NOT NULL DEFAULT 2,
    table_preference TEXT DEFAULT 'Standard',
    special_requests TEXT,
    status TEXT DEFAULT 'Confirmed',
    message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Food Orders
CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id TEXT UNIQUE NOT NULL,
    source TEXT DEFAULT 'WhatsApp AI',
    channel TEXT DEFAULT 'whatsapp',
    customer_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    order_type TEXT DEFAULT 'Takeaway', -- Dine-In, Takeaway, Delivery
    table_number TEXT,
    items_ordered TEXT NOT NULL,
    total_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    special_requests TEXT,
    status TEXT DEFAULT 'Received', -- Received, In-Kitchen, Ready, Completed, Cancelled
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Menu Catalog
CREATE TABLE IF NOT EXISTS menu_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category TEXT NOT NULL, -- Starters, Main Course, Breads, Beverages, Dessert
    item_name TEXT UNIQUE NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL,
    dietary TEXT DEFAULT 'Veg', -- Veg, Non-Veg, Vegan, Jain
    is_available BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Initial Menu Seed
INSERT INTO menu_catalog (category, item_name, description, price, dietary, is_available, notes)
VALUES
('Starters', 'Paneer Tikka', 'Marinated cottage cheese cubes grilled in tandoor', 320.00, 'Veg', TRUE, 'Served with mint chutney'),
('Starters', 'Chicken Seekh Kebab', 'Minced spiced chicken skewers char-grilled', 390.00, 'Non-Veg', TRUE, 'Chef Special'),
('Main Course', 'Butter Chicken', 'Tender chicken simmered in rich creamy tomato gravy', 480.00, 'Non-Veg', TRUE, 'Best paired with Garlic Naan'),
('Main Course', 'Dal Makhani', 'Slow cooked black lentils with cream and butter', 340.00, 'Veg', TRUE, 'House Specialty'),
('Breads', 'Butter Naan', 'Leavened flatbread brushed with fresh butter', 60.00, 'Veg', TRUE, 'Fresh from Tandoor'),
('Breads', 'Garlic Naan', 'Naan topped with minced garlic and coriander', 80.00, 'Veg', TRUE, 'Crispy and fragrant'),
('Beverages', 'Mango Lassi', 'Thick sweet yogurt shake infused with mango pulp', 140.00, 'Veg', TRUE, 'Chilled'),
('Dessert', 'Gulab Jamun (2 pcs)', 'Warm milk dumplings soaked in cardamom sugar syrup', 120.00, 'Veg', TRUE, 'Served hot')
ON CONFLICT (item_name) DO NOTHING;
```

---

## 📊 Step 2: Set Up Google Spreadsheet Database

1. Open [sheets.new](https://sheets.new).
2. Name it **`Restaurant Bookings & Menu`**.
3. Create **4 tabs** with row-1 headers:

#### 📄 Tab 1: `Reservations`
```text
reservation_id, source, channel, customer_name, phone, email, reservation_date, time_slot, party_size, table_preference, special_requests, status, message, created_at
```

#### 📄 Tab 2: `Orders`
```text
order_id, source, channel, customer_name, phone, email, order_type, table_number, items_ordered, total_amount, special_requests, status, created_at
```

#### 📄 Tab 3: `Menu_Catalog`
```text
category, item_name, description, price, dietary, is_available, notes
```
*(Copy the same 8 sample dishes from the SQL seed above into this sheet)*

#### 📄 Tab 4: `Errors`
```text
timestamp, channel, phone, error_message
```

---

## ⚡ Step 3: Add Google Apps Script (Sheet ➔ Supabase Sync)

To automatically update Supabase whenever staff edits a cell in Google Sheets:

1. Inside your Google Sheet, click **Extensions** ➜ **Apps Script**.
2. Replace all code with this script:

```javascript
function onEdit(e) {
  var sheet = e.source.getActiveSheet();
  var sheetName = sheet.getName();
  var row = e.range.getRow();
  
  // Ignore header row (Row 1)
  if (row <= 1) return;
  
  // Get row values and headers
  var rowData = sheet.getRange(row, 1, 1, sheet.getLastColumn()).getValues()[0];
  var headers = sheet.getRange(1, 1, 1, sheet.getLastColumn()).getValues()[0];
  
  var payload = {
    sheet_name: sheetName,
    row_number: row,
    data: {}
  };
  
  for (var i = 0; i < headers.length; i++) {
    payload.data[headers[i]] = rowData[i];
  }
  
  // Webhook URL of your n8n engine
  var webhookUrl = "http://localhost:5678/webhook/restaurant/sheet-sync";
  
  try {
    UrlFetchApp.fetch(webhookUrl, {
      method: "post",
      contentType: "application/json",
      payload: JSON.stringify(payload),
      muteHttpExceptions: true
    });
  } catch (err) {
    Logger.log("Sync Error: " + err);
  }
}
```

3. Click **Save** (💾).

---

## 🔑 Step 4: Configure n8n Credentials

In your n8n dashboard (**Settings > Credentials**):
1. **Supabase API**:
   * **Host URL**: Your Supabase project URL (e.g. `https://xyz.supabase.co`)
   * **Service Role Secret / API Key**: From your Supabase Project Settings ➜ API ➜ `service_role` secret.
2. **Google Sheets OAuth2 API**: Connect your Google account.
3. **Gmail OAuth2**: Connect your Gmail account for customer confirmations.
4. **Groq API**: Add your free Groq API key (`llama-3.3-70b-versatile`).

---

## 📥 Step 5: Import & Activate Workflow in n8n

1. Open **`http://localhost:5678`**.
2. Click **Add Workflow** ➜ **...** (top-right) ➜ **Import from File**.
3. Select:
   ```text
   Restaurant Management - Unified Leads, AI Chat + Voice Booking, Confirmations.json
   ```
4. Configure credentials on the Supabase & Google Sheet nodes.
5. Set toggle to **Published / Active**.

---

## 🧪 Step 6: Test & Verify 2-Way Sync

### 1. Test Inbound Reservation (AI/Web ➔ Supabase ➔ Google Sheets):
```powershell
Invoke-RestMethod -Uri "http://localhost:5678/webhook/restaurant/reservation-lead" -Method Post -ContentType "application/json" -Body '{"name":"Aarav Sharma","phone":"+919876543210","email":"aarav@example.com","date":"2026-09-02","time":"20:00","party_size":"4","table_preference":"Outdoor Patio"}'
```
* **Verify:** Check your Supabase `reservations` table and Google Sheet `Reservations` tab—both will have the new row!

### 2. Test Staff Edit Sync (Google Sheets ➔ Supabase):
* In your Google Sheet, change the `price` of `Butter Chicken` from `480` to `520`.
* **Verify:** Check Supabase `menu_catalog` table—the price updates to `520.00` in real time!
