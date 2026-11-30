# 🏛️ DineFlow AI — WhatsApp Message Flow & Dashboard Architecture Reference

This document details the **WhatsApp Conversational State Machine**, **Message Sequence Flow**, and **Live Receptionist Dashboard Architecture** adopted from [`wp_automation`](file:///E:/webstack/trikaal/restao_n8n_baily_automation/wp_automation).

---

## 📱 1. WhatsApp Conversational State Machine Sequence

```mermaid
stateDiagram-v2
    [*] --> WELCOME: Inbound WhatsApp Message
    
    state WELCOME {
        [*] --> GREETING
        GREETING --> OPTION_1: "1" or "Dine In"
        GREETING --> OPTION_2: "2" or "Takeaway"
        GREETING --> OPTION_3: "3" or "Delivery"
        GREETING --> OPTION_4: "4" or "Browse Menu"
    }

    OPTION_1 --> DINE_IN_CHOICE
    state DINE_IN_CHOICE {
        [*] --> CHOOSE_ACTION
        CHOOSE_ACTION --> RESERVE_PARTY_SIZE: "1" (Reserve for Later)
        CHOOSE_ACTION --> ORDERING: "2" (Order Now at Table)
    }

    RESERVE_PARTY_SIZE --> RESERVE_DATE_TIME: Valid Party Size (1–20)
    RESERVE_DATE_TIME --> VALIDATE_PROPOSAL: Date & Time Extracted
    
    state VALIDATE_PROPOSAL {
        [*] --> CHECK_HOURS: Operating Hours (11 AM - 11 PM)
        CHECK_HOURS --> CHECK_CAPACITY: Table Availability
    }

    VALIDATE_PROPOSAL --> RESERVATION_CONFIRMED: Valid & Confirmed by Guest
    
    OPTION_2 --> ORDERING
    OPTION_3 --> DELIVERY_ADDRESS --> ORDERING
    OPTION_4 --> ORDERING

    state ORDERING {
        [*] --> CART_BUILDING: Item Match against menu_catalog
        CART_BUILDING --> CART_SUMMARY: Price & Tax Calculation
        CART_SUMMARY --> ORDER_CONFIRMED: Explicit User Confirmation
    }

    RESERVATION_CONFIRMED --> SYNC_DATABASES: Save to Supabase & Sheet
    ORDER_CONFIRMED --> SYNC_DATABASES: Save to Supabase & Sheet
    SYNC_DATABASES --> SEND_RECEIPT: WhatsApp + Email Confirmation
    SEND_RECEIPT --> [*]
```

---

## 💬 2. WhatsApp Step-by-Step Message Scripts

### Sequence A: Initial Welcome Menu
```text
🤖 AI Host:
"Hello Aarav! Welcome to DineFlow Restaurant 🍽️
How can we assist you today?

1. 🍽️ Dine In (Reserve Table or Order at Table)
2. 🛍️ Takeaway (Order for Pickup)
3. 🛵 Home Delivery
4. 📖 Browse Food Menu & Prices

Reply with 1, 2, 3, or 4."
```

---

### Sequence B: Table Reservation Flow
```text
Guest: "1"

🤖 AI Host:
"Would you like to:
1. 📅 Reserve a table for later
2. 📱 Order now at your table"

Guest: "1"

🤖 AI Host:
"Great! How many guests will be joining us? (Please enter 1 to 20 guests)"

Guest: "4"

🤖 AI Host:
"Got it, table for 4! What date and time would you like to book? (e.g. 'Tonight at 8:00 PM' or 'Tomorrow at 1:30 PM')"

Guest: "Tonight at 8 PM, outdoor seating if available"

🤖 AI Host:
"Let me confirm your reservation details:
• Name: Aarav Sharma
• Date: Today (30 Aug 2026)
• Time: 8:00 PM
• Party Size: 4 Guests
• Seating: Outdoor Patio

Shall I confirm this reservation for you?"

Guest: "Yes, please confirm"

🤖 AI Host:
"🎉 Table Reservation Confirmed!
Booking ID: RES-20260830-4K9X2B

We have reserved an Outdoor Patio table for 4 guests tonight at 8:00 PM. Tables are held for 15 minutes. See you soon!"
```

---

### Sequence C: Food Ordering Flow (Live Menu Match)
```text
Guest: "I want to order 1 Butter Chicken, 2 Garlic Naan, and 1 Mango Lassi"

🤖 AI Host:
"Here is your order summary:
• 1x Butter Chicken (Rs 480)
• 2x Garlic Naan (Rs 160)
• 1x Mango Lassi (Rs 140)

Subtotal: Rs 780
GST & Taxes (5%): Rs 39
Grand Total: Rs 819

Would you like this as Takeaway or Home Delivery? Reply 'Confirm' to send your order to the kitchen."
```

---

## 🖥️ 3. Receptionist Dashboard Architecture (Adopted from `wp_automation`)

```mermaid
flowchart TD
    subgraph Header ["1. Live Micro-Metrics Bar"]
        M1["📈 Occupancy Rate: 72%"]
        M2["⏳ Waitlist: 3 Pending"]
        M3["👥 Total Guests: 48 Pax"]
    end

    subgraph FloorPlan ["2. Live Interactive Floor Plan (Visual Grid)"]
        T1["🟢 T-01 (4 Pax) - AVAILABLE"]
        T2["🔴 T-02 (2 Pax) - OCCUPIED: John (2)"]
        T3["🟡 T-03 (6 Pax) - RESERVED: 8:00 PM"]
        T4["🟢 T-04 (4 Pax) - AVAILABLE"]
        T5["🔴 T-05 (8 Pax) - OCCUPIED: Priya (7)"]
    end

    subgraph Queue ["3. Real-Time Reservation & Order Stream"]
        Q1["📱 WhatsApp: Table for 4 @ 8:00 PM [Seat] [Confirm] [Cancel]"]
        Q2["🛍️ Online Order: ORD-992 (₹819) [In Kitchen] [Ready]"]
    end

    subgraph WalkIn ["4. Smart AI Walk-In Recommendation"]
        W1["Staff inputs: '5 Guests' ➔ Algorithm suggests Table T-03 (6 Pax)"]
    end
```

---

## 🛡️ 4. Resilience & Operational Guardrails

| Guardrail | Implementation | Purpose |
| :--- | :--- | :--- |
| **`/botstart` & `/botoff` Toggle** | In-memory phone hash set | Allows staff to take over customer chats at any time. |
| **Idempotency Guard** | Database-backed message ID dedup | Prevents duplicate bookings if WhatsApp retries delivery. |
| **24-Hour Policy Window** | Redis / Session timestamp tracking | Prevents sending unauthorized outbound messages outside Meta's 24h window. |
| **Deterministic Validator** | Range & operating hours check | AI proposes, but SQL & code strictly validate hours (11:00 AM – 11:00 PM) before inserting. |
| **Supabase + Sheets Sync** | Asynchronous dual write | Guarantees instant sub-30ms AI responses while keeping staff spreadsheets updated. |
