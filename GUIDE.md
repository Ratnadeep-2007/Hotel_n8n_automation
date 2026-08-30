# 🚀 Daily Quick Start Guide — Azure Stay PMS

This guide explains how to start, run, test, and stop your Hotel Management & AI Automation system every day in **less than 1 minute**.

---

## ⚡ 1. Daily Startup (2 Simple Steps)

### Step 1: Start the n8n Automation Engine (Backend)

Open PowerShell and run:

```powershell
docker start n8n
```

*(If you ever deleted the container or are setting up fresh, use: `docker run -d --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n n8nio/n8n`)*

> **Verification:** Open [http://localhost:5678](http://localhost:5678) in your browser. Ensure your workflow **Hotel Management - Unified Leads...** has its toggle set to **Published / Active**.

---

### Step 2: Start the Hotel CRM Dashboard (Frontend)

In your project directory (`E:\webstack\trikaal\hotel_management_automation`), run:

```powershell
.\start.bat
```

This will automatically:
1. Start the local web server on port `8000`.
2. Launch the **Azure Stay CRM** directly in your default browser at:  
   👉 **[http://localhost:8000/azure_stay_crm.html](http://localhost:8000/azure_stay_crm.html)**

---

### Step 3: Start WhatsApp AI Gateway (QR Scan)

Whenever you want WhatsApp AI active on your real phone number:

```powershell
.\start_whatsapp.bat
```

- Open **[http://localhost:8080](http://localhost:8080)** in your browser.
- Open **WhatsApp** on your phone ➜ **Linked Devices** ➜ **Link a Device** ➜ Scan the QR code.
- Once connected, your hotel WhatsApp AI assistant will automatically answer guest messages 24/7!

---

## 🌐 Quick Access Bookmarks

| Service | Local URL / Link | Description |
| :--- | :--- | :--- |
| **Hotel PMS Dashboard** | [http://localhost:8000/azure_stay_crm.html](http://localhost:8000/azure_stay_crm.html) | Front desk, reservations, housekeeping, billing |
| **n8n Automation Engine** | [http://localhost:5678](http://localhost:5678) | AI agent, WhatsApp, leads, and voice workflows |
| **Google Sheets Database** | [Open Google Sheet](https://docs.google.com/spreadsheets/d/1vLueGMN2P-Y4HD2II5De7c7ZKr_9RkoB8tCVJqk64Mk/edit) | Live database (`Bookings`, `Hotel_Info`, `Errors`) |
| **Groq AI Console** | [console.groq.com](https://console.groq.com/keys) | AI LLM API keys & usage monitoring |

---

## 🧪 2. Quick Test (Verify Everything is Working)

Whenever you want to test that your backend, AI, and Google Sheet are talking to each other, open PowerShell and send a test lead:

```powershell
Invoke-RestMethod -Uri "http://localhost:5678/webhook/hotel/website-lead" -Method Post -ContentType "application/json" -Body '{"name":"Aarav Test","phone":"+919876543210","email":"aarav@test.com","checkin":"2026-09-01","checkout":"2026-09-04","room_type":"Deluxe Room","guests":"2"}'
```

- Check your [Google Sheet (Bookings tab)](https://docs.google.com/spreadsheets/d/1vLueGMN2P-Y4HD2II5De7c7ZKr_9RkoB8tCVJqk64Mk/edit) — the new row will appear immediately.
- Check the **Reservations** page in your CRM dashboard — the new booking will be visible.

---

## 🛑 3. How to Stop the System

When you finish your work for the day:

1. **Stop the CRM Dashboard:**
   - In the PowerShell terminal running `start.bat`, press `Ctrl + C` (type `Y` if prompted).
2. **Stop the n8n Engine:**
   ```powershell
   docker stop n8n
   ```

---

## 🔄 4. Summary Cheat Sheet

```text
┌────────────────────────────────────────────────────────┐
│                    DAILY WORKFLOW                      │
├────────────────────────────────────────────────────────┤
│  TO START:                                             │
│    1. docker start n8n                                 │
│    2. .\start.bat                                      │
│                                                        │
│  DASHBOARD: http://localhost:8000/azure_stay_crm.html  │
│  BACKEND:   http://localhost:5678                      │
│                                                        │
│  TO STOP:                                              │
│    1. Ctrl + C in start.bat terminal                   │
│    2. docker stop n8n                                  │
└────────────────────────────────────────────────────────┘
```
