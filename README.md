# 🏨 Azure Stay — Hotel Management & AI Automation Platform

An all-in-one hotel Property Management System (PMS) and multi-channel AI automation backend. It unifies front-desk operations, multi-channel lead ingestion (Website, MakeMyTrip/OTA), real-time AI guest interaction (WhatsApp Chatbot & Voice Booking Agent), Google Sheets as a live database, automated email confirmations via Gmail, and a standalone modern CRM web dashboard.

---

## 📑 Table of Contents

- [Overview & Architecture](#-overview--architecture)
- [Key Features](#-key-features)
- [Project File Structure](#-project-file-structure)
- [Prerequisites](#-prerequisites)
- [Quick Start Setup](#-quick-start-setup)
  - [Step 1: Set Up Google Spreadsheet Database](#step-1-set-up-google-spreadsheet-database)
  - [Step 2: Configure Environment Variables (.env)](#step-2-configure-environment-variables-env)
  - [Step 3: Start n8n Automation Engine](#step-3-start-n8n-automation-engine)
  - [Step 4: Configure n8n Credentials](#step-4-configure-n8n-credentials)
  - [Step 5: Import & Activate the Workflow](#step-5-import--activate-the-workflow)
  - [Step 6: Launch the Hotel CRM Dashboard](#step-6-launch-the-hotel-crm-dashboard)
- [API & Webhook Endpoints](#-api--webhook-endpoints)
- [CRM Dashboard Modules](#-crm-dashboard-modules)
- [Troubleshooting & FAQs](#-troubleshooting--faqs)

---

## 🏗 Overview & Architecture

```mermaid
flowchart TD
    subgraph Channels ["Incoming Channels"]
        W["🌐 Website Form"]
        M["✈️ MakeMyTrip / OTA"]
        WA["💬 WhatsApp Cloud API"]
        V["📞 AI Voice Bridge (LiveKit/Twilio)"]
    end

    subgraph n8n ["n8n Automation Engine (36 Nodes)"]
        WH["Webhook Ingestion Layer"]
        AI["Hotel AI Assistant (Groq LLM / Llama 3.3 70B)"]
        Parser["Structured Booking Output Parser"]
        Router{"Route by Channel"}
    end

    subgraph Storage ["Database & Communications"]
        GS[("📊 Google Sheets (Bookings & Hotel_Info)")]
        Gmail["📧 Gmail OAuth2 API"]
        Meta["📱 Meta WhatsApp Graph API"]
    end

    subgraph Frontend ["Front Office PMS"]
        CRM["💻 Azure Stay CRM Web Dashboard"]
    end

    W -->|POST /hotel/website-lead| WH
    M -->|POST /hotel/mmt-lead| WH
    WA -->|GET/POST /hotel/whatsapp| WH
    V -->|POST /hotel/voice-query| WH

    WH -->|Save Leads| GS
    WH -->|Inbound Chat / Query| AI
    AI <-->|Live Tool: Get Hotel Info| GS
    AI --> Parser --> Router

    Router -->|WhatsApp Text Reply| Meta
    Router -->|Voice Reply JSON| V

    Router -->|If Confirmed| GS
    Router -->|Booking Confirmation| Meta
    Router -->|Email Confirmation| Gmail

    CRM <-->|Live Sync / Fallback Demo| GS
```

---

## ✨ Key Features

- **Multi-Channel Lead Capture:** Ingests inquiry forms from your hotel website and bookings from OTAs (MakeMyTrip) directly into Google Sheets.
- **AI Guest Assistant (WhatsApp + Voice):** Powered by Groq LLM (`llama-3.3-70b-versatile`) with conversational memory and multi-lingual support (Hindi, English, Hinglish).
- **Live Inventory & Pricing Retrieval:** The AI agent dynamically reads room categories, live per-night prices, amenities, and policies from Google Sheets before responding—preventing hallucinated rates.
- **Automated Multi-Channel Confirmations:** Writes confirmed bookings to Google Sheets, sends formatted WhatsApp confirmation messages, and dispatches booking vouchers via Gmail.
- **Standalone Front-Desk PMS Dashboard:** A web-based management portal for arrivals, departures, live room occupancy, housekeeping board, billing/invoices, staff directory, and communication logs.
- **Fault-Tolerant Logging:** Automatic error handling logs pipeline exceptions into a dedicated `Errors` sheet.

---

## 📁 Project File Structure

```text
hotel_management_automation/
├── azure_stay_crm.html            # Standalone Hotel PMS & CRM single-page web app
├── start.bat                      # 1-click launcher for the local CRM server (Port 8000)
├── Hotel Management - Unified...  # 36-node n8n workflow export (JSON)
├── .env.example                   # Template for all environment variables & API keys
├── .env                           # Local environment configuration (Git-ignored)
├── documents.txt                  # Reference OAuth credentials & tokens
└── README.md                      # Project documentation
```

---

## 📦 Prerequisites

Ensure you have the following installed/ready:

1. **Python 3.10+** or **Node.js 18+** (to run the local CRM dashboard).
2. **Docker** or **n8n CLI** (`npx n8n`).
3. **Google Cloud Console Account** (for Google Sheets & Gmail OAuth2 Client ID/Secret).
4. **Groq Cloud API Key** (Free tier available at [console.groq.com](https://console.groq.com/keys)).
5. **Meta WhatsApp Cloud API Account** *(Optional, for live WhatsApp messaging)*.

---

## 🚀 Quick Start Setup

### Step 1: Set Up Google Spreadsheet Database

1. Create a new Google Spreadsheet at [sheets.new](https://sheets.new).
2. Name it **`Hotel Bookings & Info`**.
3. Create **3 tabs (sheets)** with the exact names and row-1 column headers below:

#### 📄 Tab 1: `Bookings`
Headers in Row 1 (`A1:P1`):
```text
booking_id, source, channel, guest_name, phone, email, checkin_date, checkout_date, room_type, guests, total_price, status, special_requests, message, mmt_booking_ref, created_at
```

#### 📄 Tab 2: `Hotel_Info`
Headers in Row 1 (`A1:E1`):
```text
category, item_name, description, price, notes
```
*Add initial room data so the AI agent can read your inventory:*

| category | item_name | description | price | notes |
| :--- | :--- | :--- | :--- | :--- |
| `Room` | `Deluxe Room` | 280 sq.ft room with city view, AC, WiFi, Smart TV | `4200` | Max 2 guests |
| `Room` | `Premium Room` | 340 sq.ft room with garden balcony & king bed | `5800` | Max 3 guests |
| `Room` | `Executive Suite` | 500 sq.ft luxury suite with living area & work desk | `8900` | Includes breakfast |
| `Room` | `Family Room` | Connected room layout with extra bed for families | `7200` | Up to 4 guests |
| `Policy` | `Check-in Time` | Standard check-in from 12:00 PM | `0` | Early check-in upon availability |
| `Policy` | `Check-out Time` | Standard check-out until 11:00 AM | `0` | Late check-out subject to charge |
| `Amenity`| `Swimming Pool` | Outdoor pool open 6:00 AM – 9:00 PM | `0` | Complimentary for guests |

#### 📄 Tab 3: `Errors`
Headers in Row 1 (`A1:D1`):
```text
timestamp, channel, phone, error_message
```

> **Note:** Copy the **Spreadsheet ID** from your browser address bar:  
> `https://docs.google.com/spreadsheets/d/`**`<SPREADSHEET_ID>`**`/edit`

---

### Step 2: Configure Environment Variables (`.env`)

Copy `.env.example` to `.env` and fill in your details:

```env
# Google OAuth Credentials
GOOGLE_SHEETS_CLIENT_ID=your-google-client-id.apps.googleusercontent.com
GOOGLE_SHEETS_CLIENT_SECRET=your-google-client-secret

GMAIL_CLIENT_ID=your-gmail-client-id.apps.googleusercontent.com
GMAIL_CLIENT_SECRET=your-gmail-client-secret

# Google Spreadsheet ID
GOOGLE_SPREADSHEET_ID=your-google-spreadsheet-id

# Groq AI Config (for Llama 3.3 70B AI Agent)
GROQ_API_KEY=gsk_your_groq_api_key

# Meta / WhatsApp Cloud API (Optional)
WHATSAPP_PHONE_NUMBER_ID=your_whatsapp_phone_number_id
WHATSAPP_VERIFY_TOKEN=hotel_whatsapp_verify_token_123
WHATSAPP_ACCESS_TOKEN=your_meta_permanent_access_token

# n8n Config
N8N_PORT=5678
N8N_WEBHOOK_URL=http://localhost:5678/
```

---

### Step 3: Start n8n Automation Engine

Run n8n using Docker or npx:

```powershell
# Using Docker (Recommended)
docker run -d --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n n8nio/n8n

# Or using npx
npx n8n
```

Access the n8n UI at **`http://localhost:5678`**.

---

### Step 4: Configure n8n Credentials

In the n8n web interface, configure credentials:

1. **Google Sheets OAuth2 API**:
   - Double-click any green Google Sheets node (`Log Website Lead`) or go to **Personal > Credentials > Add Credential**.
   - Enter your `GOOGLE_SHEETS_CLIENT_ID` and `GOOGLE_SHEETS_CLIENT_SECRET`.
   - Click **Connect my account** and sign in with your Google account.
2. **Gmail OAuth2 API**:
   - Double-click the **`Send Email Confirmation`** node.
   - Enter your `GMAIL_CLIENT_ID` and `GMAIL_CLIENT_SECRET`.
   - Click **Connect my account** and grant permissions.
3. **Groq API**:
   - Double-click **`Hotel Assistant LLM`** or **`Fixer LLM`**.
   - Create a new credential, paste your Groq API Key (`gsk_...`), and save.

> **Google OAuth Redirect URI Reminder:**  
> Ensure your Google Cloud Console OAuth 2.0 Client has the following Authorized redirect URI:  
> `http://localhost:5678/rest/oauth2-credential/callback`

---

### Step 5: Import & Activate the Workflow

1. In n8n, click **Workflows** > **Import from File**.
2. Select [`Hotel Management - Unified Leads, AI Chat + Voice Booking, Confirmations.json`](file:///E:/webstack/trikaal/hotel_management_automation/Hotel%20Management%20-%20Unified%20Leads,%20AI%20Chat%20+%20Voice%20Booking,%20Confirmations.json).
3. Confirm that all nodes are linked to your created credentials.
4. Click **Publish** (top-right corner) to activate the workflow.

---

### Step 6: Launch the Hotel CRM Dashboard

Run the start script in your terminal:

```powershell
.\start.bat
```

This launches a local web server at **`http://localhost:8000/azure_stay_crm.html`** and opens your browser.

---

## 📡 API & Webhook Endpoints

When the n8n workflow is published, the following endpoints are live:

| Endpoint | Method | Purpose | Sample Payload |
| :--- | :---: | :--- | :--- |
| `/webhook/hotel/website-lead` | `POST` | Ingests website form leads | `{"name":"Rahul Sharma","phone":"+919876543210","email":"rahul@test.com","checkin":"2026-09-01","checkout":"2026-09-03","room_type":"Deluxe Room","guests":"2"}` |
| `/webhook/hotel/mmt-lead` | `POST` | Ingests MakeMyTrip / OTA leads | `{"guest_name":"Priya Nair","mobile":"+919811122334","roomType":"Executive Suite","check_in":"2026-09-10","check_out":"2026-09-12","pax":"2","totalAmount":"17800","bookingRef":"MMT-99214"}` |
| `/webhook/hotel/whatsapp` | `GET` | Meta Webhook verification handshake | Query params: `hub.mode`, `hub.verify_token`, `hub.challenge` |
| `/webhook/hotel/whatsapp` | `POST` | Inbound WhatsApp guest messages | Standard Meta Graph API webhook payload |
| `/webhook/hotel/voice-query` | `POST` | AI Voice bridge (LiveKit/Twilio) per-turn query | `{"call_id":"v-101","caller_phone":"+919899910112","caller_name":"Rahul","query":"Do you have rooms for this weekend?"}` |

### Quick Test via PowerShell

Test the Website Lead webhook:
```powershell
Invoke-RestMethod -Uri "http://localhost:5678/webhook/hotel/website-lead" -Method Post -ContentType "application/json" -Body '{"name":"Aarav Patel","phone":"+919876500000","email":"aarav@example.com","checkin":"2026-09-05","checkout":"2026-09-08","room_type":"Premium Room","guests":"2"}'
```
*Check your Google Sheet's `Bookings` tab to see the new row added in real time.*

---

## 🖥 CRM Dashboard Modules

[`azure_stay_crm.html`](file:///E:/webstack/trikaal/hotel_management_automation/azure_stay_crm.html) provides 12 specialized modules:

1. **Dashboard:** Today's arrivals/departures, live occupancy rate, revenue metrics, channel breakdown, and recent activity.
2. **Reservations:** Comprehensive filterable booking list with manual booking creation modal.
3. **Front Desk:** Instant Check-in and Check-out management.
4. **In-House Guests:** Real-time directory of guests currently on property.
5. **WhatsApp & Voice AI Hub:** Transcripts and conversation history for AI-handled chats and calls.
6. **Housekeeping Board:** Interactive room board to track cleanliness (`Dirty` ➜ `In Progress` ➜ `Clean` ➜ `Inspected`).
7. **Room Types & Rates:** Inventory management and dynamic rate updates.
8. **Room Status:** Visual floor-by-floor occupancy grid.
9. **Payment & Billing:** Invoicing, payment status tracking (`Paid`, `Pending`, `Refunded`), and payment modes (UPI, Card, Cash).
10. **Reports & Analytics:** SVG-rendered monthly revenue graphs, source performance, and floor occupancy.
11. **Staff & Users:** Team directory, department allocations, shift management, and contact cards.
12. **Settings:** Property profile configuration, check-in/out times, and AI communication toggles.

---

## ❓ Troubleshooting & FAQs

### 1. "Unauthorized: redirect_uri_mismatch" during Google OAuth
- **Fix:** Go to [Google Cloud Console Credentials](https://console.cloud.google.com/apis/credentials), open your OAuth 2.0 Client ID, and add `http://localhost:5678/rest/oauth2-credential/callback` to **Authorized redirect URIs**.

### 2. "Webhook not found / 404"
- **Fix:** Ensure the workflow in n8n is toggled to **Publish** (Active). Test webhooks use `/webhook-test/...` while production webhooks use `/webhook/...`.

### 3. The AI Assistant says "No room information available"
- **Fix:** Verify that the `Hotel_Info` tab in your Google Spreadsheet contains room rows with headers: `category`, `item_name`, `description`, `price`, `notes`.

### 4. CRM Dashboard runs in Demo Mode
- **Explanation:** If n8n is offline or unreachable, the CRM dashboard automatically loads rich fallback demo data so you can test all UI features without interruptions. Once n8n is running on port 5678, the CRM connects live.

---

## 📄 License

This project is licensed under the MIT License.
