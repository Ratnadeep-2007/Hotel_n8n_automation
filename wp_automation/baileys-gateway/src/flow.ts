import type { WASocket } from '@whiskeysockets/baileys';

// Configurable n8n Webhook URL for the Restaurant AI Host
const N8N_AI_WEBHOOK_URL = process.env.N8N_AI_WEBHOOK_URL || 'http://localhost:5678/webhook/restaurant/voice-query';
const RESTAURANT_NAME = process.env.RESTAURANT_NAME || 'DineFlow Restaurant';

// In-memory set of phone numbers where bot is active (starts ONLY on /botstart)
const activeBotChats = new Set<string>();

interface AiWebhookResponse {
  reply?: string;
  booking_confirmed?: boolean;
  order_confirmed?: boolean;
  end_call?: boolean;
}

/**
 * Normalizes input command string (removes leading slashes, extra spaces)
 */
function normalizeCommand(text: string): string {
  return text.trim().toLowerCase().replace(/[\s_\-]+/g, '');
}

/**
 * Main Inbound Message Handler for DineFlow Restaurant Interactive WhatsApp AI Assistant
 */
export async function handleInbound(
  sock: WASocket,
  jid: string,
  body: string,
  phone: string,
  pushName?: string
): Promise<void> {
  const guestName = pushName || `Guest ${phone.slice(-4)}`;
  const messageText = body.trim();
  const normalized = normalizeCommand(messageText);

  if (!messageText) return;

  // ── 1. ACTIVATION COMMAND: /botstart ──────────────────────────────────
  if (
    normalized === '/botstart' ||
    normalized === 'botstart' ||
    normalized === '/start' ||
    normalized === 'bot/start' ||
    normalized === '/resume'
  ) {
    activeBotChats.add(phone);
    console.log(`[Restaurant WhatsApp 🟢] AI Bot ACTIVATED for ${guestName} (+${phone}) via /botstart`);

    const welcomeMsg = 
      `🍽️ *Welcome to ${RESTAURANT_NAME}, ${guestName}!* ✨\n\n` +
      `I am your interactive AI Host. I can help you with:\n` +
      `• 📅 Table Reservations\n` +
      `• 🍕 Menu Browsing & Food Ordering (Dine-in, Takeaway, Delivery)\n` +
      `• 👨‍🍳 Chef Recommendations & Dietary Inquiries (Veg / Non-Veg)\n\n` +
      `How may I serve you today?\n\n` +
      `_(Type */botoff* anytime to speak directly with human staff)_`;

    await sock.sendMessage(jid, { text: welcomeMsg });
    return;
  }

  // ── 2. DEACTIVATION COMMAND: /botoff ──────────────────────────────────────
  if (
    normalized === '/botoff' ||
    normalized === 'botoff' ||
    normalized === '/stop' ||
    normalized === 'bot/off' ||
    normalized === '/pause'
  ) {
    activeBotChats.delete(phone);
    console.log(`[Restaurant WhatsApp 🔴] AI Bot DEACTIVATED for ${guestName} (+${phone})`);

    const pauseMsg = 
      `⏸️ *DineFlow AI Assistant has been stopped for this chat.*\n\n` +
      `Our human host team can now assist you directly.\n\n` +
      `_Type */botstart* anytime to reactivate your AI Assistant._`;

    await sock.sendMessage(jid, { text: pauseMsg });
    return;
  }

  // ── 3. STRICT CHECK: ONLY WORK IF BOT WAS ACTIVATED VIA /botstart ────────
  if (!activeBotChats.has(phone)) {
    console.log(`[Restaurant WhatsApp 💤] Ignoring message from ${guestName} (+${phone}): "${messageText}". (Bot inactive until /botstart is sent)`);
    return;
  }

  // ── 4. BOT IS ACTIVE: Forward to Restaurant AI Host in n8n ───────────────
  console.log(`[Restaurant WhatsApp 📥] Inbound message from active chat ${guestName} (+${phone}): "${messageText}"`);

  // Show typing presence in WhatsApp
  try {
    await sock.sendPresenceUpdate('composing', jid);
  } catch (err) {
    // Non-blocking
  }

  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 30000); // 30s timeout for LLM reasoning

    const payload = {
      call_id: `wa_${phone}_${Date.now()}`,
      caller_phone: `+${phone}`,
      caller_name: guestName,
      query: messageText,
      channel: 'whatsapp_baileys',
    };

    let response = await fetch(N8N_AI_WEBHOOK_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
      signal: controller.signal,
    });

    // If production webhook returns 404 (e.g. workflow in test mode), fallback to test webhook
    if (response.status === 404 && N8N_AI_WEBHOOK_URL.includes('/webhook/')) {
      const testUrl = N8N_AI_WEBHOOK_URL.replace('/webhook/', '/webhook-test/');
      console.log(`[Restaurant AI 🔄] Production webhook returned 404, trying test webhook: ${testUrl}`);
      response = await fetch(testUrl, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
        signal: controller.signal,
      });
    }

    clearTimeout(timeoutId);

    if (!response.ok) {
      throw new Error(`n8n webhook returned status ${response.status} (Please make sure n8n workflow is published/active)`);
    }

    const rawBody = await response.text();
    let data: AiWebhookResponse = {};

    if (rawBody && rawBody.trim()) {
      try {
        data = JSON.parse(rawBody);
      } catch (parseErr) {
        data = { reply: rawBody.trim() };
      }
    }

    const replyText = data.reply || (typeof data === 'string' ? data : '');

    if (replyText) {
      console.log(`[Restaurant WhatsApp 📤] AI Reply to ${guestName}: "${replyText}"`);
      await sock.sendMessage(jid, { text: replyText });
    } else {
      const defaultReply = `Namaste ${guestName}! Welcome to ${RESTAURANT_NAME}. How may I assist you with table bookings or our food menu today?`;
      await sock.sendMessage(jid, { text: defaultReply });
    }

  } catch (err: any) {
    console.error(`[Restaurant AI ⚠️ Error]:`, err.message || err);

    const fallbackMessage = 
      `Hello ${guestName}! Thank you for messaging ${RESTAURANT_NAME} 🍽️.\n\n` +
      `Our AI host is momentarily busy, but our restaurant desk has received your request.\n` +
      `For instant table booking or orders, feel free to visit our digital menu at http://localhost:8000/restaurant_menu.html or call our host desk directly.`;

    try {
      await sock.sendMessage(jid, { text: fallbackMessage });
    } catch (sendErr) {
      console.error('[Restaurant WhatsApp ❌] Failed to send fallback message:', sendErr);
    }
  } finally {
    try {
      await sock.sendPresenceUpdate('paused', jid);
    } catch {
      // Non-blocking
    }
  }
}
